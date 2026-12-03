#!/usr/bin/env python3
"""Turns the raw app captures into finished Play Store screenshots.

    flutter test tool/generate_screenshots.dart   # writes store-assets/raw/<locale>/
    python3 tool/caption_screenshots.py           # writes store-assets/<locale>/

The winter event's set (WINTER_FRAMES), from the captures the generator
writes with QUBBLE_SEASON=winter:

    python3 tool/caption_screenshots.py --winter  # writes store-assets/winter/<locale>/

Four languages, the ones whose store listing is kept by hand (owner,
09.11.2026): English, German, Spanish, Portuguese. Every other store language
is translated by the Play Console and shows the English pictures.

Three things drive the design, all from looking at what the frames were
actually selling:

1. **Lead with what no other block puzzle has.** The first frame is a Qubbie
   flying along the row it is clearing; the third is the nest, the screen
   where they are collected.

2. **Crop to the board.** A frame that shrinks the whole screen into a card
   leaves a block ~16 px wide in the search-results thumbnail that most people
   ever see. The generator writes the exact board rect next to each PNG, so
   the crop is measured, not guessed.

3. **Show the clear.** The captures are taken mid-burst, so these frames carry
   particles, a floating score and a lit combo instead of a settled board.

The background is a plate, generated here from the theme's own palette; if
`store-assets/plates/<stem>.png` exists it is used instead. The app UI itself
is never repainted — Play's store-listing policy wants screenshots that depict
the real app, so the pixels of the board and of every Qubbie come from the app
and nothing else.

What Google asks of a screenshot is in "Add preview assets to showcase your
app" (support.google.com/googleplay/android-developer/answer/9866151, read
14.11.2026), under "Highly recommended" — not following it does not take the
listing down, it costs the places where Google recommends games:

* "Taglines should not take up more than 20% of the image." The build
  measures the text it adds and stops above that (MAX_TEXT_SHARE), and the
  headline block has to end inside the top fifth of the frame.
* "Prioritize UI in the first three screenshots": frames 1 to 3 are the
  board, the board and the nest screen.
* No "Best", "#1", "Top", "New", "Discount", "Sale", "Million Downloads" and
  no "Download now" / "Play now": test/store_listing_test.dart reads CAPTIONS.
* No device frame, no hand, no finger.

Requires Pillow (`pip install Pillow`) and the app font in assets/fonts.
"""

from __future__ import annotations

import json
import os
import re
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

RAW_DIR = "store-assets/raw"
OUT_DIR = "store-assets"
PLATE_DIR = "store-assets/plates"

# Where the captures are read from, first match wins. The winter set
# (use_winter) renders only the frames that change for the event and takes
# every other capture — the design tiles, quests and achievements — from the
# standard set.
_RAW_DIRS = [RAW_DIR]


def use_winter() -> None:
    """Switch to the winter event's set: its own captures first, the
    finished frames to store-assets/winter/<locale>/."""
    global OUT_DIR
    _RAW_DIRS[:] = ["store-assets/raw-winter", RAW_DIR]
    OUT_DIR = "store-assets/winter"


def raw_path(locale: str, name: str) -> str:
    """A capture of [locale], from the first set that has it."""
    for base in _RAW_DIRS:
        path = os.path.join(base, locale, name)
        if os.path.exists(path):
            return path
    return os.path.join(_RAW_DIRS[0], locale, name)
FONT = "assets/fonts/Nunito.ttf"

# Play Store phone screenshot: 9:16, 1080 px on the short edge.
W, H = 1080, 1920

MARGIN = 72
TEXT = (245, 247, 255)
MUTED = (168, 174, 205)

# Nunito ships as a variable font whose default instance is Light (200) — far
# too thin for a store headline. Pick the weights explicitly.
HEADLINE_WEIGHT = 800
SUB_WEIGHT = 500


# (background, accent) of every theme, read straight from lib/ui/theme.dart so
# every frame agrees with the app it shows — and a new theme needs no copy here.
def _theme_palette() -> dict[str, tuple[tuple[int, int, int], tuple[int, int, int]]]:
    src = open("lib/ui/theme.dart", encoding="utf-8").read()
    src = src[src.index("const List<ThemeEntry> kThemeCatalog"):]
    named = {"kDefaultThemeId": "classic", "kHalloweenThemeId": "pumpkin",
             "kWinterThemeId": "xmas"}

    def rgb(chunk, field):
        value = re.search(field + r":\s*Color\(0x[0-9A-Fa-f]{2}([0-9A-Fa-f]{6})\)", chunk)
        h = value.group(1)
        return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))

    palette = {}
    for chunk in src.split("ThemeEntry(")[1:]:
        raw = re.search(r"id:\s*('(\w+)'|(\w+))", chunk)
        theme_id = raw.group(2) or named[raw.group(3)]
        palette[theme_id] = (rgb(chunk, "background"), rgb(chunk, "placed"))
    return palette


