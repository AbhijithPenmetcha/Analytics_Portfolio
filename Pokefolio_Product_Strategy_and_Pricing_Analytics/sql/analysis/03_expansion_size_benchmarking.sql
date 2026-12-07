
/*
Project: Pokéfolio
File: 03_expansion_size_benchmarking.sql

Business objective:
Benchmark assortment size, identify outliers,
and evaluate expansion-level portfolio complexity.
*/


-- =========================================================
-- QUERY 1: Expansion size distribution by product segment
-- =========================================================

SELECT
    product_format,
    product_segment,
    COUNT(*) AS populated_sets,

    MIN(actual_card_count) AS minimum_size,

    ROUND(
        PERCENTILE_CONT(0.25) WITHIN GROUP (
            ORDER BY actual_card_count
        )::NUMERIC, 2
    ) AS q1_size,

    ROUND(
        PERCENTILE_CONT(0.50) WITHIN GROUP (
            ORDER BY actual_card_count
        )::NUMERIC, 2
    ) AS median_size,

    ROUND(
        PERCENTILE_CONT(0.75) WITHIN GROUP (
            ORDER BY actual_card_count
        )::NUMERIC, 2
    ) AS q3_size,

    MAX(actual_card_count) AS maximum_size,

    ROUND(AVG(actual_card_count), 2)
        AS mean_size,

    ROUND(STDDEV_SAMP(actual_card_count), 2)
        AS size_stddev,

    ROUND(
        100.0 * STDDEV_SAMP(actual_card_count)
        / NULLIF(AVG(actual_card_count), 0),
        2
    ) AS coefficient_of_variation_pct

FROM analytics.vw_expansion_portfolio
WHERE actual_card_count > 0
GROUP BY product_format, product_segment
ORDER BY product_format, median_size DESC;


-- =========================================================
-- QUERY 2: Comparable physical versus digital expansions
-- =========================================================

SELECT
    product_format,
    COUNT(*) AS total_sets,
    SUM(actual_card_count) AS total_cards,

    ROUND(AVG(actual_card_count), 2)
        AS mean_set_size,

    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY actual_card_count
        )::NUMERIC, 2
    ) AS median_set_size,

    ROUND(
        STDDEV_SAMP(actual_card_count), 2
    ) AS size_stddev,

    MIN(actual_card_count) AS minimum_size,
    MAX(actual_card_count) AS maximum_size

FROM analytics.vw_expansion_portfolio
WHERE product_segment IN (
    'Other physical expansions',
    'Digital expansions'
)
AND actual_card_count > 0
AND release_date_quality_pass
AND release_date >= DATE '2024-01-01'
AND release_date < DATE '2026-01-01'

GROUP BY product_format
ORDER BY product_format;


-- =========================================================
-- QUERY 3: Statistical outlier detection using IQR
-- =========================================================

WITH eligible_sets AS (

    SELECT *
    FROM analytics.vw_expansion_portfolio
    WHERE product_format = 'Physical'
      AND product_segment = 'Other physical expansions'
      AND actual_card_count > 0
      AND release_date_quality_pass
      AND release_year BETWEEN 1999 AND 2025

),

benchmarks AS (

    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (
            ORDER BY actual_card_count
        )::NUMERIC AS q1,

        PERCENTILE_CONT(0.75) WITHIN GROUP (
            ORDER BY actual_card_count
        )::NUMERIC AS q3

    FROM eligible_sets

),

outlier_classification AS (

    SELECT
        e.set_id,
        e.set_name,
        e.series_name,
        e.release_date,
        e.actual_card_count,

        b.q1,
        b.q3,
        b.q3 - b.q1 AS iqr,

        b.q1 - 1.5 * (b.q3 - b.q1)
            AS lower_bound,

        b.q3 + 1.5 * (b.q3 - b.q1)
            AS upper_bound

    FROM eligible_sets e
    CROSS JOIN benchmarks b

)

SELECT
    *,

    CASE
        WHEN actual_card_count > upper_bound
            THEN 'Large assortment outlier'
        WHEN actual_card_count < lower_bound
            THEN 'Small assortment outlier'
        ELSE 'Within typical range'
    END AS assortment_classification

FROM outlier_classification
ORDER BY actual_card_count DESC;


-- =========================================================
-- QUERY 4: Expansion benchmarking within each series
-- =========================================================

WITH series_benchmarks AS (

    SELECT
        set_id,
        set_name,
        series_id,
        series_name,
        release_date,
        actual_card_count,

        COUNT(*) OVER (
            PARTITION BY series_id
        ) AS series_set_count,

        AVG(actual_card_count) OVER (
            PARTITION BY series_id
        ) AS series_avg_size,

        STDDEV_SAMP(actual_card_count) OVER (
            PARTITION BY series_id
        ) AS series_size_stddev,

        DENSE_RANK() OVER (
            PARTITION BY series_id
            ORDER BY actual_card_count DESC
        ) AS size_rank_within_series,

        PERCENT_RANK() OVER (
            PARTITION BY series_id
            ORDER BY actual_card_count
        ) AS size_percentile

    FROM analytics.vw_expansion_portfolio
    WHERE product_format = 'Physical'
      AND product_segment = 'Other physical expansions'
      AND actual_card_count > 0
      AND release_date_quality_pass

)

SELECT
    set_id,
    set_name,
    series_name,
    release_date,
    actual_card_count,
    series_set_count,

    ROUND(series_avg_size, 2)
        AS series_avg_size,

    ROUND(
        100.0 * (actual_card_count - series_avg_size)
        / NULLIF(series_avg_size, 0),
        2
    ) AS deviation_from_series_avg_pct,

    ROUND(
        (actual_card_count - series_avg_size)
        / NULLIF(series_size_stddev, 0),
        3
    ) AS size_z_score,

    size_rank_within_series,

    ROUND(
        100 * size_percentile::NUMERIC, 2
    ) AS size_percentile_pct

FROM series_benchmarks
WHERE series_set_count >= 3
ORDER BY series_name, size_rank_within_series;


-- =========================================================
-- QUERY 5: Listed cards beyond official set count
-- =========================================================

WITH set_extensions AS (

    SELECT
        set_id,
        set_name,
        series_name,
        release_date,
        release_year,
        official_card_count,
        actual_card_count,

        actual_card_count - official_card_count
            AS additional_listed_cards

    FROM analytics.vw_expansion_portfolio
    WHERE product_format = 'Physical'
      AND product_segment = 'Other physical expansions'
      AND catalogue_status = 'Reconciled'
      AND release_date_quality_pass
      AND actual_card_count > 0
      AND official_card_count > 0
      AND actual_card_count >= official_card_count

)

SELECT
    *,

    ROUND(
        100.0 * additional_listed_cards
        / official_card_count,
        2
    ) AS extension_vs_official_pct,

    ROUND(
        100.0 * additional_listed_cards
        / actual_card_count,
        2
    ) AS additional_card_share_pct,

    DENSE_RANK() OVER (
        ORDER BY additional_listed_cards DESC
    ) AS additional_card_rank

FROM set_extensions
ORDER BY additional_card_rank, set_id;
