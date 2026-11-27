class_name DemoDriver
extends Node
## The review recordings: run with `-- --demo`, the game goes straight to the arena and this node plays a fixed script
## of touches through the engine's own input — the same path a finger takes — so the on-screen controls show the thumb
## on the stick and the taps. M4 Stage D (SCRIPT_D, the default — GPT's v1.5 / v1.6): Explosive Execution at real
## speed — Basic 1 → 2 → 3 on the Training Automaton, SEAL as it shows, the mark and its detonation, EXECUTE as it
## shows — then a missed strike (Basic 3 at empty air: no SEAL), a SEAL left to expire, an EXECUTE refused from 4 m (a
## clearly captioned test command moves the automaton away) that then expires, an Execution whose target is moved out
## of its path (captioned the same way) and misses; and the branch again at half speed. Between examples he steps back
## and the automaton is put back on its mark with its health restored (the next example starts the same way).
## The integrated M4 review (SCRIPT_M4, `-- --demo --demo-m4`): the three Legacy Chain branches one after another at
## real speed against the same Training Automaton, nothing reset between them — Phantom Control (CHAIN → PULL → RISE →
## PURSUE), Defensive Counterplay (its sweep, STEP through it, COUNTER) and Explosive Execution (Basic 1 → 2 → 3 → SEAL
## → its detonation → EXECUTE, which defeats it: 150 − 44 − 14 − 40 − 24 leaves 28).
## M4 Stage C (SCRIPT_C, `-- --demo --demo-c`): defensive counterplay. The Samurai walks up to the
## Training Automaton (its sparring script off: the script starts each of its attacks, so every example begins the
## same way) and, at real speed: its telegraphed sweep (the raised, kindling sword and the amber arc), Shadow Step
## timed into the cut — the blade passes through his fading shadow — COUNTER appearing and pressed, the counter's dash
## and cut landing; then three failed evasions: too late (struck in the step's startup), a plain roll (no shadow — no
## COUNTER), too early (his shadow has faded before the blade comes); and the success once more at half speed. Presses
## timed against the sweep are made when its attack has run a set time, a frame or two of input latency included, as a
## practised thumb would. Captions in the HUD's prompt line name each part. Recorded with Godot's Movie Maker
## (--write-movie, fixed frame rate), so the clip is smooth however slowly the machine renders; the script runs in game
## time. It quits when the script ends — or, looped (the device test's benchmark, GPT's v1.7: the same encounter at each
## graphics preset), starts it again, the automaton back on its mark once it has risen. Its touches go through the
## window's own coordinates (the canvas's stretched to the screen), so they land on the buttons on any screen.

## [time (s), action, args...]. "go": the thumb steers the stick toward a point of the courtyard (x, z) at a push
## (0..1; 1 = the rim, which sprints after 0.25 s) until he is there; "approach": he walks at a push toward the
## automaton until he stands `d` m from it; "point": a light push toward a direction of the courtyard (x, z) for a
## moment, so he turns to face it; "stick": a fixed push (x right, y up); "stick_up": the thumb lifts; "tap": a button;
## "tap_shown": a button tapped `delay` s after it appears (within 2 s); "tap_on_attack": a button tapped when the
## automaton's attack has run `at` s; "stick_on_attack": the stick pushed so then; "attack": the automaton attacks (as
## soon as it can, within 2 s); "spar": its
## sparring script on or off; "drag": a second finger turns the camera; "caption": a line in the HUD for some seconds;
## "slowmo": the game's speed. The Samurai starts 7 m south of the dummy looking north; the automaton stands north-west
## of the dummy, at (-3.5, -2.5).
const SCRIPT_C := [
	[0.2, "spar", false],
	[0.4, "caption", "Shadow Counter: evade the automaton's telegraphed sweep, then answer it", 3.0],
	[0.5, "go", Vector2(-3.5, 1.4), 0.85], # run up to it (the stick lets go 0.8 m short of the point)
	[2.2, "approach", 1.75, 0.35], # walk in to 1.75 m from it, facing it
	[3.7, "caption", "Its telegraph: the sword raised and kindling amber, an amber arc where the cut will pass", 2.0],
	[3.7, "attack"],
	[3.7, "tap_on_attack", "skill2", 0.43], # Shadow Step, timed into the cut (idle stick: backward)
	[4.35, "caption", "SHADOW STEP — the blade passes through his fading shadow: COUNTER", 1.5],
	[4.35, "tap_shown", "cond1", 0.15],
	[4.95, "caption", "SHADOW COUNTER — he dashes back at it; the cut must connect (14)", 1.8],
	# (STEP's cooldown is 5 s: each example that uses it comes at least 5 s after the last)
	[9.2, "caption", "Failed evasion 1 — too late: struck in the step's startup", 2.2],
	[9.3, "attack"],
	[9.3, "tap_on_attack", "skill2", 0.53],
	[12.3, "caption", "Failed evasion 2 — a plain roll: no shadow, no COUNTER", 2.2],
	[12.4, "attack"],
	[12.4, "stick_on_attack", Vector2(0.45, 0), 0.48], # the thumb leans right (east, along the cut's sweep)...
	[12.4, "tap_on_attack", "dodge", 0.54], # ...and DODGE rolls that way as the blade comes
	[12.4, "stick_on_attack", Vector2.ZERO, 0.75], # (the thumb lifts)
	[13.6, "approach", 1.75, 0.6], # back to it at a run
	[15.4, "caption", "Failed evasion 3 — too early: his shadow fades before the blade arrives", 2.2],
	[15.5, "attack"],
	[15.5, "tap_on_attack", "skill2", 0.25],
	[16.8, "approach", 1.75, 0.6],
	[20.1, "caption", "The evasion and the counter again, at half speed", 2.4],
	[20.3, "slowmo", 0.5],
	[20.6, "attack"],
	[20.6, "tap_on_attack", "skill2", 0.43],
	[21.1, "tap_shown", "cond1", 0.15],
	[22.6, "slowmo", 1.0],
	[24.2, "end"],
]

