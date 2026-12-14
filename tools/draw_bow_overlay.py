"""Bow + forearms as a 32x32 overlay that sits on top of the knight sprite,
so the character never changes appearance - only the bow appears."""
from PIL import Image, ImageDraw

S = 32
INK = (20, 18, 20, 255)
STEEL = (179, 170, 161, 255)
STEEL2 = (124, 119, 111, 255)
WOOD = (122, 74, 40, 255)
CLEAR = (0, 0, 0, 0)

def new():
    im = Image.new("RGBA", (S, S), CLEAR)
    return im, ImageDraw.Draw(im)

def outline(im):
    src = im.load(); out = im.copy(); dst = out.load()
    for y in range(S):
        for x in range(S):
            if src[x, y][3] != 0: continue
            for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
                nx, ny = x+dx, y+dy
                if 0 <= nx < S and 0 <= ny < S and src[nx, ny][3] > 0:
                    dst[x, y] = INK; break
    return out

def bow_frame(pull_x, taut, arrow):
    im, d = new()
    DX = 2  # nudge the bow clear of the helmet
    # bow: recurve, tips curling back toward the archer
    pts = [(24+DX,4),(25+DX,5),(26+DX,7),(27+DX,10),(28+DX,15),(27+DX,20),(26+DX,23),(25+DX,25),(24+DX,26)]
    d.line(pts, fill=WOOD, width=2, joint="curve")
    if taut:
        d.line([(24+DX,4),(24+DX,26)], fill=(245,245,240,255), width=1)
    else:
        d.line([(24+DX,4),(pull_x+DX,15),(24+DX,26)], fill=(245,245,240,255), width=1)
    # bow forearm
    d.line([(18+DX,16),(25+DX,16)], fill=STEEL, width=2)
    d.rectangle([24+DX,15,26+DX,17], fill=STEEL2)
    # string hand
    d.rectangle([pull_x-1+DX,14,pull_x+1+DX,16], fill=STEEL)
    d.line([(16+DX,15),(pull_x+DX,15)], fill=STEEL2, width=2)
    if arrow:
        d.line([(pull_x+DX,13),(30,13)], fill=(235,167,36,255), width=1)
        d.polygon([(31,13),(29,12),(29,14)], fill=STEEL)
        d.rectangle([pull_x+DX,12,pull_x+1+DX,14], fill=(210,32,44,255))
    return outline(im)

frames = [
    bow_frame(22, False, True),    # nock
    bow_frame(17, False, True),    # draw
    bow_frame(24, True, False),    # release
    bow_frame(22, True, False),    # follow
]
sheet = Image.new("RGBA", (S*len(frames), S), CLEAR)
for i, f in enumerate(frames):
    sheet.paste(f, (i*S, 0))
sheet.save("/scratch/work/bow_overlay.png")
big = Image.new("RGBA", (S*len(frames), S), (244,241,234,255))
big.alpha_composite(sheet)
big.resize((S*len(frames)*8, S*8), Image.NEAREST).save("/scratch/work/bow_overlay_preview.png")
print("ok", sheet.size)
