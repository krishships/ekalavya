# EKALAVYA — ink / manga texture set

Hand-made-looking ink textures for the 2D manga parkour platformer. Every file is
small enough to ship in a web export, drawn at 2–4× and box-downsampled so edges
are antialiased, and generated from fixed seeds so the set is reproducible.

**Palette used** — ink `#0D0D0F`, paper `#FAF9F5`, sumi mist `#3A3C42`, vignette `#0A0A0C`.
All ink textures store that ink colour in RGB and put the whole shape in the alpha
channel, so they tint correctly with `modulate` and blend over any paper.

## Files

| File | Size (px) | Bytes | Tiles | Godot 4 note |
|---|---|---|---|---|
| `paper_grain.png` | 256×256 | 38.0 KB | X + Y | Opaque RGB. `draw_texture_rect(tex, Rect2(0, 0, 640, 360), true)` to tile; or a `TextureRect` with `expand_mode = EXPAND_IGNORE_SIZE` and `stretch_mode = STRETCH_TILE`. |
| `halftone_dot.png` | 32×32 | 0.2 KB | X + Y | One dot per tile, 32 px pitch. `CanvasItem.texture_repeat = TEXTURE_REPEAT_ENABLED` on a `Sprite2D`/`Polygon2D`, or `draw_texture_rect(tex, rect, true)`. Set the import filter to **Nearest** for a crisp screen. |
| `halftone_gradient.png` | 256×256 | 17.3 KB | X only | 45° screentone ramp, dot size grows top→bottom (16 steps). Tile **horizontally only** — the vertical axis *is* the gradient. `draw_texture_rect(tex, Rect2(0, y, 640, 256), true)`. |
| `brush_stroke_01.png` | 256×48 | 4.2 KB | no | `draw_texture_rect(tex, Rect2(x, y, 256, 48), false)`; use `modulate` for opacity, `scale.x = -1` to flip the taper. |
| `brush_stroke_02.png` | 256×48 | 5.0 KB | no | Same as above — the heavy loaded stroke. |
| `brush_stroke_03.png` | 256×48 | 2.4 KB | no | Same as above — the thin, very dry stroke. |
| `brush_stroke_04.png` | 256×48 | 5.2 KB | no | Same as above — the wavy, heavily broken stroke. |
| `ink_splatter_01.png` | 128×128 | 2.7 KB | no | `draw_texture(tex, pos)`; `pos` is the top-left corner, so offset by −64 to stamp on a point. |
| `ink_splatter_02.png` | 128×128 | 3.5 KB | no | Same as above — busiest of the three (many satellites). |
| `ink_splatter_03.png` | 128×128 | 2.7 KB | no | Same as above — long drips, good under a ledge. |
| `mist_wash.png` | 512×128 | 13.6 KB | X + Y | Alpha is exactly 0 on the top and bottom rows, so tiling vertically gives cleanly separated mist bands. `draw_texture_rect(tex, Rect2(0, y, 640, 128), true)`. |
| `vignette.png` | 640×360 | 32.1 KB | no | Full-viewport overlay: `TextureRect` with `stretch_mode = STRETCH_SCALE`, `mouse_filter = MOUSE_FILTER_IGNORE`, `texture_filter = TEXTURE_FILTER_LINEAR`. |
| `paper_torn_edge.png` | 256×32 | 8.0 KB | X only | Panel gutter. Opaque paper on top, torn deckle + soft shadow below. `draw_texture_rect(tex, Rect2(0, y, 640, 32), true)`. |

Total: **134.8 KB** for the set. No file exceeds 40 KB.

## Notes for wiring these into the existing code-drawn art

* **Tiling in general.** `draw_texture_rect(texture, rect, true)` tiles inside any
  `_draw()`. For nodes, set `texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED`
  on the `CanvasItem` (not on the texture) and give the `TextureRect` a
  `stretch_mode = STRETCH_TILE` with `expand_mode = EXPAND_IGNORE_SIZE`.
* **Import settings.** Import as *Compress Mode: Lossless*, *Mipmaps: Generate
  off* (nothing here is minified). Filter: *Linear* everywhere except
  `halftone_dot.png`, where *Nearest* keeps the dots crisp.
* **Paper grain over the existing cream fill.** Either replace the flat
  `#FAF9F5` clear colour with the tiled `paper_grain.png`, or draw it on top with
  a `CanvasItemMaterial` set to `blend_mode = BLEND_MODE_MUL` — it is centred on
  `#FAF9F5`, so multiply leaves the paper colour unchanged.
* **Halftone band.** `halftone_dot.png` (32 px pitch) and `halftone_gradient.png`
  (45° screen whose axis-aligned repeat is also exactly 32 px) are built to the
  same pitch, so they can be swapped or layered without the screen jumping.
* **Godot 4.8 web export.** All files are 8-bit PNG, no interlace, no exotic
  chunks; 256×256 and 512×128 are power-of-two, so they are safe for atlas
  packing and for `TEXTURE_REPEAT_ENABLED` on any renderer.
* **`halftone_gradient.png` and `paper_torn_edge.png` are X-seamless only** — by
  design. The gradient's vertical axis is the tone ramp, and the torn strip is an
  edge (opaque above, transparent below), so neither is meant to tile in Y.
  Everything marked X + Y is seamless in both axes and verified as such.

## What was checked

* **Seams** — measured numerically: the mean absolute step across the wrap edge
  is compared against the mean step between ordinary neighbouring pixels. All
  textures marked X + Y pass at or below the normal neighbour step; the two
  X-only strips pass on X.
* **Contrast** — `paper_grain.png` is deliberately low contrast (σ ≈ 3/255):
  visible on the sheet, invisible behind the gameplay.
* **File size** — every PNG is under 40 KB (budget was 60 KB), total 134.8 KB.
* **Visual pass** — each texture was reviewed at 2–6× zoom over the cream paper
  colour and over ink, and the whole set was composited into a 640×360 frame to
  confirm it reads as printed ink on paper rather than as geometric shapes.
