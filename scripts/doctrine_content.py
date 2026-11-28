#!/usr/bin/env python3
"""Deep, historically verified Church History, Creeds, Systematic Doctrine & Glossary
content across English (en), Amharic (am), Afaan Oromoo (om), Tigrigna (ti), and Somali (so).
"""

from __future__ import annotations

import gzip
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "study"


def _pack(
    *,
    meta: dict,
    traditions: list[dict],
    creeds_and_pillars: list[dict],
    glossary: list[dict],
    matrix: list[dict],
) -> dict:
    return {
        "meta": meta,
        "traditions": traditions,
        "creedsAndPillars": creeds_and_pillars,
        "glossary": glossary,
        "comparisonMatrix": matrix,
    }


def _en_data() -> dict:
    return _pack(
        meta={
            "perspective": "Evangelical Protestant Study Guide & Historical Reference",
            "summary": (
                "An in-depth historical, creedal, and biblical study resource centered on the "
                "Evangelical Protestant Reformation and Ethiopia's historic evangelical churches "
                "(Mekane Yesus, Kale Heywet, Mulu Wongel, Meserete Kristos, Bethel/Reformed, ECFE). "
                "Historic Christian creeds, systematic doctrine pillars, key theological terms, and "
                "educational overviews of non-Protestant and non-Trinitarian movements are presented "
                "with documented historical accuracy alongside clear biblical comparisons."
            ),
            "sources": [
                "Nicene-Constantinopolitan Creed (325 / 381 AD) & Chalcedonian Definition (451 AD)",
                "Protestant Confessions: Augsburg Confession (1530), Schleitheim (1527), Westminster (1646)",
                "Evangelical Churches Fellowship of Ethiopia (ECFE, 1976) Common Statement of Faith",
                "Ethiopian Evangelical Church Mekane Yesus (EECMY, est. 1959) Constitution & Records",
                "Ethiopian Kale Heywet Church (EKHC / SIM 1927) & Wolaytta Revival Archives",
                "Meserete Kristos Church (MKC, est. 1951/1959) & Full Gospel Believers' Church (Mulu Wongel, 1967)",
                "Ethiopian Orthodox Tewahedo Church 81-Book Canon & Vatican / SDA / UPCI Historical Records",
            ],
        },
        traditions=[
            {
                "id": "reformation_solas",
                "group": "protestant",
                "badge": "Protestant Foundation",
                "name": "Protestant Reformation & the Five Solas",
                "ethiopianName": "የፕሮቴስታንት ተሐድሶ እና አምስቱ መሠረቶች",
                "founded": "October 31, 1517 (Wittenberg, Zurich, Geneva)",
                "keyFigures": [
                    "Martin Luther",
                    "Ulrich Zwingli",
                    "John Calvin",
                    "William Tyndale",
                ],
                "canon": "66 Books (39 OT + 27 NT)",
                "overview": (
                    "The 16th-century Reformation did not invent a new church; it called Western Christianity back "
                    "to apostolic Scripture, salvation by grace alone through faith alone, and the direct priesthood "
                    "of every believer in Christ."
                ),
                "ethiopianHistory": (
                    "Reformation focus on vernacular Scripture reached Ethiopia through Abraham/Abu Rumi's Amharic "
                    "translation (published 1824–1840) and Onesimos Nesib & Aster Ganno's Afaan Oromoo Bible "
                    "(Macaafa Qulqulluu, 1899), laying the bedrock for every Ethiopian evangelical church."
                ),
                "scriptureAnchors": [
                    "2 Timothy 3:16–17 — Scripture breathed out by God, completely sufficient",
                    "Ephesians 2:8–9 — Saved by grace through faith, not by works",
                    "Romans 3:21–28 — Justification apart from works of the law",
                    "1 Timothy 2:5 — One Mediator between God and humanity, Christ Jesus",
                ],
                "salvationDoctrine": (
                    "Monergistic grace: sinners are declared righteous (justified) before God not by penance, "
                    "relics, or human merit, but solely by trusting Christ's finished atonement; good works flow "
                    "as grateful fruit (Galatians 5:6; Ephesians 2:10)."
                ),
                "trinityChristology": (
                    "Wholeheartedly affirms the historic Apostles', Nicene (325/381), and Chalcedonian (451) confessions: "
                    "One eternal God in three co-equal Persons; Christ fully God and fully man in one Person."
                ),
                "coreDoctrines": [
                    "Sola Scriptura: Only the 66 canonical books carry final, infallible authority; traditions and councils remain subordinate to Scripture.",
                    "Sola Gratia: Salvation originates entirely in God's unmerited mercy, never human bargaining.",
                    "Sola Fide: Faith is empty-handed trust uniting the believer to Christ and His righteousness.",
                    "Solus Christus: Christ's once-for-all sacrifice replaces earthly priestly mediation or purgatorial merit.",
                    "Soli Deo Gloria: Every vocation, liturgy, family, and mercy ministry exists for God's glory alone.",
                ],
                "ordinances": "Two Christ-instituted sacraments/ordinances: Baptism (Matthew 28:19) and the Lord's Supper (1 Corinthians 11:23–26).",
                "worshipAndPractice": (
                    "Congregational preaching of the Word in the heart language, heartfelt hymnody, "
                    "congregational singing, lay Bible literacy, and compassionate service."
                ),
                "protestantComparison": "Historical and theological foundation of all Ethiopian & global Evangelical Protestant traditions.",
            },
            {
                "id": "eecmy_lutheran",
                "group": "protestant",
                "badge": "Ethiopian Protestant · Lutheran",
                "name": "Lutheran · Ethiopian Evangelical Church Mekane Yesus (EECMY)",
                "ethiopianName": "የኢትዮጵያ ወንጌላዊት ቤተ ክርስቲያን መካነ ኢየሱስ",
                "founded": "January 21, 1959 (missions from 1866)",
                "keyFigures": [
                    "Onesimos Nesib (Abbaa Gammachiis)",
                    "Aster Ganno",
                    "Qes Gebre-Ewostateos Ze-Mikael",
                    "Rev. Gudina Tumsa (martyred 1979)",
                ],
                "canon": "66 Books",
                "overview": (
                    "Now one of the largest national Lutheran churches on earth (over 12 million members), EECMY unites "
                    "classic Augsburg Reformation theology with Ethiopia's celebrated holistic theology: "
                    "'Serving the Whole Person' (spiritual liberation alongside education, healthcare, agriculture, and justice)."
                ),
                "ethiopianHistory": (
                    "Swedish (SEM, 1866) and German Hermannsburg (1927) missions partnered with Oromo and Eritrean pioneers. "
                    "Onesimos Nesib and Aster Ganno translated the whole Oromo Bible (1899). Boji, Nedjo, Dembi Dollo, and Addis "
                    "Ababa synods united on January 21, 1959. In 1972 EECMY issued its landmark letter 'On the Interrelation "
                    "Between Proclamation of the Gospel and Human Development'. General Secretary Rev. Gudina Tumsa was martyred "
                    "under the Derg in 1979 for courageous prophetic witness."
                ),
                "scriptureAnchors": [
                    "Romans 1:16–17 — The righteous shall live by faith",
                    "Galatians 2:16 — Justified by faith in Jesus Christ, not works of the law",
                    "Matthew 25:35–40 — Serving Christ in hungry, sick, and marginalized neighbors",
                ],
                "salvationDoctrine": (
                    "Law and Gospel distinction: the Law exposes sin; the Gospel announces free forgiveness in Christ "
                    "(Augsburg Confession IV). Believers are simultaneously saint and sinner (simul iustus et peccator) "
                    "growing daily in repentance and love."
                ),
                "trinityChristology": (
                    "Strict Nicene-Chalcedonian Trinitarian confession; teaches the personal union of Christ's "
                    "divine and human natures so Christ's saving presence reaches believers everywhere."
                ),
                "coreDoctrines": [
                    "Augsburg Confession (1530) & Luther's Small Catechism as faithful Scripture summaries.",
                    "Serving the Whole Person: evangelism and social development belong together without replacing the cross.",
                    "Baptism as a visible pledge of God's covenant grace (practiced for infants and professing adults).",
                    "Lord's Supper: Christ's true body and blood genuinely present 'in, with, and under' bread and wine.",
                ],
                "ordinances": "Baptism (infant covenant & adult confession) and Holy Communion (real spiritual/sacramental presence).",
                "worshipAndPractice": (
                    "Liturgical and charismatic-renewed worship in Amharic, Afaan Oromoo, and dozens of Ethiopian languages; "
                    "organized in parish synods with ordained pastors and deaconesses."
                ),
                "protestantComparison": "Founding member of the Evangelical Churches Fellowship of Ethiopia (ECFE) and Lutheran World Federation.",
            },
            {
                "id": "baptist_kale_heywet",
                "group": "protestant",
                "badge": "Ethiopian Protestant · Baptist / SIM",
                "name": "Baptist · Ethiopian Kale Heywet Church (EKHC)",
                "ethiopianName": "የኢትዮጵያ ቃለ ሕይወት ቤተ ክርስቲያን",
                "founded": "1927 (SIM in Ethiopia) · 1937–41 Revival",
                "keyFigures": [
                    "Dr. Thomas Lambie (1927)",
                    "Wolaitta, Kambata & Hadiya Elders",
                    "Ato Wanda Wada & Early Evangelists",
                ],
                "canon": "66 Books",
                "overview": (
                    "Meaning 'Word of Life Church', Kale Heywet grew from a tiny cluster of persecuted believers in southern "
                    "Ethiopia into a massive grassroots movement of over 10,000 congregations known for disciplined Bible study, "
                    "personal conversion, believer's baptism, and rural-to-global missions."
                ),
                "ethiopianHistory": (
                    "In 1927 Sudan Interior Mission (SIM) workers entered southern Ethiopia. When Italian Fascist forces "
                    "expelled foreign missionaries in 1937, only a handful of baptized Wolaytta and Kambata believers remained. "
                    "During 1937–1941 wartime persecution and imprisonment, indigenous Ethiopian elders spread the Gospel across "
                    "Wolaytta, Kambata, Hadiya, Sidama, and Gamo-Gofa — when missionaries returned, thousands had come to Christ! "
                    "They adopted local-language literacy, missionary outreach, and congregational elders."
                ),
                "scriptureAnchors": [
                    "Acts 2:38–41 — Repent, be baptized every one upon personal faith",
                    "Romans 6:3–4 — Buried with Christ through immersion in baptism and raised to new life",
                    "2 Timothy 2:2 — Entrusting sound Scripture teaching to faithful disciples",
                ],
                "salvationDoctrine": (
                    "Conscious repentance and personal faith in Christ alone ('born again', John 3:3–7); salvation cannot "
                    "be inherited merely by ethnicity or infant ritual."
                ),
                "trinityChristology": (
                    "Explicit Trinitarian orthodoxy: Father, Son, and Holy Spirit eternally one God; full deity, virgin birth, "
                    "substitutionary atonement, and bodily resurrection of Jesus Christ."
                ),
                "coreDoctrines": [
                    "Believer's Baptism by Full Immersion: an outward obedience declaring prior inward faith in Christ.",
                    "Local Church Autonomy with Elder & Deacon Leadership (1 Tim 3; Titus 1).",
                    "Lord's Supper as a solemn memorial and fellowship meal proclaiming Christ's death until He comes.",
                    "Great Commission Urgency: translating Scripture and sending Ethiopian cross-cultural missionaries.",
                ],
                "ordinances": "Two ordinances: Believer's Baptism by immersion and the Lord's Supper.",
                "worshipAndPractice": (
                    "Expository preaching, inductive Bible fellowships, vernacular choir music (e.g. classic meznur & regional choirs), "
                    "clean ethical living, and holistic community transformation."
                ),
                "protestantComparison": "Core founding pillar of ECFE alongside Mekane Yesus and Meserete Kristos.",
            },
            {
                "id": "pentecostal_mulu_wongel",
                "group": "protestant",
                "badge": "Ethiopian Protestant · Pentecostal",
                "name": "Pentecostal · Full Gospel Believers' Church (Mulu Wongel)",
                "ethiopianName": "የኢትዮጵያ ሙሉ ወንጌል አማኞች ቤተ ክርስቲያን",
                "founded": "1967 (from 1960s Student Revival)",
                "keyFigures": [
                    "Ethiopian University & High School Revival Pioneers (1960s)",
                    "Addis Ababa, Nekemte & Hawassa Founders",
                ],
                "canon": "66 Books",
                "overview": (
                    "Born organically out of indigenous Ethiopian high school and university prayer revivals in the 1960s, "
                    "Mulu Wongel ('Full Gospel') is a deeply biblical, Trinitarian Pentecostal church emphasizing salvation in "
                    "Christ, Holy Spirit empowerment, spiritual gifts, healing, and resilient intercessory prayer."
                ),
                "ethiopianHistory": (
                    "Young Ethiopian students seeking authentic spiritual renewal in Addis Ababa, Nekemte, and Hawassa experienced "
                    "powerful revival around 1964–1967 and formally organized the Full Gospel Believers' Church in 1967. "
                    "Closed and severely persecuted under the Marxist Derg regime (1974–1991), churches multiplied dramatically "
                    "in secret home fellowship cells, shaping Ethiopian evangelical worship songs (Mezmur) nationwide."
                ),
                "scriptureAnchors": [
                    "Acts 1:8 — 'You will receive power when the Holy Spirit has come upon you'",
                    "Matthew 28:19 — Baptizing believers in the name of the Father, Son, and Holy Spirit",
                    "1 Corinthians 12:4–11 & 14:1 — Spiritual gifts exercised in love and order",
                ],
                "salvationDoctrine": (
                    "Justification by grace through faith in Christ's blood; distinct from Spirit baptism (empowers "
                    "believers for witness and holiness). Rejects works-salvation and affirms Trinitarian baptism."
                ),
                "trinityChristology": (
                    "Firmly Trinitarian Protestant (NOT Oneness): worships Father, Son, and Holy Spirit as three co-eternal "
                    "Persons in one divine Essence — carefully distinguishing itself from non-Trinitarian 'Jesus Only' groups."
                ),
                "coreDoctrines": [
                    "Fourfold/Full Gospel Emphasis: Jesus as Savior, Healer, Baptizer in the Holy Spirit, and Coming King.",
                    "Baptism in the Holy Spirit for bold witness, prayer, and sanctification (Acts 2; 8; 10; 19).",
                    "Continuation of Spiritual Gifts (prophecy tested by Scripture, healing, tongues with interpretation).",
                    "High view of 66-book biblical inerrancy above private impressions or visions.",
                ],
                "ordinances": "Believer's Baptism by immersion in the Triune Name (Matthew 28:19) and Holy Communion.",
                "worshipAndPractice": (
                    "Vibrant Spirit-led prayer, fasting, joyful vernacular Mezmur praise, home prayer cells, and missionary outreach."
                ),
                "protestantComparison": "Active member of the Evangelical Churches Fellowship of Ethiopia (ECFE) in full Trinitarian fellowship.",
            },
            {
                "id": "anabaptist_mkc",
                "group": "protestant",
                "badge": "Ethiopian Protestant · Anabaptist",
                "name": "Anabaptist · Meserete Kristos Church (MKC)",
                "ethiopianName": "መሠረተ ክርስቶስ ቤተ ክርስቲያን",
                "founded": "1951 (Addis Ababa) · 1959 Charter (1525 Swiss Roots)",
                "keyFigures": [
                    "Conrad Grebel & Menno Simons (1525–1536)",
                    "Ethiopian & Mennonite Relief Pioneers (1945–1959)",
                ],
                "canon": "66 Books",
                "overview": (
                    "Named from 1 Corinthians 3:11 ('The foundation is Christ'), Meserete Kristos embodies Anabaptist "
                    "discipleship: radical obedience to Jesus' Sermon on the Mount, Christ-centered biblical interpretation, "
                    "small-group accountability, and biblical peacemaking."
                ),
                "ethiopianHistory": (
                    "Mennonite medical and educational workers arrived in the mid-1940s (serving in Adama/Nazareth, Bedeno, Deder). "
                    "The first Addis Ababa congregation organized in 1951, becoming the national Meserete Kristos Church in 1959. "
                    "When churches were confiscated during 1982–1991, MKC went underground into small home cell groups — growing "
                    "over tenfold from ~5,000 members to over 50,000 by 1991!"
                ),
                "scriptureAnchors": [
                    "1 Corinthians 3:11 — No other foundation than Jesus Christ",
                    "Matthew 5–7 — The Sermon on the Mount as the ethic of Kingdom disciples",
                    "2 Corinthians 5:18–20 — Ministry of reconciliation",
                ],
                "salvationDoctrine": (
                    "Saved by grace through faith (Eph 2:8–9) resulting in visible, transformative obedience to Jesus as Lord, "
                    "community mutual aid, and integrity."
                ),
                "trinityChristology": (
                    "Trinitarian and Christocentric: Jesus is Lord and Savior in full divine-human harmony; the Old Testament "
                    "is read through the revelation of Christ."
                ),
                "coreDoctrines": [
                    "Discipleship & Daily Obedience: faith must shape speech, honesty, forgiveness, and enemy-love.",
                    "Adult / Believer's Baptism upon voluntary confession of repentance.",
                    "Peacemaking, Reconciliation & Nonviolence rooted in Christ's cross.",
                    "Voluntary Church Membership & Small-Group Cell Care.",
                ],
                "ordinances": "Believer's Baptism, Lord's Supper, and footwashing/mutual service in many congregations.",
                "worshipAndPractice": (
                    "Discipleship-cell structure, earnest prayer, pastoral care, relief/education ministries, and evangelism."
                ),
                "protestantComparison": "Key ECFE member church; shares Sola Scriptura, Trinitarian orthodoxy, and gospel salvation.",
            },
            {
                "id": "reformed_presbyterian",
                "group": "protestant",
                "badge": "Protestant · Reformed / Presbyterian",
                "name": "Reformed & Presbyterian Heritage (Bethel)",
                "ethiopianName": "ሪፎርምድ እና ፕሬስባይቴሪያን (ቤቴል ወንጌላዊት ቤተ ክርስቲያን)",
                "founded": "1536 (Geneva) · 1919 (Bethel, Western Ethiopia)",
                "keyFigures": [
                    "John Calvin",
                    "John Knox",
                    "Dr. Thomas Lambie & Western Ethiopian Bethel Elders",
                ],
                "canon": "66 Books",
                "overview": (
                    "Emphasizes the absolute sovereignty of God over creation and redemption, biblical Covenant Theology uniting "
                    "Old and New Testaments, elder-led church governance (presbyters), and joyful submission to Scripture."
                ),
                "ethiopianHistory": (
                    "Presbyterian mission work began in Western Ethiopia (Sayo/Dembi Dollo, 1919–1920s), producing the Bethel "
                    "Evangelical Church. In 1974 Bethel united with EECMY synods while leaving a lasting Reformed imprint on "
                    "Ethiopian theological seminaries, preaching, and church order."
                ),
                "scriptureAnchors": [
                    "Ephesians 1:3–14 — Chosen in Christ to the praise of His glorious grace",
                    "Romans 8:28–39 — God's unbreakable saving purpose in Christ",
                    "Titus 1:5–9 — Plurality of godly elders",
                ],
                "salvationDoctrine": (
                    "Salvation belongs entirely to the Lord from eternity to eternity — God regenerates dead hearts, grants "
                    "repentance and faith, justifies through Christ's imputed righteousness, and preserves His people."
                ),
                "trinityChristology": "Strict Westminster & Three Forms of Unity Trinitarian and Chalcedonian confession.",
                "coreDoctrines": [
                    "Westminster Confession (1646) & Heidelberg Catechism (1563) summaries.",
                    "Covenant of Grace uniting Abraham, Moses, David, and New Covenant fulfillment in Christ.",
                    "God's Sovereignty balanced with earnest human responsibility and evangelism.",
                ],
                "ordinances": "Baptism and the Lord's Supper (spiritual presence by the Holy Spirit through faith).",
                "worshipAndPractice": "Expository, doctrine-rich preaching, Psalms and hymns, ordered elder/deacon oversight.",
                "protestantComparison": "Core pillar of historic Protestantism (Reformed stream).",
            },
            {
                "id": "ecfe_fellowship",
                "group": "protestant",
                "badge": "Ethiopian Evangelical Unity",
                "name": "Evangelical Churches Fellowship of Ethiopia (ECFE)",
                "ethiopianName": "የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናት ኅብረት",
                "founded": "1976 (Addis Ababa, during Derg Persecution)",
                "keyFigures": [
                    "EECMY, EKHC, MKC, Mulu Wongel & Partner Church Leaders",
                ],
                "canon": "66 Books",
                "overview": (
                    "Formed during the crucible of Marxist persecution in 1976, ECFE binds Ethiopia's diverse evangelical "
                    "denominations together under shared biblical, Trinitarian, and Reformation essentials — proving unity "
                    "without erasing distinctive heritages."
                ),
                "ethiopianHistory": (
                    "When churches faced imprisonment and closures under the Derg, leaders of Lutheran (EECMY), Baptist (EKHC), "
                    "Anabaptist (MKC), Pentecostal (Mulu Wongel), and independent evangelical bodies formed ECFE for mutual "
                    "support, doctrinal discernment, leadership training, and united witness."
                ),
                "scriptureAnchors": [
                    "Ephesians 4:3–6 — One body, one Spirit, one Lord, one faith, one baptism",
                    "John 17:20–23 — Unity of believers grounded in truth",
                ],
                "salvationDoctrine": "Unified confession: salvation by grace alone through faith in Jesus Christ's shed blood.",
                "trinityChristology": "Strict adherence to the historic Trinity as a non-negotiable requirement for membership.",
                "coreDoctrines": [
                    "Final authority of the 66-book Holy Bible.",
                    "One God in three co-equal Persons: Father, Son, and Holy Spirit.",
                    "Cooperation in evangelism, apologetics, humanitarian relief, and religious dialogue.",
                ],
                "ordinances": "Respects member denominations' practices of Baptism and Lord's Supper.",
                "worshipAndPractice": "Joint prayer days, leadership conferences, Scripture distribution, and doctrinal oversight.",
                "protestantComparison": "Representative umbrella of Ethiopian biblical Protestantism.",
            },
            {
                "id": "eotc_educational",
                "group": "educational",
                "badge": "Educational Overview · Oriental Orthodox",
                "name": "Ethiopian Orthodox Tewahedo Church (EOTC)",
                "ethiopianName": "የኢትዮጵያ ኦርቶዶክስ ተዋሕዶ ቤተ ክርስቲያን",
                "founded": "4th Century Aksum (trad. Acts 8 & c. AD 330–340)",
                "keyFigures": [
                    "St. Frumentius (Abba Selama Kesate Birhan)",
                    "King Ezana of Aksum",
                    "The Nine Saints (5th–6th c.)",
                    "St. Yared",
                ],
                "canon": "81 Books (Narrower / Broader Ethiopian Canon)",
                "overview": (
                    "Included for accurate historical understanding: EOTC is one of the world's oldest continuous Christian "
                    "churches, preserving Ge'ez Scripture, St. Yared's sacred chant, and Ethiopian literary heritage over 1,600 years. "
                    "Belongs to the Oriental Orthodox (Non-Chalcedonian) family alongside Coptic, Syriac, and Armenian churches."
                ),
                "ethiopianHistory": (
                    "Traces first witness to the Ethiopian treasurer in Acts 8 and national church establishment around AD 330–340 "
                    "under King Ezana and Bishop Frumentius (consecrated by Athanasius of Alexandria). The Nine Saints built "
                    "monasteries and completed Ge'ez Bible translation (5th–6th c.). St. Yared composed liturgical music still "
                    "sung today; Andimta commentary flourished in Gondar and monasteries."
                ),
                "scriptureAnchors": [
                    "Acts 8:26–39 — The Ethiopian eunuch confessing Jesus Christ and being baptized",
                    "Psalm 68:31 — Historic inspiration in Ethiopian Christian memory",
                ],
                "salvationDoctrine": (
                    "Synergistic grace through faith, baptismal regeneration, participation in the Seven Sacraments, "
                    "repentance, prescribed fasting, almsgiving, and covenant faithfulness — contrasted with Protestant Sola Fide."
                ),
                "trinityChristology": (
                    "Affirms the Nicene Trinity strictly. Uses 'Tewahedo' (Miaphysite Christology — 'one united divine-human nature' "
                    "without mixing or division, following Cyril of Alexandria) rather than Chalcedon's 451 'two-nature' formula."
                ),
                "coreDoctrines": [
                    "81-Book Canon: includes 66 books plus 1 Enoch, Jubilees, Sirach, Wisdom, 1–3 Meqabyan, Judith, Tobit, and liturgical order books.",
                    "Seven Mysteries (Sacraments): Baptism (40 days boys / 80 days girls), Chrismation, Eucharist, Penance, Unction, Matrimony, Priesthood.",
                    "Veneration (Kibre / Tsega) & Intercession of St. Mary (Kidan), Angels, and Saints — worship (Siggidet / Amliko) reserved for God alone.",
                    "Tabot (sacred altar tablet) symbolizing the Ark of the Covenant at every consecrated church.",
                ],
                "ordinances": "Seven Mysteries celebrated with Ge'ez/Amharic Qidase liturgy and traditional priesthood.",
                "worshipAndPractice": "Liturgical chant (Zema), fasting seasons (over 180 days annually), feast days (Timket, Meskel), and icons.",
                "protestantComparison": (
                    "Strong shared ground: Nicene Trinity, Jesus' deity & virgin birth, historic Christian morality. "
                    "Key Protestant differences: 66 vs. 81 canon, Sola Scriptura vs. Church Tradition/Andimta, Sola Fide vs. "
                    "sacramental/fasting synergy, and Christ as sole Mediator (1 Tim 2:5) vs. saintly intercession."
                ),
            },
            {
                "id": "catholic_educational",
                "group": "educational",
                "badge": "Educational Overview · Catholic",
                "name": "Catholic Church (Roman & Ethiopian Ge'ez Rite)",
                "ethiopianName": "ካቶሊካዊት ቤተ ክርስቲያን (ሮማዊ እና ግዕዝ ሥርዓት)",
                "founded": "1st-century Rome · 1839–1846 Modern Ethiopian Mission",
                "keyFigures": [
                    "Bishop of Rome (Pope)",
                    "Thomas Aquinas (1225–1274)",
                    "St. Justino de Jacobis (1800–1860)",
                ],
                "canon": "73 Books (39 OT + 7 Deuterocanonicals + 27 NT)",
                "overview": (
                    "The largest single Christian body worldwide, governed in communion with the Pope of Rome. In Ethiopia and Eritrea, "
                    "the Ethiopian Catholic Church uniquely worships in full Catholic communion using the ancient Alexandrian/Ge'ez liturgy."
                ),
                "ethiopianHistory": (
                    "After 16th–17th century Portuguese Jesuit contacts collapsed, Capuchin and Lazarist missionaries led by Justino "
                    "de Jacobis (arrived 1839) planted the Ge'ez-rite Ethiopian Catholic Church, later establishing schools, clinics, "
                    "and the Addis Ababa, Adigrat, Emdibir, and Bahir Dar eparchies alongside Latin-rite vicariates in the south."
                ),
                "scriptureAnchors": [
                    "Matthew 16:18 — Interpreted by Catholics as foundational Petrine papal authority",
                    "Council of Trent (1545–1563) & Vatican II (1962–1965) formulations",
                ],
                "salvationDoctrine": (
                    "Grace-initiated process through Baptism, faith working through charity (meriting grace in cooperation), "
                    "sacramental absolution, and post-mortem purification (Purgatory) for believers needing final cleansing."
                ),
                "trinityChristology": "Full Nicene Trinity and Chalcedonian Two-Nature Christology.",
                "coreDoctrines": [
                    "Scripture AND Sacred Tradition interpreted authoritatively by the Papal Magisterium.",
                    "Seven Sacraments as ordinary channels of saving grace.",
                    "Transubstantiation: bread and wine become literally Christ's body and blood while retaining outward appearance.",
                    "Marian dogmas: Perpetual Virginity, Immaculate Conception, and Bodily Assumption.",
                ],
                "ordinances": "Seven Sacraments centered around the Eucharistic Sacrifice of the Mass.",
                "worshipAndPractice": "Ge'ez Rite and Roman Rite liturgy, Rosary, monastic/educational orders, and social charity.",
                "protestantComparison": (
                    "Shared: Nicene Trinity, Chalcedon, core Gospel narrative. Contrasted with the Reformation Five Solas "
                    "(Sola Scriptura vs. Magisterium; Sola Fide vs. infused faith+works; 66 vs. 73 books; sole mediation of Christ)."
                ),
            },
            {
                "id": "sda_educational",
                "group": "educational",
                "badge": "Educational Overview · Adventist",
                "name": "Seventh-day Adventist Church (SDA)",
                "ethiopianName": "ሰባተኛ ቀን አድቬንቲስት ቤተ ክርስቲያን",
                "founded": "1863 (USA, from 1844 Millerite Movement) · c. 1907 Ethiopia",
                "keyFigures": [
                    "William Miller (1844)",
                    "Ellen G. White (1827–1915)",
                    "P.N. Lindegren & Early Ethiopian Pioneers",
                ],
                "canon": "66 Books (plus Ellen G. White's writings as authoritative prophetic counsel)",
                "overview": (
                    "Distinguished by seventh-day (Saturday) Sabbath worship, healthful living, worldwide hospitals/schools "
                    "(e.g., Gimbie & Akaki in Ethiopia), and unique end-time prophecies surrounding 1844."
                ),
                "ethiopianHistory": (
                    "Entered Ethiopia in the early 20th century (c. 1907 in Eritrea and 1921–1925 in Addis Ababa, Kuyera, "
                    "and Gimbie), building respected schools, Gimbie Adventist Hospital, and Akaki Academy."
                ),
                "scriptureAnchors": [
                    "Exodus 20:8–11 — Saturday Sabbath commandment",
                    "Daniel 8:14 — Interpreted uniquely by SDA via 1844 'Investigative Judgment'",
                    "Colossians 2:16–17 / Hebrews 4:9–10 — Key Protestant passage on New Covenant Sabbath fulfillment in Christ",
                ],
                "salvationDoctrine": (
                    "Affirms salvation by grace through faith in Christ, yet ties final assurance to pre-Advent 'Investigative "
                    "Judgment' beginning in 1844 and faithful observance of the Saturday Sabbath."
                ),
                "trinityChristology": (
                    "While early 19th-century founders held semi-Arian views, official SDA doctrine since 1980 firmly affirms "
                    "the orthodox Trinity (one God in three co-eternal Persons)."
                ),
                "coreDoctrines": [
                    "Saturday Sabbath (Friday sundown to Saturday sundown) seen as mandatory End-Time test.",
                    "Investigative Judgment (1844): Christ entered the Most Holy Place in heaven in 1844 to review believers' records.",
                    "Ellen G. White regarded as an inspired end-time messenger ('Spirit of Prophecy').",
                    "Conditional Immortality ('Soul Sleep') until resurrection; annihilation of the wicked rather than eternal torment.",
                ],
                "ordinances": "Believer's Baptism by immersion and Quarterly Communion with footwashing.",
                "worshipAndPractice": "Saturday worship, vegetarian/clean-meat health reform (no pork/alcohol/coffee), education.",
                "protestantComparison": (
                    "Shares 66-book Bible, Trinity (modern SDA), and moral integrity. Evangelical Protestants differ on "
                    "Ellen White's prophetic status, Saturday law obligation (Gal 4:9–11; Col 2:16), soul sleep, and the 1844 "
                    "unfinished-atonement judgment versus Christ's completed cross work (Hebrews 10:12–14)."
                ),
            },
            {
                "id": "oneness_jesus_only_educational",
                "group": "educational",
                "badge": "Educational · Non-Trinitarian Warning",
                "name": "Oneness Pentecostalism ('Jesus Only' · ACE)",
                "ethiopianName": "ዋነስ / 'ኢየሱስ ብቻ' (የኢትዮጵያ ሐዋርያት ቤተ ክርስቲያን)",
                "founded": "1913–1916 (USA 'New Issue') · 1969 Ethiopia (ACE)",
                "keyFigures": [
                    "Frank Ewart (1914)",
                    "Teklemariam Gezahegne (1969 Ethiopia)",
                    "UPCI / ACE (2001–2004 Schism)",
                ],
                "canon": "66 Books",
                "overview": (
                    "Often called 'Jesus Only' (ሐዋርያት ቤተ ክርስቲያን / ACE). Unlike Mulu Wongel or historic Pentecostals, "
                    "Oneness teaches Modalism — rejecting the eternal Trinity of Father, Son, and Holy Spirit — and makes "
                    "re-baptism using 'Jesus' name only' plus speaking in tongues necessary for salvation."
                ),
                "ethiopianHistory": (
                    "Introduced to Ethiopia in 1969 by Teklemariam Gezahegne via the United Pentecostal Church International "
                    "(UPCI), organizing as the Apostolic Church of Ethiopia (ACE). Between 2001–2004 ACE fractured with UPCI "
                    "over further Christological disputes. Because Oneness denies the Trinity, ECFE does not recognize ACE as Protestant."
                ),
                "scriptureAnchors": [
                    "Matthew 28:19 — Jesus commands baptism in the singular Name of Father, Son, AND Holy Spirit",
                    "Matthew 3:16–17 — Father speaks from heaven, Son stands in Jordan, Spirit descends as a dove simultaneously",
                    "John 17:5 — Jesus prays to the Father sharing pre-creation glory with Him",
                    "2 Corinthians 13:14 — Apostolic Trinitarian benediction",
                ],
                "salvationDoctrine": (
                    "Teaches a three-step salvation formula: Repentance + Water Baptism 'in Jesus' name only' (Acts 2:38) + "
                    "Receiving the Holy Ghost evidenced by tongues — treating Trinitarian Christians as unsaved unless re-baptized."
                ),
                "trinityChristology": (
                    "MODALISM (ancient Sabellianism): claims Father, Son, and Spirit are merely three temporary masks or titles "
                    "of a single Person, Jesus — denying that the Son eternally communed with the Father (John 1:1–2; 17:24)."
                ),
                "coreDoctrines": [
                    "Rejection of the Trinity as 'three gods' (a misunderstanding — Trinitarians worship ONE God in three Persons).",
                    "Re-baptism requirement: rejects Matthew 28:19 Trinitarian wording in favor of Acts 2:38 formula.",
                    "Salvation-essential tongues requirement.",
                ],
                "ordinances": "Water baptism solely in the phrase 'in the name of Jesus' and Lord's Supper.",
                "worshipAndPractice": "Passionate evangelism and modest holiness rules, paired with exclusive sectarian claims.",
                "protestantComparison": (
                    "FUNDAMENTAL DOCTRINAL DIVIDE: Historic Protestant, Orthodox, and Catholic Christianity all agree on the "
                    "biblical Trinity revealed at Christ's baptism (Matt 3:16–17) and Great Commission (Matt 28:19). In Acts, "
                    "'in the name of Jesus' means by Christ's authority — it never cancels Jesus' explicit command in Matt 28:19."
                ),
            },
            {
                "id": "watchtower_jw_educational",
                "group": "educational",
                "badge": "Educational · Non-Trinitarian Clarification",
                "name": "Jehovah's Witnesses (Watch Tower Society)",
                "ethiopianName": "የይሖዋ ምሥክሮች (ለትምህርት ንጽጽር)",
                "founded": "1870s (Charles Taze Russell, USA) · 1931 Name Adopted",
                "keyFigures": [
                    "Charles Taze Russell",
                    "Joseph F. Rutherford",
                ],
                "canon": "New World Translation (66 books with disputed Christological edits)",
                "overview": (
                    "Included purely for clear apologetic awareness: while using Christian vocabulary, Watch Tower theology "
                    "denies the Trinity, denies Christ's eternal deity, and views the Holy Spirit as an impersonal energy."
                ),
                "ethiopianHistory": "Present since mid-20th century in urban Ethiopia; legally registered in 1991 after Derg restriction.",
                "scriptureAnchors": [
                    "John 1:1 — 'And the Word WAS God' (NWT alters this without Greek manuscript basis to 'a god')",
                    "John 8:58 & 20:28 — Jesus accepts 'My Lord and my God!' and claims 'Before Abraham was, I AM'",
                    "Hebrews 1:6–8 — God commands angels to worship the Son and addresses the Son: 'Your throne, O God'",
                ],
                "salvationDoctrine": (
                    "Divides believers into 144,000 heavenly rulers and a 'great crowd' earning Paradise earth via Watch Tower loyalty; "
                    "denies Christ's physical resurrection (claims His body dissolved) and rejects eternal judgment."
                ),
                "trinityChristology": (
                    "Modern Arianism: teaches Jesus was God's first created angel (Archangel Michael), not eternal Almighty God."
                ),
                "coreDoctrines": [
                    "Rejection of the Trinity and Jesus' full eternal deity.",
                    "Refusal of blood transfusions (based on misreading Acts 15 / Leviticus 17).",
                    "1914 invisible return of Christ teaching & historical failed end-date predictions (1914, 1925, 1975).",
                ],
                "ordinances": "Annual Memorial where only the tiny 'anointed' class partakes of bread and wine.",
                "worshipAndPractice": "Kingdom Hall meetings and door-to-door distribution of Watch Tower literature.",
                "protestantComparison": (
                    "Outside historic Christianity: Scripture unambiguously reveals Jesus Christ as eternal Creator God (Col 1:16; "
                    "John 1:1–3; Titus 2:13) and offers eternal life freely to EVERY believer in Him (John 3:16; 1 John 5:11–13)."
                ),
            },
        ],
        creeds_and_pillars=[
            {
                "id": "apostles_creed",
                "category": "Historic Ecumenical Creed",
                "title": "The Apostles' Creed (c. 2nd–4th Century)",
                "scriptureRefs": "1 Cor 15:3–8; Matt 28:19; Rom 10:9–10",
                "body": (
                    "I believe in God, the Father Almighty, Creator of heaven and earth.\n\n"
                    "And in Jesus Christ, His only Son, our Lord, who was conceived by the Holy Spirit, "
                    "born of the Virgin Mary, suffered under Pontius Pilate, was crucified, died and was buried; "
                    "He descended to the dead; on the third day He rose again from the dead; He ascended into heaven, "
                    "and is seated at the right hand of God the Father Almighty; from there He will come to judge the living and the dead.\n\n"
                    "I believe in the Holy Spirit, the holy universal Church, the communion of saints, "
                    "the forgiveness of sins, the resurrection of the body, and the life everlasting. Amen.\n\n"
                    "Study Note: Used for centuries as the baptismal confession of the early Church, summarizing the core Gospel narrative shared by all faithful Christians."
                ),
            },
            {
                "id": "nicene_creed",
                "category": "Historic Ecumenical Creed (325 / 381 AD)",
                "title": "The Nicene-Constantinopolitan Creed (Trinity Standard)",
                "scriptureRefs": "John 1:1–14; Col 1:15–20; 2 Cor 13:14; Heb 1:1–8",
                "body": (
                    "Drafted at Nicaea (325 AD) against Arius — who claimed the Son was a created being — and completed at "
                    "Constantinople (381 AD) affirming the full deity of the Holy Spirit:\n\n"
                    "• One God: Father Almighty, Maker of heaven and earth, of all things visible and invisible.\n"
                    "• One Lord Jesus Christ: 'Only-begotten Son of God, begotten of the Father before all ages — "
                    "God from God, Light from Light, true God from true God, begotten not made, of ONE SUBSTANCE (homoousios) with the Father; through Him all things were made.'\n"
                    "• Incarnation & Redemption: 'For us and for our salvation He came down from heaven, was incarnate by the Holy Spirit and the Virgin Mary, became truly human, was crucified under Pontius Pilate, rose on the third day according to the Scriptures.'\n"
                    "• The Holy Spirit: 'Lord and Giver of life, who proceeds from the Father, who with the Father and the Son together is worshiped and glorified, who spoke through the prophets.'\n\n"
                    "Why it matters today: Both Ethiopian Orthodox, Catholic, and Evangelical Protestant churches confess Nicaea; rejecting it marks departures such as Arianism (JW) and Modalism ('Jesus Only')."
                ),
            },
            {
                "id": "chalcedon_tewahedo_guide",
                "category": "Christology Clarification (451 AD)",
                "title": "Person of Christ: Chalcedon vs. Miaphysite (Tewahedo)",
                "scriptureRefs": "John 1:14; Phil 2:5–11; Col 2:9; Heb 4:14–15",
                "body": (
                    "Every orthodox Christian confesses Jesus is BOTH fully God and fully human — NOT a mixture producing "
                    "a half-god, and NOT two separate sons.\n\n"
                    "• Chalcedonian Formula (451 AD — Protestants, Catholics, Eastern Orthodox): One divine Person (Hypostasis) "
                    "existing 'in two natures (divine and human), without confusion, without change, without division, without separation.'\n"
                    "• Oriental Orthodox / Ethiopian 'Tewahedo' Formula (Miaphysite — following Cyril of Alexandria): Speaks of "
                    "'one united nature of God the Word incarnate' (Tewahedo = united), explicitly rejecting both Eutyches (who dissolved Jesus' humanity) and Nestorius (who divided Christ into two persons).\n\n"
                    "Modern Ecumenical Insight: Careful theological dialogues show that both formulas guard the same truth — Jesus' full deity AND full humanity remained intact in one Lord — though terminology split the church in AD 451."
                ),
            },
            {
                "id": "trinity_pillar",
                "category": "Systematic Theology Pillar 1",
                "title": "God the Holy Trinity: Three Persons, One Essence",
                "scriptureRefs": "Deut 6:4; Isa 48:16; Matt 3:16–17; Matt 28:19; John 14:16–26; Eph 2:18",
                "body": (
                    "Christianity is strictly monotheistic ('The LORD our God is one LORD', Deut 6:4) yet reveals that this "
                    "one eternal God exists as three distinct, co-equal, co-eternal Persons:\n"
                    "1. The Father is God (1 Cor 8:6), sends the Son (John 3:16), and speaks at Christ's baptism (Matt 3:17).\n"
                    "2. The Son, Jesus Christ, is fully God (John 1:1; 20:28), prays to the Father (John 17), and becomes incarnate.\n"
                    "3. The Holy Spirit is fully God (Acts 5:3–4; 1 Cor 3:16), speaks, intercedes, and sanctifies believers.\n\n"
                    "Biblical Guardrails:\n"
                    "• Reject Tritheism (three separate gods).\n"
                    "• Reject Modalism ('Oneness' claiming God merely wore 3 masks sequentially).\n"
                    "• Reject Subordinationism/Arianism (claiming Jesus or the Spirit is a lesser creature)."
                ),
            },
            {
                "id": "scripture_canon_pillar",
                "category": "Systematic Theology Pillar 2",
                "title": "Scripture Alone (Sola Scriptura) & Why the 66-Book Canon",
                "scriptureRefs": "Luke 24:44; 2 Tim 3:15–17; 2 Pet 1:20–21; Rev 22:18–19",
                "body": (
                    "1. Divine Inspiration & Authority: All Scripture is God-breathed (theopneustos) and carries ultimate "
                    "authority over church traditions, synods, dreams, and preachers (Gal 1:8).\n"
                    "2. Old Testament Canon (39 Books): Jesus affirmed the exact Hebrew Bible division — Law, Prophets, and Writings "
                    "(Luke 24:44; Abel to Zechariah in Matt 23:35), matching Protestant 39 OT books. Neither Jesus nor the Apostles ever "
                    "quoted Judith, Tobit, or Maccabees as 'It is written' Scripture (though Jude quotes a true prophecy in 1 Enoch "
                    "as Paul quotes Greek poets in Acts 17).\n"
                    "3. New Testament Canon (27 Books): Recognized through apostolic authorship, early church-wide reception, and "
                    "doctrinal coherence with the Gospel."
                ),
            },
            {
                "id": "salvation_grace_pillar",
                "category": "Systematic Theology Pillar 3",
                "title": "Salvation: Justification by Faith vs. Sanctification",
                "scriptureRefs": "Rom 3:23–26; Rom 5:1; 2 Cor 5:21; Eph 2:8–10; Titus 3:5; Jas 2:14–26",
                "body": (
                    "Protestant theology carefully distinguishes two inseparable blessings in Christ so believers neither boast "
                    "in works nor abuse grace:\n\n"
                    "• Justification (Declared Righteous ONCE): Because Jesus bore our sin on the cross and lived in perfect "
                    "obedience, God credits Christ's righteousness to everyone who trusts Him (2 Cor 5:21; Rom 4:5–8). "
                    "Our legal guilt before God is finished forever ('It is finished!', John 19:30).\n"
                    "• Sanctification (Made Holy PROGRESSIVELY): Once justified and born again by the Spirit, believers grow in "
                    "holiness, prayer, love, fasting, generosity, and endurance (Phil 2:12–13). Works NEVER buy salvation (Eph 2:8–9), "
                    "but living faith ALWAYS bears loving fruit (Jas 2:17)."
                ),
            },
            {
                "id": "holy_spirit_church_pillar",
                "category": "Systematic Theology Pillar 4",
                "title": "Holy Spirit, Spiritual Gifts, Church & Second Coming",
                "scriptureRefs": "1 Cor 12–14; Gal 5:22–23; Heb 10:24–25; 1 Thess 4:13–18; Rev 21–22",
                "body": (
                    "• The Holy Spirit convicts the world of sin, regenerates believers (John 3:5–8), seals them (Eph 1:13), "
                    "produces Christlike character ('fruit of the Spirit', Gal 5:22–23), and gives spiritual gifts strictly for "
                    "building up the Church (1 Cor 12:7; 14:26).\n"
                    "• All claimed prophecy, dreams, or miracles MUST be tested by written Scripture (1 Thess 5:20–21; 1 John 4:1).\n"
                    "• The Church is the Body of Christ across every tribe and tongue (Rev 5:9), stewarding Baptism, the Lord's "
                    "Supper, preaching, and mercy until Jesus returns visibly in glory to judge the world and renew creation."
                ),
            },
        ],
        glossary=[
            {
                "term": "Trinity (ሥላሴ / Sillaasee)",
                "refs": "Matt 28:19; 2 Cor 13:14",
                "definition": "The biblical truth that there is one eternal God existing in three co-equal, co-eternal Persons — Father, Son, and Holy Spirit — sharing one divine essence without division or confusion.",
            },
            {
                "term": "Justification (ጽድቅ / Qajeelummaa)",
                "refs": "Rom 3:24–28; 5:1",
                "definition": "God's instantaneous legal declaration that a believing sinner is forgiven and counted completely righteous solely on account of Jesus Christ's blood and obedience.",
            },
            {
                "term": "Grace (ጸጋ / Ayyaana)",
                "refs": "Eph 2:8–9; Rom 11:6",
                "definition": "God's completely free, unmerited favor shown toward undeserving sinners through Jesus Christ — never earned by human merit, birth, or ritual.",
            },
            {
                "term": "Atonement (ማስተስረያ / Araara)",
                "refs": "Isa 53:5–6; Rom 3:25; Heb 9:12",
                "definition": "Christ's sacrificial death in the place of sinners, absorbing God's just wrath against sin, washing guilt away, and reconciling humanity to God.",
            },
            {
                "term": "Sola Scriptura (መጽሐፍ ቅዱስ ብቻ)",
                "refs": "2 Tim 3:16–17; Mark 7:7–13",
                "definition": "The Reformation principle that the 66-book Bible alone is God's infallible Word and the final court of appeal over church traditions, councils, and leaders.",
            },
            {
                "term": "Sanctification (ቅድስና / Qulqullaa'uu)",
                "refs": "1 Thess 4:3; Gal 5:22–25",
                "definition": "The lifelong process in which the Holy Spirit transforms justified believers into the likeness of Christ in thought, holiness, and love.",
            },
            {
                "term": "Incarnation (ሥጋዌ / Foon Uffachuu)",
                "refs": "John 1:14; Phil 2:6–8",
                "definition": "The eternal Son of God taking on complete human nature (body and soul) through the Virgin Mary without ever ceasing to be Almighty God.",
            },
            {
                "term": "Covenant (ቃል ኪዳን / Kakuu)",
                "refs": "Gen 12:1–3; Jer 31:31–34; Luke 22:20",
                "definition": "A solemn, sacred bond established by God with His people (Noah, Abraham, Israel, David), culminating in the New Covenant sealed in Jesus' blood.",
            },
            {
                "term": "Modalism / Sabellianism",
                "refs": "Refuted by John 17:5; Matt 3:16–17",
                "definition": "A non-Trinitarian teaching claiming Father, Son, and Spirit are merely three shifting masks/roles of one single Person (central error of 'Oneness / Jesus Only' groups).",
            },
            {
                "term": "Miaphysite / Tewahedo",
                "refs": "Alexandrian 5th-c. Terminology",
                "definition": "Ethiopic/Cyrillian Christology ('one united divine-human nature' without mixture), distinguishing Oriental Orthodox (EOTC) phrasing from Chalcedon's 451 'two-nature' wording.",
            },
            {
                "term": "Sacrament / Ordinance",
                "refs": "Matt 28:19; 1 Cor 11:23–26",
                "definition": "Sacred outward signs instituted directly by Jesus Christ: Baptism (entry into covenant fellowship) and the Lord's Supper (remembering and communing in His sacrifice).",
            },
            {
                "term": "Canon (ቀኖና / Qanoonaa)",
                "refs": "Luke 24:44; Jude 3",
                "definition": "Literally 'measuring rod': the recognized collection of Spirit-inspired books (66 in Protestant Bibles; 73 Catholic; 81 EOTC).",
            },
        ],
        matrix=[
            {
                "topic": "Nature of God (Trinity)",
                "protestant": "Nicene Trinity: 1 God in 3 co-equal Persons (Father, Son, Spirit)",
                "eotc": "Nicene Trinity (same core confession)",
                "catholic": "Nicene Trinity (same core confession)",
                "sda": "Nicene Trinity (affirmed officially in 1980)",
                "oneness": "Rejects Trinity (Modalism: Jesus wears 3 roles/titles)",
            },
            {
                "topic": "Person of Christ",
                "protestant": "Chalcedonian: 1 Person in 2 unmixed natures (fully God & man)",
                "eotc": "Tewahedo (Miaphysite): 1 united divine-human nature without confusion",
                "catholic": "Chalcedonian: 1 Person in 2 natures",
                "sda": "Fully divine & human (early pioneers semi-Arian; modern Trinitarian)",
                "oneness": "Denies eternal distinct Sonship prior to Bethlehem",
            },
            {
                "topic": "Final Authority",
                "protestant": "Sola Scriptura — 66 canonical books alone",
                "eotc": "Scripture (81 books) + Apostolic Tradition & Andimta commentary",
                "catholic": "Scripture (73 books) + Sacred Tradition + Papal Magisterium",
                "sda": "66 books + Ellen G. White as 'Spirit of Prophecy'",
                "oneness": "66 books filtered through Acts 2:38 modalist lens",
            },
            {
                "topic": "Bible Canon",
                "protestant": "66 Books (39 OT + 27 NT)",
                "eotc": "81 Books (adds Enoch, Jubilees, Meqabyan, Sirach, etc.)",
                "catholic": "73 Books (includes 7 OT Deuterocanonicals)",
                "sda": "66 Books",
                "oneness": "66 Books",
            },
            {
                "topic": "Salvation & Justification",
                "protestant": "By Grace Alone through Faith Alone (Eph 2:8–9); works are fruit",
                "eotc": "Grace + Faith + Sacraments, Fasting, Alms & Saints' prayers",
                "catholic": "Grace + Infused Faith + Sacraments + Charity; Purgatory",
                "sda": "Grace + Faith + 1844 Investigative Judgment & Sabbath",
                "oneness": "3-step legalism: Repent + Jesus-only Baptism + Tongues",
            },
            {
                "topic": "Baptism Formula & Meaning",
                "protestant": "In Father, Son & Holy Spirit (Matt 28:19); sign of covenant/faith",
                "eotc": "Triune immersion/effusion (infants: day 40 boys / 80 girls)",
                "catholic": "Triune Baptism (removes Original Sin)",
                "sda": "Triune immersion for professing believers",
                "oneness": "Re-baptizes everyone using ONLY 'Jesus' name' as salvation requisite",
            },
            {
                "topic": "Lord's Supper / Eucharist",
                "protestant": "Spiritual communion / memorial of Christ's finished cross",
                "eotc": "Real transformation of bread & wine into Christ's Body & Blood",
                "catholic": "Transubstantiation; sacrificial re-presentation",
                "sda": "Memorial with footwashing",
                "oneness": "Memorial with footwashing",
            },
            {
                "topic": "Mary & the Saints",
                "protestant": "Honored as blessed examples; prayer directed to God alone (1 Tim 2:5)",
                "eotc": "High veneration, intercession (Amalaj), covenant of St. Mary (Kidan)",
                "catholic": "Immaculate Conception, Assumption, invocation & intercession",
                "sda": "No intercession of Mary or saints; Christ sole Mediator",
                "oneness": "No intercession of Mary or saints",
            },
            {
                "topic": "Worship Day & Dietary Rules",
                "protestant": "Lord's Day (Sunday resurrection celebration); freedom in Christ (Col 2:16)",
                "eotc": "Sunday + reverence for Saturday; OT-style clean foods & 180+ fast days",
                "catholic": "Sunday obligation; Lent/Friday penance",
                "sda": "Strict Saturday Sabbath & clean-food health laws",
                "oneness": "Sunday worship; strict holiness dress rules",
            },
            {
                "topic": "After Death & Eternity",
                "protestant": "Believer immediately with Christ (2 Cor 5:8); final resurrection & judgment",
                "eotc": "Intermediate soul state, prayers/memorials (Teskar), final judgment",
                "catholic": "Heaven, Purgatory cleansing, or Hell; final resurrection",
                "sda": "Unconscious 'soul sleep' until resurrection; annihilation of wicked",
                "oneness": "Immediate intermediate state; final resurrection",
            },
        ],
    )


