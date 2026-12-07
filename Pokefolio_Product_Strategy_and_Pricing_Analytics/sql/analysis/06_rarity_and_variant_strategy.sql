
/*
Project: Pokéfolio
File: 06_rarity_and_variant_strategy.sql

Business objective:
Evaluate rarity allocation, assortment differentiation,
rarity diversity and documented variant strategy.
*/


-- =========================================================
-- QUERY 1: Rarity distribution by product format
-- =========================================================

WITH rarity_counts AS (

    SELECT
        product_format,
        COALESCE(rarity, 'Missing') AS rarity,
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

        COUNT(DISTINCT set_id)
            AS represented_sets

    FROM analytics.vw_card_portfolio
    GROUP BY product_format, COALESCE(rarity, 'Missing')

)

SELECT
    *,

    ROUND(
        100.0 * total_cards
        / SUM(total_cards) OVER (
            PARTITION BY product_format
        ), 2
    ) AS format_rarity_share_pct,

    DENSE_RANK() OVER (
        PARTITION BY product_format
        ORDER BY total_cards DESC
    ) AS rarity_rank

FROM rarity_counts
ORDER BY product_format, rarity_rank;


-- =========================================================
-- QUERY 2: Rarity allocation evolution by physical series
-- =========================================================

WITH rarity_counts AS (

    SELECT
        series_id,
        series_name,
        COALESCE(rarity, 'Missing') AS rarity,
        COUNT(*) AS total_cards,
        COUNT(DISTINCT set_id) AS represented_sets,

        MIN(release_date) AS earliest_set_date

    FROM analytics.vw_card_portfolio
    WHERE product_format = 'Physical'
      AND product_segment =
          'Other physical expansions'
      AND release_date_quality_pass

    GROUP BY
        series_id,
        series_name,
        COALESCE(rarity, 'Missing')

)

SELECT
    series_id,
    series_name,
    rarity,
    total_cards,
    represented_sets,

    SUM(total_cards) OVER (
        PARTITION BY series_id
    ) AS series_total_cards,

    ROUND(
        100.0 * total_cards
        / SUM(total_cards) OVER (
            PARTITION BY series_id
        ), 2
    ) AS series_rarity_share_pct,

    DENSE_RANK() OVER (
        PARTITION BY series_id
        ORDER BY total_cards DESC
    ) AS rarity_rank_within_series,

    MIN(earliest_set_date) OVER (
        PARTITION BY series_id
    ) AS series_start_date

FROM rarity_counts
ORDER BY
    series_start_date,
    rarity_rank_within_series;


-- =========================================================
-- QUERY 3: Rarity diversity using Shannon entropy
-- Exclude unspecified rarity classifications
-- =========================================================

WITH rarity_counts AS (

    SELECT
        set_id,
        set_name,
        series_name,
        product_format,
        release_year,
        rarity,
        COUNT(*) AS rarity_cards

    FROM analytics.vw_card_portfolio
    WHERE product_segment IN (
        'Other physical expansions',
        'Digital expansions'
    )
      AND rarity IS NOT NULL
      AND NOT rarity_none_flag
      AND release_date_quality_pass

    GROUP BY
        set_id,
        set_name,
        series_name,
        product_format,
        release_year,
        rarity

),

rarity_shares AS (

    SELECT
        *,

        rarity_cards::NUMERIC
        / SUM(rarity_cards) OVER (
            PARTITION BY set_id
        ) AS rarity_share

    FROM rarity_counts

),

diversity_metrics AS (

    SELECT
        set_id,
        set_name,
        series_name,
        product_format,
        release_year,

        SUM(rarity_cards)
            AS classified_cards,

        COUNT(*) AS rarity_classifications,

        -SUM(
            rarity_share * LN(rarity_share)
        ) AS shannon_entropy,

        SUM(
            POWER(rarity_share, 2)
        ) AS rarity_concentration

    FROM rarity_shares

    GROUP BY
        set_id,
        set_name,
        series_name,
        product_format,
        release_year

)

SELECT
    d.set_id,
    d.set_name,
    d.series_name,
    d.product_format,
    d.release_year,
    e.actual_card_count,
    d.classified_cards,

    ROUND(
        100.0 * d.classified_cards
        / NULLIF(e.actual_card_count, 0),
        2
    ) AS rarity_coverage_pct,

    d.rarity_classifications,

    ROUND(d.shannon_entropy, 4)
        AS shannon_entropy,

    ROUND(EXP(d.shannon_entropy), 4)
        AS effective_rarity_count,

    ROUND(
        d.shannon_entropy
        / NULLIF(
            LN(d.rarity_classifications::NUMERIC),
            0
        ), 4
    ) AS normalized_rarity_evenness,

    ROUND(
        10000 * d.rarity_concentration, 2
    ) AS rarity_hhi

