
/*
Project: Pokéfolio
File: 02_data_profiling.sql
Purpose: Comprehensive data quality profiling
Phase: Day 4 - Analytical Preparation
*/


-- =========================================================
-- QUERY 1: Card attribute completeness
-- =========================================================

SELECT
    attribute,
    total_records,
    populated_records,
    total_records - populated_records AS missing_records,
    ROUND(
        100.0 * populated_records
        / NULLIF(total_records, 0),
        2
    ) AS completeness_pct
FROM (

    SELECT 'Card name' AS attribute,
           COUNT(*) AS total_records,
           COUNT(card_name) AS populated_records
    FROM dim_cards

    UNION ALL

    SELECT 'Rarity', COUNT(*), COUNT(rarity)
    FROM dim_cards

    UNION ALL

    SELECT 'Illustrator', COUNT(*), COUNT(illustrator)
    FROM dim_cards

    UNION ALL

    SELECT 'HP', COUNT(*), COUNT(hp)
    FROM dim_cards

    UNION ALL

    SELECT 'Stage', COUNT(*), COUNT(stage)
    FROM dim_cards

    UNION ALL

    SELECT 'Evolves from', COUNT(*), COUNT(evolves_from)
    FROM dim_cards

    UNION ALL

    SELECT 'Retreat cost', COUNT(*), COUNT(retreat_cost)
    FROM dim_cards

    UNION ALL

    SELECT 'Regulation mark', COUNT(*), COUNT(regulation_mark)
    FROM dim_cards

) AS completeness
ORDER BY completeness_pct DESC;


-- =========================================================
-- QUERY 2: Category-specific completeness
-- =========================================================

SELECT
    category,
    COUNT(*) AS total_cards,
    COUNT(illustrator) AS illustrator_populated,
    COUNT(hp) AS hp_populated,
    COUNT(stage) AS stage_populated,
    COUNT(retreat_cost) AS retreat_populated,
    COUNT(regulation_mark) AS regulation_populated,
    ROUND(
        100.0 * COUNT(illustrator) / COUNT(*),
        2
    ) AS illustrator_coverage_pct
FROM dim_cards
GROUP BY category
ORDER BY total_cards DESC;


-- =========================================================
-- QUERY 3: Rarity vocabulary and distribution
-- =========================================================

SELECT
    rarity,
    COUNT(*) AS card_count,
    COUNT(*) FILTER (
        WHERE s.product_format = 'Physical'
    ) AS physical_cards,
    COUNT(*) FILTER (
        WHERE s.product_format = 'Digital'
    ) AS digital_cards,
    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (),
        2
    ) AS portfolio_share_pct
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
GROUP BY rarity
ORDER BY card_count DESC, rarity;


-- =========================================================
-- QUERY 4: Evolution stage vocabulary
-- =========================================================

SELECT
    category,
    stage,
    COUNT(*) AS card_count
FROM dim_cards
GROUP BY category, stage
ORDER BY category, card_count DESC;


-- =========================================================
-- QUERY 5: Regulation mark distribution
-- =========================================================

SELECT
    c.regulation_mark,
    COUNT(*) AS card_count,
    MIN(s.release_date) AS earliest_release,
    MAX(s.release_date) AS latest_release
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
GROUP BY c.regulation_mark
ORDER BY c.regulation_mark NULLS LAST;


-- =========================================================
-- QUERY 6: Numerical attribute profiling
-- =========================================================

SELECT
    s.product_format,
    c.category,
    COUNT(*) AS total_cards,
    COUNT(c.hp) AS cards_with_hp,
    MIN(c.hp) AS minimum_hp,
    MAX(c.hp) AS maximum_hp,
    ROUND(AVG(c.hp), 2) AS average_hp,
    PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY c.hp) AS median_hp,
    MIN(c.retreat_cost) AS minimum_retreat,
    MAX(c.retreat_cost) AS maximum_retreat,
    ROUND(
        AVG(c.retreat_cost),
        2
    ) AS average_retreat
FROM dim_cards c
JOIN dim_sets s
    ON c.set_id = s.set_id
GROUP BY s.product_format, c.category
ORDER BY s.product_format, c.category;


-- =========================================================
-- QUERY 7: Pokemon species attribute completeness
-- =========================================================

SELECT
    attribute,
    total_records,
    populated_records,
    total_records - populated_records AS missing_records,
    ROUND(
        100.0 * populated_records
        / NULLIF(total_records, 0),
        2
    ) AS completeness_pct
FROM (

    SELECT 'Species category' AS attribute,
           COUNT(*) AS total_records,
           COUNT(species_category) AS populated_records
    FROM dim_pokemon

    UNION ALL

    SELECT 'Generation', COUNT(*), COUNT(generation)
    FROM dim_pokemon

    UNION ALL

    SELECT 'Color', COUNT(*), COUNT(color)
    FROM dim_pokemon

    UNION ALL

    SELECT 'Shape', COUNT(*), COUNT(shape)
    FROM dim_pokemon

    UNION ALL

    SELECT 'Habitat', COUNT(*), COUNT(habitat)
    FROM dim_pokemon

    UNION ALL

    SELECT 'Height', COUNT(*), COUNT(height_m)
    FROM dim_pokemon

    UNION ALL

    SELECT 'Weight', COUNT(*), COUNT(weight_kg)
    FROM dim_pokemon

    UNION ALL

    SELECT 'Base experience', COUNT(*), COUNT(base_experience)
    FROM dim_pokemon

    UNION ALL

    SELECT 'Base stat total', COUNT(*), COUNT(base_stat_total)
    FROM dim_pokemon

    UNION ALL

    SELECT 'Evolution predecessor', COUNT(*), COUNT(evolves_from_id)
    FROM dim_pokemon

) AS completeness
ORDER BY completeness_pct DESC;


-- =========================================================
-- QUERY 8: Series-level catalogue coverage
-- =========================================================

WITH expansion_coverage AS (

    SELECT
        s.set_id,
        s.series_id,
        s.product_format,
        s.release_date,
        s.total_card_count,
        COUNT(c.card_id) AS actual_card_count
    FROM dim_sets s
    LEFT JOIN dim_cards c
        ON s.set_id = c.set_id
    GROUP BY
        s.set_id,
        s.series_id,
        s.product_format,
        s.release_date,
        s.total_card_count

)

SELECT
    sr.series_name,
    ec.product_format,
    COUNT(*) AS expansion_count,
    SUM(ec.total_card_count) AS reported_cards,
    SUM(ec.actual_card_count) AS actual_cards,
    SUM(ec.total_card_count)
        - SUM(ec.actual_card_count) AS count_difference,
    ROUND(
        100.0 * SUM(ec.actual_card_count)
        / NULLIF(SUM(ec.total_card_count), 0),
        2
    ) AS catalogue_coverage_pct,
    MIN(ec.release_date) AS earliest_release,
    MAX(ec.release_date) AS latest_release
FROM expansion_coverage ec
JOIN dim_series sr
    ON ec.series_id = sr.series_id
GROUP BY sr.series_name, ec.product_format
ORDER BY actual_cards DESC;
