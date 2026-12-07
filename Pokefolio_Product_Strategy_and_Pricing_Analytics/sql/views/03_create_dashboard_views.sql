-- Pokémon TCG Portfolio Intelligence
-- Dashboard materialized views: creation on a fresh dashboard schema.
-- Run after base tables, data loads and analytics views are ready.
-- Existing installations: use the refresh statements at the end instead.
-- Definitions exported from PostgreSQL; indexes reconstructed from setup SQL.

CREATE SCHEMA IF NOT EXISTS dashboard;
COMMENT ON SCHEMA dashboard IS
'Dashboard-ready analytical datasets for Power BI.';

-- 1. mv_card_portfolio
BEGIN;
CREATE MATERIALIZED VIEW dashboard.mv_card_portfolio AS
SELECT card_id,
    local_id,
    card_name,
    set_id,
    set_name,
    series_id,
    series_name,
    product_format,
    release_date,
    release_year,
    release_date_quality_pass,
    product_segment,
    category_source,
    card_category,
    rarity_source,
    rarity,
    rarity_none_flag,
    promo_rarity_flag,
    promo_set_name_flag,
    illustrator_source,
    illustrator,
    has_illustrator,
    hp_source,
    pokemon_hp,
    stage_source,
    pokemon_stage,
    evolves_from,
    retreat_cost_source,
    pokemon_retreat_cost,
    regulation_mark_source,
    regulation_mark,
    species_count,
    pokemon_names,
    has_species_mapping,
    multi_species_flag,
    tcg_type_count,
    tcg_types,
    documented_variant_count,
    distinct_variant_types,
    has_variant_documentation,
    has_holo_variant,
    has_reverse_variant,
    has_normal_variant
   FROM analytics.vw_card_portfolio;

CREATE UNIQUE INDEX idx_dash_card_id
ON dashboard.mv_card_portfolio (card_id);
ANALYZE dashboard.mv_card_portfolio;
COMMIT;

-- 2. mv_expansion_portfolio
BEGIN;
CREATE MATERIALIZED VIEW dashboard.mv_expansion_portfolio AS
SELECT set_id,
    set_name,
    series_id,
    series_name,
    product_format,
    release_date,
    release_year,
    release_date_quality_pass,
    product_segment,
    standard_legal,
    expanded_legal,
    official_card_count,
    reported_card_count,
    actual_card_count,
    catalogue_count_difference,
    catalogue_status,
    catalogue_coverage_pct,
    pokemon_cards,
    trainer_cards,
    energy_cards,
    promo_rarity_cards,
    distinct_illustrators,
    cards_with_illustrators,
    illustrator_coverage_pct,
    cards_with_variant_documentation,
    documented_variant_count,
    variant_coverage_pct
   FROM analytics.vw_expansion_portfolio;

CREATE UNIQUE INDEX idx_dash_expansion_id
ON dashboard.mv_expansion_portfolio (set_id);
ANALYZE dashboard.mv_expansion_portfolio;
COMMIT;

-- 3. mv_character_relationships
BEGIN;
CREATE MATERIALIZED VIEW dashboard.mv_character_relationships AS
SELECT card_id,
    pokemon_id,
    pokemon_name,
    species_category,
    generation,
    is_legendary,
    is_mythical,
    base_stat_total,
    card_name,
    set_id,
    set_name,
    series_id,
    series_name,
    product_format,
    product_segment,
    release_date,
    release_year,
    release_date_quality_pass,
    card_category,
    category_source,
    rarity,
    promo_rarity_flag,
    promo_set_name_flag,
    species_count,
    fractional_card_weight
   FROM analytics.vw_character_relationships;

CREATE UNIQUE INDEX idx_dash_character_relationship
ON dashboard.mv_character_relationships (card_id, pokemon_id);
ANALYZE dashboard.mv_character_relationships;
COMMIT;

-- 4. mv_pokemon_representation
BEGIN;
CREATE MATERIALIZED VIEW dashboard.mv_pokemon_representation AS
SELECT pokemon_id,
    pokemon_name,
    species_category,
    generation,
    color,
    shape,
    habitat,
    is_legendary,
    is_mythical,
    is_baby,
    evolves_from_id,
    capture_rate,
    height_m,
    weight_kg,
    base_hp,
    base_attack,
    base_defense,
    base_special_attack,
    base_special_defense,
    base_speed,
    base_stat_total,
    primary_game_type,
    secondary_game_type,
    total_cards,
    physical_cards,
    digital_cards,
    fractional_card_count,
    physical_expansions,
    digital_expansions,
    physical_promotional_cards,
    represented_physically,
    represented_digitally,
    representation_segment,
    earliest_physical_set_date,
    latest_physical_set_date
   FROM analytics.vw_pokemon_representation;

CREATE UNIQUE INDEX idx_dash_pokemon_id
ON dashboard.mv_pokemon_representation (pokemon_id);
ANALYZE dashboard.mv_pokemon_representation;
COMMIT;

