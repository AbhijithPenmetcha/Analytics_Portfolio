
"""
Profile nested source structures before transformation.

Project: Pokéfolio
Purpose: Identify source formats, field types, and edge cases.
"""

import json
from collections import Counter

from src.config import POKEAPI_RAW_DIR, TCGDEX_RAW_DIR


def load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def section(title):
    print("\n" + "=" * 65)
    print(title)
    print("=" * 65)


def field_types(records, field):
    return dict(Counter(
        type(record.get(field)).__name__
        for record in records
    ))


species = load_json(
    POKEAPI_RAW_DIR / "pokemon_species.json"
)

pokemon = load_json(
    POKEAPI_RAW_DIR / "pokemon_details.json"
)

sets = load_json(
    TCGDEX_RAW_DIR / "set_details.json"
)

cards = load_json(
    TCGDEX_RAW_DIR / "card_details.json"
)


# ============================================================
# 1. POKEMON SPECIES AND GAME DETAILS
# ============================================================

section("1. POKEMON SPECIES AND GAME DETAILS")

print("Species records:", len(species))
print("Game detail records:", len(pokemon))

print("\nSample species attributes:")

sample_species = next(
    s for s in species if s["id"] == 959
)

for field in [
    "id",
    "name",
    "genera",
    "generation",
    "color",
    "shape",
    "habitat",
    "growth_rate",
    "evolves_from_species",
]:
    print(f"{field}: {sample_species.get(field)}")

sample_pokemon = next(
    p for p in pokemon
    if p["species"]["name"] == sample_species["name"]
)

print("\nSample game attributes:")

for field in [
    "id",
    "name",
    "species",
    "height",
    "weight",
    "base_experience",
    "stats",
    "types",
]:
    print(f"{field}: {sample_pokemon.get(field)}")

missing_english_category = sum(
    not any(
        g.get("language", {}).get("name") == "en"
        and g.get("genus")
        for g in s.get("genera", [])
    )
    for s in species
)

print(
    "\nMissing English species categories:",
    missing_english_category
)

species_names = {s["name"] for s in species}

detail_species_names = [
    p["species"]["name"] for p in pokemon
]

print(
    "Unmatched species names:",
    len(species_names - set(detail_species_names))
)

print(
    "Unexpected detail species names:",
    len(set(detail_species_names) - species_names)
)

print(
    "Duplicate detail species names:",
    len(detail_species_names)
    - len(set(detail_species_names))
)

print(
    "Game type vocabulary:",
    sorted({
        t["type"]["name"]
        for p in pokemon
        for t in p.get("types", [])
    })
)

print(
    "Game stat vocabulary:",
    sorted({
        s["stat"]["name"]
        for p in pokemon
        for s in p.get("stats", [])
    })
)


# ============================================================
# 2. SERIES AND EXPANSIONS
# ============================================================

section("2. SERIES AND EXPANSIONS")

series = {
    s["serie"]["id"]: s["serie"]["name"]
    for s in sets
}

print("Unique series:", len(series))

for series_id, series_name in sorted(series.items()):
    print(f"{series_id}: {series_name}")

sample_set = next(
    s for s in sets if s["id"] == "sv02"
)

print("\nSample expansion attributes:")

for field in [
    "id",
    "name",
    "serie",
    "releaseDate",
    "cardCount",
    "legal",
]:
    print(f"{field}: {sample_set.get(field)}")

print(
    "\nMissing release dates:",
    sum(not s.get("releaseDate") for s in sets)
)

print(
    "Card count keys:",
    sorted({
        key
        for s in sets
        for key in (s.get("cardCount") or {})
    })
)

print(
    "Legality keys:",
    sorted({
        key
        for s in sets
        for key in (s.get("legal") or {})
    })
)

print(
    "Release date field types:",
    field_types(sets, "releaseDate")
)


# ============================================================
# 3. CARD ATTRIBUTES
# ============================================================

section("3. CARD ATTRIBUTES")

for field in [
    "localId",
    "category",
    "rarity",
    "illustrator",
    "dexId",
    "hp",
    "types",
    "stage",
    "evolveFrom",
    "retreat",
    "regulationMark",
    "variants",
]:
    print(f"{field}: {field_types(cards, field)}")

print(
    "\nCard categories:",
    dict(Counter(c.get("category") for c in cards))
)

print(
    "TCG type vocabulary:",
    sorted({
        t
        for c in cards
        if isinstance(c.get("types"), list)
        for t in c["types"]
        if isinstance(t, str)
    })
)

print(
    "Cards with multiple types:",
    sum(
        isinstance(c.get("types"), list)
        and len(c["types"]) > 1
        for c in cards
    )
)

print(
    "Cards with multiple species:",
    sum(
        isinstance(c.get("dexId"), list)
        and len(c["dexId"]) > 1
        for c in cards
    )
)

print(
    "Duplicate set/local ID combinations:",
    len(cards) - len({
        (c["setId"], c["localId"])
        for c in cards
    })
)


# ============================================================
# 4. CARD VARIANT STRUCTURES
# ============================================================

section("4. CARD VARIANT STRUCTURES")

variants = [
    v
    for c in cards
    if isinstance(c.get("variants"), list)
    for v in c["variants"]
]

variant_objects = [
    v for v in variants
    if isinstance(v, dict)
]

print("Total variant entries:", len(variants))

print(
    "Variant entry formats:",
    dict(Counter(
        type(v).__name__ for v in variants
    ))
)

print(
    "Variant attribute keys:",
    sorted({
        key
        for v in variant_objects
        for key in v
    })
)

print(
    "Variant type values:",
    dict(Counter(
        str(v.get("type"))
        for v in variant_objects
    ))
)

print(
    "Foil field types:",
    field_types(variant_objects, "foil")
)

print(
    "Stamp field types:",
    field_types(variant_objects, "stamp")
)

print(
    "Cards without documented variants:",
    sum(not c.get("variants") for c in cards)
)

print("\nSample complex variants:")

complex_variants = [
    v for v in variant_objects
    if len(v) > 1
]

for variant in complex_variants[:5]:
    print(
        json.dumps(
            variant,
            ensure_ascii=False
        )
    )


# ============================================================
# 5. SUMMARY
# ============================================================

section("SOURCE PROFILING COMPLETE")

print("Species:", len(species))
print("Game details:", len(pokemon))
print("Series:", len(series))
print("Expansions:", len(sets))
print("Cards:", len(cards))
print("Variant entries:", len(variants))
print("No source files modified.")
print("No API requests made.")
print("No database changes made.")
