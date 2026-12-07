
import json
from collections import defaultdict

import pandas as pd

from src.extract.extract_cardmarket_mappings import (
    SOURCE_DIR,
    parser,
    walk,
    get_property,
    read_value,
    extract_marketplace_id,
)

from tests.audit_cardmarket_matching import (
    normalize_name,
    PROCESSED,
    CARDMARKET,
)


def load_json(path):
    with path.open(encoding="utf-8-sig") as file:
        return json.load(file)


# 1. Recover marketplace expansion identifiers.

expansion_ids = defaultdict(set)

for path in (SOURCE_DIR / "data").glob("*/*.ts"):
    tree = parser.parse(path.read_bytes())

    for node in walk(tree.root_node):
        if node.type != "variable_declarator":
            continue

        obj = node.child_by_field_name("value")

        if obj is None or obj.type != "object":
            continue

        set_id = read_value(get_property(obj, "id"))
        expansion_id = extract_marketplace_id(obj)

        if isinstance(set_id, str) and expansion_id:
            expansion_ids[set_id].add(expansion_id)


# 2. Load existing datasets.

cards = pd.DataFrame(
    load_json(PROCESSED / "dim_cards.json")
)

sets = pd.DataFrame(
    load_json(PROCESSED / "dim_sets.json")
)

mappings = pd.DataFrame(
    load_json(PROCESSED / "cardmarket_mappings.json")
)

products = pd.DataFrame(
    load_json(
        CARDMARKET / "products_singles_6.json"
    )["products"]
)

prices = pd.DataFrame(
    load_json(
        CARDMARKET / "price_guide_6.json"
    )["priceGuides"]
)

products = products[products["idCategory"] == 51]
prices = prices[prices["idCategory"] == 51]

physical_sets = sets[
    sets["product_format"] == "Physical"
]

physical = cards[
    cards["set_id"].isin(physical_sets["set_id"])
].copy()


# 3. Identify unambiguous card-product relationships.

pairs = mappings[
    ["card_id", "cardmarket_product_id"]
].drop_duplicates()

counts = pairs.groupby(
    "cardmarket_product_id"
)["card_id"].nunique()

ambiguous = set(counts[counts > 1].index)

pairs = pairs[
    ~pairs["cardmarket_product_id"].isin(ambiguous)
]

products = products.rename(columns={
    "idProduct": "cardmarket_product_id",
    "name": "marketplace_name",
})

prices = prices.rename(columns={
    "idProduct": "cardmarket_product_id",
})

joined = pairs.merge(
    physical[["card_id", "card_name", "set_id"]],
    on="card_id",
    validate="many_to_one",
)

joined = joined.merge(
    products[[
        "cardmarket_product_id",
        "marketplace_name",
        "idExpansion",
    ]],
    on="cardmarket_product_id",
    validate="many_to_one",
)

joined = joined.merge(
    prices[[
        "cardmarket_product_id",
        "avg",
        "avg-holo",
    ]],
    on="cardmarket_product_id",
    validate="many_to_one",
)


# 4. Apply our existing eligibility rules.

joined = joined[
    (joined["avg"] > 0)
    | (joined["avg-holo"] > 0)
].copy()

joined = joined[
    joined["card_name"].map(normalize_name)
    == joined["marketplace_name"].map(normalize_name)
].copy()


# 5. Validate expansion identity.

def expansion_status(row):
    expected = expansion_ids.get(row["set_id"], set())

    if not expected:
        return "Missing expansion mapping"

    if len(expected) > 1:
        return "Ambiguous expansion mapping"

    if row["idExpansion"] in expected:
        return "Match"

    return "Mismatch"


joined["expansion_status"] = joined.apply(
    expansion_status,
    axis=1,
)

validated = joined[
    joined["expansion_status"] == "Match"
].copy()

validated_cards = validated["card_id"].nunique()

coverage = validated_cards / len(physical) * 100


# 6. Report results.

print("\n" + "=" * 65)
print("CARDMARKET EXPANSION VALIDATION")
print("=" * 65)

print(f"Physical sets: {len(physical_sets):,}")

mapped_sets = sum(
    set_id in expansion_ids
    for set_id in physical_sets["set_id"]
)

print(f"Physical sets with expansion IDs: {mapped_sets:,}")

print(f"Base Set mapping: {expansion_ids.get('base1')}")
print(f"Pokemon 151 mapping: {expansion_ids.get('sv03.5')}")

print(
    f"\nCandidate cards before expansion check: "
    f"{joined['card_id'].nunique():,}"
)

print("\nExpansion status by card-product pair:")
print(joined["expansion_status"].value_counts())

print(f"\nValidated card-product pairs: {len(validated):,}")
print(f"Validated physical cards: {validated_cards:,}")
print(f"Validated physical coverage: {coverage:.2f}%")

print("\nSample expansion mismatches:")

print(
    joined[
        joined["expansion_status"] == "Mismatch"
    ][[
        "card_id",
        "card_name",
        "set_id",
        "cardmarket_product_id",
        "idExpansion",
    ]].head(10).to_string(index=False)
)


# 7. Save eligible card-product relationships.

output = PROCESSED / "cardmarket_validated_pairs.json"

validated[[
    "card_id",
    "cardmarket_product_id",
    "set_id",
    "idExpansion",
]].to_json(
    output,
    orient="records",
    indent=2,
    force_ascii=False,
)

print(f"\nValidated mappings saved to: {output}")
print("\nExpansion validation complete.")
