"""Builds media/banner.tga (the settings window header) from media/banner.png and
media/icon.tga (minimap button, addon list) from media/logo.png. Both sources already have a
clear background.

The banner is scaled into the top-left corner of a 1024x512 texture; the size it uses is
printed for Settings.lua.

Usage: python3 tools/make-banner.py  (needs Pillow)
"""
from PIL import Image

banner = Image.open("media/banner.png").convert("RGBA")
w, h = banner.size
out_w = 1024
out_h = round(h * out_w / w)
canvas = Image.new("RGBA", (1024, 512), (0, 0, 0, 0))
# The painted wordmark in banner.png still reads "GetSent", the addon's first name. Until there
# is a FullSend banner, the header shows the square logo art alone, at the banner's height.
# With a new banner.png: paste banner.resize((out_w, out_h), Image.LANCZOS) here instead.
art = Image.open("media/logo.png").convert("RGBA").resize((out_h, out_h), Image.LANCZOS)
canvas.paste(art, (0, 0))
canvas.save("media/banner.tga")
print("banner uses %dx%d of 1024x512" % (out_w, out_h))

logo = Image.open("media/logo.png").convert("RGBA")
logo.resize((64, 64), Image.LANCZOS).save("media/icon.tga")
print("icon 64x64")
