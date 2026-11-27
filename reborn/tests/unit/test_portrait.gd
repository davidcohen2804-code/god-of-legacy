extends RefCounted
## M4.3-P (GPT's decisions): the phone held upright — the controls where GPT set them (CSS px from the safe right and
## bottom edges), every hit area at least 44 CSS px and none on another, the words inside the circles, the conditional
## row over the right cluster with its chip informing only; turning the phone lets go of whatever was held; the HUD's
## upright row; the upright camera — B's distance as the two part, the approved scene's composition (the automaton's
## head about 20–23 % from the top, his feet about 50–53 %), both whole, no assist.

const PHONE := Vector2(751, 1280) ## the iPhone 14 upright in Safari (390 × 664 CSS px) on the 720 × 1280 reference
const CSS := 390.0 / 751.0


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _controls(sz: Vector2, css: float) -> TouchControls:
	var tc := TouchControls.new()
	tc.input = PlayerInput.new()
	tc.css_override = css
	_tree().root.add_child(tc)
	tc.size = sz
	tc._layout()
	return tc


func _free(tc: TouchControls) -> void:
	tc.input.free()
	tc.free()


## A button's centre in CSS px.
static func _css_at(tc: TouchControls, key: String) -> Vector2:
	return (tc._btn[key]["c"] as Vector2) * tc.css_per_px


func test_upright_the_controls_are_where_gpt_set_them() -> String:
	var was := TouchControls.style
	TouchControls.style = "icons"
	var tc := _controls(PHONE, CSS)
	var w := PHONE.x * CSS
	var h := PHONE.y * CSS
	var err := ""
	if not tc.is_portrait():
		err = "not laid out upright"
	var want := {"skill1": Vector2(w - 192, h - 188), "skill2": Vector2(w - 116, h - 188), "skill3": Vector2(w - 40, h - 188),
		"jump": Vector2(w - 206, h - 120), "attack": Vector2(w - 116, h - 120), "dodge": Vector2(w - 180, h - 56),
		"heavy": Vector2(w - 40, h - 56), "stick": Vector2(w * 0.18, h - 72)}
	var dia := {"stick": 108.0, "attack": 76.0, "skill1": 52.0, "skill2": 52.0, "skill3": 52.0, "jump": 50.0,
		"dodge": 50.0, "heavy": 50.0}
	for k: String in want:
		var at := _css_at(tc, k)
		if at.distance_to(want[k]) > 0.6:
			err = "%s at %s CSS px (want %s)" % [k, at, want[k]]
		var d := float(tc._btn[k]["r_art"]) * 2.0 * tc.css_per_px
		if absf(d - float(dia[k])) > 0.6:
			err = "%s drawn %.1f CSS px across (want %d)" % [k, d, int(dia[k])]
	_free(tc)
	TouchControls.style = was
	return err


func test_upright_every_hit_area_is_44_px_on_the_screen_and_on_no_other() -> String:
	var was := TouchControls.style
	TouchControls.style = "icons"
	var tc := _controls(PHONE, CSS)
	tc.set_conditional("cond1", "COUNTER", true, 0.8)
	tc.set_conditional("cond2", "EXECUTE", true, 0.4)
	tc.set_waiting(1)
	var err := ""
	var areas: Array = tc.hit_areas()
	if areas.size() != 10:
		err = "%d controls take touches (want 10: the stick, 7 buttons, 2 capsules — the chip only informs)" % areas.size()
	for i in areas.size():
		var a: Dictionary = areas[i]
		if float(a["across"]) * tc.css_per_px < 43.9:
			err = "%s's hit area %.1f CSS px across" % [a["key"], float(a["across"]) * tc.css_per_px]
		if not Rect2(Vector2.ZERO, PHONE).encloses(a["box"]):
			err = "%s leaves the screen" % a["key"]
		for j in range(i + 1, areas.size()):
			var o: Dictionary = areas[j]
			if TouchControls._gap(a, o) < float(a["r"]) + float(o["r"]) - 0.01:
				err = "%s's and %s's hit areas overlap" % [a["key"], o["key"]]
	_free(tc)
	TouchControls.style = was
	return err


