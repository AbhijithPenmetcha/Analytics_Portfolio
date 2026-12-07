
"""
Project: Pokéfolio
Purpose: Assess National Pokedex species coverage.

Data Source: PokéAPI
Endpoint: /api/v2/pokemon-species/

Objectives:
1. Retrieve the complete Pokemon species catalogue.
2. Validate National Pokedex ID coverage.
3. Identify missing and duplicate records.
4. Identify additional species beyond the reference range.
"""

from collections import Counter

import requests

# ==========================================
# 1. API CONFIGURATION
# ==========================================

BASE_URL = "https://pokeapi.co/api/v2"

REFERENCE_MIN_ID = 1
REFERENCE_MAX_ID = 1025


try:

    # ==========================================
    # 2. RETRIEVE SPECIES CATALOGUE
    # ==========================================

    response = requests.get(
        f"{BASE_URL}/pokemon-species/",
        params={"limit": 10000},
        timeout=30
    )

    response.raise_for_status()

    data = response.json()
    species_list = data["results"]


    # ==========================================
    # 3. EXTRACT NATIONAL POKEDEX IDS
    # ==========================================

    species_ids = [
        int(item["url"].rstrip("/").split("/")[-1])
        for item in species_list
    ]

    if not species_ids:
        raise ValueError("No species records were returned.")

    # Define the reference National Pokedex range
    expected_ids = set(
        range(REFERENCE_MIN_ID, REFERENCE_MAX_ID + 1)
    )

    actual_ids = set(species_ids)


    # ==========================================
    # 4. DATA QUALITY CHECKS
    # ==========================================

    # Expected Pokemon missing from the API
    missing_ids = sorted(expected_ids - actual_ids)

    # Pokemon outside the reference range
    additional_ids = sorted(actual_ids - expected_ids)

    # Duplicate National Pokedex IDs
    duplicate_ids = sorted([
        species_id
        for species_id, count in Counter(species_ids).items()
        if count > 1
    ])

    # Reference coverage percentage
    coverage = (
        len(expected_ids & actual_ids)
        / len(expected_ids)
    )

    # Check whether the entire catalogue was retrieved
    catalogue_complete = (
        len(species_list) == data["count"]
        and data["next"] is None
    )


    # ==========================================
    # 5. DISPLAY COVERAGE RESULTS
    # ==========================================

    print("\n--- Pokemon Species Coverage ---")

    print(f"API status code      : {response.status_code}")
    print(f"API reported count   : {data['count']}")
    print(f"Records retrieved    : {len(species_list)}")
    print(f"Unique species IDs   : {len(actual_ids)}")
    print(f"Lowest Pokedex ID    : {min(species_ids)}")
    print(f"Highest Pokedex ID   : {max(species_ids)}")
    print(f"Missing expected IDs : {missing_ids}")
    print(f"Duplicate IDs        : {duplicate_ids}")
    print(f"Additional IDs       : {additional_ids}")
    print(f"Next page            : {data['next']}")
    print(f"Reference coverage   : {coverage:.2%}")
    print(f"Catalogue complete   : {catalogue_complete}")


    # ==========================================
    # 6. DISPLAY SAMPLE RECORDS
    # ==========================================

    # Sort records by National Pokedex ID
    sorted_species = sorted(
        zip(species_ids, species_list),
        key=lambda item: item[0]
    )

    print("\n--- First 5 Species ---")

    for species_id, item in sorted_species[:5]:
        print(f"#{species_id:04d} - {item['name']}")

    print("\n--- Last 5 Species ---")

    for species_id, item in sorted_species[-5:]:
        print(f"#{species_id:04d} - {item['name']}")


    # ==========================================
    # 7. FINAL VALIDATION STATUS
    # ==========================================

    if catalogue_complete and not missing_ids and not duplicate_ids:
        print("\nSpecies coverage validation PASSED!")
    else:
        print("\nSpecies coverage requires further investigation.")


except requests.exceptions.RequestException as error:
    print(f"\nAPI request failed: {error}")
    raise SystemExit(1)

except (KeyError, ValueError, TypeError) as error:
    print(f"\nData validation failed: {error}")
    raise SystemExit(1)