## Stage D's actions besides: "mash": Attack tapped as a quick thumb would — a strike's tap taken at once, the next
## tapped while the strike cuts (held for it by the chain), never one too many — until `n` strikes have started;
## "after_mash": a step `delay` s after the mash's last strike has ended; "when_cond": a step once an opportunity for
## `ability` has been on a button `delay` s (within 6 s); "when_action": a step once his action `id` has run `at` s
## (within 6 s); "reset": the automaton back on its mark facing him, its health restored; "auto_away": the automaton
## placed `d` m from him, where it stands relative to him (a test command, captioned as such); "auto_side": it moved
## `d` m sideways, across his line to it (likewise).
const SCRIPT_D := [
	[0.2, "spar", false],
	[0.4, "caption", "Explosive Execution: 3 confirmed strikes → SEAL → detonation → EXECUTE", 3.0],
	[0.5, "go", Vector2(-3.5, 1.4), 0.85], # run up to it (the stick lets go 0.8 m short of the point)
	[2.2, "approach", 1.75, 0.35], # walk in to 1.75 m from it, facing it
	[3.6, "when_cond", "explosive_seal", 0.0, [0.0, "caption", "BASIC 1 → 2 → 3, each confirmed on it: EXPLOSIVE SEAL", 1.2]],
	[3.6, "when_cond", "explosive_seal", 0.1, [0.0, "tap", "cond1"]],
	[3.6, "when_action", "explosive_seal", 0.12, [0.0, "caption", "The mark is planted — it bursts 650 ms later (24)", 1.3]],
	[3.6, "when_cond", "phantom_execution", 0.0, [0.0, "caption", "PHANTOM EXECUTION — the dash, the cleave (45), the low finishing stance", 2.6]],
	[3.6, "when_cond", "phantom_execution", 0.3, [0.0, "tap", "cond1"]],
	[3.6, "mash", 3],
	[7.6, "go", Vector2(-3.5, 1.2), 0.85], # he steps back...
	[7.6, "caption", "A missed strike: Basic 3 swings at empty air — not confirmed, so no SEAL", 3.0],
	[8.8, "reset"], # ...and the automaton is back on its mark, its health restored
	[8.9, "approach", 1.75, 0.6],
	[10.2, "mash", 2],
	[10.2, "after_mash", 0.0, [0.0, "stick", Vector2(0, -0.7)]], # the thumb pulls back, away from it...
	[10.2, "after_mash", 0.1, [0.0, "tap", "attack"]], # ...and Basic 3 cuts that way
	[10.2, "after_mash", 0.45, [0.0, "stick_up"]],
	[12.6, "go", Vector2(-3.5, 1.2), 0.85],
	[12.6, "caption", "SEAL left unused: after 1.2 s it is gone — no mark, nothing follows", 3.2],
	[13.8, "reset"],
	[13.9, "approach", 1.75, 0.6],
	[15.2, "mash", 3],
	[18.0, "go", Vector2(-3.5, 1.2), 0.85],
	[18.0, "caption", "Test command: moved 4 m away — EXECUTE is refused, then it expires", 3.8],
	[19.2, "reset"],
	[19.3, "approach", 1.75, 0.6],
	[20.6, "when_cond", "explosive_seal", 0.1, [0.0, "tap", "cond1"]],
	[20.6, "when_cond", "phantom_execution", 0.05, [0.0, "auto_away", 4.0]],
	[20.6, "when_cond", "phantom_execution", 0.3, [0.0, "tap", "cond1"]],
	[20.6, "mash", 3],
	[24.4, "go", Vector2(-3.5, 1.2), 0.85],
	[24.4, "caption", "Test command: moved out of the cleave's path — the Execution misses", 3.8],
	[25.6, "reset"],
	[25.7, "approach", 1.75, 0.6],
	[27.0, "when_cond", "explosive_seal", 0.1, [0.0, "tap", "cond1"]],
	[27.0, "when_cond", "phantom_execution", 0.3, [0.0, "tap", "cond1"]],
	[27.0, "when_action", "phantom_execution", 0.08, [0.0, "auto_side", 2.6]],
	[27.0, "mash", 3],
	[30.8, "go", Vector2(-3.5, 1.2), 0.85],
	[30.8, "caption", "The whole branch again, at half speed", 2.4],
	[32.0, "reset"],
	[32.1, "approach", 1.75, 0.6],
	[33.4, "slowmo", 0.5],
	[33.4, "when_cond", "explosive_seal", 0.1, [0.0, "tap", "cond1"]],
	[33.4, "when_cond", "phantom_execution", 0.3, [0.0, "tap", "cond1"]],
	[33.4, "mash", 3],
	[36.6, "slowmo", 1.0],
	[38.0, "end"],
]

const SCRIPT_M4 := [
	[0.2, "spar", false],
	[0.4, "caption", "M4 — three Legacy Chain branches, each opened by a confirmed event", 3.2],
	[0.5, "go", Vector2(-10.4, 0.6), 0.85], # run west, past the dummy
	[3.2, "go", Vector2(-9.4, -0.9), 0.3], # walk to his place
	[4.2, "point", Vector2(1.0, -0.3), 0.25], # face the automaton, about 6 m away
	[4.8, "caption", "1 · PHANTOM CONTROL — chain → pull → rising slash → aerial pursuit", 3.6],
	[4.9, "tap", "skill1"],
	[5.3, "tap_shown", "cond1", 0.25], # PULL
	[6.5, "tap", "skill3"],
	[6.6, "tap_shown", "cond1", 0.1], # PURSUE (it waits for Rising Slash's 50 %)
	[9.6, "caption", "2 · DEFENSIVE COUNTERPLAY — its sweep → Shadow Step → Shadow Counter", 3.6],
	[9.6, "approach", 1.75, 0.35],
	[11.2, "attack"],
	[11.2, "tap_on_attack", "skill2", 0.43],
	[11.8, "tap_shown", "cond1", 0.15], # COUNTER
	[13.6, "caption", "3 · EXPLOSIVE EXECUTION — 3 strikes → SEAL → detonation → EXECUTE", 3.6],
	[13.6, "approach", 1.75, 0.35],
	[15.0, "when_cond", "explosive_seal", 0.1, [0.0, "tap", "cond1"]],
	[15.0, "when_cond", "phantom_execution", 0.3, [0.0, "tap", "cond1"]],
	[15.0, "mash", 3],
	[20.0, "end"],
]

