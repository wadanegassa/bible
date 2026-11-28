#!/usr/bin/env python3
"""Build compressed offline deep verse explanations, Church Fathers commentary,
verified Ethiopian/World Church doctrine & history datasets, and verse Strong's map.
"""

from __future__ import annotations

import collections
from concurrent.futures import ThreadPoolExecutor, as_completed
import gzip
import json
from pathlib import Path
import re
import tomllib
import urllib.error
import urllib.request

from scripts.doctrine_content import build_church_doctrine_history
from scripts.localized_books_data import BOOK_OVERVIEWS_66
from scripts.localized_study_extras import KEY_VERSE_NOTES, LOCALIZED_STRONGS_L10N

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "study"
SRC_CF = Path("/tmp/bible_study_sources/Commentaries-Database")
SRC_KJV_STRONGS = Path("/tmp/bible_study_sources/kjv_strongs")
CACHE_HELLOAO = Path("/tmp/bible_study_sources/helloao_cache")

# Exact 66-book Protestant canon USFM mapping matching catalog.json & app DB.
CANON_NAME_TO_USFM = {
    "Genesis": "GEN", "Exodus": "EXO", "Leviticus": "LEV", "Numbers": "NUM",
    "Deuteronomy": "DEU", "Joshua": "JOS", "Judges": "JDG", "Ruth": "RUT",
    "1 Samuel": "1SA", "2 Samuel": "2SA", "1 Kings": "1KI", "2 Kings": "2KI",
    "1 Chronicles": "1CH", "2 Chronicles": "2CH", "Ezra": "EZR",
    "Nehemiah": "NEH", "Esther": "EST", "Job": "JOB", "Psalms": "PSA",
    "Proverbs": "PRO", "Ecclesiastes": "ECC", "Song of Solomon": "SNG",
    "Isaiah": "ISA", "Jeremiah": "JER", "Lamentations": "LAM",
    "Ezekiel": "EZK", "Daniel": "DAN", "Hosea": "HOS", "Joel": "JOL",
    "Amos": "AMO", "Obadiah": "OBA", "Jonah": "JON", "Micah": "MIC",
    "Nahum": "NAM", "Habakkuk": "HAB", "Zephaniah": "ZEP", "Haggai": "HAG",
    "Zechariah": "ZEC", "Malachi": "MAL",
    "Matthew": "MAT", "Mark": "MRK", "Luke": "LUK", "John": "JHN",
    "Acts": "ACT", "Romans": "ROM", "1 Corinthians": "1CO",
    "2 Corinthians": "2CO", "Galatians": "GAL", "Ephesians": "EPH",
    "Philippians": "PHP", "Colossians": "COL", "1 Thessalonians": "1TH",
    "2 Thessalonians": "2TH", "1 Timothy": "1TI", "2 Timothy": "2TI",
    "Titus": "TIT", "Philemon": "PHM", "Hebrews": "HEB", "James": "JAS",
    "1 Peter": "1PE", "2 Peter": "2PE", "1 John": "1JN", "2 John": "2JN",
    "3 John": "3JN", "Jude": "JUD", "Revelation": "REV",
}

