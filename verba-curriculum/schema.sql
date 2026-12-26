-- ============================================================================
-- Verba — Production SQLite / GRDB Schema (iOS 26 EFIGS Immersion Kernel)
-- Target Engine: SQLite 3.45+ (Apple iOS 26 bundled SQLite + GRDB.swift)
-- Languages: EN (English), FR (French), IT (Italian), DE (German), ES (Spanish)
-- Performance Target: < 15 ms on-device retrieval (iPhone 15 Pro Max NVMe)
-- ============================================================================

PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;

-- ============================================================================
-- 0. LANGUAGE METADATA REGISTRY
-- ============================================================================

CREATE TABLE languages (
    lang_code         TEXT PRIMARY KEY CHECK (lang_code IN ('en', 'fr', 'it', 'de', 'es')),
    name_en           TEXT NOT NULL,
    native_name       TEXT NOT NULL,
    default_dialect   TEXT NOT NULL,              -- e.g., 'fr-FR', 'de-DE', 'es-ES', 'it-IT', 'en-US'
    supported_dialects_json TEXT NOT NULL,        -- JSON array e.g. '["fr-FR","fr-CA"]'
    has_grammatical_gender INTEGER NOT NULL CHECK (has_grammatical_gender IN (0, 1)),
    gender_count      INTEGER NOT NULL CHECK (gender_count IN (0, 2, 3)),
    case_count        INTEGER NOT NULL CHECK (case_count IN (1, 4)),
    is_pro_drop       INTEGER NOT NULL CHECK (is_pro_drop IN (0, 1)),
    has_liaison       INTEGER NOT NULL DEFAULT 0 CHECK (has_liaison IN (0, 1)),
    has_geminates     INTEGER NOT NULL DEFAULT 0 CHECK (has_geminates IN (0, 1)),
    has_vowel_length  INTEGER NOT NULL DEFAULT 0 CHECK (has_vowel_length IN (0, 1)),
    has_final_devoicing INTEGER NOT NULL DEFAULT 0 CHECK (has_final_devoicing IN (0, 1))
);

-- ============================================================================
-- 1. SHARED EFIGS VISUAL SCENE BANK (Cross-Language Immersion Graph)
-- ============================================================================

CREATE TABLE scene_assets (
    scene_id          TEXT PRIMARY KEY,           -- e.g. 'scn_u1_man_eat_apple'
    asset_path        TEXT NOT NULL UNIQUE,       -- e.g. 'scenes/u1/man_eat_apple.avif'
    concept_key       TEXT NOT NULL,              -- core English concept anchor e.g. 'eat_apple'
    semantic_summary  TEXT NOT NULL,              -- concise visual description for FTS5 & SceneGraphTool
    unit_tag          TEXT NOT NULL,              -- e.g. 'u1', 'u2', 'u3', 'u4'
    cefr_min          TEXT NOT NULL CHECK (cefr_min IN ('A1', 'A2', 'B1', 'B2')),
    cultural_lang     TEXT REFERENCES languages(lang_code), -- NULL = shared across all 5 EFIGS
    dominant_colors_json TEXT NOT NULL DEFAULT '[]',
    aspect_ratio      REAL NOT NULL DEFAULT 1.333,
    is_active         INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))
);

CREATE TABLE scene_attributes (
    scene_id          TEXT NOT NULL REFERENCES scene_assets(scene_id) ON DELETE CASCADE,
    attribute_key     TEXT NOT NULL CHECK (attribute_key IN (
                          'actor_gender', 'actor_number', 'actor_role',
                          'object_concept', 'object_number', 'object_color',
                          'action', 'tense_cue', 'preposition', 'motion_type',
                          'polarity', 'setting', 'register', 'phoneme_hook'
                      )),
    attribute_value   TEXT NOT NULL,
    is_salient        INTEGER NOT NULL DEFAULT 1 CHECK (is_salient IN (0, 1)),
    PRIMARY KEY (scene_id, attribute_key, attribute_value)
);

