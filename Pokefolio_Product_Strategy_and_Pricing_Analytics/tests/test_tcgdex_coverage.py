
"""
Project: Pokéfolio
Purpose: Assess TCGdex card and expansion catalogue coverage.

Objectives:
1. Retrieve the English trading card catalogue.
2. Retrieve the English expansion set catalogue.
3. Identify duplicate and missing identifiers.
4. Inspect catalogue-level data fields.
5. Validate sample expansion card counts.
6. Inspect expansion release information.
"""

from collections import Counter
from datetime import datetime, timezone

import requests

# ==========================================
# 1. API CONFIGURATION
# ==========================================

BASE_URL = "https://api.tcgdex.net/v2/en"
SAMPLE_SET_ID = "sv02"
TIMEOUT = 60


# ==========================================
# 2. REUSABLE API REQUEST FUNCTION
# ==========================================

def fetch_data(endpoint):
    """Retrieve JSON data from a TCGdex endpoint."""

    response = requests.get(
        f"{BASE_URL}/{endpoint}",
        timeout=TIMEOUT,
    )

    response.raise_for_status()

    print(f"Endpoint: {endpoint}")
    print(f"HTTP status: {response.status_code}")

    return response.json()


# ==========================================
# 3. REUSABLE CATALOGUE VALIDATION
# ==========================================

def validate_catalogue(records, catalogue_name):
    """Check catalogue identifiers and record uniqueness."""

    if not isinstance(records, list) or not records:
        raise ValueError(
            f"{catalogue_name}: Invalid or empty catalogue."
        )

    valid_ids = [
        record["id"]
        for record in records
        if record.get("id")
    ]

    duplicate_ids = sorted(
        record_id
        for record_id, count in Counter(valid_ids).items()
        if count > 1
    )

    missing_ids = len(records) - len(valid_ids)

    print(f"\n--- {catalogue_name} Validation ---")
    print(f"Total records     : {len(records):,}")
    print(f"Unique IDs        : {len(set(valid_ids)):,}")
    print(f"Missing IDs       : {missing_ids}")
    print(f"Duplicate IDs     : {len(duplicate_ids)}")
    print(f"Duplicate samples : {duplicate_ids[:10]}")

    if missing_ids == 0 and not duplicate_ids:
        print("Identifier validation: PASSED")
    else:
        print("Identifier validation: REVIEW REQUIRED")

    # Inspect fields across the entire catalogue
    available_fields = sorted({
        field
        for record in records
        for field in record.keys()
    })

    print(f"Available fields  : {available_fields}")

    return set(valid_ids)


try:
    # ==========================================
    # 4. RETRIEVE TRADING CARD CATALOGUE
    # ==========================================

    print("\n--- TCGdex Catalogue Assessment ---")

    print(
        "Extraction time (UTC):",
        datetime.now(timezone.utc).isoformat(),
    )

    cards = fetch_data("cards")

    card_ids = validate_catalogue(
        cards,
        "Trading Card Catalogue",
    )

    print("\n--- Sample Trading Cards ---")

    for card in cards[:5]:
        print(
            f"{card.get('id')} | "
            f"{card.get('name')} | "
            f"Local ID: {card.get('localId')}"
        )

    # ==========================================
    # 5. RETRIEVE EXPANSION CATALOGUE
    # ==========================================

    print("\n--- Retrieving Expansion Sets ---")

    sets = fetch_data("sets")

    set_ids = validate_catalogue(
        sets,
        "Expansion Catalogue",
    )

    print("\n--- Sample Expansion Sets ---")

    for expansion in sets[:5]:
        print(
            f"{expansion.get('id')} | "
            f"{expansion.get('name')}"
        )

    # ==========================================
    # 6. INSPECT SAMPLE EXPANSION
    # ==========================================

    print("\n--- Detailed Expansion Assessment ---")

    sample_set = fetch_data(
        f"sets/{SAMPLE_SET_ID}"
    )

    card_count = sample_set.get("cardCount") or {}
    set_cards = sample_set.get("cards") or []
    series = sample_set.get("serie") or {}

    official_count = card_count.get("official")
    reported_total = card_count.get("total")

    print(f"Set ID          : {sample_set.get('id')}")
    print(f"Set name        : {sample_set.get('name')}")
    print(f"Series          : {series.get('name')}")
    print(f"Release date    : {sample_set.get('releaseDate')}")
    print(f"Official count  : {official_count}")
    print(f"Reported total  : {reported_total}")
    print(f"Listed cards    : {len(set_cards)}")

    # Inspect all card-count classifications
    print("\n--- Expansion Card Count Fields ---")

    for field, value in card_count.items():
        print(f"{field}: {value}")

    # ==========================================
    # 7. RECONCILE EXPANSION CARD COUNTS
    # ==========================================

    sample_card_ids = validate_catalogue(
        set_cards,
        "Sample Expansion Cards",
    )

    print("\n--- Expansion Reconciliation ---")

    if reported_total is not None:
        difference = len(set_cards) - reported_total

        print(f"Reported total : {reported_total}")
        print(f"Listed records : {len(set_cards)}")
        print(f"Difference     : {difference}")

        if difference == 0:
            print("Card count reconciliation: PASSED")
        else:
            print("Card count reconciliation: REVIEW REQUIRED")

    else:
        print("Reported total is unavailable.")

    # Check sample expansion membership
    missing_from_catalogue = sorted(
        sample_card_ids - card_ids
    )

    print(
        "Sample cards missing from global catalogue:",
        len(missing_from_catalogue),
    )

    print(
        "Sample expansion exists in set catalogue:",
        SAMPLE_SET_ID in set_ids,
    )

    # ==========================================
    # 8. INSPECT EXPANSION DATA FIELDS
    # ==========================================

    print("\n--- Available Expansion Fields ---")

    for field in sorted(sample_set.keys()):
        print(field)

    # ==========================================
    # 9. FINAL SUMMARY
    # ==========================================

    print("\n--- Catalogue Assessment Summary ---")
    print(f"Unique trading card IDs : {len(card_ids):,}")
    print(f"Unique expansion IDs    : {len(set_ids):,}")
    print(f"Sample expansion        : {sample_set.get('name')}")

    print("\nTCGdex catalogue assessment completed!")
    print("Review all validation results above.")

except requests.exceptions.RequestException as error:
    print(f"\nAPI request failed: {error}")
    raise SystemExit(1)

except (KeyError, ValueError, TypeError) as error:
    print(f"\nData validation failed: {error}")
    raise SystemExit(1)
