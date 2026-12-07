
import hashlib
import json
import time

import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

from src.config import (
    CACHE_DIR,
    MAX_RETRIES,
    REQUEST_DELAY,
    REQUEST_TIMEOUT,
    RETRY_BACKOFF_FACTOR,
    RETRY_STATUS_CODES,
)


class APIClient:
    """Reusable HTTP client with retries and local caching."""

    def __init__(self, base_url, cache_namespace):
        self.base_url = base_url.rstrip("/")
        self.cache_dir = CACHE_DIR / cache_namespace
        self.cache_dir.mkdir(parents=True, exist_ok=True)

        self.session = requests.Session()

        retry_strategy = Retry(
            total=MAX_RETRIES,
            backoff_factor=RETRY_BACKOFF_FACTOR,
            status_forcelist=RETRY_STATUS_CODES,
            allowed_methods=["GET"],
            respect_retry_after_header=True,
        )

        adapter = HTTPAdapter(max_retries=retry_strategy)

        self.session.mount("https://", adapter)
        self.session.mount("http://", adapter)

        self.session.headers.update(
            {"Accept": "application/json"}
        )

    def get(self, endpoint, use_cache=True):
        """Retrieve JSON from an endpoint or local cache."""

        url = f"{self.base_url}/{endpoint.lstrip('/')}"

        cache_key = hashlib.sha256(
            url.encode("utf-8")
        ).hexdigest()

        cache_file = self.cache_dir / f"{cache_key}.json"

        if use_cache and cache_file.exists():
            try:
                with cache_file.open(
                    "r", encoding="utf-8"
                ) as file:
                    return json.load(file)

            except (json.JSONDecodeError, OSError):
                pass

        time.sleep(REQUEST_DELAY)

        response = self.session.get(
            url,
            timeout=REQUEST_TIMEOUT,
        )

        response.raise_for_status()

        data = response.json()

        if use_cache:
            temp_file = cache_file.with_suffix(".tmp")

            with temp_file.open(
                "w", encoding="utf-8"
            ) as file:
                json.dump(data, file, ensure_ascii=False)

            temp_file.replace(cache_file)

        return data

    def close(self):
        """Close the HTTP session."""
        self.session.close()
