class_name DevicePanel
extends Control
## The device test's screen (?device=1, GPT's v1.7), over the arena; it decides nothing about the combat.
## Top right, small and clear of the target's health bar: the preset and its 3D resolution; the frame rate and this
## frame's time; the last 10 s's p50 and p95 (refreshed four times a second — not rebuilt every frame). TEST opens the
## panel, the game paused while it is open (paused time is not measured): LOW / MEDIUM / HIGH (at once; each keeps its
## own measurement, after a warm-up), RESTART ENCOUNTER, BENCHMARK (the same scripted encounter at each preset, about
## three and a half minutes), FULLSCREEN (only where the browser can do it), and the report — one screen to photograph.
## Held either way (M4.3-P, GPT's decisions): one panel for both, laid out afresh as the phone turns — its rows of
## buttons wrap on a narrow screen; upright the small lines and TEST sit under the HUD's row. No more "Turn your phone
## sideways". At the panel's top: the orientation and the screen's CSS size, the four checks and one result line —
##   A touch: a touch anywhere on the game's screen draws a ring under it; where it is (CSS px), how many are down now and
##     how many so far; one touch passes;
##   B two fingers: two touches down at once, both for at least TWO_MS: "2 TOUCHES ✓";
##   C safe area: its four insets drawn on the screen while the panel is open, their values in CSS px (0 is valid); the
##     HUD and the controls inside it;
##   D layout: the play controls (the stick, the buttons, a capsule while shown), MENU and TEST all on the screen, no
##     hit area on another's, each at least 44 CSS px across (MENU's and TEST's hit areas larger than they are drawn),
##     none of the play controls in the bottom inset (the home indicator's); MENU and TEST inside the safe area;
##   "PASS — 4/4 CHECKS" only once all four have passed; until then how many have and which wait or fail.

const REFRESH := 0.25 ## s between two updates of the small lines
const EDGE := 24.0 ## px from the screen's top-right corner
const MARGIN := 24.0 ## px kept clear around the panel
const TWO_MS := 150.0 ## B: both fingers down at least this long together
const MIN_CSS := 44.0

## The arena's controls (their layout, the screen's CSS scale and its safe insets), its MENU button and its HUD's
## pieces (a Callable → {menu, player, target} rectangles): what checks C and D look at.
var touch: TouchControls
var menu: Control
var hud_rects: Callable
var _lines: Label
var _test: Button
var _panel: Control
var _box: Control
var _col: VBoxContainer
var _scroll: ScrollContainer
var _report: Label
var _presets: Array[Button] = []
var _bench: Button
var _full: Button
var _result: Label
var _checks: Label
var _guides: Control
var _graphics: Label
var _narrow := {} ## (upright) the preset buttons' styleboxes with narrower padding
var _refresh := 0.0
var _open := false
var _touches := {} ## A, B: touch index → {at: where (canvas px), t: when down (ms)}
var _touch_total := 0
var _last_touch := Vector2(-1.0, -1.0)
var _two := false
var _two_ms := 0.0
var _check := {} ## the last evaluation: {a, b, c, d: bool, notes...}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UiTheme.build()
	_build_overlay()
	_build_panel()
	var marks := TouchMarkers.new() # (A: a ring under every touch, over everything)
	marks.name = "TouchMarks"
	add_child(marks)
	resized.connect(_place)
	if touch:
		touch.laid_out.connect(_place) # (upright TEST sits under the HUD's row: placed once the controls are)
	_place()
	if Game.report_due:
		Game.report_due = false
		open() # (the benchmark has just finished: its results)
	Game.bench_changed.connect(_refresh_buttons)


## The TEST button (the touch controls leave touches on it to it).
func test_button() -> Control:
	return _test


func open() -> void:
	_open = true
	_panel.visible = true
	_refresh_buttons()
	_evaluate()
	_show_report()
	_pause()
	QA.flag("device_panel", true)


func _toggle() -> void:
	if _open:
		close()
	else:
		open()


func close() -> void:
	_open = false
	_panel.visible = false
	_pause()
	QA.flag("device_panel", false)


func _pause() -> void:
	get_tree().paused = _open


func _input(event: InputEvent) -> void:
	# (A, B: every touch on the game's screen, whatever takes it — nothing is consumed here)
	if event is InputEventScreenTouch:
		var t := make_input_local(event) as InputEventScreenTouch
		if t.pressed:
			if not _touches.has(t.index):
				_touch_total += 1
			_touches[t.index] = {"at": t.position, "t": Time.get_ticks_msec()}
			_last_touch = t.position
		else:
			_touches.erase(t.index)
	elif event is InputEventScreenDrag:
		var d := make_input_local(event) as InputEventScreenDrag
		if _touches.has(d.index):
			_touches[d.index]["at"] = d.position
			_last_touch = d.position


