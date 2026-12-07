
/*
Project: Pokéfolio
File: 01_executive_portfolio_overview.sql
Purpose: Executive product portfolio intelligence

Business objective:
Evaluate portfolio scale, composition, diversity
and product segmentation.
*/


-- =========================================================
-- QUERY 1: Executive portfolio KPI scorecard
-- =========================================================

WITH card_kpis AS (

    SELECT
        product_format,
        COUNT(*) AS total_cards,

        COUNT(*) FILTER (
            WHERE category_source = 'Pokemon'
        ) AS pokemon_cards,

        COUNT(*) FILTER (
            WHERE category_source = 'Trainer'
        ) AS trainer_cards,

        COUNT(*) FILTER (
            WHERE category_source = 'Energy'
        ) AS energy_cards,

        COUNT(DISTINCT illustrator)
            AS documented_illustrators,

        COUNT(DISTINCT rarity)
            AS rarity_classifications,

        SUM(documented_variant_count)
            AS documented_variants,

        COUNT(*) FILTER (
            WHERE has_variant_documentation
        ) AS cards_with_variant_documentation,

        COUNT(*) FILTER (
            WHERE has_illustrator
        ) AS cards_with_illustrators

    FROM analytics.vw_card_portfolio
    GROUP BY product_format

),

expansion_kpis AS (

    SELECT
        product_format,
        COUNT(*) AS catalogue_expansions,
        COUNT(DISTINCT series_id) AS total_series,

        COUNT(*) FILTER (
            WHERE actual_card_count > 0
        ) AS populated_expansions,

        ROUND(
            AVG(actual_card_count) FILTER (
                WHERE actual_card_count > 0
            ),
            2
        ) AS avg_populated_expansion_size

    FROM analytics.vw_expansion_portfolio
    GROUP BY product_format

),

species_kpis AS (

    SELECT
        product_format,
        COUNT(DISTINCT pokemon_id)
            AS represented_species

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
    GROUP BY product_format

)

SELECT
    c.product_format,
    e.total_series,
    e.catalogue_expansions,
    e.populated_expansions,
    c.total_cards,
    c.pokemon_cards,
    c.trainer_cards,
    c.energy_cards,
    p.represented_species,
    c.documented_illustrators,
    c.rarity_classifications,
    c.documented_variants,
    e.avg_populated_expansion_size,

    ROUND(
        100.0 * p.represented_species /
        (SELECT COUNT(*) FROM dim_pokemon),
        2
    ) AS species_coverage_pct,

    ROUND(
        100.0 * c.cards_with_illustrators
        / c.total_cards,
        2
    ) AS illustrator_coverage_pct,

    ROUND(
        100.0 * c.cards_with_variant_documentation
        / c.total_cards,
        2
    ) AS variant_coverage_pct

FROM card_kpis c
JOIN expansion_kpis e
    ON c.product_format = e.product_format
JOIN species_kpis p
    ON c.product_format = p.product_format
ORDER BY c.total_cards DESC;


-- =========================================================
-- QUERY 2: Product segment contribution
-- =========================================================

WITH segment_summary AS (

    SELECT
        product_format,
        product_segment,
        COUNT(*) AS catalogue_expansions,

        COUNT(*) FILTER (
            WHERE actual_card_count > 0
        ) AS populated_expansions,

        SUM(actual_card_count) AS total_cards,

        ROUND(
            AVG(actual_card_count) FILTER (
                WHERE actual_card_count > 0
            ),
            2
        ) AS avg_expansion_size

    FROM analytics.vw_expansion_portfolio
    GROUP BY product_format, product_segment

)

SELECT
    *,

    ROUND(
        100.0 * total_cards
        / SUM(total_cards) OVER (),
        2
    ) AS overall_portfolio_share_pct,

    ROUND(
        100.0 * total_cards
        / SUM(total_cards) OVER (
            PARTITION BY product_format
        ),
        2
    ) AS format_portfolio_share_pct,

    DENSE_RANK() OVER (
        PARTITION BY product_format
        ORDER BY total_cards DESC
    ) AS segment_rank

FROM segment_summary
ORDER BY product_format, segment_rank;


-- =========================================================
-- QUERY 3: Series-level portfolio contribution
-- =========================================================

