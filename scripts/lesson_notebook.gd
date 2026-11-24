extends RefCounted

const UI = preload("res://scripts/arcade_ui.gd")
const PAPER := Color("#efe6d2")
const PAPER_EDGE := Color("#d4c4a8")
const BOOK_SIZE := Vector2(814, 638)


func _open_book(game: Variant) -> Control:
	var ui: Variant = game.ui
	var book := Control.new()
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(game.body, book, Rect2(Vector2(70, 115), BOOK_SIZE))
	var cover: Panel = ui.panel(book, Rect2(-15, -10, 845, 663),
		Color("#96a286"), Color("#748168"), 28)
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


func build_index(game: Variant) -> Control:
	var ui: Variant = game.ui
	var state: Variant = game.state
	var book := _open_book(game)
	ui.label(book, "Пройдено %d из %d" % [state.completed, state.lessons.size()], Rect2(78, 19, 704, 40), 20, UI.GREEN, true)
	ui.label(book, "Уроки", Rect2(78, 60, 704, 66), 43, UI.INK, true)
	for chapter in game.SEASONS.size():
		ui.button(book, game.SEASONS[chapter], Rect2(78 + chapter * 177, 131, 165, 49),
			game.choose_chapter.bind(chapter), UI.GREEN if chapter == game.map_chapter else PAPER, 20)
	var first: int = game.map_chapter * 4
	var last := mini(state.lessons.size(), first + 4)
	for index in range(first, last):
		var lesson: Dictionary = state.lessons[index]
		var y := 209 + (index - first) * 79
		var unlocked: bool = index <= state.completed
		var done: bool = index < state.completed
		var row: Panel = ui.panel(book, Rect2(78, y, 696, 66), Color("#f7efdf"), PAPER_EDGE, 14)
		ui.panel(row, Rect2(11, 12, 41, 42), Color("#dce4d0") if unlocked else PAPER, Color.TRANSPARENT, 11)
		ui.label(row, "✓" if done else str(index + 1), Rect2(11, 12, 41, 42), 21,
			UI.GREEN if unlocked else UI.MUTED, true, HORIZONTAL_ALIGNMENT_CENTER)
		ui.label(row, lesson.title, Rect2(65, 5, 439, 56), 23, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
		if unlocked:
			ui.button(row, "Повторить" if done else "Начать", Rect2(522, 10, 162, 46),
				game.start_lesson.bind(index, done), PAPER if done else UI.GREEN, 19)
		else:
			ui.label(row, "Закрыт", Rect2(522, 10, 162, 46), 18, UI.MUTED,
				false, HORIZONTAL_ALIGNMENT_CENTER)
	var bonus: int = state.pending_bonus()
	if bonus > 0:
		ui.icon(book, "coin", Rect2(79, 556, 32, 32), UI.SUN)
		ui.label(book, "Бонус за уроки", Rect2(124, 547, 358, 49), 21, UI.INK, true)
		ui.button(book, "Забрать  +%d" % bonus, Rect2(546, 544, 227, 54),
			game.claim_map_bonus, Color("#e9d6b0"), 22)
	return book


func build(game: Variant) -> Control:
	var ui: Variant = game.ui
	var book := _open_book(game)
	var lesson: Dictionary = game.state.lessons[game.lesson_index]
	var prefix := "Практика" if game.practice else "Урок %d из %d" % [game.lesson_index + 1, game.state.lessons.size()]
	var step: String = ["Подсказка", "Вопрос", "Итог"][["read", "quiz", "done"].find(game.phase)]
	ui.label(book, prefix + "  ·  " + step, Rect2(78, 19, 704, 38), 20, UI.GREEN, true)
	ui.label(book, lesson.title, Rect2(77, 70, 706, 91), 42, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.meter(book, Rect2(79, 170, 124, 7), 0.33 if game.phase == "read" else (0.67 if game.phase == "quiz" else 1.0), UI.GREEN)
	match game.phase:
		"read":
			ui.label(book, lesson.teach, Rect2(78, 194, 703, 278), 31, UI.INK, false, HORIZONTAL_ALIGNMENT_LEFT, true)
			ui.button(book, "К вопросу   →", Rect2(78, 533, 702, 62), game.open_quiz, UI.GREEN, 25)
		"quiz":
			_quiz(game, book)
		"done":
			_result(game, book)
	return book


func _quiz(game: Variant, book: Control) -> void:
	var ui: Variant = game.ui
	ui.label(book, game.question.q, Rect2(78, 188, 703, 110), 28, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	for i in game.answer_order.size():
		var index: int = game.answer_order[i]
		var rejected: bool = i in game.rejected
		var button: Button = ui.button(book, "", Rect2(78, 307 + i * 73, 702, 63),
			game.submit_answer.bind(i), Color("#f7efdf"), 24, rejected)
		button.accessibility_name = str(game.question.opts[index])
		ui.panel(button, Rect2(12, 11, 41, 41), Color("#efdddc") if rejected else Color("#dce4d0"), Color.TRANSPARENT, 12)
		ui.label(button, "×" if rejected else str(i + 1), Rect2(12, 11, 41, 41), 22,
			UI.PINK if rejected else UI.GREEN, true, HORIZONTAL_ALIGNMENT_CENTER)
		ui.label(button, game.question.opts[index], Rect2(65, 2, 622, 59), 22,
			UI.MUTED if rejected else UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.label(book, game.feedback if not game.feedback.is_empty() else "Выбери один ответ.",
		Rect2(78, 537, 696, 52), 21, UI.MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true)


func _result(game: Variant, book: Control) -> void:
	var ui: Variant = game.ui
	var amount: int = game.result.get("reward", 0)
	ui.icon(book, "star", Rect2(78, 210, 34, 34), Color("#bd843c"))
	ui.label(book, "Практика завершена" if game.practice else "Урок пройден",
		Rect2(125, 199, 656, 52), 32, UI.GREEN, true)
	ui.label(book, game.question.explanation, Rect2(78, 264, 699, 145), 28, UI.INK,
		false, HORIZONTAL_ALIGNMENT_LEFT, true)
	var payout: String = "+" + game.coin_amount(amount) if amount > 0 else "Монеты за эту тему сегодня уже получены"
	if game.result.get("bonus", 0) > 0:
		payout += "   ·   С первой попытки"
	ui.label(book, payout, Rect2(78, 414, 704, 43), 23, UI.GREEN, true)
	if game.result.has("achievement"):
		ui.label(book, str(game.result.achievement), Rect2(78, 458, 704, 44), 21, UI.GOLD, true)
	elif game.result.get("season_changed", false):
		ui.label(book, "Новый сезон: %s. Загляни в «Заботу»." % game.SEASONS[game.state.season()].to_lower(),
			Rect2(78, 458, 704, 44), 20, UI.MUTED)
	elif game.result.get("weather_hurt", false):
		ui.label(book, "Дома можно выбрать одежду потеплее.", Rect2(78, 458, 704, 44), 20, UI.MUTED)
	ui.button(book, "Домой   →", Rect2(78, 533, 440, 62), game.navigate.bind("home"), UI.GREEN, 25)
	ui.button(book, "Все уроки", Rect2(535, 533, 245, 62), game.navigate.bind("map"), Color("#e9d6b0"), 22)


class Ruling extends Control:
	func _draw() -> void:
		for y in range(194, 607, 36):
			draw_line(Vector2(65, y), Vector2(size.x - 24, y), Color("#9a947717"), 1.0, true)
		draw_line(Vector2(58, 20), Vector2(58, size.y - 24), Color("#bb8d827d"), 2.0, true)
		for y in range(49, 602, 59):
			draw_circle(Vector2(22, y), 6.2, Color("#beafa0"), true, -1.0, true)
			draw_arc(Vector2(10, y - 1.5), 12, -1.15, 1.14, 13, Color("#746b5e"), 3.0, true)
