"""Renk hesapları: contrast.py ve apps_theme.py ortak kullanır.

- theme/Colors.qml'deki sabit renkleri okur (Qt.rgba, "#rrggbb", sayılar).
- Qt'nin katmanları nasıl üst üste koyduğunu taklit edip WCAG kontrastını hesaplar.
"""

import colorsys
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COLORS_QML = ROOT / "theme" / "Colors.qml"

WHITE = (1.0, 1.0, 1.0)
BLACK = (0.0, 0.0, 0.0)


# ---------- Renk matematiği ----------

def to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def luminance(rgb):
    r, g, b = (to_linear(c) for c in rgb[:3])
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a, b):
    la, lb = luminance(a), luminance(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def over(top, bottom):
    """Yarı saydam rengi alttakinin üstüne koyar (Qt ve Hyprland sRGB'de karıştırır)."""
    r, g, b, a = top
    return tuple(a * t + (1 - a) * u for t, u in zip((r, g, b), bottom[:3]))


def stack(layers, backdrop):
    """Alttan üste katmanlar: [panel, kutu, üstüne gelme…]"""
    color = backdrop
    for layer in layers:
        color = over(layer, color)
    return color


def hexcolor(rgb):
    return "#" + "".join(f"{round(min(max(c, 0), 1) * 255):02x}" for c in rgb[:3])


def parse_hex(text):
    text = text.lstrip("#")
    if len(text) == 8:  # Qt biçimi: #AARRGGBB
        a, text = int(text[:2], 16) / 255, text[2:]
    else:
        a = 1.0
    return tuple(int(text[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (a,)


# ---------- Colors.qml ----------

_PROPERTY = re.compile(r"^\s*readonly property (color|real|bool|string|int) (\w+):\s*(.+?)\s*$")


def _strip_comment(expr):
    # "//" yorumunu at ama "#rrggbb" gibi dizgilerin içine dokunma
    out, quote = [], None
    i = 0
    while i < len(expr):
        ch = expr[i]
        if quote:
            if ch == quote:
                quote = None
        elif ch in "\"'":
            quote = ch
        elif expr.startswith("//", i):
            break
        out.append(ch)
        i += 1
    return "".join(out).strip()


def read_colors(path=COLORS_QML):
    """Colors.qml'deki hesaplanabilen sabitleri döndürür.
    Renkler (r, g, b, a) olarak; koşullu ya da dosyadan gelen değerler atlanır."""
    tokens = {}

    def rgba(r, g, b, a=1.0):
        return (float(r), float(g), float(b), float(a))

    # Ayarlara bağlı değerler varsayılanlarıyla (kapalı) hesaplanır
    class _Settings:
        def __getattr__(self, name):
            return False

    env = {"__builtins__": {}, "max": max, "min": min, "rgba": rgba, "Settings": _Settings()}
    for line in Path(path).read_text().splitlines():
        match = _PROPERTY.match(line)
        if not match:
            continue
        kind, name, expr = match.groups()
        expr = _strip_comment(expr)
        if "?" in expr or "colorFile" in expr:
            continue  # koşullu ya da çalışırken belli olan değer
        expr = expr.replace("Qt.rgba(", "rgba(").replace("Math.max(", "max(").replace("Math.min(", "min(")
        expr = re.sub(r'"(#[0-9a-fA-F]{6,8})"', lambda m: repr(parse_hex(m.group(1))), expr)
        try:
            value = eval(expr, env, tokens)  # yalnızca kendi tema dosyamız
        except Exception:
            continue
        if kind == "color" and isinstance(value, tuple):
            tokens[name] = value
        elif kind in ("real", "int") and isinstance(value, (int, float)):
            tokens[name] = float(value)
        elif kind == "bool" and isinstance(value, bool):
            tokens[name] = value
    return tokens


# ---------- Vurgu rengi (Colors.qml'deki hesabın aynısı) ----------

def accent_from(raw_rgb, t):
    """matugen'in rengi → kabuğun kullandığı vurgu. Colors.qml → accent ile aynı adımlar:
    doygunluk ve açıklık sınırlanır, sonra parlaklık tabanın altındaysa açılır."""
    h, l, s = colorsys.rgb_to_hls(*raw_rgb[:3])
    if s == 0:
        return tuple(raw_rgb[:3])  # gri: olduğu gibi (Qt'de hslHue < 0)
    s = min(max(s, t["accentSaturationMin"]), t["accentSaturationMax"])
    l = min(max(l, t["accentLightnessMin"]), t["accentLightnessMax"])
    rgb = colorsys.hls_to_rgb(h, l, s)
    while luminance(rgb) < t["accentMinLuminance"] and l < 0.9:
        l = round(l + 0.01, 4)
        rgb = colorsys.hls_to_rgb(h, l, s)
    return rgb


def accent_foreground_from(raw_rgb):
    h, _, _ = colorsys.rgb_to_hls(*raw_rgb[:3])
    return colorsys.hls_to_rgb(h, 0.08, 0.35)


def sample_accents(t, steps=24):
    """Olası bütün vurgu renklerinden örnekler (her ton; soluk ve canlı)."""
    for i in range(steps):
        hue = i / steps
        for s in (0.2, 1.0):
            for l in (0.3, 0.5, 0.8):
                raw = colorsys.hls_to_rgb(hue, l, s)
                yield round(hue * 360), raw, accent_from(raw, t), accent_foreground_from(raw)