PALETTE = _theme_palette()

# stem -> (layout, theme, source capture, keep the header band above the board)
#
# The order is the pitch (owner, 09.11.2026: the pets go on the pictures;
# 16.11.2026: "sinnvoller verteilt", quests and achievements in one frame,
# the puzzle frame out): what is different (1), what it feels like (2), what
# there is to collect (3, 4), how deep the play goes (5), what there is to
# earn (6), and why to come back and stay (7, 8). One frame, one reason —
# the skins frame went into the design mosaic, whose numbers already count
# them.
#
# The header carries score and best. Only the Daily Challenge takes it: there
# the booster bar is hidden and the band above the board crops clean — and it
# is where the Qubbie sits when it is not in the air.
FRAMES = [
    ("1-qubbie", "hero", "classic", "qubbie", False),
    ("2-clear", "hero", "candy", "clear", False),
    ("3-qubbies", "screen", "aurora", "nest", False),
    ("4-designs", "mosaic", "sunset", None, False),
    ("5-combo", "hero", "neon", "combo", True),
    ("6-rewards", "duo", "sunset", None, False),
    ("7-daily", "hero", "glacier", "daily", True),
    ("8-offline", "screen", "classic", "home", False),
]

# The winter event's set (01.12.–14.01., lib/game/winter_event.dart), up in
# the store while the event runs and down after it (ANLEITUNG.md): Google
# asks that "Time-bound content (like holiday-specific updates) should be
# swapped in and out in a timely manner" (preview-assets page, read
# 03.12.2026). Every player sees the app this way then — the winter look,
# the winter hat on every Qubbie, the gift calendar — so this is the app as
# it is, not a promise. No caption names a date: the same page asks to
# "avoid time-sensitive tagline".
#
# What changes: the opener and the home screen in the winter look, the gift
# calendar second — real UI, as Google wants in the first three — and the
# hats wherever a Qubbie is. The Daily frame makes room for the calendar,
# which is the reason to come back while the event runs. Every other frame
# is the standard one, with the standard caption: the last field names the
# frame whose caption, crop and Qubbie it takes.
WINTER_FRAMES = [
    ("1-qubbie", "hero", "xmas", "qubbie", False, "1-qubbie"),
    ("2-calendar", "screen", "xmas", "calendar", False, "2-calendar"),
    ("3-qubbies", "screen", "xmas", "nest", False, "3-qubbies"),
    ("4-clear", "hero", "candy", "clear", False, "2-clear"),
    ("5-designs", "mosaic", "sunset", None, False, "4-designs"),
    ("6-combo", "hero", "neon", "combo", True, "5-combo"),
    ("7-rewards", "duo", "sunset", None, False, "6-rewards"),
    ("8-offline", "screen", "xmas", "home", False, "8-offline"),
]

# The winter look's block colour is snow white, the colour of the captions;
# its gold (theme.dart, `fever`) carries the accent instead. The light
# behind the board is the calendar's ice blue (winter_calendar_screen.dart):
# gold there turned the night sky brown.
ACCENT = {"xmas": (0xFF, 0xC9, 0x4D)}
PLATE_GLOW = {"xmas": (0x8F, 0xD3, 0xFF)}

# Top of the header band, in capture pixels: below the coin chip, above SCORE.
HEADER_TOP = 125

# The tiles of the design frames, in reading order. Raw captures from
# tool/generate_screenshots.dart; their labels are the names the app shows
# (store-assets/raw/<locale>/designs.json), never typed in here.
MOSAIC = [f"look-{i}" for i in range(1, 10)]

# The quests-and-achievements frame: two pieces of the real Quests screen,
# one per tab, each a box in capture pixels (1080 × 1920), measured on the
# captures' card edges. The quests piece is today's card with two quests
# ticked off; the achievements piece is the counter and the first stage
# waiting to be collected. Each piece ends on a card's own edge.
DUO = {
    "6-rewards": (("quests", (40, 345, 1040, 1240)),
                  ("achievements", (40, 340, 1040, 1102))),
}
# What frame 2 shows, named under the headline (generate_screenshots.dart).
CLEAR_LOOK = {"theme": "candy", "skin": "jelly", "burst": "confetti"}
# The Qubbie a gameplay frame shows again, large, in the space under the
# board: it is the one flying in that capture. At thumbnail size the one on
# the board is a few pixels; this one is what a browser sees. Its name stands
# next to it and nothing else — every further line is text the frame adds.
MASCOT = {"1-qubbie": "funki", "2-clear": "kiki"}

