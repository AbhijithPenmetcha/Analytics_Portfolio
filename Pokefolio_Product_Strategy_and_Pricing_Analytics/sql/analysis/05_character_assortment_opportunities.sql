
/*
Project: Pokéfolio
File: 05_character_assortment_opportunities.sql

Business objective:
Identify character assortment research candidates
using recent representation, cross-format gaps
and transparent prioritization metrics.

These metrics measure catalogue representation,
not consumer demand or expected financial returns.
*/


-- =========================================================
-- QUERY 1: Same-period generation representation
-- Completed years 2024-2025
-- =========================================================

WITH generation_baseline AS (

    SELECT
        generation,
        COUNT(*) AS species_count,

        COUNT(*)::NUMERIC
        / SUM(COUNT(*)) OVER ()
            AS baseline_share

    FROM dim_pokemon
    GROUP BY generation

),

recent_representation AS (

    SELECT
        r.product_format,
        r.generation,

        COUNT(DISTINCT r.pokemon_id)
            AS represented_species,

        SUM(r.fractional_card_weight)
            AS fractional_cards

    FROM analytics.vw_character_relationships r
    JOIN analytics.vw_expansion_portfolio e
        ON r.set_id = e.set_id

    WHERE r.category_source = 'Pokemon'
      AND e.release_date_quality_pass
      AND e.release_year BETWEEN 2024 AND 2025
      AND e.product_segment IN (
          'Other physical expansions',
          'Digital expansions'
      )

    GROUP BY r.product_format, r.generation

),

formats AS (

    SELECT DISTINCT product_format
    FROM analytics.vw_card_portfolio

),

complete_grid AS (

    SELECT
        f.product_format,
        g.generation,
        g.species_count,
        g.baseline_share,

        COALESCE(r.represented_species, 0)
            AS represented_species,

        COALESCE(r.fractional_cards, 0)
            AS fractional_cards

    FROM generation_baseline g
    CROSS JOIN formats f
    LEFT JOIN recent_representation r
        ON f.product_format = r.product_format
       AND g.generation = r.generation

),

generation_shares AS (

    SELECT
        *,

        fractional_cards
        / NULLIF(
            SUM(fractional_cards) OVER (
                PARTITION BY product_format
            ), 0
        ) AS card_share

    FROM complete_grid

)

SELECT
    product_format,
    generation,
    species_count,
    represented_species,

    ROUND(
        100.0 * represented_species
        / species_count, 2
    ) AS species_coverage_pct,

    ROUND(fractional_cards, 4)
        AS fractional_cards,

    ROUND(100 * card_share, 2)
        AS card_share_pct,

    ROUND(
        card_share / NULLIF(baseline_share, 0),
        3
    ) AS representation_index

FROM generation_shares
ORDER BY product_format, representation_index DESC;


-- =========================================================
-- QUERY 2: Historical versus recent physical positioning
-- =========================================================

WITH historical_counts AS (

    SELECT
        pokemon_id,

        SUM(fractional_card_weight)
            AS historical_cards

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
      AND product_format = 'Physical'
    GROUP BY pokemon_id

),

recent_counts AS (

    SELECT
        r.pokemon_id,

        SUM(r.fractional_card_weight)
            AS recent_cards,

        COUNT(DISTINCT r.set_id)
            AS recent_sets

    FROM analytics.vw_character_relationships r
    JOIN analytics.vw_expansion_portfolio e
        ON r.set_id = e.set_id

    WHERE r.category_source = 'Pokemon'
      AND r.product_format = 'Physical'
      AND e.release_date_quality_pass
      AND e.release_year BETWEEN 2024 AND 2025
      AND e.product_segment =
          'Other physical expansions'

    GROUP BY r.pokemon_id

),

character_shares AS (

    SELECT
        p.pokemon_id,
        p.pokemon_name,
        p.generation,

        COALESCE(h.historical_cards, 0)
            AS historical_cards,

        COALESCE(r.recent_cards, 0)
            AS recent_cards,

        COALESCE(r.recent_sets, 0)
            AS recent_sets,

        COALESCE(h.historical_cards, 0)
        / NULLIF(
            SUM(h.historical_cards) OVER (), 0
        ) AS historical_share,

        COALESCE(r.recent_cards, 0)
        / NULLIF(
            SUM(r.recent_cards) OVER (), 0
        ) AS recent_share

    FROM dim_pokemon p
    LEFT JOIN historical_counts h
        ON p.pokemon_id = h.pokemon_id
    LEFT JOIN recent_counts r
        ON p.pokemon_id = r.pokemon_id

)

SELECT
    pokemon_id,
    pokemon_name,
    generation,

    ROUND(historical_cards, 4)
        AS historical_fractional_cards,

    ROUND(recent_cards, 4)
        AS recent_fractional_cards,

    recent_sets,

    ROUND(100 * historical_share, 4)
        AS historical_share_pct,

    ROUND(100 * recent_share, 4)
        AS recent_share_pct,

    ROUND(
        recent_share / NULLIF(historical_share, 0),
        3
    ) AS recent_representation_index,

    ROUND(
        100 * (recent_share - historical_share),
        4
    ) AS share_change_pp

