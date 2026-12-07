class_name GameUI
extends CanvasLayer

## Cute, chunky 2D interface: HUD, bottom "boxes", catalog panel, selected-item
## panel with a colour palette, finish button and toasts.

const Cat := preload("res://scripts/catalog.gd")
const ThemeB := preload("res://scripts/cute_theme.gd")
const IconR := preload("res://scripts/icons.gd")

signal box_toggled(cat: String)
signal item_picked(cat: String, id: String)
signal tool_picked(kind: String, id: String)
signal back_pressed()
signal finish_pressed()
signal move_pressed()
signal remove_pressed()
signal color_picked(color: Color)
signal item_closed()
signal rotate_left()
signal rotate_right()
signal flip_pressed()
signal door_pressed()

const BOXES := [
	{"cat": "repair", "label": "Обои и пол"},
	{"cat": "kitchen", "label": "Кухня"},
	{"cat": "bedroom", "label": "Спальня"},
	{"cat": "living", "label": "Гостиная"},
	{"cat": "bath", "label": "Ванная"},
	{"cat": "decor", "label": "Декор"},
	{"cat": "premium", "label": "Премиум"},
]

const BOX_COLORS := {
	"repair": Color(1.0, 0.88, 0.90),
	"kitchen": Color(0.87, 0.97, 0.90),
	"bedroom": Color(0.92, 0.89, 1.0),
	"living": Color(0.88, 0.94, 1.0),
	"bath": Color(0.85, 0.97, 0.98),
	"decor": Color(1.0, 0.96, 0.84),
	"premium": Color(1.0, 0.91, 0.78),
}

var _level := 0
var _open_cat := ""
var _current_kind := ""
var _current_id := ""
var icons = null

var _root: Control
var _level_lbl: Label
var _money_lbl: Label
var _room_lbl: Label
var _back_btn: Button
var _box_bar: Control
var _panel: PanelContainer
var _panel_content: VBoxContainer
var _finish_panel: PanelContainer
var _finish_btn: Button
var _checklist_lbl: Label
var _item_panel: PanelContainer
var _item_name: Label
var _door_btn: Button
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _swatches: Dictionary = {}

func _ready() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = ThemeB.build()
	add_child(_root)

	_build_hud()
	_build_bottom()
	_build_item_panel()
	_build_toast()

# ------------------------------------------------------------------- HUD ----
func _build_hud() -> void:
	var hud := PanelContainer.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE)
	hud.position = Vector2(16, 12)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hud)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	hud.add_child(vb)
	_level_lbl = _label("Уровень 1", 22, Color(0.75, 0.47, 0.54))
	_money_lbl = _label("Монеты: 0", 18, Color(0.68, 0.55, 0.59))
	vb.add_child(_level_lbl)
	vb.add_child(_money_lbl)

	var rl := PanelContainer.new()
	rl.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
	rl.position = Vector2(0, 12)
	rl.grow_horizontal = Control.GROW_DIRECTION_BOTH
	rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(rl)
	_room_lbl = _label("", 22, Color(0.44, 0.33, 0.36))
	rl.add_child(_room_lbl)

	_back_btn = Button.new()
	_back_btn.text = "К дому"
	_back_btn.custom_minimum_size = Vector2(140, 52)
	_back_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
	_back_btn.position = Vector2(-156, 14)
	_back_btn.pressed.connect(func(): back_pressed.emit())
	_back_btn.visible = false
	_root.add_child(_back_btn)

func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

# ---------------------------------------------------------------- bottom ----
func _build_bottom() -> void:
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_END
	stack.add_theme_constant_override("separation", 10)
	stack.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	stack.grow_horizontal = Control.GROW_DIRECTION_BOTH
	stack.grow_vertical = Control.GROW_DIRECTION_BEGIN
	stack.position = Vector2(0, -14)
	_box_bar = stack
	_root.add_child(stack)

	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	stack.add_child(_panel)
	_panel_content = VBoxContainer.new()
	_panel_content.add_theme_constant_override("separation", 10)
	_panel.add_child(_panel_content)

	var bar := PanelContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	stack.add_child(bar)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(1150, 76)
	bar.add_child(scroll)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	scroll.add_child(hb)
	for b in BOXES:
		var btn := Button.new()
		btn.text = b["label"]
		btn.custom_minimum_size = Vector2(150, 60)
		var bg: Color = BOX_COLORS.get(b["cat"], Color(0.99, 0.97, 0.96))
		btn.add_theme_stylebox_override("normal", _pastel(bg))
		btn.add_theme_stylebox_override("hover", _pastel(bg.lightened(0.05)))
		btn.add_theme_stylebox_override("pressed", _pastel(bg.darkened(0.08)))
		btn.pressed.connect(func(): box_toggled.emit(b["cat"]))
		hb.add_child(btn)

	# finish panel (bottom-right, room view)
	_finish_panel = PanelContainer.new()
	_finish_panel.anchor_left = 1.0
	_finish_panel.anchor_right = 1.0
	_finish_panel.anchor_top = 1.0
	_finish_panel.anchor_bottom = 1.0
	_finish_panel.offset_left = -460
	_finish_panel.offset_right = -20
	_finish_panel.offset_top = -215
	_finish_panel.offset_bottom = -96
	_finish_panel.visible = false
	_finish_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_finish_panel)
	var fvb := VBoxContainer.new()
	fvb.add_theme_constant_override("separation", 6)
	_finish_panel.add_child(fvb)
	_checklist_lbl = _label("", 15, Color(0.58, 0.44, 0.47))
	_checklist_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_checklist_lbl.custom_minimum_size = Vector2(410, 0)
	fvb.add_child(_checklist_lbl)
	_finish_btn = Button.new()
	_finish_btn.text = "Готово!"
	_finish_btn.custom_minimum_size = Vector2(220, 56)
	_finish_btn.pressed.connect(func(): finish_pressed.emit())
	fvb.add_child(_finish_btn)

