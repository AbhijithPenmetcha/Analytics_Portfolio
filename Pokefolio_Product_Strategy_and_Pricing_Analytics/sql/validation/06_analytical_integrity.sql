
/*
Project: Pokéfolio
File: 06_analytical_integrity.sql
Purpose: Validate analytical relationships and aggregation grain
*/


-- =========================================================
-- QUERY 1: Card-to-Pokemon relationship coverage
-- =========================================================

WITH species_counts AS (
    SELECT
        card_id,
        COUNT(*) AS species_count
    FROM bridge_card_pokemon
    GROUP BY card_id
)

SELECT
    s.product_format,
    c.category,
    COUNT(*) AS total_cards,

    COUNT(*) FILTER (
        WHERE sc.species_count IS NULL
    ) AS cards_without_species,

    COUNT(*) FILTER (
        WHERE sc.species_count = 1
    ) AS single_species_cards,

    COUNT(*) FILTER (
        WHERE sc.species_count > 1
    ) AS multi_species_cards,

    COALESCE(SUM(sc.species_count), 0)
        AS total_species_relationships,

    ROUND(
        100.0 * COUNT(sc.card_id) / COUNT(*),
        2
    ) AS species_mapping_coverage_pct

FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
LEFT JOIN species_counts sc
    ON c.card_id = sc.card_id
GROUP BY s.product_format, c.category
ORDER BY s.product_format, c.category;


-- =========================================================
-- QUERY 2: Pokemon species representation by generation
-- =========================================================

WITH species_representation AS (
    SELECT
        b.pokemon_id,

        COUNT(DISTINCT c.card_id) FILTER (
            WHERE s.product_format = 'Physical'
        ) AS physical_cards,

        COUNT(DISTINCT c.card_id) FILTER (
            WHERE s.product_format = 'Digital'
        ) AS digital_cards

    FROM bridge_card_pokemon b
    JOIN dim_cards c
        ON b.card_id = c.card_id
    JOIN dim_sets s
        ON c.set_id = s.set_id
    WHERE c.category = 'Pokemon'
    GROUP BY b.pokemon_id
)

SELECT
    p.generation,
    COUNT(*) AS total_species,

    COUNT(*) FILTER (
        WHERE sr.physical_cards > 0
    ) AS species_in_physical,

    COUNT(*) FILTER (
        WHERE sr.digital_cards > 0
    ) AS species_in_digital,

    COUNT(*) FILTER (
        WHERE COALESCE(sr.physical_cards, 0) = 0
          AND COALESCE(sr.digital_cards, 0) = 0
    ) AS species_without_cards,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE COALESCE(sr.physical_cards, 0) > 0
               OR COALESCE(sr.digital_cards, 0) > 0
        ) / COUNT(*),
        2
    ) AS representation_coverage_pct

FROM dim_pokemon p
LEFT JOIN species_representation sr
    ON p.pokemon_id = sr.pokemon_id
GROUP BY p.generation
ORDER BY MIN(p.pokemon_id);


-- =========================================================
-- QUERY 3: Card type relationship coverage
-- =========================================================

WITH type_counts AS (
    SELECT
        card_id,
        COUNT(*) AS type_count
    FROM bridge_card_types
    GROUP BY card_id
)

SELECT
    s.product_format,
    c.category,
    COUNT(*) AS total_cards,

    COUNT(*) FILTER (
        WHERE tc.type_count IS NULL
    ) AS cards_without_types,

    COUNT(*) FILTER (
        WHERE tc.type_count = 1
    ) AS single_type_cards,

    COUNT(*) FILTER (
        WHERE tc.type_count > 1
    ) AS multi_type_cards,

    COALESCE(SUM(tc.type_count), 0)
        AS total_type_relationships

FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
LEFT JOIN type_counts tc
    ON c.card_id = tc.card_id
GROUP BY s.product_format, c.category
ORDER BY s.product_format, c.category;


-- =========================================================
-- QUERY 4: Demonstrate join fan-out risk
-- =========================================================

SELECT
    s.product_format,
    COUNT(*) AS joined_rows,
    COUNT(DISTINCT c.card_id) AS distinct_cards,

    COUNT(*) - COUNT(DISTINCT c.card_id)
        AS additional_join_rows,

    ROUND(
        COUNT(*)::NUMERIC
        / NULLIF(COUNT(DISTINCT c.card_id), 0),
        2
    ) AS join_expansion_factor

FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
LEFT JOIN bridge_card_pokemon bcp
    ON c.card_id = bcp.card_id
LEFT JOIN bridge_card_types bct
    ON c.card_id = bct.card_id
LEFT JOIN card_variants cv
    ON c.card_id = cv.card_id
GROUP BY s.product_format
ORDER BY s.product_format;


-- =========================================================
-- QUERY 5: Final analytical integrity exceptions
-- Expected: zero exceptions for every check
-- =========================================================

WITH integrity_checks AS (

    SELECT
        'Invalid Pokemon type system' AS check_name,
        COUNT(*) AS exceptions
    FROM bridge_pokemon_types b
    JOIN dim_types t
        ON b.type_id = t.type_id
    WHERE t.type_system <> 'Game'

    UNION ALL

    SELECT
        'Invalid card type system',
        COUNT(*)
    FROM bridge_card_types b
    JOIN dim_types t
        ON b.type_id = t.type_id
    WHERE t.type_system <> 'TCG'

    UNION ALL

    SELECT
        'Incorrect Pokemon base stat total',
        COUNT(*)
    FROM dim_pokemon
    WHERE base_stat_total IS DISTINCT FROM (
        base_hp + base_attack + base_defense
        + base_special_attack
        + base_special_defense + base_speed
    )

    UNION ALL

    SELECT
        'Invalid product format',
        COUNT(*)
    FROM dim_sets
    WHERE product_format IS NULL
       OR product_format NOT IN ('Physical', 'Digital')

    UNION ALL

    SELECT
        'Invalid variant JSONB attributes',
        COUNT(*)
    FROM card_variants
    WHERE jsonb_typeof(variant_attributes) <> 'object'

    UNION ALL

    SELECT
        'Pokemon without game types',
        COUNT(*)
    FROM dim_pokemon p
    WHERE NOT EXISTS (
        SELECT 1
        FROM bridge_pokemon_types b
        WHERE b.pokemon_id = p.pokemon_id
    )

    UNION ALL

    SELECT
        'Self-referencing evolution predecessor',
        COUNT(*)
    FROM dim_pokemon
    WHERE pokemon_id = evolves_from_id

)

SELECT
    check_name,
    exceptions,
    CASE
        WHEN exceptions = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM integrity_checks
ORDER BY check_name;
