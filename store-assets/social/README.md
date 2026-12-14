# Social media: Redaktionsplan und Bilder

## `plan.json` — was wann wo erscheint

Jeder Eintrag ist ein Post für **einen** Kanal (`youtube`, `instagram`,
`twitter` = X) mit Zeit (`dueAt`, Europe/Berlin), Text, Medien und den
Plattform-Feldern, genau in der Form, die Buffers `create_post` erwartet.
TikTok hat der Nutzer am 17.11. endgültig aus Buffer entfernt (alte
`tiktok`-Einträge bleiben als Verlauf stehen), dafür X verbunden. Facebook:
Konto vom Anbieter gesperrt, kein Kanal.

X-Posts sind die Instagram-Reels mit kürzerem Text: Play-Link statt „link in
bio", zwei Hashtags, sechs Minuten nach Instagram. X zählt jeden Link als 23
Zeichen und Emojis doppelt; mehr als 280 lehnt es ab.

**Eine geplante Aufgabe** („Qubble Buffer-Nachschub", seit 16.11.2026, läuft
in der Cloud) liest die Datei seit 20.11. einmal täglich (21:37 Berliner Zeit;
17.–20.11. stündlich) von `main` und füllt
jeden Kanal mit den nächsten fälligen Einträgen auf, bis dort 10 Posts geplant
sind (mehr erlaubt Buffer im kostenlosen Plan nicht). So ist immer alles
geplant, was passt, und der Plan reicht trotzdem beliebig weit.

- „Fehlt noch" heißt: kein Post im selben Kanal zur selben Minute. Eine
  Zeit zweimal im selben Kanal verbietet der Test.
- Die Aufgabe postet nur, was hier steht; sie erfindet und ändert nichts.
- Ist ein Kanal voll, holt der nächste Lauf den Rest.
- Medien liegen im Repo und werden über `raw.githubusercontent.com/…/main/…`
  geladen; ein Eintrag geht also erst live, wenn seine Datei auf `main` ist.

`test/social_plan_test.dart` prüft jeden Eintrag: Kanal, Zeitformat, dass
jede Mediendatei existiert, Alt-Texte, YouTube-Titel ≤ 100 Zeichen, Link in
der YouTube-Beschreibung, höchstens 5 Hashtags auf Instagram, höchstens 10
Bilder auf TikTok, X höchstens 280 Zeichen mit Play-Link, Story mit
Link-Sticker.

## Bilder

`qubbies/` und `looks/`: Karussells, je `ig/` (4:5) und `tt/` (9:16), aus
`tool/social_slides.py`.

## Clips von ChatGPT (17.11.)

