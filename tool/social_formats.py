#!/usr/bin/env python3
"""The formats of 28.11.2026 evening (owner: "Die videos sehen aus wie die die
wir schon haben??? Die sollen neu sein und viral gehen … Schau dir den markt
an!!!"). Each one is a layout the earlier clips never used, built on a format
the market research of 28.11. found working now (sources:
store-assets/social/README.md "Neue Formate 29.11.–03.12."):

* quiz     — "A, B or C?": three placements of one piece on a real board, a
             countdown, then the one that clears. A question the viewer
             answers in the comments.
* dontdo   — two boards stacked: DON'T (red) ends the run on the spot, DO
             (green) puts the same piece elsewhere and clears. Loss state in
             the first second, then the fix.
* catvsdog — two runs from the same start, side by side: Kiki plays for
             combos, Bit takes whatever clears now. Score battle + "team cat
             or team dog?".
* dotpov   — meme layout (white caption panel, black text): "everyone: the
             1×1 is useless / the 1×1:", then the 1×1 empties the board.
* worst3   — a ranked countdown, #3 to #1: three moves that end a run on the
             spot.

* bugfix   — solo-dev clip 1 (11.12.2026): the tray piece that grew when it
             turned, before and after `trayCellSize`, with an AI voice.
* noads    — solo-dev clip 3: why the game has no forced ads, on the real
             game-over screen, with an AI voice (tool/solo_dev_voice.py).
* testers  — "looking for playtesters" (owner's idea, 20.12.2026): a run,
             the real feedback screen, a second run, with an AI voice. Names no
             reward.
* testers-reward — the same with the one-time thank-you of 500 coins
             (lib/game/tester_reward.dart). Only for posts after the release
             that pays it.

Every frame of the game is the app (tool/generate_reels.dart); every number
on screen is read from the scene's story.json or layout.json.

    QUBBLE_REEL=quiz flutter test tool/generate_reels.dart
    python3 tool/social_formats.py quiz    # -> store-assets/video/qubble-new-quiz.mp4

The quiz again in the winter look: QUBBLE_REEL=winterquiz-funki, then
`python3 tool/social_formats.py winterquiz-funki`
(-> store-assets/video/qubble-winterquiz-funki.mp4); the same for every
name in _WINTER_QUIZZES.
"""

from __future__ import annotations

import json
import math
import os
import subprocess
import sys

from PIL import Image, ImageDraw

from caption_screenshots import _weighted
from encode_video import MUSIC, MUSIC_VOLUME, SFX, ffmpeg

W, H, FPS = 1080, 1920, 30
WHITE = (255, 255, 255)
BLACK = (16, 16, 20)
YELLOW = (255, 204, 77)
RED = (236, 64, 72)
GREEN = (46, 204, 113)
OPTION_COLORS = [(79, 195, 247), (255, 213, 79), (240, 98, 146)]
BRAND = "QUBBLE · FREE ON GOOGLE PLAY"
BEEP = "build/video/formats/beep.wav"
BEEP_HIGH = "build/video/formats/beep-high.wav"


# --- Scenes -----------------------------------------------------------------


def load(reel: str, n: int) -> dict:
    d = f"build/video/reel-{reel}/scene-{n:02d}"
    meta = json.load(open(f"{d}/events.json"))
    return {
        "dir": d,
        "frames": meta["frames"],
        "events": meta["events"],
        "story": json.load(open(f"{d}/story.json")),
        "layout": json.load(open(f"{d}/layout.json")),
    }


def frame(scene: dict, i: int) -> Image.Image:
    """Frame [i] (0-based) of [scene]; past the end, its last frame."""
    i = max(0, min(i, scene["frames"] - 1))
    return Image.open(f"{scene['dir']}/frame_{i + 1:05d}.png").convert("RGB")


def event_frame(scene: dict, sfx: str) -> int | None:
    return next((e["frame"] for e in scene["events"] if e["sfx"] == sfx), None)


def score_at(scene: dict, i: int) -> int:
    score = scene["story"][0]["score"]
    for e in scene["story"]:
        if e["frame"] <= i:
            score = e["score"]
    return score


def bg_of(img: Image.Image) -> tuple[int, int, int]:
    return img.getpixel((6, 1000))


# --- Drawing ----------------------------------------------------------------


def font(size: int, weight: int = 900):
    return _weighted(size, weight)


def fit(draw: ImageDraw.ImageDraw, text: str, size: int, width: int, weight=900):
    while size > 24 and draw.textlength(text, font=font(size, weight)) > width:
        size -= 2
    return font(size, weight)


def boxes(canvas: Image.Image, lines: list[str], y: int, size: int = 62,
          fg=BLACK, bg=WHITE, alpha: float = 1.0, max_width: int = W - 120) -> int:
    """TikTok-style captions: each line in a rounded box of its own, centred.
    Returns the y below the last box."""
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a = round(255 * alpha)
    for line in lines:
        f = fit(d, line, size, max_width - 56)
        tw = d.textlength(line, font=f)
        asc, desc = f.getmetrics()
        h = asc + desc + 22
        x0 = (W - tw) / 2 - 28
        d.rounded_rectangle((x0, y, x0 + tw + 56, y + h), radius=22, fill=bg + (a,))
        d.text((W / 2, y + h / 2 + 2), line, font=f, fill=fg + (a,), anchor="mm")
        y += h + 8
    canvas.paste(layer, (0, 0), layer)
    return y


def outlined(draw: ImageDraw.ImageDraw, xy, text: str, size: int, fill=WHITE,
             stroke: int = 10, anchor: str = "mm", weight: int = 900):
    draw.text(xy, text, font=font(size, weight), fill=fill, anchor=anchor,
              stroke_width=stroke, stroke_fill=BLACK)


