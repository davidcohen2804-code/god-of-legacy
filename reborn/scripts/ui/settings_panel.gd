class_name SettingsPanel
extends Control
## The settings window (graphics quality, sound, camera sensitivity, fps counter), saved by Game.
## Held upright (M4.3-P, GPT's decisions) one column — each setting's name over its control — scrolling vertically when
## taller than the screen; turned, it re-lays itself.

signal closed

const P_MARGIN := 24.0 ## px round the window, upright

var _sens_value: Label
var _sound_value: Label
var _panel: PanelContainer
var _scroll: ScrollContainer
var _col: VBoxContainer
var _rows: Array[BoxContainer] = []
var _portrait := false
var _laid := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 0)
	panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, UiTheme.GOLD_DIM, 20, 2, 40.0, 32.0))
	center.add_child(panel)
	_panel = panel
	# (upright the column scrolls when taller than the screen; sideways it never needs to)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	_scroll = scroll
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)
	_col = col
	col.add_child(UiTheme.title("SETTINGS", 44, 3))

	var quality := OptionButton.new()
	for i in Game.QUALITY_NAMES.size():
		quality.add_item(Game.QUALITY_NAMES[i], i)
	quality.selected = Game.quality
	quality.custom_minimum_size = Vector2(240, 64)
	quality.item_selected.connect(func(i: int) -> void: Game.set_setting("quality", i))
	col.add_child(_row("Graphics quality", quality))
	QA.register("settings_quality", quality)

	var sound := HSlider.new()
	sound.min_value = 0
	sound.max_value = 100
	sound.step = 5
	sound.value = roundf(Game.sound_volume * 100.0)
	sound.custom_minimum_size = Vector2(260, 48)
	sound.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_sound_value = UiTheme.label("%d%%" % int(sound.value), 24, UiTheme.GOLD, true)
	_sound_value.custom_minimum_size = Vector2(70, 0)
	sound.value_changed.connect(_on_sound)
	var sound_box := HBoxContainer.new()
	sound_box.add_theme_constant_override("separation", 16)
	sound_box.add_child(sound)
	sound_box.add_child(_sound_value)
	col.add_child(_row("Sound", sound_box))

	var sens := HSlider.new()
	sens.min_value = 0.3
	sens.max_value = 3.0
	sens.step = 0.1
	sens.value = Game.camera_sensitivity
	sens.custom_minimum_size = Vector2(260, 48)
	sens.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_sens_value = UiTheme.label("%.1f×" % Game.camera_sensitivity, 24, UiTheme.GOLD, true)
	_sens_value.custom_minimum_size = Vector2(70, 0)
	sens.value_changed.connect(_on_sensitivity)
	var sens_box := HBoxContainer.new()
	sens_box.add_theme_constant_override("separation", 16)
	sens_box.add_child(sens)
	sens_box.add_child(_sens_value)
	col.add_child(_row("Camera sensitivity", sens_box))

	var fps := CheckButton.new()
	fps.button_pressed = Game.show_fps
	fps.toggled.connect(func(on: bool) -> void: Game.set_setting("show_fps", on))
	col.add_child(_row("Show FPS", fps))

	var close := Button.new()
	close.text = "CLOSE"
	close.custom_minimum_size = Vector2(260, 80)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(close_panel)
	col.add_child(close)
	QA.register("settings_close", close)
	resized.connect(_relayout)
	_relayout()


## (M4.3-P) Sideways as approved; upright one column — the name over its control, the controls the window's width — and
## the window scrolls when taller than the screen leaves.
func _relayout() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var up := size.y > size.x
	if _laid and up == _portrait:
		if up:
			_fit_height()
		return
	_laid = true
	_portrait = up
	for row in _rows:
		row.vertical = up
		row.add_theme_constant_override("separation", 10 if up else 24)
		var ctl := row.get_child(1) as Control
		ctl.size_flags_horizontal = Control.SIZE_EXPAND_FILL if up else Control.SIZE_FILL
		if ctl is HBoxContainer:
			(ctl.get_child(0) as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL if up else Control.SIZE_FILL
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if up else ScrollContainer.SCROLL_MODE_DISABLED
	if up:
		_panel.custom_minimum_size = Vector2(size.x - 2.0 * P_MARGIN, 0)
		_fit_height()
	else:
		_panel.custom_minimum_size = Vector2(680, 0)
		_scroll.custom_minimum_size = Vector2.ZERO


func _fit_height() -> void:
	_panel.custom_minimum_size.x = size.x - 2.0 * P_MARGIN
	var room := size.y - 2.0 * P_MARGIN - 2.0 * 32.0
	_scroll.custom_minimum_size = Vector2(0, minf(_col.get_combined_minimum_size().y, room))


func open() -> void:
	visible = true
	QA.flag("settings_open", true)


func close_panel() -> void:
	visible = false
	QA.flag("settings_open", false)
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close_panel()
		get_viewport().set_input_as_handled()


func _on_sound(v: float) -> void:
	Game.set_setting("sound_volume", v / 100.0)
	_sound_value.text = "%d%%" % int(v)


func _on_sensitivity(v: float) -> void:
	Game.set_setting("camera_sensitivity", v)
	_sens_value.text = "%.1f×" % v


func _row(text: String, control: Control) -> BoxContainer:
	var row := BoxContainer.new() # (a plain box: it lies sideways and turns upright — M4.3-P)
	_rows.append(row)
	row.add_theme_constant_override("separation", 24)
	var l := UiTheme.label(text, 26, UiTheme.TEXT_DIM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	row.add_child(control)
	return row