func test_upright_the_words_sit_inside_their_circles_at_gpts_sizes() -> String:
	var was := TouchControls.style
	TouchControls.style = "icons"
	var tc := _controls(PHONE, CSS)
	var err := ""
	for k: String in TouchControls.SHORT:
		var b: Dictionary = tc._btn[k]
		var c: Vector2 = b["c"]
		var r := float(b["r_art"])
		var lr := tc.label_rect(k)
		# (the word's own glyph box, its outline left aside: inside the circle)
		var o := TouchControls.P_WORD_OUTLINE * 0.5
		var inner := lr.grow(-o)
		for p: Vector2 in [inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]:
			if p.distance_to(c) > r:
				err = "%s's word leaves its circle" % k
		if inner.position.y < c.y - 0.01 and err == "":
			err = "%s's word is not in the circle's lower half (under the icon)" % k
		var want := 9.0 if k == "attack" else 7.5
		var got := tc.word_px(k) * tc.css_per_px
		if absf(got - want) > 0.6:
			err = "%s's word %.1f CSS px (want %.1f)" % [k, got, want]
	_free(tc)
	TouchControls.style = was
	return err


func test_upright_the_conditional_row_sits_over_the_cluster_and_its_chip_takes_no_touch() -> String:
	var was := TouchControls.style
	TouchControls.style = "icons"
	var tc := _controls(PHONE, CSS)
	tc.set_conditional("cond1", "COUNTER", true, 1.0)
	tc.set_conditional("cond2", "EXECUTE", true, 1.0)
	tc.set_waiting(2)
	var k := tc.css_per_px
	var w := PHONE.x * k
	var err := ""
	var c1: Dictionary = tc._btn["cond1"]
	var c2: Dictionary = tc._btn["cond2"]
	var chip: Dictionary = tc._btn["more"]
	var size1 := Vector2((float(c1["half"]) + float(c1["r_art"])) * 2.0, float(c1["r_art"]) * 2.0) * k
	if absf(size1.x - 72.0) > 0.6 or absf(size1.y - 44.0) > 0.6:
		err = "COUNTER's capsule %s CSS px (want 72 × 44)" % size1
	var chip_w := (float(chip["half"]) + float(chip["r_art"])) * 2.0 * k
	if absf(chip_w - 34.0) > 0.6:
		err = "the chip %.1f CSS px wide (want 34)" % chip_w
	var mid := (chip["c"] as Vector2).x * k
	if absf(mid - (w - 116.0)) > 0.6:
		err = "the row centred at %.1f (want W − 116)" % mid
	var left := ((c1["c"] as Vector2).x - float(c1["half"]) - float(c1["r_art"])) * k
	var right := ((c2["c"] as Vector2).x + float(c2["half"]) + float(c2["r_art"])) * k
	if absf(right - left - 194.0) > 0.8:
		err = "the row %.1f CSS px wide (want 194)" % (right - left)
	var row_bottom := ((c1["c"] as Vector2).y + float(c1["r_art"])) * k
	var top_row := ((tc._btn["skill2"]["c"] as Vector2).y - float(tc._btn["skill2"]["r_art"])) * k
	if absf(top_row - row_bottom - 10.0) > 0.6:
		err = "the row's bottom %.1f CSS px above the top row (want 10)" % (top_row - row_bottom)
	# a touch on the chip: no press
	tc._down(7, chip["c"])
	if tc.input.peek("cond_more") or String(tc._touch.get(7, {}).get("role", "")) == "button":
		err = "the upright chip took a touch"
	_free(tc)
	TouchControls.style = was
	return err