FROM diversity_metrics d
JOIN analytics.vw_expansion_portfolio e
    ON d.set_id = e.set_id

WHERE d.classified_cards >= 20

ORDER BY
    d.product_format,
    effective_rarity_count DESC;


-- =========================================================
-- QUERY 4: Assortment extension and rarity composition
-- Compare numeric card numbers with official set counts
-- =========================================================

WITH eligible_cards AS (

    SELECT
        c.card_id,
        c.series_name,
        c.rarity,
        c.local_id,
        e.official_card_count,

        CASE
            WHEN c.local_id ~ '^[0-9]+$'
                THEN c.local_id::NUMERIC
            ELSE NULL
        END AS numeric_card_number

    FROM analytics.vw_card_portfolio c
    JOIN analytics.vw_expansion_portfolio e
        ON c.set_id = e.set_id

    WHERE c.product_format = 'Physical'
      AND c.product_segment =
          'Other physical expansions'
      AND e.catalogue_status = 'Reconciled'
      AND e.official_card_count > 0
      AND e.actual_card_count >= e.official_card_count

),

classified_cards AS (

    SELECT
        *,

        CASE
            WHEN numeric_card_number IS NULL
                THEN 'Non-numeric identifier'

            WHEN numeric_card_number >
                 official_card_count
                THEN 'Beyond official numbering'

            ELSE 'Within official numbering'
        END AS numbering_segment

    FROM eligible_cards

),

rarity_summary AS (

    SELECT
        series_name,
        numbering_segment,
        COALESCE(rarity, 'Missing') AS rarity,
        COUNT(*) AS total_cards

    FROM classified_cards

    GROUP BY
        series_name,
        numbering_segment,
        COALESCE(rarity, 'Missing')

)

SELECT
    *,

    ROUND(
        100.0 * total_cards
        / SUM(total_cards) OVER (
            PARTITION BY
                series_name,
                numbering_segment
        ), 2
    ) AS numbering_segment_rarity_share_pct

FROM rarity_summary

ORDER BY
    series_name,
    numbering_segment,
    total_cards DESC;


-- =========================================================
-- QUERY 5: Variant differentiation by rarity
-- Restrict to sets with complete variant documentation
-- =========================================================

WITH eligible_sets AS (

    SELECT set_id

    FROM analytics.vw_expansion_portfolio

    WHERE product_format = 'Physical'
      AND product_segment =
          'Other physical expansions'
      AND actual_card_count > 0
      AND catalogue_status = 'Reconciled'
      AND cards_with_variant_documentation =
          actual_card_count

),

variant_summary AS (

    SELECT
        c.rarity,
        COUNT(*) AS total_cards,
        COUNT(DISTINCT c.set_id) AS represented_sets,

        SUM(c.documented_variant_count)
            AS documented_variants,

        COUNT(*) FILTER (
            WHERE c.documented_variant_count > 1
        ) AS multi_variant_cards,

        COUNT(*) FILTER (
            WHERE c.has_holo_variant
        ) AS cards_with_holo,

        COUNT(*) FILTER (
            WHERE c.has_reverse_variant
        ) AS cards_with_reverse,

        COUNT(*) FILTER (
            WHERE c.has_normal_variant
        ) AS cards_with_normal

    FROM analytics.vw_card_portfolio c
    JOIN eligible_sets e
        ON c.set_id = e.set_id

    WHERE c.rarity IS NOT NULL
      AND NOT c.rarity_none_flag

    GROUP BY c.rarity

)

SELECT
    rarity,
    total_cards,
    represented_sets,
    documented_variants,
    multi_variant_cards,

    ROUND(
        documented_variants::NUMERIC
        / NULLIF(total_cards, 0), 3
    ) AS avg_variants_per_card,

    ROUND(
        100.0 * multi_variant_cards
        / NULLIF(total_cards, 0), 2
    ) AS multi_variant_share_pct,

    ROUND(
        100.0 * cards_with_holo
        / NULLIF(total_cards, 0), 2
    ) AS holo_documentation_pct,

    ROUND(
        100.0 * cards_with_reverse
        / NULLIF(total_cards, 0), 2
    ) AS reverse_documentation_pct,

    ROUND(
        100.0 * cards_with_normal
        / NULLIF(total_cards, 0), 2
    ) AS normal_documentation_pct,

    CASE
        WHEN total_cards >= 30
            THEN 'Meets reporting threshold'
        ELSE 'Small sample'
    END AS sample_status

FROM variant_summary

ORDER BY total_cards DESC;