def pill(draw: ImageDraw.ImageDraw, x: int, y: int, text: str, color, icon: str,
         size: int = 44) -> int:
    """A coloured label with a drawn ✓ or ✗ in front; returns its width."""
    f = font(size)
    tw = draw.textlength(text, font=f)
    h = size + 26
    w = int(tw + h + 44)
    draw.rounded_rectangle((x, y, x + w, y + h), radius=h // 2, fill=color)
    cx, cy, r = x + h // 2 + 6, y + h // 2, h // 2 - 12
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=WHITE)
    k = r * 0.5
    if icon == "x":
        draw.line((cx - k, cy - k, cx + k, cy + k), fill=color, width=8)
        draw.line((cx - k, cy + k, cx + k, cy - k), fill=color, width=8)
    else:
        draw.line((cx - k, cy, cx - k * 0.2, cy + k * 0.8, cx + k, cy - k * 0.7),
                  fill=color, width=8, joint="curve")
    draw.text((x + h + 18, y + h / 2 + 1), text, font=f, fill=WHITE, anchor="lm")
    return w


def stamp(canvas: Image.Image, text: str, center, size: int, color, angle=-8,
          alpha: float = 1.0):
    """A rubber-stamp word, tilted, with a frame around it."""
    f = font(size)
    probe = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
    tw = probe.textlength(text, font=f)
    w, h = int(tw + 70), int(size * 1.5)
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    a = round(255 * alpha)
    d.rounded_rectangle((4, 4, w - 4, h - 4), radius=18, outline=color + (a,), width=9,
                        fill=(255, 255, 255, round(a * 0.92)))
    d.text((w / 2, h / 2 + 2), text, font=f, fill=color + (a,), anchor="mm")
    layer = layer.rotate(angle, expand=True, resample=Image.BICUBIC)
    canvas.paste(layer, (int(center[0] - layer.width / 2),
                         int(center[1] - layer.height / 2)), layer)


def place(canvas: Image.Image, img: Image.Image, box, size, xy):
    """Crops [box] out of [img], scales it to [size], pastes it at [xy]."""
    part = img.crop(box).resize(size, Image.LANCZOS)
    canvas.paste(part, xy)


def border(draw: ImageDraw.ImageDraw, x, y, w, h, color, width=8, radius=26):
    draw.rounded_rectangle((x - width, y - width, x + w + width, y + h + width),
                           radius=radius, outline=color, width=width)


# --- Audio and encoding -----------------------------------------------------


def make_beeps():
    os.makedirs(os.path.dirname(BEEP), exist_ok=True)
    for path, hz, dur in ((BEEP, 880, 0.09), (BEEP_HIGH, 1320, 0.16)):
        if not os.path.exists(path):
            subprocess.run([ffmpeg(), "-y", "-hide_banner", "-loglevel", "error",
                            "-f", "lavfi", "-i", f"sine=frequency={hz}:duration={dur}",
                            "-af", f"afade=t=out:st={dur - 0.04}:d=0.04,volume=0.5",
                            "-ar", "22050", "-ac", "1", path], check=True)


def encode(name: str, out_dir: str, frames: int, sounds: list[tuple],
           out: str | None = None, music_volume: float = MUSIC_VOLUME):
    """sounds: (path, frame, pitch, pan -1..1, volume)."""
    duration = frames / FPS
    inputs = ["-framerate", str(FPS), "-i", os.path.join(out_dir, "frame_%05d.png"),
              "-stream_loop", "-1", "-i", MUSIC]
    filters = [f"[1:a]aresample=44100,volume={music_volume},atrim=0:{duration:.3f},"
               f"aformat=channel_layouts=stereo[m]"]
    labels = ["[m]"]
    for k, (path, at, pitch, pan, vol) in enumerate(sounds):
        if at is None or at >= frames:
            continue
        inputs += ["-i", path]
        delay = round(at / FPS * 1000)
        rate = round(22050 * float(pitch))
        left, right = min(1.0, 1 - pan), min(1.0, 1 + pan)
        filters.append(
            f"[{2 + len(labels) - 1}:a]asetrate={rate},aresample=44100,"
            f"aformat=channel_layouts=stereo,"
            f"pan=stereo|c0={left:.2f}*c0|c1={right:.2f}*c1,volume={vol},"
            f"adelay={delay}|{delay}[s{k}]")
        labels.append(f"[s{k}]")
    filters.append(
        f"{''.join(labels)}amix=inputs={len(labels)}:normalize=0:duration=first,"
        f"afade=t=out:st={max(0.0, duration - 0.5):.3f}:d=0.5,"
        f"loudnorm=I=-14:TP=-1.5:LRA=11,aresample=44100[a]")
    out = out or f"store-assets/video/qubble-new-{name}.mp4"
    subprocess.run([ffmpeg(), "-y", "-hide_banner", "-loglevel", "error", *inputs,
                    "-filter_complex", ";".join(filters), "-map", "0:v", "-map", "[a]",
                    "-c:v", "libx264", "-preset", "slow", "-crf", "20",
                    "-pix_fmt", "yuv420p", "-r", str(FPS), "-c:a", "aac", "-b:a", "160k",
                    "-ac", "2", "-movflags", "+faststart", "-t", f"{duration:.3f}", out],
                   check=True)
    print(f"  ✓ {out} ({duration:.1f} s)")
    return out