-- Directed-canonical minimal-pair edges: two scenes differing on ONE primary grammar/semantic axis.
-- Storing canonical pairs (scene_a_id, scene_b_id, contrast_axis) allows <5ms 2x2 grid assembly.
CREATE TABLE scene_minimal_pair_edges (
    edge_id           INTEGER PRIMARY KEY AUTOINCREMENT,
    scene_a_id        TEXT NOT NULL REFERENCES scene_assets(scene_id) ON DELETE CASCADE,
    scene_b_id        TEXT NOT NULL REFERENCES scene_assets(scene_id) ON DELETE CASCADE,
    contrast_axis     TEXT NOT NULL CHECK (contrast_axis IN (
                          'gender', 'number', 'action', 'tense_cue',
                          'preposition', 'case_motion', 'object_color',
                          'polarity', 'register', 'adjective_agreement'
                      )),
    shared_context_key TEXT NOT NULL,             -- invariant scene frame e.g. 'eat_apple_sg'
    value_a           TEXT NOT NULL,              -- e.g. 'm', 'sg', 'directional', 'present'
    value_b           TEXT NOT NULL,              -- e.g. 'f', 'pl', 'static', 'past'
    applicable_langs  TEXT NOT NULL DEFAULT 'en,fr,it,de,es', -- CSV subset if language-specific
    pedagogical_weight REAL NOT NULL DEFAULT 1.0,
    CHECK (scene_a_id <> scene_b_id),
    UNIQUE (scene_a_id, scene_b_id, contrast_axis)
);

-- Per-language verified canonical captions for scenes (enables zero-latency offline drills & fallback)
CREATE TABLE scene_captions (
    caption_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    scene_id          TEXT NOT NULL REFERENCES scene_assets(scene_id) ON DELETE CASCADE,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    cefr_level        TEXT NOT NULL CHECK (cefr_level IN ('A1', 'A2', 'B1', 'B2')),
    caption_text      TEXT NOT NULL,
    canonical_ipa     TEXT NOT NULL,
    lemma_ids_json    TEXT NOT NULL DEFAULT '[]', -- JSON array of verified lexicon_lemmas.lemma_id
    contrast_focus    TEXT,                       -- optional grammar axis highlighted by this caption
    audio_asset_path  TEXT,
    UNIQUE (scene_id, lang_code, cefr_level, caption_text)
);

-- ============================================================================
-- 2. PER-LANGUAGE VERIFIED LINGUISTIC KERNEL (EFIGS Morphology & Phonology)
-- ============================================================================

CREATE TABLE lexicon_lemmas (
    lemma_id          INTEGER PRIMARY KEY AUTOINCREMENT,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    lemma             TEXT NOT NULL,
    pos               TEXT NOT NULL CHECK (pos IN (
                          'noun', 'verb', 'adj', 'det', 'prep', 'pron',
                          'adv', 'conj', 'interj', 'num', 'aux', 'phrase'
                      )),
    concept_key       TEXT NOT NULL,              -- cross-lingual semantic key e.g. 'apple', 'eat'
    gender            TEXT CHECK (gender IN ('m', 'f', 'n', 'mf') OR gender IS NULL),
    cefr_level        TEXT NOT NULL CHECK (cefr_level IN ('A1', 'A2', 'B1', 'B2')),
    canonical_ipa     TEXT NOT NULL,
    frequency_rank    INTEGER NOT NULL DEFAULT 5000,
    verb_auxiliary    TEXT CHECK (verb_auxiliary IN ('avoir', 'etre', 'avere', 'essere', 'haber', 'haben', 'sein', 'have', 'be') OR verb_auxiliary IS NULL),
    is_separable      INTEGER NOT NULL DEFAULT 0 CHECK (is_separable IN (0, 1)), -- German separable verbs
    separable_prefix  TEXT,                       -- e.g. 'mit', 'ein', 'auf', 'an'
    governed_case     TEXT CHECK (governed_case IN ('nom', 'acc', 'dat', 'gen', 'two_way') OR governed_case IS NULL),
    is_function_word  INTEGER NOT NULL DEFAULT 0 CHECK (is_function_word IN (0, 1)),
    notes             TEXT,
    UNIQUE (lang_code, lemma, pos, concept_key)
);