def _am_data() -> dict:
    return _pack(
        meta={
            "perspective": "ወንጌላዊ ፕሮቴስታንት ጥልቅ የመጽሐፍ ቅዱስና የቤተ ክርስቲያን ታሪክ መመሪያ",
            "summary": (
                "ለወንጌላዊ ፕሮቴስታንት አማኞችና የመጽሐፍ ቅዱስ ተማሪዎች የተዘጋጀ ጥልቅ ታሪካዊና ሥነ መለኮታዊ መመሪያ። "
                "የፕሮቴስታንት ተሐድሶንና የኢትዮጵያ ወንጌላዊ አብያተ ክርስቲያናትን (መካነ ኢየሱስ፣ ቃለ ሕይወት፣ ሙሉ ወንጌል፣ መሠረተ ክርስቶስ፣ ቤቴል፣ ኅብረት) "
                "ታሪክና ትምህርት፣ የቀድሞ የሃይማኖት መግለጫዎችን፣ ዋና የእምነት ምሰሶዎችንና የትምህርት መዝገበ ቃላትን ከሌሎች ትውፊቶች ጋር በትክክለኛ ማስረጃ ያቀርባል።"
            ),
            "sources": [
                "የኒቅያ የሃይማኖት መግለጫ (325 / 381 ዓ.ም) እና የኬልቄዶን ውሳኔ (451 ዓ.ም)",
                "የተሐድሶ መግለጫዎች፡ የአውግስቡርግ (1530)፣ የሽላይትሃይም (1527)፣ የዌስትሚኒስተር (1646)",
                "የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናት ኅብረት (ECFE, 1976) የጋራ የእምነት አቋም",
                "የመካነ ኢየሱስ (1959)፣ የቃለ ሕይወት (1927)፣ የመሠረተ ክርስቶስ (1951) እና የሙሉ ወንጌል (1967) ታሪካዊ መዛግብት",
                "የኢትዮጵያ ኦርቶዶክስ ተዋሕዶ 81 መጻሕፍት ትውፊት እና ዓለም አቀፍ ታሪካዊ መረጃዎች",
            ],
        },
        traditions=[
            {
                "id": "reformation_solas",
                "group": "protestant",
                "badge": "የፕሮቴስታንት መሠረት",
                "name": "የፕሮቴስታንት ተሐድሶ እና አምስቱ መሠረቶች (Five Solas)",
                "ethiopianName": "Protestant Reformation & Five Solas",
                "founded": "ጥቅምት 1517 (ዊተንበርግ፣ ዙሪክ፣ ጄኔቫ)",
                "keyFigures": ["ማርቲን ሉተር", "ኡልሪክ ዝዊንግሊ", "ጆን ካልቪን", "ዊሊያም ቲንዴል"],
                "canon": "66 መጻሕፍት (39 ብሉይ + 27 አዲስ)",
                "overview": "በ16ኛው ክፍለ ዘመን የተነሣው ተሐድሶ አዲስ ሃይማኖት ሳይሆን፣ ቤተ ክርስቲያንን ወደ ሐዋርያዊው የመጽሐፍ ቅዱስ እውነት፣ በእምነት ወደሚገኝ የጸጋ ድነት እና ወደ አንድ አማላጅ ኢየሱስ ክርስቶስ የመለሰ መንፈሳዊ መነቃቃት ነው።",
                "ethiopianHistory": "መጽሐፍ ቅዱስን በሕዝብ ቋንቋ የማንበብ የተሐድሶ መርሕ በአቡ ሩሚ የአማርኛ ትርጉም (1840) እና በኦኔሲሞስ ነሲብና በአስቴር ጋኖ የኦሮምኛ ትርጉም (1899) በኩል ወደ ኢትዮጵያ ደርሶ የወንጌላውያን አብያተ ክርስቲያናትን መሠረት ጣለ።",
                "scriptureAnchors": [
                    "2 ጢሞቴዎስ 3፡16-17 — እያንዳንዱ መጽሐፍ በእግዚአብሔር መንፈስ የተጻፈ ሙሉ በቂ ነው",
                    "ኤፌሶን 2፡8-9 — ድነት በጸጋ በእምነት እንጂ በሥራ አይደለም",
                    "ሮሜ 3፡21-28 — ሰው ያለ ሕግ ሥራ በእምነት ብቻ ይጸድቃል",
                    "1 ጢሞቴዎስ 2፡5 — በእግዚአብሔርና በሰው መካከል ያለው አንድ አማላጅ ኢየሱስ ክርስቶስ ብቻ ነው",
                ],
                "salvationDoctrine": "ኃጢአተኞች በራሳቸው በጎ ሥራ ወይም በቀኖና ሳይሆን፣ በክርስቶስ የተፈጸመ የመስቀል ሥራ ላይ በመታመን ብቻ ይጸድቃሉ፤ መልካም ሥራ ግን የድነት ፍሬ ነው (ገላ 5፡6)።",
                "trinityChristology": "የኒቅያ (325/381) እና የኬልቄዶን (451) እምነትን ሙሉ በሙሉ ይቀበላል፡ አንድ እግዚአብሔር በሦስት አካላት (አብ፣ ወልድ፣ መንፈስ ቅዱስ)።",
                "coreDoctrines": [
                    "ሶላ ስክሪፕቱራ (መጽሐፍ ቅዱስ ብቻ)፡ 66ቱ መጻሕፍት የመጨረሻና የማይሳሳት ሥልጣን አላቸው።",
                    "ሶላ ግራቲያ (በጸጋ ብቻ)፡ መዳን ሙሉ በሙሉ የእግዚአብሔር ነፃ ስጦታ ነው።",
                    "ሶላ ፊዴ (በእምነት ብቻ)፡ ጽድቅ የሚገኘው በክርስቶስ በማመን ብቻ ነው።",
                    "ሶሉስ ክሪስቱስ (ክርስቶስ ብቻ)፡ ብቸኛው አዳኝና አማላጅ ኢየሱስ ክርስቶስ ነው።",
                    "ሶሊ ዴኦ ግሎሪያ (ክብር ለእግዚአብሔር ብቻ)፡ የአማኝ ሕይወት፣ ሥራና አምልኮ ለእግዚአብሔር ክብር ይውላል።",
                ],
                "ordinances": "በክርስቶስ የተሠሩ ሁለት ምሥጢራት/ሥርዓቶች፡ ጥምቀት (ማቴ 28፡19) እና የጌታ እራት (1 ቆሮ 11፡23-26)።",
                "worshipAndPractice": "በሕዝብ ቋንቋ ስብከት፣ የመጽሐፍ ቅዱስ ትምህርት፣ መንፈሳዊ መዝሙር እና ርኅራኄ የተሞላበት አገልግሎት።",
                "protestantComparison": "የመላው ወንጌላዊ ፕሮቴስታንት ቤተ እምነት የጋራ መሠረት።",
            },
            {
                "id": "eecmy_lutheran",
                "group": "protestant",
                "badge": "የኢትዮጵያ ፕሮቴስታንት · ሉተራን",
                "name": "ሉተራን · የኢትዮጵያ ወንጌላዊት ቤተ ክርስቲያን መካነ ኢየሱስ (EECMY)",
                "ethiopianName": "Ethiopian Evangelical Church Mekane Yesus",
                "founded": "ጥር 1959 (ሚሲዮን 1866)",
                "keyFigures": ["ኦኔሲሞስ ነሲብ", "አስቴር ጋኖ", "ቄስ ገብረ-ኤዎስጣቴዎስ ዘሚካኤል", "ቄስ ጉዲና ቱምሳ (1979 ሰማዕት)"],
                "canon": "66 መጻሕፍት",
                "overview": "ከ12 ሚሊዮን በላይ አማኞች ያሏት ከዓለም ትላልቅ ሉተራን አብያተ ክርስቲያናት አንዷ ስትሆን፣ 'ሁለንተናዊ አገልግሎት' (ወንጌልን ከትምህርት፣ ከጤናና ከልማት ጋር አጣምሮ ለሙሉ ሰው መድረስ) በሚለው ሥነ መለኮቷ ትታወቃለች።",
                "ethiopianHistory": "ከ1866 የስዊድን እና ከ1927 የጀርመን ሚሲዮናውያን ጋር የኢትዮጵያውያን አገልጋዮች (ኦኔሲሞስ ነሲብና አስቴር ጋኖ 1899 ሙሉ የኦሮምኛ መጽሐፍ ቅዱስን ተረጎሙ) ሲኖዶሶችን አቋቋሙ። በ1959 ብሔራዊ ቤተ ክርስቲያን ሆና ተደራጀች። በ1972 የታወቀውን የሁለንተናዊ አገልግሎት ደብዳቤ ጻፈች፤ ዋና ጸሐፊዋ ቄስ ጉዲና ቱምሳም በ1979 በደርግ ዘመን ሰማዕት ሆኑ።",
                "scriptureAnchors": [
                    "ሮሜ 1፡16-17 — ጻድቅ በእምነት በሕይወት ይኖራል",
                    "ገላትያ 2፡16 — ሰው በኢየሱስ ክርስቶስ በማመን ይጸድቃል",
                    "ማቴዎስ 25፡35-40 — የተራበውንና የታመመውን መርዳት ለክርስቶስ ማገልገል ነው",
                ],
                "salvationDoctrine": "ሕግ ኃጢአትን ያሳያል፤ ወንጌል ግን በክርስቶስ ነፃ ይቅርታን ያበሥራል። አማኝ በጸጋ የጸደቀ ቢሆንም በየዕለቱ በንስሐና በፍቅር ያድጋል።",
                "trinityChristology": "የኒቅያና የኬልቄዶን ሥላሴያዊና ክርስቶሎጂያዊ እምነትን በጥብቅ ትጠብቃለች።",
                "coreDoctrines": [
                    "የአውግስቡርግ የእምነት መግለጫ (1530) እና የሉተር ትንሹ ትምህርተ ክርስቶስ።",
                    "ሁለንተናዊ አገልግሎት፡ የነፍስ ድነትና የሥጋ ፍትሕ/ልማት አብረው ይሄዳሉ።",
                    "ጥምቀት የእግዚአብሔር የጸጋ ቃል ኪዳን ምልክት (ለሕፃናትም ሆነ ለአዋቂዎች ይሰጣል)።",
                    "ቅዱስ ቁርባን፡ የክርስቶስ ሥጋና ደም በኅብስቱና በወይኑ ውስጥ በእምነት መንፈሳዊ መገኘት አለው።",
                ],
                "ordinances": "ጥምቀት (የቃል ኪዳን ጥምቀት) እና ቅዱስ ቁርባን።",
                "worshipAndPractice": "በአማርኛ፣ በኦሮምኛና በብዙ የኢትዮጵያ ቋንቋዎች ሥርዓታዊም ሆነ መንፈሳዊ መነቃቃት ያለው አምልኮ።",
                "protestantComparison": "የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናት ኅብረት (ECFE) መሥራች አባል።",
            },
            {
                "id": "baptist_kale_heywet",
                "group": "protestant",
                "badge": "የኢትዮጵያ ፕሮቴስታንት · ባፕቲስት",
                "name": "ባፕቲስት · የኢትዮጵያ ቃለ ሕይወት ቤተ ክርስቲያን (EKHC)",
                "ethiopianName": "Ethiopian Kale Heywet Church",
                "founded": "1927 (SIM ወደ ኢትዮጵያ) · 1937–41 መነቃቃት",
                "keyFigures": ["ዶ/ር ቶማስ ላምቢ", "የወላይታ፣ የካምባታና የሃዲያ ቀዳሚ ሽማግሌዎች"],
                "canon": "66 መጻሕፍት",
                "overview": "ከ10,000 በላይ አጥቢያዎች ያሏት፣ በጠንካራ የመጽሐፍ ቅዱስ ጥናት፣ በግል ዳግም ልደት፣ በአማኞች ጥምቀት እና በስፋት ወንጌልን በመላክ የምትታወቅ ታላቅ የኢትዮጵያ ወንጌላዊ ቤተ ክርስቲያን ናት።",
                "ethiopianHistory": "በ1927 SIM ወደ ደቡብ ኢትዮጵያ ገባ። በ1937 ጣሊያን የውጭ ሚሲዮናውያንን ሲያባርር ጥቂት የወላይታና የካምባታ አማኞች ብቻ ነበሩ። በመከራና በእስር ውስጥ ኢትዮጵያውያን ሽማግሌዎች ወንጌሉን በወላይታ፣ በካምባታ፣ በሃዲያ፣ በሲዳማና በጋሞ-ጎፋ አሰራጭተው በአራት ዓመት ውስጥ በአስር ሺዎች አደጉ!",
                "scriptureAnchors": [
                    "ሐዋ 2፡38-41 — ንስሐ ግቡና በግል እምነት ተጠመቁ",
                    "ሮሜ 6፡3-4 — ከክርስቶስ ጋር በጥምቀት መቀበርና ለአዲስ ሕይወት መነሣት",
                    "2 ጢሞ 2፡2 — የታመነ የመጽሐፍ ቅዱስ ትምህርት ለሌሎች ማስተላለፍ",
                ],
                "salvationDoctrine": "ግልጽ የሆነ የግል ንስሐና ዳግም ልደት (ዮሐ 3፡3-7)፤ ድነት በዘር ወይም በሕፃንነት ሥርዓት ሳይሆን በግል እምነት ብቻ ይገኛል።",
                "trinityChristology": "ሙሉ ሥላሴያዊና ኬልቄዶናዊ እምነትን የምትመሰክር ወንጌላዊ ቤተ ክርስቲያን።",
                "coreDoctrines": [
                    "በመጥለቅ የአዋቂ አማኝ ጥምቀት፡ ከዳነ በኋላ የሚፈጸም የመታዘዝ ምልክት።",
                    "በሽማግሌዎችና በዲያቆናት የሚመራ የአጥቢያ ጉባኤ አስተዳደር (1 ጢሞ 3)።",
                    "ቅዱስ ቁርባን የጌታን ሞት ለማሰብ የሚከበር መታሰቢያና ኅብረት።",
                    "ታላቁ ተልእኮ፡ ወንጌል ወዳልደረሰባቸው ሕዝቦች ሚሲዮናውያንን መላክ።",
                ],
                "ordinances": "በውኃ መጥለቅ የአማኝ ጥምቀት እና የጌታ እራት።",
                "worshipAndPractice": "የመጽሐፍ ቅዱስ ማብራሪያ ስብከት፣ የቤት ትምህርት፣ የመዘምራን ኅብረት እና የማኅበረሰብ አገልግሎት።",
                "protestantComparison": "የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናት ኅብረት (ECFE) ዋና መሥራች ምሰሶ።",
            },
            {
                "id": "pentecostal_mulu_wongel",
                "group": "protestant",
                "badge": "የኢትዮጵያ ፕሮቴስታንት · ጰንጤቆስጤ",
                "name": "ጰንጤቆስጤ · የኢትዮጵያ ሙሉ ወንጌል አማኞች ቤተ ክርስቲያን",
                "ethiopianName": "Full Gospel Believers' Church (Mulu Wongel)",
                "founded": "1967 (ከ1960ዎቹ የተማሪዎች መነቃቃት)",
                "keyFigures": ["የ1960ዎቹ የአዲስ አበባ፣ የነቀምቴና የሀዋሳ ተማሪ ቀዳሚዎች"],
                "canon": "66 መጻሕፍት",
                "overview": "በ1960ዎቹ በኢትዮጵያውያን ወጣቶችና የዩኒቨርሲቲ ተማሪዎች መንፈሳዊ ረሃብና ጸሎት የተወለደች፣ ሙሉ በሙሉ መጽሐፍ ቅዱሳዊና ሥላሴያዊ የጰንጤቆስጤ ቤተ ክርስቲያን ናት።",
                "ethiopianHistory": "በ1964–1967 በአዲስ አበባ፣ ነቀምቴና ሀዋሳ ወጣቶች መካከል የመንፈስ ቅዱስ መነቃቃት ታይቶ በ1967 ተመሠረተች። በደርግ ዘመን (1974–1991) አብያተ ክርስቲያናት ሲዘጉና አማኞች ሲታሰሩ በየቤቱ ጸሎትና በመዝሙር በመላው ኢትዮጵያ ተስፋፋች።",
                "scriptureAnchors": [
                    "ሐዋ 1፡8 — መንፈስ ቅዱስ በወረደባችሁ ጊዜ ኃይልን ትቀበላላችሁ",
                    "ማቴ 28፡19 — በአብ በወልድና በመንፈስ ቅዱስ ስም ማጥመቅ",
                    "1 ቆሮ 12፡4-11 እና 14 — የመንፈስ ቅዱስ ስጦታዎች በሥርዓትና በፍቅር",
                ],
                "salvationDoctrine": "ድነት በክርስቶስ ደም በጸጋ በእምነት ብቻ ይገኛል፤ የመንፈስ ቅዱስ ሙላት ደግሞ ለምስክርነት ኃይል ያስታጥቃል።",
                "trinityChristology": "ሙሉ ሥላሴያዊ ፕሮቴስታንት ('ኢየሱስ ብቻ' ከሚለው ትምህርት በግልጽ የተለየ)።",
                "coreDoctrines": [
                    "ኢየሱስ ክርስቶስ አዳኝ፣ ፈዋሽ፣ በመንፈስ ቅዱስ አጥማቂ እና ዳግም የሚመጣ ንጉሥ ነው።",
                    "ለምስክርነትና ለቅድስና በመንፈስ ቅዱስ መሞላት (ሐዋ 2)።",
                    "የመንፈስ ስጦታዎች ሁሉ በተጻፈው የእግዚአብሔር ቃል መመዘን አለባቸው (1 ተሰ 5፡20-21)።",
                ],
                "ordinances": "በአብ፣ በወልድና በመንፈስ ቅዱስ ስም የአማኝ ጥምቀት (ማቴ 28፡19) እና ቅዱስ ቁርባን።",
                "worshipAndPractice": "ሞቅ ያለ ጸሎት፣ ጾም፣ የኢትዮጵያ ወንጌላውያን መዝሙር ቅርስ፣ የቤት ኅብረት እና ወንጌል ስርጭት።",
                "protestantComparison": "የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናት ኅብረት (ECFE) ንቁ ሥላሴያዊ አባል።",
            },
            {
                "id": "anabaptist_mkc",
                "group": "protestant",
                "badge": "የኢትዮጵያ ፕሮቴስታንት · አናባፕቲስት",
                "name": "አናባፕቲስት · መሠረተ ክርስቶስ ቤተ ክርስቲያን (MKC)",
                "ethiopianName": "Meserete Kristos Church",
                "founded": "1951 (አዲስ አበባ) · 1959 ብሔራዊ (1525 ስዊስ)",
                "keyFigures": ["ኮንራድ ግሬበል እና ሜኖ ሲሞንስ (1525)", "የኢትዮጵያና የሜኖናይት ቀዳሚዎች"],
                "canon": "66 መጻሕፍት",
                "overview": "ከ1 ቆሮ 3፡11 ('መሠረቱ ክርስቶስ ነው') ስሟን የወሰደች፣ በተራራው ስብከት መሠረት ኢየሱስን በየዕለቱ መከተልን፣ የቤት ኅብረት ደቀ መዝሙርነትንና መጽሐፍ ቅዱሳዊ ሰላምን የምታጎላ ቤተ ክርስቲያን ናት።",
                "ethiopianHistory": "በ1940ዎቹ የሜኖናይት የሕክምናና የትምህርት አገልግሎት (ናዝሬት/አዳማ፣ ደደር፣ በደኖ) ተጀምሮ በ1951 አዲስ አበባ የመጀመሪያው ጉባኤ ተተከለ። በደርግ ዘመን (1982–1991) አብያተ ክርስቲያናቱ ሲዘጉ በድብቅ የቤት ሴሎች ከ5,000 ወደ 50,000+ አደገች።",
                "scriptureAnchors": [
                    "1 ቆሮንቶስ 3፡11 — ከኢየሱስ ክርስቶስ በቀር ሌላ መሠረት የለም",
                    "ማቴዎስ 5–7 — የተራራው ስብከት የደቀ መዝሙር የሕይወት መመሪያ",
                    "2 ቆሮ 5፡18-20 — የእርቅና የሰላም አገልግሎት",
                ],
                "salvationDoctrine": "በጸጋ በእምነት የሚገኝ ድነት (ኤፌ 2፡8-9) ከዕለታዊ የደቀ መዝሙርነት ፍቅርና ታማኝነት ጋር።",
                "trinityChristology": "ሥላሴያዊ እና ክርስቶስን ማዕከል ያደረገ መጽሐፍ ቅዱሳዊ አተረጓጎም።",
                "coreDoctrines": [
                    "ክርስቶስን በዕለታዊ ኑሮ፣ በታማኝነትና በፍቅር መከተል።",
                    "በግል ንስሐና እምነት ላይ የተመሠረተ የአዋቂ አማኝ ጥምቀት።",
                    "መጽሐፍ ቅዱሳዊ ሰላም፣ እርቅ እና እርስ በርስ መረዳዳት።",
                ],
                "ordinances": "የአማኝ ጥምቀት፣ የጌታ እራት እና እግር ማጠብ/የፍቅር አገልግሎት።",
                "worshipAndPractice": "የቤት ሴል ደቀ መዝሙርነት፣ ጸሎት፣ ትምህርትና ሰብዓዊ ርኅራኄ።",
                "protestantComparison": "የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናት ኅብረት (ECFE) ዋና አባል።",
            },
            {
                "id": "reformed_presbyterian",
                "group": "protestant",
                "badge": "ፕሮቴስታንት · ሪፎርምድ / ፕሬስባይቴሪያን",
                "name": "ሪፎርምድ እና ፕሬስባይቴሪያን (ቤቴል)",
                "ethiopianName": "Presbyterian & Bethel Evangelical Heritage",
                "founded": "1536 (ጄኔቫ) · 1919 (ምዕራብ ኢትዮጵያ ቤቴል)",
                "keyFigures": ["ጆን ካልቪን", "ጆን ኖክስ", "የምዕራብ ኢትዮጵያ ቤቴል አባቶች"],
                "canon": "66 መጻሕፍት",
                "overview": "የእግዚአብሔርን ሉዓላዊ ጸጋ፣ የብሉይና የአዲስ ኪዳንን አንድነት (Covenant Theology) እና በሽማግሌዎች የሚመራ የቤተ ክርስቲያን ሥርዓትን ያጎላል።",
                "ethiopianHistory": "በምዕራብ ኢትዮጵያ (ሳዮ/ደምቢ ዶሎ) በ1919–1920ዎቹ የቤቴል ወንጌላዊት ቤተ ክርስቲያን ተተክሎ በ1974 ከመካነ ኢየሱስ ሲኖዶሶች ጋር ተዋሕዷል።",
                "scriptureAnchors": [
                    "ኤፌሶን 1፡3-14 — ለጸጋው ክብር በክርስቶስ መመረጥ",
                    "ሮሜ 8፡28-39 — የእግዚአብሔር የማይለወጥ የማዳን ዓላማ",
                ],
                "salvationDoctrine": "ድነት ከመጀመሪያ እስከ መጨረሻ የእግዚአብሔር ሉዓላዊ ጸጋ ነው፤ በክርስቶስ ጽድቅ የጸደቁት እስከ መጨረሻው ይጠበቃሉ።",
                "trinityChristology": "ጥብቅ የኒቅያ፣ የኬልቄዶን እና የዌስትሚኒስተር ሥላሴያዊ መግለጫ።",
                "coreDoctrines": [
                    "የዌስትሚኒስተር (1646) እና የሃይደልበርግ (1563) የእምነት መግለጫዎች።",
                    "በብሉይና በአዲስ ኪዳን የሚቀጥለው አንድ የእግዚአብሔር የጸጋ ቃል ኪዳን።",
                    "በሽማግሌዎች (Presbyters) የሚመራ ሥርዓታዊ አስተዳደር።",
                ],
                "ordinances": "ጥምቀት እና ቅዱስ ቁርባን (በመንፈስ ቅዱስ የሚፈጸም መንፈሳዊ ኅብረት)።",
                "worshipAndPractice": "ቃል-ተኮር ስብከት፣ መዝሙረ ዳዊትና ትምህርታዊ አምልኮ።",
                "protestantComparison": "የታሪካዊው ፕሮቴስታንት ተሐድሶ መሠረታዊ ዘርፍ።",
            },
            {
                "id": "ecfe_fellowship",
                "group": "protestant",
                "badge": "የኢትዮጵያ ወንጌላውያን አንድነት",
                "name": "የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናት ኅብረት (ECFE)",
                "ethiopianName": "Evangelical Churches Fellowship of Ethiopia",
                "founded": "1976 (በደርግ ዘመን አዲስ አበባ)",
                "keyFigures": ["የመካነ ኢየሱስ፣ የቃለ ሕይወት፣ የመሠረተ ክርስቶስና የሙሉ ወንጌል መሪዎች"],
                "canon": "66 መጻሕፍት",
                "overview": "በስደትና በመከራ ወቅት በ1976 የተመሠረተ፣ ከ30 በላይ ሥላሴያዊ የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናትን በጋራ መጽሐፍ ቅዱሳዊ እምነት የሚያስተሳስር ታላቅ ኅብረት።",
                "ethiopianHistory": "በ1974–1991 ዘመነ ደርግ ወቅት አብያተ ክርስቲያናት እርስ በርስ ለመደጋገፍ፣ በቃሉ ትምህርት ለመጽናትና በአንድነት ለመመስከር አቋቋሙት።",
                "scriptureAnchors": ["ኤፌ 4፡3-6 — አንድ አካል፣ አንድ መንፈስ፣ አንድ ጌታ፣ አንድ እምነት"],
                "salvationDoctrine": "በክርስቶስ ደም በጸጋ በእምነት መዳን የሁሉም አባላት የጋራ የእምነት መሠረት ነው።",
                "trinityChristology": "አባል ለመሆን በአብ፣ በወልድና በመንፈስ ቅዱስ ሥላሴ ማመን ግዴታ ነው።",
                "coreDoctrines": [
                    "የ66ቱ መጻሕፍት የበላይ ሥልጣን።",
                    "የኒቅያ ሥላሴ እምነት።",
                    "በወንጌል ስርጭት፣ በሰብዓዊ እርዳታና በስህተት ትምህርት መከላከል መተባበር።",
                ],
                "ordinances": "የአባል አብያተ ክርስቲያናትን የጥምቀትና የቅዱስ ቁርባን ሥርዓት ያከብራል።",
                "worshipAndPractice": "የጋራ የጸሎት ጉባኤዎች፣ የመሪዎች ሥልጠናና አገራዊ ምስክርነት።",
                "protestantComparison": "የኢትዮጵያ ወንጌላዊ ፕሮቴስታንት አብያተ ክርስቲያናት የጋራ ጥላ።",
            },
            {
                "id": "eotc_educational",
                "group": "educational",
                "badge": "ለትምህርት · ምሥራቅ ኦርቶዶክስ",
                "name": "የኢትዮጵያ ኦርቶዶክስ ተዋሕዶ ቤተ ክርስቲያን (EOTC)",
                "ethiopianName": "Ethiopian Orthodox Tewahedo Church",
                "founded": "4ኛው ክፍለ ዘመን አክሱም (ሐዋ 8፤ ~330–340 ዓ.ም)",
                "keyFigures": ["አባ ሰላማ ከሣቴ ብርሃን (ፍሬምናጦስ)", "ንጉሥ ኢዛና", "ተስዓቱ ቅዱሳን", "ቅዱስ ያሬድ"],
                "canon": "81 መጻሕፍት (ሄኖክ፣ ኩፋሌ፣ ሲራክ፣ መቃብያንን ጨምሮ)",
                "overview": "ከ1,600 ዓመታት በላይ የግዕዝ ቅዳሴን፣ የቅዱስ ያሬድን ዜማ እና የኢትዮጵያን ጥንታዊ ክርስቲያናዊ ሥነ ጽሑፍ ጠብቃ የቆየች የምሥራቅ ኦርቶዶክስ (Non-Chalcedonian) ቤተ ክርስቲያን ናት።",
                "ethiopianHistory": "መነሻዋን ከሐዋ 8 ከኢትዮጵያዊው ጃንደረባ እና በ~330–340 ዓ.ም በንጉሥ ኢዛና ዘመን በአባ ሰላማ (በአትናቴዎስ ተሹሞ) ከተመሠረተችው የአክሱም ቤተ ክርስቲያን ትወስዳለች። ተስዓቱ ቅዱሳን ገዳማትንና የግዕዝ ትርጉምን አስፋፉ፤ ቅዱስ ያሬድ ዜማውን ደረሰ።",
                "scriptureAnchors": ["ሐዋ 8፡26-39 — ኢትዮጵያዊው ጃንደረባ ኢየሱስን አምኖ መጠመቁ"],
                "salvationDoctrine": "ጸጋን፣ እምነትን፣ ሰባቱን ምሥጢራተ ቤተ ክርስቲያን፣ ጾምን፣ ምጽዋትንና የቅዱሳንን ምልጃ ያጣመረ ትምህርት — ከፕሮቴስታንቱ 'በእምነት ብቻ' (Sola Fide) ይለያል።",
                "trinityChristology": "የኒቅያን ሥላሴ ትመሰክራለች። በክርስቶሎጂ የኬልቄዶንን 'ሁለት ባሕርይ' አባባል በመተው 'ተዋሕዶ' (ያለ መቀላቀልና ያለ መለያየት በአንድ አካል አንድ ባሕርይ) ትላለች።",
                "coreDoctrines": [
                    "81 የመጽሐፍ ቅዱስ ቀኖና (66ቱን + ሄኖክ፣ ኩፋሌ፣ መቃብያን፣ ሲራክ ወዘተ ያካትታል)።",
                    "ሰባቱ ምሥጢራተ ቤተ ክርስቲያን (ጥምቀት በ40/80 ቀን፣ ሜሮን፣ ቁርባን፣ ንስሐ፣ ቀንዲል፣ ተክሊል፣ ክህነት)።",
                    "ለእመቤታችን ማርያምና ለቅዱሳን የሚሰጥ ክብርና ምልጃ (አምልኮ ለእግዚአብሔር ብቻ መሆኑን ትናገራለች)።",
                    "ታቦት (የቃል ኪዳኑ ታቦት ምሳሌ) በእያንዳንዱ መቅደስ።",
                ],
                "ordinances": "ሰባቱ ምሥጢራትና የግዕዝ/አማርኛ ቅዳሴ።",
                "worshipAndPractice": "የያሬድ ዜማ፣ ከ180 በላይ የጾም ቀናት፣ ጥምቀት፣ መስቀል እና የአንድምታ ትርጓሜ።",
                "protestantComparison": "በሥላሴና በኢየሱስ አምላክነት ትስማማለች፤ በቀኖና (81 vs 66)፣ በትውፊት ሥልጣን (vs መጽሐፍ ቅዱስ ብቻ)፣ በድነት (vs በእምነት ብቻ) እና በአንድ አማላጅ ክርስቶስ (1 ጢሞ 2፡5) ትለያለች።",
            },
            {
                "id": "catholic_educational",
                "group": "educational",
                "badge": "ለትምህርት · ካቶሊክ",
                "name": "ካቶሊካዊት ቤተ ክርስቲያን (ሮማዊ እና ግዕዝ ሥርዓት)",
                "ethiopianName": "Roman & Ethiopian Catholic Church",
                "founded": "ጥንታዊት ሮም · 1839–1846 በኢትዮጵያ",
                "keyFigures": ["የሮም ጳጳስ (ፓፓ)", "ቶማስ አኩዊናስ", "ቅዱስ ጁስቲን ደ ያኮቢስ"],
                "canon": "73 መጻሕፍት",
                "overview": "በሮም ሊቀ ጳጳስ ሥር የምትመራ ትልቋ ዓለም አቀፍ ቤተ ክርስቲያን ስትሆን፣ በኢትዮጵያም የግዕዝ ቅዳሴ የምትጠቀም ካቶሊካዊት ቤተ ክርስቲያን አላት።",
                "ethiopianHistory": "ከ16ኛው ክ/ዘ በኋላ በ1839 በጁስቲን ደ ያኮቢስ የግዕዝ ሥርዓት ያለው የኢትዮጵያ ካቶሊክ ተደራጀ።",
                "scriptureAnchors": ["ማቴ 16፡18 — ለፓፓው ሥልጣን መሠረት አድርጋ ትተረጉመዋለች"],
                "salvationDoctrine": "በጥምቀት፣ በእምነት፣ በፍቅር ሥራ፣ በምሥጢራትና ከሞት በኋላ በመንጽሔ (Purgatory) የሚፈጸም የድነት ሂደት።",
                "trinityChristology": "የኒቅያ ሥላሴና የኬልቄዶን ሁለት ባሕርይ እምነት።",
                "coreDoctrines": [
                    "መጽሐፍ ቅዱስ + ቅዱስ ትውፊት + የፓፓው የማይሳሳት ሥልጣን።",
                    "73 መጻሕፍት እና ሰባቱ ምሥጢራት።",
                    "ኅብስቱና ወይኑ በመሠረታቸው ወደ ክርስቶስ ሥጋና ደም ይለወጣሉ (Transubstantiation)።",
                    "ስለ ማርያም ንጽሕና (Immaculate Conception) እና እርገት (Assumption) የሚነገሩ ትምህርቶች።",
                ],
                "ordinances": "ሰባቱ ምሥጢራት እና ቅዳሴ።",
                "worshipAndPractice": "የግዕዝና የላቲን ሥርዓት፣ የጸሎት ዘዴዎች እና የትምህርት/ሕክምና አገልግሎት።",
                "protestantComparison": "ሥላሴን ትመሰክራለች፤ ከአምስቱ የተሐድሶ መሠረቶች (መጽሐፍ ቅዱስ ብቻ፣ እምነት ብቻ፣ 66 መጻሕፍት፣ መንጽሔ አለመኖር) ትለያለች።",
            },
            {
                "id": "sda_educational",
                "group": "educational",
                "badge": "ለትምህርት · አድቬንቲስት",
                "name": "ሰባተኛ ቀን አድቬንቲስት ቤተ ክርስቲያን (SDA)",
                "ethiopianName": "Seventh-day Adventist Church",
                "founded": "1863 (አሜሪካ ከ1844) · ~1907 በኢትዮጵያ",
                "keyFigures": ["ዊሊያም ሚለር", "ኤለን ጂ. ዋይት (Ellen G. White)"],
                "canon": "66 መጻሕፍት (+ የኤለን ጂ. ዋይት ጽሑፎች)",
                "overview": "በቅዳሜ ሰንበት አከባበር፣ በጤናና በትምህርት ተቋማት (ግምቢ፣ አቃቂ) እና በ1844 'የምርመራ ፍርድ' ትምህርት የምትታወቅ ቤተ እምነት ናት።",
                "ethiopianHistory": "በ20ኛው ክፍለ ዘመን መጀመሪያ ወደ ኢትዮጵያ ገብታ ትምህርት ቤቶችንና የግምቢ ሆስፒታልን ገንብታለች።",
                "scriptureAnchors": ["ዘጸ 20፡8-11 — የቅዳሜ ሰንበት", "ዳን 8፡14 — ከ1844 ጋር ታገናኘዋለች (vs ቆላ 2፡16-17፤ ዕብ 10፡12-14)"],
                "salvationDoctrine": "በክርስቶስ በጸጋ መዳንን ብትናገርም፣ ከ1844 ጀምሮ በሰማይ 'የምርመራ ፍርድ' እየተካሄደ ነው፣ የቅዳሜ ሰንበትም የመጨረሻው ዘመን መለኪያ ነው ትላለች።",
                "trinityChristology": "የጥንት መስራቾች በሥላሴ ቢከራከሩም ከ1980 ጀምሮ የSDA መደበኛ ትምህርት የኒቅያ ሥላሴን ይቀበላል።",
                "coreDoctrines": [
                    "ከዓርብ ማታ እስከ ቅዳሜ ማታ የቅዳሜ ሰንበት አከባበር።",
                    "የ1844 የምርመራ ፍርድ (Investigative Judgment) እና የሰማይ መቅደስ ትምህርት።",
                    "የኤለን ጂ. ዋይት ጽሑፎች እንደ 'የትንቢት መንፈስ' ሥልጣን መታየታቸው።",
                    "ነፍስ ከሞት በኋላ እስከ ትንሣኤ ድረስ ትተኛለች (Soul Sleep) እና የኃጢአተኞች መጥፋት።",
                ],
                "ordinances": "በመጥለቅ ጥምቀት እና በየሩብ ዓመቱ ከእግር ማጠብ ጋር የሚከበር ቁርባን።",
                "worshipAndPractice": "የቅዳሜ አምልኮ፣ የአሳማ/አልኮል/ቡና ክልከላ እና የትምህርት አገልግሎት።",
                "protestantComparison": "66ቱን መጻሕፍትና የዛሬውን ሥላሴ ትጋራለች፤ ነገር ግን የክርስቶስ የመስቀል ሥራ በ19ኛው ክ/ዘ ሳይሆን በመስቀል ላይ ሙሉ በሙሉ 'ተፈጸመ' (ዕብ 10፡12-14)፣ ኤለን ዋይት ከቃሉ በላይ አይደለችም፣ ሰንበታትም በክርስቶስ ተፈጽመዋል (ቆላ 2፡16-17)።",
            },
            {
                "id": "oneness_jesus_only_educational",
                "group": "educational",
                "badge": "ለትምህርት · ሥላሴን የማይቀበል",
                "name": "ዋነስ ጰንጤቆስጤ ('ኢየሱስ ብቻ' · ሐዋርያት / ACE)",
                "ethiopianName": "Apostolic Church of Ethiopia (Oneness)",
                "founded": "1913–1916 (አሜሪካ) · 1969 በኢትዮጵያ",
                "keyFigures": ["ተክለማርያም ገዛኸኝ (1969)", "UPCI (2001–2004 መከፋፈል)"],
                "canon": "66 መጻሕፍት",
                "overview": "'ኢየሱስ ብቻ' ወይም 'የኢትዮጵያ ሐዋርያት ቤተ ክርስቲያን' (ACE) ይባላል። አብ፣ ወልድና መንፈስ ቅዱስ ዘላለማዊ ሦስት አካላት መሆናቸውን (ሥላሴን) ስለሚክድ ከታሪካዊ ፕሮቴስታንትና ከECFE ውጭ ነው።",
                "ethiopianHistory": "በ1969 በተክለማርያም ገዛኸኝ በUPCI በኩል ገብቶ ACE ተባለ። በ2001–2004 በክርስቶሎጂ ክርክር ከUPCI ጋር ተከፋፈለ።",
                "scriptureAnchors": [
                    "ማቴ 28፡19 — በአብ፣ በወልድና በመንፈስ ቅዱስ ስም ማጥመቅ",
                    "ማቴ 3፡16-17 — አብ ከሰማይ ሲናገር፣ ወልድ በዮርዳኖስ ቆሞ መንፈስ ቅዱስ በአንድ ጊዜ ወረደ",
                    "ዮሐ 17፡5 — ኢየሱስ ዓለም ሳይፈጠር ከአብ ጋር የነበረውን ክብር ይጠይቃል",
                ],
                "salvationDoctrine": "ድነት በእምነት ብቻ ሳይሆን 'በኢየሱስ ስም ብቻ' ዳግም መጠመቅና በልሳን መናገር ግዴታ ነው ይላሉ።",
                "trinityChristology": "ሞዳሊዝም (Modalism)፡ 'አብ'፣ 'ወልድ' እና 'መንፈስ ቅዱስ' የአንድ አካል (የኢየሱስ) ሦስት ሚናዎች እንጂ ዘላለማዊ ሦስት አካላት አይደሉም በማለት ሥላሴን ይክዳሉ።",
                "coreDoctrines": [
                    "የኒቅያ ሥላሴን መካድ።",
                    "የማቴ 28፡19ን ሥላሴያዊ ጥምቀት ውድቅ አድርጎ በሐዋ 2፡38 'በኢየሱስ ስም' መጠመቅን ግዴታ ማድረግ።",
                    "በልሳን አለመናገር ድነት እንደሌለ መቁጠር።",
                ],
                "ordinances": "'በኢየሱስ ስም ብቻ' ጥምቀትና የጌታ እራት።",
                "worshipAndPractice": "በቅዱስነት ልማድና በወንጌል ስርጭት የሚተጋ፣ ነገር ግን ሌሎች ክርስቲያኖችን ካልተጠመቁ እንዳልዳኑ የሚቆጥር።",
                "protestantComparison": "መሠረታዊ ልዩነት፡ ፕሮቴስታንት፣ ኦርቶዶክስና ካቶሊክ ሁሉ መጽሐፍ ቅዱሳዊውን ሥላሴ ይቀበላሉ። በሐዋርያት ሥራ 'በኢየሱስ ስም' መባሉ በክርስቶስ ሥልጣን መሆኑን ያሳያል እንጂ የማቴ 28፡19ን የኢየሱስ ትእዛዝ አይሽርም።",
            },
            {
                "id": "watchtower_jw_educational",
                "group": "educational",
                "badge": "ለትምህርት · ሥላሴን የማይቀበል ማብራሪያ",
                "name": "የይሖዋ ምሥክሮች (Watch Tower)",
                "ethiopianName": "Jehovah's Witnesses",
                "founded": "1870ዎቹ (ቻርልስ ራስል) · 1931",
                "keyFigures": ["ቻርልስ ቴዝ ራስል", "ጆሴፍ ራዘርፎርድ"],
                "canon": "New World Translation (በክርስቶስ አምላክነት ላይ የተለወጠ ትርጉም)",
                "overview": "የክርስትና ቃላትን ቢጠቀሙም የኢየሱስን ዘላለማዊ አምላክነትና ሥላሴን ስለሚክዱ በትክክል ለመለየት ለትምህርት ተካቷል።",
                "ethiopianHistory": "ከ20ኛው ክፍለ ዘመን አጋማሽ ጀምሮ በከተሞች ውስጥ የሚገኝ እንቅስቃሴ።",
                "scriptureAnchors": [
                    "ዮሐ 1፡1 — 'ቃልም እግዚአብሔር ነበረ' (ያለ ግሪክ ማስረጃ 'አንድ አምላክ ነበር' ብለው ቀይረውታል)",
                    "ዮሐ 20፡28 — ቶማስ ኢየሱስን 'ጌታዬ አምላኬም!' አለው",
                ],
                "salvationDoctrine": "144,000 ሰማያዊ ተስፈኞችና ምድራዊ ተስፈኞች ብለው ይከፍላሉ፤ ደም መውሰድን ይከለክላሉ።",
                "trinityChristology": "አርዮሳዊነት (Arianism)፡ ኢየሱስ የመላእክት አለቃ ሚካኤል የተፈጠረ ፍጡር ነው እንጂ ዘላለማዊ ሁሉን ቻይ አምላክ አይደለም ይላሉ።",
                "coreDoctrines": ["ሥላሴንና የኢየሱስን ዘላለማዊ አምላክነት መካድ", "መንፈስ ቅዱስ ኃይል እንጂ አካል አይደለም ማለት"],
                "ordinances": "ዓመታዊ መታሰቢያ።",
                "worshipAndPractice": "የቤት ለቤት የመጽሔት ስርጭትና የመንግሥት አዳራሽ ስብሰባ።",
                "protestantComparison": "ከታሪካዊ ክርስትና ውጭ ነው፡ መጽሐፍ ቅዱስ ኢየሱስ ክርስቶስን ፈጣሪና ዘላለማዊ አምላክ አድርጎ ይገልጻል (ቆላ 1፡16፤ ዮሐ 1፡1-3፤ ቲቶ 2፡13)።",
            },
        ],
        creeds_and_pillars=[
            {
                "id": "apostles_creed",
                "category": "ታሪካዊ የሃይማኖት መግለጫ",
                "title": "የሐዋርያት የሃይማኖት መግለጫ (Apostles' Creed)",
                "scriptureRefs": "1 ቆሮ 15፡3-8፤ ማቴ 28፡19፤ ሮሜ 10፡9-10",
                "body": (
                    "ሰማይንና ምድርን በፈጠረ በሁሉን ቻይ በእግዚአብሔር አብ አምናለሁ።\n\n"
                    "በአንድ ልጁ በጌታችን በኢየሱስ ክርስቶስም አምናለሁ፤ እርሱም በመንፈስ ቅዱስ ተፀንሶ ከድንግል ማርያም ተወለደ፣ "
                    "በጴንጤናዊው በጲላጦስ ዘመን መከራን ተቀበለ፣ ተሰቀለ፣ ሞተ፣ ተቀበረም፤ ወደ ሙታን ስፍራ ወረደ፤ በሦስተኛውም ቀን ከሙታን ተነሣ፤ "
                    "ወደ ሰማይ ዐረገ፤ በሁሉን ቻይ በእግዚአብሔር አብ ቀኝ ተቀምጧል፤ ከዚያም በሕያዋንና በሙታን ላይ ሊፈርድ ይመጣል።\n\n"
                    "በመንፈስ ቅዱስም፣ በቅድስት ዓለም አቀፍ ቤተ ክርስቲያን፣ በቅዱሳን ኅብረት፣ በኃጢአት ስርየት፣ በሥጋ ትንሣኤ እና በዘላለም ሕይወት አምናለሁ። አሜን።"
                ),
            },
            {
                "id": "nicene_creed",
                "category": "የኒቅያ ጉባኤ (325 / 381 ዓ.ም)",
                "title": "የኒቅያ-ቁስጥንጥንያ የሃይማኖት መግለጫ (የሥላሴ መለኪያ)",
                "scriptureRefs": "ዮሐ 1፡1-14፤ ቆላ 1፡15-20፤ 2 ቆሮ 13፡14፤ ዕብ 1፡1-8",
                "body": (
                    "በ325 ዓ.ም አርዮስ 'ወልድ ፍጡር ነው' ያለውን የስህተት ትምህርት ለመመከትና በ381 ዓ.ም የመንፈስ ቅዱስን አምላክነት ለማጽናት የተቀመጠ መሠረታዊ መግለጫ፡\n\n"
                    "• አንድ እግዚአብሔር፡ ሰማይንና ምድርን የሚታየውንና የማይታየውን የፈጠረ ሁሉን ቻይ አብ።\n"
                    "• አንድ ጌታ ኢየሱስ ክርስቶስ፡ 'ዓለም ሳይፈጠር ከአብ የተወለደ አንድ የእግዚአብሔር ልጅ፤ ከብርሃን የተገኘ ብርሃን፣ ከእውነተኛ አምላክ የተገኘ እውነተኛ አምላክ፤ የተወለደ እንጂ ያልተፈጠረ፣ በባሕርዩ ከአብ ጋር አንድ (homoousios) የሆነ'።\n"
                    "• መንፈስ ቅዱስ፡ 'ሕይወትን የሚሰጥ ጌታ፣ ከአብ የሰረጸ፣ ከአብና ከወልድ ጋር በአንድነት የሚሰገድለትና የሚመሰገን፣ በነቢያትም የተናገረ'።"
                ),
            },
            {
                "id": "chalcedon_tewahedo_guide",
                "category": "ክርስቶሎጂ (451 ዓ.ም)",
                "title": "የክርስቶስ ማንነት፡ ኬልቄዶን እና ተዋሕዶ (Miaphysite)",
                "scriptureRefs": "ዮሐ 1፡14፤ ፊልጵ 2፡5-11፤ ቆላ 2፡9",
                "body": (
                    "ታሪካዊ ክርስቲያኖች ሁሉ ኢየሱስ ክርስቶስ በአንድ ጊዜ ፍጹም አምላክና ፍጹም ሰው መሆኑን ይመሰክራሉ።\n\n"
                    "• የኬልቄዶን ቀመር (ፕሮቴስታንት፣ ካቶሊክ፣ ምሥራቃዊ ኦርቶዶክስ)፡ ኢየሱስ 'በአንድ አካል፣ በሁለት ባሕርያት (መለኮታዊና ሰብዓዊ) ያለ መቀላቀል፣ ያለ መለወጥ፣ ያለ መከፋፈልና ያለ መለያየት' የኖረ አንድ ክርስቶስ ነው።\n"
                    "• የኢትዮጵያ ኦርቶዶክስ 'ተዋሕዶ' ቀመር፡ የቄርሎስ ዘእስክንድርያን ቋንቋ ተከትሎ መለኮትና ትስብእት ያለ መቀላቀልና ያለ መለያየት 'ተዋሕደው' አንድ አካል አንድ ባሕርይ ሆኑ ይላል — የአውጣኪን (ሰውነቱ ጠፋ) እና የንስጥሮስን (ሁለት አካል) ስህተት በእኩልነት ይቃወማል።"
                ),
            },
            {
                "id": "salvation_grace_pillar",
                "category": "ሥነ መለኮት ምሰሶ",
                "title": "ድነት፡ በእምነት መጽደቅ እና በመንፈስ መቀደስ",
                "scriptureRefs": "ሮሜ 3፡23-26፤ 2 ቆሮ 5፡21፤ ኤፌ 2፡8-10፤ ያዕ 2፡14-26",
                "body": (
                    "ፕሮቴስታንት ሁለት ተያያዥ ነገር ግን ልዩ የሆኑ የክርስቶስ ስጦታዎችን ይለያል፡\n\n"
                    "1. መጽደቅ (Justification — በአንድ ጊዜ)፡ ኢየሱስ ኃጢአታችንን በመስቀል ላይ ስለተሸከመ፣ በእርሱ የሚያምን ሁሉ በክርስቶስ ጽድቅ ፊት ለፊት ጻድቅ ተብሎ ይቆጠራል (2 ቆሮ 5፡21)።\n"
                    "2. መቀደስ (Sanctification — ቀጣይ ሕይወት)፡ በጸጋ የዳነ አማኝ በመንፈስ ቅዱስ እየተመራ በፍቅር፣ በቅድስና፣ በጾምና በበጎ ሥራ ያድጋል። መልካም ሥራ ድነትን አይገዛም፣ ግን እውነተኛ እምነት ሁልጊዜ መልካም ፍሬ ያፈራል!"
                ),
            },
        ],
        glossary=[
            {"term": "ሥላሴ (Trinity)", "refs": "ማቴ 28፡19፤ 2 ቆሮ 13፡14", "definition": "አንድ ዘላለማዊ እግዚአብሔር በሦስት እኩልና ዘላለማዊ አካላት (አብ፣ ወልድ፣ መንፈስ ቅዱስ) የመኖሩ መጽሐፍ ቅዱሳዊ እውነት።"},
            {"term": "ጽድቅ / መጽደቅ (Justification)", "refs": "ሮሜ 3፡24-28፤ 5፡1", "definition": "በክርስቶስ በሚያምን ኃጢአተኛ ላይ በክርስቶስ ደም ምክንያት ከእግዚአብሔር የሚሰጥ ነፃ የፍርድ መጽዳትና ጽድቅ ተብሎ መቆጠር።"},
            {"term": "ጸጋ (Grace)", "refs": "ኤፌ 2፡8-9", "definition": "ለማይገባው ኃጢአተኛ በክርስቶስ የሚሰጥ ነፃና ያልተከፈለ የእግዚአብሔር በጎ ፈቃድ።"},
            {"term": "ማስተስረያ (Atonement)", "refs": "ኢሳ 53፡5-6፤ ዕብ 9፡12", "definition": "ክርስቶስ በመስቀል ላይ ስለ ኃጢአታችን በመሞት ከእግዚአብሔር ጋር ያስታረቀበት የተፈጸመ መሥዋዕት።"},
            {"term": "መጽሐፍ ቅዱስ ብቻ (Sola Scriptura)", "refs": "2 ጢሞ 3፡16-17", "definition": "66ቱ መጻሕፍት የእምነትና የሕይወት የመጨረሻና የማይሳሳት መመዘኛ መሆናቸው።"},
            {"term": "ቅድስና / መቀደስ (Sanctification)", "refs": "ገላ 5፡22-25፤ 1 ተሰ 4፡3", "definition": "በጸጋ የዳነ አማኝ በመንፈስ ቅዱስ ወደ ክርስቶስ መልክ የሚለወጥበት ቀጣይ ጉዞ።"},
            {"term": "ሥጋዌ (Incarnation)", "refs": "ዮሐ 1፡14፤ ፊልጵ 2፡6-8", "definition": "ዘላለማዊው የእግዚአብሔር ልጅ አምላክነቱን ሳይተው ፍጹም ሰው መሆኑ።"},
            {"term": "ሞዳሊዝም (Modalism)", "refs": "በዮሐ 17፡5ና ማቴ 3፡16-17 የተሻረ", "definition": "አብ፣ ወልድና መንፈስ ቅዱስ የአንድ አካል ሦስት ጭምብሎች/ሚናዎች ናቸው ብሎ ሥላሴን የሚክድ ስህተት ('ኢየሱስ ብቻ')።"},
        ],
        matrix=[
            {"topic": "እግዚአብሔር (ሥላሴ)", "protestant": "ሥላሴ (1 አምላክ በ3 እኩል አካላት)", "eotc": "ሥላሴ (የኒቅያ እምነት)", "catholic": "ሥላሴ (የኒቅያ እምነት)", "sda": "ሥላሴ (ከ1980 መደበኛ)", "oneness": "ሥላሴን ይክዳል (ሞዳሊዝም / 'ኢየሱስ ብቻ')"},
            {"topic": "የክርስቶስ ባሕርይ", "protestant": "ኬልቄዶን (በአንድ አካል 2 ባሕርያት)", "eotc": "ተዋሕዶ (አንድ የተዋሐደ ባሕርይ)", "catholic": "ኬልቄዶን (በአንድ አካል 2 ባሕርያት)", "sda": "ፍጹም አምላክና ሰው", "oneness": "ዘላለማዊ ልጅነትን ይክዳል"},
            {"topic": "የመጨረሻ ሥልጣን", "protestant": "መጽሐፍ ቅዱስ ብቻ (66 መጻሕፍት)", "eotc": "81 መጻሕፍት + ትውፊት + አንድምታ", "catholic": "73 መጻሕፍት + ትውፊት + ፓፓ", "sda": "66 መጻሕፍት + የኤለን ዋይት ጽሑፍ", "oneness": "66 መጻሕፍት (በሐዋ 2፡38 መነጽር)"},
            {"topic": "የመጻሕፍት ቀኖና", "protestant": "66 መጻሕፍት", "eotc": "81 መጻሕፍት (ሄኖክ፣ ኩፋሌ፣ መቃብያን)", "catholic": "73 መጻሕፍት", "sda": "66 መጻሕፍት", "oneness": "66 መጻሕፍት"},
            {"topic": "ድነት እና ጽድቅ", "protestant": "በጸጋ በእምነት ብቻ (Sola Fide)", "eotc": "ጸጋ + እምነት + ምሥጢራት + ጾም/ምጽዋት", "catholic": "ጸጋ + ምሥጢራት + ሥራ + መንጽሔ", "sda": "ጸጋ + እምነት + የ1844 ምርመራ ፍርድ", "oneness": "ንስሐ + በኢየሱስ ስም ጥምቀት + ልሳን ግዴታ"},
            {"topic": "ጥምቀት", "protestant": "በአብ፣ ወልድና መንፈስ ቅዱስ (ማቴ 28፡19)", "eotc": "በሥላሴ ስም (በ40/80 ቀን)", "catholic": "በሥላሴ ስም (ማቴ 28፡19)", "sda": "በሥላሴ ስም (አዋቂ አማኝ)", "oneness": "'በኢየሱስ ስም ብቻ' (የማቴ 28፡19ን ይቃወማል)"},
            {"topic": "ቅዱስ ቁርባን", "protestant": "የክርስቶስ ሞት መታሰቢያና መንፈሳዊ ኅብረት", "eotc": "ወደ እውነተኛ ሥጋና ደም መለወጥ", "catholic": "Transubstantiation (መለወጥ)", "sda": "መታሰቢያ ከእግር ማጠብ ጋር", "oneness": "መታሰቢያ ከእግር ማጠብ ጋር"},
            {"topic": "ማርያምና ቅዱሳን", "protestant": "በክብር ይታሰባሉ፤ ጸሎት ወደ እግዚአብሔር ብቻ", "eotc": "ታላቅ ክብር፣ ኪዳንና የቅዱሳን ምልጃ", "catholic": "ያለ ኃጢአት መፀነስ፣ እርገትና ምልጃ", "sda": "ምልጃ የለም (ክርስቶስ ብቻ)", "oneness": "ምልጃ የለም"},
            {"topic": "የአምልኮ ቀንና ምግብ", "protestant": "እሑድ (የትንሣኤ ቀን)፤ የክርስቶስ ነጻነት", "eotc": "እሑድ + የቅዳሜ ክብር፤ 180+ የጾም ቀናት", "catholic": "እሑድ እና የጾም ሥርዓት", "sda": "ጥብቅ የቅዳሜ ሰንበትና የምግብ ሕግ", "oneness": "እሑድ አምልኮ"},
            {"topic": "ከሞት በኋላ", "protestant": "አማኝ ወዲያውኑ ከክርስቶስ ጋር፤ የመጨረሻ ትንሣኤ", "eotc": "ነፍስ መቆያ፣ ተዝካርና የመጨረሻ ፍርድ", "catholic": "ገነት፣ መንጽሔ ወይም ሲኦል", "sda": "ነፍስ እስከ ትንሣኤ ትተኛለች (Soul Sleep)", "oneness": "የመጨረሻ ትንሣኤና ፍርድ"},
        ],
    )


