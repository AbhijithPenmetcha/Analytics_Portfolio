
"""
Transform Pokemon species and game details into relational records.

Project: Pokéfolio
Source: PokeAPI
Target: PostgreSQL
"""

import json

from src.config import (
    POKEAPI_RAW_DIR,
    PROCESSED_DATA_DIR,
)


STAT_MAPPING = {
    "hp": "base_hp",
    "attack": "base_attack",
    "defense": "base_defense",
    "special-attack": "base_special_attack",
    "special-defense": "base_special_defense",
    "speed": "base_speed",
}


def load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def save_json(filename, records):
    PROCESSED_DATA_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    path = PROCESSED_DATA_DIR / filename
    temp_path = path.with_suffix(".json.tmp")

    temp_path.write_text(
        json.dumps(
            records,
            indent=2,
            ensure_ascii=False
        ),
        encoding="utf-8"
    )

    temp_path.replace(path)

    print(f"Saved {len(records):,} records: {filename}")


def resource_name(resource):
    """Extract the name from a nested PokeAPI resource."""

    if isinstance(resource, dict):
        return resource.get("name")

    return None


def english_value(entries, field):
    """Extract an English-language value."""

    for entry in entries or []:
        if entry.get("language", {}).get("name") == "en":
            return entry.get(field)

    return None


def convert_unit(value, divisor):
    """Convert source measurement units while preserving nulls."""

    if value is None:
        return None

    return round(value / divisor, 2)


def transform_pokemon():

    species = load_json(
        POKEAPI_RAW_DIR / "pokemon_species.json"
    )

    details = load_json(
        POKEAPI_RAW_DIR / "pokemon_details.json"
    )

    details_lookup = {
        p["species"]["name"]: p
        for p in details
    }

    species_lookup = {
        s["name"]: s["id"]
        for s in species
    }

    if len(details_lookup) != len(details):
        raise ValueError("Duplicate game detail species names")

    if len(species_lookup) != len(species):
        raise ValueError("Duplicate species names")

    if set(details_lookup) != set(species_lookup):
        raise ValueError("Species and game details do not match")

    pokemon_records = []
    pokemon_type_records = []
    game_types = set()

    for s in sorted(species, key=lambda x: x["id"]):

        pokemon_id = s["id"]
        source_name = s["name"]

        p = details_lookup[source_name]

        if p.get("is_default") is not True:
            raise ValueError(
                f"Non-default variety: {source_name}"
            )

        # Official English display name
        pokemon_name = english_value(
            s.get("names"),
            "name"
        )

        # Official English species category
        species_category = english_value(
            s.get("genera"),
            "genus"
        )

        if not pokemon_name or not species_category:
            raise ValueError(
                f"Missing English attributes: {source_name}"
            )

        # Evolution predecessor
        predecessor = resource_name(
            s.get("evolves_from_species")
        )

        evolves_from_id = (
            species_lookup[predecessor]
            if predecessor is not None
            else None
        )

        # Flatten the six game base stats
        stats = {
            item["stat"]["name"]: item["base_stat"]
            for item in p.get("stats", [])
        }

        if set(stats) != set(STAT_MAPPING):
            raise ValueError(
                f"Unexpected stat structure: {source_name}"
            )

        record = {
            "pokemon_id": pokemon_id,
            "pokemon_name": pokemon_name,
            "species_category": species_category,
            "generation": resource_name(s.get("generation")),
            "color": resource_name(s.get("color")),
            "shape": resource_name(s.get("shape")),
            "habitat": resource_name(s.get("habitat")),
            "is_legendary": s.get("is_legendary"),
            "is_mythical": s.get("is_mythical"),
            "is_baby": s.get("is_baby"),
            "evolves_from_id": evolves_from_id,
            "capture_rate": s.get("capture_rate"),
            "growth_rate": resource_name(s.get("growth_rate")),
            "height_m": convert_unit(p.get("height"), 10),
            "weight_kg": convert_unit(p.get("weight"), 10),
            "base_experience": p.get("base_experience"),
        }

        for source_stat, target_column in STAT_MAPPING.items():
            record[target_column] = stats[source_stat]

        pokemon_records.append(record)

        # Generate game-type relationships
        for item in p.get("types", []):

            type_name = item["type"]["name"].title()

            game_types.add(type_name)

            pokemon_type_records.append({
                "pokemon_id": pokemon_id,
                "type_name": type_name,
                "type_system": "Game",
                "type_slot": item["slot"],
            })

    game_type_records = [
        {
            "type_name": name,
            "type_system": "Game",
        }
        for name in sorted(game_types)
    ]

    # Validate transformed records
    pokemon_ids = {
        r["pokemon_id"] for r in pokemon_records
    }

    if pokemon_ids != set(range(1, 1026)):
        raise ValueError("Unexpected Pokemon species IDs")

    if len(pokemon_records) != len(pokemon_ids):
        raise ValueError("Duplicate Pokemon records")

    if len(game_type_records) != 18:
        raise ValueError("Unexpected game type vocabulary")

    if len(pokemon_type_records) != len({
        (r["pokemon_id"], r["type_name"])
        for r in pokemon_type_records
    }):
        raise ValueError("Duplicate Pokemon-type relationships")

    # Write processed datasets
    print("\n" + "=" * 60)
    print("POKEMON TRANSFORMATION")
    print("=" * 60)

    save_json(
        "dim_pokemon.json",
        pokemon_records
    )

    save_json(
        "game_types.json",
        game_type_records
    )

    save_json(
        "bridge_pokemon_types.json",
        pokemon_type_records
    )

    # Sample record for verification
    tinkaton = next(
        r for r in pokemon_records
        if r["pokemon_id"] == 959
    )

    tinkaton_types = [
        r["type_name"]
        for r in pokemon_type_records
        if r["pokemon_id"] == 959
    ]

    base_stat_total = sum(
        tinkaton[column]
        for column in STAT_MAPPING.values()
    )

    print("\nSample transformed record:")

    print(
        json.dumps(
            tinkaton,
            indent=2,
            ensure_ascii=False
        )
    )

    print("Game types:", tinkaton_types)
    print("Expected Base Stat Total:", base_stat_total)

    print("\n" + "=" * 60)
    print("TRANSFORMATION SUMMARY")
    print("=" * 60)

    print("Pokemon records:", len(pokemon_records))
    print("Game types:", len(game_type_records))
    print("Type relationships:", len(pokemon_type_records))

    print(
        "Missing species categories:",
        sum(
            not r["species_category"]
            for r in pokemon_records
        )
    )

    print(
        "Missing habitats:",
        sum(
            r["habitat"] is None
            for r in pokemon_records
        )
    )

    print("STATUS: TRANSFORMATION COMPLETE")


if __name__ == "__main__":
    transform_pokemon()
