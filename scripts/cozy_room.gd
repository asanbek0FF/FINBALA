extends RefCounted
## Модуль: Сцена уютной комнаты: размещение предметов и управление состоянием комнатного интерфейса.

## Функция `build`: часть поведения модуля; подробнее см. реализацию ниже.
func build(game: Variant) -> void:
	game.make_stage("bedroom")
	if game.resting:
		var note: Panel = game.ui.panel(game.body, Rect2(237, 393, 188, 54), game.CHROME, game.CHROME_EDGE, 20)
		game.ui.icon(note, "moon", Rect2(12, 14, 26, 26), Color("#6b568a"))
		game.ui.label(note, "Цунода спит", Rect2(48, 0, 130, 54), 19, game.UI.INK, true)
		var locate: Callable = _position_sleep_note.bind(game, note)
		game.stage.projection_changed.connect(locate)
		locate.call()
		note.tree_exiting.connect(_unlink_projection.bind(game.stage, locate), CONNECT_ONE_SHOT)
		if game.stage.is_approaching_bed():
			note.hide()
			game.stage.bed_settled.connect(note.show, CONNECT_ONE_SHOT)
		return

	var floor := Control.new()
	floor.mouse_filter = Control.MOUSE_FILTER_STOP
	floor.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var frame: Rect2 = _safe_frame(game)
	game.ui.place(game.body, floor, Rect2(frame.position + Vector2(24, frame.size.y * 0.64),
		Vector2(frame.size.x - 48, frame.size.y * 0.22)))
	floor.gui_input.connect(_floor_input.bind(floor, game.stage))
	_hotspot(game, "bed", 129.0, "Поспать", "moon", Color("#6b568a"), game.rest_pet, 0)
	_hotspot(game, "wardrobe", 152.0, "Гардероб", "jacket", Color("#3c695a"), game.open_care_tab.bind(0), 1)
	_hotspot(game, "food", 96.0, "Еда", "food", Color("#94613e"), game.open_care_tab.bind(1), 2)
	_pet_target(game)
	if not game.get("mobile_ui"):
		_lesson_button(game)


## Функция `add_shop_hotspot`: часть поведения модуля; подробнее см. реализацию ниже.
func add_shop_hotspot(game: Variant) -> void:
	var props := [
		["wardrobe", 197.0, "Открыть шкаф", "jacket", Color("#6b568a")],
		["food", 163.0, "Осмотреть миску", "food", Color("#94613e")],
		["care", 198.0, "Открыть аптечку", "heart", Color("#8e5368")],
	]
	var prop: Array = props[game.shop_tab]
	_hotspot(game, prop[0], prop[1], prop[2], prop[3], prop[4], _inspect_shop_prop.bind(game))


## Функция `add_study_hotspot`: часть поведения модуля; подробнее см. реализацию ниже.
func add_study_hotspot(game: Variant) -> void:
	_hotspot(game, "book", 135.0, "Тетрадь", "book", Color("#3c695a"), game.open_tie_mentor)


## Функция `_inspect_shop_prop`: часть поведения модуля; подробнее см. реализацию ниже.
func _inspect_shop_prop(game: Variant) -> void:
	game.sound("wardrobe" if game.shop_tab == 0 else "room_open")
	game.stage.show_prop()


## Функция `_safe_frame`: часть поведения модуля; подробнее см. реализацию ниже.
func _safe_frame(game: Variant) -> Rect2:
	var frame: Variant = game.get("safe_frame")
	if frame is Rect2 and frame.has_area():
		return frame
	return Rect2(0, 0, 1440, 900)


## Функция `_unlink_projection`: часть поведения модуля; подробнее см. реализацию ниже.
func _unlink_projection(stage: Node, receiver: Callable) -> void:
	if is_instance_valid(stage) and stage.projection_changed.is_connected(receiver):
		stage.projection_changed.disconnect(receiver)


## Функция `_position_sleep_note`: часть поведения модуля; подробнее см. реализацию ниже.
func _position_sleep_note(game: Variant, note: Panel) -> void:
	var area: Rect2 = game.stage.prop_bounds("bed")
	var safe := _safe_frame(game).grow(-12)
	var center := Vector2(area.get_center().x, area.position.y - note.size.y * 0.6)
	note.position = (center - note.size * 0.5).clamp(safe.position, safe.end - note.size)


## Функция `_floor_input`: часть поведения модуля; подробнее см. реализацию ниже.
func _floor_input(event: InputEvent, floor: Control, stage: Control) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		stage.walk_to_floor(floor.position + event.position)


## Функция `_hotspot`: часть поведения модуля; подробнее см. реализацию ниже.
func _hotspot(game: Variant, prop: String, title_width: float, title: String,
		icon_name: String, accent: Color, action: Callable, bedroom_index := -1) -> void:
	var target := RoomPropTarget.new()
	target.stage = game.stage
	target.game = game
	target.prop = prop
	target.caption_width = title_width
	target.bedroom_index = bedroom_index
	target.flat = true
	target.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	target.accessibility_name = title
	target.tooltip_text = title
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		target.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	game.ui.place(game.body, target, Rect2())
	var chip: Panel = game.ui.panel(target, Rect2(0, 0, title_width, 50), game.CHROME, game.CHROME_EDGE, 20)
	target.chip = chip
	game.ui.icon(chip, icon_name, Rect2(12, 12, 24, 24), accent)
	target.symbol = chip.get_child(0)
	target.caption = game.ui.label(chip, title, Rect2(44, 0, title_width - 50, 50), 19, game.UI.INK, true)
	var normal: StyleBoxFlat = game.ui.style(game.CHROME, game.CHROME_EDGE, 20)
	var highlighted: StyleBoxFlat = game.ui.style(Color("#faf1df"), accent, 20)
	target.focus_entered.connect(chip.add_theme_stylebox_override.bind("panel", highlighted))
	target.focus_exited.connect(chip.add_theme_stylebox_override.bind("panel", normal))
	target.mouse_entered.connect(chip.add_theme_stylebox_override.bind("panel", highlighted))
	target.mouse_exited.connect(_reset_chip.bind(target, chip, normal))
	target.pressed.connect(action)
	target.refresh()
	game.stage.projection_changed.connect(target.refresh)