func test_turning_the_phone_lets_go_of_what_was_held() -> String:
	var tc := _controls(Vector2(1726, 720), 0.5)
	var stick: Vector2 = tc._btn["stick"]["c"]
	tc._down(0, stick)
	tc._drag(0, stick + Vector2(60, -40), Vector2(60, -40))
	tc._down(1, tc._btn["attack"]["c"])
	var err := ""
	if tc.input.touch_move == Vector2.ZERO or not tc.input.is_held("attack"):
		err = "the stick and ATTACK were not held before the turn"
	tc.size = PHONE
	tc.css_override = CSS
	tc._layout()
	if err == "":
		if tc.input.touch_move != Vector2.ZERO or tc.input.touch_rim:
			err = "the stick still moves him after the turn"
		elif tc.input.is_held("attack"):
			err = "ATTACK is still held after the turn"
		elif not tc._touch.is_empty() or tc._stick_index != -1:
			err = "touches from the other layout are still held"
	# the press made before the turn stays in the buffer: the strike it began runs on
	if err == "" and not tc.input.peek("attack"):
		err = "the press made before the turn was dropped"
	_free(tc)
	return err


func test_the_upright_hud_row() -> String:
	var hud := CombatHud.new()
	_tree().root.add_child(hud)
	hud.size = PHONE
	hud.layout(true, CSS, Vector4.ZERO)
	var r := hud.rects()
	var err := ""
	var m: Rect2 = r["menu"]
	var mc := Rect2(m.position * CSS, m.size * CSS)
	if mc.position.distance_to(Vector2(10, 10)) > 0.6 or mc.size.distance_to(Vector2(64, 40)) > 0.6:
		err = "MENU at %s CSS px (want 10, 10, 64 × 40)" % mc
	var p: Rect2 = r["player"]
	if absf(p.position.x * CSS - 84.0) > 0.6 or absf(p.size.x * CSS - 100.0) > 0.6:
		err = "his bar from %.1f, %.1f wide (want 84, 100)" % [p.position.x * CSS, p.size.x * CSS]
	var t: Rect2 = r["target"]
	if absf(t.position.x * CSS - 194.0) > 0.6 or absf(t.size.x * CSS - 184.0) > 0.6:
		err = "the target's box from %.1f, %.1f wide (want 194, 184)" % [t.position.x * CSS, t.size.x * CSS]
	if t.end.x * CSS > 390.0 - 10.0 + 0.6:
		err = "the target's box ends %.1f CSS px from the right edge (want 10)" % (390.0 - t.end.x * CSS)
	if t.position.y * CSS < 10.0 - 0.6 or t.end.y > m.end.y + 0.5:
		err = "the target's name and bar leave the row"
	if absf((p.position.y + p.size.y * 0.5) - (m.position.y + m.size.y * 0.5)) > 0.6:
		err = "his bar is not level with MENU's middle"
	hud.layout(false, 0.5, Vector4.ZERO)
	var back: Dictionary = hud.rects()
	if (back["menu"] as Rect2) != Rect2(28, 24, 160, 64) or (back["player"] as Rect2).size.x != 240.0:
		err = "turned back, the HUD is not as approved sideways"
	hud.free()
	return err


## A rig framing him at the origin and the automaton `apart` m straight ahead, upright, settled.
func _rig(apart: float) -> Dictionary:
	var root := _tree().root
	var player := Node3D.new()
	root.add_child(player)
	var foe := Node3D.new()
	root.add_child(foe)
	foe.global_position = Vector3(0, 0, -apart)
	var rig := CameraRig.new()
	rig.target = player
	root.add_child(rig)
	rig.portrait = true
	rig.screen = PHONE
	rig.css = CSS
	rig.hud_bottom = 50.0 / CSS
	rig.yaw = 0.0
	rig.focus = foe
	rig.mode = CameraRig.Mode.COMBAT
	rig.settle()
	return {"rig": rig, "player": player, "foe": foe}


func _done(d: Dictionary) -> void:
	for k: String in ["rig", "player", "foe"]:
		(d[k] as Node).free()


## Where world point `p` falls on the upright screen for the rig's camera (fraction of the height from the top; x px).
static func _on_screen(rig: CameraRig, p: Vector3) -> Vector2:
	var l := rig.cam.global_transform.affine_inverse() * p
	var tv := tan(deg_to_rad(rig.cam.fov) * 0.5)
	var th := tv * PHONE.x / PHONE.y
	return Vector2((l.x / (-l.z * th) + 1.0) * 0.5 * PHONE.x, (1.0 - l.y / (-l.z * tv)) * 0.5)


