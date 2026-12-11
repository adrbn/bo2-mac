#!/usr/bin/env python3
"""Generate the README's poster-style images (docs/assets/art/*.svg).

GitHub shows SVGs through <img>, which loads no font and no outside file, so the
titles are drawn as paths from Anton (SIL Open Font License) and the photos are
embedded. Edit the texts below, run `python3 tools/readme_art/make_art.py`, commit.

Usage: make_art.py [--font PATH]   (default: ~/Library/Fonts/Anton-Regular.ttf)
"""
import base64
import io
import pathlib
import sys

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parent.parent / "docs" / "assets" / "art"
W = 900

YELLOW = "#ffc83d"
INK = "#080808"
PAPER = "#f5f2ea"
THEMES = {
    "dark": {"text": PAPER, "card": "#151b23", "muted": "#9198a1", "accent": YELLOW, "button": "#1b1f26"},
    "light": {"text": "#1f2328", "card": "#f6f8fa", "muted": "#59636e", "accent": "#c2410c", "button": "#eef1f4"},
}

TITLES = {
    "steps": "Three steps",
    "how": "How it works",
    "found": "What we found",
    "next": "What's next",
    "install": "Install",
    "limits": "Limits",
}
STEPS = ["Download the app", "Point it at Steam", "Play"]
HOW = ["Check", "Lift", "Fold", "Runtime", "Threads"]
FOUND = [
    ("43 → 58", "The GPU got the whole map, every frame"),
    ("8 → 0", "One rounding mode shook the camera"),
    ("12 → 0", "Our own log caused the stutter"),
]
NEXT = [
    ("Now", ["Two Macs together"]),
    ("Soon", ["No shader wait", "Above 60 at 120 Hz", "Vibration"]),
    ("Later", ["Grief and Turned", "Crossplay servers"]),
]
STATS = [("150,000", "functions translated"), ("0", "lines of Wine"), ("1", "native process")]
MODES = [("campaign", "Campaign"), ("zombies", "Zombies"), ("multiplayer", "Multiplayer")]


class Anton:
    def __init__(self, path):
        self.font = TTFont(path)
        self.glyphs = self.font.getGlyphSet()
        self.cmap = self.font.getBestCmap()
        self.upm = self.font["head"].unitsPerEm
        self.hmtx = self.font["hmtx"]

    def _names(self, text):
        missing = [c for c in text if ord(c) not in self.cmap]
        if missing:
            raise SystemExit(f"Anton has no glyph for {missing!r} in {text!r}")
        return [self.cmap[ord(c)] for c in text]

    def width(self, text, size, spacing=0.0):
        names = self._names(text)
        units = sum(self.hmtx[n][0] for n in names)
        return units * size / self.upm + spacing * max(len(names) - 1, 0)

    def path(self, text, size, x, y, fill, spacing=0.0, anchor="start"):
        """One <path> for `text`, baseline at y; anchor start|middle|end."""
        if anchor != "start":
            w = self.width(text, size, spacing)
            x -= w / 2 if anchor == "middle" else w
        scale = size / self.upm
        pen = SVGPathPen(self.glyphs)
        for name in self._names(text):
            self.glyphs[name].draw(TransformPen(pen, (scale, 0, 0, -scale, x, y)))
            x += self.hmtx[name][0] * scale + spacing
        return f'<path d="{pen.getCommands()}" fill="{fill}"/>'


def photo(name, width):
    """The still, resized to twice its drawn width (sharp on Retina, no heavier than needed)."""
    img = Image.open(HERE / f"{name}.jpg")
    img = img.resize((width * 2, round(img.height * width * 2 / img.width)), Image.LANCZOS)
    buf = io.BytesIO()
    img.save(buf, "JPEG", quality=78, optimize=True)
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode()


def svg(h, body, label, w=W):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" '
            f'role="img" aria-label="{label}">{body}</svg>\n')