## M4.2 — how it plays (`-- --demo --demo-feel`, recorded at the Android phone's shape): free movement at real speed —
## walking, running and sprinting at the stick's rim, a second finger turning the camera, a jump, a roll, a Shadow Step
## in open space, the three strikes on the air and Heavy — then (A2) a walk past the automaton 3.5 m to its left, the
## camera behind him, stopping with it beside him: it comes down into the right-hand buttons and the camera's assist
## turns it clear; then the integrated review's three branches (SCRIPT_M4).
const FEEL_PRELUDE := [
	[0.2, "spar", false],
	[0.3, "caption", "How it plays at real speed — the white rings are the thumbs on the stick and on the buttons", 3.2],
	[0.5, "go", Vector2(-5.0, 8.5), 0.45], # a walk to the west
	[3.6, "go", Vector2(5.5, 8.5), 1.0], # a run east, sprinting once the thumb has held the rim 0.25 s
	[6.0, "drag", Vector2(300, 0), 0.9], # a second finger turns the camera
	[7.2, "tap", "jump"],
	[8.3, "tap", "dodge"],
	[9.4, "tap", "skill2"], # Shadow Step in open space (its cooldown is over before the review's)
	[10.5, "caption", "Basic 1 → 2 → 3 on the air, then HEAVY", 2.2],
	[10.6, "mash", 3],
	[12.6, "tap", "heavy"],
	[14.0, "go", Vector2(-7.0, 4.5), 0.85], # 7 m south of the automaton, 3.5 m to its west
	[16.8, "point", Vector2(0.0, -1.0), 0.3], # facing north
	[17.2, "behind"], # (the camera behind him — a cut)
	[17.4, "caption", "Walking past the automaton: it comes into the buttons — the camera turns a little to keep it clear", 4.4],
	[17.4, "stick", Vector2(0.0, 0.42)], # a walk north, until it is beside him
	[20.6, "stick_up"],
	[22.2, "go", Vector2(0.0, 7.0), 0.85], # back to where the review starts
]
const FEEL_REVIEW_AT := 26.0 ## s: SCRIPT_M4 starts here, after the prelude

## M4.2-A2 — the exploration framing (`-- --demo --demo-explore`, the phone's shape): a walk in to the automaton from
## 15 m with exploration A (as before), then the same with exploration B (GPT's v2.2 proposal) — each crossing the
## 9 m at which the combat framing takes over.
const SCRIPT_EXPLORE := [
	[0.2, "spar", false],
	[0.2, "expvar", "A"],
	[0.3, "caption", "Exploration A (as before: 8 m, 36°, 55°) — a walk in; the combat framing takes over at 9 m", 4.0],
	[0.4, "go", Vector2(4.0, 10.5), 0.85],
	[3.6, "point", Vector2(-0.5, -0.866), 0.3],
	[4.0, "behind"],
	[4.2, "approach", 3.0, 0.4],
	[11.5, "caption", "Exploration B (proposal: 7.35 m, 35°, 50°) — the same walk in", 4.0],
	[11.5, "expvar", "B"],
	[11.6, "go", Vector2(4.0, 10.5), 0.85],
	[14.8, "point", Vector2(-0.5, -0.866), 0.3],
	[15.2, "behind"],
	[15.4, "approach", 3.0, 0.4],
	[23.0, "end"],
]

## M4.2-A2 — the fading as the camera moves (`-- --demo --demo-columns`, the phone's shape): the two fighters beside the
## east column (A1's column shot: the Samurai 2.2 m inside the ring and 1.3 m to the column's side, facing the middle,
## the automaton 2.5 m further in), so the camera behind him sweeps the column and its neighbours across the fight as a
## second finger turns it one way, then slowly the other, then back — first with the fading off, then the same move
## with it on. At the end the log lists each column's fading and return (when) and the shortest time it held
## either way (a flicker shows as a very short one).
const SCRIPT_COLUMNS := [
	[0.2, "spar", false],
	[0.2, "fade", false],
	[0.2, "place", Vector2(8.19, 4.8), -112.5, Vector2(5.88, 3.84)],
	[0.3, "caption", "The camera passing the columns — the fading OFF", 3.0],
	[1.0, "drag", Vector2(-130, 0), 1.4],
	[2.8, "drag", Vector2(260, 0), 4.6],
	[7.8, "drag", Vector2(-130, 0), 1.2],
	[9.6, "fade", true],
	[9.6, "place", Vector2(8.19, 4.8), -112.5, Vector2(5.88, 3.84)],
	[9.7, "caption", "The same move — the fading ON (25 %)", 3.0],
	[10.4, "drag", Vector2(-130, 0), 1.4],
	[12.2, "drag", Vector2(260, 0), 4.6],
	[17.2, "drag", Vector2(-130, 0), 1.2],
	[19.0, "end"],
]

## M4.2-A2's close (GPT's v2.4), each recorded at both phones' shapes — the column pass again (`-- --demo
## --demo-columns-on`): the same move, the fading on, with the camera's new rule (the column fades and the camera keeps
## its distance); then a drag that takes the camera's own place through the north-east column (a standing one, its
## capital included): it goes round the stone. For each part the log gives the camera's distance to him, its largest
## move in one frame and how far it stood off its place at most (out of the stone).
const SCRIPT_COLUMNS_ON := [
	[0.2, "spar", false],
	[0.2, "fade", true],
	[0.2, "place", Vector2(8.19, 4.8), -112.5, Vector2(5.88, 3.84)],
	[0.3, "caption", "The camera passing the columns, the fading on — the column fades, the camera keeps its distance", 3.4],
	[1.0, "drag", Vector2(-130, 0), 1.4],
	[2.8, "drag", Vector2(260, 0), 4.6],
	[7.8, "drag", Vector2(-130, 0), 1.2],
	[9.6, "place", Vector2(6.17, 2.27), -87.5, Vector2(3.67, 2.38)], # (the camera 25° short of the column, 5.6 m out)
	[9.7, "caption", "A turn that takes the camera's own place through a column: it goes round the stone", 4.0],
	[10.6, "drag", Vector2(130, 0), 2.3],
	[13.4, "drag", Vector2(-130, 0), 2.3],
	[16.4, "end"],
]

## Two thumbs at real speed (`-- --demo --demo-accept`): from 13 m in exploration B a walk in to the automaton — the
## combat framing takes over at 9 m — then Phantom Control (CHAIN → PULL → Rising Slash → PURSUE, the aerial pursuit),
## then a walk back out: the combat framing holds to 10.5 m, then exploration B returns. The log gives each change of
## framing and how far from the automaton he stood then.
const SCRIPT_ACCEPT := [
	[0.2, "spar", false],
	[0.2, "place", Vector2(2.0, 9.3), -155.0, Vector2(-3.5, -2.5)], # 13 m from it, facing it
	[0.3, "caption", "Exploration B — a walk in; the combat framing takes over at 9 m", 3.4],
	[0.6, "approach", 6.0, 0.4], # walk in to 6 m from it
	[5.6, "caption", "PHANTOM CONTROL — chain → pull → rising slash → aerial pursuit", 3.6],
	[5.7, "tap", "skill1"],
	[6.1, "tap_shown", "cond1", 0.25], # PULL
	[7.3, "tap", "skill3"],
	[7.4, "tap_shown", "cond1", 0.1], # PURSUE (it waits for Rising Slash's 50 %)
	[11.4, "caption", "A walk back out: the combat framing holds to 10.5 m, then exploration B returns", 4.4],
	[11.4, "go", Vector2(2.0, 9.3), 0.45], # back where he started
	[19.0, "end"],
]

