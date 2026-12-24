#!/usr/bin/env python3
"""The AI voice of the solo-dev clips (owner, 11.12.2026: "Stimme in den
Videos, ne gute KI-Stimme"; store-assets/social/README.md "Solo-Dev-Videos").

Kokoro through kokoro-onnx (library MIT, model Apache 2.0), English, voice
`af_heart`. One WAV per line of a clip's script, at 22050 Hz like the game's
own sounds (tool/social_formats.py pitches every sound from 22050), plus
`lines.json` with each line's text and length, which the composer times the
cuts and the subtitles by.

Not part of the app and not in pubspec: it runs in a venv of its own.

    python3 -m venv /tmp/tts && /tmp/tts/bin/pip install kokoro-onnx soundfile
    # model files from the kokoro-onnx GitHub releases (model-files-v1.0):
    #   kokoro-v1.0.onnx, voices-v1.0.bin -> $KOKORO_DIR
    KOKORO_DIR=/path/to/models /tmp/tts/bin/python tool/solo_dev_voice.py bugfix
    # -> build/video/voice-bugfix/line-NN.wav + lines.json
"""

from __future__ import annotations

import json
import os
import subprocess
import sys

VOICE = "af_heart"
SPEED = 1.05

# What the voice says, line by line. Every claim is checked against the code:
# bugfix  — lib/ui/widgets/tray_view.dart `trayCellSize` and its doc comment;
#           the sizes on screen come from the scene's layout.json.
# noads   — CLAUDE.md "Monetarisierungs-Regeln", lib/monetization/ads.dart
#           (rewarded is the only format), GameController.reviveWithCoins
#           (keep playing costs coins, never an ad), and the game-over
#           screen in the clip itself (Play again, Keep playing · coins,
#           Double coins with the video icon).
# testers — owner's idea, 20.12.2026 (queue task Q7): looking for playtesters.
#           The in-game route is Settings -> "Send feedback"
#           (lib/ui/screens/settings_screen.dart, l10n `settingsFeedback`),
#           which opens lib/ui/screens/feedback_screen.dart; the clip shows
#           that screen as rendered (tool/review_screens.dart vet-14-feedback).
#           Nothing is sent by the app: the player's own mail app opens,
#           with the version and the device type attached (`_context` there,
#           l10n `feedbackAttachmentNote`).
#           No reward is named in `testers`; `testers-reward` names the
#           one-time thank-you (lib/game/tester_reward.dart, 500 coins, paid
#           when the mail app opens; owner, 24.12.2026), for once a release
#           with it is out (store-assets/social/README.md "Testspieler-Video").
SCRIPTS = {
    "bugfix": [
        "Solo dev bug report. In my block puzzle, this piece grew whenever "
        "you turned it on its side.",
        "The tray fitted width and height separately. On its side, the piece "
        "got the wider room, and grew.",
        "The fix: only the longer side counts. Now a turn never changes the "
        "size.",
        "Qubble. Free on Google Play.",
    ],
    "noads": [
        "I make this block puzzle on my own, and it has no forced ads.",
        "No banners. No ads between rounds.",
        "Lost a round? Play again right away. No video.",
        "Keep playing costs coins, never an ad.",
        "The only ads are videos you choose, for a bonus, like double coins.",
        "Qubble. Free on Google Play.",
    ],
    "testers": [
        "I make this block puzzle on my own, and I'm looking for playtesters.",
        "Play a few rounds. Then tell me what annoys you, and what's missing.",
        "Right in the game: Settings, Send feedback.",
        "It opens your own mail app. Only the game version and device type "
        "go with it.",
        "Or just write it in the comments.",
        "What you tell me shapes the next updates.",
        "Qubble. Free on Google Play.",
    ],
    "testers-reward": [
        "I make this block puzzle on my own, and I'm looking for playtesters.",
        "Play a few rounds. Then tell me what annoys you, and what's missing.",
        "Right in the game: Settings, Send feedback.",
        "It opens your own mail app. Only the game version and device type "
        "go with it.",
        "As a thank-you, your first feedback gets you 500 coins, once.",
        "Or just write it in the comments.",
        "What you tell me shapes the next updates.",
        "Qubble. Free on Google Play.",
    ],
}


def main() -> int:
    import soundfile  # type: ignore
    from kokoro_onnx import Kokoro  # type: ignore

    models = os.environ.get("KOKORO_DIR", ".")
    kokoro = Kokoro(os.path.join(models, "kokoro-v1.0.onnx"),
                    os.path.join(models, "voices-v1.0.bin"))
    for name in sys.argv[1:] or list(SCRIPTS):
        out = f"build/video/voice-{name}"
        os.makedirs(out, exist_ok=True)
        lines = []
        for i, text in enumerate(SCRIPTS[name], start=1):
            samples, rate = kokoro.create(text, voice=VOICE, speed=SPEED,
                                          lang="en-us")
            raw = os.path.join(out, f"raw-{i:02d}.wav")
            wav = os.path.join(out, f"line-{i:02d}.wav")
            soundfile.write(raw, samples, rate)
            subprocess.run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
                            "-i", raw, "-ar", "22050", "-ac", "1", wav], check=True)
            os.remove(raw)
            lines.append({"text": text, "wav": wav,
                          "seconds": round(len(samples) / rate, 3)})
            print(f"  {name} {i}: {lines[-1]['seconds']:.2f} s  {text}")
        json.dump({"voice": VOICE, "speed": SPEED, "lines": lines},
                  open(os.path.join(out, "lines.json"), "w"), indent=2)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