func _process(delta: float) -> void:
	# B: two touches down together, both for TWO_MS
	_two_ms = 0.0
	if _touches.size() >= 2:
		var downs: Array = []
		for i in _touches:
			downs.append(float(_touches[i]["t"]))
		downs.sort()
		_two_ms = float(Time.get_ticks_msec()) - float(downs[1])
		if _two_ms >= TWO_MS and not _two:
			_two = true
			QA.flag("device_two", true)
	if _open:
		_guides.queue_redraw()
	_refresh -= delta
	if _refresh > 0.0:
		return
	_refresh = REFRESH
	_lines.text = overlay()
	_evaluate()
	if _open:
		_show_report()
		_refresh_buttons()


## The small lines and TEST: top right sideways (as approved); upright under the HUD's row, at its right.
func _place() -> void:
	var up := size.y > size.x
	var top := EDGE
	if up and touch:
		top = touch.top_band() + 12.0
	# (GPT: TEST's hit area at least 44 × 44 CSS px, drawn as approved — 128 × 72 px)
	var need := MIN_CSS / maxf(touch.css_per_px if touch else 0.5, 0.01)
	var pad := ceilf(maxf(0.0, (need - 72.0) * 0.5))
	UiTheme.pad_hit(_test, Vector2(0.0, pad))
	_test.offset_top = top - pad
	_test.offset_bottom = top + 72.0 + pad
	_lines.offset_top = top - 2.0
	_lines.offset_bottom = top + 74.0
	var tw := maxf(128.0, _test.get_combined_minimum_size().x)
	_lines.offset_right = -EDGE - tw - 12.0
	_lines.offset_left = _lines.offset_right - 300.0
	# (upright the GRAPHICS label takes its own line and the presets share the next, their padding narrower)
	if _graphics:
		_graphics.custom_minimum_size.x = 150.0 if not up else maxf(150.0, size.x - 2.0 * (MARGIN + 28.0) - 48.0)
		for b in _presets:
			if up:
				UiTheme.pad_hit(b, Vector2.ZERO, _narrow)
			else:
				for st: String in ["normal", "hover", "pressed", "focus", "disabled"]:
					b.remove_theme_stylebox_override(st)
	if _open:
		_show_report()