-- 5. mv_illustrator_portfolio
BEGIN;
CREATE MATERIALIZED VIEW dashboard.mv_illustrator_portfolio AS
SELECT illustrator,
    product_format,
    illustrated_cards,
    expansions_illustrated,
    series_illustrated,
    pokemon_cards,
    trainer_cards,
    energy_cards,
    promotional_collection_cards,
    earliest_documented_set_date,
    latest_documented_set_date
   FROM analytics.vw_illustrator_portfolio;

CREATE UNIQUE INDEX idx_dash_illustrator_format
ON dashboard.mv_illustrator_portfolio (illustrator, product_format);
ANALYZE dashboard.mv_illustrator_portfolio;
COMMIT;

-- 6. mv_variant_portfolio
BEGIN;
CREATE MATERIALIZED VIEW dashboard.mv_variant_portfolio AS
SELECT variant_id,
    card_id,
    card_name,
    set_id,
    set_name,
    series_id,
    series_name,
    product_format,
    product_segment,
    release_date,
    release_year,
    release_date_quality_pass,
    card_category,
    rarity,
    variant_type,
    foil,
    stamp,
    variant_attributes,
    has_stamp,
    has_specific_foil,
    has_additional_attributes
   FROM analytics.vw_variant_portfolio;

CREATE UNIQUE INDEX idx_dash_variant_id
ON dashboard.mv_variant_portfolio (variant_id);
ANALYZE dashboard.mv_variant_portfolio;
COMMIT;

-- 7. mv_marketplace_pricing
BEGIN;
CREATE MATERIALIZED VIEW dashboard.mv_marketplace_pricing AS
WITH pricing_metrics AS MATERIALIZED (
         SELECT fact_card_prices.card_id,
            fact_card_prices.marketplace,
            fact_card_prices.marketplace_product_id,
            fact_card_prices.currency,
            fact_card_prices.source_updated_at,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'standard'::text) AND (fact_card_prices.price_type = 'avg'::text))) AS standard_avg_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'standard'::text) AND (fact_card_prices.price_type = 'low'::text))) AS standard_low_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'standard'::text) AND (fact_card_prices.price_type = 'trend'::text))) AS standard_trend_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'standard'::text) AND (fact_card_prices.price_type = 'avg1'::text))) AS standard_avg1_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'standard'::text) AND (fact_card_prices.price_type = 'avg7'::text))) AS standard_avg7_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'standard'::text) AND (fact_card_prices.price_type = 'avg30'::text))) AS standard_avg30_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'holo'::text) AND (fact_card_prices.price_type = 'avg'::text))) AS holo_avg_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'holo'::text) AND (fact_card_prices.price_type = 'low'::text))) AS holo_low_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'holo'::text) AND (fact_card_prices.price_type = 'trend'::text))) AS holo_trend_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'holo'::text) AND (fact_card_prices.price_type = 'avg1'::text))) AS holo_avg1_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'holo'::text) AND (fact_card_prices.price_type = 'avg7'::text))) AS holo_avg7_eur,
            max(fact_card_prices.price_amount) FILTER (WHERE ((fact_card_prices.variant = 'holo'::text) AND (fact_card_prices.price_type = 'avg30'::text))) AS holo_avg30_eur
           FROM fact_card_prices
          WHERE ((fact_card_prices.marketplace = 'Cardmarket'::text) AND (fact_card_prices.currency = 'EUR'::bpchar) AND (fact_card_prices.price_amount > (0)::numeric))
          GROUP BY fact_card_prices.card_id, fact_card_prices.marketplace, fact_card_prices.marketplace_product_id, fact_card_prices.currency, fact_card_prices.source_updated_at
        )
 SELECT p.card_id,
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
    round((p.holo_avg_eur / NULLIF(p.standard_avg_eur, (0)::numeric)), 4) AS paired_holo_standard_ratio,
    round((100.0 * ((p.standard_avg7_eur / NULLIF(p.standard_avg30_eur, (0)::numeric)) - (1)::numeric)), 2) AS standard_avg7_vs_avg30_pct,
    round((100.0 * ((p.holo_avg7_eur / NULLIF(p.holo_avg30_eur, (0)::numeric)) - (1)::numeric)), 2) AS holo_avg7_vs_avg30_pct
   FROM (((pricing_metrics p
     JOIN dashboard.mv_card_portfolio c ON ((p.card_id = c.card_id)))
     JOIN dim_marketplace_products m ON (((p.marketplace = m.marketplace) AND (p.marketplace_product_id = m.marketplace_product_id))))
     JOIN bridge_card_marketplace b ON (((p.card_id = b.card_id) AND (p.marketplace = b.marketplace) AND (p.marketplace_product_id = b.marketplace_product_id))));

CREATE UNIQUE INDEX idx_dash_marketplace_snapshot
ON dashboard.mv_marketplace_pricing (marketplace, marketplace_product_id, currency, source_updated_at);
CREATE INDEX idx_dash_marketplace_card ON dashboard.mv_marketplace_pricing (card_id);
ANALYZE dashboard.mv_marketplace_pricing;
COMMIT;

