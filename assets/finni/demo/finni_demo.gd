extends Node3D
## Модуль: Демонстрационная сцена возможностей персонажа Finni.

## Константа `VOICE`: часть поведения модуля; подробнее см. реализацию ниже.
const VOICE = preload("res://assets/finni/demo/finni_greeting.wav")

@onready var finni: FinniCharacter = $Finni
@onready var camera: Camera3D = $Camera3D
@onready var controls: VBoxContainer = $Interface/Margin/Panel/Scroll/Controls
@onready var status: Label = $Interface/Status

## Состояние `yaw`: часть поведения модуля; подробнее см. реализацию ниже.
var yaw := 0.01
## Состояние `pitch`: часть поведения модуля; подробнее см. реализацию ниже.
var pitch := 0.05
## Состояние `distance`: часть поведения модуля; подробнее см. реализацию ниже.
var distance := 7.6
## Состояние `selected_emotion`: часть поведения модуля; подробнее см. реализацию ниже.
var selected_emotion: StringName = &"neutral"
## Состояние `intensity`: часть поведения модуля; подробнее см. реализацию ниже.
var intensity := .8
## Состояние `reset_widgets`: часть поведения модуля; подробнее см. реализацию ниже.
var reset_widgets: Array[Callable] = []
## Состояние `syncing`: часть поведения модуля; подробнее см. реализацию ниже.
var syncing := false


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	get_viewport().physics_object_picking = true
	var heading := Label.new()
	heading.text = "Фини"
	heading.add_theme_font_size_override("font_size", 31)
	controls.add_child(heading)
	var animation := _options("Анимация", finni.get_animation_names())
	animation.select(finni.get_animation_names().find("idle"))
	animation.item_selected.connect(func(i: int) -> void: finni.play_animation(StringName(animation.get_item_text(i))))
	reset_widgets.append(func() -> void: animation.select(finni.get_animation_names().find("idle")))
	var emotion := _options("Эмоция", finni.get_emotions())
	emotion.item_selected.connect(func(i: int) -> void:
		selected_emotion = StringName(emotion.get_item_text(i))
		finni.set_emotion(selected_emotion, intensity))
	reset_widgets.append(func() -> void: emotion.select(0))
	_slider("Интенсивность", 0.0, 1.0, .8, func(v: float) -> void:
		intensity = v
		finni.set_emotion(selected_emotion, v))
	_slider("Скорость", .25, 2.0, 1.0, func(v: float) -> void: finni.set_animation_speed(v))
	for index in 2:
		var left := index == 0
		var side: StringName = &"left" if left else &"right"
		_slider("Левое крыло" if left else "Правое крыло", -.3, 1.2, 0.0, func(v: float) -> void:
			finni.set_wing_pose(side, Vector3(0, 0, -v if left else v)))
		_slider("Левый кончик" if left else "Правый кончик", -.7, .7, 0.0, func(v: float) -> void:
			finni.set_wing_tip(side, Vector3(0, 0, -v if left else v)))
		var input := Vector2.ZERO
		var values := [_slider("Левый глаз ↔" if left else "Правый глаз ↔", -.3, .3, 0.0, Callable()),
			_slider("Левый глаз ↕" if left else "Правый глаз ↕", -.23, .23, 0.0, Callable())]
		values[0].value_changed.connect(func(v: float) -> void:
			input = Vector2(v, values[1].value)
			finni.set_eye_direction(side, input))
		values[1].value_changed.connect(func(v: float) -> void:
			input = Vector2(values[0].value, v)
			finni.set_eye_direction(side, input))
	_slider("Клюв", 0.0, 1.0, 0.0, func(v: float) -> void: finni.set_mouth_open(v))
	_toggle("Процедурное движение", true, func(v: bool) -> void: finni.set_procedural_animation_enabled(v))
	_toggle("Следить за курсором", false, func(v: bool) -> void: finni.follow_cursor(v))
	_toggle("Смотреть в камеру", false, func(v: bool) -> void: finni.follow_camera(v))
	var row := _row()
	_button(row, "Моргнуть", func() -> void: finni.blink())
	_button(row, "Дважды", func() -> void: finni.blink(true))
	row = _row()
	_button(row, "Подмигнуть Л", func() -> void: finni.wink(&"left"))
	_button(row, "Подмигнуть П", func() -> void: finni.wink(&"right"))
	_button(controls, "Lip Sync · «Привет! Я Фини.»", func() -> void: finni.speak("Привет! Я Фини.", VOICE))
	_button(controls, "Сбросить позу", _reset)
	finni.animation_started.connect(func(clip: StringName) -> void: status.text = String(clip))
	finni.speech_started.connect(func(message: String) -> void: status.text = message)
	finni.speech_finished.connect(func() -> void: status.text = "")
	_place_camera()