## The four checks now (GPT's M4.3-P): A touch, B two fingers, C safe area, D layout — and the result line.
func _evaluate() -> void:
	var css := touch.css_per_px if touch else 1.0
	var inset := touch.safe_inset() if touch else Vector4.ZERO
	var view := Rect2(Vector2.ZERO, size)
	var safe := Rect2(inset.x, inset.y, size.x - inset.x - inset.z, size.y - inset.y - inset.w)
	var a := _touch_total >= 1
	var b := _two
	# C: the HUD and the controls inside the safe area (a zero inset is valid)
	var outside: Array[String] = []
	var hud: Dictionary = hud_rects.call() if hud_rects.is_valid() else {}
	for k: String in hud:
		var r: Rect2 = hud[k]
		if r.size != Vector2.ZERO and not safe.grow(0.5).encloses(r):
			outside.append(k.to_upper())
	var areas: Array = touch.hit_areas() if touch else []
	for h: Dictionary in areas:
		if not safe.grow(0.5).encloses(h["box"]):
			outside.append(String(h["key"]))
	var c := outside.is_empty()
	# D: the play controls on the screen, none on another, each 44 CSS px across, none in the bottom inset; MENU and
	# TEST on the screen and on no control
	var bad: Array[String] = []
	var bottom := size.y - inset.w
	for i in areas.size():
		var h: Dictionary = areas[i]
		var box: Rect2 = h["box"]
		if not view.grow(0.5).encloses(box):
			bad.append("%s off the screen" % h["key"])
		if float(h["across"]) * css < MIN_CSS - 0.1:
			bad.append("%s %.0f px" % [h["key"], float(h["across"]) * css])
		if inset.w > 0.0 and box.end.y > bottom + 0.5:
			bad.append("%s in the bottom inset" % h["key"])
		for j in range(i + 1, areas.size()):
			var o: Dictionary = areas[j]
			if TouchControls._gap(h, o) < float(h["r"]) + float(o["r"]) - 0.01:
				bad.append("%s on %s" % [h["key"], o["key"]])
	for ctl: Control in [menu, _test]:
		if ctl == null or not is_instance_valid(ctl) or not ctl.is_visible_in_tree():
			continue
		var cr := ctl.get_global_rect()
		var name_ := "MENU" if ctl == menu else "TEST"
		if not view.grow(0.5).encloses(cr):
			bad.append("%s off the screen" % name_)
		if minf(cr.size.x, cr.size.y) * css < MIN_CSS - 0.1:
			bad.append("%s %.0f px" % [name_, minf(cr.size.x, cr.size.y) * css])
		if not safe.grow(0.5).encloses(cr):
			outside.append(name_)
		for h: Dictionary in areas:
			if (h["box"] as Rect2).intersects(cr):
				bad.append("%s on %s" % [name_, h["key"]])
	c = outside.is_empty()
	var d := bad.is_empty()
	var passed := int(a) + int(b) + int(c) + int(d)
	var wait: Array[String] = []
	if not a:
		wait.append("A touch")
	if not b:
		wait.append("B two fingers")
	var failed: Array[String] = []
	if not c:
		failed.append("C safe area")
	if not d:
		failed.append("D layout")
	var line := "PASS — 4/4 CHECKS" if passed == 4 else "%d/4 CHECKS" % passed
	if not wait.is_empty():
		line += " — waiting: " + ", ".join(wait)
	if not failed.is_empty():
		line += " — failed: " + ", ".join(failed)
	var ins := Vector4(roundf(inset.y * css), roundf(inset.z * css), roundf(inset.w * css), roundf(inset.x * css))
	var lp := "—" if _last_touch.x < 0.0 else "(%d, %d)" % [int(round(_last_touch.x * css)), int(round(_last_touch.y * css))]
	var rows: Array[String] = []
	rows.append("%s · %d × %d CSS px · touch screen: %s" % ["PORTRAIT" if size.y > size.x else "LANDSCAPE",
		int(round(size.x * css)), int(round(size.y * css)), "yes" if DisplayServer.is_touchscreen_available() else "no"])
	rows.append("A · TOUCH %s — last at %s CSS px · %d down now · %d so far" % ["✓" if a else "— touch the screen anywhere",
		lp, _touches.size(), _touch_total])
	rows.append("B · %s" % ("2 TOUCHES ✓" if b else "place two fingers on the screen at once (%d / %d ms)" % [
		int(_two_ms), int(TWO_MS)]))
	rows.append("C · SAFE AREA %s — TOP %d · RIGHT %d · BOTTOM %d · LEFT %d CSS px%s" % ["✓" if c else "✗", int(ins.x),
		int(ins.y), int(ins.z), int(ins.w), "" if c else " · outside: " + ", ".join(outside)])
	rows.append("D · LAYOUT %s — %d controls on the screen, none on another, each ≥ 44 CSS px, none in the bottom inset%s" % [
		"✓" if d else "✗", areas.size() + 2, "" if d else " · " + "; ".join(bad.slice(0, 4))])
	_result.text = line
	_result.add_theme_color_override("font_color", UiTheme.GOLD if passed == 4 else UiTheme.TEXT)
	_checks.text = "\n".join(rows)
	_check = {"a": a, "b": b, "c": c, "d": d, "passed": passed, "line": line, "rows": rows, "insets_css": [ins.x, ins.y,
		ins.z, ins.w], "touches": _touch_total, "outside": outside, "bad": bad}
	QA.flag("device_checks", passed)


## The three small lines.
func overlay() -> String:
	var r := Game.render_size()
	var head := "%s · %d %% 3D (%d×%d)" % [Game.QUALITY_NAMES[Game.quality].to_upper(),
		int(round(float(Game.preset()["scale"]) * 100.0)), r.x, r.y]
	if not Game.bench.is_empty():
		head = "BENCHMARK · " + head
	var now := "%d FPS · %.1f ms" % [Engine.get_frames_per_second(), Game.stats.last_ms()]
	var tail := ""
	if get_tree().paused:
		tail = "paused — not measured"
	elif Game.stats.warming():
		tail = "warming up — not measured"
	else:
		var rec := Game.stats.recent()
		tail = "10 s: p50 %.1f · p95 %.1f ms" % [float(rec["p50"]), float(rec["p95"])] if not rec.is_empty() \
			else "awaiting device data"
	if not Game.bench.is_empty():
		tail += " · %d / %d s" % [int(Game.stats.valid_seconds(Game.stats_key())), int(Game.bench_seconds)]
	return "%s\n%s\n%s" % [head, now, tail]


