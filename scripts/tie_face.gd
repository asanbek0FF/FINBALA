extends Control
## Модуль: Процедурный персонаж-гало, нарисованный примитивами для UI-сцены.

## Константа `GREEN`: часть поведения модуля; подробнее см. реализацию ниже.
const GREEN := Color("#139849")
## Константа `SHADOW`: часть поведения модуля; подробнее см. реализацию ниже.
const SHADOW := Color("#11723c")
## Константа `EYE`: часть поведения модуля; подробнее см. реализацию ниже.
const EYE := Color("#f9fbf8")
## Константа `PUPIL`: часть поведения модуля; подробнее см. реализацию ниже.
const PUPIL := Color("#010207")
## Константа `SMILE`: часть поведения модуля; подробнее см. реализацию ниже.
const SMILE := Color("#1b1514")
## Константа `FACE_SIZE`: часть поведения модуля; подробнее см. реализацию ниже.
const FACE_SIZE := Vector2(232, 365)

## Состояние `reduced_motion`: часть поведения модуля; подробнее см. реализацию ниже.
var reduced_motion := false:
	set(value):
		reduced_motion = value
		set_process(not value)
		queue_redraw()

## Состояние `_time`: часть поведения модуля; подробнее см. реализацию ниже.
var _time := 0.0


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_process(not reduced_motion)
	resized.connect(queue_redraw)


## Функция `_process`: часть поведения модуля; подробнее см. реализацию ниже.
func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


## Функция `_draw`: часть поведения модуля; подробнее см. реализацию ниже.
func _draw() -> void:
	var unit := minf(size.x / FACE_SIZE.x, size.y / FACE_SIZE.y)
	if unit <= 0.0:
		return
	var bob := 0.0 if reduced_motion else sin(_time * 3.2) * 4.0 * unit
	var tilt := 0.0 if reduced_motion else sin(_time * 2.4) * 0.025
	draw_set_transform(size * 0.5 + Vector2(0, bob), tilt, Vector2.ONE * unit)
	_shape([
		Vector2(-79, -169), Vector2(69, -169), Vector2(75, -165), Vector2(75, -151),
		Vector2(71, -140), Vector2(62, -131), Vector2(50, -127), Vector2(21, -123),
		Vector2(-4, -121), Vector2(-28, -123), Vector2(-58, -127), Vector2(-70, -131),
		Vector2(-79, -139), Vector2(-83, -150), Vector2(-83, -165),
	], GREEN)
	_shape([
		Vector2(-51, -112), Vector2(-28, -108), Vector2(-4, -106), Vector2(19, -107),
		Vector2(43, -112), Vector2(105, 105), Vector2(0, 180), Vector2(-114, 110),
	], GREEN)
	_shape([Vector2(-114, 110), Vector2(0, 180), Vector2(105, 105), Vector2(0, 163)], SHADOW)
	var blink := not reduced_motion and fposmod(_time + 1.3, 4.6) < 0.14
	var left_eye := Vector2(-47, 65)
	var right_eye := Vector2(40, 65)
	if blink:
		for eye_center: Vector2 in [left_eye, right_eye]:
			draw_arc(eye_center + Vector2(0, 1), 24, 0.27, PI - 0.27, 14, PUPIL, 8, true)
	else:
		draw_circle(left_eye, 46, EYE, true, -1.0, true)
		draw_circle(right_eye, 46, EYE, true, -1.0, true)
		var glance := Vector2.ZERO if reduced_motion else Vector2(sin(_time * 2.0) * 3.0, 0)
		draw_circle(left_eye + Vector2(22, 0) + glance, 18.5, PUPIL, true, -1.0, true)
		draw_circle(right_eye - Vector2(21, 0) + glance, 18.5, PUPIL, true, -1.0, true)
	_shape([
		Vector2(-19, 129), Vector2(-17, 123), Vector2(-11, 121), Vector2(-4, 123),
		Vector2(0, 128), Vector2(5, 123), Vector2(13, 121), Vector2(19, 123),
		Vector2(20, 128), Vector2(17, 134), Vector2(11, 138), Vector2(3, 139),
		Vector2(-5, 139), Vector2(-13, 135),
	], SMILE)


## Функция `_shape`: часть поведения модуля; подробнее см. реализацию ниже.
func _shape(points: Array, color: Color) -> void:
	var polygon := PackedVector2Array(points)
	draw_colored_polygon(polygon, color)
	polygon.append(polygon[0])
	draw_polyline(polygon, color, 1.1, true)
