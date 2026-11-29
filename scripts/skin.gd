class_name PetSkin
extends RefCounted

const CREAM := Color("#fff9ed")
const INK := Color("#303552")
const MUTED := Color("#656780")
const NAVY := Color("#303752")
const LIME := Color("#c5e8ab")
const MINT := Color("#a7dfc6")
const GOLD := Color("#ffe0a1")
const LAVENDER := Color("#e7dfff")

const FONT := preload("res://assets/fonts/Nunito.ttf")
const TEXTURES := {
	"paw": preload("res://assets/ui/ic_paw.png"), "heart": preload("res://assets/ui/ic_heart.png"),
	"arrow": preload("res://assets/ui/ic_arrow.png"), "right": preload("res://assets/ui/ic_right.png"),
	"close": preload("res://assets/ui/ic_close.png"), "map": preload("res://assets/ui/ic_map.png"),
	"food": preload("res://assets/ui/ic_food.png"), "bath": preload("res://assets/ui/ic_bath.png"),
	"home": preload("res://assets/ui/ic_home.png"), "person": preload("res://assets/ui/ic_person.png"),
	"ball": preload("res://assets/ui/ic_ball.png"), "gear": preload("res://assets/ui/ic_gear.png"),
	"spark": preload("res://assets/ui/ic_spark.png"), "check": preload("res://assets/ui/ic_check.png"),
	"info": preload("res://assets/ui/ic_info.png"), "call": preload("res://assets/ui/ic_call.png"),
	"dog": preload("res://assets/ui/dog.png"), "cat": preload("res://assets/ui/cat.png"),
	"rabbit": preload("res://assets/ui/rabbit.png"), "avatar": preload("res://assets/ui/avatar.png"),
}

static func style(fill: Color, radius := 20, border := Color.TRANSPARENT, shadow := false) -> StyleBoxFlat:
	var flat := StyleBoxFlat.new()
	flat.bg_color = fill
	flat.set_corner_radius_all(radius)
	flat.set_border_width_all(2 if border.a > 0.0 else 0)
	flat.border_color = border
	flat.anti_aliasing_size = 1.1
	if shadow:
		flat.shadow_color = Color(.16, .14, .25, .27)
		flat.shadow_offset = Vector2(0, 4)
		flat.shadow_size = 5
	return flat

static func theme() -> Theme:
	var theme := Theme.new()
	var thick := FontVariation.new()
	thick.base_font = FONT
	thick.variation_opentype = {2003265652: 800}
	theme.default_font = thick
	theme.default_font_size = 18
	for name in ["font_color", "font_placeholder_color"]:
		theme.set_color(name, "LineEdit", INK)
	var field := style(Color("#fffcf7"), 12, Color("#ddd7e5"))
	field.content_margin_left = 13
	field.content_margin_right = 13
	field.content_margin_top = 8
	field.content_margin_bottom = 8
	theme.set_stylebox("normal", "LineEdit", field)
	theme.set_stylebox("focus", "LineEdit", style(Color.TRANSPARENT, 12, Color("#907abd")))
	return theme

static func at(node: Control, parent: Control, area: Rect2, anchor := Vector2.ZERO) -> void:
	parent.add_child(node)
	node.set_anchor(SIDE_LEFT, anchor.x)
	node.set_anchor(SIDE_RIGHT, anchor.x)
	node.set_anchor(SIDE_TOP, anchor.y)
	node.set_anchor(SIDE_BOTTOM, anchor.y)
	node.offset_left = area.position.x
	node.offset_top = area.position.y
	node.offset_right = area.end.x
	node.offset_bottom = area.end.y

static func panel(parent: Control, area: Rect2, color: Color, radius := 20, anchor := Vector2.ZERO, shadow := false, border := Color.TRANSPARENT) -> Panel:
	var node := Panel.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_stylebox_override("panel", style(color, radius, border, shadow))
	at(node, parent, area, anchor)
	return node

static func label(parent: Control, area: Rect2, words: String, size: int, color := INK, anchor := Vector2.ZERO, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var node := Label.new()
	node.text = words
	node.horizontal_alignment = align
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	at(node, parent, area, anchor)
	return node

static func image(parent: Control, area: Rect2, id: String, tint := Color.WHITE) -> TextureRect:
	var node := TextureRect.new()
	node.texture = TEXTURES[id]
	node.modulate = tint
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	at(node, parent, area)
	return node

static func button(parent: Control, area: Rect2, words: String, icon: String, action: Callable, fill := NAVY, ink := CREAM, radius := 18) -> Button:
	var node := Button.new()
	node.accessibility_name = words if not words.is_empty() else {"close": "Fechar", "gear": "Configurações"}.get(icon, icon)
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_stylebox_override("normal", style(fill, radius, Color(1, 1, 1, .22), true))
	node.add_theme_stylebox_override("hover", style(fill.lightened(.12), radius, Color(1, 1, 1, .30), true))
	node.add_theme_stylebox_override("pressed", style(fill.darkened(.16), radius, Color(1, 1, 1, .32)))
	node.add_theme_stylebox_override("focus", style(Color.TRANSPARENT, radius, Color("#ffdb87")))
	at(node, parent, area)
	node.pressed.connect(action)
	if not icon.is_empty() and words.is_empty():
		var icon_size := minf(36, minf(area.size.x, area.size.y) * .65)
		image(node, Rect2((area.size - Vector2.ONE * icon_size) * .5, Vector2.ONE * icon_size), icon, ink)
	elif not icon.is_empty():
		var side := 30.0
		image(node, Rect2(12, (area.size.y - side) * .5, side, side), icon, ink)
		label(node, Rect2(46, 0, area.size.x - 48, area.size.y), words, 18, ink)
	else:
		label(node, Rect2(Vector2.ZERO, area.size), words, 18, ink, Vector2.ZERO, HORIZONTAL_ALIGNMENT_CENTER)
	return node
