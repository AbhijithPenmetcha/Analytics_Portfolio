"""
Project: Pokéfolio
Day 2 - Step 6: Market Pricing Feasibility Assessment

Objectives:
1. Sample trading cards across historical release eras.
2. Assess TCGplayer and Cardmarket pricing coverage.
3. Identify missing, zero and invalid prices.
4. Evaluate card variant pricing availability.
5. Assess marketplace pricing freshness.
6. Validate Pokemon species mapping availability.

Source: TCGdex English REST API
"""

import math
import random
import time
from collections import Counter, defaultdict
from datetime import datetime, timezone

import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry


# ==================================================
# 1. CONFIGURATION
# ==================================================

BASE_URL = "https://api.tcgdex.net/v2/en"

RANDOM_SEED = 42
REQUEST_TIMEOUT = 30
REQUEST_DELAY = 0.25

SAMPLE_TARGETS = {
    "Vintage": 20,
    "Early Modern": 20,
    "Modern": 20,
    "Recent": 30,
    "Promotional": 10,
}

random.seed(RANDOM_SEED)

extraction_time = datetime.now(timezone.utc)


# ==================================================
# 2. API SESSION AND RETRY CONFIGURATION
# ==================================================

session = requests.Session()

retry_strategy = Retry(
    total=3,
    backoff_factor=1,
    status_forcelist=[429, 500, 502, 503, 504],
    allowed_methods=["GET"],
    respect_retry_after_header=True,
)

session.mount(
    "https://",
    HTTPAdapter(max_retries=retry_strategy),
)


def get_api_data(endpoint):
    """Retrieve JSON data with timeout and retry handling."""

    time.sleep(REQUEST_DELAY)

    response = session.get(
        f"{BASE_URL}/{endpoint}",
        timeout=REQUEST_TIMEOUT,
    )

    response.raise_for_status()

    return response.json()


# ==================================================
# 3. HELPER FUNCTIONS
# ==================================================

def classify_set(set_name, release_date):
    """Assign a set to a mutually exclusive sample segment."""

    # Promotional classification takes priority.
    if "promo" in set_name.lower():
        return "Promotional"

    if not release_date:
        return "Unknown"

    try:
        year = int(release_date[:4])
    except (ValueError, TypeError):
        return "Unknown"

    if 1999 <= year <= 2002:
        return "Vintage"

    if 2003 <= year <= 2010:
        return "Early Modern"

    if 2011 <= year <= 2019:
        return "Modern"

    if year >= 2020:
        return "Recent"

    return "Unknown"


def classify_price(value):
    """Classify a price without treating missing values as zero."""

    if value is None:
        return "Missing"

    if isinstance(value, bool):
        return "Invalid"

    if not isinstance(value, (int, float)):
        return "Invalid"

    if not math.isfinite(value):
        return "Invalid"

    if value < 0:
        return "Invalid"

    if value == 0:
        return "Zero"

    return "Valid"


def pricing_age_days(timestamp):
    """Calculate the age of a marketplace update."""

    if not timestamp:
        return None

    try:
        updated = datetime.fromisoformat(
            timestamp.replace("Z", "+00:00")
        )

        if updated.tzinfo is None:
            return None

        age = extraction_time - updated

        return round(
            age.total_seconds() / 86400,
            2,
        )

    except (ValueError, TypeError, AttributeError):
        return None


def percentage(numerator, denominator):
    """Calculate percentages safely."""

    if denominator == 0:
        return 0.0

    return round(
        numerator / denominator * 100,
        2,
    )


# ==================================================
# 4. RETRIEVE EXPANSION CATALOGUE
# ==================================================

print("\n--- Market Pricing Feasibility Assessment ---")
print(f"Extraction time: {extraction_time.isoformat()}")
print(f"Random seed    : {RANDOM_SEED}")

print("\nRetrieving expansion catalogue...")

sets = get_api_data("sets")

print(f"Expansion records retrieved: {len(sets):,}")