# ------------------------------------------------------------ item panel ----
func _build_item_panel() -> void:
	_item_panel = PanelContainer.new()
	_item_panel.anchor_left = 0.0
	_item_panel.anchor_right = 0.0
	_item_panel.anchor_top = 1.0
	_item_panel.anchor_bottom = 1.0
	_item_panel.offset_left = 16
	_item_panel.offset_right = 510
	_item_panel.offset_top = -370
	_item_panel.offset_bottom = -96
	_item_panel.visible = false
	_item_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_item_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.custom_minimum_size = Vector2(320, 0)
	_item_panel.add_child(vb)
	_item_name = _label("", 20, Color(0.44, 0.33, 0.36))
	vb.add_child(_item_name)

	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	for cname in Cat.COLORS:
		var col: Color = Cat.COLORS[cname]
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(40, 40)
		cb.tooltip_text = cname
		var s := StyleBoxFlat.new()
		s.bg_color = col
		s.set_corner_radius_all(10)
		s.border_width_top = 3
		s.border_width_bottom = 3
		s.border_width_left = 3
		s.border_width_right = 3
		s.border_color = Color(0.82, 0.68, 0.70)
		cb.add_theme_stylebox_override("normal", s)
		cb.add_theme_stylebox_override("hover", s)
		cb.add_theme_stylebox_override("pressed", s)
		cb.pressed.connect(func(): color_picked.emit(col))
		flow.add_child(cb)
	vb.add_child(flow)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vb.add_child(row)
	var rl := Button.new()
	rl.text = "◀"
	rl.tooltip_text = "Повернуть влево"
	rl.custom_minimum_size = Vector2(52, 46)
	rl.pressed.connect(func(): rotate_left.emit())
	row.add_child(rl)
	var rr := Button.new()
	rr.text = "▶"
	rr.tooltip_text = "Повернуть вправо"
	rr.custom_minimum_size = Vector2(52, 46)
	rr.pressed.connect(func(): rotate_right.emit())
	row.add_child(rr)
	var fb := Button.new()
	fb.text = "Отразить"
	fb.tooltip_text = "Перевернуть (отразить) предмет"
	fb.custom_minimum_size = Vector2(120, 46)
	fb.pressed.connect(func(): flip_pressed.emit())
	row.add_child(fb)
	_door_btn = Button.new()
	_door_btn.text = "Открыть"
	_door_btn.tooltip_text = "Открыть / закрыть дверцы"
	_door_btn.custom_minimum_size = Vector2(96, 46)
	_door_btn.visible = false
	_door_btn.pressed.connect(func(): door_pressed.emit())
	row.add_child(_door_btn)

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 6)
	vb.add_child(row2)
	var mb := Button.new()
	mb.text = "Переставить"
	mb.custom_minimum_size = Vector2(140, 46)
	mb.pressed.connect(func(): move_pressed.emit())
	row2.add_child(mb)
	var rb := Button.new()
	rb.text = "Убрать"
	rb.custom_minimum_size = Vector2(96, 46)
	rb.pressed.connect(func(): remove_pressed.emit())
	row2.add_child(rb)
	var cb2 := Button.new()
	cb2.text = "Ок"
	cb2.custom_minimum_size = Vector2(62, 46)
	cb2.pressed.connect(func(): item_closed.emit())
	row2.add_child(cb2)

# ----------------------------------------------------------------- toast ----
func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
	_toast_panel.offset_top = 84
	_toast_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast_panel.modulate = Color(1, 1, 1, 0)
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_toast_panel)
	_toast_lbl = _label("", 22, Color(0.52, 0.36, 0.40))
	_toast_panel.add_child(_toast_lbl)

func toast(text: String) -> void:
	_toast_lbl.text = text
	_toast_panel.modulate = Color(1, 1, 1, 1)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_toast_panel, "modulate:a", 0.0, 0.6)

# ------------------------------------------------------------- public API ---
func set_hud(level: int, money: int, floor_i: int, floor_n: int, room_i: int, room_n: int) -> void:
	_level = level
	_level_lbl.text = "Уровень %d" % level
	_money_lbl.text = "Монеты: %d" % money
	_room_lbl.text = "Этаж %d/%d   •   Комната %d/%d" % [floor_i, floor_n, room_i, room_n]

