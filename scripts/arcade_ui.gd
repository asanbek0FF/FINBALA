extends RefCounted
## Модуль: Набор общих строительных элементов и стилевых помощников интерфейса.

## Константа `SYMBOLS`: часть поведения модуля; подробнее см. реализацию ниже.
const SYMBOLS = preload("res://assets/fonts/finbala-math-symbols.ttf")
## Константа `INK`: часть поведения модуля; подробнее см. реализацию ниже.
const INK := Color("#172f29")
## Константа `WHITE`: часть поведения модуля; подробнее см. реализацию ниже.
const WHITE := Color("#ffffff")
## Константа `PAGE`: часть поведения модуля; подробнее см. реализацию ниже.
const PAGE := Color("#ebf7e7")
## Константа `MUTED`: часть поведения модуля; подробнее см. реализацию ниже.
const MUTED := Color("#4f6760")
## Константа `BORDER`: часть поведения модуля; подробнее см. реализацию ниже.
const BORDER := Color("#d6e4db")
## Константа `PANEL`: часть поведения модуля; подробнее см. реализацию ниже.
const PANEL := Color("#ffffff")
## Константа `TILE`: часть поведения модуля; подробнее см. реализацию ниже.
const TILE := Color("#ebf2ed")
## Константа `GREEN`: часть поведения модуля; подробнее см. реализацию ниже.
const GREEN := Color("#14714a")
## Константа `MINT`: часть поведения модуля; подробнее см. реализацию ниже.
const MINT := Color("#d6f0d9")
## Константа `LEAF`: часть поведения модуля; подробнее см. реализацию ниже.
const LEAF := Color("#a7e578")
## Константа `SUN`: часть поведения модуля; подробнее см. реализацию ниже.
const SUN := Color("#ffcf72")
## Константа `SKY`: часть поведения модуля; подробнее см. реализацию ниже.
const SKY := Color("#a6daf7")
## Константа `LAVENDER`: часть поведения модуля; подробнее см. реализацию ниже.
const LAVENDER := Color("#d6c2ff")
## Константа `PEACH`: часть поведения модуля; подробнее см. реализацию ниже.
const PEACH := Color("#ffb6a0")
## Константа `GOLD`: часть поведения модуля; подробнее см. реализацию ниже.
const GOLD := Color("#9a600b")
## Константа `LILAC`: часть поведения модуля; подробнее см. реализацию ниже.
const LILAC := Color("#566d87")
## Константа `PINK`: часть поведения модуля; подробнее см. реализацию ниже.
const PINK := Color("#9e3b48")

## Состояние `font`: часть поведения модуля; подробнее см. реализацию ниже.
var font: Font
## Состояние `bold`: часть поведения модуля; подробнее см. реализацию ниже.
var bold: Font
## Состояние `motion`: часть поведения модуля; подробнее см. реализацию ниже.
var motion := true


## Функция `_init`: часть поведения модуля; подробнее см. реализацию ниже.
func _init() -> void:
	if OS.has_feature("web"):
		var scalable := ThemeDB.get_default_theme().default_font.duplicate() as FontFile
		var symbols := SYMBOLS.duplicate() as FontFile
		scalable.multichannel_signed_distance_field = true
		symbols.multichannel_signed_distance_field = true
		scalable.fallbacks = [symbols]
		font = scalable
		var heavy := FontVariation.new()
		heavy.base_font = scalable
		heavy.variation_embolden = 0.55
		bold = heavy
		return
	font = _system_font(500)
	bold = _system_font(800)


## Функция `_system_font`: часть поведения модуля; подробнее см. реализацию ниже.
func _system_font(weight: int) -> SystemFont:
	var system_font := SystemFont.new()
	system_font.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "DejaVu Sans"])
	system_font.font_weight = weight
	system_font.fallbacks = [SYMBOLS]
	return system_font


## Функция `place`: часть поведения модуля; подробнее см. реализацию ниже.
func place(parent: Node, node: Control, box: Rect2) -> void:
	parent.add_child(node)
	node.position = box.position
	node.size = box.size