-- Exhaustive verified wordforms: Romance conjugations + gender/number adjectives
-- + German 4-case noun/article/adjective declensions + obligatory contractions.
CREATE TABLE inflections (
    inflection_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    lemma_id          INTEGER NOT NULL REFERENCES lexicon_lemmas(lemma_id) ON DELETE CASCADE,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    surface_form      TEXT NOT NULL,              -- exact orthography e.g. 'l''', 'du', 'den', 'isst', 'roten'
    normalized_form   TEXT NOT NULL,              -- lowercase normalized key for deterministic O(log N) lookup
    pos               TEXT NOT NULL,
    person            INTEGER CHECK (person IN (1, 2, 3) OR person IS NULL),
    number            TEXT CHECK (number IN ('sg', 'pl') OR number IS NULL),
    gender            TEXT CHECK (gender IN ('m', 'f', 'n', 'mf') OR gender IS NULL),
    grammatical_case  TEXT CHECK (grammatical_case IN ('nom', 'acc', 'dat', 'gen') OR grammatical_case IS NULL),
    tense_mood        TEXT CHECK (tense_mood IN (
                          'pres_ind', 'pres_prog', 'imperf', 'pret', 'passe_comp',
                          'perfekt', 'fut_simple', 'fut_proche', 'cond', 'imp',
                          'subj_pres', 'inf', 'part_past', 'part_pres'
                      ) OR tense_mood IS NULL),
    declension_type   TEXT CHECK (declension_type IN ('def', 'indef', 'partitive', 'weak', 'strong', 'mixed', 'predicative') OR declension_type IS NULL),
    is_contraction    INTEGER NOT NULL DEFAULT 0 CHECK (is_contraction IN (0, 1)),
    expanded_forms_json TEXT,                     -- e.g. '["in","dem"]' for 'im', '["à","le"]' for 'au'
    ipa               TEXT NOT NULL,
    stress_pattern    TEXT,                       -- e.g. '10' (trochaic), '01' (iambic), '010'
    is_irregular      INTEGER NOT NULL DEFAULT 0 CHECK (is_irregular IN (0, 1)),
    UNIQUE (lang_code, lemma_id, surface_form, person, number, gender, grammatical_case, tense_mood, declension_type)
);

-- Context-sensitive G2P & post-lexical phonological rules (French liaison, German final devoicing, etc.)
CREATE TABLE g2p_ipa_rules (
    rule_id           INTEGER PRIMARY KEY AUTOINCREMENT,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    dialect_code      TEXT NOT NULL,              -- e.g. 'fr-FR', 'fr-CA', 'de-DE', 'es-ES', 'es-MX', 'it-IT', 'en-US'
    rule_category     TEXT NOT NULL CHECK (rule_category IN (
                          'liaison', 'elision', 'final_devoicing', 'ich_ach_allophony',
                          'gemination', 'raddoppiamento', 'trill_context',
                          'seseo_distincion', 'lenition', 'vowel_length',
                          'schwa_reduction', 'glottal_onset', 'rhoticity'
                      )),
    priority          INTEGER NOT NULL DEFAULT 100,
    left_context_regex TEXT NOT NULL DEFAULT '',
    target_pattern    TEXT NOT NULL,
    right_context_regex TEXT NOT NULL DEFAULT '',
    replacement_ipa   TEXT NOT NULL,
    obligatory_level  TEXT NOT NULL CHECK (obligatory_level IN ('mandatory', 'optional', 'forbidden')),
    example_ortho     TEXT NOT NULL,
    example_ipa       TEXT NOT NULL,
    pedagogical_note  TEXT NOT NULL
);

-- ~72-Phoneme EFIGS IPA Union aligned directly to Core ML int8 CTC model logit indices (1..72; 0 = <blank>)
CREATE TABLE phoneme_inventory (
    phoneme_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    ipa_symbol        TEXT NOT NULL UNIQUE,
    ctc_token_index   INTEGER NOT NULL UNIQUE CHECK (ctc_token_index BETWEEN 1 AND 72),
    phoneme_class     TEXT NOT NULL CHECK (phoneme_class IN (
                          'vowel_front_unrounded', 'vowel_front_rounded',
                          'vowel_central', 'vowel_back', 'vowel_nasal',
                          'plosive', 'nasal', 'fricative', 'affricate',
                          'liquid_rhotic', 'glide', 'geminate_prototype'
                      )),
    articulatory_json TEXT NOT NULL,              -- JSON: place, manner, voicing, rounding, length, nasal
    languages_csv     TEXT NOT NULL,              -- e.g. 'en,fr,it,de,es'
    requires_duration_check INTEGER NOT NULL DEFAULT 0 CHECK (requires_duration_check IN (0, 1)),
    requires_stress_check   INTEGER NOT NULL DEFAULT 0 CHECK (requires_stress_check IN (0, 1)),
    mouth_cue_slug    TEXT NOT NULL               -- visual articulatory diagram reference
);

