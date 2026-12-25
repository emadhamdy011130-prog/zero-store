#!/usr/bin/env python3
"""ZerO Store — prepare generated assets before a build.

Run from the repository root:
    python3 tool/prepare_assets.py

It does three things (all idempotent):
1. Downloads the product photos (Unsplash) and the Cairo font into the app assets,
   then creates zoomed gallery variants for every product.
2. Renders the ZerO brand mark into Android launcher icons (legacy + adaptive
   foreground) and the native splash logo.
3. Renders the PNG versions of the logo into assets/logo/.

The backend is fully offline: nothing is downloaded at runtime.
"""
import math
import os
import stat
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

# ---------------------------------------------------------------------------
# 1. Remote source files (stable public URLs)
# ---------------------------------------------------------------------------
PRODUCTS = {
    'earbuds': 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?auto=format&fit=crop&w=1000&q=85',
    'headphones': 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=1000&q=85',
    'headphones_studio': 'https://images.unsplash.com/photo-1583394838336-acd977736f90?auto=format&fit=crop&w=1000&q=85',
    'smartwatch': 'https://images.unsplash.com/photo-1546868871-7041f2a55e12?auto=format&fit=crop&w=1000&q=85',
    'watch_classic': 'https://images.unsplash.com/photo-1524592094714-0f0654e20314?auto=format&fit=crop&w=1000&q=85',
    'running_shoe': 'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?auto=format&fit=crop&w=1000&q=85',
    'sneaker_red': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=1000&q=85',
    'backpack': 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=1000&q=85',
    'sunglasses': 'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=1000&q=85',
    'bag': 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=1000&q=85',
    'hoodie': 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=1000&q=85',
    'tshirt': 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=1000&q=85',
}
FONT_URL = 'https://github.com/google/fonts/raw/main/ofl/cairo/Cairo%5Bslnt%2Cwght%5D.ttf'


def download(url, dest, retries=3):
    if os.path.exists(dest) and os.path.getsize(dest) > 5000:
        return
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    last = None
    for _ in range(retries):
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'ZerO-Store-Build/1.0'})
            with urllib.request.urlopen(req, timeout=60) as r:
                data = r.read()
            if len(data) < 5000:
                raise RuntimeError('file too small: %d bytes' % len(data))
            with open(dest, 'wb') as f:
                f.write(data)
            return
        except Exception as e:  # noqa: BLE001
            last = e
    raise RuntimeError('Failed to download %s: %s' % (url, last))


def prepare_products():
    from PIL import Image
    out = os.path.join('assets', 'images', 'products')
    os.makedirs(out, exist_ok=True)
    for name, url in PRODUCTS.items():
        path = os.path.join(out, name + '.jpg')
        download(url, path)
        im = Image.open(path).convert('RGB')
        w, h = im.size
        side = min(w, h)
        im = im.crop(((w - side) // 2, (h - side) // 2, (w + side) // 2, (h + side) // 2)).resize((900, 900), Image.LANCZOS)
        im.save(path, quality=88)
        # zoomed gallery variants
        s1 = int(900 * 0.78)
        o1 = (900 - s1) // 2
        im.crop((o1, o1, o1 + s1, o1 + s1)).resize((900, 900), Image.LANCZOS).save(os.path.join(out, name + '_b.jpg'), quality=88)
        s2 = int(900 * 0.56)
        x2 = min(int(900 * 0.40), 900 - s2)
        y2 = min(int(900 * 0.24), 900 - s2)
        im.crop((x2, y2, x2 + s2, y2 + s2)).resize((900, 900), Image.LANCZOS).save(os.path.join(out, name + '_c.jpg'), quality=88)
        print('product ok:', name)


# ---------------------------------------------------------------------------
# 2. Logo rendering (same geometry as assets/logo/*.svg and the in-app painter)
# ---------------------------------------------------------------------------
S = 1024  # supersampled mark canvas


def make_mark_mask():
    from PIL import Image, ImageDraw
    mask = Image.new('L', (S, S), 0)
    d = ImageDraw.Draw(mask)
    c = S * 0.5
    r = S * 0.36
    sw = int(S * 0.10)
    d.arc([c - r, c - r, c + r, c + r], -60, 250, fill=255, width=sw)
    for ang in (-60, 250):
        x = c + r * math.cos(math.radians(ang))
        y = c + r * math.sin(math.radians(ang))
        d.ellipse([x - sw / 2, y - sw / 2, x + sw / 2, y + sw / 2], fill=255)
    pts = [(0.36 * S, 0.375 * S), (0.645 * S, 0.375 * S), (0.355 * S, 0.625 * S), (0.64 * S, 0.625 * S)]
    w = int(S * 0.095)
    for i in range(len(pts) - 1):
        d.line([pts[i], pts[i + 1]], fill=255, width=w)
        for p in (pts[i], pts[i + 1]):
            d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=255)
    return mask


def make_dot_mask():
    from PIL import Image, ImageDraw
    mask = Image.new('L', (S, S), 0)
    d = ImageDraw.Draw(mask)
    ang = math.radians(-84)
    x = S * 0.5 + S * 0.36 * math.cos(ang)
    y = S * 0.5 + S * 0.36 * math.sin(ang)
    rr = S * 0.058
    d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=255)
    return mask


