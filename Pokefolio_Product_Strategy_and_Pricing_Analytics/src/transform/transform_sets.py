
"""
Transform TCG series and expansion metadata.

Project: Pokéfolio
Source: TCGdex
Target: PostgreSQL
"""

import json
from collections import Counter
from datetime import date

from src.config import TCGDEX_RAW_DIR
from src.transform.transform_pokemon import save_json


DIGITAL_SERIES_IDS = {"tcgp"}

PHYSICAL_SERIES_IDS = {
    "base", "bw", "col", "dp", "ecard",
    "ex", "gym", "hgss", "lc", "mc",
    "me", "misc", "neo", "pl", "pop",
    "sm", "sv", "swsh", "tk", "xy",
}


def classify_product_format(series_id):
    """Classify expansions using their parent series."""

    if series_id in DIGITAL_SERIES_IDS:
        return "Digital"

    if series_id in PHYSICAL_SERIES_IDS:
        return "Physical"

    return "Unknown"


def transform_sets():

    source_path = TCGDEX_RAW_DIR / "set_details.json"

    sets = json.loads(
        source_path.read_text(encoding="utf-8")
    )

    series_lookup = {}
    set_records = []

    for s in sorted(sets, key=lambda x: x["id"]):

        set_id = s["id"]
        series_id = s["serie"]["id"]
        series_name = s["serie"]["name"]

        # Build the unique series dimension
        if series_id in series_lookup:
            if series_lookup[series_id] != series_name:
                raise ValueError(
                    f"Inconsistent series name: {series_id}"
                )

        series_lookup[series_id] = series_name

        # Validate and standardize release dates
        release_date = s.get("releaseDate")

        if release_date:
            release_date = date.fromisoformat(
                release_date
            ).isoformat()
        else:
            release_date = None

        # Extract nested card counts and legality
        card_count = s.get("cardCount") or {}
        legal = s.get("legal") or {}

        official_count = card_count.get("official")
        total_count = card_count.get("total")

        for count in [official_count, total_count]:
            if count is not None:
                if type(count) is not int or count < 0:
                    raise ValueError(
                        f"Invalid card count: {set_id}"
                    )

        record = {
            "set_id": set_id,
            "series_id": series_id,
            "set_name": s["name"],
            "release_date": release_date,
            "official_card_count": official_count,
            "total_card_count": total_count,
            "standard_legal": legal.get("standard"),
            "expanded_legal": legal.get("expanded"),
            "product_format": classify_product_format(
                series_id
            ),
        }

        set_records.append(record)

    # Generate series dimension records
    series_records = [
        {
            "series_id": series_id,
            "series_name": series_name,
        }
        for series_id, series_name
        in sorted(series_lookup.items())
    ]

    # Validate primary keys
    set_ids = {r["set_id"] for r in set_records}

    if len(set_ids) != len(set_records):
        raise ValueError("Duplicate expansion IDs")

    if len(set_records) != len(sets):
        raise ValueError("Expansion record count mismatch")

    # Validate series relationships
    series_ids = {
        r["series_id"] for r in series_records
    }

    orphan_sets = [
        r["set_id"]
        for r in set_records
        if r["series_id"] not in series_ids
    ]

    if orphan_sets:
        raise ValueError(
            f"Orphan expansions: {orphan_sets}"
        )

    # Identify count inconsistencies without
    # silently changing source values
    count_anomalies = [
        r["set_id"]
        for r in set_records
        if r["official_card_count"] is not None
        and r["total_card_count"] is not None
        and r["official_card_count"] > r["total_card_count"]
    ]

    format_counts = Counter(
        r["product_format"] for r in set_records
    )

    series_format_counts = Counter(
        classify_product_format(r["series_id"])
        for r in series_records
    )

    # Save transformed datasets
    print("\n" + "=" * 60)
    print("SERIES AND EXPANSION TRANSFORMATION")
    print("=" * 60)

    save_json("dim_series.json", series_records)
    save_json("dim_sets.json", set_records)

    # Sample expansion
    sample = next(
        r for r in set_records
        if r["set_id"] == "sv02"
    )

    print("\nSample transformed expansion:")

    print(
        json.dumps(
            sample,
            indent=2,
            ensure_ascii=False
        )
    )

    print("\n" + "=" * 60)
    print("TRANSFORMATION SUMMARY")
    print("=" * 60)

    print("Series records:", len(series_records))
    print("Expansion records:", len(set_records))
    print("Duplicate expansion IDs:", 0)
    print("Orphan expansions:", len(orphan_sets))

    print(
        "Missing release dates:",
        sum(
            r["release_date"] is None
            for r in set_records
        )
    )

    print(
        "Missing official card counts:",
        sum(
            r["official_card_count"] is None
            for r in set_records
        )
    )

    print(
        "Missing total card counts:",
        sum(
            r["total_card_count"] is None
            for r in set_records
        )
    )

    print(
        "Official count exceeds total:",
        len(count_anomalies)
    )

    if count_anomalies:
        print("Affected expansions:", count_anomalies)

    print("\nSeries by product format:")

    for name, count in sorted(
        series_format_counts.items()
    ):
        print(f"  {name}: {count}")

    print("\nExpansions by product format:")

    for name, count in sorted(format_counts.items()):
        print(f"  {name}: {count}")

    print("\nRelease date range:")

    dates = [
        r["release_date"]
        for r in set_records
        if r["release_date"] is not None
    ]

    if dates:
        print("Earliest:", min(dates))
        print("Latest:", max(dates))

    if count_anomalies or format_counts.get("Unknown", 0):
        print("STATUS: TRANSFORMATION COMPLETE - REVIEW REQUIRED")
    else:
        print("STATUS: TRANSFORMATION COMPLETE")


if __name__ == "__main__":
    transform_sets()
