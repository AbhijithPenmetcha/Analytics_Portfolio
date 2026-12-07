
"""
Transform TCG cards, printing variants and relationship tables.

Project: Pokéfolio
Source: TCGdex
Target: PostgreSQL
"""

import json
from collections import Counter

from src.config import (
    TCGDEX_RAW_DIR,
    PROCESSED_DATA_DIR,
)

from src.transform.transform_pokemon import (
    load_json,
    save_json,
)


VALID_CATEGORIES = {
    "Pokemon",
    "Trainer",
    "Energy",
}

LEGACY_VARIANT_KEYS = {
    "normal",
    "reverse",
    "holo",
    "firstEdition",
}


def normalize_text(value):
    """Convert empty text to null without changing valid names."""

    if value is None:
        return None

    if not isinstance(value, str):
        raise ValueError(f"Unexpected text value: {value}")

    return value.strip() or None


def normalize_variants(card):
    """Normalize list-based and legacy Boolean variants."""

    raw_variants = card.get("variants")

    if raw_variants is None:
        return []

    # Modern list-based format
    if isinstance(raw_variants, list):
        return raw_variants

    # Legacy Boolean-based format
    if isinstance(raw_variants, dict):

        if set(raw_variants) != LEGACY_VARIANT_KEYS:
            raise ValueError(
                f"Unexpected variant keys: {card['id']}"
            )

        if not all(
            type(value) is bool
            for value in raw_variants.values()
        ):
            raise ValueError(
                f"Unexpected variant values: {card['id']}"
            )

        variants = []

        for variant_type in ["normal", "reverse", "holo"]:

            if raw_variants[variant_type]:

                variants.append({
                    "type": variant_type,
                    "legacy_first_edition_available":
                        raw_variants["firstEdition"],
                })

        # Preserve first-edition availability without
        # inventing its corresponding finish.
        if raw_variants["firstEdition"]:

            variants.append({
                "type": "unspecified",
                "stamp": ["1st-edition"],
                "legacy_edition_only": True,
            })

        return variants

    raise ValueError(
        f"Unsupported variant structure: {card['id']}"
    )


