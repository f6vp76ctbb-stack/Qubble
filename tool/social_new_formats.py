#!/usr/bin/env python3
"""The formats of 25.12.2026–14.01.2027 (owner, 14.12.2026: "Die videos kommen
gut an sind aber viel zu ähnlich / Wir brauchen mal komplett neue ansätze die
evt viral gehen"). Layouts none of the earlier clips used:

* botdaily — "Beat the Bot": the day's Daily Challenge, played from the first
             move to the game over by a plain bot (tool/generate_reels.dart,
             `botdaily-MMDD`), fast-forwarded under a red-vs-blue scoreboard,
             ending on the app's own game-over card. The viewer's challenge:
             beat it in the same Daily, the same day. One reel per date
             (`botdaily-MMDD`), posted on that date.
* loop     — a new game from the empty board to an All Clear (`loop-<pet>`),
             the board big, the end faded into the start: the clip plays as an
             endless loop. One question on top, the same all through.
* oracle   — "Pause the video": the nine Qubbies in their winter hats, drawn
             by the app (tool/generate_oracle.dart), one after another, each
             with a line for the viewer (ORACLES: one question per reel, its
             own sky). Every frame reads on its own when paused. Qubbies are looks only: the lines are about the
             viewer's life, never about points or help in the game.

Every frame of the game is the app; every number on screen is read from the
scene's story.json or layout.json.

    QUBBLE_REEL=botdaily-1225 flutter test tool/generate_reels.dart
    python3 tool/social_new_formats.py botdaily-1225
    # -> store-assets/video/qubble-botdaily-1225.mp4
    QUBBLE_REEL=loop-glim flutter test tool/generate_reels.dart
    python3 tool/social_new_formats.py loop-glim
    # -> store-assets/video/qubble-loop-glim.mp4
    flutter test tool/generate_oracle.dart
    python3 tool/social_new_formats.py oracle-2027
    # -> store-assets/video/qubble-oracle-2027.mp4
"""

from __future__ import annotations

import datetime
import math
import os
import subprocess
import sys
import zlib

from PIL import Image, ImageDraw

from social_formats import (BLACK, BRAND, FPS, H, MUSIC, MUSIC_VOLUME, SFX, W, WHITE,
                            YELLOW, bg_of, boxes, encode, ffmpeg, fit, font, frame, load,
                            outlined, out_dir_for, save, score_at)

BOT_RED = (229, 57, 80)
YOU_BLUE = (41, 121, 255)
INK = (16, 16, 20)


# --- Drawing ----------------------------------------------------------------


def star(d: ImageDraw.ImageDraw, cx: float, cy: float, r: float, fill, outline=None,
         width: int = 0):
    pts = []
    for k in range(10):
        a = -math.pi / 2 + k * math.pi / 5
        rr = r if k % 2 == 0 else r * 0.45
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d.polygon(pts, fill=fill, outline=outline, width=width)


def stars(d: ImageDraw.ImageDraw, cx: float, cy: float, earned: int, r: float = 27):
    for k in range(3):
        x = cx + (k - 1) * r * 2.6
        if k < earned:
            star(d, x, cy, r, YELLOW + (255,), outline=INK + (255,), width=4)
        else:
            star(d, x, cy, r, (0, 0, 0, 70), outline=(255, 255, 255, 150), width=3)


def robot(d: ImageDraw.ImageDraw, cx: float, cy: float, s: float):
    """A small robot head: the bot's badge."""
    d.line((cx, cy - s * 0.62, cx, cy - s * 0.38), fill=WHITE, width=round(s * 0.08))
    d.ellipse((cx - s * 0.1, cy - s * 0.78, cx + s * 0.1, cy - s * 0.58), fill=YELLOW)
    d.rounded_rectangle((cx - s * 0.5, cy - s * 0.4, cx + s * 0.5, cy + s * 0.4),
                        radius=round(s * 0.16), fill=WHITE)
    for ex in (-0.2, 0.2):
        d.ellipse((cx + s * (ex - 0.1), cy - s * 0.15, cx + s * (ex + 0.1), cy + s * 0.05),
                  fill=BOT_RED)
    d.rounded_rectangle((cx - s * 0.22, cy + s * 0.14, cx + s * 0.22, cy + s * 0.24),
                        radius=round(s * 0.05), fill=INK)