# Expanded respected historic Early Church Fathers, Christian Doctors, and Reformers.
# Excludes spurious ("Pseudo-*") and non-orthodox groups (e.g., Arius, Pelagius).
CURATED_FATHERS = {
    "Clement of Rome": 99,
    "Didache": 100,
    "Ignatius of Antioch": 107,
    "Polycarp of Smyrna": 155,
    "Justin Martyr": 165,
    "Theophilus of Antioch": 185,
    "Athenagoras of Athens": 190,
    "Irenaeus": 202,
    "Clement of Alexandria": 215,
    "Tertullian": 220,
    "Hippolytus of Rome": 235,
    "Origen of Alexandria": 254,
    "Cyprian": 258,
    "Methodius of Olympus": 311,
    "Eusebius of Caesarea": 339,
    "Aphrahat the Persian Sage": 345,
    "Hilary of Poitiers": 367,
    "Athanasius of Alexandria": 373,
    "Ephrem the Syrian": 373,
    "Basil of Caesarea": 379,
    "Cyril of Jerusalem": 386,
    "Gregory of Nazianzus": 390,
    "Gregory of Nyssa": 395,
    "Ambrose of Milan": 397,
    "Didymus the Blind": 398,
    "John Chrysostom": 407,
    "Jerome": 420,
    "Augustine of Hippo": 430,
    "John Cassian": 435,
    "Cyril of Alexandria": 444,
    "Maximus of Turin": 465,
    "Theodoret of Cyrus": 457,
    "Leo the Great": 461,
    "Fulgentius of Ruspe": 533,
    "Cassiodorus": 585,
    "Gregory the Dialogist": 604,
    "Maximus the Confessor": 662,
    "Isaac of Nineveh": 700,
    "Bede": 735,
    "John Damascene": 749,
    "Ishodad of Merv": 850,
    "Theophylact of Ohrid": 1107,
    "Bernard of Clairvaux": 1153,
    "Anselm of Canterbury": 1109,
    "Thomas Aquinas": 1274,
    "Martin Luther": 1546,
    "John Calvin": 1564,
}


def _clean(text: object) -> str:
    if text is None:
        return ""
    s = str(text)
    s = re.sub(r"\s+", " ", s).strip()
    return s


def _trim_sentence(text: str, max_len: int) -> str:
    if len(text) <= max_len:
        return text
    cut = text[: max_len - 1]
    for sep in (". ", "; ", "! ", "? "):
        idx = cut.rfind(sep)
        if idx >= max_len // 2:
            return cut[: idx + 1].strip()
    sp = cut.rfind(" ")
    return (cut[:sp] if sp > 0 else cut).rstrip() + "…"


def _fetch_json(url: str, cache_file: Path) -> dict | None:
    if cache_file.exists():
        return json.loads(cache_file.read_text(encoding="utf-8"))
    cache_file.parent.mkdir(parents=True, exist_ok=True)
    for attempt in range(3):
        try:
            req = urllib.request.Request(
                url,
                headers={"User-Agent": "HolyBibleLIQ-StudyBuilder/1.0"},
            )
            with urllib.request.urlopen(req, timeout=25) as resp:
                raw = resp.read().decode("utf-8")
            cache_file.write_text(raw, encoding="utf-8")
            return json.loads(raw)
        except urllib.error.HTTPError as exc:
            if exc.code == 404:
                return None
            if attempt == 2:
                print(f"WARN fetch failed {url}: {exc}")
        except Exception as exc:
            if attempt == 2:
                print(f"WARN fetch failed {url}: {exc}")
    return None


def _extract_helloao_text(items: list) -> str:
    parts: list[str] = []
    for item in items:
        if isinstance(item, str):
            parts.append(item)
        elif isinstance(item, dict) and "text" in item:
            parts.append(str(item["text"]))
    txt = _clean(" ".join(parts))
    # Strip inline lettered footnote references e.g. "(a)" or "[1]"
    txt = re.sub(r"\s*\([a-z0-9]{1,2}\)\s*", " ", txt)
    # Strip internal Tyndale cross-link artifacts like "(see study note on 2:4)"
    txt = re.sub(
        r"\(\s*see\s+(?:also\s+)?study\s+notes?\s+on\s+[^)]+\)",
        "",
        txt,
        flags=re.IGNORECASE,
    )
    txt = re.sub(r"\s+([.,;:])", r"\1", txt)
    return _clean(txt)


