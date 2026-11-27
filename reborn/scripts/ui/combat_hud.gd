class_name CombatHud
extends Control
## The arena's heads-up display (M3, GPT: room for the player's health, the target's health, cooldowns and prompts;
## the developer's notes off the gameplay screen):
##   - the player's health, top left beside MENU;
##   - the current target's name and health, top centre — shown while the player is near it and for a few seconds
##     after a blow; a pale chip shows the damage just taken, then drains;
##   - one line for short contextual prompts under it;
##   - only with ?qa=1 (the developer's view): a line of notes and the frame rate (also with Settings ▸ Show FPS).
## The skills' cooldowns will sit on their own buttons (M4). It shows what it is told; it decides nothing.
## Held upright (M4.3-P, GPT's decisions) the top is one compact row under the safe top edge, in CSS px: 10 margin, MENU
## 64 × 40 (the arena's button, placed from menu_rect()), 10, his health 100 wide (its numbers inside), 10, the
## target's name over its 184 wide bar, the bars level with MENU's middle; the prompt under the row. Sideways is as
## before.

const BAR_W := 360.0
const BAR_H := 22.0
const PLAYER_W := 240.0
const TARGET_LINGER := 4.0 ## s the target's bar stays after the last blow when the player walks away
## (M4.3-P) the upright row, CSS px
const P_MARGIN := 10.0
const P_GAP := 10.0
const P_MENU := Vector2(64, 40)
const P_PLAYER_W := 100.0
const P_TARGET_W := 184.0

var _player_box: Control
var _player_back: Panel
var _player_fill: ColorRect
var _player_text: Label
var _target_bar: Control
var _target_back: Panel
var _player_w := PLAYER_W
var _bar_w := BAR_W
var _portrait := false
var _menu_rect := Rect2(28, 24, 160, 64)
var _target_at := Vector2.ZERO ## (upright) the target box's top left
var _target_box: Control
var _target_name: Label
var _target_fill: ColorRect
var _target_chip: ColorRect
var _target_text: Label
var _prompt: Label
var _note: Label
var _fps: Label
var _hp := 0
var _max := 1
var _chip := 0.0
var _chip_wait := 0.0
var _near := false
var _linger := 0.0
var _held_back := false
var _prompt_t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_player()
	_build_target()
	_prompt = UiTheme.label("", 22, UiTheme.TEXT, true)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_color_override("font_outline_color", Color(0.07, 0.05, 0.1, 0.9))
	_prompt.add_theme_constant_override("outline_size", 6)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_prompt.offset_left = -460
	_prompt.offset_right = 460
	_prompt.offset_top = 70
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.modulate.a = 0.0
	add_child(_prompt)
	_note = UiTheme.label("", 16, UiTheme.TEXT_DIM)
	_note.position = Vector2(212, 62)
	_note.visible = QA.enabled and not Game.device_test # (the device test's overlay takes the top band: as David sees it)
	add_child(_note)
	_fps = UiTheme.label("", 22, UiTheme.GOLD, true)
	_fps.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_fps.offset_left = -180
	_fps.offset_top = 40
	_fps.offset_right = -32
	_fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps.visible = (Game.show_fps or QA.enabled) and not Game.device_test # (the device test shows its own)
	add_child(_fps)


## (QA, M4.2-A's comparison shots) the developer's notes and the frame rate off — the HUD as a player sees it — or back.
func set_dev_text(on: bool) -> void:
	_note.visible = on and QA.enabled and not Game.device_test
	_fps.visible = on and (Game.show_fps or QA.enabled) and not Game.device_test


var _php := 0
var _pmax := 1


func set_player_hp(value: int, total: int) -> void:
	_php = value
	_pmax = maxi(total, 1)
	_player_fill.size.x = (_player_w - 8.0) * clampf(float(value) / float(_pmax), 0.0, 1.0)
	_player_text.text = "%d / %d" % [value, total]


