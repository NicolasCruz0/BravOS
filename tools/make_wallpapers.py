#!/usr/bin/env python3
# Author: Nicolas Cruz (https://www.linkedin.com/in/nicolas-cruz00)
"""BravOS - generates the bundled wallpapers (one per theme): sky gradient, sun and
layered mountains in the theme's palette. Original artwork, no third-party images.
Usage: python3 tools/make_wallpapers.py overlay/usr/share/backgrounds/bravos"""
import sys, os, math, random
from PIL import Image, ImageDraw, ImageFilter

W, H = 1920, 1080

def hx(c):
    c = c.lstrip('#'); return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))

def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

# name: (sky top, sky bottom, sun, mountain far -> near (4 layers))
THEMES = {
    'bravos-dark':   ('#0e1626', '#1f3a5f', '#fb542b', ['#2a4a72', '#22395a', '#192b45', '#111d30']),
    'bravos-light':  ('#cfe3f7', '#fde7d9', '#fb7a4b', ['#a9c3df', '#8fb0d4', '#7799c2', '#5f80ab']),
    'catppuccin':    ('#11111b', '#313244', '#cba6f7', ['#45475a', '#363849', '#28293a', '#1e1e2e']),
    'nord':          ('#242933', '#3b4252', '#88c0d0', ['#4c566a', '#434c5e', '#3b4252', '#2e3440']),
    'gruvbox':       ('#1d2021', '#504945', '#fe8019', ['#665c54', '#504945', '#3c3836', '#282828']),
    'dracula':       ('#191a21', '#44475a', '#ff79c6', ['#6272a4', '#4b5277', '#373a50', '#282a36']),
    'tokyo-night':   ('#16161e', '#2f3549', '#7aa2f7', ['#414868', '#343a55', '#292e42', '#1a1b26']),
}

def ridge(seed, base, amp, rough):
    rnd = random.Random(seed)
    pts, phase = [], [rnd.uniform(0, 6.28) for _ in range(4)]
    for x in range(0, W + 16, 16):
        y = base
        for k, f in enumerate((1.3, 2.9, 6.1, 13.0)):
            y -= amp / (k + 1) ** rough * math.sin(x / W * f * math.pi + phase[k])
        pts.append((x, y))
    return pts + [(W, H), (0, H)]

def make(name, top, bottom, sun, layers, out):
    top, bottom, sun = hx(top), hx(bottom), hx(sun)
    col = Image.new('RGB', (1, H))           # sky gradient (one column, stretched)
    for y in range(H):
        col.putpixel((0, y), mix(top, bottom, (y / H) ** 1.2))
    img = col.resize((W, H))
    glow = Image.new('RGB', (W, H), (0, 0, 0)); g = ImageDraw.Draw(glow)
    sx, sy = int(W * 0.68), int(H * 0.33)
    for r in range(420, 0, -6):              # soft sun glow
        t = 1 - r / 420
        g.ellipse((sx - r, sy - r, sx + r, sy + r), fill=mix((0, 0, 0), sun, 0.35 * t ** 2))
    from PIL import ImageChops
    img = ImageChops.add(img, glow)
    d = ImageDraw.Draw(img)
    d.ellipse((sx - 70, sy - 70, sx + 70, sy + 70), fill=sun)
    for i, col in enumerate(layers):         # mountains, far to near
        layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon(ridge(sum(map(ord, name)) + i * 17, H * (0.52 + i * 0.11), 150 - i * 18, 1.4), fill=hx(col) + (255,))
        if i == 0:
            layer = layer.filter(ImageFilter.GaussianBlur(2))
        img.paste(layer, (0, 0), layer)
    img.save(os.path.join(out, name + '.jpg'), quality=90, optimize=True)

if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    for n, v in THEMES.items():
        make(n, *v, out); print('wallpaper', n)