def game_sounds(scene: dict, offset: int = 0, pan: float = 0.0, start: int = 0,
                end: int | None = None, vol: float = 1.0) -> list[tuple]:
    out = []
    for e in scene["events"]:
        if e["frame"] < start or (end is not None and e["frame"] >= end):
            continue
        path = SFX.get(e["sfx"])
        if path:
            out.append((path, e["frame"] - start + offset, e["pitch"], pan, vol))
    return out


def out_dir_for(name: str) -> str:
    d = f"build/video/new-{name}"
    os.makedirs(d, exist_ok=True)
    for f in os.listdir(d):
        os.remove(os.path.join(d, f))
    return d


def save(canvas: Image.Image, d: str, i: int):
    canvas.save(os.path.join(d, f"frame_{i + 1:05d}.png"))


def cells_box(cells, board, oy, crop_top, scale=1.0, ox=0, crop_left=0):
    """Pixel rectangles of board [cells] after cropping and scaling."""
    bx, by, bw, _ = board
    c = bw / 8
    out = []
    for r, col in cells:
        x0 = (bx + col * c - crop_left) * scale + ox
        y0 = (by + r * c - crop_top) * scale + oy
        out.append((x0, y0, x0 + c * scale, y0 + c * scale))
    return out


# --- quiz -------------------------------------------------------------------


def quiz(reel: str = "quiz", out: str | None = None):
    sc = load(reel, 1)
    lay, facts = sc["layout"], sc["layout"]["facts"]
    opts = [(o, False) for o in facts["decoys"]] + [(facts["answer"], True)]
    opts.sort(key=lambda o: (min(r for r, _ in o[0]), min(c for _, c in o[0])))
    letter = "ABC"[[i for i, o in enumerate(opts) if o[1]][0]]
    lines = facts["answerLines"]
    crop_top, oy, bottom, scale = 300, 470, 1400, 1.0
    if reel.startswith("winterquiz"):
        # The winter hat reaches above the board's top edge, where the crop
        # started: show from the score row on and scale the game to fit
        # above the bottom fifth, which the platforms cover.
        crop_top, oy = 120, 482   # as tool/social_viral_reels.py: below the coin pill
        scale = (1540 - oy) / (bottom - crop_top)
    ox = round(W * (1 - scale) / 2)
    reveal = 120                       # the answer's drag starts here
    landed = next(e["frame"] for e in sc["story"] if e["lines"] > 0)
    d = out_dir_for(reel)
    frames = sc["frames"]
    for i in range(frames):
        f = frame(sc, i)
        canvas = Image.new("RGB", (W, H), bg_of(f))
        game = f.crop((0, crop_top, W, bottom))
        if scale != 1.0:
            game = game.resize((round(W * scale), round((bottom - crop_top) * scale)),
                               Image.LANCZOS)
        canvas.paste(game, (ox, oy))
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        g = ImageDraw.Draw(layer)
        if i < landed + 2:
            for k, (cells, right) in enumerate(opts):
                appear = 3 + k * 6
                if i < appear:
                    continue
                pop = min(1.0, (i - appear + 1) / 5)
                color = OPTION_COLORS[k]
                if i >= reveal:
                    color = GREEN if right else RED
                    if not right and i >= landed:
                        continue
                rects = cells_box(cells, lay["board"], oy, crop_top, scale, ox)
                for x0, y0, x1, y1 in rects:
                    g.rounded_rectangle((x0 + 5, y0 + 5, x1 - 5, y1 - 5), radius=16,
                                        fill=color + (round(120 * pop),),
                                        outline=color + (255,), width=7)
                cx = sum((r[0] + r[2]) / 2 for r in rects) / len(rects)
                cy = sum((r[1] + r[3]) / 2 for r in rects) / len(rects)
                rad = 50 * pop
                g.ellipse((cx - rad, cy - rad, cx + rad, cy + rad), fill=WHITE + (255,),
                          outline=color + (255,), width=8)
                if i >= reveal and not right:
                    k2 = rad * 0.45
                    g.line((cx - k2, cy - k2, cx + k2, cy + k2), fill=RED, width=10)
                    g.line((cx - k2, cy + k2, cx + k2, cy - k2), fill=RED, width=10)
                else:
                    g.text((cx, cy + 2), "ABC"[k], font=font(round(64 * pop) or 1),
                           fill=BLACK, anchor="mm")
        canvas.paste(layer, (0, 0), layer)
        if i < reveal:
            y = boxes(canvas, ["ONLY ONE OF THESE", f"CLEARS {lines} LINES."], 118)
            draw = ImageDraw.Draw(canvas)
            outlined(draw, (W / 2 - 60, y + 52), "A, B OR C?", 84, fill=YELLOW)
            if i >= 30:
                left = 3 - (i - 30) // 30
                outlined(draw, (W / 2 + 290, y + 52), str(left), 96, fill=WHITE)
                t = 1 - (i - 30) / (reveal - 30)
                draw.rounded_rectangle((90, y + 112, 90 + (W - 180) * t, y + 128),
                                       radius=8, fill=YELLOW)
        else:
            y = boxes(canvas, [f"{letter}. {lines} LINES AT ONCE."], 118)
            y = boxes(canvas, ["DID YOU GET IT?"], y, size=56, fg=WHITE, bg=BLACK)
            boxes(canvas, [BRAND], y + 4, size=34, fg=BLACK, bg=YELLOW)
        save(canvas, d, i)
    make_beeps()
    sounds = game_sounds(sc)
    sounds += [(BEEP, 30 + 30 * k, 1.0, 0.0, 0.9) for k in range(3)]
    sounds += [(BEEP_HIGH, reveal, 1.0, 0.0, 0.9)]
    print(f"  {reel}: answer {letter}, {lines} lines, landed at frame {landed}")
    return encode(reel, d, frames, sounds, out)


