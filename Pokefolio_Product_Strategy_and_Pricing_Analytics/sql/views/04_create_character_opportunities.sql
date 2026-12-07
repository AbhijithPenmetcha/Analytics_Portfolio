-- ============================================================
-- PROJECT: Pokefolio
-- MODULE: Character Intelligence
-- PURPOSE: Digital assortment opportunity prioritization
-- GRAIN: One row per eligible Pokemon species
-- RECENT ANALYSIS PERIOD: 2024-2025
-- ============================================================

BEGIN;

CREATE MATERIALIZED VIEW dashboard.mv_character_opportunities AS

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

WITH DATA;


-- ============================================================
-- INDEXES
-- ============================================================

CREATE UNIQUE INDEX ux_mv_character_opportunities_pokemon_id
ON dashboard.mv_character_opportunities (pokemon_id);


CREATE INDEX ix_mv_character_opportunities_priority_rank
ON dashboard.mv_character_opportunities (priority_rank);


-- ============================================================
-- DOCUMENTATION
-- ============================================================

COMMENT ON MATERIALIZED VIEW
    dashboard.mv_character_opportunities
IS
    'Digital assortment prioritization for species with no mapped
    digital representation and qualifying physical expansion
    appearances during 2024-2025. Weighted percentile score:
    50% recent fractional representation, 30% expansion breadth,
    20% historical fractional representation.
    Not a forecast of consumer demand.';


ANALYZE dashboard.mv_character_opportunities;

COMMIT;