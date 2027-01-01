# VIA ROMA — Steel of the Legions

Native Godot 4 rebuild of the VIA ROMA arcade beat-'em-up. The game uses `CharacterBody2D` and `move_and_slide()` for acceleration, floor collision, jumping, fighter separation, destructible obstacles, and wave barriers.

This branch also retains the expanded standalone HTML/JavaScript version from the Conan rework. The two implementations are separate: Godot does not use `VIA-ROMA.html`, and the legacy browser game does not use the Godot scripts or Web export.

## Included

- Three playable fighters and thirteen enemy types
- Nine stages across three campaigns with branching unlocks
- Light, heavy, kick, jump, parry, dash, Fury, special, and execution combat
- Enemy windups, recovery, shields, stagger, and difficulty-scaled AI
- Destructible props, weapon and health pickups, combos, score, and hi-score
- Lives, three campaign continues, score attack, stage select, and campaign map
- Equipment with persistent bonuses
- Prologue, campaign stories, pause, options, controls, inventory, and victory screens
- Keyboard and Xbox controller input
- Procedural sound effects and generative music
- Painted backgrounds and sprites, plus an articulated painted-puppet rig for every character: each fighter's painted picture rides over procedurally re-colored puppet legs with foot planting, gait blending, acceleration lean, landing crouch, and keyframed attack swings (Valeria additionally uses a fully hand-built rig with articulated arms and weapons)

## Run

Use Godot 4.8 stable or a compatible Godot 4.x release:

```bash
godot --path .
```

## Test

```bash
godot --headless --fixed-fps 60 --path . --script res://tests/test_runner.gd
```

The integration suite exercises real physics frames and input actions, combat, enemy AI, wave barriers, props, equipment, persistence, continues, controller mappings, menu focus, painted-puppet joint articulation, and a complete campaign route to `ROMA VICTRIX`.

## Web export

Install Godot's Web export templates, then run:

```bash
godot --headless --path . --export-release Web web/index.html
python3 -m http.server 8060 --bind 127.0.0.1 --directory web
```

Open `http://127.0.0.1:8060/` only on the local machine. The preset disables thread support, so the build does not require cross-origin isolation headers. A generated Web build is included in `web/` for direct play; regenerate it after changing the source.

## Legacy HTML preview

Open `VIA-ROMA.html` directly for the standalone HTML/JavaScript version. The root `index.html` redirects to that file for GitHub Pages, while the native Godot Web export remains available separately at `web/index.html`. After changing files under `art/`, run `python3 tools/embed_art.py` to refresh the legacy game's embedded sprite manifest; this does not update the Godot Web export.

## Controls

| Action | Keyboard | Xbox controller |
| --- | --- | --- |
| Move | A/D or arrows | Left stick or D-pad |
| Depth | W/S or arrows | Left stick or D-pad |
| Light attack | J | X |
| Heavy attack | K | Y |
| Kick and stagger | L | B |
| Jump | Space | A |
| Parry | Shift | LB |
| Dash | E | RB |
| Berserker Fury | I | LT |
| Execute staggered enemy | U | RT |
| Fury special | J + Space | X + A |
| Pause/back | Escape | Start/B |
| Mute | M | — |
| Confirm | Enter/Space | A |

## Save data

Equipment, display/audio options, hi-score, and cleared-stage progress are stored as JSON in `user://viaroma_godot.save`. On Web, Godot maps this to browser-backed persistent storage. Tests use a separate `user://viaroma_test.save` file and remove it afterward.

## Assets

The painted artwork is reused from the existing VIA ROMA project. `tools/build_puppet_rigs.py` generates the per-character puppet rigs under `art/puppets/` (slicing each painted picture at the hip, re-coloring the shared puppet legs to the character's palette, and measuring the rig geometry); rerun it after changing any `art/<kind>/idle.png`. Rest pose previews are written to `docs/previews/`. Cinzel is distributed under the SIL Open Font License; see `assets/fonts/OFL.txt`. Audio is synthesized at runtime and requires no external sound files.

Native Godot 4 development with generative AI tools. Movement implementation references the Godot `CharacterBody2D` documentation.
