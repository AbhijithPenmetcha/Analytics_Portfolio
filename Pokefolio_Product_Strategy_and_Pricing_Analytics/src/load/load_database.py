
"""
Load validated relational datasets into PostgreSQL.

Project: Pokéfolio
Database: pokemon_tcg_intelligence

All insertions occur within a single transaction.
Existing populated tables are protected from accidental reloads.
"""

import json
import time

import psycopg

from psycopg import sql
from psycopg.types.json import Jsonb

from src.config import (
    DB_CONFIG,
    PROCESSED_DATA_DIR,
)


EXPECTED_COUNTS = {
    "dim_series": 21,
    "dim_sets": 221,
    "dim_cards": 23919,
    "dim_pokemon": 1025,
    "dim_types": 29,
    "bridge_pokemon_types": 1551,
    "bridge_card_types": 20461,
    "bridge_card_pokemon": 20286,
    "card_variants": 30957,
    "fact_card_prices": 0,
}


def load_json(filename):

    path = PROCESSED_DATA_DIR / filename

    return json.loads(
        path.read_text(encoding="utf-8")
    )


def section(title):

    print("\n" + "=" * 65)
    print(title)
    print("=" * 65)


def get_table_count(cursor, table):

    query = sql.SQL(
        "SELECT COUNT(*) FROM {}.{}"
    ).format(
        sql.Identifier("public"),
        sql.Identifier(table),
    )

    cursor.execute(query)

    return cursor.fetchone()[0]


def insert_records(cursor, table, records):
    """Insert records using parameterized SQL."""

    if not records:
        print(f"{table}: No records to insert")
        return

    columns = list(records[0].keys())

    if not all(
        set(record.keys()) == set(columns)
        for record in records
    ):
        raise ValueError(
            f"Inconsistent columns in {table}"
        )

    query = sql.SQL(
        "INSERT INTO {}.{} ({}) VALUES ({})"
    ).format(
        sql.Identifier("public"),
        sql.Identifier(table),
        sql.SQL(", ").join(
            sql.Identifier(column)
            for column in columns
        ),
        sql.SQL(", ").join(
            sql.Placeholder()
            for _ in columns
        ),
    )

    values = [
        tuple(record[column] for column in columns)
        for record in records
    ]

    cursor.executemany(query, values)

    print(
        f"Inserted {len(records):>8,} "
        f"records into {table}"
    )