## The report: the build and the engine, the device, the errors, then each preset's frame times — in free play and in
## the benchmark. What cannot be known reliably says Unavailable.
func report() -> String:
	var p := Game.probe
	var web := not p.is_empty()
	var rs := Game.render_state()
	var v := Engine.get_version_info()
	var out: Array[String] = []
	out.append("DEVICE TEST — REBORN build %s · Godot %s" % [_or(p.get("build")), String(v.get("string", "?"))])
	out.append("Browser: %s" % _or(p.get("ua")))
	if web:
		out.append("Screen %d×%d CSS px · pixel ratio %.2f · canvas %d×%d · 3D %d×%d (%d %%) · GPU: %s" % [
			int(p.get("vw", 0)), int(p.get("vh", 0)), float(p.get("dpr", 0.0)), int(p.get("cw", 0)), int(p.get("ch", 0)),
			int(rs["w3d"]), int(rs["h3d"]), int(round(float(rs["scale"]) * 100.0)), _or(p.get("gpu"))])
	else:
		out.append("Screen Unavailable · 3D %d×%d (%d %%) · GPU: %s" % [int(rs["w3d"]), int(rs["h3d"]),
			int(round(float(rs["scale"]) * 100.0)), _or(RenderingServer.get_video_adapter_name())])
	var eng: Dictionary = Game.logger.snapshot() if Game.logger else {}
	var lost := "Unavailable"
	if web:
		lost = "no" if int(p.get("lost", 0)) == 0 else "%d times (restored %d)" % [int(p.get("lost", 0)), int(p.get("restored", 0))]
	out.append("Errors — JavaScript: %s · engine: %s (warnings %s) · WebGL context lost: %s" % [
		_count(p.get("js")) if web else "Unavailable", _count(eng.get("errors")), _count(eng.get("warnings")), lost])
	for e in (p.get("jsLast", []) as Array):
		out.append("  JS: " + String(e).left(130))
	for e in (eng.get("last", []) as Array):
		out.append("  engine: " + String(e).left(130))
	out.append("Frame times: the actual intervals between rendered frames, in ms. Left out: %d s of warm-up after each start, restart and preset change; paused, hidden-tab and loading time. Severe stalls (a frame over %d s, the game running and shown) are measured with the rest and counted: %d, %.1f s in all." % [
		int(FrameStats.WARMUP), int(FrameStats.STALL / 1000.0), Game.stats.stalls, Game.stats.stall_ms / 1000.0])
	var limit := Game.bench_seconds * Game.BENCH_LIMIT
	for group: String in ["play", "bench"]:
		var title := "PLAY" if group == "play" else "BENCHMARK — the same scripted encounter, %d s per preset (at most %d s each)" % [
			int(Game.bench_seconds), int(limit)]
		if group == "bench" and not Game.bench.is_empty():
			title += " (running)"
		out.append(title)
		for q in Game.QUALITY_NAMES:
			out.append("  " + row(Game.stats.summary("%s:%s" % [group, q]), q.to_upper(), limit))
	return "\n".join(out)


## One set's row: its valid time, frames and average FPS, the percentiles and the worst, the shares over 33 and 50 ms,
## its severe stalls; a benchmark preset cut short says so first — INCOMPLETE — TIMEOUT or STOPPED (GPT's v1.8: never
## shown as a complete test).
static func row(s: Dictionary, label: String, limit: float = 0.0) -> String:
	var head := label
	match String(s.get("end", "")):
		"timeout":
			head += " — INCOMPLETE — TIMEOUT after %d s" % int(limit)
		"stopped":
			head += " — INCOMPLETE — STOPPED"
	if int(s.get("frames", 0)) == 0:
		return head + (" — not measured" if head == label else " — nothing measured")
	return "%s · %.1f s, %d frames, avg %.1f FPS · p50 %.1f · p95 %.1f · p99 %.1f · worst %.1f ms · over 33 ms %.1f %% · over 50 ms %.1f %% · severe stalls %d (%.1f s) · %d warm-up frames left out" % [
		head, float(s["seconds"]), int(s["frames"]), float(s["fps"]), float(s["p50"]), float(s["p95"]), float(s["p99"]),
		float(s["worst"]), float(s["over33"]), float(s["over50"]), int(s["stalls"]), float(s["stall_s"]), int(s["excluded"])]