func test_upright_b_draws_back_as_they_part() -> String:
	var err := ""
	for row: Array in [[3.0, 8.2], [5.5, 8.2], [7.0, 8.74], [9.0, 9.46], [10.5, 10.0]]:
		var d := _rig(float(row[0]))
		var rig: CameraRig = d["rig"]
		var base := CameraRig.P_NEAR + rig.far_pull
		if absf(base - float(row[1])) > 0.011:
			err = "%.1f m apart: B's distance %.2f m (want %.2f)" % [row[0], base, row[1]]
		if rig.distance() > CameraRig.P_DIST_MAX + 0.001 or absf(rig.cam.fov - 52.0) > 0.01 or absf(rig.elevation() - 32.0) > 0.01:
			err = "%.1f m apart: %.2f m, %.1f°, pitch %.1f° (want ≤ 10.4 m, 52°, 32°)" % [row[0], rig.distance(), rig.cam.fov, rig.elevation()]
		_done(d)
		if err != "":
			break
	return err


func test_upright_the_approved_scene_is_composed_as_gpt_set() -> String:
	var d := _rig(2.5)
	var rig: CameraRig = d["rig"]
	var feet := _on_screen(rig, Vector3(0, 0, 0))
	var head := _on_screen(rig, Vector3(0, 1.68, -2.5)) # (the automaton's head: its crown 1.8 m less 0.12)
	var crown := _on_screen(rig, Vector3(0, 1.8, -2.5))
	var err := ""
	if feet.y < 0.50 or feet.y > 0.53:
		err = "his feet %.1f %% from the top (want 50–53 %%)" % (feet.y * 100.0)
	elif head.y < 0.20 or head.y > 0.23:
		err = "the automaton's head %.1f %% from the top (want 20–23 %%)" % (head.y * 100.0)
	elif crown.y * PHONE.y * CSS < 50.0 + 24.0:
		err = "the automaton's crown %.1f CSS px from the top (want at least 24 below the HUD's 50)" % (crown.y * PHONE.y * CSS)
	elif rig.guard > 0.001:
		err = "the guard added %.2f m in the approved scene" % rig.guard
	_done(d)
	return err


func test_upright_exploring_keeps_his_feet_where_the_fight_puts_them() -> String:
	var d := _rig(2.5)
	var rig: CameraRig = d["rig"]
	rig.focus = null
	rig.mode = CameraRig.Mode.EXPLORATION
	rig.settle()
	var feet := _on_screen(rig, Vector3(0, 0, 0))
	var err := ""
	if absf(rig.distance() - 8.8) > 0.01 or absf(rig.cam.fov - 55.0) > 0.01 or absf(rig.elevation() - 35.0) > 0.01:
		err = "exploring at %.2f m, %.1f°, pitch %.1f° (want 8.8 m, 55°, 35°)" % [rig.distance(), rig.cam.fov, rig.elevation()]
	elif feet.y < 0.50 or feet.y > 0.55:
		err = "exploring, his feet %.1f %% from the top (want about the fight's 52–53 %%)" % (feet.y * 100.0)
	_done(d)
	return err


func test_upright_the_assist_never_turns() -> String:
	var d := _rig(2.5)
	var rig: CameraRig = d["rig"]
	var circles: Array[Vector3] = [Vector3(PHONE.x * 0.5, PHONE.y * 0.3, 2000.0)] # (a control over the whole screen)
	var none: Array[Rect2] = []
	rig.set_controls(circles, none, CSS)
	var yaw0 := rig.yaw
	for i in 60:
		rig._update(1.0 / 30.0, false)
	var err := ""
	if rig.assists > 0 or absf(rig.yaw - yaw0) > 0.0001:
		err = "upright, the assist turned the camera %.2f°" % rad_to_deg(rig.yaw - yaw0)
	_done(d)
	return err


