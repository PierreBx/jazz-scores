# jazz-scores

Jazz practice sheets for solo piano, in the style of the Real Book, written in
[LilyPond](https://lilypond.org).

| Sheet | Content |
| --- | --- |
| [The Blues Scale](pdf/01-blues-scale.pdf) | The scale, its three fingerings, all 12 keys with a lick, and a 12-bar study in F |
| [Major Blues Grids](pdf/02-major-blues-grids.pdf) | Five 12-bar grids from basic to Bird blues, in numerals, C, F and G, with a coloured scale for every chord |
| [Minor Blues Grids](pdf/03-minor-blues-grids.pdf) | Five minor 12-bar grids from all-minor to modern, in numerals, C, F and G, with a coloured scale for every chord |
| [Playing Outside](pdf/04-playing-outside.pdf) | How to leave the chord and come back on Swing Blues: four scales and six two-bar licks in C, F and G |

## Build

```
pip install -r requirements.txt
make
```

`make app` also needs poppler and Pillow. It builds the practice app in
`app/site/`, which shows the same music and plays bass and drums for every grid.

- `sheets/`: one LilyPond source per sheet
- `style/realbook.ily`: the shared handwritten look, included by every sheet
- `style/grid.ily`: chord grids, written once in C and printed as numerals or in any key
- `style/scales.ily`: chord scales, with blue notes in blue and avoid notes in red
- `style/voicings.ily`: left-hand shells and rootless voicings, linked from chord to chord (on the Swing Blues sheet, and for every grid in the app)
- `style/outside.ily`: outside scales and licks, with outside notes in purple and the landing note boxed
- `app/build.py`: turns the sheets into the app's music and texts
- `app/samples.py`: fetches and trims the bass and drum recordings, both CC0
- `app/site/`: the app; `band.js` writes the bass lines and drum parts, `player.js` plays them
- `fonts/`: Petaluma and Petaluma Script by Steinberg, under the [SIL Open Font License](fonts/OFL.txt)
- `pdf/`: the engraved sheets
