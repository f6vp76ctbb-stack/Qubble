# Store-Assets (Play Console)

Fertige Grafiken, Texte und Videos für den Play-Store-Eintrag. Stand
15.11.2026. Was du damit tun musst, steht in `ANLEITUNG.md` (Schritte 3, 9,
10); was ein Text behaupten darf und was Google von Text und Bild verlangt,
in `docs/STORE-LISTING.md`.

**Vier Sprachen** werden von Hand gepflegt (Entscheidung Nutzer 09.11.2026):
Englisch, Deutsch, Spanisch (Lateinamerika), Portugiesisch (Brasilien). Alle
anderen Store-Sprachen übersetzt die Play Console; für sie liegt hier nichts.

## Was wohin gehört

| Datei | Verwendung | Format |
|---|---|---|
| `listing/<Play-Code>/` | Titel, Kurz- und Vollbeschreibung (`en-US`, `de-DE`, `es-419`, `pt-BR`); dasselbe in `store-listing.csv`. Dazu `alt_texts.txt`: ein Satz je Grafik für Screenreader (≤ 140 Zeichen), von Hand in die Console einzutragen; `alt_texts_winter.txt` dasselbe für den Winter-Satz | Text |
| `en/`, `de/`, `es/`, `pt/` → `screenshot-*.png` | 8 Telefon-Screenshots je Sprache | 1080×1920, ohne Alpha |
| `en/`, `de/`, `es/`, `pt/` → `feature-graphic-1024x500.png` | Feature-Grafik je Sprache (sie trägt Text) | 1024×500, ohne Alpha |
| `winter/<sprache>/` | Winter-Satz: 8 Screenshots + Feature-Grafik, nur während des Winter-Events im Store (unten „Winter-Satz") | wie oben |
| `app-icon-512.png` | das ausgelieferte App-Symbol | 512×512 |
| `icon-variant/` | zwei Kandidaten für ein Store-Experiment (Blockteil; Qubbie) — **nicht** ausgeliefert, siehe dort `README.md` | 512 / 1024 |
| `video/qubble-showreel.mp4` | Schnellschnitt: zwölf Szenen, je ein anderes Design, anderer Effekt, anderes Qubbie; ohne Text | 1080×1920, 30 fps, 17 s, H.264 + AAC |
| `video/YOUTUBE.md` | Titel, Beschreibung und Tags für YouTube (Showreel und Clips), vom Behauptungs-Test mitgeprüft | Text |
| `video/qubble-gameplay.mp4`, `-neon`, `-ocean`, `-sunset` | je eine Partie am Stück, jede mit einem anderen Qubbie (Katze, Donnervogel, Pinguin, Drache) | wie oben, ~25 s |
| `video/qubble-volcano.mp4`, `-forest`, `-fade`, `-candy`, `-wood`, `-glacier`, `-classic-prisma` | weitere Partien für Social Media (Phönix, Eule, Einhorn, Hund, Schleim, Pinguin, Einhorn) | wie oben, ~25 s |
| `video/qubble-reel-turbo.mp4`, `-turbo2`, `-allclear`, `-clutch`, `-clutch2`, `-clutch3`, `-looks`, `-pets`, `-bursts`, `-skins` | Social-Reels (16.11.): nur Social Media, nicht Store — Textzeile am Anfang, der All-Clear ist eine gestellte Stellung; Texte in `video/YOUTUBE.md` | 1080×1920, 6–18 s |
| `social/qubbies/`, `social/looks/`, `social/skins/` → `ig/` (4:5), `tt/` (9:16); `social/plan.json` (Redaktionsplan) | Karussell-Bilder für Instagram und TikTok (`tool/social_slides.py`) | 1080×1350 / 1080×1920, JPEG |
| `product-icons/` | Symbole der In-App-Produkte | — |
| `play-games/` | Symbole der Play-Games-Erfolge | — |
| `event-halloween/` | Bilder und Texte des Halloween-Events (Oktober) | — |

`es/` gilt auch für Spanisch (Spanien), wenn es denselben Eintrag bekommen
soll (`tool/export_play_metadata.py --with-copies`).

## Die acht Motive (seit 13.11.2026, neu verteilt 16.11.)

Reihenfolge wie nummeriert hochladen — das erste Bild trägt den Großteil der
Entscheidung. Auftrag: Die Haustiere sollen auf den Bildern zu sehen sein;
sie sind das, was Qubble von anderen Block-Puzzles unterscheidet.

| # | Datei | Zeigt | Überschrift (EN / DE) |
|---|---|---|---|
| 1 | `screenshot-1-qubbie` | Der Drache fliegt die Reihe entlang, die er abbrennt; darunter groß mit Namen | Pets that play along. / Haustiere, die mitspielen. |
| 2 | `screenshot-2-clear` | Reihe platzt im Konfetti (Bonbon + Gelee), die Katze fliegt mit | Fill a line. Watch it blow. / Reihe voll. Reihe weg. |
| 3 | `screenshot-3-qubbies` | Der Qubbies-Bildschirm der App: der Drache auf Level 3, ein Ei auf halbem Weg, die Karten der anderen | 9 Qubbies to hatch / 9 Qubbies zum Ausbrüten |
| 4 | `screenshot-4-designs` | Neun echte Bretter in neun Looks, darunter die Zahlen | Your board. Your style. / Dein Brett. Dein Stil. |
| 5 | `screenshot-5-combo` | Eine Combo geht los: Neon-Brett, Sterne, oben „Combo x3", der Donnervogel fliegt mit | Chain your clears. / Combos zünden. |
| 6 | `screenshot-6-rewards` | Zwei Ausschnitte des Quests-Bildschirms: Tagesquests mit Häkchen, ein Erfolg zum Abholen | Quests & achievements / Quests & Erfolge |
| 7 | `screenshot-7-daily` | Tägliche Challenge mit Punkteanzeige; das Qubbie sitzt auf der Brettkante | Every day, a different board / Jeden Tag ein anderes Brett |
| 8 | `screenshot-8-offline` | „Keine Zwangswerbung" über dem Startbildschirm (neues Design) | No forced ads. Ever. / Keine Zwangswerbung. |

**Zahlen und Namen werden nie eingetippt.** Der Generator schreibt sie aus
den Katalogen und den App-Übersetzungen nach
`store-assets/raw/<sprache>/designs.json`. Gezählt wird, was es das ganze
Jahr gibt (11 Themes, 22 Skins) — wie im Beschreibungstext. Ändert sich eine
Zahl, bricht `caption_screenshots.py` ab, bis die Bildtexte neu gelesen sind
(`WRITTEN_FOR`).

**Alles im Bild ist die App:** Bretter, Qubbies und Bildschirme sind
Aufnahmen der echten Oberfläche; dazu kommen nur Hintergrund, Überschrift
und Anordnung. Nichts Saisonales, nichts, was nur Käufer bekommen — außer
den Qubbies selbst, und die sind mit Namen und Preisweg im Text erklärt.
Saisonal ist nur der Winter-Satz, und der steht nur im Store, solange das
Event läuft.

**Googles Vorgaben sind eingebaut** (Wortlaut und Quelle:
`docs/STORE-LISTING.md`, „Was Google verlangt"):

- Der Text, den ein Bild zur Aufnahme hinzufügt, darf höchstens 20 % der
  Fläche einnehmen. `caption_screenshots.py` misst das bei jedem Lauf, gibt
  den Anteil aus (zurzeit 6–11 %) und bricht darüber ab; der
  Überschriften-Block endet im obersten Fünftel. Darum steht unter der
  Überschrift genau eine Zeile, und neben dem großen Qubbie nur sein Name.
- Die ersten drei Bilder zeigen die Oberfläche: Brett, Brett,
  Qubbies-Bildschirm.
- Kein „neu", „best", „top", „gratis", „#1", keine Aufforderung („Jetzt
  spielen") in Bildtext, Feature-Grafik oder Kurzbeschreibung;
  Kurzbeschreibung, Bild 1 und Feature-Grafik sagen drei verschiedene Sätze.
  `test/store_listing_test.dart` prüft beides.
- Feature-Grafik auf kräftigem Violett statt auf dem dunklen Marineblau der
  App (Google: kein Weiß, Schwarz, Dunkelgrau), alles Wichtige mit 112 px
  Abstand zum Rand. Googles eigene „cutoff zones" stehen nur in einem Bild,
  das sich nicht laden ließ — der Abstand ist eine Annahme.
- Kein Geräterahmen, keine Hand, kein Finger; in den Videos kein aufgemalter
  Fingerpunkt mehr.

**Vor dem Hochladen ansehen:** Die Bilder sind verspielter als die vom
Oktober. Warum das eine Rolle spielt: `docs/HAUSTIERE.md` §8.1 und
`ANLEITUNG.md` Schritt 10.

## Neu erzeugen

```bash
pip install Pillow imageio-ffmpeg                # einmalig
flutter test tool/generate_screenshots.dart      # Aufnahmen -> store-assets/raw/<sprache>/
python3 tool/caption_screenshots.py              # Bilder    -> store-assets/<sprache>/
python3 tool/feature_graphic.py                  # Feature-Grafik (braucht raw/en/)
python3 tool/feature_graphic.py og               # Link-Vorschau der Web-Version
python3 tool/icon_variant.py qubbie              # Symbol-Kandidat mit Qubbie
```

`QUBBLE_LOCALES=en flutter test tool/generate_screenshots.dart` rendert nur
Englisch; die Python-Werkzeuge nehmen Sprachcodes
(`python3 tool/caption_screenshots.py de`).

Der erste Schritt rendert die App bei 1080×1920 mit fest eingestelltem
Spielstand (Bestwert 18 740, Name „Puzzlerin", Level 14 — reine Demo-Werte)
und schreibt zu jeder Aufnahme die Lage des Bretts als JSON daneben. Der
zweite schneidet zu, setzt Überschrift und Unterzeile und legt alles auf
einen Hintergrund. Bildtexte: `CAPTIONS` in `tool/caption_screenshots.py`;
welche Looks, Skins und welches Qubbie zu sehen sind: `MOSAIC`, `SKIN_TILES`,
`MASCOT` dort und `_shots`, `_looks`, `_nestState` in
`tool/generate_screenshots.dart`. Bretter, Züge, Punktestände und Qubbies
sind geseedet: Ein erneuter Lauf liefert dieselben Motive. **Nicht**
bit-gleich sind Funken und Partikel (Fieber-Leiste, Feuer, Konfetti) — die
streut die App zufällig, sie liegen bei jedem Lauf etwas anders (nachgemessen
15.11.: nur dort unterscheiden sich zwei Läufe).

`store-assets/raw/` ist ein Zwischenergebnis und wird nicht eingecheckt.

## Winter-Satz (Event 01.12.–14.01.)

Während des Winter-Events spielt jeder im Look „Weihnachtsnacht", jedes
Qubbie trägt die Wintermütze, und es gibt den Geschenk-Kalender
(`lib/game/winter_event.dart`). Der Winter-Satz zeigt genau das und steht
nur dann im Store. Google: „Time-bound content (like holiday-specific
updates) should be swapped in and out in a timely manner" und „Avoid
time-sensitive tagline" (Preview-Assets-Seite 9866151, gelesen 03.12.2026)
— darum nennt keine Bildzeile ein Datum. **Hochgeladen 03.12.2026** (KI-Angabe
„nicht KI-generiert"); zurück auf den normalen Satz am 14.01.2027 abends
(`ANLEITUNG.md` 15.9).

| # | Datei | Zeigt | Überschrift |
|---|---|---|---|
| 1 | `screenshot-1-qubbie` | der Drache mit Mütze fliegt eine Reihe auf dem Weihnachtsbrett entlang | wie Standard 1 |
| 2 | `screenshot-2-calendar` | der Geschenk-Kalender: fünf Türchen offen, das sechste „Heute" | 12 doors, 12 gifts / 12 Türchen, 12 Geschenke |
| 3 | `screenshot-3-qubbies` | Qubbies-Bildschirm, alle mit Mütze, dazu der Mützen-Schalter | wie Standard 3 |
| 4 | `screenshot-4-clear` | Standard 2, die Katze mit Mütze | wie Standard 2 |
| 5 | `screenshot-5-designs` | Standard 4 | wie Standard 4 |
| 6 | `screenshot-6-combo` | Standard 5, der Donnervogel mit Mütze | wie Standard 5 |
| 7 | `screenshot-7-rewards` | Standard 6 | wie Standard 6 |
| 8 | `screenshot-8-offline` | Startbildschirm im Winterlook mit dem Event-Banner | wie Standard 8 |

Die tägliche Challenge (Standard 7) macht dem Kalender Platz; der ist im
Event der Grund, jeden Tag wiederzukommen. Feature-Grafik: dieselben Worte
wie die normale, das Brett im Winterlook, die Qubbies mit Mützen, Blau mit
Schnee.

```bash
QUBBLE_SEASON=winter flutter test tool/generate_screenshots.dart  # -> store-assets/raw-winter/<sprache>/
python3 tool/caption_screenshots.py --winter                      # -> store-assets/winter/<sprache>/
python3 tool/feature_graphic.py --winter
python3 tool/export_play_metadata.py --winter                     # Upload-Layout mit den Winterbildern
```

Mosaik, Quests und Erfolge nimmt der Winter-Satz aus den normalen Aufnahmen
in `store-assets/raw/`; die müssen vorher da sein. Im Workflow „Play Store"
wählt `images: winter` diesen Satz, `standard` den normalen.

## Tablets (7 und 10 Zoll)

Google, „Chromebook and tablets" (Preview-Assets-Seite 9866151, gelesen
03.12.2026): „a minimum of 4 screenshots", „between 1,080 and 7,680px", 16:9
quer oder 9:16 hochkant, und „Exclude additional text that is not part of
your core app experience, as this can get cut off on Play homepages". Darum
keine Bildzeile und keine Montage: acht echte Bildschirme, 1080 × 1920,
hochkant — die Hochformat-Sperre gilt auf Tablets bis Android 15, ab
Android 16 wird sie dort ignoriert (`test/widget/adaptive_layout_test.dart`);
hochkant zeigt also jedes Tablet. `tablet-7-*` ist für 600 dp Breite
gezeichnet, `tablet-10-*` für 800 dp. **Hochgeladen 03.12.2026** (Winter-Satz,
alle fünf Einträge mit es-ES); Alt-Texte: Zeilen `tablet-<Nr>-<Name>` in
`listing/<Code>/alt_texts*.txt`, eine für beide Größen.

| # | Normal | Winter |
|---|---|---|
| 1 | `qubbie`: der Drache brennt eine Reihe ab | dasselbe mit Mütze, Weihnachtsbrett |
| 2 | `clear`: Konfetti auf dem Candy-Brett | `calendar`: der Geschenk-Kalender |
| 3 | `nest`: Qubbies-Bildschirm | `nest` mit Mützen und Mützen-Schalter |
| 4 | `combo`: Neon, Combo x3 | `clear` mit Mütze |
| 5 | `quests` | `combo` mit Mütze |
| 6 | `achievements` | `quests` |
| 7 | `daily`: tägliche Challenge | `achievements` |
| 8 | `home`: Startbildschirm | `home` im Winterlook mit Event-Banner |

```bash
QUBBLE_DEVICE=tablet7  flutter test tool/generate_screenshots.dart   # -> build/screenshots/tablet7/<sprache>/
QUBBLE_DEVICE=tablet10 flutter test tool/generate_screenshots.dart   # -> build/screenshots/tablet10/<sprache>/
python3 tool/tablet_screenshots.py                                   # -> store-assets/<sprache>/tablet-*.png
QUBBLE_SEASON=winter QUBBLE_DEVICE=tablet7  flutter test tool/generate_screenshots.dart
QUBBLE_SEASON=winter QUBBLE_DEVICE=tablet10 flutter test tool/generate_screenshots.dart
python3 tool/tablet_screenshots.py --winter                          # -> store-assets/winter/<sprache>/tablet-*.png
```

`tool/export_play_metadata.py` legt sie als `sevenInchScreenshots` und
`tenInchScreenshots` ab, `tool/play_publish.py listing` lädt sie mit hoch.
Chromebook, Foldables und Android XR kennt die Play-API nicht als Bildtyp
(androidpublisher v3: Handy, 7 und 10 Zoll, TV, Wear) — die gehen nur von
Hand (`ANLEITUNG.md` 15.10).

## Videos neu erzeugen

```bash
flutter test tool/generate_showreel.dart         # zwölf Szenen -> build/video/showreel/
python3 tool/encode_video.py showreel            # -> video/qubble-showreel.mp4

flutter test tool/generate_video.dart            # eine Partie -> build/video/classic/
python3 tool/encode_video.py                     # -> video/qubble-gameplay.mp4

QUBBLE_CLIP=neon flutter test tool/generate_video.dart   # ebenso ocean, sunset, volcano, forest, fade, candy, wood
python3 tool/encode_video.py neon                # -> video/qubble-neon.mp4

QUBBLE_REEL=turbo flutter test tool/generate_reels.dart  # ebenso allclear, clutch, looks
QUBBLE_HOOK="which one would you play?" python3 tool/encode_video.py reel-turbo
                                                 # -> video/qubble-reel-turbo.mp4

python3 tool/social_slides.py                    # -> social/ (braucht store-assets/raw/en/)
```

Alles im Bild ist die App: Die Teile werden mit echten Drag-Gesten gezogen,
und nichts wird darübergelegt (der weiche Fingerpunkt von früher ist seit
15.11. aus; `QUBBLE_TOUCH_DOT=1` bringt ihn für Clips zurück, die nicht in
den Store gehen). Die Tonspur sind die Spiel-Sounds
auf den Frames und in der Tonhöhe, die das Spiel selbst anfordert, über der
Spielmusik. Die Szenen des Schnellschnitt-Videos stehen als Liste in
`tool/generate_showreel.dart` (`_scenes`) — andere Looks oder Qubbies sind
eine Zeile.

## Hochladen

Per Workflow oder von Hand: `ANLEITUNG.md`, Schritte 9 und 10.
`tool/export_play_metadata.py` legt Texte, Bilder und „Was ist neu" so ab,
wie die Schnittstelle sie braucht (`build/play-metadata/android/<Code>/`),
`tool/play_publish.py` sendet sie.
