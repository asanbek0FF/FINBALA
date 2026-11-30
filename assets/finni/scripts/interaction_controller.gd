extends Node

signal tapped
signal petted
signal idle_timeout

@export var idle_delay := 16.0
var _idle := 0.0


func configure(area: Area3D) -> void:
	area.input_event.connect(_on_input)


func register_activity() -> void:
	_idle = 0


func tick(delta: float) -> void:
	_idle += delta
	if _idle >= idle_delay:
		_idle = 0.0
		idle_timeout.emit()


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

