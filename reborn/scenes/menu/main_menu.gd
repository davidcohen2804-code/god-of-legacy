extends Control
## Main menu: the GOD OF LEGACY logo, Play and Settings (touch, mouse, keyboard or gamepad).
## Held upright (M4.3-P, GPT's decisions: almost as it is) the logo narrows to the screen's width, a margin kept.

const TITLE_SIZE := 100
const TITLE_MARGIN := 40.0 ## px either side, upright

var _settings: SettingsPanel
var _title: Label


func _ready() -> void:
	theme = UiTheme.build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(Backdrop.new())

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 10)
	center.add_child(col)

	_title = UiTheme.title("GOD OF LEGACY", TITLE_SIZE, 5)
	col.add_child(_title)
	var sub := UiTheme.title("REBORN", 30, 18)
	sub.add_theme_color_override("font_color", UiTheme.ACCENT)
	col.add_child(sub)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 46)
	col.add_child(gap)

	var buttons := VBoxContainer.new()
	buttons.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	buttons.add_theme_constant_override("separation", 22)
	col.add_child(buttons)
	var play := _button("PLAY", _on_play)
	buttons.add_child(play)
	var settings := _button("SETTINGS", _on_settings)
	buttons.add_child(settings)
	QA.register("play", play)
	QA.register("settings", settings)

	if QA.enabled:
		# (the developer's label: only with ?qa=1 — GPT's v2.1)
		var ver := UiTheme.label("Vertical slice · M1", 20, UiTheme.TEXT_DIM)
		ver.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		ver.offset_left = -330
		ver.offset_top = -56
		ver.offset_right = -36
		ver.offset_bottom = -24
		ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(ver)

	play.grab_focus()
	resized.connect(_fit_title)
	_fit_title()
	QA.mark("main_menu")


## The logo at its size, or narrower where the screen is (upright): never wider than the screen less TITLE_MARGIN a side.
func _fit_title() -> void:
	if size.x <= 1.0:
		return
	var f := _title.get_theme_font("font")
	var w := f.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x
	var room := size.x - 2.0 * TITLE_MARGIN
	var fs := TITLE_SIZE if w <= room or w <= 0.0 else int(floorf(TITLE_SIZE * room / w))
	_title.add_theme_font_size_override("font_size", fs)
	_title.add_theme_constant_override("outline_size", maxi(4, fs / 9))
	_title.add_theme_constant_override("shadow_offset_y", maxi(2, fs / 14))


## A wide panel button with a small gold diamond at each end (bright while focused or hovered).
func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(460, 86)
	b.pressed.connect(cb)
	b.draw.connect(func() -> void:
		var mode := b.get_draw_mode()
		var col := UiTheme.GOLD if b.has_focus() or mode == BaseButton.DRAW_HOVER else UiTheme.GOLD_DIM
		if mode == BaseButton.DRAW_PRESSED or mode == BaseButton.DRAW_HOVER_PRESSED:
			col = UiTheme.INK
		var y := b.size.y * 0.5
		for x: float in [26.0, b.size.x - 26.0]:
			b.draw_colored_polygon(PackedVector2Array([
				Vector2(x, y - 7), Vector2(x + 7, y), Vector2(x, y + 7), Vector2(x - 7, y)]), col))
	return b


func _on_play() -> void:
	Game.go("character_select")


func _on_settings() -> void:
	if _settings == null:
		_settings = SettingsPanel.new()
		add_child(_settings)
	_settings.open()
