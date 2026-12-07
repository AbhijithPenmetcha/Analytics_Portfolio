
/*
Project: Pokéfolio
File: 07_illustrator_and_promotional_strategy.sql

Business objective:
Evaluate creative contributor concentration,
illustrator specialization, cross-format participation
and promotional character allocation.
*/


-- =========================================================
-- QUERY 1: Illustrator portfolio rankings
-- =========================================================

WITH illustrator_counts AS (

    SELECT
        illustrator,
        product_format,
        illustrated_cards,
        expansions_illustrated,
        series_illustrated,
        pokemon_cards,
        trainer_cards,
        energy_cards,
        promotional_collection_cards,
        earliest_documented_set_date,
        latest_documented_set_date,

        illustrated_cards::NUMERIC
        / SUM(illustrated_cards) OVER (
            PARTITION BY product_format
        ) AS illustrator_share

    FROM analytics.vw_illustrator_portfolio

)

SELECT
    *,

    ROUND(
        100 * illustrator_share, 4
    ) AS illustrator_share_pct,

    ROUND(
        illustrated_cards::NUMERIC
        / NULLIF(expansions_illustrated, 0),
        2
    ) AS avg_cards_per_expansion,

    DENSE_RANK() OVER (
        PARTITION BY product_format
        ORDER BY illustrated_cards DESC
    ) AS illustrator_rank

FROM illustrator_counts

ORDER BY
    product_format,
    illustrator_rank,
    illustrator;


-- =========================================================
-- QUERY 2: Creative contributor concentration
-- =========================================================

WITH illustrator_shares AS (

    SELECT
        product_format,
        illustrator,
        illustrated_cards,

        illustrated_cards::NUMERIC
        / SUM(illustrated_cards) OVER (
            PARTITION BY product_format
        ) AS illustrator_share,

        ROW_NUMBER() OVER (
            PARTITION BY product_format
            ORDER BY illustrated_cards DESC,
                     illustrator
        ) AS illustrator_rank

    FROM analytics.vw_illustrator_portfolio

),

