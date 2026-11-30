extends Control

const UI = preload("res://scripts/arcade_ui.gd")
const Tie = preload("res://scripts/tie_face.gd")
const StorySticker = preload("res://scripts/tie_story_sticker.gd")
const Backdrop = preload("res://scripts/tie_notebook_backdrop.gdshader")
const PAPER_SIZE := Vector2(1150, 750)
const FLIGHT_SIZE := Vector2(246, 368)
const INK := Color("#302945")
const MUTED := Color("#574f6a")
const INK_GREEN := Color("#1b634a")
const LAVENDER := Color("#f0ecfe")
const TINTS := [Color("#eee6ff"), Color("#daf1e3"), Color("#fff0cc"), Color("#fbe2e9")]

var _game: Variant
var _ui := UI.new()
var _steps: Array
var _index := 0
var _story := ""
var _action_text: String
var _on_close: Callable
var _on_finish: Callable
var _finished := false
var _rendered_frame := Rect2()
var _rendered_safe := Rect2()
var _shade: ColorRect
var _blur: ShaderMaterial
var _paper: Control
var _rays: SpeedLines
var _scene: Control
var _page_content: Control
var _flight: Control
var _close_button: Button
var _previous: Button
var _next: Button
var _counter: Label
var _opening: Tween


func show_lesson(game: Variant, title: String, steps: Array, source: String, origin: Vector2,
		action_text: String, on_close: Callable, on_finish: Callable) -> void:
	if _game != null:
		return
	_game = game
	_steps = steps if not steps.is_empty() else [{"title": title}]
	_story = StorySticker.TOPICS.get(title, "")
	_action_text = action_text if not action_text.is_empty() else "Готово"
	_on_close = on_close
	_on_finish = on_finish
	_ui.motion = game.state.prefs.get("motion", true)
	mouse_filter = MOUSE_FILTER_IGNORE
	_shade = ColorRect.new()
	_shade.mouse_filter = MOUSE_FILTER_STOP
	_blur = ShaderMaterial.new()
	_blur.shader = Backdrop
	_shade.material = _blur
	add_child(_shade)
	_rays = SpeedLines.new()
	_rays.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_rays)
	_build_paper(title, source)
	_layout_screen()
	_show_step()
	if _ui.motion:
		_zoom_from(origin)
	else:
		_set_blur(1.0)
		_reveal_paper()


func close_lesson() -> void:
	_dismiss(false)


func _dismiss(completed: bool) -> void:
	if _finished:
		return
	_finished = true
	if _opening and _opening.is_running():
		_opening.kill()
	hide()
	queue_free()
	if _on_close.is_valid():
		_on_close.call()
	if completed and _on_finish.is_valid():
		_on_finish.call()


func _process(_delta: float) -> void:
	if _game != null:
		_layout_screen()


func _layout_screen() -> void:
	var frame: Rect2 = _game.screen_frame
	var safe := frame.intersection(Rect2(_game.hud.position, _game.hud.size))
	if not safe.has_area():
		safe = frame
	if frame == _rendered_frame and safe == _rendered_safe:
		return
	_rendered_frame = frame
	_rendered_safe = safe
	_shade.position = frame.position
	_shade.size = frame.size
	_rays.position = frame.position
	_rays.size = frame.size
	_rays.queue_redraw()
	var fit := minf(1.0, minf(maxf(1.0, safe.size.x - 56.0) / PAPER_SIZE.x,
		maxf(1.0, safe.size.y - 52.0) / PAPER_SIZE.y))
	_paper.scale = Vector2.ONE * fit
	_paper.position = safe.get_center() - PAPER_SIZE * fit * 0.5