## Функция `_options`: часть поведения модуля; подробнее см. реализацию ниже.
func _options(title: String, items: PackedStringArray) -> OptionButton:
	var caption := Label.new()
	caption.text = title
	controls.add_child(caption)
	var option := OptionButton.new()
	option.custom_minimum_size.y = 31
	for item in items:
		option.add_item(item)
	controls.add_child(option)
	return option


## Функция `_slider`: часть поведения модуля; подробнее см. реализацию ниже.
func _slider(title: String, minimum: float, maximum: float, value: float, handler: Callable) -> HSlider:
	var label := Label.new()
	label.text = "%s   %.2f" % [title, value]
	label.add_theme_font_size_override("font_size", 13)
	controls.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = .01
	slider.value = value
	slider.custom_minimum_size.y = 17
	slider.value_changed.connect(func(v: float) -> void:
		label.text = "%s   %.2f" % [title, v]
		if handler.is_valid() and not syncing:
			handler.call(v))
	controls.add_child(slider)
	reset_widgets.append(func() -> void: slider.value = value)
	return slider


## Функция `_toggle`: часть поведения модуля; подробнее см. реализацию ниже.
func _toggle(title: String, value: bool, handler: Callable) -> void:
	var toggle := CheckButton.new()
	toggle.text = title
	toggle.button_pressed = value
	toggle.toggled.connect(handler)
	controls.add_child(toggle)
	reset_widgets.append(func() -> void: toggle.set_pressed_no_signal(value))


## Функция `_row`: часть поведения модуля; подробнее см. реализацию ниже.
func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	controls.add_child(row)
	return row


## Функция `_button`: часть поведения модуля; подробнее см. реализацию ниже.
func _button(parent: Control, title: String, handler: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(handler)
	parent.add_child(button)


## Функция `_reset`: часть поведения модуля; подробнее см. реализацию ниже.
func _reset() -> void:
	finni.reset_pose()
	finni.set_animation_speed(1.0)
	finni.set_procedural_animation_enabled(true)
	selected_emotion = &"neutral"
	intensity = .8
	syncing = true
	for action in reset_widgets:
		action.call()
	syncing = false
	status.text = ""
	yaw = .01
	pitch = .05
	distance = 7.6
	_place_camera()


## Функция `_place_camera`: часть поведения модуля; подробнее см. реализацию ниже.
func _place_camera() -> void:
	var focus := Vector3(0, 1.78, 0)
	camera.position = focus + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * distance
	camera.look_at(focus)
	camera.size = 4.14 * distance / 7.6
	camera.h_offset = -0.70


## Функция `_unhandled_input`: часть поведения модуля; подробнее см. реализацию ниже.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			distance = clampf(distance * (0.9 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.11), 4.4, 14.0)
			_place_camera()
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_MIDDLE) != 0:
		yaw -= event.relative.x * .008
		pitch = clampf(pitch + event.relative.y * .008, -.12, 1.15)
		_place_camera()
	elif event is InputEventScreenDrag:
		yaw -= event.relative.x * .009
		pitch = clampf(pitch + event.relative.y * .007, -.12, 1.15)
		_place_camera()
