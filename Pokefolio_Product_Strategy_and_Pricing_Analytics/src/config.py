"""
Central configuration for the Pokemon TCG Intelligence project.

Manages project paths, API settings, database credentials,
extraction parameters, and data governance controls.
"""

import os
from pathlib import Path

from dotenv import load_dotenv


# ============================================================
# 1. PROJECT PATHS
# ============================================================

PROJECT_ROOT = Path(__file__).resolve().parents[1]

DATA_DIR = PROJECT_ROOT / "data"
RAW_DATA_DIR = DATA_DIR / "raw"
PROCESSED_DATA_DIR = DATA_DIR / "processed"
CACHE_DIR = DATA_DIR / "cache"

POKEAPI_RAW_DIR = RAW_DATA_DIR / "pokeapi"
TCGDEX_RAW_DIR = RAW_DATA_DIR / "tcgdex"

LOG_DIR = PROJECT_ROOT / "logs"
SQL_DIR = PROJECT_ROOT / "sql"


# ============================================================
# 2. ENVIRONMENT VARIABLES
# ============================================================

load_dotenv(PROJECT_ROOT / ".env")


# ============================================================
# 3. DATABASE CONFIGURATION
# ============================================================

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "port": int(os.getenv("DB_PORT", "5432")),
    "dbname": os.getenv("DB_NAME", "postgres"),
    "user": os.getenv("DB_USER", "postgres"),
    "password": os.getenv("DB_PASSWORD"),
}


# ============================================================
# 4. API CONFIGURATION
# ============================================================

POKEAPI_BASE_URL = "https://pokeapi.co/api/v2"
TCGDEX_BASE_URL = "https://api.tcgdex.net/v2/en"

REQUEST_TIMEOUT = 30
MAX_RETRIES = 3
RETRY_BACKOFF_FACTOR = 1.0
REQUEST_DELAY = 0.5

RETRY_STATUS_CODES = (429, 500, 502, 503, 504)


# ============================================================
# 5. EXTRACTION CONFIGURATION
# ============================================================

POKEMON_MIN_ID = 1
POKEMON_MAX_ID = 1025

PROGRESS_INTERVAL = 50
RANDOM_SEED = 42


# ============================================================
# 6. DATA GOVERNANCE
# ============================================================

ENABLE_PRICING_EXTRACTION = (
    os.getenv("ENABLE_PRICING_EXTRACTION", "false")
    .strip()
    .lower()
    == "true"
)