# ==================================================
# 5. BUILD STRATIFIED SAMPLING POOLS
# ==================================================

sampling_pools = defaultdict(list)

set_failures = []
unknown_sets = []
seen_card_ids = set()

# Sorting makes sampling reproducible when data is unchanged.
sets = sorted(sets, key=lambda item: item["id"])

print("\n--- Building Sampling Pools ---")

for index, set_summary in enumerate(sets, start=1):

    set_id = set_summary["id"]

    try:
        set_data = get_api_data(f"sets/{set_id}")

        set_name = set_data.get("name", "")
        release_date = set_data.get("releaseDate")

        segment = classify_set(
            set_name,
            release_date,
        )

        if segment == "Unknown":
            unknown_sets.append(set_id)
            continue

        for card in set_data.get("cards", []):

            card_id = card.get("id")

            if not card_id or card_id in seen_card_ids:
                continue

            seen_card_ids.add(card_id)

            sampling_pools[segment].append({
                "card_id": card_id,
                "set_id": set_id,
                "set_name": set_name,
                "release_date": release_date,
                "segment": segment,
            })

    except requests.exceptions.RequestException as error:

        set_failures.append({
            "set_id": set_id,
            "error": str(error),
        })

    if index % 25 == 0 or index == len(sets):

        print(
            f"Sets processed: {index}/{len(sets)}"
        )


# ==================================================
# 6. SELECT RANDOM SAMPLE
# ==================================================

sampled_cards = []

print("\n--- Sampling Pool Summary ---")

for segment, target in SAMPLE_TARGETS.items():

    pool = sorted(
        sampling_pools[segment],
        key=lambda item: item["card_id"],
    )

    sample_size = min(target, len(pool))

    selected = random.sample(
        pool,
        sample_size,
    )

    sampled_cards.extend(selected)

    print(
        f"{segment:<15} | "
        f"Pool: {len(pool):>6,} | "
        f"Sample: {sample_size:>3}"
    )

print(f"\nTotal sampled cards: {len(sampled_cards)}")
print(f"Failed set requests: {len(set_failures)}")
print(f"Unclassified sets  : {len(unknown_sets)}")


# ==================================================
# 7. INITIALIZE ASSESSMENT METRICS
# ==================================================

overall = Counter()

segment_stats = defaultdict(Counter)
category_stats = defaultdict(Counter)
variant_stats = defaultdict(Counter)

price_quality = {
    "TCGplayer": Counter(),
    "Cardmarket": Counter(),
}

freshness = defaultdict(list)
freshness_unknown = Counter()

card_failures = []

print("\n--- Retrieving Sampled Card Details ---")


# ==================================================
# 8. ASSESS INDIVIDUAL CARD PRICING
# ==================================================