## M4.2-A2's close (GPT's v2.5), recorded at both phones' shapes (`-- --demo --demo-range`): the distance between them
## changing continuously — a walk in from 12 m (exploration B, the combat framing from 9 m, the camera drawing in as
## they close, to B's 6.6 m from 5.5 m apart), Rising Slash and the aerial pursuit, then a walk out past 10.5 m (the
## camera drawing back, then exploration B) and back in to 5 m. The log: each change of framing and how far apart they
## stood; through the whole clip, the camera's distance, the least room under his feet, the least between the target and
## its bar while the bar shows, the largest move of the camera and of its distance in one frame, the guard's and the
## airborne pull back's most.
const SCRIPT_RANGE := [
	[0.2, "spar", false],
	[0.2, "place", Vector2(2.0, 8.5), -153.4, Vector2(-3.5, -2.5)], # 12.3 m from it, facing it
	[0.3, "caption", "A walk in from 12 m: exploration B, then the combat framing from 9 m, drawing in as they close", 4.0],
	[0.6, "approach", 2.0, 0.4],
	[7.6, "caption", "Rising Slash, then the aerial pursuit", 2.6],
	[7.7, "tap", "skill3"],
	[7.8, "tap_shown", "cond1", 0.1], # PURSUE (it waits for Rising Slash's 50 %)
	[11.0, "caption", "A walk out past 10.5 m: the camera draws back, then exploration B; and back in", 4.0],
	[11.0, "go", Vector2(3.0, 10.5), 0.4], # away from it, to about 14 m
	[19.6, "approach", 5.0, 0.4], # back in to 5 m
	[26.5, "end"],
]

## M4.3-P (GPT's closing tests), recorded upright (`-- --demo --demo-away`): out past the release and back in, at a jog
## (5.2 m/s) and at a sprint (7.8 m/s) — the walk is SCRIPT_RANGE's; the same log as SCRIPT_RANGE.
const SCRIPT_AWAY := [
	[0.2, "spar", false],
	[0.2, "place", Vector2(-1.0, 2.5), -153.4, Vector2(-3.5, -2.5)], # 5.6 m from it, facing it
	[0.3, "caption", "Out past 10.5 m and back in at a jog (5.2 m/s), then at a sprint (7.8 m/s)", 4.0],
	[0.8, "go", Vector2(3.0, 10.5), 0.6], # away at a jog, to about 14 m
	[5.0, "approach", 5.0, 0.6], # back in at a jog
	[9.0, "go", Vector2(3.0, 10.5), 1.0], # away at a sprint
	[13.0, "approach", 5.0, 1.0], # back in at a sprint
	[17.0, "end"],
]

var touch: TouchControls
var combat: CombatController
var player: Fighter
var rig: CameraRig
var automaton: TrainingAutomaton
var caption: Callable
var fader: OcclusionFader ## (the columns' script: their fading's timeline)
var hud: CombatHud ## (SCRIPT_RANGE's log: whether the target's bar is on the screen)
var _cam_log := {} ## (the column pass) the camera's distance to him, least and most; its largest move in a frame; its
## most moved out of the stone — from the moment the move begins
var _cam_last := Vector3.INF
var _placed_t := -1.0 ## when "place" last moved him (the camera log skips the cut)
var _mode_seen := -1 ## (the acceptance clip) the framing last logged
var _range_log := {} ## (SCRIPT_RANGE) the camera's distance, least and most; the least room under his feet and between
## the target and its bar (CSS px); the frames his feet were off the screen or the target on its bar; the largest move
## of the camera and of its distance in one frame
var _dist_last := -1.0
var _trace_ring: Array[String] = [] ## (SCRIPT_RANGE, upright: the frames around a framing change or a tight margin)
var _trace_after := 0
var _trace_mode := -1
var _trace_tight := 0
var _trace_held := 0
var _trace_p := Vector3.INF
var _fades := {} ## column group → [fading now, times faded, times back, s since its last change, shortest hold]
var _fade_log: Array[String] = []
var _t := 0.0
var _i := 0
var _stick_down := false
var _drag := {} ## the camera finger: from, to, start, length
var _goal := Vector3.INF
var _push := 0.0
var _point_left := 0.0 ## the light push toward a direction: time left
var _point_dir := Vector3.ZERO
var _wait := {} ## a button to tap once it shows: key, delay, since (when it appeared), limit
var _on_attack: Array[Dictionary] = [] ## taps (key) or stick pushes (stick) at a moment of the automaton's attack: at
var _attack_left := 0.0 ## an "attack" still trying (s)
var _approach := {} ## walking in to the automaton: d, push
var _script: Array = SCRIPT_D
var _mash := {} ## n, from (strikes then), next (s to the next tap allowed)
var _after: Array = [] ## the mash's after-steps: [delay, step]
var _deferred: Array = [] ## [time, step]
var _watch: Array[Dictionary] = [] ## when_cond / when_action: kind, id, at, step, since, limit
var _home := Vector3.INF ## the automaton's mark
var _loop := false
var _named := "" ## the script chosen by use() (else the command line's)


## Run the script `name` ("m4", "c", "d"), looped when `loop` (before it joins the tree).
func use(name_: String, loop: bool = false) -> void:
	_named = name_
	_loop = loop


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if _named == "c" or (_named == "" and "--demo-c" in args):
		_script = SCRIPT_C
	elif _named == "m4" or (_named == "" and ("--demo-m4" in args or "--demo-side" in args)):
		_script = SCRIPT_M4
	elif _named == "feel" or (_named == "" and "--demo-feel" in args):
		_script = FEEL_PRELUDE + shifted(SCRIPT_M4, FEEL_REVIEW_AT)
	elif _named == "explore" or (_named == "" and "--demo-explore" in args):
		_script = SCRIPT_EXPLORE
	elif _named == "columns" or (_named == "" and "--demo-columns" in args):
		_script = SCRIPT_COLUMNS
	elif _named == "columns_on" or (_named == "" and "--demo-columns-on" in args):
		_script = SCRIPT_COLUMNS_ON
	elif _named == "accept" or (_named == "" and "--demo-accept" in args):
		_script = SCRIPT_ACCEPT
	elif _named == "range" or (_named == "" and "--demo-range" in args):
		_script = SCRIPT_RANGE
	elif _named == "away" or (_named == "" and "--demo-away" in args):
		_script = SCRIPT_AWAY


