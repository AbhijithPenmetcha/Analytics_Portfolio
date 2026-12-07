
"""
Audit transformed relational datasets before PostgreSQL loading.

Project: Pokéfolio
Purpose: Validate completeness, uniqueness and referential integrity.
"""

import json
from collections import Counter

from src.config import (
    PROCESSED_DATA_DIR,
    POKEAPI_RAW_DIR,
    TCGDEX_RAW_DIR,
)


def load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


results = []


def check(description, condition):
    passed = bool(condition)
    results.append(passed)

    status = "PASS" if passed else "FAIL"

    print(f"[{status}] {description}")


def section(title):
    print("\n" + "=" * 65)
    print(title)
    print("=" * 65)


def unique_keys(records, fields):
    keys = [
        tuple(record[field] for field in fields)
        for record in records
    ]

    return len(keys) == len(set(keys))


# ============================================================
# 1. LOAD PROCESSED DATASETS
# ============================================================

section("1. PROCESSED DATASET INVENTORY")

filenames = [
    "dim_series",
    "dim_sets",
    "dim_cards",
    "dim_pokemon",
    "game_types",
    "tcg_types",
    "bridge_pokemon_types",
    "bridge_card_types",
    "bridge_card_pokemon",
    "card_variants",
]

datasets = {}

for name in filenames:

    path = PROCESSED_DATA_DIR / f"{name}.json"

    if not path.exists():
        raise FileNotFoundError(path)

    datasets[name] = load_json(path)

    print(f"{name:<28} {len(datasets[name]):>8,}")

series = datasets["dim_series"]
sets = datasets["dim_sets"]
cards = datasets["dim_cards"]
pokemon = datasets["dim_pokemon"]

game_types = datasets["game_types"]
tcg_types = datasets["tcg_types"]

pokemon_types = datasets["bridge_pokemon_types"]
card_types = datasets["bridge_card_types"]
card_pokemon = datasets["bridge_card_pokemon"]
variants = datasets["card_variants"]

all_types = game_types + tcg_types


# ============================================================
# 2. RECORD COUNT RECONCILIATION
# ============================================================

section("2. RECORD COUNT RECONCILIATION")

raw_cards = load_json(
    TCGDEX_RAW_DIR / "card_details.json"
)

raw_sets = load_json(
    TCGDEX_RAW_DIR / "set_details.json"
)

raw_species = load_json(
    POKEAPI_RAW_DIR / "pokemon_species.json"
)

check("21 product series", len(series) == 21)

check(
    "221 expansions",
    len(sets) == len(raw_sets) == 221
)

check(
    "23,919 cards",
    len(cards) == len(raw_cards) == 23919
)

check(
    "1,025 Pokemon species",
    len(pokemon) == len(raw_species) == 1025
)

check("18 game types", len(game_types) == 18)
check("11 TCG types", len(tcg_types) == 11)
check("29 combined types", len(all_types) == 29)

check(
    "1,551 Pokemon-type relationships",
    len(pokemon_types) == 1551
)

check(
    "20,461 card-type relationships",
    len(card_types) == 20461
)

check(
    "20,286 card-Pokemon relationships",
    len(card_pokemon) == 20286
)

check(
    "30,957 unique variant records",
    len(variants) == 30957
)

check(
    "All raw card IDs preserved",
    {c["id"] for c in raw_cards}
    == {c["card_id"] for c in cards}
)

check(
    "All raw expansion IDs preserved",
    {s["id"] for s in raw_sets}
    == {s["set_id"] for s in sets}
)

check(
    "All raw species IDs preserved",
    {p["id"] for p in raw_species}
    == {p["pokemon_id"] for p in pokemon}
)


# ============================================================
# 3. PRIMARY AND UNIQUE KEY VALIDATION
# ============================================================

section("3. PRIMARY AND UNIQUE KEY VALIDATION")

