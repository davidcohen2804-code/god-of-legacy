extends Control
## Character selection: five slots from the roster (Samurai playable, the other four locked with a lock indicator).
## A locked slot can be looked at but never chosen; Game.choose_character() refuses it as well.
## Held upright (M4.3-P, GPT's decisions) the same five cards and look, re-laid: the cards two to a row in three rows
## (the fifth centred), the details under them — about 120 CSS px at most — then ENTER ARENA as a wide button at the
## bottom and BACK under it. Turned, it re-lays itself; the selection stays.

const P_CARD := Vector2(330, 196) ## upright, px (on the 720-wide reference)
const P_ICON := 76.0
const P_GAP := 16.0

const ICONS := {
	"katana": "res://assets/ui/katana.svg",
	"sword": "res://assets/ui/sword.svg",
	"bow": "res://assets/ui/bow.svg",
	"staff": "res://assets/ui/staff.svg",
	"cards": "res://assets/ui/cards.svg",
}

var _cards := {}
var _contents := {}
var _selected := ""
var _name_label: Label
var _title_label: Label
var _summary_label: Label
var _tags_label: Label
var _enter: Button
var _toast: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _col: VBoxContainer
var _margin: MarginContainer
var _row: HBoxContainer
var _grid: VBoxContainer
var _grid_rows: Array[HBoxContainer] = []
var _panel: PanelContainer
var _drow: HBoxContainer
var _info: VBoxContainer
var _actions: VBoxContainer
var _spacer: Control
var _back: Button
var _card_icons := {} ## id → its weapon's icon
var _card_locks := {} ## id → its lock (locked cards)
var _portrait := false
var _laid := false


func _ready() -> void:
	theme = UiTheme.build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := Backdrop.new()
	bg.dim = 0.38
	add_child(bg)

	var margin := MarginContainer.new()
	_margin = margin
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 44)
	margin.add_theme_constant_override("margin_right", 44)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 26)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 20)
	margin.add_child(col)
	_col = col

	col.add_child(UiTheme.title("CHOOSE YOUR LEGACY", 46, 3))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	col.add_child(row)
	_row = row
	for c in Game.roster.characters:
		var card := _make_card(c)
		row.add_child(card)
		_cards[c.id] = card
		QA.register("slot_" + c.id, card)
	# (upright: the cards two to a row — the rows wait here until the phone is turned upright)
	_grid = VBoxContainer.new()
	_grid.add_theme_constant_override("separation", int(P_GAP))
	for i in 3:
		var r := HBoxContainer.new()
		r.alignment = BoxContainer.ALIGNMENT_CENTER
		r.add_theme_constant_override("separation", int(P_GAP))
		_grid.add_child(r)
		_grid_rows.append(r)

	col.add_child(_make_details())
	_spacer = Control.new()
	_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_make_toast()
	resized.connect(_relayout)

	var first := Game.selected_character if Game.roster.can_play(Game.selected_character) else "samurai"
	_relayout()
	_select(first)
	(_cards[first] as Button).grab_focus()
	QA.mark("character_select")


## Laid out for the phone as it is held (M4.3-P): sideways as approved; upright the cards two to a row in three rows
## (the fifth centred), the details under them, ENTER ARENA wide at the bottom and BACK under it — the cards as tall as
## the screen allows (P_CARD's at most). The same nodes move: the selection, focus and QA's names stay.
func _relayout() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var up := size.y > size.x
	if _laid and up == _portrait:
		if up:
			_size_cards()
		return
	_laid = true
	_portrait = up
	var ids: Array = []
	for c in Game.roster.characters:
		ids.append(c.id)
	for id in ids:
		var card: Button = _cards[id]
		if card.get_parent():
			card.get_parent().remove_child(card)
	for n: Control in [_row, _grid, _panel, _spacer, _actions]:
		if n.get_parent():
			n.get_parent().remove_child(n)
	if up:
		for i in ids.size():
			_grid_rows[mini(int(i / 2.0), _grid_rows.size() - 1)].add_child(_cards[ids[i]])
		_col.add_child(_grid)
		_col.add_child(_panel)
		_col.add_child(_spacer)
		_col.add_child(_actions)
		_panel.size_flags_vertical = Control.SIZE_FILL
		_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, UiTheme.GOLD_DIM, 20, 2, 20.0, 14.0))
		_info.add_theme_constant_override("separation", 6)
		_margin.add_theme_constant_override("margin_left", 24)
		_margin.add_theme_constant_override("margin_right", 24)
		_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for b: Button in [_enter, _back]:
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_enter.custom_minimum_size = Vector2(0, 92)
		_back.custom_minimum_size = Vector2(0, 86)
		_fonts(34, 20, 20, 18)
		_summary_label.custom_minimum_size = Vector2(0, 0)
		_size_cards()
	else:
		for id in ids:
			_row.add_child(_cards[id])
		_col.add_child(_row)
		_col.add_child(_panel)
		_drow.add_child(_actions)
		_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, UiTheme.GOLD_DIM, 20, 2, 36.0, 24.0))
		_info.add_theme_constant_override("separation", 8)
		_margin.add_theme_constant_override("margin_left", 44)
		_margin.add_theme_constant_override("margin_right", 44)
		_actions.size_flags_horizontal = Control.SIZE_FILL
		for b: Button in [_enter, _back]:
			b.size_flags_horizontal = Control.SIZE_FILL
		_enter.custom_minimum_size = Vector2(320, 84)
		_back.custom_minimum_size = Vector2(320, 72)
		_fonts(40, 22, 22, 20)
		_summary_label.custom_minimum_size = Vector2(560, 0)
		for id in ids:
			(_cards[id] as Button).custom_minimum_size = Vector2(200, 272)
			(_card_icons[id] as Control).custom_minimum_size = Vector2(0, 112)
			if _card_locks.has(id):
				var lock: Control = _card_locks[id]
				lock.offset_left = -30
				lock.offset_right = 30
				lock.offset_top = 52
				lock.offset_bottom = 112
	QA.flag("select_layout", "portrait" if up else "landscape")


