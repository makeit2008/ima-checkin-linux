#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""把 login_qr.png 放大并加白边，便于在手机上长按识别。"""
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
src = HERE / "login_qr.png"
dst = HERE / "login_qr_view.png"

img = Image.open(src).convert("RGB")
scale = max(1, 720 // img.width)
img = img.resize((img.width * scale, img.height * scale), Image.NEAREST)
pad = 60
canvas = Image.new("RGB", (img.width + pad * 2, img.height + pad * 2), "white")
canvas.paste(img, (pad, pad))
canvas.save(dst)
print(dst, canvas.size)
