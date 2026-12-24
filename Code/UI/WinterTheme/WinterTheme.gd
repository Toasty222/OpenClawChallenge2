extends Theme
class_name WinterTheme

# OpenAI GPT via OpenClaw: Share one palette and focus treatment across the game and the comparison screen.
const NAVY: Color = Color("102136")
const CREAM: Color = Color("fff6de")
const GOLD: Color = Color("ffcf73")
const PINE: Color = Color("13776b")
const ICE: Color = Color("c1d9e8")


func _init() -> void:
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.7
	_style_text(bold)
	_style_panels()
	_style_input()
	_style_buttons(bold)


func _style_text(bold: Font) -> void:
	set_color("font_color", "Label", CREAM)
	set_color("default_color", "RichTextLabel", CREAM)
	set_font("bold_font", "RichTextLabel", bold)
	set_constant("line_separation", "RichTextLabel", 4)
	set_type_variation("Heading", "Label")
	set_font("font", "Heading", bold)
	set_font_size("font_size", "Heading", 21)
	set_color("font_color", "Heading", GOLD)
	set_type_variation("GameTitle", "Label")
	set_font("font", "GameTitle", bold)
	set_font_size("font_size", "GameTitle", 54)
	set_color("font_shadow_color", "GameTitle", Color("071830bb"))
	set_constant("shadow_offset_y", "GameTitle", 4)
	set_constant("shadow_offset_x", "GameTitle", 0)


func _style_panels() -> void:
	var card: StyleBoxFlat = _box(Color("192f49"), Color("42617c"), 14)
	set_stylebox("panel", "PanelContainer", card)
	var hud: StyleBoxFlat = _box(Color("102136f7"), Color("7892a4"), 18, 20, 15)
	hud.shadow_color = Color("06152a60")
	hud.shadow_size = 7
	hud.shadow_offset = Vector2(0, 4)
	set_type_variation("HudPanel", "PanelContainer")
	set_stylebox("panel", "HudPanel", hud)


func _style_input() -> void:
	set_stylebox("normal", "LineEdit", _box(Color("08192b"), Color("53738b"), 10, 13, 6))
	set_stylebox("read_only", "LineEdit", _box(NAVY, Color("425971"), 10, 13, 6))
	set_stylebox("focus", "LineEdit", _focus_ring())
	set_color("font_color", "LineEdit", CREAM)
	set_color("font_placeholder_color", "LineEdit", ICE)
	set_color("font_uneditable_color", "LineEdit", ICE)
	set_color("caret_color", "LineEdit", GOLD)
	set_color("selection_color", "LineEdit", PINE)


func _style_buttons(bold: Font) -> void:
	set_font("font", "Button", bold)
	set_type_variation("Primary", "Button")
	set_type_variation("Secondary", "Button")
	_button_states("Button", PINE, Color("339687"), CREAM)
	_button_states("Primary", GOLD, Color("ffe1a0"), NAVY)
	_button_states("Secondary", Color("1c3651"), Color("7191a9"), CREAM)
	set_stylebox("disabled", "Button", _box(Color("243a50"), Color("384e65"), 10, 12, 6))
	set_color("font_disabled_color", "Button", Color("a2b4c6"))
	set_stylebox("focus", "Button", _focus_ring())


func _button_states(kind: StringName, fill: Color, edge: Color, ink: Color) -> void:
	set_stylebox("normal", kind, _box(fill, edge, 10, 12, 6))
	set_stylebox("hover", kind, _box(fill.lightened(0.09), CREAM, 10, 12, 6))
	set_stylebox("pressed", kind, _box(fill.darkened(0.15), edge, 10, 12, 6))
	for item in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		set_color(item, kind, ink)


func _focus_ring() -> StyleBoxFlat:
	var ring: StyleBoxFlat = _box(Color.TRANSPARENT, GOLD, 10)
	ring.set_border_width_all(2)
	return ring


func _box(fill: Color, edge: Color, radius: int, horizontal: int = 0, vertical: int = 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = horizontal
	box.content_margin_right = horizontal
	box.content_margin_top = vertical
	box.content_margin_bottom = vertical
	return box
