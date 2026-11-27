# GOD OF LEGACY — REBORN

A new, mobile-first 3D combo action RPG. It is a separate project from the game at the repository root (nothing of
the old Phaser / three.js game is used by it), developed on the `reborn` branch.

- **Engine:** Godot 4.7.2, GDScript, Compatibility renderer (WebGL 2 on the web — the only renderer Godot's web export
  runs). Native Android and iOS exports are possible later from the same project.
- **Web build:** single-threaded (no SharedArrayBuffer, so no cross-origin-isolation headers are needed): it runs
  from plain static hosting and on mobile Safari.
- **Play:** https://davidcohen2804-code.github.io/god-of-legacy/reborn/ (`?qa=1` exposes the state for tests).
- **Upright or sideways (M4.3-P):** the game plays as the phone is held and re-lays itself when it is turned, mid-fight
  too — nothing reloads or resets (the layout reference turns: 1280 × 720 sideways, 720 × 1280 upright). Upright has
  its own controls, HUD row, camera framings and menu layouts (GPT's decisions); sideways is A2's, unchanged.
- **Device test (M4.1):** https://davidcohen2804-code.github.io/god-of-legacy/reborn/?device=1 — straight into the
  training arena with frame times on screen (FPS, this frame, the last 10 s's p50 / p95); TEST opens a panel (the game
  paused): the Low / Medium / High presets, RESTART ENCOUNTER, BENCHMARK (the same scripted encounter at each preset,
  60 s measured each — a preset that cannot get them in 180 s of active time is cut short and marked INCOMPLETE —
  TIMEOUT), FULLSCREEN where the browser allows it, and a report to photograph (it scrolls inside the panel) — per
  preset the average FPS, p50, p95, p99, worst, shares over 33 and 50 ms and the severe stalls (frames over 1 s while
  the game ran and showed — measured with the rest and counted), the device, the GPU, the build, and JavaScript errors,
  engine errors and WebGL context losses counted apart. Nothing leaves the device.

## Build, test, deploy

Every push to `reborn` that touches `reborn/` runs `.github/workflows/reborn-pages.yml`:

1. downloads the official Godot 4.7.2 editor and web templates (cached),
2. imports the project and runs `tests/run_tests.gd` headless (every script and scene must load; unit tests),
3. exports the Web preset,
4. records the combat demo (Godot's Movie Maker at a fixed 30 fps under Xvfb) → `qa/m3_combat_demo.mp4`, with contact
   sheets of the whole clip and of the three-strike chain (`qa/m3_chain_frames.jpg`, slow motion
   `qa/m3_chain_slow_frames.jpg`),
5. runs `qa/smoke.mjs` in Playwright's Docker image — the real touch interface in Chromium as an Android phone and in
   WebKit as an iPhone (both landscape), the keyboard in Chromium at 1280×720 — and saves screenshots and
   `results.json`,
6. publishes the build (with `qa/`) into `gh-pages/reborn/`.

Testing limits: CI renders in software (no GPU), so its frame rates are not phone frame rates; WebKit on Linux is
close to Safari but is not iOS Safari; no physical phone is in the loop.

## Architecture

| Part | Where | Notes |
|---|---|---|
| Game state | `scripts/game/game.gd` (autoload `Game`) | screen flow, chosen character, settings; the graphics presets (M4.1: Low 50 % 3D, no moon shadows · Medium 75 %, one split, 2048 map · High 100 %, two splits, 4096 — the HUD always at full resolution; Medium by default on touch screens, High otherwise); the device test's frame times and benchmark |
| Device test | `scripts/ui/device_panel.gd`, `scripts/qa/frame_stats.gd`, `device_probe.gd`, `device_logger.gd` | `?device=1`: the overlay, the panel and its report; actual rendered-frame intervals per preset, 2 s warm-ups and paused / hidden / loading time left out, severe stalls measured and counted; the benchmark's 180 s watchdog; the page's errors and context losses; the engine's errors through `OS.add_logger`; M4.3-P: both orientations in one panel (its rows wrap upright); four checks — A touch, B two fingers 150 ms, C safe area, D layout — and PASS — 4/4 CHECKS |
| Character data | `data/characters.json`, `scripts/game/roster.gd` | data-driven roster; locking decided here |
| User interface | `scenes/menu/*`, `scripts/ui/*` | theme, backdrop, settings; no game rules inside; M4.3-P upright: the main menu's logo fits, character select two cards a row with ENTER ARENA wide at the bottom, settings one scrolling column |
| QA bridge | `scripts/qa/qa_bridge.gd` (autoload `QA`) | `window.__gol` with `?qa=1` only |
| Input system | `scripts/input/player_input.gd` | touch, keyboard, gamepad → intents; 0.12 s buffer; sprint after 0.25 s at the stick's rim |
| Touch controls | `scripts/ui/touch_controls.gd`, `assets/ui/hud/*.svg` | GPT's 1280×720 layout, safe area, ≥ 44 CSS px hit targets, multi-touch by id; M4.2-A2 (GPT's v2.3): icons in their discs (rasterized from the SVGs at each screen's own pixel size), each short word under its disc at ≥ 10 CSS px, the conditional buttons as violet capsules as wide as their word; the earlier words-only look switchable in QA; M4.3-P upright: GPT's centres and sizes in CSS px from the safe right/bottom edges, words inside the circles, the conditional row over the middle column (its chip informs only); a turn lets go of held touches |
| Player controller | `scripts/player/player_controller.gd` | camera-relative movement; jump, dodge and attack presses from the buffer, each tick before the body moves |
| Body | `scripts/combat/fighter.gd` | walk / run / sprint, jump, dodge (ground only, 120 ms defensive window), gravity, facing; held by a strike (`action_lock`) or hit-stop (`frozen`) |
| Character look and moves | `scripts/characters/character_visual.gd`, `automaton_visual.gd` | the Samurai, his katana on `hand_r`, the moves; the automaton dressed from its measurements (lacquered wood, bronze, stone, a practice sword) |
| Camera controller | `scripts/camera/camera_rig.gd`, `occlusion_fader.gd` | exploration / combat / combo, damped, drag; placed at once in its starting framing when the arena is built (M4.1: the first frame is the game view). Combat framing B (M4.2-A2, GPT's v2.2: 6.6 m, 42°, 32°) with a small shoulder offset, the aim rising and the pitch flattening for a target in the air, and a limited turn when the target's body stays on a right-hand button or its word (GPT's v2.4); exploration B (7.35 m, 35°, 50°); the combat framing taken within 9 m, let go beyond 10.5 m when he is not attacking. Foreground columns and the arch fade to 25 % while they would hide the fight, and the camera keeps its distance: only its own small volume keeps out of the stone, sliding round a column's rim, never a jump (GPT's v2.4). A and C, exploration A and the earlier column pull-in stay switchable in QA; M4.3-P upright: exploring 55°/8.8 m, fighting 52° from 8.2 m (+0.36 m per m beyond 5.5, ≤ 10 m; guard ≤ 0.4 m, ≤ 10.4 m: feet 20 px over the controls, target's head 24 px under the HUD), pitches kept, aims calibrated (head ~20 %, feet ~53 %), no assist |
| Arena | `scenes/arena/arena.gd`, `scripts/world/*`, `scripts/combat/target_selector.gd` | the Fallen Moon Courtyard; the current target by GPT's rule (the combo's target, else the one he fights, else the nearest within 9 m — 0.4 s before a change between equals; the bar clears once it is defeated); the training dummy (only with ?qa=1 since M4.2-A2 — 150 HP, a fixed diagnostic target: sways, falls and stands up); the Training Automaton (M4: 150 HP, a humanoid target — flinches, pushes, the chain's capture with diminishing returns, pulls stopped by solid things, launches on an exact arc, the juggle cap, knockdown and getting up; `data/targets.json` says what each target resists; from Stage C a scripted sparring partner — its telegraphed sweep from `data/abilities/automaton.json`, an amber arc on the floor where the cut will pass) |
| HUD | `scripts/ui/combat_hud.gd` | player health, target health with a damage chip, a prompt line; developer notes only with `?qa=1`; M4.3-P upright: one row — MENU 64 × 40, health 100, the target's name over its 184 bar, 10 px margins and gaps under the safe top |
| Combat demo | `scripts/qa/demo_driver.gd` (`-- --demo`) | scripted touches, recorded in CI with Godot's Movie Maker |
| Combat state machine | `scripts/combat/melee_state.gd`, `attack_data.gd` | pure logic on the physics tick — every action from data (`data/abilities/samurai.json`): startup / active / recovery, hit-stop, the three-strike chain (only confirmed hits advance it; M4.1's primary target — set by Basic 1, required of Basic 2 and 3, bystanders struck on the way change nothing, a strike on others alone restarts the chain), other actions (Heavy) from free and off cooldown, timed action events, cancel and interrupt rules |
| Enemy blows, evasion | `scripts/combat/hit_resolver.gd`, `combat_controller.gd` | an enemy's blade swept against the Samurai along his movement through the same tick: hit, avoided (a roll's window) or evaded (GPT's v1.4 rule B: the blade crossing his Shadow Origin inside Shadow Step's 120 ms window — `attack_evaded`, which opens Shadow Counter; a step blocked at once by a wall protects nothing, GPT's v1.5) |
| Hit detection, targeting | `scripts/combat/sword_sweep.gd`, `combat_controller.gd` | the blade's own path through each active window (baked from its move by `tools/bake_blades.mjs` into `data/abilities/samurai_blades.json`, checked against Godot's pose by a test) swept between ticks against each target's capsule — no tunnelling, once per target per action; target assist (3.6 m, ±60°); drives body, moves, trail and camera from the state machine |
| Blade trail | `scripts/combat/blade_trail.gd` | the swing's ribbon; shows, never decides |
| Combat sound, hit effects | `scripts/audio/combat_sfx.gd`, `scripts/vfx/hit_vfx.gd` | listen to the combat controller's signals (swing on the active window, impact and sparks on a hit, dust on the finisher) |
| Legacy Chain graph, ability definitions | `scripts/combat/legacy_chain.gd`, `data/abilities/` (M4) | data-driven combo graph: captured → Chain Pull, launched → Aerial Pursuit, evaded → Shadow Counter, sequence (Basic 1 → 2 → 3 confirmed on the chain's primary target, each within 900 ms: `scripts/combat/strike_sequence.gd`) → Explosive Seal, detonated (the Seal's mark bursting 650 ms after it was planted, on a target that survives) → Phantom Execution |
| Explosive Seal, Phantom Execution (M4 Stage D) | `scripts/combat/combat_controller.gd`, `scripts/vfx/seal_visual.gd`, `execution_visual.gd` | the mark planted at the Seal's 120 ms only on a target alive, within 2.2 m, in clear line and sealable (a press that could not succeed is refused, its opportunity kept); its fuse on the target's own time; the glyph, its three pulses and its compact burst; the Execution's dash afterimages, its 2° push-in and its cleave's streak |
| Animation controller, VFX | `scripts/animation/`, `scripts/vfx/` | read combat state, never decide it |
| Enemy AI | `scripts/ai/` (M5) | training enemy, boss |

Assets and their sources: `PROVENANCE.md`.
