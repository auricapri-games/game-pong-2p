"""Generate sprites for Pong Local — palette retro_8bit (Game Boy DMG).

Sprites:
  paddle.png 220x36  rounded paddle with phosphor body, gradient + glow
  ball.png   40x40   white circle with inner shadow + outer glow
  bg.png     960x540 LCD-style grid + vignette + dashed center line

Run from repo root: python3 scripts/gen_sprites.py
"""
from __future__ import annotations
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

# retro_8bit palette (matches lib/ds/app_colors.dart)
PRIMARY = (0x9B, 0xBC, 0x0F, 255)   # bright LCD green
SECONDARY = (0x8B, 0xAC, 0x0F, 255)
BACKGROUND = (0x0F, 0x38, 0x0F, 255)
ACCENT = (0x30, 0x62, 0x30, 255)
TEXT = (0xE0, 0xF8, 0xD0, 255)


def _round_rect(draw, box, radius, fill=None, outline=None, width=1):
    draw.rounded_rectangle(box, radius=radius, fill=fill,
                           outline=outline, width=width)


def gen_paddle():
    w, h = 220, 36
    pad = 6
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(glow)
    _round_rect(gdraw, (pad - 2, pad - 2, w - pad + 2, h - pad + 2),
                radius=h // 2, fill=(*PRIMARY[:3], 90))
    glow = glow.filter(ImageFilter.GaussianBlur(5))
    img = Image.alpha_composite(img, glow)

    draw = ImageDraw.Draw(img)
    _round_rect(draw, (pad, pad, w - pad, h - pad),
                radius=(h - 2 * pad) // 2, fill=TEXT)

    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    _round_rect(sdraw, (pad + 2, h // 2 + 2, w - pad - 2, h - pad - 2),
                radius=(h - 2 * pad) // 2,
                fill=(*ACCENT[:3], 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(2))
    img = Image.alpha_composite(img, shadow)

    hl = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    hdraw = ImageDraw.Draw(hl)
    _round_rect(hdraw, (pad + 4, pad + 3, w - pad - 4, pad + 9),
                radius=4, fill=(255, 255, 255, 130))
    hl = hl.filter(ImageFilter.GaussianBlur(1.4))
    img = Image.alpha_composite(img, hl)

    bdraw = ImageDraw.Draw(img)
    bdraw.rounded_rectangle(
        (pad, pad, w - pad, h - pad),
        radius=(h - 2 * pad) // 2,
        outline=(*PRIMARY[:3], 220),
        width=2,
    )

    img.save(OUT / "paddle.png")
    print(f"Wrote {OUT/'paddle.png'}")


def gen_ball():
    w, h = 40, 40
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(glow)
    gdraw.ellipse((2, 2, w - 2, h - 2), fill=(*PRIMARY[:3], 130))
    glow = glow.filter(ImageFilter.GaussianBlur(5))
    img = Image.alpha_composite(img, glow)

    draw = ImageDraw.Draw(img)
    draw.ellipse((6, 6, w - 6, h - 6), fill=TEXT)

    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    sdraw.ellipse((9, 13, w - 6, h - 6), fill=(*ACCENT[:3], 130))
    shadow = shadow.filter(ImageFilter.GaussianBlur(2))
    img = Image.alpha_composite(img, shadow)

    hl = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    hdraw = ImageDraw.Draw(hl)
    hdraw.ellipse((11, 9, 22, 18), fill=(255, 255, 255, 220))
    hl = hl.filter(ImageFilter.GaussianBlur(1))
    img = Image.alpha_composite(img, hl)

    bdraw = ImageDraw.Draw(img)
    bdraw.ellipse((6, 6, w - 6, h - 6), outline=(*PRIMARY[:3], 220), width=2)

    img.save(OUT / "ball.png")
    print(f"Wrote {OUT/'ball.png'}")


def gen_bg():
    w, h = 960, 540
    grad = Image.new("RGBA", (1, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    for y in range(h):
        t = y / max(1, h - 1)
        r = int(BACKGROUND[0] + (ACCENT[0] - BACKGROUND[0]) * t)
        g = int(BACKGROUND[1] + (ACCENT[1] - BACKGROUND[1]) * t)
        b = int(BACKGROUND[2] + (ACCENT[2] - BACKGROUND[2]) * t)
        gd.point((0, y), fill=(r, g, b, 255))
    img = grad.resize((w, h))

    draw = ImageDraw.Draw(img)
    cell = 40
    grid_color = (*PRIMARY[:3], 38)
    for x in range(0, w + 1, cell):
        draw.line([(x, 0), (x, h)], fill=grid_color, width=1)
    for y in range(0, h + 1, cell):
        draw.line([(0, y), (w, y)], fill=grid_color, width=1)

    dash = 14
    cx = w // 2
    for y in range(0, h, dash * 2):
        draw.line([(cx, y), (cx, y + dash)],
                  fill=(*PRIMARY[:3], 90), width=3)

    vignette = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    vdraw = ImageDraw.Draw(vignette)
    for i in range(80, 0, -2):
        alpha = int((80 - i) * 1.4)
        vdraw.ellipse(
            (-i * 6, -i * 4, w + i * 6, h + i * 4),
            outline=(0, 0, 0, alpha),
            width=2,
        )
    vignette = vignette.filter(ImageFilter.GaussianBlur(15))
    img = Image.alpha_composite(img, vignette)

    img.save(OUT / "bg.png")
    print(f"Wrote {OUT/'bg.png'}")


if __name__ == "__main__":
    gen_paddle()
    gen_ball()
    gen_bg()