## (SCRIPT_RANGE's log, upright) where the automaton's model is highest on the screen now (canvas px): the top of the
## pieces on its head (its crest), as the camera draws them; INF when they cannot be found.
func _model_crown() -> float:
	if automaton == null or automaton.visual == null or automaton.visual.skeleton == null:
		return INF
	var fit := automaton.visual.skeleton.get_node_or_null("Fit_Head")
	if fit == null:
		return INF
	var top := INF
	for m in fit.get_children():
		var mi := m as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var box := mi.global_transform * mi.mesh.get_aabb()
		for i in 8:
			var p := box.get_endpoint(i)
			if not rig.cam.is_position_behind(p):
				top = minf(top, rig.cam.unproject_position(p).y)
	return top


## (SCRIPT_RANGE's log, upright) the moment: the time, the framing, the two's distance apart, the camera's distance.
func _moment() -> String:
	var d := automaton.global_position - player.global_position
	return "%.2f s, %s, %.2f m apart, the camera %.2f m back" % [_t, CameraRig.Mode.keys()[rig.mode].to_lower(),
		Vector2(d.x, d.z).length(), rig.distance()]


## (SCRIPT_RANGE's log) one frame of the framing's numbers.
func _track_range() -> void:
	var css := touch.css_per_px
	var p := rig.cam.global_position
	var d := rig.distance()
	if _range_log.is_empty():
		_range_log = {"near": d, "far": d, "feet": INF, "bar": INF, "off": 0, "on_bar": 0, "move": 0.0, "dd": 0.0,
			"guard": 0.0, "air": 0.0, "ctl": INF, "hud": INF, "feet_lo": INF, "feet_hi": -INF, "ctl_at": "", "hud_at": "",
			"crown": INF, "crown_at": "", "in_hud": 0, "drop": 0.0, "held": 0.0, "holds0": rig.holds,
			"ctl_air": INF, "hud_air": INF, "crown_air": INF, "crown_air_at": "", "in_hud_air": 0, "waits": [],
			"wait_from": -1.0, "was_live": false, "bar_on_crown": 0, "unsolved0": rig.unsolved}
	_range_log["guard"] = maxf(float(_range_log["guard"]), rig.guard)
	_range_log["air"] = maxf(float(_range_log["air"]), rig.air_pull)
	_range_log["near"] = minf(float(_range_log["near"]), d)
	_range_log["far"] = maxf(float(_range_log["far"]), d)
	var me: Dictionary = rig.screen_box(player, 1.0)
	if not me.is_empty():
		var b: Array = me["box"]
		var room := (rig.screen.y - (float(b[1]) + float(b[3]))) * css
		_range_log["feet"] = minf(float(_range_log["feet"]), room)
		if room < 0.0:
			_range_log["off"] = int(_range_log["off"]) + 1
		if rig.portrait:
			# (M4.3-P, upright) his feet above the primary controls under them, and where on the screen they stand
			var feet_y := float(b[1]) + float(b[3])
			var gap_now := INF
			for k: Rect2 in rig.feet_keepout:
				if k.position.x < float(b[0]) + float(b[2]) and k.end.x > float(b[0]):
					var gap := (k.position.y - feet_y) * css
					gap_now = minf(gap_now, gap)
			if rig.lift <= 0.05: # (a grounded framing: GPT's F — his feet held in every one)
				if gap_now < float(_range_log["ctl"]):
					_range_log["ctl"] = gap_now
					_range_log["ctl_at"] = _moment()
			else:
				_range_log["ctl_air"] = minf(float(_range_log["ctl_air"]), gap_now)
			_trace(gap_now, b, css)
			_range_log["feet_lo"] = minf(float(_range_log["feet_lo"]), feet_y / rig.screen.y)
			_range_log["feet_hi"] = maxf(float(_range_log["feet_hi"]), feet_y / rig.screen.y)
	var it: Dictionary = rig.screen_box(automaton, 1.0)
	# (GPT's D) how long each framing's start waited for the target's crown before its bar could show
	var framed := rig.portrait and int(rig.mode) == CameraRig.Mode.COMBAT and rig.focus == automaton
	var live := framed and rig.crown_clear_for(automaton)
	if framed and float(_range_log["wait_from"]) < 0.0 and not bool(_range_log["was_live"]):
		_range_log["wait_from"] = _t
	if live and not bool(_range_log["was_live"]) and float(_range_log["wait_from"]) >= 0.0:
		(_range_log["waits"] as Array).append(snappedf(_t - float(_range_log["wait_from"]), 0.01))
	if not framed:
		_range_log["wait_from"] = -1.0
	_range_log["was_live"] = live
	if rig.portrait and not it.is_empty() and live: # (the target framed and its bar free to show: GPT's rule)
		var below := (float((it["box"] as Array)[1]) - rig.hud_bottom) * css
		# (GPT: the model's own crown too — the top of the pieces on its head, as the camera draws them)
		var crown := _model_crown()
		var cb := (crown - rig.hud_bottom) * css if crown < INF else INF
		if rig.lift <= 0.05:
			if below < float(_range_log["hud"]):
				_range_log["hud"] = below
				_range_log["hud_at"] = _moment()
			if cb < float(_range_log["crown"]):
				_range_log["crown"] = cb
				_range_log["crown_at"] = _moment()
		else: # (in the air: GPT accepted the box touching; the model's crown is kept clear)
			_range_log["hud_air"] = minf(float(_range_log["hud_air"]), below)
			if cb < float(_range_log["crown_air"]):
				_range_log["crown_air"] = cb
				_range_log["crown_air_at"] = _moment()
		if cb < 0.0:
			_range_log["in_hud"] = int(_range_log["in_hud"]) + 1
	if rig.portrait and not it.is_empty() and hud and hud.target_shown() and rig.lift <= 0.05 and framed:
		# (GPT's D) the bar never up over a framed target's crown within the margin
		if (float((it["box"] as Array)[1]) - rig.hud_bottom) * css < CameraRig.P_HEAD_CLEAR - 0.5:
			_range_log["bar_on_crown"] = int(_range_log["bar_on_crown"]) + 1
	if rig.portrait:
		_range_log["drop"] = maxf(float(_range_log["drop"]), rig.drop)
		_range_log["held"] = maxf(float(_range_log["held"]), rig.held)
	if not it.is_empty() and rig.bar_rect.size != Vector2.ZERO and hud and hud.target_shown():
		var a: Array = it["box"]
		var box := Rect2(float(a[0]), float(a[1]), float(a[2]), float(a[3]))
		if box.end.x > rig.bar_rect.position.x and box.position.x < rig.bar_rect.end.x:
			var below := (box.position.y - rig.bar_rect.end.y) * css
			_range_log["bar"] = minf(float(_range_log["bar"]), below)
			if box.intersects(rig.bar_rect):
				_range_log["on_bar"] = int(_range_log["on_bar"]) + 1
	if _cam_last != Vector3.INF:
		_range_log["move"] = maxf(float(_range_log["move"]), p.distance_to(_cam_last))
	if _dist_last >= 0.0:
		_range_log["dd"] = maxf(float(_range_log["dd"]), absf(d - _dist_last))
	_cam_last = p
	_dist_last = d


