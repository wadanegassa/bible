#!/usr/bin/env python3
"""
Generates Light-theme (Warm Parchment & Ink Blue + Burnished Gold) Coming Soon promo videos
for Holy Bible / መጽሐፍ ቅዱስ / Macaafa Qulqulluu showcasing all major app features using
freshly captured app screenshots, PyCairo, Pillow, procedural uplifting audio, and FFmpeg.
"""

from __future__ import annotations

import math
import os
import random
import struct
import subprocess
import tempfile
import wave
from dataclasses import dataclass
from typing import List, Optional, Tuple

import cairo
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, 'play_store_assets')

FONT_SERIF_BOLD = '/usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf'
FONT_SERIF_REG = '/usr/share/fonts/truetype/noto/NotoSerif-Regular.ttf'
FONT_ETH_BOLD = '/usr/share/fonts/truetype/noto/NotoSerifEthiopic-Bold.ttf'
FONT_ETH_REG = '/usr/share/fonts/truetype/noto/NotoSerifEthiopic-Regular.ttf'
FONT_SANS_BOLD = '/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf'
FONT_SANS_REG = '/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf'

CROSS_PATH = os.path.join(ROOT, 'assets/icon/Minimalist Ethiopian Cross Emblem.png')

# Mix of live store screenshots (need inner crop) and freshly captured feature shots (already screen-cropped)
SHOT_SPECS = {
    'reader': (os.path.join(ROOT, 'play_store_assets/screenshot_1_reader.png'), (150, 298, 930, 1824)),
    'versions': (os.path.join(ROOT, 'play_store_assets/screenshot_2_versions.png'), (150, 298, 930, 1824)),
    'study_sheet': (os.path.join(ROOT, 'play_store_assets/shots/shot_study_sheet.png'), None),
    'story_studio': (os.path.join(ROOT, 'play_store_assets/shots/shot_story_studio.png'), None),
    'church_history': (os.path.join(ROOT, 'play_store_assets/shots/shot_church_history.png'), None),
    'plans': (os.path.join(ROOT, 'play_store_assets/shots/shot_plans.png'), None),
}

FPS = 30
DURATION = 24.5
TOTAL_FRAMES = int(round(FPS * DURATION))

# Light Theme Palette (Warm Parchment + Ink Blue + Burnished Gold)
BG_TOP = (253, 250, 245)      # #FDFAF5
BG_MID = (249, 243, 232)      # #F9F3E8
BG_BOT = (242, 234, 220)      # #F2EADC
INK = (27, 25, 23)            # #1B1917
MUTED = (98, 91, 82)          # #625B52
PRIMARY = (45, 88, 119)       # #2D5877 Ink Blue
PRIMARY_SOFT = (228, 236, 242)
GOLD = (198, 146, 52)         # #C69234 Rich Burnished Gold
GOLD_LIGHT = (232, 200, 124)  # #E8C87C
SURFACE = (255, 255, 255)
BORDER = (222, 213, 198)


def clamp01(v: float) -> float:
    return 0.0 if v < 0.0 else (1.0 if v > 1.0 else v)


def ease_out_cubic(t: float) -> float:
    t = clamp01(t)
    return 1.0 - (1.0 - t) ** 3


def ease_out_quint(t: float) -> float:
    t = clamp01(t)
    return 1.0 - (1.0 - t) ** 5


def smoothstep(edge0: float, edge1: float, x: float) -> float:
    t = clamp01((x - edge0) / (edge1 - edge0))
    return t * t * (3.0 - 2.0 * t)


def scene_alpha(t: float, start: float, end: float, fade_in: float = 0.42, fade_out: float = 0.42) -> float:
    a_in = smoothstep(start, start + fade_in, t)
    a_out = 1.0 - smoothstep(end - fade_out, end, t) if end < DURATION else 1.0
    return clamp01(min(a_in, a_out))