## (M4.3-P) Laid out for the phone as it is held: `portrait` upright, `css` CSS px per canvas px, `inset` the safe
## area's (left, top, right, bottom) in canvas px. Sideways: the approved layout, unchanged.
func layout(portrait: bool, css: float, inset: Vector4) -> void:
	_portrait = portrait
	var k := 1.0 / maxf(css, 0.01)
	if portrait:
		var top := inset.y + P_MARGIN * k
		var left := inset.x + P_MARGIN * k
		_menu_rect = Rect2(left, top, P_MENU.x * k, P_MENU.y * k)
		_player_w = P_PLAYER_W * k
		# (a phone narrower than 390 CSS px: the target's bar takes what the row leaves — 156 px at 360)
		var room := (size.x - inset.x - inset.z) * css - P_MARGIN - P_MENU.x - P_GAP - P_PLAYER_W - P_GAP - P_MARGIN
		_bar_w = clampf(room, 120.0, P_TARGET_W) * k if size.x > 0.0 else P_TARGET_W * k
		var bar_y := top + P_MENU.y * 0.5 * k - BAR_H * 0.5
		_player_box.position = Vector2(left + (P_MENU.x + P_GAP) * k, bar_y)
		_target_at = Vector2(left + (P_MENU.x + P_GAP + P_PLAYER_W + P_GAP) * k, bar_y - 24.0)
		_target_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_target_box.position = _target_at
		_target_box.size = Vector2(_bar_w, 24.0 + BAR_H)
		var below := inset.y + (P_MARGIN + P_MENU.y + 6.0) * k
		_prompt.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_prompt.position = Vector2(left, below)
		_prompt.size = Vector2(size.x - inset.x - inset.z - 2.0 * P_MARGIN * k, 32.0)
		_note.position = Vector2(left, below + 34.0)
		_fps.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_fps.position = Vector2(size.x - inset.z - P_MARGIN * k - 148.0, below)
		_fps.size = Vector2(148.0, 30.0)
	else:
		_menu_rect = Rect2(28, 24, 160, 64)
		_player_w = PLAYER_W
		_bar_w = BAR_W
		_player_box.position = Vector2(212, 30)
		_target_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_target_box.offset_left = -BAR_W * 0.5
		_target_box.offset_right = BAR_W * 0.5
		_target_box.offset_top = 10
		_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_prompt.offset_left = -460
		_prompt.offset_right = 460
		_prompt.offset_top = 70
		_note.position = Vector2(212, 62)
		_fps.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		_fps.offset_left = -180
		_fps.offset_top = 40
		_fps.offset_right = -32
	_player_back.size = Vector2(_player_w, BAR_H)
	_player_text.size = Vector2(_player_w, BAR_H)
	_target_name.size = Vector2(_bar_w, 20)
	_target_back.size = Vector2(_bar_w, BAR_H)
	_target_text.size = Vector2(_bar_w, BAR_H)
	_target_fill.size.y = BAR_H - 8.0
	_target_chip.size.y = BAR_H - 8.0
	set_player_hp(_php, _pmax)
	_refresh_target()


## Where the arena's MENU button goes (canvas px): sideways its approved place; upright the row's first 64 × 40.
func menu_rect() -> Rect2:
	return _menu_rect


func set_target(display_name: String, hp: int, total: int) -> void:
	_target_name.text = display_name.to_upper()
	_hp = hp
	_max = maxi(total, 1)
	_chip = float(hp)
	_refresh_target()


## The target's health changed: a loss leaves a chip that drains after a moment; a refill shows at once.
func on_target_hp(hp: int, total: int) -> void:
	_max = maxi(total, 1)
	if hp < _hp:
		_chip_wait = 0.35
		_linger = TARGET_LINGER
	else:
		_chip = float(hp)
	_hp = hp
	_refresh_target()


## Whether the player is close enough to the target for its bar to show.
func set_near(near: bool) -> void:
	_near = near


## (M4.3-P, GPT's D) Upright, while the framing has not yet brought a newly framed target's crown clear: its slot stays
## empty (a bar still lingering is taken off at once); afterwards it fades in as always.
func hold_back(on: bool) -> void:
	_held_back = on


## Where the target's name and bar sit (canvas px, whether shown or not) — the camera keeps the target off it (GPT's
## v2.5).
func target_rect() -> Rect2:
	if _portrait:
		return Rect2(_target_at, Vector2(_bar_w, 24.0 + BAR_H))
	return Rect2(size.x * 0.5 - BAR_W * 0.5, 10.0, BAR_W, 24.0 + BAR_H)