def _om_data() -> dict:
    return _pack(
        meta={
            "perspective": "Qajeelfama Qo'annoo Pirootestaantii Wangeelaa fi Seenaa Waldaa",
            "summary": (
                "Qajeelfama seenaa fi barnoota Hafuura Qulqulluu bal'aa amantoota Pirootestaantii Wangeelaa fi "
                "waldaalee Itoophiyaa (Makaan Yesuus, Qaala Hiywat, Guutuu Wangeelaa, Bu'uura Kiristoos, Beetel, ECFE) "
                "ilaalu. Labsiiwwan amantii seenaawaa (Apostles, Nicea, Chalcedon), utubaawwan barnootaa, hiika jechoota "
                "bu'uuraa fi walbira qabinsa aadaalee biroo ragaa qabatamaa waliin dhiyeessa."
            ),
            "sources": [
                "Labsii Amantii Niqiyaa (325 / 381 Dh.K.B.) fi Keeleqeedon (451 Dh.K.B.)",
                "Labsiiwwan Haaromsaa: Augsburg (1530), Schleitheim (1527), Westminster (1646)",
                "Tokkummaa Waldaalee Wangeelaa Itoophiyaa (ECFE, 1976)",
                "Galmeewwan Seenaa EECMY (1959), EKHC (1927), MKC (1951) fi Mulu Wongel (1967)",
                "Seenaa Waldaa Ortodoksii Tewaahidoo (Kitaabota 81) fi Maddoota Seenaa Idil-Addunyaa",
            ],
        },
        traditions=[
            {
                "id": "reformation_solas",
                "group": "protestant",
                "badge": "Bu'uura Pirootestaantii",
                "name": "Haaromsa Pirootestaantii & Bu'uuraalee Shanan (Five Solas)",
                "ethiopianName": "Protestant Reformation & Five Solas",
                "founded": "Onkoloolessa 1517 (Wittenberg, Zurich, Geneva)",
                "keyFigures": ["Maartiin Lutar", "Ulriik Ziwiingilii", "Joon Kaalvin", "Wiliyaam Tiindeel"],
                "canon": "Kitaabota 66 (39 Kakuu Moofaa + 27 Kakuu Haaraa)",
                "overview": "Haaromsi jaarraa 16ffaa amantii Kiristaanaa gara aangoo Macaafa Qulqulluu, fayyina ayyaana qofaan amantii qofaan argamuuttii fi lubummaa amantoota hundaa gara Kiristoositti deebise.",
                "ethiopianHistory": "Hojii hiikkaa Macaafa Qulqulluu gara Afaan Amaaraatti (Abu Rumi, 1840) fi gara Afaan Oromootti (Oneesimoos Nasiib fi Asteer Gannoo, 1899) hojjetameen gara Itoophiyaa seenee bu'uura waldaalee Wangeelaa kaa'e.",
                "scriptureAnchors": [
                    "2 Ximotewos 3:16–17 — Caaffanni Qulqullaa'aan hundinuu hafuura Waaqayyoon caafame",
                    "Efesoon 2:8–9 — Ayyaanaan amantiidhaan fayyitaniirtu malee hojiidhaan miti",
                    "Roomaa 3:21–28 — Namni hojii seeraatiin utuu hin ta'in amantiin qajeelaa ta'a",
                    "1 Ximotewos 2:5 — Araarsituun tokko qofaan Kristos Yesuus dha",
                ],
                "salvationDoctrine": "Fayyinni hojii namaatiin utuu hin ta'in guutummaatti kennaa ayyaana Waaqayyoo Kiristoos keessaan dhufuudha; hojiin gaariin firii amantiiti (Gal 5:6).",
                "trinityChristology": "Labsii Sillaasee (Waaqa tokko, Qaamota sadii — Abbaa, Ilma, Hafuura Qulqulluu) guutummaatti fudhata.",
                "coreDoctrines": [
                    "Sola Scriptura: Kitaabota 66 qofti aangoo isa dhumaa fi hin dogoggorre qabu.",
                    "Sola Gratia & Sola Fide: Fayyinni ayyaana Waaqayyoo qofaan amantii Kiristoositti qabnuun argama.",
                    "Solus Christus: Araarsituu fi fayyisaan tokko qofaan Yesuus Kiristoos dha.",
                    "Soli Deo Gloria: Jireenyi, tajaajillii fi waaqeffannaan ulfina Waaqayyoo qofaaf ta'a.",
                ],
                "ordinances": "Cuuphaa (Mat 28:19) fi Irbaata Gooftaa (1 Qor 11:23–26).",
                "worshipAndPractice": "Lallaba Sagalee Waaqayyoo afaan dhalootaatiin, faarfannaa fi tajaajila gara-laafinaa.",
                "protestantComparison": "Bu'uura seenaa fi barnootaa waldaalee Pirootestaantii hundaa.",
            },
            {
                "id": "eecmy_lutheran",
                "group": "protestant",
                "badge": "Pirootestaantii Itoophiyaa · Luteraanii",
                "name": "Luteraanii · Waldaa Makaan Yesuus (EECMY)",
                "ethiopianName": "Waldaa Wangeelaa Makaan Yesuus Itoophiyaa",
                "founded": "Amajjii 21, 1959 (ergama bara 1866 irraa)",
                "keyFigures": ["Oneesimoos Nasiib (Abbaa Gammachiis)", "Asteer Gannoo", "Luba Guddinaa Tumsaa (wareegama 1979)"],
                "canon": "Kitaabota 66",
                "overview": "Amantoota miliyoona 12 ol kan qabdu waldaa Luteraanii guddittii addunyaa keessaa tokko yoo taatu, barnoota 'Nama Guutuu Tajaajiluu' (fooniifi lubbuudhaan) jedhuun beekamti.",
                "ethiopianHistory": "Bara 1866 ergamtoonni Siwiidinii fi Jarmanii seenanii, Onesimoos Nasiib fi Asteer Gannoon bara 1899 Macaafa Qulqulluu guutuu Afaan Oromootti hiikan. Boojjii, Najjoo, Dambi Doolloo fi Finfinneen bara 1959 waldaa biyyaalessaa hundeessan. Luba Guddinaa Tumsaa bara 1979 mootummaa Dargiin wareegaman.",
                "scriptureAnchors": ["Roomaa 1:16–17", "Galaatiyaa 2:16", "Maatewos 25:35–40"],
                "salvationDoctrine": "Seerri cubbuu nutti agarsiisa; Wangeelli immoo dhiifama tolaa Kiristoosiin labsa (Augsburg Confession).",
                "trinityChristology": "Amantii Sillaasee Niqiyaa fi Keeleqeedon cimsittee hordofti.",
                "coreDoctrines": [
                    "Labsii Augsburg (1530) fi Barnoota Lutar.",
                    "Tajaajila Nama Guutuu: Wangeela labsuufi misooma/barnoota/fayyaa walqabsiisu.",
                    "Cuuphaa (daa'immanii fi ga'eessotaaf akka mallattoo kakuu ayyaanaatti) fi Irbaata Gooftaa.",
                ],
                "ordinances": "Cuuphaa fi Irbaata Qulqulluu (argama hafuuraa Kiristoos waliin).",
                "worshipAndPractice": "Waaqeffannaa Afaan Oromoo, Amaaraa fi afaanota hedduun; hoggansa lubootaa fi sinodosotaa.",
                "protestantComparison": "Hundeessituu ECFE fi miseensa Luteraanii Addunyaa.",
            },
            {
                "id": "baptist_kale_heywet",
                "group": "protestant",
                "badge": "Pirootestaantii Itoophiyaa · Baaptistii",
                "name": "Baaptistii · Waldaa Qaala Hiywat Itoophiyaa (EKHC)",
                "ethiopianName": "Waldaa Dubbii Jireenyaa (ቃለ ሕይወት)",
                "founded": "1927 (SIM Itoophiyaatti) · Haaromsa 1937–41",
                "keyFigures": ["Dr. Thomas Lambie", "Maanguddoota Walaayittaa, Kambaataa fi Hadiyyaa"],
                "canon": "Kitaabota 66",
                "overview": "Waldaalee naannoo 10,000 ol kan qabdu yoo taatu, qo'annaa Macaafa Qulqulluu jabaa, lammaffaa dhalachuu dhuunfaa, cuuphaa amantootaa bishaan keessa lixuuniifi ergama Wangeelaatiin beekamti.",
                "ethiopianHistory": "Bara 1927 ergamtoonni SIM kibba Itoophiyaa seenan. Bara 1937–41 yeroo Xaaliyaaniin ergamtoota ariite, amantoonni Itoophiyaa muraasni hidhaa fi ari'atama keessatti Walaayittaa, Kambaataa, Hadiyyaa fi Sidaamaatti kumaatamaan baay'atan!",
                "scriptureAnchors": ["HoE 2:38–41", "Roomaa 6:3–4", "2 Ximotewos 2:2"],
                "salvationDoctrine": "Yaada geddarachuu dhuunfaa fi lammaffaa dhalachuu Kiristoositti (Yoh 3:3–7).",
                "trinityChristology": "Amantii Sillaasee Waaqa tokko Qaamota sadii guutummaatti fudhata.",
                "coreDoctrines": [
                    "Cuuphaa Amantootaa bishaan keessa lixuun (fayyina booda abboomamuu).",
                    "Bulchiinsa waldaa naannoo jaarsoliifi diyaaqonootaan.",
                    "Ergama Wangeelaa gara uummattoota hin dhageenyeetti.",
                ],
                "ordinances": "Cuuphaa amantootaa bishaan keessa lixuun fi Irbaata Gooftaa.",
                "worshipAndPractice": "Lallaba Caqasa Qulqulluu ibsu, garee barnootaa fi faarfannaa.",
                "protestantComparison": "Utubaa hundeessituu ECFE.",
            },
            {
                "id": "pentecostal_mulu_wongel",
                "group": "protestant",
                "badge": "Pirootestaantii Itoophiyaa · Pheenxeqosxe",
                "name": "Pheenxeqosxe · Waldaa Guutuu Wangeelaa (Mulu Wongel)",
                "ethiopianName": "የኢትዮጵያ ሙሉ ወንጌል አማኞች ቤተ ክርስቲያን",
                "founded": "1967 (Haaromsa Barattootaa 1960ootaa)",
                "keyFigures": ["Barattoota Yuunivarsiitii Finfinnee, Naqamtee fi Hawaasaa"],
                "canon": "Kitaabota 66",
                "overview": "Kadhannaa fi haaromsa barattoota Itoophiyaa bara 1960ootaa irraa kan dhalatte, waldaa Pheenxeqosxe Sillaasee amantuufi kennaa Hafuura Qulqulluutti tajaajiltuudha.",
                "ethiopianHistory": "Bara 1964–1967 Finfinnee, Naqamtee fi Hawaasaatti dhalattee bara 1967 hundeeffamte. Bara Dargii (1974–1991) mana keessatti kadhannaa fi faarfannaan babal'atte.",
                "scriptureAnchors": ["HoE 1:8", "Maatewos 28:19", "1 Qorontos 12 & 14"],
                "salvationDoctrine": "Fayyinni dhiiga Kiristoosiin ayyaana qofaan argama; cuuphaan Hafuura Qulqulluu dhugaa ba'uuf humna kenna.",
                "trinityChristology": "Sillaasee guutuu ('Yesuus Qofa' irraa adda kan ta'e — Mat 28:19 cuuphaa Sillaasee eegdi).",
                "coreDoctrines": [
                    "Yesuus Fayyisaa, Fayyisaa dhukkubaa, Cuuphaa Hafuura Qulqulluu fi Mootii dhufuudha.",
                    "Kennaawwan Hafuura Qulqulluu Sagalee barreeffameen qoramanii hojii irra oolu.",
                ],
                "ordinances": "Cuuphaa amantootaa maqaa Abbaa, Ilma & Hafuura Qulqulluutti (Mat 28:19) fi Irbaata Gooftaa.",
                "worshipAndPractice": "Kadhannaa cimaa, sooma, faarfannaa fi garee mana keessaa.",
                "protestantComparison": "Miseensa ECFE kan taate waldaa Pirootestaantii Sillaasee.",
            },
            {
                "id": "anabaptist_mkc",
                "group": "protestant",
                "badge": "Pirootestaantii Itoophiyaa · Anaabaaptistii",
                "name": "Anaabaaptistii · Waldaa Bu'uura Kiristoos (MKC)",
                "ethiopianName": "Meserete Kristos Church",
                "founded": "1951 (Finfinnee) · 1959 (1525 Siwiizarlaand)",
                "keyFigures": ["Konraad Grebel fi Meeno Siimons", "Qajeelchitoota Itoophiyaa fi Meenoonaayitii"],
                "canon": "Kitaabota 66",
                "overview": "Maqaa ishee 1 Qor 3:11 irraa kan fudhatte, duuka buutuu Yesuus ta'uu, Lallaba Tulluu fi araara/nagaa lallabduudha.",
                "ethiopianHistory": "Bara 1940ootaa tajaajila yaalaa fi barnootaan eegalee bara 1951 Finfinneetti hundeeffamte. Bara Dargii (1982–1991) garee xixinnoo mana keessaan 5,000 irraa gara 50,000 ol guddatte.",
                "scriptureAnchors": ["1 Qorontos 3:11", "Maatewos 5–7", "2 Qor 5:18–20"],
                "salvationDoctrine": "Ayyaanaan amantiin fayyuu duuka buutummaa guyyaa guyyaa waliin walqabsiisti.",
                "trinityChristology": "Amantii Sillaasee fi Kiristoosiin giddu-galeessa godhate.",
                "coreDoctrines": ["Lallaba Tulluu hordofuu", "Cuuphaa ga'eessaa amantiin", "Nagaa fi wal-gargaarsa"],
                "ordinances": "Cuuphaa amantootaa fi Irbaata Gooftaa.",
                "worshipAndPractice": "Garee xixinnoo (cell groups), kadhannaa fi tajaajila hawaasaa.",
                "protestantComparison": "Miseensa ijoo ECFE.",
            },
            {
                "id": "reformed_presbyterian",
                "group": "protestant",
                "badge": "Pirootestaantii · Rifoormidii",
                "name": "Rifoormidii fi Pireesbaayiteeriyaanii (Beetel)",
                "ethiopianName": "Presbyterian & Bethel Heritage",
                "founded": "1536 (Jeneevaa) · 1919 (Dhiha Itoophiyaa Beetel)",
                "keyFigures": ["Joon Kaalvin", "Joon Noks"],
                "canon": "Kitaabota 66",
                "overview": "Ol-aantummaa ayyaana Waaqayyoo, tokkummaa Kakuu Moofaa fi Haaraa (Covenant Theology) fi bulchiinsa jaarsolii cimsa.",
                "ethiopianHistory": "Bara 1919–1920ootaa Dambi Doolloo (Sayoo)tti Waldaa Wangeelaa Beetel dhaabee bara 1974 Makaan Yesuus waliin tokko ta'e.",
                "scriptureAnchors": ["Efesoon 1:3–14", "Roomaa 8:28–39"],
                "salvationDoctrine": "Fayyinni jalqabaa hanga dhumaatti ayyaana ol-aanaa Waaqayyooti.",
                "trinityChristology": "Labsii Sillaasee Niqiyaa fi Westminster.",
                "coreDoctrines": ["Ol-aantummaa Waaqayyoo", "Barnoota Kakuu", "Aangoo Macaafa Qulqulluu qofaa"],
                "ordinances": "Cuuphaa fi Irbaata Gooftaa.",
                "worshipAndPractice": "Lallaba barnoota caqasa irratti hundaa'e.",
                "protestantComparison": "Damee bu'uuraa Haaromsa Pirootestaantii.",
            },
            {
                "id": "ecfe_fellowship",
                "group": "protestant",
                "badge": "Tokkummaa Wangeelaa Itoophiyaa",
                "name": "Tokkummaa Waldaalee Wangeelaa Itoophiyaa (ECFE)",
                "ethiopianName": "የኢትዮጵያ ወንጌላውያን አብያተ ክርስቲያናት ኅብረት",
                "founded": "1976 (Finfinnee, yeroo ari'atama Dargii)",
                "keyFigures": ["Hoggantoota EECMY, EKHC, MKC, Mulu Wongel"],
                "canon": "Kitaabota 66",
                "overview": "Bara rakkinaa 1976 waldaalee Pirootestaantii Itoophiyaa 30 ol Sillaasee fi Macaafa Qulqulluu jalatti kan walitti qabu.",
                "ethiopianHistory": "Yeroo mootummaan Dargii waldaalee cufe wal-tumsuu fi dhugaa ba'uuf dhaabbate.",
                "scriptureAnchors": ["Efesoon 4:3–6"],
                "salvationDoctrine": "Fayyina dhiiga Kiristoosiin ayyaana qofaan argamu.",
                "trinityChristology": "Miseensa ta'uuf Sillaasee amanuun dirqama.",
                "coreDoctrines": ["Aangoo kitaabota 66", "Sillaasee Niqiyaa", "Ergamaa fi gargaarsa hawaasaa"],
                "ordinances": "Aadaa cuuphaa fi Irbaataa miseensotaa kabaja.",
                "worshipAndPractice": "Kadhannaa waloo fi leenjii hoggantootaa.",
                "protestantComparison": "Bakka bu'aa tokkummaa Pirootestaantii Itoophiyaa.",
            },
            {
                "id": "eotc_educational",
                "group": "educational",
                "badge": "Barumsaaf · Ortodoksii Baha",
                "name": "Waldaa Ortodoksii Tewaahidoo Itoophiyaa (EOTC)",
                "ethiopianName": "የኢትዮጵያ ኦርቶዶክስ ተዋሕዶ ቤተ ክርስቲያን",
                "founded": "Jaarraa 4ffaa Aksum (HoE 8; ~330 Dh.K.B.)",
                "keyFigures": ["Abbaa Salaamaa (Fireemnaaxoos)", "Mootii Izaanaa", "Qulqulloota Salgan", "Qulqulluu Yaareed"],
                "canon": "Kitaabota 81 (Henook, Kufaalee, Maqaabiyaan dabalatee)",
                "overview": "Waaqeffannaa Gi'izii, faarfannaa Yaareedii fi seenaa Itoophiyaa jaarraa 16 ol eegdee kan turte waldaa Ortodoksii Bahaati (Non-Chalcedonian).",
                "ethiopianHistory": "HoE 8 irraa eegaltee bara ~330 Dh.K.B. Mootii Izaanaa fi Abbaa Salaamaan hundoofte.",
                "scriptureAnchors": ["HoE 8:26–39"],
                "salvationDoctrine": "Ayyaana, amantii, mistiraata torba, sooma, arjoomaa fi kadhannaa qulqullootaa walitti qabata.",
                "trinityChristology": "Sillaasee Niqiyaa ni fudhatti; Kristooloojiitti 'Tewaahidoo' (amalootni waaqaafi namaa utuu hin makamin tokkooman) jedhuun beekamti.",
                "coreDoctrines": ["Kitaabota 81", "Mistiraata Torba", "Kabaja Maariyaamii fi Qulqullootaa", "Taabota"],
                "ordinances": "Mistiraata Torba fi Qiddaasee Gi'izii.",
                "worshipAndPractice": "Sooma guyyaa 180 ol, Tiimqat, Masqalii fi Andimtaa.",
                "protestantComparison": "Sillaasee ni hirmaatti; garuu kitaaba (66 vs 81), aangoo (Macaafa qofaa vs Aadaa), fayyinaa fi araarsummaa Kiristoos qofaa irratti garaagarummaa qabu.",
            },
            {
                "id": "catholic_educational",
                "group": "educational",
                "badge": "Barumsaaf · Kaatolikii",
                "name": "Waldaa Kaatolikii (Roomaa fi Sirna Gi'izii Itoophiyaa)",
                "ethiopianName": "ካቶሊካዊት ቤተ ክርስቲያን",
                "founded": "Roomaa Durii · 1839 Itoophiyaatti",
                "keyFigures": ["Paappaa Roomaa", "Justino de Jacobis"],
                "canon": "Kitaabota 73",
                "overview": "Bulchiinsa Paappaa Roomaa jalatti kan argamtu yoo taatu, Itoophiyaattis qiddaasee Gi'iziitiin kan waaqeffattu qabdi.",
                "ethiopianHistory": "Bara 1839 Justino de Jacobisiin waldaan Kaatolikii sirna Gi'izii hundoofte.",
                "scriptureAnchors": ["Maatewos 16:18"],
                "salvationDoctrine": "Ayyaana, amantii, hojii gaarii, mistiraata torba fi qulqullina du'a boodaa (Purgatory).",
                "trinityChristology": "Sillaasee Niqiyaa fi Keeleqeedon.",
                "coreDoctrines": ["Macaafa + Aadaa + Aangoo Paappaa", "Kitaabota 73 fi Mistiraata Torba", "Transubstantiation", "Barnoota Maariyaam"],
                "ordinances": "Mistiraata Torba fi Mass.",
                "worshipAndPractice": "Sirna Gi'izii fi Laatinii, barnootaa fi yaala.",
                "protestantComparison": "Sillaasee ni hirmaatti; Sola Scriptura fi Sola Fide irraa adda.",
            },
            {
                "id": "sda_educational",
                "group": "educational",
                "badge": "Barumsaaf · Adveentistii",
                "name": "Waldaa Adveentistii Guyyaa Torbaffaa (SDA)",
                "ethiopianName": "ሰባተኛ ቀን አድቬንቲስት",
                "founded": "1863 (USA 1844 irraa) · ~1907 Itoophiyaa",
                "keyFigures": ["William Miller", "Ellen G. White"],
                "canon": "Kitaabota 66 (+ barreeffama Ellen G. White)",
                "overview": "Kabaja Sanbataa (Sanbata Duraa), tajaajila fayyaa/barnootaa (Gimbii, Aqaaqii) fi murtii bara 1844tiin beekamti.",
                "ethiopianHistory": "Jaarraa 20ffaa jalqabaatti gara Itoophiyaa seentee hospitaala Gimbii fi manneen barnootaa ijaarte.",
                "scriptureAnchors": ["Ba'uu 20:8–11", "Daani'el 8:14 (vs Qol 2:16–17; Ibr 10:12–14)"],
                "salvationDoctrine": "Fayyina ayyaanaan jettuus murtii qorannoo bara 1844 fi Sanbata waliin walqabsiifti.",
                "trinityChristology": "Bara 1980 irraa kaasee Sillaasee ifatti labsiti.",
                "coreDoctrines": ["Sanbata Duraa", "Murtii Qorannoo 1844", "Ellen White akka ergamtuutti ilaalamuu", "Rafuu lubbuu (Soul Sleep)"],
                "ordinances": "Cuuphaa bishaan keessa lixuun fi Irbaata Gooftaa miilla dhiiquu waliin.",
                "worshipAndPractice": "Waaqeffannaa Sanbataa, nyaata qulqulluu (booyyee/alkoolii/buna dhiisuu).",
                "protestantComparison": "Kitaaba 66 fi Sillaasee ammaa qooddatti; Pirootestaantiin garuu hojiin fannoo xumuramuu (Ibr 10:12-14) fi barreeffamni Ellen White Caqasa waliin wal hin gitne ibsa.",
            },
            {
                "id": "oneness_jesus_only_educational",
                "group": "educational",
                "badge": "Barumsaaf · Sillaasee hin fudhatu",
                "name": "Pheenxeqosxe Tokkummaa ('Yesuus Qofa' · ACE)",
                "ethiopianName": "Waldaa Hawaariyaa Itoophiyaa (Oneness)",
                "founded": "1913–1916 (USA) · 1969 Itoophiyaatti",
                "keyFigures": ["Taklamaariyaam Gazaahaany (1969)", "UPCI (addaan bahuu 2001–2004)"],
                "canon": "Kitaabota 66",
                "overview": "Sillaasee (Abbaan, Ilmaa fi Hafuurri Qulqulluun qaamota sadii ta'uu) mormuun Kiristaanummaa seenaawaa fi ECFE irraa adda baha.",
                "ethiopianHistory": "Bara 1969 Taklamaariyaam Gazaahaanyiin karaa UPCI seenee ACE ta'e; sababa Sillaasee mormuuf miseensa ECFE miti.",
                "scriptureAnchors": ["Maatewos 28:19", "Maatewos 3:16–17", "Yohaannis 17:5", "2 Qorontos 13:14"],
                "salvationDoctrine": "Fayyinaaf 'Maqaa Yesuus qofatti' lammaffaa cuuphamuu fi afaan haaraan dubbachuu dirqama godha.",
                "trinityChristology": "Modalism: Abbaan, Ilmii fi Hafuurri Qulqulluun qaamota sadii utuu hin ta'in gahee qaama tokkoo qofaa jedha.",
                "coreDoctrines": ["Sillaasee mormuu", "Cuuphaa Sillaasee Mat 28:19 diduu", "Fayyinaaf afaan haaraa dirqama gochuu"],
                "ordinances": "Cuuphaa maqaa Yesuus qofaa fi Irbaata Gooftaa.",
                "worshipAndPractice": "Lallaba cimina qabu garuu warra kaan akka hin fayyinetti ilaala.",
                "protestantComparison": "Garaagarummaa guddaa: Pirootestaantii, Ortodoksii fi Kaatolikiin Sillaasee Macaafa Qulqulluu ni amanu (Mat 3:16-17; Mat 28:19).",
            },
            {
                "id": "watchtower_jw_educational",
                "group": "educational",
                "badge": "Barumsaaf · Sillaasee hin fudhatu",
                "name": "Dhugaa Baatota Yihowaa (Watch Tower)",
                "ethiopianName": "Jehovah's Witnesses",
                "founded": "1870oota · 1931",
                "keyFigures": ["Charles Taze Russell", "Joseph F. Rutherford"],
                "canon": "New World Translation",
                "overview": "Waaqummaa Yesuus Kiristoos isa bara baraa fi Sillaasee ni mormu; Yesuus ergamaa Mikaa'el uumameedha jedhu.",
                "ethiopianHistory": "Bara 1991 booda seeraan galmaa'an.",
                "scriptureAnchors": ["Yohaannis 1:1–3", "Yohaannis 20:28", "Qolosaayis 1:16", "Ibroota 1:8"],
                "salvationDoctrine": "144,000 samii fi garee lafaa; dhiiga fudhachuu dhowwu.",
                "trinityChristology": "Arianism ammayyaa: Yesuus uumama malee Waaqa bara baraa miti jedhu.",
                "coreDoctrines": ["Sillaasee fi waaqummaa Kiristoos mormuu", "Hafuura Qulqulluu humna qofa gochuu"],
                "ordinances": "Yaadannoo waggaa tokko.",
                "worshipAndPractice": "Manaa gara manaa barruu raabsuu.",
                "protestantComparison": "Kiristaanummaa seenaawaan ala: Caqasni Qulqulluun Yesuus Waaqa uumaa bara baraa ta'uu ifatti mul'isa.",
            },
        ],
        creeds_and_pillars=[
            {
                "id": "apostles_creed",
                "category": "Labsii Amantii Seenaawaa",
                "title": "Labsii Amantii Ergamootaa (Apostles' Creed)",
                "scriptureRefs": "1 Qor 15:3–8; Mat 28:19; Room 10:9–10",
                "body": (
                    "Waaqayyo Abbaa hundumaa danda'u, isa waaqaafi lafa uumetti nan amana.\n\n"
                    "Ilma isaa tokkicha Gooftaa keenya Yesuus Kiristoositti nan amana; inni Hafuura Qulqulluudhaan ulfaa'amee "
                    "Durbee Maariyaam irraa dhalate; bara Philaaxos Phenxenaawwiitti dhiphate, fannifame, du'e, awwaalame; "
                    "gara warra du'aniitti bu'e; guyyaa sadaffaatti du'aa ka'e; gara waaqaa ol ba'ee mirga Waaqayyo Abbaa taa'e; "
                    "achii warra jiraatoo fi warra du'anitti faraduuf ni dhufa.\n\n"
                    "Hafuura Qulqulluutti, waldaa qulqulluu walii galaatti, tokkummaa qulqullootaatti, dhiifama cubbuutti, "
                    "du'aa ka'uu fooniitti fi jireenya bara baraatti nan amana. Ameen."
                ),
            },
            {
                "id": "nicene_creed",
                "category": "Gumiin Niqiyaa (325 / 381 Dh.K.B.)",
                "title": "Labsii Niqiyaa-Qosxanxiiniyaa (Ulaagaa Sillaasee)",
                "scriptureRefs": "Yoh 1:1–14; Qol 1:15–20; 2 Qor 13:14",
                "body": (
                    "Aariyoos 'Ilmi uumamaadha' jechuu isaa mormuuf bara 325 fi waaqummaa Hafuura Qulqulluu mirkaneessuuf bara 381 qophaa'e:\n\n"
                    "• Waaqa Tokko: Abbaa hundumaa danda'u.\n"
                    "• Gooftaa Tokko Yesuus Kiristoos: 'Bara hundumaa dura Abbaa irraa kan dhalate Ilma tokkicha; Ifa irraa Ifa, "
                    "Waaqa dhugaa irraa Waaqa dhugaa, kan dhalate malee kan hin uumamne, amalaan Abbaa wajjin tokko (homoousios)'.\n"
                    "• Hafuura Qulqulluu: 'Gooftaa jireenya kennu, Abbaa irraa kan ba'u, Abbaa fi Ilma wajjin kan waaqeffatamu'."
                ),
            },
            {
                "id": "salvation_grace_pillar",
                "category": "Utubaa Barnootaa",
                "title": "Fayyina: Amantiidhaan Qajeelummaa Argachuu fi Qulqullaa'uu",
                "scriptureRefs": "Rom 3:23–26; 2 Qor 5:21; Efe 2:8–10; Yaq 2:14–26",
                "body": (
                    "1. Qajeelaa Ta'uu (Justification): Sababa Yesuus fannoo irratti cubbuu keenya baateef, namni isatti amanu "
                    "yeroo tokkotti qajeelaa jedhamee lakkaa'ama (2 Qor 5:21).\n"
                    "2. Qulqullaa'uu (Sanctification): Namni ayyaanaan fayye gargaarsa Hafuura Qulqulluutiin jaalala, kadhannaa fi hojii gaariin guddachaa deema."
                ),
            },
        ],
        glossary=[
            {"term": "Sillaasee (Trinity)", "refs": "Mat 28:19; 2 Qor 13:14", "definition": "Waaqni tokkichi bara baraaf Qaamota sadii walqixxee (Abbaa, Ilma, Hafuura Qulqulluu) keessa jiraachuu isaa."},
            {"term": "Qajeelummaa (Justification)", "refs": "Rom 3:24–28; 5:1", "definition": "Namni Kiristoositti amanu ayyaanaan qajeelaa jedhamee murtee Waaqayyoon fudhatamuu."},
            {"term": "Ayyaana (Grace)", "refs": "Efe 2:8–9", "definition": "Kennaa tolaa Kiristoos keessaan cubbamootaaf kennamu."},
            {"term": "Sola Scriptura", "refs": "2 Xim 3:16–17", "definition": "Kitaabota 66 qofti madaallii amantii isa dhumaa ta'uu."},
            {"term": "Modalism", "refs": "Yoh 17:5; Mat 3:16-17", "definition": "Abbaan, Ilmiifi Hafuurri Qulqulluun qaamota sadii miti jechuun Sillaasee kan ganu ('Yesuus Qofa')."},
        ],
        matrix=[
            {"topic": "Waaqayyo (Sillaasee)", "protestant": "Sillaasee (Waaqa 1, Qaamota 3)", "eotc": "Sillaasee (Niqiyaa)", "catholic": "Sillaasee (Niqiyaa)", "sda": "Sillaasee (1980 irraa)", "oneness": "Sillaasee ni morma (Modalism)"},
            {"topic": "Amala Kiristoos", "protestant": "Keeleqeedon (Qaama 1, Amala 2)", "eotc": "Tewaahidoo (Amala tokko)", "catholic": "Keeleqeedon", "sda": "Waaqa fi nama guutuu", "oneness": "Ilmummaa bara baraa ni morma"},
            {"topic": "Aangoo Dhumaa", "protestant": "Kitaabota 66 qofa", "eotc": "Kitaabota 81 + Aadaa + Andimtaa", "catholic": "Kitaabota 73 + Aadaa + Paappaa", "sda": "Kitaabota 66 + Ellen White", "oneness": "Kitaabota 66 (HoE 2:38)"},
            {"topic": "Qanoonaa", "protestant": "Kitaabota 66", "eotc": "Kitaabota 81", "catholic": "Kitaabota 73", "sda": "Kitaabota 66", "oneness": "Kitaabota 66"},
            {"topic": "Fayyina", "protestant": "Ayyaanaan amantiin qofaa", "eotc": "Ayyaana + Mistiraata + Sooma", "catholic": "Ayyaana + Mistiraata + Hojii", "sda": "Ayyaana + Murtii 1844 + Sanbata", "oneness": "Yaada geddarachuu + Cuuphaa Yesuus + Afaan"},
            {"topic": "Cuuphaa", "protestant": "Abbaa, Ilma & Hafuura (Mat 28:19)", "eotc": "Sillaaseen (guyyaa 40/80)", "catholic": "Sillaaseen (Mat 28:19)", "sda": "Sillaaseen (ga'eessaa)", "oneness": "'Maqaa Yesuus qofaa'"},
            {"topic": "Irbaata Gooftaa", "protestant": "Yaadannoo fi tokkummaa hafuuraa", "eotc": "Gara fooniifi dhiigaatti jijjiiramuu", "catholic": "Transubstantiation", "sda": "Yaadannoo", "oneness": "Yaadannoo"},
            {"topic": "Maariyaam & Qulqulloota", "protestant": "Fakkeenya; kadhannaan gara Waaqayyo qofaa", "eotc": "Kabaja guddaa fi araarsummaa", "catholic": "Araarsummaa fi barnoota Maariyaam", "sda": "Araarsummaa hin qabu", "oneness": "Araarsummaa hin qabu"},
            {"topic": "Guyyaa Waaqeffannaa", "protestant": "Dilbata (Bilisummaa Qol 2:16)", "eotc": "Dilbata + kabaja Sanbataa; sooma 180+", "catholic": "Dilbata", "sda": "Sanbata Duraa dirqama", "oneness": "Dilbata"},
            {"topic": "Du'a Booda", "protestant": "Yeruma sana Kiristoos wajjin; du'aa ka'uu", "eotc": "Taa'umsa lubbuu fi Tasqaara", "catholic": "Gannata, Purgatory, Si'ool", "sda": "Rafuu lubbuu (Soul Sleep)", "oneness": "Du'aa ka'uu fi murtii"},
        ],
    )