FROM character_shares
ORDER BY recent_cards DESC, pokemon_id;


-- =========================================================
-- QUERY 3: Digital representation gap segmentation
-- =========================================================

WITH recent_physical AS (

    SELECT
        r.pokemon_id,

        COUNT(DISTINCT r.card_id)
            AS recent_physical_cards,

        COUNT(DISTINCT r.set_id)
            AS recent_physical_sets,

        SUM(r.fractional_card_weight)
            AS recent_fractional_cards

    FROM analytics.vw_character_relationships r
    JOIN analytics.vw_expansion_portfolio e
        ON r.set_id = e.set_id

    WHERE r.category_source = 'Pokemon'
      AND r.product_format = 'Physical'
      AND e.release_date_quality_pass
      AND e.release_year BETWEEN 2024 AND 2025
      AND e.product_segment =
          'Other physical expansions'

    GROUP BY r.pokemon_id

),

character_segments AS (

    SELECT
        p.pokemon_id,
        p.pokemon_name,
        p.generation,
        p.physical_cards,
        p.digital_cards,

        COALESCE(r.recent_physical_cards, 0)
            AS recent_physical_cards,

        COALESCE(r.recent_physical_sets, 0)
            AS recent_physical_sets,

        COALESCE(r.recent_fractional_cards, 0)
            AS recent_fractional_cards,

        CASE
            WHEN p.digital_cards = 0
             AND COALESCE(r.recent_physical_sets, 0) >= 2
                THEN 'A - Recent recurring, digital gap'

            WHEN p.digital_cards = 0
             AND COALESCE(r.recent_physical_sets, 0) = 1
                THEN 'B - Recent single set, digital gap'

            WHEN p.digital_cards = 0
                THEN 'C - Historical only, digital gap'

            ELSE 'D - Already digitally represented'
        END AS opportunity_segment

    FROM analytics.vw_pokemon_representation p
    LEFT JOIN recent_physical r
        ON p.pokemon_id = r.pokemon_id

)

SELECT
    opportunity_segment,
    COUNT(*) AS species_count,
    SUM(physical_cards) AS historical_physical_counts,
    SUM(digital_cards) AS digital_counts,
    SUM(recent_physical_cards) AS recent_physical_counts,

    ROUND(
        SUM(recent_fractional_cards), 4
    ) AS recent_fractional_cards,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (),
        2
    ) AS species_share_pct

FROM character_segments
GROUP BY opportunity_segment
ORDER BY opportunity_segment;


-- =========================================================
-- QUERY 4: Weighted character research priority score
--
-- Eligibility:
-- No mapped digital cards
-- At least one physical expansion in 2024-2025
--
-- Weights:
-- 50% recent fractional representation
-- 30% recent expansion breadth
-- 20% historical fractional representation
-- =========================================================

WITH historical_counts AS (

    SELECT
        pokemon_id,
        SUM(fractional_card_weight)
            AS historical_fractional_cards

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
      AND product_format = 'Physical'
    GROUP BY pokemon_id

),

recent_counts AS (

    SELECT
        r.pokemon_id,

        COUNT(DISTINCT r.card_id)
            AS recent_physical_cards,

        COUNT(DISTINCT r.set_id)
            AS recent_physical_sets,

        SUM(r.fractional_card_weight)
            AS recent_fractional_cards

    FROM analytics.vw_character_relationships r
    JOIN analytics.vw_expansion_portfolio e
        ON r.set_id = e.set_id

    WHERE r.category_source = 'Pokemon'
      AND r.product_format = 'Physical'
      AND e.release_date_quality_pass
      AND e.release_year BETWEEN 2024 AND 2025
      AND e.product_segment =
          'Other physical expansions'

    GROUP BY r.pokemon_id

),

eligible_candidates AS (

    SELECT
        p.pokemon_id,
        p.pokemon_name,
        p.generation,
        p.physical_cards,
        p.digital_cards,

        h.historical_fractional_cards,
        r.recent_physical_cards,
        r.recent_physical_sets,
        r.recent_fractional_cards

    FROM analytics.vw_pokemon_representation p
    JOIN recent_counts r
        ON p.pokemon_id = r.pokemon_id
    JOIN historical_counts h
        ON p.pokemon_id = h.pokemon_id

    WHERE p.digital_cards = 0

),

normalized_scores AS (

    SELECT
        *,

        CUME_DIST() OVER (
            ORDER BY recent_fractional_cards
        )::NUMERIC AS recent_score,

        CUME_DIST() OVER (
            ORDER BY recent_physical_sets
        )::NUMERIC AS breadth_score,

        CUME_DIST() OVER (
            ORDER BY historical_fractional_cards
        )::NUMERIC AS historical_score

    FROM eligible_candidates

),

