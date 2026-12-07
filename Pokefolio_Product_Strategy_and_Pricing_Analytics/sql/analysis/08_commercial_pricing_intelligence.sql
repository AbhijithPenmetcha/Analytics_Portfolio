
-- ============================================================
-- 08. Commercial Pricing Intelligence
-- Pokémon TCG Portfolio Intelligence
-- Source: Cardmarket
-- Currency: EUR
-- ============================================================


-- ============================================================
-- Q1. Portfolio pricing distribution
-- Business question:
-- How are physical cards distributed across price tiers?
--
-- Technique:
-- Percentiles, conditional aggregation, window functions
-- Grain: one physical card
-- ============================================================

WITH tier_summary AS (

    SELECT
        standard_price_tier,
        standard_price_tier_sort,

        COUNT(*) AS physical_cards,

        COUNT(standard_price_benchmark_eur)
            AS priced_cards,

        ROUND(
            PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY standard_price_benchmark_eur
            )::NUMERIC,
            2
        ) AS median_price_eur,

        ROUND(
            AVG(standard_price_benchmark_eur),
            2
        ) AS mean_price_eur,

        MIN(standard_price_benchmark_eur)
            AS minimum_price_eur,

        MAX(standard_price_benchmark_eur)
            AS maximum_price_eur

    FROM analytics.vw_card_pricing

    GROUP BY
        standard_price_tier,
        standard_price_tier_sort

)

SELECT
    standard_price_tier,
    standard_price_tier_sort,
    physical_cards,
    priced_cards,

    ROUND(
        100.0 * physical_cards
        / NULLIF(
            SUM(physical_cards) OVER (),
            0
        ),
        2
    ) AS share_of_physical_catalogue_pct,

    ROUND(
        100.0 * priced_cards
        / NULLIF(
            SUM(priced_cards) OVER (),
            0
        ),
        2
    ) AS share_of_priced_catalogue_pct,

    median_price_eur,
    mean_price_eur,
    minimum_price_eur,
    maximum_price_eur

FROM tier_summary

ORDER BY standard_price_tier_sort;



-- ============================================================
-- Q2. Rarity economics
-- Business question:
-- Which rarity classifications have higher secondary-market
-- pricing benchmarks?
--
-- Technique:
-- Percentiles, interquartile range, benchmark indexing,
-- dense ranking
-- Grain: one physical card
-- ============================================================

WITH eligible_cards AS (

    SELECT *

    FROM analytics.vw_card_pricing

    WHERE product_segment = 'Other physical expansions'
      AND rarity IS NOT NULL
      AND LOWER(rarity) <> 'none'

),

portfolio_benchmark AS (

    SELECT
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY standard_price_benchmark_eur
        )::NUMERIC AS portfolio_median

    FROM eligible_cards

),

rarity_summary AS (

    SELECT
        rarity,

        COUNT(*) AS catalogue_cards,

        COUNT(standard_price_benchmark_eur)
            AS priced_cards,

        PERCENTILE_CONT(0.25)
        WITHIN GROUP (
            ORDER BY standard_price_benchmark_eur
        )::NUMERIC AS p25,

        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY standard_price_benchmark_eur
        )::NUMERIC AS median_price,

        PERCENTILE_CONT(0.75)
        WITHIN GROUP (
            ORDER BY standard_price_benchmark_eur
        )::NUMERIC AS p75,

        PERCENTILE_CONT(0.90)
        WITHIN GROUP (
            ORDER BY standard_price_benchmark_eur
        )::NUMERIC AS p90,

        AVG(standard_price_benchmark_eur)
            AS mean_price

    FROM eligible_cards

    GROUP BY rarity

    HAVING COUNT(standard_price_benchmark_eur) >= 30

)

SELECT
    DENSE_RANK() OVER (
        ORDER BY r.median_price DESC
    ) AS valuation_rank,

    r.rarity,
    r.catalogue_cards,
    r.priced_cards,

    ROUND(
        100.0 * r.priced_cards
        / NULLIF(r.catalogue_cards, 0),
        2
    ) AS pricing_coverage_pct,

    ROUND(r.p25, 2) AS p25_price_eur,
    ROUND(r.median_price, 2) AS median_price_eur,
    ROUND(r.p75, 2) AS p75_price_eur,
    ROUND(r.p90, 2) AS p90_price_eur,

    ROUND(
        r.p75 - r.p25,
        2
    ) AS price_iqr_eur,

    ROUND(r.mean_price, 2) AS mean_price_eur,

    ROUND(
        r.median_price
        / NULLIF(p.portfolio_median, 0),
        2
    ) AS portfolio_valuation_index

