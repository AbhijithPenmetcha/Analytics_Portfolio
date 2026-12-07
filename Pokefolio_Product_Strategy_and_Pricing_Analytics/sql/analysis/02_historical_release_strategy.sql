
/*
Project: Pokéfolio
File: 02_historical_release_strategy.sql

Business objective:
Evaluate historical release cadence, catalogue growth,
assortment evolution and release seasonality.
*/


-- =========================================================
-- QUERY 1: Annual physical catalogue growth
-- Includes YoY growth and three-year rolling averages
-- =========================================================

WITH year_spine AS (

    SELECT GENERATE_SERIES(1999, 2026)
        AS release_year

),

annual_releases AS (

    SELECT
        release_year,
        COUNT(*) AS sets_released,
        SUM(actual_card_count) AS cards_released,

        ROUND(
            AVG(actual_card_count),
            2
        ) AS avg_set_size

    FROM analytics.vw_expansion_portfolio
    WHERE product_format = 'Physical'
      AND release_date_quality_pass
      AND actual_card_count > 0
    GROUP BY release_year

),

annual_summary AS (

    SELECT
        y.release_year,
        COALESCE(a.sets_released, 0)
            AS sets_released,
        COALESCE(a.cards_released, 0)
            AS cards_released,
        a.avg_set_size

    FROM year_spine y
    LEFT JOIN annual_releases a
        ON y.release_year = a.release_year

),

growth_metrics AS (

    SELECT
        *,

        LAG(sets_released) OVER (
            ORDER BY release_year
        ) AS prior_year_sets,

        LAG(cards_released) OVER (
            ORDER BY release_year
        ) AS prior_year_cards,

        ROUND(
            AVG(cards_released) OVER (
                ORDER BY release_year
                ROWS BETWEEN 2 PRECEDING
                AND CURRENT ROW
            ),
            2
        ) AS rolling_3yr_avg_cards,

        SUM(cards_released) OVER (
            ORDER BY release_year
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_catalogue_cards

    FROM annual_summary

)

SELECT
    release_year,
    sets_released,
    cards_released,
    avg_set_size,

    ROUND(
        100.0 * (sets_released - prior_year_sets)
        / NULLIF(prior_year_sets, 0),
        2
    ) AS yoy_set_growth_pct,

    ROUND(
        100.0 * (cards_released - prior_year_cards)
        / NULLIF(prior_year_cards, 0),
        2
    ) AS yoy_card_growth_pct,

    rolling_3yr_avg_cards,
    cumulative_catalogue_cards,

    CASE
        WHEN release_year = 2026
            THEN 'Partial year'
        ELSE 'Completed year'
    END AS year_status

FROM growth_metrics
ORDER BY release_year;


-- =========================================================
-- QUERY 2: Historical era benchmarking
-- Completed calendar years only
-- =========================================================

WITH era_classification AS (

    SELECT
        *,

        CASE
            WHEN release_year BETWEEN 1999 AND 2002
                THEN '1999-2002'
            WHEN release_year BETWEEN 2003 AND 2010
                THEN '2003-2010'
            WHEN release_year BETWEEN 2011 AND 2019
                THEN '2011-2019'
            WHEN release_year BETWEEN 2020 AND 2025
                THEN '2020-2025'
        END AS release_era

    FROM analytics.vw_expansion_portfolio
    WHERE product_format = 'Physical'
      AND release_date_quality_pass
      AND actual_card_count > 0
      AND release_year BETWEEN 1999 AND 2025

),

era_summary AS (

    SELECT
        release_era,
        COUNT(*) AS total_sets,
        SUM(actual_card_count) AS total_cards,

        ROUND(
            AVG(actual_card_count),
            2
        ) AS avg_set_size,

        ROUND(
            PERCENTILE_CONT(0.5) WITHIN GROUP (
                ORDER BY actual_card_count
            )::NUMERIC,
            2
        ) AS median_set_size,

        CASE release_era
            WHEN '1999-2002' THEN 4
            WHEN '2003-2010' THEN 8
            WHEN '2011-2019' THEN 9
            WHEN '2020-2025' THEN 6
        END AS calendar_years

    FROM era_classification
    GROUP BY release_era

)

SELECT
    *,

    ROUND(
        total_sets::NUMERIC / calendar_years,
        2
    ) AS avg_annual_sets,

    ROUND(
        total_cards::NUMERIC / calendar_years,
        2
    ) AS avg_annual_cards

FROM era_summary
ORDER BY release_era;


-- =========================================================
-- QUERY 3: Release frequency and assortment size
-- Compare the two drivers of annual catalogue volume
-- =========================================================

SELECT
    release_year,

    COUNT(*) AS sets_released,
    SUM(actual_card_count) AS cards_released,

    ROUND(
        AVG(actual_card_count),
        2
    ) AS avg_set_size,

    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY actual_card_count
        )::NUMERIC,
        2
    ) AS median_set_size,

    MIN(actual_card_count) AS smallest_set,
    MAX(actual_card_count) AS largest_set,

    ROUND(
        STDDEV_SAMP(actual_card_count),
        2
    ) AS set_size_stddev