## (Tests and QA) the HUD's pieces now, canvas px: MENU's place, his bar, the target's box (name and bar).
func rects() -> Dictionary:
	return {"menu": _menu_rect, "player": Rect2(_player_box.position, Vector2(_player_w, BAR_H)), "target": target_rect()}


## (QA) whether the target's name and bar are on the screen now.
func target_shown() -> bool:
	return _target_box.modulate.a > 0.05


## The target is gone (defeated): the bar fades now, without lingering (GPT's v2.1: clear when dead).
func clear_target() -> void:
	_near = false
	_linger = 0.0


func prompt(text: String, seconds: float = 2.5) -> void:
	_prompt.text = text
	_prompt_t = seconds


func set_note(text: String) -> void:
	_note.text = text


func _process(delta: float) -> void:
	if _chip_wait > 0.0:
		_chip_wait -= delta
	elif _chip > _hp:
		_chip = move_toward(_chip, _hp, maxf(60.0, (_chip - _hp) * 4.0) * delta)
		_refresh_target()
	_linger = maxf(0.0, _linger - delta)
	var show := _near or _linger > 0.0
	if _held_back:
		_target_box.modulate.a = 0.0
	else:
		_target_box.modulate.a = move_toward(_target_box.modulate.a, 1.0 if show else 0.0, delta * 4.0)
	_prompt_t -= delta
	_prompt.modulate.a = move_toward(_prompt.modulate.a, 1.0 if _prompt_t > 0.0 else 0.0, delta * 5.0)
	if _fps.visible:
		_fps.text = "%d FPS" % Engine.get_frames_per_second()


func _refresh_target() -> void:
	var w := _bar_w - 8.0
	_target_fill.size.x = w * clampf(float(_hp) / float(_max), 0.0, 1.0)
	_target_chip.size.x = w * clampf(_chip / float(_max), 0.0, 1.0)
	_target_text.text = "%d / %d" % [_hp, _max]


func _build_player() -> void:
	var box := Control.new()
	box.position = Vector2(212, 30)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_player_box = box
	_player_back = _back(PLAYER_W)
	box.add_child(_player_back)
	_player_fill = _fill(UiTheme.CRIMSON, PLAYER_W)
	box.add_child(_player_fill)
	_player_text = _bar_text(PLAYER_W)
	box.add_child(_player_text)


func _build_target() -> void:
	_target_box = Control.new()
	_target_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_target_box.offset_left = -BAR_W * 0.5
	_target_box.offset_right = BAR_W * 0.5
	_target_box.offset_top = 10
	_target_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_box.modulate.a = 0.0
	add_child(_target_box)
	_target_name = UiTheme.label("", 15, UiTheme.TEXT_DIM, true)
	_target_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_target_name.size = Vector2(BAR_W, 20)
	_target_box.add_child(_target_name)
	var bar := Control.new()
	bar.position = Vector2(0, 24)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_box.add_child(bar)
	_target_bar = bar
	_target_back = _back(BAR_W)
	bar.add_child(_target_back)
	_target_chip = _fill(Color(UiTheme.TEXT, 0.75), BAR_W)
	bar.add_child(_target_chip)
	_target_fill = _fill(UiTheme.ACCENT, BAR_W)
	bar.add_child(_target_fill)
	_target_text = _bar_text(BAR_W)
	bar.add_child(_target_text)


func _back(w: float) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UiTheme.box(Color(0.07, 0.06, 0.11, 0.8), UiTheme.GOLD_DIM, 6, 2, 0.0, 0.0))
	p.size = Vector2(w, BAR_H)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _fill(c: Color, w: float) -> ColorRect:
	var r := ColorRect.new()
	r.color = c
	r.position = Vector2(4, 4)
	r.size = Vector2(w - 8.0, BAR_H - 8.0)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _bar_text(w: float) -> Label:
	var l := UiTheme.label("", 14, UiTheme.TEXT, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(w, BAR_H)
	l.add_theme_color_override("font_outline_color", Color(0.07, 0.05, 0.1, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
