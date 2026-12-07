
-- ============================================================
-- Pokémon TCG Portfolio Intelligence
-- Cardmarket Pricing Schema Extension
-- ============================================================

BEGIN;

-- 1. Marketplace product dimension

CREATE TABLE public.dim_marketplace_products (
    marketplace TEXT NOT NULL,
    marketplace_product_id BIGINT NOT NULL,
    marketplace_product_name TEXT NOT NULL,
    marketplace_expansion_id BIGINT NOT NULL,
    marketplace_metacard_id BIGINT,

    CONSTRAINT pk_marketplace_products
        PRIMARY KEY (
            marketplace,
            marketplace_product_id
        ),

    CONSTRAINT chk_marketplace_product_id
        CHECK (marketplace_product_id > 0)
);


-- 2. Card-to-marketplace product bridge

CREATE TABLE public.bridge_card_marketplace (
    card_id TEXT NOT NULL,
    marketplace TEXT NOT NULL,
    marketplace_product_id BIGINT NOT NULL,
    variant_mappings JSONB NOT NULL DEFAULT '[]'::JSONB,

    CONSTRAINT pk_card_marketplace
        PRIMARY KEY (
            card_id,
            marketplace,
            marketplace_product_id
        ),

    CONSTRAINT fk_marketplace_card
        FOREIGN KEY (card_id)
        REFERENCES public.dim_cards(card_id),

    CONSTRAINT fk_bridge_marketplace_product
        FOREIGN KEY (
            marketplace,
            marketplace_product_id
        )
        REFERENCES public.dim_marketplace_products (
            marketplace,
            marketplace_product_id
        ),

    CONSTRAINT chk_variant_mappings_array
        CHECK (
            jsonb_typeof(variant_mappings) = 'array'
        )
);


-- 3. Extend the existing pricing fact table

ALTER TABLE public.fact_card_prices
ADD COLUMN marketplace_product_id BIGINT;


-- 4. Enforce valid card-product relationships

ALTER TABLE public.fact_card_prices
ADD CONSTRAINT fk_price_card_marketplace
FOREIGN KEY (
    card_id,
    marketplace,
    marketplace_product_id
)
REFERENCES public.bridge_card_marketplace (
    card_id,
    marketplace,
    marketplace_product_id
);


-- 5. Require product identity for Cardmarket prices

ALTER TABLE public.fact_card_prices
ADD CONSTRAINT chk_cardmarket_product_required
CHECK (
    marketplace <> 'Cardmarket'
    OR marketplace_product_id IS NOT NULL
);


-- 6. Replace the original pricing uniqueness constraint
-- The previous grain did not include marketplace product ID.

DO $$
DECLARE
    constraint_record RECORD;
BEGIN
    FOR constraint_record IN
        SELECT conname
        FROM pg_constraint
        WHERE conrelid =
            'public.fact_card_prices'::regclass
          AND contype = 'u'
    LOOP
        EXECUTE format(
            'ALTER TABLE public.fact_card_prices
             DROP CONSTRAINT %I',
            constraint_record.conname
        );
    END LOOP;
END $$;


-- 7. Establish the revised pricing observation grain

ALTER TABLE public.fact_card_prices
ADD CONSTRAINT uq_marketplace_price_observation
UNIQUE NULLS NOT DISTINCT (
    card_id,
    marketplace,
    marketplace_product_id,
    currency,
    variant,
    price_type,
    source_updated_at
);


-- 8. Add analytical indexes

CREATE INDEX idx_marketplace_bridge_product
ON public.bridge_card_marketplace (
    marketplace,
    marketplace_product_id
);

CREATE INDEX idx_prices_marketplace_metric
ON public.fact_card_prices (
    marketplace,
    price_type,
    variant
);

CREATE INDEX idx_prices_marketplace_product
ON public.fact_card_prices (
    marketplace,
    marketplace_product_id
);

CREATE INDEX idx_prices_snapshot
ON public.fact_card_prices (
    source_updated_at
);


-- 9. Document the pricing model

COMMENT ON TABLE public.dim_marketplace_products IS
'Marketplace-specific product identities sourced
from official product catalogues.';

COMMENT ON TABLE public.bridge_card_marketplace IS
'Validated relationships between TCGdex cards
and marketplace products, including source
variant mapping evidence.';

COMMENT ON COLUMN public.fact_card_prices.variant IS
'Marketplace pricing-field classification.
Standard and holo labels do not independently
establish physical printing identity.';

COMMENT ON COLUMN public.fact_card_prices.source_updated_at IS
'Timestamp of the source pricing snapshot,
not an individual transaction timestamp.';

COMMENT ON COLUMN public.fact_card_prices.marketplace_product_id IS
'Marketplace-specific product identifier used
to distinguish separate collectible products.';

COMMIT;
