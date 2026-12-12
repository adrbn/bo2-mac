#!/usr/bin/env python3
"""Generate the README's poster-style images (docs/assets/art/, one folder per language).

GitHub shows SVGs through <img>, which loads no font and no outside file, so the
titles are drawn as paths and the photos are embedded. English texts are below;
other languages live in text/<lang>.json (same keys, missing keys fall back to
English). Run `python3 tools/readme_art/make_art.py [lang ...]`, then commit.

Fonts, all SIL Open Font License, from Google Fonts, looked up in --fonts DIR
(default ~/Library/Fonts): Anton-Regular.ttf (Latin), Oswald[wght].ttf
(Russian), NotoSansJP/KR/SC[wght].ttf (Japanese, Korean, Chinese).
"""
import base64
import io
import json
import pathlib
import sys

from fontTools import subset
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
ART = HERE.parent.parent / "docs" / "assets" / "art"
LANGS = ["en", "fr", "es", "pt-BR", "de", "it", "ru", "ja", "ko", "zh"]
# file, weight for variable fonts (None = static), size factor against Anton
FONTS = {
    "latin": ("Anton-Regular.ttf", None, 1.0),
    "ru": ("Oswald[wght].ttf", 700, 1.0),
    "ja": ("NotoSansJP[wght].ttf", 900, 0.82),
    "ko": ("NotoSansKR[wght].ttf", 900, 0.82),
    "zh": ("NotoSansSC[wght].ttf", 900, 0.82),
}
W = 900

YELLOW = "#ffc83d"
INK = "#080808"
PAPER = "#f5f2ea"
THEMES = {
    "dark": {"text": PAPER, "card": "#151b23", "accent": YELLOW, "button": "#1b1f26"},
    "light": {"text": "#1f2328", "card": "#f6f8fa", "accent": "#c2410c", "button": "#eef1f4"},
}

EN = {
    "on_your_mac": "On your Mac",
    "download": "Download",
    "watch": "Watch it run",
    "together": "Play together",
    "together_tagline": "One code, and your friends are in",
    "together_where": "Same network, or anywhere over Tailscale",
    "fps": "60 FPS",
    "modes": {"campaign": "Campaign", "zombies": "Zombies", "multiplayer": "Multiplayer"},
    "titles": {"steps": "Three steps", "how": "How it works", "found": "What we found",
               "next": "What's next", "install": "Install", "limits": "Limits"},
    "steps": ["Download the app", "Point it at Steam", "Play"],
    "how": ["Check", "Lift", "Fold", "Runtime", "Threads"],
    "found": [["43 → 58", "The GPU got the whole map, every frame"],
              ["8 → 0", "One rounding mode shook the camera"],
              ["12 → 0", "Our own log caused the stutter"]],
    "next": [["Now", ["Two Macs together"]],
             ["Soon", ["No shader wait", "Above 60 at 120 Hz", "Aim assist"]],
             ["Later", ["Grief and Turned", "Crossplay servers"]]],
    "stats": [["150,000", "functions translated"], ["0", "lines of Wine"], ["1", "native process"]],
}


def texts(lang):
    if lang == "en":
        return EN
    data = json.loads((HERE / "text" / f"{lang}.json").read_text())
    return {**EN, **data, "modes": {**EN["modes"], **data.get("modes", {})},
            "titles": {**EN["titles"], **data.get("titles", {})}}


def all_chars(t):
    return "".join(t) if isinstance(t, str) else "".join(all_chars(v) for v in (t.values() if isinstance(t, dict) else t))


class Face:
    """Draws text as SVG paths; shrinks a line to fit a width when asked."""

    def __init__(self, path, wght, factor, chars):
        font = TTFont(path)
        if wght:
            opts = subset.Options()
            opts.layout_features = []
            sub = subset.Subsetter(opts)
            sub.populate(unicodes={ord(c) for c in chars + "0123456789 "})
            sub.subset(font)
            font = instancer.instantiateVariableFont(font, {"wght": wght})
        self.glyphs = font.getGlyphSet()
        self.cmap = font.getBestCmap()
        self.upm = font["head"].unitsPerEm
        self.hmtx = font["hmtx"]
        self.factor = factor
        self.name = pathlib.Path(path).name

    def _names(self, text):
        missing = [c for c in text if ord(c) not in self.cmap]
        if missing:
            raise SystemExit(f"{self.name} has no glyph for {missing!r} in {text!r}")
        return [self.cmap[ord(c)] for c in text]

    def width(self, text, size, spacing=0.0):
        names = self._names(text)
        return sum(self.hmtx[n][0] for n in names) * size * self.factor / self.upm + spacing * max(len(names) - 1, 0)

    def path(self, text, size, x, y, fill, spacing=0.0, anchor="start", maxw=None):
        """One <path> for `text`, baseline at y; anchor start|middle|end."""
        text = text.upper()
        if maxw and self.width(text, size, spacing) > maxw:
            size *= maxw / self.width(text, size, spacing)
        w = self.width(text, size, spacing)
        if anchor != "start":
            x -= w / 2 if anchor == "middle" else w
        scale = size * self.factor / self.upm
        pen = SVGPathPen(self.glyphs)
        for name in self._names(text):
            self.glyphs[name].draw(TransformPen(pen, (scale, 0, 0, -scale, x, y)))
            x += self.hmtx[name][0] * scale + spacing
        return f'<path d="{pen.getCommands()}" fill="{fill}"/>'


