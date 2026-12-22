#!/usr/bin/env python3
"""Build the app's data from the sheets: every scale, voicing and lick as a
small SVG, the advice texts and the chord grids.

  python3 app/build.py        (needs pdftocairo and pdftoppm, from poppler)

The sheets stay the only source: nothing about the music is written here.
"""
import json
import re
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import lilypond
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "app" / "site"
KEYS = {"c": "C", "f": "F", "g": "G"}
NUMBERS = ["One", "Two", "Three", "Four", "Five"]
MAJOR, MINOR = "02-major-blues-grids", "03-minor-blues-grids"

HEAD = r"""\version "2.25.12"
\include "realbook.ily"
\include "grid.ily"
\include "scales.ily"
\include "voicings.ily"
\include "outside.ily"
\include "app.ily"
\paper {
  paper-width = %d\mm
  paper-height = 180\mm
  left-margin = 1.5\mm
  right-margin = 1.5\mm
  top-margin = 6\mm
  bottom-margin = 4\mm
  indent = 0
}
"""


# Room between the lines of the pieces that need several.
SPACED = r"""\paper { system-system-spacing = #'((basic-distance . 14) (padding . 2.5)) }
"""


def source(sheet):
    return (ROOT / "sheets" / f"{sheet}.ly").read_text()


def definitions(sheet):
    """The variables of a sheet, without its pages and includes."""
    text = source(sheet).split("\\markup \\sheet-title")[0]
    return re.sub(r"\\(version|include) .*\n", "", text)


# ---------------------------------------------------------------- music

def crop_rows(images):
    """First and last inked row over all the images, as fractions."""
    top, bottom = 1.0, 0.0
    for image in images:
        box = image.convert("L").point(lambda v: 255 * (v < 200)).getbbox()
        if box:
            top = min(top, box[1] / image.height)
            bottom = max(bottom, box[3] / image.height)
    return max(0, top - 0.004), min(1, bottom + 0.004)


def engrave(name, width, body, groups):
    """Engrave BODY; GROUPS says how many pages share one height. Returns the
    SVG of each page."""
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        (tmp / "x.ly").write_text(HEAD % width + body)
        run = subprocess.run(
            [str(lilypond.executable()), "--loglevel=WARN", "-I", str(ROOT / "style"),
             "-I", str(ROOT / "fonts"), "-I", str(ROOT / "app"), "-o", "x", "x.ly"],
            cwd=tmp, capture_output=True, text=True)
        if run.returncode or "error" in run.stderr:
            raise SystemExit(f"{name}: {run.stderr[-2000:]}")
        subprocess.run(["pdftoppm", "-r", "50", "-png", "x.pdf", "p"], cwd=tmp, check=True)
        images = [Image.open(p) for p in sorted(tmp.glob("p-*.png"))]
        # The last \pageBreak may leave an empty page.
        if len(images) == sum(groups) + 1:
            images.pop()
        if len(images) != sum(groups):
            raise SystemExit(f"{name}: {len(images)} pages, expected {sum(groups)}")
        svgs, page = [], 0
        for size in groups:
            top, bottom = crop_rows(images[page:page + size])
            for _ in range(size):
                page += 1
                subprocess.run(["pdftocairo", "-svg", "-f", str(page), "-l", str(page),
                                "x.pdf", "x.svg"], cwd=tmp, check=True)
                svgs.append(tidy((tmp / "x.svg").read_text(), top, bottom))
        return svgs


def tidy(svg, top, bottom):
    """Crop the page and shorten the numbers."""
    w, h = map(float, re.search(r'viewBox="0 0 ([\d.]+) ([\d.]+)"', svg).groups())
    y, height = h * top, h * (bottom - top)
    svg = re.sub(r"<svg [^>]*>",
                 '<svg xmlns="http://www.w3.org/2000/svg" '
                 'xmlns:xlink="http://www.w3.org/1999/xlink" '
                 f'width="{w:.0f}" height="{height:.0f}" '
                 f'viewBox="0 {y:.1f} {w:.1f} {height:.1f}">', svg, count=1)
    svg = re.sub(r"<\?xml.*?\?>\s*", "", svg)
    svg = re.sub(r"-?\d+\.\d{3,}", lambda m: f"{float(m[0]):.2f}".rstrip("0").rstrip("."), svg)
    return re.sub(r">\s+<", "><", svg)


