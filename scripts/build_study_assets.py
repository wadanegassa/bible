#!/usr/bin/env python3
"""Build compressed offline study assets: cross-references and Strong's dictionary."""

from __future__ import annotations

import collections
import gzip
import json
import re
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = Path("/tmp/bible_study_sources")
OUT_DIR = ROOT / "assets" / "study"

BOOK_MAP = {
    "Gen": "GEN", "Exod": "EXO", "Lev": "LEV", "Num": "NUM", "Deut": "DEU",
    "Josh": "JOS", "Judg": "JDG", "Ruth": "RUT", "1Sam": "1SA", "2Sam": "2SA",
    "1Kgs": "1KI", "2Kgs": "2KI", "1Chr": "1CH", "2Chr": "2CH", "Ezra": "EZR",
    "Neh": "NEH", "Esth": "EST", "Job": "JOB", "Ps": "PSA", "Prov": "PRO",
    "Eccl": "ECC", "Song": "SNG", "Isa": "ISA", "Jer": "JER", "Lam": "LAM",
    "Ezek": "EZK", "Dan": "DAN", "Hos": "HOS", "Joel": "JOL", "Amos": "AMO",
    "Obad": "OBA", "Jonah": "JON", "Mic": "MIC", "Nah": "NAM", "Hab": "HAB",
    "Zeph": "ZEP", "Hag": "HAG", "Zech": "ZEC", "Mal": "MAL",
    "Matt": "MAT", "Mark": "MRK", "Luke": "LUK", "John": "JHN", "Acts": "ACT",
    "Rom": "ROM", "1Cor": "1CO", "2Cor": "2CO", "Gal": "GAL", "Eph": "EPH",
    "Phil": "PHP", "Col": "COL", "1Thess": "1TH", "2Thess": "2TH", "1Tim": "1TI",
    "2Tim": "2TI", "Titus": "TIT", "Phlm": "PHM", "Heb": "HEB", "Jas": "JAS",
    "1Pet": "1PE", "2Pet": "2PE", "1John": "1JN", "2John": "2JN", "3John": "3JN",
    "Jude": "JUD", "Rev": "REV",
}


def conv_ref(raw: str) -> str:
    if "-" in raw:
        a, b = raw.split("-", 1)
        ba, ca, va = a.split(".")
        bb, cb, vb = b.split(".")
        ua, ub = BOOK_MAP[ba], BOOK_MAP[bb]
        if ua == ub and ca == cb:
            return f"{ua}.{ca}.{va}-{vb}"
        if ua == ub:
            return f"{ua}.{ca}.{va}-{cb}.{vb}"
        return f"{ua}.{ca}.{va}-{ub}.{cb}.{vb}"
    b, c, v = raw.split(".")
    return f"{BOOK_MAP[b]}.{c}.{v}"


def build_cross_references() -> None:
    forward: dict[str, dict[str, int]] = collections.defaultdict(dict)
    reverse: dict[str, dict[str, int]] = collections.defaultdict(dict)

    with zipfile.ZipFile(SRC / "cross-references.zip") as z:
        with z.open("cross_references.txt") as f:
            for raw in f:
                line = raw.decode("utf-8").strip()
                if not line or line.startswith("From") or line.startswith("#"):
                    continue
                parts = line.split("\t")
                if len(parts) < 3:
                    continue
                frm, to, votes = parts[0], parts[1], int(parts[2])
                if votes < 1:
                    continue
                f_id = conv_ref(frm)
                t_id = conv_ref(to)
                if f_id == t_id:
                    continue
                if votes > forward[f_id].get(t_id, 0):
                    forward[f_id][t_id] = votes
                # Only add reverse links for single-verse targets to keep accuracy exact.
                if "-" not in to:
                    if votes > reverse[t_id].get(f_id, 0):
                        reverse[t_id][f_id] = votes

    all_keys = set(forward.keys()) | set(reverse.keys())
    out: dict[str, list[str]] = {}
    for k in sorted(all_keys):
        merged = dict(reverse.get(k, {}))
        # Forward links take priority if same target exists.
        for ref, v in forward.get(k, {}).items():
            merged[ref] = max(merged.get(ref, 0), v)
        ranked = sorted(merged.items(), key=lambda x: (-x[1], x[0]))[:15]
        if ranked:
            out[k] = [ref for ref, _ in ranked]

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    raw_bytes = json.dumps(out, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    gz_path = OUT_DIR / "cross_references.json.gz"
    gz_path.write_bytes(gzip.compress(raw_bytes, compresslevel=9))
    print(f"Cross-references: {len(out)} verses -> {gz_path} ({gz_path.stat().st_size / 1024:.1f} KB)")


def _clean_text(value: object) -> str:
    if value is None:
        return ""
    s = str(value).strip()
    s = re.sub(r"\s+", " ", s)
    return s


def _sort_key(code: str) -> tuple[int, int]:
    prefix = 0 if code.startswith("H") else 1
    num_match = re.search(r"\d+", code)
    num = int(num_match.group(0)) if num_match else 0
    return (prefix, num)


def build_strongs_dictionary() -> None:
    entries: list[dict[str, str]] = []

    for filename, lang in [
        ("strongs-hebrew-dictionary.js", "hebrew"),
        ("strongs-greek-dictionary.js", "greek"),
    ]:
        txt = (SRC / filename).read_text(encoding="utf-8")
        match = re.search(r"\{.*\}", txt, re.S)
        if not match:
            raise RuntimeError(f"Could not find JSON object in {filename}")
        data = json.loads(match.group(0))
        for code, info in data.items():
            translit = _clean_text(info.get("xlit") or info.get("translit"))
            entries.append(
                {
                    "id": code,
                    "lang": lang,
                    "lemma": _clean_text(info.get("lemma")),
                    "translit": translit,
                    "pron": _clean_text(info.get("pron")),
                    "derivation": _clean_text(info.get("derivation")),
                    "def": _clean_text(info.get("strongs_def")),
                    "kjv": _clean_text(info.get("kjv_def")),
                }
            )

    entries.sort(key=lambda e: _sort_key(e["id"]))
    raw_bytes = json.dumps(entries, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    gz_path = OUT_DIR / "strongs_dictionary.json.gz"
    gz_path.write_bytes(gzip.compress(raw_bytes, compresslevel=9))
    print(f"Strong's Dictionary: {len(entries)} entries -> {gz_path} ({gz_path.stat().st_size / 1024:.1f} KB)")


if __name__ == "__main__":
    build_cross_references()
    build_strongs_dictionary()