weighted_scores AS (

    SELECT
        *,

        100 * (
            0.50 * recent_score
          + 0.30 * breadth_score
          + 0.20 * historical_score
        ) AS priority_score

    FROM normalized_scores

)

SELECT
    DENSE_RANK() OVER (
        ORDER BY priority_score DESC
    ) AS priority_rank,

    pokemon_id,
    pokemon_name,
    generation,
    physical_cards,
    digital_cards,
    recent_physical_cards,
    recent_physical_sets,

    ROUND(recent_fractional_cards, 4)
        AS recent_fractional_cards,

    ROUND(historical_fractional_cards, 4)
        AS historical_fractional_cards,

    ROUND(100 * recent_score, 2)
        AS recent_score,

    ROUND(100 * breadth_score, 2)
        AS breadth_score,

    ROUND(100 * historical_score, 2)
        AS historical_score,

    ROUND(priority_score, 2)
        AS priority_score

FROM weighted_scores
ORDER BY priority_rank, pokemon_id;


-- =========================================================
-- QUERY 5: Priority score sensitivity analysis
-- Test alternative strategic weighting assumptions
-- =========================================================

WITH historical_counts AS (

    SELECT
        pokemon_id,
        SUM(fractional_card_weight)
            AS historical_fractional_cards

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
      AND product_format = 'Physical'
    GROUP BY pokemon_id

),

recent_counts AS (

    SELECT
        r.pokemon_id,

        COUNT(DISTINCT r.set_id)
            AS recent_physical_sets,

        SUM(r.fractional_card_weight)
            AS recent_fractional_cards

    FROM analytics.vw_character_relationships r
    JOIN analytics.vw_expansion_portfolio e
        ON r.set_id = e.set_id

    WHERE r.category_source = 'Pokemon'
      AND r.product_format = 'Physical'
      AND e.release_date_quality_pass
      AND e.release_year BETWEEN 2024 AND 2025
      AND e.product_segment =
          'Other physical expansions'

    GROUP BY r.pokemon_id

),

eligible_candidates AS (

    SELECT
        p.pokemon_id,
        p.pokemon_name,
        p.generation,

        r.recent_fractional_cards,
        r.recent_physical_sets,
        h.historical_fractional_cards

    FROM analytics.vw_pokemon_representation p
    JOIN recent_counts r
        ON p.pokemon_id = r.pokemon_id
    JOIN historical_counts h
        ON p.pokemon_id = h.pokemon_id

    WHERE p.digital_cards = 0

),

normalized_scores AS (

    SELECT
        *,

        CUME_DIST() OVER (
            ORDER BY recent_fractional_cards
        )::NUMERIC AS recent_score,

        CUME_DIST() OVER (
            ORDER BY recent_physical_sets
        )::NUMERIC AS breadth_score,

        CUME_DIST() OVER (
            ORDER BY historical_fractional_cards
        )::NUMERIC AS historical_score

    FROM eligible_candidates

),

scenario_weights AS (

    SELECT *
    FROM (
        VALUES
            ('Base', 0.50, 0.30, 0.20),
            ('Recency focused', 0.70, 0.20, 0.10),
            ('Breadth focused', 0.30, 0.60, 0.10),
            ('Legacy focused', 0.30, 0.20, 0.50)
    ) AS w (
        scenario,
        recent_weight,
        breadth_weight,
        historical_weight
    )

),

scenario_scores AS (

    SELECT
        n.pokemon_id,
        n.pokemon_name,
        n.generation,
        w.scenario,

        100 * (
            n.recent_score * w.recent_weight
          + n.breadth_score * w.breadth_weight
          + n.historical_score * w.historical_weight
        ) AS scenario_score

    FROM normalized_scores n
    CROSS JOIN scenario_weights w

),

scenario_ranks AS (

    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY scenario
            ORDER BY scenario_score DESC, pokemon_id
        ) AS scenario_rank

    FROM scenario_scores

)

SELECT
    pokemon_id,
    pokemon_name,
    generation,

    MAX(scenario_rank) FILTER (
        WHERE scenario = 'Base'
    ) AS base_rank,

    MAX(scenario_rank) FILTER (
        WHERE scenario = 'Recency focused'
    ) AS recency_rank,

    MAX(scenario_rank) FILTER (
        WHERE scenario = 'Breadth focused'
    ) AS breadth_rank,

    MAX(scenario_rank) FILTER (
        WHERE scenario = 'Legacy focused'
    ) AS legacy_rank,

    ROUND(AVG(scenario_rank), 2)
        AS average_rank,

    MIN(scenario_rank) AS best_rank,
    MAX(scenario_rank) AS worst_rank,

    MAX(scenario_rank) - MIN(scenario_rank)
        AS rank_range,

    COUNT(*) FILTER (
        WHERE scenario_rank <= 10
    ) AS top_10_scenario_count

FROM scenario_ranks
GROUP BY pokemon_id, pokemon_name, generation
ORDER BY
    top_10_scenario_count DESC,
    average_rank,
    pokemon_id;
