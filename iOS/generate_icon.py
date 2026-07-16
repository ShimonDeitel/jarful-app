from PIL import Image, ImageDraw

SIZE = 1024
img = Image.new("RGB", (SIZE, SIZE), "#FCF6F0")
draw = ImageDraw.Draw(img)

cx, cy = SIZE // 2, SIZE // 2 + 110

# Jar body: rounded rectangle filling most of the tile.
jar_w, jar_h = 700, 660
jx0 = cx - jar_w // 2
jy0 = cy - jar_h // 2
jx1 = jx0 + jar_w
jy1 = jy0 + jar_h
draw.rounded_rectangle([jx0, jy0, jx1, jy1], radius=80, fill="#FBEFDF", outline="#DD9636", width=24)

# Fill (rose) inside jar, bottom 55%.
fill_top = jy0 + int(jar_h * 0.42)
draw.rounded_rectangle([jx0 + 16, fill_top, jx1 - 16, jy1 - 16], radius=48, fill="#D57E7B")

# Lid (simple rounded band sitting on top of the jar, no gap).
lid_w = int(jar_w * 0.62)
lid_h = 90
draw.rounded_rectangle([cx - lid_w // 2, jy0 - lid_h + 30, cx + lid_w // 2, jy0 + 30], radius=26, fill="#DD9636")

# Heart badge centered on the lid: two overlapping circles for the top
# lobes plus a diamond for the point, all in one continuous fill.
heart_r = 46
hy = jy0 - lid_h + 30 + lid_h // 2 - 6
lobe_offset = 34
draw.ellipse([cx - lobe_offset - heart_r, hy - heart_r, cx - lobe_offset + heart_r, hy + heart_r], fill="#FBEFDF")
draw.ellipse([cx + lobe_offset - heart_r, hy - heart_r, cx + lobe_offset + heart_r, hy + heart_r], fill="#FBEFDF")
draw.polygon([
    (cx - lobe_offset - heart_r, hy),
    (cx + lobe_offset + heart_r, hy),
    (cx, hy + heart_r + 58),
], fill="#FBEFDF")

img.save("/tmp/jarful_icon.png")
print("saved")
