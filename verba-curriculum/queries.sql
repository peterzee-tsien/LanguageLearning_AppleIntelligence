-- ============================================================================
-- Verba — Production SQLite / GRDB Query Suite (< 15 ms On-Device Targets)
-- Queries:
--   1. Exact 2x2 Minimal-Pair Grid Assembly (target_lang, contrast_axis, target_skill)
--   2. Deterministic Morphological & i+1 (>= 85% Known) Sentence Verifier
--   3. Balanced Multi-Dimensional FSRS Due Queue (Lexical / Morphosyntax / Phoneme)
--   4. Compact (< 180-Token) JSON Payload for FoundationModels SceneGraphTool
-- ============================================================================

-- ============================================================================
-- QUERY 1: Assemble an Exact 2x2 Minimal-Pair Immersion Grid (< 15 ms)
-- Parameters: :target_lang, :contrast_axis, :target_skill
-- Strategy:
--   Prefers a true orthogonal 4-cycle (e.g. Gender x Number or Action x Gender)
--   belonging to the target skill's unit; falls back seamlessly to two parallel
--   minimal-pair edges on the same contrast_axis (e.g. German Wechselpräpositionen:
--   walk into/in park + put/rest book on table).
-- ============================================================================
-- @name: assemble_2x2_minimal_pair_grid
WITH target_unit AS (
    SELECT
        u.shared_scene_tag AS preferred_unit_tag,
        sn.contrast_axis   AS skill_axis
    FROM skill_nodes sn
    JOIN units u ON u.unit_id = sn.unit_id
    WHERE sn.skill_id = :target_skill
    LIMIT 1
),
valid_edges AS (
    SELECT
        e.edge_id,
        e.scene_a_id,
        e.scene_b_id,
        e.contrast_axis,
        e.shared_context_key,
        e.value_a,
        e.value_b,
        e.pedagogical_weight,
        sa.unit_tag,
        ca.caption_text   AS caption_a,
        ca.canonical_ipa  AS ipa_a,
        sa.asset_path     AS asset_a,
        cb.caption_text   AS caption_b,
        cb.canonical_ipa  AS ipa_b,
        sb.asset_path     AS asset_b
    FROM scene_minimal_pair_edges e
    JOIN scene_assets sa   ON sa.scene_id = e.scene_a_id AND sa.is_active = 1
    JOIN scene_assets sb   ON sb.scene_id = e.scene_b_id AND sb.is_active = 1
    JOIN scene_captions ca ON ca.scene_id = e.scene_a_id AND ca.lang_code = :target_lang
    JOIN scene_captions cb ON cb.scene_id = e.scene_b_id AND cb.lang_code = :target_lang
    WHERE e.contrast_axis = :contrast_axis
      AND (',' || e.applicable_langs || ',') LIKE ('%,' || :target_lang || ',%')
),
candidate_quads AS (
    SELECT
        e1.scene_a_id AS tl_scene_id, e1.caption_a AS tl_caption, e1.ipa_a AS tl_ipa, e1.asset_a AS tl_asset,
        e1.scene_b_id AS tr_scene_id, e1.caption_b AS tr_caption, e1.ipa_b AS tr_ipa, e1.asset_b AS tr_asset,
        e2.scene_a_id AS bl_scene_id, e2.caption_a AS bl_caption, e2.ipa_a AS bl_ipa, e2.asset_a AS bl_asset,
        e2.scene_b_id AS br_scene_id, e2.caption_b AS br_caption, e2.ipa_b AS br_ipa, e2.asset_b AS br_asset,
        e1.contrast_axis AS primary_axis,
        e1.value_a AS col1_value,
        e1.value_b AS col2_value,
        COALESCE(v_left.contrast_axis, 'parallel_context') AS secondary_axis,
        CASE WHEN v_left.edge_id IS NOT NULL AND v_right.edge_id IS NOT NULL THEN 1 ELSE 0 END AS is_orthogonal_quad,
        CASE WHEN e1.unit_tag = (SELECT preferred_unit_tag FROM target_unit) THEN 1 ELSE 0 END AS matches_skill_unit,
        (e1.pedagogical_weight + e2.pedagogical_weight) AS total_weight
    FROM valid_edges e1
    JOIN valid_edges e2
      ON e1.edge_id < e2.edge_id
     AND e1.value_a = e2.value_a
     AND e1.value_b = e2.value_b
     AND e1.scene_a_id NOT IN (e2.scene_a_id, e2.scene_b_id)
     AND e1.scene_b_id NOT IN (e2.scene_a_id, e2.scene_b_id)
    LEFT JOIN scene_minimal_pair_edges v_left
      ON ((v_left.scene_a_id = e1.scene_a_id AND v_left.scene_b_id = e2.scene_a_id)
       OR (v_left.scene_a_id = e2.scene_a_id AND v_left.scene_b_id = e1.scene_a_id))
     AND v_left.contrast_axis <> :contrast_axis
    LEFT JOIN scene_minimal_pair_edges v_right
      ON ((v_right.scene_a_id = e1.scene_b_id AND v_right.scene_b_id = e2.scene_b_id)
       OR (v_right.scene_a_id = e2.scene_b_id AND v_right.scene_b_id = e1.scene_b_id))
     AND v_right.contrast_axis = v_left.contrast_axis
)
SELECT
    primary_axis,
    secondary_axis,
    is_orthogonal_quad,
    col1_value,
    col2_value,
    tl_scene_id, tl_caption, tl_ipa, tl_asset,
    tr_scene_id, tr_caption, tr_ipa, tr_asset,
    bl_scene_id, bl_caption, bl_ipa, bl_asset,
    br_scene_id, br_caption, br_ipa, br_asset
