# HANDOVER — Projektstand Qubble (Übergabeblatt für neue Sessions)

> **Für Claude:** Dieses Dokument ist die vollständige Übergabe aus der
> bisherigen Entwicklungs-Session (Juli 2026). Zuerst lesen, dann
> `CLAUDE.md` + `MASTERPLAN.md`. Der Nutzer spricht Deutsch; Antworten auf
> Deutsch, Code/Kommentare/Commits auf Englisch.

---

## 0. Stand 02.09.2026 — zuerst lesen

**Der Text ab Abschnitt 1 ist die Übergabe vom Juli 2026 und wird nicht
umgeschrieben** — er erklärt, wie das Projekt entstanden ist. Was seitdem gilt,
steht hier. Wo beides sich widerspricht, gilt dieser Abschnitt.

| | Juli 2026 | heute |
|---|---|---|
| Tests | 245 | **762** |
| Arbeitsbranch | `claude/handover-continuation-ir2f40` | `claude/qubble-audit-compliance-32drdu` |
| Store-Status | im geschlossenen Test | **Konto war ~1 Monat gesperrt; Update eingereicht, Produktionszugriff beantragt** |

**Die Lage, die alles andere sticht:** Das Entwicklerkonto war wegen
Bot-Verdachts gesperrt, der Einspruch lief, Google verlangte für die
Wiederzulassung ein Update. **Ein zweiter Vorfall beendet das Projekt.**
Policy-Compliance steht deshalb über allem anderen — auch über Umsatz und
Feature-Arbeit.

**Was seit dem 31.08. passiert ist** (vollständig in `BACKLOG.md`, `BALANCE.md`
und `audit/00-bestand.md` … `audit/08-r8-risiko.md`):

- **Vollaudit in acht Phasen** mit 34 priorisierten Maßnahmen. Alle
  Compliance-Befunde (B-1 bis C-3) sind geschlossen, IARC am 02.09.
  eingereicht.
- **Produktions-Absturz behoben und bewiesen:** 142 Abstürze bei 23 Nutzern,
  alle eine Ursache — R8 Full Mode entfernte den Konstruktor von
  `WorkDatabase_Impl`, den Room reflektiv aufruft. WorkManager kommt
  transitiv mit dem Ads-SDK. Keep-Regeln in `android/app/proguard-rules.pro`,
  in Build #26 über `seeds.txt`/`usage.txt` verifiziert. **Nach jeder neuen
  Abhängigkeit `python3 tool/r8_risk_scan.py` laufen lassen.**
- **Zwei gemessene Balance-Korrekturen**, beide gegen die eigene Vermutung:
  die Bestenlisten-Metrik bleibt, wie sie ist (`BALANCE.md` Nachtrag 2 — die
  frühere Zahl „1:5" war falsch gerechnet), und das Combo-Fenster läuft jetzt
  in **Zügen statt Sekunden** (Nachtrag 3 — die Uhr war ein Faktor 2,6 allein
  durch Tippgeschwindigkeit). `GameSession` hat deshalb **keinen
  `clock`-Parameter mehr**.
- **Neue Regel im Repo:** `analysis_options.yaml` erzwingt jetzt `const`.

**Stand 17.09.2026 (vom Nutzer):** Die App läuft im **offenen Test** und wurde
auf dem Gerät des Nutzers gespielt; das Grobe funktioniert. Nächster Schritt ist
der Produktions-Release (inzwischen erledigt, siehe Stand 28.09.).

**Stand 23.09.2026 (Branch `claude/app-download-strategies-qi5eme`):**
Auftrag „Downloads stärken". Die App spricht jetzt **sechsundfünfzig Sprachen** (en,
de, af, ar, az, bg, bn, bs, ca, cs, da, el, es, et, fi, fil, fr, gu, he, hi, hr, hu, id, it, ja, kk, kn, ko, lt, lv, mk, ml, mr, ms, nb, ne, nl, pa, pl, pt, ro, sk, sl, sq, sr, sv, sw, ta, te, th, tr, uk, ur, uz, vi, zh — Chinesisch
vereinfacht `zh` und traditionell `zh_Hant`; Arabisch von rechts nach links);
Store-Texte, Screenshots und Feature-Grafik für die vierundfünfzig neuen liegen
bereit (Upload optional gesammelt über `tool/export_play_metadata.py`). Arabisch/Griechisch/Hebräisch/Hindi/Marathi/Nepali/Bengalisch/Japanisch/Koreanisch/Gujarati/Kannada/Malayalam/Punjabi/Tamil/Telugu/Thai/Urdu/Chinesisch nur nativ (nicht im Web-Build — Nunito hat diese Schriften nicht,
`lib/ui/locale.dart`). Geteilte Daily-Links (`?daily`) öffnen im Web direkt das
Daily. Außerdem: Bewertungskarte nach neuem Bestwert
(war Google so zugesagt, aber nie angeschlossen), Link-Vorschau fürs Teilen,
fünf Layout-Überläufe behoben. Alles mit Begründung, offenen Fragen an den
Nutzer und nächsten Ideen in **`docs/WACHSTUM.md`**. Neue Strings gehören
jetzt in **jede** `app_<code>.arb` (CLAUDE.md).

**Stand 28.09.2026 (vom Nutzer):** **1.2.0 (Code 9) ist in der Produktion,
100 %, alle Länder.** `app-ads.txt` ist von AdMob bestätigt, der Namenscheck
erledigt. Neu auf dem Branch: Erfolgs-Belohnungen (8 animierte Skins, nie
käuflich) und ein Rewarded-Block pro Bonus (`AdPlacement`); Version im Repo
**1.3.0+10**.

**Was noch offen ist:** alles, was ein Mensch in Play Console, AdMob oder beim
Finanzamt tun muss, steht in **`ANLEITUNG.md`** im Repo-Wurzelverzeichnis —
der **einzigen** Anleitung. Die früheren Einzel-Anleitungen (LAUNCH,
GO-LIVE-PRODUKTION, PLAY-CONSOLE-1.x, RELEASE*, SETUP-ACCOUNTS, PLAY-PRODUKTE)
sind am 28.09. zusammengeführt und gelöscht; der Nutzer hatte den Überblick
verloren. **Neue 👤-Schritte gehören in `ANLEITUNG.md`, nie in eine neue
Datei.** Am 28.09. hat der Nutzer die zehn In-App-Produkte, die
UMP-Einwilligungsmeldung und die sechs Rewarded-Blöcke (einer pro Bonus, IDs
in `ad_config.dart`) angelegt. Der AdMob-Block „Rewarded test"
(`…/4303264559`) ist der gemeinsame Block, über den 1.2.0 alle Boni lädt —
**nie löschen**.

**Stand 28.09.2026 abends:** 1.3.0 ist live, Store-Eintrag in allen Sprachen.
Branch trägt **1.4.0+11**: Namensfrage nach der ersten Runde und eindeutige
Namen (`names/{name}` in Firestore, MASTERPLAN Phase 5a). **Reihenfolge beim
Release:** erst `firebase/firestore.rules` veröffentlichen, dann mergen (der
Merge deployt auch das Web) und bauen — ohne die Regeln meldet jede
Namenswahl „konnte nicht geprüft werden“. **AdMob schlägt „Interstitial mit Prämie"
vor — abgelehnt:** Es wird laut AdMob ohne Zustimmung des Nutzers
ausgeliefert, also erzwungene Werbung (CLAUDE.md). Nur Format „Mit Prämie".

**Außerdem auf dem Branch (1.4.0, 28.09. spät):** Shop neu sortiert mit
eigenen Icons/Namen, Angebot des Tages (`lib/game/design_offer.dart`), 6 neue
Designs à 80 💎, 3 animierte Shop-Skins à 150 💎, Themes+Skins als ein
„Designs“-Bildschirm mit Live-Vorschau, Shop-Knopf unten im Menü,
Sparschwein leuchtet/blinkt. **29.09.:** Regeln für eindeutige Namen
veröffentlicht, PR #59 gemergt. Danach: Rätsel-Bestenliste nach Sternen
gesamt (`puzzleLeaderboard`, Regeln müssen **noch einmal** veröffentlicht
werden, vor dem Merge), und ein Fehler behoben, durch den eine Runde, die mit
einer Drehung endete, nie abgerechnet wurde. Quests (3 täglich / 5 wöchentlich / 5 monatlich,
Diamant-Bonus 5/20/60 für eine volle Runde) ersetzen die Missionen; ein
Bildschirm mit Reitern Quests | Erfolge, Erfolge mit Balken
(`lib/game/quests.dart`, MASTERPLAN Phase 5a). **Diamanten gibt es damit
erstmals durchs Spielen** — Entscheidung Nutzer 28.09., im MASTERPLAN
(Währungen) vermerkt.

