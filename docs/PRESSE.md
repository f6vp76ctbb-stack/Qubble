# Presse und Communities — Texte

Stand 04.12.2026. Nachschlagewerk mit fertigen Texten; was du damit tust
(schicken, posten), steht in `ANLEITUNG.md` 8. Plan: `docs/WACHSTUM.md` §1b,
Zeile 9.

- **Pressemappe Deutsch:** <https://f6vp76ctbb-stack.github.io/Qubble/presse.html>
  (`web/presse.html`)
- **Press kit English:** <https://f6vp76ctbb-stack.github.io/Qubble/press.html>
  (`web/press.html`)

Beide Seiten zeigen Fakten, Kurztext, Bilder (direkt aus `store-assets/`, frei
für Berichte) und Kontakt. Alle Angaben stammen aus dem Store-Eintrag und dem
Spiel selbst; Zahlen wie „11 Themes, 22 Block-Skins" sind die des
Designs-Bildschirms. `test/published_links_test.dart` prüft, dass jedes
verlinkte Bild im Repo liegt.

## Links mit Herkunft

Jeder Kanal hat einen eigenen Play-Link. Das `referrer` trägt UTM-Angaben wie
die Teilen-Links im Spiel; so zeigen die Play-Berichte, woher Installationen
kamen.

| Kanal | Link |
|---|---|
| Pressemappe | `https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dpresse%26utm_medium%3Dpresskit` |
| Mails an Blogs | `https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dpresse%26utm_medium%3Dmail` |
| r/AndroidGaming | `https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dreddit%26utm_medium%3Dandroidgaming` |
| r/playmygame | `https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dreddit%26utm_medium%3Dplaymygame` |
| r/IndieGaming | `https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dreddit%26utm_medium%3Dindiegaming` |

Trailer: deutsch <https://www.youtube.com/watch?v=cf_lFxchW0s>, englisch
<https://www.youtube.com/watch?v=A6713uvvg4g> (die Vorschauvideos aus dem
Store-Eintrag, `store-assets/listing/*/video.txt`).

---

## 1 · Mail an deutsche Tech-Blogs

Einzeln schicken, nicht alle in eine Mail. Das Winter-Event ist der Anlass —
also vor dem 14. Januar.

**Betreff:** Qubble – Block-Puzzle mit Haustier, ohne erzwungene Werbung
(Winter-Event bis 14. Januar)

```
Hallo zusammen,

ich entwickle unter dem Namen Thinkube das Block-Puzzle Qubble für Android
und möchte es euch kurz vorstellen – vielleicht passt es zu euch.

Am Rand des Bretts sitzt ein kleines Haustier, ein Qubbie. Räumt man eine
Reihe, fliegt es sie entlang – mit Feuer, Frost oder Blitz – und es wächst
mit jeder Reihe. Qubbies sind reine Optik: Sie ändern weder Punkte noch
Teile.

Außerdem:
- keine erzwungene Werbung: keine Interstitials, keine Banner; Videos laufen
  nur, wenn man sie selbst antippt
- spielt offline, ohne Konto
- tägliche Challenge mit denselben Teilen für alle, Rätsel-Modus mit
  geprüften Levels
- bis 14. Januar ein Winter-Event: Geschenk-Kalender mit zwölf Türchen,
  alles gratis, kein Video

Google Play: https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dpresse%26utm_medium%3Dmail
Trailer: https://www.youtube.com/watch?v=cf_lFxchW0s
Pressemappe mit Bildern: https://f6vp76ctbb-stack.github.io/Qubble/presse.html
Ohne Android-Gerät im Browser: https://f6vp76ctbb-stack.github.io/Qubble/

Bei Fragen antworte ich gern.

Viele Grüße
Thinkube
thinkube@outlook.de
```

### Wohin

Die Seiten der Blogs waren von dieser Umgebung aus **nicht abrufbar** (das
Netz der Cloud-Umgebung sperrt sie). Was hier steht, stammt aus Suchauszügen
vom 04.12.2026 — die Adresse vor dem Schicken auf der verlinkten Seite selbst
nachsehen.