## (SCRIPT_RANGE's log, upright) one frame's numbers — printed for the frames round a change of framing, a margin
## under 20.5 px or a hold beyond 8 cm / 3 cm (QA: where a margin goes, and why).
func _trace(gap: float, box: Array, css: float) -> void:
	var sp := 0.0
	var dt := get_process_delta_time()
	if _trace_p != Vector3.INF and dt > 0.0:
		sp = Vector2(player.global_position.x - _trace_p.x, player.global_position.z - _trace_p.z).length() / dt
	_trace_p = player.global_position
	var line := "[TRACE] %s | gap %.1f px, box x %.0f–%.0f y %.0f–%.0f | d %.3f drop %.3f held %.3f/%.3f h %.3f pitch %.2f fov %.2f lean %.3f side %.3f cleared %.3f rigid %.2f live %s lift %.2f | at %.2f m/s" % [
		_moment(), gap, float(box[0]) * css, (float(box[0]) + float(box[2])) * css, float(box[1]) * css,
		(float(box[1]) + float(box[3])) * css, rig.distance(), rig.drop, rig.held, rig.held_drop, rig._height,
		rig._pitch, rig._fov, rig._lean, rig._side, rig.cleared, rig.rigid, rig.crown_live, rig.lift, sp]
	var changed := int(rig.mode) != _trace_mode
	if changed and _trace_mode >= 0:
		print("[TRACE] the framing changes")
		for l in _trace_ring:
			print(l)
		_trace_after = 12
	_trace_mode = int(rig.mode)
	var show := _trace_after > 0
	if _trace_after > 0:
		_trace_after -= 1
	if gap < 20.5 and _trace_tight < 60:
		_trace_tight += 1
		show = true
	if (rig.held > 0.08 or absf(rig.held_drop) > 0.03) and _trace_held < 40:
		_trace_held += 1
		show = true
	if show:
		print(line)
	_trace_ring.append(line)
	if _trace_ring.size() > 6:
		_trace_ring.pop_front()


## (The column pass's log) the camera through the part since the last placing — then a fresh count.
func _report_camera() -> void:
	_placed_t = _t
	if not _cam_log.is_empty():
		print("[CAMERA] %.1f s: the camera %.2f–%.2f m from him; its largest move in one frame %.3f m; off its place %.2f m at most" % [
			_t, _cam_log["least"], _cam_log["most"], _cam_log["move"], _cam_log["out"]])
	_cam_log = {}
	_cam_last = Vector3.INF


## (The acceptance clips' logs, GPT's v2.4) the framing's changes, and the camera through the column pass.
func _process(_delta: float) -> void:
	if rig == null or rig.cam == null or player == null:
		return
	if (_script == SCRIPT_ACCEPT or _script == SCRIPT_RANGE or _script == SCRIPT_AWAY) and automaton \
			and int(rig.mode) != _mode_seen:
		_mode_seen = int(rig.mode)
		var d := automaton.global_position - player.global_position
		print("[CAMERA] %.2f s: the %s framing, %.2f m from the automaton" % [_t, CameraRig.Mode.keys()[rig.mode].to_lower(),
			Vector2(d.x, d.z).length()])
	if (_script == SCRIPT_RANGE or _script == SCRIPT_AWAY) and automaton and _t >= 0.9 and _t - _placed_t >= 0.5:
		_track_range()
	if _script == SCRIPT_COLUMNS_ON and _t >= 0.9 and _t - _placed_t >= 0.5:
		var p := rig.cam.global_position
		var dist := p.distance_to(player.global_position)
		if _cam_log.is_empty():
			_cam_log = {"least": dist, "most": dist, "move": 0.0, "out": 0.0}
		_cam_log["least"] = minf(float(_cam_log["least"]), dist)
		_cam_log["most"] = maxf(float(_cam_log["most"]), dist)
		if _cam_last != Vector3.INF:
			_cam_log["move"] = maxf(float(_cam_log["move"]), p.distance_to(_cam_last))
		_cam_log["out"] = maxf(float(_cam_log["out"]), rig.cleared)
		_cam_last = p


## A script's steps `by` s later (their own nested steps keep their relative delays).
static func shifted(script: Array, by: float) -> Array:
	var out := []
	for st: Array in script:
		var c := st.duplicate()
		c[0] = float(c[0]) + by
		out.append(c)
	return out


