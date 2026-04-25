"""Generate Pong sprites on retro_8bit (Game Boy) palette.

Produces:
  assets/sprites/paddle.png   220x36   rounded paddle with gradient + shadow
  assets/sprites/ball.png      40x40   glowing pixel-style ball
  assets/sprites/bg.png       360x640  subtle grid pattern over gradient
  assets/sprites/mascot.png   240x240  stylized GameBoy console mascot
  assets/sprites/title.png    520x140  "PONG" pixel banner
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

# retro_8bit palette (mirrors lib/ds/app_colors.dart)
PRIMARY = (155, 188, 15, 255)       # 0xFF9BBC0F
SECONDARY = (139, 172, 15, 255)     # 0xFF8BAC0F
BG = (15, 56, 15, 255)              # 0xFF0F380F
BG_ALT = (48, 98, 48, 255)          # 0xFF306230
TEXT = (224, 248, 208, 255)         # 0xFFE0F8D0


def gen_paddle():
    w, h = 220, 36
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    # drop shadow
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([4, 8, w - 4, h - 2], radius=14, fill=(0, 0, 0, 160))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=4))
    img = Image.alpha_composite(img, shadow)

    # body gradient
    body = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    for i in range(h - 8):
        t = i / max(1, h - 9)
        r = int(PRIMARY[0] * (1 - t) + SECONDARY[0] * t)
        g = int(PRIMARY[1] * (1 - t) + SECONDARY[1] * t)
        b = int(PRIMARY[2] * (1 - t) + SECONDARY[2] * t)
        bd.rectangle([4, 4 + i, w - 4, 5 + i], fill=(r, g, b, 255))
    mask = Image.new("L", (w, h), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([4, 4, w - 4, h - 4], radius=14, fill=255)
    body.putalpha(mask)
    img = Image.alpha_composite(img, body)

    # top highlight
    hl = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hl)
    hd.rounded_rectangle([10, 6, w - 10, 14], radius=6, fill=(224, 248, 208, 90))
    img = Image.alpha_composite(img, hl)

    # bottom dark accent (game boy stripe feel)
    ad = ImageDraw.Draw(img)
    ad.rounded_rectangle([6, h - 12, w - 6, h - 6], radius=4, fill=(15, 56, 15, 200))

    img.save(OUT / "paddle.png")
    print(f"Wrote {OUT / 'paddle.png'}")


def gen_ball():
    size = 40
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    # outer glow
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([2, 2, size - 2, size - 2], fill=(155, 188, 15, 130))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=5))
    img = Image.alpha_composite(img, glow)

    # body
    body = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    bd.ellipse([6, 6, size - 6, size - 6], fill=TEXT)
    bd.ellipse([6, 6, size - 6, size - 6], outline=(15, 56, 15, 255), width=2)
    img = Image.alpha_composite(img, body)

    # specular highlight
    hl = ImageDraw.Draw(img)
    hl.ellipse([12, 11, 20, 19], fill=(255, 255, 255, 220))

    img.save(OUT / "ball.png")
    print(f"Wrote {OUT / 'ball.png'}")


def gen_bg():
    w, h = 360, 640
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # vertical gradient: BG -> BG_ALT
    for y in range(h):
        t = y / h
        r = int(BG[0] * (1 - t) + BG_ALT[0] * t)
        g = int(BG[1] * (1 - t) + BG_ALT[1] * t)
        b = int(BG[2] * (1 - t) + BG_ALT[2] * t)
        d.line([(0, y), (w, y)], fill=(r, g, b, 255))
    # subtle grid
    grid_color = (155, 188, 15, 38)
    step = 32
    for x in range(0, w, step):
        d.line([(x, 0), (x, h)], fill=grid_color, width=1)
    for y in range(0, h, step):
        d.line([(0, y), (w, y)], fill=grid_color, width=1)
    # vignette
    vignette = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vignette)
    for i in range(8):
        alpha = int(8 + i * 6)
        vd.rectangle([i, i, w - i, h - i], outline=(0, 0, 0, alpha))
    vignette = vignette.filter(ImageFilter.GaussianBlur(radius=3))
    img = Image.alpha_composite(img, vignette)
    # center dashed line
    cd = ImageDraw.Draw(img)
    dash, gap = 12, 10
    y = 8
    while y < h:
        cd.rounded_rectangle(
            [w // 2 - 3, y, w // 2 + 3, y + dash],
            radius=2,
            fill=(224, 248, 208, 80),
        )
        y += dash + gap
    img.save(OUT / "bg.png")
    print(f"Wrote {OUT / 'bg.png'}")


def gen_mascot():
    s = 240
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))

    # console body shadow
    sh = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    shd = ImageDraw.Draw(sh)
    shd.rounded_rectangle([28, 36, s - 18, s - 14], radius=22, fill=(0, 0, 0, 170))
    sh = sh.filter(ImageFilter.GaussianBlur(radius=8))
    img = Image.alpha_composite(img, sh)

    # console body — gradient primary -> secondary
    body = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    for i in range(s - 60):
        t = i / max(1, s - 61)
        r = int(PRIMARY[0] * (1 - t) + SECONDARY[0] * t)
        g = int(PRIMARY[1] * (1 - t) + SECONDARY[1] * t)
        b = int(PRIMARY[2] * (1 - t) + SECONDARY[2] * t)
        bd.rectangle([24, 24 + i, s - 24, 25 + i], fill=(r, g, b, 255))
    mask = Image.new("L", (s, s), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([24, 24, s - 24, s - 24], radius=24, fill=255)
    body.putalpha(mask)
    img = Image.alpha_composite(img, body)

    # screen bezel
    bz = ImageDraw.Draw(img)
    bz.rounded_rectangle([46, 46, s - 46, 140], radius=12, fill=(48, 98, 48, 255))
    bz.rounded_rectangle([54, 54, s - 54, 132], radius=8, fill=(15, 56, 15, 255))

    # eyes on screen
    eye_y = 88
    bz.ellipse([74, eye_y - 14, 102, eye_y + 14], fill=(224, 248, 208, 255))
    bz.ellipse([s - 102, eye_y - 14, s - 74, eye_y + 14], fill=(224, 248, 208, 255))
    bz.ellipse([84, eye_y - 6, 96, eye_y + 6], fill=(15, 56, 15, 255))
    bz.ellipse([s - 96, eye_y - 6, s - 84, eye_y + 6], fill=(15, 56, 15, 255))
    # smile
    bz.arc([86, 102, s - 86, 130], start=10, end=170,
           fill=(224, 248, 208, 255), width=3)

    # d-pad
    bz.rounded_rectangle([62, 168, 102, 184], radius=3, fill=(15, 56, 15, 255))
    bz.rounded_rectangle([74, 156, 90, 196], radius=3, fill=(15, 56, 15, 255))
    # buttons A/B
    bz.ellipse([s - 96, 156, s - 76, 176], fill=(224, 70, 88, 255))
    bz.ellipse([s - 72, 172, s - 52, 192], fill=(224, 70, 88, 255))

    # highlight strip
    hl = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hl)
    hd.rounded_rectangle([34, 30, s - 34, 50], radius=10,
                         fill=(224, 248, 208, 70))
    img = Image.alpha_composite(img, hl)

    img.save(OUT / "mascot.png")
    print(f"Wrote {OUT / 'mascot.png'}")


def gen_title():
    w, h = 520, 140
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    font = None
    for path in (
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    ):
        if Path(path).exists():
            try:
                font = ImageFont.truetype(path, 76)
                break
            except Exception:
                pass
    if font is None:
        font = ImageFont.load_default()
    text = "PONG"
    bbox = d.textbbox((0, 0), text, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    x = (w - tw) // 2 - bbox[0]
    y = (h - th) // 2 - bbox[1] - 10
    d.text((x + 4, y + 6), text, font=font, fill=(15, 56, 15, 220))
    d.text((x, y), text, font=font, fill=PRIMARY)
    sf_path = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
    sf = ImageFont.truetype(sf_path, 22) if Path(sf_path).exists() else font
    sub = "LOCAL"
    sbbox = d.textbbox((0, 0), sub, font=sf)
    sw = sbbox[2] - sbbox[0]
    d.text(((w - sw) // 2, h - 36), sub, font=sf, fill=TEXT)
    img.save(OUT / "title.png")
    print(f"Wrote {OUT / 'title.png'}")


if __name__ == "__main__":
    gen_paddle()
    gen_ball()
    gen_bg()
    gen_mascot()
    gen_title()
