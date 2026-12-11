# Asset-Credits & Lizenzen

Alle Assets sind entweder selbst erstellt oder CC0 (siehe CLAUDE.md).
Neue Assets hier mit Quelle und Lizenz eintragen.

## Audio (`assets/audio/`)

| Datei | Quelle | Lizenz |
|---|---|---|
| `place.wav` | Selbst synthetisiert (`scripts`-Generator, Sinus + Hüllkurve) | Eigenwerk / CC0 |
| `clear.wav` | Selbst synthetisiert | Eigenwerk / CC0 |
| `combo.wav` | Selbst synthetisiert | Eigenwerk / CC0 |
| `fever.wav` | Selbst synthetisiert | Eigenwerk / CC0 |
| `gameover.wav` | Selbst synthetisiert | Eigenwerk / CC0 |
| `music.wav` | Selbst synthetisiert (`scripts/gen_music.py`, Ambient-Loop aus Sinustönen) | Eigenwerk / CC0 |
| `levelup.wav` | Selbst synthetisiert (aufsteigendes C-Dur-Arpeggio) | Eigenwerk / CC0 |

Die WAV-Dateien wurden prozedural erzeugt (kurz, mono, 16-bit PCM; Effekte
22050 Hz, der Musik-Loop 24000 Hz — die halbe Ausgaberate der meisten
Handys, damit beim Hochrechnen keine hörbaren Spiegelfrequenzen entstehen; mit
8000 Hz rauschte der Loop leise, 12.10.2026; mit Attack/Release-Hüllkurve). Kein Fremdmaterial, damit keine Lizenzfragen.

## Grafik

Board, Teile und Effekte werden zur Laufzeit gezeichnet (CustomPaint) — keine
externen Grafik-Assets.

| Datei | Quelle | Lizenz |
|---|---|---|
| `assets/icon/icon.png` | Selbst erstellt (prozedural, Pillow) | Eigenwerk / CC0 |
| `assets/icon/icon_foreground.png` | Selbst erstellt (adaptiver Vordergrund) | Eigenwerk / CC0 |
| `assets/product_icons/*.png` | Selbst erstellt (`tool/product_icons.py`, Pillow; auf 144 px verkleinert) — dieselben Motive wie die Produkt-Icons der Play Console | Eigenwerk / CC0 |

Aus diesen Quellen generiert `flutter_launcher_icons` die Android-Mipmaps und
das iOS-AppIcon-Set.

## Schrift

| Datei | Quelle | Lizenz |
|---|---|---|
| `assets/fonts/Nunito.ttf` | Nunito (Vernon Adams, Cyreal, Jacques Le Bailly) via Google Fonts | SIL Open Font License 1.1 |

Nunito ist unter der **SIL OFL 1.1** frei nutzbar (auch kommerziell,
Einbettung erlaubt). Variable Schrift — eine Datei deckt alle Gewichte ab.
Lizenztext: https://openfontlicense.org. Die OFL verlangt, dass Copyright-Hinweis
und Lizenz mit der Schrift mitgeliefert werden: `assets/fonts/OFL.txt` liegt im
App-Bundle und steht unter Einstellungen → Lizenzen (seit 1.5.3).

### Nur für Store-Grafiken (nicht in der App)

Die Screenshot-Werkzeuge (`tool/generate_screenshots.dart`,
`tool/caption_screenshots.py`, `tool/feature_graphic.py`) rendern mit fünf
Systemschriften, die **nicht** gebündelt werden — sie stecken nur als
gezeichnete Pixel in den PNGs unter `store-assets/`:

| Schrift | Wofür | Quelle | Lizenz |
|---|---|---|---|
| Noto Sans CJK (Regular, Bold) | Japanisch, Koreanisch und Chinesisch (für Chinesisch der SC- bzw. TC-Schnitt, `tool/extract_cjk_faces.py`) — Nunito hat keine Kana/Kanji/Hangul; Android zeichnet diese Texte im AOSP-Standard ebenfalls in Noto Sans CJK (Hersteller können eigene Schriften nutzen) | Debian/Ubuntu-Paket `fonts-noto-cjk` | SIL OFL 1.1 (laut `/usr/share/doc/fonts-noto-cjk/copyright`) |
| Noto Sans Thai (Regular, Bold) | Thai — Nunito hat keine Thai-Zeichen; Android zeichnet Thai im AOSP-Standard ebenfalls in Noto Sans Thai | Debian/Ubuntu-Paket `fonts-noto-core` | SIL OFL 1.1 (laut `/usr/share/doc/fonts-noto-core/copyright`) |
| Noto Sans Arabic (Regular, Bold) | Arabisch — Nunito hat keine arabischen Zeichen; auf dem Handy zeichnet die Systemschrift | Debian/Ubuntu-Paket `fonts-noto-core` | SIL OFL 1.1 (laut `/usr/share/doc/fonts-noto-core/copyright`) |
| Noto Sans Devanagari (Regular, Bold) | Hindi — Nunito hat keine Devanagari-Zeichen; auf dem Handy zeichnet die Systemschrift | Debian/Ubuntu-Paket `fonts-noto-core` | SIL OFL 1.1 (laut `/usr/share/doc/fonts-noto-core/copyright`) |
| Noto Color Emoji | Emojis in den Screenshots | Debian/Ubuntu-Paket `fonts-noto-color-emoji` | Schriftdatei SIL OFL 1.1 (laut Paket-`copyright`) |

### Nur für Social-Videos (nicht in der App)

| Was | Wofür | Quelle | Lizenz |
|---|---|---|---|
| KI-Stimme Kokoro v1.0, Stimme `af_heart` (`tool/solo_dev_voice.py`) | Sprecherstimme der Solo-Dev-Clips (`store-assets/video/qubble-solodev-*.mp4`), als KI gekennzeichnet | Bibliothek `kokoro-onnx` (PyPI); Modelldateien `kokoro-v1.0.onnx`, `voices-v1.0.bin` aus den GitHub-Releases von `thewh1teagle/kokoro-onnx` (`model-files-v1.0`) | Bibliothek MIT, Modell Apache 2.0 |