func _physics_process(delta: float) -> void:
	_t += delta
	if _home == Vector3.INF and automaton:
		_home = automaton.global_position
	while _i < _script.size() and _t >= float(_script[_i][0]):
		_run(_script[_i])
		_i += 1
	_tick_mash(delta)
	_tick_watch(delta)
	if fader and (_script == SCRIPT_COLUMNS or _script == SCRIPT_COLUMNS_ON):
		_tick_fades(delta)
	for i in range(_deferred.size() - 1, -1, -1):
		if _t >= float(_deferred[i][0]):
			var st: Array = _deferred[i][1]
			_deferred.remove_at(i)
			_run(st)
	if _goal != Vector3.INF:
		var to := _goal - player.global_position
		to.y = 0.0
		if to.length() < 0.8:
			_goal = Vector3.INF
			_stick(Vector2.ZERO, false)
		else:
			# the stick push that moves him toward the goal from this camera (controller: dir = basis * (x, 0, -y))
			var local := rig.ground_basis().inverse() * to.normalized()
			_stick(Vector2(local.x, -local.z).normalized() * _push, true)
	if _point_left > 0.0:
		_point_left -= delta
		if _point_left <= 0.0:
			_stick(Vector2.ZERO, false)
		else:
			var local := rig.ground_basis().inverse() * _point_dir
			_stick(Vector2(local.x, -local.z).normalized() * 0.25, true)
	if _attack_left > 0.0:
		_attack_left -= delta
		if automaton and automaton.attack():
			_attack_left = 0.0
	for i in range(_on_attack.size() - 1, -1, -1):
		if automaton and automaton.attack_time() >= float(_on_attack[i]["at"]):
			var e: Dictionary = _on_attack[i]
			_on_attack.remove_at(i)
			if e.has("stick"):
				_goal = Vector3.INF
				var v: Vector2 = e["stick"]
				_stick(v, v != Vector2.ZERO) # (a zero push lifts the thumb)
			else:
				_tap(String(e["key"]))
	if not _approach.is_empty() and automaton:
		var to := automaton.global_position - player.global_position
		to.y = 0.0
		if to.length() <= float(_approach["d"]):
			_approach = {}
			_stick(Vector2.ZERO, false)
		else:
			var local := rig.ground_basis().inverse() * to.normalized()
			_stick(Vector2(local.x, -local.z).normalized() * float(_approach["push"]), true)
	if not _wait.is_empty():
		_wait["limit"] = float(_wait["limit"]) - delta
		if touch.is_shown(String(_wait["key"])):
			_wait["since"] = float(_wait["since"]) + delta
			if float(_wait["since"]) >= float(_wait["delay"]):
				_tap(String(_wait["key"]))
				_wait.clear()
		if not _wait.is_empty() and float(_wait["limit"]) <= 0.0:
			_wait.clear()
	if not _drag.is_empty():
		var k := clampf((_t - float(_drag["start"])) / float(_drag["length"]), 0.0, 1.0)
		var p: Vector2 = (_drag["from"] as Vector2).lerp(_drag["to"], k)
		var d := InputEventScreenDrag.new()
		d.index = 1
		d.position = _window(p)
		d.relative = _window_delta(p - (_drag["last"] as Vector2))
		_drag["last"] = p
		Input.parse_input_event(d)
		if k >= 1.0:
			_touch(1, p, false)
			_drag.clear()


func _run(step: Array) -> void:
	match String(step[1]):
		"go":
			var g: Vector2 = step[2]
			_goal = Vector3(g.x, 0.0, g.y)
			_push = float(step[3])
		"stick":
			_goal = Vector3.INF
			_stick(step[2], true)
		"stick_up":
			_goal = Vector3.INF
			_stick(Vector2.ZERO, false)
		"approach":
			_goal = Vector3.INF
			_approach = {"d": float(step[2]), "push": float(step[3])}
		"attack":
			_attack_left = 2.0
		"tap_on_attack":
			_on_attack.append({"key": String(step[2]), "at": float(step[3])})
		"stick_on_attack":
			_on_attack.append({"stick": step[2] as Vector2, "at": float(step[3])})
		"spar":
			if automaton:
				automaton.spar = bool(step[2])
		"tap":
			_tap(String(step[2]))
		"tap_shown":
			_wait = {"key": String(step[2]), "delay": float(step[3]), "since": 0.0, "limit": 2.0}
		"point":
			var d: Vector2 = step[2]
			_goal = Vector3.INF
			_point_dir = Vector3(d.x, 0.0, d.y).normalized()
			_point_left = float(step[3])
		"drag":
			var from := Vector2(touch.size.x * 0.42, touch.size.y * 0.32)
			_touch(1, from, true)
			_drag = {"from": from, "to": from + (step[2] as Vector2), "start": _t, "length": float(step[3]), "last": from}
		"caption":
			if caption.is_valid():
				caption.call(String(step[2]), float(step[3]))
		"slowmo":
			Engine.time_scale = float(step[2])
		"mash":
			_mash = {"n": int(step[2]), "from": int(combat.stats["strikes"]), "next": 0.0}
			_after = []
		"after_mash":
			_after.append([float(step[2]), step[3]])
		"when_cond", "when_action":
			_watch.append({"kind": String(step[1]), "id": String(step[2]), "at": float(step[3]), "step": step[4],
				"since": 0.0, "limit": 6.0})
		"reset":
			if automaton and _home != Vector3.INF:
				automaton.place(_home)
				var to := player.global_position - _home
				automaton.facing = atan2(to.x, to.z)
				automaton.heal()
		"auto_away", "auto_side":
			if automaton:
				var dir := automaton.global_position - player.global_position
				dir.y = 0.0
				dir = dir.normalized() if dir.length() > 0.01 else -player.forward()
				if String(step[1]) == "auto_away":
					automaton.place(player.global_position + dir * float(step[2]))
				else:
					automaton.place(automaton.global_position + Vector3(dir.z, 0.0, -dir.x) * float(step[2]))
				automaton.facing = atan2(-dir.x, -dir.z)
		"behind":
			rig.snap_behind(player.facing)
		"expvar":
			CameraRig.explore = String(step[2])
		"fade":
			OcclusionFader.enabled = bool(step[2])
		"place":
			_report_camera()
			var at: Vector2 = step[2]
			player.global_position = Vector3(at.x, 0.0, at.y)
			player.velocity = Vector3.ZERO
			player.facing = deg_to_rad(float(step[3]))
			if automaton:
				var au: Vector2 = step[4]
				automaton.place(Vector3(au.x, 0.0, au.y))
				var to := player.global_position - automaton.global_position
				automaton.facing = atan2(to.x, to.z)
			rig.snap_behind(player.facing)
			rig.settle()
		"end":
			print("[CAMERA] the assist started %d times" % rig.assists)
			_report_camera()
			if not _range_log.is_empty():
				print("[FRAMING] the camera %.2f–%.2f m back; the least room under his feet %.1f CSS px (off the screen in %d frames); while its bar shows, the automaton at least %.1f CSS px below it (on it in %d frames); the largest move in one frame %.3f m, of its distance %.3f m; the guard %.2f m at most, the airborne pull back %.2f m" % [
					_range_log["near"], _range_log["far"], _range_log["feet"], _range_log["off"], _range_log["bar"],
					_range_log["on_bar"], _range_log["move"], _range_log["dd"], _range_log["guard"], _range_log["air"]])
				if rig.portrait:
					print("[FRAMING] upright: in the grounded framings his feet at least %.1f CSS px above the controls under them (%s), in the air at least %.1f; from %.1f to %.1f %% of the height; with the automaton framed and its bar free to show, on the ground its framing box at least %.1f CSS px below the HUD's row (%s) and its model's crown at least %.1f (%s), in the air its framing box at least %.1f and its model's crown at least %.1f (%s; the crown in the HUD in %d frames); its bar up over a crown within 24 px in %d frames; its bar waited %s s at the framing's starts; the aim lowered %.2f m at most; the hard hold acted in %d frames, at most %.3f m beyond the eased distance; frames it could not solve: %d" % [
						_range_log["ctl"], _range_log["ctl_at"], _range_log["ctl_air"], float(_range_log["feet_lo"]) * 100.0, float(_range_log["feet_hi"]) * 100.0,
						_range_log["hud"], _range_log["hud_at"], _range_log["crown"], _range_log["crown_at"], _range_log["hud_air"],
						_range_log["crown_air"], _range_log["crown_air_at"], _range_log["in_hud"], _range_log["bar_on_crown"],
						", ".join((_range_log["waits"] as Array).map(func(w: float) -> String: return "%.2f" % w)),
						_range_log["drop"], rig.holds - int(_range_log["holds0"]), _range_log["held"], rig.unsolved - int(_range_log["unsolved0"])])
			if not _fades.is_empty():
				_report_fades()
			Engine.time_scale = 1.0
			if _loop:
				_again()
			else:
				get_tree().quit()


