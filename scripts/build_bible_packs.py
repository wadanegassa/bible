#!/usr/bin/env python3
"""Convert verified Bible sources into unified JSON packs for the Flutter app."""

from __future__ import annotations

import copy
import gzip
import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = Path("/tmp/bible_sources")
ETH = SRC / "ethiopia_usfx"
OUT_BUNDLED = ROOT / "assets" / "bible" / "bundled"
OUT_OPTIONAL = ROOT / "assets" / "bible" / "optional"
OUT_CATALOG = ROOT / "assets" / "bible" / "catalog.json"

CANON = [
    ("GEN", "Genesis", "old"),
    ("EXO", "Exodus", "old"),
    ("LEV", "Leviticus", "old"),
    ("NUM", "Numbers", "old"),
    ("DEU", "Deuteronomy", "old"),
    ("JOS", "Joshua", "old"),
    ("JDG", "Judges", "old"),
    ("RUT", "Ruth", "old"),
    ("1SA", "1 Samuel", "old"),
    ("2SA", "2 Samuel", "old"),
    ("1KI", "1 Kings", "old"),
    ("2KI", "2 Kings", "old"),
    ("1CH", "1 Chronicles", "old"),
    ("2CH", "2 Chronicles", "old"),
    ("EZR", "Ezra", "old"),
    ("NEH", "Nehemiah", "old"),
    ("EST", "Esther", "old"),
    ("JOB", "Job", "old"),
    ("PSA", "Psalms", "old"),
    ("PRO", "Proverbs", "old"),
    ("ECC", "Ecclesiastes", "old"),
    ("SNG", "Song of Solomon", "old"),
    ("ISA", "Isaiah", "old"),
    ("JER", "Jeremiah", "old"),
    ("LAM", "Lamentations", "old"),
    ("EZK", "Ezekiel", "old"),
    ("DAN", "Daniel", "old"),
    ("HOS", "Hosea", "old"),
    ("JOL", "Joel", "old"),
    ("AMO", "Amos", "old"),
    ("OBA", "Obadiah", "old"),
    ("JON", "Jonah", "old"),
    ("MIC", "Micah", "old"),
    ("NAM", "Nahum", "old"),
    ("HAB", "Habakkuk", "old"),
    ("ZEP", "Zephaniah", "old"),
    ("HAG", "Haggai", "old"),
    ("ZEC", "Zechariah", "old"),
    ("MAL", "Malachi", "old"),
    # Deuterocanonical / Apocrypha (Septuagint, Vulgate, Orthodox canons)
    ("TOB", "Tobit", "deutero"),
    ("JDT", "Judith", "deutero"),
    ("ESG", "Greek Esther", "deutero"),
    ("WIS", "Wisdom", "deutero"),
    ("SIR", "Sirach", "deutero"),
    ("BAR", "Baruch", "deutero"),
    ("LJE", "Letter of Jeremiah", "deutero"),
    ("S3Y", "Prayer of Azariah", "deutero"),
    ("SUS", "Susanna", "deutero"),
    ("BEL", "Bel and the Dragon", "deutero"),
    ("1MA", "1 Maccabees", "deutero"),
    ("2MA", "2 Maccabees", "deutero"),
    ("3MA", "3 Maccabees", "deutero"),
    ("4MA", "4 Maccabees", "deutero"),
    ("1ES", "1 Esdras", "deutero"),
    ("2ES", "2 Esdras", "deutero"),
    ("MAN", "Prayer of Manasseh", "deutero"),
    ("DAG", "Daniel (Greek)", "deutero"),
    ("PS2", "Psalm 151", "deutero"),
    ("ODA", "Odes", "deutero"),
    ("MAT", "Matthew", "new"),
    ("MRK", "Mark", "new"),
    ("LUK", "Luke", "new"),
    ("JHN", "John", "new"),
    ("ACT", "Acts", "new"),
    ("ROM", "Romans", "new"),
    ("1CO", "1 Corinthians", "new"),
    ("2CO", "2 Corinthians", "new"),
    ("GAL", "Galatians", "new"),
    ("EPH", "Ephesians", "new"),
    ("PHP", "Philippians", "new"),
    ("COL", "Colossians", "new"),
    ("1TH", "1 Thessalonians", "new"),
    ("2TH", "2 Thessalonians", "new"),
    ("1TI", "1 Timothy", "new"),
    ("2TI", "2 Timothy", "new"),
    ("TIT", "Titus", "new"),
    ("PHM", "Philemon", "new"),
    ("HEB", "Hebrews", "new"),
    ("JAS", "James", "new"),
    ("1PE", "1 Peter", "new"),
    ("2PE", "2 Peter", "new"),
    ("1JN", "1 John", "new"),
    ("2JN", "2 John", "new"),
    ("3JN", "3 John", "new"),
    ("JUD", "Jude", "new"),
    ("REV", "Revelation", "new"),
]
CANON_BY_NUM = {i + 1: CANON[i] for i in range(len(CANON))}
CANON_BY_ID = {c[0]: c for c in CANON}
# Protestant 66-book order (OT 1–39, NT 40–66) used by bible.com / ethiopian-bibles XML.
PROTESTANT_CANON = [c for c in CANON if c[2] in ("old", "new")]
PROTESTANT_BY_NUM = {i + 1: PROTESTANT_CANON[i] for i in range(len(PROTESTANT_CANON))}

AMHARIC_NAMES = [
    "ዘፍጥረት", "ዘጸአት", "ዘሌዋውያን", "ዘኍልቍ", "ዘዳግም",
    "ኢያሱ", "መሣፍንት", "ሩት", "ሳሙኤል ቀዳማዊ", "ሳሙኤል ካልዕ",
    "ነገሥት ቀዳማዊ", "ነገሥት ካልዕ", "ዜና መዋዕል ቀዳማዊ", "ዜና መዋዕል ካልዕ",
    "ዕዝራ", "ነህምያ", "አስቴር", "ኢዮብ", "መዝሙረ ዳዊት", "ምሳሌ",
    "መክብብ", "መኃልየ መኃልይ", "ኢሳይያስ", "ኤርምያስ", "ሰቆቃወ ኤርምያስ",
    "ሕዝቅኤል", "ዳንኤል", "ሆሴዕ", "ኢዮኤል", "አሞጽ", "አብድዩ",
    "ዮናስ", "ሚክያስ", "ናሆም", "ዕንባቆም", "ሶፎንያስ", "ሐጌ",
    "ዘካርያስ", "ሚልክያስ", "ማቴዎስ", "ማርቆስ", "ሉቃስ", "ዮሐንስ",
    "ሐዋርያት", "ሮሜ", "1 ቆሮንቶስ", "2 ቆሮንቶስ", "ገላትያ", "ኤፌሶን",
    "ፊልጵስዩስ", "ቆላስይስ", "1 ተሰሎንቄ", "2 ተሰሎንቄ", "1 ጢሞቴዎስ",
    "2 ጢሞቴዎስ", "ቲቶ", "ፊልሞና", "ዕብራውያን", "ያዕቆብ", "1 ጴጥሮስ",
    "2 ጴጥሮስ", "1 ዮሐንስ", "2 ዮሐንስ", "3 ዮሐንስ", "ይሁዳ", "ራእይ",
]