FROM rarity_summary r

CROSS JOIN portfolio_benchmark p

ORDER BY valuation_rank, rarity;



-- ============================================================
-- Q3. Product series valuation
-- Business question:
-- Which series exhibit higher marketplace valuations,
-- and how reliable is their pricing coverage?
--
-- Technique:
-- Conditional aggregation, percentiles, coverage segmentation
-- Grain: one physical card
-- ============================================================

WITH series_summary AS (

    SELECT
        series_id,
        series_name,

        COUNT(*) AS catalogue_cards,

        COUNT(standard_price_benchmark_eur)
            AS priced_cards,

        COUNT(DISTINCT set_id)
            AS catalogue_expansions,

        COUNT(DISTINCT set_id) FILTER (
            WHERE has_standard_price
        ) AS priced_expansions,

        ROUND(
            100.0
            * COUNT(standard_price_benchmark_eur)
            / NULLIF(COUNT(*), 0),
            2
        ) AS pricing_coverage_pct,

        ROUND(
            PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY standard_price_benchmark_eur
            )::NUMERIC,
            2
        ) AS median_price_eur,

        ROUND(
            PERCENTILE_CONT(0.9)
            WITHIN GROUP (
                ORDER BY standard_price_benchmark_eur
            )::NUMERIC,
            2
        ) AS p90_price_eur,

        ROUND(
            AVG(standard_price_benchmark_eur),
            2
        ) AS mean_price_eur,

        COUNT(*) FILTER (
            WHERE standard_price_benchmark_eur >= 20
        ) AS cards_at_least_20_eur,

        COUNT(*) FILTER (
            WHERE standard_price_benchmark_eur >= 100
        ) AS cards_at_least_100_eur

    FROM analytics.vw_card_pricing

    GROUP BY series_id, series_name

)

SELECT
    series_id,
    series_name,
    catalogue_cards,
    priced_cards,
    catalogue_expansions,
    priced_expansions,
    pricing_coverage_pct,
    median_price_eur,
    p90_price_eur,
    mean_price_eur,
    cards_at_least_20_eur,
    cards_at_least_100_eur,

    ROUND(
        100.0 * cards_at_least_20_eur
        / NULLIF(priced_cards, 0),
        2
    ) AS high_value_card_share_pct,

    CASE
        WHEN priced_cards < 30
            THEN 'Insufficient sample'
        WHEN pricing_coverage_pct >= 80
            THEN 'Broad coverage'
        WHEN pricing_coverage_pct >= 60
            THEN 'Coverage-aware'
        WHEN pricing_coverage_pct >= 30
            THEN 'Limited coverage'
        ELSE 'Metadata only'
    END AS analytical_coverage_status

FROM series_summary

ORDER BY
    median_price_eur DESC NULLS LAST,
    series_name;




-- ============================================================
-- Q4. Paired holo-to-standard pricing comparison
-- Optimized: aggregate pricing before joining metadata
-- ============================================================

WITH latest_snapshot AS (

    SELECT MAX(source_updated_at) AS snapshot_timestamp
    FROM public.fact_card_prices
    WHERE marketplace = 'Cardmarket'
      AND currency = 'EUR'

),

paired_prices AS MATERIALIZED (

    SELECT
        f.card_id,
        f.marketplace_product_id,

        MAX(f.price_amount) FILTER (
            WHERE f.variant = 'standard'
        ) AS standard_avg_eur,

        MAX(f.price_amount) FILTER (
            WHERE f.variant = 'holo'
        ) AS holo_avg_eur

    FROM public.fact_card_prices f

    JOIN latest_snapshot s
        ON f.source_updated_at = s.snapshot_timestamp

    WHERE f.marketplace = 'Cardmarket'
      AND f.currency = 'EUR'
      AND f.price_type = 'avg'
      AND f.price_amount > 0

    GROUP BY
        f.card_id,
        f.marketplace_product_id

    HAVING COUNT(DISTINCT f.variant) = 2

),