_photos = {}


def photo(name, width):
    """The still at 1.5x its drawn width: sharp enough on Retina, light enough for ten languages."""
    if (name, width) not in _photos:
        img = Image.open(HERE / f"{name}.jpg")
        w = round(width * 1.5)
        img = img.resize((w, round(img.height * w / img.width)), Image.LANCZOS)
        buf = io.BytesIO()
        img.save(buf, "JPEG", quality=74, optimize=True)
        _photos[name, width] = "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode()
    return _photos[name, width]


def svg(h, body, label, w=W):
    label = label.replace("&", "&amp;").replace('"', "&quot;")
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" '
            f'role="img" aria-label="{label}">{body}</svg>\n')


def photo_card(name, w, h, shade, extra, pos="xMidYMid", horizontal=False):
    """A rounded photo under a shade gradient; `shade` = list of (offset, opacity)."""
    stops = "".join(f'<stop offset="{o}" stop-color="{INK}" stop-opacity="{a}"/>' for o, a in shade)
    direction = 'x2="1" y2="0"' if horizontal else 'x2="0" y2="1"'
    return (f'<defs><clipPath id="c"><rect width="{w}" height="{h}" rx="10"/></clipPath>'
            f'<linearGradient id="g" x1="0" y1="0" {direction}>{stops}</linearGradient></defs>'
            f'<g clip-path="url(#c)"><image href="{photo(name, w)}" width="{w}" height="{h}" '
            f'preserveAspectRatio="{pos} slice"/><rect width="{w}" height="{h}" fill="url(#g)"/></g>{extra}')


