-- ============================================================================
-- Verba — EFIGS Sample Seed Data (FR, IT, ES, EN, DE)
-- Verified linguistic kernel, 20 shared minimal-pair scenes, 72-phoneme union,
-- all 20 directional L1->L2 confusion pairs, Unit 1-4 skeleton,
-- complete Unit 4 Café Milestone frame set, and multi-dimensional FSRS state.
-- ============================================================================

PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

-- ============================================================================
-- 0. LANGUAGES (EFIGS: 5 Languages = 20 Bidirectional Pairs)
-- ============================================================================

INSERT INTO languages (
    lang_code, name_en, native_name, default_dialect, supported_dialects_json,
    has_grammatical_gender, gender_count, case_count, is_pro_drop,
    has_liaison, has_geminates, has_vowel_length, has_final_devoicing
) VALUES
    ('en', 'English', 'English',  'en-US', '["en-US","en-GB"]', 0, 0, 1, 0, 0, 0, 1, 0),
    ('fr', 'French',  'Français', 'fr-FR', '["fr-FR","fr-CA"]', 1, 2, 1, 0, 1, 0, 0, 0),
    ('it', 'Italian', 'Italiano', 'it-IT', '["it-IT"]',         1, 2, 1, 1, 0, 1, 0, 0),
    ('de', 'German',  'Deutsch',  'de-DE', '["de-DE","de-AT"]', 1, 3, 4, 0, 0, 0, 1, 1),
    ('es', 'Spanish', 'Español',  'es-ES', '["es-ES","es-MX"]', 1, 2, 1, 1, 0, 0, 0, 0);

-- ============================================================================
-- 1. SHARED EFIGS VISUAL SCENE BANK (20 Minimal-Pair Scenes across Units 1-4)
-- ============================================================================

INSERT INTO scene_assets (scene_id, asset_path, concept_key, semantic_summary, unit_tag, cefr_min, cultural_lang, dominant_colors_json) VALUES
    -- Unit 1: People, Actions, Gender, Number (including DE neuter 'child/bread')
    ('scn_u1_man_eat_apple',        'scenes/u1/man_eat_apple.avif',        'eat_apple',    'One man eating a red apple outdoors',                       'u1', 'A1', NULL, '["#C62828","#2E7D32"]'),
    ('scn_u1_woman_eat_apple',      'scenes/u1/woman_eat_apple.avif',      'eat_apple',    'One woman eating a red apple outdoors',                     'u1', 'A1', NULL, '["#C62828","#1565C0"]'),
    ('scn_u1_men_eat_apples',       'scenes/u1/men_eat_apples.avif',       'eat_apple',    'Two men eating red apples outdoors',                        'u1', 'A1', NULL, '["#C62828","#37474F"]'),
    ('scn_u1_women_eat_apples',     'scenes/u1/women_eat_apples.avif',     'eat_apple',    'Two women eating red apples outdoors',                      'u1', 'A1', NULL, '["#C62828","#6A1B9A"]'),
    ('scn_u1_man_drink_water',      'scenes/u1/man_drink_water.avif',      'drink_water',  'One man drinking cold water from a glass',                  'u1', 'A1', NULL, '["#0288D1","#ECEFF1"]'),
    ('scn_u1_woman_drink_water',    'scenes/u1/woman_drink_water.avif',    'drink_water',  'One woman drinking cold water from a glass',                'u1', 'A1', NULL, '["#0288D1","#F5F5F5"]'),
    ('scn_u1_child_eat_bread',      'scenes/u1/child_eat_bread.avif',      'eat_bread',    'One child eating fresh bread at a picnic table',            'u1', 'A1', NULL, '["#D7A86E","#4CAF50"]'),
    ('scn_u1_children_drink_water', 'scenes/u1/children_drink_water.avif', 'drink_water',  'Two children drinking water in a sunny park',               'u1', 'A1', NULL, '["#039BE5","#81C784"]'),
    -- Unit 2: Objects, Colors, Grammatical Gender & Polarity
    ('scn_u2_apple_red',            'scenes/u2/apple_red.avif',            'apple_color',  'One red apple resting on a wooden table',                   'u2', 'A1', NULL, '["#D32F2F","#8D6E63"]'),
    ('scn_u2_apple_green',          'scenes/u2/apple_green.avif',          'apple_color',  'One green apple resting on a wooden table',                 'u2', 'A1', NULL, '["#388E3C","#8D6E63"]'),
    ('scn_u2_book_white',           'scenes/u2/book_white.avif',           'white_object', 'One white book on a cafe table',                            'u2', 'A1', NULL, '["#FAFAFA","#6D4C41"]'),
    ('scn_u2_cup_white',            'scenes/u2/cup_white.avif',            'white_object', 'One white cup on a cafe table',                             'u2', 'A1', NULL, '["#FAFAFA","#5D4037"]'),
    ('scn_u2_man_no_drink',         'scenes/u2/man_no_drink.avif',         'drink_water',  'One man pushing away a glass of water, not drinking',       'u2', 'A1', NULL, '["#78909C","#CFD8DC"]'),
    -- Unit 3: Space, Prepositions & German Motion-vs-Static (Wechselpräpositionen)
    ('scn_u3_woman_walk_into_park', 'scenes/u3/woman_walk_into_park.avif', 'park_motion',  'Woman stepping through the gate into the park (directional)','u3', 'A2', NULL, '["#2E7D32","#8D6E63"]'),
    ('scn_u3_woman_walk_in_park',   'scenes/u3/woman_walk_in_park.avif',   'park_motion',  'Woman walking along a path inside the park (static)',       'u3', 'A2', NULL, '["#388E3C","#AED581"]'),
    ('scn_u3_man_put_book_on_table','scenes/u3/man_put_book_on_table.avif','table_motion', 'Man placing a book onto a wooden table (directional)',      'u3', 'A2', NULL, '["#5D4037","#1E88E5"]'),
    ('scn_u3_book_on_table',        'scenes/u3/book_on_table.avif',        'table_motion', 'Book lying flat on top of a wooden table (static)',         'u3', 'A2', NULL, '["#5D4037","#1E88E5"]'),
    ('scn_u3_cat_under_table',      'scenes/u3/cat_under_table.avif',      'table_space',  'Cat sleeping under a wooden table (static)',                'u3', 'A2', NULL, '["#5D4037","#FFB74D"]'),
    -- Unit 4: Tense Cues & Café Ordering Milestone Sequence
    ('scn_u4_woman_future_coffee',  'scenes/u4/woman_future_coffee.avif',  'drink_coffee', 'Woman reaching for a full steaming cup of coffee (future)', 'u4', 'A2', NULL, '["#4E342E","#FFF8E1"]'),
    ('scn_u4_woman_present_coffee', 'scenes/u4/woman_present_coffee.avif', 'drink_coffee', 'Woman sipping hot coffee at a cafe table (present)',        'u4', 'A2', NULL, '["#4E342E","#FFE0B2"]'),
    ('scn_u4_woman_past_coffee',    'scenes/u4/woman_past_coffee.avif',    'drink_coffee', 'Woman smiling beside an empty coffee cup and spoon (past)', 'u4', 'A2', NULL, '["#6D4C41","#EFEBE9"]'),
    ('scn_u4_cafe_enter_greet',     'scenes/u4/cafe_enter_greet.avif',     'cafe_order',   'Customer entering a bright cafe greeted by smiling barista','u4', 'A2', NULL, '["#8D6E63","#FFF3E0"]'),
    ('scn_u4_cafe_order_drink',     'scenes/u4/cafe_order_drink.avif',     'cafe_order',   'Barista gesturing toward espresso and croissants at counter','u4','A2', NULL, '["#5D4037","#FFCC80"]'),
    ('scn_u4_cafe_pay_bill',        'scenes/u4/cafe_pay_bill.avif',        'cafe_pay',     'Customer paying the cafe bill with card and thanking staff','u4', 'A2', NULL, '["#455A64","#ECEFF1"]');

-- Structured semantic attributes per scene
INSERT INTO scene_attributes (scene_id, attribute_key, attribute_value) VALUES
    ('scn_u1_man_eat_apple',        'actor_gender', 'm'),
    ('scn_u1_man_eat_apple',        'actor_number', 'sg'),
    ('scn_u1_man_eat_apple',        'action',       'eat'),
    ('scn_u1_man_eat_apple',        'object_concept','apple'),
    ('scn_u1_man_eat_apple',        'object_color', 'red'),
    ('scn_u1_man_eat_apple',        'polarity',     'affirmative'),
    ('scn_u1_woman_eat_apple',      'actor_gender', 'f'),
    ('scn_u1_woman_eat_apple',      'actor_number', 'sg'),
    ('scn_u1_woman_eat_apple',      'action',       'eat'),
    ('scn_u1_woman_eat_apple',      'object_concept','apple'),
    ('scn_u1_woman_eat_apple',      'object_color', 'red'),
    ('scn_u1_men_eat_apples',       'actor_gender', 'm'),
    ('scn_u1_men_eat_apples',       'actor_number', 'pl'),
    ('scn_u1_men_eat_apples',       'action',       'eat'),
    ('scn_u1_men_eat_apples',       'object_concept','apple'),
    ('scn_u1_women_eat_apples',     'actor_gender', 'f'),
    ('scn_u1_women_eat_apples',     'actor_number', 'pl'),
    ('scn_u1_women_eat_apples',     'action',       'eat'),
    ('scn_u1_women_eat_apples',     'object_concept','apple'),
    ('scn_u1_man_drink_water',      'actor_gender', 'm'),
    ('scn_u1_man_drink_water',      'actor_number', 'sg'),
    ('scn_u1_man_drink_water',      'action',       'drink'),
    ('scn_u1_man_drink_water',      'object_concept','water'),
    ('scn_u1_man_drink_water',      'polarity',     'affirmative'),
    ('scn_u1_woman_drink_water',    'actor_gender', 'f'),
    ('scn_u1_woman_drink_water',    'actor_number', 'sg'),
    ('scn_u1_woman_drink_water',    'action',       'drink'),
    ('scn_u1_woman_drink_water',    'object_concept','water'),
    ('scn_u1_child_eat_bread',      'actor_gender', 'n'),
    ('scn_u1_child_eat_bread',      'actor_number', 'sg'),
    ('scn_u1_child_eat_bread',      'action',       'eat'),
    ('scn_u1_child_eat_bread',      'object_concept','bread'),
    ('scn_u1_children_drink_water', 'actor_gender', 'n'),
    ('scn_u1_children_drink_water', 'actor_number', 'pl'),
    ('scn_u1_children_drink_water', 'action',       'drink'),
    ('scn_u1_children_drink_water', 'object_concept','water'),
    ('scn_u2_apple_red',            'object_concept','apple'),
    ('scn_u2_apple_red',            'object_color', 'red'),
    ('scn_u2_apple_green',          'object_concept','apple'),
    ('scn_u2_apple_green',          'object_color', 'green'),
    ('scn_u2_book_white',           'object_concept','book'),
    ('scn_u2_book_white',           'object_color', 'white'),
    ('scn_u2_cup_white',            'object_concept','cup'),
    ('scn_u2_cup_white',            'object_color', 'white'),
    ('scn_u2_man_no_drink',         'actor_gender', 'm'),
    ('scn_u2_man_no_drink',         'action',       'drink'),
    ('scn_u2_man_no_drink',         'polarity',     'negative'),
    ('scn_u3_woman_walk_into_park', 'actor_gender', 'f'),
    ('scn_u3_woman_walk_into_park', 'action',       'walk'),
    ('scn_u3_woman_walk_into_park', 'preposition',  'in'),
    ('scn_u3_woman_walk_into_park', 'motion_type',  'directional'),
    ('scn_u3_woman_walk_into_park', 'setting',      'park'),
    ('scn_u3_woman_walk_in_park',   'actor_gender', 'f'),
    ('scn_u3_woman_walk_in_park',   'action',       'walk'),
    ('scn_u3_woman_walk_in_park',   'preposition',  'in'),
    ('scn_u3_woman_walk_in_park',   'motion_type',  'static'),
    ('scn_u3_woman_walk_in_park',   'setting',      'park'),
    ('scn_u3_man_put_book_on_table','action',       'put'),
    ('scn_u3_man_put_book_on_table','preposition',  'on'),
    ('scn_u3_man_put_book_on_table','motion_type',  'directional'),
    ('scn_u3_man_put_book_on_table','object_concept','book'),
    ('scn_u3_man_put_book_on_table','setting',      'table'),
    ('scn_u3_book_on_table',        'action',       'rest'),
    ('scn_u3_book_on_table',        'preposition',  'on'),
    ('scn_u3_book_on_table',        'motion_type',  'static'),
    ('scn_u3_book_on_table',        'object_concept','book'),
    ('scn_u3_book_on_table',        'setting',      'table'),
    ('scn_u3_cat_under_table',      'preposition',  'under'),
    ('scn_u3_cat_under_table',      'motion_type',  'static'),
    ('scn_u3_cat_under_table',      'setting',      'table'),
    ('scn_u4_woman_future_coffee',  'action',       'drink'),
    ('scn_u4_woman_future_coffee',  'object_concept','coffee'),
    ('scn_u4_woman_future_coffee',  'tense_cue',    'future'),
    ('scn_u4_woman_future_coffee',  'setting',      'cafe'),
    ('scn_u4_woman_present_coffee', 'action',       'drink'),
    ('scn_u4_woman_present_coffee', 'object_concept','coffee'),
    ('scn_u4_woman_present_coffee', 'tense_cue',    'present'),
    ('scn_u4_woman_present_coffee', 'setting',      'cafe'),
    ('scn_u4_woman_past_coffee',    'action',       'drink'),
    ('scn_u4_woman_past_coffee',    'object_concept','coffee'),
    ('scn_u4_woman_past_coffee',    'tense_cue',    'past'),
    ('scn_u4_woman_past_coffee',    'setting',      'cafe'),
    ('scn_u4_cafe_enter_greet',     'setting',      'cafe'),
    ('scn_u4_cafe_enter_greet',     'register',     'polite'),
    ('scn_u4_cafe_order_drink',     'setting',      'cafe'),
    ('scn_u4_cafe_order_drink',     'register',     'polite'),
    ('scn_u4_cafe_pay_bill',        'setting',      'cafe'),
    ('scn_u4_cafe_pay_bill',        'register',     'polite');