## (upright) The cards as tall as the screen leaves for three rows — P_CARD's height at most — their icons and locks
## with them (the lock over the weapon's upper part, as sideways).
func _size_cards() -> void:
	var others := 52.0 + 56.0 + 4.0 * 20.0 + 2.0 * P_GAP + 190.0 + 194.0 # (margins, title, gaps, details, buttons)
	var h := clampf((size.y - others) / 3.0, 140.0, P_CARD.y)
	var icon := clampf(P_ICON - (P_CARD.y - h), 40.0, P_ICON)
	for id: String in _cards:
		(_cards[id] as Button).custom_minimum_size = Vector2(P_CARD.x, h)
		(_card_icons[id] as Control).custom_minimum_size = Vector2(0, icon)
		if _card_locks.has(id):
			var lock: Control = _card_locks[id]
			var side := icon * 0.54
			var content := icon + 10.0 + 34.0 + 10.0 + 22.0 # (icon, name, title: the card's centred column)
			var mid := 18.0 + (h - 36.0 - content) * 0.5 + icon * 0.5 - icon * 0.14
			lock.offset_left = -side * 0.5
			lock.offset_right = side * 0.5
			lock.offset_top = mid - side * 0.5
			lock.offset_bottom = mid + side * 0.5


func _fonts(name_px: int, title_px: int, summary_px: int, tags_px: int) -> void:
	_name_label.add_theme_font_size_override("font_size", name_px)
	_title_label.add_theme_font_size_override("font_size", title_px)
	_summary_label.add_theme_font_size_override("font_size", summary_px)
	_tags_label.add_theme_font_size_override("font_size", tags_px)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Game.go("main_menu")
		get_viewport().set_input_as_handled()


func _make_card(c: Roster.Character) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(200, 272)
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(_on_card.bind(c.id))

	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 14
	content.offset_right = -14
	content.offset_top = 18
	content.offset_bottom = -18
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 10)
	b.add_child(content)
	_contents[c.id] = content

	var icon := TextureRect.new()
	icon.texture = load(ICONS.get(c.weapon, ICONS["katana"]))
	icon.custom_minimum_size = Vector2(0, 112)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.modulate = c.accent if not c.locked else Color(0.55, 0.58, 0.66)
	content.add_child(icon)
	_card_icons[c.id] = icon

	var n := Label.new()
	n.text = c.name.to_upper()
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.add_theme_font_override("font", UiTheme.display_font(2))
	n.add_theme_font_size_override("font_size", 28)
	n.add_theme_color_override("font_color", UiTheme.TEXT if not c.locked else UiTheme.TEXT_DIM)
	content.add_child(n)

	var t := UiTheme.label(c.title if not c.locked else "Locked · coming later", 18, UiTheme.TEXT_DIM)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(t)

	if c.locked:
		var veil := ColorRect.new()
		veil.color = Color(0.03, 0.02, 0.06, 0.5)
		veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b.add_child(veil)
		# The lock sits over the darkened weapon; the name and "Locked · coming later" stay readable below it.
		var lock := TextureRect.new()
		lock.texture = load("res://assets/ui/lock.svg")
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.modulate = UiTheme.GOLD
		lock.set_anchors_preset(Control.PRESET_CENTER_TOP)
		lock.offset_left = -30
		lock.offset_right = 30
		lock.offset_top = 52
		lock.offset_bottom = 112
		b.add_child(lock)
		_card_locks[c.id] = lock
	_ignore_mouse(b)
	_style_card(b, c, false)
	return b