def count(sheet, name):
    """Number of chords in a variable of a sheet."""
    body = re.search(rf"^{name} = \\chordmode {{(.*?)}}", source(sheet), re.S | re.M)[1]
    return len(body.split())


def music_jobs():
    for sheet, mode in ((MAJOR, "major"), (MINOR, "minor")):
        for key in KEYS:
            scales = "".join(
                rf"\appScales {key} \chords{n} \scales{n} "
                f"##{'t' if mode == 'major' and i < 2 else 'f'}\n"
                for i, n in enumerate(NUMBERS))
            voicings = "".join(rf"\appVoicings {key} \grid{n} \chords{n} \scales{n}" + "\n"
                               for n in NUMBERS)
            yield (f"{mode}-{key}-scales", 88, definitions(sheet) + scales,
                   [count(sheet, f"chords{n}") for n in NUMBERS])
            yield (f"{mode}-{key}-voicings", 44, definitions(sheet) + voicings, [12] * 5)
    outside = "04-playing-outside"
    # The markup keeps the \\noPageBreak that follows from cancelling the break.
    turn = "\\pageBreak \\markup \\null\n"
    for key in KEYS:
        body = definitions(outside)
        for i in range(4):
            body += rf"\outsideScalesIn {key} #(list (list-ref colourScales {i})) " + turn
        yield f"outside-{key}-scales", 88, body, [4]
        body = definitions(outside)
        for line in ("One", "Two", "Three"):
            for i in range(2):
                body += rf"\licksIn {key} #(list (list-ref lickLine{line} {i})) " + turn
        yield f"outside-{key}-licks", 100, body, [1] * 6
    blues = "01-blues-scale"
    keys = re.findall(r"\\keyScore \\keyName .*?\\(?:white|black)LH\n", source(blues), re.S)
    yield ("blues-keys", 110, SPACED + definitions(blues) + "".join(k + "\\pageBreak\n" for k in keys),
           [1] * 12)
    study = re.search(r'ORIGINAL STUDY IN F"\n(.*?)\\markup', source(blues), re.S)[1]
    yield "blues-study", 110, SPACED + definitions(blues) + study, [1]


# ---------------------------------------------------------------- texts

def plain(markup):
    text = re.sub(r"\\wordwrap|[{}]", " ", markup)
    return re.sub(r"\s+", " ", text).strip()


def block(text, start):
    """The {...} that starts at or after START, and where it ends."""
    begin = text.index("{", start)
    depth = 0
    for i in range(begin, len(text)):
        depth += {"{": 1, "}": -1}.get(text[i], 0)
        if depth == 0:
            return text[begin + 1:i], i + 1
    raise ValueError("unbalanced braces")


def notes(text):
    """[[label, paragraph, ...]] for each \\note."""
    result = []
    for m in re.finditer(r'\\markup \\note (?:\\with-color #\S+ )?"([^"]+)" \\(\w+)', text):
        body, _ = block(text, m.end())
        parts = body.split("\\wordwrap") if m[2] == "column" else [body]
        result.append([m[1]] + [p for p in map(plain, parts) if p])
    return result


def tips(text):
    """[[heading, tip, ...]] for each \\heading that has tips."""
    result = []
    for m in re.finditer(r'\\markup (?:\\heading "\w" "([^"]+)"|\\(tip) )', text):
        if m[1]:
            result.append([m[1]])
        else:
            result[-1].append(plain(block(text, m.end())[0]))
    return [r for r in result if len(r) > 1]


