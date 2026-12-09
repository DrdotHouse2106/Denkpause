#!/usr/bin/env python3
"""Zeichnet das Gehirn-Maskottchen in vier Stimmungen als SVG (Aufruf: python3 grafik/gehirn.py)."""
from pathlib import Path

# Körperfarbe und Umriss je Stimmung: je müder, desto blasser.
FARBEN = {
    "hellwach": ("#B79CFF", "#8E6BF2", "#3B2A8C"),
    "wach": ("#B9A7F5", "#9580E6", "#3B2A8C"),
    "muede": ("#BDB6D6", "#A198C2", "#4A4470"),
    "doest": ("#B4B6C8", "#9A9DB3", "#4A4D66"),
}
# Der Körper ist eine Wolke aus Kreisen (x, y, Radius).
KREISE = [(172, 222, 78), (136, 292, 66), (196, 338, 66), (232, 196, 74),
          (340, 222, 78), (376, 292, 66), (316, 338, 66), (280, 196, 74), (256, 276, 100)]


def gehirn(stimmung: str) -> str:
    hell, falte, rand = FARBEN[stimmung]
    t = []
    # Arme und Beine zuerst, damit der Körper sie überdeckt.
    arme = {"hellwach": "M92 300 L52 236 M420 300 L460 236", "wach": "M88 306 L50 330 M424 306 L462 286",
            "muede": "M88 312 L58 362 M424 312 L454 362", "doest": "M88 316 L64 368 M424 316 L448 368"}[stimmung]
    t.append(f'<path d="{arme} M222 392 L218 446 L196 446 M290 392 L294 446 L316 446" fill="none" stroke="{rand}" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>')
    t += [f'<circle cx="{x}" cy="{y}" r="{r + 7}" fill="{rand}"/>' for x, y, r in KREISE]
    t += [f'<circle cx="{x}" cy="{y}" r="{r}" fill="{hell}"/>' for x, y, r in KREISE]
    # Windungen und Mittelfurche.
    t.append(f'<path d="M256 128 C246 160 266 184 256 214 M150 214 q26 -34 56 -6 M118 280 q22 -26 46 -4 M306 206 q30 -30 58 2 M352 276 q24 -24 44 2 M196 160 q20 -20 40 0 M286 158 q18 -16 36 2" fill="none" stroke="{falte}" stroke-width="11" stroke-linecap="round"/>')
    # Wangen und Brille.
    t.append('<circle cx="156" cy="336" r="15" fill="#FF9FB5" opacity=".7"/><circle cx="356" cy="336" r="15" fill="#FF9FB5" opacity=".7"/>')
    t.append(f'<g fill="#FFFFFF" stroke="{rand}" stroke-width="9"><circle cx="210" cy="292" r="40"/><circle cx="302" cy="292" r="40"/></g><path d="M250 290 q6 -8 12 0" fill="none" stroke="{rand}" stroke-width="9" stroke-linecap="round"/>')
    augen = {
        "hellwach": f'<circle cx="212" cy="292" r="15" fill="{rand}"/><circle cx="300" cy="292" r="15" fill="{rand}"/><circle cx="218" cy="285" r="5" fill="#fff"/><circle cx="306" cy="285" r="5" fill="#fff"/>',
        "wach": f'<circle cx="212" cy="294" r="12" fill="{rand}"/><circle cx="300" cy="294" r="12" fill="{rand}"/><circle cx="216" cy="289" r="4" fill="#fff"/><circle cx="304" cy="289" r="4" fill="#fff"/>',
        "muede": f'<circle cx="210" cy="302" r="11" fill="{rand}"/><circle cx="302" cy="302" r="11" fill="{rand}"/><path d="M172 286 h76 M264 286 h76" stroke="{rand}" stroke-width="9" stroke-linecap="round"/><path d="M174 284 a38 38 0 0 1 72 0 z M266 284 a38 38 0 0 1 72 0 z" fill="{hell}"/>',
        "doest": f'<path d="M188 296 q22 16 44 0 M280 296 q22 16 44 0" fill="none" stroke="{rand}" stroke-width="9" stroke-linecap="round"/>',
    }[stimmung]
    mund = {
        "hellwach": f'<path d="M232 348 q24 34 48 0 z" fill="{rand}" stroke="{rand}" stroke-width="8" stroke-linejoin="round"/>',
        "wach": f'<path d="M236 350 q20 18 40 0" fill="none" stroke="{rand}" stroke-width="9" stroke-linecap="round"/>',
        "muede": f'<path d="M240 356 h32" fill="none" stroke="{rand}" stroke-width="9" stroke-linecap="round"/>',
        "doest": f'<ellipse cx="256" cy="356" rx="9" ry="11" fill="{rand}"/>',
    }[stimmung]
    t += [augen, mund]
    if stimmung == "hellwach":  # Funkeln
        stern = "l8 20 l20 8 l-20 8 l-8 20 l-8 -20 l-20 -8 l20 -8 z"
        t.append(f'<path d="M96 92 {stern} M414 70 {stern} M440 168 {stern}" fill="#FFC83D"/>')
    if stimmung == "doest":  # Schlafmütze und Schnarchen
        t.append(f'<path d="M150 170 C190 60 330 60 372 150 C300 130 220 140 150 170 z" fill="#5B8DEF" stroke="{rand}" stroke-width="9" stroke-linejoin="round"/><path d="M372 150 q40 0 44 50" fill="none" stroke="{rand}" stroke-width="9" stroke-linecap="round"/><circle cx="418" cy="212" r="20" fill="#fff" stroke="{rand}" stroke-width="9"/>')
        t.append(f'<g fill="{rand}" font-family="Arial Rounded MT Bold, Arial, sans-serif" font-weight="bold"><text x="60" y="150" font-size="56">Z</text><text x="104" y="100" font-size="40">z</text><text x="136" y="64" font-size="28">z</text></g>')
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">{"".join(t)}</svg>'


ordner = Path(__file__).parent
for name in FARBEN:
    (ordner / f"Gehirn-{name}.svg").write_text(gehirn(name))
# App-Symbol: waches Gehirn auf violettem Grund, ohne Transparenz.
innen = gehirn("hellwach").split(">", 1)[1].rsplit("</svg>", 1)[0]
(ordner / "AppIcon.svg").write_text(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1">'
    '<stop offset="0" stop-color="#7C5CFF"/><stop offset="1" stop-color="#4B2FCB"/></linearGradient></defs>'
    f'<rect width="1024" height="1024" fill="url(#g)"/><g transform="translate(112 64) scale(1.5625)">{innen}</g></svg>')
