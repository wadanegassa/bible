#!/usr/bin/env python3
"""Deep, historically accurate Book Overviews for all 66 canonical Protestant books
across Amharic (am), Afaan Oromoo (om), Tigrigna (ti), and Somali (so), covering
Structure, Historical Purpose, Key Chapters, and Christ-Centered Fulfillment.
"""

from __future__ import annotations

# Structure: USFM -> (author, deep_am, deep_om, deep_ti, deep_so)
BOOK_OVERVIEWS_66: dict[str, tuple[str, str, str, str, str]] = {
    "GEN": (
        "Moses",
        "ዘፍጥረት 'መጀመሪያ' ማለት ሲሆን የመጽሐፍ ቅዱስ ሁሉ መሠረት ነው።\n"
        "• ክፍል 1 (ምዕ 1–11)፡ እግዚአብሔር ሰማይንና ምድርን ከምንም መፍጠሩ፣ ሰው በእግዚአብሔር መልክ መፈጠሩ፣ የአዳምና የሔዋን መውደቅ፣ ቃኤልና አቤል፣ የኖኅ የጥፋት ውኃ ፍርድና ቃል ኪዳን፣ የባቤል ግንብ።\n"
        "• ክፍል 2 (ምዕ 12–50)፡ የአብርሃም ጥሪ (12፡1-3)፣ የይስሐቅ፣ የያዕቆብ (እስራኤል) እና የዮሴፍ በግብፅ የማዳን ታሪክ።\n"
        "• መለኮታዊ መልእክት፡ እግዚአብሔር ኃጢአት ዓለምን ቢያበላሽም የሴቲቱ ዘር (3፡15 — ክርስቶስ) የእባቡን ራስ እንደሚቀጠቅጥና በአብርሃም ዘር አሕዛብ ሁሉ እንደሚባረኩ ቃል ገባ።",
        "Uumamni ('Jalqaba') bu'uura Macaafa Qulqulluu guutuuti.\n"
        "• Kutaa 1 (Boq. 1–11): Uumama addunyaa, kufaatii cubbuu, bishaan badiisaa bara Nohii fi gamoo Baabel.\n"
        "• Kutaa 2 (Boq. 12–50): Waamicha Abrahaam (12:1–3), Yisihaaq, Yaaqoob fi Yoseef Gibxii keessatti.\n"
        "• Ergaa Giddu-galaa: Cubbuun seenus, Sanyiin dubartichaa (3:15 — Kiristoos) mataa bofichaa akka buruqsuu fi sanyii Abrahaamiin saboonni hunduu akka eebbifaman abdii kenna.",
        "ዘፍጥረት 'መጀመርታ' ማለት እዩ፤ መሠረት ኩሉ መጽሓፍ ቅዱስ'ውን እዩ። ካብ ምዕ 1–11 ፍጥረት፣ ውድቀት ሰብ፣ ማይ ኣይኅ ኖኅን ግምቢ ባቤልን ይገልጽ፤ ካብ ምዕ 12–50 ድማ ታሪኽ ኣብርሃም፣ ይስሓቅ፣ ያዕቆብን ዮሴፍን ይነግር። ብ3፡15 እቲ መሲሕ (ክርስቶስ) ርእሲ ተመን ከም ዝጭፍልቕ ተስፋ ተዋህበ።",
        "Bilowgu (Genesis) waa aasaaska Kitaabka oo dhan: Qaybta 1–11 waxay ka hadlaysaa abuurista, dhicidda aadanaha, daadkii Nuux, iyo Baabel; Qaybta 12–50 waxay raacdaa axdigii Ibraahim, Isxaaq, Yacquub, iyo Yuusuf ee Masar, iyadoo tilmaamaysa Masiixa iman doona (3:15).",
    ),
    "EXO": (
        "Moses",
        "ዘጸአት እግዚአብሔር ሕዝቡን ከግብፅ ባርነት በኃይልና በደም ቤዛነት እንዴት እንዳዳነ ያሳያል።\n"
        "• መውጣትና ፋሲካ (ምዕ 1–18)፡ የሙሴ ጥሪ (3፡14 'ያለሁ እኔ ነኝ')፣ አሥሩ መቅሠፍቶች፣ የፋሲካ በግ ደም (ምዕ 12 — የክርስቶስ ምሳሌ 1 ቆሮ 5፡7) እና የቀይ ባሕር መሻገር።\n"
        "• የሲና ቃል ኪዳንና ሕግ (ምዕ 19–24)፡ አሥርቱ ትእዛዛት እስራኤል ከዳነ በኋላ እንዴት በቅድስና እንደሚኖር ያሳያሉ።\n"
        "• የመገናኛው ድንኳን (ምዕ 25–40)፡ ቅዱሱ አምላክ በሕዝቡ መካከል ማደሩ (ወደ ሥጋዌ ዮሐ 1፡14 የሚያመለክት)።",
        "Seera Ba'uu (Exodus) bilisummaa garbummaa Gibxii jalaa argame ibsa.\n"
        "• Bilisummaa & Faasikaa (Boq. 1–18): Waamicha Muusee (3:14), dha'icha 10, dhiiga Faasikaa (Boq. 12 — fakkii Kiristoos) fi Galaana Diimaa ce'uu.\n"
        "• Kakuu Siinaa & Abboommii 10 (Boq. 19–24) fi Dunkaana Qulqulluu (Boq. 25–40): Waaqayyo qulqulluun saba isaa gidduu jiraachuu mul'isa.",
        "ዘጸአት ሕዝቢ እስራኤል ካብ ባርነት ግብጺ ብደም ገንሸል ፋሲካ (ምዕ 12) ከም ዝደሓነ፣ ኣብ ሲና ዓሠርተ ትእዛዛት ከም ዝተቀበለን፣ እግዚኣብሔር ኣብ ድንኳን መሕደር ኣብ ማእከል ሕዝቡ ከም ዝሓደረን የብርህ።",
        "Bixitaanku wuxuu muujinayaa badbaadinta Israa'iil ee addoonsiga Masar iyadoo loo marayo dhiigga Kormaha (Cut. 12 — calaamadda Masiixa), sharciga Siinaa (Cut. 20), iyo taambuugga uu Ilaah ku dhex degay dadkiisa.",
    ),
    "LEV": (
        "Moses",
        "ዘሌዋውያን 'ቅዱስ አምላክ በኃጢአተኛ ሕዝብ መካከል እንዴት ሊኖር ይችላል?' ለሚለው ጥያቄ መልስ ይሰጣል።\n"
        "• መሥዋዕቶች (ምዕ 1–7)ና የስርየት ቀን (ምዕ 16)፡ ያለ ደም መፍሰስ ስርየት እንደሌለ (ዕብ 9፡22) ያስተምራሉ — ሁሉም ወደ ክርስቶስ አንድ መሥዋዕት ያመለክታሉ (ዕብ 10)።\n"
        "• የቅድስና ሕግ (ምዕ 17–27)፡ 'እኔ ቅዱስ ነኝና ቅዱሳን ሁኑ' (19፡2)፤ የይቅርታና የእርቅ ኢዮቤልዩ።",
        "Lewwootaa: Waaqayyo qulqulluun akkamitti saba cubbamaa gidduu jiraata? Aarsaan dhiigaa (Boq. 1–7, 16) gara aarsaa Kiristoos isa tokkichaatti agarsiisu (Ibr 9–10); 'Ani qulqulluudhaatii qulqulloota ta'aa' (19:2).",
        "ዘሌዋውያን ብዛዕባ መሥዋዕትታት ዕርቂ (ብፍላይ መዓልቲ ዕርቂ ምዕ 16 — ምሳሌ መስቀል ክርስቶስ) ከምኡ'ውን 'ኣነ ቅዱስ እየ እሞ ቅዱሳን ኩኑ' ዝብል ሕጊ ቅድስና ይምህር።",
        "Laawiyiintu waxay baraysaa quduusnimada Ilaah, allabaryada kafaarada ee Maalinta Kafaarada (Cut. 16 — oo tilmaamaya Ciise), iyo baaqa nolol quduus ah (19:2).",
    ),
    "NUM": (
        "Moses",
        "ዘኍልቍ የእስራኤልን የ40 ዓመት የምድረ በዳ ጉዞ ከሲና እስከ ሞዓብ ሜዳ ይተርካል። በቃዴስ በርኔ አለማመን አንድ ትውልድ እንዲወድቅ ቢያደርግም (ዕብ 3–4)፣ እግዚአብሔር በናስ እባብ (21፡9 -> ዮሐ 3፡14) እና በደመና ዓምድ አማካኝነት ቃል ኪዳኑን ጠበቀ።",
        "Lakkoofsa: Imala waggaa 40 lafa onaa keessaa; amanuu dhabuun Qaadesh dhaloota tokko kuffisus, Waaqayyo amanamaa ta'ee bofa sibiilaa (21:9 -> Yoh 3:14) isaan fayyise.",
        "ዘኍልቍ 40 ዓመት ጉዕዞ በረኻ እስራኤል፣ ውጽኢት ዘይምእማንን ካብ እምነት ዝተላዕለ ምድኃንን (ተመን ነሓስ 21፡9 -> ዮሐ 3፡14) የርኢ።",
        "Tirintu waxay ka sheekaysaa 40-kii sano ee lamadegaanka, rumaysad la'aantii Qadesh, iyo daacadnimada Ilaah ee maskii naxaasta (21:9 -> Yox 3:14).",
    ),
    "DEU": (
        "Moses",
        "ዘዳግም ሙሴ ከመሞቱ በፊት ለአዲሱ ትውልድ የሰጠው ሦስት ጥልቅ ስብከቶች ናቸው።\n"
        "• ሸማ (6፡4–5)፡ 'እግዚአብሔር አምላክህን በፍጹም ልብህ በፍጹም ነፍስህ በፍጹም ኃይልህ ውደድ'።\n"
        "• በረከትና መርገም (ምዕ 28–30)፡ እውነተኛ መታዘዝ 'የልብ መገረዝ' (30፡6) እንደሚፈልግና ከሙሴ የሚበልጥ ነቢይ (ክርስቶስ 18፡15) እንደሚነሣ ያበሥራል።",
        "Keessa Deebii: Lallaba Muusee isa dhumaa dhaloota haaraaf; Shema (6:4–5 'Garaa kee guutuun jaalladhu'), kakuu haaraa garaa qulqulleessuu (30:6) fi raajii akka Muusee dhufu (Kiristoos 18:15).",
        "ዘዳግም ናይ መወዳእታ ምኽሪ ሙሴ ንሓድሽ ወለዶ፡ ፍቕሪ ኣምላኽ ብምሉእ ልቢ (6፡4–5)፣ ከምኡ'ውን ተስፋ እቲ ከም ሙሴ ዝመጽእ ነቢይ (ክርስቶስ 18፡15)።",
        "Sharciga Kunoqoshada waa wacdigii u dambeeyey ee Muuse: jacaylka Ilaah (6:4-5), barakooyinka, iyo ballanka Nebi sida Muuse ah (Masiixa, 18:15).",
    ),
    "JOS": (
        "Joshua",
        "ኢያሱ እስራኤል ወደ ተስፋይቱ ምድር ከነዓን የገባበትን የታማኝነት ታሪክ ይዘግባል። እግዚአብሔር ለአብርሃም የገባውን ቃል ሁሉ ፈጸመ (21፡45)። 'በርታና አይዞህ፤ በቃሌ ጽና' (1፡8–9)፤ 'እኔና ቤቴ ግን እግዚአብሔርን እናመልካለን' (24፡15)።",
        "Iyaasuu: Seenuu biyya abdii fi raawwii kakuu (21:45): 'Jabaadhu, hin sodaatin' (1:8–9); 'Anii fi manni koo garuu Waaqayyoon waaqeffanna' (24:15).",
        "እያሱ ናብ ምድሪ ከነኣን ምእታው፣ ፍጻሜ ተስፋ ኣምላኽ (21፡45) እና 'ኣነን ቤተይን ግና ንእግዚኣብሔር ከነምልኽ ኢና' (24፡15) ዝብል ውሳነ የርኢ።",
        "Yashuuca wuxuu diiwaangeliyaa gelitaanka dhulkii ballanka iyo fulinta ballamadii Ilaah (21:45; 24:15).",
    ),
    "JDG": (
        "Samuel (Trad.)",
        "መሳፍንት 'በዚያን ዘመን በእስራኤል ንጉሥ አልነበረም፤ ሰው ሁሉ በፊቱ መልካም መስሎ የታየውን ያደርግ ነበር' (21፡25) የሚለውን መንፈሳዊ ዝቅጠት ያሳያል። ኃጢአት -> ጭቆና -> ጩኸት -> መዳን (ዖትኒኤል፣ ዲቦራ፣ ጌዴዎን፣ ሶምሶን)፤ ወደ ፍጹሙ ንጉሥ ክርስቶስ ፍላጎት ይጠቁማል።",
        "Abbootii Firdii: 'Bara sanatti mootiin hin turre; namni hunduu wanta isaatti tole hojjeta ture' (21:25). Marsaa kufaatiifi fayyinaa (Debooraa, Giidewon, Simsoon) gara Mootii dhugaa Kiristoositti agarsiisa.",
        "መሳፍንቲ ዑደት ሓጢኣት፣ ጭቆና፣ ንስሓን ምድኃንን ብመሳፍንቲ (ዲቦራ፣ ጌዴዎን፣ ሶምሶን) የርኢ፣ ናይ ጻድቕ ንጉሥ (ክርስቶስ) ኣድላይነት'ውን የጉልሕ።",
        "Xaakinnadu waxay muujinaysaa wareegga dembiga iyo badbaadinta (Debooraah, Gidcoon, Simsoon) markii boqor uusan jirin (21:25).",
    ),
    "RUT": (
        "Samuel (Trad.)",
        "በመሳፍንት ጨለማ ዘመን ውስጥ የሚያንጸባርቅ የጸጋና የታማኝነት ታሪክ። ሞዓባዊቷ ሩት የእስራኤልን አምላክ ተጠግታ፣ 'የቅርብ ዘመድ ቤዛ' (ጎኤል) የሆነው ቦዔዝ ተቤዣት — የንጉሥ ዳዊትና የጌታችን ኢየሱስ ክርስቶስ ቅድመ አያት ሆነች (ማቴ 1፡5)!",
        "Ruut: Seenaa amanamummaa yeroo dukkanaa. Ruut Mo'aabittiin fayyisaa dhiigaa (Go'eel) Bo'eeziin furamtee akaakayyuu Daawit fi Kiristoos taate (Mat 1:5).",
        "ሩት ሞኣባዊት ብተኣማንነት ንኣምላኽ እስራኤል ምስ ተጸግዐት ብቦኤዝ ተበጅያ ኣባሓጎ ንጉሥ ዳዊትን ክርስቶስን ኾነት (ማቴ 1፡5)።",
        "Ruut oo Reer Moo'aab ahayd ayaa daacadnimadeedii awgeed uu madaxfurtay Bocas (Go'eel), waxayna gashay abtirsiinta Daa'uud iyo Ciise (Mat 1:5).",
    ),
    "1SA": (
        "Samuel, Nathan & Gad",
        "ከመሳፍንት አገዛዝ ወደ ንግሥና ሽግግር፡ የመጨረሻው መስፍን ሳሙኤል፣ የሕዝቡ ምርጫ ሳኦል (ውጫዊ መልክ)፣ እና የእግዚአብሔር ምርጫ ዳዊት (የልብ ታማኝነት 16፡7)። በጎልያድ ላይ የተገኘው ድል 'ጦርነቱ የእግዚአብሔር ነው' (17፡47) መሆኑን ያሳያል።",
        "1 Saamu'el: Ce'umsa mootummaa: Saamu'el, kufaatii Saa'ol fi filannoo Daawit (16:7 Waaqayyo garaa ilaala). Mo'icha Goliyaad: 'Lolichi kan Waaqayyooti' (17:47).",
        "1 ሳሙኤል ካብ መሳፍንቲ ናብ ንግሥነት ምስግጋር፣ ሳኦል ምውዳቁን፣ ዳዊት ብልቡ ምምራጹን (16፡7) ኣብ ልዕሊ ጎልያድ ዝተረኽበ ዓወትን ይነግር።",
        "1 Samuu'eel waxay ka hadlaysaa guuritaankii boqortooyada: Samuu'eel, dhiciddii Saa'uul, doorashada Daa'uud (16:7), iyo guushii Goliyaat (17:47).",
    ),
    "2SA": (
        "Nathan & Gad",
        "የንጉሥ ዳዊት የከበረ ግዛትና የሰው ድካም። ዋናው መለኮታዊ ምሰሶ ምዕራፍ 7 (የዳዊት ቃል ኪዳን) ነው፡ ከዳዊት ዘር የሆነው መሲሕ ዙፋን ለዘላለም ይጸናል (ሉቃ 1፡32–33)። ከኃጢአቱ በኋላ የዳዊት ንስሐ (ምዕ 12፤ መዝ 51) የእግዚአብሔርን ይቅርታ ያሳያል።",
        "2 Saamu'el: Mootummaa Daawit fi kakuu Daawit isa guddicha (Boq. 7 — teessoon Masihiichaa bara baraaf dhaabbata). Gaabbii Daawit (Boq. 12; Far 51) araara Waaqayyoo argisiisa.",
        "2 ሳሙኤል ንግሥነት ዳዊትን ዘለዓለማዊ ቃል ኪዳን ዳዊትን (ምዕ 7 — መንግሥቲ መሲሕ)፣ ከምኡ'ውን ድኅሪ ሓጢኣቱ ዝገበሮ ንስሓን ምሕረት ኣምላኽን የርኢ።",
        "2 Samuu'eel waxay ka hadlaysaa xukunka Daa'uud, Axdiga Weyn ee Daa'uud (Cut. 7 — boqortooyada weligeed ah ee Masiixa), iyo toobaddiisa (Cut. 12).",
    ),
    "1KI": (
        "Jeremiah (Trad.)",
        "የሰሎሞን የወርቅ ዘመንና ቤተ መቅደስ (ምዕ 1–11)፣ ቀጥሎም በጣዖት አምልኮ ምክንያት መንግሥቱ ወደ ሰሜን (እስራኤል) እና ደቡብ (ይሁዳ) መከፈሉ (ምዕ 12)። በቀርሜሎስ ተራራ ኤልያስ 'እግዚአብሔር እርሱ አምላክ ነው!' በማለት በበኣል ላይ ድል ነሣ (ምዕ 18)።",
        "1 Moototaa: Ogummaa fi mana qulqullummaa Solomoon (1–11), qoodaminsa mootummichaa (12), fi Eliyaas gaara Qarmeelos irratti Ba'aaliin mo'uu (18).",
        "1 ነገሥት ጥበብ ሰሎሞንን ቤተ መቅደስን፣ ምምቃል መንግሥት፣ ከምኡ'ውን ኤልያስ ኣብ እምባ ቀርሜሎስ ኣብ ልዕሊ በኣል ዝረኸቦ ዓወት (ምዕ 18)።",
        "1 Boqorrada waxay ka hadlaysaa Sulaymaan iyo macbudka, kala jabkii boqortooyada (Cut. 12), iyo Eliyaas oo buurta Karmel ku jebiyey Bacal (Cut. 18).",
    ),
    "2KI": (
        "Jeremiah (Trad.)",
        "የኤልሳዕ ተአምራትና ታማኝ ነቢያት ማስጠንቀቂያ ቢሰጡም፣ ሁለቱም መንግሥታት በጣዖት አምልኮና በግፍ ቀጥለው ወደ ምርኮ ገቡ፡ እስራኤል በ722 ዓ.ዓ በአሦር፣ ይሁዳ በ586 ዓ.ዓ በባቢሎን (ኢየሩሳሌምና ቤተ መቅደሱ ፈረሱ)። ሆኖም እግዚአብሔር የዳዊትን መብራት አላጠፋም (25፡27)።",
        "2 Moototaa: Tajaajila Elsaayii; garuu waaqeffannaa tolfamaatiin Israa'el (722 Asoor) fi Yihudaan (586 Baabilon) boojuutti galan; Waaqayyo garuu abdiin Daawit hin dhabamsiifne.",
        "2 ነገሥት ኣገልግሎት ኤልሳዕን ብምኽንያት ጣዖት ዝመጸ ምርኮ እስራኤል (722 ኣሦር) እና ይሁዳ (586 ባቢሎን) የዘንቱ።",
        "2 Boqorrada waxay ka hadlaysaa adeeggii Eliishaa iyo maxaabiisnimadii Israa'iil (722 CH) iyo Yahuudah (586 CH) iyadoo rajo u hadhsan tahay.",
    ),
    "1CH": (
        "Ezra (Trad.)",
        "ከምርኮ ለተመለሱት አይሁድ የተጻፈ መንፈሳዊ ማበረታቻ፡ ከአዳም እስከ ዳዊት ያለውን የዘር ሐረግ በመዘርዘር እግዚአብሔር ቃል ኪዳኑን እንዳልረሳ ያሳያል፤ ዳዊት ለቤተ መቅደሱ ዝማሬና አምልኮ ያደረገውን ዝግጅት ያጎላል።",
        "1 Seenaa Baraa: Warra boojuu deebi'aniif jajjabina; hidda dhalootaa Addaam irraa hanga Daawitii fi qophii waaqeffannaa mana qulqullummaa ibsa.",
        "1 ዜና መዋዕል ነቶም ካብ ምርኮ ዝተመልሱ ካብ ኣዳም ክሳዕ ዳዊት ዘሎ ትውልድን ምድላው ኣምልኾ ቤተ መቅደስን የዘኻኽር።",
        "1 Taariikhdu waxay ku dhiirrigelisaa kuwa qurbaha ka soo noqday abtirsiinta ilaa Daa'uud iyo diyaarinta cibaadada macbudka.",
    ),
    "2CH": (
        "Ezra (Trad.)",
        "የይሁዳ መንግሥት መንፈሳዊ ታሪክ፡ የሰሎሞን ቤተ መቅደስ መመረቅ (7፡14 — 'ሕዝቤ ራሱን ቢያዋርድና ቢጸልይ... እሰማለሁ')፣ የአሳ፣ የኢዮሳፍጥ፣ የሕዝቅያስና የኢዮስያስ ተሐድሶዎች እስከ ቂሮስ አዋጅ (36፡23)።",
        "2 Seenaa Baraa: Seenaa hafuuraa Yihudaa; kadhannaa Solomoon (7:14 'Sabni koo gad of deebisee yoo kadhate...'), haaromsa Hisqiyaas fi Yoosiyaas hanga labsii Qiiros (36:23).",
        "2 ዜና መዋዕል ምረቓ ቤተ መቅደስ (7፡14)፣ ተሃድሶ ሕዝቅያስን ኢዮስያስን ክሳዕ ኣዋጅ ቂሮስ ንምምላስ ኢየሩሳሌም።",
        "2 Taariikhdu waxay xustaa ducada macbudka (7:14), dib-u-habaynta Xisqiyaah iyo Yoosiyaah, ilaa amarkii Kuuros ee soo noqoshada.",
    ),
    "EZR": (
        "Ezra",
        "እግዚአብሔር የነገሥታትን ልብ በመምራት (ቂሮስ፣ ዳርዮስ፣ አርጠስስታ) አይሁድን ከባቢሎን መለሰ፡ መሠዊያውና ቤተ መቅደሱ በዘሩባቤል ተሠራ (ምዕ 1–6)፤ ካህኑ ዕዝራም ሕዝቡን በቅዱሳት መጻሕፍት ትምህርትና በንስሐ አነጸ (ምዕ 7–10)።",
        "Izraa: Deebi'uu boojuu irraa; Zarubaabel mana qulqullummaa ijaare (1–6), Izraan immoo Dubbii Waaqayyoo barsiisuun saba haaresse (7–10).",
        "ዕዝራ ምምላስ ካብ ምርኮ ባቢሎን፣ ህንጸት ቤተ መቅደስ ብዘሩባቤል (ምዕ 1–6)፣ ከምኡ'ውን ተሃድሶ ብትምህርቲ ቃል ኣምላኽ ብዕዝራ (ምዕ 7–10)።",
        "Cesra wuxuu ka sheekaynayaa soo noqoshada Baabiloon, dib-u-dhiska macbudka ee Serubaabel (1-6), iyo baridda Sharciga ee Cesra (7-10).",
    ),
    "NEH": (
        "Nehemiah",
        "ጸሎትና ተግባራዊ አመራር የተጣመሩበት መጽሐፍ፡ ነህምያ በ52 ቀናት የኢየሩሳሌምን ቅጥር በጠላት ተቃውሞ መካከል አነጸ (ምዕ 1–6)፤ ከዕዝራ ጋር ቃሉን በግልጽ አነበቡ (8፡8) እና በንስሐና በቃል ኪዳን ተሐድሶ መሩ (ምዕ 8–13)።",
        "Nahimiyaa: Kadhannaafi hojii geggeessummaa: guyyaa 52 keessatti dallaa Yerusaalem ijaare (1–6); Dubbicha ifatti dubbisanii (8:8) haaromsa kakuu gaggeessan.",
        "ነህምያ ብጸሎትን ተግባርን ንመንደቕ ኢየሩሳሌም ኣብ 52 መዓልቲ ሃነጸ (ምዕ 1–6)፣ ምስ ዕዝራ ድማ ንሕዝቢ ብቃል ኣምላኽ ኣሐደሰ (ምዕ 8–13)።",
        "Nexemyaah wuxuu isku daraa duco iyo hoggaan: derbigii Yeruusaalem wuxuu ku dhisay 52 maalmood (1-6), kaddibna dadka ayuu dib u cusbooneysiiyay (8-13).",
    ),
    "EST": (
        "Anonymous",
        "የእግዚአብሔር ስም በግልጽ ባይጠራም ሉዓላዊ እጁ በሁሉም ቦታ ይሠራል። ሐማ አይሁድን ለማጥፋት ቢያሴርም፣ ንግሥት አስቴር ('ለዚህ ዘመን የመጣሽው ምን ይታወቃል?' 4፡14) በድፍረት በመቆም ሕዝቧን አዳነች (የፉሪም በዓል)።",
        "Asteer: Maqaan Waaqayyoo kallattiin hin waamaminis harki isaa hunduma hooggana. Asteer ('Tarii yeroo akkasiitiif ta'a' 4:14) saba ishee badiisa jalaa oolchite.",
        "ኣስቴር ምንም እኳ ስም ኣምላኽ ብግልጺ እንተዘይተጠቕሰ፣ ሉዓላዊ ምሕላው ኣምላኽ ብንግሥቲ ኣስቴር ('ምናልባት ከምዚ ንዝበለ ጊዜ...') ንሕዝቡ ኣድኃነ።",
        "Esteer waxay muujinaysaa gacanta qarsoon ee Ilaah: Boqorad Esteer ('waxaa laga yaabaa in waqtigan loo keenay', 4:14) ayaa dadkeedii badbaadisay.",
    ),
    "JOB": (
        "Anonymous",
        "ጻድቁ ኢዮብ በሰይጣን ፈተና ሀብቱን፣ ልጆቹንና ጤናውን ሲያጣ ለምን መከራ እንደመጣ ያነሣል። የጓደኞቹ ቀላል መልስ ('መከራ ሁሉ ለግል ኃጢአት ቅጣት ነው') ሐሰት ተባለ፤ እግዚአብሔር በዐውሎ ነፋስ መልስ ሰጥቶ (ምዕ 38–42) 'ቤዛዬ ሕያው እንደሆነ አውቃለሁ' (19፡25) የሚል ተስፋ ያሳያል።",
        "Iyoob: Rakkina namoota qajeeloo irratti gaaffii kaasa; deebiin michootaa dogoggora ta'ee Waaqayyo obomboleettii keessaan ol-aantummaa isaa ibsa (38–42). Abdiin Iyoob: 'Furaan koo akka jiraatu nan beeka' (19:25).",
        "ኢዮብ ሕቶ ሥቃይ ጻድቃን የልዕል፤ መልሲ የዕሩኹ ተነጽጉ፣ ኣምላኽ ልዑል ጥበቡ ይገልጽ (ምዕ 38–42)። ኢዮብ 'ተበጃወይ ሕያው ምዃኑ እፈልጥ እየ' (19፡25) ይብል።",
        "Ayuub wuxuu ka doodayaa dhibaatada dadka xaqa ah; Ilaah baa duufaanka dhexdiisa ka jawaaba (38-42), Ayuubna wuxuu qiraa 'Madaxfurahaygu wuu nool yahay' (19:25).",
    ),
    "PSA": (
        "David & Others",
        "150 መዝሙሮች በ5 መጻሕፍት የተከፋፈሉ የእስራኤልና የቤተ ክርስቲያን የጸሎት ሕይወት ናቸው፡ ልቅሶ፣ ንስሐ (መዝ 51)፣ ምስጋና (መዝ 103)፣ ትምህርት (መዝ 1፣ 119) እና የመሲሑ ትንቢት (መዝ 2፣ 22፣ 110 — 'ጌታዬን በቀኜ ተቀመጥ አለው')።",
        "Faarfannaa (150): Kitaabota 5tti qoodamee kadhannaa, galata (103), gaabbii (51), Dubbii Waaqayyoo (119) fi raajii Masihiichaa (2, 22, 110) qabata.",
        "መዝሙራት (150) ናይ እስራኤልን ቤተ ክርስቲያንን መጽሓፍ ጸሎት፣ ምስጋና (103)፣ ንስሓ (51) እና ትንቢታት መሲሕ (2፣ 22፣ 110) እዩ።",
        "Sabuurrada (150) waa buugga ducada iyo ammaanta (103), toobadda (51), iyo waxsii sheegidda Masiixa (2, 22, 110).",
    ),
    "PRO": (
        "Solomon & Wise Men",
        "ጥበብ ማለት እውቀት ብቻ ሳይሆን በእግዚአብሔር ፈሪሃ ሕይወትን በጽድቅ መምራት ነው (1፡7)። ስለ ሥራ፣ ንግግር፣ ትዳር፣ ልጅ አስተዳደግ፣ ገንዘብና ትሕትና ይመክራል (3፡5–6 'በፍጹም ልብህ በእግዚአብሔር ታመን')፤ ክርስቶስም የእግዚአብሔር ጥበብ ሆነልን (1 ቆሮ 1፡30)።",
        "Fakkeenya: Ogummaa jireenyaa: 'Jalqabni ogummaa Waaqayyoon sodaachuudha' (1:7); 'Garaa kee guutuudhaan Waaqayyoon amanadhu' (3:5–6). Kiristoos ogummaa keenya (1 Qor 1:30).",
        "ምሳሌ ንመዓልታዊ ሕይወት ዝጠቅም ፍርሃት እግዚኣብሔርን (1፡7) ትውክልቲ ኣብ ኣምላኽን (3፡5-6) ይምህር።",
        "Maahmaahyadu waxay baraysaa xigmadda nolosha: 'Cabsida Rabbiga' (1:7) iyo 'Ku kalsoonow Rabbiga qalbigaaga oo dhan' (3:5-6).",
    ),
    "ECC": (
        "Solomon",
        "መክብብ 'ከንቱ ከንቱ... ከፀሐይ በታች' የሚል መጽሐፍ ሲሆን፣ ጥበብ፣ ሀብት፣ ደስታና ሥራ ብቻቸውን የሰውን ልብ እንደማይሞሉ ያሳያል። መደምደሚያው ግን ግልጽ ነው (12፡13)፡ 'እግዚአብሔርን ፍራ፣ ትእዛዙንም ጠብቅ'።",
        "Lallabaa: 'Aduu jalatti waan hundinuu qullaadha.' Qabeenyiifi gammachuun biyya lafaa nama hin quubsu; dhumni dubbichaa: 'Waaqayyoon sodaadhu, abboommii isaas eegi' (12:13).",
        "መክብብ ዓለማዊ ሀብትን ተድላን ብዘይ ኣምላኽ ከንቱ ምዃኑ፣ መደምደምታኡ ግና 'ንኣምላኽ ፍራህ፣ ትእዛዛቱ'ውን ሓሉ' (12፡13) ይብል።",
        "Wacdiyuhu wuxuu muujinayaa in hantida iyo raaxada dunidu madhan yihiin Ilaah la'aantiis; gunaanadkuna waa 'Ilaah ka cabso' (12:13).",
    ),
    "SNG": (
        "Solomon",
        "መኃልየ መኃልይ እግዚአብሔር የፈጠረውን የትዳር ፍቅር ውበት፣ ታማኝነትና ደስታ ('ብዙ ውኃ ፍቅርን አያጠፋውም' 8፡7) የሚዘምር መጽሐፍ ሲሆን፣ የክርስቶስና የቤተ ክርስቲያንን ፍቅር በሚስጥር ያንጸባርቃል (ኤፌ 5፡32)።",
        "Weedduu Weedduu: Bareedina jaalala gaa'elaa Waaqayyo uumee ('Bishaan baay'een jaalala hin dhaamsu' 8:7) fi fakkii jaalala Kiristoos waldaaf qabu.",
        "መኃልየ መኃልይ ቅዱስ ፍቕሪ ሓዳርን (8፡7) ምሳሌ ፍቕሪ ክርስቶስ ንቤተ ክርስቲያንን (ኤፌ 5፡32) የዘምር።",
        "Heesta Heesaha waxay ammaantaa jacaylka daahirsan ee guurka (8:7) iyo sawirka jacaylka Masiixa ee kaniisadda (Ef 5:32).",
    ),
    "ISA": (
        "Isaiah",
        "ኢሳይያስ 'የብሉይ ኪዳን ወንጌል' ይባላል፡\n"
        "• ምዕ 1–39 (ፍርድና መታመን)፡ ቅዱስ ቅዱስ ቅዱስ (ምዕ 6)፣ ከድንግል የሚወለድ አማኑኤል (7፡14)፣ ድንቅ መካር ኃያል አምላክ (9፡6)።\n"
        "• ምዕ 40–66 (መጽናናትና ቤዛነት)፡ የመከራው ባሪያ ስለ ኃጢአታችን መውጋት (ምዕ 53)፣ የመሲሑ መንፈስ ቅባት (61፡1 -> ሉቃ 4፡18) እና አዲስ ሰማይና ምድር (ምዕ 65–66)።",
        "Isaayaas ('Wangeela Kakuu Moofaa'):\n"
        "• Boq. 1–39: Qulqulluu (6), Amaanu'el durbeerraa dhalatu (7:14), Waaqa Jabaa (9:6).\n"
        "• Boq. 40–66: Garbicha dhiphatu Kiristoos (Boq. 53), dibamuu Masihiichaa (61:1) fi waaqa haaraa fi lafa haaraa (65–66).",
        "ኢሳይያስ 'ወንጌል ብሉይ ኪዳን' ይብሃል፡ ቅድስና ኣምላኽ (ምዕ 6)፣ ኣማኑኤል ካብ ድንግል (7፡14)፣ ኃያል ኣምላኽ (9፡6)፣ ዝተሰቕለ መሲሕ (ምዕ 53)፣ ሓድሽ ሰማይን ምድርን (65–66)።",
        "Ishacyaah waxaa loo yaqaan 'Injiilka Axdigii Hore': Ilaah Quduuska ah (6), Imaanu'eel (7:14; 9:6), Addoonka Xanuunsanaya ee Masiixa (53), iyo samo cusub (65-66).",
    ),
    "JER": (
        "Jeremiah",
        "ነቢዩ ኤርምያስ ለ40 ዓመታት እያለቀሰ ይሁዳ ከባቢሎን ፍርድ በፊት ንስሐ እንዲገባ ሰበከ። የባቢሎን 70 ዓመት ምርኮን ተንብዮ (29፡10–11 'የሰላምና የመጨረሻ ተስፋ ሐሳብ')፣ ከሁሉ በላይ የሆነውን የአዲስ ኪዳን ተስፋ (31፡31–34 — ሕጉ በልብ መጻፉና የኃጢአት ሙሉ ይቅርታ) አወጀ።",
        "Ermiyaas: Waggaa 40 boochuun akeekkachiise; boojuu waggaa 70 (29:11 'yaada nagaa fi abdii') fi abdii Kakuu Haaraa garaa irratti caafamu (31:31–34) labse.",
        "ኤርምያስ ን40 ዓመት ንይሁዳ ናብ ንስሓ ጸውዐ፣ ምርኮ 70 ዓመትን (29፡11) ኣብ ልቢ ዝጽሓፍ ሓድሽ ኪዳንን (31፡31-34) ተነበየ።",
        "Yeremyaah wuxuu digay 40 sano, wuxuu sii sheegay 70-ka sano ee maxaabiisnimada (29:11) iyo Axdiga Cusub ee qalbiga ku qoran (31:31-34).",
    ),
    "LAM": (
        "Jeremiah",
        "በ586 ዓ.ዓ ኢየሩሳሌም ከወደመች በኋላ በግጥም የተጻፉ አምስት የሐዘን መዝሙሮች። በጥፋቱ መካከል እጅግ የሚያበራው የተስፋ ቃል (3፡22–23)፡ 'የእግዚአብሔር ምሕረት አያልቅም፤ በየማለዳው አዲስ ነው፤ ታማኝነትህ ብዙ ነው።'",
        "Faaruu Ermiyaas: Walaloo gaddaa 5 diigamuu Yerusaalem booda; gidduu isaatti abdii ifaa (3:22–23): 'Araarri Waaqayyoo hin dhumu; ganama ganama haaraadha.'",
        "ሰቆቃወ ኤርምያስ ድኅሪ ውድቀት ኢየሩሳሌም ዝተጻሕፈ እዩ፤ ማእከሉ ግና (3፡22-23) 'ምሕረት እግዚኣብሔር ኣይውዳእን፣ በብንግሆኡ ሓድሽ እዩ' ይብል።",
        "Baroordiiqda waa gabayo baroor ah burburkii Yeruusaalem kaddib; balse bartamaha waxaa ku yaal (3:22-23): 'Naxariistiisu aroor kasta way cusub tahay.'",
    ),
    "EZK": (
        "Ezekiel",
        "ካህኑ ሕዝቅኤል በባቢሎን ምርኮ መካከል የእግዚአብሔርን የክብር ዙፋን (ምዕ 1) እና ከረከሰው ቤተ መቅደስ የክብሩ መለየትን አየ (ምዕ 10)። ከፍርድ በኋላ ግን እግዚአብሔር የድንጋይን ልብ አውጥቶ የሥጋ ልብና አዲስ መንፈስ እንደሚሰጥ (ምዕ 36)፣ የደረቁ አጥንቶች በመንፈስ ሕያው እንደሚሆኑ (ምዕ 37) ተነበየ።",
        "Hisqi'el: Boojuu keessatti ulfina Waaqayyoo arge (1, 10); boodas dhagaa garaa baasee garaa haaraa fi hafuura haaraa kennuu (36) fi lafee gogoo kaasuun (37) abdachiise.",
        "ሕዝቅኤል ኣብ ምርኮ ባቢሎን ኮይኑ ክብሪ ኣምላኽ ረኣየ (ምዕ 1)፣ ኣምላኽ ሓድሽ ልብን ሓድሽ መንፈስን ከም ዝህብን (ምዕ 36) ዝነቐጹ ኣዕጽምቲ ሕያዋን ከም ዝኾኑን (ምዕ 37) ተነበየ።",
        "Xisqiyeel wuxuu ku arkay Baabiloon sharafta Ilaah (1, 10), ballanka qalbi cusub iyo ruux cusub (36), iyo lafihii engeganaa oo soo noolaaday (37).",
    ),
    "DAN": (
        "Daniel",
        "ዳንኤልና ሦስቱ ጓደኞቹ በባቢሎን ቤተ መንግሥት ያለ ማጎብደድ በእምነት ጸኑ (የእሳት እቶን ምዕ 3፤ የአንበሶች ጉድጓድ ምዕ 6)። የዳንኤል ራእዮች (ምዕ 2፣ 7፣ 9) የዓለም ግዛቶች አልፈው በደመና የሚመጣው የሰው ልጅ (ክርስቶስ 7፡13–14) ዘላለማዊ መንግሥት እንደሚመሠርት ያውጃሉ።",
        "Daani'el: Ejjennoo amanamaa (booll'a abiddaa 3; boolla leencaa 6) fi mul'ata mootummaa Ilma Namaa (Kiristoos 7:13–14) isa bara baraaf hin badne.",
        "ዳንኤልን ሠለስተ ብጾቱን ኣብ ባቢሎን ብእምነት ጸንዑ (ምዕ 3፣ 6)፤ ራእያቱ ድማ ዘለዓለማዊት መንግሥቲ ወዲ ሰብ (ክርስቶስ 7፡13-14) የበሥሩ።",
        "Daanyeel wuxuu muujinayaa daacadnimada (foornada dabka 3; godka libaaxyada 6) iyo aragtiyada boqortooyada weligeed ah ee Wiilka Aadanaha (7:13-14).",
    ),
    "HOS": (
        "Hosea",
        "እግዚአብሔር ነቢዩን ሆሴዕን ታማኝ ያልሆነችውን ጎሜርን እንዲያገባና ከባርነት እንዲዋጃት አዘዘው — ሰሜናዊው እስራኤል ጣዖት ቢከተልም የእግዚአብሔርን 'ሄሴድ' (የማይለወጥ ፍቅር) ለማሳየት። 'መሥዋዕትን ሳይሆን ምሕረትን እወዳለሁ' (6፡6)።",
        "Hose'aa: Fuudhaafi furmaata Gomeeriin jaalala kakuu Waaqayyoo isa hin dhumne argisiisa ('Aarsaa utuu hin ta'in araara nan jaalladha' 6:6).",
        "ሆሴዕ ብታሪኽ ሓዳሩ ዘይልወጥ ፍቕሪ እግዚኣብሔር ንእስራኤል የርኢ ('ካብ መሥዋዕቲ ምሕረት እፈቱ' 6፡6)።",
        "Hooseeca wuxuu guurkiisa ku sawirayaa jacaylka axdiga ee aan dhammaan ('Waxaan rabaa naxariis ee ma aha allabari', 6:6).",
    ),
    "JOL": (
        "Joel",
        "አስከፊው የአንበጣ መቅሠፍት በሚመጣው 'የእግዚአብሔር ቀን' ፍርድ ላይ የንስሐ ጥሪ ያቀርባል ('ልባችሁን እንጂ ልብሳችሁን አትቅደዱ' 2፡13)። ቀጥሎም በበዓለ ሃምሳ (ሐዋ 2) የተፈጸመው 'በሥጋ ሁሉ ላይ መንፈሴን አፈስሳለሁ' (2፡28–32) የሚለው ተስፋ ይገኛል።",
        "Iyyu'el: Dha'icha awwaannisaa irraa gara gaabbii garaatti ('Uffata keessan utuu hin ta'in garaa keessan tarsaasaa' 2:13) fi dhangala'uu Hafuura Qulqulluu (2:28 -> HoE 2).",
        "ኢዮኤል 'ክዳንኩም ዘይኮነስ ልብኹም ቅደዱ' ብምባል ናብ ንስሓ ይጽውዕ (2፡13)፣ ምፍሳስ መንፈስ ቅዱስ'ውን ይንበ (2፡28 -> ግብሪ 2)።",
        "Yooeel wuxuu ku baaqaa toobad ('Qalbigiinna jeexaa', 2:13) wuxuuna sii sheegaa ku shubista Ruuxa Quduuska ah (2:28 -> Falimaha 2).",
    ),
    "AMO": (
        "Amos",
        "ከይሁዳ የመጣው እረኛ አሞጽ የሰሜኑን እስራኤል ድሆችን መበዝበዝ፣ ሙስናና ግብዝ አምልኮ ይገሥጻል። የእግዚአብሔር ቃል፡ 'ፍርድ እንደ ውኃ፣ ጽድቅም እንደማይደርቅ ፈሳሽ ይፍሰስ' (5፡24) እና የዳዊት የወደቀ ድንኳን እንደሚታደስ ተስፋ (9፡11)።",
        "Amoos: Cunqursaa hiyyeessotaa fi amantii sobaa balaaleffata: 'Haqni akka bishaanii, qajeelummaanis akka laga hin gognee haa ya'u' (5:24).",
        "ኣሞጽ ንግፍዒ ድኻታትን ግብዝናን ይነቅፍ፤ 'ፍትሒ ከም ማይ፣ ጽድቂ ከም ዘይነጽፍ ውሕጅ ይውሓዝ' (5፡24)።",
        "Caamoos wuxuu cambaareeyaa dulmiga masaakiinta: 'Caddaaladdu ha u qulqusho sida biyo oo kale' (5:24).",
    ),
    "OBA": (
        "Obadiah",
        "የብሉይ ኪዳን አጭሩ መጽሐፍ፡ ኤዶም የወንድሙ የያዕቆብ (ይሁዳ) ውድቀት ላይ ስለ ተደሰተና ስላገዘ የእግዚአብሔር ፍርድ ይወርድበታል። ትዕቢት ይዋረዳል፤ 'መንግሥቱም ለእግዚአብሔር ይሆናል' (ቁ. 21)።",
        "Obadiyaa: Kitaaba gabaabaa Kakuu Moofaa; of-tuulummaan Edoom ni kufa, 'mootummaanis kan Waaqayyoo ta'a' (Lakk. 21).",
        "ኣብድዩ ብዛዕባ ፍርዲ ትዕቢት ኤዶምን 'መንግሥቲ ናይ እግዚኣብሔር ክትከውን እያ' ዝብል ተስፋን ይዛረብ።",
        "Cabadyah waa buugga ugu gaaban: kibirka Edoom waa la xukumayaa, 'boqortooyaduna waxay noqon doontaa ta Rabbiga' (Aayadda 21).",
    ),
    "JON": (
        "Jonah",
        "ዮናስ ወደ ጨካኞቹ ነነዌ እንዳይሄድ ቢሸሽም እግዚአብሔር በዓሣ ሆድ 3 ቀን አስተማረው (የክርስቶስ ሞትና ትንሣኤ ምልክት — ማቴ 12፡40)። 120,000 የነነዌ ሕዝብ ንስሐ ሲገቡ መጽሐፉ የእግዚአብሔርን ለአሕዛብ ሁሉ ያለው ርኅራኄ ያሳያል።",
        "Yoonaas: Baqannaa gara Tarshiish, guyyaa 3 garaa qurxummii keessa (mallattoo du'aa ka'uu Kiristoos Mat 12:40) fi gaabbii Nanawwee; araarri Waaqayyoo saboota hundumaaf ta'uu ibsa.",
        "ዮናስ ካብ ጻውዒት ኣምላኽ ሃዲሙ 3 መዓልቲ ኣብ ከብዲ ዓሣ ምጽንሑ (ምልክት ትንሣኤ ክርስቶስ ማቴ 12፡40) እና ንስሓ ነነዌ ምሕረት ኣምላኽ ንኹሎም ኣሕዛብ የርኢ።",
        "Yoonis wuxuu muujinayaa 3-dii maalmood ee caloosha kalluunka (calaamadda sarakicidda Mat 12:40), toobadda Nineweh, iyo naxariista Ilaah ee quruumaha.",
    ),
    "MIC": (
        "Micah",
        "ሚክያስ በገዢዎች ግፍ ላይ ፍርድንና የመሲሑን መምጣት በአንድነት ይሰብካል፡ አዳኙ ገዥ በቤተልሔም ይወለዳል (5፡2 -> ማቴ 2፡6)፤ እግዚአብሔር ከሰው የሚፈልገው 'ፍርድን ማድረግ፣ ምሕረትን መውደድ፣ በአምላክም ፊት በትሕትና መሄድ' (6፡8) ነው።",
        "Miikiyaas: Murtii jal'inaa fi raajii Beeteliheemitti dhalachuu Masihiichaa (5:2); 'haqa hojjechuu, araara jaallachuu, gad of deebisanii Waaqayyo wajjin deemuu' (6:8).",
        "ሚክያስ ንግፍዒ ይነቅፍ፣ ልደት መሲሕ ኣብ ቤተልሔም ይንበ (5፡2)፣ 'ፍትሒ ምግባር፣ ምሕረት ምፍታውን ብትሕትና ምስ ኣምላኽ ምኻድን' (6፡8) ይምህር።",
        "Miikaah wuxuu sii sheegaa dhalashada Masiixa ee Beytlaxam (5:2) iyo waxa Ilaah kaa rabo: 'caddaalad, naxariis, iyo is-hoosaysiin' (6:8).",
    ),
    "NAM": (
        "Nahum",
        "ከዮናስ ከመቶ ዓመት በኋላ ነነዌ ወደ ጭካኔ ተመለሰች። ናሆም በአሦር ላይ የሚመጣውን ፍርድ ያውጃል፣ ነገር ግን ለተጨቆነው ሕዝብ 'እግዚአብሔር መልካም ነው፤ በመከራ ቀንም መሸሸጊያ ነው' (1፡7) በማለት ያጽናናል።",
        "Naahom: Waggaa 100 booda Nanawween jal'inatti waan deebiteef murtii argatte; 'Waaqayyo gaariidha, guyyaa rakkinaatti dawoodha' (1:7).",
        "ናሆም ድኅሪ 100 ዓመት ኣብ ልዕሊ ነነዌ ዝወረደ ፍርድን 'እግዚኣብሔር ሰናይ እዩ፣ ብመዓልቲ መከራ መዕቆቢ እዩ' (1፡7) ዝብል ምጽንናዕን ይነግር።",
        "Naaxuum wuxuu ku dhawaaqaa xukunka Nineweh boqol sano kaddib iyo qalbi-qaboojinta: 'Rabbigu waa wanaagsan yahay, maalinta dhibkana waa gabbaad' (1:7).",
    ),
    "HAB": (
        "Habakkuk",
        "ዕንባቆም ከእግዚአብሔር ጋር በጸሎት ይነጋገራል፡ ክፉዎች ሲበለጽጉ ለምን ዝም ትላለህ? እግዚአብሔርም 'ጻድቅ በእምነቱ በሕይወት ይኖራል' (2፡4 — በሮሜ 1፡17ና ገላ 3፡11 የተጠቀሰ) በማለት ይመልሳል። በምዕ 3፡17–18 ዕንባቆም የበለስ ዛፍ ባታፈራም በእግዚአብሔር ደስ ይለኛል ይላል።",
        "Imbaaqom: Gaaffii Waaqayyoof dhiyeessuun deebii argate: 'Namni qajeelaan amantii isaatiin jiraata' (2:4 -> Rom 1:17). Boq. 3:17–18 jaalalaafi gammachuu dhugaa agarsiisa.",
        "ዕንባቆም ምስ ኣምላኽ ብጸሎት ይዘራረብ እሞ 'ጻድቕ ብእምነቱ ብሕይወት ክነብር እዩ' (2፡4) ዝብል መልሲ ይቕበል፣ ብ3፡17-18 ድማ ብኣምላኽ ይሕጎስ።",
        "Xabaquuq wuxuu la hadlaa Ilaah, jawaabtuna waa 'Kan xaqa ahu wuxuu ku noolaan doonaa rumaysadkiisa' (2:4 -> Room 1:17), wuxuuna ku farxaa Rabbiga (3:17-18).",
    ),
    "ZEP": (
        "Zephaniah",
        "ሶፎንያስ በይሁዳና በአሕዛብ ላይ የሚመጣውን ታላቅ 'የእግዚአብሔር ቀን' ፍርድ ያስጠነቅቃል፤ በመጨረሻም ለትሑቱ ቅሬታ 'አምላክህ እግዚአብሔር በመካከልህ ኃያል አዳኝ ነው፤ በአንተም ላይ በእልልታ ደስ ይለዋል' (3፡17) በማለት ይዘምራል።",
        "Sofoniyaas: Guyyaa Waaqayyoo isa guddaa akeekkachiisa; dhuma irratti 'Waaqni kee gidduu kee jira, jabaa fayyisuudha, siin gammada' (3:17) jedhee faarfata.",
        "ሶፎንያስ ብዛዕባ መዓልቲ ፍርዲ የጠንቅቕ፣ ኣብ 3፡17 ግና 'እግዚኣብሔር ኣምላኽካ ኣብ ማእከልካ እዩ፣ ዘድኅን ጅግና እዩ፣ ብሓጎስ ብኣኻ ክፍሣሕ እዩ' ይብል።",
        "Sofonyaah wuxuu ka digaa Maalinta Rabbiga, dhammaadkiina wuxuu ku heesaa 'Rabbiga Ilaahaaga ahu dhexdaada buu joogaa, waa xoog badbaadiya' (3:17).",
    ),
    "HAG": (
        "Haggai",
        "ከምርኮ የተመለሱት አይሁድ የራሳቸውን የተሸለሙ ቤቶች እየሠሩ የእግዚአብሔርን ቤተ መቅደስ ሥራ ቸል አሉ። ሐጌ 'መንገዳችሁን ልብ በሉ' (1፡5) በማለት አነሣሥቶ፣ 'ከፊተኛው ይልቅ የዚህ የኋለኛው ቤት ክብር ይበልጣል' (2፡9) የሚል መሲሐዊ ተስፋ ሰጠ።",
        "Haagee: Warra mana ofii ijaaranii mana Waaqayyoo dagatan dammaqsa; 'Ulfinni manicha booddee kan duraa ni caala' (2:9) jedhee jajjabeessa.",
        "ሐጌ ነቶም ካብ ምርኮ ተመሊሶም ቤተ መቅደስ ምህናጽ ዝረስዑ የንቅሕ፣ 'ክብሪ እዛ ዳሕረወይቲ ቤት ካብታ ቀዳመይቲ ክበልጽ እዩ' (2፡9) ይብል።",
        "Xaggay wuxuu ku dhiirrigeliyaa soo noqdayashii inay dhisaan guriga Ilaah, isagoo ballanqaadaya in sharaftiisa dambe ka badnaan doonto tii hore (2:9).",
    ),
    "ZEC": (
        "Zechariah",
        "ዘካርያስ በምሥራች የመሲሕ ትንቢቶች የበለጸገ ነው፡ ትሑቱ ንጉሥ በአህያ ውርንጭላ መግባቱ (9፡9)፣ በ30 ብር መሸጡ (11፡12)፣ የወጉትን ማየታቸው (12፡10)፣ ለኃጢአት መንጻት የተከፈተ ምንጭ (13፡1) እና የጌታ ዳግም መምጣት በደብረ ዘይት (ምዕ 14)።",
        "Zakaariyaas: Raajii Masihii hedduu qabata: harree irra taa'ee dhufuu (9:9), meetii 30tti gurguramuu (11:12), waraansa isaa (12:10) fi madda qulqullaa'inaa (13:1).",
        "ዘካርያስ ብትንቢታት መሲሕ ዝሃብተመ እዩ፡ ብጻዕብ ኣድጊ ምእታዉ (9፡9)፣ ብ30 ብሩር ምሻጡ (11፡12)፣ ምውጋኡን (12፡10) ንምንጻህ ሓጢኣት ዝተኸፍተ ፈልፋሊ ማይን (13፡1)።",
        "Sakaryaah wuxuu hodan ku yahay sii sheegidda Masiixa: gelitaanka dameerka (9:9), 30 qalin ah (11:12), kii la muday (12:10), iyo isha nadiifinta (13:1).",
    ),
    "MAL": (
        "Malachi",
        "የብሉይ ኪዳን የመጨረሻ ድምፅ፡ የካህናትንና የሕዝቡን የቀዘቀዘ አምልኮ፣ መፋታትንና ሥርቆትን ('እኔ እግዚአብሔር አልለወጥም' 3፡6) ይወቅሳል፤ ከዚያም መንገድ የሚጠርገው ኤልያስ (መጥምቁ ዮሐንስ) እና 'የጽድቅ ፀሐይ' ኢየሱስ ክርስቶስ መምጣቱን (4፡2) ያውጃል።",
        "Miilkiyaas: Xumura Kakuu Moofaa; waaqeffannaa qabbanaa'aa qeeqa ('Ani Waaqayyo hin jijjiiramu' 3:6); dhufaatii Yohaannisii fi Biiftuu Qajeelummaa (Kiristoos 4:2) labsa.",
        "ሚልክያስ ናይ መወዳእታ ነቢይ ብሉይ ኪዳን ኮይኑ ('ኣነ እግዚኣብሔር ኣይልወጥን' 3፡6)፣ መምጽኢ መጥምቅ ዮሐንስን 'ፀሓይ ጽድቂ' ክርስቶስን (4፡2) የበሥር።",
        "Malaakii waa codkii u dambeeyey ee Axdigii Hore: 'Anigu Rabbigu isma beddelo' (3:6), wuxuuna sii sheegaa Yooxanaa iyo 'Qorraxda Xaqnimada' (4:2).",
    ),
    "MAT": (
        "Matthew",
        "ማቴዎስ ኢየሱስ የአብርሃምና የዳዊት ልጅ፣ የብሉይ ኪዳንን ትንቢት ሁሉ የፈጸመ ንጉሥ መሲሕ መሆኑን ያረጋግጣል። 5 ዋና ስብከቶችን ይይዛል — በተለይም የተራራው ስብከት (ምዕ 5–7) — በሞቱና በትንሣኤውም ታላቁን ተልእኮ ይሰጣል (28፡18–20 'በአብ በወልድ በመንፈስ ቅዱስ ስም አጥምቁ')።",
        "Maatewos: Yesuus Mootii Masihii raajii Kakuu Moofaa hundaa raawwate ta'uu mirkaneessa. Lallaba gurguddaa 5 (Lallaba Tulluu Boq. 5–7) fi Ergama Guddaa (28:18–20) qabata.",
        "ማቴዎስ ኢየሱስ ትንቢት ብሉይ ኪዳን ዝፈጸመ ንጉሥን መሲሕን ምዃኑ የርኢ፣ ስብከት እምባ (ምዕ 5–7) እና ዓቢ ተልእኾ (28፡18-20) ይሕዝ።",
        "Matayos wuxuu caddeeyaa in Ciise yahay Boqorka iyo Masiixa buuxiyey Axdigii Hore; Wacdigii Buurta (Cut. 5-7) iyo Amarka Weyn (28:18-20).",
    ),
    "MRK": (
        "John Mark",
        "ማርቆስ በጴጥሮስ ምስክርነት የተጻፈ ፈጣን ወንጌል ነው። ኢየሱስ በተአምራት፣ በአጋንንት ላይ ባለው ሥልጣንና በመስቀል ሥራው የሚገለጥ መከራ የተቀበለ የእግዚአብሔር ልጅ ነው። መሪ ጥቅስ (10፡45)፡ 'የሰው ልጅም ሊያገለግልና ነፍሱን ለብዙዎች ቤዛ ሊሰጥ እንጂ እንዲያገለግሉት አልመጣም።'",
        "Maarqos: Wangeela saffisaa ragaa Phexroos irratti caafame. Yesuus tajaajilaa jabaa: 'Ilmi Namaa tajaajiluufi lubbuu isaa furii hedduuf kennuuf dhufe' (10:45).",
        "ማርቆስ ቅልጡፍን ተግባራውን ወንጌል እዩ፡ 'ወዲ ሰብ ከገልግልን ነፍሱ ንብዙሓት በጃ ኪህብን መጸ' (10፡45)።",
        "Markos waa Injiilka degdegga ah: 'Wiilka Aadanuhu wuxuu u yimid inuu adeego oo naftiisa madaxfurasho u bixiyo kuwo badan' (10:45).",
    ),
    "LUK": (
        "Luke",
        "ሐኪሙና ታሪክ ጸሐፊው ሉቃስ በምርመራ የተጻፈ ትክክለኛ የኢየሱስን ሕይወት ያቀርባል። ኢየሱስ ለተገፉት፣ ለድሆች፣ ለሴቶችና ለአሕዛብ (ሳምራዊው፣ አባካኙ ልጅ ምዕ 15) የተላከ አዛኝ አዳኝ መሆኑን ያጎላል (19፡10 'የሰው ልጅ የጠፋውን ሊፈልግና ሊያድን መጥቷል')።",
        "Luqaas: Seenaa qorame: Yesuus hiyyeessota, dubartootaafi sabootaaf (Fakkeenya Ilma badee Boq. 15) Fayyisaa dhufedha (19:10).",
        "ሉቃስ ብጥንቃቐ ዝተመርመረ ታሪኽ ኢየሱስ እዩ፤ ኢየሱስ ንዝጠፍኡ ክደልን ከድኅንን ዝመጸ መድኃኒ (19፡10፣ ምዕ 15) ምዃኑ የጉልሕ።",
        "Luukos waa taariikh la hubiyey: Ciise waa Badbaadiyaha u yimid inuu raadiyo oo badbaadiyo kuwa lumay (19:10; Cut. 15).",
    ),
    "JHN": (
        "John",
        "ዮሐንስ ከሌሎቹ 3 ወንጌላት በተለየ መንገድ የኢየሱስን መለኮታዊ ማንነት በጥልቀት ይገልጻል፡ 7 ምልክቶች (ውኃ ወደ ወይን እስከ አልዓዛር ትንሣኤ) እና 7 'እኔ ነኝ' መግለጫዎች (የሕይወት እንጀራ፣ የዓለም ብርሃን፣ መልካሙ እረኛ፣ ትንሣኤና ሕይወት)። ዓላማው (20፡31)፡ በኢየሱስ አምነን የዘላለም ሕይወት እንድናገኝ ነው።",
        "Yohaannis: Waaqummaa Yesuus mallattoolee 7 (bishaan wayinii gochuu hanga du'aa ka'uu Alaazaar) fi labsii 'Ani dha' 7tiin ibsa; kaayyoon isaa (20:31): amanuu fi jireenya bara baraa argachuudha.",
        "ዮሐንስ መለኮትነት ኢየሱስ ብ7 ተኣምራትን 7 'ኣነ እየ' ቃላትን ይገልጽ፤ ዕላማኡ (20፡31) ብኢየሱስ ኣሚንና ናይ ዘለዓለም ሕይወት ምርካብ እዩ።",
        "Yooxanaa wuxuu muujinayaa ilaahnimada Ciise iyadoo loo marayo 7 calaamadood iyo 7 'Anigu waxaan ahay'; ujeeddadu waa rumaysad iyo nolol weligeed ah (20:31).",
    ),
    "ACT": (
        "Luke",
        "የሐዋርያት ሥራ የሉቃስ ሁለተኛ ክፍል ሲሆን በመንፈስ ቅዱስ ኃይል (1፡8) የጥንቷ ቤተ ክርስቲያን እንዴት ከኢየሩሳሌም ወደ ይሁዳ፣ ሰማርያ (የኢትዮጵያዊው ጃንደረባ መዳን ምዕ 8) እና እስከ ሮም (የጳውሎስ 3 ሚሲዮናዊ ጉዞዎች) እንደተስፋፋች ይተርካል።",
        "Hojii Ergamootaa: Hafuurri Qulqulluun (1:8) waldaa Yerusaalemii gara Samaariyaa (Itoophiyaawicha Boq. 8) fi hanga Roomaatti (imala Phaawulos) akkamitti babal'ise ibsa.",
        "ግብሪ ሐዋርያት ካልኣይ ክፋል ሉቃስ ኮይኑ፣ ብኃይሊ መንፈስ ቅዱስ (1፡8) ወንጌል ካብ ኢየሩሳሌም ናብ ሰማርያ (ምዕ 8 ኢትዮጵያዊ) ከምኡ'ውን ናብ ሮሜ ከም ዝበጽሐ ይነግር።",
        "Falimaha Rasuulladu waa qaybta labaad ee Luukos: fiditaanka kaniisadda ee xoogga Ruuxa Quduuska ah (1:8) min Yeruusaalem ilaa Itoobiyaanka (8) iyo Rooma.",
    ),
    "ROM": (
        "Paul",
        "የሮሜ መልእክት የክርስትና እምነት እጅግ የተደራጀ የወንጌል ማብራሪያ ነው፡\n"
        "• ምዕ 1–3፡20 — አይሁድም አሕዛብም ሁሉ በኃጢአት ሥር ናቸው።\n"
        "• ምዕ 3፡21–5 — በክርስቶስ ደም በጸጋ በእምነት መጽደቅ (Justification)።\n"
        "• ምዕ 6–8 — ከኃጢአት ነጻነትና በመንፈስ ቅዱስ ሕይወት፤ በክርስቶስ ፍቅር ምንም አይለየንም (ምዕ 8)።\n"
        "• ምዕ 9–11 — የእግዚአብሔር ሉዓላዊ ምርጫና የእስራኤል ተስፋ።\n"
        "• ምዕ 12–16 — ራስን ሕያው መሥዋዕት አድርጎ በፍቅርና በትሕትና መኖር።",
        "Roomaa: Ibsa Wangeelaa isa gadi fagoo:\n"
        "• 1–3:20: Cubbuu ilma namaa hundaa.\n"
        "• 3:21–5: Ayyaanaan amantiin qajeelota ta'uu.\n"
        "• 6–8: Jireenya Hafuura Qulqulluu fi abdii (Boq. 8).\n"
        "• 9–11: Filannoo ol-aanaa Waaqayyoo.\n"
        "• 12–16: Jireenya qulqulluu fi jaalalaa.",
        "ሮሜ ዝርዝር ትምህርቲ ወንጌል እዩ፡ ኩሉ ሰብ ሓጢኣተኛ ምዃኑ (1–3)፣ ብእምነት ምጽዳቕ (3–5)፣ ብመንፈስ ቅዱስ ሓድሽ ሕይወት (6–8)፣ ተስፋ እስራኤል (9–11) እና ቅዱስ ናብራ (12–16)።",
        "Rooma waa sharaxaadda ugu buuxda ee Injiilka: dembiga aadanaha (1-3), xaq-yeelidda rumaysadka (3-5), nolosha Ruuxa (6-8), iyo nolol quduus ah (12-16).",
    ),
    "1CO": (
        "Paul",
        "ጳውሎስ በቆሮንቶስ ጉባኤ ውስጥ የነበሩትን መከፋፈል፣ ዝሙት፣ የፍርድ ቤት ክርክር፣ የጌታ እራት ሥርዓት መጓደልና ስለ መንፈስ ስጦታዎች ትምክህት ያርማል። 'ከክርስቶስ ሌላ መሠረት የለም' (3፡11)፣ ከስጦታዎች ሁሉ የሚበልጠው ፍቅር ነው (ምዕ 13)፣ የክርስቶስ ትንሣኤም የእምነታችን ዋስትና ነው (ምዕ 15)።",
        "1 Qorontos: Gargar bahiinsa waldaa sirreessa; 'bu'uurri Kiristoos dha' (3:11), jaalala hunda caalu (Boq. 13), fi dhugaa du'aa ka'uu (Boq. 15).",
        "1 ቆሮንቶስ ምፍልላይን ሥርዓት ኣልቦነትን ይእርም፣ ፍቕሪ (ምዕ 13) እና ትንሣኤ ክርስቶስ (ምዕ 15) የጉልሕ።",
        "1 Korintos waxay saxdaa kala qaybsanaanta kaniisadda; jacaylku waa kan ugu weyn (Cut. 13), sarakicidda Masiixuna waa aasaaska (Cut. 15).",
    ),
    "2CO": (
        "Paul",
        "ጳውሎስ ሐዋርያዊ አገልግሎቱን በትሕትናና በእውነተኛነት ይከላከላል፡ 'ይህ የወንጌል መዝገብ በሸክላ ዕቃ ውስጥ አለ' (4፡7)፤ ክርስቶስ በእኛ ፈንታ ኃጢአት ሆነ (5፡21)፤ የእግዚአብሔር ጸጋ በድካም ውስጥ ይፈጸማል (12፡9)።",
        "2 Qorontos: 'Qabeenyi kun qodaa suphee keessa jira' (4:7); Kiristoos nuuf jedhee cubbuu ta'e (5:21); 'Ayyaanni koo siif ga'a, humni koo dadhabina keessatti raawwatama' (12:9).",
        "2 ቆሮንቶስ 'ኃይለይ ብድኻም ይፍጸም እዩ' (12፡9)፣ ኣገልግሎት ዕርቂ (5፡17-21) እና ሓጎስ ልግስና (ምዕ 8–9) ይምህር።",
        "2 Korintos waxay ka hadlaysaa adeegga dib-u-heshiisiinta (5:17-21) iyo 'Nimcadaydu way kugu filan tahay, xooggaygu daciifnimada buu kaamil ku noqdaa' (12:9).",
    ),
    "GAL": (
        "Paul",
        "የነጻነት ወንጌል መግለጫ! አንዳንድ አስተማሪዎች አሕዛብ ለመዳን መገረዝና የሙሴን ሕግ መጠበቅ አለባቸው ሲሉ፣ ጳውሎስ በጽኑ ይቃወማል፡ 'ሰው በኢየሱስ ክርስቶስ በማመን እንጂ በሕግ ሥራ እንዳይጸድቅ እናውቃለን' (2፡16)፤ 'በመንፈስ ተመላለሱ' (የመንፈስ ፍሬ 5፡22–23)።",
        "Galaatiyaa: Bilisummaa Wangeelaa! 'Namni hojii seeraatiin utuu hin ta'in amantii Kiristoosiin qajeelaa ta'a' (2:16); 'Ija Hafuuraa' (5:22–23).",
        "ገላትያ ሓርነት ወንጌል ይከላኸል፡ ሰብ ብግብሪ ሕጊ ዘይኮነስ ብእምነት ክርስቶስ ይጸድቕ (2፡16)፣ ፍረ መንፈስ ቅዱስ (5፡22-23) የፍሪ።",
        "Galatiyaa waxay difaacdaa xorriyadda Injiilka: xaq-yeeliddu waa rumaysadka Masiixa keliya (2:16), ee ma aha sharciga; Midhaha Ruuxa (5:22-23).",
    ),
    "EPH": (
        "Paul",
        "የቤተ ክርስቲያንን ሰማያዊ ክብርና ምድራዊ አካሄድ ያጣምራል፡\n"
        "• ምዕ 1–3 (በክርስቶስ ያለን ሀብት)፡ ከዓለም መፈጠር በፊት መመረጥ፣ በጸጋ በእምነት መዳን (2፡8–9)፣ አይሁድና አሕዛብ አንድ አካል መሆን።\n"
        "• ምዕ 4–6 (የተገባ አካሄድ)፡ የመንፈስ አንድነት፣ የትዳርና የቤተሰብ ፍቅር፣ እና የእግዚአብሔር ሙሉ የጦር ዕቃ (6፡10–18)።",
        "Efesoon:\n"
        "• Boq. 1–3: Qabeenya Kiristoos keessaa, ayyaanaan fayyuu (2:8–9) fi tokkummaa.\n"
        "• Boq. 4–6: Jireenya haaraa, maatiifi mi'a lolaa hafuuraa (6:10–18).",
        "ኤፌሶን ካብ ምዕ 1–3 ብክርስቶስ ዝተዋህበና በረከትን ብጸጋ ምድኃንን (2፡8-9)፣ ካብ ምዕ 4–6 ድማ ሓድነት፣ ቅዱስ ናብራን ኣጽዋር ኣምላኽን (6፡10-18) ይምህር።",
        "Efesos (1-3) waxay baraysaa nimcada badbaadada (2:8-9) iyo midnimada kaniisadda; (4-6) nolol cusub iyo hubka Ilaah (6:10-18).",
    ),
    "PHP": (
        "Paul",
        "ጳውሎስ ከሮም እስር ቤት ሆኖ ለፊልጵስዩስ ወዳጆቹ የላከው የምስጋናና የደስታ ደብዳቤ። 'ለእኔ ሕይወቴ ክርስቶስ ነው ሞትም ጥቅሜ ነው' (1፡21)፤ የክርስቶስን ትሕትና መዝሙር ያነሣል (2፡5–11)፤ 'ሁልጊዜ በጌታ ደስ ይበላችሁ'፣ በጸሎትም የእግዚአብሔርን ሰላም እንድንቀበል (4፡6–7) ያበረታታል።",
        "Filiphisiyus: Xalayaa gammachuu mana hidhaatii: 'Anaaf jiraachuun Kiristoos, du'uunis bu'aadha' (1:21); gad-of-deebisuu Kiristoos (2:5–11) fi nagaa Waaqayyoo (4:6–7).",
        "ፊልጵስዩስ ካብ ቤት ማእሰርቲ ዝተጻሕፈት መልእኽቲ ሓጎስ ('ንዓይ ሕይወተይ ክርስቶስ እዩ' 1፡21)፣ ትሕትና ክርስቶስን (2፡5-11) ሰላም ኣምላኽን (4፡6-7) የርኢ።",
        "Filiboy waa warqadda farxadda: 'Noloshaydu waa Masiixa' (1:21), is-hoosaysiinta Masiixa (2:5-11), iyo nabadda Ilaah ee ducada (4:6-7).",
    ),
    "COL": (
        "Paul",
        "የቆላስይስን ቤተ ክርስቲያን ከፍልስፍና፣ ከመላእክት አምልኮና ከሰው ወግ ስህተት ለመጠበቅ የተጻፈ። ክርስቶስ ከሁሉ በላይ ነው — ፈጣሪና አስተዳዳሪ (1፡15–20)፣ 'የመለኮት ሙላት ሁሉ በሰውነት ተገልጦበታል' (2፡9)፤ አማኝም ከእርሱ ጋር ተነሥቷል (3፡1–4)።",
        "Qolosaayis: Barumsa sobaa irratti ol-aantummaa Kiristoos labsa: Inni Uumaa hundumaati (1:15–20), guutummaan waaqummaa isa keessa jira (2:9); Kiristoos keessatti guutuudha!",
        "ቆላስይስ ፍጹም ልዕልናን ኣምላኽነትን ክርስቶስ (1፡15-20፤ 2፡9) ኣብ ልዕሊ ሰብኣዊ ፍልስፍናን ትምህርቲ ስሕተትን የጽንዕ።",
        "Kolosay waxay difaacdaa sarreynta Masiixa: waa Abuuraha (1:15-20) ayna ku jirto buuxnaanta ilaahnimadu (2:9).",
    ),
    "1TH": (
        "Paul",
        "ለአዲሷ የተሰሎንቄ ቤተ ክርስቲያን በመከራ ውስጥ እንዲጸኑ፣ በቅድስና እንዲኖሩና ጌታ ኢየሱስ በክብር ሲመለስ በክርስቶስ የሞቱት ቀድመው እንደሚነሡ (4፡13–18) ተስፋ የሚሰጥ መልእክት።",
        "1 Tasalonqee: Jajjabina qorumsa keessatti, qulqullummaa fi abdii deebii Kiristoosii fi du'aa ka'uu warra isaanii rafanii (4:13–18).",
        "1 ተሰሎንቄ ኣብ ስደት ምጽናዕ፣ ብቅድስና ምንባርን ተስፋ ዳግም ምጽኣት ክርስቶስን (4፡13-18) ይምህር።",
        "1 Tesaloniika waxay dhiirrigelisaa u adkeysashada dhibaatada, quduusnimada, iyo soo noqoshada Ciise (4:13-18).",
    ),
    "2TH": (
        "Paul",
        "ስለ ጌታ መምጣት 'አስቀድሞ ደርሷል' የሚሉትን የተሳሳቱ ወሬዎች አርሞ ከዳግም ምጽአት በፊት የሚሆኑትን ምልክቶች ያብራራል (ምዕ 2)፤ አማኞችም ሥራ ፈትተው ከመቀመጥ በትጋት እየሠሩ እንዲጠብቁ ያዛል (3፡10–13)።",
        "2 Tasalonqee: Dogoggora waa'ee guyyaa Gooftaa sirreessa (Boq. 2) fi hojii gaariitti cimanii eeggachuu ajaja (3:10–13).",
        "2 ተሰሎንቄ ብዛዕባ ዳግም ምጽኣት ዝተዛብዐ ትምህርቲ ይእርምን (ምዕ 2)፣ ብትግሃት እናሠራሕካ ምጽባይን ይምህር።",
        "2 Tesaloniika waxay saxdaa fahamka Maalinta Sayidka (Cut. 2) waxayna amartaa shaqo daacad ah iyadoo la sugayo (3:10-13).",
    ),
    "1TI": (
        "Paul",
        "ለወጣቱ መጋቢ ጢሞቴዎስ በኤፌሶን የተላከ የቤተ ክርስቲያን አመራር መመሪያ፡ የሐሰት ትምህርትን መከላከል፣ ስለ መሪዎችና አንድ አማላጅ ኢየሱስ ክርስቶስ (2፡5)፣ የሽማግሌዎችና የዲያቆናት ሥነ ምግባር (ምዕ 3)፣ 'መልካሙን የእምነት ገድል ተጋደል' (6፡12)።",
        "1 Ximotewos: Qajeelfama bulchiinsa waldaa: barsiisota sobaa mormuu, Araarsituu tokkicha Kiristoos (2:5), ulaagaa jaarsolii (Boq. 3) fi qabsoo amantii gaarii (6:12).",
        "1 ጢሞቴዎስ መምርሒ መራሕቲ ቤተ ክርስቲያን (ምዕ 3)፣ ሓደ መንጎኛ ክርስቶስ (2፡5) እና 'ጽቡቕ ገድሊ እምነት ተጋደል' (6፡12) ይምህር።",
        "1 Timoteyos waa hagaha hoggaanka kaniisadda: Dhexdhexaadiyaha keliya ee Ciise (2:5), shuruudaha odayaasha (Cut. 3), iyo halganka rumaysadka (6:12).",
    ),
    "2TI": (
        "Paul",
        "ጳውሎስ ከመሰዋቱ በፊት የጻፈው የመጨረሻ የፍቅርና የድፍረት ኑዛዜ፡ 'እግዚአብሔር የኃይልና የፍቅር ራስንም የመግዛት መንፈስ እንጂ የፍርሃት መንፈስ አልሰጠንም' (1፡7)፤ መላው መጽሐፍ ቅዱስ የእግዚአብሔር መንፈስ ያለበት መሆኑን አረጋግጦ (3፡16) 'ቃሉን ስበክ... መልካሙን ገድል ተጋድዬአለሁ' (4፡2–8) ይላል።",
        "2 Ximotewos: Dhaamsa Phaawulos isa dhumaa du'a isaa dura: hafuura ija-jabinaa (1:7), abboommii Caaffata Qulqullaa'oo (3:16) fi 'Dubbicha lallabi! Qabsoo gaarii qabsaa'eera' (4:2–7).",
        "2 ጢሞቴዎስ ናይ መወዳእታ ሓደራ ጳውሎስ፡ መንፈስ ኃይልን ፍቕርን (1፡7)፣ መጽሓፍ ቅዱስ ብመንፈስ ኣምላኽ ዝተነፍሰ ምዃኑ (3፡16) እና 'ነቲ ቓል ስበኽ' (4፡2)።",
        "2 Timoteyos waa dardaarankii u dambeeyey ee Bawlos: ruuxa geesinimada (1:7), awoodda Qorniinka (3:16), iyo 'Wacdi erayga' (4:2-7).",
    ),
    "TIT": (
        "Paul",
        "ጳውሎስ በቀርጤስ ደሴት ለነበረው ለቲቶ የጻፈው መልእክት፡ ትክክለኛ ሽማግሌዎችን መሾም (ምዕ 1)፣ ጤናማ ትምህርት ከቅዱስ ሕይወት ጋር እንዴት እንደሚገናኝ ('ሰውን ሁሉ የሚያድን የእግዚአብሔር ጸጋ ተገልጧልና' 2፡11–14) እና በምሕረቱ መዳንን (3፡4–7) ያስተምራል።",
        "Tiitoo: Jaarsolii muuduu (Boq. 1), barsiisa fayyaafi jireenya gaarii ('Ayyaanni Waaqayyoo inni namoota hunda fayyisu mul'ateera' 2:11–14; 3:5).",
        "ቲቶ ሽማግሌታት ምሻም (ምዕ 1)፣ ንኹሎም ሰባት ዘድኅን ጸጋ ኣምላኽን ጽቡቕ ግብርን (2፡11-14፤ 3፡5) ይምህር።",
        "Tiitos wuxuu barayaa doorashada odayaasha (Cut. 1) iyo nimcada Ilaah ee badbaadada u keentay dadka oo dhan, iyadoo dhalisa shuqul wanaagsan (2:11-14).",
    ),
    "PHM": (
        "Paul",
        "ጳውሎስ የሸሸውና በእስር ቤት ዳግም የተወለደው ባሪያ አናሲሞስ ጌታው ፊልሞና 'ከእንግዲህ እንደ ባሪያ ሳይሆን እንደ ተወደደ ወንድም' (ቁ. 16) ይቅር ብሎ እንዲቀበለው የሚማልድበት አጭርና ልብ የሚነካ የወንጌል እርቅ ደብዳቤ።",
        "Fileemoon: Phaawulos garba baqatee Kiristoosiin argate Onesimoosiin gara gooftaa isaa Fileemoonitti erguun 'akka obboleessa jaallatamaatti simadhu' (Lakk. 16) jedhee kadhata.",
        "ፊልሞና ጳውሎስ ብዛዕባ ብወንጌል ዝተለወጠ ኣናሲሞስ ንጎይታኡ ፊልሞና 'ከም ፍቑር ሓው ተቐበሎ' (ፍ. 16) ኢሉ ዝለመነሉ መልእኽቲ ዕርቂ እዩ።",
        "Fileemon waa warqad gaaban oo dib-u-heshiisiin ah: Bawlos wuxuu u ergayaa Fileemon inuu Onesimos u aqbalo sidii 'walaal la jecel yahay' (Aayadda 16).",
    ),
    "HEB": (
        "Unknown",
        "የዕብራውያን መልእክት ክርስቶስ ከብሉይ ኪዳን ሁሉ የላቀ መሆኑን ያሳያል፡ ከመላእክት (ምዕ 1–2)፣ ከሙሴ (ምዕ 3)፣ ከአሮን ክህነት (ምዕ 4–7 እንደ መልከጼዴቅ ሥርዓት ዘላለማዊ ሊቀ ካህናት)፣ እና የደም መሥዋዕቶችን ለዘላለም በአንድ ጊዜ የፈጸመ (10፡12–14)። ምዕ 11 የእምነት ጀግኖችን፣ ምዕ 12፡2 'የእምነታችንን ራስና ፈጻሚ ኢየሱስን ተመልከቱ' ይላል።",
        "Ibroota: Ol-aantummaa Kiristoos argisiisa: ergamoota (1–2), Muusee (3), lubummaa Aroon irra caala; aarsaa fannoo al-tokko bara baraaf raawwate (10:12–14). Gootota amantii (11) fi Yesuusiin ilaaluu (12:2).",
        "ዕብራውያን ክርስቶስ ካብ መላእኽቲ፣ ሙሴን ክህነት ኣሮንን ዝበልጽ ዘለዓለማዊ ሊቀ ካህናትን ሓንሳእ ንሓዋሩ ዝተፈጸመ መሥዋዕትን ምዃኑ (10፡12-14)፣ ከምኡ'ውን ምዕ 11 ጀጋኑ እምነትን (12፡2) ይምህር።",
        "Cibraaniyu waxay caddaynaysaa in Masiixu ka sarreeyo malaa'igaha, Muuse iyo wadaadnimada hore, isagoo mar keliya bixiyey allabari dhammaystiran (10:12-14; Cut. 11).",
    ),
    "JAS": (
        "James",
        "የጌታ ወንድም ያዕቆብ በተግባር የሚገለጥ እምነትን ያስተምራል፡ በፈተና መጽናትና ጥበብ መለመን (1፡2–5)፣ የቃሉን አድራጊዎች መሆን (1፡22)፣ ለድሆች ያለ አድልዎ ፍቅር ማሳየት (ምዕ 2 — 'ሥራ የሌለው እምነት የሞተ ነው')፣ እና ምላስን መግዛት (ምዕ 3)።",
        "Yaaqoob: Amantii hojii gaariidhaan mul'atu barsiisa: qorumsa keessatti obsaafi ogummaa kadhachuu (1:2–5), dubbicha hojii irra oolchuu (1:22) fi arraba to'achuu (Boq. 3).",
        "ያዕቆብ ብተግባር ዝግለጽ ሕያው እምነት ይምህር፡ ኣብ ፈተና ትዕግሥቲ (1፡2-5)፣ ገበርቲ ቃል ምዃን (1፡22)፣ ብዘይ ኣድልዎ ፍቕሪ (ምዕ 2) እና መልሓስ ምግታእ (ምዕ 3)።",
        "Yacquub wuxuu barayaa rumaysad shuqul ku muuqda: dulqaadka tijaabada (1:2-5), samaynta erayga (1:22), iyo xakamaynta carrabka (Cut. 3).",
    ),
    "1PE": (
        "Peter",
        "ጴጥሮስ ለተሰደዱ ክርስቲያኖች ሕያው ተስፋን ይሰጣል (1፡3–9)። እናንተ 'የተመረጠ ትውልድ፣ የንጉሥ ካህናት፣ ቅዱስ ሕዝብ' ናችሁ (2፡9)፤ በመከራ ውስጥ የክርስቶስን ፈለግ በመከተል ጽኑ (2፡21–24)፤ የሚያስብላችሁ ስለሆነ አሳባችሁን ሁሉ በእርሱ ላይ ጣሉ (5፡7)።",
        "1 Phexroos: Kiristaanota ari'ataman jajjabeessa: abdii jiraataa (1:3), 'isin saba filatamaa fi lubummaa mootummaati' (2:9), yaaddoo keessan isatti gataa (5:7).",
        "1 ጴጥሮስ ንስደተኛታት ኣመንቲ ሕያው ተስፋ (1፡3)፣ 'ንስኻትኩም ሕሩይ ወለዶ፣ ናይ መንግሥቲ ክህነት ኢኹም' (2፡9) እና ሓልዮትኩም ኣብኡ ኣውድቑ (5፡7) ይብል።",
        "1 Butros wuxuu dhiirrigeliyaa Masiixiyiinta la silcinayo: rajo nool (1:3), wadaaddada boqornimada (2:9), iyo in walaaca oo dhan lagu tuuro Ilaah (5:7).",
    ),
    "2PE": (
        "Peter",
        "ጴጥሮስ ከመሞቱ በፊት በአምላክ እውቀትና በጸጋ እንድናድግ (1፡5–8)፣ ቅዱሳት መጻሕፍት በመንፈስ ቅዱስ የተጻፉ መሆናቸውን አጽንቶ (1፡20–21)፣ ከሐሰተኛ መምህራን (ምዕ 2) እና የጌታን መምጣት ከሚዘብቱ እንድንጠነቀቅ ('አንድ ቀን እንደ ሺህ ዓመት ነው' 3፡8–13) ያሳስባል።",
        "2 Phexroos: Ayyaanaafi beekumsaan guddachuu (1:5–8; 3:18), ragaa Caaffata Qulqullaa'oo (1:21), barsiisota sobaa irraa of eeggachuu (Boq. 2) fi deebii Gooftaa eeguu (3:8–13).",
        "2 ጴጥሮስ ብጸጋን ፍልጠትን ምዕባይ (3፡18)፣ ምስክርነት ቅዱሳት መጻሕፍቲ (1፡21)፣ ምጥንቃቕ ካብ ሓሰውቲ መምህራንን (ምዕ 2) ዳግም ምጽኣትን (3፡8-13) ይምህር።",
        "2 Butros wuxuu ku boorriyaa koritaanka nimcada (3:18), runta Qorniinka (1:21), ka digtoonowga macallimiinta beenta ah (Cut. 2), iyo soo noqoshada Sayidka (3:8-13).",
    ),
    "1JN": (
        "John",
        "ዮሐንስ ከሐሰተኛ መምህራን ('ግኖስቲክ') ለመጠበቅ የእውነተኛ ክርስትና ሦስት መለኪያዎችን ይሰጣል፡ (1) ኢየሱስ በሥጋ የመጣ የእግዚአብሔር ልጅ መሆኑን ማመን፣ (2) በጽድቅና በንስሐ መመላለስ (1፡9)፣ (3) ወንድማማችን መውደድ ('እግዚአብሔር ፍቅር ነው' 4፡8)። 'የዘላለም ሕይወት እንዳላችሁ ታውቁ ዘንድ...' (5፡13)።",
        "1 Yohaannis: Mallattoo amantii dhugaa sadii: dhugaa Kiristoos fooniin dhufuu amanuu, qulqullummaa (1:9) fi jaalala obbolootaa ('Waaqayyo jaalala' 4:8). Mirkanaa'ina jireenya bara baraa (5:13).",
        "1 ዮሐንስ ሠለስተ መለለዪ ሓቀኛ እምነት ይህብ፡ ብኢየሱስ ምእማን፣ ብንጽሕና ምምልላስን (1፡9) ፍቕሪ ኣኅዋትን ('ኣምላኽ ፍቕሪ እዩ' 4፡8)፣ ናይ ዘለዓለም ሕይወት ውሕስነት (5፡13)።",
        "1 Yooxanaa wuxuu siiyaa saddex calaamadood oo rumaysadka dhabta ah: rumaysadka Masiixa, qirashada dembiga (1:9), iyo jacaylka ('Ilaah waa jacayl', 4:8; 5:13).",
    ),
    "2JN": (
        "John",
        "ለ'ተመረጠች እመቤትና ለልጆቿ' የተጻፈች አጭር መልእክት፡ እውነትንና ፍቅርን አንድ ላይ ማስኬድ (ፍቅር ያለ እውነት አደጋ ነው)፣ የክርስቶስን በሥጋ መምጣት የሚክዱ አሳቾችንም ወደ ጉባኤ አለመቀበል (ቁ. 7–11)።",
        "2 Yohaannis: Dhugaafi jaalala walitti qabuu; barsiisota Kiristoos fooniin dhufuu isaa ganan simachuu dhiisuu (Lakk. 7–11).",
        "2 ዮሐንስ ሓቅን ፍቕርን ብሓባር ምሓዝን ነቶም ክርስቶስ ብሥጋ ከም ዝመጸ ዝኽሕዱ መምህራን ዘይምቕባልን የጠንቅቕ።",
        "2 Yooxanaa waxay isku xidhaa runta iyo jacaylka, waxayna ka digtaa beenalayaasha diida in Ciise jidh ku yimid.",
    ),
    "3JN": (
        "John",
        "ታማኙ ጋይዮስ ተጓዥ የወንጌል አገልጋዮችን በፍቅር በመቀበሉ ተመስግኗል (ቁ. 5–8)፤ የዲዮጥራፊስ ትዕቢትና ሥልጣን ወዳድነት ተወግዟል፤ የዲሜጥሮስ መልካም ምስክርነትም ተወድሷል።",
        "3 Yohaannis: Gaayoos tajaajiltoota Wangeelaa keessummeessuu isaatiin galateeffama; of-tuulummaan Diyooxirefees immoo ni qeeqama.",
        "3 ዮሐንስ ንታማኝ ጋይዮስ ብምቕባል ኣገልገልቲ ወንጌል ይንእድ፣ ትዕቢት ዲዮጥራፊስ ግና ይነቅፍ።",
        "3 Yooxanaa waxay ammaantaa Gaayos soo dhowaynta shaqaalaha Injiilka waxayna cambaareysaa kibirka Diyotrefes.",
    ),
    "JUD": (
        "Jude",
        "የጌታ ወንድም ይሁዳ ጸጋን ወደ ዝሙትና አመፅ የሚለውጡ የሐሰት መምህራን ሲገቡ 'ለቅዱሳን አንድ ጊዜ ፈጽሞ ስለ ተሰጠ ሃይማኖት እንድትጋደሉ' (ቁ. 3) ይመክራል፤ በታላቁም ምስጋና (ቁ. 24–25 'ሳትሰናከሉ ሊጠብቃችሁ ለሚችለው') ያበቃል።",
        "Yihudaa: 'Amantii qulqullootaaf al-tokko kennameef qabsaa'aa' (Lakk. 3); eegumsa Waaqayyoo isa kufuu irraa nama eeguun (Lakk. 24–25) xumura.",
        "ይሁዳ 'ምእንቲ እታ ሓንሳእ ንቅዱሳን ዝተዋህበት እምነት ተጋደሉ' (ፍ. 3) ይብል፣ ብምስጋና ድማ ይዛዝም (ፍ. 24-25)።",
        "Yuudas wuxuu ku boorriyaa in loogu halgamo 'iimaanka mar keliya loo dhiibay quduusiinta' (Aayadda 3; 24-25).",
    ),
    "REV": (
        "John",
        "ዮሐንስ በፍጥሞ ደሴት በስደት ሳለ የጌታን ኢየሱስ ክርስቶስን የክብር ራእይ ተቀበለ፡\n"
        "• ምዕ 1–3 — ለሰባቱ የእስያ አብያተ ክርስቲያናት የንስሐና የድል መልእክት።\n"
        "• ምዕ 4–19 — የሰማይ አምልኮ ('የታረደው በግ ክብር ይገባዋል' ምዕ 5)፣ የፍርድ ማኅተሞች/መለከቶች እና በጠላት ላይ የክርስቶስ ሙሉ ድል (19፡11–16)።\n"
        "• ምዕ 20–22 — የመጨረሻው ፍርድ፣ አዲስ ሰማይና አዲስ ምድር፣ እንባ ሁሉ መታበሱ ('አሜን፣ ጌታ ኢየሱስ ሆይ፣ ና!' 22፡20)።",
        "Mul'ata Yohaannis:\n"
        "• Boq. 1–3: Ergaa waldaalee 7f.\n"
        "• Boq. 4–19: Waaqeffannaa samii (Boq. 5 — Hoolicha qalame), murtii fi mo'icha Kiristoos (19:11–16).\n"
        "• Boq. 20–22: Murtii dhumaa, waaqa haaraa fi lafa haaraa ('Ameen, Gooftaa Yesuus koottu!' 22:20).",
        "ራእይ ዮሐንስ፡ መልእኽቲ ንሾብዓተ ኣብያተ ክርስቲያናት (1–3)፣ ሰማያዊ ኣምልኾን ዓወት እቲ ዝተሓርደ ገንሸልን (4–19)፣ ሓድሽ ሰማይን ምድርን ምድራዝ ንብዓትን (20–22)።",
        "Muujinta Yooxanaa: fariinta 7-da kaniisadood (1-3), cibaadada samada iyo guusha Wanka (4-19), iyo samo cusub iyo dhul cusub oo ilmo kasta la tirtirayo (20-22).",
    ),
}