# Google: "Taglines should not take up more than 20% of the image." Measured
# two ways, and both have to hold: the share of the frame covered by the
# lines of text added here (each line's box, padded), and the headline block
# ending inside the top fifth.
MAX_TEXT_SHARE = 0.20
TEXT_PAD = 10

# Every claim here has to survive a reading of the code, because a screenshot
# that overstates the app is a Misrepresentation case, not a marketing choice
# (test/store_claims_test.dart reads this file).
#
# * "play along": a Qubbie flies along a cleared line and never touches score
#   or pieces (lib/ui/state/pet_controller.dart). No frame says it helps.
# * "{pets} Qubbies", "after run {firstEggAfterRuns}": filled from the catalog
#   by the generator, like every other number.
# * "multiplies": clears inside the combo window raise the combo multiplier
#   (1.0, 1.5, 2.0 … up to 4.0, lib/game/scoring.dart).
# * "coins, diamonds and animated skins": quests pay coins, a finished set
#   of them diamonds, and the animated skins are achievement rewards only
#   (lib/game/quests.dart, BlockSkin.achievementId).
# * "One move" rather than "one tap": pieces are dragged.
# * "Videos only when you tap them": rewarded only, no video starts by itself
#   (lib/monetization/ads.dart). "Plays offline": the game needs no
#   connection (CLAUDE.md, "komplett offline").
# * No frame says free, best, new or number one (Google's preview-assets
#   page and metadata policy), and none looks or reads like a children's app:
#   the board stays the largest thing in every gameplay frame
#   (docs/HAUSTIERE.md §8.1).
CAPTIONS = {
    "en": {
        "1-qubbie": ("Pets that\nplay along.", "Clear a line and your Qubbie flies in"),
        "2-clear": ("Fill a line.\nWatch it blow.", "Shown:"),
        "3-qubbies": ("{pets} Qubbies\nto hatch", "Your first one comes after run {firstEggAfterRuns}"),
        "4-designs": ("Your board.\nYour style.", "Mix and match themes, skins and accessories"),
        "5-combo": ("Chain your\nclears.", "Clear after clear multiplies your points"),
        "6-rewards": ("Quests &\nachievements", "Earn coins, diamonds and animated skins"),
        "7-daily": ("Every day,\na different board", "Same puzzle for everyone. Build a streak."),
        "8-offline": ("No forced ads.\nEver.", "Videos only when you tap them. Plays offline."),
    },
    "de": {
        "1-qubbie": ("Haustiere, die\nmitspielen.", "Räum eine Reihe, und dein Qubbie fliegt los"),
        "2-clear": ("Reihe voll.\nReihe weg.", "Im Bild:"),
        "3-qubbies": ("{pets} Qubbies\nzum Ausbrüten", "Dein erstes kommt nach Runde {firstEggAfterRuns}"),
        "4-designs": ("Dein Brett.\nDein Stil.", "Themes, Skins und Zubehör nach Lust kombinieren"),
        "5-combo": ("Combos\nzünden.", "Reihe um Reihe multipliziert deine Punkte"),
        "6-rewards": ("Quests &\nErfolge", "Verdien Münzen, Diamanten und animierte Skins"),
        "7-daily": ("Jeden Tag\nein anderes Brett", "Für alle dasselbe Puzzle. Bau deine Serie."),
        "8-offline": ("Keine Zwangs-\nwerbung.", "Videos nur, wenn du sie antippst. Läuft offline."),
    },
    "es": {
        "1-qubbie": ("Mascotas que\njuegan contigo.", "Limpia una fila y tu Qubbie la recorre volando"),
        "2-clear": ("Llena una fila.\nMira cómo estalla.", "En la imagen:"),
        "3-qubbies": ("{pets} Qubbies\npara criar", "El primero llega tras la partida {firstEggAfterRuns}"),
        "4-designs": ("Tu tablero.\nTu estilo.", "Combina temas, skins y accesorios a tu gusto"),
        "5-combo": ("Encadena\ncombos.", "Limpieza tras limpieza, tus puntos se multiplican"),
        "6-rewards": ("Misiones\ny logros", "Gana monedas, diamantes y skins animados"),
        "7-daily": ("Cada día,\nun tablero distinto", "El mismo desafío para todos. Construye tu racha."),
        "8-offline": ("Sin anuncios\nobligatorios. Nunca.", "Videos solo si tú los tocas. Se juega sin conexión."),
    },
    "pt": {
        "1-qubbie": ("Mascotes que\njogam junto.", "Limpe uma fileira e seu Qubbie sai voando"),
        "2-clear": ("Complete a fileira.\nVeja explodir.", "Na imagem:"),
        "3-qubbies": ("{pets} Qubbies\npara criar", "O primeiro chega depois da partida {firstEggAfterRuns}"),
        "4-designs": ("Seu tabuleiro.\nSeu estilo.", "Combine temas, skins e acessórios do seu jeito"),
        "5-combo": ("Encadeie\ncombos.", "Limpeza após limpeza, seus pontos multiplicam"),
        "6-rewards": ("Missões e\nconquistas", "Ganhe moedas, diamantes e skins animadas"),
        "7-daily": ("Todo dia, um\ntabuleiro diferente", "O mesmo desafio para todos. Crie sua sequência."),
        "8-offline": ("Sem anúncios\nobrigatórios. Nunca.", "Vídeos só quando você toca. Funciona offline."),
    },
}

