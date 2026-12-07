
import json
import re
import unicodedata
from pathlib import Path
from collections import Counter, defaultdict

import pandas as pd


ROOT = Path(__file__).resolve().parents[1]
PROCESSED = ROOT / "data" / "processed"
CARDMARKET = ROOT / "data" / "raw" / "cardmarket"


def load_json(path):
    with path.open(encoding="utf-8-sig") as file:
        return json.load(file)


def normalize_name(value):
    if not isinstance(value, str):
        return ""

    value = re.sub(r"\[.*?\]", "", value)

    value = re.sub(
        r"\b(?:lv|level)\.?\s*\d+\b",
        "",
        value,
        flags=re.IGNORECASE,
    )

    value = re.sub(
        r"\bimposter\b",
        "impostor",
        value,
        flags=re.IGNORECASE,
    )

    value = unicodedata.normalize(
        "NFKD",
        value.casefold()
    )

    return "".join(
        char for char in value
        if char.isalnum()
    )


def print_section(title):
    print("\n" + "=" * 70)
    print(title)
    print("=" * 70)


def percentage(numerator, denominator):
    return round(
        numerator / denominator * 100, 2
    ) if denominator else 0


def main():
    cards = pd.DataFrame(
        load_json(PROCESSED / "dim_cards.json")
    )

    sets = pd.DataFrame(
        load_json(PROCESSED / "dim_sets.json")
    )

    series = pd.DataFrame(
        load_json(PROCESSED / "dim_series.json")
    )

    mappings = pd.DataFrame(
        load_json(PROCESSED / "cardmarket_mappings.json")
    )

    products = pd.DataFrame(
        load_json(
            CARDMARKET / "products_singles_6.json"
        )["products"]
    )

    price_data = load_json(
        CARDMARKET / "price_guide_6.json"
    )

    prices = pd.DataFrame(price_data["priceGuides"])

    # Restrict Cardmarket data to individual cards.
    products = products[
        products["idCategory"] == 51
    ].copy()

    prices = prices[
        prices["idCategory"] == 51
    ].copy()

    print_section("1. SOURCE DATA INTEGRITY")

    print(f"TCGdex cards: {len(cards):,}")
    print(f"Mapping records: {len(mappings):,}")
    print(f"Cardmarket single products: {len(products):,}")
    print(f"Cardmarket single price records: {len(prices):,}")
    print(f"Pricing snapshot: {price_data['createdAt']}")

    product_duplicates = products["idProduct"].duplicated(
        keep=False
    ).sum()

    price_duplicates = prices["idProduct"].duplicated(
        keep=False
    ).sum()

    print(f"Duplicate product ID rows: {product_duplicates:,}")
    print(f"Duplicate price ID rows: {price_duplicates:,}")

    if product_duplicates or price_duplicates:
        raise ValueError(
            "Duplicate source IDs require review before joining."
        )

    # Attach product format and series information.
    cards = cards.merge(
        sets[["set_id", "series_id", "product_format"]],
        on="set_id",
        how="left",
        validate="many_to_one",
    )

    cards = cards.merge(
        series[["series_id", "series_name"]],
        on="series_id",
        how="left",
        validate="many_to_one",
    )

    physical = cards[
        cards["product_format"] == "Physical"
    ].copy()

    digital = cards[
        cards["product_format"] == "Digital"
    ].copy()

    mapped_ids = set(mappings["card_id"])

    physical_mapped = physical[
        physical["card_id"].isin(mapped_ids)
    ]

    digital_mapped = digital[
        digital["card_id"].isin(mapped_ids)
    ]

    print_section("2. PHYSICAL CARD MAPPING COVERAGE")

    print(f"Physical cards: {len(physical):,}")
    print(f"Physical cards with IDs: {len(physical_mapped):,}")

    print(
        "Physical mapping coverage: "
        f"{percentage(len(physical_mapped), len(physical))}%"
    )

    print(f"Digital cards with IDs: {len(digital_mapped):,}")

    # One row per distinct card-product relationship.
    pairs = mappings[
        ["card_id", "cardmarket_product_id"]
    ].drop_duplicates()

    product_card_counts = pairs.groupby(
        "cardmarket_product_id"
    )["card_id"].nunique()

    ambiguous_ids = set(
        product_card_counts[
            product_card_counts > 1
        ].index
    )

    print_section("3. AMBIGUOUS MARKETPLACE IDENTIFIERS")

    print(f"Unique card-product pairs: {len(pairs):,}")
    print(f"Shared marketplace IDs: {len(ambiguous_ids):,}")

    print(
        "Cards affected by shared IDs: "
        f"{pairs[pairs['cardmarket_product_id'].isin(ambiguous_ids)]['card_id'].nunique():,}"
    )

    # Restrict analysis to physical cards.
    pairs = pairs.merge(
        physical[[
            "card_id",
            "card_name",
            "series_name",
        ]],
        on="card_id",
        how="inner",
        validate="many_to_one",
    )

    products = products.rename(columns={
        "idProduct": "cardmarket_product_id",
        "name": "marketplace_name",
    })

    prices = prices.rename(columns={
        "idProduct": "cardmarket_product_id",
    })

    joined = pairs.merge(
        products[[
            "cardmarket_product_id",
            "marketplace_name",
            "idExpansion",
        ]],
        on="cardmarket_product_id",
        how="left",
        validate="many_to_one",
        indicator="product_match",
    )

    price_fields = [
        "avg", "low", "trend",
        "avg1", "avg7", "avg30",
        "avg-holo", "low-holo", "trend-holo",
        "avg1-holo", "avg7-holo", "avg30-holo",
    ]

    joined = joined.merge(
        prices[["cardmarket_product_id"] + price_fields],
        on="cardmarket_product_id",
        how="left",
        validate="many_to_one",
        indicator="price_match",
    )

    joined["has_product"] = (
        joined["product_match"] == "both"
    )

    joined["has_price_record"] = (
        joined["price_match"] == "both"
    )

    joined["ambiguous_id"] = joined[
        "cardmarket_product_id"
    ].isin(ambiguous_ids)

    for field in price_fields:
        joined[field] = pd.to_numeric(
            joined[field], errors="coerce"
        )

    joined["positive_avg"] = joined["avg"] > 0

    joined["positive_holo_avg"] = (
        joined["avg-holo"] > 0
    )

    joined["positive_either_avg"] = (
        joined["positive_avg"]
        | joined["positive_holo_avg"]
    )

    joined["name_match"] = (
        joined["card_name"].map(normalize_name)
        == joined["marketplace_name"].map(normalize_name)
    ) & joined["has_product"]

    print_section("4. MATCHING AND PRICING COVERAGE")

    conditions = {
        "Official product match":
            joined["has_product"],

        "Official price record":
            joined["has_product"]
            & joined["has_price_record"],

        "Positive standard average":
            joined["has_product"]
            & joined["positive_avg"],

        "Positive holo average":
            joined["has_product"]
            & joined["positive_holo_avg"],

        "Either positive average":
            joined["has_product"]
            & joined["positive_either_avg"],

        "Unambiguous positive average":
            joined["has_product"]
            & joined["positive_either_avg"]
            & ~joined["ambiguous_id"],

        "Unambiguous, name-matched positive average":
            joined["has_product"]
            & joined["positive_either_avg"]
            & ~joined["ambiguous_id"]
            & joined["name_match"],
    }

    for label, condition in conditions.items():
        count = joined.loc[
            condition, "card_id"
        ].nunique()

        print(
            f"{label}: {count:,} cards "
            f"({percentage(count, len(physical))}%)"
        )

    print_section("5. PRICING FIELD AVAILABILITY")

    unique_matched = joined[
        joined["has_product"]
        & joined["has_price_record"]
    ].drop_duplicates("cardmarket_product_id")

    for field in price_fields:
        count = (unique_matched[field] > 0).sum()

        print(
            f"{field:15} {count:>8,} positive values "
            f"({percentage(count, len(unique_matched))}%)"
        )

    print_section("6. COVERAGE BY PRODUCT SERIES")

    candidate_condition = (
        joined["has_product"]
        & joined["positive_either_avg"]
        & ~joined["ambiguous_id"]
        & joined["name_match"]
    )

    candidates = joined[candidate_condition]

    series_totals = physical.groupby(
        "series_name"
    )["card_id"].nunique()

    series_matched = candidates.groupby(
        "series_name"
    )["card_id"].nunique()

    coverage = pd.DataFrame({
        "physical_cards": series_totals,
        "candidate_cards": series_matched,
    }).fillna(0)

    coverage["candidate_cards"] = coverage[
        "candidate_cards"
    ].astype(int)

    coverage["coverage_pct"] = (
        coverage["candidate_cards"]
        / coverage["physical_cards"] * 100
    ).round(2)

    print(coverage.to_string())

    print_section("7. SAMPLE NAME MISMATCHES")

    mismatches = joined[
        joined["has_product"]
        & ~joined["name_match"]
    ]

    print(
        mismatches[[
            "card_id",
            "card_name",
            "cardmarket_product_id",
            "marketplace_name",
        ]].head(15).to_string(index=False)
    )

    print_section("8. BULBASAUR 151 EXAMPLE")

    print(
        joined[
            joined["card_id"] == "sv03.5-001"
        ][[
            "card_id",
            "cardmarket_product_id",
            "marketplace_name",
            "idExpansion",
            "avg",
            "avg-holo",
            "avg7",
            "avg30",
            "ambiguous_id",
            "name_match",
        ]].to_string(index=False)
    )

    print("\nCardmarket matching audit complete.")


if __name__ == "__main__":
    main()
