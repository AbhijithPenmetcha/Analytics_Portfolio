
-- QUERY 1: View row counts and grain validation

WITH view_checks AS (

    SELECT
        'Card portfolio' AS view_name,
        COUNT(*) AS actual_rows,
        COUNT(DISTINCT card_id) AS unique_keys,
        23919 AS expected_rows
    FROM analytics.vw_card_portfolio

    UNION ALL

    SELECT
        'Expansion portfolio',
        COUNT(*),
        COUNT(DISTINCT set_id),
        221
    FROM analytics.vw_expansion_portfolio

    UNION ALL

    SELECT
        'Character relationships',
        COUNT(*),
        COUNT(DISTINCT (card_id, pokemon_id)),
        20286
    FROM analytics.vw_character_relationships

    UNION ALL

    SELECT
        'Pokemon representation',
        COUNT(*),
        COUNT(DISTINCT pokemon_id),
        1025
    FROM analytics.vw_pokemon_representation

    UNION ALL

    SELECT
        'Illustrator portfolio',
        COUNT(*),
        COUNT(DISTINCT (illustrator, product_format)),
        (
            SELECT COUNT(DISTINCT (
                illustrator, product_format
            ))
            FROM analytics.vw_card_portfolio
            WHERE has_illustrator
        )
    FROM analytics.vw_illustrator_portfolio

    UNION ALL

    SELECT
        'Variant portfolio',
        COUNT(*),
        COUNT(DISTINCT variant_id),
        30957
    FROM analytics.vw_variant_portfolio

)

SELECT *,
    CASE
        WHEN actual_rows = expected_rows
         AND actual_rows = unique_keys
            THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM view_checks;


-- QUERY 2: Reconcile analytical metrics

SELECT
    COUNT(*) AS total_cards,

    COUNT(*) FILTER (
        WHERE product_format = 'Physical'
    ) AS physical_cards,

    COUNT(*) FILTER (
        WHERE product_format = 'Digital'
    ) AS digital_cards,

    COUNT(*) FILTER (
        WHERE NOT has_illustrator
    ) AS missing_illustrators,

    COUNT(*) FILTER (
        WHERE NOT has_variant_documentation
    ) AS missing_variant_documentation,

    SUM(documented_variant_count)
        AS total_documented_variants

FROM analytics.vw_card_portfolio;


-- QUERY 3: Product segmentation reconciliation

SELECT
    product_format,
    product_segment,
    COUNT(*) AS expansion_count,
    SUM(actual_card_count) AS card_count
FROM analytics.vw_expansion_portfolio
GROUP BY product_format, product_segment
ORDER BY product_format, card_count DESC;


-- QUERY 4: Fractional attribution reconciliation

SELECT
    product_format,
    COUNT(*) AS species_relationships,
    COUNT(DISTINCT card_id) AS unique_cards,
    ROUND(SUM(fractional_card_weight), 4)
        AS fractional_card_total,

    CASE
        WHEN ABS(
            SUM(fractional_card_weight)
            - COUNT(DISTINCT card_id)
        ) < 0.0001
            THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM analytics.vw_character_relationships
WHERE category_source = 'Pokemon'
GROUP BY product_format;


-- QUERY 5: Character representation reconciliation

SELECT
    COUNT(*) AS total_species,

    COUNT(*) FILTER (
        WHERE represented_physically
    ) AS physical_species,

    COUNT(*) FILTER (
        WHERE represented_digitally
    ) AS digital_species,

    COUNT(*) FILTER (
        WHERE representation_segment = 'Physical only'
    ) AS physical_only_species,

    COUNT(*) FILTER (
        WHERE representation_segment = 'Not represented'
    ) AS unrepresented_species

FROM analytics.vw_pokemon_representation;


-- QUERY 6: Tinkaton end-to-end analytical verification

SELECT
    pokemon_id,
    pokemon_name,
    species_category,
    generation,
    primary_game_type,
    secondary_game_type,
    base_stat_total,
    physical_cards,
    digital_cards,
    representation_segment
FROM analytics.vw_pokemon_representation
WHERE pokemon_id = 959;
