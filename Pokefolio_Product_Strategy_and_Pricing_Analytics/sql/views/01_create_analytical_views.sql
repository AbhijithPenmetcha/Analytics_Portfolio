
/*
Project: Pokéfolio
File: 01_create_analytical_views.sql
Purpose: Reusable analytical layer for SQL and Power BI

Design principles:
1. Preserve original source values.
2. Explicitly define analytical grain.
3. Prevent join fan-out.
4. Preserve missing data.
5. Separate physical and digital products.
6. Expose data quality limitations.
*/

BEGIN;

CREATE SCHEMA IF NOT EXISTS analytics;


-- =========================================================
-- VIEW 1: CARD PORTFOLIO
-- Grain: One row per unique card
-- =========================================================

CREATE OR REPLACE VIEW analytics.vw_card_portfolio AS

WITH species_summary AS (

    SELECT
        b.card_id,
        COUNT(*) AS species_count,
        STRING_AGG(
            p.pokemon_name,
            ', ' ORDER BY p.pokemon_id
        ) AS pokemon_names
    FROM bridge_card_pokemon b
    JOIN dim_pokemon p
        ON b.pokemon_id = p.pokemon_id
    GROUP BY b.card_id

),

type_summary AS (

    SELECT
        b.card_id,
        COUNT(*) AS tcg_type_count,
        STRING_AGG(
            t.type_name,
            ', ' ORDER BY t.type_name
        ) AS tcg_types
    FROM bridge_card_types b
    JOIN dim_types t
        ON b.type_id = t.type_id
    GROUP BY b.card_id

),

variant_summary AS (

    SELECT
        card_id,
        COUNT(*) AS variant_count,
        COUNT(DISTINCT variant_type)
            AS distinct_variant_types,
        BOOL_OR(variant_type = 'holo')
            AS has_holo_variant,
        BOOL_OR(variant_type = 'reverse')
            AS has_reverse_variant,
        BOOL_OR(variant_type = 'normal')
            AS has_normal_variant
    FROM card_variants
    GROUP BY card_id

)

SELECT
    c.card_id,
    c.local_id,
    c.card_name,
    c.set_id,
    s.set_name,
    sr.series_id,
    sr.series_name,
    s.product_format,
    s.release_date,
    EXTRACT(YEAR FROM s.release_date)::INTEGER
        AS release_year,

    CASE
        WHEN s.release_date IS NULL THEN FALSE
        WHEN s.release_date < DATE '1998-01-01'
            THEN FALSE
        WHEN EXTRACT(MONTH FROM s.release_date) = 1
         AND EXTRACT(DAY FROM s.release_date) = 1
            THEN FALSE
        ELSE TRUE
    END AS release_date_quality_pass,

    CASE
        WHEN s.product_format = 'Digital'
         AND s.set_name ILIKE '%promo%'
            THEN 'Digital promotional'
        WHEN s.product_format = 'Digital'
            THEN 'Digital expansions'
        WHEN sr.series_id = 'mc'
            THEN 'McDonald''s collections'
        WHEN sr.series_id = 'tk'
          OR s.set_name IN (
              'My First Battle',
              'Kalos Starter Set'
          )
            THEN 'Trainer and starter products'
        WHEN sr.series_id = 'pop'
            THEN 'POP collections'
        WHEN s.set_name ILIKE '%promo%'
            THEN 'Physical promotional'
        WHEN s.set_id IN ('jumbo', 'rc', 'sp')
            THEN 'Specialty collections'
        ELSE 'Other physical expansions'
    END AS product_segment,

    c.category AS category_source,

    CASE
        WHEN c.category = 'Pokemon' THEN 'Pokémon'
        ELSE c.category
    END AS card_category,

    c.rarity AS rarity_source,

    CASE LOWER(TRIM(c.rarity))
        WHEN 'double rare' THEN 'Double Rare'
        WHEN 'hyper rare' THEN 'Hyper Rare'
        WHEN 'illustration rare'
            THEN 'Illustration Rare'
        WHEN 'special illustration rare'
            THEN 'Special Illustration Rare'
        WHEN 'shiny rare' THEN 'Shiny Rare'
        WHEN 'shiny rare v' THEN 'Shiny Rare V'
        WHEN 'shiny rare vmax' THEN 'Shiny Rare VMAX'
        ELSE TRIM(c.rarity)
    END AS rarity,

    COALESCE(
        LOWER(TRIM(c.rarity)) = 'none',
        FALSE
    ) AS rarity_none_flag,

    COALESCE(
        c.rarity ILIKE '%promo%',
        FALSE
    ) AS promo_rarity_flag,

    COALESCE(
        s.set_name ILIKE '%promo%',
        FALSE
    ) AS promo_set_name_flag,

    c.illustrator AS illustrator_source,

    CASE LOWER(TRIM(c.illustrator))
        WHEN 'takuyoa' THEN 'takuyoa'
        WHEN 'saino misaki' THEN 'saino misaki'
        ELSE NULLIF(TRIM(c.illustrator), '')
    END AS illustrator,

    NULLIF(TRIM(c.illustrator), '') IS NOT NULL
        AS has_illustrator,

    c.hp AS hp_source,

    CASE
        WHEN c.category = 'Pokemon' THEN c.hp
    END AS pokemon_hp,

    c.stage AS stage_source,

    CASE
        WHEN c.category <> 'Pokemon' THEN NULL
        WHEN c.stage = 'Stage1' THEN 'Stage 1'
        WHEN c.stage = 'Stage2' THEN 'Stage 2'
        ELSE c.stage
    END AS pokemon_stage,

    c.evolves_from,
    c.retreat_cost AS retreat_cost_source,

    CASE
        WHEN c.category = 'Pokemon'
            THEN c.retreat_cost
    END AS pokemon_retreat_cost,

    c.regulation_mark AS regulation_mark_source,

    NULLIF(
        UPPER(TRIM(c.regulation_mark)),
        'NONE'
    ) AS regulation_mark,

    COALESCE(ps.species_count, 0)
        AS species_count,

    ps.pokemon_names,

    COALESCE(ps.species_count, 0) > 0
        AS has_species_mapping,

    COALESCE(ps.species_count, 0) > 1
        AS multi_species_flag,

    COALESCE(ts.tcg_type_count, 0)
        AS tcg_type_count,

    ts.tcg_types,

    COALESCE(vs.variant_count, 0)
        AS documented_variant_count,

    COALESCE(vs.distinct_variant_types, 0)
        AS distinct_variant_types,

    vs.card_id IS NOT NULL
        AS has_variant_documentation,

    vs.has_holo_variant,
    vs.has_reverse_variant,
    vs.has_normal_variant

FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
JOIN dim_series sr
    ON s.series_id = sr.series_id
LEFT JOIN species_summary ps
    ON c.card_id = ps.card_id
LEFT JOIN type_summary ts
    ON c.card_id = ts.card_id
LEFT JOIN variant_summary vs
    ON c.card_id = vs.card_id;


-- =========================================================
-- VIEW 2: EXPANSION PORTFOLIO
-- Grain: One row per expansion, including empty expansions
-- =========================================================

CREATE OR REPLACE VIEW analytics.vw_expansion_portfolio AS

SELECT
    s.set_id,
    s.set_name,
    sr.series_id,
    sr.series_name,
    s.product_format,
    s.release_date,

    EXTRACT(YEAR FROM s.release_date)::INTEGER
        AS release_year,

    CASE
        WHEN s.release_date IS NULL THEN FALSE
        WHEN s.release_date < DATE '1998-01-01'
            THEN FALSE
        WHEN EXTRACT(MONTH FROM s.release_date) = 1
         AND EXTRACT(DAY FROM s.release_date) = 1
            THEN FALSE
        ELSE TRUE
    END AS release_date_quality_pass,

    CASE
        WHEN s.product_format = 'Digital'
         AND s.set_name ILIKE '%promo%'
            THEN 'Digital promotional'
        WHEN s.product_format = 'Digital'
            THEN 'Digital expansions'
        WHEN sr.series_id = 'mc'
            THEN 'McDonald''s collections'
        WHEN sr.series_id = 'tk'
          OR s.set_name IN (
              'My First Battle',
              'Kalos Starter Set'
          )
            THEN 'Trainer and starter products'
        WHEN sr.series_id = 'pop'
            THEN 'POP collections'
        WHEN s.set_name ILIKE '%promo%'
            THEN 'Physical promotional'
        WHEN s.set_id IN ('jumbo', 'rc', 'sp')
            THEN 'Specialty collections'
        ELSE 'Other physical expansions'
    END AS product_segment,

    s.standard_legal,
    s.expanded_legal,
    s.official_card_count,
    s.total_card_count AS reported_card_count,

    COUNT(c.card_id) AS actual_card_count,

    s.total_card_count - COUNT(c.card_id)
        AS catalogue_count_difference,

    CASE
        WHEN s.total_card_count IS NULL
            THEN 'Reported count unavailable'
        WHEN s.total_card_count = COUNT(c.card_id)
            THEN 'Reconciled'
        ELSE 'Count discrepancy'
    END AS catalogue_status,

    ROUND(
        100.0 * COUNT(c.card_id)
        / NULLIF(s.total_card_count, 0),
        2
    ) AS catalogue_coverage_pct,

    COUNT(c.card_id) FILTER (
        WHERE c.category_source = 'Pokemon'
    ) AS pokemon_cards,

    COUNT(c.card_id) FILTER (
        WHERE c.category_source = 'Trainer'
    ) AS trainer_cards,

    COUNT(c.card_id) FILTER (
        WHERE c.category_source = 'Energy'
    ) AS energy_cards,

    COUNT(c.card_id) FILTER (
        WHERE c.promo_rarity_flag
    ) AS promo_rarity_cards,

    COUNT(DISTINCT c.illustrator)
        AS distinct_illustrators,

    COUNT(c.card_id) FILTER (
        WHERE c.has_illustrator
    ) AS cards_with_illustrators,

    ROUND(
        100.0 * COUNT(c.card_id) FILTER (
            WHERE c.has_illustrator
        ) / NULLIF(COUNT(c.card_id), 0),
        2
    ) AS illustrator_coverage_pct,

    COUNT(c.card_id) FILTER (
        WHERE c.has_variant_documentation
    ) AS cards_with_variant_documentation,

    COALESCE(
        SUM(c.documented_variant_count), 0
    ) AS documented_variant_count,

    ROUND(
        100.0 * COUNT(c.card_id) FILTER (
            WHERE c.has_variant_documentation
        ) / NULLIF(COUNT(c.card_id), 0),
        2
    ) AS variant_coverage_pct