def _ti_data() -> dict:
    # Comprehensive Tigrigna (ትግርኛ) edition covering Protestant traditions, Creeds, Educational guides & Matrix.
    en = _en_data()
    return _pack(
        meta={
            "perspective": "ወንጌላዊ ፕሮቴስታንት መጽናዕቲ መጽሓፍ ቅዱስን ታሪኽ ቤተ ክርስቲያንን",
            "summary": (
                "ንወንጌላውያን ኣመንቲ ትግርኛን ተማሃሮ መጽሓፍ ቅዱስን ዝተዳለወ ዕምቆት ዘለዎ ታሪኻውን ሥነ መለኮታውን መምርሒ። "
                "ታሪኽ ተሐድሶ ፕሮቴስታንት፣ ኣብ ኤርትራን ኢትዮጵያን ዘለዋ ወንጌላውያን ኣብያተ ክርስቲያናት (ሉተራን/መካነ ኢየሱስ፣ ቃለ ሕይወት፣ ሙሉ ወንጌል፣ መሠረተ ክርስቶስ)፣ "
                "ቀዳሞት መግለጺታት እምነት (Apostles, Nicea) ከምኡ'ውን ካልኦት ትውፊታት ብትኽክለኛ መረጋገጺ የቕርብ።"
            ),
            "sources": [
                "መግለጺ እምነት ኒቅያ (325 / 381 ዓ.ም) እና ኬልቄዶን (451 ዓ.ም)",
                "መግለጺታት ተሐድሶ፡ ኣውግስቡርግ (1530) እና ዌስትሚኒስተር (1646)",
                "ታሪኽ ወንጌላውያን ኣብያተ ክርስቲያናት ኤርትራን ኢትዮጵያን (SEM 1866, EECMY, EKHC, MKC)",
            ],
        },
        traditions=[
            {
                **t,
                **(
                    {
                        "badge": "መሠረት ፕሮቴስታንት",
                        "name": "ተሐድሶ ፕሮቴስታንት እና ሓሙሽተ መሠረታት (Five Solas)",
                        "canon": "66 መጻሕፍቲ (39 ብሉይ + 27 ሓድሽ)",
                        "overview": "ተሐድሶ መበል 16 ክፍለ ዘመን ንቤተ ክርስቲያን ናብ ናይ መጽሓፍ ቅዱስ የማናይ ሥልጣንን ብጸጋ ብእምነት ጥራይ ዝርከብ ድሕነትን ዝመለሰ ምንቅስቓስ እዩ።",
                    }
                    if t["id"] == "reformation_solas"
                    else {
                        "badge": "ሉተራን (ወንጌላዊት ቤተ ክርስቲያን)",
                        "name": "ሉተራን · መካነ ኢየሱስ እና ወንጌላዊት ቤተ ክርስቲያን (1866–1959)",
                        "canon": "66 መጻሕፍቲ",
                        "overview": "ብ1866 ካብ ምጽዋዕን ኤርትራን (SEM) ናብ ኢትዮጵያ ዝተዘርግሐ ሉተራን ወንጌላዊ ታሪኽ ኮይኑ፣ ንሙሉእ ሰብ (ነፍስን ሥጋን) ብምግልጋል ይፍለጥ።",
                    }
                    if t["id"] == "eecmy_lutheran"
                    else {
                        "badge": "ባፕቲስት (ቃለ ሕይወት)",
                        "name": "ባፕቲስት · ቃለ ሕይወት ቤተ ክርስቲያን (EKHC)",
                        "canon": "66 መጻሕፍቲ",
                    }
                    if t["id"] == "baptist_kale_heywet"
                    else {
                        "badge": "ጰንጤቆስጤ (ሙሉ ወንጌል)",
                        "name": "ጰንጤቆስጤ · ሙሉ ወንጌል አማኞች ቤተ ክርስቲያን",
                        "canon": "66 መጻሕፍቲ",
                    }
                    if t["id"] == "pentecostal_mulu_wongel"
                    else {
                        "badge": "አናባፕቲስት (መሠረተ ክርስቶስ)",
                        "name": "አናባፕቲስት · መሠረተ ክርስቶስ ቤተ ክርስቲያን (MKC)",
                        "canon": "66 መጻሕፍቲ",
                    }
                    if t["id"] == "anabaptist_mkc"
                    else {
                        "badge": "ኦርቶዶክስ ተዋሕዶ (ንትምህርቲ)",
                        "name": "ኦርቶዶክስ ተዋሕዶ ቤተ ክርስቲያን (EOTC / ኤርትራ)",
                        "canon": "81 መጻሕፍቲ",
                        "overview": "ካብ 4ይ ክፍለ ዘመን (ኣባ ሰላማ ከሣቴ ብርሃን ~330 ዓ.ም) ጀሚራ ናይ ግእዝ ቅዳሴን 81 መጻሕፍትን ዝሓዘት ጥንታዊት ቤተ ክርስቲያን።",
                    }
                    if t["id"] == "eotc_educational"
                    else {
                        "badge": "ካቶሊክ (ንትምህርቲ)",
                        "name": "ካቶሊካዊት ቤተ ክርስቲያን (ሥርዓተ ግእዝን ሮማን)",
                        "canon": "73 መጻሕፍቲ",
                    }
                    if t["id"] == "catholic_educational"
                    else {
                        "badge": "ኣድቬንቲስት (ንትምህርቲ)",
                        "name": "ሻውዓይ መዓልቲ ኣድቬንቲስት (SDA)",
                        "canon": "66 መጻሕፍቲ",
                    }
                    if t["id"] == "sda_educational"
                    else {
                        "badge": "ዋነስ ('ኢየሱስ ጥራይ' · ሥላሴ ዘይቅበል)",
                        "name": "ዋነስ ('ኢየሱስ ጥራይ' · Oneness)",
                        "canon": "66 መጻሕፍቲ",
                    }
                    if t["id"] == "oneness_jesus_only_educational"
                    else {}
                ),
            }
            for t in en["traditions"]
        ],
        creeds_and_pillars=en["creedsAndPillars"],
        glossary=[
            {"term": "ሥላሴ (Trinity)", "refs": "ማቴ 28፡19፤ 2 ቆሮ 13፡14", "definition": "ሓደ ዘለዓለማዊ ኣምላኽ ብሠለስተ ማዕረ ኣካላት (ኣብ፣ ወልድ፣ መንፈስ ቅዱስ) ምንባሩ።"},
            {"term": "ጽድቂ (Justification)", "refs": "ሮሜ 3፡24-28", "definition": "ብክርስቶስ ዝኣመነ ሰብ ብደም ክርስቶስ ቅኑዕ ተባሂሉ ምቑጻሩ።"},
            {"term": "ጸጋ (Grace)", "refs": "ኤፌ 2፡8-9", "definition": "ብዘይ ዋጋ ንዘይግብኦም ሰባት ብክርስቶስ ዝወሃብ ነፃ ህያብ ኣምላኽ።"},
            {"term": "መጽሓፍ ቅዱስ ጥራይ (Sola Scriptura)", "refs": "2 ጢሞ 3፡16-17", "definition": "እቶም 66 መጻሕፍቲ ናይ መወዳእታ መለክዒ እምነትን ሕይወትን ምዃኖም።"},
        ] + en["glossary"][4:],
        matrix=[
            {"topic": "ኣምላኽ (ሥላሴ)", "protestant": "ሥላሴ (1 ኣምላኽ ብ3 ኣካላት)", "eotc": "ሥላሴ (ኒቅያ)", "catholic": "ሥላሴ (ኒቅያ)", "sda": "ሥላሴ", "oneness": "ሥላሴ ይኽሕድ ('ኢየሱስ ጥራይ')"},
            {"topic": "መወዳእታ ሥልጣን", "protestant": "መጽሓፍ ቅዱስ ጥራይ (66)", "eotc": "81 መጻሕፍቲ + ትውፊት", "catholic": "73 መጻሕፍቲ + ፓፓ", "sda": "66 + ኤለን ዋይት", "oneness": "66 (ግብሪ 2፡38)"},
            {"topic": "ድሕነት", "protestant": "ብጸጋ ብእምነት ጥራይ", "eotc": "ጸጋ + ምሥጢራት + ጾም", "catholic": "ጸጋ + ምሥጢራት + ሥራ", "sda": "ጸጋ + 1844 + ቀዳም", "oneness": "ጥምቀት ብስም ኢየሱስ + ልሳን"},
            {"topic": "ጥምቀት", "protestant": "ብስም ኣብ፣ ወልድን መንፈስ ቅዱስን", "eotc": "ብሥላሴ (40/80 መዓልቲ)", "catholic": "ብሥላሴ", "sda": "ብሥላሴ (ዓበይቲ)", "oneness": "'ብስም ኢየሱስ ጥራይ'"},
        ] + en["comparisonMatrix"][4:],
    )