def grid_pages(sheet):
    """(title, level, notes) of the first page of each grid."""
    for page in re.split(r"\\markup \\sheet-title ", source(sheet))[1:]:
        title, middle, level = re.match(r'"([^"]+)" "([^"]+)" "([^"]+)"', page).groups()
        if "BLUES " in middle and " OF 5" in middle:
            yield title, level, notes(page)


SUFFIX = {"": "", "7": "7", "m7": "m7", "maj7": "maj7", "dim7": "dim7", "m6": "m6",
          "m7.5-": "m7b5", "7.9-": "7b9"}
ROOTS = {"c": 0, "des": 1, "d": 2, "es": 3, "e": 4, "f": 5, "fis": 6, "ges": 6, "g": 7,
         "aes": 8, "a": 9, "bes": 10, "b": 11}


def spelled(root, steps, half_steps):
    """The name of a root moved up by an interval: fis up a 4th is B."""
    letter = "cdefgab".index(root[0]) + steps
    target = ROOTS[root] + half_steps
    natural = [0, 2, 4, 5, 7, 9, 11][letter % 7]
    shift = (target - natural + 6) % 12 - 6
    return "CDEFGAB"[letter % 7] + {-1: "♭", 0: "", 1: "♯"}[shift]


def chords(sheet, name):
    """[[root in half steps above C, quality, beats, [name in C, F, G]]]."""
    body = re.search(rf"^{name} = \\chordmode {{(.*?)}}", source(sheet), re.S | re.M)[1]
    beats, result = 4, []
    for token in body.split():
        root, length, quality = re.fullmatch(r"([a-g](?:es|is|s)?)(\d*)(?::(.*))?", token).groups()
        beats = 4 // int(length) if length else beats
        result.append([ROOTS[root], SUFFIX[quality or ""], beats,
                       [spelled(root, *up) for up in ((0, 0), (3, 5), (4, 7))]])
    return result


def scales(sheet, name):
    body = re.search(rf"^{name} = #'\((.*?)\)", source(sheet), re.S | re.M)[1]
    return body.split()


def main():
    (SITE / "music").mkdir(parents=True, exist_ok=True)
    for old in (SITE / "music").glob("*.json"):
        old.unlink()
    jobs = list(music_jobs())
    with ThreadPoolExecutor(4) as pool:
        results = dict(zip([j[0] for j in jobs], pool.map(lambda j: engrave(*j), jobs)))
    # One file per page and key: the scales, then the voicings or the licks.
    files = {}
    for (name, _, _, groups) in jobs:
        svgs = results[name]
        page, _, rest = name.partition("-")
        if page in ("major", "minor"):
            key = rest.split("-")[0]
            for i, size in enumerate(groups):
                part, svgs = svgs[:size], svgs[size:]
                files.setdefault(f"{page}-{i + 1}-{key}", []).extend(part)
        elif page == "outside":
            files.setdefault(f"{page}-{rest.split('-')[0]}", []).extend(svgs)
        else:
            files[name] = svgs
    for name, svgs in files.items():
        write(SITE / "music" / f"{name}.json", svgs)
    grids = []
    for sheet, mode in ((MAJOR, "major"), (MINOR, "minor")):
        for i, (title, level, texts) in enumerate(grid_pages(sheet)):
            n = NUMBERS[i]
            grids.append({"id": f"{mode}-{i + 1}", "title": title, "level": level,
                          "mode": mode, "chords": chords(sheet, f"grid{n}"),
                          "scaleChords": chords(sheet, f"chords{n}"),
                          "scales": scales(sheet, f"scales{n}"), "notes": texts})
    line = lambda value: json.dumps(value, ensure_ascii=False)
    (SITE / "data.json").write_text(
        '{"grids": [\n' + ",\n".join(map(line, grids)) + '\n],\n"outside": '
        + line(notes(source("04-playing-outside"))) + ',\n"blues": '
        + line(tips(source("01-blues-scale"))) + "}\n")


def write(path, svgs):
    path.write_text("[\n" + ",\n".join(json.dumps(s, ensure_ascii=False) for s in svgs) + "\n]\n")


if __name__ == "__main__":
    main()