-- Directional L1 -> L2 pronunciation confusion matrix covering all 20 EFIGS pairs (5 x 4)
CREATE TABLE l1_l2_phoneme_confusions (
    confusion_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    l1_lang           TEXT NOT NULL REFERENCES languages(lang_code),
    l2_lang           TEXT NOT NULL REFERENCES languages(lang_code),
    target_phoneme_id INTEGER NOT NULL REFERENCES phoneme_inventory(phoneme_id),
    confused_phoneme_id INTEGER NOT NULL REFERENCES phoneme_inventory(phoneme_id),
    severity          TEXT NOT NULL CHECK (severity IN ('critical', 'high', 'medium')),
    error_mechanism   TEXT NOT NULL CHECK (error_mechanism IN (
                          'substitution', 'duration_collapse', 'devoicing_transfer',
                          'nasal_denasalization', 'stress_shift', 'h_dropping',
                          'rhotic_transfer', 'allophone_merge', 'voicing_confusion'
                      )),
    minimal_pair_example TEXT NOT NULL,           -- e.g. 'tu /ty/ vs tout /tu/'
    articulatory_tip  TEXT NOT NULL,
    gop_penalty_weight REAL NOT NULL DEFAULT 1.25,
    min_duration_ratio REAL,                      -- e.g. 1.65 for IT geminate C/V or DE long/short vowel
    CHECK (l1_lang <> l2_lang),
    UNIQUE (l1_lang, l2_lang, target_phoneme_id, confused_phoneme_id)
);

-- ============================================================================
-- 3. CURRICULUM & VISUAL MILESTONE ROLEPLAY GRAPH
-- ============================================================================

CREATE TABLE units (
    unit_id           TEXT PRIMARY KEY,           -- e.g. 'unit_1', 'unit_2', 'unit_3', 'unit_4'
    unit_number       INTEGER NOT NULL UNIQUE,
    cefr_level        TEXT NOT NULL CHECK (cefr_level IN ('A1', 'A2', 'B1', 'B2')),
    theme_slug        TEXT NOT NULL UNIQUE,
    title_en          TEXT NOT NULL,
    communicative_goal TEXT NOT NULL,
    shared_scene_tag  TEXT NOT NULL
);

CREATE TABLE skill_nodes (
    skill_id          TEXT PRIMARY KEY,           -- e.g. 'sk_u1_gender_articles', 'sk_de_u3_wechselpraep'
    lang_code         TEXT REFERENCES languages(lang_code), -- NULL = shared cross-EFIGS skill
    unit_id           TEXT NOT NULL REFERENCES units(unit_id) ON DELETE CASCADE,
    node_category     TEXT NOT NULL CHECK (node_category IN ('lexical_cluster', 'morphosyntax', 'phoneme', 'pragmatics')),
    skill_code        TEXT NOT NULL UNIQUE,
    display_name      TEXT NOT NULL,
    cefr_level        TEXT NOT NULL CHECK (cefr_level IN ('A1', 'A2', 'B1', 'B2')),
    contrast_axis     TEXT,                       -- maps directly to scene_minimal_pair_edges.contrast_axis
    grammar_spec_json TEXT NOT NULL DEFAULT '{}',
    mastery_threshold REAL NOT NULL DEFAULT 0.85
);

CREATE TABLE skill_prerequisites (
    skill_id          TEXT NOT NULL REFERENCES skill_nodes(skill_id) ON DELETE CASCADE,
    prerequisite_skill_id TEXT NOT NULL REFERENCES skill_nodes(skill_id) ON DELETE CASCADE,
    min_stability_days REAL NOT NULL DEFAULT 2.0,
    PRIMARY KEY (skill_id, prerequisite_skill_id),
    CHECK (skill_id <> prerequisite_skill_id)
);