LICENSE_CC_BY_SA = {
    "type": "CC-BY-SA-4.0",
    "commercialUse": True,
    "url": "https://creativecommons.org/licenses/by-sa/4.0/",
}
LICENSE_CC_BY_NC_ND = {
    "type": "CC-BY-NC-ND-4.0",
    "commercialUse": False,
    "url": "https://creativecommons.org/licenses/by-nc-nd/4.0/",
}
LICENSE_PD = {
    "type": "PublicDomain",
    "commercialUse": True,
    "url": "https://ebible.org/",
}
LICENSE_CC_BY = {
    "type": "CC-BY-4.0",
    "commercialUse": True,
    "url": "https://creativecommons.org/licenses/by/4.0/",
}
LICENSE_VERIFY = {
    "type": "claimed_public_domain_verify_before_commercial",
    "commercialUse": False,
    "url": "https://github.com/wuletawwonte/ethiopian-bibles",
}

# Preferred eBible editions (full Bible preferred; NT-only when that is all that exists).
# Skip redundant NT editions when a full edition already covers the language+script.
EBIBLE_PACKS = [
    # Defaults / core
    dict(id="gaz", language="om", languageName="Afaan Oromoo", dialect="West Central Oromo",
         name="Open New Oromo Contemporary Version", shortName="ONCV", publisher="Biblica, Inc.",
         year=2022, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="© 2022 Biblica, Inc. CC BY-SA 4.0 via eBible.org."),
    dict(id="gaze", language="om", languageName="Afaan Oromoo", dialect="West Central Oromo",
         name="Open New Oromo Contemporary Version (Ethiopic)", shortName="ONCV-E",
         publisher="Biblica, Inc.", year=2022, license=LICENSE_CC_BY_SA, bundled=False,
         script="Ethiopic", attribution="© 2022 Biblica, Inc. CC BY-SA 4.0 via eBible.org."),
    dict(id="gax", language="om", languageName="Afaan Oromoo", dialect="Borana-Arsi-Guji",
         name="Kitaaba Woyyuu", shortName="Guji", publisher="The Word for the World International",
         year=2025, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="© TWFTW. CC BY-SA 4.0 via eBible.org."),
    dict(id="engwebp", language="en", languageName="English", dialect=None,
         name="World English Bible", shortName="WEB", publisher="eBible.org", year=2020,
         license=LICENSE_PD, bundled=False, script="Latin",
         attribution='World English Bible is Public Domain. "World English Bible" is a trademark of eBible.org.'),
    dict(id="engwmb", language="en", languageName="English", dialect="Messianic",
         name="World Messianic Bible", shortName="WMB", publisher="eBible.org", year=None,
         license=LICENSE_PD, bundled=False, script="Latin",
         attribution='World Messianic Bible is Public Domain. "World Messianic Bible" is a trademark.'),
    dict(id="englsv", language="en", languageName="English", dialect="Literal Standard",
         name="Literal Standard Version", shortName="LSV", publisher="Covenant Press", year=2020,
         license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Literal Standard Version © 2020 Covenant Press. CC BY-SA 4.0 via eBible.org."),
    dict(id="eng-kjv", language="en", languageName="English", dialect=None,
         name="King James Version", shortName="KJV", publisher="Public Domain", year=1769,
         license=LICENSE_PD, bundled=True, script="Latin", out_id="engkjv",
         attribution="King James Version (1769). Public Domain."),
    # Amharic NT from eBible (restricted/non-commercial)
    dict(id="amh", language="am", languageName="አማርኛ", dialect=None,
         name="Amharic New Testament (UBS)", shortName="AM-NT", publisher="United Bible Societies",
         year=2003, license=LICENSE_CC_BY_NC_ND, bundled=False, script="Ethiopic",
         attribution="© 1962, 2003 United Bible Societies. Non-commercial use with full copyright notice. Commercial use needs Bible Society of Ethiopia permission."),
    # Other Ethiopian languages from eBible
    dict(id="alw", language="alw", languageName="Alaba-K'abeena", dialect=None,
         name="Alaba-K'abeena New Testament", shortName="ALW", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Alaba-K'abeena NT via eBible.org. CC BY-SA."),
    dict(id="bswl", language="bsw", languageName="Baiso", dialect=None,
         name="Baiso New Testament (Latin)", shortName="BSW-L", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Baiso NT (Latin) via eBible.org. CC BY-SA."),
    dict(id="bswe", language="bsw", languageName="Baiso", dialect=None,
         name="Baiso New Testament (Ethiopic)", shortName="BSW-E", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Baiso NT (Ethiopic) via eBible.org. CC BY-SA."),
    dict(id="bwo", language="bwo", languageName="Borna", dialect=None,
         name="Borna New Testament", shortName="BWO", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Borna NT via eBible.org."),
    dict(id="dwrENT", language="dwr", languageName="Dawro", dialect=None,
         name="Dawro Bible (Ethiopic)", shortName="DWR-E", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Dawro Bible (Ethiopic) via eBible.org. CC BY-SA."),
    dict(id="dwrl", language="dwr", languageName="Dawro", dialect=None,
         name="Dawro Bible (Latin)", shortName="DWR-L", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Dawro Bible (Latin) via eBible.org. CC BY-SA."),
    dict(id="gmve", language="gmv", languageName="Gamo", dialect=None,
         name="Gamo Bible (Ethiopic)", shortName="GMV-E", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Gamo Bible (Ethiopic) via eBible.org. CC BY-SA."),
    dict(id="gmvl", language="gmv", languageName="Gamo", dialect=None,
         name="Gamo Bible (Latin)", shortName="GMV-L", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Gamo Bible (Latin) via eBible.org. CC BY-SA."),
    dict(id="gyl", language="gyl", languageName="Gayil", dialect=None,
         name="Gayil New Testament", shortName="GYL", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Gayil NT via eBible.org. CC BY-SA."),
    dict(id="gofe", language="gof", languageName="Gofa", dialect=None,
         name="Gofa Bible (Ethiopic)", shortName="GOF-E", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Gofa Bible (Ethiopic) via eBible.org. CC BY-SA."),
    dict(id="gofl", language="gof", languageName="Gofa", dialect=None,
         name="Gofa Bible (Latin)", shortName="GOF-L", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Gofa Bible (Latin) via eBible.org. CC BY-SA."),
    dict(id="amf", language="amf", languageName="Hamer-Banna", dialect=None,
         name="Banna New Testament", shortName="AMF", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_NC_ND, bundled=False, script="Latin",
         attribution="Banna NT via eBible.org. CC BY-NC-ND."),
    dict(id="mdyeth", language="mdy", languageName="Maale", dialect=None,
         name="Maale Bible (Ethiopic)", shortName="MDY", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Maale Bible (Ethiopic) via eBible.org. CC BY-SA."),
    dict(id="mfxl", language="mfx", languageName="Melo", dialect=None,
         name="Melo New Testament (Latin)", shortName="MFX-L", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Melo NT (Latin) via eBible.org. CC BY-SA."),
    dict(id="mfxe", language="mfx", languageName="Melo", dialect=None,
         name="Melo New Testament (Ethiopic)", shortName="MFX-E", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Melo NT (Ethiopic) via eBible.org. CC BY-SA."),
    dict(id="oydl", language="oyd", languageName="Oyda", dialect=None,
         name="Oyda New Testament (Latin)", shortName="OYD-L", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Oyda NT (Latin) via eBible.org. CC BY-SA."),
    dict(id="oyde", language="oyd", languageName="Oyda", dialect=None,
         name="Oyda New Testament (Ethiopic)", shortName="OYD-E", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Oyda NT (Ethiopic) via eBible.org. CC BY-SA."),
    # Wolaytta: use complete WolayttaBible.xml in CUSTOM_XML_PACKS (eBible wal is missing 8 books).
    dict(id="jnjl", language="jnj", languageName="Yemsa", dialect=None,
         name="Yemsa New Testament (Latin)", shortName="JNJ-L", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Latin",
         attribution="Yemsa NT (Latin) via eBible.org. CC BY-SA."),
    dict(id="jnje", language="jnj", languageName="Yemsa", dialect=None,
         name="Yemsa New Testament (Ethiopic)", shortName="JNJ-E", publisher="eBible.org",
         year=None, license=LICENSE_CC_BY_SA, bundled=False, script="Ethiopic",
         attribution="Yemsa NT (Ethiopic) via eBible.org. CC BY-SA."),
    dict(id="som", language="so", languageName="Somali", dialect=None,
         name="Kitaabka Quduuska Ah", shortName="SOM", publisher="SIM Kenya",
         year=2008, license=LICENSE_CC_BY_NC_ND, bundled=False, script="Latin",
         attribution="Somali Bible © 1979, 2008 SIM. CC BY-NC-ND via eBible.org."),
    # Ancient / original-language editions
    dict(id="grclxx", language="grc", languageName="Ancient Greek", dialect="Septuagint",
         name="Septuaginta (LXX)", shortName="LXX", publisher="Public Domain",
         year=None, license=LICENSE_PD, bundled=False, script="Greek",
         textDirection="ltr",
         attribution="Greek Septuagint (LXX). Public Domain via eBible.org. Includes deuterocanonical books."),
    dict(id="grcbrent", language="grc", languageName="Ancient Greek", dialect="Septuagint",
         name="Brenton Septuagint Greek", shortName="LXX-Brenton", publisher="Public Domain",
         year=1851, license=LICENSE_PD, bundled=False, script="Greek",
         textDirection="ltr",
         attribution="Brenton Septuagint Greek text. Public Domain via eBible.org."),
    dict(id="eng-Brenton", language="en", languageName="English", dialect="Septuagint English",
         name="Brenton English Septuagint", shortName="Brenton", publisher="Public Domain",
         year=1851, license=LICENSE_PD, bundled=False, script="Latin", out_id="engbrent",
         textDirection="ltr",
         attribution="Sir Lancelot C. L. Brenton English Septuagint (1851). Public Domain."),
    dict(id="hebwlc", language="hbo", languageName="Biblical Hebrew", dialect="Masoretic / WLC",
         name="Hebrew Westminster Leningrad Codex", shortName="WLC", publisher="Public Domain",
         year=None, license=LICENSE_PD, bundled=False, script="Hebrew",
         textDirection="rtl",
         attribution="Westminster Leningrad Codex Hebrew Bible. Public Domain via eBible.org."),
    dict(id="grcbyz", language="grc", languageName="Ancient Greek", dialect="Byzantine NT",
         name="Byzantine Greek New Testament", shortName="ByzNT", publisher="Public Domain",
         year=None, license=LICENSE_PD, bundled=False, script="Greek",
         textDirection="ltr",
         attribution="Byzantine Greek New Testament. Public Domain via eBible.org."),
    dict(id="grctr", language="grc", languageName="Ancient Greek", dialect="Textus Receptus",
         name="Textus Receptus Greek NT", shortName="TR", publisher="Public Domain",
         year=None, license=LICENSE_PD, bundled=False, script="Greek",
         textDirection="ltr",
         attribution="Greek Textus Receptus New Testament. Public Domain via eBible.org."),
    dict(id="grcsbl", language="grc", languageName="Ancient Greek", dialect="Critical NT",
         name="SBL Greek New Testament", shortName="SBLGNT",
         publisher="Society of Biblical Literature / Logos",
         year=2010, license=LICENSE_CC_BY, bundled=False, script="Greek",
         textDirection="ltr",
         attribution="SBLGNT © 2010 Society of Biblical Literature and Logos Bible Software. CC BY 4.0."),
    dict(id="latVUC", language="la", languageName="Latin", dialect="Clementine Vulgate",
         name="Clementine Latin Vulgate", shortName="Vulgate", publisher="Public Domain",
         year=1592, license=LICENSE_PD, bundled=False, script="Latin", out_id="latclem",
         textDirection="ltr",
         attribution="Clementine Latin Vulgate. Public Domain via eBible.org."),
]

# Play Asset Delivery pack name per translation id (optional downloads only).
ASSET_PACK_BY_ID = {
    "am": "pack_amharic",
    "amh": "pack_amharic",
    "am05": "pack_amharic",
    "am2000": "pack_amharic",
    "am2005": "pack_amharic",
    "am54": "pack_amharic",
    "amcatholic": "pack_amharic",
    "gaz": "pack_oromo",
    "gaze": "pack_oromo",
    "gax": "pack_oromo",
    "om_waaqa": "pack_oromo",
    "om_kakuu": "pack_oromo",
    "om_haarawa": "pack_oromo",
    "om_lammataa": "pack_oromo",
    "ti": "pack_tigrigna_somali",
    "som": "pack_tigrigna_somali",
    "dwrENT": "pack_southwest_ethiopia",
    "dwrl": "pack_southwest_ethiopia",
    "gmve": "pack_southwest_ethiopia",
    "gmvl": "pack_southwest_ethiopia",
    "gofe": "pack_southwest_ethiopia",
    "gofl": "pack_southwest_ethiopia",
    "mdyeth": "pack_southwest_ethiopia",
    "wal": "pack_southwest_ethiopia",
    "engasv": "pack_english_extras",
    "engbrent": "pack_english_extras",
    "engwebp": "pack_english_extras",
    "engwmb": "pack_english_extras",
    "englsv": "pack_english_extras",
    "grclxx": "pack_originals_latin",
    "grcbrent": "pack_originals_latin",
    "grcbyz": "pack_originals_latin",
    "grctr": "pack_originals_latin",
    "grcsbl": "pack_originals_latin",
    "hebwlc": "pack_originals_latin",
    "latclem": "pack_originals_latin",
    "alw": "pack_other_ethiopian",
    "bswl": "pack_other_ethiopian",
    "bswe": "pack_other_ethiopian",
    "bwo": "pack_other_ethiopian",
    "gyl": "pack_other_ethiopian",
    "amf": "pack_other_ethiopian",
    "mfxl": "pack_other_ethiopian",
    "mfxe": "pack_other_ethiopian",
    "oydl": "pack_other_ethiopian",
    "oyde": "pack_other_ethiopian",
    "jnjl": "pack_other_ethiopian",
    "jnje": "pack_other_ethiopian",
    "sid": "pack_other_ethiopian",
    "hdy": "pack_other_ethiopian",
    "nus": "pack_other_ethiopian",
}

# Languages not available on eBible, from wuletawwonte/ethiopian-bibles.
CUSTOM_XML_PACKS = [
    dict(out_id="ti", file="AmharicTigrinya2024Bible.xml", language="ti", languageName="ትግርኛ",
         name="Tigrinya Bible", shortName="TI", names=None),
    dict(out_id="sid", file="SidamoBible.xml", language="sid", languageName="Sidaamu Afoo",
         name="Sidamo Bible", shortName="SID", names=None),
    dict(out_id="hdy", file="HadiyyaBible.xml", language="hdy", languageName="Hadiyyisa",
         name="Hadiyya Bible", shortName="HDY", names=None),
    dict(out_id="nus", file="NuerBible.xml", language="nus", languageName="Nuer",
         name="Nuer Bible", shortName="NUS", names=None),
    # NOTE: MacQul is Afaan Oromo (YouVersion 3202), not Amharic Catholic.
    # Bundled macqul.json is built separately from BSE MacQul text.
    # Amharic Catholic / Emmaus is optional amcatholic from AmharicCatholicBible.xml.
    dict(out_id="amcatholic", file="AmharicCatholicBible.xml", language="am", languageName="አማርኛ",
         name="መጽሐፍ ቅዱስ (ካቶሊካዊ እትም - ኤማሁስ)", shortName="መቅካእኤ", names=AMHARIC_NAMES,
         bundled=False, canon="catholic",
         fill_donor_file="AmharicBible.xml", fill_replace_stubs=True),
    dict(out_id="nasv", file="AmharicNASVBible.xml", language="am", languageName="አማርኛ",
         name="አዲሱ መደበኛ ትርጕም", shortName="NASV",
         names=AMHARIC_NAMES, bundled=True, year=2001, publisher="Biblica, Inc.",
         dialect="Addisu Medebegna Tirgum"),
    dict(out_id="am54", file="AmharicBible.xml", language="am", languageName="አማርኛ",
         name="መጽሐፍ ቅዱስ (አማ54)", shortName="AM54", names=AMHARIC_NAMES),
    dict(out_id="am05", file="AmharicNSTBible.xml", language="am", languageName="አማርኛ",
         name="አማርኛ አዲሱ መደበኛ ትርጉም (አማ05 / 2005)", shortName="AM05", names=AMHARIC_NAMES,
         year=2005, publisher="Bible Society of Ethiopia"),
    dict(out_id="am2005", file="AmharicNSTBible.xml", language="am", languageName="አማርኛ",
         name="Amharic NST 2005 (አማ2005)", shortName="AM2005", names=AMHARIC_NAMES,
         year=2005, publisher="Bible Society of Ethiopia"),
    dict(out_id="am2000", file="Amharic2000Bible.xml", language="am", languageName="አማርኛ",
         name="የአማርኛ መጽሐፍ ቅዱስ (አማ2000)", shortName="AM2000", names=AMHARIC_NAMES,
         year=2000, publisher="Bible Society of Ethiopia",
         fill_donor_file="AmharicBible.xml", fill_replace_stubs=True),
    dict(out_id="om_waaqa", file="OromoKitaabaWaaqaBible.xml", language="om",
         languageName="Afaan Oromoo", name="Kitaaba Waaqa", shortName="Waaqa", names=None),
    dict(out_id="om_kakuu", file="OromoKakuuHaaraakaBible.xml", language="om",
         languageName="Afaan Oromoo", name="Kakuu Haaraaka", shortName="Kakuu", names=None),
    dict(out_id="om_haarawa", file="OromoWaadaaHaarawaBible.xml", language="om",
         languageName="Afaan Oromoo", name="Waadaa Haarawa", shortName="Haarawa", names=None),
    dict(out_id="om_lammataa", file="OromoWaadaaLammataaBible.xml", language="om",
         languageName="Afaan Oromoo", name="Waadaa Lammataa", shortName="Lammataa", names=None),
    # Complete Wolaytta (same SIM text as eBible, but eBible USFX omits 8 books).
    dict(out_id="wal", file="WolayttaBible.xml", language="wal", languageName="Wolaytta",
         name="Wolaytta Bible", shortName="WAL", names=None,
         year=2004, publisher="SIM", license=LICENSE_CC_BY_NC_ND, script="Latin",
         attribution=(
             "Wolaytta Bible © 2004 SIM. Complete 66-book edition via ethiopian-bibles "
             "(same text as eBible.org CC BY-NC-ND; eBible pack was missing 8 books)."
         )),
]


def clean_text(text: str) -> str:
    return re.sub(r"\s+", " ", text or "").strip()


def strip_xml_tags(fragment: str) -> str:
    fragment = re.sub(
        r"<(note|f|x|fig|table)\b[^>]*>.*?</\1>",
        " ",
        fragment,
        flags=re.DOTALL | re.IGNORECASE,
    )
    fragment = re.sub(r"<[^>]+>", " ", fragment)
    fragment = (
        fragment.replace("&amp;", "&")
        .replace("&lt;", "<")
        .replace("&gt;", ">")
        .replace("&quot;", '"')
        .replace("&apos;", "'")
        .replace("&#160;", " ")
        .replace("&nbsp;", " ")
    )
    text = clean_text(fragment)
    return re.sub(r"\s+([,.;:!?])", r"\1", text)


def parse_book_names(path: Path) -> dict[str, dict]:
    if not path.exists():
        return {}
    root = ET.parse(path).getroot()
    names: dict[str, dict] = {}
    for book in root:
        tag = book.tag.rsplit("}", 1)[-1]
        if tag != "book":
            continue
        code = book.attrib.get("code")
        if not code:
            continue
        names[code] = {
            "short": book.attrib.get("short") or "",
            "long": book.attrib.get("long") or "",
        }
    return names


# Placeholder for verse numbers present in a bridge/range or missing in source
# but required so chapters stay continuous (always start at 1, no holes).
VERSE_PLACEHOLDER = "—"


def parse_usfx_verse_range(raw_id: str) -> tuple[int, int] | None:
    """Parse a USFX v/@id into an inclusive (start, end) range.

    Handles plain ids ("5") and bridged ids ("1-2", "46-49").
    """
    value = (raw_id or "").strip()
    match = re.match(r"^(\d+)(?:\s*-\s*(\d+))?$", value)
    if match:
        start = int(match.group(1))
        end = int(match.group(2) or start)
        if end < start:
            start, end = end, start
        return start, end
    match = re.match(r"^(\d+)", value)
    if match:
        n = int(match.group(1))
        return n, n
    return None


def normalize_chapter_verses(verses: list[dict]) -> list[dict]:
    """Dedupe, sort, and fill 1..max so a chapter has no holes or empty starts."""
    by_num: dict[int, str] = {}
    for verse in verses:
        num = verse.get("number")
        text = clean_text(str(verse.get("text") or ""))
        if not isinstance(num, int) or num <= 0:
            continue
        if not text:
            continue
        existing = by_num.get(num)
        if existing is None:
            by_num[num] = text
        elif text == VERSE_PLACEHOLDER:
            continue
        elif existing == VERSE_PLACEHOLDER:
            by_num[num] = text
        elif text != existing and text not in existing:
            # Duplicate verse ids with different text (common in LXX/Brenton).
            by_num[num] = f"{existing} {text}".strip()

    if not by_num:
        return []

    max_num = max(by_num)
    out: list[dict] = []
    for n in range(1, max_num + 1):
        out.append({"number": n, "text": by_num.get(n, VERSE_PLACEHOLDER)})
    return out


def book_is_stub(book: dict) -> bool:
    """True when a book has almost no real verse text (empty / '...' placeholders)."""
    texts = [
        (v.get("text") or "").strip()
        for c in book.get("chapters") or []
        for v in c.get("verses") or []
    ]
    if not texts:
        return True
    real = [t for t in texts if t and t not in (VERSE_PLACEHOLDER, "...", "…", ".")]
    return len(real) < max(3, int(len(texts) * 0.15))


def merge_missing_books(
    target: list[dict],
    donor: list[dict],
    *,
    replace_stubs: bool = False,
) -> tuple[list[dict], list[str]]:
    """Copy missing (or stub) books from donor. Returns (books, filled_ids)."""
    donor_by = {b["id"]: b for b in donor}
    target_by = {b["id"]: copy.deepcopy(b) for b in target}
    filled: list[str] = []
    for book_id, donor_book in donor_by.items():
        need = book_id not in target_by
        if not need and replace_stubs and book_is_stub(target_by[book_id]):
            need = True
        if not need:
            continue
        copied = copy.deepcopy(donor_book)
        if book_id in target_by:
            # Keep localized title from the target edition when present.
            copied["name"] = target_by[book_id].get("name") or copied["name"]
            copied["nameLong"] = target_by[book_id].get("nameLong") or copied["name"]
        target_by[book_id] = copied
        filled.append(book_id)
    return normalize_books(list(target_by.values())), filled


def reorder_books_by_canon(books: list[dict]) -> list[dict]:
    """Stable-sort books into expanded CANON order (OT → deutero → NT)."""
    rank = {book_id: i for i, (book_id, _, _) in enumerate(CANON)}

    def key(book: dict) -> tuple[int, str]:
        bid = book.get("id") or ""
        return (rank.get(bid, 10_000), bid)

    return sorted(books, key=key)


def normalize_books(books: list[dict]) -> list[dict]:
    """Normalize every chapter and drop empty chapters; fill missing chapter nums."""
    normalized: list[dict] = []
    for book in books:
        chapters_in = book.get("chapters") or []
        by_ch: dict[int, list[dict]] = {}
        for chapter in chapters_in:
            num = chapter.get("number")
            if not isinstance(num, int) or num <= 0:
                continue
            verses = normalize_chapter_verses(chapter.get("verses") or [])
            if verses:
                by_ch[num] = verses

        if not by_ch:
            continue

        chapters_out = []
        # Keep source chapter set; only fill holes between min..max when a
        # chapter number is missing entirely (e.g. skipped empty chapter).
        for n in range(min(by_ch), max(by_ch) + 1):
            if n in by_ch:
                chapters_out.append({"number": n, "verses": by_ch[n]})
            else:
                # Missing chapter: one placeholder verse so navigation works.
                chapters_out.append(
                    {"number": n, "verses": [{"number": 1, "text": VERSE_PLACEHOLDER}]}
                )

        # Ensure books themselves start at chapter 1 when content exists.
        if chapters_out and chapters_out[0]["number"] != 1:
            leading = [
                {"number": n, "verses": [{"number": 1, "text": VERSE_PLACEHOLDER}]}
                for n in range(1, chapters_out[0]["number"])
            ]
            chapters_out = leading + chapters_out

        normalized.append({**book, "chapters": chapters_out})
    return reorder_books_by_canon(normalized)


def parse_usfx(usfx_path: Path, book_names_path: Path | None = None) -> list[dict]:
    names = parse_book_names(book_names_path) if book_names_path else {}
    raw = usfx_path.read_text(encoding="utf-8-sig", errors="replace")
    books: list[dict] = []
    for book_match in re.finditer(
        r'<book\s+id="([A-Za-z0-9]+)"[^>]*>(.*?)</book>',
        raw,
        flags=re.DOTALL | re.IGNORECASE,
    ):
        book_id = book_match.group(1).upper()
        if book_id not in CANON_BY_ID:
            continue
        meta = CANON_BY_ID[book_id]
        local = names.get(book_id, {})
        book_xml = book_match.group(2)
        book = {
            "id": book_id,
            "name": local.get("short") or meta[1],
            "nameLong": local.get("long") or meta[1],
            "testament": meta[2],
            "chapters": [],
        }
        parts = re.split(r'<c\s+id="(\d+)"\s*/>', book_xml)
        for i in range(1, len(parts), 2):
            chapter_num = int(parts[i])
            body = parts[i + 1] if i + 1 < len(parts) else ""
            chapter = {"number": chapter_num, "verses": []}
            # eBible USFX often bridges verses as id="1-2" / id="46-49".
            for verse_match in re.finditer(
                r'<v\s+id="([^"]+)"[^>]*/>\s*(.*?)\s*<ve\s*/>',
                body,
                flags=re.DOTALL | re.IGNORECASE,
            ):
                text = strip_xml_tags(verse_match.group(2))
                verse_range = parse_usfx_verse_range(verse_match.group(1))
                if not text or verse_range is None:
                    continue
                start, end = verse_range
                chapter["verses"].append({"number": start, "text": text})
                # Ensure the range end is represented so normalize fills 1..end.
                if end > start:
                    chapter["verses"].append(
                        {"number": end, "text": VERSE_PLACEHOLDER}
                    )
            chapter["verses"] = normalize_chapter_verses(chapter["verses"])
            if chapter["verses"]:
                book["chapters"].append(chapter)
        if book["chapters"]:
            books.append(book)
    return normalize_books(books)


def parse_custom_xml(xml_path: Path, localized_names: list[str] | None = None) -> list[dict]:
    root = ET.parse(xml_path).getroot()
    book_els = root.findall(".//book")
    nums = [int(b.attrib.get("number", "0") or 0) for b in book_els]
    # bible.com / ethiopian-bibles XML almost always uses Protestant 1–66
    # numbering. The expanded CANON index inserts deuterocanonical books
    # before the NT, which mis-labels Matthew as Tobit, etc.
    use_protestant = bool(nums) and max(nums) <= 66 and len(nums) <= 66
    # Catholic/expanded sources still fit when they stay within 66 slots but
    # intentionally include deutero titles via localized_names length > 66 —
    # those pass names separately; keep protestant map for 1–66 ids.
    if localized_names is not None and len(localized_names) == 66:
        use_protestant = True
    number_map = PROTESTANT_BY_NUM if use_protestant else CANON_BY_NUM
    books: list[dict] = []
    for book_el in book_els:
        num = int(book_el.attrib.get("number", "0") or 0)
        if num not in number_map:
            continue
        book_id, eng_name, testament = number_map[num]
        name = eng_name
        if localized_names and 0 <= num - 1 < len(localized_names):
            name = localized_names[num - 1]
        book = {
            "id": book_id,
            "name": name,
            "nameLong": name,
            "testament": testament,
            "chapters": [],
        }
        for chapter_el in book_el.findall("chapter"):
            chapter_num = int(chapter_el.attrib.get("number", "0") or 0)
            chapter = {"number": chapter_num, "verses": []}
            for verse_el in chapter_el.findall("verse"):
                verse_num = int(verse_el.attrib.get("number", "0") or 0)
                text = clean_text(verse_el.text or "")
                if text:
                    chapter["verses"].append({"number": verse_num, "text": text})
            chapter["verses"] = normalize_chapter_verses(chapter["verses"])
            if chapter["verses"]:
                book["chapters"].append(chapter)
        if book["chapters"]:
            books.append(book)
    return normalize_books(books)


def normalize_amharic_title(title: str) -> str:
    title = title.replace("ኦሪት ", "").replace("መጽሐፈ ", "").replace("ትንቢተ ", "")
    title = title.replace("ትንቢት ", "").replace("።", "").strip()
    replacements = {
        "የሉቃስ ወንጌል": "ሉቃስ",
        "የማቴዎስ ወንጌል": "ማቴዎስ",
        "የማርቆስ ወንጌል": "ማርቆስ",
        "የዮሐንስ ወንጌል": "ዮሐንስ",
        "የሐዋርያት ሥራ": "ሐዋርያት",
        "ሰቆቃው ኤርምያስ": "ሰቆቃወ ኤርምያስ",
    }
    return replacements.get(title, title)


def parse_amharic_magna(path: Path) -> list[dict]:
    """Parse magna25 Amharic JSON (Protestant 66-book order).

    Important: do NOT index into the expanded CANON list (which inserts
    deuterocanonical books before the NT). That wrongly labeled Matthew as
    Tobit and dropped most of the New Testament.
    """
    data = json.loads(path.read_text(encoding="utf-8"))
    books_in = data["books"] if isinstance(data, dict) else data
    books: list[dict] = []
    for idx, book in enumerate(books_in):
        if idx >= len(PROTESTANT_CANON):
            break
        book_id, _, testament = PROTESTANT_CANON[idx]
        raw_title = book.get("title") or AMHARIC_NAMES[idx]
        name = normalize_amharic_title(str(raw_title))
        out_book = {
            "id": book_id,
            "name": name,
            "nameLong": name,
            "testament": testament,
            "chapters": [],
        }
        for chapter_index, chapter in enumerate(book.get("chapters", []), start=1):
            raw_chapter = str(chapter.get("chapter", "")).strip()
            chapter_num = int(raw_chapter) if raw_chapter.isdigit() else chapter_index
            verses = []
            for i, text in enumerate(chapter.get("verses", [])):
                cleaned = clean_text(str(text))
                if cleaned:
                    verses.append({"number": i + 1, "text": cleaned})
            verses = normalize_chapter_verses(verses)
            if verses:
                out_book["chapters"].append({"number": chapter_num, "verses": verses})
        if out_book["chapters"]:
            books.append(out_book)
    return normalize_books(books)


def pack_stats(books: list[dict]) -> dict:
    return {
        "bookCount": len(books),
        "chapterCount": sum(len(b["chapters"]) for b in books),
        "verseCount": sum(len(c["verses"]) for b in books for c in b["chapters"]),
    }


def infer_scope(books: list[dict]) -> str:
    ids = {b["id"] for b in books}
    has_ot = any(CANON_BY_ID[i][2] == "old" for i in ids if i in CANON_BY_ID)
    has_nt = any(CANON_BY_ID[i][2] == "new" for i in ids if i in CANON_BY_ID)
    if has_ot and has_nt and len(books) >= 66:
        return "full"
    if has_ot and has_nt:
        return "partial"
    if has_nt and not has_ot:
        return "nt"
    if has_ot and not has_nt:
        return "ot"
    return "partial"


def write_pack(meta: dict, books: list[dict], out_path: Path) -> dict:
    stats = pack_stats(books)
    payload = {
        **meta,
        "scope": meta.get("scope") or infer_scope(books),
        **stats,
        "books": books,
    }
    out_path.parent.mkdir(parents=True, exist_ok=True)
    raw = json.dumps(payload, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    with gzip.open(out_path, "wb", compresslevel=9) as f:
        f.write(raw)
    # Bundled defaults also ship uncompressed JSON for fast first-run load/tests.
    if payload.get("bundled") and out_path.name.endswith(".json.gz"):
        (out_path.parent / out_path.name[:-3]).write_bytes(raw)
    entry = {
        k: payload[k]
        for k in [
            "id",
            "language",
            "languageName",
            "dialect",
            "name",
            "shortName",
            "publisher",
            "year",
            "license",
            "textDirection",
            "bundled",
            "scope",
            "script",
            "canon",
            "source",
            "bookCount",
            "chapterCount",
            "verseCount",
            "attribution",
        ]
        if k in payload
    }
    entry["asset"] = str(out_path.relative_to(ROOT / "assets" / "bible"))
    entry["sizeBytes"] = out_path.stat().st_size
    pack_name = ASSET_PACK_BY_ID.get(payload["id"])
    if pack_name and not payload.get("bundled"):
        entry["assetPack"] = pack_name
    print(
        f"Wrote {out_path.name}: {entry['bookCount']} books / "
        f"{entry['verseCount']} verses / {entry['sizeBytes']/1024:.0f} KB "
        f"[{entry.get('scope')}]"
    )
    return entry


def find_usfx_dir(ebible_id: str) -> Path:
    candidates = [
        ETH / ebible_id,
        SRC / "verify_new" / ebible_id,
        SRC / ebible_id,
        ETH / ebible_id.replace("-", ""),
    ]
    for path in candidates:
        if path.exists():
            return path
    raise FileNotFoundError(f"Missing extracted USFX for {ebible_id}")


def convert_ebible_pack(spec: dict) -> dict:
    ebible_id = spec["id"]
    out_id = spec.get("out_id", ebible_id)
    folder = find_usfx_dir(ebible_id)
    usfx_files = sorted(folder.glob("*_usfx.xml")) + sorted(folder.glob("*usfx.xml"))
    if not usfx_files:
        raise FileNotFoundError(f"No USFX XML in {folder}")
    books = parse_usfx(usfx_files[0], folder / "BookNames.xml")
    meta = {
        "id": out_id,
        "language": spec["language"],
        "languageName": spec["languageName"],
        "dialect": spec.get("dialect"),
        "name": spec["name"],
        "shortName": spec["shortName"],
        "publisher": spec.get("publisher"),
        "year": spec.get("year"),
        "license": spec["license"],
        "textDirection": spec.get("textDirection", "ltr"),
        "bundled": bool(spec.get("bundled")),
        "script": spec.get("script"),
        "canon": spec.get("canon", "protestant"),
        "source": (
            "open-bibles / Public Domain"
            if ebible_id == "latclem"
            else f"eBible.org ({ebible_id})"
        ),
        "attribution": spec.get("attribution", ""),
    }
    if any(b["testament"] == "deutero" for b in books):
        meta["canon"] = "expanded"
    if len(books) <= 39 and all(b["testament"] == "old" for b in books):
        meta["canon"] = "hebrew"
    if all(b["testament"] == "new" for b in books) and len(books) <= 27:
        meta["canon"] = "nt"
    out_dir = OUT_BUNDLED if meta["bundled"] else OUT_OPTIONAL
    return write_pack(meta, books, out_dir / f"{out_id}.json.gz")


def catalog_entry_from_existing(path: Path) -> dict:
    """Rebuild a catalog row from an already-written pack (e.g. preserved MacQul)."""
    with gzip.open(path, "rt", encoding="utf-8") as f:
        payload = json.load(f)
    entry = {
        k: payload[k]
        for k in [
            "id",
            "language",
            "languageName",
            "dialect",
            "name",
            "shortName",
            "publisher",
            "year",
            "license",
            "textDirection",
            "bundled",
            "scope",
            "script",
            "canon",
            "source",
            "bookCount",
            "chapterCount",
            "verseCount",
            "attribution",
        ]
        if k in payload
    }
    entry["asset"] = str(path.relative_to(ROOT / "assets" / "bible"))
    entry["sizeBytes"] = path.stat().st_size
    pack_name = ASSET_PACK_BY_ID.get(payload["id"])
    if pack_name and not payload.get("bundled"):
        entry["assetPack"] = pack_name
    return entry


def main() -> None:
    OUT_BUNDLED.mkdir(parents=True, exist_ok=True)
    OUT_OPTIONAL.mkdir(parents=True, exist_ok=True)

    # Preserve MacQul — built separately from BSE text, not regenerated here.
    preserved: list[tuple[Path, bytes | None, bytes | None]] = []
    for stem in ("macqul",):
        gz = OUT_BUNDLED / f"{stem}.json.gz"
        raw_json = OUT_BUNDLED / f"{stem}.json"
        if gz.exists():
            preserved.append(
                (
                    gz,
                    gz.read_bytes(),
                    raw_json.read_bytes() if raw_json.exists() else None,
                )
            )

    # Clear previous packs so removed/renamed IDs do not linger.
    for old in OUT_OPTIONAL.glob("*.json.gz"):
        old.unlink()
    for old in OUT_BUNDLED.glob("*.json.gz"):
        old.unlink()
    for old in OUT_BUNDLED.glob("*.json"):
        old.unlink()

    for gz_path, gz_bytes, json_bytes in preserved:
        gz_path.write_bytes(gz_bytes)
        if json_bytes is not None:
            # macqul.json.gz → macqul.json
            (gz_path.parent / gz_path.name[: -len(".gz")]).write_bytes(json_bytes)

    catalog: list[dict] = []
    macqul_path = OUT_BUNDLED / "macqul.json.gz"
    if macqul_path.exists():
        catalog.append(catalog_entry_from_existing(macqul_path))
        print(
            f"Preserved {macqul_path.name}: "
            f"{catalog[-1]['bookCount']} books / {catalog[-1]['verseCount']} verses"
        )

    # 1) Full Amharic default from magna25 (complete 66 books)
    am_path = SRC / "amharic-bible-json-main" / "amharic_bible.json"
    am_books = parse_amharic_magna(am_path)
    catalog.append(
        write_pack(
            {
                "id": "am",
                "language": "am",
                "languageName": "አማርኛ",
                "dialect": None,
                "name": "መጽሐፍ ቅዱስ (Amharic)",
                "shortName": "AM",
                "publisher": "Bible Society of Ethiopia / UBS tradition",
                "year": None,
                "license": {
                    "type": "redistribution_with_attribution",
                    "commercialUse": False,
                    "url": "https://github.com/magna25/amharic-bible-json",
                },
                "textDirection": "ltr",
                "bundled": False,
                "script": "Ethiopic",
                "source": "magna25/amharic-bible-json",
                "attribution": (
                    "Amharic Bible packaged from magna25/amharic-bible-json. "
                    "Commercial redistribution of Scripture text needs Bible Society of Ethiopia permission."
                ),
            },
            am_books,
            OUT_OPTIONAL / "am.json.gz",
        )
    )

    # 2) All preferred eBible packs
    for spec in EBIBLE_PACKS:
        try:
            catalog.append(convert_ebible_pack(spec))
        except Exception as exc:  # noqa: BLE001
            print(f"ERROR {spec['id']}: {exc}")

    # 3) Custom XML packs for languages missing from eBible
    original_dir = SRC / "ethiopian-bibles-main" / "original"
    donor_cache: dict[str, list[dict]] = {}
    for spec in CUSTOM_XML_PACKS:
        xml_path = original_dir / spec["file"]
        if not xml_path.exists():
            print(f"Skipping missing {spec['file']}")
            continue
        books = parse_custom_xml(xml_path, spec.get("names"))
        filled_ids: list[str] = []
        donor_file = spec.get("fill_donor_file")
        if donor_file:
            if donor_file not in donor_cache:
                donor_path = original_dir / donor_file
                donor_cache[donor_file] = parse_custom_xml(
                    donor_path, AMHARIC_NAMES if "Amharic" in donor_file else None
                )
            books, filled_ids = merge_missing_books(
                books,
                donor_cache[donor_file],
                replace_stubs=bool(spec.get("fill_replace_stubs")),
            )
            if filled_ids:
                print(
                    f"Filled {spec['out_id']} from {donor_file}: "
                    f"{', '.join(filled_ids)}"
                )
        bundled = bool(spec.get("bundled"))
        out_path = (
            (OUT_BUNDLED / f"{spec['out_id']}.json.gz")
            if bundled
            else (OUT_OPTIONAL / f"{spec['out_id']}.json.gz")
        )
        attribution = spec.get("attribution") or (
            f"{spec['name']} from wuletawwonte/ethiopian-bibles. "
            "Verify publisher rights before commercial redistribution."
        )
        if filled_ids:
            attribution += (
                f" Missing/stub books filled from AM54 ({', '.join(filled_ids)})."
            )
        catalog.append(
            write_pack(
                {
                    "id": spec["out_id"],
                    "language": spec["language"],
                    "languageName": spec["languageName"],
                    "dialect": spec.get("dialect"),
                    "name": spec["name"],
                    "shortName": spec["shortName"],
                    "publisher": spec.get("publisher") or "See wuletawwonte/ethiopian-bibles",
                    "year": spec.get("year"),
                    "license": spec.get("license") or LICENSE_VERIFY,
                    "textDirection": "ltr",
                    "bundled": bundled,
                    "script": spec.get("script") or "Latin/Ethiopic",
                    "canon": spec.get("canon", "protestant"),
                    "source": "wuletawwonte/ethiopian-bibles",
                    "attribution": attribution,
                },
                books,
                out_path,
            )
        )

    # 4) English ASV (public domain)
    asv_path = SRC / "ethiopian-bibles-main" / "english" / "EnglishASVBible.xml"
    if asv_path.exists():
        catalog.append(
            write_pack(
                {
                    "id": "engasv",
                    "language": "en",
                    "languageName": "English",
                    "dialect": None,
                    "name": "American Standard Version",
                    "shortName": "ASV",
                    "publisher": "Public Domain",
                    "year": 1901,
                    "license": LICENSE_PD,
                    "textDirection": "ltr",
                    "bundled": False,
                    "script": "Latin",
                    "source": "ASV 1901",
                    "attribution": "American Standard Version (1901). Public Domain.",
                },
                parse_custom_xml(asv_path),
                OUT_OPTIONAL / "engasv.json.gz",
            )
        )

    # Stable sort: bundled first, then by language name / short name.
    catalog.sort(
        key=lambda item: (
            0 if item.get("bundled") else 1,
            item.get("languageName") or "",
            item.get("shortName") or "",
        )
    )

    languages = []
    seen_lang = set()
    for item in catalog:
        code = item["language"]
        if code in seen_lang:
            continue
        seen_lang.add(code)
        languages.append(
            {
                "code": code,
                "name": item["languageName"],
                "nativeName": item["languageName"],
            }
        )

    catalog_doc = {
        "schemaVersion": 2,
        "defaultTranslationIds": ["nasv", "engkjv", "macqul"],
        "languages": languages,
        "translations": catalog,
        "notes": [
            "Bundled defaults install automatically for offline reading.",
            "Optional packs ship in-app and install into local SQLite/documents storage on demand.",
            "Prefer CC BY-SA and Public Domain texts from eBible.org.",
            "CC BY-NC-ND editions are for non-commercial use with attribution.",
            "Copyrighted commercial English editions (NIV/ESV/etc.) are excluded.",
        ],
    }
    OUT_CATALOG.write_text(
        json.dumps(catalog_doc, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(f"\nCatalog written with {len(catalog)} translations across {len(languages)} languages")


if __name__ == "__main__":
    main()