## A value the page or the engine gave, or Unavailable.
static func _or(x: Variant) -> String:
	return "Unavailable" if x == null or str(x) == "" else str(x)


## A count the page or the engine gave (JSON numbers arrive as floats), or Unavailable.
static func _count(x: Variant) -> String:
	return "Unavailable" if x == null else str(int(x))


## For the tests and QA.
func qa_state() -> Dictionary:
	return {"open": _open, "paused": get_tree().paused, "portrait": size.y > size.x, "checks": _check.duplicate(),
		"test": [_test.get_global_rect().position.x, _test.get_global_rect().position.y, _test.get_global_rect().size.x,
			_test.get_global_rect().size.y], "lines": _lines.text,
		"report_lines": _report.text.count("\n") + 1 if _report.text != "" else 0, "report": _report.text if _open else "",
		"fullscreen_offered": _full.visible,
		"box": [_box.get_global_rect().position.x, _box.get_global_rect().position.y, _box.get_global_rect().size.x,
			_box.get_global_rect().size.y] if _open else [],
		"scroll": [_scroll.size.y, _report.size.y] if _open else [],
		"render": Game.render_state(), "keys": Game.stats.keys(), "bench": Game.bench.duplicate()}


func _build_overlay() -> void:
	_test = Button.new()
	_test.text = "TEST"
	_test.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_test.offset_left = -EDGE - 128.0
	_test.offset_right = -EDGE
	_test.offset_top = EDGE
	_test.offset_bottom = EDGE + 72.0
	_test.grow_horizontal = Control.GROW_DIRECTION_BEGIN # (wider than 128 for its word: it grows inward, EDGE kept)
	_test.pressed.connect(_toggle)
	add_child(_test)
	QA.register("device_test", _test)
	_lines = UiTheme.label("", 15, UiTheme.TEXT, true)
	_lines.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lines.add_theme_color_override("font_outline_color", Color(0.07, 0.05, 0.1, 0.9))
	_lines.add_theme_constant_override("outline_size", 5)
	_lines.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_lines.offset_right = -EDGE - 128.0 - 12.0
	_lines.offset_left = _lines.offset_right - 300.0
	_lines.offset_top = EDGE - 2.0
	_lines.offset_bottom = EDGE + 74.0
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.text = "awaiting device data"
	add_child(_lines)


func _build_panel() -> void:
	_panel = Control.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.visible = false
	add_child(_panel)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(center)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, UiTheme.GOLD_DIM, 16, 2, 28.0, 20.0))
	center.add_child(box)
	_box = box
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	box.add_child(col)
	_col = col
	# (M4.3-P) the four checks and their result, at the top
	_result = UiTheme.label("", 26, UiTheme.TEXT, true)
	_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_result)
	_checks = UiTheme.label("", 17, UiTheme.TEXT, false)
	_checks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_checks)
	# (the rows of buttons wrap where the screen is narrow — upright)
	var row1 := HFlowContainer.new()
	row1.add_theme_constant_override("h_separation", 12)
	row1.add_theme_constant_override("v_separation", 12)
	col.add_child(row1)
	var title := UiTheme.label("GRAPHICS", 22, UiTheme.GOLD, true)
	title.custom_minimum_size = Vector2(150, 0)
	_graphics = title
	for st: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := (theme.get_stylebox(st, "Button") as StyleBoxFlat).duplicate() as StyleBoxFlat
		sb.content_margin_left = 18.0
		sb.content_margin_right = 18.0
		_narrow[st] = sb
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row1.add_child(title)
	for i in Game.QUALITY_NAMES.size():
		var b := _button(Game.QUALITY_NAMES[i].to_upper(), 170.0)
		var q := i
		b.pressed.connect(func() -> void:
			Game.set_setting("quality", q)
			_refresh_buttons()
			_show_report())
		row1.add_child(b)
		_presets.append(b)
		QA.register("device_" + Game.QUALITY_NAMES[i].to_lower(), b)
	var row2 := HFlowContainer.new()
	row2.add_theme_constant_override("h_separation", 12)
	row2.add_theme_constant_override("v_separation", 12)
	col.add_child(row2)
	var restart := _button("RESTART ENCOUNTER", 300.0)
	restart.pressed.connect(func() -> void:
		QA.flag("device_restart", true)
		Game.restart_arena())
	row2.add_child(restart)
	QA.register("device_restart", restart)
	_bench = _button("BENCHMARK", 250.0)
	_bench.pressed.connect(func() -> void:
		if Game.bench.is_empty():
			close()
			Game.start_benchmark()
		else:
			Game.stop_benchmark())
	row2.add_child(_bench)
	QA.register("device_bench", _bench)
	_full = _button("FULLSCREEN", 230.0)
	_full.pressed.connect(func() -> void: DeviceProbe.toggle_fullscreen())
	_full.visible = false
	row2.add_child(_full)
	QA.register("device_fullscreen", _full)
	var shut := _button("CLOSE", 170.0)
	shut.pressed.connect(close)
	row2.add_child(shut)
	QA.register("device_close", shut)
	_scroll = ScrollContainer.new() # (a long report scrolls inside the panel: never clipped — GPT's v1.8)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)
	_report = UiTheme.label("", 14, UiTheme.TEXT, false)
	_report.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_report.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_report)
	# (C: the safe area's four insets drawn on the screen while the panel is open)
	_guides = Control.new()
	_guides.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_guides.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guides.draw.connect(_draw_guides)
	_panel.add_child(_guides)


