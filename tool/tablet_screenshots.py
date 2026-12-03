#!/usr/bin/env python3
"""Puts the tablet screenshots in order, for Play's two tablet slots.

    QUBBLE_DEVICE=tablet7  flutter test tool/generate_screenshots.dart
    QUBBLE_DEVICE=tablet10 flutter test tool/generate_screenshots.dart
    python3 tool/tablet_screenshots.py            # -> store-assets/<lang>/tablet-*.png

    QUBBLE_SEASON=winter QUBBLE_DEVICE=tablet7  flutter test tool/generate_screenshots.dart
    QUBBLE_SEASON=winter QUBBLE_DEVICE=tablet10 flutter test tool/generate_screenshots.dart
    python3 tool/tablet_screenshots.py --winter   # -> store-assets/winter/<lang>/tablet-*.png

The winter set needs the standard renders as well: the quests and
achievements frames have nothing of the event and are taken from them, as the
phone set does (tool/caption_screenshots.py --winter).

Google, for "Chromebook and tablets" (preview-assets page, read 03.12.2026):
"a minimum of 4 screenshots", "Upload screenshots between 1,080 and 7,680px",
"Use a 16:9 aspect ratio for landscape and a 9:16 aspect ratio for portrait",
and "Exclude additional text that is not part of your core app experience, as
this can get cut off on Play homepages". So, unlike the phone set, there is
no caption and no montage: every frame is one of the app's screens as the
generator drew it, 1080 × 1920, saved without alpha ("JPEG or 24-bit PNG (no
alpha)"). `tablet-7-*` was laid out 600 dp wide, `tablet-10-*` 800 dp wide.
tool/export_play_metadata.py hands them to the API as sevenInchScreenshots
and tenInchScreenshots.
"""

from __future__ import annotations

import glob
import os
import sys

from PIL import Image

LOCALES = ["en", "de", "es", "pt"]
SIZE = (1080, 1920)
# Play slot -> the generator's QUBBLE_DEVICE.
DEVICES = {"7": "tablet7", "10": "tablet10"}

# The phone set's order without its montages (designs, rewards) and without
# its caption-only frame: the opener, the clear, the nest, the combo, then
# quests and achievements, the Daily Challenge and the home screen.
FRAMES = ["qubbie", "clear", "nest", "combo", "quests", "achievements", "daily", "home"]
# As the phone's winter set: the calendar second; the Daily makes room for it.
WINTER_FRAMES = ["qubbie", "calendar", "nest", "clear", "combo", "quests",
                 "achievements", "home"]


def source(device: str, locale: str, frame: str, winter: bool) -> str:
    """The render of one frame; in winter, the standard one where the event
    changes nothing."""
    if winter:
        path = f"build/screenshots/{device}-winter/{locale}/{frame}.png"
        if os.path.exists(path):
            return path
    return f"build/screenshots/{device}/{locale}/{frame}.png"


def flatten(path: str) -> Image.Image:
    image = Image.open(path)
    # 600 dp at 1.8× is 1920 px plus rounding: the generator's last row comes
    # out empty and transparent. Nothing else may differ.
    if image.size not in (SIZE, (SIZE[0], SIZE[1] + 1)):
        sys.exit(f"{path}: {image.size}, expected {SIZE}")
    image = image.crop((0, 0) + SIZE)
    alpha = image.getchannel("A") if "A" in image.getbands() else None
    if alpha is not None and alpha.getextrema()[0] < 255:
        sys.exit(f"{path}: transparent pixels inside the frame")
    return image.convert("RGB")


def main() -> int:
    winter = "--winter" in sys.argv[1:]
    frames = WINTER_FRAMES if winter else FRAMES
    root = "store-assets/winter" if winter else "store-assets"
    for locale in LOCALES:
        out = f"{root}/{locale}"
        for old in glob.glob(f"{out}/tablet-*.png"):
            os.remove(old)
        for slot, device in DEVICES.items():
            for i, frame in enumerate(frames, start=1):
                path = source(device, locale, frame, winter)
                if not os.path.exists(path):
                    sys.exit(f"{path} is missing — render it first (see the top of this file)")
                flatten(path).save(f"{out}/tablet-{slot}-{i}-{frame}.png", optimize=True)
        print(f"  ✓ {out}: {len(frames)} × 7-inch, {len(frames)} × 10-inch")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
