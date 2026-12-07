
import json
from collections import Counter

from src.config import POKEAPI_RAW_DIR, TCGDEX_RAW_DIR


def load_json(directory, filename):
    with (directory / filename).open(
        "r", encoding="utf-8"
    ) as file:
        return json.load(file)


def audit():
    print("=" * 60)
    print("FINAL EXTRACTION AUDIT")
    print("=" * 60)

    sets = load_json(TCGDEX_RAW_DIR, "set_details.json")
    cards = load_json(TCGDEX_RAW_DIR, "card_details.json")

    set_ids = {s["id"] for s in sets}
    card_ids = {c["id"] for c in cards}

    expected_ids = {
        card["id"]
        for expansion in sets
        for card in expansion["cards"]
    }

    missing_cards = expected_ids - card_ids
    unexpected_cards = card_ids - expected_ids

    orphan_cards = [
        c["id"] for c in cards
        if c["setId"] not in set_ids
    ]

    print("\n1. EXPANSION VALIDATION")
    print(f"Total expansions: {len(sets):,}")
    print(f"Unique expansions: {len(set_ids):,}")
    print(f"Duplicate expansions: {len(sets) - len(set_ids):,}")

    print("\n2. CARD VALIDATION")
    print(f"Total cards: {len(cards):,}")
    print(f"Unique cards: {len(card_ids):,}")
    print(f"Duplicate cards: {len(cards) - len(card_ids):,}")
    print(f"Expected card IDs: {len(expected_ids):,}")
    print(f"Missing card IDs: {len(missing_cards):,}")
    print(f"Unexpected card IDs: {len(unexpected_cards):,}")
    print(f"Orphan cards: {len(orphan_cards):,}")

    if missing_cards:
        print("Missing examples:", sorted(missing_cards)[:10])

    if unexpected_cards:
        print("Unexpected examples:", sorted(unexpected_cards)[:10])

    print("\n3. CARD CATEGORY DISTRIBUTION")

    categories = Counter(
        c.get("category") or "Missing"
        for c in cards
    )

    for category, count in categories.most_common():
        print(f"{category}: {count:,}")

    print("\n4. METADATA COMPLETENESS")

    for field in ["name", "category", "rarity", "illustrator"]:
        missing = sum(
            not c.get(field) for c in cards
        )
        coverage = (1 - missing / len(cards)) * 100

        print(
            f"{field}: {coverage:.2f}% complete "
            f"({missing:,} missing)"
        )

    print("\n5. POKEMON SPECIES VALIDATION")

    species_ready = False

    try:
        species = load_json(
            POKEAPI_RAW_DIR, "pokemon_species.json"
        )

        details = load_json(
            POKEAPI_RAW_DIR, "pokemon_details.json"
        )

        species_ids = {p["id"] for p in species}
        expected_species = set(range(1, 1026))

        missing_species = expected_species - species_ids
        unexpected_species = species_ids - expected_species

        invalid_dex_ids = {
            dex_id
            for card in cards
            for dex_id in (card.get("dexId") or [])
            if dex_id not in species_ids
        }

        print(f"Species extracted: {len(species):,}")
        print(f"Pokemon details: {len(details):,}")
        print(f"Unique species: {len(species_ids):,}")
        print(f"Missing species: {len(missing_species):,}")
        print(f"Unexpected species: {len(unexpected_species):,}")
        print(f"Unmatched Pokedex IDs: {len(invalid_dex_ids):,}")

        if invalid_dex_ids:
            print("Unmatched IDs:", sorted(invalid_dex_ids))

        species_ready = (
            len(species) == 1025
            and len(details) == 1025
            and species_ids == expected_species
            and not invalid_dex_ids
        )

    except FileNotFoundError:
        print("Pokemon extraction not yet available.")

    print("\n6. FINAL STATUS")

    cards_ready = (
        len(sets) == len(set_ids) == 221
        and len(cards) == len(card_ids) == 23919
        and not missing_cards
        and not unexpected_cards
        and not orphan_cards
    )

    print(
        "Card metadata:",
        "PASS" if cards_ready else "REVIEW REQUIRED"
    )

    print(
        "Pokemon metadata:",
        "PASS" if species_ready else "REVIEW REQUIRED"
    )

    print("Marketplace pricing: DEFERRED")

    print(
        "Overall metadata status:",
        "PASS" if cards_ready and species_ready
        else "REVIEW REQUIRED"
    )

    print("=" * 60)


if __name__ == "__main__":
    audit()