CREATE TABLE lessons (
    lesson_id         TEXT PRIMARY KEY,           -- e.g. 'les_u1_01_core'
    unit_id           TEXT NOT NULL REFERENCES units(unit_id) ON DELETE CASCADE,
    lesson_order      INTEGER NOT NULL,
    lesson_type       TEXT NOT NULL CHECK (lesson_type IN (
                          'core_immersion', 'grammar_contrast', 'pronunciation_studio',
                          'camera_challenge', 'review_sprint', 'milestone_roleplay'
                      )),
    title_en          TEXT NOT NULL,
    contrast_axis     TEXT,
    target_skill_id   TEXT NOT NULL REFERENCES skill_nodes(skill_id),
    estimated_minutes INTEGER NOT NULL DEFAULT 6,
    UNIQUE (unit_id, lesson_order)
);

CREATE TABLE curated_drills (
    drill_id          TEXT PRIMARY KEY,
    lesson_id         TEXT NOT NULL REFERENCES lessons(lesson_id) ON DELETE CASCADE,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    drill_order       INTEGER NOT NULL,
    drill_format      TEXT NOT NULL CHECK (drill_format IN (
                          'grid_2x2', 'audio_match', 'speak_repeat',
                          'contrast_repair', 'shadow_prosody'
                      )),
    target_skill_id   TEXT NOT NULL REFERENCES skill_nodes(skill_id),
    prompt_scene_id   TEXT NOT NULL REFERENCES scene_assets(scene_id),
    grid_scene_ids_json TEXT NOT NULL,            -- JSON array of 2 or 4 scene_ids
    target_sentence   TEXT NOT NULL,
    target_ipa        TEXT NOT NULL,
    target_lemma_ids_json TEXT NOT NULL,          -- JSON array of verified lemma_ids
    distractor_sentences_json TEXT NOT NULL DEFAULT '[]',
    tts_voice_style   TEXT NOT NULL DEFAULT 'natural_clear',
    is_fallback_safe  INTEGER NOT NULL DEFAULT 1 CHECK (is_fallback_safe IN (0, 1)),
    UNIQUE (lesson_id, lang_code, drill_order)
);

CREATE TABLE milestone_scenarios (
    scenario_id       TEXT PRIMARY KEY,           -- e.g. 'ms_u4_cafe_fr'
    unit_id           TEXT NOT NULL REFERENCES units(unit_id) ON DELETE CASCADE,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    title             TEXT NOT NULL,
    setting_scene_id  TEXT NOT NULL REFERENCES scene_assets(scene_id),
    persona_name      TEXT NOT NULL,
    persona_role      TEXT NOT NULL,
    objective_summary TEXT NOT NULL,
    allowed_skill_ids_json TEXT NOT NULL,
    max_turns         INTEGER NOT NULL DEFAULT 6,
    opening_frame_id  TEXT                        -- logical start frame (linked after frames insert)
);

CREATE TABLE milestone_frames (
    frame_id          TEXT PRIMARY KEY,           -- e.g. 'mf_u4_cafe_fr_01'
    scenario_id       TEXT NOT NULL REFERENCES milestone_scenarios(scenario_id) ON DELETE CASCADE,
    frame_order       INTEGER NOT NULL,
    scene_id          TEXT NOT NULL REFERENCES scene_assets(scene_id),
    speaker_role      TEXT NOT NULL CHECK (speaker_role IN ('tutor', 'learner', 'narrator')),
    prompt_text       TEXT NOT NULL,
    prompt_ipa        TEXT NOT NULL,
    expected_intents_json TEXT NOT NULL DEFAULT '[]',
    required_lemma_ids_json TEXT NOT NULL DEFAULT '[]',
    recast_templates_json TEXT NOT NULL DEFAULT '[]',
    next_frame_id_success TEXT REFERENCES milestone_frames(frame_id),
    next_frame_id_repair  TEXT REFERENCES milestone_frames(frame_id),
    is_terminal       INTEGER NOT NULL DEFAULT 0 CHECK (is_terminal IN (0, 1)),
    UNIQUE (scenario_id, frame_order)
);

-- ============================================================================
-- 4. MULTI-DIMENSIONAL FSRS LEARNER STATE & CAMERA IMMERSION
-- ============================================================================