func _build_paper(title: String, source: String) -> void:
	_paper = _ui.panel(self, Rect2(Vector2.ZERO, PAPER_SIZE), Color("#fffefa"), Color("#ddd2ec"), 32)
	_paper.hide()
	_paper.add_theme_stylebox_override("panel", _paper_style())
	var ruling := NotebookRuling.new()
	ruling.mouse_filter = MOUSE_FILTER_IGNORE
	_ui.place(_paper, ruling, Rect2(Vector2.ZERO, PAPER_SIZE))

	_ui.label(_paper, "Галстук-наставник", Rect2(87, 30, 622, 28), 20, INK_GREEN, true)
	_ui.label(_paper, title, Rect2(86, 60, 944, 77), 39, INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	_close_button = _ui.button(_paper, "×", Rect2(1068, 33, 53, 51), close_lesson, LAVENDER, 32)
	_close_button.accessibility_name = "Закрыть подсказку"

	_scene = _ui.panel(_paper, Rect2(87, 307, 1014, 240), Color("#f8f5ff"), Color("#e1d7f4"), 23)
	var decorations := StageMarks.new()
	decorations.mouse_filter = MOUSE_FILTER_IGNORE
	_ui.place(_scene, decorations, Rect2(3, 3, 1008, 234))
	var mascot := _make_tie()
	_ui.place(_scene, mascot, Rect2(31, 23, 118, 185))

	if not source.is_empty():
		_ui.label(_paper, source, Rect2(87, 638, 1014, 29), 16, MUTED, false,
			HORIZONTAL_ALIGNMENT_LEFT, true)
	_previous = _ui.button(_paper, "← Назад", Rect2(87, 683, 158, 46), _advance.bind(-1), LAVENDER, 20)
	_counter = _ui.label(_paper, "", Rect2(426, 692, 298, 29), 19, MUTED, true,
		HORIZONTAL_ALIGNMENT_CENTER)
	_next = _ui.button(_paper, "", Rect2(824, 677, 277, 55), _advance.bind(1), INK_GREEN, 22)


func _paper_style() -> StyleBoxFlat:
	var style := _ui.style(Color("#fffefa"), Color("#d8c9e8"), 32)
	style.shadow_color = Color("#2d173963")
	style.shadow_size = 30
	style.shadow_offset = Vector2(0, 13)
	return style


func _make_tie() -> Control:
	var mascot := Tie.new()
	mascot.reduced_motion = not _ui.motion
	return mascot


func _zoom_from(origin: Vector2) -> void:
	var center := _rendered_safe.get_center()
	var target := center - Vector2(0, 29)
	_rays.center = target - _rendered_frame.position
	_rays.modulate.a = 0.0
	_flight = _make_tie()
	_ui.place(self, _flight, Rect2(origin - FLIGHT_SIZE * 0.5, FLIGHT_SIZE))
	_flight.pivot_offset = FLIGHT_SIZE * 0.5
	_flight.scale = Vector2.ONE * 0.18
	_flight.rotation = -0.18
	_opening = create_tween().set_parallel()
	_opening.tween_property(_flight, "position", target - FLIGHT_SIZE * 0.5, 0.39).set_trans(Tween.TRANS_CUBIC)
	_opening.tween_property(_flight, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_opening.tween_property(_flight, "rotation", 0.06, 0.44).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_opening.tween_method(_set_blur, 0.0, 1.0, 0.42)
	_opening.tween_property(_rays, "modulate:a", 1.0, 0.27)
	_opening.chain().tween_callback(_reveal_paper)


func _set_blur(value: float) -> void:
	_blur.set_shader_parameter("amount", value)


func _reveal_paper() -> void:
	_paper.show()
	_next.grab_focus()
	if not _ui.motion:
		_rays.hide()
		return
	var paper_position := _paper.position
	_paper.position.y += 24
	_paper.modulate.a = 0.0
	_opening = create_tween().set_parallel()
	_opening.tween_property(_paper, "modulate:a", 1.0, 0.25)
	_opening.tween_property(_paper, "position", paper_position, 0.27).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_opening.tween_property(_flight, "scale", Vector2.ONE * 1.32, 0.23)
	_opening.tween_property(_flight, "modulate:a", 0.0, 0.21)
	_opening.tween_property(_rays, "modulate:a", 0.0, 0.24)
	_opening.chain().tween_callback(_clear_zoom)


func _clear_zoom() -> void:
	_rays.hide()
	_flight.queue_free()


func _advance(amount: int) -> void:
	if _index + amount >= _steps.size():
		_dismiss(true)
		return
	_index = maxi(0, _index + amount)
	_show_step()


func _show_step() -> void:
	if is_instance_valid(_page_content):
		_page_content.free()
	_page_content = Control.new()
	_page_content.mouse_filter = MOUSE_FILTER_IGNORE
	_ui.place(_paper, _page_content, Rect2(Vector2.ZERO, PAPER_SIZE))

	var raw: Variant = _steps[_index]
	var step: Dictionary = raw if raw is Dictionary else {"text": str(raw)}
	var title := str(step.get("title", ""))
	var body := str(step.get("text", step.get("body", step.get("caption", ""))))
	var result := str(step.get("result", ""))
	_ui.label(_page_content, title, Rect2(87, 150, 1014, 52), 32, INK, true,
		HORIZONTAL_ALIGNMENT_LEFT, true)
	var font_size := 25 if body.length() < 205 else 23
	_ui.label(_page_content, body, Rect2(88, 207, 996, 87), font_size, INK,
		false, HORIZONTAL_ALIGNMENT_LEFT, true)
	var figures: Variant = step.get("board", step.get("chips", []))
	var icons: Variant = step.get("icons", [])
	var fallback := str(step.get("visual", step.get("icon", "")))
	if figures is Array:
		_draw_figures(figures, icons if icons is Array else [], fallback)
	if not result.is_empty():
		_ui.panel(_page_content, Rect2(87, 568, 1014, 61), Color("#e3f3e8"), Color("#bddfc9"), 13)
		_ui.label(_page_content, result, Rect2(106, 571, 976, 55), 23, INK_GREEN, true,
			HORIZONTAL_ALIGNMENT_CENTER, true)

	_previous.disabled = _index == 0
	_counter.text = "Шаг %d из %d" % [_index + 1, _steps.size()]
	_next.text = _action_text if _index + 1 == _steps.size() else "Дальше  →"
	_close_button.focus_next = _next.get_path() if _previous.disabled else _previous.get_path()
	_close_button.focus_previous = _next.get_path()
	_previous.focus_next = _next.get_path()
	_previous.focus_previous = _close_button.get_path()
	_next.focus_next = _close_button.get_path()
	_next.focus_previous = _close_button.get_path() if _previous.disabled else _previous.get_path()
	if not _previous.disabled:
		_previous.focus_neighbor_right = _next.get_path()
		_next.focus_neighbor_left = _previous.get_path()
	if _previous.disabled and _previous.has_focus():
		_next.grab_focus()


func _draw_figures(figures: Array, icons: Array, fallback: String) -> void:
	var columns := mini(4, figures.size())
	if columns == 0:
		return
	var rows := ceili(float(figures.size()) / columns)
	var gap := 28.0
	var width := (794.0 - (columns - 1.0) * gap) / columns
	var height := minf(163.0, (200.0 - (rows - 1.0) * 8.0) / rows)
	var top := 307.0 + (240.0 - (height * rows + (rows - 1.0) * 8.0)) / 2.0
	for i in figures.size():
		var caption := str(figures[i])
		var x := 285.0 + (i % columns) * (width + gap)
		var y := top + floori(float(i) / columns) * (height + 8.0)
		var tint: Color = TINTS[i % TINTS.size()]
		var card := _ui.panel(_page_content, Rect2(x, y, width, height), tint,
			tint.darkened(0.12), 15)
		var icon := str(icons[i]) if i < icons.size() else _icon_for(caption, fallback, i)
		var short_card := height < 125.0
		var icon_size := 34.0 if short_card else 52.0
		var sticker_width := 68.0 if not short_card and not _story.is_empty() else icon_size
		_draw_sticker(card, icon, Rect2((width - sticker_width) / 2.0, 8, sticker_width, icon_size), tint, i)
		var inset := icon_size + 8
		var caption_font := 21
		if caption.length() > 43 or short_card:
			caption_font = 17
		_ui.label(card, caption, Rect2(8, inset, width - 16, height - inset - 4), caption_font,
			INK, true, HORIZONTAL_ALIGNMENT_CENTER, true)
		_slide_in(card, i)
		if i % columns < columns - 1 and i + 1 < figures.size():
			var arrow := _ui.label(_page_content, "→", Rect2(x + width, y, gap, height),
				25, INK_GREEN, true, HORIZONTAL_ALIGNMENT_CENTER)
			_slide_in(arrow, i + 1)


func _slide_in(piece: Control, order: int) -> void:
	if not _ui.motion:
		return
	var y := piece.position.y
	piece.position.y += 13.0
	piece.modulate.a = 0.0
	var motion := piece.create_tween().set_parallel()
	var delay := 0.10 + order * 0.10
	motion.tween_property(piece, "modulate:a", 1.0, 0.20).set_delay(delay)
	motion.tween_property(piece, "position:y", y, 0.31).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _icon_for(caption: String, fallback: String, order: int) -> String:
	var words := caption.to_lower()
	if "сон" in words or "отдых" in words or "час" in words:
		return "moon"
	if "здоров" in words or "аптеч" in words or "леч" in words:
		return "heart"
	if "куртк" in words or "рубаш" in words or "одеж" in words:
		return "jacket"
	if "еда" in words or "хлеб" in words or "корм" in words or "сытост" in words:
		return "food"
	if "банк" in words or "вклад" in words or "счёт" in words:
		return "bank"
	if "товар" in words or "корзин" in words or "покуп" in words:
		return "shop"
	if "%" in words or "×" in words or "+" in words or "=" in words or "−" in words:
		return "calculator"
	if "сом" in words or "монет" in words or "бюджет" in words:
		return "coin"
	if not fallback.is_empty():
		match fallback:
			"sleep", "rest":
				return "moon"
			"savings":
				return "bank"
			"budget", "money":
				return "coin"
			"study", "lesson":
				return "book"
			"health", "care":
				return "heart"
			_:
				return fallback
	return ["receipt", "calculator", "star"][order % 3]


func _draw_sticker(parent: Control, icon: String, bounds: Rect2, tint: Color, order: int) -> void:
	if not _story.is_empty():
		var story := StorySticker.new()
		story.kind = _story
		story.step = _index
		story.card = order
		story.mouse_filter = MOUSE_FILTER_IGNORE
		_ui.place(parent, story, bounds)
		return
	if icon in ["moon", "heart", "jacket", "food", "bank", "shop", "coin", "star", "book",
			"gear", "home", "map", "medkit", "speaker", "dessert", "protein", "carb", "hawaii"]:
		var ink := tint.darkened(0.56)
		if icon == "coin":
			ink = Color("#ffc97c")
		_ui.icon(parent, icon, bounds.grow(-5.0), ink)
		return
	var sticker := MathSticker.new()
	sticker.calculator = icon in ["calculator", "math", "percent"]
	sticker.mouse_filter = MOUSE_FILTER_IGNORE
	_ui.place(parent, sticker, bounds)


class MathSticker extends Control:
	var calculator := false

	func _draw() -> void:
		draw_set_transform(size * 0.5, -0.13, size / 48.0)
		var edge := Color("#70648d")
		if calculator:
			draw_rect(Rect2(-15, -20, 30, 40), Color("#dac8ff"))
			draw_rect(Rect2(-15, -20, 30, 40), edge, false, 1.8, true)
			draw_rect(Rect2(-10, -15, 20, 9), Color("#fffafa"))
			for row in range(3):
				for column in range(3):
					draw_circle(Vector2(-8 + column * 8, row * 5), 1.8, edge, true, -1.0, true)
		else:
			draw_rect(Rect2(-14, -19, 28, 37), Color("#fffdf6"))
			draw_rect(Rect2(-14, -19, 28, 37), edge, false, 1.8, true)
			for row in range(3):
				draw_line(Vector2(-8, -8 + row * 7), Vector2(5 - row, -8 + row * 7),
					edge, 1.7, true)
			draw_circle(Vector2(12, 12), 7, Color("#efb5cd"), true, -1.0, true)


class SpeedLines extends Control:
	var center := Vector2.ZERO

	func _draw() -> void:
		var radius := size.length() * 0.56
		for i in range(32):
			var direction := Vector2.RIGHT.rotated(i * TAU / 32.0 + 0.07 * sin(i * 2.5))
			var inner := 176.0 + 63.0 * absf(sin(i * 7.4))
			var outer := minf(radius, inner + 126.0 + 510.0 * absf(sin(i * 4.3)))
			var color := Color("#f8e8ff8c") if i % 3 else Color("#fff0abb0")
			var near := center + direction * inner
			var far := center + direction * outer
			var perpendicular := direction.orthogonal()
			draw_colored_polygon(PackedVector2Array([near, far - perpendicular * 3,
				far + perpendicular * 4]), color)


class StageMarks extends Control:
	func _draw() -> void:
		draw_circle(Vector2(91, 119), 78, Color("#efe7fe"), true, -1.0, true)
		draw_arc(Vector2(91, 119), 83, 0.4, 5.6, 50, Color("#dfd0fa"), 1.8, true)
		draw_arc(Vector2(91, 119), 89, 2.9, 5.5, 25, Color("#e7d9fc"), 1.35, true)
		_sparkle(Vector2(151, 45), 14.0, Color("#e9b9de"))
		_sparkle(Vector2(27, 180), 8.5, Color("#b4dbc8"))
		_sparkle(Vector2(154, 170), 6.0, Color("#f2d394"))
		draw_line(Vector2(176, 122), Vector2(189, 122), Color("#a499bf"), 2.0, true)
		draw_line(Vector2(185, 118), Vector2(190, 122), Color("#a499bf"), 2.0, true)
		draw_line(Vector2(190, 122), Vector2(185, 126), Color("#a499bf"), 2.0, true)

	func _sparkle(at: Vector2, radius: float, tint: Color) -> void:
		var points := PackedVector2Array()
		for i in range(8):
			var distance := radius if i % 2 == 0 else radius * 0.39
			points.append(at + Vector2.RIGHT.rotated(i * TAU / 8.0) * distance)
		draw_colored_polygon(points, tint)


class NotebookRuling extends Control:
	func _draw() -> void:
		for y in range(153, 654, 25):
			draw_line(Vector2(71, y), Vector2(size.x - 24, y), Color("#d8d1f04f"), 1.0)
		draw_line(Vector2(66, 25), Vector2(66, size.y - 23), Color("#edb8d389"), 1.8)
		for y in range(52, 716, 58):
			draw_circle(Vector2(28, y), 6.2, Color("#ddd5e9"), true, -1.0, true)
			draw_arc(Vector2(13, y), 15, -1.18, 1.18, 18, Color("#9d90b2"), 2.9, true)