## (GPT's option A) A rig upright with the controls' boxes and the HUD's row as on the iPhone 14.
func _rig_far(apart: float) -> Dictionary:
	var d := _rig(apart)
	var rig: CameraRig = d["rig"]
	var tc := _controls(PHONE, CSS)
	rig.feet_keepout = tc.primary_boxes()
	_free(tc)
	rig.settle()
	return d


func test_upright_the_far_band_keeps_both_margins() -> String:
	var err := ""
	# (separation, GPT's calibration: the pull back, the aim's lowering)
	for row: Array in [[9.0, 0.0, 0.0], [9.5, 0.10, 0.04], [10.0, 0.25, 0.08], [10.5, 0.40, 0.13]]:
		var d := _rig_far(float(row[0]))
		var rig: CameraRig = d["rig"]
		var feet := _on_screen(rig, Vector3(0, 0, 0)).y * PHONE.y
		var crown := _on_screen(rig, Vector3(0, 1.9, -float(row[0]))).y * PHONE.y # (its framing box's top)
		var top := INF
		for r: Rect2 in rig.feet_keepout:
			if r.position.x < PHONE.x * 0.5 + 40.0 and r.end.x > PHONE.x * 0.5 - 40.0:
				top = minf(top, r.position.y)
		var feet_gap := (top - feet) * CSS
		var crown_gap := crown * CSS - 50.0
		if feet_gap < 20.0 - 0.3:
			err = "%.1f m apart: his feet %.1f CSS px above the controls (want ≥ 20)" % [row[0], feet_gap]
		elif crown_gap < 24.0 - 0.3:
			err = "%.1f m apart: the target's crown %.1f CSS px below the HUD (want ≥ 24)" % [row[0], crown_gap]
		elif absf(rig.guard - float(row[1])) > 0.051 or absf(rig.drop - float(row[2])) > 0.021:
			err = "%.1f m apart: pulled back %.2f m and the aim lowered %.2f m (GPT's calibration: %.2f, %.2f)" % [row[0],
				rig.guard, rig.drop, row[1], row[2]]
		_done(d)
		if err != "":
			break
	if err == "":
		var near := _rig_far(2.5)
		var rig: CameraRig = near["rig"]
		if rig.guard > 0.001 or rig.drop > 0.001:
			err = "the approved scene moved: pulled back %.2f m, the aim lowered %.2f m" % [rig.guard, rig.drop]
		_done(near)
	return err


func test_upright_the_controls_and_hud_fit_other_phones() -> String:
	var was := TouchControls.style
	TouchControls.style = "icons"
	var err := ""
	# (CSS px upright: a small Android, an iPhone SE in Safari, the iPhone 14, a Pixel 7, an iPhone Pro Max)
	for phone: Vector2 in [Vector2(360, 640), Vector2(375, 548), Vector2(390, 664), Vector2(412, 839), Vector2(430, 739)]:
		var scale := minf(phone.x / 720.0, phone.y / 1280.0)
		var canvas := (phone / scale).round()
		var tc := _controls(canvas, scale)
		tc.set_conditional("cond1", "COUNTER", true, 1.0)
		tc.set_conditional("cond2", "EXECUTE", true, 1.0)
		tc.set_waiting(1)
		var areas: Array = tc.hit_areas()
		for i in areas.size():
			var a: Dictionary = areas[i]
			if not Rect2(Vector2.ZERO, canvas).encloses(a["box"]):
				err = "%s: %s leaves the screen" % [phone, a["key"]]
			if float(a["across"]) * scale < 43.9:
				err = "%s: %s's hit area %.1f CSS px" % [phone, a["key"], float(a["across"]) * scale]
			for j in range(i + 1, areas.size()):
				var o: Dictionary = areas[j]
				if TouchControls._gap(a, o) < float(a["r"]) + float(o["r"]) - 0.01:
					err = "%s: %s's and %s's hit areas overlap" % [phone, a["key"], o["key"]]
		var chip: Dictionary = tc._btn["more"]
		if (chip["c"] as Vector2).y - float(chip["r_art"]) < tc.top_band():
			err = "%s: the conditional row reaches the HUD's row" % phone
		_free(tc)
		var hud := CombatHud.new()
		_tree().root.add_child(hud)
		hud.size = canvas
		hud.layout(true, scale, Vector4.ZERO)
		var r: Dictionary = hud.rects()
		for k: String in r:
			var q: Rect2 = r[k]
			if q.position.x < 0.0 or q.end.x * scale > phone.x - 10.0 + 0.6:
				err = "%s: the HUD's %s leaves the row (to %.1f of %d CSS px)" % [phone, k, q.end.x * scale, int(phone.x)]
		hud.free()
		if err != "":
			break
	TouchControls.style = was
	return err