# The one frame only the winter set has. "{doors}" is the calendar's door
# count (kWinterDoors), and every door holds a gift (kWinterGifts). The first
# finished run of a day opens the next door — a day without a run loses
# nothing, so the line says what opens a door, not that every day must be
# played.
WINTER_CAPTIONS = {
    "en": {"2-calendar": ("{doors} doors,\n{doors} gifts", "One run a day opens the next door")},
    "de": {"2-calendar": ("{doors} Türchen,\n{doors} Geschenke", "Eine Runde am Tag öffnet das nächste Türchen")},
    "es": {"2-calendar": ("{doors} puertas,\n{doors} regalos", "Una partida al día abre la siguiente puerta")},
    "pt": {"2-calendar": ("{doors} portas,\n{doors} presentes", "Uma partida por dia abre a próxima porta")},
}

# The numbers the captions were written for. They come from the catalogs
# (designs.json); when one changes, a number word next to it may have to
# change with it ("1 Qubbie" is not "1 Qubbies"), so the build stops until
# the captions have been read again.
WRITTEN_FOR = {"themes": 11, "skins": 22, "animated": 11, "accessories": 6,
               "bursts": 6, "pets": 9, "firstEggAfterRuns": 3}
# The winter set counts the calendar's doors as well.
WINTER_WRITTEN_FOR = {**WRITTEN_FOR, "doors": 12}


def text_length(draw, text: str, font) -> float:
    return draw.textlength(text, font=font)


# Where this frame's added text sits: one padded box per line, collected by
# draw_text and measured by text_share. Text inside a capture is the app's
# own and does not count — it never passes through here.
_TEXT_BOXES: list[tuple[int, int, int, int]] = []


def draw_text(draw, xy, text: str, font, fill) -> None:
    draw.text(xy, text, font=font, fill=fill)
    left, top, right, bottom = draw.textbbox(xy, text, font=font)
    _TEXT_BOXES.append((round(left) - TEXT_PAD, round(top) - TEXT_PAD,
                        round(right) + TEXT_PAD, round(bottom) + TEXT_PAD))


def text_share() -> float:
    """How much of the frame the text added so far covers, 0..1."""
    mask = Image.new("L", (W, H), 0)
    draw = ImageDraw.Draw(mask)
    for box in _TEXT_BOXES:
        draw.rectangle(box, fill=255)
    return mask.histogram()[255] / (W * H)


def _weighted(size: int, weight: int) -> ImageFont.FreeTypeFont:
    """Nunito at an explicit weight on its variable-font axis."""
    font = ImageFont.truetype(FONT, size)
    try:
        font.set_variation_by_axes([weight])
    except (AttributeError, OSError):
        pass  # Static build of the font, or a Pillow without variation support.
    return font


def _mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def plate(stem: str, theme: str, accent=None) -> Image.Image:
    """The background behind everything.

    A picture at `store-assets/plates/<stem>.png` wins; otherwise build one
    from the theme's own background colour: a vertical gradient with a wide,
    soft glow in the accent colour sitting where the board will land, so the
    board reads as lit rather than pasted onto a flat field.
    """
    external = os.path.join(PLATE_DIR, f"{stem}.png")
    if os.path.exists(external):
        img = Image.open(external).convert("RGB")
        return img.resize((W, H), Image.LANCZOS) if img.size != (W, H) else img

    base, placed = PALETTE[theme]
    accent = PLATE_GLOW.get(theme, accent or placed)
    top = _mix(base, (0, 0, 0), 0.35)
    bottom = _mix(base, (255, 255, 255), 0.06)
    column = Image.new("RGB", (1, H))
    px = column.load()
    for y in range(H):
        px[0, y] = _mix(top, bottom, y / (H - 1))
    canvas = column.resize((W, H), Image.BILINEAR)

    # Soft accent glow, low opacity — enough to lift the board off the plate
    # without turning the frame into a light show.
    glow = Image.new("RGB", (W, H), (0, 0, 0))
    ImageDraw.Draw(glow).ellipse(
        [(-W * 0.20, H * 0.28), (W * 1.20, H * 0.94)], fill=accent
    )
    glow = glow.filter(ImageFilter.GaussianBlur(190))
    return Image.blend(canvas, Image.blend(canvas, glow, 0.22), 1.0)