WITH series_summary AS (

    SELECT
        product_format,
        series_id,
        series_name,
        COUNT(*) AS catalogue_expansions,

        COUNT(*) FILTER (
            WHERE actual_card_count > 0
        ) AS populated_expansions,

        SUM(actual_card_count) AS total_cards,
        SUM(pokemon_cards) AS pokemon_cards,
        SUM(trainer_cards) AS trainer_cards,
        SUM(energy_cards) AS energy_cards,

        ROUND(
            AVG(actual_card_count) FILTER (
                WHERE actual_card_count > 0
            ),
            2
        ) AS avg_expansion_size,

        MIN(release_date) FILTER (
            WHERE release_date_quality_pass
        ) AS earliest_set_date,

        MAX(release_date) FILTER (
            WHERE release_date_quality_pass
        ) AS latest_set_date

    FROM analytics.vw_expansion_portfolio
    GROUP BY product_format, series_id, series_name

)

SELECT
    *,

    ROUND(
        100.0 * total_cards
        / SUM(total_cards) OVER (
            PARTITION BY product_format
        ),
        2
    ) AS format_portfolio_share_pct,

    ROUND(
        100.0 * pokemon_cards
        / NULLIF(total_cards, 0),
        2
    ) AS pokemon_assortment_pct,

    DENSE_RANK() OVER (
        PARTITION BY product_format
        ORDER BY total_cards DESC
    ) AS series_rank

FROM series_summary
ORDER BY product_format, series_rank;


-- =========================================================
-- QUERY 4: Physical versus digital assortment comparison
-- =========================================================

WITH category_mix AS (

    SELECT
        product_format,
        category_source,
        COUNT(*) AS card_count,

        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (
            PARTITION BY product_format
        ) AS category_share_pct

    FROM analytics.vw_card_portfolio
    GROUP BY product_format, category_source

),

comparison AS (

    SELECT
        category_source,

        COALESCE(
            MAX(card_count) FILTER (
                WHERE product_format = 'Physical'
            ), 0
        ) AS physical_cards,

        COALESCE(
            MAX(card_count) FILTER (
                WHERE product_format = 'Digital'
            ), 0
        ) AS digital_cards,

        COALESCE(
            MAX(category_share_pct) FILTER (
                WHERE product_format = 'Physical'
            ), 0
        ) AS physical_share_pct,

        COALESCE(
            MAX(category_share_pct) FILTER (
                WHERE product_format = 'Digital'
            ), 0
        ) AS digital_share_pct

    FROM category_mix
    GROUP BY category_source

)

SELECT
    category_source,
    physical_cards,
    digital_cards,
    ROUND(physical_share_pct, 2)
        AS physical_share_pct,
    ROUND(digital_share_pct, 2)
        AS digital_share_pct,

    ROUND(
        digital_share_pct - physical_share_pct,
        2
    ) AS digital_vs_physical_pp_difference,

    ROUND(
        digital_share_pct
        / NULLIF(physical_share_pct, 0),
        3
    ) AS digital_representation_index

FROM comparison
ORDER BY physical_cards DESC;


-- =========================================================
-- QUERY 5: Product portfolio concentration by series
-- =========================================================

WITH series_counts AS (

    SELECT
        series_name,
        COUNT(*) AS card_count
    FROM analytics.vw_card_portfolio
    WHERE product_format = 'Physical'
    GROUP BY series_name

),

series_shares AS (

    SELECT
        series_name,
        card_count,

        card_count::NUMERIC
        / SUM(card_count) OVER ()
            AS portfolio_share,

        ROW_NUMBER() OVER (
            ORDER BY card_count DESC, series_name
        ) AS series_rank

    FROM series_counts

)

SELECT
    series_rank,
    series_name,
    card_count,

    ROUND(
        100 * portfolio_share,
        2
    ) AS portfolio_share_pct,

    ROUND(
        100 * SUM(portfolio_share) OVER (
            ORDER BY series_rank
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS cumulative_portfolio_share_pct,

    ROUND(
        10000 * POWER(portfolio_share, 2),
        2
    ) AS hhi_contribution,

    ROUND(
        10000 * SUM(
            POWER(portfolio_share, 2)
        ) OVER (),
        2
    ) AS portfolio_hhi

FROM series_shares
ORDER BY series_rank;