func set_room_label(text: String) -> void:
	if text == "":
		return
	_room_lbl.text = text

func set_in_room(on: bool) -> void:
	_back_btn.visible = on
	_box_bar.visible = on
	if not on:
		close_catalog()
		hide_item_panel()
	_finish_panel.visible = false

func set_finish(show_it: bool, enabled: bool, checklist: String) -> void:
	_finish_panel.visible = show_it
	_finish_btn.disabled = not enabled
	_checklist_lbl.text = checklist

func open_catalog(cat: String) -> void:
	if _open_cat == cat:
		close_catalog()
		return
	_open_cat = cat
	_fill_panel(cat)
	_panel.visible = true

func close_catalog() -> void:
	_open_cat = ""
	_panel.visible = false

func set_active_tool(kind: String, id: String) -> void:
	_current_kind = kind
	_current_id = id
	for key in _swatches:
		var b: Control = _swatches[key]
		b.modulate = Color(1, 1, 1) if key == kind + "/" + id else Color(0.72, 0.72, 0.74)

func show_item_panel(item_label: String, has_doors := false) -> void:
	_item_name.text = item_label
	if _door_btn != null:
		_door_btn.visible = has_doors
	_item_panel.visible = true

func hide_item_panel() -> void:
	_item_panel.visible = false

# ------------------------------------------------------------- internals ----
func _fill_panel(cat: String) -> void:
	for c in _panel_content.get_children():
		_panel_content.remove_child(c)
		c.queue_free()
	_swatches.clear()
	_current_kind = ""
	_current_id = ""

	if cat == "repair":
		_panel_content.add_child(_section("Обои — выбери и щёлкни по комнате"))
		var wr := HBoxContainer.new()
		wr.add_theme_constant_override("separation", 10)
		_panel_content.add_child(wr)
		for id in Cat.WALLPAPERS:
			wr.add_child(_swatch("wallpaper", id, Cat.WALLPAPERS[id]))
		_panel_content.add_child(_section("Пол — выбери и щёлкни по комнате"))
		var fr := HBoxContainer.new()
		fr.add_theme_constant_override("separation", 10)
		_panel_content.add_child(fr)
		for id in Cat.FLOORS:
			fr.add_child(_swatch("floor", id, Cat.FLOORS[id]))
	else:
		_panel_content.add_child(_section(_cat_title(cat)))
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(1010, 262)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		_panel_content.add_child(scroll)
		var flow := HFlowContainer.new()
		flow.custom_minimum_size = Vector2(1010, 0)
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		scroll.add_child(flow)
		for item in Cat.cat_items(cat):
			flow.add_child(_item_button(cat, item))

func _item_button(cat: String, item: Dictionary) -> Button:
	var locked: bool = item["level"] > _level
	var b := Button.new()
	b.custom_minimum_size = Vector2(104, 104)
	if locked:
		b.tooltip_text = "%s — откроется на уровне %d" % [item["label"], item["level"]]
		b.disabled = true
		b.modulate = Color(0.60, 0.60, 0.64)
	else:
		b.tooltip_text = item["label"]
	var texrect := TextureRect.new()
	texrect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texrect.offset_left = 5
	texrect.offset_top = 5
	texrect.offset_right = -5
	texrect.offset_bottom = -5
	texrect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texrect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texrect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(texrect)
	if item["cost"] > 0 and not locked:
		var price := Label.new()
		price.text = str(item["cost"])
		price.add_theme_font_size_override("font_size", 12)
		price.add_theme_color_override("font_color", Color(0.60, 0.40, 0.28))
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		price.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE)
		price.offset_left = -32
		price.offset_top = -18
		price.offset_right = -4
		price.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(price)
	b.pressed.connect(func(): item_picked.emit(cat, item["id"]))
	_load_icon(texrect, item["id"])
	return b

func _load_icon(texrect: TextureRect, id: String) -> void:
	if icons == null:
		return
	var tex: Texture2D = await icons.icon(id)
	if is_instance_valid(texrect) and tex != null:
		texrect.texture = tex

func _pastel(bg: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(22)
	s.set_content_margin_all(10)
	s.border_width_top = 3
	s.border_width_bottom = 3
	s.border_width_left = 3
	s.border_width_right = 3
	s.border_color = bg.darkened(0.16)
	s.shadow_color = Color(0.75, 0.60, 0.66, 0.16)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 3)
	return s

func _cat_title(cat: String) -> String:
	for b in BOXES:
		if b["cat"] == cat:
			return "Коробка «%s» — выбери предмет" % b["label"]
	return cat

func _section(text: String) -> Label:
	return _label(text, 18, Color(0.62, 0.45, 0.49))

func _swatch(kind: String, id: String, label: String) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = Cat.texture(id)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.custom_minimum_size = Vector2(72, 72)
	b.tooltip_text = label
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.pressed.connect(func(): tool_picked.emit(kind, id))
	_swatches[kind + "/" + id] = b
	return b