def board_rect(locale: str, stem: str) -> tuple[int, int, int, int] | None:
    """The board's pixel rect, as measured by the generator."""
    path = raw_path(locale, f"{stem}.json")
    if not os.path.exists(path):
        return None
    r = json.load(open(path))
    return (r["x"], r["y"], r["w"], r["h"])


def crop_board(
    img: Image.Image, rect, pad_ratio: float = 0.06, header: bool = False,
    pad_top: float | None = None,
) -> Image.Image:
    """The board plus a little of its surroundings.

    The particle burst throws well past the board's own edge; cropping tight to
    the rect would slice the celebration in half. With [header] the crop starts
    high enough to take the score row in as one contiguous piece of the real
    screen — nothing is cut out of the middle — and with it the Qubbie that
    sits on the board's top edge.
    """
    x, y, w, h = rect
    pad = round(w * pad_ratio)
    # [pad_top] keeps the crop below the bars that sit right above the board.
    above = pad if pad_top is None else round(w * pad_top)
    top = HEADER_TOP if header else max(0, y - above)
    # Less room below than above: the tray sits directly under the board, and a
    # symmetric pad slices the top off its pieces, which looks like a rendering
    # fault rather than a crop.
    bottom = min(img.height, y + h + round(pad * 0.45))
    box = (
        max(0, x - pad),
        min(top, max(0, y - above)),
        min(img.width, x + w + pad),
        bottom,
    )
    return img.crop(box)


def rounded(img: Image.Image, radius: int) -> Image.Image:
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [(0, 0), (img.width - 1, img.height - 1)], radius=radius, fill=255
    )
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def shadow_paste(canvas: Image.Image, art: Image.Image, x: int, y: int, radius: int):
    """Drops [art] onto [canvas] with a soft contact shadow underneath."""
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [(x, y + 20), (x + art.width, y + art.height + 20)],
        radius=radius,
        fill=(0, 0, 0, 150),
    )
    canvas = Image.alpha_composite(
        canvas.convert("RGBA"), shadow.filter(ImageFilter.GaussianBlur(30))
    )
    canvas.paste(art, (x, y), art)
    return canvas


def wrap(draw, text: str, font, max_width: int) -> list[str]:
    """Greedy word wrap, honouring explicit newlines in the caption."""
    lines = []
    for paragraph in text.split("\n"):
        line = ""
        for word in paragraph.split():
            probe = f"{line} {word}".strip()
            if text_length(draw, probe, font) <= max_width or not line:
                line = probe
            else:
                lines.append(line)
                line = word
        lines.append(line)
    return lines


def draw_caption(canvas, headline, subline, accent, size=100):
    """Headline block at the top, with an accent rule under it.

    Top-stacked and large on purpose: most people only ever see the frame as a
    ~200 px thumbnail, where a bottom caption in body-copy sizes is a grey
    smudge. Shrinks the type rather than breaking a line the copy did not.

    The whole block — headline and the one line under it — ends inside the
    top fifth of the frame (MAX_TEXT_SHARE). A subline that needs a second
    line is too long: it is shortened in CAPTIONS, not wrapped here.
    """
    draw = ImageDraw.Draw(canvas)
    # The copy sets its own line breaks. Another one from the wrap leaves a
    # word dangling on a line of its own and pushes the art down, so the type
    # shrinks first, and past the smallest size the copy has to get shorter.
    written = headline.count("\n") + 1
    while size > 56:
        font = _weighted(size, HEADLINE_WEIGHT)
        lines = wrap(draw, headline, font, W - 2 * MARGIN)
        if len(lines) <= written:
            break
        size -= 4
    font = _weighted(size, HEADLINE_WEIGHT)
    lines = wrap(draw, headline, font, W - 2 * MARGIN)
    if len(lines) > written:
        sys.exit(f"{headline!r} wraps to {len(lines)} lines, written as "
                 f"{written} — shorten it in CAPTIONS")

    y = 76
    for line in lines:
        draw_text(draw, (MARGIN, y), line, font, TEXT)
        y += round(size * 1.1)

    y += 12
    sub_size = 40
    sub_font = _weighted(sub_size, SUB_WEIGHT)
    while sub_size > 32 and text_length(draw, subline, sub_font) > W - 2 * MARGIN:
        sub_size -= 2
        sub_font = _weighted(sub_size, SUB_WEIGHT)
    if text_length(draw, subline, sub_font) > W - 2 * MARGIN:
        sys.exit(f"{subline!r} does not fit on one line — shorten it in CAPTIONS")
    draw_text(draw, (MARGIN, y), subline, sub_font, MUTED)
    text_bottom = draw.textbbox((MARGIN, y), subline, font=sub_font)[3]
    if text_bottom > H * MAX_TEXT_SHARE:
        sys.exit(f"the caption {headline!r} ends at {text_bottom} px, below "
                 f"the top {MAX_TEXT_SHARE:.0%} of the frame")
    y += 50

    y += 22
    draw.rounded_rectangle([(MARGIN, y), (MARGIN + 148, y + 8)], radius=4, fill=accent)
    return y + 8


