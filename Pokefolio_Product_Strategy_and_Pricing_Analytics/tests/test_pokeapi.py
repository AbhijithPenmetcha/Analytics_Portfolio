
"""
Project: Pokéfolio
Purpose: Test PokéAPI and inspect Pokémon species data.
"""

import requests

# API configuration
BASE_URL = "https://pokeapi.co/api/v2"
POKEMON_ID = 959

try:
    # Retrieve species-level information
    species_response = requests.get(
        f"{BASE_URL}/pokemon-species/{POKEMON_ID}/",
        timeout=30
    )
    species_response.raise_for_status()
    species = species_response.json()

    # Retrieve Pokémon-level information
    pokemon_response = requests.get(
        f"{BASE_URL}/pokemon/{POKEMON_ID}/",
        timeout=30
    )
    pokemon_response.raise_for_status()
    pokemon = pokemon_response.json()

    # Extract the English Pokémon name
    english_name = next(
        (item["name"] for item in species["names"]
         if item["language"]["name"] == "en"),
        species["name"]
    )

    # Extract the English species category
    category = next(
        (item["genus"] for item in species["genera"]
         if item["language"]["name"] == "en"),
        None
    )

    # Extract Pokémon types in slot order
    types = [
        item["type"]["name"].title()
        for item in sorted(
            pokemon["types"],
            key=lambda item: item["slot"]
        )
    ]

    # Display extracted information
    print("\n--- PokéAPI Extraction Test ---")
    print(f"Species API status : {species_response.status_code}")
    print(f"Pokemon API status : {pokemon_response.status_code}")
    print(f"Pokedex number     : {species['id']}")
    print(f"Pokemon name       : {english_name}")
    print(f"Species category   : {category}")
    print(f"Generation         : {species['generation']['name']}")
    print(f"Types              : {', '.join(types)}")
    print(f"Height (m)         : {pokemon['height'] / 10}")
    print(f"Weight (kg)        : {pokemon['weight'] / 10}")
    print(f"Legendary          : {species['is_legendary']}")
    print(f"Mythical           : {species['is_mythical']}")
    print(f"Baby Pokemon       : {species['is_baby']}")

    print("\nPokéAPI extraction successful!")

except requests.exceptions.RequestException as error:
    print(f"\nAPI request failed: {error}")
    raise SystemExit(1)