## Функция `_reset_chip`: часть поведения модуля; подробнее см. реализацию ниже.
func _reset_chip(target: Button, chip: Panel, style: StyleBoxFlat) -> void:
	if not target.has_focus():
		chip.add_theme_stylebox_override("panel", style)


## Функция `_pet_target`: часть поведения модуля; подробнее см. реализацию ниже.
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


## Функция `_greet_if_clicked`: часть поведения модуля; подробнее см. реализацию ниже.
func _greet_if_clicked(game: Variant, target: RoomPetTarget) -> void:
	if not target.dragged:
		game.greet()


## Функция `_lesson_button`: часть поведения модуля; подробнее см. реализацию ниже.
func _lesson_button(game: Variant) -> void:
	var action: Array = game.next_home_action()
	game.ui.button(game.body, action[0], Rect2(1157, 808, 239, 64), action[1], game.UI.GREEN, 22)


## Вложенный тип `RoomPropTarget`: часть поведения модуля; подробнее см. реализацию ниже.
class RoomPropTarget extends Button:
	var stage: Control
	var game: Variant
	var prop: String
	var caption_width: float
	var bedroom_index := -1
	var prop_area := Rect2()
	var chip: Panel
	var caption: Label
	var symbol: Control

	## Функция `refresh`: обработка отдельного шага логики модуля.
	func refresh() -> void:
		if not is_instance_valid(stage):
			return
		var field: Variant = game.get("safe_frame")
		var safe: Rect2 = field if field is Rect2 and field.has_area() else Rect2(0, 0, 1440, 900)
		var mobile: bool = game.get("mobile_ui") == true
		var pixel_scale: float = game.ui_pixel_scale() if game.has_method("ui_pixel_scale") else 1.0
		var tap := 44.0 / maxf(0.16, pixel_scale) if mobile else 50.0
		var projected: Rect2 = stage.prop_bounds(prop)
		if not projected.has_area():
			hide()
			return
		show()
		var glyph := 24.0 / maxf(0.36, pixel_scale) if mobile else 24.0
		var font_size := roundi(16.0 / maxf(0.23, pixel_scale)) if mobile else 19
		caption.add_theme_font_size_override("font_size", font_size)
		var text_size := caption.get_theme_font("font").get_string_size(caption.text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var width := maxf(tap, maxf(caption_width, text_size.x + glyph + 24.0))
		width = minf(width, safe.size.x / 3.1 if mobile and bedroom_index >= 0 else safe.size.x - 18.0)
		var foot_room := tap * 1.78 if mobile else 98.0
		var center := Vector2(projected.get_center().x, projected.end.y + (tap * 0.42 if prop == "food" else 0.0))
		if mobile and bedroom_index >= 0:
			if game.get("portrait_ui"):
				center.x = safe.position.x + safe.size.x * (float(bedroom_index) + 0.5) / 3.0
				center.y = safe.end.y - 141.0 / pixel_scale
			else:
				var lanes := [0.18, 0.68, 0.85]
				var lane_center: float = safe.position.x + safe.size.x * lanes[bedroom_index]
				center.x = clampf(center.x, lane_center - width * 0.17, lane_center + width * 0.17)
		var badge := Rect2(Vector2.ZERO, Vector2(width, tap))
		badge.position = (center - badge.size * 0.5).clamp(safe.position + Vector2(6, 0),
			safe.end - badge.size - Vector2(6, foot_room))
		var region := projected.intersection(safe)
		var active := badge.merge(region) if region.has_area() else badge
		position = active.position
		size = active.size
		prop_area = Rect2(region.position - active.position, region.size)
		chip.size = badge.size
		chip.position = badge.position - active.position
		symbol.size = Vector2.ONE * glyph
		symbol.position = Vector2(9, (tap - glyph) * 0.5)
		caption.position = Vector2(glyph + 14.0, 0)
		caption.size = Vector2(width - caption.position.x - 5.0, tap)

	## Функция `_has_point`: обработка отдельного шага логики модуля.
	func _has_point(point: Vector2) -> bool:
		return prop_area.has_point(point) or (is_instance_valid(chip) and chip.get_rect().has_point(point))


## Вложенный тип `RoomPetTarget`: часть поведения модуля; подробнее см. реализацию ниже.
class RoomPetTarget extends Button:
	signal turned(radians: float)

	var dragged := false
	var tracking := false
	var distance := 0.0

	## Функция `track`: обработка отдельного шага логики модуля.
	func track(bounds: Rect2) -> void:
		position = bounds.position
		size = bounds.size

	## Функция `_gui_input`: обработка отдельного шага логики модуля.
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
