
import json
import time
from datetime import datetime, timezone

from src.config import TCGDEX_BASE_URL, TCGDEX_RAW_DIR
from src.utils.api_client import APIClient


def extract_sets():
    """Extract English TCG expansion metadata."""

    start_time = time.perf_counter()

    TCGDEX_RAW_DIR.mkdir(parents=True, exist_ok=True)

    client = APIClient(TCGDEX_BASE_URL, "tcgdex")

    set_records = []
    failures = []

    try:
        catalogue = client.get("sets")
        total = len(catalogue)

        print("=" * 60)
        print("TCG EXPANSION EXTRACTION")
        print("=" * 60)
        print(f"Target expansions: {total:,}")
        print("Source: TCGdex")
        print("Language: English")
        print("=" * 60)

        for index, item in enumerate(catalogue, start=1):
            set_id = item["id"]

            try:
                expansion = client.get(f"sets/{set_id}")

                if expansion["id"] != set_id:
                    raise ValueError("Expansion ID mismatch")

                set_records.append(expansion)

            except Exception as error:
                failures.append(
                    {
                        "set_id": set_id,
                        "error": str(error),
                    }
                )

                print(f"FAILED: {set_id} - {error}")

            if index % 25 == 0 or index == total:
                print(
                    f"Progress: {index}/{total} "
                    f"({index / total:.1%}) | "
                    f"Successful: {len(set_records)} | "
                    f"Failed: {len(failures)}",
                    flush=True,
                )

    finally:
        client.close()

    elapsed = time.perf_counter() - start_time

    summary = {
        "source": "TCGdex",
        "language": "en",
        "extraction_completed_at_utc": datetime.now(
            timezone.utc
        ).isoformat(),
        "expected_sets": total,
        "sets_extracted": len(set_records),
        "failed_count": len(failures),
        "runtime_seconds": round(elapsed, 2),
        "failures": failures,
    }

    outputs = {
        "set_catalogue.json": catalogue,
        "set_details.json": set_records,
        "set_extraction_summary.json": summary,
    }

    for filename, data in outputs.items():
        output_path = TCGDEX_RAW_DIR / filename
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
    print(f"Expected expansions: {total}")
    print(f"Expansions extracted: {len(set_records)}")
    print(f"Failed: {len(failures)}")
    print(f"Runtime: {elapsed / 60:.2f} minutes")
    print(f"Output directory: {TCGDEX_RAW_DIR}")

    if failures:
        print("STATUS: INCOMPLETE")
    else:
        print("STATUS: SUCCESS")

    print("=" * 60)

    return not failures


if __name__ == "__main__":
    raise SystemExit(0 if extract_sets() else 1)
