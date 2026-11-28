#!/usr/bin/env python3
# Nix logosunu iki parçaya ayırır: koyu kollar (dark.svg) ve açık kollar (light.svg), ikisi de beyaz.
#
# Ne zaman çalışır: updatenix sırasında, bir kez (desk/nix/home.nix → nixLogo). desk çalışırken değil.
# Girdi: nixpkgs'teki nixos-icons paketinin renkli logosu (NixOS/nixos-artwork, CC BY 4.0).
# Çıktı: <klasör>/dark.svg ve <klasör>/light.svg
#
# Neden: logo altı "lambda" kolundan oluşur; üçü koyu, üçü açık mavi. desk onları vurgu renginin iki
# tonuna boyuyor (components/NixLogo.qml). Qt bir SVG'nin içindeki renkleri tek tek değiştiremez,
# ama beyaz bir resmi istediği renge boyayabilir. Bu yüzden her ton ayrı bir dosyada ve beyaz.
#
# Nasıl: logodaki şekiller renk geçişleriyle (gradient) boyanmış. Geçişin renklerine bakıp her şekli
# koyu ya da açık gruba koyuyoruz. Her dosyada yalnızca kendi grubu kalıyor, dolgusu beyaz oluyor.
#
# Kullanım: split_nix_logo.py <renkli-logo.svg> <çıktı-klasörü>

import copy
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SVG = "http://www.w3.org/2000/svg"
XLINK = "http://www.w3.org/1999/xlink"

# Yazarken önekler korunsun (yoksa ElementTree "ns0:" gibi adlar uydurur)
for prefix, uri in {
    "": SVG,
    "xlink": XLINK,
    "inkscape": "http://www.inkscape.org/namespaces/inkscape",
    "sodipodi": "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd",
    "rdf": "http://www.w3.org/1999/02/22-rdf-syntax-ns#",
    "cc": "http://creativecommons.org/ns#",
    "dc": "http://purl.org/dc/elements/1.1/",
}.items():
    ET.register_namespace(prefix, uri)


def name(element):
    return element.tag.split("}")[-1]


def href(element):
    value = element.get(f"{{{XLINK}}}href") or element.get("href") or ""
    return value.lstrip("#")


def luminance(hex_color):
    r, g, b = (int(hex_color[i:i + 2], 16) / 255 for i in (1, 3, 5))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def same_shape(a, b, tolerance=0.01):
    """(d, ebeveynin transform'u) çiftleri aynı yere aynı şekli mi çiziyor?"""
    if a[1] != b[1]:
        return False
    letters_a, letters_b = re.sub(r"[^A-Za-z]", "", a[0] or ""), re.sub(r"[^A-Za-z]", "", b[0] or "")
    numbers_a = [float(n) for n in re.findall(r"-?\d*\.?\d+(?:e-?\d+)?", a[0] or "")]
    numbers_b = [float(n) for n in re.findall(r"-?\d*\.?\d+(?:e-?\d+)?", b[0] or "")]
    return (letters_a == letters_b and len(numbers_a) == len(numbers_b)
            and all(abs(x - y) <= tolerance for x, y in zip(numbers_a, numbers_b)))


def classify(root):
    """Her <path> ve <use> öğesinin id'si → "dark" ya da "light"."""
    by_id = {e.get("id"): e for e in root.iter() if e.get("id")}

    def gradient_luminance(gradient_id):
        # Bir geçiş, renklerini başka bir geçişten alabilir (href); renkleri bulana kadar izle.
        seen = set()
        while gradient_id and gradient_id not in seen:
            seen.add(gradient_id)
            gradient = by_id.get(gradient_id)
            if gradient is None:
                return None
            text = " ".join((s.get("style") or "") + " " + (s.get("stop-color") or "")
                            for s in gradient if name(s) == "stop")
            colors = re.findall(r"#[0-9a-fA-F]{6}", text)
            if colors:
                return sum(map(luminance, colors)) / len(colors)
            gradient_id = href(gradient)
        return None

    def path_luminance(path):
        fill = re.search(r"fill:\s*url\(#([^)]+)\)", path.get("style") or "")
        return gradient_luminance(fill.group(1)) if fill else None

    paths = {e.get("id"): path_luminance(e) for e in root.iter() if name(e) == "path"}
    paths = {k: v for k, v in paths.items() if v is not None}
    if len(set(round(v, 3) for v in paths.values())) < 2:
        sys.exit("split_nix_logo: logo beklenen yapıda değil (iki farklı renkte şekil yok)")
    threshold = (min(paths.values()) + max(paths.values())) / 2

    groups = {}
    for e in root.iter():
        target = e.get("id") if name(e) == "path" else href(e) if name(e) == "use" else None
        if target in paths:
            groups[e.get("id")] = "dark" if paths[target] < threshold else "light"
    return groups


def main(source, out_dir):
    tree = ET.parse(source)
    groups = classify(tree.getroot())
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)

    for group in ("dark", "light"):
        part = copy.deepcopy(tree)
        root = part.getroot()
        parent_of = {child: parent for parent in root.iter() for child in parent}
        defs = next((e for e in root if name(e) == "defs"), None)
        if defs is None:
            defs = ET.SubElement(root, f"{{{SVG}}}defs")

        kept_shapes = []
        for element in list(root.iter()):
            element_group = groups.get(element.get("id"))
            if element_group is None:
                continue
            if element_group != group:
                parent_of[element].remove(element)       # öteki grubun şekli
            elif name(element) == "path":
                element.set("style", re.sub(r"fill:\s*url\(#[^)]+\)", "fill:#ffffff", element.get("style")))
                kept_shapes.append(element)

        # Orijinalde açık kollardan biri, aynı yerdeki koyu kolun tam altında saklı duruyor (aynı şekil,
        # üst üste; sonra çizilen üstte kalır). Koyu kol bu dosyadan kalkınca o saklı kol görünür
        # olurdu. <use>'lar onu kopyaladığı için silinmez, <defs>'e taşınır: orada kendisi çizilmez
        # ama kopyaları çizilir. (<use> kopyayı kendi yerinde çizer; asıl şeklin yeri önemli değil.)
        # İki şeklin yazılışı son basamakta farklı olabiliyor (…57.8257 / …57.8256), o yüzden
        # sayıları küçük bir payla karşılaştırıyoruz.
        original = list(tree.getroot().iter())
        original_parents = {c: p for p in original for c in p}
        order = {e.get("id"): i for i, e in enumerate(original) if e.get("id")}
        others = [(order[e.get("id")], (e.get("d"), original_parents[e].get("transform")))
                  for e in original
                  if name(e) == "path" and groups.get(e.get("id")) not in (None, group)]
        for shape in kept_shapes:
            here = (shape.get("d"), parent_of[shape].get("transform"))
            covered = any(position > order[shape.get("id")] and same_shape(here, other)
                          for position, other in others)
            if covered:
                parent_of[shape].remove(shape)
                defs.append(shape)

        part.write(out / f"{group}.svg", encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("kullanım: split_nix_logo.py <renkli-logo.svg> <çıktı-klasörü>")
    main(sys.argv[1], sys.argv[2])