## Функция `style`: часть поведения модуля; подробнее см. реализацию ниже.
func style(fill: Color, edge: Color, radius: int, depth: int = 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(radius)
	if depth > 0:
		box.shadow_color = Color("#243f2b24")
		box.shadow_size = 2
		box.shadow_offset = Vector2(0, depth)
	return box


## Функция `panel`: часть поведения модуля; подробнее см. реализацию ниже.
func panel(parent: Node, box: Rect2, fill: Color = PANEL, edge: Color = BORDER, radius: int = 24) -> Panel:
	var node := Panel.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_stylebox_override("panel", style(fill, edge, radius))
	place(parent, node, box)
	return node


## Функция `shade`: часть поведения модуля; подробнее см. реализацию ниже.
func shade(parent: Node, box: Rect2, color: Color) -> ColorRect:
	var node := ColorRect.new()
	node.color = color
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent, node, box)
	return node


## Функция `label`: часть поведения модуля; подробнее см. реализацию ниже.
func label(parent: Node, value: String, box: Rect2, points: int, color: Color = INK,
	heavy: bool = false, align: int = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var node := Label.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.horizontal_alignment = align
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		node.add_theme_constant_override("line_spacing", 2)
	node.add_theme_font_override("font", bold if heavy else font)
	node.add_theme_font_size_override("font_size", points)
	node.add_theme_color_override("font_color", color)
	place(parent, node, box)
	# Set the text after the wrap width is available.
	node.text = value
	return node


## Функция `button`: часть поведения модуля; подробнее см. реализацию ниже.
func button(parent: Node, value: String, box: Rect2, callback: Callable, color: Color = TILE,
	points: int = 23, disabled: bool = false) -> Button:
	var node := Button.new()
	node.text = value
	node.disabled = disabled
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_font_override("font", bold)
	node.add_theme_font_size_override("font_size", points)
	var light := color.get_luminance() > 0.38
	for key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		node.add_theme_color_override(key, INK if light else WHITE)
	node.add_theme_color_override("font_disabled_color", Color("#587067"))
	var edge := BORDER if light else color
	node.add_theme_stylebox_override("normal", style(color, edge, 16, 2))
	node.add_theme_stylebox_override("hover", style(color.darkened(0.045) if light else color.lightened(0.055), edge, 16, 4))
	node.add_theme_stylebox_override("pressed", style(color.darkened(0.09), edge, 16))
	node.add_theme_stylebox_override("disabled", style(Color("#edf1ee"), BORDER, 15))
	var focus := style(Color.TRANSPARENT, Color("#218967") if light else Color("#b5e9d1"), 15)
	focus.set_border_width_all(3)
	node.add_theme_stylebox_override("focus", focus)
	place(parent, node, box)
	node.pivot_offset = node.size / 2.0
	node.pressed.connect(callback)
	node.mouse_entered.connect(_animate_button.bind(node, 1.024))
	node.mouse_exited.connect(_animate_button.bind(node, 1.0))
	node.button_down.connect(_animate_button.bind(node, 0.964))
	node.button_up.connect(_animate_button.bind(node, 1.0))
	return node


## Функция `_animate_button`: часть поведения модуля; подробнее см. реализацию ниже.
func _animate_button(node: Button, target: float) -> void:
	if not motion or node.disabled:
		return
	var previous: Tween = node.get_meta("motion_tween", null) if node.has_meta("motion_tween") else null
	if previous and previous.is_running():
		previous.kill()
	var animation := node.create_tween()
	node.set_meta("motion_tween", animation)
	animation.tween_property(node, "scale", Vector2.ONE * target, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Функция `meter`: часть поведения модуля; подробнее см. реализацию ниже.
func meter(parent: Node, box: Rect2, ratio: float, color: Color) -> void:
	panel(parent, box, Color("#d4e6d8"), Color("#d4e6d8"), 8)
	var width := box.size.x * clampf(ratio, 0.0, 1.0)
	if width > 3:
		panel(parent, Rect2(box.position, Vector2(width, box.size.y)), color, color, 8)


## Функция `icon`: часть поведения модуля; подробнее см. реализацию ниже.
func icon(parent: Node, name: String, box: Rect2, color: Color) -> void:
	var node := ArcadeIcon.new()
	node.kind = name
	node.tint = color
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent, node, box)


## Функция `scenery`: часть поведения модуля; подробнее см. реализацию ниже.
func scenery(parent: Node, box: Rect2) -> void:
	var node := Meadow.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent, node, box)


