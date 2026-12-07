"""
Verify PostgreSQL connectivity using centralized configuration.
"""

import psycopg

from src.config import DB_CONFIG


def main():
    if not DB_CONFIG["password"]:
        raise RuntimeError(
            "Database password is missing. Check your .env file."
        )

    try:
        with psycopg.connect(**DB_CONFIG) as connection:
            with connection.cursor() as cursor:
                cursor.execute("SELECT version();")
                version = cursor.fetchone()[0]

                print("Database connection successful!")
                print(f"PostgreSQL version: {version}")

    except psycopg.Error as error:
        print(f"Database connection failed: {error}")
        raise SystemExit(1) from None


if __name__ == "__main__":
    main()