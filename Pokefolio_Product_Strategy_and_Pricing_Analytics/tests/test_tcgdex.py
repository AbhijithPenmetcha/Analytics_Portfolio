
"""
Project: Pokéfolio
Purpose: Evaluate TCGdex card data availability.

Objectives:
1. Verify TCGdex API connectivity.
2. Extract individual trading card metadata.
3. Validate National Pokedex mapping.
4. Inspect expansion information.
5. Inspect card variants.
6. Assess marketplace pricing availability.
"""

import json

import requests

# ==========================================
# 1. API CONFIGURATION
# ==========================================

BASE_URL = "https://api.tcgdex.net/v2/en"
CARD_ID = "sv02-240"
EXPECTED_DEX_ID = 959

try:
    # ==========================================
    # 2. REQUEST CARD DATA
    # ==========================================

    response = requests.get(
        f"{BASE_URL}/cards/{CARD_ID}",
        timeout=30
    )

    response.raise_for_status()
    card = response.json()

    print("\n--- TCGdex API Connection ---")
    print(f"API status code : {response.status_code}")
    print(f"Requested card  : {CARD_ID}")

    # ==========================================
    # 3. EXTRACT CARD METADATA
    # ==========================================

    print("\n--- Trading Card Information ---")

    print(f"Card ID       : {card.get('id')}")
    print(f"Card name     : {card.get('name')}")
    print(f"Card number   : {card.get('localId')}")
    print(f"Category      : {card.get('category')}")
    print(f"Rarity        : {card.get('rarity')}")
    print(f"Illustrator   : {card.get('illustrator')}")
    print(f"HP            : {card.get('hp')}")
    print(f"Card types    : {card.get('types')}")
    print(f"Stage         : {card.get('stage')}")
    print(f"Dex IDs       : {card.get('dexId')}")

    # ==========================================
    # 4. VALIDATE SPECIES MAPPING
    # ==========================================

    dex_ids = card.get("dexId") or []

    print("\n--- Species Mapping Validation ---")

    if EXPECTED_DEX_ID in dex_ids:
        print("National Pokedex mapping: PASSED")
    else:
        print("National Pokedex mapping: REVIEW REQUIRED")

    # ==========================================
    # 5. EXTRACT EXPANSION INFORMATION
    # ==========================================

    expansion = card.get("set") or {}
    card_count = expansion.get("cardCount") or {}

    print("\n--- Expansion Information ---")

    print(f"Set ID         : {expansion.get('id')}")
    print(f"Set name       : {expansion.get('name')}")
    print(f"Official count : {card_count.get('official')}")
    print(f"Total count    : {card_count.get('total')}")

    # ==========================================
    # 6. INSPECT CARD VARIANTS
    # ==========================================

    variants = card.get("variants") or {}

    print("\n--- Card Variants ---")

    if variants:
        for variant, available in variants.items():
            print(f"{variant}: {available}")
    else:
        print("No variant information available.")

    # ==========================================
    # 7. INSPECT MARKETPLACE PRICING
    # ==========================================

    pricing = card.get("pricing") or {}

    print("\n--- Marketplace Pricing ---")

    if pricing:
        for marketplace, price_data in pricing.items():
            print(f"\nMarketplace: {marketplace}")

            print(
                json.dumps(
                    price_data,
                    indent=4,
                    ensure_ascii=False
                )
            )
    else:
        print("No marketplace pricing available.")

    # ==========================================
    # 8. DISPLAY AVAILABLE DATA FIELDS
    # ==========================================

    print("\n--- Available API Fields ---")

    for field in sorted(card.keys()):
        print(field)

    # ==========================================
    # 9. FINAL STATUS
    # ==========================================

    print("\nTCGdex API extraction successful!")

except requests.exceptions.RequestException as error:
    print(f"\nAPI request failed: {error}")
    raise SystemExit(1)

except (KeyError, ValueError, TypeError) as error:
    print(f"\nData inspection failed: {error}")
    raise SystemExit(1)