def gradient(size, stops):
    """Diagonal gradient. stops = [(t, (r, g, b)), ...]"""
    from PIL import Image
    img = Image.new('RGB', (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * size)
            for i in range(len(stops) - 1):
                t0, c0 = stops[i]
                t1, c1 = stops[i + 1]
                if t0 <= t <= t1:
                    k = (t - t0) / (t1 - t0) if t1 > t0 else 0
                    px[x, y] = tuple(int(c0[j] * (1 - k) + c1[j] * k) for j in range(3))
                    break
            else:
                px[x, y] = stops[-1][1]
    return img.convert('RGBA')


class Logo:
    def __init__(self):
        from PIL import Image
        self.mark_mask = make_mark_mask().resize((S, S), Image.LANCZOS)
        self.dot_mask = make_dot_mask().resize((S, S), Image.LANCZOS)
        self.white_mask = make_mark_mask()
        self.white_dot = make_dot_mask()
        self.bg = gradient(S, [(0, (0x7C, 0x5C, 0xFF)), (0.5, (0x5F, 0x6B, 0xFF)), (1, (0x3F, 0x6B, 0xF5))])

    @staticmethod
    def _rounded_mask(size, ratio=0.215):
        from PIL import Image, ImageDraw
        m = Image.new('L', (size, size), 0)
        ImageDraw.Draw(m).rounded_rectangle([0, 0, size - 1, size - 1], radius=int(size * ratio), fill=255)
        return m

    def icon(self, size):
        from PIL import Image
        canvas = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        canvas.paste(self.bg, (0, 0), self._rounded_mask(S))
        canvas.paste(Image.new('RGBA', (S, S), (255, 255, 255, 255)), (0, 0), self.white_mask)
        canvas.paste(Image.new('RGBA', (S, S), (0x2E, 0xE6, 0xA6, 255)), (0, 0), self.white_dot)
        return canvas.resize((size, size), Image.LANCZOS)

    def foreground(self, size):
        from PIL import Image
        inner = int(S * 0.62)
        tmp = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        tmp.paste(Image.new('RGBA', (S, S), (255, 255, 255, 255)), (0, 0), self.white_mask)
        tmp.paste(Image.new('RGBA', (S, S), (0x2E, 0xE6, 0xA6, 255)), (0, 0), self.white_dot)
        off = (S - inner) // 2
        tmp = tmp.crop((off, off, off + inner, off + inner)).resize((S, S), Image.LANCZOS)
        return tmp.resize((size, size), Image.LANCZOS)

    def mark(self, size):
        from PIL import Image
        canvas = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        g = gradient(S, [(0, (0x6C, 0x4C, 0xF1)), (1, (0x4F, 0x7C, 0xFF))])
        canvas.paste(g, (0, 0), self.mark_mask)
        canvas.paste(Image.new('RGBA', (S, S), (0x2E, 0xE6, 0xA6, 255)), (0, 0), self.dot_mask)
        return canvas.resize((size, size), Image.LANCZOS)


def prepare_icons():
    from PIL import Image, ImageDraw
    logo = Logo()
    res = os.path.join('android', 'app', 'src', 'main', 'res')
    dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
    for name, mult in dens.items():
        d = os.path.join(res, 'mipmap-' + name)
        os.makedirs(d, exist_ok=True)
        logo.icon(int(48 * mult)).save(os.path.join(d, 'ic_launcher.png'))
        logo.foreground(int(108 * mult)).save(os.path.join(d, 'ic_launcher_foreground.png'))
    splash_dir = os.path.join(res, 'drawable-xxxhdpi')
    os.makedirs(splash_dir, exist_ok=True)
    logo.icon(512).save(os.path.join(splash_dir, 'launch_logo.png'))

    os.makedirs(os.path.join('assets', 'logo'), exist_ok=True)
    logo.icon(512).save(os.path.join('assets', 'logo', 'logo.png'))
    logo.mark(512).save(os.path.join('assets', 'logo', 'logo_mark.png'))

    # Wordmark PNG (dark rounded card + Cairo wordmark)
    font_path = os.path.join('assets', 'fonts', 'Cairo.ttf')
    if os.path.exists(font_path):
        W, H = 1200, 420
        wm = Image.new('RGBA', (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(wm).rounded_rectangle([0, 0, W - 1, H - 1], radius=70, fill=(0x14, 0x0F, 0x2E, 255))
        ov = Image.new('RGBA', (W, H), (0, 0, 0, 0))
        do = ImageDraw.Draw(ov)
        do.ellipse([W - 260, -160, W + 160, 260], fill=(0x6C, 0x4C, 0xF1, 45))
        do.ellipse([-120, H - 160, 180, H + 140], fill=(0x2E, 0xE6, 0xA6, 28))
        wm = Image.alpha_composite(wm, ov)
        wm.alpha_composite(logo.mark(300), (32, 60))
        text_layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
        td = ImageDraw.Draw(text_layer)
        try:
            from PIL import ImageFont
            f1 = ImageFont.truetype(font_path, 200)
            f2 = ImageFont.truetype(font_path, 34)
            for f, nm in ((f1, 'Black'), (f2, 'SemiBold')):
                try:
                    f.set_variation_by_name(nm)
                except Exception:  # noqa: BLE001
                    pass
            td.text((360, 20), 'ZerO', font=f1, fill=(255, 255, 255, 255))
            td.text((368, 276), 'STORE  •  SHOP SMARTER', font=f2, fill=(0x2E, 0xE6, 0xA6, 255))
        except Exception as e:  # noqa: BLE001
            print('wordmark font skipped:', e)
        wm = Image.alpha_composite(wm, text_layer)
        wm.convert('RGB').save(os.path.join('assets', 'logo', 'logo_wordmark.png'))
    print('icons ok')


def main():
    prepare_products()
    download(FONT_URL, os.path.join('assets', 'fonts', 'Cairo.ttf'))
    prepare_icons()


if __name__ == '__main__':
    main()