def _fetch_commentary_chapters(cid: str) -> list[tuple[str, int, dict]]:
    books_data = _fetch_json(
        f"https://bible.helloao.org/api/c/{cid}/books.json",
        CACHE_HELLOAO / cid / "books.json",
    )
    if not books_data:
        return []

    tasks: list[tuple[str, int]] = []
    for b in books_data.get("books", []):
        bid = b.get("id")
        if bid not in CANON_NAME_TO_USFM.values():
            continue
        count = int(b.get("numberOfChapters", 0))
        for ch in range(1, count + 1):
            tasks.append((bid, ch))

    results: list[tuple[str, int, dict]] = []

    def worker(bid: str, ch: int) -> tuple[str, int, dict] | None:
        d = _fetch_json(
            f"https://bible.helloao.org/api/c/{cid}/{bid}/{ch}.json",
            CACHE_HELLOAO / cid / bid / f"{ch}.json",
        )
        return (bid, ch, d) if d else None

    with ThreadPoolExecutor(max_workers=18) as pool:
        futures = [pool.submit(worker, bid, ch) for bid, ch in tasks]
        for fut in as_completed(futures):
            res = fut.result()
            if res is not None:
                results.append(res)

    return results


def _parse_tyndale_book_summary(raw_summary: str, raw_intro: str) -> dict[str, str]:
    """Extract Purpose, Author, Date, Setting & concise intro from Tyndale metadata."""
    out: dict[str, str] = {}
    blocks = [b.strip() for b in re.split(r"\n{2,}", raw_summary.strip()) if b.strip()]
    known_headers = {
        "Purpose": "p",
        "Author": "a",
        "Date": "d",
        "Setting": "st",
        "Special Features": "f",
    }
    i = 0
    while i < len(blocks):
        blk = blocks[i]
        if blk in known_headers and i + 1 < len(blocks):
            out[known_headers[blk]] = _clean(blocks[i + 1])
            i += 2
            continue
        i += 1

    clean_intro = _clean(raw_intro)
    if clean_intro:
        # Remove leading markdown-style title if repeated
        out["o"] = _trim_sentence(clean_intro, 1200)
    elif raw_summary.strip():
        out["o"] = _trim_sentence(_clean(raw_summary), 900)
    return out


def _build_book_intros() -> dict[str, dict[str, str]]:
    books_out: dict[str, dict[str, str]] = {}
    tyndale_books = _fetch_json(
        "https://bible.helloao.org/api/c/tyndale/books.json",
        CACHE_HELLOAO / "tyndale" / "books.json",
    )
    if tyndale_books:
        for bk in tyndale_books.get("books", []):
            bid = bk.get("id")
            if bid not in CANON_NAME_TO_USFM.values():
                continue
            parsed = _parse_tyndale_book_summary(
                str(bk.get("introductionSummary") or ""),
                str(bk.get("introduction") or ""),
            )
            if parsed:
                books_out[bid] = parsed

    # Ensure all 66 books have an overview even if Tyndale omits one book (e.g. Philemon/Jude/etc.)
    for fallback_cid in ("matthew-henry", "jamieson-fausset-brown"):
        fb_books = _fetch_json(
            f"https://bible.helloao.org/api/c/{fallback_cid}/books.json",
            CACHE_HELLOAO / fallback_cid / "books.json",
        )
        if not fb_books:
            continue
        for bk in fb_books.get("books", []):
            bid = bk.get("id")
            if bid in CANON_NAME_TO_USFM.values() and bid not in books_out:
                intro = _clean(bk.get("introduction") or bk.get("introductionSummary") or "")
                if intro:
                    books_out[bid] = {"o": _trim_sentence(intro, 1100)}

    # Attach verified localized summaries (am, om, ti, so) for all 66 canonical books.
    for bid, loc in BOOK_OVERVIEWS_66.items():
        author, th_am, th_om, th_ti, th_so = loc
        entry = books_out.setdefault(bid, {})
        entry.setdefault("a", author)
        entry["am"] = th_am
        entry["om"] = th_om
        entry["ti"] = th_ti
        entry["so"] = th_so
    return books_out


