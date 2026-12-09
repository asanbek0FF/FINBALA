extends Node
## Модуль: Обработка взаимодействий пользователя с персонажем Finni.

## Сигнал `tapped`: часть поведения модуля; подробнее см. реализацию ниже.
signal tapped
## Сигнал `petted`: часть поведения модуля; подробнее см. реализацию ниже.
signal petted
## Сигнал `idle_timeout`: часть поведения модуля; подробнее см. реализацию ниже.
signal idle_timeout

@export var idle_delay := 16.0
## Состояние `_idle`: часть поведения модуля; подробнее см. реализацию ниже.
var _idle := 0.0


## Функция `configure`: часть поведения модуля; подробнее см. реализацию ниже.
func configure(area: Area3D) -> void:
	area.input_event.connect(_on_input)


## Функция `register_activity`: часть поведения модуля; подробнее см. реализацию ниже.
func register_activity() -> void:
	_idle = 0


## Функция `tick`: часть поведения модуля; подробнее см. реализацию ниже.
func tick(delta: float) -> void:
	_idle += delta
	if _idle >= idle_delay:
		_idle = 0.0
		idle_timeout.emit()


## Функция `_on_input`: часть поведения модуля; подробнее см. реализацию ниже.
func _on_input(_camera: Node, event: InputEvent, _hit: Vector3, _normal: Vector3, _shape: int) -> void:
	if event is InputEventScreenTouch and event.pressed:
		register_activity()
		tapped.emit()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			register_activity()
			tapped.emit()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			register_activity()
			petted.emit()
