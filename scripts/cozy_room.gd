extends RefCounted

func build(game: Variant) -> void:
	game.make_stage("bedroom")
	if game.resting:
		var note: Panel = game.ui.panel(game.body, Rect2(237, 393, 188, 48), game.CHROME, game.CHROME_EDGE, 20)
		game.ui.icon(note, "moon", Rect2(12, 11, 26, 26), Color("#6b568a"))
		game.ui.label(note, "Цунода спит", Rect2(48, 0, 130, 48), 19, game.UI.INK, true)
		if game.stage.is_approaching_bed():
			note.hide()
			game.stage.bed_settled.connect(note.show, CONNECT_ONE_SHOT)
		return

	var floor := Control.new()
	floor.mouse_filter = Control.MOUSE_FILTER_STOP
	floor.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	game.ui.place(game.body, floor, Rect2(50, 584, 1340, 204))
	floor.gui_input.connect(_floor_input.bind(floor, game.stage))
	_hotspot(game, Rect2(171, 438, 320, 239), Rect2(96, 179, 128, 48),
		"Поспать", "moon", Color("#6b568a"), game.rest_pet)
	_hotspot(game, Rect2(977, 467, 168, 174), Rect2(4, 114, 159, 48),
		"Гардероб", "jacket", Color("#3c695a"), game.open_care_tab.bind(0))
	_hotspot(game, Rect2(1152, 463, 124, 178), Rect2(16, 118, 91, 48),
		"Еда", "food", Color("#94613e"), game.open_care_tab.bind(1))
	_pet_target(game)
	_lesson_button(game)


func _floor_input(event: InputEvent, floor: Control, stage: Control) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		stage.walk_to_floor(floor.position + event.position)


func _hotspot(game: Variant, target_box: Rect2, badge_box: Rect2, title: String,
		icon_name: String, accent: Color, action: Callable) -> void:
	var target := Button.new()
	target.flat = true
	target.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	target.accessibility_name = title
	target.tooltip_text = title
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		target.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	game.ui.place(game.body, target, target_box)
	var chip: Panel = game.ui.panel(target, badge_box, game.CHROME, game.CHROME_EDGE, 20)
	game.ui.icon(chip, icon_name, Rect2(12, 12, 24, 24), accent)
	game.ui.label(chip, title, Rect2(44, 0, badge_box.size.x - 51, 48), 19, game.UI.INK, true)
	var normal: StyleBoxFlat = game.ui.style(game.CHROME, game.CHROME_EDGE, 20)
	var highlighted: StyleBoxFlat = game.ui.style(Color("#faf1df"), accent, 20)
	target.focus_entered.connect(chip.add_theme_stylebox_override.bind("panel", highlighted))
	target.focus_exited.connect(chip.add_theme_stylebox_override.bind("panel", normal))
	target.mouse_entered.connect(chip.add_theme_stylebox_override.bind("panel", highlighted))
	target.mouse_exited.connect(_reset_chip.bind(target, chip, normal))
	target.pressed.connect(action)


func _reset_chip(target: Button, chip: Panel, style: StyleBoxFlat) -> void:
	if not target.has_focus():
		chip.add_theme_stylebox_override("panel", style)


func _pet_target(game: Variant) -> void:
	var pet := RoomPetTarget.new()
	pet.flat = true
	pet.mouse_default_cursor_shape = Control.CURSOR_DRAG
	pet.tooltip_text = "Нажми, чтобы поздороваться. Потяни в сторону, чтобы повернуть."
	pet.accessibility_name = "Поздороваться с оленёнком"
	for state in ["normal", "hover", "pressed"]:
		pet.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	pet.add_theme_stylebox_override("focus", game.ui.style(Color.TRANSPARENT, Color("#fffaf0"), 40))
	game.ui.place(game.body, pet, game.stage.pet_bounds())
	game.stage.pet_moved.connect(pet.track)
	pet.turned.connect(game.stage.turn)
	pet.pressed.connect(_greet_if_clicked.bind(game, pet))


func _greet_if_clicked(game: Variant, target: RoomPetTarget) -> void:
	if not target.dragged:
		game.greet()


func _lesson_button(game: Variant) -> void:
	var state = game.state
	var copy := "К урокам  →"
	var hint := "Все уроки"
	var action: Callable = game.navigate.bind("map")
	if state.completed < state.lessons.size():
		copy = "Начать урок  →"
		hint = state.lessons[state.completed].title
		action = game.start_lesson.bind(state.completed, false)
		if state.hp < 5 or state.food < 5:
			copy = "Помочь Цуноде"
			hint = "Цуноде нужна забота перед уроком"
			action = game.rescue_pet
		elif state.energy < 3:
			copy = "Дать поспать"
			hint = "Сон возвращает силы"
			action = game.rest_pet
	var button: Button = game.ui.button(game.body, copy, Rect2(1157, 808, 239, 64), action, game.UI.GREEN, 22)
	button.tooltip_text = hint


class RoomPetTarget extends Button:
	signal turned(radians: float)

	var dragged := false
	var tracking := false
	var distance := 0.0

	func track(bounds: Rect2) -> void:
		position = bounds.position
		size = bounds.size

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			tracking = event.pressed
			if tracking:
				dragged = false
				distance = 0.0
		elif event is InputEventMouseMotion and tracking and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			distance += event.relative.length()
			if distance >= 6.0:
				dragged = true
				turned.emit(event.relative.x * 0.015)
		elif event.is_action_pressed("ui_accept"):
			dragged = false