# --- dontdo -----------------------------------------------------------------


def dontdo():
    wrong, right = load("dontdo", 1), load("dontdo", 2)
    facts = wrong["layout"]["facts"]
    board = wrong["layout"]["board"]
    crop = (40, 300, 1040, 1380)
    scale = 0.62
    pw, ph = round(1000 * scale), round(1080 * scale)
    px = (W - pw) // 2
    y1, y2 = 300, 300 + ph + 92
    over = event_frame(wrong, "gameOver") or 30
    # A second longer on the result than the runs last.
    frames = max(wrong["frames"], right["frames"]) + 30
    d = out_dir_for("dontdo")
    for i in range(frames):
        fw, fr = frame(wrong, i), frame(right, i)
        canvas = Image.new("RGB", (W, H), (24, 20, 38))
        place(canvas, fw, crop, (pw, ph), (px, y1))
        place(canvas, fr, crop, (pw, ph), (px, y2))
        draw = ImageDraw.Draw(canvas)
        border(draw, px, y1, pw, ph, RED)
        border(draw, px, y2, pw, ph, GREEN)
        pill(draw, px - 8, y1 - 82, "DON'T", RED, "x")
        pill(draw, px - 8, y2 - 82, "DO", GREEN, "check")
        # Where each one goes, until the pieces are on their way.
        if i < 16:
            layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            g = ImageDraw.Draw(layer)
            for cells, yy, color in ((facts["wrong"], y1, RED), (facts["right"], y2, GREEN)):
                for x0, y0, x1, y1_ in cells_box(cells, board, yy, crop[1], scale, px, crop[0]):
                    g.rounded_rectangle((x0 + 3, y0 + 3, x1 - 3, y1_ - 3), radius=10,
                                        fill=color + (90,), outline=color + (255,), width=5)
            canvas.paste(layer, (0, 0), layer)
        if i >= over:
            t = min(1.0, (i - over + 1) / 4)
            stamp(canvas, "GAME OVER", (W / 2, y1 + ph / 2), 92, RED, alpha=t)
        if i < over + 20:
            boxes(canvas, ["SAME BOARD. SAME PIECE."], 116, size=56)
        else:
            boxes(canvas, [f"OTHER SPOT: {facts['rightLines']} LINES"], 116, size=56,
                  fg=WHITE, bg=(30, 150, 80))
            if i >= frames - 40:
                # Next to the DO label, the one free strip in this layout.
                f = font(30, 900)
                tw = draw.textlength(BRAND, font=f)
                x0, y0 = px + 190, y2 - 74
                draw.rounded_rectangle((x0, y0, x0 + tw + 40, y0 + 54), radius=27,
                                       fill=YELLOW)
                draw.text((x0 + 20, y0 + 28), BRAND, font=f, fill=BLACK, anchor="lm")
        save(canvas, d, i)
    sounds = game_sounds(wrong, vol=0.9) + game_sounds(right, vol=0.9)
    print(f"  dontdo: game over at frame {over}; right clears {facts['rightLines']}")
    return encode("dontdo", d, frames, sounds)


# --- catvsdog ---------------------------------------------------------------


def catvsdog():
    cat, dog = load("catvsdog", 1), load("catvsdog", 2)
    crop = (0, 120, 1080, 1905)
    pw, ph = 540, round(1785 * 0.5)
    top = 452
    out = event_frame(dog, "gameOver")
    cat_last = cat["story"][-1]["frame"]
    frames = max(cat["frames"], dog["frames"])
    d = out_dir_for("catvsdog")
    for i in range(frames):
        fc, fd = frame(cat, i), frame(dog, i)
        canvas = Image.new("RGB", (W, H), (20, 18, 34))
        place(canvas, fc, crop, (pw, ph), (0, top))
        place(canvas, fd, crop, (pw, ph), (pw, top))
        draw = ImageDraw.Draw(canvas)
        draw.rectangle((pw - 3, top, pw + 3, top + ph), fill=(20, 18, 34))
        # Teams above, scores below.
        for x, label, color in ((pw / 2, "TEAM CAT", (240, 98, 146)),
                                (pw + pw / 2, "TEAM DOG", (102, 187, 106))):
            f = font(46)
            tw = draw.textlength(label, font=f)
            draw.rounded_rectangle((x - tw / 2 - 26, top - 76, x + tw / 2 + 26, top - 10),
                                   radius=33, fill=color)
            draw.text((x, top - 42), label, font=f, fill=WHITE, anchor="mm")
        sc, sd = score_at(cat, i), score_at(dog, i)
        for x, s, sub in ((pw / 2, sc, "plays for combos"),
                          (pw + pw / 2, sd, "takes what clears now")):
            outlined(draw, (x, top + ph + 70), f"{s:,}", 76)
            draw.text((x, top + ph + 140), sub, font=font(34, 800), fill=(225, 225, 235),
                      anchor="mm")
        r = 54
        cx, cy = pw, top + ph / 2
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=YELLOW, outline=BLACK, width=6)
        draw.text((cx, cy + 2), "VS", font=font(44), fill=BLACK, anchor="mm")
        if out is not None and i >= out:
            t = min(1.0, (i - out + 1) / 4)
            stamp(canvas, "OUT", (pw + pw / 2, top + ph / 2), 110, RED, alpha=t)
        if i <= cat_last:
            boxes(canvas, ["SAME START.", "WHO LASTS LONGER?"], 112, size=58)
        else:
            y = boxes(canvas, ["TEAM CAT OR TEAM DOG?"], 112, size=58)
            boxes(canvas, [BRAND], y, size=32, fg=BLACK, bg=YELLOW)
        save(canvas, d, i)
    sounds = game_sounds(cat, pan=-0.7, vol=0.85) + game_sounds(dog, pan=0.7, vol=0.85)
    print(f"  catvsdog: dog out at frame {out}; scores {score_at(cat, frames)} "
          f"vs {score_at(dog, frames)}")
    return encode("catvsdog", d, frames, sounds)