CREATE TABLE learner_profiles (
    learner_id        TEXT PRIMARY KEY,
    display_name      TEXT NOT NULL,
    l1_lang           TEXT NOT NULL REFERENCES languages(lang_code),
    active_l2_lang    TEXT NOT NULL REFERENCES languages(lang_code),
    active_dialect    TEXT NOT NULL,
    current_cefr      TEXT NOT NULL DEFAULT 'A1' CHECK (current_cefr IN ('A1', 'A2', 'B1', 'B2')),
    daily_goal_minutes INTEGER NOT NULL DEFAULT 15,
    created_at        TEXT NOT NULL,              -- ISO-8601 UTC
    updated_at        TEXT NOT NULL,
    CHECK (l1_lang <> active_l2_lang)
);

-- Unified FSRS-5 card store tracking Lexical, Morphosyntax, and Phoneme mastery independently
CREATE TABLE fsrs_cards (
    card_id           INTEGER PRIMARY KEY AUTOINCREMENT,
    learner_id        TEXT NOT NULL REFERENCES learner_profiles(learner_id) ON DELETE CASCADE,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    node_type         TEXT NOT NULL CHECK (node_type IN ('lexical', 'morphosyntax', 'phoneme')),
    lemma_id          INTEGER REFERENCES lexicon_lemmas(lemma_id) ON DELETE CASCADE,
    skill_id          TEXT REFERENCES skill_nodes(skill_id) ON DELETE CASCADE,
    phoneme_id        INTEGER REFERENCES phoneme_inventory(phoneme_id) ON DELETE CASCADE,
    state             INTEGER NOT NULL DEFAULT 0 CHECK (state IN (0, 1, 2, 3)), -- 0=New, 1=Learning, 2=Review, 3=Relearning
    stability         REAL NOT NULL DEFAULT 0.0 CHECK (stability >= 0.0),      -- days until R=90%
    difficulty        REAL NOT NULL DEFAULT 5.0 CHECK (difficulty BETWEEN 1.0 AND 10.0),
    elapsed_days      REAL NOT NULL DEFAULT 0.0,
    scheduled_days    REAL NOT NULL DEFAULT 0.0,
    reps              INTEGER NOT NULL DEFAULT 0,
    lapses            INTEGER NOT NULL DEFAULT 0,
    last_review_at    TEXT,                       -- ISO-8601 UTC
    due_at            TEXT NOT NULL,              -- ISO-8601 UTC
    created_at        TEXT NOT NULL,
    -- Enforce strict XOR target node linkage
    CHECK (
        (node_type = 'lexical'      AND lemma_id IS NOT NULL AND skill_id IS NULL     AND phoneme_id IS NULL) OR
        (node_type = 'morphosyntax' AND lemma_id IS NULL     AND skill_id IS NOT NULL AND phoneme_id IS NULL) OR
        (node_type = 'phoneme'      AND lemma_id IS NULL     AND skill_id IS NULL     AND phoneme_id IS NOT NULL)
    ),
    UNIQUE (learner_id, lang_code, node_type, lemma_id, skill_id, phoneme_id)
);

CREATE TABLE review_log (
    review_id         INTEGER PRIMARY KEY AUTOINCREMENT,
    card_id           INTEGER NOT NULL REFERENCES fsrs_cards(card_id) ON DELETE CASCADE,
    learner_id        TEXT NOT NULL REFERENCES learner_profiles(learner_id) ON DELETE CASCADE,
    rating            INTEGER NOT NULL CHECK (rating IN (1, 2, 3, 4)), -- 1=Again, 2=Hard, 3=Good, 4=Easy
    response_ms       INTEGER NOT NULL CHECK (response_ms >= 0),
    drill_id          TEXT REFERENCES curated_drills(drill_id),
    modality          TEXT NOT NULL CHECK (modality IN ('visual_tap', 'speech_repeat', 'roleplay_turn', 'camera_scan', 'audio_match')),
    stability_before  REAL NOT NULL,
    stability_after   REAL NOT NULL,
    difficulty_before REAL NOT NULL,
    difficulty_after  REAL NOT NULL,
    elapsed_days      REAL NOT NULL,
    scheduled_days    REAL NOT NULL,
    reviewed_at       TEXT NOT NULL
);

