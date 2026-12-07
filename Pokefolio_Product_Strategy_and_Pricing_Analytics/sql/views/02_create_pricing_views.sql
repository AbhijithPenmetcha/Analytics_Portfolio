
-- ============================================================
-- Pokémon TCG Portfolio Intelligence
-- Pricing Analytical Views
-- ============================================================

BEGIN;


-- 1. Product-level pricing snapshot
-- Grain: one marketplace product per snapshot

CREATE OR REPLACE VIEW
analytics.vw_marketplace_pricing AS

WITH pricing_metrics AS (

    SELECT
        card_id,
        marketplace,
        marketplace_product_id,
        currency,
        source_updated_at,

        MAX(price_amount) FILTER (
            WHERE variant = 'standard'
              AND price_type = 'avg'
        ) AS standard_avg_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'standard'
              AND price_type = 'low'
        ) AS standard_low_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'standard'
              AND price_type = 'trend'
        ) AS standard_trend_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'standard'
              AND price_type = 'avg1'
        ) AS standard_avg1_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'standard'
              AND price_type = 'avg7'
        ) AS standard_avg7_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'standard'
              AND price_type = 'avg30'
        ) AS standard_avg30_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'holo'
              AND price_type = 'avg'
        ) AS holo_avg_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'holo'
              AND price_type = 'low'
        ) AS holo_low_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'holo'
              AND price_type = 'trend'
        ) AS holo_trend_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'holo'
              AND price_type = 'avg1'
        ) AS holo_avg1_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'holo'
              AND price_type = 'avg7'
        ) AS holo_avg7_eur,

        MAX(price_amount) FILTER (
            WHERE variant = 'holo'
              AND price_type = 'avg30'
        ) AS holo_avg30_eur

    FROM public.fact_card_prices

    WHERE marketplace = 'Cardmarket'
      AND currency = 'EUR'
      AND price_amount > 0

    GROUP BY
        card_id,
        marketplace,
        marketplace_product_id,
        currency,
        source_updated_at

)

SELECT
    p.card_id,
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
    c.illustrator,

    p.marketplace,
    p.marketplace_product_id,
    m.marketplace_product_name,
    m.marketplace_expansion_id,
    b.variant_mappings,

    p.currency,
    p.source_updated_at,

    p.standard_avg_eur,
    p.standard_low_eur,
    p.standard_trend_eur,
    p.standard_avg1_eur,
    p.standard_avg7_eur,
    p.standard_avg30_eur,

    p.holo_avg_eur,
    p.holo_low_eur,
    p.holo_trend_eur,
    p.holo_avg1_eur,
    p.holo_avg7_eur,
    p.holo_avg30_eur,

    CASE
        WHEN p.standard_avg_eur > 0
         AND p.holo_avg_eur > 0
        THEN ROUND(
            p.holo_avg_eur
            / p.standard_avg_eur,
            4
        )
    END AS paired_holo_standard_ratio,

    CASE
        WHEN p.standard_avg30_eur > 0
         AND p.standard_avg7_eur > 0
        THEN ROUND(
            100.0 * (
                p.standard_avg7_eur
                / p.standard_avg30_eur - 1
            ),
            2
        )
    END AS standard_avg7_vs_avg30_pct,

    CASE
        WHEN p.holo_avg30_eur > 0
         AND p.holo_avg7_eur > 0
        THEN ROUND(
            100.0 * (
                p.holo_avg7_eur
                / p.holo_avg30_eur - 1
            ),
            2
        )
    END AS holo_avg7_vs_avg30_pct

FROM pricing_metrics p

JOIN analytics.vw_card_portfolio c
    ON p.card_id = c.card_id

JOIN public.dim_marketplace_products m
    ON p.marketplace = m.marketplace
   AND p.marketplace_product_id =
       m.marketplace_product_id

JOIN public.bridge_card_marketplace b
    ON p.card_id = b.card_id
   AND p.marketplace = b.marketplace
   AND p.marketplace_product_id =
       b.marketplace_product_id;



