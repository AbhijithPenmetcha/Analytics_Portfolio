
import json
import math
from pathlib import Path
from datetime import datetime, timezone
from collections import Counter


ROOT = Path(__file__).resolve().parents[2]
PROCESSED = ROOT / "data" / "processed"
CARDMARKET = ROOT / "data" / "raw" / "cardmarket"

MARKETPLACE = "Cardmarket"
CURRENCY = "EUR"

METRICS = [
    "avg",
    "low",
    "trend",
    "avg1",
    "avg7",
    "avg30",
]


def load_json(path):
    with path.open(encoding="utf-8-sig") as file:
        return json.load(file)


def save_json(filename, records):
    path = PROCESSED / filename

    with path.open("w", encoding="utf-8") as file:
        json.dump(
            records,
            file,
            indent=2,
            ensure_ascii=False,
            allow_nan=False,
        )

    print(f"Saved {len(records):,} records: {filename}")


def valid_price(value):
    return (
        isinstance(value, (int, float))
        and not isinstance(value, bool)
        and math.isfinite(value)
        and value > 0
    )


def main():

    # 1. Load validated relationships and source data.

    pairs = load_json(
        PROCESSED / "cardmarket_validated_pairs.json"
    )

    raw_mappings = load_json(
        PROCESSED / "cardmarket_mappings.json"
    )

    product_data = load_json(
        CARDMARKET / "products_singles_6.json"
    )

    price_data = load_json(
        CARDMARKET / "price_guide_6.json"
    )

    products = {
        row["idProduct"]: row
        for row in product_data["products"]
        if row["idCategory"] == 51
    }

    prices = {
        row["idProduct"]: row
        for row in price_data["priceGuides"]
        if row["idCategory"] == 51
    }

    source_updated_at = datetime.fromisoformat(
        price_data["createdAt"]
    ).isoformat()

    extracted_at = datetime.now(
        timezone.utc
    ).isoformat()

    # 2. Preserve source variant relationships.

    variant_lookup = {}

    for row in raw_mappings:
        key = (
            row["card_id"],
            row["cardmarket_product_id"],
        )

        variant_lookup.setdefault(key, []).append({
            "mapping_level": row["mapping_level"],
            "variant_type": row["variant_type"],
            "foil": row["foil"],
            "stamp": row["stamp"],
        })

    # 3. Prepare relational datasets.

    marketplace_products = {}
    card_marketplace_bridge = []
    price_records = []

    skipped_values = Counter()
    metric_counts = Counter()
    variant_counts = Counter()

    seen_pairs = set()
    seen_price_keys = set()

    for pair in pairs:

        card_id = pair["card_id"]
        product_id = pair["cardmarket_product_id"]

        pair_key = (card_id, product_id)

        if pair_key in seen_pairs:
            raise ValueError(
                f"Duplicate validated pair: {pair_key}"
            )

        seen_pairs.add(pair_key)

        product = products[product_id]
        pricing = prices[product_id]

        if product["idExpansion"] != pair["idExpansion"]:
            raise ValueError(
                f"Expansion mismatch: {pair_key}"
            )

        marketplace_products[product_id] = {
            "marketplace": MARKETPLACE,
            "marketplace_product_id": product_id,
            "marketplace_product_name": product["name"],
            "marketplace_expansion_id": product["idExpansion"],
            "marketplace_metacard_id": product.get("idMetacard"),
        }

        card_marketplace_bridge.append({
            "card_id": card_id,
            "marketplace": MARKETPLACE,
            "marketplace_product_id": product_id,
            "variant_mappings": variant_lookup.get(
                pair_key, []
            ),
        })

        # Preserve marketplace pricing-field semantics.
        # Do not assume holo always means reverse holo.

        for variant, suffix in [
            ("standard", ""),
            ("holo", "-holo"),
        ]:

            for metric in METRICS:

                source_field = metric + suffix
                amount = pricing.get(source_field)

                if not valid_price(amount):

                    if amount is None:
                        skipped_values["missing"] += 1
                    elif amount == 0:
                        skipped_values["zero"] += 1
                    else:
                        skipped_values["invalid"] += 1

                    continue

                price_key = (
                    card_id,
                    MARKETPLACE,
                    product_id,
                    variant,
                    metric,
                    source_updated_at,
                )

                if price_key in seen_price_keys:
                    raise ValueError(
                        f"Duplicate price key: {price_key}"
                    )

                seen_price_keys.add(price_key)

                price_records.append({
                    "card_id": card_id,
                    "marketplace": MARKETPLACE,
                    "marketplace_product_id": product_id,
                    "currency": CURRENCY,
                    "variant": variant,
                    "price_type": metric,
                    "price_amount": round(amount, 4),
                    "source_updated_at": source_updated_at,
                    "extracted_at": extracted_at,
                })

                metric_counts[metric] += 1
                variant_counts[variant] += 1

    # 4. Save transformed datasets.

    print("\n" + "=" * 65)
    print("CARDMARKET PRICING TRANSFORMATION")
    print("=" * 65)

    save_json(
        "dim_marketplace_products.json",
        list(marketplace_products.values()),
    )

    save_json(
        "bridge_card_marketplace.json",
        card_marketplace_bridge,
    )

    save_json(
        "fact_card_prices.json",
        price_records,
    )

    # 5. Transformation summary.

    priced_cards = {
        row["card_id"]
        for row in price_records
    }

    print(f"\nMarketplace: {MARKETPLACE}")
    print(f"Currency: {CURRENCY}")
    print(f"Pricing snapshot: {source_updated_at}")

    print(f"\nValidated card-product pairs: {len(pairs):,}")
    print(f"Unique marketplace products: "
          f"{len(marketplace_products):,}")
    print(f"Unique priced cards: {len(priced_cards):,}")
    print(f"Total pricing observations: {len(price_records):,}")

    print("\nObservations by pricing metric:")

    for metric, count in metric_counts.items():
        print(f"{metric:10} {count:>10,}")

    print("\nObservations by marketplace price variant:")

    for variant, count in variant_counts.items():
        print(f"{variant:10} {count:>10,}")

    print("\nExcluded source values:")

    for reason, count in skipped_values.items():
        print(f"{reason:10} {count:>10,}")

    print("\nBulbasaur 151 average price example:")

    for row in price_records:
        if (
            row["card_id"] == "sv03.5-001"
            and row["price_type"] == "avg"
        ):
            print(
                f"Product {row['marketplace_product_id']} | "
                f"{row['variant']} | "
                f"EUR {row['price_amount']:.2f}"
            )

    print("\nCardmarket transformation complete.")


if __name__ == "__main__":
    main()