| Blog | Weg | Stand |
|---|---|---|
| mobiFlip | Formular „Tipp einsenden" (<https://www.mobiflip.de/?p=113887>) oder die Presse-Adresse `presse@mobiflip.de` von der Seite „Über mobiFlip" (<https://www.mobiflip.de/ueber-uns/>) | Suchauszug |
| Caschys Blog | Impressum <https://stadt-bremerhaven.de/impressum/> | Suchauszüge nennen widersprüchliche Adressen — hier deshalb keine |
| GIGA | Kontaktseite <https://www.giga.de/kontakt/> | Inhalt nicht geprüft |
| nextpit | Impressum <https://www.nextpit.de/impressum> | kein Tipp-Formular gefunden |

Zusätzlich möglich, nicht im Plan: das Unterforum „App-Vorstellungen" bei
Android-Hilfe.de (<https://www.android-hilfe.de/forum/app-vorstellungen.1351/>),
in dem Entwickler eigene Apps vorstellen. Regeln dort nicht geprüft; braucht
ein Konto. Als Text passt die Mail oben ohne Anrede und Gruß.

---

## 2 · Reddit (Englisch)

**Die Regeln sind nicht geprüft.** reddit.com ist von hier weder abrufbar
noch durchsuchbar. Was bekannt ist, ist aus zweiter Hand:

- r/AndroidGaming: Eigenwerbung laut Verzeichnis nur mit „[DEV]" im Titel und
  mit Mindestalter und Karma des Kontos
  ([ReplyHey](https://www.replyhey.com/subreddits/androidgaming)).
- r/playmygame: das Spiel muss kostenlos spielbar sein, der Beitrag muss es
  beschreiben, ein Beitrag pro Monat — aus Beiträgen im Subreddit von 2022
  („How to avoid having your posts removed"), gelesen über Spiegelseiten;
  kann sich geändert haben.
- r/IndieGaming: nichts Belastbares gefunden.

Vor dem Posten die Seitenleiste jedes Subreddits lesen und Titel oder Form
anpassen. Nicht alle drei am selben Tag.

### r/AndroidGaming

**Titel:** [DEV] I made a block puzzle where a little pet flies along every
line you clear – no forced ads, plays offline

```
Hi everyone! I'm the developer of Qubble, a free block puzzle for Android.

The twist: a small pet, a Qubbie, sits on the edge of the 8×8 board. When you
clear a line, it flies along it – with fire, frost or lightning – and it grows
with every line. Qubbies are purely cosmetic: they never change your score or
your pieces.

What else is in it:
- No interstitials, no banners. Videos only run when you tap them yourself,
  for example to double your coins.
- Plays fully offline, no account.
- A daily challenge with the same pieces for everyone, and a puzzle mode
  where a solver checks every level.
- Until January 14 there's a winter event: a gift calendar with twelve doors,
  all free.

[Google Play](https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dreddit%26utm_medium%3Dandroidgaming) · [Trailer](https://www.youtube.com/watch?v=A6713uvvg4g)

I'd love to hear what you think – what would keep you playing, and what gets
in the way?
```

### r/playmygame

**Titel:** Qubble – a block puzzle where a pet flies along the lines you
clear (Android + browser, free)

```
Qubble is a free block puzzle: drag pieces onto an 8×8 board, full rows and
columns clear, and the run is over only when nothing fits any more. A small
pet, a Qubbie, sits on the edge of the board and flies along every line you
clear – with fire, frost or lightning. It hatches from an egg while you play
and grows with every line.

There's a daily challenge with the same pieces for everyone, a puzzle mode
with solver-checked levels, and no forced ads: videos only run when you tap
them.

Play it for free on [Google Play](https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dreddit%26utm_medium%3Dplaymygame)
or [in the browser](https://f6vp76ctbb-stack.github.io/Qubble/) (no install,
no purchases).

Feedback welcome, especially on the first few minutes: is it clear what to do?
```

### r/IndieGaming

**Titel:** My block puzzle has a pet that burns, freezes or zaps every line
you clear

```
Hi! Qubble is my block puzzle for Android. A small pet sits on the edge of the
board, and when you clear a line it flies along it – some with fire, others
with frost or lightning. Pets are purely cosmetic and grow with every line you
clear together.

It plays offline, has a daily challenge and a puzzle mode, and no forced ads –
videos only run when you tap them.

[Google Play](https://play.google.com/store/apps/details?id=com.thinkube.qubble&referrer=utm_source%3Dreddit%26utm_medium%3Dindiegaming) · [Trailer](https://www.youtube.com/watch?v=A6713uvvg4g)

Happy to hear what you think.
```

---

## Was in keinem Text steht, mit Grund

- „Werbefrei": stimmt nicht — es gibt freiwillige Videos. Immer „keine
  erzwungene Werbung".
- Downloadzahlen, Bewertungen, Ränge: ändern sich und sind noch klein.
- Belohnungen fürs Teilen, Bewerten oder Einladen: gibt es nicht und werden
  nicht versprochen (`docs/WACHSTUM.md` „Was wir nicht tun").
- Der LinkedIn-Post gehört zum Feierabend Rechner (Plan dort, Zeile 5) und
  kommt mit dessen Punkt in `MASTERPLAN.md` Phase 10.
