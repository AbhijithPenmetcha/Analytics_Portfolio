
/*
Project: Pokéfolio
File: 01_verify_database.sql
Purpose: Post-load database verification
Database: pokemon_tcg_intelligence
*/


-- =========================================================
-- QUERY 1: Confirm database connection
-- =========================================================

SELECT
    current_database() AS database_name,
    current_schema() AS schema_name,
    current_user AS database_user;


-- =========================================================
-- QUERY 2: Verify table record counts
-- =========================================================

WITH table_counts AS (

    SELECT 'dim_series' AS table_name,
           COUNT(*) AS actual_rows, 21 AS expected_rows
    FROM dim_series

    UNION ALL

    SELECT 'dim_sets', COUNT(*), 221
    FROM dim_sets

    UNION ALL

    SELECT 'dim_cards', COUNT(*), 23919
    FROM dim_cards

    UNION ALL

    SELECT 'dim_pokemon', COUNT(*), 1025
    FROM dim_pokemon

    UNION ALL

    SELECT 'dim_types', COUNT(*), 29
    FROM dim_types

    UNION ALL

    SELECT 'bridge_pokemon_types', COUNT(*), 1551
    FROM bridge_pokemon_types

    UNION ALL

    SELECT 'bridge_card_types', COUNT(*), 20461
    FROM bridge_card_types

    UNION ALL

    SELECT 'bridge_card_pokemon', COUNT(*), 20286
    FROM bridge_card_pokemon

    UNION ALL

    SELECT 'card_variants', COUNT(*), 30957
    FROM card_variants

    UNION ALL

    SELECT 'fact_card_prices', COUNT(*), 0
    FROM fact_card_prices
)

SELECT
    table_name,
    expected_rows,
    actual_rows,
    actual_rows - expected_rows AS difference,
    CASE
        WHEN actual_rows = expected_rows THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM table_counts
ORDER BY table_name;


-- =========================================================
-- QUERY 3: Verify product portfolio relationships
-- =========================================================

SELECT
    s.product_format,
    COUNT(DISTINCT sr.series_id) AS series_count,
    COUNT(DISTINCT s.set_id) AS expansion_count,
    COUNT(c.card_id) AS card_count
FROM dim_series sr
JOIN dim_sets s
    ON sr.series_id = s.series_id
LEFT JOIN dim_cards c
    ON s.set_id = c.set_id
GROUP BY s.product_format
ORDER BY card_count DESC;


-- =========================================================
-- QUERY 4: Verify separate type systems
-- =========================================================

SELECT
    type_system,
    COUNT(*) AS type_count,
    STRING_AGG(
        type_name,
        ', ' ORDER BY type_name
    ) AS available_types
FROM dim_types
GROUP BY type_system
ORDER BY type_system;


-- =========================================================
-- QUERY 5: Verify multi-table card relationships
-- =========================================================

SELECT
    c.card_id,
    c.card_name,
    sr.series_name,
    s.set_name,
    s.release_date,
    s.product_format,
    c.rarity,
    c.illustrator,
    c.hp AS card_hp,
    p.pokemon_id,
    p.pokemon_name,
    p.species_category,
    p.generation,
    p.base_stat_total
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
JOIN dim_series sr
    ON s.series_id = sr.series_id
JOIN bridge_card_pokemon bcp
    ON c.card_id = bcp.card_id
JOIN dim_pokemon p
    ON bcp.pokemon_id = p.pokemon_id
WHERE c.card_id = 'sv02-240';


-- =========================================================
-- QUERY 6: Verify game types versus card types
-- =========================================================

WITH game_types AS (

    SELECT
        b.pokemon_id,
        STRING_AGG(
            t.type_name,
            ', ' ORDER BY b.type_slot
        ) AS pokemon_game_types
    FROM bridge_pokemon_types b
    JOIN dim_types t
        ON b.type_id = t.type_id
    WHERE t.type_system = 'Game'
    GROUP BY b.pokemon_id
),

card_types AS (

    SELECT
        b.card_id,
        STRING_AGG(
            t.type_name,
            ', ' ORDER BY t.type_name
        ) AS tcg_card_types
    FROM bridge_card_types b
    JOIN dim_types t
        ON b.type_id = t.type_id
    WHERE t.type_system = 'TCG'
    GROUP BY b.card_id
)

SELECT
    c.card_id,
    c.card_name,
    p.pokemon_name,
    gt.pokemon_game_types,
    ct.tcg_card_types
FROM dim_cards c
JOIN bridge_card_pokemon bcp
    ON c.card_id = bcp.card_id
JOIN dim_pokemon p
    ON bcp.pokemon_id = p.pokemon_id
LEFT JOIN game_types gt
    ON p.pokemon_id = gt.pokemon_id
LEFT JOIN card_types ct
    ON c.card_id = ct.card_id
WHERE c.card_id = 'sv02-240';


-- =========================================================
-- QUERY 7: Verify variant storage and JSONB
-- =========================================================

SELECT
    variant_type,
    COUNT(*) AS variant_records,
    COUNT(DISTINCT card_id) AS distinct_cards,
    COUNT(*) FILTER (
        WHERE variant_attributes <> '{}'::JSONB
    ) AS records_with_extra_attributes
FROM card_variants
GROUP BY variant_type
ORDER BY variant_records DESC;


-- =========================================================
-- QUERY 8: Verify source-reported expansion count differences
-- =========================================================

SELECT
    s.set_id,
    s.set_name,
    s.total_card_count AS reported_total,
    COUNT(c.card_id) AS actual_card_count,
    s.total_card_count - COUNT(c.card_id)
        AS count_difference
FROM dim_sets s
LEFT JOIN dim_cards c
    ON s.set_id = c.set_id
GROUP BY
    s.set_id,
    s.set_name,
    s.total_card_count
HAVING s.total_card_count <> COUNT(c.card_id)
ORDER BY count_difference DESC;


-- =========================================================
-- QUERY 9: Final database record count
-- =========================================================

SELECT
    (SELECT COUNT(*) FROM dim_series)
    + (SELECT COUNT(*) FROM dim_sets)
    + (SELECT COUNT(*) FROM dim_cards)
    + (SELECT COUNT(*) FROM dim_pokemon)
    + (SELECT COUNT(*) FROM dim_types)
    + (SELECT COUNT(*) FROM bridge_pokemon_types)
    + (SELECT COUNT(*) FROM bridge_card_types)
    + (SELECT COUNT(*) FROM bridge_card_pokemon)
    + (SELECT COUNT(*) FROM card_variants)
    + (SELECT COUNT(*) FROM fact_card_prices)
    AS total_database_records;