def build_verse_explanations() -> None:
    print("Loading 7 commentary streams (Tyndale, Matthew Henry, JFB, Calvin, Luther, Keil-Delitzsch, Gill)...")
    book_intros = _build_book_intros()
    tyndale_chapters = _fetch_commentary_chapters("tyndale")
    mh_chapters = _fetch_commentary_chapters("matthew-henry")
    jfb_chapters = _fetch_commentary_chapters("jamieson-fausset-brown")
    calvin_chapters = _fetch_commentary_chapters("john-calvin")
    luther_chapters = _fetch_commentary_chapters("luther")
    kd_chapters = _fetch_commentary_chapters("keil-delitzsch")
    gill_chapters = _fetch_commentary_chapters("john-gill")

    chapters_intro: dict[str, str] = {}
    verses: dict[str, dict[str, str]] = {}

    def ensure_verse(key: str) -> dict[str, str]:
        return verses.setdefault(key, {})

    def set_intro(bid: str, ch: int, text: str, max_len: int = 1600) -> None:
        if not text:
            return
        ck = f"{bid}.{ch}"
        if ck not in chapters_intro:
            chapters_intro[ck] = _trim_sentence(text, max_len)

    # 1. Tyndale Open Study Notes (Primary modern Evangelical notes)
    for bid, ch, payload in tyndale_chapters:
        ch_obj = payload.get("chapter", {})
        set_intro(bid, ch, _clean(ch_obj.get("introduction")))
        for item in ch_obj.get("content", []):
            if item.get("type") != "verse":
                continue
            v_num = item.get("number")
            txt = _extract_helloao_text(item.get("content", []))
            if not v_num or len(txt) < 12:
                continue
            rec = ensure_verse(f"{bid}.{ch}.{v_num}")
            rec["t"] = _trim_sentence(txt, 1500)
            rec["s"] = "Tyndale Study Notes"

    # 2. Matthew Henry Whole Bible Commentary (Devotional & Expository depth)
    for bid, ch, payload in mh_chapters:
        ch_obj = payload.get("chapter", {})
        set_intro(bid, ch, _clean(ch_obj.get("introduction")))
        for item in ch_obj.get("content", []):
            if item.get("type") != "verse":
                continue
            v_num = item.get("number")
            txt = _extract_helloao_text(item.get("content", []))
            if not v_num or len(txt) < 20:
                continue
            rec = ensure_verse(f"{bid}.{ch}.{v_num}")
            trimmed = _trim_sentence(txt, 1150)
            if "t" not in rec:
                rec["t"] = trimmed
                rec["s"] = "Matthew Henry Commentary"
            else:
                rec["mh"] = trimmed

    # 3. Jamieson-Fausset-Brown (Critical & Historical Commentary)
    for bid, ch, payload in jfb_chapters:
        ch_obj = payload.get("chapter", {})
        set_intro(bid, ch, _clean(ch_obj.get("introduction")))
        for item in ch_obj.get("content", []):
            if item.get("type") != "verse":
                continue
            v_num = item.get("number")
            txt = _extract_helloao_text(item.get("content", []))
            if not v_num or len(txt) < 18:
                continue
            rec = ensure_verse(f"{bid}.{ch}.{v_num}")
            trimmed = _trim_sentence(txt, 950)
            if "t" not in rec:
                rec["t"] = trimmed
                rec["s"] = "Jamieson-Fausset-Brown"
            else:
                rec["j"] = trimmed

    # 4. Reformation Voices: John Calvin & Martin Luther
    for ref_label, ch_list in [
        ("John Calvin Commentary", calvin_chapters),
        ("Martin Luther Commentary", luther_chapters),
    ]:
        for bid, ch, payload in ch_list:
            ch_obj = payload.get("chapter", {})
            for item in ch_obj.get("content", []):
                if item.get("type") != "verse":
                    continue
                v_num = item.get("number")
                txt = _extract_helloao_text(item.get("content", []))
                if not v_num or len(txt) < 25:
                    continue
                rec = ensure_verse(f"{bid}.{ch}.{v_num}")
                if "rf" not in rec:
                    rec["rf"] = _trim_sentence(txt, 1000)
                    rec["rfs"] = ref_label

    # 5. Deep Exegetical & Language Notes: Keil-Delitzsch (OT Hebrew) & John Gill
    for kd_label, ch_list in [
        ("Keil & Delitzsch OT Exegesis", kd_chapters),
        ("John Gill Exposition", gill_chapters),
    ]:
        for bid, ch, payload in ch_list:
            ch_obj = payload.get("chapter", {})
            set_intro(bid, ch, _clean(ch_obj.get("introduction")))
            for item in ch_obj.get("content", []):
                if item.get("type") != "verse":
                    continue
                v_num = item.get("number")
                txt = _extract_helloao_text(item.get("content", []))
                if not v_num or len(txt) < 25:
                    continue
                rec = ensure_verse(f"{bid}.{ch}.{v_num}")
                trimmed = _trim_sentence(txt, 950)
                if "t" not in rec:
                    rec["t"] = trimmed
                    rec["s"] = kd_label
                elif "kd" not in rec:
                    rec["kd"] = trimmed
                    rec["kds"] = kd_label

    # Remove empty placeholder records if any.
    verses = {k: v for k, v in verses.items() if "t" in v and len(v["t"]) > 10}

    bundle = {
        "b": book_intros,
        "ch": chapters_intro,
        "v": verses,
        "kv": KEY_VERSE_NOTES,
        "lx": LOCALIZED_STRONGS_L10N,
    }
    raw = json.dumps(bundle, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    out_path = OUT_DIR / "verse_explanations.json.gz"
    out_path.write_bytes(gzip.compress(raw, compresslevel=9))
    print(
        f"Deep Verse explanations: {len(verses)} verses, {len(chapters_intro)} chapter intros, "
        f"{len(book_intros)} books -> {out_path} ({out_path.stat().st_size / (1024 * 1024):.2f} MB)"
    )


def build_church_fathers() -> None:
    if not SRC_CF.exists():
        raise RuntimeError(f"Missing Church Fathers repo at {SRC_CF}")

    book_names_sorted = sorted(CANON_NAME_TO_USFM.keys(), key=len, reverse=True)
    book_pattern = re.compile(
        r"^(" + "|".join(re.escape(b) for b in book_names_sorted) + r")\s+(\d+)_(\d+)(?:-(.+))?\.toml$"
    )

    by_verse: dict[str, list[dict[str, object]]] = collections.defaultdict(list)
    total_files = 0

    for father_name, default_year in CURATED_FATHERS.items():
        f_dir = SRC_CF / father_name
        if not f_dir.is_dir():
            print(f"WARN father dir missing: {father_name}")
            continue

        meta_file = f_dir / "metadata.toml"
        meta_year = default_year
        if meta_file.exists():
            try:
                mdata = tomllib.loads(meta_file.read_text(encoding="utf-8"))
                if isinstance(mdata.get("default_year"), int):
                    meta_year = int(mdata["default_year"])
            except Exception:
                pass

        for toml_path in f_dir.glob("*.toml"):
            if toml_path.name == "metadata.toml":
                continue
            m = book_pattern.match(toml_path.name)
            if not m:
                continue
            book_name, ch_str, v_str, span_end = m.groups()
            usfm = CANON_NAME_TO_USFM[book_name]
            ch_num = int(ch_str)
            v_num = int(v_str)
            range_label = (
                f"{ch_num}:{v_num}-{span_end.replace('_', ':')}" if span_end else ""
            )

            try:
                parsed = tomllib.loads(toml_path.read_text(encoding="utf-8"))
            except Exception:
                continue

            total_files += 1
            for entry in parsed.get("commentary", []):
                quote = _clean(entry.get("quote"))
                if len(quote) < 25:
                    continue
                work = _clean(entry.get("source_title"))
                append_author = _clean(entry.get("append_to_author_name"))
                author_label = (
                    f"{father_name} {append_author}"
                    if append_author and not append_author[0].isdigit()
                    else father_name
                )
                year = entry.get("time")
                if not isinstance(year, int) or year == 9999:
                    year = meta_year

                key = f"{usfm}.{ch_num}.{v_num}"
                rec: dict[str, object] = {
                    "a": author_label,
                    "y": year,
                    "w": _trim_sentence(work, 95) if work else "Historical Commentary",
                    "q": _trim_sentence(quote, 780),
                }
                if range_label:
                    rec["r"] = range_label
                by_verse[key].append(rec)

    # Sort chronologically and pick up to 6 distinct Father voices per verse.
    trimmed_out: dict[str, list[dict[str, object]]] = {}
    for key in sorted(by_verse.keys()):
        items = by_verse[key]
        items.sort(key=lambda x: (int(x["y"]), str(x["a"])))
        seen: set[tuple[str, str]] = set()
        picked: list[dict[str, object]] = []
        for item in items:
            sig = (str(item["a"]), str(item["q"])[:60])
            if sig in seen:
                continue
            seen.add(sig)
            picked.append(item)
            if len(picked) >= 6:
                break
        if picked:
            trimmed_out[key] = picked

    raw = json.dumps(trimmed_out, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    out_path = OUT_DIR / "church_fathers.json.gz"
    out_path.write_bytes(gzip.compress(raw, compresslevel=9))
    print(
        f"Deep Church Fathers: {len(trimmed_out)} verses (from {total_files} files) -> "
        f"{out_path} ({out_path.stat().st_size / (1024 * 1024):.2f} MB)"
    )


def build_verse_strongs() -> None:
    if not SRC_KJV_STRONGS.exists():
        raise RuntimeError(f"Missing KJV Strongs JSON files at {SRC_KJV_STRONGS}")

    books_meta = json.loads((SRC_KJV_STRONGS / "books.json").read_text(encoding="utf-8"))
    alias_overrides = {
        "Song of Songs": "Song of Solomon",
    }
    verse_map: dict[str, list[list[str]]] = {}

    verse_entry_re = re.compile(r'"([A-Za-z0-9_]+)\|(\d+)\|(\d+)"\s*:\s*"((?:[^"\\]|\\.)*)"')
    token_re = re.compile(r"([^\s{}]+)\s*((?:\{[^\}]+\})+)")
    tag_re = re.compile(r"\{([HG]\d+)\}")

    for entry in books_meta.get("books", []):
        for bname, kjv_code in entry.items():
            canon = alias_overrides.get(bname, bname)
            usfm = CANON_NAME_TO_USFM.get(canon)
            if not usfm:
                raise RuntimeError(f"Unmapped book name in kjv_strongs: {bname}")
            raw_text = (SRC_KJV_STRONGS / f"{kjv_code}.json").read_text(encoding="utf-8")
            for vm in verse_entry_re.finditer(raw_text):
                v_code, ch_str, v_str, en_escaped = vm.groups()
                if v_code != kjv_code:
                    continue
                en_raw = bytes(en_escaped, "utf-8").decode("unicode_escape", errors="ignore")
                en_clean = re.sub(r"</?em>", "", en_raw)
                seen_ids: set[str] = set()
                pairs: list[list[str]] = []
                for m in token_re.finditer(en_clean):
                    word = m.group(1).strip(" ,.;:!?\"'()-")
                    ids = tag_re.findall(m.group(2))
                    for sid in ids:
                        if sid == "H853" or sid in seen_ids:
                            continue
                        seen_ids.add(sid)
                        pairs.append([word, sid])
                if pairs:
                    verse_map[f"{usfm}.{int(ch_str)}.{int(v_str)}"] = pairs

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    raw = json.dumps(verse_map, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    out_path = OUT_DIR / "verse_strongs.json.gz"
    out_path.write_bytes(gzip.compress(raw, compresslevel=9))
    print(
        f"Verse Strong's index: {len(verse_map)} verses -> "
        f"{out_path} ({out_path.stat().st_size / (1024 * 1024):.2f} MB)"
    )


if __name__ == "__main__":
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    build_church_doctrine_history()
    build_church_fathers()
    build_verse_explanations()
    build_verse_strongs()
