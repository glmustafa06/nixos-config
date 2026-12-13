#!/usr/bin/env python3
"""Desk.svg.in'deki düz öğeleri (kimliği "d-" ile başlayanlar) yeniden üretir; tekrar çalıştırmak zararsız.

    python3 scripts/kvantum_flat.py
"""

import re
from pathlib import Path

SVG = Path(__file__).resolve().parent.parent / "theme" / "kvantum" / "Desk.svg.in"

NONE = None
HAIR = "#302e2b"
HAIR_DIM = "#242220"
HOVER = "#22201d"
HOVER_VIEW = "#1b1a18"
PRESS = "#2a2825"
FIELD = "#0f0e0d"
WINDOW = "{{window}}"
SELECTION = "{{selection}}"
ACCENT = "{{accent}}"

STATES = ("normal", "focused", "pressed", "toggled", "disabled")
SIDES = ("top", "bottom", "left", "right")


def spec(fill=NONE, sides=NONE, band=NONE):
    sides = sides or {}
    return {"fill": fill, "sides": {s: sides.get(s, sides.get("all")) for s in SIDES}, "band": band}


FAMILIES = {
    "d-button": ({s: 1 for s in SIDES}, {
        "normal": spec(sides={"all": HAIR}),
        "focused": spec(HOVER, {"all": HAIR}),
        "pressed": spec(PRESS, {"all": HAIR}),
        "toggled": spec(PRESS, {"all": HAIR}),
        "disabled": spec(sides={"all": HAIR_DIM}),
    }),
    "d-tbutton": ({"top": 0, "left": 0, "right": 0, "bottom": 2}, {
        "normal": spec(),
        "focused": spec(HOVER),
        "pressed": spec(PRESS),
        "toggled": spec(sides={"bottom": ACCENT}),
        "disabled": spec(),
    }),
    "d-tab": ({"top": 0, "left": 0, "right": 1, "bottom": 2}, {
        "normal": spec(sides={"right": HAIR}),
        "focused": spec(HOVER, {"right": HAIR}),
        "pressed": spec(sides={"right": HAIR, "bottom": ACCENT}),
        "toggled": spec(sides={"right": HAIR, "bottom": ACCENT}),
        "disabled": spec(sides={"right": HAIR}),
    }),
    "d-lineedit": ({s: 1 for s in SIDES}, {
        "normal": spec(FIELD, {"all": HAIR}),
        "focused": spec(FIELD, {"all": ACCENT}),
        "pressed": spec(FIELD, {"all": ACCENT}),
        "toggled": spec(FIELD, {"all": ACCENT}),
        "disabled": spec(sides={"all": HAIR_DIM}),
    }),
    "d-tlineedit": ({s: 1 for s in SIDES}, {
        "normal": spec(),
        "focused": spec(FIELD, {"all": ACCENT}),
        "pressed": spec(FIELD, {"all": ACCENT}),
        "toggled": spec(FIELD, {"all": ACCENT}),
        "disabled": spec(),
    }),
    "d-common": ({s: 1 for s in SIDES}, {s: spec(sides={"all": HAIR}) for s in STATES}),
    "d-dock": ({s: 1 for s in SIDES}, {s: spec(WINDOW, {"all": HAIR}) for s in STATES}),
    "d-header": ({"top": 0, "left": 0, "right": 1, "bottom": 1}, {
        "normal": spec(sides={"right": HAIR, "bottom": HAIR}),
        "focused": spec(HOVER_VIEW, {"right": HAIR, "bottom": HAIR}),
        "pressed": spec(PRESS, {"right": HAIR, "bottom": HAIR}),
        "toggled": spec(sides={"right": HAIR, "bottom": HAIR}),
        "disabled": spec(sides={"right": HAIR, "bottom": HAIR}),
    }),
    "d-toolbar": ({"top": 0, "left": 0, "right": 0, "bottom": 1}, {s: spec(WINDOW, {"bottom": HAIR}) for s in STATES}),
    "d-itemview": ({"top": 0, "bottom": 0, "left": 3, "right": 0}, {
        "normal": spec(),
        "focused": spec(HOVER_VIEW),
        "pressed": spec(SELECTION, {"left": ACCENT}),
        "toggled": spec(SELECTION, {"left": ACCENT}),
        "disabled": spec(),
    }),
    "d-menu": ({s: 4 for s in SIDES}, {s: spec(WINDOW, band=HAIR) for s in STATES}),
    "d-tooltip": ({s: 4 for s in SIDES}, {s: spec(WINDOW, band=HAIR) for s in STATES}),
    "d-menuitem": (None, {
        "normal": spec(), "focused": spec(SELECTION), "pressed": spec(SELECTION),
        "toggled": spec(SELECTION), "disabled": spec(),
    }),
    "d-scroll": (None, {
        "normal": spec("#3a3835"), "focused": spec("#4a4743"), "pressed": spec("#5a5752"),
        "toggled": spec("#4a4743"), "disabled": spec(PRESS),
    }),
    "d-slider": (None, {
        "normal": spec(HAIR), "focused": spec(HAIR), "pressed": spec(ACCENT),
        "toggled": spec(ACCENT), "disabled": spec(HAIR_DIM),
    }),
    "d-cursor": (None, {
        "normal": spec("#d3cec5"), "focused": spec("#ece8e0"), "pressed": spec(ACCENT),
        "toggled": spec("#ece8e0"), "disabled": spec("#5f5b55"),
    }),
    "d-progress": (None, {s: spec(HAIR) for s in STATES}),
    "d-pattern": (None, {
        "normal": spec(ACCENT), "focused": spec(ACCENT), "pressed": spec(ACCENT),
        "toggled": spec(ACCENT), "disabled": spec("#5f5b55"),
    }),
}