def photo_card(name, w, h, shade, extra, pos="xMidYMid", radius=10):
    """A rounded photo with a shade gradient on top; `shade` = list of (offset, opacity), top to bottom."""
    stops = "".join(f'<stop offset="{o}" stop-color="{INK}" stop-opacity="{a}"/>' for o, a in shade)
    return (f'<defs><clipPath id="c"><rect width="{w}" height="{h}" rx="{radius}"/></clipPath>'
            f'<linearGradient id="g" x1="0" y1="0" x2="0" y2="1">{stops}</linearGradient></defs>'
            f'<g clip-path="url(#c)"><image href="{photo(name, w)}" width="{w}" height="{h}" '
            f'preserveAspectRatio="{pos} slice"/><rect width="{w}" height="{h}" fill="url(#g)"/></g>{extra}')


def write(name, content):
    (OUT / name).write_text(content)
    print(f"{name:28} {len(content) // 1024:5} KB")


def make_hero(a):
    h = 520
    title = a.path("BLACK OPS II", 108, 36, 380, PAPER) + a.path("ON YOUR MAC", 108, 36, 478, PAPER)
    write("hero.svg", svg(h, photo_card("multiplayer", W, h, [(0, 0), (0.3, 0), (0.86, 0.95)], title),
                          "Black Ops II on your Mac"))


def make_buttons(a):
    def button(text, bg, fg, label):
        w = round(a.width(text, 22) + 60)
        body = f'<rect width="{w}" height="52" rx="6" fill="{bg}"/>' + a.path(text, 22, w / 2, 36, fg, anchor="middle")
        return svg(52, body, label, w)
    write("btn-download.svg", button("DOWNLOAD", YELLOW, INK, "Download"))
    for theme, t in THEMES.items():
        write(f"btn-watch-{theme}.svg", button("WATCH IT RUN", t["button"], t["text"], "Watch it run"))
        write(f"btn-together-{theme}.svg", button("PLAY TOGETHER", t["button"], t["text"], "Play together"))


def make_tiles(a):
    w, h = 290, 250
    for key, title in MODES:
        text = a.path(title.upper(), 30, 18, 200, PAPER) + a.path("60 FPS", 20, 18, 232, YELLOW, spacing=1)
        pos = "xMinYMid" if key == "multiplayer" else "xMidYMid"
        write(f"tile-{key}.svg", svg(h, photo_card(key, w, h, [(0, 0), (0.3, 0), (1, 0.9)], text, pos),
                                     f"{title}, 60 fps", w))


def make_titles(a):
    for key, text in TITLES.items():
        for theme, t in THEMES.items():
            write(f"title-{key}-{theme}.svg", svg(76, a.path(text.upper(), 64, 0, 66, t["text"]), text))


def make_steps(a):
    h, gap = 190, 10
    cw = (W - 2 * gap) / 3
    for theme, t in THEMES.items():
        body = ""
        for i, label in enumerate(STEPS):
            x = i * (cw + gap)
            body += f'<rect x="{x:.1f}" width="{cw:.1f}" height="{h}" rx="10" fill="{t["card"]}"/>'
            body += a.path(str(i + 1), 72, x + 22, 96, t["accent"])
            body += a.path(label.upper(), 26, x + 22, 150, t["text"])
        write(f"steps-{theme}.svg", svg(h, body, "Three steps: " + ", ".join(STEPS)))


