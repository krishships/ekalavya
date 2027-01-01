# EKALAVYA

**build 1.0** — a manga-style 2D parkour game about Ekalavya, the Nishada archer of the Mahabharata.
Godot 4.8, GL Compatibility. Playable in a browser at **https://krishships.github.io/ekalavya/**

## What is in this build

- **Ink art, all drawn in code.** No pixel sprites: the hero is a posed skeleton of
  brush strokes (`scripts/player_art.gd`), the enemies are ink blots, the level is
  paper, halftone, sumi-e hills and trees. One accent colour only: the red sash.
- **Parkour.** Run, jump, wall-slide, wall-jump, dash (i-frames) and slide under.
  Coyote time and a jump buffer, so it never feels delayed.
- **The level is a manga page.** Six panels, left to right, gutters as gaps.
  Ice panels, pillar ledges you can wall-jump, a chest, and the bow at the top of
  the last wall.
- **Map screen** (M / MAP button): the route of the six panels, with stamps for
  every panel you have read.
- **Story cutscene**: six manga panels from Adi Parva 1.123 — the gate of
  Hastinapura, Drona's refusal, the clay teacher, the dog and the seven arrows,
  the thumb, and the bow he keeps.
- **Headless audit**: `tests_level.gd` walks the ledge graph and fails loudly if a
  ledge is unreachable.

## Controls

| Input | Action |
| --- | --- |
| Arrows / A-D, on-screen `<` `>` | Move |
| Space / Up / JUMP | Jump (hold for a higher hop, kick off walls in the air) |
| Shift / C / DASH | Dash |
| Down / S while running | Slide (jump out of it) |
| X / SHOOT | Shoot — only after you have the bow |
| M | Map |
| Esc | Back to the menu |

## Run it

```bash
godot --path .                      # play
godot --headless --path . --script tests_level.gd   # reachability audit
godot --headless --path . --export-release "Web" build/web/index.html
```

## Layout

```
scripts/player.gd      movement: run, jump, wall jump, dash, slide, shoot
scripts/player_art.gd  the ink figure, posed from the player's state
scripts/page.gd        the six-panel level, its ink drawing, HUD, pickups
scripts/enemy.gd       ink blots that patrol ledges
scripts/fx.gd          dash streaks, dust, arrows, hit bursts
scripts/map_screen.gd  the map overlay
scripts/intro.gd       the opening cutscene (six panels)
scripts/main_menu.gd   title screen
tests_level.gd         headless reachability audit
```

## Story sources

Mahabharata, Adi Parva 1.123 (Drona refuses him, the clay image, the dog with
seven arrows, the thumb), Sabha Parva 2.49 (king at the Rajasuya), Udyoga Parva
5.47 (killed by Krishna), Drona Parva 7.155-156 (Krishna explains why).
Later life: Harivamsha.

## Credits

Ink art: drawn in code. Sounds and music: Brackeys platformer pack (CC0).
