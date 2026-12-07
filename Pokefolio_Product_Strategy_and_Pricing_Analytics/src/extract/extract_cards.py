
import json
import subprocess
import time
from datetime import datetime, timezone

import tree_sitter_typescript
from tree_sitter import Language, Parser

from src.config import TCGDEX_RAW_DIR


SOURCE_DIR = TCGDEX_RAW_DIR / "source_database"
DATA_DIR = SOURCE_DIR / "data"

LANGUAGE = Language(
    tree_sitter_typescript.language_typescript()
)

parser = Parser(LANGUAGE)


def node_text(node):
    return node.text.decode("utf-8")


def walk(node):
    yield node

    for child in node.named_children:
        yield from walk(child)


def read_value(node):
    """Convert supported TypeScript literals to Python."""

    if node.type == "string":
        parts = node.named_children

        if not parts:
            return ""

        if all(
            part.type == "string_fragment"
            for part in parts
        ):
            return "".join(
                node_text(part) for part in parts
            )

        text = node_text(node)

        if text.startswith('"'):
            return json.loads(text)

        return (
            text[1:-1]
            .replace("\\'", "'")
            .replace('\\"', '"')
            .replace("\\n", "\n")
            .replace("\\\\", "\\")
        )

    if node.type == "number":
        value = node_text(node).replace("_", "")

        try:
            return int(value)
        except ValueError:
            return float(value)

    if node.type == "true":
        return True

    if node.type == "false":
        return False

    if node.type == "null":
        return None

    if node.type == "array":
        return [
            read_value(child)
            for child in node.named_children
            if child.type != "comment"
        ]

    if node.type == "object":
        result = {}

        for child in node.named_children:
            if child.type != "pair":
                continue

            key = child.child_by_field_name("key")
            value = child.child_by_field_name("value")

            if key is None or value is None:
                continue

            field = node_text(key).strip("\"'")

            # Exclude marketplace-related information.
            if field in {
                "thirdParty",
                "pricing",
                "prices",
                "tcgplayer",
                "cardmarket",
                "cardtrader",
            }:
                continue

            result[field] = read_value(value)

        return result

    # Unsupported expressions are not executed.
    return None


def find_object(path, variable_name):
    tree = parser.parse(path.read_bytes())

    if tree.root_node.has_error:
        raise ValueError("TypeScript syntax error")

    for node in walk(tree.root_node):
        if node.type != "variable_declarator":
            continue

        name = node.child_by_field_name("name")
        value = node.child_by_field_name("value")

        if (
            name is not None
            and value is not None
            and node_text(name) == variable_name
            and value.type == "object"
        ):
            return value

    return None


def english(value):
    if isinstance(value, dict):
        return value.get("en")

    if isinstance(value, str):
        return value

    return None


def extract_cards():
    start_time = time.perf_counter()

    records = []
    failures = []
    skipped_no_english = 0
    skipped_non_card = 0

    set_lookup = {}

    files = sorted(DATA_DIR.rglob("*.ts"))

    print("=" * 60)
    print("TCG CARD METADATA EXTRACTION")
    print("=" * 60)
    print(f"Source files: {len(files):,}")
    print("Source: TCGdex Git repository")
    print("Marketplace pricing: Excluded")
    print("=" * 60)


    # Build expansion mapping from verified API metadata.
    with (TCGDEX_RAW_DIR / "set_details.json").open(
        "r", encoding="utf-8"
    ) as file:
        expansions = json.load(file)

    for expansion in expansions:
        series_name = expansion["serie"]["name"]
        set_name = expansion["name"]

        key = (
            series_name.strip().casefold(),
            set_name.strip().casefold(),
        )

        set_lookup[key] = expansion["id"]

    print(f"Expansion definitions: {len(set_lookup):,}")


    # Extract individual card definitions.
    for index, path in enumerate(files, start=1):
        try:
            node = find_object(path, "card")

            if node is None:
                skipped_non_card += 1
                continue

            card = read_value(node)

            name = english(card.get("name"))

            if not name:
                skipped_no_english += 1
                continue

            
            relative_parts = path.relative_to(DATA_DIR).parts

            if len(relative_parts) != 3:
                raise ValueError("Unexpected card directory structure")

            series_name = relative_parts[0]
            set_name = relative_parts[1]

            key = (
                series_name.strip().casefold(),
                set_name.strip().casefold(),
            )

            set_id = set_lookup.get(key)

            if not set_id:
                raise ValueError("Expansion ID not resolved")

            local_id = path.stem

            record = {
                "id": f"{set_id}-{local_id}",
                "localId": local_id,
                "setId": set_id,
                "name": name,
                "category": card.get("category"),
                "rarity": card.get("rarity"),
                "illustrator": card.get("illustrator"),
                "dexId": card.get("dexId"),
                "hp": card.get("hp"),
                "types": card.get("types"),
                "stage": card.get("stage"),
                "evolveFrom": english(
                    card.get("evolveFrom")
                ),
                "retreat": card.get("retreat"),
                "regulationMark": card.get(
                    "regulationMark"
                ),
                "variants": card.get("variants"),
                "source_file": path.relative_to(
                    DATA_DIR
                ).as_posix(),
            }

            records.append(record)

        except Exception as error:
            failures.append({
                "file": str(path.relative_to(DATA_DIR)),
                "error": str(error),
            })

        finally:
            if index % 2000 == 0 or index == len(files):
                print(
                    f"Files processed: {index:,}/{len(files):,}"
                    f" | Cards: {len(records):,}"
                    f" | Failures: {len(failures):,}",
                    flush=True,
                )

    commit = subprocess.check_output(
        ["git", "-C", str(SOURCE_DIR), "rev-parse", "HEAD"],
        text=True,
    ).strip()

    elapsed = time.perf_counter() - start_time

    unique_ids = len({
        record["id"] for record in records
    })

    summary = {
        "source": "TCGdex Git repository",
        "source_commit": commit,
        "extracted_at_utc": datetime.now(
            timezone.utc
        ).isoformat(),
        "source_files": len(files),
        "expansion_definitions": len(set_lookup),
        "cards_extracted": len(records),
        "unique_card_ids": unique_ids,
        "duplicate_ids": len(records) - unique_ids,
        "skipped_non_card": skipped_non_card,
        "skipped_no_english": skipped_no_english,
        "failed_count": len(failures),
        "runtime_seconds": round(elapsed, 2),
        "failures": failures,
    }

    outputs = {
        "card_details.json": records,
        "card_extraction_summary.json": summary,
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
    print(f"Source files: {len(files):,}")
    print(f"Cards extracted: {len(records):,}")
    print(f"Unique card IDs: {unique_ids:,}")
    print(f"Duplicate IDs: {len(records) - unique_ids:,}")
    print(f"Non-card files: {skipped_non_card:,}")
    print(f"No English name: {skipped_no_english:,}")
    print(f"Failures: {len(failures):,}")
    print(f"Runtime: {elapsed:.2f} seconds")
    print(f"Output directory: {TCGDEX_RAW_DIR}")

    if failures or len(records) != unique_ids:
        print("STATUS: REVIEW REQUIRED")
    else:
        print("STATUS: EXTRACTION COMPLETE")

    print("=" * 60)


if __name__ == "__main__":
    extract_cards()