paired_products AS MATERIALIZED (

    SELECT
        p.marketplace_product_id,
        p.card_id,
        c.rarity,
        p.standard_avg_eur,
        p.holo_avg_eur,

        p.holo_avg_eur
        / NULLIF(p.standard_avg_eur, 0)
            AS price_ratio,

        p.holo_avg_eur - p.standard_avg_eur
            AS absolute_difference_eur

    FROM paired_prices p

    JOIN analytics.vw_card_portfolio c
        ON p.card_id = c.card_id

    WHERE p.standard_avg_eur > 0
      AND p.holo_avg_eur > 0
      AND c.product_segment = 'Other physical expansions'
      AND c.rarity IS NOT NULL
      AND LOWER(c.rarity) <> 'none'

)

SELECT
    rarity,

    COUNT(*) AS paired_marketplace_products,

    COUNT(DISTINCT card_id)
        AS distinct_cards,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY standard_avg_eur
        )::NUMERIC,
        2
    ) AS median_standard_avg_eur,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY holo_avg_eur
        )::NUMERIC,
        2
    ) AS median_holo_avg_eur,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY price_ratio
        )::NUMERIC,
        2
    ) AS median_paired_price_ratio,

    ROUND(
        100.0 * (
            PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY price_ratio
            )::NUMERIC - 1
        ),
        2
    ) AS median_relative_difference_pct,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY absolute_difference_eur
        )::NUMERIC,
        2
    ) AS median_absolute_difference_eur,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE holo_avg_eur > standard_avg_eur
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS products_with_higher_holo_pct

FROM paired_products

GROUP BY rarity

HAVING COUNT(*) >= 30

ORDER BY
    median_paired_price_ratio DESC,
    rarity;


-- ============================================================
-- Q5. Relative pricing window signals
-- Optimized: filter and aggregate pricing before metadata joins
-- ============================================================

WITH latest_snapshot AS (

    SELECT MAX(source_updated_at) AS snapshot_timestamp

    FROM public.fact_card_prices

    WHERE marketplace = 'Cardmarket'
      AND currency = 'EUR'

),

product_metrics AS MATERIALIZED (

    SELECT
        f.card_id,
        f.marketplace_product_id,

        MAX(f.price_amount) FILTER (
            WHERE f.price_type = 'avg'
        ) AS standard_avg_eur,

        MAX(f.price_amount) FILTER (
            WHERE f.price_type = 'avg7'
        ) AS standard_avg7_eur,

        MAX(f.price_amount) FILTER (
            WHERE f.price_type = 'avg30'
        ) AS standard_avg30_eur

    FROM public.fact_card_prices f

    JOIN latest_snapshot s
        ON f.source_updated_at = s.snapshot_timestamp

    WHERE f.marketplace = 'Cardmarket'
      AND f.currency = 'EUR'
      AND f.variant = 'standard'
      AND f.price_type IN ('avg', 'avg7', 'avg30')
      AND f.price_amount > 0

    GROUP BY
        f.card_id,
        f.marketplace_product_id

),

eligible_products AS MATERIALIZED (

    SELECT
        *,

        standard_avg7_eur - standard_avg30_eur
            AS absolute_difference_eur,

        100.0 * (
            standard_avg7_eur
            / NULLIF(standard_avg30_eur, 0)
            - 1
        ) AS relative_difference_pct

    FROM product_metrics

    WHERE standard_avg7_eur > 0
      AND standard_avg30_eur >= 5

),

classified AS MATERIALIZED (

    SELECT
        p.*,

        c.card_name,
        c.set_name,
        c.series_name,
        c.rarity,

        CASE
            WHEN p.relative_difference_pct >= 20
                THEN 'Higher avg7 signal'

            WHEN p.relative_difference_pct <= -20
                THEN 'Lower avg7 signal'

            ELSE 'Within 20% band'

        END AS pricing_signal

    FROM eligible_products p

    JOIN analytics.vw_card_portfolio c
        ON p.card_id = c.card_id

)

SELECT
    marketplace_product_id,
    card_id,
    card_name,
    set_name,
    series_name,
    rarity,

    standard_avg_eur,
    standard_avg7_eur,
    standard_avg30_eur,

    ROUND(
        absolute_difference_eur,
        2
    ) AS absolute_difference_eur,

    ROUND(
        relative_difference_pct,
        2
    ) AS relative_difference_pct,

    pricing_signal,

    DENSE_RANK() OVER (

        PARTITION BY pricing_signal

        ORDER BY
            ABS(absolute_difference_eur) DESC

    ) AS signal_rank

FROM classified

ORDER BY
    ABS(absolute_difference_eur) DESC,
    marketplace_product_id;

