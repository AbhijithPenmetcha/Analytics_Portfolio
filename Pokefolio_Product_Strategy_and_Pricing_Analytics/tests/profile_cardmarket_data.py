
import json
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = PROJECT_ROOT / "data" / "raw" / "cardmarket"

FILES = [
    "products_singles_6.json",
    "price_guide_6.json",
]


def profile_file(filename):
    path = DATA_DIR / filename

    print("\n" + "=" * 70)
    print(f"FILE: {filename}")
    print("=" * 70)

    print(f"File size: {path.stat().st_size / (1024 ** 2):.2f} MB")

    with path.open("r", encoding="utf-8-sig") as file:
        data = json.load(file)

    print(f"Root data type: {type(data).__name__}")

    if isinstance(data, dict):
        print(f"Top-level keys: {list(data.keys())}")

        for key, value in data.items():
            if isinstance(value, list):
                print(f"\nDataset: {key}")
                print(f"Total records: {len(value):,}")

                if value:
                    if isinstance(value[0], dict):
                        print(f"Record fields: {list(value[0].keys())}")

                    print("\nSample records:")
                    print(json.dumps(
                        value[:3],
                        indent=2,
                        ensure_ascii=False
                    ))

            elif isinstance(value, dict):
                print(f"{key}: Dictionary with {len(value)} keys")

            else:
                print(f"{key}: {value}")

    elif isinstance(data, list):
        print(f"Total records: {len(data):,}")

        if data:
            if isinstance(data[0], dict):
                print(f"Record fields: {list(data[0].keys())}")

            print("\nSample records:")
            print(json.dumps(
                data[:3],
                indent=2,
                ensure_ascii=False
            ))


if __name__ == "__main__":
    for filename in FILES:
        profile_file(filename)

    print("\nCardmarket data profiling complete.")