`store-assets/video/qubble-find-the-move.mp4`, `-combo-chase`, `-fire-or-ice`,
`-watch-the-cat`, `-sound-on`: von ChatGPT neu geschnitten aus unseren Clips
(`qubble-neon`, `-gameplay`, `-sunset`, `-ocean`) mit Spielton und
englischen Einblendungen; Zeitlupen im Bild als Replay gekennzeichnet. Vor dem
Einplanen Bild für Bild geprüft (das „×10" in Combo-Chase steht im Spielkopf).
Texte von ChatGPT, für YouTube und Instagram übernommen.

## CTA-Reels (18.11.)

Auswertung 15.–18.11. (Buffer): ~14.000 Aufrufe, 56 Likes, 1 Kommentar,
0 Store-Besuche. Pet-Clips liefen am besten (Instagram 1.400–2.350 Aufrufe je
Reel), Bild-Posts gar nicht; am 17.11. ging alle ~45 min ein Post raus, die
Reichweite pro Reel fiel auf 21–450. Kein Video hatte einen Aufruf zum Store.

Deshalb ab 18.11.: höchstens 2 Reels pro Tag, Stories mit Link-Sticker bleiben.
`store-assets/video/qubble-cta-*.mp4` (aus `tool/social_cta_reels.py`): je
ein Pet-Clip mit Hook in den ersten 3 s, Leiste „FREE on Google Play ·
Android" und Endkarte „Play it FREE on Google Play / Link in bio". Die drei
schon geplanten ChatGPT-Clips bekommen nur die Endkarte (ihre eigenen
Einblendungen, z. B. „Replay", bleiben frei). X und YouTube verlinken mit
`referrer=utm_source%3D…%26utm_campaign%3Dcta_reels`, damit die Play Console
Besuche je Kanal zeigt. Nutzer-Schritte (Bio-Link, YouTube neu verbinden):
`ANLEITUNG.md` Schritt 13.

27./28.11.: `qubble-cta-almost-full-funki` / `-frosti`, aus
`tool/generate_reels.dart` (`clutch4`, `clutch5`): Brett 70 % bzw. 72 % voll,
ein Teil räumt 3 Reihen (Zahlen aus dem Render-Log). Die Idee „fast verloren →
gerettet" aus Buffer; „1 move from game over" stimmt für diese Bretter nicht,
deshalb steht die Füllung im Hook.

## Videotest 22.–26.11.

Fünf Clips vom Nutzer (PDF „Qubble: Recherche und 5 Videotests", 20.11.),
je einer pro Tag auf YouTube, Instagram und X, jeweils mittags (11:57 / 12:00 /
12:06; Nutzer 22.11.: „Die Videos sollen schon um 12 rausgehen“). Der Reel,
der dort geplant war (22. Firstpet, 23. Challenge), rückt auf den Abend.
Dazu 23.–26. um 12:30 derselbe Clip als Instagram-Story mit Link-Sticker
(Bio-Link steht seit 22.11.). Ausnahme 22.11.: Buffer war bis 12:00 vom
Connector getrennt (401), Firstpet war auf Instagram schon beim Senden; also
02 auf X um 12:16, auf Instagram 18:00 (Story 18:30), auf YouTube 18:30.
YouTube lehnte Firstpet um 11:57 ab („daily posting limit reached“), nachdem
am Morgen Fire-or-Ice dort nachgeholt worden war:

| Tag | Datei | Ansatz |
|---|---|---|
| So 22.11. | `qubble-where-is-the-ad.mp4` | Sketch „Wo bleibt die Werbung?" → keine Zwangswerbung |
| Mo 23.11. | `qubble-chat-send-the-game.mp4` | Chat-Sketch (als „made-up chat" gekennzeichnet) + echter Zug |
| Di 24.11. | `qubble-no-signal-no-problem.mp4` | Pendler-POV → spielbar ohne Netz |
| Mi 25.11. | `qubble-emotional-support-cat.mp4` | Kiki als „Vorgesetzte" (Qubbies nur Optik) |
| Do 26.11. | `qubble-indie-dev-pitch.mp4` | Notiz des Entwicklers |

Vor dem Einplanen Bild für Bild geprüft: Das Spielmaterial stammt aus unseren
Clips (`qubble-reel-clutch` für den Chat-Zug, `qubble-watch-the-cat`,
`qubble-ocean`). Der Zug in 01 ist regelkonform (I3 in Reihe 8, Spalten 4–6
→ drei Spalten voll). Titel „Qubble: Block Puzzle" und „by Thinkube" stimmen
mit dem Store überein (geprüft 22.11.). Aussagen nur „no forced ads", „plays
offline" fürs Spiel, Qubbies kosmetisch. Die Texte sind von uns, weil dem
Paket keine Texte beilagen.

Die Clips ersetzen die CTA-Reels der Abende 22.–26. (so wollte es der
Testplan: ersetzen statt draufpacken). Zapp, Frosti, Pyra, Prisma und Glim
laufen sieben Tage später, 29.11.–03.12. X und YouTube verlinken je Clip mit
`utm_campaign=videotest_01` … `_05`. Auswertung laut Testplan nach 24 und 72
Stunden: Aufrufe und Wiedergabedauer (Buffer/Plattform), Store-Besuche je
Kampagne und Installationen (Play Console, nur der Nutzer). Zuerst den Linkweg
prüfen, erst dann mehr Clips desselben Ansatzes.

## Auswertung 28.11.

Buffer-Kennzahlen je Post, abgerufen am 28.11. (Instagram 55 Posts seit 16.11.,
YouTube 38, X 24). Aufrufe sind keine Personen; Buffer aktualisiert einmal am
Tag.

| Clip | Länge | IG-Aufrufe | IG Ø gesehen | YouTube |
|---|---|---|---|---|
| `qubble-combo-chase` | 9,8 s | **5.704** | **7,2 s (73 %)** | 486 |
| Design-Clips mit Qubbie (`sunset`, `wood`, `forest`, `neon`, `gameplay`, …) | 24–25 s | 1.490–2.360 | 6,2–9,4 s | 1.010–1.100 bei den ersten Uploads eines Tages, sonst 2–17 |
| CTA-Reels (Endkarte) | 12–14 s | 268–1.860 | 3,1–4,8 s | 7–112 (Challenge, nachts von Hand nachgeholt: 866) |
| Videotest 04 Katze / 05 Entwickler / 02 Werbung | 15–20 s | 1.744 / 1.520 / 1.456 | 4,9 / 6,1 / 5,4 s | 991 / 161 / 49 |
| Videotest 01 Chat / 03 Offline | 15–16 s | **130 / 199** | **1,3 / 3,4 s** | 35 / – (abgelehnt) |
| Rätsel-/Vergleichs-Reels (`reel-clutch*`, `looks`, `pets`, `skins`), `almost-full` | 5,8–13,1 s | 138–183 | 1,7–3,1 s | 0–14 (`almost-full`: 113) |
| Bild-Posts / Stories | – | 0–6 / 0–16 | – | – |

Shares und Saves: auf Instagram bei jedem Post 0. X: 0–4 Impressions je Post,
also praktisch keine Reichweite. YouTube: an Tagen mit mehreren Uploads bekamen
nur die ersten 1–3 Reichweite; die Ablehnungen „daily posting limit“ vom 22.–24.11.
passen zu höchstens zwei Uploads in 24 Stunden (nicht offiziell belegt).

Was daraus folgt (nur aus diesen Zahlen):

1. **Das Spiel ab dem ersten Bild.** Alle Flops öffnen mit etwas anderem
   (Chat, Titel, stillem Brett) und werden nach 1,3–1,9 s weggewischt.
2. **Kurz, eine Frage, Auflösung am Ende, kein Abspann.** Combo-Chase (9,8 s,
   keine Endkarte) wurde zu 73 % gesehen; die CTA-Reels verloren auf der
   stummen Endkarte.
3. **Qubbie im Bild.** Die Clips mit Qubbie halten am längsten; die Katze
   war im Videotest auf Instagram und YouTube vorn.
4. **Keine Wiederholungen derselben Datei, ein YouTube-Upload am Tag.**

Markt (abgerufen 28.11.2026, Richtungsangaben, keine Benchmarks):

- YouTube hat die Shorts-Empfehlungen am 01.10.2026 auf Originalinhalte
  umgestellt; erneut hochgeladene Clips ohne Eigenleistung bekommen weniger
  Reichweite ([Music Ally, 02.10.2026](https://musically.com/2026/10/02/youtube-shorts-algorithm-will-now-prioritise-original-content/),
  [Social Media Today](https://www.socialmediatoday.com/news/youtube-updates-shorts-algorithm-to-put-more-focus-on-original-content/831976/)).
- Instagram: Mosseri nennt Wiedergabezeit, Likes pro Reichweite und Sends
  (Weiterleitungen) pro Reichweite als wichtigste Signale; 2026 kam
  Originalität dazu (Zusammenfassung:
  [Dataslayer](https://www.dataslayer.ai/blog/instagram-algorithm-2025-complete-guide-for-marketers)).
  Deshalb fordern die Texte zum Weiterschicken auf.
- Werbe-Creatives für Puzzlespiele 2026: überwiegend Video unter 30 s, der
  Einstieg in den ersten drei Sekunden entscheidet
  ([GameAnalytics](https://www.gameanalytics.com/blog/popular-mobile-game-ad-formats));
  Spannung durch Beinahe-Scheitern
  ([FoxData](https://foxdata.com/en/blogs/winning-ad-creatives-for-mobile-games-analyzing-10000-ads-to-find-what-works/),
  [SocialPeta, April 2026](https://socialpeta.com/en/blog/top-mobile-game-ad-creatives-and-advertising-trends-in-april-2026));
  Varianten, die sich nur im Hintergrund unterscheiden, nutzen sich schneller
  ab als echt verschiedene Ansätze (FoxData). Das sind bezahlte Anzeigen,
  keine organischen Posts.

## Virale Serie 29.11.–03.12. (ersetzt, nicht gepostet)

Am 28.11. abends ersetzt, bevor ein Clip lief (Nutzer: „Die videos sehen aus
wie die die wir schon haben???“): gleiches Bild wie die alten Clips, Spiel mit
Textband. Die Dateien bleiben im Repo; die Slots gehören jetzt „Neue Formate“.

Fünf neue Clips nach diesen Regeln, jeder mit eigenem Ansatz, alle aus
`tool/generate_reels.dart` (echte Spielszenen) und
`tool/social_viral_reels.py` (Textband oben, Spiel darunter, keine Endkarte,
Spielton + Musik bei −13 bis −15 LUFS):

| Tag | Datei | Ansatz | Länge |
|---|---|---|---|
| So 29.11. | `qubble-viral-chase.mp4` | „Can this combo hit ×13?“: Vulkan + Pyra, Combo ×3 → ×13 ohne Abbruch | 8,5 s |
| Mo 30.11. | `qubble-viral-catmeme.mp4` | „My cat every time I clear a line“: Kiki fliegt bei jedem der 12 Abräumer | 12,6 s |
| Di 01.12. | `qubble-viral-rescue.mp4` | „73 % full. Can it be saved?“: Gletscher + Frosti, 73 % → 5 % in 8 Zügen | 4,6 s |
| Mi 02.12. | `qubble-viral-soundon.mp4` | „Sound on“: Der Combo-Ton steigt (Tonhöhe bis ×11, `GameController.place`), Neon + Zapp | 8,5 s |
| Do 03.12. | `qubble-viral-allclear2.mp4` | „Can 2 pieces empty this board?“: Holz + Bit, All Clear +1.500 | 3,1 s |

- Jede Zahl im Bild (Combo, Füllstand) liest das Skript aus der
  `story.json` des Renders; ein Text kann nur sagen, was das Bild zeigt.
- Die Läufe sind ehrlich gespielt: Ein Spieler, der die Combo hält, spielt
  das Spiel des gefundenen Seeds; der Teil vor dem gezeigten Stück läuft
  ohne Kamera. „Rescue“ baut das Brett vorher ohne Abräumen auf (wie
  `clutch`), die All-Clear-Stellung ist eine gespeicherte Partie (wie
  `allclear`).
- Täglich mittags: YouTube 11:57, Instagram 12:00 + Story mit Link-Sticker
  12:30, X 12:06; Links mit `utm_campaign=viral_<name>`. Die YouTube-CTA-Reels
  dieser Tage rücken auf 04.–08.12. (ein Upload am Tag); auf Instagram und X
  bleiben sie abends.
- Seit 28.11. lehnt Buffer YouTube-Posts ohne `metadata.youtube.type` ab
  („short“ oder „regularVideo“). Alle YouTube-Einträge tragen `"type":
  "short"` (hochkant, unter 3 min); `test/social_plan_test.dart` prüft das.

## Neue Formate 29.11.–03.12.

Fünf Clips mit Layouts, die es bei uns noch nicht gab, je ein Format, das der
Markt gerade trägt. Gebaut mit `tool/generate_reels.dart` (echte Spielszenen:
`quiz`, `dontdo`, `catvsdog`, `dotpov`, `worst3`) und
`tool/social_formats.py` (Overlays, Splits, Ton bei ca. −16 LUFS).

| Tag | Datei | Format | Länge |
|---|---|---|---|
| So 29.11. | `qubble-new-quiz.mp4` | Quiz „A, B or C?“: drei Platzierungen eines Teils, 3‑s‑Countdown, Auflösung (B, 2 Linien) | 5,7 s |
| Mo 30.11. | `qubble-new-dontdo.mp4` | Split ❌/✅: gleiches Brett, gleiches Teil – oben Game Over, unten 2 Linien | 4,1 s |
| Di 01.12. | `qubble-new-catvsdog.mp4` | Duell nebeneinander: gleicher Start, Kiki spielt auf Combos, Bit nimmt, was sofort abräumt; Bit ist nach 14 Zügen raus | 9,0 s |
| Mi 02.12. | `qubble-new-dotpov.mp4` | Meme-Layout (weißes Textfeld): „everyone: the 1×1 is useless / the 1×1:“ – der 1×1 räumt Reihe + Spalte, All Clear +1.500 | 3,8 s |
| Do 03.12. | `qubble-new-worst3.mp4` | Ranking #3 → #1: drei Züge, die den Lauf sofort beenden; danach rot der Fehler, grün die 2‑Linien-Stelle | 6,9 s |

Warum diese Formate (Websuche 28.11.; die Seiten selbst ließen sich aus der
Sitzung nicht öffnen, daher nur die Angaben der Suchergebnisse; Anbieter-Blogs
sind Richtungsangaben, keine Benchmarks):

- **Fehler zuerst, dann die Lösung.** Puzzle-Creatives öffnen oft mit einem
  Verlust in den ersten zwei Sekunden und schneiden dann auf die Lösung; im
  Test eines Analysten schlugen zwei von drei solchen Varianten die
  Kontrolle bei CPI und Hook-Rate ([AdMapix](https://www.admapix.com/blog/ad-intelligence/puzzle-game-ad-examples)).
  „Fail Run“ und ASMR als Hook der ersten drei Sekunden
  ([Mega Digital](https://megadigital.ai/en/blog/tiktok-ads-for-puzzle-games/)).
  Rot „falsch“ → grün „richtig“ als Split lief Anfang November in einer
  anderen Nische stark ([Volume, 08.11.](https://tryvolume.app/working/beauty)).
  → `dontdo`, `worst3`.
- **Frage an die Zuschauer.** „Think you can solve it?“ als Challenge-Hook
  (Royal Match, [Sprites, Nov 2026](https://www.sprites.ai/match-puzzle-ads));
  Shorts belohnten am 10.11. „eine Frage, in unter einer Minute beantwortet“,
  am 17.11. Formate zum Wiederholen
  ([Mellow, Trends dieser Woche](https://www.mellow.world/hub/blog/trends-this-week)).
  → `quiz` (kurz, endet auf der Auflösung, lädt zum Kommentieren ein).
- **Duell / High-Score-Battle.** Bei Block Blast, im Oktober Nr. 3 der
  Downloads weltweit ([ASO World](https://marketingtrending.asoworld.com/en/news/top-10-mobile-games-worldwide-in-october-2026-by-downloads/)),
  laufen organisch Score-Battles und Herausforderungen
  ([TikTok „Block Blaster“](https://www.tiktok.com/discover/block-blaster-trend),
  [Challenge, ca. 165.000 Likes](https://www.tiktok.com/@guntherdagreat/video/7485187759334755626)).
  → `catvsdog`, dazu die Katze-oder-Hund-Frage.
- **Memes und Ranglisten.** Der offizielle Block-Blast-Account postet
  Memes/Sketche ([TikTok](https://www.tiktok.com/@blockblastofficial)); in
  der Woche vom 24.11. liefen nummerierte Zusammenstellungen und
  Ranglisten-Countdowns ([Mellow](https://www.mellow.world/hub/blog/trends-this-week)).
  → `dotpov`, `worst3`.
- **Ehrliches Gameplay.** Die britische ASA hat am 04.11.2026 Anzeigen von
  King, Scopely u. a. verboten, die Spielszenen zeigten, die es im Spiel nicht
  gibt; ein Hinweis „Not actual gameplay“ half nicht
  ([PocketGamer.biz](https://www.pocketgamer.biz/uk-regulator-bans-mobile-game-ads-from-king-scopely-and-others/)).
  Alle fünf Clips zeigen nur die App; jede Zahl im Bild kommt aus
  `story.json`/`layout.json` des Renders.

Ehrlichkeit im Einzelnen: Quiz-Köder räumen nichts ab, die Antwort genau 2
Linien; der Fehlzug in `dontdo`/`worst3` beendet den Lauf wirklich (keins der
übrigen Teile passt, auch gedreht nicht; der Render prüft das Game Over); im
Duell starten beide aus demselben Spielstand, und die Texte sagen, dass der
Spielstil entscheidet, nicht der Qubbie (Qubbies sind reine Optik). Die
1×1-Stellung ist wie `allclear` eine gespeicherte Partie.

Zeiten wie die Serie davor: YouTube 11:57, Instagram 12:00 + Story 12:30, X
12:06; Links mit `utm_campaign=new_<name>`.

## Winter-Teaser 04.–10.12.

Am 02.12. war der Plan für Instagram und X am 03.12. zu Ende. Nach den
Zahlen (`docs/WACHSTUM.md` §1b, Punkt 8: Instagram Qubbie-Spielszenen um
18:00, YouTube Quiz-Serie) und dem Auftrag „Werbevideos fürs
Weihnachtsupdate“ kommt jetzt jeden Tag ein Qubbie mit Wintermütze im
Winter-Look (Schnee, 1.8.0), eine Combo ohne Abbruch; die Frage vorn, die
Auflösung am Ende, keine Endkarte. Gebaut mit `tool/generate_reels.dart`
(`winter-<qubbie>`, `winterquiz-<qubbie>`: Event-Tag 22.12., Mütze wie in
`lib/main.dart`) und `tool/social_viral_reels.py` bzw.
`tool/social_formats.py`.

| Tag | Datei | Combo (aus `story.json`) |
|---|---|---|
| Fr 04.12. | `qubble-winter-kiki.mp4` | ×3 → ×13 |
| Sa 05.12. | `qubble-winter-frosti.mp4` | ×3 → ×12 |
| So 06.12. | `qubble-winter-pyra.mp4` | ×2 → ×12 |
| Mo 07.12. | `qubble-winter-zapp.mp4` | ×3 → ×14 |
| Di 08.12. | `qubble-winter-glim.mp4` | ×3 → ×13 |
| Mi 09.12. | `qubble-winter-prisma.mp4` | ×2 → ×13 |
| Do 10.12. | `qubble-winter-bit.mp4` | ×3 → ×13 |

- Instagram 18:00 (Reel) + 18:30 (Story mit Link-Sticker), X 18:06, Links
  mit `utm_campaign=winter_<qubbie>`. Mittags auf Instagram nichts mehr: die
  neuen Formate kamen dort auf 39–373 Aufrufe, die Qubbie-Szenen um 18:00
  auf 348–1.582.
- YouTube bleibt bei einem Upload am Tag: 04.–08.12. die CTA-Reels, dann die
  Quiz-Serie im Winter-Look, `qubble-winterquiz-funki.mp4` (09.12., Antwort
  B) und `-optik` (10.12., Antwort A), je 2 Linien, Links mit
  `utm_campaign=winterquiz_<qubbie>`.
- Aussagen: „Qubble's winter update“ / „WINTER UPDATE“, ohne „soon“ oder
  „out now“ (03.12.: das Event läuft seit 1.8.1 ab dem Update, und wann
  Google es freigibt, steht nicht fest — der Text stimmt vorher wie
  nachher),
  Look, Mütze und Kalender gratis, „no forced ads“. Das Bild zeigt nur die
  App; die Mütze tragen im Event alle Qubbies (abschaltbar).

## Winter-Serie 11.–24.12.

Nachschub für die zwei Wochen bis Heiligabend (Auftrag 03.12.: „Social-Posts
ab 11.12.“), nach demselben Muster wie die Teaser: Instagram 18:00 (Reel) +
18:30 (Story mit Link-Sticker), X 18:06, YouTube 17:57; alle Zahlen aus
`story.json`/`layout.json` des Renders, alle Clips im Winter-Look mit Mütze,
Frage vorn, Auflösung am Ende, keine Endkarte.

| Tag | Instagram / X / Story | Zahlen | YouTube (Quiz) | Antwort |
|---|---|---|---|---|
| Fr 11.12. | `qubble-winter-funki.mp4` (Combo) | ×3 → ×13 | `qubble-winterquiz-kiki.mp4` | C |
| Sa 12.12. | `qubble-winter-optik.mp4` (Combo) | ×2 → ×13 | `qubble-winterquiz-pyra.mp4` | A |
| So 13.12. | `qubble-winterrescue-kiki.mp4` (Rettung) | 73 % → 9 %, 12 Züge | `qubble-winterquiz-zapp.mp4` | B |
| Mo 14.12. | `qubble-wintercombo-frosti.mp4` (Combo) | ×3 → ×13 | `qubble-winterquiz-frosti.mp4` | C |
| Di 15.12. | `qubble-winterrescue-pyra.mp4` (Rettung) | 73 % → 8 %, 13 Züge | `qubble-winterquiz-glim.mp4` | A |
| Mi 16.12. | `qubble-wintercombo-zapp.mp4` (Combo) | ×2 → ×12 | `qubble-winterquiz-prisma.mp4` | B |
| Do 17.12. | `qubble-winterrescue-glim.mp4` (Rettung) | 73 % → 11 %, 12 Züge | `qubble-winterquiz-bit.mp4` | C |
| Fr 18.12. | `qubble-wintercombo-prisma.mp4` (Combo) | ×3 → ×13 | `qubble-winterquiz2-funki.mp4` | A |
| Sa 19.12. | `qubble-winterrescue-bit.mp4` (Rettung) | 75 % → 8 %, 11 Züge | `qubble-winterquiz2-optik.mp4` (3 Linien) | B |
| So 20.12. | `qubble-wintercombo-kiki.mp4` (Combo) | ×3 → ×13 | `qubble-winterquiz2-kiki.mp4` | A |
| Mo 21.12. | `qubble-winterrescue-funki.mp4` (Rettung) | 77 % → 11 %, 9 Züge | `qubble-winterquiz2-zapp.mp4` | C |
| Di 22.12. | `qubble-wintercombo-glim.mp4` (Combo) | ×3 → ×13 | `qubble-winterquiz2-pyra.mp4` | B |
| Mi 23.12. | `qubble-winterrescue-optik.mp4` (Rettung) | 77 % → 9 %, 14 Züge | `qubble-winterquiz2-frosti.mp4` | A |
| Do 24.12. | `qubble-wintercombo-bit.mp4` (Combo, „Merry Christmas“) | ×3 → ×12 | `qubble-winterquiz2-glim.mp4` („Christmas Eve quiz“) | B |

- **Warum so:** Instagram trägt Qubbie-Spielszenen (18:00: 348–1.582
  Aufrufe, neue Formate 39–373, `docs/WACHSTUM.md` §1b), YouTube die
  Quiz-Serie (852). Damit nicht zwei Wochen lang dasselbe läuft, wechseln
  Combo und Rettung („73 % full. Can it be saved?“ — Spannung durch
  Beinahe-Scheitern, Quellen oben unter „Neue Formate“) Tag für Tag; die
  Combo-Fragen sind andere als bei den Teasern.
- **Ehrlichkeit:** Die Rettung zeigt dieselbe Partie vom vollen Brett an,
  Prozent und Züge aus `story.json`; „Game over?“ ist eine Frage, die der
  Clip mit „Not today.“ beantwortet. Eine Rettung braucht jetzt mindestens
  sechs Züge (`_armRescue`): zwei Suchtreffer waren in vier Zügen vorbei,
  ein 3-Sekunden-Clip, dessen Frage niemand lesen kann.
- **Quiz-Antworten gemischt:** Der erste Suchtreffer ist meist „A“ (8 von
  14); `_quizLetter` in `tool/generate_reels.dart` verlangt für drei Quiz
  „C“, damit die Serie nicht zu erraten ist (A 5×, B 5×, C 4×).
- **Mütze im Quiz:** Der Quiz-Ausschnitt begann knapp über dem Brett und
  schnitt die Mütze ab — nur der weiße Rand blieb, das sah nach Stirnband
  aus. Winter-Quiz zeigen jetzt ab der Punktezeile (wie die Combo-Reels) und
  verkleinern das Spiel auf 83 %. Die zwei schon eingeplanten Quiz vom
  09./10.12. sind neu erzeugt (gleiche Datei, gleiche Antwort).
- Links mit `utm_campaign=winter_<qubbie>`, `winterrescue_<qubbie>`,
  `wintercombo_<qubbie>`, `winterquiz_<qubbie>`, `winterquiz2_<qubbie>`.

Bauen:

```bash
QUBBLE_REEL=winterrescue-kiki flutter test tool/generate_reels.dart
python3 tool/social_viral_reels.py winterrescue-kiki    # Combo/Rettung
QUBBLE_REEL=winterquiz-kiki flutter test tool/generate_reels.dart
python3 tool/social_formats.py winterquiz-kiki          # Quiz
```

Ab 25.12. geht es mit drei neuen Formaten weiter (unten). Spiele-Installationen
liegen erst ab dem 25.12. über dem Tagesschnitt (Neujahr +18 %,
`docs/WACHSTUM.md` §1b).

## Neue Formate 25.12.–14.01.

Auftrag 14.12.: „Die videos kommen gut an sind aber viel zu ähnlich / Wir
brauchen mal komplett neue ansätze die evt viral gehen“. Der Nutzer hat drei
Formate gewählt; je ein Muster ging am 14.12. an ihn, danach „du kannst jetzt
automatisch bei buffer Sachen machen“. Die drei wechseln sich Tag für Tag ab,
jeder Tag ein Video auf allen Kanälen: YouTube 17:57, Instagram 18:00 (Reel)
+ 18:30 (Story mit Link-Sticker), X 18:06. Gebaut mit
`tool/generate_reels.dart` (Spielszenen), `tool/generate_oracle.dart`
(Qubbie-Bilder) und `tool/social_new_formats.py` (Layouts, Ton).

| Tag | Format | Datei | Zahlen | Länge |
|---|---|---|---|---|
| Fr 25.12. | Beat the Bot | `qubble-botdaily-1225.mp4` (Frosti, Winter-Look) | 11.509 Punkte, 3 Sterne, 95 Züge, Zeitraffer 3× | 14,3 s |
| Sa 26.12. | Loop | `qubble-loop-glim.mp4` (Glim, Candy) | 16 Züge, 7 Abräumer, 8 Linien (Seed 700001) | 11,4 s |
| So 27.12. | Orakel | `qubble-oracle-2027.mp4` | „YOUR QUBBIE FOR 2027“ | 10,0 s |
| Mo 28.12. | Beat the Bot | `qubble-botdaily-1228.mp4` (Kiki, Winter-Look) | 2.120 Punkte, 1 Stern, 35 Züge, Zeitraffer 2× | 9,3 s |
| Di 29.12. | Loop | `qubble-loop-optik.mp4` (Optik, Forest) | 17 Züge, 8 Abräumer, 8 Linien (Seed 700123) | 12,1 s |
| Mi 30.12. | Orakel | `qubble-oracle-resolution.mp4` | „YOUR NEW YEAR'S RESOLUTION“ | 10,0 s |
| Do 31.12. | Beat the Bot | `qubble-botdaily-1231.mp4` (Pyra, Winter-Look) | 4.978 Punkte, 2 Sterne, 38 Züge, Zeitraffer 2× | 9,8 s |
| Fr 01.01. | Loop | `qubble-loop-prisma.mp4` (Prisma, Sunset) | 16 Züge, 7 Abräumer, 9 Linien (Seed 700060) | 11,4 s |
| Sa 02.01. | Orakel | `qubble-oracle-january.mp4` | „YOUR JANUARY MOOD“ | 10,0 s |
| So 03.01. | Beat the Bot | `qubble-botdaily-0103.mp4` (Zapp, Neon) | 27.659 Punkte, 3 Sterne, 161 Züge, Zeitraffer 6× | 12,9 s |
| Mo 04.01. | Loop | `qubble-loop-frosti.mp4` (Frosti, Glacier) | 18 Züge, 8 Abräumer, 9 Linien (Seed 700151) | 12,6 s |
| Di 05.01. | Orakel | `qubble-oracle-superpower.mp4` | „YOUR SECRET SUPERPOWER“ | 10,0 s |
| Mi 06.01. | Beat the Bot | `qubble-botdaily-0106.mp4` (Glim, Ocean) | 880 Punkte, 0 Sterne, 26 Züge, Zeitraffer 2× | 7,9 s |
| Do 07.01. | Loop | `qubble-loop-bit.mp4` (Bit, Wood) | 16 Züge, 7 Abräumer, 7 Linien (Seed 700062) | 11,4 s |
| Fr 08.01. | Orakel | `qubble-oracle-weekend.mp4` | „YOUR WEEKEND PLAN“ | 10,0 s |
| Sa 09.01. | Beat the Bot | `qubble-botdaily-0109.mp4` (Funki, Volcano) | 14.333 Punkte, 3 Sterne, 97 Züge, Zeitraffer 3× | 14,4 s |
| So 10.01. | Loop | `qubble-loop-kiki.mp4` (Kiki, Classic) | 17 Züge, 7 Abräumer, 8 Linien (Seed 700175) | 11,8 s |
| Mo 11.01. | Orakel | `qubble-oracle-monday.mp4` | „YOUR MONDAY MOTTO“ | 10,0 s |
| Di 12.01. | Beat the Bot | `qubble-botdaily-0112.mp4` (Optik, Winter-Look) | 1.164 Punkte, 0 Sterne, 20 Züge, Zeitraffer 2× | 7,1 s |
| Mi 13.01. | Loop | `qubble-loop-pyra.mp4` (Pyra, Fade) | 16 Züge, 6 Abräumer, 7 Linien (Seed 700223) | 11,1 s |
| Do 14.01. | Orakel | `qubble-oracle-whoareyou.mp4` | „WHICH QUBBIE ARE YOU?“ | 10,0 s |

- **Beat the Bot** (`botdaily-MMDD`): das Daily des Tages, von einem
  einfachen Bot bis zum Game Over gespielt (`_dailyBotMove`: bester Zug für
  das Brett danach, dreht ein Teil nur, wenn sonst nichts passt), im Video
  im Zeitraffer unter „BOT vs YOU“. Gepostet wird jedes am Tag seines Daily.
  - **Es ist das Daily der Live-App:** 1.8.1 ist live, 1.9.0 liegt
    unveröffentlicht auf `main`. Seit 1.8.1 (`f7f3460`) hat sich unter
    `lib/game/` nur `daily_invite.dart` geändert und
    `game_controller.dart` gar nicht; die 1.9.0-Teile im Spielbildschirm
    (Einladung, „zu schlagen“) zeigen sich nur mit Einladungslink, also nicht
    im Video.
  - **Ehrlich:** „DAILY CHALLENGE“ statt „same board“ — nach dem ersten
    Tablett richten sich die Teile nach dem Brett des Spielers
    (`generator.dart`), ein anderer Spieler bekommt also andere Teile. Der
    Bot spielt mit einer Uhr, die je Zug 5 s weiterspringt: kein
    Tempo-Bonus, die Punkte im Bild sind die der App.
  - **Bestenliste:** Bot-Punkte kommen nie auf eine echte Liste. Alle
    Reels laufen mit einem Leaderboard-Client, der jede Anfrage ablehnt
    (`_noNetwork`); nach einem Daily versucht die App es einmal von selbst,
    der Render zählt das.
- **Endlos-Loop** (`loop-<qubbie>`): ein neues Spiel vom leeren Brett zurück
  zum leeren Brett; das Ende blendet in den Anfang, das Video läuft als
  Schleife. Gesucht wie das erste Spiel eines neuen Spielers
  (`_allClearRuns`, Strahlsuche über ganze Tabletts); von 280 Seeds
  (700001–700280) hatten 32 einen solchen Lauf. Text nur „Empty board → N
  moves, M clears → empty again“ — keine Aussage, dass das typisch sei.
- **Qubbie-Orakel** (`oracle-<frage>`): „Pause the video“ — die neun Qubbies
  mit Wintermütze, fünf je Sekunde, jedes mit zwei Zeilen; jedes Standbild
  liest sich allein. Sieben Fragen, jede mit eigenem Himmel. Die Zeilen
  handeln vom Zuschauer, nie vom Spiel (Qubbies sind reine Optik; der Text
  sagt das: „Just for looks, they never change your score.“).
- Links mit `utm_campaign=botdaily_MMDD`, `loop_<qubbie>`, `oracle_<frage>`.

Bauen:

```bash
QUBBLE_REEL=botdaily-1225 flutter test tool/generate_reels.dart
python3 tool/social_new_formats.py botdaily-1225
QUBBLE_REEL=loop-glim flutter test tool/generate_reels.dart
python3 tool/social_new_formats.py loop-glim
flutter test tool/generate_oracle.dart
python3 tool/social_new_formats.py oracle-2027
```

Ab 15.01. ist noch nichts eingeplant (Event-Ende 14.01.).