def fit(art: Image.Image, max_w: int, max_h: int) -> Image.Image:
    scale = min(max_w / art.width, max_h / art.height)
    return art.resize((round(art.width * scale), round(art.height * scale)), Image.LANCZOS)


def place_y(top: int, floor: int, height: int) -> int:
    """Where the art sits in the space the caption leaves.

    A third of the slack above and two thirds below rather than centring it:
    the caption block already carries its own trailing whitespace, so dead
    centre reads as a gap between the headline and the thing it describes.
    """
    return top + max(0, (floor - top - height)) // 3


def portrait(pet_id: str) -> Image.Image:
    """A Qubbie drawn by the app, cut to its own outline."""
    path = raw_path("en", f"pet-{pet_id}.png")
    if not os.path.exists(path):
        sys.exit(f"missing portrait {path} — run tool/generate_screenshots.dart")
    img = Image.open(path).convert("RGBA")
    return img.crop(img.getbbox())


def hero(canvas, capture, rect, accent, headline, subline, header=False,
         mascot=None):
    """Board crop, as large as the frame allows.

    Near the full width on purpose: the board is what a browser is judging, and
    at thumbnail size a comfortable margin costs more than it buys. With
    [mascot] as (portrait, name) the Qubbie of the capture stands large in
    the corner under the board, next to its name.
    """
    bottom = draw_caption(canvas, headline, subline, accent)
    top = bottom + 52
    floor = H - (300 if mascot else 70)
    art = crop_board(capture, rect, header=header,
                     pad_top=None if header else 0.025)
    art = rounded(fit(art, W - 2 * 24, floor - top), 40)
    y = place_y(top, floor, art.height) if not mascot else top
    canvas = shadow_paste(canvas, art, (W - art.width) // 2, y, 40)
    if not mascot:
        return canvas

    figure, name = mascot
    board_bottom = y + art.height
    # It stands on the frame's bottom edge and reaches up over the board's.
    figure = fit(figure, 470, H - 40 - (board_bottom - 110))
    fx = W - 44 - figure.width
    fy = H - 44 - figure.height
    glow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(
        [(fx - 30, fy + figure.height * 0.25),
         (fx + figure.width + 30, fy + figure.height + 30)],
        fill=(*accent, 90),
    )
    canvas = Image.alpha_composite(canvas, glow.filter(ImageFilter.GaussianBlur(60)))
    canvas.alpha_composite(figure, (fx, fy))

    draw = ImageDraw.Draw(canvas)
    room = fx - MARGIN - 28
    name_font = _fitted_font(draw, name, 96, 900, room)
    ty = board_bottom + (H - board_bottom - 96 - 30) // 2
    draw_text(draw, (MARGIN, ty), name, name_font, TEXT)
    return canvas


def screen(canvas, capture, accent, headline, subline):
    """Whole screen, for the modes whose layout is the point."""
    bottom = draw_caption(canvas, headline, subline, accent)
    top, floor = bottom + 56, H - 70
    art = fit(capture, W - 2 * 96, floor - top)
    art = rounded(art, 44)
    y = place_y(top, floor, art.height)
    return shadow_paste(canvas, art, (W - art.width) // 2, y, 44)


def _fitted_font(draw, text: str, size: int, weight: int, max_w: int):
    """The font for [text] at [size], shrunk until it fits [max_w]."""
    font = _weighted(size, weight)
    while size > 18 and text_length(draw, text, font) > max_w:
        size -= 2
        font = _weighted(size, weight)
    return font


def _tile_grid(canvas, tiles, labels, cols, top, floor, side=40, gap=26,
               below=0, label_size=32, label_fill=MUTED):
    """Lays [tiles] out in a grid between [top] and [floor], each with its
    label centred underneath (or none), leaving [below] pixels under the grid
    for whatever follows it. Returns the canvas and the grid's bottom edge."""
    rows = -(-len(tiles) // cols)
    label_h = round(label_size * 1.8) if labels else 0
    aspect = tiles[0].height / tiles[0].width
    cell_w = (W - 2 * side - (cols - 1) * gap) // cols
    cell_w = min(cell_w, int((floor - top - below - (rows - 1) * gap
                              - rows * label_h) / rows / aspect))
    cell_h = round(cell_w * aspect)
    block_w = cols * cell_w + (cols - 1) * gap
    block_h = rows * (cell_h + label_h) + (rows - 1) * gap
    x0 = (W - block_w) // 2
    y0 = place_y(top, floor, block_h + below)
    for i, tile in enumerate(tiles):
        art = rounded(tile.resize((cell_w, cell_h), Image.LANCZOS), 24)
        x = x0 + (i % cols) * (cell_w + gap)
        y = y0 + (i // cols) * (cell_h + label_h + gap)
        canvas = shadow_paste(canvas, art, x, y, 24)
        if labels:
            draw = ImageDraw.Draw(canvas)
            label = labels[i]
            font = _fitted_font(draw, label, label_size, HEADLINE_WEIGHT, cell_w)
            lx = x + (cell_w - text_length(draw, label, font)) / 2
            draw_text(draw, (lx, y + cell_h + 12), label, font, label_fill)
    return canvas, y0 + block_h


def duo(canvas, pieces, accent, headline, subline):
    """Two pieces of real screens, one over the other and a little apart
    sideways, so both read as cards of the same app: the first up and to the
    start, the second down and to the end, overlapping where they meet."""
    bottom = draw_caption(canvas, headline, subline, accent)
    top, floor = bottom + 56, H - 70
    side = 40
    overlap = 200
    first, second = pieces
    room_w = W - 2 * side - 160
    scale = min(room_w / first.width, room_w / second.width,
                (floor - top + overlap) / (first.height + second.height))
    a = rounded(first.resize((round(first.width * scale),
                              round(first.height * scale)), Image.LANCZOS), 36)
    b = rounded(second.resize((round(second.width * scale),
                               round(second.height * scale)), Image.LANCZOS), 36)
    block_h = a.height + b.height - overlap
    y = place_y(top, floor, block_h)
    canvas = shadow_paste(canvas, a, side, y, 36)
    return shadow_paste(canvas, b, W - side - b.width, y + a.height - overlap, 36)


def mosaic(canvas, tiles, facts, accent, headline, subline):
    """Nine whole looks — theme, skin and accessory together — and the
    catalog sizes underneath, labelled with the Designs screen's own tab
    names."""
    bottom = draw_caption(canvas, headline, subline, accent)
    stats_h = 150
    canvas, grid_bottom = _tile_grid(canvas, tiles, None, 3, bottom + 48, H - 60,
                                     side=36, gap=18, below=56 + stats_h)
    draw = ImageDraw.Draw(canvas)
    counts, tabs = facts["counts"], facts["tabs"]
    items = [(counts[k], tabs[k]) for k in ("themes", "skins", "accessories", "bursts")]
    col_w = (W - 2 * 36) // len(items)
    y = grid_bottom + 56
    number_font = _weighted(80, 900)
    for i, (count, label) in enumerate(items):
        cx = 36 + i * col_w + col_w / 2
        number = str(count)
        draw_text(draw, (cx - text_length(draw, number, number_font) / 2, y),
                  number, number_font, accent)
        # A long tab name takes a second line rather than shrinking to a size
        # nobody can read in a thumbnail.
        size, lines = 32, [label]
        font = _weighted(size, HEADLINE_WEIGHT)
        while size > 28 and text_length(draw, label, font) > col_w - 16:
            size -= 2
            font = _weighted(size, HEADLINE_WEIGHT)
        if text_length(draw, label, font) > col_w - 16:
            lines = wrap(draw, label, font, col_w - 16)
        for n, line in enumerate(lines):
            line_font = _fitted_font(draw, line, size, HEADLINE_WEIGHT, col_w - 16)
            draw_text(draw, (cx - text_length(draw, line, line_font) / 2,
                             y + 100 + n * round(size * 1.3)),
                      line, line_font, TEXT)
    return canvas


def design_facts(locale: str) -> dict:
    """Counts and app names, as the generator wrote them for [locale]."""
    return json.load(open(raw_path(locale, "designs.json"),
                          encoding="utf-8"))


def _fill(text: str, facts: dict) -> str:
    """Puts the counts and app names into a caption."""
    tables = {"theme": "themes", "skin": "skins", "burst": "bursts",
              "accessory": "accessories"}
    text = re.sub(r"\{(theme|skin|burst|accessory):(\w+)\}",
                  lambda m: facts[tables[m.group(1)]][m.group(2)], text)
    return text.format(**facts["counts"])


def frame_captions(locale: str, facts: dict) -> dict[str, tuple[str, str]]:
    """Headline and subline of every frame in FRAMES and WINTER_FRAMES,
    filled in. The winter captions count the calendar's doors, which only
    the winter set's facts carry."""
    captions = dict(CAPTIONS[locale])
    if "doors" in facts["counts"]:
        captions.update(WINTER_CAPTIONS[locale])
    # Frame 2 names the look it shows, in the app's own words.
    look = " · ".join(
        f"{{{kind}:{CLEAR_LOOK[kind]}}}" for kind in ("theme", "skin", "burst")
    )
    headline, shown = captions["2-clear"]
    captions["2-clear"] = (headline, f"{shown} {look}")
    return {stem: (_fill(h, facts), _fill(s, facts))
            for stem, (h, s) in captions.items()}


def tile(stem: str) -> Image.Image:
    """A board-only capture, cropped to the board."""
    path = raw_path("en", f"{stem}.png")
    if not os.path.exists(path):
        sys.exit(f"missing design tile {path} — run tool/generate_screenshots.dart")
    img = Image.open(path).convert("RGB")
    return crop_board(img, board_rect("en", stem), pad_ratio=0.02)


def build(locale: str, winter: bool = False) -> int:
    raw = os.path.join(_RAW_DIRS[0], locale)
    if not os.path.isdir(raw):
        print(f"skipping {locale}: no captures in {raw}")
        return 0
    facts = design_facts(locale)
    written_for = WINTER_WRITTEN_FOR if winter else WRITTEN_FOR
    if facts["counts"] != written_for:
        sys.exit(f"the catalogs now have {facts['counts']}, the captions were "
                 f"written for {written_for}: read every CAPTIONS line whose "
                 "wording depends on a number, then update WRITTEN_FOR")
    captions = frame_captions(locale, facts)
    frames = (WINTER_FRAMES if winter
              else [(*frame, frame[0]) for frame in FRAMES])

    made = 0
    for stem, layout, theme, source, header, key in frames:
        headline, subline = captions[key]
        accent = ACCENT.get(theme, PALETTE[theme][1])
        canvas = plate(key, theme, accent).convert("RGBA")
        _TEXT_BOXES.clear()

        if layout == "mosaic":
            canvas = mosaic(canvas, [tile(t) for t in MOSAIC], facts, accent,
                            headline, subline)
        elif layout == "duo":
            pieces = []
            for source, box in DUO[key]:
                path = raw_path(locale, f"{source}.png")
                if not os.path.exists(path):
                    print(f"  ! missing capture {path}", file=sys.stderr)
                    return 1
                pieces.append(Image.open(path).convert("RGB").crop(box))
            canvas = duo(canvas, pieces, accent, headline, subline)
        else:
            path = raw_path(locale, f"{source}.png")
            if not os.path.exists(path):
                print(f"  ! missing capture {path}", file=sys.stderr)
                return 1
            capture = Image.open(path).convert("RGB")
            rect = board_rect(locale, source)
            if layout == "hero":
                if rect is None:
                    print(f"  ! no board rect for {source}", file=sys.stderr)
                    return 1
                pet = MASCOT.get(key)
                canvas = hero(
                    canvas, capture, rect, accent, headline, subline, header,
                    mascot=None if pet is None else (
                        portrait(pet), facts["pets"][pet]
                    ),
                )
            else:
                canvas = screen(canvas, capture, accent, headline, subline)

        out = os.path.join(OUT_DIR, locale, f"screenshot-{stem}.png")
        os.makedirs(os.path.dirname(out), exist_ok=True)
        share = text_share()
        if share > MAX_TEXT_SHARE:
            sys.exit(f"{out}: the added text covers {share:.0%} of the frame, "
                     f"Google's limit for taglines is {MAX_TEXT_SHARE:.0%}")
        # Play rejects screenshots with an alpha channel.
        canvas.convert("RGB").save(out, "PNG", optimize=True)
        print(f"  ✓ {out}  (text {share:.1%})")
        made += 1
    return 0 if made else 1


def main() -> int:
    args = sys.argv[1:]
    winter = "--winter" in args
    if winter:
        args.remove("--winter")
        use_winter()
    for base in _RAW_DIRS:
        if not os.path.isdir(base):
            season = "QUBBLE_SEASON=winter " if "winter" in base else ""
            print(
                f"{base} is missing — run "
                f"`{season}flutter test tool/generate_screenshots.dart` first.",
                file=sys.stderr,
            )
            return 1
    # `python3 tool/caption_screenshots.py es` frames only that locale.
    wanted = args or list(CAPTIONS)
    for locale in wanted:
        print(f"\nFraming {locale} screenshots{' (winter)' if winter else ''} …")
        if build(locale, winter):
            return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
