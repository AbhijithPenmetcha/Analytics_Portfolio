
/*
Project: Pokéfolio
File: 05_product_segmentation.sql
Purpose: Validate product portfolio segmentation
*/


-- =========================================================
-- QUERY 1: Complete expansion portfolio inventory
-- =========================================================

SELECT
    sr.series_name,
    s.set_id,
    s.set_name,
    s.product_format,
    s.release_date,
    s.official_card_count,
    s.total_card_count AS reported_total,
    COUNT(c.card_id) AS actual_cards
FROM dim_sets s
JOIN dim_series sr
    ON s.series_id = sr.series_id
LEFT JOIN dim_cards c
    ON s.set_id = c.set_id
GROUP BY
    sr.series_name,
    s.set_id,
    s.set_name,
    s.product_format,
    s.release_date,
    s.official_card_count,
    s.total_card_count
ORDER BY
    s.product_format,
    sr.series_name,
    s.release_date;


-- =========================================================
-- QUERY 2: Potential promotional and specialty collections
-- =========================================================

SELECT
    sr.series_name,
    s.set_id,
    s.set_name,
    s.product_format,
    s.release_date,
    COUNT(c.card_id) AS actual_cards
FROM dim_sets s
JOIN dim_series sr
    ON s.series_id = sr.series_id
LEFT JOIN dim_cards c
    ON s.set_id = c.set_id
WHERE
    s.set_name ~* 
        '(promo|trainer kit|starter|deck|jumbo|sample|collection|battle|pop series)'
    OR sr.series_id IN (
        'mc', 'misc', 'pop', 'tk'
    )
GROUP BY
    sr.series_name,
    s.set_id,
    s.set_name,
    s.product_format,
    s.release_date
ORDER BY
    sr.series_name,
    s.release_date;


-- =========================================================
-- QUERY 3: Promotional rarity versus promotional set name
-- =========================================================

WITH promo_flags AS (

    SELECT
        c.card_id,
        s.product_format,

        COALESCE(
            c.rarity ILIKE '%promo%',
            FALSE
        ) AS promo_rarity_flag,

        COALESCE(
            s.set_name ILIKE '%promo%',
            FALSE
        ) AS promo_set_name_flag

    FROM dim_cards c
    JOIN dim_sets s
        ON c.set_id = s.set_id

)

SELECT
    product_format,
    promo_rarity_flag,
    promo_set_name_flag,
    COUNT(*) AS card_count
FROM promo_flags
GROUP BY
    product_format,
    promo_rarity_flag,
    promo_set_name_flag
ORDER BY
    product_format,
    promo_rarity_flag DESC,
    promo_set_name_flag DESC;


-- =========================================================
-- QUERY 4: Product format and card category composition
-- =========================================================

SELECT
    s.product_format,
    c.category,
    COUNT(*) AS card_count,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (
            PARTITION BY s.product_format
        ),
        2
    ) AS format_share_pct,

    COUNT(DISTINCT c.set_id)
        AS expansions_represented,

    COUNT(DISTINCT c.illustrator)
        AS distinct_source_illustrators

FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
GROUP BY
    s.product_format,
    c.category
ORDER BY
    s.product_format,
    card_count DESC;
