extends Control
## Модуль: Конструктор сюжетных визуальных наклеек и иллюстраций истории.

## Константа `TOPICS`: часть поведения модуля; подробнее см. реализацию ниже.
const TOPICS := {
	"Равные суммы": "balance",
	"Ритм двух дней": "calendar",
	"Лифт с шагом": "elevator",
	"Палочки по кусочкам": "sticks",
	"Два кружка интересов": "circles",
	"Кабинки по кругу": "wheel",
	"Карточки и передачи": "cards",
	"Цена по разнице": "car",
	"Сколько стоит пирожное?": "cake",
	"Вычисления наоборот": "reverse",
	"Карандаши по парам": "pencils",
	"Чай и две границы": "tea",
	"Навстречу друг другу": "travel",
}

## Константа `INK`: часть поведения модуля; подробнее см. реализацию ниже.
const INK := Color("#68517f")
## Константа `PLUM`: часть поведения модуля; подробнее см. реализацию ниже.
const PLUM := Color("#b997ee")
## Константа `MINT`: часть поведения модуля; подробнее см. реализацию ниже.
const MINT := Color("#99d9ba")
## Константа `HONEY`: часть поведения модуля; подробнее см. реализацию ниже.
const HONEY := Color("#ffce77")
## Константа `BERRY`: часть поведения модуля; подробнее см. реализацию ниже.
const BERRY := Color("#ee9cba")

## Состояние `kind`: часть поведения модуля; подробнее см. реализацию ниже.
var kind := ""
## Состояние `step`: часть поведения модуля; подробнее см. реализацию ниже.
var step := 0
## Состояние `card`: часть поведения модуля; подробнее см. реализацию ниже.
var card := 0
## Состояние `practice_variant`: часть поведения модуля; подробнее см. реализацию ниже.
var practice_variant := false


## Функция `_draw`: часть поведения модуля; подробнее см. реализацию ниже.
func _draw() -> void:
	var fit := minf(size.x / 68.0, size.y / 49.0)
	draw_set_transform(size * 0.5, 0.0, Vector2.ONE * fit)
	match kind:
		"balance":
			_balance()
		"calendar":
			_calendar()
		"elevator":
			_elevator()
		"sticks":
			_sticks()
		"circles":
			_circles()
		"wheel":
			_wheel()
		"cards":
			_cards()
		"car":
			if practice_variant:
				_album()
			else:
				_car()
		"cake":
			if practice_variant:
				_cookie()
			else:
				_cake()
		"reverse":
			_reverse()
		"pencils":
			_pencils()
		"tea":
			_tea()
		"travel":
			_travel()


## Функция `_balance`: часть поведения модуля; подробнее см. реализацию ниже.
func _balance() -> void:
	var lean := 0.0 if step >= 2 else (5.0 if card % 2 == 0 else -5.0)
	_line(Vector2(0, -12), Vector2(0, 17))
	_line(Vector2(-11, 17), Vector2(11, 17))
	_line(Vector2(-23, -9 - lean), Vector2(23, -9 + lean))
	for side in [-1, 1]:
		var x: float = side * 19.0
		var y: float = -9.0 + lean * side
		_line(Vector2(x, y), Vector2(x - 7, y + 13), INK, 1.6)
		_line(Vector2(x, y), Vector2(x + 7, y + 13), INK, 1.6)
		_polygon([Vector2(x - 9, y + 13), Vector2(x + 9, y + 13), Vector2(x + 6, y + 19),
			Vector2(x - 6, y + 19)], HONEY if side == -1 else MINT)
	draw_circle(Vector2(0, -11), 4.2, PLUM, true, -1.0, true)


## Функция `_calendar`: часть поведения модуля; подробнее см. реализацию ниже.
func _calendar() -> void:
	_rect(Rect2(-20, -17, 40, 36), Color("#fffdfb"))
	draw_rect(Rect2(-19, -16, 38, 9), PLUM)
	for x in [-11, 11]:
		_line(Vector2(x, -20), Vector2(x, -12))
	for i in range(6):
		var at := Vector2(-12 + (i % 3) * 12, 0 if i < 3 else 11)
		draw_circle(at, 3.9, HONEY if i % 2 == card % 2 else MINT, true, -1.0, true)


## Функция `_elevator`: часть поведения модуля; подробнее см. реализацию ниже.
func _elevator() -> void:
	_rect(Rect2(-20, -20, 28, 42), Color("#fffdfb"))
	for level in range(4):
		var color := HONEY if level == (step + card) % 4 else PLUM
		draw_rect(Rect2(-17, -17 + level * 9, 22, 7), color)
	_arrow(Vector2(18, 14), Vector2(18, -15), MINT)


