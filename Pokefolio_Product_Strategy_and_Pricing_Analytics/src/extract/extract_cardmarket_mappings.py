
import json
from pathlib import Path
from collections import Counter

from tree_sitter import Language, Parser
import tree_sitter_typescript


PROJECT_ROOT = Path(__file__).resolve().parents[2]

TCGDEX_DIR = PROJECT_ROOT / "data" / "raw" / "tcgdex"
SOURCE_DIR = TCGDEX_DIR / "source_database"
CARDMARKET_DIR = PROJECT_ROOT / "data" / "raw" / "cardmarket"

OUTPUT_DIR = PROJECT_ROOT / "data" / "processed"

LANGUAGE = Language(tree_sitter_typescript.language_typescript())
parser = Parser(LANGUAGE)


def node_text(node):
    return node.text.decode("utf-8")


def walk(node):
    yield node

    for child in node.named_children:
        yield from walk(child)


def get_property(node, property_name):
    if node is None or node.type != "object":
        return None

    for child in node.named_children:
        if child.type != "pair":
            continue

        key = child.child_by_field_name("key")
        value = child.child_by_field_name("value")

        if key is not None:
            name = node_text(key).strip("'\"")

            if name == property_name:
                return value

    return None


def read_value(node):
    if node is None:
        return None

    if node.type == "string":
        return node_text(node)[1:-1]

    if node.type == "number":
        return int(node_text(node))

    if node.type == "array":
        return [read_value(child) for child in node.named_children]

    if node.type == "true":
        return True

    if node.type == "false":
        return False

    return node_text(node)


def find_card_object(tree):
    for node in walk(tree.root_node):
        if node.type != "variable_declarator":
            continue

        name = node.child_by_field_name("name")
        value = node.child_by_field_name("value")

        if (
            name is not None
            and node_text(name) == "card"
            and value is not None
            and value.type == "object"
        ):
            return value

    return None


def extract_marketplace_id(node):
    third_party = get_property(node, "thirdParty")
    marketplace = get_property(third_party, "cardmarket")

    value = read_value(marketplace)

    if isinstance(value, int) and value > 0:
        return value

    return None


def resolve_source_path(source_file):
    path = Path(source_file)

    candidates = [
        path,
        PROJECT_ROOT / path,
        SOURCE_DIR / path,
        SOURCE_DIR / "data" / path,
    ]

    for candidate in candidates:
        if candidate.is_file():
            return candidate

    return None


def main():
    with (TCGDEX_DIR / "card_details.json").open(
        encoding="utf-8"
    ) as file:
        cards = json.load(file)

    if isinstance(cards, dict):
        cards = cards["cards"]

    mappings = []
    failures = []
    mapped_cards = set()
    mapping_levels = Counter()

    print(f"Cards to inspect: {len(cards):,}")

    for index, card in enumerate(cards, start=1):
        card_id = card["id"]
        source_file = card.get("source_file")

        try:
            if not source_file:
                raise ValueError("Missing source_file")

            path = resolve_source_path(source_file)

            if path is None:
                raise FileNotFoundError(source_file)

            tree = parser.parse(path.read_bytes())
            card_object = find_card_object(tree)

            if card_object is None:
                raise ValueError("Card object not found")

            # Card-level marketplace identifier, if available.
            product_id = extract_marketplace_id(card_object)

            if product_id is not None:
                mappings.append({
                    "card_id": card_id,
                    "cardmarket_product_id": product_id,
                    "mapping_level": "card",
                    "variant_type": None,
                    "foil": None,
                    "stamp": None,
                })

                mapped_cards.add(card_id)
                mapping_levels["card"] += 1

            # Variant-level marketplace identifiers.
            variants = get_property(card_object, "variants")

            if variants is not None and variants.type == "array":
                for variant in variants.named_children:
                    if variant.type != "object":
                        continue

                    product_id = extract_marketplace_id(variant)

                    if product_id is None:
                        continue

                    mappings.append({
                        "card_id": card_id,
                        "cardmarket_product_id": product_id,
                        "mapping_level": "variant",
                        "variant_type": read_value(
                            get_property(variant, "type")
                        ),
                        "foil": read_value(
                            get_property(variant, "foil")
                        ),
                        "stamp": read_value(
                            get_property(variant, "stamp")
                        ),
                    })

                    mapped_cards.add(card_id)
                    mapping_levels["variant"] += 1

        except Exception as error:
            failures.append({
                "card_id": card_id,
                "source_file": source_file,
                "error": str(error),
            })

        if index % 5000 == 0:
            print(f"Processed {index:,}/{len(cards):,} cards")

    # Remove identical mapping records.
    unique_mappings = {
        json.dumps(row, sort_keys=True): row
        for row in mappings
    }

    mappings = list(unique_mappings.values())

    unique_products = {
        row["cardmarket_product_id"]
        for row in mappings
    }

    unique_card_product_pairs = {
        (row["card_id"], row["cardmarket_product_id"])
        for row in mappings
    }

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    output_path = OUTPUT_DIR / "cardmarket_mappings.json"

    with output_path.open("w", encoding="utf-8") as file:
        json.dump(mappings, file, indent=2, ensure_ascii=False)

    failure_path = OUTPUT_DIR / "cardmarket_mapping_failures.json"

    with failure_path.open("w", encoding="utf-8") as file:
        json.dump(failures, file, indent=2, ensure_ascii=False)

    print("\n" + "=" * 65)
    print("CARDMARKET MAPPING EXTRACTION SUMMARY")
    print("=" * 65)

    print(f"Total TCGdex cards: {len(cards):,}")
    print(f"Cards with marketplace IDs: {len(mapped_cards):,}")
    print(f"Cards without marketplace IDs: "
          f"{len(cards) - len(mapped_cards):,}")

    print(f"Overall mapping coverage: "
          f"{len(mapped_cards) / len(cards) * 100:.2f}%")

    print(f"Unique mapping records: {len(mappings):,}")
    print(f"Unique Cardmarket product IDs: {len(unique_products):,}")
    print(f"Unique card-product pairs: {len(unique_card_product_pairs):,}")
    print(f"Card-level references before deduplication: "
          f"{mapping_levels['card']:,}")
    print(f"Variant-level references before deduplication: "
          f"{mapping_levels['variant']:,}")
    print(f"Processing failures: {len(failures):,}")

    print("\nSample mappings:")

    for row in mappings[:5]:
        print(json.dumps(row, ensure_ascii=False))

    print("\nBulbasaur 151 example:")

    for row in mappings:
        if row["cardmarket_product_id"] in {
            733596, 720365, 794908
        }:
            print(json.dumps(row, ensure_ascii=False))

    if failures:
        print("\nFirst five failures:")

        for failure in failures[:5]:
            print(failure)

    print(f"\nMappings saved to: {output_path}")
    print(f"Failures saved to: {failure_path}")


if __name__ == "__main__":
    main()