## (Looped) the script from its start, wherever he stands now; the automaton put back on its mark, whole, once it has
## risen from its defeat (it rises 2.6 s after it).
func _again() -> void:
	_t = 0.0
	_i = 0
	_goal = Vector3.INF
	_point_left = 0.0
	_wait = {}
	_on_attack.clear()
	_attack_left = 0.0
	_approach = {}
	_mash = {}
	_after = []
	_watch.clear()
	_deferred = [[3.0, [3.0, "reset"]]]
	_stick(Vector2.ZERO, false)


## The mash: Attack tapped when a strike would take it — free (it starts one) or while one cuts or recovers with none
## held yet (the chain holds it for the next) — never in a startup (it would wait in the input buffer and come late),
## and never one strike too many; then, once the last has ended, its after-steps.
func _tick_mash(delta: float) -> void:
	if _mash.is_empty() or combat == null:
		return
	_mash["next"] = float(_mash["next"]) - delta
	var m := combat.melee
	var started := int(combat.stats["strikes"]) - int(_mash["from"])
	var asked := started + (1 if m.queued else 0)
	if asked < int(_mash["n"]):
		var takes := m.phase == MeleeState.Phase.FREE or ((m.phase == MeleeState.Phase.ACTIVE \
			or m.phase == MeleeState.Phase.RECOVERY) and not m.queued)
		if takes and float(_mash["next"]) <= 0.0:
			_tap("attack")
			_mash["next"] = 0.16 # (the tap's release first)
	elif started >= int(_mash["n"]) and m.phase == MeleeState.Phase.FREE:
		for e in _after:
			_deferred.append([_t + float(e[0]), e[1]])
		_after = []
		_mash = {}


## when_cond: an opportunity for `id` on a button for `at` s; when_action: his action `id` has run `at` s.
func _tick_watch(delta: float) -> void:
	if combat == null:
		return
	for i in range(_watch.size() - 1, -1, -1):
		var w := _watch[i]
		w["limit"] = float(w["limit"]) - delta
		var ready := false
		if String(w["kind"]) == "when_cond":
			var shown := false
			for o in combat.conditionals()["slots"]:
				shown = shown or String((o as Dictionary).get("ability", "")) == String(w["id"])
			if shown:
				w["since"] = float(w["since"]) + delta
				ready = float(w["since"]) >= float(w["at"])
		else:
			var a := combat.melee.current()
			ready = a != null and a.id == String(w["id"]) and combat.melee.is_attacking() \
				and combat.melee.elapsed() >= float(w["at"])
		if ready:
			_watch.remove_at(i)
			_run(w["step"])
		elif float(w["limit"]) <= 0.0:
			_watch.remove_at(i)


## A short tap on a button (a second finger: the stick's thumb may stay down).
func _tap(key: String) -> void:
	var b: Dictionary = touch._btn[key]
	_touch(2, b["c"], true)
	create_tween().tween_callback(_touch.bind(2, b["c"], false)).set_delay(0.12) # (gone with the driver if the arena is rebuilt)


## The thumb on the stick: pushed by v (x right, y up, 0..1), or lifted.
func _stick(v: Vector2, down: bool) -> void:
	var stick: Dictionary = touch._btn["stick"]
	var c: Vector2 = stick["c"]
	var r: float = stick["r_hit"]
	if not down:
		if _stick_down:
			_touch(0, c, false)
			_stick_down = false
		return
	if not _stick_down:
		_touch(0, c, true)
		_stick_down = true
	var p := c + Vector2(v.x, -v.y) * r
	var d := InputEventScreenDrag.new()
	d.index = 0
	d.position = _window(p)
	d.relative = _window_delta(p - c)
	Input.parse_input_event(d)


func _touch(index: int, p: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = _window(p)
	e.pressed = pressed
	Input.parse_input_event(e)


## A point of the canvas (the touch controls' coordinates) in the window's, where input events arrive.
func _window(p: Vector2) -> Vector2:
	return get_viewport().get_final_transform() * p


func _window_delta(v: Vector2) -> Vector2:
	return get_viewport().get_final_transform().basis_xform(v)


## (The columns' script) each column group's fading: when it starts fading or coming back, and how long it held.
func _tick_fades(delta: float) -> void:
	var alphas: Array = fader.info()["alphas"]
	for i in alphas.size():
		var f: Array = _fades.get(i, [false, 0, 0, 0.0, INF])
		f[3] = float(f[3]) + delta
		var now := float(alphas[i]) < 0.999
		if now != bool(f[0]):
			_fade_log.append("%.2f s: group %d %s" % [_t, i, "fades" if now else "comes back"])
			if int(f[1]) + int(f[2]) > 0:
				f[4] = minf(float(f[4]), float(f[3]))
			f[0] = now
			if now:
				f[1] = int(f[1]) + 1
			else:
				f[2] = int(f[2]) + 1
			f[3] = 0.0
		_fades[i] = f


func _report_fades() -> void:
	var changed := 0
	for i: int in _fades:
		var f: Array = _fades[i]
		if int(f[1]) + int(f[2]) > 0:
			changed += 1
			print("[COLUMNS] group %d: faded %d times, back %d times, shortest hold %s s" % [i, f[1], f[2],
				"%.2f" % float(f[4]) if float(f[4]) < INF else "-"])
	print("[COLUMNS] groups that changed: %d of %d" % [changed, _fades.size()])
	for line in _fade_log:
		print("[COLUMNS] " + line)