def load_font(path: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(path, size)


def has_ethiopic(text: str) -> bool:
    return any('\u1200' <= ch <= '\u139f' or '\u2d80' <= ch <= '\u2ddf' for ch in text)


def draw_mixed_text(
    draw: ImageDraw.ImageDraw,
    xy: Tuple[float, float],
    text: str,
    latin_font: ImageFont.FreeTypeFont,
    eth_font: ImageFont.FreeTypeFont,
    fill: Tuple[int, int, int, int],
    anchor_center_x: bool = False,
) -> float:
    runs: List[Tuple[bool, str]] = []
    cur = ''
    cur_eth: Optional[bool] = None
    for ch in text:
        is_eth = '\u1200' <= ch <= '\u139f' or '\u2d80' <= ch <= '\u2ddf'
        if cur_eth is None:
            cur_eth = is_eth
            cur = ch
        elif is_eth == cur_eth or ch == ' ':
            cur += ch
        else:
            runs.append((cur_eth, cur))
            cur_eth = is_eth
            cur = ch
    if cur:
        runs.append((bool(cur_eth), cur))

    widths = []
    total_w = 0.0
    for is_eth, chunk in runs:
        f = eth_font if is_eth else latin_font
        w = draw.textlength(chunk, font=f)
        widths.append((is_eth, chunk, f, w))
        total_w += w

    x, y = xy
    if anchor_center_x:
        x -= total_w / 2.0

    cx = x
    for is_eth, chunk, f, w in widths:
        dy = 2 if is_eth else 0
        draw.text((cx, y + dy), chunk, font=f, fill=fill)
        cx += w
    return total_w


def build_phone_mockup(shot_path: str, crop_box: Optional[Tuple[int, int, int, int]], target_w: int) -> Image.Image:
    """Frames an app screenshot inside a clean silver/ink-slate light-theme smartphone bezel with soft shadow."""
    raw = Image.open(shot_path).convert('RGBA')
    cropped = raw.crop(crop_box) if crop_box else raw

    aspect = cropped.height / cropped.width
    screen_w = int(target_w * 0.90)
    screen_h = int(round(screen_w * aspect))
    bezel = max(9, int(target_w * 0.033))
    outer_w = screen_w + bezel * 2
    outer_h = screen_h + bezel * 2
    pad = max(36, int(target_w * 0.13))

    screen = cropped.resize((screen_w, screen_h), Image.Resampling.LANCZOS)
    mask = Image.new('L', (screen_w, screen_h), 0)
    mdraw = ImageDraw.Draw(mask)
    r_inner = max(22, int(screen_w * 0.082))
    mdraw.rounded_rectangle([0, 0, screen_w - 1, screen_h - 1], radius=r_inner, fill=255)
    screen.putalpha(mask)

    cw, ch = outer_w + pad * 2, outer_h + pad * 2
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, cw, ch)
    ctx = cairo.Context(surf)
    r_outer = r_inner + bezel

    def rounded_rect(c: cairo.Context, x: float, y: float, w: float, h: float, r: float) -> None:
        c.new_sub_path()
        c.arc(x + w - r, y + r, r, -math.pi / 2, 0)
        c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
        c.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
        c.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
        c.close_path()

    # Soft warm-slate studio elevation shadow
    for i in range(7):
        alpha = 0.045 - i * 0.0055
        expand = i * 5
        rounded_rect(ctx, pad - expand * 0.4, pad + 16 + i * 2.2, outer_w + expand, outer_h + expand, r_outer + expand * 0.4)
        ctx.set_source_rgba(0.11, 0.14, 0.18, max(0.005, alpha))
        ctx.fill()

    # Sleek titanium-obsidian bezel (looks crisp against light parchment)
    rounded_rect(ctx, pad, pad, outer_w, outer_h, r_outer)
    pat = cairo.LinearGradient(pad, pad, pad + outer_w, pad + outer_h)
    pat.add_color_stop_rgb(0.0, 0.20, 0.22, 0.26)
    pat.add_color_stop_rgb(0.5, 0.11, 0.13, 0.16)
    pat.add_color_stop_rgb(1.0, 0.17, 0.19, 0.23)
    ctx.set_source(pat)
    ctx.fill_preserve()

    # Brushed champagne rim stroke
    rim = cairo.LinearGradient(pad, pad, pad + outer_w, pad + outer_h)
    rim.add_color_stop_rgba(0.0, 0.92, 0.85, 0.72, 0.85)
    rim.add_color_stop_rgba(0.5, 0.56, 0.53, 0.48, 0.45)
    rim.add_color_stop_rgba(1.0, 0.88, 0.78, 0.56, 0.80)
    ctx.set_source(rim)
    ctx.set_line_width(2.2)
    ctx.stroke()

    buf = surf.get_data()
    frame_img = Image.frombuffer('RGBA', (cw, ch), buf, 'raw', 'BGRA', 0, 1).copy()
    frame_img.paste(screen, (pad + bezel, pad + bezel), screen)

    # Subtle inner border around screen + top speaker pill
    overlay = Image.new('RGBA', frame_img.size, (0, 0, 0, 0))
    odraw = ImageDraw.Draw(overlay)
    cam_w = int(screen_w * 0.17)
    cam_h = max(5, int(bezel * 0.38))
    cx = pad + outer_w // 2
    cy = pad + bezel // 2 + 1
    odraw.rounded_rectangle(
        [cx - cam_w // 2, cy - cam_h // 2, cx + cam_w // 2, cy + cam_h // 2],
        radius=cam_h // 2,
        fill=(65, 70, 82, 210),
    )
    return Image.alpha_composite(frame_img, overlay)


def build_halo(radius: int) -> Image.Image:
    """Silky luminous sunlit glow + delicate gold seal ring in straight RGBA (zero dark fringe)."""
    size = radius * 2
    glow = Image.new('RGBA', (size, size), (255, 252, 240, 0))
    gdraw = ImageDraw.Draw(glow)
    r_outer = int(radius * 0.68)
    r_inner = int(radius * 0.42)
    gdraw.ellipse(
        [radius - r_outer, radius - r_outer, radius + r_outer, radius + r_outer],
        fill=(255, 248, 224, 150),
    )
    gdraw.ellipse(
        [radius - r_inner, radius - r_inner, radius + r_inner, radius + r_inner],
        fill=(255, 255, 255, 225),
    )
    glow = glow.filter(ImageFilter.GaussianBlur(radius=int(radius * 0.18)))

    ring = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    rdraw = ImageDraw.Draw(ring)
    ring_r = int(radius * 0.62)
    rdraw.ellipse(
        [radius - ring_r, radius - ring_r, radius + ring_r, radius + ring_r],
        outline=(GOLD[0], GOLD[1], GOLD[2], 68),
        width=2,
    )
    return Image.alpha_composite(glow, ring)


def build_light_background(w: int, h: int) -> Image.Image:
    """Rich Warm Parchment studio canvas with subtle sunlit glow & soft ink-blue atmospheric tint."""
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    ctx = cairo.Context(surf)

    grad = cairo.LinearGradient(0, 0, w * 0.4, h)
    grad.add_color_stop_rgb(0.0, BG_TOP[0] / 255.0, BG_TOP[1] / 255.0, BG_TOP[2] / 255.0)
    grad.add_color_stop_rgb(0.55, BG_MID[0] / 255.0, BG_MID[1] / 255.0, BG_MID[2] / 255.0)
    grad.add_color_stop_rgb(1.0, BG_BOT[0] / 255.0, BG_BOT[1] / 255.0, BG_BOT[2] / 255.0)
    ctx.set_source(grad)
    ctx.rectangle(0, 0, w, h)
    ctx.fill()

    # Soft sunlit upper-left radial highlight
    sun = cairo.RadialGradient(w * 0.25, h * 0.22, 10, w * 0.25, h * 0.22, max(w, h) * 0.65)
    sun.add_color_stop_rgba(0.0, 1.0, 0.99, 0.96, 0.80)
    sun.add_color_stop_rgba(0.6, 248 / 255.0, 236 / 255.0, 208 / 255.0, 0.25)
    sun.add_color_stop_rgba(1.0, 242 / 255.0, 234 / 255.0, 220 / 255.0, 0.0)
    ctx.set_source(sun)
    ctx.rectangle(0, 0, w, h)
    ctx.fill()

    # Subtle bottom-right slate blue architectural tint
    cool = cairo.RadialGradient(w * 0.85, h * 0.85, 10, w * 0.85, h * 0.85, max(w, h) * 0.55)
    cool.add_color_stop_rgba(0.0, PRIMARY[0] / 255.0, PRIMARY[1] / 255.0, PRIMARY[2] / 255.0, 0.07)
    cool.add_color_stop_rgba(1.0, 242 / 255.0, 234 / 255.0, 220 / 255.0, 0.0)
    ctx.set_source(cool)
    ctx.rectangle(0, 0, w, h)
    ctx.fill()

    buf = surf.get_data()
    return Image.frombuffer('RGBA', (w, h), buf, 'raw', 'BGRA', 0, 1).copy()


@dataclass
class Particle:
    x: float
    y: float
    r: float
    speed_y: float
    phase: float
    alpha: float


def make_particles(count: int, seed: int = 42) -> List[Particle]:
    rng = random.Random(seed)
    return [
        Particle(
            x=rng.random(),
            y=rng.random(),
            r=rng.uniform(1.6, 3.8),
            speed_y=rng.uniform(0.008, 0.022),
            phase=rng.uniform(0, math.tau),
            alpha=rng.uniform(0.18, 0.42),
        )
        for _ in range(count)
    ]


def draw_pill(
    draw: ImageDraw.ImageDraw,
    center_or_left: Tuple[float, float],
    text: str,
    font: ImageFont.FreeTypeFont,
    alpha: float,
    centered: bool = True,
    pad_x: int = 22,
    pad_y: int = 9,
    filled_primary: bool = False,
) -> int:
    tw = draw.textlength(text, font=font)
    bbox = font.getbbox(text)
    th = bbox[3] - bbox[1]
    pw = int(tw + pad_x * 2)
    ph = int(th + pad_y * 2)
    x0 = int(center_or_left[0] - (pw / 2 if centered else 0))
    y0 = int(center_or_left[1])
    if filled_primary:
        bg = (PRIMARY[0], PRIMARY[1], PRIMARY[2], int(245 * alpha))
        border = (PRIMARY[0], PRIMARY[1], PRIMARY[2], int(245 * alpha))
        tcol = (255, 255, 255, int(255 * alpha))
    else:
        bg = (PRIMARY_SOFT[0], PRIMARY_SOFT[1], PRIMARY_SOFT[2], int(235 * alpha))
        border = (PRIMARY[0], PRIMARY[1], PRIMARY[2], int(70 * alpha))
        tcol = (PRIMARY[0], PRIMARY[1], PRIMARY[2], int(255 * alpha))
    draw.rounded_rectangle([x0, y0, x0 + pw, y0 + ph], radius=ph // 2, fill=bg, outline=border, width=2)
    draw.text((x0 + pad_x, y0 + pad_y - bbox[1] // 2), text, font=font, fill=tcol)
    return ph


def wrap_lines(draw: ImageDraw.ImageDraw, text: str, font: ImageFont.FreeTypeFont, max_w: int) -> List[str]:
    words = text.split()
    lines: List[str] = []
    cur = ''
    for w in words:
        test = w if not cur else f'{cur} {w}'
        if draw.textlength(test, font=font) <= max_w:
            cur = test
        else:
            if cur:
                lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def paste_centered(canvas: Image.Image, fg: Image.Image, cx: int, cy: int, scale: float = 1.0, alpha: float = 1.0) -> None:
    if alpha <= 0.01 or scale <= 0.05:
        return
    nw = max(2, int(round(fg.width * scale)))
    nh = max(2, int(round(fg.height * scale)))
    resized = fg if (nw == fg.width and nh == fg.height) else fg.resize((nw, nh), Image.Resampling.LANCZOS)
    if alpha < 0.999:
        r, g, b, a = resized.split()
        a = a.point(lambda p: int(p * alpha))
        resized = Image.merge('RGBA', (r, g, b, a))
    canvas.alpha_composite(resized, (int(cx - nw // 2), int(cy - nh // 2)))


def synthesize_uplifting_audio(out_wav: str, duration: float = DURATION) -> None:
    """Synthesizes a bright, uplifting acoustic-warmth pad & soft bell pluck soundtrack."""
    sr = 44100
    n_samples = int(sr * duration)

    chords = [
        (0.0, 3.8, [146.83, 220.00, 293.66, 369.99, 440.00]),    # Dmaj9
        (3.8, 8.0, [196.00, 246.94, 293.66, 369.99, 440.00]),    # Gmaj9
        (8.0, 12.0, [164.81, 220.00, 277.18, 329.63, 440.00]),   # A6
        (12.0, 16.0, [123.47, 185.00, 246.94, 293.66, 369.99]),  # Bm7
        (16.0, 19.6, [196.00, 246.94, 293.66, 369.99, 587.33]),  # Gmaj7
        (19.6, duration + 0.4, [146.83, 220.00, 293.66, 369.99, 587.33]),
    ]

    plucks = [
        (0.15, 587.33), (0.85, 739.99), (1.55, 880.00),
        (3.75, 587.33), (4.45, 783.99), (5.15, 739.99),
        (7.75, 659.25), (8.45, 880.00),
        (11.75, 587.33), (12.45, 739.99),
        (15.75, 783.99), (16.45, 880.00),
        (19.55, 587.33), (20.15, 739.99), (20.75, 880.00),
    ]

    with wave.open(out_wav, 'wb') as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(sr)

        chunk = 4410
        buf = bytearray()
        for start in range(0, n_samples, chunk):
            end = min(n_samples, start + chunk)
            for idx in range(start, end):
                t = idx / sr
                master_env = smoothstep(0.0, 0.75, t) * (1.0 - smoothstep(duration - 1.7, duration, t))
                l_val = 0.0
                r_val = 0.0

                for c0, c1, freqs in chords:
                    if t < c0 - 0.5 or t > c1 + 0.6:
                        continue
                    w = smoothstep(c0 - 0.5, c0 + 0.6, t) * (1.0 - smoothstep(c1 - 0.5, c1 + 0.6, t))
                    if w <= 0.001:
                        continue
                    for j, f in enumerate(freqs):
                        p1 = math.sin(math.tau * (f * 0.9988) * t + j * 0.6)
                        p2 = math.sin(math.tau * (f * 1.0012) * t + j * 1.1)
                        h2 = 0.18 * math.sin(math.tau * (f * 2.0) * t)
                        amp = (0.12 if j < 2 else 0.085) * w
                        l_val += amp * (0.7 * p1 + 0.3 * p2 + h2)
                        r_val += amp * (0.3 * p1 + 0.7 * p2 + h2)

                for pt, pf in plucks:
                    dt = t - pt
                    if 0.0 <= dt < 1.8:
                        pluck = (
                            math.sin(math.tau * pf * dt) * math.exp(-dt * 3.0)
                            + 0.25 * math.sin(math.tau * (pf * 2.0) * dt) * math.exp(-dt * 5.2)
                        ) * smoothstep(0.0, 0.015, dt)
                        pan = 0.42 if (int(pt * 10) % 2 == 0) else 0.58
                        l_val += 0.10 * pluck * (1.0 - pan) * 1.4
                        r_val += 0.10 * pluck * pan * 1.4

                swell = 0.90 + 0.10 * math.sin(math.tau * 0.22 * t)
                l_s = max(-0.92, min(0.92, l_val * master_env * swell * 0.72))
                r_s = max(-0.92, min(0.92, r_val * master_env * swell * 0.72))
                buf.extend(struct.pack('<hh', int(l_s * 32767), int(r_s * 32767)))

            wf.writeframes(buf)
            buf.clear()


def render_video(mode: str, out_mp4: str, audio_wav: str) -> None:
    is_landscape = mode == 'landscape'
    W, H = (1920, 1080) if is_landscape else (1080, 1920)
    print(f'Preparing Light-theme assets for {mode} ({W}x{H})...')

    base_bg = build_light_background(W, H)
    cross_src = Image.open(CROSS_PATH).convert('RGBA')
    cross_bbox = cross_src.getbbox()
    if cross_bbox:
        cross_src = cross_src.crop(cross_bbox)

    phone_w = int(H * 0.43) if is_landscape else int(W * 0.52)
    dual_w = int(H * 0.36) if is_landscape else int(W * 0.42)
    phones_main = {k: build_phone_mockup(p, box, phone_w) for k, (p, box) in SHOT_SPECS.items()}
    phones_dual = {k: build_phone_mockup(p, box, dual_w) for k, (p, box) in SHOT_SPECS.items()}
    particles = make_particles(30 if is_landscape else 22, seed=108 if is_landscape else 208)
    halo_img = build_halo(260 if is_landscape else 270)

    f_badge = load_font(FONT_SANS_BOLD, 21 if is_landscape else 22)
    f_title = load_font(FONT_SERIF_BOLD, 70 if is_landscape else 60)
    f_eth_bold = load_font(FONT_ETH_BOLD, 66 if is_landscape else 56)
    f_hero_sub = load_font(FONT_SERIF_REG, 36 if is_landscape else 34)
    f_eth_reg = load_font(FONT_ETH_REG, 35 if is_landscape else 32)
    f_sub = load_font(FONT_SANS_REG, 29 if is_landscape else 29)
    f_chip = load_font(FONT_SANS_BOLD, 20 if is_landscape else 21)
    f_chip_eth = load_font(FONT_ETH_BOLD, 19 if is_landscape else 20)
    f_kicker = load_font(FONT_SANS_BOLD, 23 if is_landscape else 23)

    cmd = [
        'ffmpeg', '-y',
        '-f', 'rawvideo',
        '-vcodec', 'rawvideo',
        '-pix_fmt', 'rgba',
        '-s', f'{W}x{H}',
        '-r', str(FPS),
        '-i', '-',
        '-i', audio_wav,
        '-c:v', 'libx264',
        '-preset', 'medium',
        '-crf', '18',
        '-pix_fmt', 'yuv420p',
        '-c:a', 'aac',
        '-b:a', '192k',
        '-shortest',
        '-movflags', '+faststart',
        out_mp4,
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    assert proc.stdin is not None

    hero_cross_h = 225 if is_landscape else 240
    hero_cross_w = int(hero_cross_h * cross_src.width / cross_src.height)
    hero_cross = cross_src.resize((hero_cross_w, hero_cross_h), Image.Resampling.LANCZOS)

    mini_cross_h = 52 if is_landscape else 48
    mini_cross_w = int(mini_cross_h * cross_src.width / cross_src.height)
    mini_cross = cross_src.resize((mini_cross_w, mini_cross_h), Image.Resampling.LANCZOS)

    # Timeline scenes showcasing every signature feature on bright Warm Parchment light palette:
    # (start, end, primary_shot, secondary_shot, pill, headline, body, chips, phone_on_right)
    scenes = [
        (
            3.6, 7.9, 'reader', 'versions',
            '52 BIBLES · 24 LANGUAGES',
            'Read Offline Anytime',
            'NASV, KJV & Macaafa Qulqulluu built in, plus free Play Asset Delivery offline packs.',
            ['English', 'አማርኛ', 'Afaan Oromoo', 'ትግርኛ'],
            True,
        ),
        (
            7.7, 11.9, 'study_sheet', None,
            'DEEP VERSE STUDY',
            'Explanations, Fathers & Lexicon',
            'Tap any verse for study commentaries, Church Fathers quotes and Strong’s dictionary.',
            ['Explanations', 'Church Fathers', 'Strong’s'],
            False,
        ),
        (
            11.7, 15.9, 'story_studio', None,
            'STORY CARD STUDIO',
            'Customize & Share Stories',
            'Pick Axum Gold, Dawn or Parchment cards, choose Arch or Glow frames and share cleanly.',
            ['Daily Verse', 'Custom Fonts', '9:16 Stories'],
            True,
        ),
        (
            15.7, 19.7, 'church_history', 'plans',
            'GROW & EXPLORE',
            'Church History & Custom Plans',
            'Explore Ethiopian church roots in 5 languages, or build your own daily reading plan.',
            ['5 Languages', 'Custom Plans', 'Zero Ads'],
            False,
        ),
    ]

    for fi in range(TOTAL_FRAMES):
        t = fi / FPS
        frame = base_bg.copy()
        layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
        draw = ImageDraw.Draw(layer)

        # Subtle floating sunlit gold particles
        for pt in particles:
            py = ((pt.y - pt.speed_y * t) % 1.0) * H
            px = (pt.x + 0.012 * math.sin(t * 0.75 + pt.phase)) * W
            twinkle = 0.55 + 0.45 * math.sin(t * 2.0 + pt.phase)
            a = int(255 * pt.alpha * twinkle)
            r = pt.r
            draw.ellipse([px - r, py - r, px + r, py + r], fill=(GOLD[0], GOLD[1], GOLD[2], a))

        # Crisp light parchment architectural hairline border
        frame_margin = 34 if is_landscape else 28
        draw.rounded_rectangle(
            [frame_margin, frame_margin, W - frame_margin, H - frame_margin],
            radius=28,
            outline=(BORDER[0], BORDER[1], BORDER[2], 190),
            width=2,
        )

        # ------------------------------------------------------------------
        # SCENE 1 (0.0s - 3.85s): Light-theme Brand Opening
        # ------------------------------------------------------------------
        a1 = scene_alpha(t, 0.0, 3.85, fade_in=0.45, fade_out=0.45)
        if a1 > 0.01:
            p1 = ease_out_quint(t / 1.15)
            p_text = ease_out_cubic((t - 0.40) / 0.95)
            p_sub = ease_out_cubic((t - 0.85) / 0.90)

            cy_cross = int(H * (0.35 if is_landscape else 0.36))
            paste_centered(frame, halo_img, W // 2, cy_cross, scale=0.88 + 0.14 * p1, alpha=a1)
            paste_centered(
                frame,
                hero_cross,
                W // 2,
                cy_cross,
                scale=0.86 + 0.14 * p1,
                alpha=a1 * ease_out_cubic(t / 0.75),
            )

            slide_y = int((1.0 - p_text) * 28)
            y_kicker = cy_cross + hero_cross_h // 2 + (34 if is_landscape else 44) + slide_y
            draw_mixed_text(
                draw,
                (W / 2, y_kicker),
                'H O L Y   B I B L E',
                f_kicker,
                f_eth_bold,
                (PRIMARY[0], PRIMARY[1], PRIMARY[2], int(255 * a1 * p_text)),
                anchor_center_x=True,
            )

            y_main = y_kicker + (44 if is_landscape else 48)
            draw_mixed_text(
                draw,
                (W / 2, y_main),
                'መጽሐፍ ቅዱስ  ·  Macaafa Qulqulluu',
                f_hero_sub,
                f_eth_reg,
                (INK[0], INK[1], INK[2], int(255 * a1 * p_text)),
                anchor_center_x=True,
            )

            y_tag = y_main + (66 if is_landscape else 70) + int((1.0 - p_sub) * 18)
            draw_mixed_text(
                draw,
                (W / 2, y_tag),
                'Built for Scripture  ·  Works Fully Offline',
                f_sub,
                f_eth_reg,
                (MUTED[0], MUTED[1], MUTED[2], int(245 * a1 * p_sub)),
                anchor_center_x=True,
            )

        # ------------------------------------------------------------------
        # SCENES 2-5: Showcase Live App Features (Single or Dual Layered Phones)
        # ------------------------------------------------------------------
        for s0, s1, shot1, shot2, pill_lbl, headline, body_txt, chips, phone_on_right in scenes:
            af = scene_alpha(t, s0, s1, fade_in=0.45, fade_out=0.45)
            if af <= 0.01:
                continue

            local_t = t - s0
            enter = ease_out_quint(local_t / 0.85)
            enter_txt = ease_out_cubic((local_t - 0.12) / 0.78)
            float_y = math.sin(local_t * 1.45) * 5.0

            if is_landscape:
                if shot2 is not None:
                    # Dual layered phone composition with depth offset
                    base_x = int(W * (0.72 if phone_on_right else 0.28))
                    shift = int((1.0 - enter) * (65 if phone_on_right else -65))
                    back_dx = -115 if phone_on_right else 115
                    front_dx = 85 if phone_on_right else -85
                    paste_centered(
                        frame,
                        phones_dual[shot2],
                        base_x + back_dx + shift,
                        int(H * 0.49 - float_y * 0.6 + 18),
                        scale=0.92 + 0.04 * enter,
                        alpha=af * 0.94,
                    )
                    paste_centered(
                        frame,
                        phones_dual[shot1],
                        base_x + front_dx + shift,
                        int(H * 0.53 + float_y),
                        scale=0.96 + 0.04 * enter,
                        alpha=af,
                    )
                else:
                    px = int(W * (0.71 if phone_on_right else 0.29))
                    shift = int((1.0 - enter) * (65 if phone_on_right else -65))
                    paste_centered(
                        frame,
                        phones_main[shot1],
                        px + shift,
                        int(H * 0.51 + float_y),
                        scale=0.95 + 0.05 * enter,
                        alpha=af,
                    )

                tx = int(W * (0.08 if phone_on_right else 0.52))
                col_w = int(W * 0.40)
                slide_t = int((1.0 - enter_txt) * 24)
                ty = int(H * 0.24) + slide_t

                ph = draw_pill(draw, (tx, ty), pill_lbl, f_badge, af * enter_txt, centered=False)
                ty += ph + 26
                for hl_line in wrap_lines(draw, headline, f_title, col_w):
                    draw_mixed_text(
                        draw,
                        (tx, ty),
                        hl_line,
                        f_title,
                        f_eth_bold,
                        (INK[0], INK[1], INK[2], int(255 * af * enter_txt)),
                    )
                    ty += 80

                ty += 12
                for bl_line in wrap_lines(draw, body_txt, f_sub, col_w):
                    draw.text((tx, ty), bl_line, font=f_sub,
                              fill=(MUTED[0], MUTED[1], MUTED[2], int(245 * af * enter_txt)))
                    ty += 42

                ty += 30
                cx_chip = tx
                cy_chip = ty
                for ci, chip in enumerate(chips):
                    ac = af * ease_out_cubic((local_t - 0.28 - ci * 0.09) / 0.55)
                    if ac <= 0.02:
                        continue
                    cf = f_chip_eth if has_ethiopic(chip) else f_chip
                    cw_chip = int(draw.textlength(chip, font=cf)) + 34
                    if cx_chip + cw_chip > tx + col_w:
                        cx_chip = tx
                        cy_chip += 54
                    draw.rounded_rectangle(
                        [cx_chip, cy_chip, cx_chip + cw_chip, cy_chip + 42],
                        radius=21,
                        fill=(SURFACE[0], SURFACE[1], SURFACE[2], int(245 * ac)),
                        outline=(BORDER[0], BORDER[1], BORDER[2], int(245 * ac)),
                        width=2,
                    )
                    draw_mixed_text(
                        draw,
                        (cx_chip + 17, cy_chip + 8),
                        chip,
                        f_chip,
                        f_chip_eth,
                        (PRIMARY[0], PRIMARY[1], PRIMARY[2], int(255 * ac)),
                    )
                    cx_chip += cw_chip + 12
            else:
                slide_t = int((1.0 - enter_txt) * 24)
                ty = 108 + slide_t
                ph = draw_pill(draw, (W / 2, ty), pill_lbl, f_badge, af * enter_txt, centered=True)
                ty += ph + 24
                for hl_line in wrap_lines(draw, headline, f_title, W - 110):
                    draw_mixed_text(
                        draw,
                        (W / 2, ty),
                        hl_line,
                        f_title,
                        f_eth_bold,
                        (INK[0], INK[1], INK[2], int(255 * af * enter_txt)),
                        anchor_center_x=True,
                    )
                    ty += 70
                ty += 8
                for bl_line in wrap_lines(draw, body_txt, f_sub, W - 130):
                    tw_b = draw.textlength(bl_line, font=f_sub)
                    draw.text(((W - tw_b) / 2, ty), bl_line, font=f_sub,
                              fill=(MUTED[0], MUTED[1], MUTED[2], int(245 * af * enter_txt)))
                    ty += 40

                if shot2 is not None:
                    paste_centered(
                        frame,
                        phones_dual[shot2],
                        int(W * 0.65),
                        int(H * 0.56 - float_y * 0.6 + (1.0 - enter) * 40),
                        scale=0.92 + 0.04 * enter,
                        alpha=af * 0.94,
                    )
                    paste_centered(
                        frame,
                        phones_dual[shot1],
                        int(W * 0.35),
                        int(H * 0.60 + float_y + (1.0 - enter) * 44),
                        scale=0.96 + 0.04 * enter,
                        alpha=af,
                    )
                else:
                    py = int(H * 0.585 + float_y + (1.0 - enter) * 44)
                    paste_centered(frame, phones_main[shot1], W // 2, py, scale=0.95 + 0.05 * enter, alpha=af)

                # Bottom crisp white pills cleanly below phone frame
                total_chip_w = 0
                chip_items = []
                for chip in chips[:3]:
                    cf = f_chip_eth if has_ethiopic(chip) else f_chip
                    cw_c = int(draw.textlength(chip, font=cf)) + 32
                    chip_items.append((chip, cw_c))
                    total_chip_w += cw_c + 12
                total_chip_w -= 12
                cx_chip = (W - total_chip_w) // 2
                cy_chip = H - 126
                for ci, (chip, cw_c) in enumerate(chip_items):
                    ac = af * ease_out_cubic((local_t - 0.28 - ci * 0.09) / 0.55)
                    if ac <= 0.02:
                        continue
                    draw.rounded_rectangle(
                        [cx_chip, cy_chip, cx_chip + cw_c, cy_chip + 44],
                        radius=22,
                        fill=(SURFACE[0], SURFACE[1], SURFACE[2], int(245 * ac)),
                        outline=(BORDER[0], BORDER[1], BORDER[2], int(245 * ac)),
                        width=2,
                    )
                    draw_mixed_text(
                        draw,
                        (cx_chip + 16, cy_chip + 9),
                        chip,
                        f_chip,
                        f_chip_eth,
                        (PRIMARY[0], PRIMARY[1], PRIMARY[2], int(255 * ac)),
                    )
                    cx_chip += cw_c + 12

            paste_centered(frame, mini_cross, W - 78, 78, scale=1.0, alpha=0.80 * af)

        # ------------------------------------------------------------------
        # SCENE 6 (19.45s - 24.5s): Coming Soon Light Finale
        # ------------------------------------------------------------------
        a6 = scene_alpha(t, 19.45, DURATION + 1.0, fade_in=0.55, fade_out=0.1)
        if a6 > 0.01:
            lt = t - 19.45
            p6 = ease_out_quint(lt / 1.0)
            p6_sub = ease_out_cubic((lt - 0.30) / 0.85)
            fade_tail = 1.0 - smoothstep(DURATION - 0.55, DURATION, t)
            af6 = a6 * fade_tail

            cy_c = int(H * (0.31 if is_landscape else 0.34))
            paste_centered(frame, halo_img, W // 2, cy_c, scale=0.92 + 0.10 * p6, alpha=af6)
            paste_centered(frame, hero_cross, W // 2, cy_c, scale=0.88 + 0.12 * p6, alpha=af6)

            y_pill = cy_c + hero_cross_h // 2 + (30 if is_landscape else 42)
            ph = draw_pill(
                draw,
                (W / 2, y_pill),
                'COMING SOON',
                f_badge,
                af6 * p6,
                centered=True,
                pad_x=28,
                pad_y=10,
                filled_primary=True,
            )

            y_h = y_pill + ph + (32 if is_landscape else 38)
            draw_mixed_text(
                draw,
                (W / 2, y_h),
                'Holy Bible  ·  መጽሐፍ ቅዱስ',
                f_title,
                f_eth_bold,
                (INK[0], INK[1], INK[2], int(255 * af6 * p6_sub)),
                anchor_center_x=True,
            )

            y_o = y_h + (86 if is_landscape else 82)
            draw_mixed_text(
                draw,
                (W / 2, y_o),
                'Macaafa Qulqulluu',
                f_hero_sub,
                f_eth_reg,
                (PRIMARY[0], PRIMARY[1], PRIMARY[2], int(255 * af6 * p6_sub)),
                anchor_center_x=True,
            )

            y_f = y_o + (64 if is_landscape else 70)
            draw_mixed_text(
                draw,
                (W / 2, y_f),
                'Launching Soon on Google Play  ·  100% Free & Offline',
                f_sub,
                f_eth_reg,
                (MUTED[0], MUTED[1], MUTED[2], int(245 * af6 * p6_sub)),
                anchor_center_x=True,
            )

        out_frame = Image.alpha_composite(frame, layer)
        proc.stdin.write(out_frame.tobytes())

        if fi % (FPS * 4) == 0 or fi == TOTAL_FRAMES - 1:
            print(f'[{mode}] Rendered frame {fi + 1}/{TOTAL_FRAMES}')

    proc.stdin.close()
    rc = proc.wait()
    if rc != 0:
        err = proc.stderr.read().decode('utf-8', errors='replace') if proc.stderr else ''
        raise RuntimeError(f'FFmpeg failed ({rc}): {err}')
    print(f'Saved {out_mp4}')


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        wav_path = os.path.join(tmp, 'uplifting_pad.wav')
        print('Synthesizing uplifting light soundtrack...')
        synthesize_uplifting_audio(wav_path, DURATION)
        render_video('landscape', os.path.join(OUT_DIR, 'coming_soon_promo_landscape.mp4'), wav_path)
        render_video('vertical', os.path.join(OUT_DIR, 'coming_soon_promo_vertical.mp4'), wav_path)


if __name__ == '__main__':
    main()
