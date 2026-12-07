
/*
Project: Pokéfolio
File: 04_character_representation.sql

Business objective:
Evaluate character representation, concentration,
generation allocation and cross-format positioning.
*/


-- =========================================================
-- QUERY 1: Character portfolio ranking by format
-- Full counts and fractional attribution
-- =========================================================

WITH character_counts AS (

    SELECT
        product_format,
        pokemon_id,
        pokemon_name,
        generation,

        COUNT(DISTINCT card_id)
            AS full_card_count,

        SUM(fractional_card_weight)
            AS fractional_cards,

        COUNT(DISTINCT set_id)
            AS represented_sets

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
    GROUP BY
        product_format,
        pokemon_id,
        pokemon_name,
        generation

),

ranked_characters AS (

    SELECT
        *,

        fractional_cards
        / SUM(fractional_cards) OVER (
            PARTITION BY product_format
        ) AS character_share,

        DENSE_RANK() OVER (
            PARTITION BY product_format
            ORDER BY fractional_cards DESC
        ) AS character_rank

    FROM character_counts

)

SELECT
    product_format,
    character_rank,
    pokemon_id,
    pokemon_name,
    generation,
    full_card_count,

    ROUND(fractional_cards, 4)
        AS fractional_cards,

    represented_sets,

    ROUND(100 * character_share, 4)
        AS character_share_pct

FROM ranked_characters
ORDER BY
    product_format,
    character_rank,
    pokemon_id;


-- =========================================================
-- QUERY 2: Character concentration and Pareto analysis
-- =========================================================

WITH character_counts AS (

    SELECT
        product_format,
        pokemon_id,
        pokemon_name,
        SUM(fractional_card_weight)
            AS fractional_cards

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
    GROUP BY
        product_format,
        pokemon_id,
        pokemon_name

),

character_shares AS (

    SELECT
        *,

        fractional_cards
        / SUM(fractional_cards) OVER (
            PARTITION BY product_format
        ) AS character_share,

        ROW_NUMBER() OVER (
            PARTITION BY product_format
            ORDER BY fractional_cards DESC,
                     pokemon_id
        ) AS character_rank

    FROM character_counts

),

