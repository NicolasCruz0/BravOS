#!/usr/bin/env python3
# Author: Nicolas Cruz (https://www.linkedin.com/in/nicolas-cruz00)
"""BravOS - generates every logo asset from tools/owl.svg (the owl symbol).
Needs rsvg-convert, Pillow and the DM Sans font (for the "BravOS" lettering).
Run from the project root: python3 tools/make_branding.py"""
import os, re, subprocess
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OV = os.path.join(ROOT, 'overlay')
SVG = open(os.path.join(ROOT, 'tools/owl.svg')).read()
BG, FG, MUTED, ACCENT = '#16171c', '#eceef2', '#8b8f9a', '#fb542b'

def out(*p):
    path = os.path.join(*p); os.makedirs(os.path.dirname(path), exist_ok=True); return path

def render(svg_text, width, dest, height=None):
    tmp = '/tmp/_bravos_brand.svg'; open(tmp, 'w').write(svg_text)
    cmd = ['rsvg-convert', '-w', str(width)] + (['-h', str(height)] if height else []) + [tmp, '-o', dest]
    subprocess.run(cmd, check=True)

def wordmark(width, height, color, owl_size, text_size, gap=None, vertical=False, bg=None):
    """Owl + "BravOS" lettering, horizontal or stacked."""
    inner = re.search(r'<svg[^>]*>(.*)</svg>', SVG, re.S).group(1)
    rect = f'<rect width="{width}" height="{height}" fill="{bg}"/>' if bg else ''
    if vertical:
        ox, oy = (width - owl_size) / 2, (height - owl_size - text_size * 1.3) / 2
        tx, ty, anchor = width / 2, oy + owl_size + text_size * 1.15, 'middle'
    else:
        gap = gap or owl_size * 0.18
        tw = text_size * 3.55                               # approx. width of "BravOS"
        ox = (width - owl_size - gap - tw) / 2; oy = (height - owl_size) / 2
        tx, ty, anchor = ox + owl_size + gap, height / 2 + text_size * 0.36, 'start'
    s = owl_size / 256
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}">{rect}'
            f'<g transform="translate({ox} {oy}) scale({s})">{inner}</g>'
            f'<text x="{tx}" y="{ty}" font-family="DM Sans" font-weight="700" font-size="{text_size}" '
            f'fill="{color}" text-anchor="{anchor}" letter-spacing="-1">Brav<tspan fill="{ACCENT}">OS</tspan></text></svg>')

# 1. Master files and system icon (menus, notifications, About, installer window)
open(out(OV, 'usr/share/bravos/logo/owl.svg'), 'w').write(SVG)
open(out(OV, 'usr/share/icons/hicolor/scalable/apps/bravos.svg'), 'w').write(SVG)
for n in (16, 24, 32, 48, 64, 128, 256):
    render(SVG, n, out(OV, f'usr/share/icons/hicolor/{n}x{n}/apps/bravos.png'))
render(SVG, 160, out(OV, 'usr/share/bravos/logo/owl-160.png'))

# 2. Bar button: flat owl recoloured with each theme's accent at session start
bar = SVG
bar = re.sub(r'<defs>.*?</defs>', '', bar, flags=re.S)
bar = bar.replace('url(#body)', '@ACCENT@').replace('clip-path="url(#bodyclip)"', '')
bar = re.sub(r'  <!-- wings -->.*?<!-- face discs -->', '<!-- face discs -->', bar, flags=re.S)
bar = bar.replace('<!-- angled brow line', '<!-- brow').replace('M40 10 L216 10 L216 76', 'M50 30 L206 30 L206 76').replace('L40 76 Z', 'L50 76 Z')
open(out(OV, 'usr/share/bravos/logo/owl-bar.svg.in'), 'w').write(bar)

# 3. Installer (Calamares)
cal = os.path.join(OV, 'etc/calamares/branding/bravos')
render(SVG, 256, out(cal, 'logo.png'))
render(wordmark(640, 240, '#2a2c33', 150, 84), 640, out(cal, 'welcome.png'))
render(wordmark(800, 350, FG, 170, 92, bg=BG), 800, out(cal, 'slide1.png'))

# 4. Boot menu (GRUB theme): owl and lettering images; the menu itself is in theme.txt
gt = os.path.join(OV, 'usr/share/grub/themes/bravos')
render(wordmark(420, 250, FG, 160, 64, vertical=True), 420, out(gt, 'logo.png'))
def box_piece(name, w, h, draw):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); draw(ImageDraw.Draw(im), w, h); im.save(out(gt, f'select_{name}.png'))
fill = (251, 84, 43, 70); edge = (251, 84, 43, 255)
box_piece('c', 4, 4, lambda d, w, h: d.rectangle([0, 0, w, h], fill=fill))
for name, w, h in (('n', 4, 3), ('s', 4, 3), ('e', 3, 4), ('w', 3, 4)):
    def dr(d, w, h, name=name):
        d.rectangle([0, 0, w, h], fill=fill)
        side = {'n': [0, 0, w, 0], 's': [0, h - 1, w, h - 1], 'e': [w - 1, 0, w - 1, h], 'w': [0, 0, 0, h]}[name]
        d.line(side, fill=edge, width=1)
    box_piece(name, w, h, dr)
for name in ('nw', 'ne', 'sw', 'se'):
    def dc(d, w, h, name=name):
        big = Image.new('RGBA', (24, 24), (0, 0, 0, 0)); bd = ImageDraw.Draw(big)
        bd.ellipse([0, 0, 47, 47], fill=fill, outline=edge, width=4)        # quarter of a rounded box, x8
        q = big if name == 'nw' else big.transpose({'ne': Image.FLIP_LEFT_RIGHT, 'sw': Image.FLIP_TOP_BOTTOM,
                                                     'se': Image.ROTATE_180}[name])
        d._image.paste(q.resize((3, 3), Image.LANCZOS))
    box_piece(name, 3, 3, dc)

# 5. Boot splash (Plymouth)
ply = os.path.join(OV, 'usr/share/plymouth/themes/bravos')
render(SVG, 150, out(ply, 'owl.png'))
render(wordmark(400, 90, FG, 1, 60).replace('<g transform', '<g display="none" transform').replace('start', 'middle')
       .replace(f'x="{(400 - 1 - 1 * 0.18 - 60 * 3.55) / 2 + 1 + 0.18}"', 'x="200"'), 400, out(ply, 'wordmark.png'))
for i in range(3):
    im = Image.new('RGBA', (12, 12), (0, 0, 0, 0)); ImageDraw.Draw(im).ellipse([0, 0, 11, 11], fill=(251, 84, 43, 255))
    im.save(out(ply, 'dot.png'))
print('branding generated')