-- Controlled Minimal-Pair Edges (enabling exact 4-cycle & parallel 2x2 grids)
INSERT INTO scene_minimal_pair_edges (
    scene_a_id, scene_b_id, contrast_axis, shared_context_key, value_a, value_b, applicable_langs, pedagogical_weight
) VALUES
    -- Quad 1: Gender (m vs f) x Number (sg vs pl) on 'eat_apple'
    ('scn_u1_man_eat_apple',        'scn_u1_woman_eat_apple',      'gender',       'eat_apple_sg',    'm',           'f',       'en,fr,it,de,es', 1.5),
    ('scn_u1_men_eat_apples',       'scn_u1_women_eat_apples',     'gender',       'eat_apple_pl',    'm',           'f',       'en,fr,it,de,es', 1.4),
    ('scn_u1_man_eat_apple',        'scn_u1_men_eat_apples',       'number',       'man_eat_apple',   'sg',          'pl',      'en,fr,it,de,es', 1.5),
    ('scn_u1_woman_eat_apple',      'scn_u1_women_eat_apples',     'number',       'woman_eat_apple', 'sg',          'pl',      'en,fr,it,de,es', 1.4),
    -- Quad 2: Action (eat vs drink) x Gender (m vs f)
    ('scn_u1_man_eat_apple',        'scn_u1_man_drink_water',      'action',       'man_consume_sg',  'eat',         'drink',   'en,fr,it,de,es', 1.4),
    ('scn_u1_woman_eat_apple',      'scn_u1_woman_drink_water',    'action',       'woman_consume_sg','eat',         'drink',   'en,fr,it,de,es', 1.4),
    ('scn_u1_man_drink_water',      'scn_u1_woman_drink_water',    'gender',       'drink_water_sg',  'm',           'f',       'en,fr,it,de,es', 1.3),
    -- Neuter vs Masculine / Plural (high value for German 'das Kind')
    ('scn_u1_man_eat_apple',        'scn_u1_child_eat_bread',      'gender',       'eat_food_sg',     'm',           'n',       'de,en,fr,it,es', 1.2),
    ('scn_u1_child_eat_bread',      'scn_u1_children_drink_water', 'number',       'child_park',      'sg',          'pl',      'en,fr,it,de,es', 1.1),
    -- Unit 2: Color, Adjective Gender Agreement & Polarity
    ('scn_u2_apple_red',            'scn_u2_apple_green',          'object_color', 'apple_on_table',  'red',         'green',   'en,fr,it,de,es', 1.3),
    ('scn_u2_book_white',           'scn_u2_cup_white',            'adjective_agreement', 'white_on_cafe_table', 'm_or_n', 'f', 'fr,it,de,es',    1.5),
    ('scn_u1_man_drink_water',      'scn_u2_man_no_drink',         'polarity',     'man_drink_water', 'affirmative', 'negative','en,fr,it,de,es', 1.4),
    -- Unit 3: Motion vs Static (German Wechselpräpositionen: Accusative vs Dative!)
    ('scn_u3_woman_walk_into_park', 'scn_u3_woman_walk_in_park',   'case_motion',  'woman_park_in',   'directional', 'static',  'de,en,fr,it,es', 1.6),
    ('scn_u3_man_put_book_on_table','scn_u3_book_on_table',        'case_motion',  'book_table_on',   'directional', 'static',  'de,en,fr,it,es', 1.5),
    ('scn_u3_book_on_table',        'scn_u3_cat_under_table',      'preposition',  'table_static',    'on',          'under',   'en,fr,it,de,es', 1.3),
    -- Unit 4: Tense Cues (Future vs Present vs Past)
    ('scn_u4_woman_future_coffee',  'scn_u4_woman_present_coffee', 'tense_cue',    'woman_coffee',    'future',      'present', 'en,fr,it,de,es', 1.4),
    ('scn_u4_woman_present_coffee', 'scn_u4_woman_past_coffee',    'tense_cue',    'woman_coffee',    'present',     'past',    'en,fr,it,de,es', 1.5);

-- ============================================================================
-- 2. 72-PHONEME EFIGS IPA UNION (CTC Token Indices 1..72; 0 = <blank>)
-- ============================================================================

INSERT INTO phoneme_inventory (
    phoneme_id, ipa_symbol, ctc_token_index, phoneme_class, articulatory_json,
    languages_csv, requires_duration_check, requires_stress_check, mouth_cue_slug
) VALUES
    -- Oral Monophthongs: Front Unrounded (1..8)
    ( 1, 'i',   1, 'vowel_front_unrounded', '{"height":"close","backness":"front","round":false,"long":false}', 'fr,it,es,de',    0, 0, 'vowel_i'),
    ( 2, 'iː',  2, 'vowel_front_unrounded', '{"height":"close","backness":"front","round":false,"long":true}',  'en,de',          1, 1, 'vowel_i_long'),
    ( 3, 'ɪ',   3, 'vowel_front_unrounded', '{"height":"near_close","backness":"front","round":false,"long":false}','en,de',      1, 1, 'vowel_ih'),
    ( 4, 'e',   4, 'vowel_front_unrounded', '{"height":"close_mid","backness":"front","round":false,"long":false}','fr,it,es',    0, 0, 'vowel_e'),
    ( 5, 'eː',  5, 'vowel_front_unrounded', '{"height":"close_mid","backness":"front","round":false,"long":true}', 'de,en',       1, 0, 'vowel_e_long'),
    ( 6, 'ɛ',   6, 'vowel_front_unrounded', '{"height":"open_mid","backness":"front","round":false,"long":false}', 'en,fr,it,de', 0, 0, 'vowel_eh'),
    ( 7, 'ɛː',  7, 'vowel_front_unrounded', '{"height":"open_mid","backness":"front","round":false,"long":true}',  'de',          1, 0, 'vowel_eh_long'),
    ( 8, 'æ',   8, 'vowel_front_unrounded', '{"height":"near_open","backness":"front","round":false,"long":false}','en',          0, 1, 'vowel_ae'),
    -- Oral Monophthongs: Front Rounded (9..14)
    ( 9, 'y',   9, 'vowel_front_rounded',   '{"height":"close","backness":"front","round":true,"long":false}',  'fr,de',          0, 0, 'vowel_y'),
    (10, 'yː', 10, 'vowel_front_rounded',   '{"height":"close","backness":"front","round":true,"long":true}',   'de',             1, 0, 'vowel_y_long'),
    (11, 'ʏ',  11, 'vowel_front_rounded',   '{"height":"near_close","backness":"front","round":true,"long":false}','de',          1, 0, 'vowel_yh'),
    (12, 'ø',  12, 'vowel_front_rounded',   '{"height":"close_mid","backness":"front","round":true,"long":false}','fr,de',        0, 0, 'vowel_oe_close'),
    (13, 'øː', 13, 'vowel_front_rounded',   '{"height":"close_mid","backness":"front","round":true,"long":true}', 'de',           1, 0, 'vowel_oe_long'),
    (14, 'œ',  14, 'vowel_front_rounded',   '{"height":"open_mid","backness":"front","round":true,"long":false}', 'fr,de',        0, 0, 'vowel_oe_open'),
    -- Oral Monophthongs: Central (15..20)
    (15, 'ə',  15, 'vowel_central',         '{"height":"mid","backness":"central","round":false,"long":false}', 'en,fr,de',       0, 1, 'vowel_schwa'),
    (16, 'ɐ',  16, 'vowel_central',         '{"height":"near_open","backness":"central","round":false,"long":false}','de',        0, 0, 'vowel_er_de'),
    (17, 'ɜː', 17, 'vowel_central',         '{"height":"open_mid","backness":"central","round":false,"long":true}','en',          1, 1, 'vowel_nurse'),
    (18, 'ʌ',  18, 'vowel_central',         '{"height":"open_mid","backness":"central","round":false,"long":false}','en',         0, 1, 'vowel_strut'),
    (19, 'a',  19, 'vowel_central',         '{"height":"open","backness":"central","round":false,"long":false}', 'fr,it,es,de',   1, 0, 'vowel_a'),
    (20, 'aː', 20, 'vowel_central',         '{"height":"open","backness":"central","round":false,"long":true}',  'de',            1, 0, 'vowel_a_long'),
    -- Oral Monophthongs: Back (21..29)
    (21, 'u',  21, 'vowel_back',            '{"height":"close","backness":"back","round":true,"long":false}',   'fr,it,es,de',    0, 0, 'vowel_u'),
    (22, 'uː', 22, 'vowel_back',            '{"height":"close","backness":"back","round":true,"long":true}',    'en,de',          1, 0, 'vowel_u_long'),
    (23, 'ʊ',  23, 'vowel_back',            '{"height":"near_close","backness":"back","round":true,"long":false}','en,de',        1, 0, 'vowel_uh'),
    (24, 'o',  24, 'vowel_back',            '{"height":"close_mid","backness":"back","round":true,"long":false}', 'fr,it,es',     0, 0, 'vowel_o'),
    (25, 'oː', 25, 'vowel_back',            '{"height":"close_mid","backness":"back","round":true,"long":true}',  'de,en',        1, 0, 'vowel_o_long'),
    (26, 'ɔ',  26, 'vowel_back',            '{"height":"open_mid","backness":"back","round":true,"long":false}',  'en,fr,it,de',  0, 0, 'vowel_aw'),
    (27, 'ɔː', 27, 'vowel_back',            '{"height":"open_mid","backness":"back","round":true,"long":true}',   'en',           1, 0, 'vowel_aw_long'),
    (28, 'ɑ',  28, 'vowel_back',            '{"height":"open","backness":"back","round":false,"long":false}',     'en,fr',        0, 0, 'vowel_ah'),
    (29, 'ɒ',  29, 'vowel_back',            '{"height":"open","backness":"back","round":true,"long":false}',      'en',           0, 0, 'vowel_lot_gb'),
    -- French Nasal Vowels (30..33)
    (30, 'ɑ̃',  30, 'vowel_nasal',           '{"height":"open","backness":"back","round":false,"nasal":true}',     'fr',           0, 0, 'nasal_an'),
    (31, 'ɛ̃',  31, 'vowel_nasal',           '{"height":"open_mid","backness":"front","round":false,"nasal":true}','fr',           0, 0, 'nasal_in'),
    (32, 'ɔ̃',  32, 'vowel_nasal',           '{"height":"open_mid","backness":"back","round":true,"nasal":true}',  'fr',           0, 0, 'nasal_on'),
    (33, 'œ̃',  33, 'vowel_nasal',           '{"height":"open_mid","backness":"front","round":true,"nasal":true}', 'fr',           0, 0, 'nasal_un'),
    -- Plosives (34..40)
    (34, 'p',  34, 'plosive',               '{"place":"bilabial","voiced":false}',                                'en,fr,it,de,es',0,0, 'stop_p'),
    (35, 'b',  35, 'plosive',               '{"place":"bilabial","voiced":true}',                                 'en,fr,it,de,es',0,0, 'stop_b'),
    (36, 't',  36, 'plosive',               '{"place":"alveolar","voiced":false}',                                'en,fr,it,de,es',0,0, 'stop_t'),
    (37, 'd',  37, 'plosive',               '{"place":"alveolar","voiced":true}',                                 'en,fr,it,de,es',0,0, 'stop_d'),
    (38, 'k',  38, 'plosive',               '{"place":"velar","voiced":false}',                                   'en,fr,it,de,es',0,0, 'stop_k'),
    (39, 'ɡ',  39, 'plosive',               '{"place":"velar","voiced":true}',                                    'en,fr,it,de,es',0,0, 'stop_g'),
    (40, 'ʔ',  40, 'plosive',               '{"place":"glottal","voiced":false}',                                 'de,en',        0, 0, 'stop_glottal'),
    -- Nasals (41..44)
    (41, 'm',  41, 'nasal',                 '{"place":"bilabial","voiced":true}',                                 'en,fr,it,de,es',0,0, 'nasal_m'),
    (42, 'n',  42, 'nasal',                 '{"place":"alveolar","voiced":true}',                                 'en,fr,it,de,es',0,0, 'nasal_n'),
    (43, 'ɲ',  43, 'nasal',                 '{"place":"palatal","voiced":true}',                                  'fr,it,es',     0, 0, 'nasal_ny'),
    (44, 'ŋ',  44, 'nasal',                 '{"place":"velar","voiced":true}',                                    'en,de,it,es',  0, 0, 'nasal_ng'),
    -- Fricatives (45..56)
    (45, 'f',  45, 'fricative',             '{"place":"labiodental","voiced":false}',                             'en,fr,it,de,es',0,0, 'fric_f'),
    (46, 'v',  46, 'fricative',             '{"place":"labiodental","voiced":true}',                              'en,fr,it,de',  0, 0, 'fric_v'),
    (47, 'θ',  47, 'fricative',             '{"place":"dental","voiced":false}',                                  'en,es',        0, 0, 'fric_th_vl'),
    (48, 'ð',  48, 'fricative',             '{"place":"dental","voiced":true}',                                   'en,es',        0, 0, 'fric_th_vd'),
    (49, 's',  49, 'fricative',             '{"place":"alveolar","voiced":false}',                                'en,fr,it,de,es',0,0, 'fric_s'),
    (50, 'z',  50, 'fricative',             '{"place":"alveolar","voiced":true}',                                 'en,fr,it,de',  0, 0, 'fric_z'),
    (51, 'ʃ',  51, 'fricative',             '{"place":"postalveolar","voiced":false}',                            'en,fr,it,de',  0, 0, 'fric_sh'),
    (52, 'ʒ',  52, 'fricative',             '{"place":"postalveolar","voiced":true}',                             'en,fr',        0, 0, 'fric_zh'),
    (53, 'ç',  53, 'fricative',             '{"place":"palatal","voiced":false}',                                 'de',           0, 0, 'fric_ich'),
    (54, 'x',  54, 'fricative',             '{"place":"velar","voiced":false}',                                   'es,de',        0, 0, 'fric_ach'),
    (55, 'ʁ',  55, 'fricative',             '{"place":"uvular","voiced":true}',                                   'fr,de',        0, 0, 'fric_uvular_r'),
    (56, 'h',  56, 'fricative',             '{"place":"glottal","voiced":false}',                                 'en,de',        0, 0, 'fric_h'),
    -- Affricates (57..61)
    (57, 'p͡f', 57, 'affricate',             '{"place":"labiodental","voiced":false}',                             'de',           0, 0, 'affr_pf'),
    (58, 't͡s', 58, 'affricate',             '{"place":"alveolar","voiced":false}',                                'de,it',        0, 0, 'affr_ts'),
    (59, 'd͡z', 59, 'affricate',             '{"place":"alveolar","voiced":true}',                                 'it',           0, 0, 'affr_dz'),
    (60, 't͡ʃ', 60, 'affricate',             '{"place":"postalveolar","voiced":false}',                            'en,it,es,de',  0, 0, 'affr_ch'),
    (61, 'd͡ʒ', 61, 'affricate',             '{"place":"postalveolar","voiced":true}',                             'en,it',        0, 0, 'affr_j'),
    -- Liquids & Rhotics (62..66)
    (62, 'l',  62, 'liquid_rhotic',         '{"place":"alveolar","manner":"lateral","voiced":true}',              'en,fr,it,de,es',0,0, 'liq_l'),
    (63, 'ʎ',  63, 'liquid_rhotic',         '{"place":"palatal","manner":"lateral","voiced":true}',               'it,es',        0, 0, 'liq_gli'),
    (64, 'ɾ',  64, 'liquid_rhotic',         '{"place":"alveolar","manner":"tap","voiced":true}',                  'es,it,en',     0, 0, 'rhotic_tap'),
    (65, 'r',  65, 'liquid_rhotic',         '{"place":"alveolar","manner":"trill","voiced":true}',                'es,it',        1, 0, 'rhotic_trill'),
    (66, 'ɹ',  66, 'liquid_rhotic',         '{"place":"postalveolar","manner":"approximant","voiced":true}',      'en',           0, 0, 'rhotic_en'),
    -- Glides (67..69)
    (67, 'j',  67, 'glide',                 '{"place":"palatal","voiced":true}',                                  'en,fr,it,de,es',0,0, 'glide_j'),
    (68, 'w',  68, 'glide',                 '{"place":"labiovelar","voiced":true}',                               'en,fr,it,es',  0, 0, 'glide_w'),
    (69, 'ɥ',  69, 'glide',                 '{"place":"labiopalatal","voiced":true}',                             'fr',           0, 0, 'glide_hui'),
    -- Canonical Italian Geminate FSRS Prototypes (70..72; paired with vDSP C/V ratio >= 1.65)
    (70, 'lː', 70, 'geminate_prototype',    '{"place":"alveolar","manner":"lateral","geminate":true}',            'it',           1, 0, 'gem_ll'),
    (71, 'tː', 71, 'geminate_prototype',    '{"place":"alveolar","manner":"plosive","geminate":true}',            'it',           1, 0, 'gem_tt'),
    (72, 'nː', 72, 'geminate_prototype',    '{"place":"alveolar","manner":"nasal","geminate":true}',              'it',           1, 0, 'gem_nn');

