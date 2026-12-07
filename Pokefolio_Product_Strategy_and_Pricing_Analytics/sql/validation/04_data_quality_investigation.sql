
/*
Project: Pokéfolio
File: 04_data_quality_investigation.sql
Purpose: Investigate data quality exceptions
*/


-- =========================================================
-- QUERY 1: Missing illustrators by product series
-- =========================================================

SELECT
    sr.series_name,
    s.product_format,
    c.category,
    COUNT(*) AS total_cards,
    COUNT(*) FILTER (
        WHERE c.illustrator IS NULL
    ) AS missing_illustrators,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE c.illustrator IS NULL
        ) / COUNT(*),
        2
    ) AS missing_pct
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
JOIN dim_series sr
    ON s.series_id = sr.series_id
GROUP BY
    sr.series_name,
    s.product_format,
    c.category
HAVING COUNT(*) FILTER (
    WHERE c.illustrator IS NULL
) > 0
ORDER BY missing_illustrators DESC;


-- =========================================================
-- QUERY 2: Trainer and Energy cards with Pokemon attributes
-- =========================================================

SELECT
    c.card_id,
    c.card_name,
    c.category,
    s.set_name,
    s.release_date,
    c.hp,
    c.stage,
    c.retreat_cost,
    c.rarity
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
WHERE c.category <> 'Pokemon'
    AND (
        c.hp IS NOT NULL
        OR c.stage IS NOT NULL
        OR c.retreat_cost IS NOT NULL
    )
ORDER BY
    c.category,
    c.hp DESC NULLS LAST,
    s.release_date,
    c.card_id;


-- =========================================================
-- QUERY 3: Pokemon cards without documented stages
-- =========================================================

SELECT
    sr.series_name,
    s.product_format,
    c.rarity,
    COUNT(*) AS missing_stage_cards
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
JOIN dim_series sr
    ON s.series_id = sr.series_id
WHERE c.category = 'Pokemon'
    AND c.stage IS NULL
GROUP BY
    sr.series_name,
    s.product_format,
    c.rarity
ORDER BY missing_stage_cards DESC;


-- =========================================================
-- QUERY 4: Expansion count discrepancies
-- =========================================================

SELECT
    s.set_id,
    s.set_name,
    sr.series_name,
    s.product_format,
    s.release_date,
    s.official_card_count,
    s.total_card_count AS reported_total,
    COUNT(c.card_id) AS actual_cards,
    s.total_card_count - COUNT(c.card_id)
        AS count_difference,
    ROUND(
        100.0 * COUNT(c.card_id)
        / NULLIF(s.total_card_count, 0),
        2
    ) AS catalogue_coverage_pct
FROM dim_sets s
JOIN dim_series sr
    ON s.series_id = sr.series_id
LEFT JOIN dim_cards c
    ON s.set_id = c.set_id
GROUP BY
    s.set_id,
    s.set_name,
    sr.series_name,
    s.product_format,
    s.release_date,
    s.official_card_count,
    s.total_card_count
HAVING s.total_card_count <> COUNT(c.card_id)
ORDER BY count_difference DESC;


-- =========================================================
-- QUERY 5: Potential placeholder release dates
-- =========================================================

SELECT
    s.set_id,
    s.set_name,
    sr.series_name,
    s.product_format,
    s.release_date,
    COUNT(c.card_id) AS actual_cards
FROM dim_sets s
JOIN dim_series sr
    ON s.series_id = sr.series_id
LEFT JOIN dim_cards c
    ON s.set_id = c.set_id
WHERE
    (
        EXTRACT(MONTH FROM s.release_date) = 1
        AND EXTRACT(DAY FROM s.release_date) = 1
    )
    OR s.release_date < DATE '1998-01-01'
GROUP BY
    s.set_id,
    s.set_name,
    sr.series_name,
    s.product_format,
    s.release_date
ORDER BY s.release_date;


-- =========================================================
-- QUERY 6: Variant documentation coverage by series
-- =========================================================

WITH variant_counts AS (

    SELECT
        card_id,
        COUNT(*) AS variant_count
    FROM card_variants
    GROUP BY card_id

)

SELECT
    sr.series_name,
    s.product_format,
    COUNT(*) AS total_cards,
    COUNT(vc.card_id) AS cards_with_variants,
    COUNT(*) - COUNT(vc.card_id)
        AS cards_without_variants,
    COALESCE(SUM(vc.variant_count), 0)
        AS total_variant_records,
    ROUND(
        100.0 * COUNT(vc.card_id) / COUNT(*),
        2
    ) AS variant_coverage_pct
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
JOIN dim_series sr
    ON s.series_id = sr.series_id
LEFT JOIN variant_counts vc
    ON c.card_id = vc.card_id
GROUP BY
    sr.series_name,
    s.product_format
ORDER BY variant_coverage_pct, total_cards DESC;