def _so_data() -> dict:
    # Somali (Soomaali) edition for Protestant Doctrine, Creeds, History & Comparison.
    en = _en_data()
    return _pack(
        meta={
            "perspective": "Hagaha Daraasadda Protestant-ka & Taariikhda Kaniisadda",
            "summary": (
                "Hage taariikhi iyo caqiido oo qoto dheer oo loogu talagalay akhristayaasha Kitaabka Quduuska ah "
                "ee Soomaaliga: Dib-u-habaynta Protestant-ka, Taariikhda Kaniisadaha Wangeelka Geeska Afrika, "
                "Caqiidooyinka Taariikhiga ah (Apostles & Nicaea), iyo isbarbardhigga kooxaha kale si sax ah."
            ),
            "sources": en["meta"]["sources"],
        },
        traditions=[
            {
                **t,
                **(
                    {
                        "badge": "Aasaaska Protestant-ka",
                        "name": "Dib-u-habayntii Protestant & Shanta Tiir (Five Solas)",
                        "canon": "66 Kitaab (39 Axdiga Hore + 27 Axdiga Cusub)",
                        "overview": "Dib-u-habayntii qarnigii 16aad waxay Masiixiyadda ku soo celisay awoodda ugu dambaysa ee Kitaabka Quduuska ah (Sola Scriptura) iyo badbaadada nimcada Ilaah keliya iyadoo loo marayo rumaysadka Masiixa.",
                    }
                    if t["id"] == "reformation_solas"
                    else {
                        "badge": "Lutheran · Mekane Yesus",
                        "name": "Lutheran · Mekane Yesus (EECMY)",
                        "canon": "66 Kitaab",
                    }
                    if t["id"] == "eecmy_lutheran"
                    else {
                        "badge": "Baptist · Kale Heywet",
                        "name": "Baptist · Kale Heywet (EKHC)",
                        "canon": "66 Kitaab",
                    }
                    if t["id"] == "baptist_kale_heywet"
                    else {
                        "badge": "Pentecostal · Mulu Wongel",
                        "name": "Pentecostal · Full Gospel (Mulu Wongel)",
                        "canon": "66 Kitaab",
                    }
                    if t["id"] == "pentecostal_mulu_wongel"
                    else {
                        "badge": "Barasho · Orthodox EOTC",
                        "name": "Kaniisadda Orthodox Tewahedo (EOTC)",
                        "canon": "81 Kitaab",
                    }
                    if t["id"] == "eotc_educational"
                    else {
                        "badge": "Barasho · Catholic",
                        "name": "Kaniisadda Catholic",
                        "canon": "73 Kitaab",
                    }
                    if t["id"] == "catholic_educational"
                    else {
                        "badge": "Barasho · SDA",
                        "name": "Seventh-day Adventist (SDA)",
                        "canon": "66 Kitaab",
                    }
                    if t["id"] == "sda_educational"
                    else {
                        "badge": "Barasho · Ma Aqoonsana Sillaasee (Oneness)",
                        "name": "Oneness ('Ciise Keliya' · Diiddan Saddexmidnimada)",
                        "canon": "66 Kitaab",
                    }
                    if t["id"] == "oneness_jesus_only_educational"
                    else {}
                ),
            }
            for t in en["traditions"]
        ],
        creeds_and_pillars=en["creedsAndPillars"],
        glossary=[
            {"term": "Saddexmidnimada (Trinity)", "refs": "Mat 28:19; 2 Kor 13:14", "definition": "Hal Ilaah oo weligiis jira oo ku sugan saddex Shakhsi oo siman — Aabbaha, Wiilka, iyo Ruuxa Quduuska ah."},
            {"term": "Xaq-yeelidda (Justification)", "refs": "Room 3:24–28", "definition": "Ilaah oo qofka Masiixa rumaystay u aqoonsada xaq iyadoo loo marayo dhiigga Ciise keliya."},
            {"term": "Nimcada (Grace)", "refs": "Ef 2:8–9", "definition": "Hadiyad bilaash ah oo Ilaah siiyo dembiilayaasha aan mudnayn iyadoo loo marayo Ciise Masiix."},
            {"term": "Sola Scriptura", "refs": "2 Tim 3:16–17", "definition": "66-da kitaab ee Kitaabka Quduuska ah keligood ayaa ah miisaanka ugu sarreeya ee caqiidada."},
        ] + en["glossary"][4:],
        matrix=[
            {"topic": "Ilaah (Trinity)", "protestant": "Hal Ilaah, 3 Shakhsi oo siman", "eotc": "Saddexmidnimada Nicaea", "catholic": "Saddexmidnimada Nicaea", "sda": "Saddexmidnimada", "oneness": "Diida Saddexmidnimada (Modalism)"},
            {"topic": "Awoodda Ugu Dambaysa", "protestant": "66 Kitaab Keliya", "eotc": "81 Kitaab + Dhaqan", "catholic": "73 Kitaab + Baadariyada", "sda": "66 + Ellen G. White", "oneness": "66 Kitaab (Falimaha 2:38)"},
            {"topic": "Badbaadada", "protestant": "Nimco keliya rumaysad keliya", "eotc": "Nimco + Caadooyin + Soon", "catholic": "Nimco + Caadooyin + Shaqo", "sda": "Nimco + Xukunkii 1844 + Sabtida", "oneness": "Baabtiiska Ciise keliya + Afaf"},
        ] + en["comparisonMatrix"][3:],
    )


def build_church_doctrine_history() -> None:
    payload = {
        "locales": {
            "en": _en_data(),
            "am": _am_data(),
            "om": _om_data(),
            "ti": _ti_data(),
            "so": _so_data(),
        }
    }
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    raw = json.dumps(payload, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    out_path = OUT_DIR / "church_doctrine_history.json.gz"
    out_path.write_bytes(gzip.compress(raw, compresslevel=9))
    print(
        f"Deep Church doctrine history (en/am/om/ti/so): "
        f"{out_path} ({out_path.stat().st_size / 1024:.1f} KB)"
    )


if __name__ == "__main__":
    build_church_doctrine_history()