def rect(x, y, w, h, color):
    if color is None:
        return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" style="fill:#000000;fill-opacity:0"/>'
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" style="fill:{color}"/>'


def piece(ident, x, y, w, h, color):
    return f'<g id="{ident}">{rect(x, y, w, h, None)}{rect(x, y, w, h, color) if color else ""}</g>'


def banded(ident, x, y, w, h, fill, line, edges):
    parts = [rect(x, y, w, h, None), rect(x, y, w, h, fill)]
    if "top" in edges:
        parts.append(rect(x, y, w, 1, line))
    if "bottom" in edges:
        parts.append(rect(x, y + h - 1, w, 1, line))
    if "left" in edges:
        parts.append(rect(x, y, 1, h, line))
    if "right" in edges:
        parts.append(rect(x + w - 1, y, 1, h, line))
    return f'<g id="{ident}">{"".join(parts)}</g>'


def corner_color(sides, vertical, horizontal):
    return sides[vertical] if sides[vertical] is not None else sides[horizontal]


def family_elements(name, widths, states, origin_y):
    out = []
    inner = 8
    for i, state in enumerate(STATES):
        s = states[state]
        x0 = i * 40
        y0 = origin_y
        if widths is None:
            out.append(piece(f"{name}-{state}", x0, y0, inner, inner, s["fill"]))
            continue
        t, b, l, r = widths["top"], widths["bottom"], widths["left"], widths["right"]
        ix, iy = x0 + l, y0 + t
        out.append(piece(f"{name}-{state}", ix, iy, inner, inner, s["fill"]))
        sides = s["sides"]
        band = s["band"]
        geometry = {
            "top": (ix, y0, inner, t), "bottom": (ix, iy + inner, inner, b),
            "left": (x0, iy, l, inner), "right": (ix + inner, iy, r, inner),
            "topleft": (x0, y0, l, t), "topright": (ix + inner, y0, r, t),
            "bottomleft": (x0, iy + inner, l, b), "bottomright": (ix + inner, iy + inner, r, b),
        }
        for part, (x, y, w, h) in geometry.items():
            if w == 0 or h == 0:
                continue
            ident = f"{name}-{state}-{part}"
            if band:
                edges = {"top": ["top"], "bottom": ["bottom"], "left": ["left"], "right": ["right"],
                         "topleft": ["top", "left"], "topright": ["top", "right"],
                         "bottomleft": ["bottom", "left"], "bottomright": ["bottom", "right"]}[part]
                out.append(banded(ident, x, y, w, h, s["fill"], band, edges))
                continue
            if part in SIDES:
                color = sides[part]
            else:
                vertical = "top" if part.startswith("top") else "bottom"
                horizontal = "left" if part.endswith("left") else "right"
                color = corner_color(sides, vertical, horizontal)
            out.append(piece(ident, x, y, w, h, color))
    return out


def main():
    text = SVG.read_text()
    text = re.sub(r'\n?<g id="desk-flat">.*?</g><!-- /desk-flat -->', "", text, flags=re.S)
    elements = []
    for index, (name, (widths, states)) in enumerate(FAMILIES.items()):
        elements += family_elements(name, widths, states, 5000 + index * 30)
    block = '\n<g id="desk-flat">\n' + "\n".join(elements) + '\n</g><!-- /desk-flat -->'
    end = text.rindex("</svg>")
    SVG.write_text(text[:end].rstrip("\n") + block + "\n" + text[end:])
    print(f"{SVG}: {len(elements)} düz öğe")


if __name__ == "__main__":
    main()