-- ============================================================================
-- 3. L1 -> L2 PHONEME CONFUSION MATRIX (All 20 Directional EFIGS Pairs!)
-- ============================================================================

INSERT INTO l1_l2_phoneme_confusions (
    l1_lang, l2_lang, target_phoneme_id, confused_phoneme_id, severity,
    error_mechanism, minimal_pair_example, articulatory_tip, gop_penalty_weight, min_duration_ratio
) VALUES
    -- 1. EN -> FR
    ('en', 'fr',  9, 21, 'critical', 'substitution',         'tu /ty/ vs tout /tu/',          'Keep tongue forward as for /i/, then tightly round lips.', 1.60, NULL),
    ('en', 'fr', 30, 28, 'critical', 'nasal_denasalization', 'vent /vɑ̃/ vs va /va/',          'Lower velum cleanly without closing tongue for a final /n/.', 1.50, NULL),
    ('en', 'fr', 55, 66, 'high',     'rhotic_transfer',      'rouge /ʁuʒ/ vs English /ɹ/',    'Anchor tongue tip behind lower teeth; vibrate uvula gently.', 1.35, NULL),
    -- 2. EN -> IT
    ('en', 'it', 70, 62, 'critical', 'duration_collapse',    'palla /palːa/ vs pala /pala/',  'Hold lateral contact ~1.7x longer before releasing into vowel.', 1.65, 1.65),
    ('en', 'it', 65, 66, 'high',     'rhotic_transfer',      'rosso /rosːo/ vs English /ɹ/',  'Tap/trill tongue tip against alveolar ridge; do not curl back.', 1.40, NULL),
    -- 3. EN -> ES
    ('en', 'es', 65, 64, 'critical', 'duration_collapse',    'perro /pero/ vs pero /peɾo/',   'Sustain 2-3 aerodynamic tongue-tip pulses, not a single tap.', 1.60, 1.80),
    ('en', 'es', 54, 56, 'high',     'substitution',         'rojo /roxo/ vs English /h/',    'Narrow velar passage to create crisp uvular/velar friction.', 1.30, NULL),
    -- 4. EN -> DE
    ('en', 'de', 53, 51, 'critical', 'substitution',         'ich /ɪç/ vs isch /ɪʃ/',         'Press tongue blade near hard palate like whispering "huge".', 1.60, NULL),
    ('en', 'de', 10, 22, 'critical', 'substitution',         'Tür /tyːɐ/ vs Tour /tuːɐ/',     'Hold tense front tongue /iː/ while projecting rounded lips.', 1.50, 1.50),
    ('en', 'de', 20, 19, 'high',     'duration_collapse',    'Staat /ʃtaːt/ vs Stadt /ʃtat/', 'Double vowel duration cleanly before final /t/.', 1.45, 1.60),
    -- 5. FR -> EN
    ('fr', 'en', 47, 49, 'critical', 'substitution',         'think /θɪŋk/ vs sink /sɪŋk/',   'Place tongue tip lightly between teeth; avoid /s/ hiss.', 1.60, NULL),
    ('fr', 'en',  2,  3, 'critical', 'duration_collapse',    'sheep /ʃiːp/ vs ship /ʃɪp/',    'Contrast tense long /iː/ against lax shorter /ɪ/.', 1.55, 1.45),
    ('fr', 'en', 56, 40, 'high',     'h_dropping',           'heat /hiːt/ vs eat /iːt/',      'Release an audible breathy glottal puff before the vowel.', 1.40, NULL),
    -- 6. FR -> IT
    ('fr', 'it', 70, 62, 'critical', 'duration_collapse',    'palla /palːa/ vs pala /pala/',  'Maintain double consonant hold; French lacks contrastive geminates.', 1.60, 1.65),
    ('fr', 'it', 65, 55, 'high',     'rhotic_transfer',      'rosso /rosːo/ vs French /ʁ/',   'Move articulation from uvula forward to alveolar tongue tip.', 1.40, NULL),
    -- 7. FR -> ES
    ('fr', 'es', 65, 55, 'critical', 'rhotic_transfer',      'perro /pero/ vs French /ʁ/',    'Use anterior tongue-tip trill rather than uvular friction.', 1.55, NULL),
    ('fr', 'es', 64, 55, 'high',     'rhotic_transfer',      'pero /peɾo/ vs French /ʁ/',     'Single crisp tongue-tip flap against the alveolar ridge.', 1.40, NULL),
    -- 8. FR -> DE
    ('fr', 'de', 56, 40, 'critical', 'h_dropping',           'Haus /haʊs/ vs aus /ʔaʊs/',     'Pronounce initial /h/ audibly; do not elide as French silent h.', 1.55, NULL),
    ('fr', 'de', 53, 51, 'high',     'substitution',         'ich /ɪç/ vs Tisch /tɪʃ/',       'Unround lips and flatten tongue blade for palatal /ç/.', 1.45, NULL),
    -- 9. IT -> EN
    ('it', 'en', 47, 36, 'critical', 'substitution',         'three /θɹiː/ vs tree /tɹiː/',   'Allow continuous airflow between teeth instead of stopping air.', 1.55, NULL),
    ('it', 'en',  3,  2, 'critical', 'substitution',         'ship /ʃɪp/ vs sheep /ʃiːp/',    'Relax lips and lower tongue slightly for lax short /ɪ/.', 1.50, 1.45),
    -- 10. IT -> FR
    ('it', 'fr',  9, 21, 'critical', 'substitution',         'tu /ty/ vs tout /tu/',          'Push tongue forward like Italian /i/ while keeping /u/ lips.', 1.60, NULL),
    ('it', 'fr', 30, 19, 'high',     'nasal_denasalization', 'blanc /blɑ̃/ vs bas /ba/',       'Resonate through nose without inserting an Italian /n/.', 1.45, NULL),
    -- 11. IT -> ES
    ('it', 'es', 54, 38, 'high',     'substitution',         'rojo /roxo/ vs roco /roko/',    'Maintain continuous velar friction rather than a /k/ stop.', 1.40, NULL),
    ('it', 'es', 64, 65, 'medium',   'duration_collapse',    'pero /peɾo/ vs perro /pero/',   'Keep single intervocalic r as one rapid tap.', 1.25, NULL),
    -- 12. IT -> DE
    ('it', 'de', 10, 22, 'critical', 'substitution',         'Bücher /byːçɐ/ vs Buch /buːx/', 'Front the tongue while maintaining rounded lips and length.', 1.55, 1.50),
    ('it', 'de', 53, 38, 'high',     'substitution',         'ich /ɪç/ vs ik /ɪk/',           'Release palatal friction smoothly instead of a velar stop.', 1.45, NULL),
    -- 13. DE -> EN
    ('de', 'en', 47, 49, 'critical', 'substitution',         'think /θɪŋk/ vs sink /sɪŋk/',   'Advance tongue tip to teeth edges; avoid /s/ substitution.', 1.55, NULL),
    ('de', 'en', 68, 46, 'critical', 'substitution',         'wine /waɪn/ vs vine /vaɪn/',    'Round both lips without letting upper teeth touch lower lip.', 1.55, NULL),
    ('de', 'en',  8,  6, 'high',     'substitution',         'bad /bæd/ vs bed /bɛd/',        'Drop jaw wider and flatter for open-front /æ/.', 1.40, NULL),
    -- 14. DE -> FR
    ('de', 'fr', 52, 51, 'critical', 'devoicing_transfer',   'je /ʒə/ vs chez /ʃe/',          'Engage vocal fold vibration through the entire fricative.', 1.55, NULL),
    ('de', 'fr', 30, 28, 'high',     'nasal_denasalization', 'mange /mɑ̃ʒ/ vs ma /ma/',        'Nasalize the vowel fully with no trailing /ŋ/ consonant.', 1.45, NULL),
    -- 15. DE -> IT
    ('de', 'it', 70, 62, 'critical', 'duration_collapse',    'palla /palːa/ vs pala /pala/',  'Lengthen the consonant itself rather than shortening the vowel.', 1.60, 1.65),
    ('de', 'it', 65, 55, 'high',     'rhotic_transfer',      'rosso /rosːo/ vs German /ʁ/',   'Shift rhotic forward to a vibrant tongue-tip trill.', 1.40, NULL),
    -- 16. DE -> ES
    ('de', 'es', 65, 55, 'critical', 'rhotic_transfer',      'perro /pero/ vs German /ʁ/',    'Articulate an alveolar trill instead of uvular /ʁ/.', 1.55, NULL),
    ('de', 'es', 49, 50, 'medium',   'voicing_confusion',    'sol /sol/ vs German /z/',       'Keep syllable-initial s strictly voiceless /s/.', 1.30, NULL),
    -- 17. ES -> EN
    ('es', 'en',  2,  3, 'critical', 'duration_collapse',    'sheep /ʃiːp/ vs ship /ʃɪp/',    'Separate tense long /iː/ from lax short /ɪ/; avoid single /i/.', 1.60, 1.45),
    ('es', 'en', 46, 35, 'critical', 'substitution',         'very /vɛɹi/ vs berry /bɛɹi/',   'Touch upper teeth to lower lip for crisp labiodental /v/.', 1.55, NULL),
    ('es', 'en', 51, 60, 'high',     'substitution',         'shoe /ʃuː/ vs chew /t͡ʃuː/',    'Start with continuous airflow; omit the initial /t/ closure.', 1.40, NULL),
    -- 18. ES -> FR
    ('es', 'fr',  9, 21, 'critical', 'substitution',         'tu /ty/ vs tout /tu/',          'Say Spanish /i/ then round lips firmly without retracting tongue.', 1.60, NULL),
    ('es', 'fr', 46, 35, 'high',     'substitution',         'vin /vɛ̃/ vs bain /bɛ̃/',         'Use clear upper-teeth-on-lower-lip contact for French /v/.', 1.45, NULL),
    -- 19. ES -> IT
    ('es', 'it', 70, 62, 'critical', 'duration_collapse',    'palla /palːa/ vs pala /pala/',  'Hold double l distinctly longer before vowel release.', 1.60, 1.65),
    ('es', 'it', 46, 35, 'high',     'substitution',         'beve /beve/ vs bebe /bebe/',    'Maintain labiodental friction on Italian v.', 1.45, NULL),
    -- 20. ES -> DE
    ('es', 'de', 53, 54, 'critical', 'allophone_merge',      'ich /ɪç/ vs ach /ax/',          'Front the fricative to the hard palate after front vowels i/e/ü/ö.', 1.60, NULL),
    ('es', 'de', 20, 19, 'critical', 'duration_collapse',    'Staat /ʃtaːt/ vs Stadt /ʃtat/', 'Maintain contrastive long vs short vowel duration.', 1.55, 1.60);

-- ============================================================================
-- 4. G2P & POST-LEXICAL IPA RULES (French Liaison, German Devoicing, etc.)
-- ============================================================================

INSERT INTO g2p_ipa_rules (
    lang_code, dialect_code, rule_category, priority,
    left_context_regex, target_pattern, right_context_regex, replacement_ipa,
    obligatory_level, example_ortho, example_ipa, pedagogical_note
) VALUES
    ('fr', 'fr-FR', 'liaison', 10, '\b(les|des|ces|mes|nos|vos|leurs|un|nous|vous|ils|elles)$', 's|x|n', '^[aeiouyɑɛɔœh]', 'z|n',
     'mandatory', 'les hommes / un expresso', 'le.z‿ɔm / œ̃.n‿ɛk.spʁɛ.so',
     'Mandatory liaison between determiner/pronoun and vowel-initial noun or verb.'),
    ('fr', 'fr-FR', 'liaison', 15, '\bet$', 't', '^[aeiouy]', '',
     'forbidden', 'un café et un croissant', 'œ̃ ka.fe e œ̃ kʁwa.sɑ̃',
     'Liaison is strictly forbidden after the conjunction "et".'),
    ('fr', 'fr-FR', 'elision', 20, '\b(le|la|de|je|ne|que)$', '[ea]', '^[aeiouyéèêh]', '',
     'mandatory', 'l''eau / l''homme', 'lo / lɔm',
     'Drop schwa/a before vowel or mute h; tokenize as elided proclitic.'),
    ('de', 'de-DE', 'final_devoicing', 10, '.', '[bdɡv]$', '(\b|[ptkfsʃ])', 'p|t|k|f',
     'mandatory', 'Kind / Brot / Geld', 'kɪnt / bʁoːt / ɡɛlt',
     'Auslautverhärtung: syllable-final voiced obstruents devoice obligatorily.'),
    ('de', 'de-DE', 'ich_ach_allophony', 15, '[aouɑɔʊ]$', 'ch', '.', 'x',
     'mandatory', 'Buch / auch', 'buːx / aʊ̯x',
     'Velar /x/ (ach-Laut) after back vowels a, o, u, au; palatal /ç/ elsewhere (ich, Bücher).'),
    ('de', 'de-DE', 'glottal_onset', 20, '(\b|prefix_)', '^', '[aeiouäöü]', 'ʔ',
     'mandatory', 'ein Apfel / einkaufen', 'ʔaɪ̯n ʔapfəl / ʔaɪ̯nkaʊ̯fən',
     'Insert crisp glottal stop before stressed word-initial vowels.'),
    ('it', 'it-IT', 'gemination', 10, '[aeiouɛɔ]$', '(pp|bb|tt|dd|kk|ɡɡ|ff|vv|ss|mm|nn|ll|rr)', '[aeiouɛɔ]', 'Cː',
     'mandatory', 'tazza / palla / caffè / donna', 'tat.t͡sa / palːa / kaf.fɛ / dɔnːa',
     'Geminate consonants require >=1.65x hold duration relative to singletons.'),
    ('es', 'es-ES', 'seseo_distincion', 10, '.', 'z|c(?=[ei])', '.', 'θ',
     'mandatory', 'manzana / taza', 'man.θa.na / ta.θa',
     'Castilian es-ES uses interdental /θ/ for z and ce/ci; es-MX uses /s/.'),
    ('es', 'es-MX', 'seseo_distincion', 10, '.', 'z|c(?=[ei])', '.', 's',
     'mandatory', 'manzana / taza', 'man.sa.na / ta.sa',
     'Latin American es-MX seseo merges z and ce/ci to /s/.'),
    ('es', 'es-ES', 'trill_context', 15, '(\b|[nl s])', 'r', '.', 'r',
     'mandatory', 'rojo / perro', 'ro.xo / pe.ro',
     'Word-initial r and intervocalic rr require alveolar trill /r/; single medial r is tap /ɾ/.'),
    ('en', 'en-US', 'schwa_reduction', 10, '.', 'unstressed_vowel', '.', 'ə',
     'mandatory', 'a cup of water', 'ə kʌp əv wɔːtɚ',
     'Unstressed function words and syllables reduce to /ə/ to maintain stress-timed rhythm.');