class Maker:
    def __init__(self, lang, t, face, anton):
        self.out = ART if lang == "en" else ART / lang
        self.t, self.f, self.anton = t, face, anton

    def write(self, name, content):
        self.out.mkdir(parents=True, exist_ok=True)
        (self.out / name).write_text(content)

    def hero(self):
        h = 520
        title = (self.anton.path("Black Ops II", 108, 36, 380, PAPER)
                 + self.f.path(self.t["on_your_mac"], 108, 36, 478, PAPER, maxw=W - 72))
        self.write("hero.svg", svg(h, photo_card("multiplayer", W, h, [(0, 0), (0.3, 0), (0.86, 0.95)], title),
                                   f"Black Ops II {self.t['on_your_mac']}"))

    def buttons(self):
        def button(text, bg, fg):
            w = round(self.f.width(text.upper(), 22) + 60)
            body = f'<rect width="{w}" height="52" rx="6" fill="{bg}"/>' + self.f.path(text, 22, w / 2, 36, fg, anchor="middle")
            return svg(52, body, text, w)
        self.write("btn-download.svg", button(self.t["download"], YELLOW, INK))
        for theme, c in THEMES.items():
            self.write(f"btn-watch-{theme}.svg", button(self.t["watch"], c["button"], c["text"]))
            self.write(f"btn-together-{theme}.svg", button(self.t["together"], c["button"], c["text"]))

    def tiles(self):
        w, h = 290, 250
        for key, title in self.t["modes"].items():
            text = (self.f.path(title, 30, 18, 200, PAPER, maxw=w - 36)
                    + self.anton.path(self.t["fps"], 20, 18, 232, YELLOW, spacing=1))
            pos = "xMinYMid" if key == "multiplayer" else "xMidYMid"
            self.write(f"tile-{key}.svg", svg(h, photo_card(key, w, h, [(0, 0), (0.3, 0), (1, 0.9)], text, pos),
                                              f"{title}, {self.t['fps']}", w))

    def titles(self):
        for key, text in self.t["titles"].items():
            for theme, c in THEMES.items():
                self.write(f"title-{key}-{theme}.svg", svg(76, self.f.path(text, 64, 0, 66, c["text"], maxw=W), text))

    def steps(self):
        h, gap = 190, 10
        cw = (W - 2 * gap) / 3
        for theme, c in THEMES.items():
            body = ""
            for i, label in enumerate(self.t["steps"]):
                x = i * (cw + gap)
                body += f'<rect x="{x:.1f}" width="{cw:.1f}" height="{h}" rx="10" fill="{c["card"]}"/>'
                body += self.anton.path(str(i + 1), 72, x + 22, 96, c["accent"])
                body += self.f.path(label, 26, x + 22, 150, c["text"], maxw=cw - 44)
            self.write(f"steps-{theme}.svg", svg(h, body, ", ".join(self.t["steps"])))

    def together(self):
        h, t = 340, self.t
        chip_w = self.anton.width("NG8A-9TB8", 38, 4) + 32
        text = (self.f.path(t["together"], 64, 34, 100, PAPER, maxw=540)
                + self.f.path(t["together_tagline"], 26, 34, 148, PAPER, maxw=540)
                + f'<rect x="34" y="196" width="{chip_w:.0f}" height="62" rx="6" fill="{INK}" fill-opacity="0.5" '
                  f'stroke="{YELLOW}" stroke-width="1.5"/>'
                + self.anton.path("NG8A-9TB8", 38, 50, 243, YELLOW, spacing=4)
                + self.f.path(t["together_where"], 18, 34, 300, "#d8d2c6", spacing=0.5, maxw=540))
        shade = [(0, 0.96), (0.55, 0.8), (1, 0.15)]
        self.write("together.svg", svg(h, photo_card("zombies", W, h, shade, text, horizontal=True),
                                       f"{t['together']}: {t['together_tagline']}"))

    def stats(self):
        h, col = 260, W / 3
        text = ""
        for i, (num, label) in enumerate(self.t["stats"]):
            cx = col * i + col / 2
            text += self.anton.path(num, 64, cx, 130, YELLOW, anchor="middle")
            text += self.f.path(label, 20, cx, 170, PAPER, spacing=1, anchor="middle", maxw=col - 24)
        self.write("stats.svg", svg(h, photo_card("campaign", W, h, [(0, 0.82), (1, 0.82)], text),
                                    ", ".join(f"{n} {l}" for n, l in self.t["stats"])))

    def how(self):
        h, gap = 96, 8
        cw = (W - 4 * gap) / 5
        for theme, c in THEMES.items():
            body = ""
            for i, label in enumerate(self.t["how"]):
                x = i * (cw + gap)
                body += f'<rect x="{x:.1f}" width="{cw:.1f}" height="3" fill="{c["accent"]}"/>'
                body += self.anton.path(str(i + 1), 22, x, 40, c["accent"])
                body += self.f.path(label, 30, x, 84, c["text"], maxw=cw - 6)
            self.write(f"how-{theme}.svg", svg(h, body, ", ".join(self.t["how"])))

    def found(self):
        row, gap = 96, 10
        h = 3 * row + 2 * gap
        for theme, c in THEMES.items():
            body = ""
            for i, (num, title) in enumerate(self.t["found"]):
                y = i * (row + gap)
                body += f'<rect y="{y}" width="{W}" height="{row}" rx="10" fill="{c["card"]}"/>'
                body += self.anton.path(num, 52, 24, y + 68, c["accent"])
                body += self.f.path(title, 26, 270, y + 60, c["text"], maxw=W - 294)
            self.write(f"found-{theme}.svg", svg(h, body, "; ".join(f"{n}: {s}" for n, s in self.t["found"])))

    def next(self):
        h, gap = 190, 10
        cw = (W - 2 * gap) / 3
        for theme, c in THEMES.items():
            body = ""
            for i, (when, items) in enumerate(self.t["next"]):
                x = i * (cw + gap)
                body += f'<rect x="{x:.1f}" width="{cw:.1f}" height="{h}" rx="10" fill="{c["card"]}"/>'
                body += self.f.path(when, 24, x + 20, 44, c["accent"], spacing=1, maxw=cw - 40)
                for j, item in enumerate(items):
                    body += self.f.path(item, 24, x + 20, 92 + j * 34, c["text"], maxw=cw - 40)
            self.write(f"next-{theme}.svg", svg(h, body, "; ".join(f"{w}: {', '.join(i)}" for w, i in self.t["next"])))


def main():
    args = sys.argv[1:]
    fonts = pathlib.Path("~/Library/Fonts").expanduser()
    if "--fonts" in args:
        i = args.index("--fonts")
        fonts = pathlib.Path(args[i + 1]).expanduser()
        del args[i:i + 2]
    langs = args or LANGS
    anton = Face(fonts / FONTS["latin"][0], None, 1.0, "")
    for lang in langs:
        t = texts(lang)
        file, wght, factor = FONTS.get(lang, FONTS["latin"])
        if not (fonts / file).exists():
            raise SystemExit(f"{file} not found in {fonts}: pass --fonts DIR (Google Fonts, OFL)")
        face = anton if file == FONTS["latin"][0] else Face(fonts / file, wght, factor, all_chars(t).upper() + all_chars(t))
        m = Maker(lang, t, face, anton)
        for make in (m.hero, m.buttons, m.tiles, m.titles, m.steps, m.together, m.stats, m.how, m.found, m.next):
            make()
        print(lang, "ok")


if __name__ == "__main__":
    main()