-- 2. Card-level pricing benchmark
-- Grain: one physical card per latest global snapshot
-- Includes physical cards without validated pricing

CREATE OR REPLACE VIEW
analytics.vw_card_pricing AS

WITH latest_snapshot AS (

    SELECT MAX(source_updated_at) AS snapshot_timestamp

    FROM analytics.vw_marketplace_pricing

),

card_benchmarks AS (

    SELECT
        p.card_id,

        COUNT(*) AS marketplace_product_count,

        COUNT(p.standard_avg_eur)
            AS standard_priced_products,

        COUNT(p.holo_avg_eur)
            AS holo_priced_products,

        ROUND(
            PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY p.standard_avg_eur
            )::NUMERIC,
            4
        ) AS standard_price_benchmark_eur,

        ROUND(
            PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY p.holo_avg_eur
            )::NUMERIC,
            4
        ) AS holo_price_benchmark_eur,

        MIN(p.standard_avg_eur)
            AS minimum_standard_avg_eur,

        MAX(p.standard_avg_eur)
            AS maximum_standard_avg_eur

    FROM analytics.vw_marketplace_pricing p

    JOIN latest_snapshot s
        ON p.source_updated_at =
           s.snapshot_timestamp

    GROUP BY p.card_id

)

SELECT
    c.card_id,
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
    c.illustrator,

    'Cardmarket'::TEXT AS marketplace,
    'EUR'::TEXT AS currency,
    s.snapshot_timestamp AS source_updated_at,

    COALESCE(b.marketplace_product_count, 0)
        AS marketplace_product_count,

    COALESCE(b.standard_priced_products, 0)
        AS standard_priced_products,

    COALESCE(b.holo_priced_products, 0)
        AS holo_priced_products,

    b.standard_price_benchmark_eur,
    b.holo_price_benchmark_eur,
    b.minimum_standard_avg_eur,
    b.maximum_standard_avg_eur,

    b.card_id IS NOT NULL
        AS has_validated_pricing,

    b.standard_price_benchmark_eur IS NOT NULL
        AS has_standard_price,

    b.holo_price_benchmark_eur IS NOT NULL
        AS has_holo_price,

    CASE
        WHEN b.standard_price_benchmark_eur IS NULL
            THEN 'Unavailable'
        WHEN b.standard_price_benchmark_eur < 1
            THEN 'Under EUR 1'
        WHEN b.standard_price_benchmark_eur < 5
            THEN 'EUR 1-4.99'
        WHEN b.standard_price_benchmark_eur < 20
            THEN 'EUR 5-19.99'
        WHEN b.standard_price_benchmark_eur < 100
            THEN 'EUR 20-99.99'
        ELSE 'EUR 100+'
    END AS standard_price_tier,

    CASE
        WHEN b.standard_price_benchmark_eur IS NULL
            THEN 0
        WHEN b.standard_price_benchmark_eur < 1
            THEN 1
        WHEN b.standard_price_benchmark_eur < 5
            THEN 2
        WHEN b.standard_price_benchmark_eur < 20
            THEN 3
        WHEN b.standard_price_benchmark_eur < 100
            THEN 4
        ELSE 5
    END AS standard_price_tier_sort

FROM analytics.vw_card_portfolio c

CROSS JOIN latest_snapshot s

LEFT JOIN card_benchmarks b
    ON c.card_id = b.card_id

WHERE c.product_format = 'Physical';


COMMENT ON VIEW analytics.vw_marketplace_pricing IS
'Product-level marketplace pricing metrics.
One row per validated marketplace product
per pricing snapshot.';

COMMENT ON VIEW analytics.vw_card_pricing IS
'Physical card-level pricing benchmarks using
median marketplace average-price metrics.
Unpriced cards are retained for coverage analysis.
Benchmarks do not establish ordinary printing prices.';


COMMIT;