-- ============================================================================
-- 5. VERIFIED EFIGS LEXICON LEMMAS & INFLECTIONS (FR, IT, ES, EN, DE)
-- Explicit lemma_id ranges: FR 101+, IT 201+, ES 301+, EN 401+, DE 501+
-- ============================================================================

INSERT INTO lexicon_lemmas (
    lemma_id, lang_code, lemma, pos, concept_key, gender, cefr_level, canonical_ipa,
    frequency_rank, verb_auxiliary, is_separable, separable_prefix, governed_case, is_function_word
) VALUES
    -- FRENCH (101..126)
    (101, 'fr', 'un',        'det',   'indef_art', 'm',  'A1', 'œ̃',       1,  NULL,    0, NULL, NULL, 1),
    (102, 'fr', 'le',        'det',   'def_art',   'm',  'A1', 'lə',      1,  NULL,    0, NULL, NULL, 1),
    (103, 'fr', 'homme',     'noun',  'man',       'm',  'A1', 'ɔm',      45, NULL,    0, NULL, NULL, 0),
    (104, 'fr', 'femme',     'noun',  'woman',     'f',  'A1', 'fam',     48, NULL,    0, NULL, NULL, 0),
    (105, 'fr', 'enfant',    'noun',  'child',     'mf', 'A1', 'ɑ̃fɑ̃',     62, NULL,    0, NULL, NULL, 0),
    (106, 'fr', 'pomme',     'noun',  'apple',     'f',  'A1', 'pɔm',     310,NULL,    0, NULL, NULL, 0),
    (107, 'fr', 'eau',       'noun',  'water',     'f',  'A1', 'o',       88, NULL,    0, NULL, NULL, 0),
    (108, 'fr', 'pain',      'noun',  'bread',     'm',  'A1', 'pɛ̃',      220,NULL,    0, NULL, NULL, 0),
    (109, 'fr', 'livre',     'noun',  'book',      'm',  'A1', 'livʁ',    140,NULL,    0, NULL, NULL, 0),
    (110, 'fr', 'tasse',     'noun',  'cup',       'f',  'A1', 'tas',     410,NULL,    0, NULL, NULL, 0),
    (111, 'fr', 'parc',      'noun',  'park',      'm',  'A1', 'paʁk',    290,NULL,    0, NULL, NULL, 0),
    (112, 'fr', 'table',     'noun',  'table',     'f',  'A1', 'tabl',    175,NULL,    0, NULL, NULL, 0),
    (113, 'fr', 'café',      'noun',  'coffee',    'm',  'A1', 'kafe',    195,NULL,    0, NULL, NULL, 0),
    (114, 'fr', 'croissant', 'noun',  'croissant', 'm',  'A1', 'kʁwasɑ̃',  490,NULL,    0, NULL, NULL, 0),
    (115, 'fr', 'addition',  'noun',  'bill',      'f',  'A2', 'adisjɔ̃',  610,NULL,    0, NULL, NULL, 0),
    (116, 'fr', 'manger',    'verb',  'eat',       NULL, 'A1', 'mɑ̃ʒe',    120,'avoir', 0, NULL, NULL, 0),
    (117, 'fr', 'boire',     'verb',  'drink',     NULL, 'A1', 'bwaʁ',    155,'avoir', 0, NULL, NULL, 0),
    (118, 'fr', 'marcher',   'verb',  'walk',      NULL, 'A1', 'maʁʃe',   210,'avoir', 0, NULL, NULL, 0),
    (119, 'fr', 'entrer',    'verb',  'enter',     NULL, 'A2', 'ɑ̃tʁe',    180,'etre',  0, NULL, NULL, 0),
    (120, 'fr', 'vouloir',   'verb',  'want',      NULL, 'A1', 'vulwaʁ',  32, 'avoir', 0, NULL, NULL, 0),
    (121, 'fr', 'rouge',     'adj',   'red',       'mf', 'A1', 'ʁuʒ',     240,NULL,    0, NULL, NULL, 0),
    (122, 'fr', 'vert',      'adj',   'green',     'm',  'A1', 'vɛʁ',     270,NULL,    0, NULL, NULL, 0),
    (123, 'fr', 'blanc',     'adj',   'white',     'm',  'A1', 'blɑ̃',     205,NULL,    0, NULL, NULL, 0),
    (124, 'fr', 'dans',      'prep',  'in',        NULL, 'A1', 'dɑ̃',      8,  NULL,    0, NULL, NULL, 1),
    (125, 'fr', 'de',        'prep',  'of',        NULL, 'A1', 'də',      2,  NULL,    0, NULL, NULL, 1),
    (126, 'fr', 'je',        'pron',  'i',         NULL, 'A1', 'ʒə',      3,  NULL,    0, NULL, NULL, 1),
    (127, 'fr', 'bonjour',   'interj','hello',     NULL, 'A1', 'bɔ̃ʒuʁ',   55, NULL,    0, NULL, NULL, 0),
    (128, 'fr', 'merci',     'interj','thanks',    NULL, 'A1', 'mɛʁsi',   60, NULL,    0, NULL, NULL, 0),
    (129, 'fr', 'et',        'conj',  'and',       NULL, 'A1', 'e',       4,  NULL,    0, NULL, NULL, 1),
    (130, 'fr', 'sur',       'prep',  'on',        NULL, 'A1', 'syʁ',     14, NULL,    0, NULL, NULL, 1),
    (131, 'fr', 'à',         'prep',  'to',        NULL, 'A1', 'a',       3,  NULL,    0, NULL, NULL, 1),
    -- ITALIAN (201..216)
    (201, 'it', 'un',        'det',   'indef_art', 'm',  'A1', 'un',      1,  NULL,    0, NULL, NULL, 1),
    (202, 'it', 'il',        'det',   'def_art',   'm',  'A1', 'il',      1,  NULL,    0, NULL, NULL, 1),
    (203, 'it', 'uomo',      'noun',  'man',       'm',  'A1', 'wɔmo',    45, NULL,    0, NULL, NULL, 0),
    (204, 'it', 'donna',     'noun',  'woman',     'f',  'A1', 'dɔnːa',   48, NULL,    0, NULL, NULL, 0),
    (205, 'it', 'mela',      'noun',  'apple',     'f',  'A1', 'mela',    310,NULL,    0, NULL, NULL, 0),
    (206, 'it', 'acqua',     'noun',  'water',     'f',  'A1', 'akːwa',   88, NULL,    0, NULL, NULL, 0),
    (207, 'it', 'libro',     'noun',  'book',      'm',  'A1', 'libro',   140,NULL,    0, NULL, NULL, 0),
    (208, 'it', 'tazza',     'noun',  'cup',       'f',  'A1', 'tat͡sa',  410,NULL,    0, NULL, NULL, 0),
    (209, 'it', 'parco',     'noun',  'park',      'm',  'A1', 'parko',   290,NULL,    0, NULL, NULL, 0),
    (210, 'it', 'caffè',     'noun',  'coffee',    'm',  'A1', 'kafːɛ',   195,NULL,    0, NULL, NULL, 0),
    (211, 'it', 'mangiare',  'verb',  'eat',       NULL, 'A1', 'mand͡ʒare',120,'avere', 0, NULL, NULL, 0),
    (212, 'it', 'bere',      'verb',  'drink',     NULL, 'A1', 'bere',    155,'avere', 0, NULL, NULL, 0),
    (213, 'it', 'volere',    'verb',  'want',      NULL, 'A1', 'volere',  32, 'avere', 0, NULL, NULL, 0),
    (214, 'it', 'rosso',     'adj',   'red',       'm',  'A1', 'rosːo',   240,NULL,    0, NULL, NULL, 0),
    (215, 'it', 'bianco',    'adj',   'white',     'm',  'A1', 'bjanko',  205,NULL,    0, NULL, NULL, 0),
    (216, 'it', 'in',        'prep',  'in',        NULL, 'A1', 'in',      5,  NULL,    0, NULL, NULL, 1),
    -- SPANISH (301..316)
    (301, 'es', 'un',        'det',   'indef_art', 'm',  'A1', 'un',      1,  NULL,    0, NULL, NULL, 1),
    (302, 'es', 'el',        'det',   'def_art',   'm',  'A1', 'el',      1,  NULL,    0, NULL, NULL, 1),
    (303, 'es', 'hombre',    'noun',  'man',       'm',  'A1', 'ombɾe',   45, NULL,    0, NULL, NULL, 0),
    (304, 'es', 'mujer',     'noun',  'woman',     'f',  'A1', 'muxeɾ',   48, NULL,    0, NULL, NULL, 0),
    (305, 'es', 'manzana',   'noun',  'apple',     'f',  'A1', 'manθana', 310,NULL,    0, NULL, NULL, 0),
    (306, 'es', 'agua',      'noun',  'water',     'f',  'A1', 'aɡwa',    88, NULL,    0, NULL, NULL, 0),
    (307, 'es', 'libro',     'noun',  'book',      'm',  'A1', 'libɾo',   140,NULL,    0, NULL, NULL, 0),
    (308, 'es', 'taza',      'noun',  'cup',       'f',  'A1', 'taθa',    410,NULL,    0, NULL, NULL, 0),
    (309, 'es', 'parque',    'noun',  'park',      'm',  'A1', 'paɾke',   290,NULL,    0, NULL, NULL, 0),
    (310, 'es', 'café',      'noun',  'coffee',    'm',  'A1', 'kafe',    195,NULL,    0, NULL, NULL, 0),
    (311, 'es', 'comer',     'verb',  'eat',       NULL, 'A1', 'komeɾ',   120,'haber', 0, NULL, NULL, 0),
    (312, 'es', 'beber',     'verb',  'drink',     NULL, 'A1', 'bebeɾ',   155,'haber', 0, NULL, NULL, 0),
    (313, 'es', 'ir',        'verb',  'walk',      NULL, 'A1', 'iɾ',      18, 'haber', 0, NULL, NULL, 0),
    (314, 'es', 'rojo',      'adj',   'red',       'm',  'A1', 'roxo',    240,NULL,    0, NULL, NULL, 0),
    (315, 'es', 'blanco',    'adj',   'white',     'm',  'A1', 'blanko',  205,NULL,    0, NULL, NULL, 0),
    (316, 'es', 'a',         'prep',  'to',        NULL, 'A1', 'a',       3,  NULL,    0, NULL, NULL, 1),
    -- ENGLISH (401..416)
    (401, 'en', 'a',         'det',   'indef_art', NULL, 'A1', 'ə',       1,  NULL,    0, NULL, NULL, 1),
    (402, 'en', 'the',       'det',   'def_art',   NULL, 'A1', 'ðə',      1,  NULL,    0, NULL, NULL, 1),
    (403, 'en', 'man',       'noun',  'man',       NULL, 'A1', 'mæn',     45, NULL,    0, NULL, NULL, 0),
    (404, 'en', 'woman',     'noun',  'woman',     NULL, 'A1', 'wʊmən',   48, NULL,    0, NULL, NULL, 0),
    (405, 'en', 'apple',     'noun',  'apple',     NULL, 'A1', 'æpəl',    310,NULL,    0, NULL, NULL, 0),
    (406, 'en', 'water',     'noun',  'water',     NULL, 'A1', 'wɔːtəɹ',  88, NULL,    0, NULL, NULL, 0),
    (407, 'en', 'book',      'noun',  'book',      NULL, 'A1', 'bʊk',     140,NULL,    0, NULL, NULL, 0),
    (408, 'en', 'cup',       'noun',  'cup',       NULL, 'A1', 'kʌp',     410,NULL,    0, NULL, NULL, 0),
    (409, 'en', 'park',      'noun',  'park',      NULL, 'A1', 'pɑɹk',    290,NULL,    0, NULL, NULL, 0),
    (410, 'en', 'coffee',    'noun',  'coffee',    NULL, 'A1', 'kɔːfi',   195,NULL,    0, NULL, NULL, 0),
    (411, 'en', 'eat',       'verb',  'eat',       NULL, 'A1', 'iːt',     120,'have',  0, NULL, NULL, 0),
    (412, 'en', 'drink',     'verb',  'drink',     NULL, 'A1', 'dɹɪŋk',   155,'have',  0, NULL, NULL, 0),
    (413, 'en', 'walk',      'verb',  'walk',      NULL, 'A1', 'wɔːk',    210,'have',  0, NULL, NULL, 0),
    (414, 'en', 'be',        'aux',   'be',        NULL, 'A1', 'biː',     2,  'have',  0, NULL, NULL, 1),
    (415, 'en', 'red',       'adj',   'red',       NULL, 'A1', 'ɹɛd',     240,NULL,    0, NULL, NULL, 0),
    (416, 'en', 'into',      'prep',  'into',      NULL, 'A2', 'ɪntuː',   42, NULL,    0, NULL, NULL, 1),
    -- GERMAN (501..523) — 3 Genders, 4 Cases, Wechselpräpositionen & Separable Verbs!
    (501, 'de', 'ein',       'det',   'indef_art', 'm',  'A1', 'ʔaɪn',    1,  NULL,    0, NULL, NULL, 1),
    (502, 'de', 'der',       'det',   'def_art',   'm',  'A1', 'deːɐ',    1,  NULL,    0, NULL, NULL, 1),
    (503, 'de', 'Mann',      'noun',  'man',       'm',  'A1', 'man',     45, NULL,    0, NULL, NULL, 0),
    (504, 'de', 'Frau',      'noun',  'woman',     'f',  'A1', 'fʁaʊ',    48, NULL,    0, NULL, NULL, 0),
    (505, 'de', 'Kind',      'noun',  'child',     'n',  'A1', 'kɪnt',    62, NULL,    0, NULL, NULL, 0),
    (506, 'de', 'Apfel',     'noun',  'apple',     'm',  'A1', 'ʔap͡fəl',  310,NULL,    0, NULL, NULL, 0),
    (507, 'de', 'Wasser',    'noun',  'water',     'n',  'A1', 'vasɐ',    88, NULL,    0, NULL, NULL, 0),
    (508, 'de', 'Brot',      'noun',  'bread',     'n',  'A1', 'bʁoːt',   220,NULL,    0, NULL, NULL, 0),
    (509, 'de', 'Buch',      'noun',  'book',      'n',  'A1', 'buːx',    140,NULL,    0, NULL, NULL, 0),
    (510, 'de', 'Tasse',     'noun',  'cup',       'f',  'A1', 'tasə',    410,NULL,    0, NULL, NULL, 0),
    (511, 'de', 'Park',      'noun',  'park',      'm',  'A1', 'paʁk',    290,NULL,    0, NULL, NULL, 0),
    (512, 'de', 'Tisch',     'noun',  'table',     'm',  'A1', 'tɪʃ',     175,NULL,    0, NULL, NULL, 0),
    (513, 'de', 'Kaffee',    'noun',  'coffee',    'm',  'A1', 'kafe',    195,NULL,    0, NULL, NULL, 0),
    (514, 'de', 'essen',     'verb',  'eat',       NULL, 'A1', 'ʔɛsən',   120,'haben', 0, NULL, 'acc',0),
    (515, 'de', 'trinken',   'verb',  'drink',     NULL, 'A1', 'tʁɪŋkən', 155,'haben', 0, NULL, 'acc',0),
    (516, 'de', 'gehen',     'verb',  'walk',      NULL, 'A1', 'ɡeːən',   28, 'sein',  0, NULL, NULL, 0),
    (517, 'de', 'legen',     'verb',  'put',       NULL, 'A2', 'leːɡən',  260,'haben', 0, NULL, 'acc',0),
    (518, 'de', 'liegen',    'verb',  'rest',      NULL, 'A2', 'liːɡən',  190,'haben', 0, NULL, NULL, 0),
    (519, 'de', 'mitnehmen', 'verb',  'take_away', NULL, 'A2', 'mɪtneːmən',380,'haben',1, 'mit','acc',0),
    (520, 'de', 'rot',       'adj',   'red',       NULL, 'A1', 'ʁoːt',    240,NULL,    0, NULL, NULL, 0),
    (521, 'de', 'weiß',      'adj',   'white',     NULL, 'A1', 'vaɪs',    205,NULL,    0, NULL, NULL, 0),
    (522, 'de', 'in',        'prep',  'in',        NULL, 'A1', 'ʔɪn',     4,  NULL,    0, NULL, 'two_way', 1),
    (523, 'de', 'auf',       'prep',  'on',        NULL, 'A1', 'ʔaʊf',    9,  NULL,    0, NULL, 'two_way', 1),
    (524, 'de', 'ich',       'pron',  'i',         NULL, 'A1', 'ʔɪç',     3,  NULL,    0, NULL, NULL, 1),
    (525, 'de', 'möchten',   'verb',  'want',      NULL, 'A1', 'mœçtən',  50, 'haben', 0, NULL, 'acc',0);

