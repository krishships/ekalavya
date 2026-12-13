# EKALAVYA

**build 0.2** - main menu and the first manga page, playable in a browser.

A manga-style 2D game about Ekalavya, the Nishada archer of the Mahabharata.
Built in Godot 4.8 (GL Compatibility renderer).

## What is in this repo right now (build 0.1)

- **Main menu** — manga paper, screentone, radial speed-line burst, four ink buttons.
- **The first manga page** — five panels that reveal one per click/space, from the
  gate of Hastinapura to the day he stopped asking.
- **Arena stub** — placeholder for the Act I grey-box dark arena.

All art is drawn in code (`scripts/manga_silhouette.gd`, `scripts/ink_bg.gd`,
`scripts/speed_burst.gd`) so the game runs with zero image assets. Real character
art replaces the silhouettes later without touching the layout.

## Run it

```bash
godot --path .                    # opens the game
godot -e --path .                 # opens the editor
```

## Play it in a browser (web export)

The exported build lives in `build/web/` and needs a real HTTP server - opening
`index.html` from the file system will not work, because browsers block the
wasm and pck files.

```bash
godot --headless --path . --export-release "Web" build/web/index.html
cd build/web && python3 -m http.server 8000     # then open http://localhost:8000
```

To put it online, upload the contents of `build/web/` to any static host
(GitHub Pages, itch.io, Netlify). The build uses the **nothreads** web template,
so it does not need COOP/COEP headers and works on plain GitHub Pages.

Headless checks (no display needed):

```bash
godot --headless --path . --script tests/layout_check.gd
```

That script verifies every control sits inside 1280x720, that the page builds
five panels, and that a real mouse click and a real space key advance the page.

## Controls

| Screen | Input | Action |
| --- | --- | --- |
| Menu | Mouse / arrows + enter | Select |
| Manga page | Click / Space / Right | Reveal next panel |
| Manga page | Esc | Back to menu |
| Arena stub | Click / Esc | Back to menu |

## Layout

```
project.godot          window 1280x720, stretch mode keep (fixed composition)
scenes/MainMenu.tscn   title screen
scenes/MangaIntro.tscn the first manga page
scenes/ArenaStub.tscn  grey-box placeholder
scripts/main_menu.gd   button wiring, build stamp
scripts/manga_page.gd  PANELS array -> built panels, reveal order, input
scripts/manga_silhouette.gd  ink figures: boy with bow, bow, bird, hand, gate, crowd
scripts/ink_bg.gd      halftone screentone
scripts/speed_burst.gd radial speed lines
tests/layout_check.gd  headless layout + input checks
```

## Editing the manga page

Everything on the page is the `PANELS` array at the top of `scripts/manga_page.gd`.
Each entry has a `caption`, a `figure` (from `MangaSilhouette.Figure`), which
`side` the caption box sits on, and a `weight` for how tall the panel is.

## Design rules this build follows

1. **Silhouette first.** Panels read in black ink, so the game is playable before
   any character art exists.
2. **Fixed composition.** Stretch mode is `keep`, so the manga page never reflows;
   it letterboxes instead.
3. **Darkness is his power.** The Act I arena will be dark on purpose, and the
   player earns the ability to see in it.

## Story sources

The epic account is Mahabharata, Adi Parva 1.123 (Drona refuses him, the clay
image, the dog, the thumb), Sabha Parva 2.49 (king at the Rajasuya), Udyoga Parva
5.47.71 (killed by Krishna) and Drona Parva 7.155-156 (Krishna explains why).
Later life and the fight at Dwaraka come from the Harivamsha.

## Next

Act I grey box: dark arena, one boulder, one bird, one invisible enemy, bait arrow
and the listen shot.
