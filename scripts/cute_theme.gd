class_name CuteTheme
extends RefCounted

## Light, airy pastel UI theme: near-white rounded buttons with soft pink
## borders, cream-white panels and a chunky rounded font.

static func build() -> Theme:
	var th := Theme.new()
	th.default_font = _font()
	th.default_font_size = 20

	var ink := Color(0.42, 0.32, 0.34)
	var border := Color(0.94, 0.82, 0.85)

	th.set_stylebox("normal", "Button", _sb(Color(0.995, 0.985, 0.98), border, 3, 22))
	th.set_stylebox("hover", "Button", _sb(Color(1.0, 0.94, 0.95), Color(0.97, 0.72, 0.78), 3, 22))
	th.set_stylebox("pressed", "Button", _sb(Color(0.99, 0.88, 0.90), Color(0.93, 0.62, 0.70), 3, 22))
	th.set_stylebox("disabled", "Button", _sb(Color(0.955, 0.95, 0.945), Color(0.90, 0.89, 0.88), 3, 22))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", ink)
	th.set_color("font_hover_color", "Button", Color(0.62, 0.34, 0.42))
	th.set_color("font_pressed_color", "Button", Color(0.55, 0.28, 0.36))
	th.set_color("font_disabled_color", "Button", Color(0.72, 0.70, 0.70))
	th.set_font_size("font_size", "Button", 20)

	var panel := _sb(Color(0.995, 0.99, 0.99, 0.97), border, 3, 26)
	th.set_stylebox("panel", "PanelContainer", panel)
	th.set_stylebox("panel", "Panel", panel)

	th.set_color("font_color", "Label", ink)
	th.set_font_size("font_size", "Label", 20)

	return th

static func _sb(bg: Color, border: Color, w: int, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(12)
	s.border_width_top = w
	s.border_width_bottom = w
	s.border_width_left = w
	s.border_width_right = w
	s.border_color = border
	s.shadow_color = Color(0.75, 0.60, 0.66, 0.16)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s

static func _font() -> Font:
	var base := SystemFont.new()
	base.font_names = PackedStringArray(["Comic Sans MS", "Chalkboard SE", "Arial Rounded MT Bold", "Verdana"])
	base.font_weight = 700
	base.allow_system_fallback = true
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_embolden = 0.5
	return fv