
import json
import time
from datetime import datetime, timezone

from src.config import (
    POKEAPI_BASE_URL,
    POKEAPI_RAW_DIR,
    POKEMON_MIN_ID,
    POKEMON_MAX_ID,
    PROGRESS_INTERVAL,
)
from src.utils.api_client import APIClient


def extract_pokemon():
    """Extract Pokémon species and default-form metadata."""

    start_time = time.perf_counter()

    POKEAPI_RAW_DIR.mkdir(parents=True, exist_ok=True)

    client = APIClient(
        POKEAPI_BASE_URL,
        "pokeapi",
    )

    species_records = []
    pokemon_records = []
    failures = []

    total = POKEMON_MAX_ID - POKEMON_MIN_ID + 1

    print("=" * 60)
    print("POKEMON MASTER DATA EXTRACTION")
    print("=" * 60)
    print(f"Target species: {total:,}")
    print("Source: PokeAPI")
    print("Caching: Enabled")
    print("=" * 60)

    try:
        for pokemon_id in range(
            POKEMON_MIN_ID,
            POKEMON_MAX_ID + 1,
        ):
            try:
                species = client.get(
                    f"pokemon-species/{pokemon_id}"
                )

                default_variety = next(
                    variety
                    for variety in species["varieties"]
                    if variety["is_default"]
                )

                default_name = default_variety["pokemon"]["name"]

                pokemon = client.get(
                    f"pokemon/{default_name}"
                )

                if species["id"] != pokemon_id:
                    raise ValueError("Species ID mismatch")

                if pokemon["species"]["name"] != species["name"]:
                    raise ValueError("Pokemon species mismatch")

                species_records.append(species)
                pokemon_records.append(pokemon)

            except Exception as error:
                failures.append(
                    {
                        "pokemon_id": pokemon_id,
                        "error": str(error),
                    }
                )

                print(f"FAILED: {pokemon_id} - {error}")

            processed = pokemon_id - POKEMON_MIN_ID + 1

            if (
                processed % PROGRESS_INTERVAL == 0
                or processed == total
            ):
                elapsed = time.perf_counter() - start_time

                print(
                    f"Progress: {processed:,}/{total:,} "
                    f"({processed / total:.1%}) | "
                    f"Successful: {len(species_records):,} | "
                    f"Failed: {len(failures):,} | "
                    f"Elapsed: {elapsed / 60:.1f} min",
                    flush=True,
                )

    finally:
        client.close()

    elapsed = time.perf_counter() - start_time

    summary = {
        "source": "PokeAPI",
        "extraction_completed_at_utc": datetime.now(
            timezone.utc
        ).isoformat(),
        "expected_species": total,
        "species_extracted": len(species_records),
        "pokemon_extracted": len(pokemon_records),
        "failed_count": len(failures),
        "runtime_seconds": round(elapsed, 2),
        "failures": failures,
    }

    outputs = {
        "pokemon_species.json": species_records,
        "pokemon_details.json": pokemon_records,
        "extraction_summary.json": summary,
    }

    for filename, data in outputs.items():
        output_path = POKEAPI_RAW_DIR / filename
        temp_path = output_path.with_suffix(".tmp")

        with temp_path.open("w", encoding="utf-8") as file:
            json.dump(
                data,
                file,
                ensure_ascii=False,
                indent=2,
            )

        temp_path.replace(output_path)

    print("\n" + "=" * 60)
    print("EXTRACTION SUMMARY")
    print("=" * 60)
    print(f"Expected species: {total:,}")
    print(f"Species extracted: {len(species_records):,}")
    print(f"Pokemon extracted: {len(pokemon_records):,}")
    print(f"Failed: {len(failures):,}")
    print(f"Runtime: {elapsed / 60:.2f} minutes")
    print(f"Output directory: {POKEAPI_RAW_DIR}")

    if failures:
        print("STATUS: INCOMPLETE - Review extraction summary")
    else:
        print("STATUS: SUCCESS")

    print("=" * 60)

    return not failures


if __name__ == "__main__":
    raise SystemExit(0 if extract_pokemon() else 1)