FROM analytics.vw_expansion_portfolio
WHERE product_format = 'Physical'
  AND product_segment = 'Other physical expansions'
  AND release_date_quality_pass
  AND actual_card_count > 0
  AND release_year BETWEEN 1999 AND 2025

GROUP BY release_year
ORDER BY release_year;


-- =========================================================
-- QUERY 4: Quarterly release seasonality
-- Restrict to recent completed calendar years
-- =========================================================

WITH quarter_summary AS (

    SELECT
        EXTRACT(QUARTER FROM release_date)::INTEGER
            AS release_quarter,

        COUNT(*) AS total_sets,
        SUM(actual_card_count) AS total_cards,

        ROUND(
            AVG(actual_card_count),
            2
        ) AS avg_set_size

    FROM analytics.vw_expansion_portfolio
    WHERE product_format = 'Physical'
      AND product_segment = 'Other physical expansions'
      AND release_date_quality_pass
      AND actual_card_count > 0
      AND release_year BETWEEN 2020 AND 2025

    GROUP BY release_quarter

)

SELECT
    'Q' || release_quarter AS quarter,
    total_sets,
    total_cards,
    avg_set_size,

    ROUND(
        100.0 * total_sets
        / SUM(total_sets) OVER (),
        2
    ) AS release_share_pct,

    ROUND(
        100.0 * total_cards
        / SUM(total_cards) OVER (),
        2
    ) AS card_volume_share_pct

FROM quarter_summary
ORDER BY release_quarter;


-- =========================================================
-- QUERY 5: Release cadence by product series
-- Measure intervals between distinct set release dates
-- =========================================================

WITH release_events AS (

    SELECT
        series_id,
        series_name,
        release_date,
        COUNT(*) AS sets_on_release_date,
        SUM(actual_card_count) AS cards_on_release_date

    FROM analytics.vw_expansion_portfolio
    WHERE product_format = 'Physical'
      AND product_segment = 'Other physical expansions'
      AND release_date_quality_pass
      AND actual_card_count > 0

    GROUP BY
        series_id,
        series_name,
        release_date

),

release_intervals AS (

    SELECT
        *,

        release_date - LAG(release_date) OVER (
            PARTITION BY series_id
            ORDER BY release_date
        ) AS days_since_previous_release

    FROM release_events

)

SELECT
    series_name,

    COUNT(*) AS distinct_release_dates,
    SUM(sets_on_release_date) AS total_sets,
    SUM(cards_on_release_date) AS total_cards,

    MIN(release_date) AS first_release_date,
    MAX(release_date) AS last_release_date,

    MAX(release_date) - MIN(release_date)
        AS observed_series_duration_days,

    ROUND(
        AVG(days_since_previous_release),
        2
    ) AS avg_release_interval_days,

    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY days_since_previous_release
        )::NUMERIC,
        2
    ) AS median_release_interval_days,

    MIN(days_since_previous_release)
        AS shortest_interval_days,

    MAX(days_since_previous_release)
        AS longest_interval_days

FROM release_intervals
GROUP BY series_id, series_name
HAVING COUNT(*) >= 3
ORDER BY first_release_date;