FROM dim_sets s
JOIN dim_series sr
    ON s.series_id = sr.series_id
LEFT JOIN analytics.vw_card_portfolio c
    ON s.set_id = c.set_id
GROUP BY
    s.set_id,
    sr.series_id,
    sr.series_name;


-- =========================================================
-- VIEW 3: CHARACTER RELATIONSHIPS
-- Grain: One row per card-Pokemon species relationship
-- =========================================================

CREATE OR REPLACE VIEW analytics.vw_character_relationships AS

SELECT
    b.card_id,
    b.pokemon_id,
    p.pokemon_name,
    p.species_category,
    p.generation,
    p.is_legendary,
    p.is_mythical,
    p.base_stat_total,
    c.card_name,
    c.set_id,
    c.set_name,
    c.series_id,
    c.series_name,
    c.product_format,
    c.product_segment,
    c.release_date,
    c.release_year,
    c.release_date_quality_pass,
    c.card_category,
    c.category_source,
    c.rarity,
    c.promo_rarity_flag,
    c.promo_set_name_flag,
    c.species_count,

    1.0 / NULLIF(c.species_count, 0)
        AS fractional_card_weight

FROM bridge_card_pokemon b
JOIN dim_pokemon p
    ON b.pokemon_id = p.pokemon_id
JOIN analytics.vw_card_portfolio c
    ON b.card_id = c.card_id;


-- =========================================================
-- VIEW 4: POKEMON REPRESENTATION
-- Grain: One row per Pokemon species
-- =========================================================

CREATE OR REPLACE VIEW analytics.vw_pokemon_representation AS

WITH game_types AS (

    SELECT
        b.pokemon_id,

        MAX(t.type_name) FILTER (
            WHERE b.type_slot = 1
        ) AS primary_game_type,

        MAX(t.type_name) FILTER (
            WHERE b.type_slot = 2
        ) AS secondary_game_type

    FROM bridge_pokemon_types b
    JOIN dim_types t
        ON b.type_id = t.type_id
    GROUP BY b.pokemon_id

),

representation AS (

    SELECT
        pokemon_id,

        COUNT(DISTINCT card_id)
            AS total_cards,

        COUNT(DISTINCT card_id) FILTER (
            WHERE product_format = 'Physical'
        ) AS physical_cards,

        COUNT(DISTINCT card_id) FILTER (
            WHERE product_format = 'Digital'
        ) AS digital_cards,

        SUM(fractional_card_weight)
            AS fractional_card_count,

        COUNT(DISTINCT set_id) FILTER (
            WHERE product_format = 'Physical'
        ) AS physical_expansions,

        COUNT(DISTINCT set_id) FILTER (
            WHERE product_format = 'Digital'
        ) AS digital_expansions,

        COUNT(DISTINCT card_id) FILTER (
            WHERE promo_set_name_flag
              AND product_format = 'Physical'
        ) AS physical_promotional_cards,

        MIN(release_date) FILTER (
            WHERE product_format = 'Physical'
              AND release_date_quality_pass
        ) AS earliest_physical_set_date,

        MAX(release_date) FILTER (
            WHERE product_format = 'Physical'
              AND release_date_quality_pass
        ) AS latest_physical_set_date

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
    GROUP BY pokemon_id

)

