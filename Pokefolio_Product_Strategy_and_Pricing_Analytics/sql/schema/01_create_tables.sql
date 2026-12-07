
-- ============================================================
-- PROJECT: Pokéfolio
-- FILE: 01_create_tables.sql
-- PURPOSE: Create relational database schema
-- DATABASE: pokemon_tcg_intelligence
-- ============================================================

BEGIN;

-- ============================================================
-- 1. TCG SERIES DIMENSION
-- ============================================================

CREATE TABLE IF NOT EXISTS dim_series (
    series_id TEXT PRIMARY KEY,
    series_name TEXT NOT NULL
);

-- ============================================================
-- 2. EXPANSION DIMENSION
-- ============================================================

CREATE TABLE IF NOT EXISTS dim_sets (
    set_id TEXT PRIMARY KEY,
    series_id TEXT NOT NULL REFERENCES dim_series(series_id),
    set_name TEXT NOT NULL,
    release_date DATE,
    official_card_count INTEGER CHECK (official_card_count >= 0),
    total_card_count INTEGER CHECK (total_card_count >= 0),
    standard_legal BOOLEAN,
    expanded_legal BOOLEAN,
    product_format TEXT CHECK (
        product_format IN ('Physical', 'Digital', 'Unknown')
    )
);

-- ============================================================
-- 3. CARD DIMENSION
-- ============================================================

CREATE TABLE IF NOT EXISTS dim_cards (
    card_id TEXT PRIMARY KEY,
    set_id TEXT NOT NULL REFERENCES dim_sets(set_id),
    local_id TEXT NOT NULL,
    card_name TEXT NOT NULL,
    category TEXT NOT NULL,
    rarity TEXT,
    illustrator TEXT,
    hp INTEGER CHECK (hp >= 0),
    stage TEXT,
    evolves_from TEXT,
    retreat_cost INTEGER CHECK (retreat_cost >= 0),
    regulation_mark TEXT,
    source_file TEXT NOT NULL,

    CONSTRAINT uq_card_local_id UNIQUE (set_id, local_id),

    CONSTRAINT chk_card_category CHECK (
        category IN ('Pokemon', 'Trainer', 'Energy')
    )
);

-- ============================================================
-- 4. POKEMON SPECIES DIMENSION
-- ============================================================

CREATE TABLE IF NOT EXISTS dim_pokemon (
    pokemon_id INTEGER PRIMARY KEY CHECK (pokemon_id > 0),
    pokemon_name TEXT NOT NULL,
    species_category TEXT,
    generation TEXT,
    color TEXT,
    shape TEXT,
    habitat TEXT,
    is_legendary BOOLEAN,
    is_mythical BOOLEAN,
    is_baby BOOLEAN,
    evolves_from_id INTEGER,
    capture_rate INTEGER CHECK (
        capture_rate BETWEEN 0 AND 255
    ),
    growth_rate TEXT,
    height_m NUMERIC(10, 2) CHECK (height_m >= 0),
    weight_kg NUMERIC(10, 2) CHECK (weight_kg >= 0),
    base_experience INTEGER CHECK (base_experience >= 0),
    base_hp INTEGER CHECK (base_hp >= 0),
    base_attack INTEGER CHECK (base_attack >= 0),
    base_defense INTEGER CHECK (base_defense >= 0),
    base_special_attack INTEGER CHECK (base_special_attack >= 0),
    base_special_defense INTEGER CHECK (base_special_defense >= 0),
    base_speed INTEGER CHECK (base_speed >= 0),

    base_stat_total INTEGER GENERATED ALWAYS AS (
        base_hp
        + base_attack
        + base_defense
        + base_special_attack
        + base_special_defense
        + base_speed
    ) STORED,

    CONSTRAINT fk_pokemon_evolution
        FOREIGN KEY (evolves_from_id)
        REFERENCES dim_pokemon(pokemon_id)
        DEFERRABLE INITIALLY DEFERRED
);

-- ============================================================
-- 5. TYPE DIMENSION
-- ============================================================

CREATE TABLE IF NOT EXISTS dim_types (
    type_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_name TEXT NOT NULL,
    type_system TEXT NOT NULL,

    CONSTRAINT chk_type_system CHECK (
        type_system IN ('Game', 'TCG')
    ),

    CONSTRAINT uq_type_system UNIQUE (
        type_name, type_system
    )
);

-- ============================================================
-- 6. POKEMON-TO-TYPE BRIDGE
-- ============================================================

CREATE TABLE IF NOT EXISTS bridge_pokemon_types (
    pokemon_id INTEGER NOT NULL
        REFERENCES dim_pokemon(pokemon_id),
    type_id INTEGER NOT NULL
        REFERENCES dim_types(type_id),
    type_slot INTEGER NOT NULL CHECK (type_slot > 0),

    PRIMARY KEY (pokemon_id, type_id),
    UNIQUE (pokemon_id, type_slot)
);

-- ============================================================
-- 7. CARD-TO-TYPE BRIDGE
-- ============================================================

CREATE TABLE IF NOT EXISTS bridge_card_types (
    card_id TEXT NOT NULL
        REFERENCES dim_cards(card_id),
    type_id INTEGER NOT NULL
        REFERENCES dim_types(type_id),

    PRIMARY KEY (card_id, type_id)
);