def make_together(a):
    h = 340
    chip_w = a.width("NG8A-9TB8", 38, 4) + 32
    text = (a.path("PLAY TOGETHER", 64, 34, 100, PAPER)
            + a.path("ONE CODE, AND YOUR FRIENDS ARE IN", 26, 34, 148, PAPER)
            + f'<rect x="34" y="196" width="{chip_w:.0f}" height="62" rx="6" fill="{INK}" fill-opacity="0.5" '
              f'stroke="{YELLOW}" stroke-width="1.5"/>'
            + a.path("NG8A-9TB8", 38, 50, 243, YELLOW, spacing=4)
            + a.path("SAME NETWORK, OR ANYWHERE OVER TAILSCALE", 18, 34, 300, "#d8d2c6", spacing=0.5))
    card = photo_card("zombies", W, h, [(0, 0)], text)
    # left-to-right shade instead of top-to-bottom
    card = card.replace('x2="0" y2="1"', 'x2="1" y2="0"').replace(
        f'<stop offset="0" stop-color="{INK}" stop-opacity="0"/>',
        f'<stop offset="0" stop-color="{INK}" stop-opacity="0.96"/><stop offset="0.55" stop-color="{INK}" '
        f'stop-opacity="0.8"/><stop offset="1" stop-color="{INK}" stop-opacity="0.15"/>')
    write("together.svg", svg(h, card, "Play together: one code, and your friends are in"))


def make_stats(a):
    h = 260
    col = W / 3
    text = ""
    for i, (num, label) in enumerate(STATS):
        cx = col * i + col / 2
        text += a.path(num, 64, cx, 130, YELLOW, anchor="middle")
        text += a.path(label.upper(), 20, cx, 170, PAPER, spacing=1, anchor="middle")
    card = photo_card("campaign", W, h, [(0, 0.82), (1, 0.82)], text)
    write("stats.svg", svg(h, card, ", ".join(f"{n} {l}" for n, l in STATS)))


def make_how(a):
    h, gap = 96, 8
    cw = (W - 4 * gap) / 5
    for theme, t in THEMES.items():
        body = ""
        for i, label in enumerate(HOW):
            x = i * (cw + gap)
            body += f'<rect x="{x:.1f}" width="{cw:.1f}" height="3" fill="{t["accent"]}"/>'
            body += a.path(str(i + 1), 22, x, 40, t["accent"])
            body += a.path(label.upper(), 30, x, 84, t["text"])
        write(f"how-{theme}.svg", svg(h, body, "How it works: " + ", ".join(HOW)))


def make_found(a):
    row, gap = 96, 10
    h = 3 * row + 2 * gap
    for theme, t in THEMES.items():
        body = ""
        for i, (num, title) in enumerate(FOUND):
            y = i * (row + gap)
            body += f'<rect y="{y}" width="{W}" height="{row}" rx="10" fill="{t["card"]}"/>'
            body += a.path(num, 52, 24, y + 68, t["accent"])
            body += a.path(title.upper(), 26, 270, y + 60, t["text"])
        write(f"found-{theme}.svg", svg(h, body, "; ".join(f"{n}: {s}" for n, s in FOUND)))


def make_next(a):
    h, gap = 190, 10
    cw = (W - 2 * gap) / 3
    for theme, t in THEMES.items():
        body = ""
        for i, (when, items) in enumerate(NEXT):
            x = i * (cw + gap)
            body += f'<rect x="{x:.1f}" width="{cw:.1f}" height="{h}" rx="10" fill="{t["card"]}"/>'
            body += a.path(when.upper(), 24, x + 20, 44, t["accent"], spacing=1)
            for j, item in enumerate(items):
                body += a.path(item.upper(), 24, x + 20, 92 + j * 34, t["text"])
        write(f"next-{theme}.svg", svg(h, body, "; ".join(f"{w}: {', '.join(i)}" for w, i in NEXT)))


def main():
    font = pathlib.Path("~/Library/Fonts/Anton-Regular.ttf").expanduser()
    if "--font" in sys.argv:
        font = pathlib.Path(sys.argv[sys.argv.index("--font") + 1])
    if not font.exists():
        raise SystemExit(f"Anton not found at {font}: pass --font PATH (Anton is on Google Fonts, OFL)")
    OUT.mkdir(parents=True, exist_ok=True)
    a = Anton(font)
    for make in (make_hero, make_buttons, make_tiles, make_titles, make_steps, make_together,
                 make_stats, make_how, make_found, make_next):
        make(a)


if __name__ == "__main__":
    main()