## His feet above the primary controls under his framing box, and the target's framing box's top below the HUD's
## row (CSS px) — as the recordings' log measures them on the screen.
static func _margins(rig: CameraRig, he: Node3D, it: Node3D) -> Vector2:
	var b := rig.cam.global_transform.basis
	var x0 := INF
	var x1 := -INF
	var bottom := -INF
	for p: Vector3 in CameraRig.framing_points(he, b):
		var s := _on_screen(rig, p)
		x0 = minf(x0, s.x)
		x1 = maxf(x1, s.x)
		bottom = maxf(bottom, s.y * PHONE.y)
	var feet := INF
	for r: Rect2 in rig.feet_keepout:
		if r.position.x < x1 and r.end.x > x0:
			feet = minf(feet, (r.position.y - bottom) * CSS)
	var top := INF
	for p: Vector3 in CameraRig.framing_points(it, b):
		top = minf(top, _on_screen(rig, p).y * PHONE.y)
	return Vector2(feet, (top - rig.hud_bottom) * CSS)


func test_upright_walking_jogging_running_away_the_margins_hold_every_frame() -> String:
	# (GPT's M4.3-P: the margins are hard constraints — never broken by easing or speed; he walks, jogs and sprints
	# away from the target standing still; the framing let go at 10.5 m apart, as the arena does, and a second more —
	# his feet held there too, GPT's F; the aim along the line of sight with him at once, GPT's C)
	for row: Array in [[1.9, 0.06], [5.2, 0.13], [7.8, 0.19]]:
		var speed := float(row[0])
		var d := _rig_far(8.0)
		var rig: CameraRig = d["rig"]
		var he: Node3D = d["player"]
		var foe: Node3D = d["foe"]
		var unsolved := rig.unsolved
		var dt := 1.0 / 30.0
		var last := rig.distance()
		var after := -1.0
		var err := ""
		while after < 1.0:
			he.global_position.z += speed * dt
			var s := he.global_position.z - foe.global_position.z
			if rig.focus != null and s > 10.5:
				rig.focus = null
				rig.mode = CameraRig.Mode.EXPLORATION
				after = 0.0
			elif after >= 0.0:
				after += dt
			rig._update(dt, false)
			var m := _margins(rig, he, foe)
			var at := "%.2f m apart, %s (the camera %.2f m back, the aim lowered %.3f m)" % [s,
				"framed" if rig.focus else "let go", rig.distance(), rig.drop]
			if m.x < 20.0 - 0.25:
				err = "away at %.1f m/s, his feet came to %.1f CSS px over the controls at %s (want ≥ 20)" % [speed, m.x, at]
			elif rig.focus and s >= 9.0 and m.y < 24.0 - 0.25:
				err = "away at %.1f m/s, the target's crown came to %.1f CSS px under the HUD at %s (want ≥ 24)" % [speed,
					m.y, at]
			elif rig.focus and (rig.distance() > CameraRig.P_DIST_MAX + 0.001 or rig.drop > CameraRig.P_DROP_MAX + 0.001):
				err = "away at %.1f m/s, past the approved bounds at %s (≤ 10.4 m, ≤ 0.15 m)" % [speed, at]
			elif rig.focus and absf(rig.distance() - last) > float(row[1]):
				err = "away at %.1f m/s, the camera's distance moved %.3f m in one frame at %s (want ≤ %.2f)" % [speed,
					absf(rig.distance() - last), at, row[1]]
			elif rig.unsolved != unsolved:
				err = "away at %.1f m/s, a frame the hold could not solve at %s" % [speed, at]
			if err != "":
				break
			last = rig.distance()
		_done(d)
		if err != "":
			return err
	return ""