FROM candidate_quads
ORDER BY matches_skill_unit DESC, is_orthogonal_quad DESC, total_weight DESC
LIMIT 1;


-- ============================================================================
-- QUERY 2: Deterministic Morphological & i+1 (>= 85% Known) Sentence Verifier
-- Parameters: :target_lang, :learner_id, :tokens_json
-- Example :tokens_json: '["l''","homme","et","la","femme","mangent","une","pomme","rouge"]'
-- Checks:
--   1. 100% of tokens resolve to verified surface forms in `inflections` (0 hallucinations).
--   2. Known token ratio >= 0.85 against learner `fsrs_cards` (or A1 closed-class function words).
--   3. At most 1 unique unmastered (i+1) content lemma in the sentence.
-- ============================================================================
-- @name: verify_candidate_sentence_i_plus_1
WITH input_tokens AS (
    SELECT
        CAST(key AS INTEGER) AS token_pos,
        LOWER(TRIM(value))   AS norm_token
    FROM json_each(:tokens_json)
),
token_resolution AS (
    SELECT
        t.token_pos,
        t.norm_token,
        -- Prefer a mastered lemma if a surface form is homonymous across lemmas
        MIN(i.inflection_id) AS matched_inflection_id,
        MAX(CASE WHEN i.inflection_id IS NOT NULL THEN 1 ELSE 0 END) AS is_morph_valid,
        MAX(CASE
            WHEN fc.state = 2 AND fc.stability >= 2.0 THEN 1
            WHEN ll.is_function_word = 1 AND ll.cefr_level = 'A1' THEN 1
            ELSE 0
        END) AS is_known_token,
        -- Pick representative lemma_id (preferring mastered lemma on ambiguity)
        COALESCE(
            MAX(CASE WHEN (fc.state = 2 AND fc.stability >= 2.0) OR (ll.is_function_word = 1 AND ll.cefr_level = 'A1') THEN ll.lemma_id END),
            MIN(ll.lemma_id)
        ) AS resolved_lemma_id,
        COALESCE(
            MAX(CASE WHEN (fc.state = 2 AND fc.stability >= 2.0) OR (ll.is_function_word = 1 AND ll.cefr_level = 'A1') THEN ll.lemma END),
            MIN(ll.lemma)
        ) AS resolved_lemma
    FROM input_tokens t
    LEFT JOIN inflections i
      ON i.lang_code = :target_lang
     AND i.normalized_form = t.norm_token
    LEFT JOIN lexicon_lemmas ll
      ON ll.lemma_id = i.lemma_id
    LEFT JOIN fsrs_cards fc
      ON fc.learner_id = :learner_id
     AND fc.lang_code = :target_lang
     AND fc.node_type = 'lexical'
     AND fc.lemma_id = ll.lemma_id
    GROUP BY t.token_pos, t.norm_token
),
summary AS (
    SELECT
        COUNT(*) AS total_tokens,
        SUM(is_morph_valid) AS verified_tokens,
        SUM(CASE WHEN is_morph_valid = 0 THEN 1 ELSE 0 END) AS unverified_tokens,
        SUM(CASE WHEN is_morph_valid = 1 AND is_known_token = 1 THEN 1 ELSE 0 END) AS known_tokens,
        COUNT(DISTINCT CASE WHEN is_morph_valid = 1 AND is_known_token = 0 THEN resolved_lemma_id END) AS unique_new_lemmas,
        ROUND(CAST(SUM(CASE WHEN is_morph_valid = 1 AND is_known_token = 1 THEN 1 ELSE 0 END) AS REAL) / MAX(COUNT(*), 1), 4) AS known_ratio,
        COALESCE(
            json_group_array(norm_token) FILTER (WHERE is_morph_valid = 0),
            '[]'
        ) AS invalid_tokens_json,
        COALESCE(
            json_group_array(DISTINCT resolved_lemma) FILTER (WHERE is_morph_valid = 1 AND is_known_token = 0),
            '[]'
        ) AS new_i_plus_1_lemmas_json
    FROM token_resolution
)
SELECT
    total_tokens,
    verified_tokens,
    unverified_tokens,
    known_tokens,
    unique_new_lemmas,
    known_ratio,
    invalid_tokens_json,
    new_i_plus_1_lemmas_json,
    CASE
        WHEN unverified_tokens > 0 THEN 'FAIL_HALLUCINATED_FORM'
        WHEN unique_new_lemmas > 1 OR known_ratio < 0.85 THEN 'FAIL_I_PLUS_1_VIOLATION'
        ELSE 'PASS_I_PLUS_1'
    END AS verdict
