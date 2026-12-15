#!/usr/bin/env python3
"""Makes the pictures of Settings > How it works (0.4.7).

The app draws every screen with invented values (its picture mode, --snapshots);
this script cuts the parts the guide shows out of those pictures, by day and by night,
and puts them in App/Resources/Guide. Run it after a change to a screen, then `xcodegen generate`:

    python3 Tools/guide-pictures.py ["path/to/AMS Tria Menu.app"]

No real data: the picture mode only knows invented values.
"""
import os, subprocess, sys, tempfile
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "App", "Resources", "Guide")
APP = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
    HERE, "..", "build", "Build", "Products", "Release", "AMS Tria Menu.app")

# 3 pixels a point, so the bigger view (1.5 times) stays sharp. GuidePicture.pixelsPerPoint must match.
SCALE = 3

# name in the guide: (picture of the picture mode, cut-out in points: left, top, right, bottom or None for all, extra strip on top in points)
PARTS = {
    "menubar":     ("menubar", None, 16),
    "panel":       ("panel-todo", None, 0),
    "today":       ("panel-todo", (0, 38, 300, 146), 0),
    "nonote":      ("panel-no-note", (0, 38, 300, 114), 0),
    "tomorrow":    ("panel-todo", (0, 146, 300, 236), 0),
    "bodybattery": ("panel-todo", (0, 232, 300, 362), 0),
}

def main():
    with tempfile.TemporaryDirectory() as folder:
        subprocess.run([os.path.join(APP, "Contents", "MacOS", "AMS Tria Menu"), "--snapshots", folder, "--scale", str(SCALE)],
                       check=True, timeout=240)
        os.makedirs(OUT, exist_ok=True)
        for name, (source, box, strip) in PARTS.items():
            for tag in ("day", "night"):
                image = Image.open(os.path.join(folder, f"{source}-{tag}.png")).convert("RGB")
                if box:
                    image = image.crop(tuple(SCALE * v for v in box))
                if strip:
                    # room above the items for their numbered circles, in the colour of the bar
                    fill = image.getpixel((0, 0))
                    tall = Image.new("RGB", (image.width, image.height + SCALE * strip), fill)
                    tall.paste(image, (0, SCALE * strip))
                    image = tall
                path = os.path.join(OUT, f"guide-{name}-{tag}.png")
                image.save(path, optimize=True)
                print(f"{os.path.basename(path)}  {image.width // SCALE} x {image.height // SCALE} points")

if __name__ == "__main__":
    main()