func test_upright_walking_jogging_running_in_the_bar_waits_for_the_crown_and_nothing_snaps() -> String:
	# (GPT's M4.3-P D) from 12 m away, exploring, in to 6 m: the framing taken at 9 m eases as approved — the hold adds
	# nothing there — and the target's bar may show once its crown is 24 px clear (0.10–0.17 s, never more than 0.5);
	# from then on its crown held, his feet held throughout (F)
	for speed: float in [1.9, 5.2, 7.8]:
		var d := _rig_far(12.0)
		var rig: CameraRig = d["rig"]
		var he: Node3D = d["player"]
		var foe: Node3D = d["foe"]
		rig.focus = null
		rig.mode = CameraRig.Mode.EXPLORATION
		rig.settle()
		var dt := 1.0 / 30.0
		var framed := -1.0
		var live := -1.0
		var err := ""
		while he.global_position.z - foe.global_position.z > 6.0:
			he.global_position.z -= speed * dt
			var s := he.global_position.z - foe.global_position.z
			if rig.focus == null and s <= 9.0:
				rig.focus = foe
				rig.mode = CameraRig.Mode.COMBAT
				framed = 0.0
			elif framed >= 0.0:
				framed += dt
			rig._update(dt, false)
			if live < 0.0 and rig.crown_clear_for(foe):
				live = framed
			var m := _margins(rig, he, foe)
			if m.x < 20.0 - 0.25:
				err = "in at %.1f m/s, his feet came to %.1f CSS px over the controls %.2f m apart" % [speed, m.x, s]
			elif live >= 0.0 and m.y < 24.0 - 0.25:
				err = "in at %.1f m/s, with its bar free to show the crown came to %.1f CSS px under the HUD %.2f m apart" % [
					speed, m.y, s]
			elif rig.held > 0.02:
				err = "in at %.1f m/s, the camera snapped %.2f m back %.2f m apart" % [speed, rig.held, s]
			if err != "":
				break
		_done(d)
		if err != "":
			return err
		if live < 0.0 or live > 0.25:
			return "in at %.1f m/s, the bar waited %.2f s for the crown (want 0.10–0.17 s, never more than 0.5)" % [speed, live]
	return ""


func test_upright_in_combat_the_aim_follows_him_along_the_line_of_sight_at_once() -> String:
	# (GPT's M4.3-P C) jogging away, the aim is where it goes along the camera's line of sight; across it eases as
	# before; sideways (A2) nothing changed
	var err := ""
	for up: bool in [true, false]:
		var d := _rig_far(5.0)
		var rig: CameraRig = d["rig"]
		var he: Node3D = d["player"]
		rig.portrait = up
		rig.settle()
		for i in 20:
			he.global_position.z += 5.2 / 30.0
			rig._update(1.0 / 30.0, false)
		var goal := he.global_position.lerp(rig._lean_at, rig._lean) + Vector3(0, rig._height - rig.drop, 0)
		var along := absf(goal.z - rig._pos.z)
		for i in 20:
			he.global_position.x += 5.2 / 30.0
			rig._update(1.0 / 30.0, false)
		goal = he.global_position.lerp(rig._lean_at, rig._lean) + Vector3(0, rig._height - rig.drop, 0)
		var across := absf(goal.x - rig._pos.x)
		_done(d)
		if up and (along > 0.005 or across < 0.2):
			err = "upright, the aim %.3f m behind along the line of sight (want 0) and %.3f m across (want its easing's)" % [
				along, across]
		elif not up and along < 0.2:
			err = "sideways, the aim's easing along the line of sight changed (%.3f m behind)" % along
		if err != "":
			break
	return err
