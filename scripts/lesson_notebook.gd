extends RefCounted
## Модуль: Интерактивный конспект урока с последовательностью объяснений и практики.

## Константа `UI`: часть поведения модуля; подробнее см. реализацию ниже.
const UI = preload("res://scripts/arcade_ui.gd")
## Константа `PAPER`: часть поведения модуля; подробнее см. реализацию ниже.
const PAPER := Color("#fff8e9")
## Константа `PAPER_EDGE`: часть поведения модуля; подробнее см. реализацию ниже.
const PAPER_EDGE := Color("#d4c4a8")
## Константа `TILE`: часть поведения модуля; подробнее см. реализацию ниже.
const TILE := Color("#fffdfa")
## Константа `BOOK_SIZE`: часть поведения модуля; подробнее см. реализацию ниже.
const BOOK_SIZE := Vector2(814, 638)
## Константа `ROUTE_NAMES`: часть поведения модуля; подробнее см. реализацию ниже.
const ROUTE_NAMES := ["Первые шаги", "Следующий шаг", "Вызов ФЕМО"]
## Константа `MARGIN`: часть поведения модуля; подробнее см. реализацию ниже.
const MARGIN := 67.0
## Константа `WIDTH`: часть поведения модуля; подробнее см. реализацию ниже.
const WIDTH := 704.0


## Функция `_open_book`: часть поведения модуля; подробнее см. реализацию ниже.
func _open_book(game: Variant) -> Control:
	var ui: Variant = game.ui
	var book := Control.new()
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame: Rect2 = game.study_frame()
	ui.place(game.body, book, frame)
	var cover: Panel = ui.panel(book, Rect2(-13, -9, 841, 659), Color("#96a286"), Color("#748168"), 28)
	var binding: StyleBoxFlat = ui.style(Color("#96a286"), Color("#748168"), 28)
	binding.shadow_color = Color("#3c302c48")
	binding.shadow_size = 11
	binding.shadow_offset = Vector2(1, 9)
	cover.add_theme_stylebox_override("panel", binding)
	ui.panel(book, Rect2(5, 3, 814, 641), Color("#dbcfb6"), PAPER_EDGE, 24)
	ui.panel(book, Rect2(Vector2.ZERO, BOOK_SIZE), PAPER, PAPER_EDGE, 23)
	var ruling := Ruling.new()
	ruling.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(book, ruling, Rect2(Vector2.ZERO, BOOK_SIZE))
	return book


