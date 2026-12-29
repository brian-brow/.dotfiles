#!/usr/bin/env python3
"""Theme the desktop from a wallpaper, keeping real ANSI hues.

Aether extracts the image's tint; this script rebuilds all 16 colors in OKLCH
so red stays red and green stays green, muted toward the wallpaper, then hands
the result to Aether to apply.

Usage: palette.py <image>             apply the theme
       palette.py <image> --dry-run   print the colors.toml, change nothing
"""

import json
import math
import os
import subprocess
import sys
import tempfile

# Lightness / chroma of each role. Tuned against Omarchy's gallery "palette" theme for beach.jpg.
ACCENT_L, ACCENT_C = 0.62, 0.05   # red, green, yellow, magenta, orange
BLUE_C, CYAN_C = 0.03, 0.06       # blue and cyan follow the image's hues
BRIGHT_STEP = 0.10                # bright colors are this much lighter
TINT_C = 0.02                     # chroma of the background and foreground tint

# Fixed hues (degrees) for the colors the image must not recolor.
HUE = {"red": 22, "green": 137, "yellow": 82, "magenta": 325, "orange": 49, "brown": 80}


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def linear_to_srgb(c):
    c = min(max(c, 0.0), 1.0)
    return c * 12.92 if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055


def hex_to_oklch(hex_color):
    r, g, b = (srgb_to_linear(int(hex_color[i:i + 2], 16) / 255) for i in (1, 3, 5))
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    return L, math.hypot(a, bb), math.degrees(math.atan2(bb, a)) % 360


def oklch(L, C, h):
    """Hex for an OKLCH color; out-of-gamut channels are clipped."""
    a, b = C * math.cos(math.radians(h)), C * math.sin(math.radians(h))
    l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3
    m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3
    s = (L - 0.0894841775 * a - 1.2914855480 * b) ** 3
    rgb = (
        4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
    )
    return "#" + "".join(f"{round(linear_to_srgb(c) * 255):02x}" for c in rgb)


def build(base_hex, accent_hex):
    """All theme colors from the image's background and accent colors."""
    _, base_c, base_h = hex_to_oklch(base_hex)
    _, accent_c, accent_h = hex_to_oklch(accent_hex)
    # A grey image has no meaningful hue: keep its tint neutral.
    tint = TINT_C if base_c > 0.01 else 0.0
    accent_chroma = 0.066 if accent_c > 0.01 else 0.0

    c = {
        "background": oklch(0.21, tint, base_h),
        "lighter_bg": oklch(0.28, tint, base_h),
        "dark_bg": oklch(0.19, tint, base_h),
        "darker_bg": oklch(0.15, tint * 1.5, base_h),
        "foreground": oklch(0.83, tint, accent_h),
        "light_fg": oklch(0.87, tint, accent_h),
        "bright_fg": oklch(0.91, tint, accent_h),
        "dark_fg": oklch(0.70, tint, accent_h),
        "muted": oklch(0.43, tint / 2, base_h),
        "accent": oklch(0.61, accent_chroma, accent_h),
    }
    for name in ("red", "green", "yellow", "magenta", "orange"):
        c[name] = oklch(ACCENT_L, ACCENT_C, HUE[name])
    c["brown"] = oklch(0.45, 0.03, HUE["brown"])
    c["blue"] = oklch(ACCENT_L, BLUE_C, base_h)
    c["cyan"] = oklch(ACCENT_L, CYAN_C, accent_h)
    for name in ("red", "green", "yellow", "blue", "magenta", "cyan"):
        L, C, h = hex_to_oklch(c[name])
        c["bright_" + name] = oklch(L + BRIGHT_STEP, C, h)
    c["bright_black"] = oklch(0.51, 0.0, 0)
    return c


def colors_toml(c):
    ansi = [c["background"], c["red"], c["green"], c["yellow"], c["blue"], c["magenta"], c["cyan"], c["dark_fg"],
            c["bright_black"], c["bright_red"], c["bright_green"], c["bright_yellow"], c["bright_blue"],
            c["bright_magenta"], c["bright_cyan"], c["bright_fg"]]
    keys = {
        "accent": c["accent"], "cursor": c["foreground"],
        "foreground": c["foreground"], "background": c["background"],
        "selection_foreground": c["background"], "selection_background": c["accent"],
        "bg": c["background"], "lighter_bg": c["lighter_bg"], "dark_bg": c["dark_bg"], "darker_bg": c["darker_bg"],
        "fg": c["foreground"], "light_fg": c["light_fg"], "bright_fg": c["bright_fg"], "dark_fg": c["dark_fg"],
        "muted": c["muted"], "selection": c["accent"],
    }
    for name in ("red", "green", "yellow", "blue", "magenta", "cyan", "orange", "brown"):
        keys[name] = c[name]
    for name in ("red", "green", "yellow", "blue", "magenta", "cyan"):
        keys["bright_" + name] = c["bright_" + name]
    keys.update({f"color{i}": v for i, v in enumerate(ansi)})
    return 'mode = "dark"\n' + "".join(f'{k} = "{v}"\n' for k, v in keys.items())


def main():
    args = [a for a in sys.argv[1:] if a != "--dry-run"]
    if len(args) != 1 or not os.path.isfile(args[0]):
        sys.exit("Usage: palette.py <image> [--dry-run]")
    image = args[0]

    # out = subprocess.run(["aether", "--extract-palette", image, "--json"], capture_output=True, text=True, check=True)
    # extracted = json.loads(out.stdout)["colors"]
    # toml = colors_toml(build(extracted[0], extracted[4]))

    if "--dry-run" in sys.argv:
        # print(toml, end="")
        return
    # with tempfile.NamedTemporaryFile("w", suffix=".toml", delete=False) as f:
        # f.write(toml)
    try:
        # subprocess.run(["aether", "--import-colors-toml", f.name, "--wallpaper", image], check=True)
        subprocess.run(["awww", "img", image, "--transition-type", "center"], check=True)
    finally:
        print("ok")
        #os.unlink(f.name)


if __name__ == "__main__":
    main()
