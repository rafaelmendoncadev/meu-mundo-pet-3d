"""Recria os desenhos e o áudio originais do protótipo."""
from array import array
from math import cos, exp, pi, sin
from pathlib import Path
import wave

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / "assets"
INK = "#433958"


def art(size, painter, canvas=None):
    image = Image.new("RGBA", (256, 256), canvas)
    painter(ImageDraw.Draw(image))
    return image.resize((size, size), Image.Resampling.LANCZOS)


def star(draw, x, y, radius, color, points=4):
    draw.polygon([
        (x + cos(i * pi / points) * radius * (1 if i % 2 == 0 else .32),
         y + sin(i * pi / points) * radius * (1 if i % 2 == 0 else .32))
        for i in range(2 * points)
    ], fill=color)


PALETTES = {
    "dog": ("#dd935c", "#a96553", "#fad595", "#ffedd2", "#f8b47e"),
    "cat": ("#a294ce", "#73619b", "#dcbcf5", "#f4e1fb", "#dcade1"),
    "rabbit": ("#f1d9be", "#b98482", "#f5a0b6", "#fff0df", "#f6b2b7"),
    "avatar": ("#ffcf9f", "#7f5046", "#fbaf68", "#ffdbb4", "#ed8e8b"),
}


def face(draw, animal, outlined=False):
    base, shade, accent, cream, blush = PALETTES[animal]
    edge = INK if outlined else shade
    if animal == "dog":
        for box in [(36, 64, 96, 172), (161, 64, 221, 172)]:
            draw.ellipse(box, fill=shade, outline=edge, width=5)
        draw.ellipse((58, 54, 199, 193), fill=base, outline=edge, width=5)
        draw.ellipse((107, 55, 151, 135), fill=accent)
        draw.ellipse((73, 116, 182, 191), fill=base)
    elif animal == "cat":
        draw.polygon([(56, 127), (55, 51), (108, 86), (152, 86), (201, 51), (201, 128)], fill=base, outline=edge, width=5)
        draw.polygon([(63, 65), (68, 109), (95, 87)], fill=accent)
        draw.polygon([(192, 65), (187, 109), (161, 87)], fill=accent)
        draw.ellipse((55, 82, 201, 194), fill=base, outline=edge, width=5)
        draw.rectangle((72, 99, 184, 127), fill=base)
    elif animal == "rabbit":
        for x in (72, 138):
            draw.ellipse((x, 24, x + 46, 140), fill=base, outline=edge, width=5)
            draw.ellipse((x + 13, 39, x + 34, 117), fill=accent)
        draw.ellipse((55, 87, 201, 198), fill=base, outline=edge, width=5)
    else:
        draw.rounded_rectangle((69, 155, 188, 227), radius=32, fill=accent, outline=edge, width=5)
        for x in (56, 172):
            draw.ellipse((x, 114, x + 30, 151), fill=base, outline=edge, width=4)
        draw.ellipse((69, 53, 187, 178), fill=base, outline=edge, width=4)
        draw.ellipse((65, 51, 192, 119), fill=shade)
        draw.ellipse((65, 67, 141, 114), fill=shade)
        draw.ellipse((106, 55, 172, 91), fill="#a96d50")
    for x in (104, 151):
        y = 132 if animal != "avatar" else 123
        draw.ellipse((x - 10, y - 14, x + 10, y + 12), fill=INK)
        draw.ellipse((x - 5, y - 10, x + 1, y - 4), fill="#fff9ed")
        off = -22 if x < 130 else 22
        draw.ellipse((x + off - 11, y + 12, x + off + 11, y + 24), fill=blush)
    if animal == "avatar":
        draw.arc((118, 138, 138, 151), 17, 163, fill=INK, width=3)
        return
    draw.ellipse((103, 143, 153, 176), fill=cream)
    draw.rounded_rectangle((119, 143, 137, 155), radius=6, fill=INK if animal == "dog" else shade)
    draw.arc((111, 150, 128, 167), 15, 141, fill=shade, width=3)
    draw.arc((128, 150, 145, 167), 39, 165, fill=shade, width=3)
    draw.rounded_rectangle((104, 181, 152, 192), radius=5, fill="#6fae9e")
    draw.ellipse((121, 184, 136, 199), fill="#f7bc62", outline="#b88065", width=2)


