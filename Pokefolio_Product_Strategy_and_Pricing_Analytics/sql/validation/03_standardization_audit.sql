
/*
Project: Pokéfolio
File: 03_standardization_audit.sql
Purpose: Identify categorical standardization requirements
*/


-- =========================================================
-- QUERY 1: Complete rarity vocabulary by product format
-- =========================================================

SELECT
    s.product_format,
    c.rarity,
    COUNT(*) AS card_count
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
GROUP BY s.product_format, c.rarity
ORDER BY s.product_format, c.rarity;


-- =========================================================
-- QUERY 2: Complete stage vocabulary
-- =========================================================

SELECT
    category,
    stage,
    COUNT(*) AS card_count
FROM dim_cards
GROUP BY category, stage
ORDER BY category, stage NULLS LAST;


-- =========================================================
-- QUERY 3: Regulation mark normalization
-- =========================================================

SELECT
    regulation_mark AS original_value,
    UPPER(TRIM(regulation_mark)) AS standardized_value,
    COUNT(*) AS card_count
FROM dim_cards
WHERE regulation_mark IS NOT NULL
GROUP BY regulation_mark
ORDER BY standardized_value, original_value;


-- =========================================================
-- QUERY 4: Blank strings and whitespace inconsistencies
-- =========================================================

SELECT
    attribute,
    COUNT(*) FILTER (
        WHERE attribute_value IS NULL
    ) AS null_records,
    COUNT(*) FILTER (
        WHERE TRIM(attribute_value) = ''
    ) AS blank_records,
    COUNT(*) FILTER (
        WHERE attribute_value <> TRIM(attribute_value)
    ) AS whitespace_issues
FROM dim_cards c
CROSS JOIN LATERAL (
    VALUES
        ('card_name', c.card_name),
        ('category', c.category),
        ('rarity', c.rarity),
        ('illustrator', c.illustrator),
        ('stage', c.stage),
        ('evolves_from', c.evolves_from),
        ('regulation_mark', c.regulation_mark)
) AS attributes(attribute, attribute_value)
GROUP BY attribute
ORDER BY attribute;


-- =========================================================
-- QUERY 5: Potential illustrator naming inconsistencies
-- =========================================================

SELECT
    LOWER(TRIM(illustrator)) AS normalized_name,
    COUNT(DISTINCT illustrator) AS naming_variations,
    STRING_AGG(
        DISTINCT illustrator,
        ' | ' ORDER BY illustrator
    ) AS original_names,
    COUNT(*) AS affected_cards
FROM dim_cards
WHERE NULLIF(TRIM(illustrator), '') IS NOT NULL
GROUP BY LOWER(TRIM(illustrator))
HAVING COUNT(DISTINCT illustrator) > 1
ORDER BY affected_cards DESC;