for records, fields, description in [
    (series, ["series_id"], "Unique series IDs"),
    (sets, ["set_id"], "Unique expansion IDs"),
    (cards, ["card_id"], "Unique card IDs"),
    (pokemon, ["pokemon_id"], "Unique Pokemon IDs"),
    (
        cards,
        ["set_id", "local_id"],
        "Unique expansion/local card IDs"
    ),
    (
        all_types,
        ["type_name", "type_system"],
        "Unique type-system combinations"
    ),
    (
        pokemon_types,
        ["pokemon_id", "type_name", "type_system"],
        "Unique Pokemon-type relationships"
    ),
    (
        pokemon_types,
        ["pokemon_id", "type_slot"],
        "Unique Pokemon type slots"
    ),
    (
        card_types,
        ["card_id", "type_name", "type_system"],
        "Unique card-type relationships"
    ),
    (
        card_pokemon,
        ["card_id", "pokemon_id"],
        "Unique card-Pokemon relationships"
    ),
]:
    check(description, unique_keys(records, fields))

variant_signatures = [
    json.dumps(v, sort_keys=True, ensure_ascii=False)
    for v in variants
]

check(
    "Unique variant signatures",
    len(variant_signatures)
    == len(set(variant_signatures))
)


# ============================================================
# 4. REFERENTIAL INTEGRITY
# ============================================================

section("4. REFERENTIAL INTEGRITY")

series_ids = {r["series_id"] for r in series}
set_ids = {r["set_id"] for r in sets}
card_ids = {r["card_id"] for r in cards}
pokemon_ids = {r["pokemon_id"] for r in pokemon}

type_keys = {
    (r["type_name"], r["type_system"])
    for r in all_types
}

check(
    "Every expansion references a valid series",
    all(r["series_id"] in series_ids for r in sets)
)

check(
    "Every card references a valid expansion",
    all(r["set_id"] in set_ids for r in cards)
)

check(
    "Every variant references a valid card",
    all(r["card_id"] in card_ids for r in variants)
)

check(
    "Every Pokemon-type link references a valid species",
    all(
        r["pokemon_id"] in pokemon_ids
        for r in pokemon_types
    )
)

check(
    "Every Pokemon-type link references a valid game type",
    all(
        r["type_system"] == "Game"
        and (r["type_name"], r["type_system"]) in type_keys
        for r in pokemon_types
    )
)

check(
    "Every card-type link references a valid card",
    all(r["card_id"] in card_ids for r in card_types)
)

check(
    "Every card-type link references a valid TCG type",
    all(
        r["type_system"] == "TCG"
        and (r["type_name"], r["type_system"]) in type_keys
        for r in card_types
    )
)

check(
    "Every card-Pokemon link references a valid card",
    all(r["card_id"] in card_ids for r in card_pokemon)
)

check(
    "Every card-Pokemon link references a valid species",
    all(
        r["pokemon_id"] in pokemon_ids
        for r in card_pokemon
    )
)

check(
    "Every evolution predecessor references a valid species",
    all(
        r["evolves_from_id"] is None
        or r["evolves_from_id"] in pokemon_ids
        for r in pokemon
    )
)


# ============================================================
# 5. SOURCE RELATIONSHIP RECONCILIATION
# ============================================================

section("5. SOURCE RELATIONSHIP RECONCILIATION")

expected_card_types = {
    (c["id"], t.strip(), "TCG")
    for c in raw_cards
    for t in (c.get("types") or [])
}

actual_card_types = {
    (r["card_id"], r["type_name"], r["type_system"])
    for r in card_types
}

check(
    "All source card-type relationships preserved",
    expected_card_types == actual_card_types
)

expected_card_pokemon = {
    (c["id"], pokemon_id)
    for c in raw_cards
    for pokemon_id in (c.get("dexId") or [])
}

actual_card_pokemon = {
    (r["card_id"], r["pokemon_id"])
    for r in card_pokemon
}

check(
    "All source card-species relationships preserved",
    expected_card_pokemon == actual_card_pokemon
)

expected_set_cards = {
    (s["id"], c["id"])
    for s in raw_sets
    for c in s.get("cards", [])
}

