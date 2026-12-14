"""Knight bow-shooting frames, pixel art, matching the Brackeys sheet palette.
Draws the figure, then adds a dark outline pass so it reads at 32px."""
from PIL import Image, ImageDraw

S = 32
INK = (20, 18, 20, 255)
STEEL = (179, 170, 161, 255)
STEEL2 = (124, 119, 111, 255)
GREEN = (10, 112, 48, 255)
GOLD = (235, 167, 36, 255)
RED = (210, 32, 44, 255)
CREAM = (234, 223, 209, 255)
WOOD = (122, 74, 40, 255)
CLEAR = (0, 0, 0, 0)


def new_frame():
    im = Image.new("RGBA", (S, S), CLEAR)
    return im, ImageDraw.Draw(im)


def rect(d, x0, y0, x1, y1, c):
    d.rectangle([x0, y0, x1, y1], fill=c)


def line(d, pts, c, w=1):
    d.line(pts, fill=c, width=w, joint="curve")


def outline(im):
    src = im.load()
    out = im.copy()
    dst = out.load()
    for y in range(S):
        for x in range(S):
            if src[x, y][3] != 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < S and 0 <= ny < S and src[nx, ny][3] > 0:
                    dst[x, y] = INK
                    break
    return out


def torso(d):
    # legs: back leg left, front leg right, 2px gap
    rect(d, 11, 21, 13, 28, STEEL2)
    rect(d, 17, 21, 19, 28, STEEL2)
    rect(d, 14, 21, 16, 28, (0, 0, 0, 0))
    rect(d, 11, 29, 15, 30, INK)
    rect(d, 17, 29, 21, 30, INK)
    # body
    rect(d, 12, 12, 20, 20, GREEN)
    rect(d, 12, 19, 20, 20, GOLD)
    # pauldron
    rect(d, 10, 12, 13, 16, STEEL)
    rect(d, 10, 12, 13, 12, STEEL2)
    # head
    rect(d, 13, 5, 19, 11, STEEL)
    rect(d, 13, 5, 19, 5, STEEL2)
    rect(d, 16, 7, 19, 8, INK)          # visor
    rect(d, 13, 11, 19, 11, STEEL2)
    # plume
    rect(d, 11, 2, 16, 4, RED)
    rect(d, 10, 3, 10, 5, RED)


def bow_arc(d, cx=29, pull_x=None, taut=False):
    """Wooden bow bulging right, string to pull_x (or straight)."""
    # recurve: tips curl back toward the archer, belly bulges away
    pts = [(cx - 4, 4), (cx - 3, 5), (cx - 2, 7), (cx - 1, 10), (cx, 15),
           (cx - 1, 20), (cx - 2, 23), (cx - 3, 25), (cx - 4, 26)]
    line(d, pts, WOOD, 2)
    if taut:
        line(d, [(cx - 4, 4), (cx - 4, 26)], (245, 245, 240, 255), 1)
    else:
        line(d, [(cx - 4, 4), (pull_x, 15), (cx - 4, 26)], (245, 245, 240, 255), 1)


def bow_arm(d, y=16):
    line(d, [(19, y), (26, y)], STEEL, 2)
    rect(d, 25, y - 1, 26, y + 1, STEEL2)


def string_arm(d, hand):
    line(d, [(13, 14), hand], STEEL2, 2)
    rect(d, hand[0] - 1, hand[1] - 1, hand[0] + 1, hand[1] + 1, STEEL)


def arrow(d, y, x0, x1, tip=True, fletch=True):
    line(d, [(x0, y), (x1, y)], GOLD, 1)
    if tip:
        d.polygon([(x1 + 2, y), (x1, y - 1), (x1, y + 1)], fill=STEEL)
    if fletch:
        rect(d, x0, y - 1, x0 + 1, y + 1, RED)


def frame_nock():
    im, d = new_frame()
    torso(d)
    bow_arc(d, pull_x=25)
    bow_arm(d)
    string_arm(d, (23, 14))
    arrow(d, 13, 20, 30)
    return outline(im)


def frame_draw():
    im, d = new_frame()
    torso(d)
    bow_arc(d, pull_x=16)
    bow_arm(d)
    string_arm(d, (16, 13))
    arrow(d, 13, 18, 30)
    return outline(im)


def frame_release():
    im, d = new_frame()
    torso(d)
    bow_arc(d, taut=True)
    bow_arm(d)
    line(d, [(13, 13), (11, 10)], STEEL2, 2)
    rect(d, 10, 9, 12, 11, STEEL)
    line(d, [(22, 13), (30, 13)], (255, 255, 255, 150), 1)
    return outline(im)


def frame_follow():
    im, d = new_frame()
    torso(d)
    bow_arc(d, taut=True)
    line(d, [(19, 13), (25, 11)], STEEL, 2)
    line(d, [(13, 13), (12, 8)], STEEL2, 2)
    rect(d, 11, 7, 13, 9, STEEL)
    return outline(im)


def main():
    frames = [frame_nock(), frame_draw(), frame_release(), frame_follow()]
    sheet = Image.new("RGBA", (S * len(frames), S), CLEAR)
    for i, f in enumerate(frames):
        sheet.paste(f, (i * S, 0))
    sheet.save("/scratch/work/bow_sheet.png")
    big = Image.new("RGBA", (S * len(frames), S), (244, 241, 234, 255))
    big.alpha_composite(sheet)
    big.resize((S * len(frames) * 8, S * 8), Image.NEAREST).save("/scratch/work/bow_preview.png")
    print("saved", sheet.size)


if __name__ == "__main__":
    main()