concentration AS (

    SELECT
        *,

        SUM(character_share) OVER (
            PARTITION BY product_format
            ORDER BY character_rank
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_share

    FROM character_shares

)

SELECT
    product_format,
    COUNT(*) AS represented_species,

    ROUND(
        100 * SUM(character_share) FILTER (
            WHERE character_rank <= 10
        ), 2
    ) AS top_10_share_pct,

    ROUND(
        100 * SUM(character_share) FILTER (
            WHERE character_rank <= 25
        ), 2
    ) AS top_25_share_pct,

    ROUND(
        100 * SUM(character_share) FILTER (
            WHERE character_rank <= 50
        ), 2
    ) AS top_50_share_pct,

    ROUND(
        100 * SUM(character_share) FILTER (
            WHERE character_rank <= 100
        ), 2
    ) AS top_100_share_pct,

    MIN(character_rank) FILTER (
        WHERE cumulative_share >= 0.50
    ) AS species_for_50pct,

    MIN(character_rank) FILTER (
        WHERE cumulative_share >= 0.80
    ) AS species_for_80pct,

    ROUND(
        10000 * SUM(POWER(character_share, 2)),
        4
    ) AS character_hhi,

    ROUND(
        1 / NULLIF(
            SUM(POWER(character_share, 2)), 0
        ), 2
    ) AS effective_species_count

FROM concentration
GROUP BY product_format
ORDER BY product_format;


-- =========================================================
-- QUERY 3: Generation-level representation index
-- =========================================================

WITH generation_baseline AS (

    SELECT
        generation,
        COUNT(*) AS species_count,

        COUNT(*)::NUMERIC
        / SUM(COUNT(*)) OVER ()
            AS species_share

    FROM dim_pokemon
    GROUP BY generation

),

generation_cards AS (

    SELECT
        product_format,
        generation,

        COUNT(DISTINCT pokemon_id)
            AS represented_species,

        SUM(fractional_card_weight)
            AS fractional_cards

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
    GROUP BY product_format, generation

),

formats AS (

    SELECT DISTINCT product_format
    FROM analytics.vw_card_portfolio

),

generation_grid AS (

    SELECT
        f.product_format,
        g.generation,
        g.species_count,
        g.species_share,

        COALESCE(c.represented_species, 0)
            AS represented_species,

        COALESCE(c.fractional_cards, 0)
            AS fractional_cards

    FROM generation_baseline g
    CROSS JOIN formats f
    LEFT JOIN generation_cards c
        ON g.generation = c.generation
       AND f.product_format = c.product_format

),

generation_shares AS (

    SELECT
        *,

        fractional_cards
        / NULLIF(
            SUM(fractional_cards) OVER (
                PARTITION BY product_format
            ), 0
        ) AS card_share

    FROM generation_grid

)

SELECT
    product_format,
    generation,
    species_count,
    represented_species,

    ROUND(
        100.0 * represented_species
        / species_count, 2
    ) AS species_coverage_pct,

    ROUND(fractional_cards, 2)
        AS fractional_cards,

    ROUND(100 * species_share, 2)
        AS baseline_species_share_pct,

    ROUND(100 * card_share, 2)
        AS actual_card_share_pct,

    ROUND(
        card_share / NULLIF(species_share, 0),
        3
    ) AS representation_index,

    ROUND(
        100 * (card_share - species_share),
        2
    ) AS representation_gap_pp

FROM generation_shares
ORDER BY
    product_format,
    representation_index DESC;


-- =========================================================
-- QUERY 4: Cross-format character positioning
-- Compare each species against its own format baseline
-- =========================================================

WITH character_counts AS (

    SELECT
        pokemon_id,

        SUM(fractional_card_weight) FILTER (
            WHERE product_format = 'Physical'
        ) AS physical_fractional_cards,

        SUM(fractional_card_weight) FILTER (
            WHERE product_format = 'Digital'
        ) AS digital_fractional_cards

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
    GROUP BY pokemon_id

),

character_shares AS (

    SELECT
        p.pokemon_id,
        p.pokemon_name,
        p.generation,
        p.physical_cards,
        p.digital_cards,
        p.representation_segment,

        COALESCE(c.physical_fractional_cards, 0)
            AS physical_fractional_cards,

        COALESCE(c.digital_fractional_cards, 0)
            AS digital_fractional_cards,

        COALESCE(c.physical_fractional_cards, 0)
        / NULLIF(
            SUM(c.physical_fractional_cards)
                OVER (), 0
        ) AS physical_share,

        COALESCE(c.digital_fractional_cards, 0)
        / NULLIF(
            SUM(c.digital_fractional_cards)
                OVER (), 0
        ) AS digital_share

    FROM analytics.vw_pokemon_representation p
    LEFT JOIN character_counts c
        ON p.pokemon_id = c.pokemon_id

)

SELECT
    pokemon_id,
    pokemon_name,
    generation,
    physical_cards,
    digital_cards,
    representation_segment,

    ROUND(100 * physical_share, 4)
        AS physical_share_pct,

    ROUND(100 * digital_share, 4)
        AS digital_share_pct,

    ROUND(
        digital_share / NULLIF(physical_share, 0),
        3
    ) AS digital_vs_physical_index,

    ROUND(
        100 * (digital_share - physical_share),
        4
    ) AS digital_vs_physical_gap_pp,

    DENSE_RANK() OVER (
        ORDER BY physical_fractional_cards DESC
    ) AS physical_rank,

    DENSE_RANK() OVER (
        ORDER BY digital_fractional_cards DESC
    ) AS digital_rank

FROM character_shares
ORDER BY physical_rank, pokemon_id;


-- =========================================================
-- QUERY 5: Representation inequality using Gini
-- Include all 1,025 species in both formats
-- =========================================================

WITH formats AS (

    SELECT DISTINCT product_format
    FROM analytics.vw_card_portfolio

),

character_counts AS (

    SELECT
        product_format,
        pokemon_id,
        SUM(fractional_card_weight)
            AS fractional_cards

    FROM analytics.vw_character_relationships
    WHERE category_source = 'Pokemon'
    GROUP BY product_format, pokemon_id

),

complete_population AS (

    SELECT
        f.product_format,
        p.pokemon_id,

        COALESCE(c.fractional_cards, 0)
            AS fractional_cards

    FROM dim_pokemon p
    CROSS JOIN formats f
    LEFT JOIN character_counts c
        ON p.pokemon_id = c.pokemon_id
       AND f.product_format = c.product_format

),

ranked_population AS (

    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY product_format
            ORDER BY fractional_cards,
                     pokemon_id
        ) AS ascending_rank,

        COUNT(*) OVER (
            PARTITION BY product_format
        ) AS population_size

    FROM complete_population

)

SELECT
    product_format,
    MAX(population_size) AS total_species,

    COUNT(*) FILTER (
        WHERE fractional_cards > 0
    ) AS represented_species,

    ROUND(
        SUM(fractional_cards), 4
    ) AS total_fractional_cards,

    ROUND(
        (
            2 * SUM(
                ascending_rank * fractional_cards
            )
            / NULLIF(
                MAX(population_size)::NUMERIC
                * SUM(fractional_cards), 0
            )
        )
        -
        (
            (MAX(population_size) + 1)::NUMERIC
            / MAX(population_size)
        ),
        4
    ) AS gini_coefficient

FROM ranked_population
GROUP BY product_format
ORDER BY product_format;