actual_set_cards = {
    (c["set_id"], c["card_id"])
    for c in cards
}

check(
    "Exact expansion-card catalogue reconciliation",
    expected_set_cards == actual_set_cards
)


# ============================================================
# 6. PRODUCT FORMAT AND DATA QUALITY
# ============================================================

section("6. PRODUCT FORMAT AND DATA QUALITY")

set_format_lookup = {
    r["set_id"]: r["product_format"]
    for r in sets
}

format_counts = Counter(
    set_format_lookup[r["set_id"]]
    for r in cards
)

check(
    "21,439 physical cards",
    format_counts["Physical"] == 21439
)

check(
    "2,480 digital cards",
    format_counts["Digital"] == 2480
)

check(
    "No unknown product formats",
    format_counts["Unknown"] == 0
)

check(
    "Pocket expansions classified as digital",
    all(
        (s["series_id"] == "tcgp")
        == (s["product_format"] == "Digital")
        for s in sets
    )
)

check(
    "All Pokemon species categories populated",
    all(r["species_category"] for r in pokemon)
)

check(
    "All card names populated",
    all(r["card_name"] for r in cards)
)

check(
    "All card rarities populated",
    all(r["rarity"] for r in cards)
)

check(
    "All expansion release dates populated",
    all(r["release_date"] for r in sets)
)

check(
    "All card categories valid",
    all(
        r["category"] in {"Pokemon", "Trainer", "Energy"}
        for r in cards
    )
)

check(
    "Variant supplementary attributes are objects",
    all(
        isinstance(r["variant_attributes"], dict)
        for r in variants
    )
)

check(
    "Variant stamp values are valid arrays or null",
    all(
        r["stamp"] is None
        or (
            isinstance(r["stamp"], list)
            and all(isinstance(x, str) for x in r["stamp"])
        )
        for r in variants
    )
)

check(
    "No negative card HP or retreat costs",
    all(
        (r["hp"] is None or r["hp"] >= 0)
        and (
            r["retreat_cost"] is None
            or r["retreat_cost"] >= 0
        )
        for r in cards
    )
)


# ============================================================
# 7. DATA QUALITY OBSERVATIONS
# ============================================================

section("7. DATA QUALITY OBSERVATIONS")

missing_illustrators = sum(
    r["illustrator"] is None for r in cards
)

missing_habitats = sum(
    r["habitat"] is None for r in pokemon
)

cards_with_variants = {
    r["card_id"] for r in variants
}

missing_variants = len(
    card_ids - cards_with_variants
)

print("Missing illustrators:", missing_illustrators)
print("Missing habitats:", missing_habitats)
print("Cards without variant records:", missing_variants)

print("\nExpansion-level card count reconciliation:")

actual_counts = Counter(
    r["set_id"] for r in cards
)

count_mismatches = [
    {
        "set_id": s["set_id"],
        "set_name": s["set_name"],
        "reported_total": s["total_card_count"],
        "actual_cards": actual_counts[s["set_id"]],
    }
    for s in sets
    if s["total_card_count"] != actual_counts[s["set_id"]]
]

print("Expansion count mismatches:", len(count_mismatches))

for mismatch in count_mismatches[:10]:
    print(mismatch)

print("\nTotal processed records:", sum(
    len(records) for records in datasets.values()
))

print("Marketplace pricing: DEFERRED")


# ============================================================
# 8. FINAL AUDIT RESULT
# ============================================================

section("8. FINAL TRANSFORMATION AUDIT")

passed = sum(results)
failed = len(results) - passed

print("Total checks:", len(results))
print("Passed:", passed)
print("Failed:", failed)

if failed:
    print("STATUS: FAIL - REVIEW REQUIRED")
    raise SystemExit(1)

if count_mismatches:
    print("STATUS: PASS - COUNT OBSERVATIONS REQUIRE REVIEW")
else:
    print("STATUS: PASS - READY FOR DATABASE LOADING")