## Вложенный тип `Meadow`: часть поведения модуля; подробнее см. реализацию ниже.
class Meadow extends Control:
	## Функция `_draw`: обработка отдельного шага логики модуля.
	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, size / Vector2(540, 490))
		draw_circle(Vector2(288, 246), 186, Color("#d3ebd9"), true, -1, true)
		draw_circle(Vector2(288, 246), 152, Color("#eaf7e9"), true, -1, true)
		var ridge := PackedVector2Array([
			Vector2(121, 358), Vector2(190, 292), Vector2(226, 323),
			Vector2(331, 221), Vector2(450, 348), Vector2(438, 369),
			Vector2(137, 377),
		])
		draw_colored_polygon(ridge, Color("#dceee0"))
		draw_circle(Vector2(451, 141), 8, Color("#f1d897"), true, -1, true)
		draw_circle(Vector2(120, 284), 5, Color("#bddcc6"), true, -1, true)


## Вложенный тип `ArcadeIcon`: часть поведения модуля; подробнее см. реализацию ниже.
class ArcadeIcon extends Control:
	var kind := ""
	var tint := Color.WHITE

	## Функция `_draw`: обработка отдельного шага логики модуля.
	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, size / 32.0)
		match kind:
			"coin":
				draw_circle(Vector2(16, 16), 14, Color("#ba6437"), true, -1, true)
				draw_circle(Vector2(16, 14.5), 12.3, tint, true, -1, true)
				draw_arc(Vector2(16, 14.5), 8.6, 0.0, TAU, 28, Color("#8b4f36"), 1.5, true)
				polygon([Vector2(16, 8), Vector2(20, 14.5), Vector2(16, 21), Vector2(12, 14.5)], Color("#8b4f36"))
			"brand":
				polygon([Vector2(16, 0), Vector2(31, 8), Vector2(31, 25), Vector2(16, 32), Vector2(1, 25), Vector2(1, 8)], tint)
				path([Vector2(6, 22), Vector2(13, 11), Vector2(17, 17), Vector2(22, 8), Vector2(27, 22)], Color.WHITE, 2.55)
			"speaker":
				polygon([Vector2(4, 12), Vector2(9, 12), Vector2(15, 7), Vector2(15, 25), Vector2(9, 20), Vector2(4, 20)], tint)
				draw_arc(Vector2(15, 16), 8, -0.83, 0.83, 18, tint, 2.4, true)
				draw_arc(Vector2(15, 16), 13, -0.83, 0.83, 18, tint, 2.4, true)
			"heart":
				draw_circle(Vector2(11, 11), 6, tint, true, -1, true)
				draw_circle(Vector2(21, 11), 6, tint, true, -1, true)
				polygon([Vector2(5, 13), Vector2(27, 13), Vector2(25, 18), Vector2(16, 27), Vector2(7, 18)], tint)
			"moon":
				polygon([Vector2(17, 2), Vector2(11, 4), Vector2(7, 8), Vector2(5, 14),
					Vector2(6, 21), Vector2(11, 26), Vector2(17, 28), Vector2(23, 26),
					Vector2(28, 21), Vector2(22, 21), Vector2(17, 18), Vector2(14, 13),
					Vector2(14, 8)], tint)
				draw_circle(Vector2(24, 9), 2.0, tint, true, -1, true)
			"food":
				path([Vector2(4, 15), Vector2(28, 15), Vector2(25, 23), Vector2(21, 26), Vector2(11, 26), Vector2(7, 23), Vector2(4, 15)], tint, 2.5)
				draw_arc(Vector2(16, 16), 9, PI, TAU, 16, tint, 2.5, true)
				draw_circle(Vector2(16, 5), 1.8, tint, true, -1, true)
			"home":
				path([Vector2(3, 16), Vector2(16, 5), Vector2(29, 16), Vector2(26, 16), Vector2(26, 27), Vector2(6, 27), Vector2(6, 16)], tint, 2.45)
				path([Vector2(13, 27), Vector2(13, 20), Vector2(19, 20), Vector2(19, 27)], tint, 2.0)
			"map":
				path([Vector2(4, 25), Vector2(11, 22), Vector2(16, 10), Vector2(22, 16), Vector2(28, 6)], tint, 2.5)
				for dot in [Vector2(4, 25), Vector2(16, 10), Vector2(28, 6)]:
					draw_circle(dot, 3.8, tint, true, -1, true)
			"shop":
				path([Vector2(5, 13), Vector2(27, 13), Vector2(25, 28), Vector2(7, 28), Vector2(5, 13)], tint, 2.5)
				draw_arc(Vector2(16, 12), 6, PI, TAU, 20, tint, 2.5, true)
			"bank":
				path([Vector2(4, 13), Vector2(16, 5), Vector2(28, 13), Vector2(4, 13)], tint, 2.3)
				path([Vector2(5, 26), Vector2(27, 26)], tint, 2.4)
				for x in [9, 16, 23]:
					path([Vector2(x, 15), Vector2(x, 24)], tint, 2.3)
			"gear":
				draw_circle(Vector2(16, 16), 8.5, tint, false, 3.0, true)
				draw_circle(Vector2(16, 16), 2.4, tint, true, -1, true)
				for i in range(8):
					var direction := Vector2.RIGHT.rotated(i * TAU / 8.0)
					draw_line(Vector2(16, 16) + direction * 10, Vector2(16, 16) + direction * 13, tint, 3.0, true)
			"book":
				path([Vector2(4, 7), Vector2(13, 7), Vector2(16, 10), Vector2(19, 7), Vector2(28, 7), Vector2(28, 24), Vector2(19, 24), Vector2(16, 27), Vector2(13, 24), Vector2(4, 24), Vector2(4, 7)], tint, 2.3)
				path([Vector2(16, 10), Vector2(16, 27)], tint, 2.0)
			"jacket", "hawaii":
				polygon([Vector2(11, 5), Vector2(5, 7), Vector2(1, 16), Vector2(7, 20), Vector2(10, 16), Vector2(9, 28), Vector2(23, 28), Vector2(22, 16), Vector2(25, 20), Vector2(31, 16), Vector2(27, 7), Vector2(21, 5), Vector2(16, 10)], tint)
				path([Vector2(16, 10), Vector2(16, 27)], Color("#1a2650"), 1.45)
				if kind == "hawaii":
					draw_circle(Vector2(20, 15), 2, Color("#fbe586"), true, -1, true)
					draw_circle(Vector2(12, 21), 1.9, Color("#fbe586"), true, -1, true)
			"medkit":
				polygon([Vector2(4, 9), Vector2(28, 9), Vector2(28, 27), Vector2(4, 27)], tint)
				path([Vector2(11, 9), Vector2(11, 5), Vector2(21, 5), Vector2(21, 9)], tint, 2.5)
				path([Vector2(12, 18), Vector2(20, 18)], Color("#963661"), 2.8)
				path([Vector2(16, 14), Vector2(16, 22)], Color("#963661"), 2.8)
			"carb":
				draw_circle(Vector2(10, 16), 7.5, tint, true, -1, true)
				draw_circle(Vector2(22, 16), 7.5, tint, true, -1, true)
				draw_rect(Rect2(8, 12, 16, 12), tint)
				for x in [11, 17, 23]:
					path([Vector2(x + 2, 12), Vector2(x - 1, 16)], Color("#8b4f36"), 1.5)
			"fat":
				polygon([Vector2(3, 15), Vector2(19, 6), Vector2(29, 15), Vector2(29, 25), Vector2(3, 25)], tint)
				for dot in [Vector2(9, 20), Vector2(19, 21), Vector2(24, 17), Vector2(17, 12)]:
					draw_circle(dot, 1.6, Color("#995632"), true, -1, true)
			"protein":
				draw_line(Vector2(7, 26), Vector2(19, 14), Color("#ffe5a8"), 5.1, true)
				draw_circle(Vector2(6, 25), 3.5, Color("#ffe5a8"), true, -1, true)
				draw_circle(Vector2(9, 28), 2.7, Color("#ffe5a8"), true, -1, true)
				draw_circle(Vector2(21, 12), 9.0, tint, true, -1, true)
			"dessert":
				polygon([Vector2(4, 15), Vector2(17, 8), Vector2(28, 15), Vector2(28, 26), Vector2(4, 26)], tint)
				path([Vector2(4, 20), Vector2(28, 20)], Color("#ffdeb4"), 2.2)
				draw_circle(Vector2(17, 8), 3.4, Color("#ec627a"), true, -1, true)
			"star":
				var vertices := PackedVector2Array()
				for i in range(10):
					var point := Vector2.UP.rotated(i * TAU / 10.0)
					vertices.append(Vector2(16, 16) + point * (14.0 if i % 2 == 0 else 6.0))
				draw_colored_polygon(vertices, tint)

	## Функция `path`: обработка отдельного шага логики модуля.
	func path(points: Array, color: Color, thickness: float) -> void:
		draw_polyline(PackedVector2Array(points), color, thickness, true)

	## Функция `polygon`: обработка отдельного шага логики модуля.
	func polygon(points: Array, color: Color) -> void:
		draw_colored_polygon(PackedVector2Array(points), color)
