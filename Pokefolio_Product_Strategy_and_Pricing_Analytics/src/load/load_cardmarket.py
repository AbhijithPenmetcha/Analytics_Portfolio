
import json
import time
from pathlib import Path

import psycopg
from psycopg.types.json import Jsonb

from src.config import DB_CONFIG


ROOT = Path(__file__).resolve().parents[2]
PROCESSED = ROOT / "data" / "processed"


def load_json(filename):
    with (PROCESSED / filename).open(
        encoding="utf-8"
    ) as file:
        return json.load(file)


def bulk_load(cursor, table, columns, records):
    column_list = ", ".join(columns)

    statement = (
        f"COPY public.{table} "
        f"({column_list}) FROM STDIN"
    )

    start = time.perf_counter()

    with cursor.copy(statement) as copy:
        for record in records:

            values = []

            for column in columns:
                value = record[column]

                if column == "variant_mappings":
                    value = Jsonb(value)

                values.append(value)

            copy.write_row(values)

    elapsed = time.perf_counter() - start

    print(
        f"Loaded {len(records):,} records into "
        f"{table} ({elapsed:.2f} seconds)"
    )


def main():

    start = time.perf_counter()

    # 1. Read transformed datasets.

    products = load_json(
        "dim_marketplace_products.json"
    )

    bridge = load_json(
        "bridge_card_marketplace.json"
    )

    prices = load_json(
        "fact_card_prices.json"
    )

    print("=" * 65)
    print("CARDMARKET POSTGRESQL DATA LOAD")
    print("=" * 65)

    print(f"Marketplace products: {len(products):,}")
    print(f"Card-product relationships: {len(bridge):,}")
    print(f"Pricing observations: {len(prices):,}")

    # 2. Confirm expected transformation counts.

    expected = {
        "dim_marketplace_products": 18398,
        "bridge_card_marketplace": 18398,
        "fact_card_prices": 190716,
    }

    datasets = {
        "dim_marketplace_products": products,
        "bridge_card_marketplace": bridge,
        "fact_card_prices": prices,
    }

    for table, records in datasets.items():
        if len(records) != expected[table]:
            raise ValueError(
                f"Unexpected source count for {table}: "
                f"{len(records):,}"
            )

    # 3. Connect to PostgreSQL.

    try:

        with psycopg.connect(**DB_CONFIG) as conn:

            with conn.cursor() as cursor:

                print("\nConnected to PostgreSQL.")

                # Prevent concurrent changes during loading.

                cursor.execute("""
                    LOCK TABLE
                        public.dim_marketplace_products,
                        public.bridge_card_marketplace,
                        public.fact_card_prices
                    IN SHARE ROW EXCLUSIVE MODE
                """)

                # 4. Prevent accidental duplicate loading.

                for table in expected:

                    cursor.execute(
                        f"SELECT COUNT(*) "
                        f"FROM public.{table}"
                    )

                    existing_count = cursor.fetchone()[0]

                    if existing_count != 0:
                        raise ValueError(
                            f"{table} already contains "
                            f"{existing_count:,} records. "
                            "Load cancelled to prevent duplicates."
                        )

                print("Target tables are empty.")
                print("\nStarting bulk load...\n")

                # 5. Load marketplace product dimension.

                bulk_load(
                    cursor,
                    "dim_marketplace_products",
                    [
                        "marketplace",
                        "marketplace_product_id",
                        "marketplace_product_name",
                        "marketplace_expansion_id",
                        "marketplace_metacard_id",
                    ],
                    products,
                )

                # 6. Load card-product relationships.

                bulk_load(
                    cursor,
                    "bridge_card_marketplace",
                    [
                        "card_id",
                        "marketplace",
                        "marketplace_product_id",
                        "variant_mappings",
                    ],
                    bridge,
                )

                # 7. Load pricing observations.

                bulk_load(
                    cursor,
                    "fact_card_prices",
                    [
                        "card_id",
                        "marketplace",
                        "marketplace_product_id",
                        "currency",
                        "variant",
                        "price_type",
                        "price_amount",
                        "source_updated_at",
                        "extracted_at",
                    ],
                    prices,
                )

                # 8. Reconcile loaded record counts.

                print("\nDatabase reconciliation:")

                for table, expected_count in expected.items():

                    cursor.execute(
                        f"SELECT COUNT(*) "
                        f"FROM public.{table}"
                    )

                    actual_count = cursor.fetchone()[0]

                    if actual_count != expected_count:
                        raise ValueError(
                            f"Count mismatch in {table}: "
                            f"expected {expected_count:,}, "
                            f"found {actual_count:,}"
                        )

                    print(
                        f"PASS | {table}: "
                        f"{actual_count:,} records"
                    )

                cursor.execute("""
                    SELECT COUNT(DISTINCT card_id)
                    FROM public.fact_card_prices
                """)

                priced_cards = cursor.fetchone()[0]

                if priced_cards != 17696:
                    raise ValueError(
                        f"Unexpected priced card count: "
                        f"{priced_cards:,}"
                    )

                print(
                    f"PASS | Distinct priced cards: "
                    f"{priced_cards:,}"
                )

                # 9. Refresh database planner statistics.

                for table in expected:
                    cursor.execute(
                        f"ANALYZE public.{table}"
                    )

        # Connection context commits on successful exit.

        print("\nTransaction committed successfully.")

    except Exception as error:

        print(f"\nLOAD FAILED: {error}")
        print("Transaction rolled back.")
        raise

    elapsed = time.perf_counter() - start

    print("\n" + "=" * 65)
    print("CARDMARKET DATA LOAD COMPLETE")
    print("=" * 65)

    print(
        f"Total new database records: "
        f"{sum(expected.values()):,}"
    )

    print(f"Total runtime: {elapsed:.2f} seconds")


if __name__ == "__main__":
    main()