FROM summary;


-- ============================================================================
-- QUERY 3: Fetch Balanced Due FSRS Review Cards (Lexical / Grammar / Phoneme)
-- Parameters: :learner_id, :target_lang, :now_iso, :lex_quota, :gram_quota, :phon_quota
-- Combines FSRS-5 overdue urgency with acoustic GOP weakness from pronunciation_history
-- and enriches phoneme cards with L1->L2 confusion tips.
-- ============================================================================
-- @name: fetch_balanced_due_fsrs_cards
WITH learner_ctx AS (
    SELECT l1_lang FROM learner_profiles WHERE learner_id = :learner_id
),
recent_phoneme_gop AS (
    SELECT
        weakest_phoneme_id AS phoneme_id,
        AVG(overall_gop_score) AS avg_gop,
        COUNT(*) AS error_hits
    FROM pronunciation_history
    WHERE learner_id = :learner_id
      AND lang_code = :target_lang
    GROUP BY weakest_phoneme_id
),
scored_due AS (
    SELECT
        fc.card_id,
        fc.node_type,
        fc.state,
        fc.stability,
        fc.difficulty,
        fc.lapses,
        fc.due_at,
        -- Overdue ratio normalized by stability + phoneme acoustic weakness boost
        ROUND(
            ((julianday(:now_iso) - julianday(fc.due_at)) / MAX(fc.stability, 0.5))
            + (fc.lapses * 0.35)
            + COALESCE((100.0 - rpg.avg_gop) / 40.0, 0.0)
            + COALESCE(conf.gop_penalty_weight * 0.5, 0.0),
            3
        ) AS urgency_score,
        CASE fc.node_type
            WHEN 'lexical'      THEN ll.lemma || ' (' || ll.pos || ', ' || ll.concept_key || ')'
            WHEN 'morphosyntax' THEN sn.display_name || ' [' || sn.skill_code || ']'
            WHEN 'phoneme'      THEN '/' || pi.ipa_symbol || '/ (' || pi.phoneme_class || ')'
        END AS card_label,
        COALESCE(ll.canonical_ipa, pi.ipa_symbol, sn.contrast_axis) AS target_cue,
        conf.minimal_pair_example AS l1_l2_minimal_pair,
        conf.articulatory_tip     AS coaching_tip,
        ROW_NUMBER() OVER (
            PARTITION BY fc.node_type
            ORDER BY
                ((julianday(:now_iso) - julianday(fc.due_at)) / MAX(fc.stability, 0.5))
                + (fc.lapses * 0.35)
                + COALESCE((100.0 - rpg.avg_gop) / 40.0, 0.0) DESC,
                fc.due_at ASC
        ) AS bucket_rank
    FROM fsrs_cards fc
    CROSS JOIN learner_ctx lctx
    LEFT JOIN lexicon_lemmas ll    ON ll.lemma_id = fc.lemma_id
    LEFT JOIN skill_nodes sn       ON sn.skill_id = fc.skill_id
    LEFT JOIN phoneme_inventory pi ON pi.phoneme_id = fc.phoneme_id
    LEFT JOIN recent_phoneme_gop rpg ON rpg.phoneme_id = fc.phoneme_id AND fc.node_type = 'phoneme'
    LEFT JOIN l1_l2_phoneme_confusions conf
      ON fc.node_type = 'phoneme'
     AND conf.l1_lang = lctx.l1_lang
     AND conf.l2_lang = fc.lang_code
     AND conf.target_phoneme_id = fc.phoneme_id
    WHERE fc.learner_id = :learner_id
      AND fc.lang_code = :target_lang
      AND fc.due_at <= :now_iso
)
SELECT
    card_id,
    node_type,
    bucket_rank,
    urgency_score,
    card_label,
    target_cue,
    l1_l2_minimal_pair,
    coaching_tip,
    due_at