-- Verified Inflections (Conjugations, Declensions, Adjectives & Obligatory Contractions)
INSERT INTO inflections (
    lemma_id, lang_code, surface_form, normalized_form, pos, person, number, gender,
    grammatical_case, tense_mood, declension_type, is_contraction, expanded_forms_json, ipa, stress_pattern, is_irregular
) VALUES
    -- FRENCH Inflections & Contractions
    (101, 'fr', 'un',        'un',        'det',  NULL, 'sg', 'm',  NULL, NULL, 'indef', 0, NULL, 'œ̃',      '1',   0),
    (101, 'fr', 'une',       'une',       'det',  NULL, 'sg', 'f',  NULL, NULL, 'indef', 0, NULL, 'yn',     '1',   0),
    (101, 'fr', 'des',       'des',       'det',  NULL, 'pl', 'mf', NULL, NULL, 'indef', 0, NULL, 'de',     '1',   0),
    (102, 'fr', 'le',        'le',        'det',  NULL, 'sg', 'm',  NULL, NULL, 'def',   0, NULL, 'lə',     '0',   0),
    (102, 'fr', 'la',        'la',        'det',  NULL, 'sg', 'f',  NULL, NULL, 'def',   0, NULL, 'la',     '0',   0),
    (102, 'fr', 'l''',       'l''',       'det',  NULL, 'sg', 'mf', NULL, NULL, 'def',   1, '["le/la"]', 'l', '0', 0),
    (102, 'fr', 'les',       'les',       'det',  NULL, 'pl', 'mf', NULL, NULL, 'def',   0, NULL, 'le',     '0',   0),
    (125, 'fr', 'du',        'du',        'det',  NULL, 'sg', 'm',  NULL, NULL, 'partitive',1,'["de","le"]','dy','0',1),
    (131, 'fr', 'au',        'au',        'prep', NULL, 'sg', 'm',  NULL, NULL, 'def',   1, '["à","le"]', 'o','0', 1),
    (103, 'fr', 'homme',     'homme',     'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'ɔm',     '1',   0),
    (103, 'fr', 'hommes',    'hommes',    'noun', NULL, 'pl', 'm',  NULL, NULL, NULL,    0, NULL, 'ɔm',     '1',   0),
    (104, 'fr', 'femme',     'femme',     'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'fam',    '1',   0),
    (104, 'fr', 'femmes',    'femmes',    'noun', NULL, 'pl', 'f',  NULL, NULL, NULL,    0, NULL, 'fam',    '1',   0),
    (105, 'fr', 'enfant',    'enfant',    'noun', NULL, 'sg', 'mf', NULL, NULL, NULL,    0, NULL, 'ɑ̃fɑ̃',    '01',  0),
    (105, 'fr', 'enfants',   'enfants',   'noun', NULL, 'pl', 'mf', NULL, NULL, NULL,    0, NULL, 'ɑ̃fɑ̃',    '01',  0),
    (106, 'fr', 'pomme',     'pomme',     'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'pɔm',    '1',   0),
    (106, 'fr', 'pommes',    'pommes',    'noun', NULL, 'pl', 'f',  NULL, NULL, NULL,    0, NULL, 'pɔm',    '1',   0),
    (107, 'fr', 'eau',       'eau',       'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'o',      '1',   0),
    (108, 'fr', 'pain',      'pain',      'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'pɛ̃',     '1',   0),
    (109, 'fr', 'livre',     'livre',     'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'livʁ',   '1',   0),
    (110, 'fr', 'tasse',     'tasse',     'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'tas',    '1',   0),
    (111, 'fr', 'parc',      'parc',      'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'paʁk',   '1',   0),
    (112, 'fr', 'table',     'table',     'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'tabl',   '1',   0),
    (113, 'fr', 'café',      'café',      'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'kafe',   '01',  0),
    (114, 'fr', 'croissant', 'croissant', 'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'kʁwasɑ̃', '01',  0),
    (115, 'fr', 'addition',  'addition',  'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'adisjɔ̃', '001', 0),
    (116, 'fr', 'mange',     'mange',     'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'mɑ̃ʒ',    '1',   0),
    (116, 'fr', 'mangent',   'mangent',   'verb', 3,    'pl', NULL, NULL, 'pres_ind',NULL,0,NULL, 'mɑ̃ʒ',    '1',   0),
    (117, 'fr', 'boit',      'boit',      'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'bwa',    '1',   1),
    (117, 'fr', 'boivent',   'boivent',   'verb', 3,    'pl', NULL, NULL, 'pres_ind',NULL,0,NULL, 'bwav',   '1',   1),
    (118, 'fr', 'marche',    'marche',    'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'maʁʃ',   '1',   0),
    (119, 'fr', 'entre',     'entre',     'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'ɑ̃tʁ',    '1',   0),
    (120, 'fr', 'voudrais',  'voudrais',  'verb', 1,    'sg', NULL, NULL, 'cond',    NULL,0,NULL, 'vudʁɛ',  '01',  1),
    (121, 'fr', 'rouge',     'rouge',     'adj',  NULL, 'sg', 'mf', NULL, NULL, NULL,    0, NULL, 'ʁuʒ',    '1',   0),
    (121, 'fr', 'rouges',    'rouges',    'adj',  NULL, 'pl', 'mf', NULL, NULL, NULL,    0, NULL, 'ʁuʒ',    '1',   0),
    (122, 'fr', 'verte',     'verte',     'adj',  NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'vɛʁt',   '1',   0),
    (123, 'fr', 'blanc',     'blanc',     'adj',  NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'blɑ̃',    '1',   0),
    (123, 'fr', 'blanche',   'blanche',   'adj',  NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'blɑ̃ʃ',   '1',   1),
    (124, 'fr', 'dans',      'dans',      'prep', NULL, NULL, NULL, NULL, NULL, NULL,    0, NULL, 'dɑ̃',     '1',   0),
    (125, 'fr', 'de',        'de',        'prep', NULL, NULL, NULL, NULL, NULL, NULL,    0, NULL, 'də',     '0',   0),
    (126, 'fr', 'je',        'je',        'pron', 1,    'sg', NULL, 'nom',NULL, NULL,    0, NULL, 'ʒə',     '0',   0),
    (127, 'fr', 'bonjour',   'bonjour',   'interj',NULL,NULL, NULL, NULL, NULL, NULL,    0, NULL, 'bɔ̃ʒuʁ',  '01',  0),
    (128, 'fr', 'merci',     'merci',     'interj',NULL,NULL, NULL, NULL, NULL, NULL,    0, NULL, 'mɛʁsi',  '01',  0),
    (129, 'fr', 'et',        'et',        'conj', NULL, NULL, NULL, NULL, NULL, NULL,    0, NULL, 'e',      '0',   0),
    (130, 'fr', 'sur',       'sur',       'prep', NULL, NULL, NULL, NULL, NULL, NULL,    0, NULL, 'syʁ',    '1',   0),
    -- ITALIAN Inflections & Articulated Prepositions
    (201, 'it', 'un',        'un',        'det',  NULL, 'sg', 'm',  NULL, NULL, 'indef', 0, NULL, 'un',     '0',   0),
    (201, 'it', 'una',       'una',       'det',  NULL, 'sg', 'f',  NULL, NULL, 'indef', 0, NULL, 'una',    '10',  0),
    (202, 'it', 'il',        'il',        'det',  NULL, 'sg', 'm',  NULL, NULL, 'def',   0, NULL, 'il',     '0',   0),
    (202, 'it', 'la',        'la',        'det',  NULL, 'sg', 'f',  NULL, NULL, 'def',   0, NULL, 'la',     '0',   0),
    (202, 'it', 'l''',       'l''',       'det',  NULL, 'sg', 'mf', NULL, NULL, 'def',   1, '["il/la"]', 'l','0',  0),
    (202, 'it', 'gli',       'gli',       'det',  NULL, 'pl', 'm',  NULL, NULL, 'def',   0, NULL, 'ʎi',     '0',   1),
    (202, 'it', 'le',        'le',        'det',  NULL, 'pl', 'f',  NULL, NULL, 'def',   0, NULL, 'le',     '0',   0),
    (216, 'it', 'nel',       'nel',       'prep', NULL, 'sg', 'm',  NULL, NULL, 'def',   1, '["in","il"]', 'nel','0', 1),
    (203, 'it', 'uomo',      'uomo',      'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'wɔmo',   '10',  0),
    (203, 'it', 'uomini',    'uomini',    'noun', NULL, 'pl', 'm',  NULL, NULL, NULL,    0, NULL, 'wɔmini', '100', 1),
    (204, 'it', 'donna',     'donna',     'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'dɔnːa',  '10',  0),
    (204, 'it', 'donne',     'donne',     'noun', NULL, 'pl', 'f',  NULL, NULL, NULL,    0, NULL, 'dɔnːe',  '10',  0),
    (205, 'it', 'mela',      'mela',      'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'mela',   '10',  0),
    (205, 'it', 'mele',      'mele',      'noun', NULL, 'pl', 'f',  NULL, NULL, NULL,    0, NULL, 'mele',   '10',  0),
    (206, 'it', 'acqua',     'acqua',     'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'akːwa',  '10',  0),
    (207, 'it', 'libro',     'libro',     'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'libro',  '10',  0),
    (208, 'it', 'tazza',     'tazza',     'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'tat͡sa', '10',  0),
    (209, 'it', 'parco',     'parco',     'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'parko',  '10',  0),
    (210, 'it', 'caffè',     'caffè',     'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'kafːɛ',  '01',  0),
    (211, 'it', 'mangia',    'mangia',    'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'mand͡ʒa','10',  0),
    (211, 'it', 'mangiano',  'mangiano',  'verb', 3,    'pl', NULL, NULL, 'pres_ind',NULL,0,NULL, 'mand͡ʒano','100',0),
    (212, 'it', 'beve',      'beve',      'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'beve',   '10',  1),
    (213, 'it', 'vorrei',    'vorrei',    'verb', 1,    'sg', NULL, NULL, 'cond',    NULL,0,NULL, 'vorːɛi', '01',  1),
    (214, 'it', 'rossa',     'rossa',     'adj',  NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'rosːa',  '10',  0),
    (215, 'it', 'bianco',    'bianco',    'adj',  NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'bjanko', '10',  0),
    (215, 'it', 'bianca',    'bianca',    'adj',  NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'bjanka', '10',  0),
    -- SPANISH Inflections & Contractions
    (301, 'es', 'un',        'un',        'det',  NULL, 'sg', 'm',  NULL, NULL, 'indef', 0, NULL, 'un',     '0',   0),
    (301, 'es', 'una',       'una',       'det',  NULL, 'sg', 'f',  NULL, NULL, 'indef', 0, NULL, 'una',    '10',  0),
    (302, 'es', 'el',        'el',        'det',  NULL, 'sg', 'm',  NULL, NULL, 'def',   0, NULL, 'el',     '0',   0),
    (302, 'es', 'la',        'la',        'det',  NULL, 'sg', 'f',  NULL, NULL, 'def',   0, NULL, 'la',     '0',   0),
    (302, 'es', 'los',       'los',       'det',  NULL, 'pl', 'm',  NULL, NULL, 'def',   0, NULL, 'los',    '0',   0),
    (302, 'es', 'las',       'las',       'det',  NULL, 'pl', 'f',  NULL, NULL, 'def',   0, NULL, 'las',    '0',   0),
    (316, 'es', 'al',        'al',        'prep', NULL, 'sg', 'm',  NULL, NULL, 'def',   1, '["a","el"]', 'al', '0', 1),
    (303, 'es', 'hombre',    'hombre',    'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'ombɾe',  '10',  0),
    (303, 'es', 'hombres',   'hombres',   'noun', NULL, 'pl', 'm',  NULL, NULL, NULL,    0, NULL, 'ombɾes', '10',  0),
    (304, 'es', 'mujer',     'mujer',     'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'muxeɾ',  '01',  0),
    (304, 'es', 'mujeres',   'mujeres',   'noun', NULL, 'pl', 'f',  NULL, NULL, NULL,    0, NULL, 'muxeɾes','010', 0),
    (305, 'es', 'manzana',   'manzana',   'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'manθana','010', 0),
    (305, 'es', 'manzanas',  'manzanas',  'noun', NULL, 'pl', 'f',  NULL, NULL, NULL,    0, NULL, 'manθanas','010',0),
    (306, 'es', 'agua',      'agua',      'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'aɡwa',   '10',  0),
    (307, 'es', 'libro',     'libro',     'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'libɾo',  '10',  0),
    (308, 'es', 'taza',      'taza',      'noun', NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'taθa',   '10',  0),
    (309, 'es', 'parque',    'parque',    'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'paɾke',  '10',  0),
    (310, 'es', 'café',      'café',      'noun', NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'kafe',   '01',  0),
    (311, 'es', 'come',      'come',      'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'kome',   '10',  0),
    (311, 'es', 'comen',     'comen',     'verb', 3,    'pl', NULL, NULL, 'pres_ind',NULL,0,NULL, 'komen',  '10',  0),
    (312, 'es', 'bebe',      'bebe',      'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'bebe',   '10',  0),
    (313, 'es', 'va',        'va',        'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'ba',     '1',   1),
    (314, 'es', 'roja',      'roja',      'adj',  NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'roxa',   '10',  0),
    (315, 'es', 'blanco',    'blanco',    'adj',  NULL, 'sg', 'm',  NULL, NULL, NULL,    0, NULL, 'blanko', '10',  0),
    (315, 'es', 'blanca',    'blanca',    'adj',  NULL, 'sg', 'f',  NULL, NULL, NULL,    0, NULL, 'blanka', '10',  0),
    -- ENGLISH Inflections
    (401, 'en', 'a',         'a',         'det',  NULL, 'sg', NULL, NULL, NULL, 'indef', 0, NULL, 'ə',      '0',   0),
    (401, 'en', 'an',        'an',        'det',  NULL, 'sg', NULL, NULL, NULL, 'indef', 0, NULL, 'ən',     '0',   0),
    (402, 'en', 'the',       'the',       'det',  NULL, NULL, NULL, NULL, NULL, 'def',   0, NULL, 'ðə',     '0',   0),
    (403, 'en', 'man',       'man',       'noun', NULL, 'sg', NULL, NULL, NULL, NULL,    0, NULL, 'mæn',    '1',   0),
    (403, 'en', 'men',       'men',       'noun', NULL, 'pl', NULL, NULL, NULL, NULL,    0, NULL, 'mɛn',    '1',   1),
    (404, 'en', 'woman',     'woman',     'noun', NULL, 'sg', NULL, NULL, NULL, NULL,    0, NULL, 'wʊmən',  '10',  0),
    (404, 'en', 'women',     'women',     'noun', NULL, 'pl', NULL, NULL, NULL, NULL,    0, NULL, 'wɪmɪn',  '10',  1),
    (405, 'en', 'apple',     'apple',     'noun', NULL, 'sg', NULL, NULL, NULL, NULL,    0, NULL, 'æpəl',   '10',  0),
    (405, 'en', 'apples',    'apples',    'noun', NULL, 'pl', NULL, NULL, NULL, NULL,    0, NULL, 'æpəlz',  '10',  0),
    (406, 'en', 'water',     'water',     'noun', NULL, 'sg', NULL, NULL, NULL, NULL,    0, NULL, 'wɔːtəɹ', '10',  0),
    (407, 'en', 'book',      'book',      'noun', NULL, 'sg', NULL, NULL, NULL, NULL,    0, NULL, 'bʊk',    '1',   0),
    (408, 'en', 'cup',       'cup',       'noun', NULL, 'sg', NULL, NULL, NULL, NULL,    0, NULL, 'kʌp',    '1',   0),
    (409, 'en', 'park',      'park',      'noun', NULL, 'sg', NULL, NULL, NULL, NULL,    0, NULL, 'pɑɹk',   '1',   0),
    (410, 'en', 'coffee',    'coffee',    'noun', NULL, 'sg', NULL, NULL, NULL, NULL,    0, NULL, 'kɔːfi',  '10',  0),
    (411, 'en', 'eats',      'eats',      'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'iːts',   '1',   0),
    (411, 'en', 'eating',    'eating',    'verb', NULL, NULL, NULL, NULL, 'part_pres',NULL,0,NULL,'iːtɪŋ',  '10',  0),
    (411, 'en', 'ate',       'ate',       'verb', NULL, NULL, NULL, NULL, 'pret',    NULL,0,NULL, 'eɪt',    '1',   1),
    (412, 'en', 'drinking',  'drinking',  'verb', NULL, NULL, NULL, NULL, 'part_pres',NULL,0,NULL,'dɹɪŋkɪŋ','10',  0),
    (412, 'en', 'drank',     'drank',     'verb', NULL, NULL, NULL, NULL, 'pret',    NULL,0,NULL, 'dɹæŋk',  '1',   1),
    (413, 'en', 'walking',   'walking',   'verb', NULL, NULL, NULL, NULL, 'part_pres',NULL,0,NULL,'wɔːkɪŋ', '10',  0),
    (414, 'en', 'is',        'is',        'aux',  3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'ɪz',     '0',   1),
    (414, 'en', 'are',       'are',       'aux',  3,    'pl', NULL, NULL, 'pres_ind',NULL,0,NULL, 'ɑɹ',     '0',   1),
    (415, 'en', 'red',       'red',       'adj',  NULL, NULL, NULL, NULL, NULL, NULL,    0, NULL, 'ɹɛd',    '1',   0),
    (416, 'en', 'into',      'into',      'prep', NULL, NULL, NULL, NULL, NULL, NULL,    0, NULL, 'ɪntuː',  '10',  0),
    -- GERMAN 4-Case Articles, Nouns, Adjectives, Verbs & Separable Prefix Forms
    (501, 'de', 'ein',       'ein',       'det',  NULL, 'sg', 'm',  'nom',NULL, 'indef', 0, NULL, 'ʔaɪn',   '0',   0),
    (501, 'de', 'einen',     'einen',     'det',  NULL, 'sg', 'm',  'acc',NULL, 'indef', 0, NULL, 'ʔaɪnən', '10',  0),
    (501, 'de', 'einem',     'einem',     'det',  NULL, 'sg', 'm',  'dat',NULL, 'indef', 0, NULL, 'ʔaɪnəm', '10',  0),
    (501, 'de', 'eines',     'eines',     'det',  NULL, 'sg', 'm',  'gen',NULL, 'indef', 0, NULL, 'ʔaɪnəs', '10',  0),
    (501, 'de', 'eine',      'eine',      'det',  NULL, 'sg', 'f',  'nom',NULL, 'indef', 0, NULL, 'ʔaɪnə',  '10',  0),
    (501, 'de', 'ein',       'ein',       'det',  NULL, 'sg', 'n',  'acc',NULL, 'indef', 0, NULL, 'ʔaɪn',   '0',   0),
    (502, 'de', 'der',       'der',       'det',  NULL, 'sg', 'm',  'nom',NULL, 'def',   0, NULL, 'deːɐ',   '0',   0),
    (502, 'de', 'den',       'den',       'det',  NULL, 'sg', 'm',  'acc',NULL, 'def',   0, NULL, 'deːn',   '0',   0),
    (502, 'de', 'dem',       'dem',       'det',  NULL, 'sg', 'm',  'dat',NULL, 'def',   0, NULL, 'deːm',   '0',   0),
    (502, 'de', 'des',       'des',       'det',  NULL, 'sg', 'm',  'gen',NULL, 'def',   0, NULL, 'dɛs',    '0',   0),
    (502, 'de', 'die',       'die',       'det',  NULL, 'sg', 'f',  'nom',NULL, 'def',   0, NULL, 'diː',    '0',   0),
    (502, 'de', 'die',       'die',       'det',  NULL, 'pl', 'mf', 'nom',NULL, 'def',   0, NULL, 'diː',    '0',   0),
    (502, 'de', 'das',       'das',       'det',  NULL, 'sg', 'n',  'nom',NULL, 'def',   0, NULL, 'das',    '0',   0),
    (502, 'de', 'das',       'das',       'det',  NULL, 'sg', 'n',  'acc',NULL, 'def',   0, NULL, 'das',    '0',   0),
    (522, 'de', 'in',        'in',        'prep', NULL, NULL, NULL, NULL, NULL, NULL,    0, NULL, 'ʔɪn',    '0',   0),
    (522, 'de', 'im',        'im',        'prep', NULL, 'sg', 'm',  'dat',NULL, 'def',   1, '["in","dem"]', 'ʔɪm','0', 1),
    (522, 'de', 'ins',       'ins',       'prep', NULL, 'sg', 'n',  'acc',NULL, 'def',   1, '["in","das"]', 'ʔɪns','0',1),
    (523, 'de', 'auf',       'auf',       'prep', NULL, NULL, NULL, NULL, NULL, NULL,    0, NULL, 'ʔaʊf',   '0',   0),
    (503, 'de', 'Mann',      'mann',      'noun', NULL, 'sg', 'm',  'nom',NULL, NULL,    0, NULL, 'man',    '1',   0),
    (503, 'de', 'Männer',    'männer',    'noun', NULL, 'pl', 'm',  'nom',NULL, NULL,    0, NULL, 'mɛnɐ',   '10',  1),
    (504, 'de', 'Frau',      'frau',      'noun', NULL, 'sg', 'f',  'nom',NULL, NULL,    0, NULL, 'fʁaʊ',   '1',   0),
    (504, 'de', 'Frauen',    'frauen',    'noun', NULL, 'pl', 'f',  'nom',NULL, NULL,    0, NULL, 'fʁaʊən', '10',  0),
    (505, 'de', 'Kind',      'kind',      'noun', NULL, 'sg', 'n',  'nom',NULL, NULL,    0, NULL, 'kɪnt',   '1',   0),
    (505, 'de', 'Kinder',    'kinder',    'noun', NULL, 'pl', 'n',  'nom',NULL, NULL,    0, NULL, 'kɪndɐ',  '10',  0),
    (506, 'de', 'Apfel',     'apfel',     'noun', NULL, 'sg', 'm',  'acc',NULL, NULL,    0, NULL, 'ʔap͡fəl', '10',  0),
    (506, 'de', 'Äpfel',     'äpfel',     'noun', NULL, 'pl', 'm',  'acc',NULL, NULL,    0, NULL, 'ʔɛp͡fəl', '10',  1),
    (507, 'de', 'Wasser',    'wasser',    'noun', NULL, 'sg', 'n',  'acc',NULL, NULL,    0, NULL, 'vasɐ',   '10',  0),
    (508, 'de', 'Brot',      'brot',      'noun', NULL, 'sg', 'n',  'acc',NULL, NULL,    0, NULL, 'bʁoːt',  '1',   0),
    (509, 'de', 'Buch',      'buch',      'noun', NULL, 'sg', 'n',  'nom',NULL, NULL,    0, NULL, 'buːx',   '1',   0),
    (510, 'de', 'Tasse',     'tasse',     'noun', NULL, 'sg', 'f',  'nom',NULL, NULL,    0, NULL, 'tasə',   '10',  0),
    (511, 'de', 'Park',      'park',      'noun', NULL, 'sg', 'm',  'acc',NULL, NULL,    0, NULL, 'paʁk',   '1',   0),
    (511, 'de', 'Park',      'park',      'noun', NULL, 'sg', 'm',  'dat',NULL, NULL,    0, NULL, 'paʁk',   '1',   0),
    (512, 'de', 'Tisch',     'tisch',     'noun', NULL, 'sg', 'm',  'acc',NULL, NULL,    0, NULL, 'tɪʃ',    '1',   0),
    (512, 'de', 'Tisch',     'tisch',     'noun', NULL, 'sg', 'm',  'dat',NULL, NULL,    0, NULL, 'tɪʃ',    '1',   0),
    (513, 'de', 'Kaffee',    'kaffee',    'noun', NULL, 'sg', 'm',  'acc',NULL, NULL,    0, NULL, 'kafe',   '10',  0),
    (514, 'de', 'isst',      'isst',      'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'ʔɪst',   '1',   1),
    (514, 'de', 'essen',     'essen',     'verb', 3,    'pl', NULL, NULL, 'pres_ind',NULL,0,NULL, 'ʔɛsən',  '10',  0),
    (515, 'de', 'trinkt',    'trinkt',    'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'tʁɪŋkt', '1',   0),
    (515, 'de', 'trinken',   'trinken',   'verb', 3,    'pl', NULL, NULL, 'pres_ind',NULL,0,NULL, 'tʁɪŋkən','10',  0),
    (516, 'de', 'geht',      'geht',      'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'ɡeːt',   '1',   0),
    (517, 'de', 'legt',      'legt',      'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'leːkt',  '1',   0),
    (518, 'de', 'liegt',     'liegt',     'verb', 3,    'sg', NULL, NULL, 'pres_ind',NULL,0,NULL, 'liːkt',  '1',   0),
    (519, 'de', 'nehme',     'nehme',     'verb', 1,    'sg', NULL, NULL, 'pres_ind',NULL,0,'["mitnehmen_stem"]','neːmə','10',1),
    (519, 'de', 'mit',       'mit',       'verb', NULL, NULL, NULL, NULL, 'pres_ind',NULL,0,'["mitnehmen_prefix"]','mɪt','1',0),
    (520, 'de', 'roten',     'roten',     'adj',  NULL, 'sg', 'm',  'acc',NULL, 'mixed', 0, NULL, 'ʁoːtən', '10',  0),
    (521, 'de', 'weiße',     'weiße',     'adj',  NULL, 'sg', 'f',  'nom',NULL, 'mixed', 0, NULL, 'vaɪsə',  '10',  0),
    (521, 'de', 'weißes',    'weißes',    'adj',  NULL, 'sg', 'n',  'nom',NULL, 'mixed', 0, NULL, 'vaɪsəs', '10',  0),
    (524, 'de', 'ich',       'ich',       'pron', 1,    'sg', NULL, 'nom',NULL, NULL,    0, NULL, 'ʔɪç',    '1',   0),
    (525, 'de', 'möchte',    'möchte',    'verb', 1,    'sg', NULL, NULL, 'cond',    NULL,0,NULL, 'mœçtə',  '10',  1);

-- ============================================================================
-- 6. VERIFIED SCENE CAPTIONS ACROSS ALL 5 EFIGS LANGUAGES
-- ============================================================================

INSERT INTO scene_captions (scene_id, lang_code, cefr_level, caption_text, canonical_ipa, lemma_ids_json, contrast_focus) VALUES
    -- Quad 1: Gender x Number (eat_apple) across FR, IT, ES, EN, DE
    ('scn_u1_man_eat_apple',        'fr', 'A1', 'L''homme mange une pomme rouge.',     'lɔm mɑ̃ʒ yn pɔm ʁuʒ',             '[102,103,116,101,106,121]', 'gender'),
    ('scn_u1_woman_eat_apple',      'fr', 'A1', 'La femme mange une pomme rouge.',     'la fam mɑ̃ʒ yn pɔm ʁuʒ',          '[102,104,116,101,106,121]', 'gender'),
    ('scn_u1_men_eat_apples',       'fr', 'A1', 'Les hommes mangent des pommes.',      'le.z‿ɔm mɑ̃ʒ de pɔm',             '[102,103,116,101,106]',     'number'),
    ('scn_u1_women_eat_apples',     'fr', 'A1', 'Les femmes mangent des pommes.',      'le fam mɑ̃ʒ de pɔm',              '[102,104,116,101,106]',     'number'),
    ('scn_u1_man_eat_apple',        'it', 'A1', 'L''uomo mangia una mela rossa.',      'lwɔmo mand͡ʒa una mela rosːa',    '[202,203,211,201,205,214]', 'gender'),
    ('scn_u1_woman_eat_apple',      'it', 'A1', 'La donna mangia una mela rossa.',     'la dɔnːa mand͡ʒa una mela rosːa', '[202,204,211,201,205,214]', 'gender'),
    ('scn_u1_men_eat_apples',       'it', 'A1', 'Gli uomini mangiano le mele.',        'ʎi wɔmini mand͡ʒano le mele',     '[202,203,211,202,205]',     'number'),
    ('scn_u1_women_eat_apples',     'it', 'A1', 'Le donne mangiano le mele.',          'le dɔnːe mand͡ʒano le mele',      '[202,204,211,202,205]',     'number'),
    ('scn_u1_man_eat_apple',        'es', 'A1', 'El hombre come una manzana roja.',    'el ombɾe kome una manθana roxa', '[302,303,311,301,305,314]', 'gender'),
    ('scn_u1_woman_eat_apple',      'es', 'A1', 'La mujer come una manzana roja.',     'la muxeɾ kome una manθana roxa', '[302,304,311,301,305,314]', 'gender'),
    ('scn_u1_men_eat_apples',       'es', 'A1', 'Los hombres comen manzanas.',         'los ombɾes komen manθanas',      '[302,303,311,305]',         'number'),
    ('scn_u1_women_eat_apples',     'es', 'A1', 'Las mujeres comen manzanas.',         'las muxeɾes komen manθanas',     '[302,304,311,305]',         'number'),
    ('scn_u1_man_eat_apple',        'en', 'A1', 'The man is eating a red apple.',      'ðə mæn ɪz iːtɪŋ ə ɹɛd æpəl',     '[402,403,414,411,401,415,405]','gender'),
    ('scn_u1_woman_eat_apple',      'en', 'A1', 'The woman is eating a red apple.',    'ðə wʊmən ɪz iːtɪŋ ə ɹɛd æpəl',   '[402,404,414,411,401,415,405]','gender'),
    ('scn_u1_men_eat_apples',       'en', 'A1', 'The men are eating apples.',          'ðə mɛn ɑɹ iːtɪŋ æpəlz',          '[402,403,414,411,405]',     'number'),
    ('scn_u1_women_eat_apples',     'en', 'A1', 'The women are eating apples.',        'ðə wɪmɪn ɑɹ iːtɪŋ æpəlz',        '[402,404,414,411,405]',     'number'),
    ('scn_u1_man_eat_apple',        'de', 'A1', 'Der Mann isst einen roten Apfel.',    'deːɐ man ʔɪst ʔaɪnən ʁoːtən ʔap͡fəl','[502,503,514,501,520,506]','gender'),
    ('scn_u1_woman_eat_apple',      'de', 'A1', 'Die Frau isst einen roten Apfel.',    'diː fʁaʊ ʔɪst ʔaɪnən ʁoːtən ʔap͡fəl','[502,504,514,501,520,506]','gender'),
    ('scn_u1_men_eat_apples',       'de', 'A1', 'Die Männer essen Äpfel.',             'diː mɛnɐ ʔɛsən ʔɛp͡fəl',          '[502,503,514,506]',         'number'),
    ('scn_u1_women_eat_apples',     'de', 'A1', 'Die Frauen essen Äpfel.',             'diː fʁaʊən ʔɛsən ʔɛp͡fəl',        '[502,504,514,506]',         'number'),
    ('scn_u1_child_eat_bread',      'de', 'A1', 'Das Kind isst Brot.',                 'das kɪnt ʔɪst bʁoːt',            '[502,505,514,508]',         'gender'),
    -- Action contrasts (drink_water)
    ('scn_u1_man_drink_water',      'fr', 'A1', 'L''homme boit de l''eau.',            'lɔm bwa də lo',                  '[102,103,117,125,102,107]', 'action'),
    ('scn_u1_woman_drink_water',    'fr', 'A1', 'La femme boit de l''eau.',            'la fam bwa də lo',               '[102,104,117,125,102,107]', 'action'),
    ('scn_u1_man_drink_water',      'de', 'A1', 'Der Mann trinkt Wasser.',             'deːɐ man tʁɪŋkt vasɐ',           '[502,503,515,507]',         'action'),
    ('scn_u1_woman_drink_water',    'de', 'A1', 'Die Frau trinkt Wasser.',             'diː fʁaʊ tʁɪŋkt vasɐ',           '[502,504,515,507]',         'action'),
    -- Unit 3: Motion vs Static (German Wechselpräpositionen & cross-EFIGS spatial contrast)
    ('scn_u3_woman_walk_into_park', 'de', 'A2', 'Die Frau geht in den Park.',          'diː fʁaʊ ɡeːt ʔɪn deːn paʁk',    '[502,504,516,522,502,511]', 'case_motion'),
    ('scn_u3_woman_walk_in_park',   'de', 'A2', 'Die Frau geht in dem Park.',          'diː fʁaʊ ɡeːt ʔɪn deːm paʁk',    '[502,504,516,522,502,511]', 'case_motion'),
    ('scn_u3_man_put_book_on_table','de', 'A2', 'Der Mann legt das Buch auf den Tisch.','deːɐ man leːkt das buːx ʔaʊf deːn tɪʃ','[502,503,517,502,509,523,502,512]','case_motion'),
    ('scn_u3_book_on_table',        'de', 'A2', 'Das Buch liegt auf dem Tisch.',       'das buːx liːkt ʔaʊf deːm tɪʃ',   '[502,509,518,523,502,512]', 'case_motion'),
    ('scn_u3_woman_walk_into_park', 'fr', 'A2', 'La femme entre dans le parc.',        'la fam ɑ̃tʁ dɑ̃ lə paʁk',          '[102,104,119,124,102,111]', 'case_motion'),
    ('scn_u3_woman_walk_in_park',   'fr', 'A2', 'La femme marche dans le parc.',       'la fam maʁʃ dɑ̃ lə paʁk',         '[102,104,118,124,102,111]', 'case_motion'),
    ('scn_u3_woman_walk_into_park', 'en', 'A2', 'The woman is walking into the park.', 'ðə wʊmən ɪz wɔːkɪŋ ɪntuː ðə pɑɹk','[402,404,414,413,416,402,409]','case_motion'),
    ('scn_u3_woman_walk_in_park',   'en', 'A2', 'The woman is walking in the park.',   'ðə wʊmən ɪz wɔːkɪŋ ɪn ðə pɑɹk',  '[402,404,414,413,402,409]', 'case_motion'),
    ('scn_u3_woman_walk_into_park', 'es', 'A2', 'La mujer va al parque.',              'la muxeɾ ba al paɾke',           '[302,304,313,316,309]',     'case_motion'),
    ('scn_u3_woman_walk_in_park',   'it', 'A2', 'La donna cammina nel parco.',         'la dɔnːa kamːina nel parko',     '[202,204,216,209]',         'case_motion'),
    -- Unit 4: Tense cues & Café
    ('scn_u4_woman_future_coffee',  'fr', 'A2', 'La femme va boire un café.',          'la fam va bwaʁ œ̃ kafe',          '[102,104,117,101,113]',     'tense_cue'),
    ('scn_u4_woman_present_coffee', 'fr', 'A2', 'La femme boit un café.',              'la fam bwa œ̃ kafe',              '[102,104,117,101,113]',     'tense_cue'),
    ('scn_u4_woman_past_coffee',    'fr', 'A2', 'La femme a bu un café.',              'la fam a by œ̃ kafe',             '[102,104,117,101,113]',     'tense_cue'),
    ('scn_u4_cafe_order_drink',     'fr', 'A2', 'Je voudrais un café et un croissant.','ʒə vudʁɛ œ̃ kafe e œ̃ kʁwasɑ̃',     '[126,120,101,113,129,101,114]','register'),
    ('scn_u4_cafe_order_drink',     'de', 'A2', 'Ich möchte einen Kaffee.',            'ʔɪç mœçtə ʔaɪnən kafe',          '[524,525,501,513]',         'register');

-- ============================================================================
-- 7. CURRICULUM SKELETON (Units 1-4, Skills, Lessons, Curated Drills)
-- ============================================================================

INSERT INTO units (unit_id, unit_number, cefr_level, theme_slug, title_en, communicative_goal, shared_scene_tag) VALUES
    ('unit_1', 1, 'A1', 'people_actions',    'People, Actions & Core Identity',     'Identify people, food, and basic present-tense actions through pure visual contrasts.', 'u1'),
    ('unit_2', 2, 'A1', 'objects_colors',    'Objects, Colors & Negation',          'Describe everyday objects with gender/number agreement and negate actions naturally.',  'u2'),
    ('unit_3', 3, 'A2', 'space_motion',      'Space, Motion & City Navigation',     'Distinguish static location from directional motion and spatial prepositions.',         'u3'),
    ('unit_4', 4, 'A2', 'routines_cafe',     'Daily Routines, Time & Café Ordering','Order politely at a café and contrast future, present, and past visual timelines.',    'u4');

INSERT INTO skill_nodes (skill_id, lang_code, unit_id, node_category, skill_code, display_name, cefr_level, contrast_axis, grammar_spec_json) VALUES
    ('sk_u1_gender_number',   NULL, 'unit_1', 'morphosyntax', 'u1_gender_number',      'Articles, Gender & Singular/Plural Agreement', 'A1', 'gender',
     '{"axes":["gender","number"],"targets":{"fr":"le/la/les + silent plural","de":"der/die/das/die","es":"el/la/los/las","it":"il/la/gli/le","en":"a/the + sg/pl"}}'),
    ('sk_u1_core_verbs',      NULL, 'unit_1', 'morphosyntax', 'u1_present_actions',    'Present-Tense Core Actions (Eat / Drink)',     'A1', 'action',
     '{"axes":["action"],"verbs":["eat","drink"]}'),
    ('sk_u2_adj_agreement',   NULL, 'unit_2', 'morphosyntax', 'u2_adj_color_polarity', 'Adjective Concord, Colors & Negation',         'A1', 'adjective_agreement',
     '{"axes":["object_color","adjective_agreement","polarity"]}'),
    ('sk_u3_space_motion',    NULL, 'unit_3', 'morphosyntax', 'u3_space_motion',       'Spatial Prepositions & Directional Motion',    'A2', 'case_motion',
     '{"axes":["case_motion","preposition"]}'),
    ('sk_de_u3_wechselpraep', 'de', 'unit_3', 'morphosyntax', 'de_u3_wechselpraep',    'German Two-Way Prepositions (Acc vs Dat)',     'A2', 'case_motion',
     '{"prepositions":["in","auf","unter"],"directional":"acc","static":"dat"}'),
    ('sk_u4_tense_cafe',      NULL, 'unit_4', 'pragmatics',   'u4_tense_cafe_polite',  'Polite Requests & Past/Present/Future Cues',   'A2', 'tense_cue',
     '{"axes":["tense_cue","register"],"forms":{"fr":"je voudrais + passé composé","de":"ich möchte + mitnehmen"}}'),
    ('sk_fr_u1_liaison',      'fr', 'unit_1', 'phoneme',      'fr_u1_mandatory_liaison','French Mandatory Liaison (les hommes)',       'A1', 'number',
     '{"rule":"liaison_z","example":"les_hommes"}');

INSERT INTO skill_prerequisites (skill_id, prerequisite_skill_id, min_stability_days) VALUES
    ('sk_u1_core_verbs',      'sk_u1_gender_number', 1.5),
    ('sk_u2_adj_agreement',   'sk_u1_gender_number', 2.0),
    ('sk_u3_space_motion',    'sk_u2_adj_agreement', 3.0),
    ('sk_de_u3_wechselpraep', 'sk_u1_gender_number', 3.0),
    ('sk_u4_tense_cafe',      'sk_u3_space_motion',  4.0);

INSERT INTO lessons (lesson_id, unit_id, lesson_order, lesson_type, title_en, contrast_axis, target_skill_id, estimated_minutes) VALUES
    ('les_u1_01_core',      'unit_1', 1, 'core_immersion',       'People & Eating: Gender and Number',        'gender',              'sk_u1_gender_number',   6),
    ('les_u1_02_actions',   'unit_1', 2, 'grammar_contrast',     'Eating vs Drinking Contrast Grid',          'action',              'sk_u1_core_verbs',      5),
    ('les_u2_01_colors',    'unit_2', 1, 'core_immersion',       'Colors, Objects & Agreement',               'adjective_agreement', 'sk_u2_adj_agreement',   6),
    ('les_u3_01_motion',    'unit_3', 1, 'grammar_contrast',     'Into vs In: Motion and Static Space',       'case_motion',         'sk_u3_space_motion',    7),
    ('les_u4_01_timelines', 'unit_4', 1, 'core_immersion',       'Before, Now, After: Coffee Timelines',      'tense_cue',           'sk_u4_tense_cafe',      6),
    ('les_u4_02_milestone', 'unit_4', 2, 'milestone_roleplay',   'Visual Milestone: At the Café',             'register',            'sk_u4_tense_cafe',      8);

INSERT INTO curated_drills (
    drill_id, lesson_id, lang_code, drill_order, drill_format, target_skill_id,
    prompt_scene_id, grid_scene_ids_json, target_sentence, target_ipa,
    target_lemma_ids_json, distractor_sentences_json, is_fallback_safe
) VALUES
    ('drl_u1_fr_01', 'les_u1_01_core', 'fr', 1, 'grid_2x2', 'sk_u1_gender_number',
     'scn_u1_woman_eat_apple',
     '["scn_u1_man_eat_apple","scn_u1_woman_eat_apple","scn_u1_men_eat_apples","scn_u1_women_eat_apples"]',
     'La femme mange une pomme rouge.', 'la fam mɑ̃ʒ yn pɔm ʁuʒ', '[102,104,116,101,106,121]',
     '["L''homme mange une pomme rouge.","Les hommes mangent des pommes.","Les femmes mangent des pommes."]', 1),
    ('drl_u3_de_01', 'les_u3_01_motion', 'de', 1, 'grid_2x2', 'sk_de_u3_wechselpraep',
     'scn_u3_woman_walk_into_park',
     '["scn_u3_woman_walk_into_park","scn_u3_woman_walk_in_park","scn_u3_man_put_book_on_table","scn_u3_book_on_table"]',
     'Die Frau geht in den Park.', 'diː fʁaʊ ɡeːt ʔɪn deːn paʁk', '[502,504,516,522,502,511]',
     '["Die Frau geht in dem Park.","Der Mann legt das Buch auf den Tisch.","Das Buch liegt auf dem Tisch."]', 1);

-- ============================================================================
-- 8. COMPLETE UNIT 4 MILESTONE SCENARIO FRAME SET (French: "Au Café de la Gare")
-- ============================================================================

INSERT INTO milestone_scenarios (
    scenario_id, unit_id, lang_code, title, setting_scene_id,
    persona_name, persona_role, objective_summary, allowed_skill_ids_json, max_turns
) VALUES
    ('ms_u4_cafe_fr', 'unit_4', 'fr', 'Au Café de la Gare', 'scn_u4_cafe_enter_greet',
     'Camille', 'Warm Parisian barista at a morning neighborhood café',
     'Greet the barista politely, order one coffee and one croissant, and ask for the bill.',
     '["sk_u1_gender_number","sk_u1_core_verbs","sk_u2_adj_agreement","sk_u4_tense_cafe"]', 6),
    ('ms_u4_cafe_de', 'unit_4', 'de', 'Im Café am Park', 'scn_u4_cafe_enter_greet',
     'Lukas', 'Friendly Berlin barista at a corner café near the park',
     'Greet the barista, order a coffee to go (mitnehmen), and pay politely.',
     '["sk_u1_gender_number","sk_de_u3_wechselpraep","sk_u4_tense_cafe"]', 6);

-- Insert all 5 frames for ms_u4_cafe_fr first, then wire success/repair transitions
INSERT INTO milestone_frames (
    frame_id, scenario_id, frame_order, scene_id, speaker_role, prompt_text, prompt_ipa,
    expected_intents_json, required_lemma_ids_json, recast_templates_json, is_terminal
) VALUES
    ('mf_u4_cafe_fr_01', 'ms_u4_cafe_fr', 1, 'scn_u4_cafe_enter_greet', 'tutor',
     'Bonjour ! Bienvenue au café. Qu''est-ce que vous prenez ?',
     'bɔ̃ʒuʁ bjɛ̃vəny o kafe kɛskə vu pʁəne',
     '["greet","request_drink"]', '[127,113]',
     '["Très bien ! On dit : Bonjour, je voudrais un café."]', 0),
    ('mf_u4_cafe_fr_02', 'ms_u4_cafe_fr', 2, 'scn_u4_cafe_order_drink', 'tutor',
     'Un café, très bien ! Vous voulez un croissant avec le café ?',
     'œ̃ kafe tʁɛ bjɛ̃ vu vule œ̃ kʁwasɑ̃ avɛk lə kafe',
     '["order_croissant","confirm_polite"]', '[101,114]',
     '["Oui, parfait : Je voudrais un croissant, s''il vous plaît."]', 0),
    ('mf_u4_cafe_fr_03', 'ms_u4_cafe_fr', 3, 'scn_u4_woman_present_coffee', 'tutor',
     'Voilà votre café et votre croissant ! C''est bon ?',
     'vwala vɔtʁ kafe e vɔtʁ kʁwasɑ̃ sɛ bɔ̃',
     '["express_thanks","positive_feedback"]', '[128]',
     '["Merci beaucoup ! Le café est très bon."]', 0),
    ('mf_u4_cafe_fr_04', 'ms_u4_cafe_fr', 4, 'scn_u4_woman_past_coffee', 'tutor',
     'Vous avez fini votre café ? Vous désirez autre chose ?',
     'vu.z‿ave fini vɔtʁ kafe vu deziʁe otʁ ʃoz',
     '["request_bill"]', '[115]',
     '["Bien sûr ! On dit : L''addition, s''il vous plaît."]', 0),
    ('mf_u4_cafe_fr_05', 'ms_u4_cafe_fr', 5, 'scn_u4_cafe_pay_bill', 'tutor',
     'Voilà l''addition : quatre euros. Merci beaucoup et bonne journée !',
     'vwala ladisjɔ̃ katʁ øʁo mɛʁsi boku e bɔn ʒuʁne',
     '["farewell","complete"]', '[128]',
     '[]', 1);

UPDATE milestone_scenarios SET opening_frame_id = 'mf_u4_cafe_fr_01' WHERE scenario_id = 'ms_u4_cafe_fr';
UPDATE milestone_frames SET next_frame_id_success = 'mf_u4_cafe_fr_02', next_frame_id_repair = 'mf_u4_cafe_fr_01' WHERE frame_id = 'mf_u4_cafe_fr_01';
UPDATE milestone_frames SET next_frame_id_success = 'mf_u4_cafe_fr_03', next_frame_id_repair = 'mf_u4_cafe_fr_02' WHERE frame_id = 'mf_u4_cafe_fr_02';
UPDATE milestone_frames SET next_frame_id_success = 'mf_u4_cafe_fr_04', next_frame_id_repair = 'mf_u4_cafe_fr_03' WHERE frame_id = 'mf_u4_cafe_fr_03';
UPDATE milestone_frames SET next_frame_id_success = 'mf_u4_cafe_fr_05', next_frame_id_repair = 'mf_u4_cafe_fr_04' WHERE frame_id = 'mf_u4_cafe_fr_04';

-- ============================================================================
-- 9. LEARNER PROFILE, MULTI-DIMENSIONAL FSRS CARDS & PRONUNCIATION HISTORY
-- ============================================================================

INSERT INTO learner_profiles (
    learner_id, display_name, l1_lang, active_l2_lang, active_dialect,
    current_cefr, daily_goal_minutes, created_at, updated_at
) VALUES
    ('lrn_001', 'Alex', 'en', 'fr', 'fr-FR', 'A1', 15, '2026-12-01T09:00:00Z', '2026-12-26T00:00:00Z');

-- Lexical FSRS cards (Mastered words for French i+1 check + some due cards)
-- Note: lemma 121 ('rouge') is intentionally NOT mastered yet -> acts as the 1 new (i+1) word!
INSERT INTO fsrs_cards (
    learner_id, lang_code, node_type, lemma_id, skill_id, phoneme_id,
    state, stability, difficulty, elapsed_days, scheduled_days, reps, lapses, last_review_at, due_at, created_at
) VALUES
    -- Mastered lexical cards (French)
    ('lrn_001', 'fr', 'lexical', 101, NULL, NULL, 2, 14.5, 3.2, 6.0, 14.0, 6, 0, '2026-12-20T10:00:00Z', '2027-01-03T10:00:00Z', '2026-12-01T09:10:00Z'), -- un/une
    ('lrn_001', 'fr', 'lexical', 102, NULL, NULL, 2, 18.0, 2.8, 5.0, 18.0, 7, 0, '2026-12-21T10:00:00Z', '2027-01-08T10:00:00Z', '2026-12-01T09:10:00Z'), -- le/la
    ('lrn_001', 'fr', 'lexical', 103, NULL, NULL, 2,  4.2, 4.8, 5.0,  4.0, 4, 1, '2026-12-21T10:00:00Z', '2026-12-25T10:00:00Z', '2026-12-02T09:10:00Z'), -- homme (DUE!)
    ('lrn_001', 'fr', 'lexical', 104, NULL, NULL, 2,  9.5, 4.1, 4.0,  9.0, 5, 0, '2026-12-22T10:00:00Z', '2026-12-31T10:00:00Z', '2026-12-02T09:10:00Z'), -- femme
    ('lrn_001', 'fr', 'lexical', 106, NULL, NULL, 2,  3.8, 5.1, 4.5,  3.5, 3, 0, '2026-12-21T12:00:00Z', '2026-12-25T00:00:00Z', '2026-12-03T09:10:00Z'), -- pomme (DUE!)
    ('lrn_001', 'fr', 'lexical', 116, NULL, NULL, 2,  6.2, 4.5, 6.5,  6.0, 4, 0, '2026-12-19T12:00:00Z', '2026-12-25T12:00:00Z', '2026-12-03T09:10:00Z'), -- manger (DUE!)
    ('lrn_001', 'fr', 'lexical', 117, NULL, NULL, 2,  2.5, 6.0, 3.0,  2.5, 3, 1, '2026-12-22T15:00:00Z', '2026-12-25T03:00:00Z', '2026-12-05T09:10:00Z'), -- boire (DUE!)
    ('lrn_001', 'fr', 'lexical', 113, NULL, NULL, 2,  5.0, 4.2, 5.2,  5.0, 4, 0, '2026-12-20T18:00:00Z', '2026-12-25T18:00:00Z', '2026-12-06T09:10:00Z'), -- café (DUE!)
    ('lrn_001', 'fr', 'lexical', 121, NULL, NULL, 0,  0.0, 5.0, 0.0,  0.0, 0, 0, NULL,                   '2026-12-26T00:00:00Z', '2026-12-25T23:00:00Z'), -- rouge (NEW = i+1!)
    -- Due Morphosyntax FSRS cards (French)
    ('lrn_001', 'fr', 'morphosyntax', NULL, 'sk_u1_gender_number', NULL, 2, 3.0, 5.6, 3.5, 3.0, 3, 1, '2026-12-22T09:00:00Z', '2026-12-25T09:00:00Z', '2026-12-02T09:00:00Z'),
    ('lrn_001', 'fr', 'morphosyntax', NULL, 'sk_u1_core_verbs',    NULL, 2, 4.5, 4.9, 5.0, 4.5, 4, 0, '2026-12-21T09:00:00Z', '2026-12-25T21:00:00Z', '2026-12-04T09:00:00Z'),
    ('lrn_001', 'fr', 'morphosyntax', NULL, 'sk_fr_u1_liaison',    NULL, 3, 1.2, 7.1, 2.0, 1.0, 4, 2, '2026-12-24T09:00:00Z', '2026-12-25T09:00:00Z', '2026-12-05T09:00:00Z'),
    -- Due Phoneme Weakness FSRS cards (French: /y/, /ɑ̃/, /ʁ/)
    ('lrn_001', 'fr', 'phoneme', NULL, NULL,  9, 3, 1.0, 7.8, 2.5, 1.0, 5, 2, '2026-12-23T12:00:00Z', '2026-12-24T12:00:00Z', '2026-12-02T09:00:00Z'), -- /y/ (HIGHEST PRIORITY!)
    ('lrn_001', 'fr', 'phoneme', NULL, NULL, 30, 2, 2.2, 6.5, 2.8, 2.2, 3, 1, '2026-12-23T06:00:00Z', '2026-12-25T10:00:00Z', '2026-12-03T09:00:00Z'), -- /ɑ̃/
    ('lrn_001', 'fr', 'phoneme', NULL, NULL, 55, 2, 3.5, 5.9, 4.0, 3.5, 4, 0, '2026-12-22T06:00:00Z', '2026-12-25T18:00:00Z', '2026-12-03T09:00:00Z'); -- /ʁ/

INSERT INTO review_log (
    card_id, learner_id, rating, response_ms, drill_id, modality,
    stability_before, stability_after, difficulty_before, difficulty_after,
    elapsed_days, scheduled_days, reviewed_at
) VALUES
    (1, 'lrn_001', 3, 1420, 'drl_u1_fr_01', 'visual_tap',    10.0, 14.5, 3.4, 3.2, 6.0, 14.0, '2026-12-20T10:00:00Z'),
    (13,'lrn_001', 1, 2890, 'drl_u1_fr_01', 'speech_repeat',  2.1,  1.0, 7.2, 7.8, 2.5,  1.0, '2026-12-23T12:00:00Z');

INSERT INTO pronunciation_history (
    learner_id, lang_code, dialect_code, drill_id, target_sentence, recognized_transcript,
    overall_gop_score, duration_score, stress_score, weakest_phoneme_id, confused_as_phoneme_id,
    phoneme_scores_json, audio_duration_ms, evaluated_at
) VALUES
    ('lrn_001', 'fr', 'fr-FR', 'drl_u1_fr_01',
     'La femme mange une pomme rouge.', 'La femme mange une pomme rouge',
     76.4, 88.0, 84.5, 9, 21,
     '[{"ipa":"l","gop":94},{"ipa":"a","gop":91},{"ipa":"f","gop":92},{"ipa":"a","gop":89},{"ipa":"m","gop":95},{"ipa":"m","gop":93},{"ipa":"ɑ̃","gop":71},{"ipa":"ʒ","gop":85},{"ipa":"y","gop":48,"confused_as":"u"},{"ipa":"n","gop":90},{"ipa":"p","gop":92},{"ipa":"ɔ","gop":86},{"ipa":"m","gop":91},{"ipa":"ʁ","gop":68},{"ipa":"u","gop":90},{"ipa":"ʒ","gop":88}]',
     2340, '2026-12-25T19:15:00Z');

INSERT INTO user_camera_scenes (
    camera_scene_id, learner_id, lang_code, local_image_path,
    vision_tags_json, spatial_relations_json, dominant_colors_json,
    generated_sentence, verified_lemma_ids_json, matched_bank_scene_ids_json,
    is_verified, captured_at
) VALUES
    ('cam_001', 'lrn_001', 'fr', 'camera/lrn_001/desk_cup_001.avif',
     '["cup","table","coffee","white"]',
     '[{"subj":"cup","rel":"on","obj":"table"}]',
     '["#FAFAFA","#5D4037"]',
     'La tasse blanche est sur la table.',
     '[102,110,123,130,102,112]',
     '["scn_u2_cup_white","scn_u2_book_white","scn_u3_book_on_table"]',
     1, '2026-12-25T20:05:00Z');

COMMIT;