-- ============================================================
-- 8. CARD-TO-POKEMON BRIDGE
-- ============================================================

CREATE TABLE IF NOT EXISTS bridge_card_pokemon (
    card_id TEXT NOT NULL
        REFERENCES dim_cards(card_id),
    pokemon_id INTEGER NOT NULL
        REFERENCES dim_pokemon(pokemon_id),

    PRIMARY KEY (card_id, pokemon_id)
);

-- ============================================================
-- 9. CARD PRINTING VARIANTS
-- ============================================================

CREATE TABLE IF NOT EXISTS card_variants (
    variant_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    card_id TEXT NOT NULL REFERENCES dim_cards(card_id),
    variant_type TEXT NOT NULL,
    foil TEXT,
    stamp TEXT[],
    variant_attributes JSONB NOT NULL DEFAULT '{}'::JSONB,

    CONSTRAINT chk_variant_attributes CHECK (
        jsonb_typeof(variant_attributes) = 'object'
    ),

    CONSTRAINT uq_card_variant UNIQUE NULLS NOT DISTINCT (
        card_id,
        variant_type,
        foil,
        stamp,
        variant_attributes
    )
);

-- ============================================================
-- 10. MARKETPLACE PRICING FACT TABLE
-- Collection deferred pending source usage clarification.
-- ============================================================

CREATE TABLE IF NOT EXISTS fact_card_prices (
    price_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    card_id TEXT NOT NULL REFERENCES dim_cards(card_id),
    marketplace TEXT NOT NULL,
    currency CHAR(3) NOT NULL,
    variant TEXT,
    price_type TEXT NOT NULL,
    price_amount NUMERIC(12, 4) NOT NULL CHECK (
        price_amount >= 0
    ),
    source_updated_at TIMESTAMPTZ,
    extracted_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_currency_format CHECK (
        currency ~ '^[A-Z]{3}$'
    ),

    CONSTRAINT uq_price_observation UNIQUE NULLS NOT DISTINCT (
        card_id,
        marketplace,
        currency,
        variant,
        price_type,
        extracted_at
    )
);

-- ============================================================
-- INDEXES
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_sets_series
    ON dim_sets(series_id);

CREATE INDEX IF NOT EXISTS idx_sets_release_date
    ON dim_sets(release_date);

CREATE INDEX IF NOT EXISTS idx_sets_product_format
    ON dim_sets(product_format);

CREATE INDEX IF NOT EXISTS idx_cards_category
    ON dim_cards(category);

CREATE INDEX IF NOT EXISTS idx_cards_rarity
    ON dim_cards(rarity);

CREATE INDEX IF NOT EXISTS idx_cards_illustrator
    ON dim_cards(illustrator);

CREATE INDEX IF NOT EXISTS idx_pokemon_generation
    ON dim_pokemon(generation);

CREATE INDEX IF NOT EXISTS idx_pokemon_evolution
    ON dim_pokemon(evolves_from_id);

CREATE INDEX IF NOT EXISTS idx_pokemon_types_type
    ON bridge_pokemon_types(type_id);

CREATE INDEX IF NOT EXISTS idx_card_types_type
    ON bridge_card_types(type_id);

CREATE INDEX IF NOT EXISTS idx_card_pokemon_species
    ON bridge_card_pokemon(pokemon_id);

CREATE INDEX IF NOT EXISTS idx_prices_marketplace
    ON fact_card_prices(marketplace, currency, price_type);

CREATE INDEX IF NOT EXISTS idx_prices_extracted_at
    ON fact_card_prices(extracted_at);

-- ============================================================
-- TABLE DOCUMENTATION
-- ============================================================

COMMENT ON TABLE dim_series IS
    'TCG product series and release eras.';

COMMENT ON TABLE dim_sets IS
    'Expansion metadata, release dates and product formats.';

COMMENT ON TABLE dim_cards IS
    'Individual English-language TCG card catalogue records.';

COMMENT ON TABLE dim_pokemon IS
    'Pokemon species and default-variety game attributes.';

COMMENT ON TABLE dim_types IS
    'Distinct type vocabularies for Pokemon games and TCG.';

COMMENT ON TABLE bridge_pokemon_types IS
    'Many-to-many relationships between species and game types.';

COMMENT ON TABLE bridge_card_types IS
    'Many-to-many relationships between cards and TCG types.';

COMMENT ON TABLE bridge_card_pokemon IS
    'Many-to-many relationships between cards and Pokemon species.';

COMMENT ON TABLE card_variants IS
    'Documented card printing and finish variations.';

COMMENT ON TABLE fact_card_prices IS
    'Secondary-market price observations, not sales or revenue.';

COMMENT ON COLUMN dim_pokemon.base_stat_total IS
    'Automatically calculated sum of six game base stats.';

COMMENT ON COLUMN dim_cards.hp IS
    'TCG card HP, distinct from Pokemon game base HP.';

COMMENT ON COLUMN fact_card_prices.variant IS
    'Source-reported marketplace variant; NULL if unspecified.';

COMMIT;

-- ============================================================
-- END OF SCHEMA
-- ============================================================
