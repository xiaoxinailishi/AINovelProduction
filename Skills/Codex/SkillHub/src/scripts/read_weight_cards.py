"""Read-only discovery/full-card reader; no ranking, selection, or writes."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path


def load_pack(path: Path) -> tuple[dict, list[dict]]:
    raw = path.read_bytes()
    records = [json.loads(line) for line in raw.decode("utf-8-sig").splitlines() if line.strip()]
    cards = []
    manifests = set()
    ids = set()
    for record in records:
        if not isinstance(record, dict):
            raise ValueError("Expected object record")
        if "features" in record:
            entries = record["features"]
            if not isinstance(entries, list):
                raise ValueError("features must be a list")
            if record.get("source_manifest_sha256"):
                manifests.add(record["source_manifest_sha256"])
        elif "id" in record:
            entries = [record]
        else:
            raise ValueError("Unrecognized pack shape")
        for card in entries:
            required = {"id", "version", "library", "applicability", "actions", "relations"}
            if not isinstance(card, dict) or not required.issubset(card):
                raise ValueError("Incomplete full card; do not infer missing fields")
            if card["id"] in ids:
                raise ValueError("Duplicate card ID: " + card["id"])
            ids.add(card["id"])
            cards.append(card)
    if not cards:
        raise ValueError("Empty card pack")
    return {"pack_sha256": hashlib.sha256(raw).hexdigest().upper(),
            "source_manifest_sha256": sorted(manifests)}, cards


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pack", type=Path, default=Path(__file__).resolve().parents[1] / "references/rulelibrary/weights/compiled/product-pack.jsonl")
    commands = parser.add_subparsers(dest="command", required=True)
    listing = commands.add_parser("list", help="Metadata discovery only, not adoption")
    listing.add_argument("--stage")
    listing.add_argument("--library", choices=("design", "drafting", "audit"))
    commands.add_parser("show", help="One complete card, not a summary").add_argument("id")
    args = parser.parse_args()
    provenance, cards = load_pack(args.pack)
    if args.command == "show":
        matches = [card for card in cards if card["id"] == args.id]
        if len(matches) != 1:
            parser.error("Unknown card ID: " + args.id)
        result = {**provenance, "read_depth": "full_card", "card": matches[0]}
    else:
        result = {**provenance, "read_depth": "metadata_only", "candidates": [
            {key: card.get(key) for key in ("id", "title", "version", "library", "applicability")}
            for card in cards
            if (not args.library or card["library"] == args.library)
            and (not args.stage or args.stage in card["applicability"].get("stages", []))
        ]}
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