def load_database():

    start_time = time.perf_counter()

    # ========================================================
    # 1. READ PROCESSED DATASETS
    # ========================================================

    section("1. READING PROCESSED DATASETS")

    series = load_json("dim_series.json")
    sets = load_json("dim_sets.json")
    cards = load_json("dim_cards.json")
    pokemon = load_json("dim_pokemon.json")

    game_types = load_json("game_types.json")
    tcg_types = load_json("tcg_types.json")

    all_types = game_types + tcg_types

    pokemon_types = load_json(
        "bridge_pokemon_types.json"
    )

    card_types = load_json(
        "bridge_card_types.json"
    )

    card_pokemon = load_json(
        "bridge_card_pokemon.json"
    )

    variants = load_json(
        "card_variants.json"
    )

    datasets = {
        "dim_series": series,
        "dim_sets": sets,
        "dim_cards": cards,
        "dim_pokemon": pokemon,
        "dim_types": all_types,
        "bridge_pokemon_types": pokemon_types,
        "bridge_card_types": card_types,
        "bridge_card_pokemon": card_pokemon,
        "card_variants": variants,
    }

    for table, records in datasets.items():

        expected = EXPECTED_COUNTS[table]

        if len(records) != expected:
            raise ValueError(
                f"Unexpected record count for {table}: "
                f"{len(records)} instead of {expected}"
            )

        print(f"{table:<28} {len(records):>8,}")

    # ========================================================
    # 2. CONNECT TO POSTGRESQL
    # ========================================================

    section("2. DATABASE CONNECTION")

    try:

        with psycopg.connect(**DB_CONFIG) as conn:

            with conn.cursor() as cursor:

                cursor.execute(
                    "SELECT current_database()"
                )

                database = cursor.fetchone()[0]

                print("Connected database:", database)

                if database != "pokemon_tcg_intelligence":
                    raise ValueError(
                        "Incorrect target database"
                    )

                # ============================================
                # 3. PRE-LOAD SAFETY CHECKS
                # ============================================

                section("3. PRE-LOAD SAFETY CHECKS")

                cursor.execute("""
                    SELECT table_name
                    FROM information_schema.tables
                    WHERE table_schema = 'public'
                      AND table_type = 'BASE TABLE'
                """)

                existing_tables = {
                    row[0]
                    for row in cursor.fetchall()
                }

                missing_tables = (
                    set(EXPECTED_COUNTS)
                    - existing_tables
                )

                if missing_tables:
                    raise ValueError(
                        f"Missing tables: {missing_tables}"
                    )

                # Prevent concurrent writes during loading
                for table in sorted(EXPECTED_COUNTS):

                    cursor.execute(
                        sql.SQL(
                            "LOCK TABLE {}.{} "
                            "IN SHARE ROW EXCLUSIVE MODE"
                        ).format(
                            sql.Identifier("public"),
                            sql.Identifier(table),
                        )
                    )

                for table in EXPECTED_COUNTS:

                    count = get_table_count(
                        cursor, table
                    )

                    print(
                        f"{table:<28} "
                        f"Existing rows: {count:,}"
                    )

                    if count != 0:
                        raise ValueError(
                            f"Table {table} is not empty. "
                            "Load aborted to protect "
                            "existing records."
                        )

                print("\nAll target tables are empty.")

                # ============================================
                # 4. LOAD DIMENSIONS
                # ============================================

                section("4. LOADING DIMENSION TABLES")

                insert_records(
                    cursor, "dim_series", series
                )

                insert_records(
                    cursor, "dim_pokemon", pokemon
                )

                insert_records(
                    cursor, "dim_types", all_types
                )

                insert_records(
                    cursor, "dim_sets", sets
                )

                insert_records(
                    cursor, "dim_cards", cards
                )

                # ============================================
                # 5. RESOLVE GENERATED TYPE IDENTIFIERS
                # ============================================

                section("5. RESOLVING TYPE IDENTIFIERS")

                cursor.execute("""
                    SELECT
                        type_id,
                        type_name,
                        type_system
                    FROM public.dim_types
                """)

                type_lookup = {
                    (name, system): type_id
                    for type_id, name, system
                    in cursor.fetchall()
                }

                if len(type_lookup) != 29:
                    raise ValueError(
                        "Unexpected type lookup size"
                    )

                print(
                    "Type identifiers resolved:",
                    len(type_lookup)
                )

                pokemon_type_rows = [
                    {
                        "pokemon_id": r["pokemon_id"],
                        "type_id": type_lookup[
                            (
                                r["type_name"],
                                r["type_system"],
                            )
                        ],
                        "type_slot": r["type_slot"],
                    }
                    for r in pokemon_types
                ]

                card_type_rows = [
                    {
                        "card_id": r["card_id"],
                        "type_id": type_lookup[
                            (
                                r["type_name"],
                                r["type_system"],
                            )
                        ],
                    }
                    for r in card_types
                ]

                # ============================================
                # 6. LOAD RELATIONSHIP TABLES
                # ============================================

                section("6. LOADING RELATIONSHIP TABLES")

                insert_records(
                    cursor,
                    "bridge_pokemon_types",
                    pokemon_type_rows,
                )

                insert_records(
                    cursor,
                    "bridge_card_types",
                    card_type_rows,
                )

                insert_records(
                    cursor,
                    "bridge_card_pokemon",
                    card_pokemon,
                )

                # ============================================
                # 7. LOAD CARD VARIANTS
                # ============================================

                section("7. LOADING CARD VARIANTS")

                variant_rows = [
                    {
                        **record,
                        "variant_attributes": Jsonb(
                            record["variant_attributes"]
                        ),
                    }
                    for record in variants
                ]

                insert_records(
                    cursor,
                    "card_variants",
                    variant_rows,
                )

                # ============================================
                # 8. VALIDATE BEFORE COMMIT
                # ============================================

                section("8. PRE-COMMIT VALIDATION")

                cursor.execute(
                    "SET CONSTRAINTS ALL IMMEDIATE"
                )

                total_rows = 0

                for table, expected in (
                    EXPECTED_COUNTS.items()
                ):

                    actual = get_table_count(
                        cursor, table
                    )

                    status = (
                        "PASS"
                        if actual == expected
                        else "FAIL"
                    )

                    print(
                        f"[{status}] "
                        f"{table:<28} "
                        f"{actual:>8,} / {expected:,}"
                    )

                    if actual != expected:
                        raise ValueError(
                            f"Row count mismatch: {table}"
                        )

                    total_rows += actual

                # Validate type-system assignments
                cursor.execute("""
                    SELECT COUNT(*)
                    FROM public.bridge_pokemon_types b
                    JOIN public.dim_types t
                        ON b.type_id = t.type_id
                    WHERE t.type_system <> 'Game'
                """)

                if cursor.fetchone()[0] != 0:
                    raise ValueError(
                        "Invalid Pokemon type assignments"
                    )

                cursor.execute("""
                    SELECT COUNT(*)
                    FROM public.bridge_card_types b
                    JOIN public.dim_types t
                        ON b.type_id = t.type_id
                    WHERE t.type_system <> 'TCG'
                """)

                if cursor.fetchone()[0] != 0:
                    raise ValueError(
                        "Invalid card type assignments"
                    )

                print(
                    "[PASS] Game and TCG type systems "
                    "correctly separated"
                )

                # Verify generated column
                cursor.execute("""
                    SELECT
                        pokemon_name,
                        base_stat_total
                    FROM public.dim_pokemon
                    WHERE pokemon_id = 959
                """)

                sample = cursor.fetchone()

                if sample != ("Tinkaton", 506):
                    raise ValueError(
                        f"Unexpected sample record: {sample}"
                    )

                print(
                    "[PASS] Tinkaton generated "
                    "Base Stat Total: 506"
                )

                if total_rows != sum(
                    EXPECTED_COUNTS.values()
                ):
                    raise ValueError(
                        "Total database row count mismatch"
                    )

                print(
                    "\nTotal validated records:",
                    f"{total_rows:,}"
                )

                print("Marketplace pricing: DEFERRED")

                # Commit only after all checks pass
                conn.commit()

    except Exception as exc:

        section("DATABASE LOAD FAILED")

        print(type(exc).__name__ + ":", exc)

        print(
            "The load transaction did not complete. "
            "Check the error before rerunning."
        )

        raise

    # ========================================================
    # 9. FINAL SUMMARY
    # ========================================================

    section("9. DATABASE LOAD SUMMARY")

    elapsed = time.perf_counter() - start_time

    print("Database: pokemon_tcg_intelligence")
    print("Tables populated: 9")
    print("Pricing tables deferred: 1")
    print("Total records loaded:", f"{total_rows:,}")
    print("Runtime:", f"{elapsed:.2f} seconds")
    print("Transaction: COMMITTED")
    print("STATUS: DATABASE LOAD COMPLETE")


if __name__ == "__main__":
    load_database()