## Функция `build_index`: часть поведения модуля; подробнее см. реализацию ниже.
func build_index(game: Variant) -> Control:
	if game.mobile_ui:
		return _mobile_index(game)
	var ui: Variant = game.ui
	var state: Variant = game.state
	var book := _open_book(game)
	var chapter: int = clampi(game.map_chapter, 0, ROUTE_NAMES.size() - 1)
	ui.label(book, _route_status(state, chapter), Rect2(MARGIN, 16, WIDTH, 41), 20, UI.GREEN, true)
	ui.label(book, "Маршрут задач", Rect2(MARGIN, 52, WIDTH, 67), 43, UI.INK, true)
	for i in ROUTE_NAMES.size():
		ui.button(book, ROUTE_NAMES[i], Rect2(MARGIN + i * 236, 129, 226, 50),
			game.choose_chapter.bind(i), UI.GREEN if i == chapter else TILE, 20)
	var indices: Array[int] = state.route_indices(chapter)
	for position in indices.size():
		var index := indices[position]
		var lesson: Dictionary = state.lessons[index]
		var solved: bool = state.is_lesson_done(index)
		var row: Panel = ui.panel(book, Rect2(MARGIN, 193 + position * 66, WIDTH, 59), TILE, PAPER_EDGE, 14)
		ui.panel(row, Rect2(10, 9, 40, 41), UI.MINT, Color.TRANSPARENT, 11)
		ui.label(row, "✓" if solved else str(position + 1), Rect2(10, 9, 40, 41), 20, UI.GREEN,
			true, HORIZONTAL_ALIGNMENT_CENTER)
		ui.label(row, lesson.title, Rect2(61, 3, 368, 53), 22, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
		if solved:
			ui.button(row, "Задача", Rect2(452, 7, 105, 44), game.start_lesson.bind(index, false), PAPER, 18)
			ui.button(row, "Практика", Rect2(566, 7, 123, 44), game.start_lesson.bind(index, true), UI.MINT, 18)
		elif state.can_start_lesson(index):
			ui.button(row, "Начать", Rect2(533, 7, 156, 44), game.start_lesson.bind(index, false), UI.GREEN, 19)
		else:
			ui.label(row, "Следом по маршруту", Rect2(474, 7, 214, 44), 16, UI.MUTED, false, HORIZONTAL_ALIGNMENT_RIGHT)
	var bonus: int = state.pending_bonus()
	if bonus > 0:
		ui.icon(book, "coin", Rect2(MARGIN + 4, 559, 32, 32), UI.SUN)
		ui.label(book, "Бонус за уроки", Rect2(MARGIN + 47, 550, 340, 49), 21, UI.INK, true)
		ui.button(book, "Забрать  +%d" % bonus, Rect2(542, 547, 228, 54),
			game.claim_map_bonus, Color("#e9d6b0"), 22)
	return book


## Функция `_route_status`: часть поведения модуля; подробнее см. реализацию ниже.
func _route_status(state: Variant, chapter: int) -> String:
	if chapter == 2:
		return "Дополнительные задачи ФЕМО"
	return "Основной маршрут  ·  %d из %d" % [state.core_completed(), state.core_size()]


## Функция `build`: часть поведения модуля; подробнее см. реализацию ниже.
func build(game: Variant) -> Control:
	if game.mobile_ui:
		return _mobile_lesson(game)
	var ui: Variant = game.ui
	var book := _open_book(game)
	ui.label(book, _lesson_status(game), Rect2(MARGIN, 17, WIDTH, 33), 20, UI.GREEN, true)
	ui.label(book, game.state.lessons[game.lesson_index].title, Rect2(MARGIN, 58, WIDTH, 89),
		38, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.meter(book, Rect2(MARGIN, 147, 150, 6), _progress(game), UI.GREEN)
	match game.phase:
		"read":
			_read(game, book)
		"quiz":
			_quiz(game, book)
		"done":
			_result(game, book)
	return book


## Функция `_lesson_status`: часть поведения модуля; подробнее см. реализацию ниже.
func _lesson_status(game: Variant) -> String:
	if game.phase == "read":
		return "Подготовка" if game.practice else "Мультфильм и задача"
	if game.phase == "quiz":
		return "Новая задача  ·  Шаг %d из 2" % [game.quiz_part + 1]
	return "Итог задачи"


## Функция `_progress`: часть поведения модуля; подробнее см. реализацию ниже.
func _progress(game: Variant) -> float:
	if game.phase == "read":
		return 0.25
	if game.phase == "quiz":
		return 0.50 if game.quiz_part == 0 else 0.75
	return 1.0


## Функция `_read`: часть поведения модуля; подробнее см. реализацию ниже.
func _read(game: Variant, book: Control) -> void:
	var ui: Variant = game.ui
	ui.label(book, "История для разбора", Rect2(MARGIN, 177, WIDTH, 38), 22, UI.GREEN, true)
	ui.label(book, game.question.q, Rect2(MARGIN, 220, WIDTH, 180), 29, UI.INK, false, HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.label(book, str(game.question.get("source", "")), Rect2(MARGIN, 400, WIDTH, 32), 17, UI.MUTED)
	ui.button(book, "Смотреть мультфильм", Rect2(MARGIN, 447, WIDTH, 59), game.open_tie_mentor, UI.GREEN, 25)
	ui.button(book, "Послушать условие", Rect2(MARGIN, 522, 343, 53),
		game.narrate_text.bind(game.question.q), TILE, 19)
	ui.button(book, "Решить новую задачу", Rect2(MARGIN + 361, 522, 343, 53),
		game.open_quiz, TILE, 19)


## Функция `_quiz_stage`: часть поведения модуля; подробнее см. реализацию ниже.
func _quiz_stage(game: Variant) -> Dictionary:
	return game.assessment.first_step if game.quiz_part == 0 else game.assessment


## Функция `_quiz_prompt`: часть поведения модуля; подробнее см. реализацию ниже.
func _quiz_prompt(game: Variant, stage: Dictionary) -> String:
	return stage.q if game.quiz_part == 0 else "Какой ответ получается?"


## Функция `_quiz`: часть поведения модуля; подробнее см. реализацию ниже.
func _quiz(game: Variant, book: Control) -> void:
	var ui: Variant = game.ui
	var step := _quiz_stage(game)
	var prompt := _quiz_prompt(game, step)
	ui.label(book, game.assessment.q, Rect2(MARGIN, 168, WIDTH, 118), 23, UI.INK, true,
		HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.label(book, prompt, Rect2(MARGIN, 288, WIDTH, 39), 23, UI.GREEN, true)
	for i in game.answer_order.size():
		var index: int = game.answer_order[i]
		var button: Button = ui.button(book, "", Rect2(MARGIN, 333 + i * 55, WIDTH, 48),
			game.submit_answer.bind(i), TILE, 20)
		button.accessibility_name = str(step.opts[index])
		ui.panel(button, Rect2(12, 6, 35, 35), UI.MINT, Color.TRANSPARENT, 11)
		ui.label(button, str(i + 1), Rect2(12, 6, 35, 35), 19, UI.GREEN, true, HORIZONTAL_ALIGNMENT_CENTER)
		ui.label(button, step.opts[index], Rect2(56, 0, WIDTH - 67, 48), 20, UI.INK,
			true, HORIZONTAL_ALIGNMENT_LEFT, true)
	if not game.feedback.is_empty():
		ui.label(book, game.feedback, Rect2(MARGIN, 497, WIDTH, 58), 20, UI.GREEN, false,
			HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.button(book, "Подсказка галстука", Rect2(MARGIN, 563, 348, 51),
		game.open_tie_mentor, UI.MINT, 19)
	ui.button(book, "Послушать условие", Rect2(MARGIN + 365, 563, 339, 51),
		game.narrate_text.bind(str(game.assessment.q) + " " + prompt), TILE, 19)


## Функция `_result_text`: часть поведения модуля; подробнее см. реализацию ниже.
func _result_text(game: Variant) -> String:
	if game.reviewing:
		return "Задача решена"
	return "Решено самостоятельно" if game.result.get("independent", false) else "Решено с поддержкой"


## Функция `_payout_text`: часть поведения модуля; подробнее см. реализацию ниже.
func _payout_text(game: Variant) -> String:
	var amount: int = game.result.get("reward", 0)
	if amount > 0:
		return "+" + game.coin_amount(amount)
	return "" if game.reviewing else "Награда за практику сегодня уже получена."


## Функция `_result`: часть поведения модуля; подробнее см. реализацию ниже.
func _result(game: Variant, book: Control) -> void:
	var ui: Variant = game.ui
	ui.icon(book, "star", Rect2(MARGIN, 195, 34, 34), Color("#bd843c"))
	ui.label(book, _result_text(game), Rect2(MARGIN + 47, 186, WIDTH - 47, 52), 30, UI.GREEN, true)
	ui.label(book, game.assessment.explanation, Rect2(MARGIN, 244, WIDTH, 135), 27, UI.INK,
		false, HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.label(book, _payout_text(game), Rect2(MARGIN, 414, WIDTH, 43), 23, UI.GREEN, true)
	if game.result.has("achievement"):
		ui.label(book, str(game.result.achievement), Rect2(MARGIN, 458, WIDTH, 44), 21, UI.GOLD, true)
	elif game.result.get("season_changed", false):
		ui.label(book, "Новый сезон: %s. Загляни в «Заботу»." % game.SEASONS[game.state.season()].to_lower(),
			Rect2(MARGIN, 458, WIDTH, 44), 20, UI.MUTED)
	elif game.result.get("weather_hurt", false):
		ui.label(book, "Дома можно выбрать одежду потеплее.", Rect2(MARGIN, 458, WIDTH, 44), 20, UI.MUTED)
	ui.button(book, "Все задачи", Rect2(MARGIN, 531, 388, 60), game.navigate.bind("map"), UI.GREEN, 24)
	ui.button(book, "Домой", Rect2(MARGIN + 404, 531, 300, 60), game.navigate.bind("home"), UI.MINT, 22)


## Функция `_mobile_book`: часть поведения модуля; подробнее см. реализацию ниже.
func _mobile_book(game: Variant) -> MobileBook:
	var book := MobileBook.new()
	book.game = game
	game.body.add_child(book)
	return book


## Функция `_mobile_index`: часть поведения модуля; подробнее см. реализацию ниже.
func _mobile_index(game: Variant) -> Control:
	var book := _mobile_book(game)
	var state: Variant = game.state
	var chapter: int = clampi(game.map_chapter, 0, ROUTE_NAMES.size() - 1)
	book.caption("Маршрут задач", 24, true)
	book.caption(_route_status(state, chapter), 16, false, UI.MUTED)
	var tabs := book.row()
	for i in ROUTE_NAMES.size():
		book.action(ROUTE_NAMES[i], game.choose_chapter.bind(i), UI.GREEN if i == chapter else TILE, tabs)
	for index in state.route_indices(chapter):
		var lesson: Dictionary = state.lessons[index]
		book.caption(lesson.title, 18, true)
		if state.is_lesson_done(index):
			var choices := book.row()
			book.action("Задача", game.start_lesson.bind(index, false), TILE, choices)
			book.action("Практика", game.start_lesson.bind(index, true), UI.MINT, choices)
		elif state.can_start_lesson(index):
			book.action("Начать", game.start_lesson.bind(index, false), UI.GREEN)
		else:
			book.caption("Следом по маршруту", 16, false, UI.MUTED)
	var bonus: int = state.pending_bonus()
	if bonus > 0:
		book.action("Забрать бонус  +%d" % bonus, game.claim_map_bonus, UI.MINT)
	return book


## Функция `_mobile_lesson`: часть поведения модуля; подробнее см. реализацию ниже.
func _mobile_lesson(game: Variant) -> Control:
	var book := _mobile_book(game)
	book.caption(_lesson_status(game), 16, true, UI.GREEN)
	book.caption(game.state.lessons[game.lesson_index].title, 25, true)
	match game.phase:
		"read":
			book.caption(game.question.q, 19)
			book.action("Смотреть мультфильм", game.open_tie_mentor, UI.GREEN)
			book.action("Решить новую задачу", game.open_quiz, TILE)
			book.action("Послушать условие", game.narrate_text.bind(game.question.q), TILE)
			book.caption(str(game.question.get("source", "")), 16, false, UI.MUTED)
		"quiz":
			var step := _quiz_stage(game)
			var prompt := _quiz_prompt(game, step)
			book.caption(game.assessment.q, 18)
			book.caption(prompt, 18, true, UI.GREEN)
			if not game.feedback.is_empty():
				var caption := book.caption(game.feedback, 17, true, UI.GREEN)
				book.scroll.ensure_control_visible.call_deferred(caption)
			for i in game.answer_order.size():
				var index: int = game.answer_order[i]
				book.action(str(step.opts[index]), game.submit_answer.bind(i), TILE)
			book.action("Подсказка галстука", game.open_tie_mentor, UI.MINT)
			book.action("Послушать условие", game.narrate_text.bind(str(game.assessment.q) + " " + prompt), TILE)
		"done":
			book.caption(_result_text(game), 21, true, UI.GREEN)
			book.caption(game.assessment.explanation, 18)
			var payout := _payout_text(game)
			if not payout.is_empty():
				book.caption(payout, 18, true, UI.GREEN)
			if game.result.has("achievement"):
				book.caption(str(game.result.achievement), 17, true, UI.GOLD)
			var buttons := book.row()
			book.action("Все задачи", game.navigate.bind("map"), UI.GREEN, buttons)
			book.action("Домой", game.navigate.bind("home"), UI.MINT, buttons)
	return book


## Вложенный тип `MobileBook`: часть поведения модуля; подробнее см. реализацию ниже.
class MobileBook extends Panel:
	var game: Variant
	var scroll: ScrollContainer
	var content: VBoxContainer
	var _display_frame := Rect2()
	var _pixels := 0.0


	## Функция `_ready`: обработка отдельного шага логики модуля.
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		add_theme_stylebox_override("panel", game.ui.style(PAPER, PAPER_EDGE, 14))
		scroll = ScrollContainer.new()
		scroll.follow_focus = true
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scroll)
		scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		scroll.offset_left = 2
		scroll.offset_top = 2
		scroll.offset_right = -2
		scroll.offset_bottom = -2

		var margin := MarginContainer.new()
		margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for side in ["left", "top", "right", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 12)
		scroll.add_child(margin)
		content = VBoxContainer.new()
		content.add_theme_constant_override("separation", 9)
		margin.add_child(content)
		_layout()


	## Функция `_process`: обработка отдельного шага логики модуля.
	func _process(_delta: float) -> void:
		_layout()


	## Функция `_layout`: обработка отдельного шага логики модуля.
	func _layout() -> void:
		var frame: Rect2 = game.study_frame()
		var pixels: float = maxf(0.1, game.ui_pixel_scale())
		if frame.is_equal_approx(_display_frame) and is_equal_approx(pixels, _pixels):
			return
		_display_frame = frame
		_pixels = pixels
		position = frame.position
		size = frame.size * pixels
		scale = Vector2.ONE / pixels


	## Функция `caption`: обработка отдельного шага логики модуля.
	func caption(text: String, points: int, bold := false, color := UI.INK) -> Label:
		var label: Label = game.ui.label(content, text, Rect2(), points, color, bold,
			HORIZONTAL_ALIGNMENT_LEFT, true)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.custom_minimum_size.y = points * 1.3
		return label


	## Функция `row`: обработка отдельного шага логики модуля.
	func row() -> HBoxContainer:
		var container := HBoxContainer.new()
		container.add_theme_constant_override("separation", 7)
		content.add_child(container)
		return container


	## Функция `action`: обработка отдельного шага логики модуля.
	func action(text: String, callback: Callable, color: Color, parent: Container = null) -> Button:
		var owner: Container = content if parent == null else parent
		var button: Button = game.ui.button(owner, "", Rect2(), callback, color, 16)
		button.accessibility_name = text
		button.custom_minimum_size.y = 48 if text.length() <= 25 else (60 if text.length() <= 60 else 72)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ink := UI.INK if color.get_luminance() > 0.38 else UI.WHITE
		var label: Label = game.ui.label(button, text, Rect2(), 16, ink, true, HORIZONTAL_ALIGNMENT_CENTER, true)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.offset_left = 9
		label.offset_right = -9
		label.offset_top = 4
		label.offset_bottom = -4
		return button


## Вложенный тип `Ruling`: часть поведения модуля; подробнее см. реализацию ниже.
class Ruling extends Control:
	## Функция `_draw`: обработка отдельного шага логики модуля.
	func _draw() -> void:
		for y in range(188, 607, 36):
			draw_line(Vector2(55, y), Vector2(size.x - 24, y), Color("#9a947717"), 1.0, true)
		draw_line(Vector2(48, 20), Vector2(48, size.y - 24), Color("#bb8d827d"), 2.0, true)
		for y in range(49, 602, 59):
			draw_circle(Vector2(22, y), 6.2, Color("#beafa0"), true, -1.0, true)
			draw_arc(Vector2(10, y - 1.5), 12, -1.15, 1.14, 13, Color("#746b5e"), 3.0, true)