for index, sample in enumerate(sampled_cards, start=1):

    card_id = sample["card_id"]
    segment = sample["segment"]

    try:

        card = get_api_data(f"cards/{card_id}")

        if card.get("id") != card_id:
            raise ValueError(
                f"Unexpected returned card ID: {card.get('id')}"
            )

        category = card.get("category") or "Unknown"

        overall["Cards assessed"] += 1
        segment_stats[segment]["Total"] += 1
        category_stats[category]["Total"] += 1

        # ------------------------------------------
        # Pokemon species mapping
        # ------------------------------------------

        if category.lower() == "pokemon":

            overall["Pokemon cards"] += 1

            if card.get("dexId"):
                overall["Pokemon cards with Dex IDs"] += 1

        # ------------------------------------------
        # Marketplace pricing objects
        # ------------------------------------------

        pricing = card.get("pricing") or {}

        tcgplayer = pricing.get("tcgplayer") or {}
        cardmarket = pricing.get("cardmarket") or {}

        tcgplayer_valid = False
        cardmarket_valid = False

        # ------------------------------------------
        # TCGplayer USD market prices by variant
        # ------------------------------------------

        if tcgplayer:

            overall["TCGplayer objects"] += 1

            if tcgplayer.get("unit") == "USD":

                for variant, details in tcgplayer.items():

                    if not isinstance(details, dict):
                        continue

                    market_price = details.get("marketPrice")

                    status = classify_price(market_price)

                    price_quality["TCGplayer"][status] += 1

                    variant_stats[variant]["Total"] += 1
                    variant_stats[variant][status] += 1

                    if status == "Valid":
                        tcgplayer_valid = True

            else:
                overall["Unexpected TCGplayer currency"] += 1

        # ------------------------------------------
        # Cardmarket EUR average price
        # ------------------------------------------

        if cardmarket:

            overall["Cardmarket objects"] += 1

            if cardmarket.get("unit") == "EUR":

                average_price = cardmarket.get("avg")

                status = classify_price(average_price)

                price_quality["Cardmarket"][status] += 1

                if status == "Valid":
                    cardmarket_valid = True

            else:
                overall["Unexpected Cardmarket currency"] += 1

        # ------------------------------------------
        # Card-level coverage
        # ------------------------------------------

        if tcgplayer_valid:

            overall["TCGplayer valid"] += 1
            segment_stats[segment]["TCGplayer"] += 1
            category_stats[category]["TCGplayer"] += 1

        if cardmarket_valid:

            overall["Cardmarket valid"] += 1
            segment_stats[segment]["Cardmarket"] += 1
            category_stats[category]["Cardmarket"] += 1

        if tcgplayer_valid or cardmarket_valid:

            overall["Either marketplace"] += 1
            segment_stats[segment]["Either"] += 1

        else:

            overall["Neither marketplace"] += 1

        if tcgplayer_valid and cardmarket_valid:

            overall["Both marketplaces"] += 1

        # ------------------------------------------
        # Marketplace update freshness
        # ------------------------------------------

        for marketplace, market_data in [
            ("TCGplayer", tcgplayer),
            ("Cardmarket", cardmarket),
        ]:

            if market_data:

                age = pricing_age_days(
                    market_data.get("updated")
                )

                if age is not None:
                    freshness[marketplace].append(age)
                else:
                    freshness_unknown[marketplace] += 1

    except (
        requests.exceptions.RequestException,
        ValueError,
    ) as error:

        card_failures.append({
            "card_id": card_id,
            "error": str(error),
        })

    if index % 10 == 0 or index == len(sampled_cards):

        print(
            f"Cards processed: "
            f"{index}/{len(sampled_cards)}"
        )


# ==================================================
# 9. OVERALL PRICING COVERAGE
# ==================================================

total = overall["Cards assessed"]

print("\n--- Overall Marketplace Coverage ---")

print(f"Cards sampled       : {len(sampled_cards)}")
print(f"Cards assessed      : {total}")
print(f"Failed card requests: {len(card_failures)}")

for metric in [
    "TCGplayer objects",
    "Cardmarket objects",
    "TCGplayer valid",
    "Cardmarket valid",
    "Either marketplace",
    "Both marketplaces",
    "Neither marketplace",
]:

    count = overall[metric]

    print(
        f"{metric:<22}: "
        f"{count:>3} "
        f"({percentage(count, total):.2f}%)"
    )


# ==================================================
# 10. PRICING COVERAGE BY RELEASE SEGMENT
# ==================================================

print("\n--- Coverage by Release Segment ---")

print(
    f"{'Segment':<16}"
    f"{'Cards':>7}"
    f"{'TCGplayer':>12}"
    f"{'Cardmarket':>12}"
    f"{'Either':>10}"
)

for segment in SAMPLE_TARGETS:

    stats = segment_stats[segment]
    count = stats["Total"]

    print(
        f"{segment:<16}"
        f"{count:>7}"
        f"{percentage(stats['TCGplayer'], count):>11.1f}%"
        f"{percentage(stats['Cardmarket'], count):>11.1f}%"
        f"{percentage(stats['Either'], count):>9.1f}%"
    )