func _ignore_mouse(n: Node) -> void:
	for child in n.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ignore_mouse(child)


func _style_card(b: Button, c: Roster.Character, selected: bool) -> void:
	var border := UiTheme.ACCENT if selected else (UiTheme.GOLD_DIM if not c.locked else Color(1, 1, 1, 0.14))
	var bg := Color(0.16, 0.12, 0.27, 0.96) if selected else Color(0.075, 0.063, 0.12, 0.92)
	var w := 4 if selected else 2
	for state in ["normal", "hover", "pressed", "disabled"]:
		var sb := UiTheme.box(bg, border, 14, w, 0.0, 0.0)
		if selected:
			sb.shadow_color = Color(UiTheme.ACCENT.r, UiTheme.ACCENT.g, UiTheme.ACCENT.b, 0.45)
			sb.shadow_size = 16
		if state == "hover" and not selected:
			sb.border_color = UiTheme.GOLD if not c.locked else Color(1, 1, 1, 0.3)
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_stylebox_override("focus", UiTheme.box(Color(0, 0, 0, 0), Color(1, 1, 1, 0.5), 20, 2, 0.0, 0.0))


func _make_details() -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL, UiTheme.GOLD_DIM, 20, 2, 36.0, 24.0))
	_panel = panel
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 32)
	panel.add_child(row)
	_drow = row

	var info := VBoxContainer.new()
	_info = info
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 8)
	row.add_child(info)
	_name_label = UiTheme.title("", 40, 3)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info.add_child(_name_label)
	_title_label = UiTheme.label("", 22, UiTheme.ACCENT, true)
	info.add_child(_title_label)
	_summary_label = UiTheme.label("", 22, UiTheme.TEXT)
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.custom_minimum_size = Vector2(560, 0)
	info.add_child(_summary_label)
	_tags_label = UiTheme.label("", 20, UiTheme.TEXT_DIM)
	info.add_child(_tags_label)

	var actions := VBoxContainer.new()
	_actions = actions
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	row.add_child(actions)
	_enter = Button.new()
	_enter.text = "ENTER ARENA"
	_enter.custom_minimum_size = Vector2(320, 84)
	_enter.pressed.connect(_on_enter)
	actions.add_child(_enter)
	var back := Button.new()
	back.text = "BACK"
	back.custom_minimum_size = Vector2(320, 72)
	back.pressed.connect(func() -> void: Game.go("main_menu"))
	actions.add_child(back)
	_back = back
	QA.register("enter", _enter)
	QA.register("back", back)
	return panel


func _make_toast() -> void:
	_toast = PanelContainer.new()
	_toast.add_theme_stylebox_override("panel", UiTheme.box(Color(0.12, 0.08, 0.03, 0.96), UiTheme.GOLD, 16, 2, 30.0, 16.0))
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.position.y = 96
	_toast.modulate.a = 0.0
	_toast_label = UiTheme.label("", 24, UiTheme.GOLD, true)
	_toast.add_child(_toast_label)
	add_child(_toast)


func _show_toast(text: String) -> void:
	_toast_label.text = text
	_toast.reset_size()
	_toast.position.x = (size.x - _toast.size.x) * 0.5
	if _toast_tween:
		_toast_tween.kill()
	_toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.4)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)
	QA.flag("toast", text)


func _on_card(id: String) -> void:
	var c := Game.roster.find(id)
	if c == null:
		return
	if c.locked:
		QA.flag("locked_tap", id)
		_show_toast("%s is locked — coming later" % c.name)
		_shake(id)
		return
	_select(id)


func _select(id: String) -> void:
	_selected = id
	for c in Game.roster.characters:
		_style_card(_cards[c.id], c, c.id == id)
	var sel := Game.roster.find(id)
	_name_label.text = sel.name.to_upper()
	_title_label.text = sel.title
	_summary_label.text = sel.summary
	_tags_label.text = "  ·  ".join(sel.style)
	_enter.disabled = not Game.roster.can_play(id)
	QA.flag("selected", id)


func _shake(id: String) -> void:
	var content: Control = _contents[id]
	var x0 := content.position.x
	var tw := create_tween()
	for dx in [14.0, -12.0, 9.0, -6.0, 0.0]:
		tw.tween_property(content, "position:x", x0 + dx, 0.05)


func _on_enter() -> void:
	if Game.choose_character(_selected):
		QA.flag("entered", _selected)
		Game.go("arena")
	else:
		_show_toast("Choose an unlocked character")