**29.09. abends:** PR #60 gemergt; PR #61 (Namen mit Umlauten/Akzenten,
Tempo-Bonus als Balken mit Funken) wartet auf die Regeln (am 30.09.
erledigt). Danach, als eigener PR für **1.5.0**: Daily mit Tagesziel (1–3 Sterne,
`lib/game/daily_rewards.dart`), Serien-Truhen (Diamanten an Tag 3/7/14/30)
und Tages-Bestenliste (`dailyLeaderboard/{Tag}/entries/{uid}`, nur anlegen;
Platz per Zähl-Abfrage). Auch dafür müssen die Regeln vor dem Merge
veröffentlicht werden (am 02.10. erledigt).
**30.09.:** Im selben 1.5.0-PR: Teilen-Link zum Play-Eintrag (mit
UTM-`referrer`), Erinnerungen nennen fällige Serien-Truhen, Halloween-Event
im Oktober (`lib/game/seasonal.dart`: Kürbis-Theme, Gespenster-Skin, nur im
Oktober kaufbar). Dazu: Gratis-Bonus im Shop (3×/Tag Gold, 3×/Tag 💎, nicht im
Web), Zubehör für Blöcke (`lib/game/accessory.dart`) und Explosionen
(`lib/game/burst_style.dart`), beide in `lib/ui/state/cosmetic_controller.dart`.
**30.09. abends:** Regeln mit Umlaut-Namen veröffentlicht, PR #61 gemergt;
Bundle 1.4.0 (Code 11) aus `main` neu gebaut (CI-Lauf #32, ohne Test-Ads).
Das ist das Bundle für die Produktion, nicht der Build vom 29.09.
**02.10.:** Regeln mit Tages-Bestenliste live (geprüft), Store-Texte EN/DE
ersetzt, AdMob-Blöcke Gratis-Gold/-Diamanten angelegt und eingetragen.
Entscheidung Nutzer: **ein** Bundle — 1.4.0 entfällt, 1.5.0 (Code 12) bringt
alles; `docs/release-notes/1.5.0-*.txt` nennen darum auch die 1.4.0-Inhalte.
PR #62 gemergt. Halloween-Event als Play-„Promotional content" vorbereitet:
`store-assets/event-halloween/` (Bilder ohne Text, Texte in 60 Sprachen).
Später am 02.10.: 1.5.0 hochgeladen (Lauf #33), Event eingereicht (mit
Lottie-Animation, `tool/generate_event_lottie.py`). Entscheidungen Nutzer:
Teilen nach Bestwert (gebaut, `buildBestShareText`, `utm_medium=best_share`),
Neon 150 💎, Sparschwein bleibt, Münzpakete bleiben, Ads/Store-Tests später,
keine Tablet-Screenshots, **Play Games Services jetzt** (Projekt-ID
`108672510585`; wartet auf OAuth-Client und „Get resources"-XML).
App-Seite von Play Games ist gebaut: `lib/services/play_games.dart`
(`PlayGamesSync`, sendet nur, was für den Spieler noch nicht angekommen ist;
Stand in `Storage.playGames*`, übersteht ein Zurücksetzen), Android-SDK-Init
in `QubbleApplication.kt`, Projekt-ID in `res/values/games-ids.xml`. Solange
`kPlayGamesIds` leer ist, sendet die App nichts. Web/iOS: `NoopPlayGames`.
Kompiliert lokal nicht (dl.google.com gesperrt) — Android-Build nur über
`build-release.yaml` (Lauf #34 grün). Erfolge kommen per Import-Zip in die
Console (`tool/play_games_import.py`, Texte aus den ARBs, 59 Sprachen);
8 davon inkrementell (`kPlayGamesIncremental`, `setSteps`), ein Test hält
Zip und App gleich. `games-ids.xml` ist die „Get resources"-Datei der
Console, unverändert. Erster Import scheiterte („Sprache nicht unterstützt"):
die Sprachen fehlen im Play-Games-Projekt. Die 49-Sprachen-Liste, die der
Nutzer schickte, war die Gemini-„Übersetzung von App-Strings" (App-Bundle),
nicht Play Games — Empfehlung: ausschalten, Qubble hat keine übersetzbaren
Android-Strings. Offen: Liste/Codes aus „Manage your own translations" des
Spielprojekts; dann `python3 tool/play_games_import.py <codes>`.
AdMob-Bericht 02.10.: fast alles über den Ersatzblock „Rewarded test" (echt,
nicht Test); Grund: „Münzen verdoppeln" lud sein Video erst am Rundenende —
behoben, lädt jetzt beim Rundenstart. Geladene Videos laufen laut Google nach
etwa einer Stunde ab; die App verwirft sie jetzt nach 55 Minuten und lädt neu
(`GoogleAdService.maxAdAge`). Und: `prepare()` vor der Einwilligung beim
Start ging verloren (Sparschwein/Streak-Reparatur liefen die ganze Sitzung
über den Ersatz); jetzt merkt sich `_wanted` die Anfrage und `_loadAll()`
holt sie nach. **1.5.1 (Code 13)** ist der Fix-Release dafür (plus Teilen
nach Bestwert, Neon 150 💎); Play Games darin per `play_games.xml` aus, ein
Test koppelt den Schalter an `kPlayGamesIds`. Der Release-Workflow listet jetzt
die gemergten Provider/Services/Receiver im Log — und das zeigte in Lauf #35
`PlayGamesInitProvider`: das SDK startet sich per Provider selbst. Darum
entfernt das Manifest ihn (`tools:node="remove"`), solange Play Games aus ist;
Test und Workflow prüfen das. Beim Einschalten: Element löschen, Schalter auf
true, IDs eintragen, Datensicherheit ergänzen. Lauf #35 nicht hochladen; **Lauf #36** ist das geprüfte 1.5.1-AAB
(`playGamesInitProvider = 0`, Code 13, echte Anzeigen). **1.5.2 (Code 14,
26.10.)** = 1.5.1 plus Coach-Hinweis-Fix: `_CoachHint` bricht bei großer
Schrift bei der größten passenden Textskala neu um (FittedBox nur als
Rückfall) statt mit „…" abzuschneiden; `no_cut_off_text_test` startet die
Daily mit festem Datum (26.10.2026, erreicht eine Combo), weil CI an dem Tag
ohne Codeänderung rot wurde. Release-Notes wie 1.5.1. **Lauf #37** ist das
geprüfte 1.5.2-AAB (Code 14, echte Anzeigen, `playGamesInitProvider = 0`). 66 Anfragen zu 20 Impressionen sind kein
Verlust: Anfragen sind vorgeladene Videos, gezahlt wird pro Impression. 20 % Klickrate bei 3 Zuschauern →
Nutzer soll Testgeräte eintragen (ANLEITUNG Schritt 5). Nächstes Release
(1.6.0) wartet auf die Play-Games-IDs und braucht eine ergänzte
Datensicherheit (ANLEITUNG 2.9).
**02.10. spät (Branch `claude/stoic-galileo-cs0nxb`):** Import-Zip nur noch
mit 12 verbreiteten Sprachen (`IMPORT_LOCALES` in
`tool/play_games_import.py`; Entscheidung Nutzer: „erstmal nur die häufigsten
Standardsprachen, die im Spiel sind"); die müssen vor dem Import im
Spielprojekt angelegt sein (ANLEITUNG 2.4). Bei zwei Play-Games-Bestenlisten
bleiben. Neu: **Rätsel-Hinweis per Bonus-Video** (beliebig oft, kostet
keinen Stern — Entscheidung Nutzer; −1 Stern war kurz gebaut und wurde
zurückgenommen): `PuzzleHint` (`lib/game/puzzle.dart`) nimmt die
Generator-Lösung und erkennt vertauschte gleich geformte Teile; nur nach
einem Zug außerhalb der Löcher sucht er (Budget 20 000 Knoten). Ohne
Hinweis kein Video. Platzierung `puzzle_hint`, AdMob-Block fehlt noch
(ANLEITUNG 6, bis dahin Ersatzblock). Kommt mit 1.6.0; dessen „Was ist
neu" muss den Hinweis nennen.
**Store-Bilder neu (02.10. spät):** Auftrag „die vielen Designmöglichkeiten in
den Fokus". 8 Screenshots je Sprache (`screenshot-1-designs` …
`8-offline`), die ersten fünf über Designs; Feature-Grafik mit drei
gefächerten echten Boards. Zahlen/Namen aus `designs.json` (vom Generator aus
Katalog + ARB), Zahlwörter für 12/23/12/6/6 geschrieben — ändert sich eine
Zahl, stoppt `caption_screenshots.py` (`WRITTEN_FOR`). Upload: ANLEITUNG 7.

**12.10.2026 (Branch `claude/happy-gates-y3iozm`):** Ein Paket
Nutzerwünsche, Liste mit Häkchen in `MASTERPLAN.md` (Phase 5a, „Wünsche
Nutzer 12.10.2026"). Was man wissen muss: **Erfolge laufen jetzt in Stufen**
(`AchievementTracks`, 8 × 5, Belohnung per Tipp, Speicher
`achievements.tiersClaimed`/`tiersShown`); die alten 17 `Achievements` sind
nur noch die Play-Games-Liste (Import-Zip, Icons, Tests unverändert) und
zahlen nichts. Die Bestenliste zeigt nur, was in `kShownLeaderboards` steht.
Neue Kosmetik-Art `CosmeticKind.clearEffect` (Reihen-Effekte, Overlay
`ClearSweep` über dem Brett). Musik 24 kHz statt 8 kHz (Rauschen), der Test
bewacht jetzt die Rate. Haustiere sind nur ein Konzept: ausgearbeitet in
`docs/HAUSTIERE.md` (13.10., Bilder aus `tool/pet_concept.dart`), offene
Entscheidungen für den Nutzer in MASTERPLAN Phase 8 — vorher nichts bauen.

**Stand 28.10.2026 (rechtliche Prüfung, `audit/09-recht.md`):** Impressum und
Datenschutzerklärung nennen seit 26.10. **Sam Däubler** (Geschäftsbezeichnung
Thinkube). PR #68 gemergt, **Lauf #38** ist das geprüfte 1.5.3-AAB (Code 15,
echte Anzeigen). Datenschutzerklärung nach Art. 13 DSGVO neu, auf Deutsch und
Englisch (`web/privacy-en.html`; die App öffnet Deutsch für `de`, sonst
Englisch, `lib/ui/legal_links.dart`). **1.5.3 (Code 15)**: Firebase Analytics
und Crashlytics nur noch mit Einwilligung (Frage beim ersten Start, Schalter in
den Einstellungen, `lib/services/stats_consent.dart`; im Manifest und in
Info.plist standardmäßig aus). Die frühere Brücke `setAdConsent(canRequestAds)`
ist entfernt: `canRequestAds()` ist auch nach „Nicht einwilligen" true, die
Werbesignale in Analytics stehen jetzt per Manifest auf verweigert. AdMob
startet erst nach der Einwilligungsabfrage (`_startAds`). Shop: Hinweis, welche
Käufe wiederherstellbar sind; „Beliebt" weg; „Bestes Verhältnis" statt „Bester
Preis". Einstellungen → Lizenzen (Nunito-OFL in `assets/fonts/OFL.txt`).
Telefonnummer seit 10.11. **nur im Impressum** (ebenso im Feierabend Rechner).
Nutzerwunsch: nirgends, wo sie nicht Pflicht ist, also nicht in der
Datenschutzerklärung, der Doku oder Commit-Messages. Offen: Händlerangabe in der Play Console
(Google hat gemailt; Nutzer trägt ein, ANLEITUNG 6), Echtgeld-Gegenwert im Shop (CPC, nicht
bindend; nicht gebaut). **Produktkatalog** (Prüfung der Console-KI, 28.10.):
alle Preise 19 % über dem Plan (MwSt. aufgeschlagen; Nutzer will die
Planpreise brutto), englische Texte von `qubble_diamonds_m`/`_l` beschreiben
Münzen, Preisstaffel in GE/PY verkehrt; Korrektur-Prompt in ANLEITUNG 7,
Ergebnis steht aus. Kaufoptions-IDs heißen `qubble-…`, nicht `standard` —
egal, die App nutzt sie nicht. Netzwerk: `gesetze-im-internet.de`, `eur-lex.europa.eu`,
`play.google.com` und die Live-Seiten sind in dieser Umgebung gesperrt.


**Stand 10.11.2026 (Branch `claude/serene-johnson-ktcw7y`; Auftrag: Store-Auftritt
neu, die ganze App prüfen und besser machen, Plan Richtung Top 100, alles
möglichst automatisiert):**

- **Drei Branches waren nie in `main` angekommen.** `claude/happy-gates-y3iozm`
  (Wünsche vom 12.10., Haustier-Konzept) und `claude/stoic-galileo-cs0nxb`
  (Rätsel-Hinweis, Store-Bilder mit Design-Fokus) sind jetzt gemergt.
  `claude/magical-dirac-3ayt7g` (Growth-Sprint vom 21.09. mit
  Google-Ads-Bildern) bleibt liegen: Bilder veraltet, bezahlte Werbung seit
  02.10. zurückgestellt. Ursache: Sessions erstellen ohne Auftrag keinen PR,
  die Arbeit bleibt auf dem Branch. **Zu Beginn jeder Session die entfernten
  Branches gegen `main` prüfen** (`git branch -r --no-merged origin/main`).
- **Runden sind länger und fairer** (`SpawnAssist`, `BALANCE.md` Nachtrag 6):
  Die alte Frühphasen-Regel wirkte nicht (auf dem leeren Brett ist jedes Teil
  „platzierbar"). Jetzt gewichtet der Generator danach, ob ein Teil eine Reihe
  schließen kann; Median 37 → 65 Züge, frühe Abbrüche 13,7 % → 2,3 %. Die Daily
  nutzt weiter den klassischen Generator (gleiche Teile für alle, alle
  Versionen). Münzen: 2 statt 3 pro Reihe, Combo-Bonus höchstens 5
  (`lib/game/coin_rules.dart`), damit die Wirtschaft nicht mitwächst.
- **Erste Minuten** (`lib/game/first_session.dart`): Wer noch keine Runde
  beendet hat, startet direkt auf dem Brett. Die Statistik-Frage kommt nach dem
  ersten Game Over, die Namensfrage frühestens nach Runde 2 (bei neuem
  Bestwert, spätestens Runde 4), die Erinnerungs-Frage nach der ersten Daily.
  Googles Werbe-Formular (UMP) öffnet nicht mehr beim Start, sondern beim
  ersten Tipp auf ein Bonus-Video (`GoogleAdService`: `_consentFormPending`);
  bis dahin wird keine Anzeige angefragt und das SDK nicht gestartet.
- **Werkzeuge:** `flutter test tool/review_screens.dart` rendert alle
  Bildschirme (Neuling und Stammspieler) nach `build/review/<sprache>/`;
  `dart run scripts/audit/spawn_assist.dart` misst Rundenlängen.
- **Nicht `dart format` über Verzeichnisse laufen lassen:** Das Repo ist nicht
  durchformatiert, ein Lauf über `lib` ändert rund 80 Dateien.
- **Voreinstellungen vom 10.11.** (dem Nutzer genannt, er hat „weiter" gesagt;
  ein Satz von ihm ändert sie): Haustiere zuerst als Kern (sitzt, reagiert,
  fliegt mit Effekt; Ei nach Runde 3; Nest; Kauf für Diamanten; drei Stufen),
  Namen und Preise wie in `docs/HAUSTIERE.md`; Store-Eintrag von Hand nur in
  Englisch, Deutsch, Spanisch, Portugiesisch (Brasilien), der Rest per
  automatischer Übersetzung; fairer Generator für alle Endlos-Runden.
- **Game Over ist eine Ergebnis-Karte** (`_GameOverOverlay`, `_ResultScore`);
  die erste Runde ist ruhig: Booster erst nach der Einführung, das Video für
  neue Teile ist der vierte Booster.
- **Haustiere („Qubbies"), Kern gebaut (11.–13.11.)** — was genau, steht oben
  in `docs/HAUSTIERE.md`. Aufbau:
  - `lib/game/pet.dart`: Katalog, Eier, Schlüpfen, Erfahrung — pures Dart.
  - `lib/ui/state/pet_controller.dart`: folgt dem Spiel **von außen**
    (`ref.listen` auf den Game-Controller). Der Game-Controller kennt keine
    Haustiere; so kann ein Qubbie nie Punkte, Münzen oder Teile beeinflussen
    (Test „a Qubbie changes nothing about the run it plays in").
  - `lib/ui/widgets/pet_overlay.dart`: gemalte Ebene im Brett-Stack
    (`Positioned.fill`, malt über den Rand — **kein überstehendes
    `Positioned`**, sonst schneidet der Stack alle Effekte ab).
  - `lib/ui/widgets/pet_moments.dart`: Ei-Wahl, Ei-Fortschritt,
    Schlüpf-Moment — auf der Game-Over-Karte und im Nest dieselben Bausteine.
  - `lib/ui/widgets/qubbie_art.dart`: die Wesen (aus `tool/pet_concept.dart`
    übernommen); `qubbie_picture.dart`: Standbild für Menüs.
  - Speicher: `pets.entitlement` (Besitz, Eier — überlebt den Reset) und
    `pets.progress` (Erfahrung).
  - Fallen: Bombe löst `clearEventId` aus, mit altem `lastClearedLineCount`
    → überall `lastGained > 0` prüfen. Das Nest ist eine `ListView`; ein Test,
    der eine Karte weiter unten sucht, muss erst scrollen
    (`scrollUntilVisible`). Ein Ei, das nie gewählt wird, darf Namens- und
    Erinnerungsfrage nicht dauerhaft verdrängen
    (`FirstSession.petMomentComesFirst`: nur Runde 3 und Schlüpf-Runden).
  - Neue Texte: 21 Schlüssel in allen 57 ARB-Dateien (`pets…`, `pet…`); die
    Namen sind in jeder Sprache gleich.
  - Bilder zum Ansehen: `flutter test tool/review_screens.dart --name pet-`.
- **Store-Auftritt neu (13.11.), vier Sprachen von Hand:** `en-US`, `de-DE`,
  `es-419`, `pt-BR`. Alles andere (Texte, Bilder, „Was ist neu" von 56
  weiteren Play-Sprachen) ist auf Wunsch des Nutzers aus dem Repo gelöscht;
  er übersetzt den Rest in der Console automatisch. Tests halten das fest
  (`test/store_listing_test.dart`: genau diese vier; Zahlen und Namen gegen
  die Kataloge). **Keine Store-Sprache wieder anlegen**, ohne dass der Nutzer
  es sagt. Die App selbst bleibt in 56 Sprachen.
- **Store-Bilder:** `tool/generate_screenshots.dart` →
  `tool/caption_screenshots.py` → `tool/feature_graphic.py`, alle drei auf
  die vier Sprachen gekürzt (keine Schrift-Sonderfälle mehr). Zahlen in den
  Bildern zählen, was es ganzjährig gibt (11 Themes, 22 Skins) — wie der Text.
  `pip install Pillow imageio-ffmpeg` in einer frischen Umgebung.
- **Videos:** `tool/generate_showreel.dart` (eine Szene = ein Test, weil das
  Anlegen eines Spielstands echte asynchrone Arbeit ist, die nur vor dem
  ersten Widget zuverlässig fertig wird) + `tool/encode_video.py showreel`;
  die vier Partien: `QUBBLE_CLIP=<classic|neon|ocean|sunset> flutter test
  tool/generate_video.dart` + `python3 tool/encode_video.py [clip]`. Nicht
  zwei `flutter test` gleichzeitig starten.
- **Play-Upload:** `tool/play_publish.py` + `.github/workflows/play-store.yaml`.
  Jeder Aufruf ist gegen die API-Beschreibung geprüft, die
  `google-api-python-client==2.202.0` mitliefert (Revision 20261026);
  `python3 tool/play_publish.py selftest` spielt sie ohne Netz durch. **Mit
  echtem Schlüssel ist es noch nie gelaufen** — der erste Lauf des Nutzers ist
  `check-listing` (ändert nichts). Standard ist immer „nur prüfen"; eine
  Version kommt nur als Entwurf an, den Knopf drückt der Nutzer. Die
  KI-Angabe für Bilder (`aiGeneratedState`) wird nicht gesetzt, solange der
  Nutzer sie nicht wählt.
- **CI war vom 11. bis 14.11. auf allen Branches rot**, auch auf `main`:
  Flutter 3.50 (stable seit 11.11.) meldet in `flutter analyze` Abkündigungen
  und beendet sich mit Fehler, bevor ein Test läuft. Der Fix (Pin auf 3.47.9)
  lag auf `claude/laughing-bohr-13lwwf` und war nie gemergt — der vierte
  gestrandete Branch. **Lehre:** Nach jedem Push den CI-Lauf ansehen
  (`mcp__github__actions_list`), nicht nur lokal testen; und zu Beginn jeder
  Session `git branch -r --no-merged origin/main`.
- **14.11.: PR #72 gemergt**, CI (#564), Web-Deploy (#73) und Release-Build
  auf `main` grün. Lauf #39 war das erste geprüfte 1.6.0-AAB (Code 16, echte
  Anzeigen, `playGamesInitProvider = 0`, targetSdk 36; Run-ID `43539239346`
  für `draft-release`). Der Web-Build wurde lokal gebaut und in headless
  Chromium gestartet: keine Konsolenfehler, keine externen Anfragen.
- **15.11.: Store-Auftritt gegen Googles Originalseiten geprüft.**
  `support.google.com` ist seit 14.11. aus der Cloud-Umgebung erreichbar
  (`curl`; `play.google.com`, `developers.google.com` und Googles Bildserver
  nicht). Gelesen: Metadaten-Richtlinie, Vorschau-Grafik/-Video,
  Übersetzungen, Zielgruppe. **Wortlaut, was Pflicht ist und was nur
  Empfehlung, und was offen bleibt: `docs/STORE-LISTING.md`, „Was Google
  verlangt".** Daraus geändert: Bildtexte ≤ 20 % der Fläche (gemessen in
  `tool/caption_screenshots.py`, bricht darüber ab), kein „neu" in
  Bildtexten, Bild 3 ist der echte Qubbies-Bildschirm, Feature-Grafik
  violett, Beschreibung ohne Versalien/Aufzählungszeichen/Wortliste,
  Kurzbeschreibung ein Satz ohne Punkt, drei verschiedene Aussagen in
  Kurzbeschreibung/Bild 1/Grafik, Alt-Texte
  (`store-assets/listing/<Code>/alt_texts.txt`; die API hat kein Feld
  dafür), Videos ohne Fingerpunkt und alle mit Qubbie. Die neuen Tests in
  `test/store_listing_test.dart` halten das fest — **einen Bildtext mit
  „new/neu/nuevo/novo" oder „sale" (auch das spanische Verb) lehnen sie ab.**
- **1.6.0 jetzt als Code 17** (15.11., Auftrag „mach alles Offene fertig"):
  Die Statistik gruppiert ihre Zahlen seit 15.11. wie die Startseite
  (`l10n.count`, Test `test/widget/stats_numbers_test.dart`); Lauf #39
  (Code 16) enthält das nicht. Code 17 statt eines neuen Baus mit 16, weil
  von hier nicht zu sehen ist, ob 16 schon in der Console liegt — 17 geht in
  beiden Fällen, und „Was ist neu" hängt am Namen 1.6.0, nicht am Code.
- **`material_ui` / Flutter 3.50: am 15.11. erneut geprüft, weiter
  blockiert.** Neueste stable ist noch immer 3.50.0 (danach nur
  `3.51.0-0.1.pre`); die drei Gründe vom 12.11. (unten) gelten unverändert,
  vor allem Punkt 2 — ohne Unterdrückung wird `analyze` nicht sauber, und
  Unterdrückung ist verboten. Wieder ansehen, wenn 3.50.x oder 3.51 stable
  erscheint; bis dahin bleibt der Pin auf 3.47.9 richtig.
- **Lauf #40 ist das geprüfte 1.6.0-AAB** (15.11., Code 17, `main` bei
  `26cf91a`; Run-ID `43709905822` für `draft-release`; Artefakt bis
  13.02.2027). Prüfschritt grün: applicationId, versionCode 17, versionName
  1.6.0, targetSdk 36, `playGamesInitProvider = 0`, nicht mit dem
  Debug-Schlüssel signiert. PR #57 ist geschlossen (Test übernommen).
- **PR #74 gemergt (15.11.)**, CI und Web-Deploy auf `main` grün.
- **15.11.: alte Chats zusammengeführt und archiviert** (elf Sitzungen, auf
  Wunsch des Nutzers). Ihre offenen Qubble-Punkte stehen in `ANLEITUNG.md`;
  alle ihre Arbeits-Branches sind in `main`. Die übrigen Branches ohne Merge
  sind **überholt, nicht vergessen** — nicht mergen:
  - `app-store-game-idea-jn0blw`, `handover-continuation-ir2f40`,
    `build-fehler-pk0gdg` (Juli): Die Historie wurde beim Umzug
    `mobile-game` → `Qubble` neu angelegt, sie haben keinen gemeinsamen
    Vorfahren mit `main`; ihre Funktionen sind alle drin (z. B.
    `lib/game/name_filter.dart`).
  - `qubble-playtest-audit-7j36la`, `qubble-play-store-release-anutt3`
    (August): inhaltlich in `main` (Hochformat-Sperre,
    `test/ui/daily_parks_endless_test.dart`, Combo-Deckel).
  - `qubble-audit-compliance-32drdu` (September): ändert nur Dokumente, die
    es nicht mehr gibt (`LAUNCH.md`, `PLAY-PRODUKTE.md`).
  - `magical-dirac-3ayt7g`: bezahlte Werbung, bewusst geparkt (siehe oben).
  - `great-darwin-k78ocs` (PR #57, offen): Sein Test
    `test/widget/adaptive_layout_test.dart` ist seit 15.11. in `main` —
    unverändert grün, dazu der Qubbies-Bildschirm. Wichtig, weil 1.6.0
    targetSdk 36 hat: Android ignoriert die Hochformat-Sperre ab sw600dp,
    Tablets zeigen das Spiel also quer. Der PR selbst kann geschlossen
    werden; seine Doku-Änderungen betreffen gelöschte Dateien.
- **Sprachen ab 15.11.2026 (Entscheidung Nutzer):** Neue Funktionen bekommen
  Texte nur noch in den Hauptsprachen Englisch, Deutsch, Spanisch,
  Portugiesisch (`CLAUDE.md`; Test: `kMainLanguages` in
  `test/l10n/translations_test.dart`). Die anderen 53 Sprachen zeigen für
  neue Schlüssel Englisch — geprüft: `gen-l10n` erzeugt dafür den englischen
  Text. **Keine 57-Sprachen-Runden mehr bei neuen Funktionen.**
- **Drehen neu (15.11., PR #84):** kein Dreh-Knopf; Tippen auf den Block oder
  zweiter Finger beim Halten; eine Ladung pro Block. Fallstrick: Ein Hinweis,
  der während des Ziehens erscheint, verschiebt das Brett unter dem Finger —
  Hinweise nach einer Drehung im Halten erst beim Ablegen
  (`_rotationHintPending`).
- **Noch offen:** nur Schritte des Nutzers (`ANLEITUNG.md` 1, 11, 9, 10, 3,
  12) und danach das Auswerten der Zahlen (`docs/WACHSTUM.md`).

**Stand 12.11.2026 (Branch `claude/laughing-bohr-13lwwf`): Flutter ist gepinnt.**

- Seit 11.11. ist **Flutter 3.50.0** stable. Es markiert
  `package:flutter/material.dart` und `GlobalMaterialLocalizations` /
  `GlobalCupertinoLocalizations` als veraltet (Nachfolger: die pub.dev-Pakete
  `material_ui` / `cupertino_ui`). `flutter analyze` meldete 92 Infos und
  brach ab, `flutter test` lief gar nicht — jeder Branch war rot (CI #550,
  #552–#554). Der Web-Deploy #72 vom 12.11. wurde ungetestet mit 3.50.0 gebaut.
- **Jetzt:** `ci.yaml`, `deploy-web.yaml` und `scripts/setup.sh` stehen auf
  **3.47.9** (letzte stable vor 3.50; damit lief CI bis 10.11. grün).
  `build-release.yaml` bleibt unverändert auf 3.47.2. Den Pin nur an allen
  drei Stellen gemeinsam anheben, vorher `flutter analyze`, `flutter test` und
  `flutter build web --release --base-href /Qubble/ --no-web-resources-cdn`
  mit der neuen Version.
- **Die Umstellung auf `material_ui` ist ein eigener Auftrag**, kein CI-Fix:
  1. `material_ui` ist eine eigenständige Kopie mit eigenen Typen
     (`ThemeData`, `MaterialLocalizations` …). Elf Pakete im
     Abhängigkeitsbaum importieren weiter `flutter/material.dart` (u. a.
     `google_mobile_ads`, `flutter_riverpod`, `in_app_purchase_android` /
     `_storekit`, `webview_flutter*`). Wo eines davon Theme oder
     Lokalisierung liest, braucht es `MaterialUiCompatibilityBridge` — pro
     Paket zu prüfen, Werbung und Käufe nur auf Geräten.
  2. Der l10n-Generator von 3.50 (`generate: true`) schreibt
     `lib/l10n/app_localizations.dart` weiter mit `GlobalMaterialLocalizations`
     aus `flutter_localizations`; nach jedem `flutter pub get` ist die Info
     wieder da. Sauber wird `analyze` dann nur mit Unterdrückung — verboten.
  3. `material_ui` 1.11.0 verhält sich anders als das Material aus 3.47
     (z. B. TabBar-Indikator mindestens 24 dp) — sichtbare Änderungen.

**Stand 16./17.11.2026 (Branch `claude/serene-johnson-ktcw7y`): 1.7.0 live,
Social Media läuft automatisch.**

- **1.7.0 (Code 19) ist bei 100 %** (Nutzer, 16.11.); die Store-Bilder hat der
  Nutzer in en/de/es/pt ersetzt. **1.7.1 (Code 20)** ist vorbereitet: Das
  All-Clear-Banner stand fest als `'BLITZBLANK!\n+300'` im Widget — Deutsch in
  allen Sprachen und mit dem Bonus von vor `BALANCE.md` Änderung 5. Jetzt
  `allClearBanner` (en/de/es/pt) und `ScoreKeeper.defaultAllClearBonus`; Test
  `test/widget/all_clear_banner_test.dart`.
- **Social Media über Buffer** (Connector nur in der Session
  `session_01VevLrA981fLSeizkNUK6j5`; Organisation „My organization", Kanäle
  TikTok, Instagram, YouTube). Der kostenlose Plan erlaubt **10 geplante Posts
  je Kanal**. Deshalb: Redaktionsplan `store-assets/social/plan.json` (geprüft
  von `test/social_plan_test.dart`, erklärt in `store-assets/social/README.md`)
  und die geplante Aufgabe **„Qubble Buffer-Nachschub"**
  (`trig_01VteVMxS7587SonDG6TDrAQ`, 17.–20.11. stündlich, seit 20.11. täglich 21:37 Berliner Zeit — Nutzer: „stündlich ist viel zu krass"), die jeden Kanal
  mit den nächsten Plan-Einträgen auf 10 auffüllt (Nutzer 17.11.: „da soll
  immer alles geplant sein"). Sie **feuert in diese Session**: Eine frische
  Session bekäme keinen Connector (die Organisation erlaubt `connectors` an
  geplanten Aufgaben nicht). Die Session darf also nicht archiviert werden.
  Erster Nachtlauf 17.11. 00:39: 4 Posts angelegt, 1 am Limit, keine Fehler.
  17.11.: TikTok neu verbunden (Kanal `6afc0a1eece6dfde5ff3f827`, die alten
  geplanten TikTok-Posts sind dabei verschwunden). Auftrag Nutzer: alle
  vorbereiteten Videos noch am 17.11. auf alle drei Kanäle, mindestens ein
  neues in der Nacht (ChatGPT-Clip „find-the-move" 23:50). TikTok-Stories
  gehen über Buffer nicht (nur Videos/Bilder). Facebook: Nutzer kann noch
  keine Seite anlegen.
  Später am 17.11.: TikTok endgültig entfernt, X (Twitter) verbunden (Kanal
  `6afc494cece6dfde5ff6bf06`, Profil thinkubequbble); Facebook-Konto vom
  Anbieter gesperrt. X bekommt jedes Instagram-Reel mit kurzem Text.
- **Werkzeuge:** `tool/generate_reels.dart` (`turbo`, `turbo2`, `allclear`,
  `clutch`, `clutch2`, `clutch3`, `looks`, `pets`, `bursts`, `skins`),
  `tool/generate_video.dart` (neu `wood`, `glacier`, `classic-prisma`; ein
  Starter-Qubbie ist dort jetzt das Gratis-Ei), `tool/encode_video.py`
  (`reel-*`; `QUBBLE_HOOK` = eine Textzeile am Anfang, nur Social),
  `tool/social_slides.py` (Karussells `qubbies`, `looks`, `skins`).
- **Was Social-Texte sagen dürfen** (gelernt, steht auch in
  `store-assets/video/YOUTUBE.md`): Ein Qubbie fliegt pro Clear **eine** Reihe
  (`PetFlightLine.first`); der Reihen-Effekt gilt für alle geräumten Reihen.
  Jede Zahl (Combo, Füllgrad, Preise, Freischalt-Stufen) kommt aus dem Code
  oder dem Renderer-Log. Instagram höchstens 5 Hashtags, TikTok-Karussell
  höchstens 10 Bilder, YouTube-Titel höchstens 100 Zeichen. Der All-Clear-Clip
  erst nach 1.7.1 (er zeigt schon das neue Banner) und nur mit dem Hinweis,
  dass die Stellung gestellt ist.
- **Offen:** Der Nutzer lässt ChatGPT Videos in einem eigenen Ordner erzeugen
  (16.11.). Der Ordner ist weder im Repo noch erreichbar: Der Mac-Ordner
  „Thinkube Claude" steht in der Remote-Control-Liste, ist für Cloud-Sessions
  aber nicht freigegeben. Vor dem Einplanen jedes Video prüfen (echte
  Spielszenen, KI kennzeichnen, Aussagen gegen den Code, Musiklizenz).

**Stand 20.11.2026: Auftrag „dringend mehr Nutzer".** Befund und Reihenfolge
in `docs/WACHSTUM.md` §1a, Schritte des Nutzers in `ANLEITUNG.md` 14.

- **Datenquellen, die von hier gehen:** `play.google.com` ist seit 20.11.
  erreichbar (steht in den erlaubten Hosts der Umgebung); Googles Bildserver
  weiterhin nicht. `tool/play_listing_check.py` liest die öffentliche Seite
  (Downloads, Kategorie, Tags, „AI"-Labels, Bewertung) und Suchplätze.
  `tool/player_activity.py` zählt die öffentlich lesbaren Firestore-Sammlungen
  (`names`, Bestenlisten) nach Woche — gibt nie Namen oder uids aus.
  Buffer liefert Aufrufe je Post (`list_posts` mit `includeMetrics`; die
  Antwort ist groß, also in eine Datei und mit Python auswerten).
- **Nicht erreichbar:** AdMob, Play-Console-Statistik, Firebase Analytics.
  Der Nutzer hat am 20.11. einen Firebase-Connector hinzugefügt; Connectoren
  werden beim Start einer Session gelesen, in dieser Session ist er nicht da.
  Diese Session nicht archivieren (Buffer-Aufgabe feuert hierher).
- **Befund in einem Satz:** 10+ Downloads, Kategorie „Casual" ohne Tags,
  „AI"-Label auf jedem Store-Bild, letzter neuer Spielername am 09.10.;
  Social bringt Aufrufe (≈40.000 in einem Monat), aber keine Follower und
  keine Store-Besuche.
- **Level Up ist gestrichen** (Google: erst ab 1 Mio. USD Umsatz in 12
  Monaten). **Play Shorts** ist neu und noch ungeprüft für Spiele.
- **02.12.: Wachstumsplan Dezember** (`docs/WACHSTUM.md` §1b, `MASTERPLAN.md`
  Phase 10, `ANLEITUNG.md` 15): beide Apps weiter „10+“, Qubble noch „Casual“
  ohne Tags mit KI-Label, kein Upload-Schlüssel. Kern: Store-Grundlagen,
  Weihnachts-Event über Neujahr mit Featuring, Teilen/Einladen in der App,
  Presse/Reddit, optional bezahlter Test BR/MX, CrazyGames, iOS.
- **28.11. abends: neue Formate statt der viralen Serie.** Nutzer: die
  Clips sähen aus wie die alten. Ersetzt durch fünf Layouts, die es noch nicht
  gab (Quiz, ❌/✅-Split, Duell, Meme, Ranking; `tool/social_formats.py`,
  Quellen in `store-assets/social/README.md` „Neue Formate“). Buffer verlangt
  seit 28.11. `metadata.youtube.type` (alle Plan-Einträge: `short`).
- **28.11.: Auswertung + virale Serie.** Kennzahlen aller Posts seit 16.11. und
  der Markt 2026 in `store-assets/social/README.md` („Auswertung 28.11.“); fünf
  neue Clips (`qubble-viral-*`, `tool/social_viral_reels.py`) laufen 29.11.–03.12.
  mittags. YouTube nur ein Upload am Tag.
- **22.11.: Videotest.** Fünf Clips vom Nutzer, je einer pro Tag 22.–26.11.
  um 12 Uhr auf allen drei Kanälen, dazu Instagram-Stories mit Link-Sticker;
  die verdrängten CTA-Reels laufen 29.11.–03.12.
  Einzelheiten und Auswertung: `store-assets/social/README.md` „Videotest".

**Stand 03.12.2026: Weihnachts-Update 1.8.0 (Code 21), ab 1.8.1 (Code 22)
sofort.** Entscheidungen des Nutzers (02.12.): Event mit Featuring ja, Inhalt
wie vorgeschlagen ja, bezahlter Test nein, CrazyGames im Januar, iOS nein
(`ANLEITUNG.md` 15.4). 03.12.: „Am 18.12 ist Weihnachten ja fast vorbei …
alles so früh wie möglich" — Event ab sofort, Karte ohne Featuring.

- **Zeitraum** 01.12.–14.01. (`winterEventActive` in `lib/game/seasonal.dart`)
  seit 1.8.1; 1.8.0 hatte 18.12.–14.01. Die Play-Event-Karte („Major
  update", fest 28 Tage) liegt darin: Start = Einreichtag + 4 Tage (Google
  prüft bis zu 4 Tage), ohne Featuring (braucht 14 Tage Vorlauf).
  Tests, die die echte Uhr lesen, laufen im Dezember mitten im Event.
- **Kalender** `lib/game/winter_event.dart` (pures Dart): 12 Türchen; die
  erste beendete Runde eines Tages öffnet das nächste
  (`GameController._finalizeRewards`). Münzen und Diamanten gehen direkt
  aufs Konto, nicht in `_coinsEarnedThisRun` — „Münzen verdoppeln"
  verdoppelt sie also nicht. Türchen 12 schreibt `xmas` in
  `unlockedThemes`. Analytics: `winter_door_opened` (`door` 1–12).
- **Look `xmas`** (`eventReward`, nie verkäuflich): im Event für alle frei
  über `ThemeState.winterOpen` — das wird nie gespeichert, sonst behielte
  jeder ihn. `applyWinterLookOnStart` (vor dem ersten Frame in
  `lib/main.dart`) zieht ihn beim ersten Start im Event an und setzt nach
  dem Event den vorigen Look zurück (`winter.lookYear`,
  `winter.previousTheme`), außer bei Türchen 12.
- **Mütze:** `QubbieWardrobe` (InheritedWidget im `MaterialApp.builder`) →
  `QubbiePicture` und `PetOverlay` nehmen `pose.withHat()`; abschaltbar
  (`winter.hatOff`, Schalter im Nest und im Kalender). Ohne Wardrobe (Tests,
  Store-Bild-Tools) keine Mütze; mit Mütze zeichnet ein Bild das Qubbie
  14 % kleiner, damit sie in die Karte passt.
- **Schnee:** `MenuParticles(snow: true)` auf Home und hinter dem Brett,
  solange der Look `xmas` aktiv ist.
- **Ansehen:** `flutter test tool/review_screens.dart --plain-name winter`
  → `build/review/<locale>/win-*.png`. `faketime` hängt mit `flutter test`;
  den Event-Zeitraum simuliert man, indem man `winterEventActive` lokal für
  die echte Uhr wahr macht (nie committen).
- **Simulation 02.12.:** die ganze Suite mit erzwungen aktivem Event: nur
  ein Test hing am echten Datum (`game_controller_test`, „Play Games
  milestones … paying nothing": ein Türchen zahlt Münzen) — er setzt jetzt
  ein Datum außerhalb des Events; dazu die zwei erwarteten Grenztests.
- **Release:** 1.7.1 wurde nie hochgeladen und entfällt. **1.8.0 (Code 21)
  liegt seit 02.12. als Entwurf in der Produktion** (Lauf #44 von „Build
  Android Release", echte Anzeigen, hochgeladen mit `tool/play_publish.py
  release … --commit`); **03.12. auf Wunsch des Nutzers ausgerollt**, erst
  20 %, dann 100 % (`play_publish.py rollout --fraction 0.2 | --complete
  --commit`, neu; im Workflow „Play Store" Aktion `rollout`). **1.8.1 (Code
  22)** ändert nur den Zeitraum (Event ab sofort); 03.12. gebaut (Lauf #45),
  hochgeladen und gleich auf 100 % (`ANLEITUNG.md` 1). Den
  Schlüssel gibt es nur als Upload dieser Session, nie im Repo; der Nutzer
  ersetzt ihn durch einen neuen im GitHub-Geheimnis.
- **Upload-Fallen:** Artefakte von GitHub Actions liegen auf
  `productionresultssa14.blob.core.windows.net` oder `…sa15…` (der Host
  wechselt; beide für die Umgebung „Standard" freigegeben, 02. und 03.12.). Ein 76-MB-Bundle braucht beim Upload
  länger als die 60 s Standard-Timeout des Clients: `play_publish.py` lädt
  jetzt in 16-MB-Teilen mit 900 s Timeout, und 308 gilt nicht als
  Weiterleitung (sonst „RedirectMissingLocation").
- **Social:** Winter-Teaser 04.–10.12. (je ein Qubbie mit Mütze im
  Winter-Look, `tool/generate_reels.dart` `winter-<qubbie>`), Winter-Quiz
  für YouTube ab 09.12. und die Winter-Serie 11.–24.12. (Combo und Rettung
  im Wechsel, `winterrescue-`/`wintercombo-`/`winterquiz2-<qubbie>`) stehen
  in `plan.json`; 25.12.–14.01. drei neue Formate im Wechsel (Beat the
  Bot, Endlos-Loop, Qubbie-Orakel; `store-assets/social/README.md` „Neue
  Formate 25.12.–14.01.“), ab 15.01. fehlt Nachschub. Winter-Quiz zeigen ab der Punktezeile, sonst
  ist die Mütze abgeschnitten (`tool/social_formats.py` `quiz`).
  `tool/caption_screenshots.py` kennt `kWinterThemeId`, sonst starten die
  Bild-/Video-Tools nicht.
- **Store-Bilder im Winter:** eigener Satz in `store-assets/winter/`
  (`QUBBLE_SEASON=winter` im Generator, `--winter` in Beschriftung,
  Feature-Grafik und Export, `images: winter` im Workflow „Play Store");
  03.12. hochgeladen. Seit 03.12. abends auch je 8 Tablet-Bilder für 7 und
  10 Zoll (`tool/tablet_screenshots.py`, `QUBBLE_DEVICE=tablet7|tablet10`,
  Dateien `tablet-*` neben den Screenshots; der Export nimmt sie mit) und
  der Winter-Satz auch in es-ES. Am 14.01.2027 20:47 (Berlin) erinnert eine
  geplante Nachricht diese Session daran, den normalen Satz zurückzuholen
  (`images: standard`, `spain: true`). Die Theme-Zahl in Store-Bildern zählt `xmas` nicht
  mit (`eventReward`), wie der Beschreibungstext.
- **Daily teilen als Bild (04.12., kommt mit 1.9.0):**
  `lib/ui/share_card.dart` malt die Ergebniskarte (1080 × 1350, 4:5) direkt
  auf einen Canvas: Titel im Verlauf der Theme-Farben, „Tägliche Challenge ·
  Datum", das Endbrett im Look des Spielers (Theme, Block-Skin als
  Standbild, Accessoire), Sterne als Pfade (keine ★-Glyphe nötig), Punkte,
  Platz. Nur Texte, die es schon gibt — alle 57 Sprachen ohne neuen String.
  `shareDailyResult` (`game_screen.dart`) teilt Bild + Text ohne
  Emoji-Gitter (`buildDailyShareText(withGrid: false)`); kann das Gerät kein
  Bild teilen (Browser), kommt der ganze Text mit Gitter in die
  Zwischenablage (`shareImage`, `imageSharerProvider`). Tests:
  `test/widget/daily_share_card_test.dart` (Pixel, Sterne-Reihenfolge RTL,
  Textbreite mit echter Nunito in allen Web-Sprachen),
  `test/widget/daily_share_test.dart`.
- **„Schlag meinen Score" (04.12., kommt mit 1.9.0):** Entscheidung Nutzer:
  nur neue Spieler; ist der Tag vorbei, startet das Spiel normal. `dailyShareUrl`
  (`game_screen.dart`) hängt Tag und Punkte an den `referrer` des
  Play-Links (`DailyInvite.referrer`, `lib/game/daily_invite.dart`, UTM
  bleibt). `MainActivity.kt` liest den Install Referrer über den Kanal
  `qubble/install_referrer` (Bibliothek 2.2, Keep-Regeln in
  `proguard-rules.pro`); `installReferrerProvider` ist sonst ein No-op,
  `main.dart` setzt ihn nur auf Android. `AppBootstrap` fragt nur bei 0
  beendeten Runden und nur, bis Play einmal geantwortet hat
  (`invite.referrerRead`); die Frage läuft parallel zum Start, höchstens
  2 s. Gilt die Einladung heute und ist das Daily noch offen, speichert sie
  `invite.daily` und öffnet das Daily; der Kopf zeigt „ZU SCHLAGEN"
  (`gameBeatLabel`), das Spielende `DailyInviteResult`. Kein
  Analytics-Ereignis: vor der Statistik-Frage (erstes Spielende) verwirft
  `ConsentGatedAnalytics` alles. Tests: `test/game/daily_invite_test.dart`,
  `test/widget/daily_invite_flow_test.dart`. Kotlin kompiliert nur in der
  CI (kein Android-SDK in der Cloud-Session); Build #46 auf dem Branch war
  grün.
- **Freunde einladen (04.12., kommt mit 1.9.0):** Text-Knopf unter den
  Kacheln des Hauptmenüs (`home-invite`) teilt `buildInviteShareText`
  (`game_screen.dart`): `inviteShareText` und der Play-Link
  `kQubbleInviteUrl` (UTM `invite`, öffnet kein Daily). Entscheidung
  Nutzer: **keine Belohnung**, für niemanden — Googles Richtlinie zu
  Bewertungen und Installationen verbietet jede Manipulation der
  Installationszahlen; Belohnungen fürs Einladen erwähnt sie nicht
  ausdrücklich (Zitat und Quelle in `MASTERPLAN.md` Phase 10). Nicht wieder einführen ohne neue Entscheidung.
  Test: `test/widget/invite_friends_test.dart`.
- **Pressemappe und Presse-Texte (04.12.):** `web/presse.html` (DE) und
  `web/press.html` (EN) gehen mit der Website raus (Pages); Bilder kommen
  direkt aus `store-assets/` über raw.githubusercontent.com, ein Test in
  `test/published_links_test.dart` prüft jeden Pfad. Mail an Tech-Blogs und
  drei Reddit-Beiträge in `docs/PRESSE.md`, jeder Kanal mit eigenem
  UTM-Play-Link. Blog-Seiten und Reddit sind aus der Cloud-Umgebung nicht
  erreichbar: Adressen und Subreddit-Regeln sind deshalb ausdrücklich nicht
  geprüft. Schicken und posten: Nutzer (`ANLEITUNG.md` 8).
- **Event-Karte, Sprachen:** der Nutzer hat sie am 04.12. nur auf Englisch
  veröffentlicht. Google: nach dem Einreichen nicht änderbar, keine
  „identical or very similar" Events gleichzeitig; der einzige
  regelkonforme Weg (Kopie mit Sprachen, Original stoppen) lohnt das
  Risiko nicht — bleibt so, nächstes Event vor dem Einreichen in allen vier
  Sprachen (`ANLEITUNG.md` 15.5). Vorschauvideos: seit 04.12. in allen fünf
  Einträgen (`tool/play_publish.py videos`).

**Stand 11.12.2026 (Branch `claude/process-notes-to-prompts-hkhbmq`, Session
„Notizen zu Prompts verarbeiten"): Notizen des Nutzers abgearbeitet.**

- **Tray:** Ein Teil wurde beim Drehen größer (FittedBox passte Breite und
  Höhe getrennt an). `trayCellSize` (`lib/ui/widgets/tray_view.dart`) hängt
  nur an der längeren Seite; Test `tray_scale_test.dart`.
- **Facebook statt TikTok** (Nutzer: TikTok bringt keine Klicks): `facebook`
  in `plan.json` 12.–24.12., Test, `ANLEITUNG.md` 15.6 (Seite verbinden).
  Buffer gratis hat drei Kanäle; dass X dafür weicht (0–4 Impressionen je
  Post), ist nur Claudes Vorschlag, der Nutzer entscheidet. Den Prompt der
  Buffer-Nachtaufgabe darf nur die Session `session_01VevLrA981fLSeizkNUK6j5`
  („App Store-Eintrag optimieren“) ändern. Sie hat den Vorschlag bekommen
  (Facebook-ID per `list_channels`) und wartet auf das Ja des Nutzers. Bis
  dahin legt die Nachtaufgabe keine Facebook-Posts an.
- **Ist/Soll-Auswertung:** Exportliste `ANLEITUNG.md` 16; Auswertung nur
  privat (Einnahmen), nicht in diesem öffentlichen Repo.
- **Solo-Dev-Videos, Sprachkanäle:** `store-assets/social/README.md`.
  Videos mit KI-Stimme (Kokoro, gekennzeichnet), kein Gesicht; Folgen 1 und
  3 baut die Queue (Q3).
- **Claude-Queue:** eigene Session `session_01VevLr9v8Qcqx6c4hDnMzqD`
  (Chat für Aufgaben) mit geplanter Aufgabe `trig_019EFe7jo8LoddvrZmF5jHKW`
  (täglich 00:13 und 06:13 Berlin). Sie startet je Aufgabe eine eigene
  Session im Ziel-Repo. Ablage: privates Repo `f6vp76ctbb-stack/claude-queue`
  (`QUEUE.md`, Regeln in `CLAUDE.md`). Claude kann keine Repos anlegen
  (GitHub: „Resource not accessible by integration“), das macht der Nutzer.
- **Neue App „Spiel-Timer“** (Takt-Timer für Kartenspiele, Idee des Nutzers):
  privates Repo `f6vp76ctbb-stack/spiel-timer`, Stand in dessen `README.md`.
  Store-Vorbereitung ist Queue-Aufgabe Q4.

---

## 1. Was das Projekt ist

**Qubble** — Block-Puzzle (Genre Block Blast!/Woodoku) für App Store + Play
Store, gebaut mit **Flutter** (eine Codebase für iOS/Android/Web).
Monetarisierung: AdMob (**nur Rewarded**, immer freiwillig) + IAP. Ziel:
profitabel bei minimalen Kosten.
App-Sprachen: **Englisch** (Quellsprache) + **Deutsch** (Übersetzung).

| Feld | Wert |
|---|---|
| App-Name | **Qubble** (vorher „GridPop" — umbenannt, da Name vergeben) |
| Publisher/Entwicklername | **Thinkube** |
| Bundle-/Application-ID | `com.thinkube.qubble` |
| Interner Dart-Paketname | `gridpop` (**absichtlich** nicht umbenannt — unsichtbar für Nutzer, Imports heißen `package:gridpop/...`) |
| Repo | `f6vp76ctbb-stack/Qubble` (öffentlich!, umbenannt von `mobile-game` am 2026-08-28) |
| Arbeitsbranch | `claude/handover-continuation-ir2f40` (vorher `claude/app-store-game-idea-jn0blw`) |
| Live-URL (PWA) | https://f6vp76ctbb-stack.github.io/Qubble/ |

**Namens-Check (👤 offen):** „Qubble"/„Thinkube" wirkten bei Recherche frei;
finale Store-/Markenprüfung liegt beim Nutzer. Fallback: „Qubble Blocks".

## 2. Workflow & Umgebung (so wird hier gearbeitet)

- **Flutter** liegt in Cloud-Sessions unter `$HOME/.flutter-sdk/bin` →
  `export PATH="$HOME/.flutter-sdk/bin:$PATH"`. Falls es fehlt:
  `scripts/setup.sh`.
- Vor jedem Commit: `flutter analyze` (0 issues) + `flutter test` (aktuell
  **245 Tests grün**). Web-Check: `flutter build web --release
  --no-web-resources-cdn`, optional Headless-Boot via `playwright-core`
  (Chromium unter `/opt/pw-browsers/chromium`, `--no-sandbox`).
- **Deploy-Pipeline:** Arbeit auf dem Arbeitsbranch → Commit → Push → PR
  nach `main` → **sofort selbst mergen** (vom Nutzer etabliert, PRs #3–#15
  liefen so). Push auf `main` triggert `deploy-web.yaml` → GitHub Pages
  (Source: GitHub Actions). PWA ist in ~3 Min. live.
- `deploy-web.yaml` hat `paths-ignore` für `leaderboard.json`, `FEEDBACK.md`,
  `**/*.md` (Action-Commits lösen keinen Redeploy aus) und **patcht den
  Service Worker** (SKIP_WAITING-Handler) für PWA-Auto-Update.
- `ci.yaml`: analyze + test bei jedem Push.
- **Sicherheitsregel (dauerhaft):** Vor jedem Commit gestagte Dateien prüfen —
  niemals Keystores (`*.jks`/`*.keystore`), `key.properties`,
  `google-services.json`, `GoogleService-Info.plist`, `.env` committen.
  Repo ist öffentlich!
- Test-Konventionen: Board-Zustände als ASCII-Strings; Fakes:
  `FakeAdService`, `SilentAudio`, `SilentMusic`, `Haptics(enabled:false)`,
  `NoopAnalytics`, `SharedPreferences.setMockInitialValues`.

## 3. Architektur (Kurzfassung; Details in CLAUDE.md)

- `lib/game/` = **pures Dart, keine Flutter-Imports**, voll unit-getestet:
  `board.dart` (8x8), `piece.dart` (+ `rotatedCw()`), `generator.dart`
  (seedbar), `scoring.dart` (zeitbasierte Combo), `game_session.dart`
  (Undo/Bombe/Rotation), `daily.dart`, `streak.dart`, `quests.dart` (ersetzt `missions.dart`),
  `leveling.dart` (XP + Belohnungsspur), `stats.dart`, `puzzle.dart`
  (Generator + budgetierter Solver), `piggy_bank.dart`, `starter_offer.dart`,
  `weekend_event.dart`, `block_skin.dart`, `achievements.dart`.
- `lib/ui/state/` = Riverpod-Controller. Zentral: `game_controller.dart`
  (großer `GameSnapshot` mit ~35 Feldern, `GameController`).
  Provider-Overrides in `main.dart`.
- `lib/ui/screens/` = home, game, puzzle(+levels), themes, skins, missions,
  stats, achievements, shop, settings, leaderboard, feedback, name_entry.
- `lib/monetization/` = `ads.dart` (NUR Rewarded — **keine Interstitials,
  keine Banner**; Juli-2026-Rework auf Nutzerwunsch), `iap.dart` (Produkt-IDs
  `qubble_supporter`, `qubble_coins_s/m/l`, `qubble_starter`).
  `ad_gate.dart` wurde ersatzlos gelöscht.
- `lib/services/` = storage (shared_preferences), audio (SFX + Musik),
  haptics, analytics (Debug), notifications, feedback, leaderboard, review
  (Play In-App-Review / SKStoreReviewController).
- `lib/l10n/` = `app_en.arb` (**Quellsprache**) + `app_de.arb` (Übersetzung),
  generiert per `flutter gen-l10n` zur Klasse `L10n`. Regel: **keine
  hartkodierten Nutzer-Texte** in Widgets. `lib/game/` bleibt textfrei und
  trägt IDs/Enums; die Übersetzung passiert in `lib/ui/l10n_maps.dart`.
  Fallback-Regeln in `lib/ui/locale.dart` (Englisch für alles Unübersetzte).

## 4. Spiel-Features (alle implementiert & getestet)

- **Endlos-Modus** + **Daily Challenge** (Datum-Seed, Streak + Streak-Reparatur;
  seit 1.5.0 Tagesziel mit Sternen, Serien-Truhen, Tages-Bestenliste)
- **Zeitbasierte Combo**: bricht NICHT mehr durch Nicht-Clear-Züge, sondern
  läuft **10 s** nach dem letzten Clear ab; UI-Countdown-Balken unter dem
  Combo-Badge. Fieber-Meter unverändert.
- **Rotation**: Tipp auf Tray-Teil dreht 90°. Frei bis Spielerlevel ≤ 2
  (nur Endlos; Daily immer mit Ladungen). Sonst Ladungen: Start 2, Max 3,
  +1 pro Clear-Zug. Undo stellt Ladungen wieder her.
- **Booster**: Undo 50 / Tausch 75 / Bombe 150 Münzen (zentral in
  `BoosterCosts`). Bombe = 3x3, mit Partikeln/Sound; Buttons ausgegraut ohne
  Guthaben.
- **Währungen (Juli 2026, sauber getrennt):** **Gold** = Spiel (Booster,
  Revive, Gold-Skins 1.200–2.200). **Diamanten** 💎 = Premium-Kosmetik (edle
  Skins, Relief 30/Glow 50); Bezug über Gold→Diamant-Tausch (100:1,
  `economy.dart`) — später Diamant-IAP. `storage.diamonds`,
  `trySpendDiamonds`/`exchangeGoldForDiamonds`; Skin trägt `SkinCurrency`.
  Diamant-Chip auf Home + Tausch-Karte im Skins-Screen. `DiamondIcon`/
  `DiamondAmount` in `app_icons.dart`.
- **Live-Münzen beim Spielen**: `kCoinsPerLine = 3` pro geräumter Reihe,
  + Combo-Bonus (+combo), + `kAllClearCoins = 25`. Sichtbar als
  „+N 🪙"-Popup überm Board (`coin_popup.dart`) + Live-Münzchip im Header.
  Zählt ins Runden-Ergebnis (`coinsEarnedThisRun`).
- **Level/XP** (`LevelSystem`): XP = score/100 (+50 Daily). Belohnungsspur
  (Cosmetics gratis durch Spielen): L3 Neon, L5 Verlauf, L8 Ocean,
  L12 Glanz, L16 Wood, L20 Kontur, L24 Sunset, L28 Forest, L32 Relief,
  L36 Glow, L40 Streifen. Level-Up: animierte Karte (Game-Over) + Chime
  (`levelup.wav`) + Haptik. Home zeigt nächstes Belohnungsziel.
- **7 Themes** (classic, neon, ocean, wood, sunset, forest + Aurora exklusiv
  im Unterstützer-Paket) / **8 Skins** (solid, gradient, glossy, outline,
  bevel, glow, stripe + Kristall exklusiv — Rendering in `cell_style.dart`).
- **Erfolge**: 17 Stück, lokal, `achievements.dart` (Metrik ≥ Schwelle);
  Screen über Statistik → „Erfolge"; frisch freigeschaltete am Game-Over.
- **Rätsel-Modus**: Level konstruktiv generiert (Bänder + ausgestanzte
  Löcher, ab Level 5 zwei Löcher/Band, mehr Teile mit steigendem Level).
  `minMoves == pieces.length` per Konstruktion; **Lösung wird mitgeliefert**
  (`Puzzle.solution`) und per billigem Replay verifiziert. Solver hat
  **Node-Budget** (hängt nie); Fehlschlag-Erkennung wertet Budget-Überlauf
  NICHT als „failed". Sterne: 3=optimal, 2=+2 Züge, 1=gelöst.
- **Sparschwein** (füllt sich pro Reihe; seit 16.11.2026 **nur per
  Bonus-Video** zu öffnen, voll oder nicht — seit Juli 2026 KEIN IAP mehr),
  **Starter-Paket** (48h-Angebot nach 5. Runde), **Wochenend-Event**
  (doppelte Münzen), **Missionen** (Fortschritt persistiert).
- **Unterstützer-Paket** (`qubble_supporter`, 4,99 €): exklusives
  Aurora-Theme + Kristall-Skin (`supporterOnly`, nie für Münzen) + 1.500
  Münzen + ❤️ neben dem Spielernamen. Ersetzt das frühere „Werbefrei"
  (überflüssig, da keine erzwungene Werbung mehr existiert).
- **Musik**: 42s-Lo-Fi-Loop, ruhig/leise (Volume 0.24), generiert via
  `scripts/gen_music.py` (pures Python, CC0/Eigenwerk — bei Änderungen neu
  generieren). SFX ebenfalls selbst synthetisiert (`assets/CREDITS.md`).
  Musik-Schalter in Einstellungen; Start nur nach User-Geste (Autoplay).
- **Typografie**: app-weit **Nunito** (runde, freundliche OFL-Schrift,
  `assets/fonts/Nunito.ttf`, variable Schrift = alle Gewichte in einer Datei;
  in `pubspec.yaml` registriert, `fontFamily: kAppFontFamily` in
  `buildGridTheme`). **Achtung:** `FilledButton.styleFrom(textStyle: ...)`
  *ersetzt* den Theme-Stil statt ihn zu ergänzen — dort muss `fontFamily:
  kAppFontFamily` mit angegeben werden, sonst fällt der Button auf die
  Systemschrift zurück. Lizenz in `assets/CREDITS.md`.
- **Menü-Partikel**: dezente Punkte im Home-Hintergrund
  (`menu_particles.dart`), themenfarben.
- **Onboarding**: Pflicht-**Namenseingabe** beim ersten Start
  (`NameEntryScreen` → `storage.playerName`, geräteweit, 2–14 Zeichen).
  Name ist danach **fix** — kein Gratis-Ändern (Nutzer-Entscheidung Juli
  2026). Umbenennen nur per Kauf: IAP `qubble_rename` (consumable, ~1,49 €)
  schreibt ein „Rename-Guthaben" gut (`storage.renameCredits`); Antippen des
  Namens öffnet den Kauf- bzw. mit Guthaben den Umbenennen-Dialog
  (`renameWithCredit`). 3 Coach-Hints in der ersten Runde.
- **Game-Over**: „Nochmal spielen" = Hauptaktion (immer gratis, ohne Werbung);
  Revive = kleiner Link für **200 Münzen** (1×/Runde) — NIE per Video.
  **Monetarisierungs-Grundsatz (Nutzer-Entscheidung Juli 2026): keine
  erzwungene Werbung; Videos nur als freiwilliger Bonus** (Münzen verdoppeln,
  Lucky Block, Streak-Reparatur, Sparschwein, Rätsel-Extra-Zug).
  Home-Button im Spiel-Header; laufende Runde → Home zeigt „Weiterspielen".

## 5. GitHub-Pipelines (kein Backend! Secrets-frei)

- **Feedback**: Einstellungen → „Feedback geben" → vorbefülltes GitHub-Issue
  (Label `feedback`) → `.github/workflows/feedback.yaml` hängt es an
  **`FEEDBACK.md`** an (nur Issues vom Repo-Owner; Text nur als Daten).
  `FEEDBACK.md` = Ideensammlung für spätere Umsetzung.
- **Bestenliste (seit 22.07.2026: Firestore, kontofrei!):**
  `LeaderboardService` spricht Firestore **per REST** (pure Dart + http,
  kein SDK — läuft identisch auf Native und Web-PWA, voll testbar):
  Lesen via runQuery (öffentlich), Eintragen unter **stiller anonymer
  Firebase-Identität** (Identity-Toolkit signUp beim ersten Submit,
  Refresh-Token in storage; Spieler sehen NIE einen Login). Server-Gate:
  `firebase/firestore.rules` (eigenes Dokument je uid, Name/Score validiert,
  Score nie senkbar). Firebase-Projekt „qubble", Konstanten in
  `lib/services/firebase_config.dart` (bewusst committet — keine Secrets).
  Analytics + Crashlytics: `firebase_boot.dart` (Conditional Import; Web =
  Stub ohne Firebase-SDK). Die alte GitHub-Issue-Pipeline ist entfernt
  (`leaderboard.yaml` gelöscht; `leaderboard.json` nur noch Archiv).
- **Admin-Modus (Test)**: In Einstellungen 7× auf die Fußzeile
  („Qubble • Offline Block Puzzle") tippen → Münzen +1.000/+10.000/auf 0.
  **Nur in Debug-Builds** (doppelt verriegelt: `kDebugMode` in der UI +
  `kReleaseMode`-No-op im Controller) — Spieler dürfen NIE Cheats bekommen.
  Ebenso: öffentlicher Web-Build nutzt `LockedIap` (keine Gratis-Käufe).
- **Android-Release (.aab)**: `.github/workflows/build-release.yaml`
  (manuell, „Run workflow"). Signing-Secrets als Repo-Secrets, .aab liegt in
  den Run-Artifacts. **Gradle-9-Falle:** Das Flutter-3.44-Android-Template
  pinnt Gradle 9.1 + AGP 9.0.1; Plugins müssen dazu passen. `google_mobile_ads`
  daher auf **≥ 9.0.0** (5.x/6.x scheitern mit „unknown property 'all'" beim
  Konfigurieren von `:google_mobile_ads`; Gradle-9-Support kam mit Plugin 7.0.0).
  Zusätzlich braucht `flutter_local_notifications` **Core Library Desugaring**:
  `isCoreLibraryDesugaringEnabled = true` + `coreLibraryDesugaring(...desugar_jdk_libs:2.1.4)`
  in `android/app/build.gradle.kts` (sonst bricht `checkReleaseAarMetadata` ab).
  Und `flutter_timezone` auf **4.x** (nicht 3.x: mischt Java 11 + Kotlin 1.8 →
  AGP 9 bricht `compileReleaseKotlin` ab). Nicht auf 5.x gehen, solange
  `getLocalTimezone()` als `String` genutzt wird (5.0.0 liefert `TimezoneInfo`).

## 6. Web/PWA-Besonderheiten (wichtig!)

- **`kIsWeb` in `main.dart`**: Web nutzt `FakeAdService`, `FakeIap`, keine
  LocalNotifications (die echten Plugins werfen im Browser → hatte
  „Nochmal spielen" gebrochen). `newGameWithInterstitial` fängt Ad-Fehler ab.
  Native Builds nutzen die echten Services unverändert.
- **PWA-Auto-Update**: `web/index.html` pollt den Service Worker, sendet
  `SKIP_WAITING`, lädt bei `controllerchange` neu (+ Update-Check bei
  `visibilitychange`). Der Deploy-Workflow hängt den SKIP_WAITING-Handler an
  `flutter_service_worker.js` an. Nutzer wurde instruiert, das Home-Icon
  EINMAL neu anzulegen; seitdem kommen Updates automatisch.
- **Weißer Rand oben (iPhone)** gefixt: `theme-color` #12122A, dunkler
  body-Background, `viewport-fit=cover`, Status-Bar `black-translucent`.
- **Seitenübergänge**: eigener Fade (`_FadePageTransitionsBuilder` in
  `theme.dart`) — Material-„Zoom" ruckelte auf Web.
- **Drag&Drop (kritisches Wissen!)**: `DragTargetDetails.offset` ist die
  **linke obere Ecke des Feedback-Widgets**, nicht der Finger.
  `boardOriginForDrag()` in `board_view.dart` mappt direkt (Vorschau =
  Platzierung). Das `DragTarget` umfasst **Board + Booster + Tray**, weil das
  Teil `kFingerLiftCells = 1.2` Zellen über dem Finger schwebt (sonst wären
  untere Reihen unerreichbar). Gleiche Logik im Puzzle-Screen.
  Preview-State via `dragPreviewProvider`.
- **Partikel-Deckel**: Clear-Bursts max ~220 Partikel (Web-Canvas-Jank).
- **JS-Zahlen**: keine 64-Bit-Literale! Bitboards als `Mask(lo,hi)` mit
  2×32 Bit (`puzzle.dart`) — dart2js-kompatibel.

## 7. Nutzer-Feedback-Historie (alles umgesetzt)

Nutzer + ein Freund haben auf dem iPhone getestet. Behoben/gebaut u. a.:
Drag-Versatz & untere Reihen (Doppel-Offset-Bug), Bombe ohne Feedback,
Zurück-Button, Combo-Timer, mehr Partikel (+ Deckel nach Lag-Report),
Rotation, Musik (erst eintönig → neuer ruhigerer Loop), Textumbruch der
Menü-Buttons, Home-Hierarchie (BESTWERT + Play prominent, Logo/Profil
dezent), Statistik als visuelles Dashboard, Rätsel zu leicht → schwerer,
„Video-Zwang"-Eindruck entfernt, weißer iPhone-Rand, Menü-Partikel,
Live-Münzen, „Nochmal spielen"-Bug (Web). **Profile-Feature wurde gebaut und
auf Nutzerwunsch wieder ENTFERNT** (ein Name pro Gerät statt Multi-Profil).

## 8. Offene Punkte

**Entscheidungen des Nutzers:**
- **Firebase: ENTSCHIEDEN (22.07.2026)** — Analytics + Crashlytics +
  kontofreie Firestore-Bestenliste mit anonymer Auth (nie ein sichtbarer
  Login, kein E-Mail/Passwort). Umsetzung = Phase 7 Block 7 (D.7), wartet
  nur noch auf die `google-services.json` aus der Konsole (Play-Konto und
  AdMob hat der Nutzer bereits angelegt; Firebase-Projekt in Arbeit).
- Finaler **Marken-/Store-Namenscheck** Qubble/Thinkube (👤, offen)

**👤-Aufgaben (nur Nutzer kann sie; Anleitungen in `docs/`):**
- Apple-/Google-Developer-Konten, AdMob-Konto + echte Ad-Unit-IDs
  (`ad_config.dart`, Manifest, Info.plist), IAP-Produkte anlegen
  (`qubble_remove_ads`, `qubble_coins_s/m/l`, `qubble_piggy`,
  `qubble_starter`), Firebase-Config-Dateien, Datenschutz/Impressum hosten
  (Vorlagen in `docs/`), Screenshots, Signing-Key, Store-Uploads.
  iOS-Build braucht einen Mac.

**Nächste Code-Schritte (BEAUFTRAGT, Juli 2026):** `MASTERPLAN.md`
**Phase 7 — Release-Politur** abarbeiten (Blöcke 1–6 strikt der Reihe nach,
ein Block pro PR-Zyklus; verbindliche Specs in Anhang D). Vom Nutzer
ausdrücklich gewünscht: „komplett überprüfen, was wir grundlegend verbessern
können, damit das Spiel zum Release richtig gut wird."
- ~~Shop-Vorschau verbessern (Mini-Board-Preview für Themes/Skins)~~ ✅ PR #17
- `FEEDBACK.md` regelmäßig prüfen (Feedback-Issues des Nutzers)

## 9. Wichtige Dateien-Landkarte

- `MASTERPLAN.md` — Phasenplan (code-seitig KOMPLETT; nur 👤-Punkte offen)
  + verbindliche Specs (Anhang A/B/C)
- `CLAUDE.md` — Arbeitsregeln (Test-first für `lib/game/`, analyze+test grün,
  deutsche Nutzertexte, CC0-Assets, Ad-Regeln)
- `ANLEITUNG.md` — **die einzige Anleitung** für alle 👤-Schritte (Stand
  28.09.2026). Erste Anlaufstelle für „was ist noch zu tun".
- `docs/` — Nachschlagewerke, keine Anleitungen: STORE-LISTING (ASO-Texte
  DE/EN), DATA-SAFETY, BUILD-CI, NOTIFICATIONS, LOCAL-TESTING,
  DEV-ENVIRONMENT, WACHSTUM; `docs/archiv/PRODUCTION-ACCESS.md` (was Google
  im Antrag gesagt wurde)
- `FEEDBACK.md` / `leaderboard.json` — von Actions gepflegt
- `.github/workflows/` — ci, deploy-web, feedback, leaderboard
- `scripts/` — setup.sh, gen_music.py
- `assets/CREDITS.md` — alle Assets Eigenwerk/CC0 (Pflicht bei neuen Assets)

## 10. Zahlen zum Stand

- **245 Tests grün**, `flutter analyze` sauber (Stand: letzter Merge PR #17)
- Merged PRs dieser Session: #3 Rename+Deploy, #4 Playtest-Fixes/Features,
  #5 Admin+Partikel-Cap, #6 (Profile, später entfernt), #7 Belohnungsspur,
  #8 Feedback+Fade, #9 Name+Leaderboard+PWA-Update, #10 Freund-Feedback,
  #11 Menü-Partikel, #12 Level-Up-Sound+2 Themes, #13 Erfolge,
  #14 3 Skins, #15 Web-Restart+Live-Münzen+Musik
- Folge-Session (Juli 2026): #17 Mini-Board-Previews für Theme-/Skin-Shop
  (gemeinsames `MiniBoardPreview`-Widget, `test/widget/store_preview_test.dart`);
  Monetarisierungs-Rework „fair & werbearm" (Interstitials raus, Revive per
  Münzen, Sparschwein gratis, Unterstützer-Paket statt Werbefrei; Play-Konto +
  AdMob vom Nutzer angelegt, Firebase noch offen; geschlossener Test mit
  12 Testern/14 Tagen nötig — inzwischen erledigt)
- Flutter stable 3.44.x / Dart 3.12.x; Riverpod 2.x (immutable Snapshots)