-- 8. mv_card_pricing
BEGIN;
CREATE MATERIALIZED VIEW dashboard.mv_card_pricing AS
WITH latest_snapshot AS (
         SELECT max(mv_marketplace_pricing.source_updated_at) AS snapshot_timestamp
           FROM dashboard.mv_marketplace_pricing
        ), card_benchmarks AS MATERIALIZED (
         SELECT p.card_id,
            count(*) AS marketplace_product_count,
            count(p.standard_avg_eur) AS standard_priced_products,
            count(p.holo_avg_eur) AS holo_priced_products,
            round((percentile_cont((0.5)::double precision) WITHIN GROUP (ORDER BY ((p.standard_avg_eur)::double precision)))::numeric, 4) AS standard_price_benchmark_eur,
            round((percentile_cont((0.5)::double precision) WITHIN GROUP (ORDER BY ((p.holo_avg_eur)::double precision)))::numeric, 4) AS holo_price_benchmark_eur,
            min(p.standard_avg_eur) AS minimum_standard_avg_eur,
            max(p.standard_avg_eur) AS maximum_standard_avg_eur
           FROM (dashboard.mv_marketplace_pricing p
             JOIN latest_snapshot s_1 ON ((p.source_updated_at = s_1.snapshot_timestamp)))
          GROUP BY p.card_id
        )
 SELECT c.card_id,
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
    'Cardmarket'::text AS marketplace,
    'EUR'::text AS currency,
    s.snapshot_timestamp AS source_updated_at,
    COALESCE(b.marketplace_product_count, (0)::bigint) AS marketplace_product_count,
    COALESCE(b.standard_priced_products, (0)::bigint) AS standard_priced_products,
    COALESCE(b.holo_priced_products, (0)::bigint) AS holo_priced_products,
    b.standard_price_benchmark_eur,
    b.holo_price_benchmark_eur,
    b.minimum_standard_avg_eur,
    b.maximum_standard_avg_eur,
    (b.card_id IS NOT NULL) AS has_validated_pricing,
    (b.standard_price_benchmark_eur IS NOT NULL) AS has_standard_price,
    (b.holo_price_benchmark_eur IS NOT NULL) AS has_holo_price,
        CASE
            WHEN (b.standard_price_benchmark_eur IS NULL) THEN 'Unavailable'::text
            WHEN (b.standard_price_benchmark_eur < (1)::numeric) THEN 'Under EUR 1'::text
            WHEN (b.standard_price_benchmark_eur < (5)::numeric) THEN 'EUR 1-4.99'::text
            WHEN (b.standard_price_benchmark_eur < (20)::numeric) THEN 'EUR 5-19.99'::text
            WHEN (b.standard_price_benchmark_eur < (100)::numeric) THEN 'EUR 20-99.99'::text
            ELSE 'EUR 100+'::text
        END AS standard_price_tier,
        CASE
            WHEN (b.standard_price_benchmark_eur IS NULL) THEN 0
            WHEN (b.standard_price_benchmark_eur < (1)::numeric) THEN 1
            WHEN (b.standard_price_benchmark_eur < (5)::numeric) THEN 2
            WHEN (b.standard_price_benchmark_eur < (20)::numeric) THEN 3
            WHEN (b.standard_price_benchmark_eur < (100)::numeric) THEN 4
            ELSE 5
        END AS standard_price_tier_sort
   FROM ((dashboard.mv_card_portfolio c
     CROSS JOIN latest_snapshot s)
     LEFT JOIN card_benchmarks b ON ((c.card_id = b.card_id)))
  WHERE (c.product_format = 'Physical'::text);

CREATE UNIQUE INDEX idx_dash_card_pricing
ON dashboard.mv_card_pricing (card_id);
ANALYZE dashboard.mv_card_pricing;
COMMIT;

-- Refresh existing datasets in dependency order (uncomment when needed).
-- Refresh all in one transaction for consistent dashboard data.
-- BEGIN;
-- REFRESH MATERIALIZED VIEW dashboard.mv_card_portfolio;
-- ANALYZE dashboard.mv_card_portfolio;
-- REFRESH MATERIALIZED VIEW dashboard.mv_expansion_portfolio;
-- ANALYZE dashboard.mv_expansion_portfolio;
-- REFRESH MATERIALIZED VIEW dashboard.mv_character_relationships;
-- ANALYZE dashboard.mv_character_relationships;
-- REFRESH MATERIALIZED VIEW dashboard.mv_pokemon_representation;
-- ANALYZE dashboard.mv_pokemon_representation;
-- REFRESH MATERIALIZED VIEW dashboard.mv_illustrator_portfolio;
-- ANALYZE dashboard.mv_illustrator_portfolio;
-- REFRESH MATERIALIZED VIEW dashboard.mv_variant_portfolio;
-- ANALYZE dashboard.mv_variant_portfolio;
-- REFRESH MATERIALIZED VIEW dashboard.mv_marketplace_pricing;
-- ANALYZE dashboard.mv_marketplace_pricing;
-- REFRESH MATERIALIZED VIEW dashboard.mv_card_pricing;
-- ANALYZE dashboard.mv_card_pricing;
-- COMMIT;
