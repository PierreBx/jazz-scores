# jazz-scores

Jazz practice sheets for solo piano, in the style of the Real Book, written in
[LilyPond](https://lilypond.org).

| Sheet | Content |
| --- | --- |
| [The Blues Scale](pdf/01-blues-scale.pdf) | The scale, its three fingerings, all 12 keys with a lick, and a 12-bar study in F |

## Build

```
pip install -r requirements.txt
make
```

- `sheets/`: one LilyPond source per sheet
- `style/realbook.ily`: the shared handwritten look, included by every sheet
- `fonts/`: Petaluma and Petaluma Script by Steinberg, under the [SIL Open Font License](fonts/OFL.txt)
- `pdf/`: the engraved sheets