concentration AS (

    SELECT
        *,

        SUM(illustrator_share) OVER (
            PARTITION BY product_format
            ORDER BY illustrator_rank
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_share

    FROM illustrator_shares

)

SELECT
    product_format,

    COUNT(*) AS total_illustrators,
    SUM(illustrated_cards) AS illustrated_cards,

    ROUND(
        100 * SUM(illustrator_share) FILTER (
            WHERE illustrator_rank <= 5
        ), 2
    ) AS top_5_share_pct,

    ROUND(
        100 * SUM(illustrator_share) FILTER (
            WHERE illustrator_rank <= 10
        ), 2
    ) AS top_10_share_pct,

    ROUND(
        100 * SUM(illustrator_share) FILTER (
            WHERE illustrator_rank <= 20
        ), 2
    ) AS top_20_share_pct,

    MIN(illustrator_rank) FILTER (
        WHERE cumulative_share >= 0.50
    ) AS illustrators_for_50pct,

    MIN(illustrator_rank) FILTER (
        WHERE cumulative_share >= 0.80
    ) AS illustrators_for_80pct,

    ROUND(
        10000 * SUM(
            POWER(illustrator_share, 2)
        ), 4
    ) AS illustrator_hhi,

    ROUND(
        1 / NULLIF(
            SUM(POWER(illustrator_share, 2)), 0
        ), 2
    ) AS effective_illustrator_count

FROM concentration
GROUP BY product_format
ORDER BY product_format;


-- =========================================================
-- QUERY 3: Cross-format illustrator participation
-- =========================================================

WITH illustrator_formats AS (

    SELECT
        illustrator,

        COALESCE(
            SUM(illustrated_cards) FILTER (
                WHERE product_format = 'Physical'
            ), 0
        ) AS physical_cards,

        COALESCE(
            SUM(illustrated_cards) FILTER (
                WHERE product_format = 'Digital'
            ), 0
        ) AS digital_cards,

        COALESCE(
            SUM(expansions_illustrated) FILTER (
                WHERE product_format = 'Physical'
            ), 0
        ) AS physical_expansions,

        COALESCE(
            SUM(expansions_illustrated) FILTER (
                WHERE product_format = 'Digital'
            ), 0
        ) AS digital_expansions

    FROM analytics.vw_illustrator_portfolio
    GROUP BY illustrator

),

format_shares AS (

    SELECT
        *,

        physical_cards::NUMERIC
        / NULLIF(
            SUM(physical_cards) OVER (), 0
        ) AS physical_share,

        digital_cards::NUMERIC
        / NULLIF(
            SUM(digital_cards) OVER (), 0
        ) AS digital_share

    FROM illustrator_formats

)

SELECT
    illustrator,
    physical_cards,
    digital_cards,
    physical_expansions,
    digital_expansions,

    CASE
        WHEN physical_cards > 0
         AND digital_cards > 0
            THEN 'Both formats'

        WHEN physical_cards > 0
            THEN 'Physical only'

        ELSE 'Digital only'
    END AS participation_segment,

    ROUND(
        100 * physical_share, 4
    ) AS physical_share_pct,

    ROUND(
        100 * digital_share, 4
    ) AS digital_share_pct,

    ROUND(
        digital_share / NULLIF(physical_share, 0),
        3
    ) AS digital_representation_index,

    ROUND(
        100 * (digital_share - physical_share),
        4
    ) AS digital_share_gap_pp

FROM format_shares

ORDER BY
    physical_cards + digital_cards DESC,
    illustrator;


-- =========================================================
-- QUERY 4: Illustrator specialization by card category
-- Location quotient / specialization index
-- =========================================================

WITH format_baselines AS (

    SELECT
        product_format,
        category_source,
        COUNT(*) AS category_cards,

        COUNT(*)::NUMERIC
        / SUM(COUNT(*)) OVER (
            PARTITION BY product_format
        ) AS baseline_category_share

    FROM analytics.vw_card_portfolio
    WHERE has_illustrator

    GROUP BY product_format, category_source

),

illustrator_categories AS (

    SELECT
        product_format,
        illustrator,
        category_source,
        COUNT(*) AS illustrated_category_cards

    FROM analytics.vw_card_portfolio
    WHERE has_illustrator

    GROUP BY
        product_format,
        illustrator,
        category_source

),

illustrator_totals AS (

    SELECT
        product_format,
        illustrator,
        SUM(illustrated_category_cards)
            AS total_illustrated_cards

    FROM illustrator_categories
    GROUP BY product_format, illustrator

),

specialization_grid AS (

    SELECT
        t.product_format,
        t.illustrator,
        b.category_source,
        t.total_illustrated_cards,

        COALESCE(
            c.illustrated_category_cards, 0
        ) AS illustrated_category_cards,

        b.baseline_category_share

    FROM illustrator_totals t
    JOIN format_baselines b
        ON t.product_format = b.product_format

    LEFT JOIN illustrator_categories c
        ON t.product_format = c.product_format
       AND t.illustrator = c.illustrator
       AND b.category_source = c.category_source

    WHERE t.total_illustrated_cards >= 30

),

specialization_metrics AS (

    SELECT
        *,

        illustrated_category_cards::NUMERIC
        / NULLIF(total_illustrated_cards, 0)
            AS illustrator_category_share

    FROM specialization_grid

)

SELECT
    product_format,
    illustrator,
    category_source,
    total_illustrated_cards,
    illustrated_category_cards,

    ROUND(
        100 * illustrator_category_share, 2
    ) AS illustrator_category_share_pct,

    ROUND(
        100 * baseline_category_share, 2
    ) AS baseline_category_share_pct,

    ROUND(
        illustrator_category_share
        / NULLIF(baseline_category_share, 0),
        3
    ) AS specialization_index

FROM specialization_metrics

ORDER BY
    product_format,
    category_source,
    specialization_index DESC,
    illustrator;


-- =========================================================
-- QUERY 5: Promotional character allocation
-- Compare promotional collections with other
-- physical expansions during 2020-2025
-- =========================================================

WITH eligible_relationships AS (

    SELECT
        pokemon_id,
        pokemon_name,
        generation,
        card_id,
        set_id,
        fractional_card_weight,

        CASE
            WHEN product_segment =
                 'Physical promotional'
                THEN 'Promotional'

            WHEN product_segment =
                 'Other physical expansions'
                THEN 'Expansion'
        END AS comparison_segment

    FROM analytics.vw_character_relationships

    WHERE category_source = 'Pokemon'
      AND product_format = 'Physical'
      AND release_date_quality_pass
      AND release_year BETWEEN 2020 AND 2025

      AND product_segment IN (
          'Physical promotional',
          'Other physical expansions'
      )

),

character_counts AS (

    SELECT
        pokemon_id,
        pokemon_name,
        generation,

        COUNT(DISTINCT card_id) FILTER (
            WHERE comparison_segment = 'Promotional'
        ) AS promotional_cards,

        COUNT(DISTINCT card_id) FILTER (
            WHERE comparison_segment = 'Expansion'
        ) AS expansion_cards,

        COUNT(DISTINCT set_id) FILTER (
            WHERE comparison_segment = 'Promotional'
        ) AS promotional_sets,

        COALESCE(
            SUM(fractional_card_weight) FILTER (
                WHERE comparison_segment = 'Promotional'
            ), 0
        ) AS promotional_fractional_cards,

        COALESCE(
            SUM(fractional_card_weight) FILTER (
                WHERE comparison_segment = 'Expansion'
            ), 0
        ) AS expansion_fractional_cards

    FROM eligible_relationships

    GROUP BY
        pokemon_id,
        pokemon_name,
        generation

),

character_shares AS (

    SELECT
        *,

        promotional_fractional_cards
        / NULLIF(
            SUM(promotional_fractional_cards)
                OVER (), 0
        ) AS promotional_share,

        expansion_fractional_cards
        / NULLIF(
            SUM(expansion_fractional_cards)
                OVER (), 0
        ) AS expansion_share

    FROM character_counts

)

SELECT
    pokemon_id,
    pokemon_name,
    generation,
    promotional_cards,
    expansion_cards,
    promotional_sets,

    ROUND(
        promotional_fractional_cards, 4
    ) AS promotional_fractional_cards,

    ROUND(
        expansion_fractional_cards, 4
    ) AS expansion_fractional_cards,

    ROUND(
        100 * promotional_share, 4
    ) AS promotional_share_pct,

    ROUND(
        100 * expansion_share, 4
    ) AS expansion_share_pct,

    ROUND(
        promotional_share
        / NULLIF(expansion_share, 0),
        3
    ) AS promotional_representation_index,

    ROUND(
        100 * (promotional_share - expansion_share),
        4
    ) AS promotional_share_gap_pp,

    CASE
        WHEN promotional_cards > 0
         AND expansion_cards = 0
            THEN 'Promotional only'

        WHEN promotional_cards = 0
            THEN 'Expansion only'

        WHEN promotional_cards < 3
            THEN 'Limited promotional sample'

        ELSE 'Comparable representation'
    END AS comparison_status

FROM character_shares

ORDER BY
    promotional_fractional_cards DESC,
    pokemon_id;