# --- dotpov -----------------------------------------------------------------


def dotpov():
    sc = load("dotpov", 1)
    lay = sc["layout"]
    dot = lay["trayRects"][str(lay["facts"]["slot"])]
    crop = (0, 300, 1080, 1905)
    scale = 0.78
    gw, gh = round(1080 * scale), round(1605 * scale)
    gx, gy = (W - gw) // 2, 470
    clear = next(e["frame"] for e in sc["story"] if e["lines"] > 0)
    d = out_dir_for("dotpov")
    for i in range(sc["frames"]):
        f = frame(sc, i)
        canvas = Image.new("RGB", (W, H), bg_of(f))
        # A punch-in on the clear: the board jumps closer for a moment.
        zoom = 1.0
        if clear <= i < clear + 10:
            zoom = 1 + 0.06 * math.sin((i - clear) / 10 * math.pi)
        zw, zh = round(gw * zoom), round(gh * zoom)
        place(canvas, f, crop, (zw, zh), (gx - (zw - gw) // 2, gy - (zh - gh) // 2))
        draw = ImageDraw.Draw(canvas)
        # The meme panel: white, black text, the way the template looks.
        draw.rectangle((0, 0, W, gy - 16), fill=WHITE)
        f1 = font(64, 800)
        draw.text((60, 132), "everyone:", font=f1, fill=BLACK)
        draw.text((60, 210), '"the 1×1 is useless"', font=font(64, 600), fill=BLACK)
        draw.text((60, 318), "the 1×1:", font=f1, fill=BLACK)
        draw.text((W - 48, gy - 40), BRAND, font=font(26, 800), fill=(150, 150, 160),
                  anchor="rm")
        if i < 37:
            # The meme circle round the 1×1 in the tray.
            x, y, w, h = dot
            cx = gx + (x + w / 2) * scale
            cy = gy + (y + h / 2 - crop[1]) * scale
            r = 86
            draw.ellipse((cx - r, cy - r, cx + r, cy + r), outline=RED, width=9)
        if i >= clear + 4:
            t = min(1.0, (i - clear - 3) / 5)
            stamp(canvas, "RESPECT THE 1×1", (W / 2, gy + gh * 0.80), 70, (124, 77, 255),
                  angle=-5, alpha=t)
        save(canvas, d, i)
    print(f"  dotpov: clear at frame {clear}")
    return encode("dotpov", d, sc["frames"], game_sounds(sc))


# --- worst3 -----------------------------------------------------------------

PIECE_NAMES = {"dot": "1×1", "line2_h": "1×2", "line2_v": "1×2", "line3_h": "1×3",
               "line3_v": "1×3", "line4_h": "1×4", "line4_v": "1×4",
               "line5_h": "1×5", "line5_v": "1×5", "square2": "2×2", "square3": "3×3"}


def worst3():
    """Each rank: the board, the move, the game-over screen for a moment;
    then the board as it was, with the spot that ended the run in red and
    the one that would have cleared in green."""
    scenes = [load("worst3", n) for n in (1, 2, 3)]
    crop = (0, 120, 1080, 1905)
    scale = 0.8
    gw, gh = round(1080 * scale), round(1785 * scale)
    gx, gy = (W - gw) // 2, 372
    first, still, explain, tail = 4, 15, 28, 30
    plan = []        # (scene index, scene frame or None for the explained still)
    sounds = []
    for k, sc in enumerate(scenes):
        over = event_frame(sc, "gameOver") or 26
        sounds += game_sounds(sc, offset=len(plan), start=first, end=over + 9)
        plan += [(k, j) for j in range(first, over + 9)]
        plan += [(k, None)] * explain
    plan += [(2, None)] * tail
    d = out_dir_for("worst3")
    for i, (k, j) in enumerate(plan):
        sc = scenes[k]
        facts = sc["layout"]["facts"]
        f = frame(sc, still if j is None else j)
        canvas = Image.new("RGB", (W, H), bg_of(f))
        place(canvas, f, crop, (gw, gh), (gx, gy))
        over = event_frame(sc, "gameOver") or 26
        if j is not None and j >= over:
            if j < over + 4:
                flash = Image.new("RGBA", (W, H), RED + (80,))
                canvas.paste(flash, (0, 0), flash)
            stamp(canvas, "GAME OVER", (W / 2, gy + gh * 0.42), 96, RED,
                  alpha=min(1.0, (j - over + 1) / 3))
        if j is None:
            layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            g = ImageDraw.Draw(layer)
            board = sc["layout"]["board"]
            for cells, color in ((facts["wrong"], RED), (facts["right"], GREEN)):
                for x0, y0, x1, y1 in cells_box(cells, board, gy, crop[1], scale, gx):
                    g.rounded_rectangle((x0 + 3, y0 + 3, x1 - 3, y1 - 3), radius=10,
                                        fill=color + (150,), outline=color + (255,), width=6)
            canvas.paste(layer, (0, 0), layer)
            draw = ImageDraw.Draw(canvas)
            bx, by, bw, bh = board
            yb = gy + (by + bh - crop[1]) * scale + 18
            x = pill(draw, 70, int(yb), "ENDED THE RUN", RED, "x", size=36)
            pill(draw, 70 + x + 20, int(yb), f"{facts['rightLines']} LINES", GREEN,
                 "check", size=36)
        draw = ImageDraw.Draw(canvas)
        rank = 3 - k
        name = PIECE_NAMES.get(facts["piece"], "piece")
        if i < len(plan) - tail:
            y = boxes(canvas, ["WORST MOVES, RANKED"], 112, size=52)
            boxes(canvas, [f"THE {name} IN THE WRONG SPOT"], y, size=46, fg=WHITE, bg=BLACK)
        else:
            y = boxes(canvas, ["WOULD YOU HAVE SEEN IT?"], 112, size=52)
            boxes(canvas, [BRAND], y, size=32, fg=BLACK, bg=YELLOW)
        r = 74
        cx, cy = 120, gy + 150
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=YELLOW, outline=BLACK, width=7)
        draw.text((cx, cy + 3), f"#{rank}", font=font(70), fill=BLACK, anchor="mm")
        save(canvas, d, i)
    return encode("worst3", d, len(plan), sounds)


# --- Solo-dev clips (11.12.2026) -------------------------------------------
# store-assets/social/README.md "Solo-Dev-Videos": the developer behind the
# game, no face, an AI voice (tool/solo_dev_voice.py) with the subtitles in
# the picture. What the voice says is checked against the code there; what
# the picture shows is the app (tool/generate_reels.dart).

VOICE_GAP = 8          # frames between two lines of the voice
AI_TAG = "AI voice"


def voice(name: str) -> list[dict]:
    """The lines of [name]'s voice, each with its first and last frame."""
    meta = json.load(open(f"build/video/voice-{name}/lines.json"))
    at, out = 4, []
    for line in meta["lines"]:
        n = math.ceil(line["seconds"] * FPS)
        out.append({**line, "start": at, "end": at + n})
        at += n + VOICE_GAP
    return out


def line_at(lines: list[dict], i: int) -> int:
    """Index of the line being spoken (or last spoken) at frame [i]."""
    k = 0
    for n, line in enumerate(lines):
        if i >= line["start"]:
            k = n
    return k


def subtitle(canvas: Image.Image, line: dict, i: int, y: int) -> int:
    """The part of [line] being spoken at frame [i]: the line in chunks of a
    few words, each shown for its share of the line by length."""
    words = line["text"].split()
    chunks, cur = [], []
    for w in words:
        cur.append(w)
        if len(" ".join(cur)) >= 18 or w.endswith((".", ",", "?", ":")):
            chunks.append(" ".join(cur))
            cur = []
    if cur:
        chunks.append(" ".join(cur))
    # A word on its own flashes by: it joins the chunk before it.
    merged = []
    for c in chunks:
        if merged and len(c) < 8:
            merged[-1] += " " + c
        else:
            merged.append(c)
    chunks = merged
    total = sum(len(c) for c in chunks)
    t = (min(max(i, line["start"]), line["end"] - 1) - line["start"]) / max(
        1, line["end"] - line["start"])
    acc, pick = 0, chunks[-1]
    for c in chunks:
        acc += len(c)
        if t < acc / total:
            pick = c
            break
    return boxes(canvas, [pick.upper()], y, size=64)


def ai_tag(canvas: Image.Image):
    draw = ImageDraw.Draw(canvas)
    draw.text((W - 40, 58), AI_TAG, font=font(28, 800), fill=(200, 200, 215),
              anchor="rm")


def voice_sounds(lines: list[dict]) -> list[tuple]:
    return [(line["wav"], line["start"], 1.0, 0.0, 1.6) for line in lines]


def end_frame(card: Image.Image, lines: list[dict], i: int) -> Image.Image:
    canvas = card.copy()
    subtitle(canvas, lines[-1], i, 1460)
    return canvas


# --- bugfix: solo-dev clip 1 ------------------------------------------------


def bugfix():
    """Bug and fix: the tray piece that grew when it turned (owner,
    11.12.2026), on the old tray (`main` before the fix) and with
    `trayCellSize`. The sizes on screen are measured in the scene."""
    from encode_video import end_card

    old = load("trayturn-old", 1)
    new = load("trayturn", 1)
    lines = voice("bugfix")
    sizes_old = [s["cellPx"] for s in old["layout"]["facts"]["sizes"]]
    sizes_new = [s["cellPx"] for s in new["layout"]["facts"]["sizes"]]
    assert max(sizes_new) == min(sizes_new), "the fix must keep the size"
    small, big = min(sizes_old), max(sizes_old)
    grow = round((big / small - 1) * 100)
    crop_top, gy = 1000, 430
    turns = len(sizes_old) - 1

    def turned(j: int) -> int:
        # The turns land on frames 30, 60, … of a scene (events.json).
        return 0 if j < 30 else min(turns, (j - 30) // 30 + 1)

    def looped(scene: dict, i: int) -> int:
        # The scene is periodic after its first turn: two turns, 60 frames.
        n = scene["frames"]
        return i if i < n else 120 + (i - 120) % 120

    old_end = lines[1]["end"] + 12
    new_end = lines[2]["end"] + 14
    # The last line goes on the end card.
    shift = new_end + 6 - lines[3]["start"]
    lines[3] = {**lines[3], "start": lines[3]["start"] + shift,
                "end": lines[3]["end"] + shift}
    card_end = lines[3]["end"] + 36
    card = end_card()
    d = out_dir_for("bugfix")
    sounds = voice_sounds(lines)
    for i in range(card_end):
        if i >= new_end:
            if i == new_end:
                last = canvas
            t = min(1.0, (i - new_end + 1) / 8)
            canvas = Image.blend(last, end_frame(card, lines, i), t) if t < 1 else \
                end_frame(card, lines, i)
            ai_tag(canvas)
            save(canvas, d, i)
            continue
        before = i < old_end
        sc = old if before else new
        j = looped(sc, i if before else i - old_end)
        if (j - 30) % 30 == 0 and j >= 30:
            sounds.append((SFX["place"], i, 1.3, 0.0, 0.9))
        f = frame(sc, j)
        canvas = Image.new("RGB", (W, H), bg_of(f))
        canvas.paste(f.crop((0, crop_top, W, H)), (0, gy))
        sizes = sizes_old if before else sizes_new
        k = turned(j)
        cell = sizes[k]
        rect = sc["layout"]["facts"]["sizes"][k]["rect"]
        color = RED if before else GREEN
        draw = ImageDraw.Draw(canvas)
        x, y, w, h = rect
        border(draw, x, y - crop_top + gy, w, h, color, width=7, radius=18)
        pill(draw, 50, 330, "BEFORE" if before else "AFTER", color,
             "x" if before else "check", size=40)
        # The size as drawn, measured in the scene.
        label = f"1 block = {round(cell)} px"
        if before and cell > small:
            label += f"  (+{grow}%)"
        outlined(draw, (W / 2, gy + (H - crop_top) + 70), label, 60,
                 fill=YELLOW if before and cell > small else WHITE, stroke=8)
        line = lines[line_at(lines[:3], i)]
        subtitle(canvas, line, i, 110)
        ai_tag(canvas)
        save(canvas, d, i)
    print(f"  bugfix: old {small:.0f} -> {big:.0f} px (+{grow}%), "
          f"new {sizes_new[0]:.0f} px; {card_end / FPS:.1f} s")
    return encode("bugfix", d, card_end, sounds,
                  out="store-assets/video/qubble-solodev-bugfix.mp4",
                  music_volume=0.12)


# --- noads: solo-dev clip 3 -------------------------------------------------

# The game-over screen of the dontdo scene (1080×1920 frame pixels), as
# rendered: the optional video, play again, keep playing for coins.
GAME_OVER_BUTTONS = {
    "double": (287, 750, 795, 905),
    "again": (104, 1280, 978, 1470),
    "keep": (104, 1490, 978, 1636),
}


def noads():
    """Why the game has no forced ads (CLAUDE.md, Monetarisierungs-Regeln):
    a run, then the real game-over screen, button by button."""
    from encode_video import end_card

    play = load("chase", 1)
    over = load("dontdo", 1)
    lines = voice("noads")
    crop = (0, 120, 1080, 1905)
    scale = 0.62
    gw, gh = round(1080 * scale), round(1785 * scale)
    gx, gy = (W - gw) // 2, 430
    over_at = event_frame(over, "gameOver") or 26
    seg_over = lines[2]["start"] - 6
    seg_card = lines[5]["start"] - 6
    frames = lines[5]["end"] + 36
    card = end_card()
    d = out_dir_for("noads")
    sounds = voice_sounds(lines) + game_sounds(play, end=seg_over, vol=0.7)
    focus = {2: ("again", "NO VIDEO", GREEN, "check"),
             3: ("keep", "COINS, NEVER AN AD", GREEN, "check"),
             4: ("double", "ONLY IF YOU WANT", YELLOW, "check")}
    last = None
    for i in range(frames):
        if i >= seg_card:
            t = min(1.0, (i - seg_card + 1) / 8)
            canvas = end_frame(card, lines, i)
            if t < 1:
                canvas = Image.blend(last, canvas, t)
            ai_tag(canvas)
            save(canvas, d, i)
            continue
        if i < seg_over:
            f = frame(play, i)
        else:
            f = frame(over, over_at + 40 + (i - seg_over))
        canvas = Image.new("RGB", (W, H), (20, 18, 34))
        place(canvas, f, crop, (gw, gh), (gx, gy))
        draw = ImageDraw.Draw(canvas)
        k = line_at(lines[:5], i)
        if i < seg_over and k == 1:
            # "No banners. No ads between rounds."
            mid = (lines[1]["start"] + lines[1]["end"]) // 2
            stamp(canvas, "NO BANNERS", (W / 2, gy + gh * 0.30), 80, RED,
                  alpha=min(1.0, (i - lines[1]["start"] + 1) / 4))
            if i >= mid:
                stamp(canvas, "NO ADS BETWEEN ROUNDS", (W / 2, gy + gh * 0.55), 62,
                      RED, angle=6, alpha=min(1.0, (i - mid + 1) / 4))
        if k in focus and i >= seg_over:
            key, text, color, icon = focus[k]
            x0, y0, x1, y1 = GAME_OVER_BUTTONS[key]
            bx = gx + (x0 - crop[0]) * scale
            by = gy + (y0 - crop[1]) * scale
            border(draw, bx, by, (x1 - x0) * scale, (y1 - y0) * scale, color,
                   width=8, radius=30)
            f2 = font(40)
            pw = draw.textlength(text, font=f2) + 66 + 44
            pill(draw, int((W - pw) / 2), 330, text, color, icon, size=40)
        subtitle(canvas, lines[k], i, 110)
        ai_tag(canvas)
        last = canvas
        save(canvas, d, i)
    print(f"  noads: {frames / FPS:.1f} s")
    return encode("noads", d, frames, sounds,
                  out="store-assets/video/qubble-solodev-noads.mp4",
                  music_volume=0.12)


# --- testers: looking for playtesters --------------------------------------

# The feedback screen as tool/review_screens.dart renders it (vet-14-feedback,
# 1080×2400): the "Send by email" button.
FEEDBACK_SHOT = "build/review/en/vet-14-feedback.png"
FEEDBACK_SEND = (60, 2080, 1020, 2232)
# The same screen while the thank-you is on offer (vet-15-feedback-reward):
# its note above the button.
FEEDBACK_REWARD_SHOT = "build/review/en/vet-15-feedback-reward.png"
FEEDBACK_REWARD_NOTE = (44, 1806, 1036, 2044)


def testers(name: str = "testers"):
    """Looking for playtesters (owner, 20.12.2026): a run, then the real
    feedback screen (Settings -> Send feedback), then a second run.
    `testers-reward` adds the one-time thank-you (owner, 24.12.2026) on the
    screen that offers it."""
    from encode_video import end_card

    play = load("chase", 1)
    reward = name == "testers-reward"
    shot = Image.open(FEEDBACK_REWARD_SHOT if reward else FEEDBACK_SHOT
                      ).convert("RGB")
    lines = voice(name)
    n = len(lines)
    comments = n - 3      # the line about the comments
    crop = (0, 120, 1080, 1905)
    scale = 0.62
    gw, gh = round(1080 * scale), round(1785 * scale)
    gx, gy = (W - gw) // 2, 430
    fs = 0.6
    fw, fh = round(shot.width * fs), round(shot.height * fs)
    fx, fy = (W - fw) // 2, 440
    shot_from = lines[2]["start"] - 6
    shot_to = lines[comments]["start"] - 6
    seg_card = lines[n - 1]["start"] - 6
    frames = lines[n - 1]["end"] + 36
    card = end_card()
    d = out_dir_for(name)
    # After the feedback screen a second run: the first one has ended by then.
    after = load("rescue", 1)
    sounds = voice_sounds(lines) + game_sounds(play, end=shot_from, vol=0.6)
    sounds += game_sounds(after, offset=shot_to, end=seg_card - shot_to, vol=0.6)
    last = None
    for i in range(frames):
        if i >= seg_card:
            t = min(1.0, (i - seg_card + 1) / 8)
            canvas = end_frame(card, lines, i)
            if t < 1:
                canvas = Image.blend(last, canvas, t)
            ai_tag(canvas)
            save(canvas, d, i)
            continue
        k = line_at(lines[:n - 1], i)
        if shot_from <= i < shot_to:
            canvas = Image.new("RGB", (W, H), bg_of(shot))
            canvas.paste(shot.resize((fw, fh), Image.LANCZOS), (fx, fy))
            draw = ImageDraw.Draw(canvas)
            if k == 2:
                text, color = "SETTINGS · SEND FEEDBACK", GREEN
            elif reward and k == 4:
                text, color = "500 COINS, ONCE", YELLOW
                x0, y0, x1, y1 = FEEDBACK_REWARD_NOTE
                border(draw, fx + x0 * fs, fy + y0 * fs, (x1 - x0) * fs,
                       (y1 - y0) * fs, YELLOW, width=8, radius=24)
            else:
                text, color = "YOUR OWN MAIL APP", GREEN
                x0, y0, x1, y1 = FEEDBACK_SEND
                border(draw, fx + x0 * fs, fy + y0 * fs, (x1 - x0) * fs,
                       (y1 - y0) * fs, YELLOW, width=8, radius=40)
            f2 = font(40)
            pw = draw.textlength(text, font=f2) + 66 + 44
            pill(draw, int((W - pw) / 2), 330, text, color, "check", size=40)
        else:
            f = frame(play, i) if i < shot_from else frame(after, i - shot_to)
            canvas = Image.new("RGB", (W, H), (20, 18, 34))
            place(canvas, f, crop, (gw, gh), (gx, gy))
            if k == 0 and i >= lines[0]["start"] + 20:
                stamp(canvas, "PLAYTESTERS WANTED", (W / 2, gy + gh * 0.32), 70,
                      GREEN, alpha=min(1.0, (i - lines[0]["start"] - 19) / 4))
            if k == comments:
                stamp(canvas, "OR COMMENT BELOW", (W / 2, gy + gh * 0.32), 70,
                      YELLOW, angle=6, alpha=min(1.0, (i - lines[comments]["start"] + 1) / 4))
        subtitle(canvas, lines[k], i, 110)
        ai_tag(canvas)
        last = canvas
        save(canvas, d, i)
    print(f"  {name}: {frames / FPS:.1f} s")
    return encode(name, d, frames, sounds,
                  out=f"store-assets/video/qubble-solodev-{name}.mp4",
                  music_volume=0.12)


FORMATS = {"quiz": quiz, "dontdo": dontdo, "catvsdog": catvsdog, "dotpov": dotpov,
           "worst3": worst3, "bugfix": bugfix, "noads": noads, "testers": testers,
           "testers-reward": lambda: testers("testers-reward")}
# The YouTube quiz series in the winter look (December 2026): one quiz per
# Qubbie, then a second round from 18.12.
_WINTER_QUIZZES = [f"winterquiz-{p}" for p in (
    "funki", "optik", "kiki", "frosti", "pyra", "zapp", "glim", "prisma", "bit")]
_WINTER_QUIZZES += [f"winterquiz2-{p}" for p in (
    "funki", "optik", "kiki", "frosti", "pyra", "zapp", "glim")]
for _name in _WINTER_QUIZZES:
    FORMATS[_name] = lambda r=_name: quiz(r, f"store-assets/video/qubble-{r}.mp4")

if __name__ == "__main__":
    for name in sys.argv[1:] or list(FORMATS):
        FORMATS[name]()