## Функция `_sticks`: часть поведения модуля; подробнее см. реализацию ниже.
func _sticks() -> void:
	if card == 0 and step == 0:
		_line(Vector2(-24, 9), Vector2(24, -7), INK, 6.8)
		_line(Vector2(-24, 9), Vector2(24, -7), HONEY, 4.0)
		return
	var pieces := 4 if practice_variant else 3
	var piece_length := 48.0 / pieces
	var gap := 4.0
	var start := -(48.0 + (pieces - 1) * gap) / 2.0
	for i in pieces:
		var left := Vector2(start + i * (piece_length + gap), 9 - i * 4)
		var right := left + Vector2(piece_length, -piece_length * 0.32)
		_line(left, right, INK, 6.8)
		_line(left, right, HONEY if i == 0 else MINT, 4.0)


## Функция `_circles`: часть поведения модуля; подробнее см. реализацию ниже.
func _circles() -> void:
	var left := Vector2(-11, 0)
	var right := Vector2(11, 0)
	var left_tint := PLUM if card == 0 else PLUM.lightened(0.38)
	var right_tint := MINT if card == 1 else MINT.lightened(0.38)
	draw_circle(left, 17.0, left_tint, true, -1.0, true)
	draw_circle(right, 17.0, Color(right_tint, 0.72), true, -1.0, true)
	draw_circle(left, 17.0, INK, false, 1.5, true)
	draw_circle(right, 17.0, INK, false, 1.5, true)
	draw_circle(Vector2(-15 if card == 0 else (15 if card == 1 else 0), 0), 4.6, HONEY, true, -1.0, true)


## Функция `_wheel`: часть поведения модуля; подробнее см. реализацию ниже.
func _wheel() -> void:
	var center := Vector2(0, -2)
	_line(center, Vector2(-12, 22))
	_line(center, Vector2(12, 22))
	_line(Vector2(-17, 22), Vector2(17, 22))
	draw_circle(center, 17.0, PLUM, false, 1.9, true)
	var cabin_count := 13 if practice_variant else 17
	var other_end := 5 if practice_variant else 7
	for i in cabin_count:
		var angle := i * TAU / cabin_count - PI * 0.5
		var at := center + Vector2.RIGHT.rotated(angle) * 17.5
		var endpoint := i == 0 or i == other_end
		var tint := Color("#fff6df")
		if i == 0:
			tint = Color("#66c78c") if practice_variant else Color("#dc5971")
		elif i == other_end:
			tint = Color("#f8cf48") if practice_variant else Color("#57a9ee")
		elif step == 1 and (card == 2 or (card == 0 and i < other_end) or (card == 1 and i > other_end)):
			tint = PLUM
		var radius := 3.0 if endpoint else 2.0
		draw_circle(at, radius, tint, true, -1.0, true)
		draw_circle(at, radius, INK, false, 0.65, true)
	draw_circle(center, 2.7, HONEY, true, -1.0, true)


## Функция `_cards`: часть поведения модуля; подробнее см. реализацию ниже.
func _cards() -> void:
	for i in range(3):
		var x := -26 + i * 17
		var y := -10 - (4 if i == card % 3 else 0)
		_rect(Rect2(x, y, 17, 26), [PLUM, MINT, HONEY][i])
		draw_circle(Vector2(x + 8.5, y + 13), 3.1, Color("#fffefa"), true, -1.0, true)
	_arrow(Vector2(16, -18), Vector2(-12, -18), BERRY)


## Функция `_car`: часть поведения модуля; подробнее см. реализацию ниже.
func _car() -> void:
	_polygon([Vector2(-27, 2), Vector2(-20, -2), Vector2(-13, -12), Vector2(8, -12),
		Vector2(19, -2), Vector2(27, 3), Vector2(27, 12), Vector2(-27, 12)], MINT)
	_polygon([Vector2(-15, -3), Vector2(-10, -9), Vector2(6, -9), Vector2(13, -3)], Color("#f7fffd"))
	for x in [-15, 16]:
		draw_circle(Vector2(x, 12), 5.8, INK, true, -1.0, true)
		draw_circle(Vector2(x, 12), 2.2, PLUM, true, -1.0, true)


## Функция `_album`: часть поведения модуля; подробнее см. реализацию ниже.
func _album() -> void:
	_rect(Rect2(-20, -13, 44, 31), Color("#fffdfb"))
	_rect(Rect2(-24, -17, 44, 31), MINT)
	_line(Vector2(-17, -15), Vector2(-17, 12), INK, 1.6)
	_rect(Rect2(-10, -10, 23, 15), Color("#fffdfb"))
	_polygon([Vector2(-9, 4), Vector2(-2, -4), Vector2(4, 0), Vector2(8, -5), Vector2(12, 4)], PLUM)