SELECT
    p.pokemon_id,
    p.pokemon_name,
    p.species_category,
    p.generation,
    p.color,
    p.shape,
    p.habitat,
    p.is_legendary,
    p.is_mythical,
    p.is_baby,
    p.evolves_from_id,
    p.capture_rate,
    p.height_m,
    p.weight_kg,
    p.base_hp,
    p.base_attack,
    p.base_defense,
    p.base_special_attack,
    p.base_special_defense,
    p.base_speed,
    p.base_stat_total,
    gt.primary_game_type,
    gt.secondary_game_type,

    COALESCE(r.total_cards, 0)
        AS total_cards,

    COALESCE(r.physical_cards, 0)
        AS physical_cards,

    COALESCE(r.digital_cards, 0)
        AS digital_cards,

    COALESCE(r.fractional_card_count, 0)
        AS fractional_card_count,

    COALESCE(r.physical_expansions, 0)
        AS physical_expansions,

    COALESCE(r.digital_expansions, 0)
        AS digital_expansions,

    COALESCE(r.physical_promotional_cards, 0)
        AS physical_promotional_cards,

    COALESCE(r.physical_cards, 0) > 0
        AS represented_physically,

    COALESCE(r.digital_cards, 0) > 0
        AS represented_digitally,

    CASE
        WHEN COALESCE(r.physical_cards, 0) > 0
         AND COALESCE(r.digital_cards, 0) > 0
            THEN 'Both formats'
        WHEN COALESCE(r.physical_cards, 0) > 0
            THEN 'Physical only'
        WHEN COALESCE(r.digital_cards, 0) > 0
            THEN 'Digital only'
        ELSE 'Not represented'
    END AS representation_segment,

    r.earliest_physical_set_date,
    r.latest_physical_set_date

FROM dim_pokemon p
LEFT JOIN game_types gt
    ON p.pokemon_id = gt.pokemon_id
LEFT JOIN representation r
    ON p.pokemon_id = r.pokemon_id;


-- =========================================================
-- VIEW 5: ILLUSTRATOR PORTFOLIO
-- Grain: One row per illustrator and product format
-- =========================================================

CREATE OR REPLACE VIEW analytics.vw_illustrator_portfolio AS

SELECT
    illustrator,
    product_format,

    COUNT(*) AS illustrated_cards,

    COUNT(DISTINCT set_id)
        AS expansions_illustrated,

    COUNT(DISTINCT series_id)
        AS series_illustrated,

    COUNT(*) FILTER (
        WHERE category_source = 'Pokemon'
    ) AS pokemon_cards,

    COUNT(*) FILTER (
        WHERE category_source = 'Trainer'
    ) AS trainer_cards,

    COUNT(*) FILTER (
        WHERE category_source = 'Energy'
    ) AS energy_cards,

    COUNT(*) FILTER (
        WHERE promo_set_name_flag
    ) AS promotional_collection_cards,

    MIN(release_date) FILTER (
        WHERE release_date_quality_pass
    ) AS earliest_documented_set_date,

    MAX(release_date) FILTER (
        WHERE release_date_quality_pass
    ) AS latest_documented_set_date

FROM analytics.vw_card_portfolio
WHERE has_illustrator
GROUP BY illustrator, product_format;


-- =========================================================
-- VIEW 6: VARIANT PORTFOLIO
-- Grain: One row per documented variant
-- =========================================================

CREATE OR REPLACE VIEW analytics.vw_variant_portfolio AS

SELECT
    v.variant_id,
    v.card_id,
    c.card_name,
    c.set_id,
    c.set_name,
    c.series_id,
    c.series_name,
    c.product_format,
    c.product_segment,
    c.release_date,
    c.release_year,
    c.release_date_quality_pass,
    c.card_category,
    c.rarity,
    v.variant_type,
    v.foil,
    v.stamp,
    v.variant_attributes,

    COALESCE(CARDINALITY(v.stamp), 0) > 0
        AS has_stamp,

    v.foil IS NOT NULL
        AS has_specific_foil,

    v.variant_attributes <> '{}'::JSONB
        AS has_additional_attributes

FROM card_variants v
JOIN analytics.vw_card_portfolio c
    ON v.card_id = c.card_id;


-- =========================================================
-- VIEW DOCUMENTATION
-- =========================================================

COMMENT ON VIEW analytics.vw_card_portfolio IS
'One row per card. Standardized attributes and pre-aggregated relationships.';

COMMENT ON VIEW analytics.vw_expansion_portfolio IS
'One row per expansion. Includes empty expansions and catalogue quality flags.';

COMMENT ON VIEW analytics.vw_character_relationships IS
'One row per card-species relationship. Includes fractional card weights.';

COMMENT ON VIEW analytics.vw_pokemon_representation IS
'One row per Pokemon species. Representation based on Pokemon-category cards.';

COMMENT ON VIEW analytics.vw_illustrator_portfolio IS
'One row per documented illustrator and product format.';

COMMENT ON VIEW analytics.vw_variant_portfolio IS
'One row per documented variant. Missing documentation is not absence of variants.';

COMMIT;