CREATE TABLE pronunciation_history (
    eval_id           INTEGER PRIMARY KEY AUTOINCREMENT,
    learner_id        TEXT NOT NULL REFERENCES learner_profiles(learner_id) ON DELETE CASCADE,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    dialect_code      TEXT NOT NULL,
    drill_id          TEXT REFERENCES curated_drills(drill_id),
    target_sentence   TEXT NOT NULL,
    recognized_transcript TEXT NOT NULL,
    overall_gop_score REAL NOT NULL CHECK (overall_gop_score BETWEEN 0.0 AND 100.0),
    duration_score    REAL CHECK (duration_score BETWEEN 0.0 AND 100.0),
    stress_score      REAL CHECK (stress_score BETWEEN 0.0 AND 100.0),
    weakest_phoneme_id INTEGER REFERENCES phoneme_inventory(phoneme_id),
    confused_as_phoneme_id INTEGER REFERENCES phoneme_inventory(phoneme_id),
    phoneme_scores_json TEXT NOT NULL,            -- JSON array [{ipa, gop, dur_ratio}]
    audio_duration_ms INTEGER NOT NULL,
    evaluated_at      TEXT NOT NULL
);

CREATE TABLE user_camera_scenes (
    camera_scene_id   TEXT PRIMARY KEY,
    learner_id        TEXT NOT NULL REFERENCES learner_profiles(learner_id) ON DELETE CASCADE,
    lang_code         TEXT NOT NULL REFERENCES languages(lang_code),
    local_image_path  TEXT NOT NULL,
    vision_tags_json  TEXT NOT NULL,              -- VNClassifyImageRequest + YOLOv11n labels
    spatial_relations_json TEXT NOT NULL DEFAULT '[]', -- e.g. [{"subj":"cup","rel":"on","obj":"table"}]
    dominant_colors_json TEXT NOT NULL DEFAULT '[]',
    generated_sentence TEXT NOT NULL,
    verified_lemma_ids_json TEXT NOT NULL,
    matched_bank_scene_ids_json TEXT NOT NULL,    -- 3 contrasting bank scenes for instant 2x2 drill
    is_verified       INTEGER NOT NULL DEFAULT 1 CHECK (is_verified IN (0, 1)),
    captured_at       TEXT NOT NULL
);

-- ============================================================================
-- 5. PERFORMANCE INDEXES (< 15 ms On-Device Retrieval)
-- ============================================================================

-- Minimal-pair 2x2 grid assembly & SceneGraphTool lookups
CREATE INDEX idx_scene_assets_concept_unit
    ON scene_assets (concept_key, unit_tag, is_active);

CREATE INDEX idx_scene_attr_key_val_scene
    ON scene_attributes (attribute_key, attribute_value, scene_id);

CREATE INDEX idx_edges_axis_a
    ON scene_minimal_pair_edges (contrast_axis, scene_a_id, value_a, value_b, shared_context_key);

CREATE INDEX idx_edges_axis_b
    ON scene_minimal_pair_edges (contrast_axis, scene_b_id, value_a, value_b);

CREATE INDEX idx_edges_axis_vals_weight
    ON scene_minimal_pair_edges (contrast_axis, value_a, value_b, pedagogical_weight DESC);

CREATE INDEX idx_scene_captions_lang_scene
    ON scene_captions (lang_code, scene_id, cefr_level);

-- Deterministic morphological verification (< 2 ms per candidate sentence)
CREATE INDEX idx_inflections_lang_norm
    ON inflections (lang_code, normalized_form, lemma_id);

CREATE INDEX idx_inflections_lemma_grammar
    ON inflections (lemma_id, tense_mood, person, number, grammatical_case, gender);

CREATE INDEX idx_lemmas_lang_concept
    ON lexicon_lemmas (lang_code, concept_key, cefr_level);

-- G2P rules & L1->L2 confusion lookups
CREATE INDEX idx_g2p_lang_dialect_prio
    ON g2p_ipa_rules (lang_code, dialect_code, priority ASC);

CREATE INDEX idx_confusions_pair_target
    ON l1_l2_phoneme_confusions (l1_lang, l2_lang, target_phoneme_id, severity);

-- Curriculum & Milestone navigation
CREATE INDEX idx_drills_lesson_lang_order
    ON curated_drills (lesson_id, lang_code, drill_order);

CREATE INDEX idx_milestone_frames_scenario_order
    ON milestone_frames (scenario_id, frame_order);