FROM scored_due
WHERE (node_type = 'lexical'      AND bucket_rank <= :lex_quota)
   OR (node_type = 'morphosyntax' AND bucket_rank <= :gram_quota)
   OR (node_type = 'phoneme'      AND bucket_rank <= :phon_quota)
ORDER BY
    CASE node_type WHEN 'phoneme' THEN 1 WHEN 'morphosyntax' THEN 2 ELSE 3 END,
    urgency_score DESC;


-- ============================================================================
-- QUERY 4: Compact (< 180-Token) JSON Payload for FoundationModels SceneGraphTool
-- Parameters: :contrast_axis, :concept_keyword, :target_lang, :limit
-- Keeps tool output compact (~90-150 tokens) to preserve Apple FoundationModels'
-- strict 4,096-token context window.
-- ============================================================================
-- @name: serialize_scene_graph_tool_payload
WITH matched_scenes AS (
    -- Fast FTS5 match on concept_key / semantic_summary OR exact attribute match
    SELECT scene_id FROM scene_assets_fts WHERE scene_assets_fts MATCH :concept_keyword
    UNION
    SELECT scene_id FROM scene_attributes WHERE attribute_value = LOWER(:concept_keyword)
),
ranked_pairs AS (
    SELECT
        e.scene_a_id AS a,
        e.scene_b_id AS b,
        e.value_a || '>' || e.value_b AS diff,
        ca.caption_text AS ca,
        cb.caption_text AS cb
    FROM scene_minimal_pair_edges e
    JOIN scene_captions ca ON ca.scene_id = e.scene_a_id AND ca.lang_code = :target_lang
    JOIN scene_captions cb ON cb.scene_id = e.scene_b_id AND cb.lang_code = :target_lang
    WHERE e.contrast_axis = :contrast_axis
      AND (',' || e.applicable_langs || ',') LIKE ('%,' || :target_lang || ',%')
      AND (e.scene_a_id IN (SELECT scene_id FROM matched_scenes)
        OR e.scene_b_id IN (SELECT scene_id FROM matched_scenes))
    ORDER BY e.pedagogical_weight DESC
    LIMIT :limit
)
SELECT
    json_object(
        'ax', :contrast_axis,
        'lg', :target_lang,
        'p',  COALESCE(
                  (SELECT json_group_array(
                       json_object('a', a, 'b', b, 'd', diff, 'ca', ca, 'cb', cb)
                   ) FROM ranked_pairs),
                  json('[]')
              )
    ) AS compact_tool_json;
