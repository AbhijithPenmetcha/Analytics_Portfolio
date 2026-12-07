
-- ============================================================
-- 08. Cardmarket Pricing Integration Validation
-- ============================================================


-- Q1. Pricing integration scorecard

SELECT
    COUNT(*) AS pricing_observations,
    COUNT(DISTINCT card_id) AS priced_cards,
    COUNT(DISTINCT marketplace_product_id)
        AS marketplace_products,
    COUNT(DISTINCT marketplace) AS marketplaces,
    COUNT(DISTINCT currency) AS currencies,
    COUNT(DISTINCT source_updated_at) AS pricing_snapshots,
    COUNT(*) FILTER (
        WHERE price_amount <= 0
    ) AS invalid_prices,
    COUNT(*) FILTER (
        WHERE marketplace_product_id IS NULL
    ) AS missing_product_ids,
    MIN(source_updated_at) AS snapshot_timestamp,
    ROUND(
        100.0 * COUNT(DISTINCT card_id)
        / NULLIF(
            (
                SELECT COUNT(*)
                FROM analytics.vw_card_portfolio
                WHERE product_format = 'Physical'
            ),
            0
        ),
        2
    ) AS physical_pricing_coverage_pct
FROM public.fact_card_prices
WHERE marketplace = 'Cardmarket';


-- Q2. Pricing metric availability and distribution

SELECT
    variant,
    price_type,
    COUNT(*) AS observations,
    COUNT(DISTINCT card_id) AS distinct_cards,
    MIN(price_amount) AS minimum_price_eur,
    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price_amount)::NUMERIC,
        2
    ) AS median_price_eur,
    ROUND(AVG(price_amount), 2) AS mean_price_eur,
    MAX(price_amount) AS maximum_price_eur
FROM public.fact_card_prices
WHERE marketplace = 'Cardmarket'
GROUP BY variant, price_type
ORDER BY variant, price_type;


-- Q3. Compare recent pricing metrics
-- Determine whether avg1, avg7 and avg30
-- contain distinct values.

WITH product_metrics AS (
    SELECT
        marketplace_product_id,
        variant,
        source_updated_at,
        MAX(price_amount) FILTER (
            WHERE price_type = 'avg1'
        ) AS avg1,
        MAX(price_amount) FILTER (
            WHERE price_type = 'avg7'
        ) AS avg7,
        MAX(price_amount) FILTER (
            WHERE price_type = 'avg30'
        ) AS avg30
    FROM public.fact_card_prices
    WHERE marketplace = 'Cardmarket'
    GROUP BY
        marketplace_product_id,
        variant,
        source_updated_at
),
complete_metrics AS (
    SELECT *
    FROM product_metrics
    WHERE avg1 IS NOT NULL
      AND avg7 IS NOT NULL
      AND avg30 IS NOT NULL
)
SELECT
    variant,
    COUNT(*) AS comparable_products,
    COUNT(*) FILTER (
        WHERE avg1 = avg7
          AND avg7 = avg30
    ) AS all_three_equal,
    COUNT(*) FILTER (
        WHERE avg1 <> avg7
           OR avg7 <> avg30
    ) AS differing_metrics,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE avg1 <> avg7
               OR avg7 <> avg30
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS differing_metrics_pct
FROM complete_metrics
GROUP BY variant
ORDER BY variant;