-- Multi-dimensional FSRS due card scheduler & pronunciation weakness tracking
CREATE INDEX idx_fsrs_due_balanced
    ON fsrs_cards (learner_id, lang_code, node_type, due_at ASC, state);

CREATE INDEX idx_fsrs_learner_lemma
    ON fsrs_cards (learner_id, lang_code, lemma_id)
    WHERE node_type = 'lexical';

CREATE INDEX idx_pron_history_learner_weakness
    ON pronunciation_history (learner_id, lang_code, weakest_phoneme_id, evaluated_at DESC);

CREATE INDEX idx_review_log_card_time
    ON review_log (card_id, reviewed_at DESC);

-- ============================================================================
-- 6. FTS5 VIRTUAL TABLES & SYNC TRIGGERS (Fast Tool Keyword Grounding)
-- ============================================================================

-- Full-text index over shared visual scenes for FoundationModels SceneGraphTool
CREATE VIRTUAL TABLE scene_assets_fts USING fts5(
    scene_id UNINDEXED,
    concept_key,
    semantic_summary,
    unit_tag,
    content='scene_assets',
    content_rowid='rowid',
    tokenize='porter unicode61'
);

CREATE TRIGGER trg_scene_assets_ai AFTER INSERT ON scene_assets BEGIN
    INSERT INTO scene_assets_fts(rowid, scene_id, concept_key, semantic_summary, unit_tag)
    VALUES (new.rowid, new.scene_id, new.concept_key, new.semantic_summary, new.unit_tag);
END;

CREATE TRIGGER trg_scene_assets_ad AFTER DELETE ON scene_assets BEGIN
    INSERT INTO scene_assets_fts(scene_assets_fts, rowid, scene_id, concept_key, semantic_summary, unit_tag)
    VALUES ('delete', old.rowid, old.scene_id, old.concept_key, old.semantic_summary, old.unit_tag);
END;

CREATE TRIGGER trg_scene_assets_au AFTER UPDATE ON scene_assets BEGIN
    INSERT INTO scene_assets_fts(scene_assets_fts, rowid, scene_id, concept_key, semantic_summary, unit_tag)
    VALUES ('delete', old.rowid, old.scene_id, old.concept_key, old.semantic_summary, old.unit_tag);
    INSERT INTO scene_assets_fts(rowid, scene_id, concept_key, semantic_summary, unit_tag)
    VALUES (new.rowid, new.scene_id, new.concept_key, new.semantic_summary, new.unit_tag);
END;

-- Full-text index over EFIGS lexicon lemmas for LexiconTool & Camera Vision tag grounding
CREATE VIRTUAL TABLE lexicon_fts USING fts5(
    lemma_id UNINDEXED,
    lang_code UNINDEXED,
    lemma,
    concept_key,
    pos UNINDEXED,
    content='lexicon_lemmas',
    content_rowid='lemma_id',
    tokenize='unicode61 remove_diacritics 2'
);

CREATE TRIGGER trg_lexicon_ai AFTER INSERT ON lexicon_lemmas BEGIN
    INSERT INTO lexicon_fts(rowid, lemma_id, lang_code, lemma, concept_key, pos)
    VALUES (new.lemma_id, new.lemma_id, new.lang_code, new.lemma, new.concept_key, new.pos);
END;

CREATE TRIGGER trg_lexicon_ad AFTER DELETE ON lexicon_lemmas BEGIN
    INSERT INTO lexicon_fts(lexicon_fts, rowid, lemma_id, lang_code, lemma, concept_key, pos)
    VALUES ('delete', old.lemma_id, old.lemma_id, old.lang_code, old.lemma, old.concept_key, old.pos);
END;

CREATE TRIGGER trg_lexicon_au AFTER UPDATE ON lexicon_lemmas BEGIN
    INSERT INTO lexicon_fts(lexicon_fts, rowid, lemma_id, lang_code, lemma, concept_key, pos)
    VALUES ('delete', old.lemma_id, old.lemma_id, old.lang_code, old.lemma, old.concept_key, old.pos);
    INSERT INTO lexicon_fts(rowid, lemma_id, lang_code, lemma, concept_key, pos)
    VALUES (new.lemma_id, new.lemma_id, new.lang_code, new.lemma, new.concept_key, new.pos);
END;