# ==================================================
# 11. PRICING COVERAGE BY CARD CATEGORY
# ==================================================

print("\n--- Coverage by Card Category ---")

for category, stats in sorted(category_stats.items()):

    count = stats["Total"]

    print(f"\nCategory: {category}")
    print(f"Cards assessed: {count}")

    print(
        "TCGplayer coverage: "
        f"{percentage(stats['TCGplayer'], count):.2f}%"
    )

    print(
        "Cardmarket coverage: "
        f"{percentage(stats['Cardmarket'], count):.2f}%"
    )


# ==================================================
# 12. PRICE QUALITY ASSESSMENT
# ==================================================

print("\n--- Price Quality Assessment ---")

for marketplace, stats in price_quality.items():

    print(f"\nMarketplace: {marketplace}")

    for status in ["Valid", "Missing", "Zero", "Invalid"]:

        print(f"{status:<10}: {stats[status]}")


# ==================================================
# 13. VARIANT PRICING ASSESSMENT
# ==================================================

print("\n--- TCGplayer Variant Pricing ---")

for variant, stats in sorted(variant_stats.items()):

    print(
        f"{variant:<20} | "
        f"Records: {stats['Total']:>3} | "
        f"Valid: {stats['Valid']:>3} | "
        f"Coverage: "
        f"{percentage(stats['Valid'], stats['Total']):.2f}%"
    )


# ==================================================
# 14. MARKETPLACE PRICING FRESHNESS
# ==================================================

print("\n--- Marketplace Pricing Freshness ---")

for marketplace in ["TCGplayer", "Cardmarket"]:

    ages = freshness[marketplace]

    print(f"\nMarketplace: {marketplace}")

    print(
        f"Missing or invalid timestamps: "
        f"{freshness_unknown[marketplace]}"
    )

    if ages:

        print(f"Valid timestamps: {len(ages)}")
        print(f"Newest update: {min(ages):.2f} days old")
        print(f"Oldest update: {max(ages):.2f} days old")

        print(
            f"Average age: "
            f"{sum(ages) / len(ages):.2f} days"
        )

        print(
            f"Updated within 7 days: "
            f"{sum(0 <= age <= 7 for age in ages)}"
        )

        print(
            f"Future timestamps: "
            f"{sum(age < 0 for age in ages)}"
        )

    else:

        print("No usable update timestamps found.")


# ==================================================
# 15. SPECIES MAPPING COVERAGE
# ==================================================

print("\n--- Pokemon Species Mapping Coverage ---")

pokemon_count = overall["Pokemon cards"]

mapped_count = overall["Pokemon cards with Dex IDs"]

print(f"Pokemon cards assessed : {pokemon_count}")
print(f"Cards with Dex IDs     : {mapped_count}")
print(f"Cards without Dex IDs  : {pokemon_count - mapped_count}")

print(
    f"Species mapping coverage: "
    f"{percentage(mapped_count, pokemon_count):.2f}%"
)


# ==================================================
# 16. EXCEPTIONS AND FINAL SUMMARY
# ==================================================

print("\n--- Data Quality Exceptions ---")

print(f"Failed set requests : {len(set_failures)}")
print(f"Failed card requests: {len(card_failures)}")
print(f"Unclassified sets   : {len(unknown_sets)}")

print(
    "Unexpected TCGplayer currencies: "
    f"{overall['Unexpected TCGplayer currency']}"
)

print(
    "Unexpected Cardmarket currencies: "
    f"{overall['Unexpected Cardmarket currency']}"
)

if set_failures:
    print("\nSample set failures:")
    print(set_failures[:5])

if card_failures:
    print("\nSample card failures:")
    print(card_failures[:5])

if unknown_sets:
    print("\nUnclassified set IDs:")
    print(unknown_sets)

session.close()

print("\nMarket pricing feasibility assessment completed!")
print("Review all coverage and data quality results.")