def fast_forward(d: ImageDraw.ImageDraw, x: float, y: float, h: float, color):
    """Two triangles: ▶▶ without needing the glyph."""
    w = h * 0.62
    for k in range(2):
        x0 = x + k * w * 0.9
        d.polygon([(x0, y), (x0 + w, y + h / 2), (x0, y + h)], fill=color)


# --- botdaily -----------------------------------------------------------------

INTRO = 36        # output frames at 1×: the first move at the game's own pace
FAST_TARGET = 255  # output frames the fast-forward should take (~8.5 s)
OUTRO = 105       # output frames at 1× from the last move: the game-over card
HEADER = 440      # the scoreboard's height
STRIP = 66        # the black strip under it
GAME_TOP = HEADER + STRIP


def bot_timeline(last_move: int, frames: int) -> tuple[list[int], int]:
    """Source frame for every output frame, and the fast-forward factor."""
    k = max(2, round((last_move - INTRO) / FAST_TARGET))
    out = list(range(min(INTRO, last_move)))
    out += list(range(INTRO, last_move + 1, k))
    out += list(range(last_move + 1, min(frames, last_move + 1 + OUTRO)))
    return out, k


def botdaily(reel: str):
    sc = load(reel, 1)
    facts = sc["layout"]["facts"]
    goals = facts["starScores"]
    final = facts["score"]
    assert final == sc["story"][-1]["score"], "story and facts disagree"
    day = datetime.date.fromisoformat(facts["day"])
    last_move = sc["story"][-1]["frame"]
    timeline, k = bot_timeline(last_move, sc["frames"])
    fast_from = min(INTRO, last_move)
    fast_to = timeline.index(next(s for s in timeline if s > last_move)) \
        if any(s > last_move for s in timeline) else len(timeline)
    scale = (H - GAME_TOP) / H
    gw = round(W * scale)
    gx = (W - gw) // 2
    # The pieces after the first tray follow the player's board, so the clip
    # names the day's challenge, not "the same board".
    date_text = f"DAILY CHALLENGE · {day.strftime('%a %d %b').upper()}"
    d_out = out_dir_for(reel)

    for i, src in enumerate(timeline):
        f = frame(sc, src)
        canvas = Image.new("RGB", (W, H), INK)
        # Team colours down the sides, the game in the middle.
        side = ImageDraw.Draw(canvas)
        side.rectangle((0, GAME_TOP, W // 2, H), fill=tuple(c // 3 for c in BOT_RED))
        side.rectangle((W // 2, GAME_TOP, W, H), fill=tuple(c // 3 for c in YOU_BLUE))
        canvas.paste(f.resize((gw, H - GAME_TOP), Image.LANCZOS), (gx, GAME_TOP))

        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        d.polygon([(0, 0), (600, 0), (480, HEADER), (0, HEADER)], fill=BOT_RED + (255,))
        d.polygon([(600, 0), (W, 0), (W, HEADER), (480, HEADER)], fill=YOU_BLUE + (255,))
        # Left: the bot and its score, live from the game.
        score = score_at(sc, src)
        robot(d, 150, 205, 70)
        d.text((215, 207), "BOT", font=font(66), fill=WHITE, anchor="lm")
        d.text((255, 305), f"{score:,}", font=fit(d, f"{score:,}", 112, 400),
               fill=WHITE, anchor="mm", stroke_width=6, stroke_fill=INK)
        stars(d, 255, 393, sum(score >= g for g in goals))
        # Right: the viewer.
        d.text((830, 207), "YOU", font=font(66), fill=WHITE, anchor="mm")
        pulse = 1 + 0.08 * math.sin(i / FPS * 2 * math.pi * 1.4)
        d.text((830, 305), "?", font=font(round(118 * pulse)), fill=WHITE, anchor="mm",
               stroke_width=6, stroke_fill=INK)
        stars(d, 830, 393, 0)
        # VS.
        d.ellipse((540 - 76, 268 - 76, 540 + 76, 268 + 76), fill=YELLOW + (255,),
                  outline=INK + (255,), width=9)
        d.text((540, 271), "VS", font=font(72), fill=INK, anchor="mm")
        # The strip: the day, and the speed whenever it is not the game's own.
        d.rectangle((0, HEADER, W, GAME_TOP), fill=INK + (255,))
        fast = fast_from <= i < fast_to and k > 1
        label = f"{k}× SPEED"
        tw = d.textlength(label, font=font(30))
        # One size for the date all through: room for the label kept free.
        d.text((40, HEADER + STRIP / 2 + 1), date_text,
               font=fit(d, date_text, 34, W - 80 - tw - 90), fill=WHITE, anchor="lm")
        if fast:
            fast_forward(d, W - 40 - tw - 52, HEADER + 18, 30, YELLOW + (255,))
            d.text((W - 40, HEADER + STRIP / 2 + 1), label, font=font(30),
                   fill=YELLOW, anchor="rm")
        canvas.paste(layer, (0, 0), layer)

        if i < 84:
            boxes(canvas, ["THIS BOT PLAYED TODAY'S DAILY.", "CAN YOU BEAT IT?"],
                  GAME_TOP + 130, size=58)
        elif src > last_move + 12:
            boxes(canvas, [f"BOT: {final:,}. YOUR TURN.", "COMMENT YOUR SCORE"],
                  1300, size=58)
        save(canvas, d_out, i)

    # Sounds: every one at 1×; in the fast-forward only the clears, and none
    # closer than a few frames to the last.
    sounds, last_at = [], -99
    for e in sc["events"]:
        path = SFX.get(e["sfx"])
        if not path:
            continue
        src = e["frame"]
        if src < fast_from:
            at = src
        elif src <= last_move:
            if e["sfx"] == "place":
                continue
            at = fast_from + (src - fast_from) // k
            if at - last_at < 4:
                continue
        else:
            at = fast_to + (src - last_move - 1)
        last_at = at
        sounds.append((path, at, e["pitch"], 0.0, 1.0))
    print(f"  {reel}: {final:,} points, {facts['stars']} stars, {facts['moves']} moves, "
          f"fast-forward {k}×, {len(timeline)} frames")
    return encode(reel, d_out, len(timeline), sounds,
                  f"store-assets/video/qubble-{reel}.mp4")


# --- loop ------------------------------------------------------------------------

LOOP_JOIN = 20     # frames over which the empty board at the end fades into the start
LOOP_BOTTOM = 1500  # the game ends here; below it the platforms lay their captions


def encode_loop(name: str, out_dir: str, frames: int, sounds: list[tuple], out: str):
    """As social_formats.encode, with the music faded in as well as out, so
    the seam of the loop is a short dip and not a jump."""
    duration = frames / FPS
    inputs = ["-framerate", str(FPS), "-i", os.path.join(out_dir, "frame_%05d.png"),
              "-stream_loop", "-1", "-i", MUSIC]
    filters = [f"[1:a]aresample=44100,volume={MUSIC_VOLUME},atrim=0:{duration:.3f},"
               f"aformat=channel_layouts=stereo,afade=t=in:st=0:d=0.35[m]"]
    labels = ["[m]"]
    for k, (path, at, pitch, vol) in enumerate(sounds):
        if at is None or at >= frames:
            continue
        inputs += ["-i", path]
        delay = round(at / FPS * 1000)
        rate = round(22050 * float(pitch))
        filters.append(
            f"[{2 + len(labels) - 1}:a]asetrate={rate},aresample=44100,"
            f"aformat=channel_layouts=stereo,volume={vol},adelay={delay}|{delay}[s{k}]")
        labels.append(f"[s{k}]")
    filters.append(
        f"{''.join(labels)}amix=inputs={len(labels)}:normalize=0:duration=first,"
        f"afade=t=out:st={max(0.0, duration - 0.35):.3f}:d=0.35,"
        f"loudnorm=I=-14:TP=-1.5:LRA=11,aresample=44100[a]")
    subprocess.run([ffmpeg(), "-y", "-hide_banner", "-loglevel", "error", *inputs,
                    "-filter_complex", ";".join(filters), "-map", "0:v", "-map", "[a]",
                    "-c:v", "libx264", "-preset", "slow", "-crf", "20",
                    "-pix_fmt", "yuv420p", "-r", str(FPS), "-c:a", "aac", "-b:a", "160k",
                    "-ac", "2", "-movflags", "+faststart", "-t", f"{duration:.3f}", out],
                   check=True)
    print(f"  ✓ {out} ({duration:.1f} s)")
    return out


def loop(reel: str):
    sc = load(reel, 1)
    story, n = sc["story"], sc["frames"]
    assert story[-1]["allClear"], "the loop must end on an All Clear"
    bx, by, bw, bh = sc["layout"]["board"]
    # The board and the Qubbie on its top-right corner, nothing of the score
    # row above (its numbers would jump at the seam) nor of the tray below
    # (other pieces at the end than at the start): the pieces rise into the
    # picture from below.
    # The full width, so the bars over the board stay whole.
    crop = (0, round(by - 150), W, round(by + bh + 14))
    gh = crop[3] - crop[1]
    oy = LOOP_BOTTOM - gh
    bg = bg_of(frame(sc, 0))
    fade = Image.new("RGBA", (W, 90))
    for y in range(90):
        ImageDraw.Draw(fade).line((0, y, W, y), fill=bg + (round(255 * y / 89),))

    def game(i: int) -> Image.Image:
        return frame(sc, i).crop(crop)

    m = n - LOOP_JOIN               # output frames: the source from LOOP_JOIN on
    d_out = out_dir_for(reel)
    for j in range(m):
        g = game(LOOP_JOIN + j)
        if j >= m - LOOP_JOIN:      # the end fades into the first frames
            k = j - (m - LOOP_JOIN)
            g = Image.blend(g, game(k), (k + 1) / (LOOP_JOIN + 1))
        canvas = Image.new("RGB", (W, H), bg)
        canvas.paste(g, (0, oy))
        canvas.paste(fade, (0, LOOP_BOTTOM - 90), fade)
        d = ImageDraw.Draw(canvas)
        top = max(150, oy - 150)
        outlined(d, (W / 2, top), "HOW MANY TIMES", 82, fill=WHITE)
        outlined(d, (W / 2, top + 96), "DID YOU WATCH THIS?", 82, fill=YELLOW)
        d.text((W / 2, LOOP_BOTTOM + 60), BRAND, font=font(34), fill=WHITE, anchor="mm")
        save(canvas, d_out, j)

    sounds = []
    for e in sc["events"]:
        path = SFX.get(e["sfx"])
        if not path:
            continue
        src = e["frame"]
        at = src - LOOP_JOIN if src >= LOOP_JOIN else m - LOOP_JOIN + src
        sounds.append((path, at, e["pitch"], 1.0))
    print(f"  {reel}: {len(story) - 1} moves, "
          f"{sum(1 for e in story if e['lines'] > 0)} clears, {m} frames")
    return encode_loop(reel, d_out, m, sounds, f"store-assets/video/qubble-{reel}.mp4")


# --- oracle ----------------------------------------------------------------------

# The app's names (lib/l10n/app_en.arb petName*) and the glow colour of each
# Qubbie's art (lib/ui/widgets/qubbie_art.dart).
QUBBIES = {
    "kiki": ("KIKI", (79, 224, 198)),
    "bit": ("BIT", (255, 159, 67)),
    "glim": ("GLIM", (180, 240, 90)),
    "frosti": ("FROSTI", (110, 200, 255)),
    "optik": ("OPTIK", (63, 230, 214)),
    "zapp": ("ZAPP", (255, 212, 59)),
    "funki": ("FUNKI", (255, 107, 91)),
    "prisma": ("PRISMA", (196, 167, 255)),
    "pyra": ("PYRA", (255, 154, 46)),
}

# Per oracle reel: the question on top, the sky's colours (top, bottom, glow)
# and one line per Qubbie — about the viewer, never about the game (a Qubbie
# gives no points and no help). One reel per date (store-assets/social/README.md
# "Neue Formate 25.12.–14.01."); the sky changes with it, so no two look alike.
ORACLES = {
    "oracle-2027": ("YOUR QUBBIE FOR 2027", ((20, 16, 48), (52, 28, 92), (255, 214, 102)), {
        "kiki": ["Naps, snacks", "and one big win."],
        "bit": ["A loyal friend", "brings great news."],
        "glim": ["Go with the flow.", "It pays off."],
        "frosti": ["Stay cool.", "Your moment is coming."],
        "optik": ["You see it coming", "before anyone else."],
        "zapp": ["One bright idea", "changes everything."],
        "funki": ["Guard your treasure,", "then grow it."],
        "prisma": ["Rare luck", "finds you this year."],
        "pyra": ["You rise from", "every setback."],
    }),
    "oracle-resolution": ("YOUR NEW YEAR'S RESOLUTION",
                          ((10, 22, 56), (14, 74, 100), (110, 220, 255)), {
        "kiki": ["Nap first.", "Decide later."],
        "bit": ["Say yes to", "every walk."],
        "glim": ["Bend a little.", "Never break."],
        "frosti": ["Keep calm", "and waddle on."],
        "optik": ["Read the book", "before the movie."],
        "zapp": ["Finish what", "you start. Fast."],
        "funki": ["Share your treasure.", "Sometimes."],
        "prisma": ["Be weird.", "Be proud of it."],
        "pyra": ["Start over", "as often as it takes."],
    }),
    "oracle-january": ("YOUR JANUARY MOOD", ((14, 36, 70), (44, 104, 150), (235, 246, 255)), {
        "kiki": ["Blanket, tea", "and zero plans."],
        "bit": ["Wagging into", "the new year."],
        "glim": ["Soft, squishy", "and very cozy."],
        "frosti": ["Snow? Finally.", "Best month ever."],
        "optik": ["Up late,", "thinking big."],
        "zapp": ["Fully charged.", "Ready for anything."],
        "funki": ["A little spicy,", "a lot of fun."],
        "prisma": ["Sparkly, even", "on grey days."],
        "pyra": ["Warm inside,", "whatever the weather."],
    }),
    "oracle-superpower": ("YOUR SECRET SUPERPOWER",
                          ((44, 8, 28), (98, 16, 66), (255, 196, 80)), {
        "kiki": ["Landing on your", "feet. Every time."],
        "bit": ["Cheering anyone up", "in seconds."],
        "glim": ["Fitting in", "anywhere."],
        "frosti": ["Staying cool", "under pressure."],
        "optik": ["Seeing what", "others miss."],
        "zapp": ["Ideas faster", "than lightning."],
        "funki": ["Turning chaos", "into a party."],
        "prisma": ["Making any day", "a bit brighter."],
        "pyra": ["Coming back", "stronger."],
    }),
    "oracle-weekend": ("YOUR WEEKEND PLAN", ((34, 12, 50), (112, 38, 64), (255, 150, 90)), {
        "kiki": ["Sofa. Snacks.", "Repeat."],
        "bit": ["A long walk", "with your best friend."],
        "glim": ["No plans.", "Perfect plans."],
        "frosti": ["Hot cocoa", "after the cold."],
        "optik": ["One good book,", "one late night."],
        "zapp": ["Something new.", "Spontaneously."],
        "funki": ["Party first,", "nap later."],
        "prisma": ["Glitter, music", "and good friends."],
        "pyra": ["Cozy evenings", "by the fire."],
    }),
    "oracle-monday": ("YOUR MONDAY MOTTO", ((6, 38, 34), (16, 86, 70), (140, 255, 190)), {
        "kiki": ["Coffee first.", "Humans later."],
        "bit": ["Every day is", "the best day!"],
        "glim": ["Slow is", "still moving."],
        "frosti": ["Chill.", "You've got this."],
        "optik": ["Think twice,", "act once."],
        "zapp": ["Start strong,", "finish faster."],
        "funki": ["Boring task?", "Add music."],
        "prisma": ["Shine anyway.", "Especially today."],
        "pyra": ["New week,", "new fire."],
    }),
    "oracle-whoareyou": ("WHICH QUBBIE ARE YOU?",
                         ((40, 10, 60), (86, 22, 110), (255, 120, 200)), {
        "kiki": ["Chill, clever,", "always comfy."],
        "bit": ["Loyal, loud", "and loved."],
        "glim": ["Easygoing and", "full of surprises."],
        "frosti": ["Cool head,", "warm heart."],
        "optik": ["Wise, curious,", "a night owl."],
        "zapp": ["Fast, bold,", "full of energy."],
        "funki": ["Wild, warm and", "a bit dramatic."],
        "prisma": ["Rare, dreamy and", "one of a kind."],
        "pyra": ["Brave, bright,", "never gives up."],
    }),
}

ORACLE_FRAMES = 300  # 10 s
CARD = 6             # frames per Qubbie: five a second


def oracle_order(n_cards: int, seed: int) -> list[str]:
    """Every Qubbie about as often, in a shuffled order, never twice in a
    row."""
    import random
    rng = random.Random(seed)
    order: list[str] = []
    while len(order) < n_cards:
        batch = list(QUBBIES)
        rng.shuffle(batch)
        if order and batch[0] == order[-1]:
            batch[0], batch[-1] = batch[-1], batch[0]
        order += batch
    return order[:n_cards]


def oracle(reel: str):
    question, (top, bottom, glow_rgb), lines = ORACLES[reel]
    sized = {}
    for pid in QUBBIES:
        im = Image.open(f"build/video/oracle/pet-{pid}.png").convert("RGBA")
        im = im.crop(im.getchannel("A").getbbox())
        k = min(600 / im.height, 900 / im.width)
        sized[pid] = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    # The background is the same in every frame: only the Qubbie and its
    # words change, a fifth of the screen at most.
    bg = Image.new("RGB", (W, H))
    g = ImageDraw.Draw(bg)
    for y in range(H):
        t = y / (H - 1)
        g.line((0, y, W, y), fill=tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    import random
    rng = random.Random(zlib.crc32(reel.encode()))
    for _ in range(90):
        x, y, r = rng.randrange(W), rng.randrange(H), rng.choice((2, 2, 3, 4))
        if 130 < y < 370 or 1080 < y < 1580:
            continue  # never behind the words
        g.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for k in range(40, 0, -1):
        r = 9 * k
        gd.ellipse((W / 2 - r, 790 - r, W / 2 + r, 790 + r), fill=glow_rgb + (4,))
    bg.paste(glow, (0, 0), glow)
    d = ImageDraw.Draw(bg)
    outlined(d, (W / 2, 205), "PAUSE THE VIDEO", 88, fill=WHITE)
    outlined(d, (W / 2, 305), question, fit(d, question, 88, W - 100).size, fill=YELLOW)
    boxes(bg, ["COMMENT WHO YOU GOT"], 1400, size=56)
    d.text((W / 2, 1545), BRAND, font=font(32), fill=WHITE, anchor="mm")

    n_cards = math.ceil(ORACLE_FRAMES / CARD)
    order = oracle_order(n_cards, seed=zlib.crc32(reel.encode()))
    d_out = out_dir_for(reel)
    for i in range(ORACLE_FRAMES):
        pid = order[i // CARD]
        name, color = QUBBIES[pid]
        canvas = bg.copy()
        # A small pop as each one comes in.
        pop = (0.94, 0.98, 1.0)[min(i % CARD, 2)]
        im = sized[pid]
        if pop != 1.0:
            im = im.resize((round(im.width * pop), round(im.height * pop)), Image.LANCZOS)
        canvas.paste(im, (round((W - im.width) / 2), round(1040 - im.height)), im)
        cd = ImageDraw.Draw(canvas)
        cd.text((W / 2, 1135), name, font=font(124), fill=color, anchor="mm",
                stroke_width=10, stroke_fill=INK)
        for k, line in enumerate(lines[pid]):
            cd.text((W / 2, 1242 + k * 70), line, font=fit(cd, line, 60, W - 140, 800),
                    fill=WHITE, anchor="mm")
        save(canvas, d_out, i)

    sounds = [(SFX["place"], k * CARD, 1.5, 0.0, 0.35) for k in range(n_cards)]
    print(f"  {reel}: {n_cards} cards, {ORACLE_FRAMES} frames")
    return encode(reel, d_out, ORACLE_FRAMES, sounds, f"store-assets/video/qubble-{reel}.mp4")


if __name__ == "__main__":
    for name in sys.argv[1:]:
        if name.startswith("botdaily-"):
            botdaily(name)
        elif name.startswith("loop-"):
            loop(name)
        elif name in ORACLES:
            oracle(name)
        else:
            sys.exit(f"unknown format: {name}")
