# Masterplan: „Qubble" — Block-Puzzle für App Store & Play Store

> Arbeitstitel: **Qubble** (finaler Name wird vor Launch per ASO-Recherche festgelegt)

---

## 1. Die Idee (und warum genau diese)

**Qubble ist ein Block-Puzzle im Stil von Block Blast! / Woodoku:**
Der Spieler zieht Blockformen (Tetromino-artige Teile) auf ein 8×8-Raster. Volle Reihen
und Spalten werden abgeräumt und geben Punkte. Das Spiel endet, wenn kein Teil mehr
passt. Endlos-Highscore + tägliche Challenge.

### Warum dieses Genre die richtige Wahl ist

| Kriterium | Bewertung |
|---|---|
| Marktnachweis | Block Blast! ist seit Jahren dauerhaft in den Top 5 der Free-Charts (iOS & Android), Woodoku/Blockudoku ebenso in den Top 100 — das Genre ist **bewiesen**, kein Experiment |
| Komplexität | Sehr gering: keine Physik, kein Multiplayer, kein Server nötig. Reine Logik + Animationen |
| Content-Kosten | Null laufender Content: Levels werden prozedural generiert, kein Level-Design-Team nötig |
| Grafik-Aufwand | Minimal: farbige Blöcke, Partikel-Effekte, ein Hintergrund. Kein Artist nötig |
| Monetarisierung | Genre hat nachweislich hohe Ad-Verträglichkeit (Interstitials zwischen Runden) + Rewarded Ads passen organisch rein (Revive, Booster) |
| Retention | Block-Puzzles haben die höchsten D30-Retention-Werte im Casual-Segment („nur noch eine Runde"-Effekt) |
| Rechtlich | Das Genre ist etabliert und frei — 1010!, Woodoku, Blockudoku, Block Blast koexistieren. Wichtig: eigene Grafiken, eigener Name, kein Kopieren von Assets |

### Ehrliche Einordnung

Kein Plan garantiert Erfolg — der Casual-Markt ist umkämpft. Aber diese Idee maximiert
die Wahrscheinlichkeit, weil sie **das nachweislich erfolgreichste Simple-Game-Genre**
mit **minimalen Kosten** und **null laufendem Content-Aufwand** kombiniert. Selbst ein
Mittelfeld-Ergebnis generiert bei diesem Genre passives Werbe-Einkommen. Der größte
Hebel ist nicht die Idee, sondern **Polish (Game Feel) + ASO + Retention-Tuning** —
genau dafür ist dieser Plan da.

### Unser Differenzierungs-Hook (nicht nur ein Klon)

1. **Daily Challenge mit Streak-System** — jeden Tag ein festes, für alle gleiches
   Puzzle (seed-basiert). Streaks treiben tägliche Wiederkehr (D1/D7-Retention).
2. **Combo-Fieber** — Mehrfach-Clears in Folge bauen ein „Fieber"-Meter auf:
   Bildschirm glüht, Punkte-Multiplikator, satte Effekte. Maximaler Dopamin-Loop.
3. **Lucky Block** — 1× pro Runde kann der Spieler per Rewarded Ad ein Wunsch-Teil
   ziehen. Organische, nicht nervige Ad-Integration.
4. **Zen-Polish** — beruhigende Farbwelt, haptisches Feedback, perfekte Animationen.
   Im Genre gewinnt, wer sich am besten *anfühlt*.

---

## 2. Monetarisierung (überarbeitet Juli 2026: „fair & werbearm")

**Bewusste Positionierung gegen den Genre-Standard:** Block Blast & Co.
verdienen fast alles über erzwungene Interstitials. Qubble macht das Gegenteil
— **keine erzwungene Werbung, nie**. Werbung ist immer ein freiwilliger Bonus.
Das kostet kurzfristig Werbe-Umsatz, ist aber unser Alleinstellungsmerkmal
(Reviews, Retention, Weiterempfehlung) und die explizite Produktentscheidung
des Eigentümers.

### Werbung (AdMob — NUR Rewarded, alle freiwillig)

| Platzierung | Wann | Regel |
|---|---|---|
| „Münzen verdoppeln" | Game-Over, wenn Münzen verdient | 1× pro Runde |
| „Lucky Block" (neue Teile) | Im Spiel | freiwillig |
| Streak-Reparatur | Alternative zu 150 Münzen | max. 1×/7 Tage |
| Sparschwein öffnen | einziger Weg, es zu leeren — voll oder nicht (Nutzer 16.11.2026; bis dahin voll = gratis) | freiwillig |
| Rätsel-Extra-Zug | Im Rätsel-Modus | 1× pro Level |
| Rätsel-Hinweis (seit 1.6.0, Entscheidung Nutzer 02.10.2026) | Im Rätsel-Modus, Knopf unter dem Zugzähler | beliebig oft; zeigt, wohin das aktuelle Teil gehört; kostet **keinen** Stern (Nutzer 02.10.2026, zuerst −1 Stern beschlossen, dann zurückgenommen); ohne möglichen Hinweis kein Video |
| Gratis-Bonus im Shop (seit 1.5.0, Entscheidung Nutzer 30.09.2026) | Shop, freiwillig | 3×/Tag je **500 Gold** und 3×/Tag je **6 💎** (seit 12.10.2026, Entscheidung Nutzer; vorher 100 / 3), getrennt gezählt; nicht im Web |

**Verboten:** Interstitials, Banner, „Video um weiterzuspielen". Revive kostet
Münzen (200), nie Werbung.

### Ist-Stand 05.09.2026 — Abgleich Plan gegen Code

Geprüft mit Fundstellen, nicht aus dem Gedächtnis. **Wo Plan und Code
auseinandergehen, gilt der Code** — diese Tabelle sagt, warum.

| Thema | Plan sagt | Code sagt | Bewertung |
|---|---|---|---|
| Booster-Preise | 50 / 75 / 150 (Z. 645-647) | 50 / 75 / 150 (`game_controller.dart:289-291`) | stimmt überein |
| Combo-Fenster | „Clears in **aufeinanderfolgenden Zügen**" (Z. 139) | 3 Züge (`scoring.dart`, `defaultComboWindowMoves`) | **Code folgt dem Plan.** Die 10-Sekunden-Uhr war die Abweichung, sie ist am 02.09. entfernt (`BALANCE.md` Nachtrag 3). Die Zeilen 755 und 764 unten beschreiben noch den alten Timer und sind damit **veraltet** |
| Tempo-Bonus | steht nicht im Plan | +30 % gedeckelt (`scoring.dart`, `defaultSpeedBonusMax`) | **Nachträgliche Entscheidung des Eigentümers** (03.09.), gemessen in `BALANCE.md` Nachtrag 4. Hier nachgetragen, damit der Plan nicht falsch bleibt |
| Diamant-Pakete | „geplant, tbd" (Z. 79 + Tabelle) | `qubble_diamonds_s/m/l`, 100/350/1000 💎 | **War nie gebaut.** Am 05.09. nachgeholt |
| XP pro Runde | `score / 100` (Z. 669) | `12 + score/100` (`leveling.dart:27`) | Sockel aus `BALANCE.md` Z. 348 — bewusst, Plan veraltet |
| Sparschwein | Kapazität 500, +500, max 3000 (Z. 694) | 200, +300, max 2000, 2 Münzen/Reihe (`piggy_bank.dart:20-23`) | **Weder Plan noch Empfehlung.** `BALANCE.md` Z. 347 riet zu „`coinsPerLine` 1→3 **oder** `baseCapacity` 500→200" — umgesetzt wurde beides halb. Sieht nach einer unbeabsichtigten Mischung aus |
| Neon-Theme | Diamanten „nur für die **edelsten Skins** (30 💎, 50 💎)" (Z. 76-77) | Theme für **250 💎** (`theme.dart:172`) | **Abweichung.** 250 💎 sind 25.000 Gold — das Fünffache des teuersten Diamant-Skins und das 31-fache des teuersten Gold-Themes (800). Sieht nach einem Gold-Preis aus, der auf Diamanten umgestellt wurde, ohne umgerechnet zu werden |

**Zwei davon waren offene Entscheidungen**, entschieden vom Nutzer am
02.10.2026: Das **Sparschwein bleibt** wie im Spiel (200 / +300 / max 2000,
2 Münzen pro Reihe), der Plan gilt hier nicht mehr. **Überholt am
12.10.2026 (Nutzer: „viel mehr und schneller", es muss neben 500 Gold pro
Shop-Video attraktiv bleiben):** 12 Münzen pro Reihe, Kapazität 800,
+400 je Öffnen, max 4000 (`piggy_bank.dart`, `BALANCE.md` Nachtrag 5). **Neon kostet 150 💎**
(statt 250), wie die animierten Skins; der Direktkauf `qubble_neon_theme`
(2,49 €) bleibt.

---

### Währungs-Trennung (Juli 2026)

**Sauber getrennt, damit nichts „zu billig" wirkt:**
- **Gold** = Spiel-Währung. Verdient durch Spielen; ausgegeben für Booster
  (Undo/Tausch/Bombe/Revive) und **Gold-Skins** (1.200–2.200 Gold — ein Skin
  ist ein echtes Ziel, nicht „2 Bomben").
- **Diamanten** 💎 = Premium-Kosmetik-Währung. Nur für die **edelsten Skins**
  (aktuell Relief 30 💎, Glow 50 💎). Diamanten gibt es über den
  **Gold→Diamant-Tausch** (100 Gold = 1 💎, bewusst langsam) — später auch
  per Diamant-Kauf (Echtgeld). ~~Nie gratis durchs Gameplay.~~ **Seit
  28.09.2026 (Entscheidung Nutzer): Quests zahlen für eine volle Runde einen
  Diamant-Bonus — 5 (Tag) / 20 (Woche) / 60 (Monat)**. **Seit 30.09.2026
  (Entscheidung Nutzer): Gratis-Bonus im Shop, 3 Videos am Tag je 3 💎**
  (seit 12.10.2026 je 6 💎)
  (freiwillig, nicht im Web), sonst weiterhin nie.
  Logik/Kurs: `lib/game/economy.dart`; Salden in `storage.diamonds`.

### In-App-Käufe

| Produkt | Preis | Typ |
|---|---|---|
| **Unterstützer-Paket** (Aurora-Theme + Kristall-Skin + 1.500 Münzen + ❤️-Abzeichen) | 4,99 € | Non-Consumable — ehrliches „Ich mag das Spiel"-Angebot |
| **Diamant-Pakete** `qubble_diamonds_s/m/l` (100 / 350 / 1000 💎) | 0,99 / 2,99 / 7,99 € | Consumable — Premium-Währung für Skins. **Gebaut am 05.09.2026**; Mengen gegen den vorhandenen Anker gesetzt (`qubble_neon_theme` verkauft 250 💎 für 2,49 €, also ~100 💎/€), nicht gegen den Gold-Tausch — der ist eine Grind-Senke, kein Kurs |
| Münzpaket S/M/L | 0,99 / 2,99 / 7,99 € | Consumable |
| Starter-Paket (einmalig, ab Runde 5, 48h) | 1,99 € | Consumable — 1200 Münzen + Wood-Theme (Anhang C.6) |
| Namensänderung (`qubble_rename`) | 1,49 € | Consumable — Name ist sonst fest (Bestenlisten-Identität) |
| Münzen kaufen: Revive, Undo, Teil-Tausch, Board-Bombe | — | Booster-Ökonomie |
| Themes/Skins | via Münzen | Kosmetik, treibt Münz-Nachfrage |

Das Sparschwein ist seit Juli 2026 **kein IAP mehr**, sondern eine Belohnung
(seit 16.11.2026 nur per Bonus-Video zu öffnen, voll oder nicht; Anhang C.5).

---

## 3. Technik-Stack (auf minimale Kosten optimiert)

| Baustein | Wahl | Begründung |
|---|---|---|
| Framework | **Flutter** (eine Codebase für iOS + Android) | Kostenlos, perfekt für Grid-basierte 2D-Games, kein Unity-Splash/Lizenz-Thema, hervorragend automatisiert testbar |
| Sprache | Dart | — |
| Werbung | `google_mobile_ads` (AdMob) | Kostenlos, Standard |
| IAP | `in_app_purchase` (offizielles Plugin) | Beide Stores mit einer API |
| Speicherung | `shared_preferences` (lokal) | **Kein Server = keine laufenden Kosten** |
| Analytics | Firebase Analytics + Crashlytics (Gratis-Tier) | Retention/Funnel messen, Abstürze sehen |
| Audio | `audioplayers` + haptisches Feedback | Game Feel |
| Sounds/Grafik | Eigene generierte Assets + CC0-Quellen (Kenney.nl, freesound.org) | 0 € |
| State | Riverpod oder simples ChangeNotifier | Klein halten |

### Fixkosten (einmalig/jährlich)

| Posten | Kosten |
|---|---|
| Apple Developer Program | 99 €/Jahr |
| Google Play Console | 25 € einmalig |
| Server/Backend | **0 €** (alles lokal + Firebase-Gratis-Tier) |
| Assets | **0 €** (CC0 + selbst generiert) |
| **Summe Jahr 1** | **~125 €** |

Optional später: ~50–200 € für Icon-Design/ASO-Screenshots (Fiverr), kleine UA-Tests.

---

## 4. Spieldesign im Detail

### Core Loop
1. 3 zufällige Teile erscheinen unten
2. Spieler zieht sie aufs 8×8-Board
3. Volle Reihen/Spalten poppen (Punkte, Partikel, Sound, Haptik)
4. Neue 3 Teile — bis nichts mehr passt
5. Game Over → Highscore → Revive-Angebot (Rewarded) → neue Runde (Interstitial)

### Scoring
- Platzieren: 1 Punkt pro Zelle
- Clear: 10 Punkte pro Zelle, ×2/×3/×4 bei Mehrfach-Reihen
- Combo (Clears in aufeinanderfolgenden Zügen): steigender Multiplikator + Fieber-Meter
- „All Clear" (Board leer): +300 Bonus

### Fairness-Tuning (der geheime Erfolgsfaktor)
Reines Zufalls-Spawning frustriert. Wie die Top-Titel nutzen wir **gewichtetes
Spawning**: Der Generator prüft, ob mindestens eine der 3 Figuren platzierbar ist,
und erhöht in Frühphasen einer Runde die Chance auf „gut passende" Teile. Spät in
der Runde wird es ehrlich-schwer. Dieses Tuning wird per Analytics iteriert
(Ziel: durchschnittliche Session ≥ 8 Minuten).

### Progression & Retention
- Tages-Challenge (seed-basiert, für alle gleich) + Streak-Kalender
- Bestenliste: Game Center / Google Play Games (kostenlos, kein eigener Server)
- Themes als Sammel-/Spar-Ziel
- Sanfte Missionen („Räume 20 Reihen ab") für Münzen

---

## 5. Phasenplan

**Legende:** Punkte ohne Markierung erledigt Claude selbstständig.
Punkte mit **👤 DU** kann nur der Mensch erledigen (Accounts, Zahlungen, Store-Konsolen) —
Claude bereitet dafür alles vor und schreibt Schritt-für-Schritt-Anleitungen.
Claude arbeitet die Phasen strikt der Reihe nach ab und überspringt 👤-Punkte,
bis der Mensch sie als erledigt markiert.

### Phase 0 — Projekt-Bootstrap (einmalig)
- [x] Setup-Skript `scripts/setup.sh` erstellen, das Flutter SDK (stable) in der
      Cloud-Umgebung installiert und `flutter pub get` ausführt
      (SessionStart-Hook-Registrierung: siehe `docs/DEV-ENVIRONMENT.md`, braucht
      einmalige Nutzer-Freigabe)
- [x] Flutter-Projekt anlegen (`flutter create`, Org-Platzhalter `com.thinkube`,
      Projektname `gridpop`), Verzeichnisstruktur aus `CLAUDE.md`, strikte Lints
- [x] CI-Workflow (GitHub Actions): `flutter analyze` + `flutter test` bei jedem Push
- [x] Finalen App-Namen und Bundle-ID/Org festlegen: App **Qubble**, Publisher
      **Thinkube**, Bundle-ID `com.thinkube.qubble` (👤 finalen Marken-/Store-Check vor Launch)

### Phase 1 — MVP (Woche 1–2)
- [x] Game-Engine (pure Dart): Board + Clear-Logik, Teile-Katalog, Generator, Scoring
- [x] Unit-Tests für die komplette Spiellogik (Board, Piece, Generator, Scoring, Daily, Session)
- [x] Drag & Drop (UI-Anbindung der Engine, mit Vorschau-Highlight)
- [x] Scoring-Anbindung + Game Over + Highscore (lokal, `shared_preferences`)
- [x] Basis-UI: Menü, Spiel, Game-Over-Screen (Riverpod)
- [x] Widget-Smoke-Tests (Navigation + Rendering) — insgesamt 56 Tests grün

**Hinweis:** „Weiterspielen" ist seit Phase 3 eine echte Rewarded-Ad (Revive).

### Phase 2 — Game Feel & Retention (Woche 3–4)
- [x] Haptik (`services/haptics.dart`, an Platzieren/Clear/Fieber/Game-Over gekoppelt)
- [x] Combo-Fieber sichtbar: Fieber-Glow ums Board, Combo-Puls-Animation, Fieber-Bar
- [x] Daily Challenge + Streak (`streak.dart`, seed-basiert, mit Münz-Belohnung) — getestet
- [x] Missionen (`missions.dart`, 5 Karriere-Missionen, Fortschritt persistiert) — getestet
- [x] Münz-Ökonomie: Belohnungen für Daily + Missionen, Münz-Anzeige, Persistenz
- [x] Missions-Screen + Home-Screen mit Münzen und Daily-Karte
- [x] Themes (Classic/Neon/Ocean/Wood) — swap-bares Farbsystem, per Münzen freischaltbar,
      Theme-Screen mit Vorschau; Board/Tray/Fieber ziehen die aktive Palette — getestet
- [x] Onboarding: 3 geführte Züge mit kurzen, an Aktionen gekoppelten Coach-Hinweisen
      (kein Text-Wand-Tutorial); nur beim allerersten Endless-Run — getestet
- [x] Partikel-Effekte beim Clearen (Partikel-Burst aus geräumten Zellen, Theme-Farbe)
- [x] Sounds: selbst synthetisierte WAV-SFX (place/clear/combo/fever/gameover),
      `audioplayers`-Backend an das `AudioService`-Interface angebunden; in Tests
      bleibt `SilentAudio` aktiv. Lizenz in `assets/CREDITS.md` (Eigenwerk)

**Phase 2 abgeschlossen.**

### Phase 3 — Monetarisierung & Stores (Woche 5–6)
- [x] Anleitung für alle 👤-Schritte geschrieben (seit 28.09.2026 die eine
      Datei `ANLEITUNG.md`; die früheren Einzel-Anleitungen sind gelöscht)
- [x] AdMob-Integration — Debug nutzt Test-IDs; getestet.
      *(Juli 2026 überarbeitet: Interstitials + `ad_gate.dart` komplett
      entfernt — nur noch freiwillige Rewarded-Videos, siehe Abschnitt 2)*
- [x] Rewarded-Flows („Lucky Block", Münzen verdoppeln, Streak-Reparatur,
      Sparschwein, Rätsel-Extra-Zug); Belohnung immer freiwillig + garantiert
      — getestet. *(Revive kostet seit Juli 2026 Münzen statt Video)*
- [x] UMP/DSGVO-Consent-Flow vor dem ersten Ad-Request (`GoogleAdService`)
- [x] IAP-Code (Unterstützer-Paket non-consumable + Münzpakete consumable),
      Restore, Shop-Screen, Delivery-Handler — getestet.
      *(Juli 2026: „Werbefrei" durch Unterstützer-Paket ersetzt — es gibt
      keine erzwungene Werbung mehr, die man entfernen müsste)*
- [x] Analytics-Funnel-Events (game_start, round_complete, reach_round_3,
      daily_played, rewarded_watched, interstitial_shown, purchase) an
      `Analytics`-Interface angebunden (`DebugAnalytics` aktiv)
- [x] Native Config: AdMob-App-ID (Test) in AndroidManifest + Info.plist,
      INTERNET-Permission
- [x] 👤 DU: Accounts anlegen — Google Play, AdMob, Firebase (Juli 2026).
      Apple Developer erst mit iOS (Phase 5)
- [x] 👤 DU: Echte Ad-Unit-IDs + App-IDs — **Android erledigt 22.07.2026**
      (App-ID im Manifest, Rewarded-Unit in `ad_config.dart`; iOS folgt beim
      App-Store-Gang)
- [x] 👤 DU: UMP-Einwilligungsmeldung (DSGVO) in AdMob anlegen (28.09.2026)
- [x] 👤 DU: sechs Rewarded-Blöcke, einer pro Bonus, Format „Mit Prämie"
      (28.09.2026; IDs in `ad_config.dart`, wirken ab Release 1.3.0)
- [x] 👤 DU: IAP-Produkte anlegen (IDs aus `iap.dart` / Anhang A.5) — **Play:
      alle zehn angelegt (28.09.2026)**; App Store folgt mit iOS
- [x] 👤 DU: Firebase-Config bereitgestellt → Firebase-Backend angebunden (22.07.2026;
      `google-services.json` kommt als CI-Secret, nie ins Repo)
- [x] Eigenes App-Icon (Android-Mipmaps + iOS-Set via `flutter_launcher_icons`)
- [x] ASO-Texte DE + EN (`docs/STORE-LISTING.md`: Titel, Keywords, Beschreibungen)
- [x] Datenschutzerklärung (`web/privacy.html`, gehostet über GitHub Pages)
- [x] Impressum (`web/impressum.html`) + In-App-Punkt (Einstellungen → Impressum)
- [x] Screenshots: sechs je Sprache in `store-assets/de` und `store-assets/en`,
      Untertitel in `store-assets/store-listing.csv`. Screenshot 1 am 31.08.
      neu aufgenommen (`ac36bfb`)
- [x] 👤 DU: Datenschutzerklärung + Impressum hosten, Play-Datensicherheit + COPPA ausfüllen
      (alle App-Inhalte-Formulare erledigt, Stand 17.09.2026)

### Phase 4 — Soft Launch (Woche 7–8)

**Strategie: Play Store zuerst** (Kosten: Google 25 € einmalig vs. Apple 99 €/Jahr).
iOS-/App-Store-Schritte kommen erst in Phase 5. Der Code läuft unverändert für beide.

- [x] Android-Signing-Config (liest `key.properties`, fällt ohne Keystore auf
      Debug-Keys zurück → baut immer), R8-Keep-Regeln bereit, Anzeigename „Qubble"
- [x] Release-/Build-Checkliste (damals `docs/RELEASE.md`, heute `ANLEITUNG.md`) inkl. Keystore,
      appbundle, Screenshots, Steuer-Vorbereitung, Soft-Launch-Schritte
- [x] 👤 DU: Signing-Key erzeugen, Bundle bauen (per CI), App in Play Console hochladen.
      Statt Soft Launch in 1–2 Märkten: **1.2.0 (Code 9) in der Produktion, alle
      Länder, 100 %** (Stand 28.09.2026)
- [ ] 👤 DU (erst bei Einnahmen): Gewerbe + Kleinunternehmer anmelden, Steuerdaten
      ins Google-Zahlungsprofil (`ANLEITUNG.md`, „Steuerdaten" — Hobby-Test vorab ok)
- [x] Screenshots: aus den echten Screens gerendert (`tool/generate_screenshots.dart`),
      mit Bildunterschriften versehen (`tool/caption_screenshots.py`), je 6 Motive
      auf Englisch und Deutsch in `store-assets/en/` bzw. `store-assets/de/`
- [ ] KPIs messen (siehe unten), Fairness-Tuning & Ad-Frequenz iterieren
- [ ] Crashfrei-Rate > 99,5 %

### Phase 5 — Global Launch & Growth (ab Woche 9)
- [ ] iOS-Build (`flutter build ipa`); 👤 DU: Upload via App Store Connect, Review einreichen
- [ ] 👤 DU: Beide Stores weltweit freischalten (Play: erledigt, 1.2.0 in allen
      Ländern; App Store offen)
- [ ] ASO-Iteration (Keywords, Screenshot-A/B im Play Store)
- [ ] Organik pushen: TikTok/Shorts mit „satisfying"-Clips (Combo-Fieber ist genau dafür gebaut)
- [ ] Erst wenn LTV > CPI messbar: kleine Paid-UA-Tests

### Phase 5a — Reichweite: mehr Downloads (Sept. 2026)

Übersicht, Belege und offene Fragen: **`docs/WACHSTUM.md`**.

- [x] App in sechsunddreißig weitere Sprachen übersetzt (af, az, bg, bs, ca, cs, da, es, et, fi, fil, fr, hr, hu, id, it, kk, lt, lv, mk, ms, nb, nl, pl, pt, ro, sk, sl, sq, sr, sv, sw, tr, uk, uz, vi);
      Layout-, Schrift- und Übersetzungs-Tests laufen über jede Sprache
- [x] Dritte Welle: Japanisch, Koreanisch, Thai, Chinesisch (vereinfacht +
      traditionell), Arabisch, Hebräisch und Urdu (RTL), Hindi, Marathi, Nepali, Bengalisch, Gujarati, Kannada, Malayalam, Punjabi, Tamil, Telugu und Griechisch; nur Android/iOS — der Web-Build lässt
      sie weg, weil Nunito diese Schriften nicht hat
- [x] Store-Texte je Sprache (`store-assets/listing/`), Screenshots und
      Feature-Grafik je Sprache (`store-assets/<sprache>/`)
- [x] In-App-Bewertung nach neuem Bestwert angeschlossen (war in 7b geplant,
      aber nur das 3-Sterne-Rätsel löste sie aus)
- [x] Link-Vorschau (Open Graph) für den geteilten Web-Link
- [x] Geteilter Daily-Link (`…/Qubble/?daily`) öffnet im Web direkt das
      heutige Daily statt der Startseite (schon gespielt → Startseite; laufendes
      Daily wird fortgesetzt, nicht neu gestartet). Nebenbei: der Web-Build
      fragte beim 2. Besuch nach Erinnerungen, die im Browser nie ankommen
      können — Frage und Schalter gibt es jetzt nur noch in der App
- [x] Gameplay-Video aus der echten App (`store-assets/video/`) — Asset für
      „Organik pushen" (Phase 5) und das Promo-Video des Store-Eintrags
- [ ] 👤 DU: Video auf YouTube hochladen, im Store-Eintrag verlinken, als
      Short/Reel posten (drei weitere Clips in anderen Themes liegen daneben
      in `store-assets/video/`)
- [x] 👤 DU: Release 1.3.0 hochladen, die neuen Sprachen im Store-Eintrag
      anlegen (28.09.2026)
- [x] **Namensfrage und eindeutige Namen (Entscheidung Nutzer 28.09.2026):**
      Die Bestenliste blieb leer, weil der einzige Weg hinein ein kleiner
      Namens-Knopf auf der Startseite war. Jetzt fragt das Game-Over der
      ersten Runde nach einem Namen (überspringbar — Store-Text und
      Datensicherheit versprechen „optional“), bei „Später“ noch genau einmal
      beim nächsten Bestwert (`lib/game/name_prompt.dart`). Jeder Name ist nur
      einmal vergebbar, Groß-/Kleinschreibung zählt („Max“ ≠ „max“), Leerzeichen
      werden normalisiert: Reservierung `names/{name}` in Firestore, nur
      anlegen, nie ändern; die Bestenliste nimmt nur Einträge unter einem
      gehaltenen Namen an (`firebase/firestore.rules`). Ein vor 1.4.0 gewählter
      Name, den inzwischen jemand anderes hält, wird fallen gelassen und
      kostenlos neu erfragt — getestet
- [x] **Shop neu, Designs, Sparschwein (Wünsche Nutzer 28.09.2026):**
      Der Shop war unsortiert, fast alle Produkte hatten dasselbe Symbol, und
      Play hängt jedem Produktnamen „(Qubble – Block Puzzle)“ an. Jetzt:
      Guthaben → Angebot des Tages → animierte Skins → neue Designs →
      Diamanten (+ Gold-Tausch) → Münzen → Pakete; jedes Produkt mit eigenem
      Icon (`assets/product_icons/`) und eigenem Namen aus der l10n. Neu im
      Katalog: Themes Bonbon/Vulkan/Gletscher + Skins Pixel/Marmor/Gelee für je
      80 💎, alle immer kaufbar; eins davon ist täglich das Angebot des Tages
      (−25 % = 60 💎, Countdown; `lib/game/design_offer.dart`). Drei animierte
      Shop-Skins Flüssig/Sprudel/Plasma für je 150 💎 — die 8 Erfolgs-Skins
      bleiben unverkäuflich. Themes und Skins sind ein Bildschirm „Designs“ mit
      großer Live-Vorschau: der Hintergrund zeigt das gewählte Setup, ein
      gesperrtes Design wird vor dem Kauf probeweise gezeigt. Der Shop-Knopf
      sitzt jetzt unten im Menü (statt Symbol oben). Sparschwein leuchtet mit
      Inhalt (heller je voller) und blinkt voll, bis es einmal angetippt wurde
- [x] **Quests statt Missionen (Entscheidung Nutzer 28.09.2026):** 3 tägliche,
      5 wöchentliche, 5 monatliche Quests mit Münzen je Quest und Diamant-Bonus
      für eine volle Runde (5 / 20 / 60 💎), Countdown bis zu den nächsten
      (Mitternacht / Montag / Monatserster, Ortszeit). Gezogen per Seed aus
      dem Zeitraum — alle Spieler haben dieselben, ein Neustart würfelt nicht
      neu; Woche und Monat verlangen immer „an verschiedenen Tagen spielen“.
      Keine Quest verlangt ein Video. Münzen wie früher die Missionen am
      Event-Wochenende doppelt (`lib/game/quests.dart`, Ziele gegen BALANCE.md
      gesetzt). Ein Bildschirm „Quests“ mit Reitern Quests | Erfolge, jeder
      Erfolg mit Fortschrittsbalken; der Knopf „Missionen“ im Menü heißt jetzt
      „Quests“. Die alten Karriere-Missionen sind entfernt (Ersetzen, nicht
      daneben — Entscheidung Nutzer)
- [x] 👤 DU: Firestore-Regeln für eindeutige Namen veröffentlicht (29.09.2026),
      PR #59 gemergt
- [x] **Rätsel-Bestenliste (Wunsch Nutzer 29.09.2026):** eigene Rangliste nach
      **Sternen gesamt** (beste Sterne je gelöstem Level, summiert —
      Entscheidung Nutzer), eigene Firestore-Sammlung `puzzleLeaderboard` mit
      denselben Regeln wie die Punkte-Liste (eigenes Dokument, gehaltener
      Name, nie sinkend, löschbar). Hochgeladen still nach jedem Rätsel mit
      mehr Sternen und beim Öffnen der Bestenliste; Reiter „Bestwert |
      Rätsel-Sterne“; „Eintrag löschen“ löscht beide — getestet
- [x] **Fehler behoben (29.09.2026):** Endete eine Runde durch Drehen (letzte
      Drehung, danach passte nichts) oder durch den Teile-Tausch, wurde sie nie
      abgerechnet — keine Daily-Serie, keine Münzen, keine Quests. Aufgefallen,
      weil die Daily vom 29.09. im Test genau so endet
      (`test/ui/rotation_game_over_test.dart`)
- [x] 👤 DU: Regeln mit der Rätsel-Ergänzung veröffentlicht, PR #60 gemergt
      (29.09.2026)
- [x] **Namen mit Umlauten und Akzenten (Entscheidung Nutzer 29.09.2026):**
      Bisher nur A–Z, 0–9, Leerzeichen, _ und -; ä/ß/é/ñ, Türkisch,
      Polnisch, Vietnamesisch usw. wurden abgelehnt. Jetzt alle lateinischen
      Buchstaben mit Akzenten, die Nunito zeichnet (Web ohne Ersatzschrift).
      Andere Schriften bleiben draußen: der Schimpfwort-Filter kann sie nicht
      lesen, und gleich aussehende Buchstaben (kyrillisches „а“) würden „Max“
      doppelt zulassen. Der Filter faltet Akzente vorher weg („nïgger“ wird
      erkannt). Regeln im Emulator geprüft (`firebase/rules-test/`)
- [x] 👤 DU: Regeln mit den Akzent-Namen veröffentlicht, PR #61 gemergt
      (30.09.2026); Bundle 1.4.0 (Code 11) neu gebaut, CI-Lauf #32
- [x] Entschieden (Nutzer 02.10.2026): kein eigenes Release 1.4.0, alles
      kommt in einem Bundle mit 1.5.0; „Was ist neu" 1.5.0 nennt beides
- [x] **Konkurrenz-Absatz gestrichen (Entscheidung Nutzer 29.09.2026):**
      „Love Woodoku, Block Blast …“ ist aus der EN/DE-Beschreibung raus (in
      den übrigen Sprachen stand er nie); `test/store_claims_test.dart` hält
      fremde Spieltitel aus allen Store-Texten. Web-Version: keine Priorität,
      also kein „App holen“-Hinweis
- [x] 👤 DU: EN/DE-Beschreibung im Store-Eintrag ersetzt (02.10.2026)
- [x] **Daily Challenge mit Ziel (Entscheidung Nutzer 29.09.2026: „Was ist
      die Challenge? Was bringt das?“ — alle vier Vorschläge gewählt):**
      Tagesziel mit 1–3 Sternen bei 1.500 / 3.000 / 5.000 Punkten, je Stern
      25 Münzen, mit der Daily-Belohnung ausgezahlt und mit ihr verdoppelbar
      (`lib/game/daily_rewards.dart`, gegen BALANCE.md gesetzt).
      Serien-Truhen: Diamanten an Serientag 3 / 7 / 14 / 30 (5 / 15 / 30 /
      60 💎), danach alle 30 Tage. Tages-Bestenliste: die gezählte (erste)
      Runde des Tages geht nach `dailyLeaderboard/{Tag}/entries/{uid}`, nur
      anlegen, nie ändern; nach der Runde „Platz X von Y heute“, dritter
      Reiter in der Bestenliste, Knopf auf dem Daily-Bildschirm. Ohne Namen
      wartet der Eintrag, bis einer gewählt ist. „Eintrag löschen“ löscht die
      Tages-Einträge mit. Der Daily-Bildschirm erklärt oben, was die Daily ist
      und was sie bringt; die Daily-Karte der Startseite zeigt die Sterne des
      Tages; der Teilen-Text trägt Sterne (★★☆) und Platz und führt seit
      der Entscheidung vom 30.09. zum Play-Store-Eintrag statt zur Web-Version.
      Erinnerung (19:00) und Serien-Warnung (21:30) nennen an einem Tag, dessen
      Daily eine Truhe öffnet, die Diamanten („Spiel heute die Daily und öffne
      deine Serien-Truhe: 15 💎“; Entscheidung 30.09.). Regeln und die
      REST-Anfragen der App im Emulator geprüft; Version 1.5.0+12
- [x] **Halloween-Event (Entscheidung Nutzer 30.09.2026):** Im Oktober
      (Ortszeit, jedes Jahr) Kürbis-Theme (80 💎) und animierter
      Gespenster-Skin (150 💎, schwebende Gespenster mit blinzelnden Augen)
      — die Preise wie bei den übrigen Diamant-Designs. Nur im Oktober
      kaufbar (`lib/game/seasonal.dart`, in beiden Controllern geprüft),
      gekaufte bleiben das ganze Jahr nutzbar; außerhalb „Wieder im Oktober“.
      Shop-Abschnitt ganz oben und Banner auf der Startseite im Oktober.
      Keine Werbung, kein Echtgeld — getestet
- [x] **Gratis-Bonus, Zubehör, Explosionen (Entscheidungen Nutzer
      30.09.2026):** Im Shop freiwillige Belohnungsvideos, 3× am Tag je 100
      Gold und getrennt 3× am Tag je 3 💎 (`lib/game/free_rewards.dart`; im
      Web ausgeblendet und gesperrt, dort gibt es keine echten Videos; eigene
      AdMob-Blöcke stehen noch aus, bis dahin der geteilte). Zubehör für die
      Blöcke, passend zu jedem Skin: Spinnennetz, Schneehaube, Krone,
      Blümchen, Funkeln, Tautropfen, je 60 💎, sitzt auf etwa 2 von 5
      Blöcken (`lib/game/accessory.dart`). Explosionen beim Räumen:
      Konfetti, Feuer, Pixel, Sterne, Seifenblasen, je 100 💎, die bisherige
      bleibt gratis (`lib/game/burst_style.dart`). Beides als Reiter im
      Designs-Bildschirm mit Vorschau, gekauft bleibt es bei einem
      Fortschritts-Reset — getestet
- [x] 👤 DU: Regeln mit der Tages-Bestenliste veröffentlicht (02.10.2026,
      live geprüft)
- [x] 👤 DU: AdMob-Blöcke Gratis-Gold/Gratis-Diamanten angelegt
      (02.10.2026), IDs in `lib/monetization/ad_config.dart`; PR #62 gemergt
- [x] 👤 DU: Release 1.5.0 hochgeladen (02.10.2026)
- [x] 👤 DU: Halloween-Event als „Promotional content" eingereicht
      (02.10.2026; Bilder, Lottie-Animation, Texte in 60 Sprachen in
      `store-assets/event-halloween/`)
- [x] **Entscheidungen Nutzer 02.10.2026:** Teilen auch nach neuem Bestwert
      (gebaut: Knopf am Rundenende, Link mit `utm_medium=best_share`);
      Google-Ads-Kampagne erst, wenn messbar; Store-Experimente später, bei
      mehr Besuchern; Münzpakete behalten und drei Monate messen; keine
      Tablet-Screenshots vorerst; Play Games Services jetzt einbauen
- [x] Release 1.5.1 (Code 13) vorbereitet (02.10.2026): Werbe-Fix — jeder
      Bonus lädt seinen eigenen AdMob-Block rechtzeitig (Rundenstart, nach der
      Einwilligung), Videos älter als 55 min werden ersetzt; Teilen nach
      Bestwert; Neon 150 💎. Play Games im Build aus (`play_games.xml`),
      Datensicherheit unverändert
- [x] Release 1.5.2 (Code 14) vorbereitet (26.10.2026): Coach-Hinweis bricht
      bei großer Systemschrift um, statt abgeschnitten zu werden (CI wurde am
      26.10. ohne Codeänderung rot: die Daily-Teile hängen vom Datum ab, der
      Test nutzt jetzt ein festes Datum); enthält alles aus 1.5.1
- [x] Rechtliche Prüfung (28.10.2026, `audit/09-recht.md`): Impressum und
      Datenschutzerklärung mit Namen (26.10.), Datenschutzerklärung nach
      Art. 13 DSGVO neu (Deutsch + Englisch), DSA-Kontaktstelle im Impressum
- [x] Release 1.5.3 (Code 15) vorbereitet (28.10.2026): Statistiken und
      Absturzberichte nur mit Einwilligung, Werbesignale an Firebase
      korrigiert, AdMob erst nach der Einwilligungsabfrage, Shop-Hinweis zu
      wiederherstellbaren Käufen, „Beliebt" entfernt, Lizenzseite; enthält
      alles aus 1.5.1 und 1.5.2
- [x] Release-Build 1.5.3 (Code 15): Lauf #38, geprüft (28.10.2026)
- [ ] 👤 DU: Release 1.5.3 hochladen (`ANLEITUNG.md` Schritt 1; ersetzt 1.5.2)
- [ ] 👤 DU: Händlerstatus (DSA) prüfen (`ANLEITUNG.md` Schritt 6)
- [x] 👤 DU: Produktkatalog von der Console-KI prüfen lassen (28.10.2026)
- [ ] 👤 DU: Produktkatalog korrigieren lassen: Planpreise brutto (Entscheidung
      28.10.), englische Diamant-Texte, Preisstaffel je Land (`ANLEITUNG.md`
      Schritt 7)
- [ ] Play Games Services: Erfolge und Bestenliste auch im Play-Games-Profil
      — App-Seite fertig (02.10.): SDK v2 (`QubbleApplication`), Plugin
      `games_services`, `PlayGamesSync` meldet die 17 App-Erfolge, jede
      Endlos-Runde (Bestenliste „Best score") und die Daily-Serie („Daily
      streak"); Icons `store-assets/play-games/`. Erfolge als Import-Zip
      (`tool/play_games_import.py`; 8 inkrementell mit
      Fortschrittsbalken, `kPlayGamesIncremental`). Android-Build #34 grün.
      Erster Import mit 59 Sprachen scheiterte („Sprache nicht
      unterstützt"); Entscheidung Nutzer 02.10.: erst nur 12 verbreitete
      Sprachen (`IMPORT_LOCALES`). Bei zwei Bestenlisten bleiben (keine
      Play-Games-Bestenliste für Rätsel-Sterne).
      👤 DU importierst Erfolge, legst die Bestenlisten an
      (`ANLEITUNG.md` Schritt 2) und schickst das XML, dann trage ich die IDs
      in `kPlayGamesIds` ein
- [x] Rätsel-Hinweis per Bonus-Video (Wunsch Nutzer 02.10.2026; beliebig
      oft, kostet keinen Stern): Knopf unter dem Zugzähler, das Brett zeigt
      golden umrandet, wohin das aktuelle Teil gehört. `PuzzleHint` nutzt die
      Lösung des Generators und bleibt richtig, wenn der Spieler gleich
      geformte Teile vertauscht; sonst begrenzte Suche. Ohne möglichen
      Hinweis kein Video, sondern „Neu starten". Eigene Platzierung
      `puzzle_hint`; bis der AdMob-Block existiert, läuft sie über den
      Ersatzblock — getestet
- [ ] 👤 DU: AdMob-Block `Qubble – Rätsel-Hinweis` anlegen und ID schicken
      (`ANLEITUNG.md` Schritt 8)
- [x] **Store-Bilder mit Design-Fokus** (Auftrag Nutzer 02.10.2026: „Es muss
      im Fokus stehen, dass es so viele Designmöglichkeiten gibt"): 8 statt 6
      Screenshots in allen 57 Sprachen — Mosaik aus neun Looks mit Zahlen,
      Clear in Candy/Jelly/Konfetti, Skins, Themes, Zubehör, dann Daily,
      Rätsel, Keine Zwangswerbung. Zahlen und Namen aus Katalog und
      App-Übersetzungen (`designs.json`), nie eingetippt; Feature-Grafik mit
      drei echten Boards statt App-Symbol (`docs/STORE-SCREENSHOTS.md` §0)
- [x] Die Store-Bilder vom 02.10. wurden nie hochgeladen (der Branch blieb
      ungemergt); sie gehen im Store-Relaunch vom November auf (Phase 9)

- [x] **Wünsche Nutzer 12.10.2026 (Branch `claude/happy-gates-y3iozm`):**
  - [x] Bestenliste: nur noch die Top 10, darunter fest der eigene Platz mit
        Punkten (Zähl-Abfrage). Daily- und Rätsel-Rangliste ausgeblendet,
        solange kaum jemand teilnimmt (`kShownLeaderboards`); die Einträge
        laden weiter hoch, ein Reiter ist mit einer Zeile wieder da
  - [x] Gratis-Bonus 500 Gold / 6 💎 pro Video; Sparschwein 12 Münzen/Reihe,
        800 / +400 / max 4000 (`BALANCE.md` Nachtrag 5)
  - [x] Theme, Skin und Zubehör überall zusammen: Rätsel-Modus zeichnete
        weder Skin noch Zubehör, Design-/Shop-Karten ohne Zubehör; Spinnennetz
        und Funkeln mit dunklem Rand, damit sie auf hellen Skins sichtbar sind
  - [x] Shop: Tipp auf ein Design öffnet eine große, animierte Vorschau mit
        Kaufknopf; jeder Kauf geht über diese Vorschau
  - [x] Quests-Knopf: kleines wippendes „!" bei neuen Tages-Quests, frisch
        erledigten Quests und abholbaren Erfolgs-Stufen
  - [x] Musik startet mit der App (Browser: beim ersten Tippen), pausiert für
        ein Bonus-Video und kommt danach wieder (`MusicAwareAds`); das leise
        Rauschen kam von der 8-kHz-Datei (Spiegelfrequenzen beim Hochrechnen),
        jetzt 24 kHz
  - [x] Erfolge in 5 Stufen je Kategorie (8 × 5): Stufe 1–4 je 100 Münzen
        per Tipp, Stufe 5 der animierte Skin; sortiert nach „am nächsten an
        der Belohnung", Abholbares oben, Fertiges unten. Bestwert-Ziel 100.000
        statt 25.000, Rätsel 100 statt 10. Die 17 alten Erfolge bleiben nur
        für den Play-Games-Import (zahlen nichts mehr)
  - [x] Neue Design-Kategorie **Reihen-Effekte**: die geräumte Reihe löst
        sich auf den Blöcken auf — Laser, Flammen, Frost, Blitz je 100 💎,
        „Klassisch" gratis (`lib/game/clear_effect.dart`); kombinierbar mit
        Explosionen
  - [x] Haustiere als Konzept für ein großes Update: Phase 8 unten,
        ausgearbeitet am 13.10. in `docs/HAUSTIERE.md`
  - [ ] 👤 DU: auf dem Gerät prüfen — Musik nach einem Bonus-Video, kein
        Rauschen mehr, Reihen-Effekte, Vorschau im Shop

### Phase 6 — Tiefe & Profit: „Warum ich morgen wiederkomme" (parallel zu Soft Launch startbar)

Alles hier ist **offline-fähig** (keine Server-Regel bleibt) und pure-Dart-testbar.
Verbindliche Zahlen/Specs: **Anhang C**. Reihenfolge = Priorität (Impact ÷ Aufwand).

**Tier 1 — Retention-Kern (zuerst bauen)**
- [x] Booster im Spiel: Undo (50), Teil-Tausch (75), Board-Bombe (150) als
      Münz-Senken (C.1) — Engine (`undo()`/`bombAt()` mit Memento) + Booster-Leiste
      + Bomben-Ziel-Modus, getestet
- [x] Lokale Benachrichtigungen ohne Server (`flutter_local_notifications`):
      Daily-Reminder 19:00 + Streak-Warnung 21:30 + Comeback (72h) + Comeback-
      Geschenk; Opt-in beim 2. Start, Settings-Schalter (C.2). Planungs-Logik
      pure + getestet; native Zustellung auf Gerät verifizieren (`docs/NOTIFICATIONS.md`)
- [x] Streak-Schutz: 1 verpasster Tag heilbar (150 Münzen oder Rewarded Ad),
      max. 1×/7 Tage (C.2) — pure Logik + Home-Banner, getestet
- [x] „Münzen verdoppeln"-Rewarded auf dem Game-Over-Screen (C.7) — einmal pro
      Runde, getestet
- [x] Juice-Pass II: schwebende Score-Popups am Clear-Ort, Screen-Shake bei
      3+ Linien, All-Clear-Banner „BLITZBLANK!", Combo-Sound-Pitch-Eskalation (C.8)
      (Squash-Animation beim Landen bewusst weggelassen — Pulsen bei jedem Zug
      wirkt schnell nervig; die vier Effekte oben liefern den „Juice")

**Tier 2 — Progression-Meta (macht aus Runden eine Reise)**
- [x] Spieler-Level (XP): Score/100 +50 fürs Daily, Kurve 100+50·n, Münz-Belohnung
      pro Level, Home-Badge mit XP-Balken, Level-Up-Feier im Game-Over (C.3) — getestet
- [x] Rätsel-Modus: seed-generierte, Solver-validierte Level, 3-Sterne-Wertung,
      Level-Auswahl mit Fortschritt, Münz-Belohnung (10/Level, +25 alle 10),
      „Extra-Zug"-Rewarded, Bitboard-Solver erkennt Sackgassen (C.4) — getestet
- [x] Statistik-Screen: Bestwert, Level, Runden, Ø-Score, größte Combo, Gesamt-
      Linien/-Teile, Rätsel gelöst/Sterne, Münzen (Lifetime-Stats getestet)
- [ ] Achievements + Bestenlisten via Google Play Games Services (kostenlos,
      kein Server); 👤 DU: in Play Console anlegen (C.9)
- [x] **Achievement-Belohnungen (Entscheidung Nutzer 28.09.2026):** Die
      höchste Stufe jeder der 8 Kategorien schaltet einen **animierten
      Block-Skin** frei (Puls, Schimmer, Welle, Glut, Prisma, Sternenstaub,
      Lauflicht, Kreise); die Stufen darunter zahlen Münzen (50–200, zusammen
      1025). Achievement-Skins sind nie käuflich. Bestandsspieler bekommen
      ihre offenen Belohnungen einmalig beim Start nachgezahlt; „Weniger
      Effekte" zeigt die Skins als Standbild — getestet

**Tier 3 — Monetarisierungs-Vertiefung (erst nach Retention-Daten)**
- [x] Sparschwein: füllt sich (+1/Reihe) beim Spielen, Kapazität wächst pro
      Öffnung (max 3000), Home-Chip mit Füll-Hinweis ab 80 % (C.5) — getestet.
      **Korrigiert 02.09.:** Hier stand „Öffnen per IAP `qubble_piggy`". Das
      widersprach `CLAUDE.md` („Das Sparschwein ist eine Belohnung … KEIN
      Kaufprodukt") und Anhang C dieser Datei, wo `qubble_piggy` als gestrichen
      geführt wird. Der Code war immer richtig — volle Kasse schüttet gratis
      aus, vorzeitig öffnen geht optional per Bonus-Video —, aber eine Zeile,
      die eine spätere Session zum Bau eines verbotenen Produkts anleitet,
      gehört nicht stehen gelassen. Abgesichert in
      `test/widget/monetization_states_test.dart`
- [x] Wochenend-Event: Sa/So verdoppelt Missions- + Daily-Münzen (uhrbasiert,
      offline), Home-Banner (C.7) — getestet
- [x] Starter-Paket: einmaliges Angebot ab Runde 5, echtes 48-h-Fenster (kein
      Fake-Reset), 1200 Münzen + Wood-Theme für 1,99 € (`qubble_starter`),
      Game-Over-Karte (C.6) — getestet
- [x] Block-Skins (Classic/Verlauf/Glanz/Kontur), per Münzen freischaltbar,
      Skins-Screen mit Vorschau; Board + Tray rendern den aktiven Skin — getestet

**Phase 6 code-seitig abgeschlossen.** Offen nur noch 👤-Punkte:
Play-Games-Bestenlisten/Achievements, echte AdMob-/IAP-IDs, Firebase-Backend.

**Bewusst NICHT geplant** (Begründung festhalten, um Feature-Creep zu vermeiden):
Energie-System (killt die „entspannt"-Positionierung), Multiplayer/Clans
(bräuchte Server), Season Pass (zu früh — erst ab stabiler D30-Basis), Lootboxen
(Review-/Rechtsrisiko).

### Phase 7b — Closed-Test-Feedback (August 2026) ✅ erledigt

Rückmeldung aus dem geschlossenen Play-Test (Testbericht + In-App-Feedback).
Details und die Antworten für den Produktionszugriff: `docs/archiv/PRODUCTION-ACCESS.md`.

- [x] **Bewertungsfunktion**: „App bewerten" in den Einstellungen + Play
      In-App-Review nach positiven Momenten (neuer Bestwert, 3-Sterne-Rätsel),
      mit Häufigkeitsregeln in `lib/game/review_prompt.dart`
- [x] **ASO**: Vollbeschreibung neu geschrieben (~2,5× länger, Suchbegriffe
      eingearbeitet), Kurzbeschreibung keyword-tragend, falsche
      „Werbung entfernen"-Angabe entfernt
- [x] **Screenshots**: 6 Motive je Sprache mit Überschrift + erklärender Zeile,
      verschiedene Themes, alle Modi abgedeckt
- [x] **Bugfix aus dem Test**: Wochenend-Banner lief auf schmalen Displays über
      (Regressionstest lief nur an Wochenenden — jetzt dauerhaft grün)
- [x] Store-Preis statt hartkodierter „1,99 €" im Starter-Angebot
- [x] 👤 DU: neuen Build in den geschlossenen Test hochladen, Store-Eintrag auf
      EN+DE umstellen, dann Produktionszugriff beantragen — erteilt (Stand
      17.09.2026; Antworten in `docs/archiv/PRODUCTION-ACCESS.md`)

### Phase 7 — Release-Politur (geplant Juli 2026; für autonome Sessions)

Ziel: Das Spiel zum Release **richtig gut** machen (Nutzer-Auftrag). Jeder
Punkt ist eigenständig und ohne Nutzer-Input umsetzbar (offline, testbar);
verbindliche Detail-Specs stehen in **Anhang D**. Reihenfolge = Priorität —
Sessions arbeiten Blöcke strikt von oben nach unten ab, ein Block pro
PR-Zyklus (Commit → PR → Merge, wie etabliert). Vor jedem Commit:
`flutter analyze` + `flutter test` grün; neue Logik test-first.

**Block 0 — Release-Härtung ✅ (Juli 2026 erledigt)**
- [x] Admin-Modus (7-Tap, Münz-Cheats) debug-only: `kDebugMode`-Riegel im
      Settings-Screen + hartes No-op von `setCoinsForTest` im Release-Build
- [x] Öffentliche Web-PWA: `LockedIap` statt `FakeIap` — keine Produkte,
      keine Gratis-Lieferung (Bestenlisten-Fairness); Shop erklärt
      „Käufe nur in der App". Debug-Web behält `FakeIap` fürs Entwickeln
- [x] Release-Countdown-Tabelle (Code- + 👤-Spur verzahnt), damals in `docs/RELEASE.md`

**Block 1 — Onboarding & erste Runde (D.1)** ✅ erledigt
- [x] Kontextuelle Coach-Hints: einmalige Hinweise beim ersten Combo
      (Countdown erklären), ersten Fieber, erster Rotation (Ladungen) und
      beim ersten leistbaren Booster — je einmal pro Gerät, persistiert
- [x] „Wie spielt man?"-Screen: `lib/ui/screens/how_to_play_screen.dart`,
      erreichbar über Einstellungen (`settings_screen.dart:202`) UND das
      ?-Icon auf dem Home-Screen (`home_screen.dart:450`)
- [x] Sanfte erste Runde: `GameController.firstRunEarlyPhaseMoves = 20` für
      `lifetimeStats.games == 0`, sonst `PieceGenerator.defaultEarlyPhaseMoves`
      (10); Daily bleibt immer Standard — `test/ui/phase7_onboarding_test.dart`

**Block 2 — Lokalisierung (D.2)** ✅ erledigt (Aug 2026)
> Richtung gedreht: **Englisch ist die Quellsprache**, Deutsch die Übersetzung —
> Englisch erreicht den weitaus größeren Teil des Play Store.
- [x] `flutter_localizations` + `l10n.yaml`, `app_en.arb` als Template,
      ALLE Nutzer-Strings extrahiert (Klasse `L10n`)
- [x] `app_de.arb` als vollständige Übersetzung; `test/l10n/translations_test.dart`
      erzwingt Vollständigkeit, gleiche Platzhalter, keine leeren Einträge
- [x] `lib/game/` bleibt textfrei: Achievements/Missionen/Coach-Hints/Namensfilter
      tragen IDs bzw. Enums, Übersetzung in `lib/ui/l10n_maps.dart`
- [x] Sprachwahl in den Einstellungen (System/English/Deutsch), persistiert;
      Fallback auf Englisch für jede Gerätesprache ohne Übersetzung
      (`lib/ui/locale.dart`, Regionalvarianten wie `de_AT` matchen)

**Block 3 — Daily-Challenge-Politur (D.3)**
- [x] Gespielte Daily-Tage persistieren (`dailyDatesPlayed`, auf 70 Tage
      gekappt — die neuesten, damit ein Rückkehrer nicht die Häkchen dieses
      Monats an den letzten Frühling verliert) und Daily-Bereich zum eigenen
      Screen ausbauen: `lib/ui/screens/daily_screen.dart` mit Monatskalender,
      Streak und Daily-Bestwert. Kalendergitter und Historien-Kappung sind pure
      Logik in `DailyChallenge.monthCells` / `recordPlayed`. Der Bestwert zählt
      nur den **gewerteten** Versuch — sonst wäre er „bestes Ergebnis aus
      beliebig vielen Wiederholungen" statt einer zwischen Spielern
      vergleichbaren Zahl. Dabei zwei echte Fehler gefunden und behoben: der
      Countdown stand im `else` der Streak-Anzeige (also unsichtbar für genau
      die Spieler, für die er gebaut war), und `_streak` startete bei 0 und
      wurde erst beim Start eines Dailys gefüllt — die Serie war auf dem
      Home-Screen nie zu sehen.
- [x] Teilen-Button am Daily-Game-Over: Emoji-Ergebnis-Text (D.3.2) via
      `share_plus` — viraler Loop ohne Server. Nur im Daily, weil nur dort alle
      dasselbe Brett hatten und ein Ergebnis vergleichbar ist. Geteilt wird das
      Endbrett als Emoji-Gitter (`DailyShare.grid`, pur, sprachfrei), damit
      keine erfundenen Punkte-Schwellen nötig sind; der Link zeigt auf den
      Web-Build, nicht auf den Play-Eintrag — ein Teilen-Text muss irgendwohin
      führen, das erreichbar ist. Der Sharer hängt hinter `sharerProvider`, so
      dass der Test nie den Plattformkanal berührt. R8-Risiko geprüft
      (`audit/08-r8-risiko.md`, Nachtrag): keine eigene Keep-Regel nötig, beide
      Android-Komponenten sind über `android:name` deklariert.
- [x] Home: Countdown „Nächstes Daily in 7h 12m", sobald das heutige Daily
      gespielt ist. Vorher stand dort „Heute noch offen" — eine Einladung zu
      einer Runde, deren Ergebnis nicht mehr zählt. Logik pure in
      `DailyChallenge.playedToday` / `untilNextDaily` (aus dem Kalenderdatum
      gerechnet, nicht +24 h, damit ein Tag mit Zeitumstellung sauber endet),
      Tests in `test/game/daily_test.dart` und
      `test/widget/daily_countdown_test.dart`.

**Die beiden übrigen Punkte bleiben zurückgestellt** (nicht vergessen): Der
Monats-Kalender wäre ein weiterer Screen, und der Teilen-Knopf bräuchte
`share_plus` — eine neue Abhängigkeit. Beides während laufender Wiederzulassung
zusätzliche Fläche, ohne dass der Nutzen belegt wäre. `AUDIT.md` führt
Feature-Breite ausdrücklich unter „bewusst nicht tun".

**Block 4 — Ökonomie- & Fairness-Absicherung (D.4)** ✅ erledigt
- [x] Ökonomie-Simulationstest: `test/game/economy_corridor_test.dart`, Bot
      „erster legaler Zug" über 200 Seeds. Gemessen: Ø 29,4 Münzen/Runde
      (Korridor 15–60). Die Regel selbst ist nach `lib/game/coin_rules.dart`
      gezogen, damit der Test sie misst statt einer Kopie. Beide Schranken
      sind gegengeprüft: `perLine = 0` fällt bei 11,91 durch, `perLine = 12`
      an der Obergrenze.
- [x] Fairness-Report-Test: gleiche Datei, Ø 23,0 Platzierungen (Untergrenze
      15), 10.-Perzentil 14 (Untergrenze 8) — schützt Rettungsregel und
      Frühphasen-Gewichtung vor Regressionen.
- [x] Nebenbefund, gemessen statt vermutet: die Live-Münzen bestehen zu
      60,4 % aus Linien, 39,2 % aus dem Combo-Bonus und 0,4 % aus All-Clear
      (**ein** All-Clear in 200 Runden). `kAllClearCoins` ist damit praktisch
      wirkungslos. Änderung wäre eine Balance-Entscheidung, keine Reparatur —
      hier festgehalten, nicht einseitig umgesetzt.

**Block 5 — Komfort & Zugänglichkeit (D.5)** ✅ erledigt
- [x] „Reduzierte Effekte"-Schalter in den Einstellungen (D.5.1): Regel zentral
      in `lib/ui/effects.dart` (Partikel ×0,4, Blur → 0, Spread ×0,4), abgefragt
      über `reducedEffectsProvider`. Wirkt auf Clear-Bursts, Menü-Partikel,
      Screen-Shake, Fieber-Glow und Level-Up-Glow. Der Fieber-Glow behält seine
      `BoxShadow` und setzt nur den Radius auf 0 — die Ebene zu entfernen würde
      den dokumentierten iOS-Safari-Weißblitz zurückholen.
- [x] Theme-Kontrast-Test (D.5.2): `test/ui/board_contrast_test.dart`. Alle
      geforderten Verhältnisse halten ohne Farbänderung — Text/Hintergrund
      14,3–18,4 (Soll ≥ 4,5), Fieber/Board 8,1–14,7 (≥ 2,0), Platziert/Leer
      3,6–7,7 (≥ 2,0, hier bereits mit 3,0 schärfer geprüft).
- [x] **Nicht spezifiziert, beim Messen gefunden und behoben:** Gültige und
      ungültige Platzierungsvorschau unterschieden sich ausschließlich durch
      den Farbton — bei `sunset` 1,20:1, bei `fade` 1,12:1, und die häufigste
      Paarung ist Grün gegen Rot. Für Rot-Grün-Schwäche war die wichtigste
      Rückmeldung des Bretts damit gar nicht lesbar. Die ungültige Vorschau
      bekommt jetzt eine deckende Kontur (`board_view.dart`), also ein
      Formsignal statt eines Farbsignals; `test/widget/preview_signal_test.dart`
      hält es fest.
- [x] Haptik-Intensität wählbar: Aus / Leicht / Stark (D.5.3) —
      `HapticStrength` in `lib/services/haptics.dart`; „Leicht" bildet jedes
      Ereignis auf den sanftesten Impuls ab statt es wegzulassen. Migration aus
      dem alten Bool: aus bleibt aus, an wird „Stark" (das bisherige Verhalten);
      der alte Schlüssel wird mitgeschrieben.

**Block 6 — Technik-Härtung (D.6)**
- [x] Widget-Tests für die Monetarisierungs-Flows: Revive-Button in vier
      Zuständen (leistbar / ausgegraut / nach Nutzung weg / im Daily nie) in
      `test/ui/game_over_overlay_test.dart`; Shop und Sparschwein in
      `test/widget/monetization_states_test.dart`. Die Tests sind differenziell
      angelegt — dieselbe Oberfläche in drei Zuständen mit drei verschiedenen
      Erwartungen —, damit sie sich gegenseitig belegen. Der Sparschwein-Test
      prüft ausdrücklich, dass die volle Kasse **kein** Video und **keinen**
      Preis zeigt: Genau das würde sie zum Kaufprodukt machen, was `CLAUDE.md`
      ausschließt.
- [x] Web-Performance-Pass: `RepaintBoundary` liegt bereits um die
      animierten Effektebenen des Bretts (`game_screen.dart`, mit Begründung:
      ohne sie zeichnet jedes Partikelbild die ganze Fläche neu, was auf
      iOS-Safari/PWA weiß blitzt). Das const-Audit ist am 02.09. nachgeholt —
      nicht durch Schätzen, sondern durch drei Lint-Regeln
      (`prefer_const_constructors`, `prefer_const_literals_to_create_immutables`,
      `prefer_const_declarations`) in `analysis_options.yaml`. Sie fanden **33
      Stellen** in 9 Dateien, alle mechanisch über `dart fix --apply` behoben,
      754 Tests danach unverändert grün. Der Wert liegt weniger in den 33
      Stellen als darin, dass die Regel den Rückfall ab jetzt verhindert: ein
      fehlendes `const` bricht ab sofort die CI, statt sich lautlos wieder
      anzusammeln. **Was das nicht ist:** eine Messung am Gerät. Welche
      Neuzeichnungen tatsächlich teuer sind, sagt weiterhin nur ein Profil aus
      einem echten Web-Build.
- [x] Tablet-Check (D.6): **Gemessen vor der Änderung** — das Brett wuchs
      unbegrenzt mit dem Bildschirm: 336 px auf 360 dp, 776 auf 800 dp, 1176
      auf 1200 dp (98 % der Breite). Jede Platzierung wäre ein Zug über den
      ganzen Bildschirm, die entfernten Ecken außer Daumenreichweite.
      `kMaxBoardWidth = 560` deckelt es; Telefone bleiben unberührt (das
      breiteste übliche Telefon landet bei 456). `test/widget/large_screen_test.dart`
      prüft beide Seiten der Grenze, die Zentrierung und die Home-Ansicht auf
      Tablet-Größe. **Landscape entfällt bewusst**: Die App ist per
      `main.dart:36-39` auf Hochformat verriegelt, mit dokumentierter
      Begründung.

**Block 7 — Firebase-Backend (D.7; startbar SOBALD `google-services.json`
im Chat geliefert wurde — Nutzer-Entscheidung vom 22.07.2026: Analytics +
Crashlytics + kontofreie Firestore-Bestenliste mit ANONYMER Auth. NIE ein
sichtbarer Login, KEIN E-Mail/Passwort):**
- [x] `firebase_core` + `firebase_analytics` + `firebase_crashlytics`
      angebunden (22.07.2026): `firebase_boot.dart` mit Conditional Import —
      native Builds initialisieren Firebase (Optionen aus
      `firebase_config.dart`), der Web-Build kompiliert den Stub (kein
      Firebase-SDK im PWA-Bundle); Crashlytics fängt FlutterError +
      PlatformDispatcher-Fehler; Tests behalten die Fakes
- [x] Kontofreie Bestenliste (22.07.2026): `LeaderboardService` spricht
      Firestore per REST (runQuery lesen; anonyme Identität via
      Identity-Toolkit-signUp + Token-Refresh, persistiert in storage;
      PATCH aufs eigene Dokument). Läuft identisch auf Native + Web-PWA.
      Rules in `firebase/firestore.rules` (👤 in Konsole einfügen!);
      GitHub-Issue-Pipeline entfernt (`leaderboard.yaml` gelöscht,
      `leaderboard.json` bleibt Archiv)
- [x] Offline-Regel: `submit()` wirft nie (gibt false zurück), Lesen zeigt
      den bestehenden Retry-Zustand; Firebase-Init-Fehler → Spiel läuft ohne
- [x] 👤 In der Konsole: Anonyme Auth aktivieren, Firestore anlegen
      (europe-west3), Rules aus `firebase/firestore.rules` veröffentlichen
      (Regeln am 03.09.2026 gegen die Datei geprüft: identisch)

**👤-gebunden (NICHT von autonomen Sessions startbar):**
Play-Games-Achievements, Screenshots/Signing/Upload, geschlossener Test
(12 Tester / 14 Tage — erledigt, Produktionszugriff am 17.09.2026 erteilt).

### Phase 8 — Haustiere „Qubbies" (Kern gebaut 11.–13.11.2026; Wunsch Nutzer 12./13.10.2026)

> **Status: Der Kern ist gebaut** (Schritte 8.1, 8.2 und der Diamant-Kauf aus
> 8.4, nach den Voreinstellungen vom 10.11., siehe Phase 9). Das vollständige
> Konzept mit Zahlen, Belegen und Bildern steht in **`docs/HAUSTIERE.md`**;
> dort steht oben, was davon gebaut ist. Laune, Futter, Tagesgeschenk,
> Kaufangebote für echtes Geld, neue Videos und das Event (8.3, Rest von 8.4,
> 8.5) sind **nicht** gebaut — dafür gelten die offenen Entscheidungen unten
> weiter.

**Auftrag (13.10.):** Haustiere sollen neue Nutzer locken, den Spielspaß
erhöhen, neue Gründe für Käufe und freiwillige Videos schaffen, „mitspielen"
(fliegen, wenn eine Reihe gelöst wird, und Effekte auslösen), teurer als
Designs sein, im Store sofort sichtbar werden; Event zum Start.

**Das Konzept in Kürze** (Details: Abschnitt in Klammern = `docs/HAUSTIERE.md`):
- Zehn **Qubbies** (Würfelwesen, alles im Code gezeichnet): drei Starter,
  fünf Premium, ein legendäres, ein Gründer-Qubbie nur zum Start (§2).
- **Spielt mit:** sitzt oben rechts auf der Brettkante, reagiert auf Zug,
  Combo, Fieber, Bestwert, Game Over; bei einer vollen Reihe **fliegt es die
  Reihe entlang und löst sie mit seinem Effekt auf** (≤ 600 ms, bricht ab,
  sobald das nächste Stück gegriffen wird; kein Flug bei reduzierten
  Effekten). Gibt nie Punkte, Züge oder Hinweise (§3).
- **Nest:** Laune, Futter für Gold (Gold-Senke), Wachstum in drei Stufen,
  Tagesgeschenk nach festem Wochenplan; alle Qubbies geben dieselben,
  rein wirtschaftlichen Boni; keine Strafe bei Vernachlässigung (§4).
- **Bekommen:** erstes Qubbie gratis nach der dritten Runde (Wahl aus drei
  Starter-Eiern); jedes Ei schlüpft durch Spielen; keine Zufalls-Eier.
  Preise 300 / 600 / 900 / 1.500 💎 (teuerstes Design heute 150 💎) (§5).
- **Geld/Videos:** Qubbie-Starterangebot 1,99 €, Gründer-Paket 4,99 €
  (nur zum Start); Videos „Snack" und „Sofort schlüpfen", beide freiwillig
  (§5.5, §6).
- **Store:** neuer Screenshot 1, Sammel-Screenshot, Feature-Grafik, Video,
  Texte mit Qubbies; Leitplanken gegen „wirkt wie Kinder-App" (§8).
- **Event „Schlüpf-Wochen":** eine Play-Karte „großes Update" mit
  Featuring-Antrag, 28 Tage; Goldi und Gründer-Paket, doppelte
  Qubbie-Erfahrung am Wochenende, −25 % aufs erste Premium-Qubbie. Die
  Qubbies selbst kommen schon mit dem Update (§9).

**Reihenfolge:**
- [x] 8.1 Logik (`lib/game/pet.dart`, Tests zuerst), Speicher, Zeichnen
      (`lib/ui/widgets/qubbie_art.dart`); das Qubbie sitzt auf der Brettkante,
      schaut dem Stück nach, nickt beim Ablegen und **fliegt die gelöste Reihe
      entlang** (600 ms, kein Flug bei reduzierten Effekten, Abbruch, sobald
      das nächste Stück über dem Brett ist); Premium-Qubbies bringen ihren
      eigenen Reihen-Effekt mit (neu: Regenbogen fürs Einhorn); Startseite
      (Knopf „Qubbies", Qubbie am „Spielen"-Knopf) und Nest
      (`lib/ui/screens/qubbies_screen.dart`)
- [x] 8.2 Eier, erstes Gratis-Qubbie nach Runde 3 (Wahl auf der
      Game-Over-Karte oder im Nest), Ei mit Rissen auf der Brettkante,
      Schlüpf-Moment beim Game Over, Erfahrung (1 pro Reihe) und drei Stufen
- [ ] 8.3 Laune, Futter, Tagesgeschenk, Snack- und Schlüpf-Video,
      Erinnerungstext (das „!" am Qubbies-Knopf gibt es schon: solange das
      Gratis-Ei wartet)
- [ ] 8.4 Starterangebot und Gründer-Paket (echtes Geld), Abschnitt im Shop,
      Ereignis für Diamant-Ausgaben, Nutzer-Eigenschaft „hat Qubbie".
      **Schon gebaut:** Kauf für Diamanten im Nest (300 / 600 / 900 /
      1.500 💎, als Ei mit 15 Reihen), Vorschau als Blatt mit Preis,
      Ereignisse `pet_egg` und `pet_hatched`
- [ ] 8.5 Store-Grafik, Video, Texte, „Was ist neu" in allen Sprachen;
      Event-Bilder und -Texte; Event-Logik
- [ ] 8.6 später: Saison-Qubbies, Hüte, Bestenlisten-Abzeichen,
      Rätsel-Jubel, Qubbie-Geräusche

**Messen (§1):** Store-Umwandlung vor/nach dem Start, D1/D7, Runden pro Tag,
Käufe je Produkt, Diamant-Ausgaben, Videos je Platzierung, Anteil neuer
Spieler mit geschlüpftem Qubbie nach fünf Runden insgesamt. Bei rund zehn
aktiven Spielern nur Richtungen, keine Beweise.

**Offene Entscheidungen (Nutzer)** — der Kern steht auf den Voreinstellungen
vom 10.11. (Namen und Preise wie im Konzept); alles hier lässt sich noch
ändern, und was unter 8.3–8.5 fällt, wird erst nach der Entscheidung gebaut:
- [ ] Namen: Feature „Qubbies" und die neun gebauten (Kiki, Bit, Glim,
      Frosti, Optik, Zapp, Funki, Prisma, Pyra) — stehen in jeder ARB-Datei,
      eine Änderung ist ein Einzeiler pro Name (§2)
- [ ] Preise 300 / 600 / 900 / 1.500 💎 (gebaut, `lib/game/pet.dart`), Goldi
      1.200 💎 (oder etwa 800, damit auch neue Gratis-Spieler ihn
      erreichen); Futter 100 / 300 / 800 Gold (§4.2, §5.3, §5.5)
- [ ] Gold-Tausch offen lassen oder auf etwa 10 💎 pro Tag begrenzen
      (§5.4) — ohne Grenze hat ein Vielspieler mit Videos den Drachen nach
      etwa 12 statt 30 Tagen
- [ ] Kaufangebote: Qubbie-Starterangebot 1,99 €, Gründer-Paket 4,99 €,
      optional Diamanten XL (§5.5)
- [ ] Boni nur wirtschaftlich (Tagesgeschenk, doppelte Erfahrung), für alle
      Qubbies gleich, keine Boni im Spiel und in der Daily (§4.3)
- [ ] Neue Video-Platzierungen „Snack" (ein Snack) und „Sofort schlüpfen"
      mit eigenen AdMob-Blöcken; danach stehen sie in der Liste der
      Bonus-Videos in `CLAUDE.md` (§6)
- [ ] Flug **über** das Brett (ersetzt „nie über dem Brett" aus dem ersten
      Entwurf) (§3.3) — so gebaut; wer es nicht will, schaltet in den
      Einstellungen „Reduzierte Effekte" ein, dann bleibt das Qubbie sitzen
- [ ] Store: neuer Screenshot 1 statt „Reihe voll", Sammel-Screenshot statt
      Theme-Collage (es bleiben sechs); Titel bleibt (§8.2)
- [ ] Event: Startdatum, Featuring-Antrag, Goldi danach nie wieder (§9)
- [ ] Leitplanken gegen Kinder-Wirkung der Store-Grafik (§8.1)
- [ ] Wann: vor oder nach 1.5.1 / 1.6.0 (§12)

### Phase 9 — Relaunch: erste Minuten, Haustiere, Store-Auftritt (Nov. 2026)

Auftrag Nutzer 09./10.11.2026: „Relativ wenige Downloads, Nutzer bleiben nicht
in der App" — Store-Auftritt neu (Bilder und Texte, von Hand nur in den vier
wichtigsten Sprachen, der Rest per automatischer Übersetzung), die ganze App
prüfen und an den wichtigsten Punkten besser machen, Haustiere umsetzen und
auf Bildern und Videos zeigen, ein Schnellschnitt-Video mit vielen Effekten
und Designs, ein Plan Richtung Top 100, möglichst alles automatisiert.
Befunde: `audit/10-relaunch.md`.

**Erledigt**
- [x] Gestrandete Arbeit geholt: `claude/happy-gates-y3iozm` (Wünsche 12.10.,
      Haustier-Konzept) und `claude/stoic-galileo-cs0nxb` (Rätsel-Hinweis,
      Store-Bilder mit Design-Fokus) waren nie in `main`
- [x] **Fairer Rundenanfang** (`SpawnAssist`, `BALANCE.md` Nachtrag 6): Teile,
      die eine Reihe schließen können, kommen am Anfang häufiger, tote selten;
      läuft bis Zug 72 aus (erste drei Runden eines Spielers: bis Zug 120).
      Daily unverändert. Gemessen: Median 37 → 65 Züge, Runden mit Ende vor
      Zug 21 von 13,7 % auf 2,3 %
- [x] Münzen ziehen mit: 2 statt 3 pro Reihe, Combo-Bonus höchstens 5; der
      Korridor-Test misst jetzt das Spiel mit Hilfe (52 Münzen/Runde)
- [x] **Erste Minuten** (`lib/game/first_session.dart`): Neulinge starten auf
      dem Brett; Statistik-Frage nach dem ersten Game Over; Namensfrage
      frühestens nach Runde 2; Erinnerungs-Frage nach der ersten Daily;
      höchstens eine Frage pro Game Over
- [x] Googles Werbe-Formular öffnet erst beim ersten Tipp auf ein Bonus-Video,
      nicht mehr beim Start

- [x] Game-Over-Bildschirm als Ergebnis-Karte: Punkte groß, „Neuer Rekord!"
      oder der Bestwert daneben, ein Knopf mit Rand (vorher Text ohne Karte
      über dem abgedunkelten Brett)
- [x] Erste Runde aufgeräumt: Booster-Leiste erst, wenn die Einführung durch
      ist; „Neue Teile (Video)" ist der vierte Booster statt einer Zeile über
      dem Brett
- [x] **Haustiere, Kern** (Phase 8: Schritte 8.1, 8.2 und der Diamant-Kauf
      aus 8.4) — neun Qubbies, Gratis-Ei nach Runde 3, Nest, Flug über die
      gelöste Reihe. Ein Qubbie ändert nichts an Punkten, Münzen oder Teilen
      (Test: dieselbe Runde mit und ohne legendäres Qubbie endet gleich)

- [x] **Store-Texte neu** in Englisch, Deutsch, Spanisch (Lateinamerika) und
      Portugiesisch (Brasilien): Titel „Qubble: Block Puzzle Offline", die
      Haustiere in der Kurzbeschreibung, Beschreibung neu. Texte, Bilder und
      „Was ist neu" aller übrigen Store-Sprachen sind aus dem Repo entfernt
      (Auftrag Nutzer); Tests halten die vier Sprachen, die Zahlen und die
      erlaubten Aussagen fest
- [x] **Store-Bilder neu:** acht Screenshots je Sprache (Qubbie im ersten
      Bild, der Qubbies-Bildschirm im dritten), Feature-Grafik mit drei Qubbies,
      Symbol-Kandidat mit Qubbie (nur für ein Store-Experiment)
- [x] **Schnellschnitt-Video** aus der echten App: zwölf Szenen, je anderes
      Design, anderer Effekt, anderes Qubbie
      (`store-assets/video/qubble-showreel.mp4`)
- [x] **Store-Eintrag und Release per Workflow** (`play-store.yaml`,
      `tool/play_publish.py`): Texte und Bilder prüfen oder veröffentlichen,
      Bundle als Entwurf in die Produktion, Bewertungen der Woche. Ohne
      „commit" ändert nichts etwas. Wartet auf den Schlüssel des Nutzers
      (`ANLEITUNG.md` Schritt 9)
- [x] **Wachstumsplan Richtung Top 100** (`docs/WACHSTUM.md`): vier Stufen mit
      Toren; bezahlte Werbung erst, wenn belegt ist, was ein Spieler einbringt
- [x] **Release 1.6.0** vorbereitet: Version `1.6.0+17` (Code 17 statt 16, damit die Zahlen-Formatierung der Statistik vom 15.11. dabei ist), „Was ist neu" in den
      vier Sprachen
- [x] CI wieder grün: Flutter in `ci.yaml` und `deploy-web.yaml` auf 3.47.9
      festgelegt (der Fix lag auf einem Branch, der nie in `main` ankam)
- [x] **Drehen neu** (Auftrag Nutzer 15.11.): kein Dreh-Knopf mehr; ein
      Tippen auf den Block dreht ihn, und beim Halten dreht ein Tippen mit
      einem zweiten Finger. Eine Ladung bezahlt einen ganzen Block, nicht
      eine Vierteldrehung — danach dreht er sich beliebig oft, bis er liegt.
      Erklärt in einem Hinweis am Rundenstart und im Abschnitt „Teile
      drehen" der Anleitung (57 Sprachen). Booster und Kopfzeile nehmen
      beim Halten keine Tipps an. Tests: `test/game/rotation_test.dart`,
      `test/widget/rotate_gestures_test.dart`
- [x] **Design frischer** (Auftrag Nutzer 15.11.: „übersichtlicher,
      moderner, farbiger, froh, schön"): Hauptmenü mit Farbverlauf und
      Leuchtflecken in den Theme-Farben, Logo im Verlauf, großer
      Spielen-Knopf mit Symbol, Tages-Challenge als warme Karte, jede Kachel
      mit eigener Farbe. Spielende: Knöpfe fest unten in der Karte (immer
      sichtbar, volle Breite) — „Hauptmenü" groß mit Haus-Symbol statt
      kleinem Textlink; Aufgaben und Erfolge in einer aufgeräumten Liste.
      Bausteine in `lib/ui/widgets/vivid.dart`. Feinschliff (15.11.): Knöpfe
      und Kacheln stehen auf einer farbigen Kante und sinken beim Tippen ein;
      Kopfzeile in einer Reihe (Zähler links, Statistik/Einstellungen
      rechts), Name zentriert, Level als Leiste über die volle Breite,
      Tages-Titel einzeilig; Belohnungen am Spielende in einheitlichen Zeilen
      mit dem Betrag am Zeilenende, lange Listen blenden unten weich aus
- [x] **Spiel-Knopf neu** (Wahl Nutzer 16.11. aus vier Varianten): glänzende
      Pille in Pink über Violett, Symbol im weißen Kreis (`VividPlayButton`),
      für „Spielen" und „Nochmal spielen"
- [x] **Designs: Anprobe über die Reiter** (Auftrag Nutzer 16.11.): eine
      Vorschau je Art (Theme, Skin, Zubehör, Explosion, Reihen-Effekt); ein
      neuer Reiter wirft die anderen nicht weg, die Karten tragen die
      Anprobe mit. Kaufen/Abbrechen gilt für den offenen Reiter. Test:
      `test/widget/designs_preview_tabs_test.dart`
- [x] **Release 1.7.0** vorbereitet: Version `1.7.0+18`, „Was ist neu" in den
      vier Sprachen
- [x] **Store-Bilder neu verteilt** (Auftrag Nutzer 16.11.): je Bild ein Grund;
      Skins im Design-Mosaik, Rätsel-Bild raus, neu „Combos" und „Quests &
      Erfolge" (ein Bild), Startbild mit neuem Design; Alt-Texte in vier
      Sprachen (`docs/STORE-SCREENSHOTS.md` Abschnitt 000)
- [x] **Sparschwein nur per Video** (Entscheidung Nutzer 16.11.): auch voll
      zahlt es nur nach einem Bonus-Video aus; der Gratis-Weg ist aus dem
      Controller entfernt; die „gratis"-Texte sind in allen 57 Sprachen
      ersetzt (neu nur en/de/es/pt, sonst Englisch). Tests:
      `test/widget/monetization_states_test.dart`, `test/ui/monetization_test.dart`
- [x] **Werbung geprüft** (16.11.): Web-Version zahlte Video-Belohnungen ohne
      Video → `NoAdService` (PR #91); Android und Feierabend-Rechner im Code
      korrekt; Einnahmen-Prüfung in `ANLEITUNG.md` Schritt 5
- [x] **Store-Video** (Auftrag Nutzer 15.11.: „schnell, schnell alles zeigen,
      paar Designs"): `tool/generate_promo.dart` → `qubble-promo-<en|de|es|pt>.mp4`,
      16,7 s — Combo, zehn Looks, Hauptmenü, Qubbies, Theme-Wechsel, Combo,
      Logo. Hochladen erst mit der nächsten Version (`ANLEITUNG.md` Schritt 3)
- [x] **Store-Auftritt an Googles Originalseiten geprüft** (15.11.;
      Metadaten-Richtlinie, Vorschau-Grafik/-Video, Übersetzungen,
      Zielgruppe — Wortlaut in `docs/STORE-LISTING.md`): Bildtexte höchstens
      20 % der Fläche und vom Werkzeug gemessen, kein „neu" in Bildtexten,
      Bild 3 ist der echte Qubbies-Bildschirm, Feature-Grafik violett,
      Beschreibung ohne Versalien und Wortliste, Alt-Texte je Grafik, Videos
      ohne Fingerpunkt und alle mit Qubbie; Tests halten es fest

- [x] **1.7.0 veröffentlicht** (Nutzer, 16.11.): Code 19 bei 100 %; die
      Store-Bilder hat der Nutzer am selben Tag in allen vier Sprachen ersetzt
- [x] **Social Media über Buffer** (Auftrag Nutzer 16.11.: „die restlichen
      Videos bis morgen hochladen … Beiträge dazwischen"): alle vorhandenen
      Clips auf TikTok, Instagram und YouTube bis 17.11. abends geplant, dazu
      zwei Karussells (`tool/social_slides.py` → `store-assets/social/`:
      „rank the Qubbies", „same board, 9 looks") und Instagram-Storys mit Link
- [x] **Fünf neue Social-Clips** (Auftrag Nutzer 16.11.: „sollen viral gehen
      und zum Spielen animieren"; schnelleres Showreel + ein Gameplay-Video +
      drei eigene Ideen): `tool/generate_reels.dart` (turbo, allclear, clutch,
      looks) und der Gameplay-Clip `wood` in `tool/generate_video.dart`;
      Hook-Zeile nur für Social-Clips (`QUBBLE_HOOK` in `tool/encode_video.py`)
- [x] **Buffer automatisch nachfüllen** (Auftrag Nutzer 16.11.: „dass du
      automatisiert solche Prozesse machen kannst … nicht auf 10 Planungen
      begrenzt"): Redaktionsplan `store-assets/social/plan.json`, geprüft von
      `test/social_plan_test.dart`; eine geplante Aufgabe in der Cloud legt
      stündlich an, was in die 10 Plätze je Kanal passt
      (`store-assets/social/README.md`). Plan steht bis 19.11.; der
      All-Clear-Clip erst nach dem nächsten Update (zeigt das neue Banner)
- [x] **Inhalte bis Mo 23.11.** (Auftrag Nutzer 16.11.: „überleg dir
      sinnvolle [Aufgaben] und mach die alle"): acht neue Clips (alle neun
      Qubbies mit demselben Zug, sechs Explosionen, elf animierte Skins,
      Turbo 2, Rätsel 2 und 3, Gameplay Gletscher und Klassik mit Einhorn),
      ein Karussell „9 animierte Skins" mit Freischalt-Weg, tägliche Story;
      alles in `store-assets/social/plan.json`, die Nacht-Aufgabe plant es ein
- [x] **Release 1.7.1 vorbereitet** (Version `1.7.1+20`, „Was ist neu" in den
      vier Sprachen): nur der Banner-Fix; Bundle aus Lauf #43
      (`ANLEITUNG.md` Schritt 1)
- [x] **All-Clear-Banner** (beim Rendern gefunden, 16.11.): stand fest als
      „BLITZBLANK!\n+300" im Widget, also Deutsch in allen Sprachen und mit dem
      Bonus von vor BALANCE.md Änderung 5 (300 → 1.500). Jetzt `allClearBanner`
      (en/de/es/pt, sonst Englisch) und die Zahl aus
      `ScoreKeeper.defaultAllClearBonus`. Test:
      `test/widget/all_clear_banner_test.dart`. Kommt mit dem nächsten Release

**Offen (Nutzer, alles in `ANLEITUNG.md`)**
- [x] ~~1.7.1 hochladen~~ — entfällt (02.12.): nie hochgeladen, 1.8.0 enthält
      den Banner-Fix (Schritt 1)
- [ ] Zahlen festhalten, bevor sich etwas ändert (Schritt 11)
- [ ] Schlüssel für den automatischen Upload (Schritt 9)
- [ ] Store-Eintrag: Texte, Feature-Grafik, Alt-Texte, falls noch nicht
      geschehen (Schritt 10; Bilder erledigt 16.11.)
- [ ] Store-Video-Links eintragen (Schritt 3; 1.7.0 ist bei allen)
- [ ] Entscheidungen zu Haustieren, Symbol, KI-Angabe (Schritt 12)

**Offen (ich, sobald Zahlen da sind)**
- [ ] Auswerten, ob Bindung und Umwandlung gestiegen sind (`docs/WACHSTUM.md`
      Stufe 1), und nachbessern
- [ ] Umstellung auf `material_ui` (Flutter 3.50), eigener Auftrag
      (`HANDOVER.md`, 12.11.)

**Voreinstellungen vom 10.11.** (dem Nutzer genannt, kein Widerspruch): Haustiere
zuerst als Kern, Namen und Preise wie in `docs/HAUSTIERE.md`; Store-Sprachen
EN, DE, ES, PT-BR; fairer Generator für alle Endlos-Runden.

### Phase 10 — Spieler holen: Weihnachts-Event, Teilen, Einladen (Dez. 2026)

Auftrag (02.12.2026): „Bitte überleg dir einen Plan wie wir die Apps zu mehr
Nutzern bringen, egal wie … vollumfänglich", dazu ein Weihnachts-Update als
Store-Event mit Werbevideos. Plan, Zahlen und Quellen: **`docs/WACHSTUM.md`
§1b**; was nur der Nutzer kann: `ANLEITUNG.md` 15. **Entscheidungen
02.12.:** Event mit Featuring ja, Inhalt wie vorgeschlagen ja, bezahlter Test
nein, CrazyGames ja (Januar), iOS nein. **03.12.:** „alles so früh wie
möglich" — Event im Spiel ab sofort (1.8.1), Event-Karte so früh, wie Google
es zulässt, dafür ohne Featuring.

- [x] Weihnachts-Update „Winter mit den Qubbies" = **1.8.0 (Code 21)**:
      Geschenk-Kalender (`lib/game/winter_event.dart`; seit 1.8.1 vom 01.12.
      bis 14.01., 1.8.0 hatte 18.12.; 12
      Türchen, die erste beendete Runde eines Tages öffnet eins, verpasste
      Tage zählen nicht dagegen; zusammen 1.900 Münzen + 80 Diamanten, das
      12. behält Look und Mütze), Look „Weihnachtsnacht" im Event für alle,
      beim ersten Start im Event an, danach zurück; Mütze für jedes Qubbie
      (abschaltbar), Schnee im Look; Home-Banner, Kalender-Bildschirm,
      Zeile am Rundenende; alles gratis, kein Video. Texte en/de/es/pt;
      Tests für Kalender, Zeitraum, Ablauf und Abschneiden
- [x] 1.8.0 hochladen: Entwurf (Code 21, Lauf #44, echte Anzeigen) liegt seit
      02.12. in der Produktion
- [x] 1.8.0 ausrollen: 03.12. erst 20 %, dann 100 % (ich, auf Wunsch des
      Nutzers, per API)
- [x] 1.8.1 (Code 22): Event ab sofort (01.12.–14.01.); 03.12. gebaut (Lauf
      #45), hochgeladen und gleich 100 % (ich, per API; `ANLEITUNG.md` 1)
- [x] Event-Karte einreichen (Nutzer): Start = Einreichtag + 4 Tage, höchstens
      28 Tage, ohne Featuring. 04.12. veröffentlicht, 05.12. online (Nutzer), nur auf Englisch —
      bleibt so: nicht mehr änderbar, und ein zweites, gleiches Event in
      de/es/pt darf nicht parallel laufen (`ANLEITUNG.md` 15.5). Nächstes
      Event: alle vier Sprachen vor dem Einreichen
- [x] Social: Winter-Texte ohne „coming soon"/„out now" — sie stimmen vor
      und nach Googles Freigabe (03.12.; `plan.json`, Buffer-Posts,
      Markenzeile der Winter-Reels)
- [x] Daily-Ergebnis als Bild mit Mini-Brett teilen (04.12., kommt mit
      1.9.0): Ergebniskarte 1080 × 1350 (`lib/ui/share_card.dart`)
      im Look des Spielers — Titel, „Tägliche Challenge · Datum", Endbrett,
      Sterne, Punkte, Platz; nur vorhandene Texte, also alle 57 Sprachen.
      Der Text mit Link geht als Bildunterschrift mit (ohne Emoji-Gitter);
      wo kein Bild geteilt werden kann (Browser), kommt der ganze Text in
      die Zwischenablage
- [x] „Schlag meinen Score"-Link auf dasselbe Brett (04.12., kommt mit
      1.9.0). Entscheidung Nutzer 04.12.: nur neue Spieler; ist der Tag
      vorbei, startet das Spiel normal. Der Link bleibt der Play-Eintrag,
      sein `referrer` trägt jetzt Tag und Punkte
      (`lib/game/daily_invite.dart`). Beim ersten Start fragt die App Play
      danach (Install-Referrer-Bibliothek 2.2, `MainActivity.kt`; Google:
      einmal nach der Installation, 90 Tage lesbar). Ist der Tag noch heute,
      öffnet sie dieses Daily: „ZU SCHLAGEN" statt „BEST" im Kopf, am Ende
      „geschlagen" oder nicht. Wer Qubble schon hat, landet wie bisher auf
      der Startseite (keine App Links). Messbar nur über die Play-Berichte
      (UTM `daily_share`): Ereignisse vor der Statistik-Einwilligung
      verwirft die App
- [x] Freunde einladen (04.12., kommt mit 1.9.0): Knopf „Freunde einladen"
      im Hauptmenü teilt eine Zeile übers Spiel und den Play-Link (UTM
      `invite`). Entscheidung Nutzer 04.12.: **ohne Belohnung** für beide —
      Google: „We prohibit any manipulation of ratings, reviews, or install
      counts" (support.google.com/googleplay/android-developer/answer/9898684);
      die Seite nennt „incentivized reviews and ratings", Belohnungen fürs
      Einladen erwähnt sie nicht — nach der früheren Sperre kein Risiko.
      Kein Server nötig
- [x] Event-Karte: Bilder 1920×1080 + quadratisch ohne Text, Texte en/de/es/pt,
      Feldwerte (`store-assets/event-winter/`, `tool/generate_winter_event_images.dart`);
      Winter-Look `xmas` (nie verkäuflich) und Wintermütze für alle Qubbies gezeichnet
- [x] Weihnachts-Screenshots + Feature-Grafik, en/de/es/pt
      (`store-assets/winter/`, `QUBBLE_SEASON=winter`, `--winter`): Kalender
      als Bild 2, Mützen, Winterlook; 03.12. hochgeladen, KI-Angabe „nicht
      KI-generiert"
- [x] Tablet-Screenshots 7 und 10 Zoll, je 8, Winter- und normaler Satz,
      en/de/es/pt (`tool/tablet_screenshots.py`, `QUBBLE_DEVICE=tablet7|tablet10`):
      echte Bildschirme hochkant ohne Bildzeile (Google: „Exclude additional
      text …"). Entscheidung Nutzer 03.12. („Bilder für alle Varianten also
      tablets etc"), hebt „keine Tablet-Screenshots vorerst" (02.10.) auf.
      03.12. hochgeladen (Winter-Satz) in alle fünf Einträge, auch es-ES, das
      bis dahin die normalen Handy-Bilder hatte; ersetzt alte, von Hand
      hochgeladene Tablet-Bilder (en-US hatte 2 × 7 Zoll, Google: mindestens 4).
      Chromebook und Foldables hat die API nicht — nur von Hand
      (`ANLEITUNG.md` 15.10)
- [ ] 14.01.2027 abends: normale Store-Bilder zurück, Tablets und es-ES
      eingeschlossen (eingeplant; `ANLEITUNG.md` 15.9)
- [x] Vorschauvideo in allen Store-Einträgen: bis 03.12. hatte nur en-US
      eins; seit 04.12. auch de-DE, es-419, pt-BR und es-ES (die Links der
      16.11.-Videos, `store-assets/listing/<code>/video.txt`,
      `tool/play_publish.py videos`; per API nachgelesen). Der „Trailer
      quer" fällt weg: die 21-Tage-Regel betrifft nur die YouTube-Kanal-
      Einbindung, nicht das Vorschauvideo (`docs/WACHSTUM.md` §1b)
- [ ] Reels/Shorts/TikToks —
      begonnen 02.12.: sieben Winter-Teaser (je ein Qubbie mit Mütze,
      Instagram/X 04.–10.12.) und zwei Winter-Quiz (YouTube 09./10.12.),
      `store-assets/social/README.md` „Winter-Teaser"
- [x] Social 11.–24.12.: Instagram/X/Story täglich Combo oder Rettung im
      Winter-Look, YouTube 14 Winter-Quiz (Antworten A/B/C gemischt);
      Mütze im Quiz-Ausschnitt repariert, auch für 09./10.12.
      (`store-assets/social/README.md` „Winter-Serie 11.–24.12.")
- [x] Social 25.12. bis Event-Ende (14.01.): drei neue Formate im Wechsel
      (Auftrag 14.12.: „viel zu ähnlich“, Formate vom Nutzer gewählt) —
      Beat the Bot (das Daily des Tages, vom Bot bis zum Game Over
      gespielt), Endlos-Loop (leeres Brett → leeres Brett), Qubbie-Orakel
      („Pause the video“, sieben Fragen); täglich ein Video auf YouTube,
      Instagram (Reel + Story) und X (`store-assets/social/README.md`
      „Neue Formate 25.12.–14.01.“)
- [ ] Social nach Zahlen: Instagram Qubbie-Spielszenen 18:00, YouTube
      Quiz-Serie, Entwickler-Tagebuch; für Facebook muss ein Kanal weichen
      (Vorschlag X, Entscheidung Nutzer)
- [x] Facebook statt TikTok (Nutzer 11.12.: „TikToks generieren keine
      Klicks"): `facebook` im Redaktionsplan (Instagram-Reels als Post mit
      Play-Link, 12.–24.12.), Test kennt den Kanal
- [ ] Nachtaufgabe um Facebook erweitern: wartet auf das Ja des Nutzers im
      Chat „App Store-Eintrag optimieren“
- [ ] Facebook-Seite in Buffer verbinden; dafür einen Kanal abwählen,
      Vorschlag X (Nutzer, `ANLEITUNG.md` 15.6)
- [ ] Solo-Dev-Videos (Nutzer 11.12.: „Werbevideos über Solo-Dev … virale
      Videos abgucken, alles mögliche probieren"): Formate und Testplan in
      `store-assets/social/README.md` „Solo-Dev-Videos"; mit KI-Stimme
      (Nutzer 11.12.), Folgen 1 und 3 als Queue-Aufgabe Q3
- [ ] Ist/Soll-Auswertung aller Zahlen (Nutzer 11.12.): Exporte des Nutzers
      (`ANLEITUNG.md` 16), dann Ist-Stand, Soll-Stand, Weg dorthin
- [x] Pressemappe DE/EN, Mail an Tech-Blogs, Reddit-Entwürfe (04.12.):
      Pressemappe als Seiten der Website (`web/presse.html`, `web/press.html`,
      Bilder aus `store-assets/`), Texte mit UTM-Links je Kanal in
      `docs/PRESSE.md`. Blog-Adressen und Subreddit-Regeln waren von hier
      nicht abrufbar und sind als ungeprüft markiert. Schicken und posten:
      Nutzer (`ANLEITUNG.md` 8). Der LinkedIn-Post gehört zum Feierabend
      Rechner (Punkt unten)
- [ ] CrazyGames Basic Launch (Januar; bezahlter Test und iOS: nein, zu teuer)
- [ ] Feierabend Rechner (eigenes Repo): Texte mit „Arbeitszeit",
      Heiligabend/Silvester-Event, Teilen und Widget, Web-Rechner-Seite,
      LinkedIn-Post
- [ ] Wöchentlich messen (`docs/WACHSTUM.md` §1b „Woran wir es messen")

### KPI-Ziele (Soft Launch)

| Metrik | Minimalziel | Gut |
|---|---|---|
| D1-Retention | 30 % | 40 %+ |
| D7-Retention | 10 % | 15 %+ |
| Session-Länge | 6 min | 10 min+ |
| Sessions/Tag | 2 | 3+ |
| Rewarded-Engagement | 20 % der Spieler/Tag | 35 %+ |

Werden die Minimalziele verfehlt → erst Game Feel/Fairness tunen, nicht mehr Ads einbauen.

---

## 6. Risiken & Gegenmaßnahmen

| Risiko | Gegenmaßnahme |
|---|---|
| Sichtbarkeit im übersättigten Genre | ASO von Tag 1, Daily-Challenge-Hook, „satisfying"-Content für TikTok/Shorts, Soft Launch zum Lernen bevor Budget fließt |
| Zu aggressive Ads töten Retention | Frequency Capping ab Tag 1, Rewarded-first-Philosophie, Ad-Frequenz nur datengetrieben erhöhen |
| Store-Ablehnung | UMP-Consent, Privacy Labels, keine Tracking-Überraschungen; Checkliste in Phase 3 |
| „Nur ein Klon"-Wahrnehmung | Eigener Look, Combo-Fieber, Daily Streak — und kompromissloser Polish |

---

## 7. Nächster Schritt

Phase 0 starten: Setup-Skript + Flutter-Projekt aufsetzen, danach Phase 1
(Spiellogik test-getrieben bauen). Die Entwicklungs-Konventionen stehen in `CLAUDE.md`.

---

## Anhang A — Spiel-Spezifikation (verbindlich, keine freien Design-Entscheidungen)

### A.1 Teile-Set (Spawning-Gewichte)

| Teil | Formen | Basis-Gewicht |
|---|---|---|
| Einzelblock | 1×1 | 4 |
| Linien | 1×2, 1×3, 1×4, 1×5 (je horizontal + vertikal) | je 6 / 6 / 5 / 3 |
| Quadrate | 2×2, 3×3 | 6 / 3 |
| Rechtecke | 2×3, 3×2 | je 4 |
| L klein (4 Rotationen) | 3 Zellen im Winkel | je 5 |
| L groß (4 Rotationen) | 3×3-L (5 Zellen) | je 3 |
| S/Z (je 2 Rotationen) | 4 Zellen | je 3 |
| T (4 Rotationen) | 4 Zellen | je 4 |

Teile werden **nicht** vom Spieler rotiert (genre-üblich) — Rotationen sind eigene Teile.

### A.2 Generator-Regeln (Fairness)

1. Es spawnen immer 3 Teile gleichzeitig; neue erst, wenn alle 3 platziert sind.
2. **Rettungsregel:** Passt keines der 3 gewürfelten Teile aufs Board, wird das letzte
   durch das größte noch platzierbare Teil ersetzt. Existiert gar keins → Game Over ist legitim.
3. **Frühphase** (Züge 1–10 einer Runde): Gewichte von Teilen, die aktuell platzierbar
   sind, ×1,5. Danach reine Basis-Gewichte.
4. Der Generator ist vollständig durch `Random(seed)` bestimmt (Daily Challenge, Tests).

### A.3 Münz-Ökonomie (Startwerte, per Analytics tunen)

| Posten | Wert |
|---|---|
| Startguthaben | 100 Münzen |
| Revive (Board-Mitte 4×4 wird geleert, 1× pro Runde) | 200 Münzen (nie Werbung) |
| Undo (letzter Zug) | 50 Münzen |
| Teil-Tausch (3 neue Teile) | 75 Münzen |
| Lucky Block (Wunsch-Teil) | Rewarded Ad, 1× pro Runde |
| Mission abgeschlossen | 20–50 Münzen |
| Daily Challenge geschafft | 50 Münzen (+10 pro Streak-Tag, max. +100) |
| Theme freischalten | 500–1000 Münzen |

### A.4 Screens (MVP)

1. **Home:** Play, Daily Challenge (mit Streak-Anzeige), Highscore, Themes, Settings-Zahnrad
2. **Game:** 8×8-Board, 3 Teile-Slots unten, Score oben, Combo-/Fieber-Meter, Pause
3. **Game Over:** Score, Bestwert, Revive-Angebot (einmalig), „Nochmal", Home
4. **Settings:** Sound, Musik, Haptik, Werbefrei-Kauf, Käufe wiederherstellen, Datenschutz/Impressum

### A.5 Technische Festlegungen

- Dart-Klassen: `Board` (immutable, `place()` gibt neues Board + `ClearResult` zurück),
  `Piece` (Liste von Zell-Offsets), `PieceGenerator`, `ScoreKeeper`, `DailyChallenge`
- Persistenz-Keys: `highscore`, `coins`, `streak`, `lastDailyDate`, `adFree`,
  `activeTheme`, `settings.*` — zentral in `lib/services/storage.dart`
- AdMob-Test-IDs im Debug-Build hart verdrahtet; echte IDs via `lib/monetization/ad_config.dart`
  (nur EIN Format: Rewarded)
- IAP-Produkt-IDs: `qubble_supporter`, `qubble_coins_s`, `qubble_coins_m`,
  `qubble_coins_l`, `qubble_starter`, `qubble_rename`, `qubble_neon_theme`,
  `qubble_diamonds_s`, `qubble_diamonds_m`, `qubble_diamonds_l`
  (`qubble_remove_ads` und `qubble_piggy` wurden im Juli-2026-Rework ersatzlos
  gestrichen). **Maßgeblich ist die Tabelle „In-App-Produkte" in `ANLEITUNG.md`** — sie ist das
  einzige Verzeichnis dessen, was in der Console tatsächlich angelegt wird, und
  `test/store_products_test.dart` hält sie mit `IapProducts.all` zusammen

## Anhang B — Was nur DU erledigen kannst (Übersicht)

Claude kann programmieren, testen, Texte/Anleitungen/Assets erstellen — aber **nicht**:
Accounts anlegen, Zahlungen tätigen, Verträge akzeptieren, Apps in den Konsolen hochladen.
Diese Punkte (alle im Phasenplan mit 👤 markiert):

1. Apple Developer Program beitreten (99 €/Jahr) + Google Play Console (25 €)
2. AdMob-Konto + App + Ad-Units anlegen; UMP-Consent-Meldung in AdMob konfigurieren
3. Firebase-Projekt anlegen, Config-Dateien herunterladen und ins Repo geben
4. IAP-Produkte in beiden Store-Konsolen anlegen (IDs aus Anhang A.5)
5. Datenschutzerklärung hosten; Privacy-/Datensicherheits-Formulare ausfüllen
6. Signing-Key erzeugen und sicher verwahren; Builds hochladen und Releases freischalten
7. Steuer-/Bankdaten in beiden Konsolen hinterlegen (sonst kein Payout!)

Was davon noch offen ist, steht in **`ANLEITUNG.md`** — der einzigen Anleitung,
mit Werten statt Klickwegen (Claude sieht die Konsolen nicht).

---

## Anhang C — Spezifikation Phase 6 (verbindlich)

### C.1 Booster im Spiel (Münz-Senken)

UI: Booster-Leiste unter dem Tray (3 Buttons mit Münzpreis-Badge).

| Booster | Kosten | Wirkung | Regeln |
|---|---|---|---|
| Undo | 50 | Macht genau den letzten Zug rückgängig (Board, Tray, Score, Combo, Fieber) | Max. 1× in Folge; nicht nach Clear-Animation-Start eines neuen Zugs |
| Teil-Tausch | 75 | Ersetzt die aktuellen Tray-Teile durch 3 neue | Beliebig oft; nutzt den normalen Generator (kein Wunschteil — das bleibt Lucky Block/Rewarded) |
| Board-Bombe | 150 | Spieler wählt eine Zelle; 3×3 darum wird geleert | Gibt keine Punkte; bricht die Combo nicht; max. 1× pro Zug |

Engine-Anforderung: `GameSession` bekommt `undo()` (ein Schritt Historie),
`bombAt(Cell)` — beides pure Dart + Tests.

### C.2 Lokale Benachrichtigungen & Streak-Schutz (kein Server!)

Paket: `flutter_local_notifications`. Opt-in-Dialog erst beim **zweiten**
App-Start (nicht beim ersten). In Einstellungen abschaltbar.

| Notification | Zeitpunkt | Bedingung | Text-Idee |
|---|---|---|---|
| Daily-Reminder | 19:00 lokal | Daily heute nicht gespielt | „Dein Puzzle des Tages wartet 🧩" |
| Streak-Warnung | 21:30 lokal | Streak ≥ 3 UND Daily offen | „🔥 {n}-Tage-Streak in Gefahr!" |
| Comeback | einmalig nach 72 h Inaktivität | — | „Wir haben 100 Münzen für dich 🪙" (beim Öffnen gutschreiben) |

**Streak-Schutz:** Genau 1 verpasster Tag kann geheilt werden — beim nächsten
Öffnen Angebot: Rewarded Ad ODER 150 Münzen. 2+ Tage verpasst → Streak bricht
normal. Max. 1 Heilung pro 7 Tage (sonst verliert der Streak seine Bedeutung).

### C.3 Spieler-Level (XP)

- XP pro Runde: `score / 100` (abgerundet), Daily-Abschluss: +50 XP extra.
- Level-Kurve: Level *n* → *n+1* braucht `100 + 50·n` XP.
- Level-Up-Belohnung: `20 + 5·n` Münzen; jedes 5. Level schaltet einen
  Block-Skin frei (C-Tier-3).
- Anzeige: Home-Screen (Level-Ring um den Titel oder Badge), Level-Up-Feier
  auf dem Game-Over-Screen.
- Persistenz-Keys: `xp`, `playerLevel`.

### C.4 Rätsel-Modus (seed-generiert, Solver-validiert)

- Level *k* wird deterministisch aus Seed `0xR47SEL + k` generiert:
  vorgefülltes Board (30–60 % Füllung, steigend) + feste Teilfolge.
- Ziel: „Board komplett leeren" in ≤ M Zügen. Sterne: 3 = optimal
  (Solver-Minimum), 2 = +2 Züge, 1 = geschafft.
- **Generator-Regel:** Ein Level wird nur akzeptiert, wenn der eingebaute
  Solver (Brute-Force über Teilfolge, pure Dart) es in ≤ M Zügen löst —
  unlösbare Level sind damit ausgeschlossen. Tests decken die ersten 50 Level ab.
- Belohnung: 10 Münzen pro Level, +25 Bonus alle 10 Level. Rewarded Ad:
  „Extra-Zug" (einmal pro Level) und „Hinweis" (beliebig oft, kostet keinen
  Stern; Entscheidung Nutzer 02.10.2026, `PuzzleHint` in
  `lib/game/puzzle.dart`).
- Kein Content-Aufwand: unendlich viele Level aus dem Generator.

### C.5 Sparschwein (überarbeitet Juli 2026: Belohnung statt Kauf)

- Füllung: +1 Münze pro geräumter Linie (zusätzlich zur normalen Ökonomie,
  landet **nur** im Schwein).
- Kapazität: 500 (Stufe 1) → nach jedem Öffnen +500, max. 3000.
- Öffnen: **nur per freiwilligem Bonus-Video**, voll oder nicht (Entscheidung
  Nutzer 16.11.2026; bis dahin voll = gratis ausschütten). Kein IAP.
- UI: dezentes Icon auf Home mit Füllstand; Hinweis-Badge erst ab 80 % Füllung.
  **Nie** blockierend/Popup-Spam — Positionierung „entspannt" schützen.

### C.6 Starter-Paket

- Trigger: einmalig nach Runde 5 (genug Bindung, früh genug für Conversion).
- Inhalt: 1200 Münzen + Wood-Theme. Preis 1,99 € (`qubble_starter`).
- Anzeige: eine Karte auf dem Game-Over-Screen + Eintrag im Shop, 48 h gültig
  (lokaler Timer), danach dauerhaft weg — echte Knappheit, kein Fake-Countdown-Reset.

### C.7 Zusätzliche Rewarded-Platzierungen & Events

- **Münzen verdoppeln:** Game-Over-Screen, wenn `coinsEarnedThisRun > 0`:
  „Video ansehen → {n}×2 Münzen". Erwartbar höchstes Engagement.
- **Wochenend-Event (lokal, uhrbasiert):** Sa+So: Missions-Münzen ×2 und
  Daily-Belohnung ×2. Banner auf Home. Kein Server nötig — Gerätezeit reicht,
  Manipulation ist bei reinen Soft-Currency-Boni verschmerzbar.

### C.8 Juice-Pass II (Game Feel)

- Score-Popup am Clear-Ort („+120", floatet hoch, Theme-Farbe).
- Screen-Shake (subtil, 150 ms) ab 3 gleichzeitigen Linien.
- All-Clear: Konfetti-Partikel über das ganze Board + eigener Sound + Banner
  („BLITZBLANK! +300").
- Landen eines Teils: 80-ms-Squash (Scale 1.0→0.9→1.0).
- Combo-Sound-Eskalation: Tonhöhe steigt pro Combo-Stufe (bestehende SFX
  pitchen statt neue Assets).

### C.9 Achievements & Bestenlisten (Google Play Games)

- Kostenlos, kein eigener Server. Bestenlisten: „Endless-Highscore",
  „Längster Daily-Streak". ~12 Achievements (erste Runde, 10 Missionen,
  Level 10, 50er-Combo-Summe, All Clear, 7-Tage-Streak, …).
- 👤 DU: In der Play Console anlegen (IDs liefert Claude als Liste).
- iOS-Pendant (Game Center) erst beim App-Store-Gang.

### C.10 KPI-Ziele Phase 6 (zusätzlich zu Soft-Launch-KPIs)

| Metrik | Ziel |
|---|---|
| D30-Retention | ≥ 8 % |
| Notification-Opt-in | ≥ 45 % |
| Rewarded/DAU („verdoppeln" + Revive + Lucky) | ≥ 1,2 Views |
| Anteil Spieler mit ≥ 1 Booster-Einsatz/Woche | ≥ 25 % |
| Starter-Pack-Conversion (von Sehern) | ≥ 2 % |

---

## Anhang D — Spezifikation Phase 7 (verbindlich)

### D.1 Onboarding & erste Runde

**D.1.1 Kontextuelle Coach-Hints.** Einmalige, dezente Hinweis-Banner
(gleicher Stil wie die bestehenden Onboarding-Hints), ausgelöst durch das
erste Auftreten des jeweiligen Moments; danach nie wieder:

| Storage-Key | Auslöser | Text (DE) |
|---|---|---|
| `hint.combo` | erste aktive Combo | „Combo! Räume innerhalb von 3 Zügen weiter, dann bleibt sie" (**Text geändert 02.09.** — das Fenster zählt Züge, nicht Sekunden) |
| `hint.fever` | Fieber-Meter erstmals voll | „FIEBER! Doppelte Punkte, solange es glüht 🔥" |
| `hint.turnHow` | sobald das Tutorial durch ist, am Rundenstart (seit 15.11.2026; auch für alle bisherigen Spieler, weil der Dreh-Knopf weg ist) | „Tippe ein Teil an, um es zu drehen – oder halte es und tippe mit einem zweiten Finger" |
| `hint.rotation.v2` | erste Drehung, die eine Ladung kostet (nicht in den Gratis-Levels 1–2); bei einer Drehung im Halten erst nach dem Ablegen, damit das Brett unter dem Finger nicht springt | „Jedes Teil, das du drehst, kostet eine Drehung – danach dreht es sich frei" (bis 15.11.: `hint.rotation`, „Drehen kostet eine Ladung …") |
| `hint.booster` | erster Moment mit Guthaben ≥ Undo-Preis im Spiel | „Tipp: Unten kannst du Booster einsetzen 🪙" |

Logik (welcher Hint fällig ist) als pure-Dart-Helfer + Unit-Tests; die Keys
zentral in `storage.dart`.

**D.1.2 „Wie spielt man?"-Screen.** Statischer Screen, Abschnitte mit
Icon + 2–3 Zeilen: Platzieren, Reihen/Spalten räumen, Combo (in **Zügen**,
kein Timer), Tempo-Bonus, Fieber,
Booster (Preise aus `BoosterCosts` referenzieren, nicht hartkodieren), Daily
& Streak, Sparschwein. Keine Bilder-Assets (nur Icons/eigene Painter) —
lokalisierbar halten (Block 2).

**D.1.3 Sanfte erste Runde.** `GameSession` erhält Parameter
`earlyPhaseMoves` (Default 10 = Status quo, Anhang A.2 Regel 3). Beim
allerersten Endlos-Run (`lifetimeStats.games == 0`) übergibt der Controller
20. Daily bleibt IMMER Standard (kompetitiv, gleiche Bedingungen). Tests:
Gewichtung greift in Zug 11–20 nur im Erste-Runde-Modus.

### D.2 Lokalisierung

- Standard-Flutter-Weg: `l10n.yaml`, ARB im `lib/l10n/`, generierte
  `AppLocalizations`. `app_de.arb` ist die Quelle der Wahrheit.
- ALLE nutzersichtbaren Strings (Screens, Dialoge, Snackbars, Buttons,
  Notification-Texte) — Grep-Abnahme: kein deutsches Literal mehr in
  `lib/ui/` außerhalb der ARB-Dateien.
- Spielernamen, Zahlen, Emojis bleiben unübersetzt; Datumsformate via
  `intl` (`DateFormat.yMMMd(locale)`).
- Sprachwahl: `settings.locale` ∈ {`system`, `de`, `en`}; Default `system`.
- Store-Texte EN existieren bereits (`docs/STORE-LISTING.md`) — Wortlaut
  für App-Strings daran anlehnen.

### D.3 Daily-Politur

**D.3.1 Kalender.** Persistenz: `dailyDatesPlayed` als String-Liste von
Date-Keys (`YYYY-MM-DD`), beim Daily-Abschluss ergänzt, auf die letzten
**70 Einträge** gekappt (Anzeige braucht max. laufenden + Vormonat).
Screen: Monatsraster (Mo–So), gespielte Tage = Häkchen in Theme-Farbe,
heute umrandet; darunter Streak (🔥 n) und Daily-Bestwert (neuer
Storage-Key `dailyHighscore`). Kalender-Logik (Wochen eines Monats,
Markierungen) pure Dart + getestet.

**D.3.2 Teilen.** Button „Ergebnis teilen" am Daily-Game-Over (nur Daily).
Text-Format (kein Bild, kein Server):

```
Qubble Daily 21.07.2026
🧩 1.234 Punkte · 🔥 5 Tage
🟩🟩🟩⬜⬜
qubble.app → https://f6vp76ctbb-stack.github.io/Qubble/
```

Die 5 Quadrate = Score-Stufen (je 500 Punkte ein 🟩, max 5). Formatierung
pure Dart (`daily_share.dart`) + Tests; Versand via `share_plus` (BSD-3,
in `assets/CREDITS.md` NICHT nötig — kein Asset). Auf Web: Fallback
Zwischenablage + Snackbar.

**D.3.3 Countdown.** Auf der Daily-Karte, wenn heute gespielt:
„Nächstes Daily in HH:MM" (Mitternacht lokal; tickt minütlich nur bei
sichtbarem Home).

### D.4 Ökonomie- & Fairness-Absicherung

**D.4.1 Ökonomie-Korridor.** Testbot (immer erster legaler Zug, wie in
`monetization_test.dart`) über ≥ 50 Seeds im Endlos-Modus. Gemessen wird
der Durchschnitt der pro Runde verdienten Münzen (Live-Münzen inkl.
All-Clear-Bonus, OHNE Missionen/Daily/Level-Up). Verbindlicher Korridor:
**15–60 Münzen/Runde** (Booster-Preise 50–200 sollen nach 2–5 Runden
erreichbar sein, aber nicht geschenkt). Liegt der Wert außerhalb →
`kCoinsPerLine`/`kAllClearCoins`/Booster-Preise anpassen und die Änderung
im MASTERPLAN (A.3/C.1) nachziehen. Der Test dokumentiert den Messwert in
der Ausgabe.

**D.4.2 Fairness-Untergrenze.** Gleicher Bot, ≥ 100 Seeds: Ø Züge bis
Game Over **≥ 15** und 10.-Perzentil **≥ 8**. Schützt Rettungsregel &
Frühphasen-Gewichtung gegen Regressionen.

### D.5 Komfort & Zugänglichkeit

**D.5.1 Reduzierte Effekte.** `settings.reducedEffects` (Default false).
Wirkung: Partikelzahl ×0,4 (Clear-Bursts, Menü-Partikel, Konfetti), kein
Screen-Shake, Glow-/Blur-Effekte durch einfache Strokes ersetzt.
Zentral als Getter am Settings-Controller, Painter fragen ihn ab.

**D.5.2 Kontrast-Test.** Für jedes Theme in `kThemeCatalog` (per
`computeLuminance`): Kontrastverhältnis `textPrimary` vs. `background`
≥ 4,5:1; `placed` vs. `emptyCell` ≥ 2,0:1; `fever` vs. `boardBackground`
≥ 2,0:1. Verstöße → Farbwerte des Themes anpassen (nicht den Test).

**D.5.3 Haptik-Intensität.** `settings.hapticsLevel` ∈ {off, light,
strong}; ersetzt den Bool (Migration: true→strong, false→off). „Leicht"
mappt schwere Impacts auf leichte. `Haptics` bleibt einzige Anlaufstelle.

### D.6 Technik-Härtung

- Widget-Tests (Block 6) nutzen die bestehenden Fakes; Sparschwein-Dialoge
  über `SharedPreferences.setMockInitialValues` in die drei Zustände setzen.
- Performance: `RepaintBoundary` um `BoardView`, Partikel-Layer und Tray;
  danach `flutter build web --release` + Headless-Boot als Smoke-Check.
- Landscape/Tablet: Breakpoint 600 dp; Board zentriert mit
  `maxWidth = min(Breite, 480)`; Widget-Test mit `tester.view.physicalSize`
  in Portrait + Landscape ohne Overflow-Exceptions.

### D.7 Firebase-Backend (Nutzer-Entscheidung 22.07.2026)

**Grundsätze:** Nie ein sichtbarer Login (nur `signInAnonymously`, lazy beim
ersten Bestenlisten-Eintrag). Gameplay bleibt 100 % offline-fähig; Netz-
Features degradieren still. Kein E-Mail/Passwort, kein Firestore fürs
Gameplay.

**Analytics/Crashlytics:** `FirebaseAnalyticsBackend implements Analytics`
(bestehendes Interface, Events unverändert); Crashlytics via
`FlutterError.onError`/`PlatformDispatcher.onError`. Nur native Builds —
Web und Tests behalten `DebugAnalytics`/`NoopAnalytics`.
`firebase_options.dart` wird manuell aus der `google-services.json`
generiert (kein `flutterfire configure` nötig; Datei bleibt git-ignored,
die extrahierten Werte in `firebase_options.dart` sind öffentlich-harmlos
— Zugriffsschutz kommt aus den Security Rules, nicht aus Geheimhaltung).

**Bestenliste (Firestore):**
- Collection `leaderboard`, Dokument-ID = anonyme `uid`.
- Collection `names` (seit 1.4.0), Dokument-ID = Anzeigename, Feld `uid`:
  wer den Namen hält. Nur anlegen oder vom Halter löschen, nie ändern — so
  gibt es jeden Namen nur einmal; ein Bestenlisten-Eintrag braucht einen
  gehaltenen Namen.
- Felder: `name` (String, 2–14, `[A-Za-z0-9 _-]` und seit 29.09.2026
  lateinische Buchstaben mit Akzenten, `NameFilter.nameCharacters`), `score` (int, 1..1e8),
  `updatedAt` (serverTimestamp).
- Security Rules (`firebase/firestore.rules` im Repo; Nutzer kopiert sie in
  die Konsole): Lesen öffentlich; Schreiben nur eigenes Dokument
  (`request.auth.uid == docId`), Name/Score validiert, Score darf nur
  steigen. Anzeige: Top 50 nach `score desc`.
- Collection `puzzleLeaderboard` (seit 1.4.0): wie `leaderboard`, `score` =
  Rätsel-Sterne gesamt.
- Collection `dailyLeaderboard/{yyyy-mm-dd}/entries` (seit 1.5.0),
  Dokument-ID = `uid`: die gezählte Daily-Runde des Tages. Nur anlegen (ein
  Eintrag pro Spieler und Tag), nur für Tage nahe heute (`recentDay`), vom
  Besitzer löschbar. Platz per Zähl-Abfrage (`runAggregationQuery`).
- UI unverändert (Leaderboard-Screen markiert eigenen Namen); der
  Game-Over-Eintrag ersetzt den GitHub-Issue-Flow. Danach
  `leaderboard.yaml`-Action + Issue-Weg entfernen; `leaderboard.json`
  bleibt als Archiv liegen.