## C: a dashed gold line along each of the safe area's four edges (at the screen's edge where an inset is 0).
func _draw_guides() -> void:
	var inset := touch.safe_inset() if touch else Vector4.ZERO
	var s := _guides.size
	var x0 := maxf(inset.x, 2.0)
	var y0 := maxf(inset.y, 2.0)
	var x1 := s.x - maxf(inset.z, 2.0)
	var y1 := s.y - maxf(inset.w, 2.0)
	var col := Color(UiTheme.GOLD, 0.9)
	_guides.draw_dashed_line(Vector2(x0, y0), Vector2(x1, y0), col, 3.0, 14.0)
	_guides.draw_dashed_line(Vector2(x1, y0), Vector2(x1, y1), col, 3.0, 14.0)
	_guides.draw_dashed_line(Vector2(x1, y1), Vector2(x0, y1), col, 3.0, 14.0)
	_guides.draw_dashed_line(Vector2(x0, y1), Vector2(x0, y0), col, 3.0, 14.0)


## The report, as wide as the screen allows (1080 to 1400 px sideways, a margin kept; upright the screen's width less
## its margins) and, when longer than the height the screen leaves, scrolled inside the panel rather than clipped (GPT's
## v1.8: fully viewable at 750 × 340 CSS px).
func _show_report() -> void:
	_report.text = report()
	var view := get_viewport().get_visible_rect().size
	var w := view.x - 2.0 * (MARGIN + 28.0) - 48.0
	if view.x >= view.y:
		w = clampf(w, 1080.0, 1400.0)
	var font := _report.get_theme_font("font")
	var fs := _report.get_theme_font_size("font_size")
	var text_h := font.get_multiline_string_size(_report.text, HORIZONTAL_ALIGNMENT_LEFT, w - 16.0, fs).y
	var lines := ceilf(text_h / maxf(font.get_height(fs), 1.0))
	var need := text_h + lines * _report.get_theme_constant("line_spacing") + 8.0
	_result.custom_minimum_size.x = w
	_checks.custom_minimum_size.x = w
	# (the screen less the panel's frame and margins and everything above the report: the checks and the button rows)
	var above := 0.0
	for ch in _col.get_children():
		if ch != _scroll and ch is Control and (ch as Control).visible:
			above += (ch as Control).get_combined_minimum_size().y + float(_col.get_theme_constant("separation"))
	var room := view.y - 2.0 * MARGIN - 2.0 * 20.0 - above
	_scroll.custom_minimum_size = Vector2(w, clampf(need, 60.0, maxf(room, 60.0)))


func _button(text: String, w: float) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, 76)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 24) # (the panel keeps a margin on a 16:9 screen: at 28 it filled it edge to edge)
	return b


## The preset buttons show the one in use; BENCHMARK reads STOP while it runs; FULLSCREEN only where the page can.
func _refresh_buttons() -> void:
	for i in _presets.size():
		_presets[i].modulate = Color(1, 1, 1) if i == Game.quality else Color(1, 1, 1, 0.55)
		_presets[i].disabled = not Game.bench.is_empty()
	_bench.text = "STOP BENCHMARK" if not Game.bench.is_empty() else "BENCHMARK (3½ min)"
	_full.visible = bool(Game.probe.get("fs", false))
	_full.text = "EXIT FULLSCREEN" if bool(Game.probe.get("full", false)) else "FULLSCREEN"