def transform_cards():

    cards = load_json(
        TCGDEX_RAW_DIR / "card_details.json"
    )

    sets = load_json(
        PROCESSED_DATA_DIR / "dim_sets.json"
    )

    pokemon = load_json(
        PROCESSED_DATA_DIR / "dim_pokemon.json"
    )

    valid_set_ids = {
        s["set_id"] for s in sets
    }

    valid_pokemon_ids = {
        p["pokemon_id"] for p in pokemon
    }

    set_format_lookup = {
        s["set_id"]: s["product_format"]
        for s in sets
    }

    card_records = []
    variant_records = []
    card_type_records = []
    card_pokemon_records = []

    tcg_types = set()

    seen_card_ids = set()
    seen_local_ids = set()
    seen_variants = set()
    seen_card_types = set()
    seen_card_pokemon = set()

    duplicate_variants = 0
    duplicate_type_links = 0
    duplicate_pokemon_links = 0

    variant_source_formats = Counter()

    cards_without_variants = 0
    legacy_first_edition_cards = 0
    legacy_all_false_cards = 0
    normalized_variant_count = 0

    for c in sorted(cards, key=lambda x: x["id"]):

        card_id = c["id"]
        set_id = c["setId"]
        local_id = c["localId"]

        # ====================================================
        # 1. VALIDATE CARD IDENTIFIERS
        # ====================================================

        if card_id in seen_card_ids:
            raise ValueError(
                f"Duplicate card ID: {card_id}"
            )

        seen_card_ids.add(card_id)

        if (set_id, local_id) in seen_local_ids:
            raise ValueError(
                f"Duplicate local ID: {card_id}"
            )

        seen_local_ids.add((set_id, local_id))

        if set_id not in valid_set_ids:
            raise ValueError(
                f"Unknown expansion: {card_id}"
            )

        if c["category"] not in VALID_CATEGORIES:
            raise ValueError(
                f"Unexpected category: {card_id}"
            )

        if not isinstance(local_id, str):
            raise ValueError(
                f"Invalid local ID: {card_id}"
            )

        for field in ["hp", "retreat"]:

            value = c.get(field)

            if value is not None:
                if type(value) is not int or value < 0:
                    raise ValueError(
                        f"Invalid {field}: {card_id}"
                    )

        # ====================================================
        # 2. CARD DIMENSION
        # ====================================================

        record = {
            "card_id": card_id,
            "set_id": set_id,
            "local_id": local_id,
            "card_name": normalize_text(c["name"]),
            "category": c["category"],
            "rarity": normalize_text(c.get("rarity")),
            "illustrator": normalize_text(
                c.get("illustrator")
            ),
            "hp": c.get("hp"),
            "stage": normalize_text(c.get("stage")),
            "evolves_from": normalize_text(
                c.get("evolveFrom")
            ),
            "retreat_cost": c.get("retreat"),
            "regulation_mark": normalize_text(
                c.get("regulationMark")
            ),
            "source_file": c["source_file"],
        }

        if not record["card_name"]:
            raise ValueError(
                f"Missing card name: {card_id}"
            )

        card_records.append(record)

        # ====================================================
        # 3. CARD-TO-TCG-TYPE RELATIONSHIPS
        # ====================================================

        for raw_type in c.get("types") or []:

            type_name = normalize_text(raw_type)

            if not type_name:
                raise ValueError(
                    f"Empty TCG type: {card_id}"
                )

            tcg_types.add(type_name)

            relationship = (card_id, type_name)

            if relationship in seen_card_types:
                duplicate_type_links += 1
                continue

            seen_card_types.add(relationship)

            card_type_records.append({
                "card_id": card_id,
                "type_name": type_name,
                "type_system": "TCG",
            })

        # ====================================================
        # 4. CARD-TO-POKEMON RELATIONSHIPS
        # ====================================================

        for pokemon_id in c.get("dexId") or []:

            if (
                type(pokemon_id) is not int
                or pokemon_id not in valid_pokemon_ids
            ):
                raise ValueError(
                    f"Unknown Pokemon ID: "
                    f"{card_id} -> {pokemon_id}"
                )

            relationship = (card_id, pokemon_id)

            if relationship in seen_card_pokemon:
                duplicate_pokemon_links += 1
                continue

            seen_card_pokemon.add(relationship)

            card_pokemon_records.append({
                "card_id": card_id,
                "pokemon_id": pokemon_id,
            })

        # ====================================================
        # 5. CARD PRINTING VARIANTS
        # ====================================================

        raw_variants = c.get("variants")

        variant_source_formats[
            type(raw_variants).__name__
        ] += 1

        if isinstance(raw_variants, dict):

            if raw_variants.get("firstEdition"):
                legacy_first_edition_cards += 1

            if not any(raw_variants.values()):
                legacy_all_false_cards += 1

        variants = normalize_variants(c)

        normalized_variant_count += len(variants)

        if not variants:
            cards_without_variants += 1

        for variant in variants:

            if not isinstance(variant, dict):
                raise ValueError(
                    f"Invalid variant entry: {card_id}"
                )

            variant_type = normalize_text(
                variant.get("type")
            )

            if not variant_type:
                raise ValueError(
                    f"Missing variant type: {card_id}"
                )

            foil = normalize_text(
                variant.get("foil")
            )

            stamp = variant.get("stamp")

            if stamp is not None:

                if not isinstance(stamp, list):
                    raise ValueError(
                        f"Invalid stamp format: {card_id}"
                    )

                if not all(
                    isinstance(item, str)
                    for item in stamp
                ):
                    raise ValueError(
                        f"Invalid stamp value: {card_id}"
                    )

            # Preserve supplementary attributes
            attributes = {
                key: value
                for key, value in variant.items()
                if key not in {
                    "type",
                    "foil",
                    "stamp",
                }
            }

            variant_record = {
                "card_id": card_id,
                "variant_type": variant_type,
                "foil": foil,
                "stamp": stamp,
                "variant_attributes": attributes,
            }

            # Identify exact duplicate variant records
            signature = json.dumps(
                variant_record,
                sort_keys=True,
                ensure_ascii=False
            )

            if signature in seen_variants:
                duplicate_variants += 1
                continue

            seen_variants.add(signature)
            variant_records.append(variant_record)

    # ========================================================
    # 6. TCG TYPE DIMENSION RECORDS
    # ========================================================

    tcg_type_records = [
        {
            "type_name": name,
            "type_system": "TCG",
        }
        for name in sorted(tcg_types)
    ]

    # ========================================================
    # 7. FINAL TRANSFORMATION CHECKS
    # ========================================================

    if len(card_records) != len(cards):
        raise ValueError("Card record count mismatch")

    if len(tcg_type_records) != 11:
        raise ValueError("Unexpected TCG type vocabulary")

    if (
        len(variant_records) + duplicate_variants
        != normalized_variant_count
    ):
        raise ValueError("Variant reconciliation failed")

    # ========================================================
    # 8. SAVE PROCESSED DATASETS
    # ========================================================

    print("\n" + "=" * 65)
    print("CARD AND RELATIONSHIP TRANSFORMATION")
    print("=" * 65)

    save_json("dim_cards.json", card_records)

    save_json("card_variants.json", variant_records)

    save_json("tcg_types.json", tcg_type_records)

    save_json(
        "bridge_card_types.json",
        card_type_records
    )

    save_json(
        "bridge_card_pokemon.json",
        card_pokemon_records
    )

    # ========================================================
    # 9. SAMPLE CARD VERIFICATION
    # ========================================================

    sample_id = "sv02-240"

    sample = next(
        r for r in card_records
        if r["card_id"] == sample_id
    )

    print("\nSample transformed card:")

    print(json.dumps(
        sample,
        indent=2,
        ensure_ascii=False
    ))

    print("\nSample card variants:")

    print(json.dumps(
        [
            r for r in variant_records
            if r["card_id"] == sample_id
        ],
        indent=2,
        ensure_ascii=False
    ))

    print("\nSample card type relationships:")

    print([
        r for r in card_type_records
        if r["card_id"] == sample_id
    ])

    print("\nSample card Pokemon relationships:")

    print([
        r for r in card_pokemon_records
        if r["card_id"] == sample_id
    ])

    # ========================================================
    # 10. TRANSFORMATION SUMMARY
    # ========================================================

    print("\n" + "=" * 65)
    print("TRANSFORMATION SUMMARY")
    print("=" * 65)

    print("Card records:", len(card_records))
    print("TCG types:", len(tcg_type_records))

    print(
        "Card-type relationships:",
        len(card_type_records)
    )

    print(
        "Card-Pokemon relationships:",
        len(card_pokemon_records)
    )

    print(
        "Normalized variant entries:",
        normalized_variant_count
    )

    print(
        "Unique variant records:",
        len(variant_records)
    )

    print(
        "Duplicate variant entries removed:",
        duplicate_variants
    )

    print(
        "Duplicate type links removed:",
        duplicate_type_links
    )

    print(
        "Duplicate Pokemon links removed:",
        duplicate_pokemon_links
    )

    print(
        "Cards without documented variant records:",
        cards_without_variants
    )

    print(
        "Legacy first-edition cards:",
        legacy_first_edition_cards
    )

    print(
        "Legacy all-false variant cards:",
        legacy_all_false_cards
    )

    print(
        "Missing illustrators:",
        sum(
            r["illustrator"] is None
            for r in card_records
        )
    )

    print("\nSource variant formats:")

    for name, count in sorted(
        variant_source_formats.items()
    ):
        print(f"  {name}: {count}")

    print("\nCards by category:")

    for name, count in sorted(Counter(
        r["category"] for r in card_records
    ).items()):
        print(f"  {name}: {count}")

    print("\nCards by product format:")

    for name, count in sorted(Counter(
        set_format_lookup[r["set_id"]]
        for r in card_records
    ).items()):
        print(f"  {name}: {count}")

    print("\nNormalized variant distribution:")

    for name, count in sorted(Counter(
        r["variant_type"]
        for r in variant_records
    ).items()):
        print(f"  {name}: {count}")

    print("\nSTATUS: TRANSFORMATION COMPLETE")


if __name__ == "__main__":
    transform_cards()