def launcher(draw, background=True, safe=False):
    if background:
        for y in range(256):
            color = (111 + y // 7, 176 - y // 12, 168 + y // 9)
            draw.line((0, y, 256, y), fill=color)
        draw.ellipse((29, 27, 227, 225), fill="#f6dfa6")
        draw.ellipse((38, 36, 218, 216), fill="#fff1c7")
    if not safe:
        star(draw, 35, 44, 17, "#fff3cd")
        star(draw, 216, 177, 18, "#fff3cd")
        star(draw, 211, 64, 12, "#fff3cd")
    face(draw, "dog", True)


def monochrome(draw):
    for bounds in [(36, 64, 96, 172), (161, 64, 221, 172), (58, 54, 199, 193)]:
        draw.ellipse(bounds, fill="white")
    for x in [105, 151]:
        draw.ellipse((x-9, 119, x+9, 142), fill=(0, 0, 0, 0))
    draw.rounded_rectangle((117, 144, 139, 158), radius=6, fill=(0, 0, 0, 0))
    draw.arc((112, 151, 128, 172), 12, 134, fill=(0, 0, 0, 0), width=3)
    draw.arc((128, 151, 144, 172), 45, 169, fill=(0, 0, 0, 0), width=3)


def icon(draw, key):
    c = "#ffffff"

    def line(points, width=16):
        draw.line(points, fill=c, width=width, joint="curve")
        for x, y in [points[0], points[-1]]:
            draw.ellipse((x-width/2, y-width/2, x+width/2, y+width/2), fill=c)

    if key == "paw":
        draw.ellipse((70, 126, 185, 208), fill=c)
        for x, y in [(62, 110), (102, 76), (151, 76), (195, 110)]:
            draw.ellipse((x-20, y-25, x+20, y+25), fill=c)
    elif key == "heart":
        draw.ellipse((44, 63, 137, 155), fill=c)
        draw.ellipse((119, 63, 212, 155), fill=c)
        draw.polygon([(49, 127), (127, 205), (207, 126), (128, 90)], fill=c)
    elif key == "arrow":
        line([(71, 135), (128, 78), (185, 135)])
        line([(128, 79), (128, 190)])
    elif key == "right":
        line([(91, 72), (151, 129), (91, 187)])
    elif key == "close":
        line([(74, 74), (182, 182)])
        line([(74, 182), (182, 74)])
    elif key == "map":
        for points in [[(48, 68), (97, 52), (156, 72), (208, 54), (208, 186), (156, 205), (97, 184), (48, 202), (48, 68)], [(97, 52), (97, 184)], [(156, 72), (156, 205)]]:
            line(points, 13)
    elif key == "home":
        line([(39, 116), (128, 44), (216, 116)])
        line([(60, 105), (60, 201), (197, 201), (197, 105)])
        draw.rounded_rectangle((112, 140, 147, 202), radius=7, fill=c)
    elif key == "food":
        draw.rounded_rectangle((54, 92, 202, 215), radius=55, fill=c)
        line([(129, 100), (133, 68)], 14)
        draw.ellipse((133, 43, 183, 67), fill=c)
    elif key == "bath":
        draw.rounded_rectangle((40, 113, 215, 188), radius=31, outline=c, width=15)
        line([(66, 179), (58, 207)], 12)
        line([(188, 179), (195, 207)], 12)
        for x, y, r in [(90, 75, 15), (139, 51, 13), (180, 80, 17)]:
            draw.ellipse((x-r, y-r, x+r, y+r), fill=c)
    elif key == "person":
        draw.ellipse((91, 52, 165, 126), fill=c)
        draw.rounded_rectangle((61, 138, 195, 205), radius=33, fill=c)
    elif key == "ball":
        draw.ellipse((52, 52, 204, 204), outline=c, width=16)
        draw.arc((15, 58, 171, 212), 269, 324, fill=c, width=14)
        draw.arc((101, 46, 260, 200), 85, 161, fill=c, width=14)
    elif key == "gear":
        draw.ellipse((65, 65, 191, 191), outline=c, width=21)
        for i in range(8):
            phi = i * pi / 4
            line([(128 + 57*cos(phi), 128 + 57*sin(phi)), (128 + 81*cos(phi), 128 + 81*sin(phi))], 17)
    elif key == "spark":
        star(draw, 126, 126, 84, c)
        star(draw, 196, 51, 26, c)
    elif key == "check":
        line([(65, 135), (112, 177), (194, 78)], 19)
    elif key == "info":
        draw.ellipse((48, 48, 208, 208), outline=c, width=13)
        draw.ellipse((118, 81, 138, 101), fill=c)
        line([(128, 124), (128, 169)], 15)
    elif key == "call":
        draw.arc((28, 40, 179, 214), 309, 412, fill=c, width=14)
        draw.arc((1, 18, 221, 239), 319, 401, fill=c, width=14)
        draw.ellipse((60, 97, 111, 151), fill=c)


def write_audio(path, seconds, sample):
    rate = 22050
    frames = array("h", (round(max(-.99, min(.99, sample(i / rate))) * 32767)
                         for i in range(round(seconds * rate))))
    with wave.open(str(path), "wb") as output:
        output.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        output.writeframes(frames.tobytes())


def tone(t, pitch):
    return sin(2*pi*t*440 * 2**((pitch-69)/12))


def chime(notes, gap=.105, decay=10, volume=.31):
    def sample(t):
        return sum(volume * (tone(t-n*gap, note) + tone(t-n*gap, note+12)*.20)
                   * min(1., (t-n*gap)*90) * exp(-decay*(t-n*gap))
                   for n, note in enumerate(notes) if 0 < t-n*gap < 1.1)
    return sample


def music(t):
    melody = [76, 79, 81, None, 79, 76, 74, None,
              72, 74, 76, 79, None, 76, 74, None,
              77, 81, 84, None, 81, 79, 76, None,
              74, 77, 79, 83, 81, 79, 76, None,
              79, 81, 84, 86, 84, 81, 79, None,
              76, 79, 81, None, 79, 76, 72, None,
              77, 79, 81, 84, 81, 77, 76, None,
              74, 76, 79, 77, 76, 74, 72, None]
    roots = [[48, 55, 60], [45, 52, 57], [41, 48, 53], [43, 50, 55]]
    beat = .285
    step = int(t/beat)
    age = t-step*beat
    note = melody[step % len(melody)]
    lead = .17 * tone(age, note) * min(1., age*65) * exp(-age*8.2) if note else 0
    chord = roots[(step // 8) % len(roots)]
    pulse = int(t/(beat*2))
    at = t-pulse*beat*2
    harmony = (.085 * tone(at, chord[pulse % 3]) + .042 * tone(at, chord[(pulse+1) % 3]+12)) * min(1., at*75) * exp(-at*5.3)
    return (lead+harmony) * min(1, t*7, (len(melody)*beat-t)*7)


def main():
    for id in PALETTES:
        art(192, lambda draw: face(draw, id)).save(ROOT / "ui" / f"{id}.png")
    for key in ("paw", "heart", "arrow", "right", "close", "map", "home", "food", "bath", "person", "ball", "gear", "spark", "check", "info", "call"):
        art(72, lambda draw: icon(draw, key)).save(ROOT / "ui" / f"ic_{key}.png")
    art(192, launcher).save(ROOT / "icon.png")
    art(432, lambda draw: draw.rectangle((0, 0, 256, 256), fill="#8fc5b0")).save(ROOT / "icon_background.png")
    for name, painter in [("foreground", lambda draw: launcher(draw, False, True)),
                          ("monochrome", monochrome)]:
        foreground = Image.new("RGBA", (432, 432))
        foreground.alpha_composite(art(307, painter), (62, 62))
        foreground.save(ROOT / f"icon_{name}.png")
    write_audio(ROOT / "audio" / "vila.wav", 64*.285, music)
    for key, sequence in {
        "tap": [84], "adopt": [72, 76, 79, 84], "bath": [79, 85, 88],
        "feed": [76, 81], "pet": [81, 86], "play": [77, 81, 89],
        "dog": [62, 69], "cat": [78, 76, 72], "rabbit": [84, 88]
    }.items():
        write_audio(ROOT / "audio" / f"{key}.wav", len(sequence)*.105+.41,
                    chime(sequence, volume=.19 if key == "tap" else .31))


if __name__ == "__main__":
    main()