## Функция `_cake`: часть поведения модуля; подробнее см. реализацию ниже.
func _cake() -> void:
	_polygon([Vector2(-16, -3), Vector2(16, -3), Vector2(11, 17), Vector2(-11, 17)], HONEY)
	for x in [-7, 0, 7]:
		_line(Vector2(x, 4), Vector2(x * 0.8, 13), INK, 1.35)
	draw_circle(Vector2(-11, -6), 7.0, BERRY, true, -1.0, true)
	draw_circle(Vector2(11, -6), 7.0, BERRY, true, -1.0, true)
	draw_circle(Vector2(0, -9), 11.5, BERRY, true, -1.0, true)
	draw_circle(Vector2(1, -18), 4.0, Color("#db678e"), true, -1.0, true)


## Функция `_cookie`: часть поведения модуля; подробнее см. реализацию ниже.
func _cookie() -> void:
	draw_circle(Vector2.ZERO, 18.0, HONEY, true, -1.0, true)
	draw_circle(Vector2.ZERO, 18.0, INK, false, 1.6, true)
	for at in [Vector2(-9, -4), Vector2(2, -10), Vector2(9, -2), Vector2(-5, 8), Vector2(6, 9)]:
		draw_circle(at, 2.4, INK, true, -1.0, true)


## Функция `_reverse`: часть поведения модуля; подробнее см. реализацию ниже.
func _reverse() -> void:
	var direction := -1 if step > 0 else 1
	_arrow(Vector2(-19 * direction, -10), Vector2(24 * direction, -10), PLUM)
	_arrow(Vector2(20 * direction, 9), Vector2(-24 * direction, 9), MINT)
	for x in [-21, 1, 22]:
		draw_circle(Vector2(x, 1), 2.5, HONEY, true, -1.0, true)


## Функция `_pencils`: часть поведения модуля; подробнее см. реализацию ниже.
func _pencils() -> void:
	for i in range(3):
		var x := -21 + i * 13
		var y := 12 - i * 3
		var color: Color = [BERRY, MINT, HONEY][(i + card) % 3]
		_line(Vector2(x, y), Vector2(x + 14, y - 25), color, 7.0)
		_polygon([Vector2(x - 3, y - 2), Vector2(x + 3, y + 2), Vector2(x - 4, y + 7)], INK)


## Функция `_tea`: часть поведения модуля; подробнее см. реализацию ниже.
func _tea() -> void:
	for x in [-11, 14]:
		draw_arc(Vector2(x + 8, 3), 6, -1.57, 1.57, 12, INK, 1.7, true)
		_polygon([Vector2(x - 9, -3), Vector2(x + 9, -3), Vector2(x + 6, 12),
			Vector2(x - 6, 12)], HONEY if x < 0 else MINT)
		_line(Vector2(x - 11, 15), Vector2(x + 10, 15), INK, 1.7)
		draw_arc(Vector2(x + 3, -11), 5.0, 2.2, 4.3, 9, PLUM, 1.8, true)


## Функция `_travel`: часть поведения модуля; подробнее см. реализацию ниже.
func _travel() -> void:
	_arrow(Vector2(-29, 9), Vector2(-4, 9), PLUM)
	_arrow(Vector2(29, 9), Vector2(4, 9), MINT)
	draw_circle(Vector2(0, 9), 2.5, INK, true, -1.0, true)
	_polygon([Vector2(-21, -5), Vector2(0, -11), Vector2(20, -19), Vector2(11, -2),
		Vector2(2, -5), Vector2(-6, 0), Vector2(-5, -5)], HONEY)


## Функция `_arrow`: часть поведения модуля; подробнее см. реализацию ниже.
func _arrow(start: Vector2, end: Vector2, color: Color) -> void:
	var direction := (end - start).normalized()
	var side := direction.orthogonal()
	_line(start, end - direction * 3.0, color, 3.5)
	_polygon([end, end - direction * 8.0 + side * 5.0, end - direction * 8.0 - side * 5.0], color)


## Функция `_rect`: часть поведения модуля; подробнее см. реализацию ниже.
func _rect(bounds: Rect2, color: Color) -> void:
	draw_rect(bounds, color)
	draw_rect(bounds, INK, false, 1.6, true)


## Функция `_line`: часть поведения модуля; подробнее см. реализацию ниже.
func _line(start: Vector2, end: Vector2, color: Color = INK, width: float = 2.2) -> void:
	draw_line(start, end, color, width, true)


## Функция `_polygon`: часть поведения модуля; подробнее см. реализацию ниже.
func _polygon(points: Array, color: Color) -> void:
	var outline := PackedVector2Array(points)
	draw_colored_polygon(outline, color)
	outline.append(outline[0])
	draw_polyline(outline, INK, 1.15, true)
