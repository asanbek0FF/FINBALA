extends Control
## Модуль: Сюжетная анимационная сцена для иллюстрации финансовых примеров.

## Сигнал `shot_finished`: часть поведения модуля; подробнее см. реализацию ниже.
signal shot_finished

## Константа `UI`: часть поведения модуля; подробнее см. реализацию ниже.
const UI = preload("res://scripts/arcade_ui.gd")
## Константа `Tie`: часть поведения модуля; подробнее см. реализацию ниже.
const Tie = preload("res://scripts/tie_face.gd")
## Константа `BASE`: часть поведения модуля; подробнее см. реализацию ниже.
const BASE := Vector2(880, 388)
## Константа `INK`: часть поведения модуля; подробнее см. реализацию ниже.
const INK := Color("#463859")
## Константа `PLUM`: часть поведения модуля; подробнее см. реализацию ниже.
const PLUM := Color("#a783d9")
## Константа `MINT`: часть поведения модуля; подробнее см. реализацию ниже.
const MINT := Color("#80d4ac")
## Константа `PINK`: часть поведения модуля; подробнее см. реализацию ниже.
const PINK := Color("#f4a3b5")
## Константа `GOLD`: часть поведения модуля; подробнее см. реализацию ниже.
const GOLD := Color("#ffc664")
## Константа `SKY`: часть поведения модуля; подробнее см. реализацию ниже.
const SKY := Color("#94c9ef")
## Константа `CREAM`: часть поведения модуля; подробнее см. реализацию ниже.
const CREAM := Color("#fff8db")
## Константа `WHITE`: часть поведения модуля; подробнее см. реализацию ниже.
const WHITE := Color("#fffdf8")
## Константа `GROUND`: часть поведения модуля; подробнее см. реализацию ниже.
const GROUND := 322.0
## Константа `THEMES`: часть поведения модуля; подробнее см. реализацию ниже.
const THEMES := {
	"balance": [Color("#fff0d0"), Color("#ffe3ab")],
	"calendar": [Color("#e4f5df"), Color("#c9eac8")],
	"elevator": [Color("#e4effd"), Color("#cbdff7")],
	"sticks": [Color("#f7ecd0"), Color("#e9d6ad")],
	"circles": [Color("#f2e8fa"), Color("#dfd2f8")],
	"wheel": [Color("#f8e6f3"), Color("#f0cced")],
	"sleep": [Color("#eee6fa"), Color("#e3d8f3")],
	"bank": [Color("#e1f1e6"), Color("#c9e5d7")],
	"travel": [Color("#e6f2d7"), Color("#cbe5b7")],
}
## Константа `GUIDE_STORIES`: часть поведения модуля; подробнее см. реализацию ниже.
const GUIDE_STORIES := {
	"Сон и забота дома": "sleep",
	"Покупка одежды по сезону": "wardrobe",
	"Обед с умом": "kitchen",
	"Когда нужна аптечка": "care",
	"Как пользоваться копилкой": "bank",
	"Как проходить задачи": "map",
	"Как настроить игру": "settings",
}
## Константа `ACTIONS`: часть поведения модуля; подробнее см. реализацию ниже.
const ACTIONS := {
	"balance": ["Положить числа", "Собрать суммы", "Добавить блок"],
	"calendar": ["Собрать урожай", "Открыть среду", "Дойти до субботы"],
	"elevator": ["Запустить лифт", "Проехать шагами", "Проверить остановку"],
	"sticks": ["Разделить палочку", "Посчитать прибавку", "Собрать кусочки"],
	"circles": ["Заполнить кружки", "Разделить группы", "Посчитать остальных"],
	"wheel": ["Прокатиться по кругу", "Посчитать по дугам", "Добавить две кабинки"],
	"cards": ["Раздать поровну", "Вернуть карты", "Открутить до начала"],
	"car": ["Взвесить покупки", "Сравнить корзины", "Посчитать кошелёк"],
	"cake": ["Разложить сдачу", "Сравнить корзины", "Проверить цену"],
	"reverse": ["Запустить дорожку", "Пойти обратно", "Вернуться к началу"],
	"pencils": ["Собрать пары", "Убрать повторы", "Убрать одну пару"],
	"tea": ["Налить чай", "Проверить максимум", "Проверить минимум", "Разлить по чашкам"],
	"travel": ["Поехать навстречу", "Дождаться встречи", "Проследить полёт"],
	"sleep": ["Проверить шкалы", "Уложить спать", "Посмотреть утром"],
	"wardrobe": ["Сменить погоду", "Примерить одежду", "Проверить остаток"],
	"kitchen": ["Угостить хлебом", "Сравнить продукты", "Посмотреть после покупки"],
	"care": ["Открыть аптечку", "Включить помощь", "Посчитать монеты"],
	"bank": ["Открыть кошелёк", "Положить 25 монет", "Вернуть 25 монет"],
	"map": ["Открыть задачу", "Попробовать ещё", "Собрать монеты"],
	"settings": ["Переключить звук", "Убавить движение", "Вернуться в игру"],
	"hint": ["Разложить данные"],
}

## Состояние `_ui`: часть поведения модуля; подробнее см. реализацию ниже.
var _ui := UI.new()
## Состояние `_story`: часть поведения модуля; подробнее см. реализацию ниже.
var _story := ""
## Состояние `_alternate`: часть поведения модуля; подробнее см. реализацию ниже.
var _alternate := false
## Состояние `_step`: часть поведения модуля; подробнее см. реализацию ниже.
var _step := 0
## Состояние `_motion`: часть поведения модуля; подробнее см. реализацию ниже.
var _motion := true
## Состояние `_progress`: часть поведения модуля; подробнее см. реализацию ниже.
var _progress := 0.0
## Состояние `_action`: часть поведения модуля; подробнее см. реализацию ниже.
var _action := 0
## Состояние `_playing`: часть поведения модуля; подробнее см. реализацию ниже.
var _playing := false
## Состояние `_paused`: часть поведения модуля; подробнее см. реализацию ниже.
var _paused := false
## Состояние `_body`: часть поведения модуля; подробнее см. реализацию ниже.
var _body: Array = []
## Состояние `_mascot`: часть поведения модуля; подробнее см. реализацию ниже.
var _mascot: Control


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	_mascot = Tie.new()
	add_child(_mascot)
	resized.connect(_fit_mascot)
	_fit_mascot()
	set_process(false)


## Функция `setup`: часть поведения модуля; подробнее см. реализацию ниже.
func setup(story: String, alternate: bool, step: int, motion: bool, body: Array) -> void:
	_story = story
	_alternate = alternate
	_step = step
	_motion = motion
	_body = body
	_progress = 0.0 if motion else 1.0
	_action = 0
	_playing = false
	_paused = false
	set_process(false)
	_fit_mascot()
	queue_redraw()


## Функция `action_text`: часть поведения модуля; подробнее см. реализацию ниже.
func action_text() -> String:
	if not ACTIONS.has(_story):
		return "Показать"
	var actions: Array = ACTIONS[_story]
	if _story == "balance" and _step == 2:
		return "Добавить пять" if _alternate and _action > 0 else "Добавить десятку"
	return actions[mini(_step, actions.size() - 1)]


## Функция `can_act`: часть поведения модуля; подробнее см. реализацию ниже.
func can_act() -> bool:
	return not _playing and (_action == 0 or (_story == "balance" and _step == 2 and _action < 2))


## Функция `play`: часть поведения модуля; подробнее см. реализацию ниже.
func play() -> void:
	if not can_act():
		return
	_action += 1
	_progress = 0.0 if _motion else 1.0
	_playing = _motion
	_paused = false
	set_process(_playing)
	if not _playing:
		shot_finished.emit()
	queue_redraw()


## Функция `replay`: часть поведения модуля; подробнее см. реализацию ниже.
func replay() -> void:
	_progress = 0.0 if _motion else 1.0
	_action = 0 if _motion else (2 if _story == "balance" and _step == 2 else 1)
	_playing = false
	_paused = false
	set_process(false)
	_fit_mascot()
	queue_redraw()


## Функция `toggle_pause`: часть поведения модуля; подробнее см. реализацию ниже.
func toggle_pause() -> bool:
	if _playing:
		_paused = not _paused
		set_process(not _paused)
		_fit_mascot()
	return _paused


## Функция `is_playing`: часть поведения модуля; подробнее см. реализацию ниже.
func is_playing() -> bool:
	return _playing


## Функция `show_end`: часть поведения модуля; подробнее см. реализацию ниже.
func show_end() -> void:
	_action = 2 if _story == "balance" and _step == 2 else 1
	_progress = 1.0
	_playing = false
	_paused = false
	set_process(false)
	_fit_mascot()
	queue_redraw()


## Функция `_process`: часть поведения модуля; подробнее см. реализацию ниже.
func _process(delta: float) -> void:
	_progress = minf(1.0, _progress + delta / (2.5 if _story in ["calendar", "wheel", "travel"] else 1.65))
	_fit_mascot()
	queue_redraw()
	if _progress >= 1.0:
		_playing = false
		set_process(false)
		shot_finished.emit()


## Функция `_fit_mascot`: часть поведения модуля; подробнее см. реализацию ниже.
func _fit_mascot() -> void:
	if not is_instance_valid(_mascot):
		return
	_mascot.reduced_motion = not _motion or _paused
	var unit := minf(size.x / BASE.x, size.y / BASE.y)
	_mascot.size = Vector2(106, 146) * unit
	var bounce := sin(_progress * TAU) * 13.0 if _playing and not _paused else 0.0
	_mascot.position = (size - BASE * unit) * 0.5 + Vector2(15, 156 - bounce) * unit
	_mascot.rotation = sin(_progress * PI) * 0.16 if _playing and not _paused else 0.0


## Функция `_draw`: часть поведения модуля; подробнее см. реализацию ниже.
func _draw() -> void:
	if size.x < 1.0 or size.y < 1.0:
		return
	var unit := minf(size.x / BASE.x, size.y / BASE.y)
	draw_set_transform((size - BASE * unit) * 0.5, 0, Vector2.ONE * unit)
	var palette: Array = THEMES.get(_story, [Color("#fcebd9"), Color("#f3d8d0")])
	if _story == "sleep" and _step == 1:
		palette = [palette[0].lerp(Color("#bbb1e5"), sin(_progress * PI)), palette[1].lerp(Color("#9ca2d9"), sin(_progress * PI))]
	_box(Rect2(Vector2.ZERO, BASE), palette[0], Color.TRANSPARENT, 24)
	draw_circle(Vector2(770, 55), 75, WHITE.lightened(0.12), true, -1, true)
	draw_circle(Vector2(146, 57), 20, Color(1, 1, 1, 0.48), true, -1, true)
	draw_colored_polygon(PackedVector2Array([Vector2(0, 285), Vector2(270, 261), Vector2(700, 281), Vector2(880, 268),
		Vector2(880, 388), Vector2(0, 388)]), palette[1])
	for i in range(7):
		_spark(Vector2(136 + i * 111, 28 + (i * 29 % 52)), 4.0 + i % 3, Color(1, 1, 1, 0.65))
	_box(Rect2(17, 289, 106, 13), Color("#49375029"), Color.TRANSPARENT, 9)
	_box(Rect2(139, 361, 698, 8), Color("#55387018"), Color.TRANSPARENT, 5)
	if _progress > 0.01:
		_box(Rect2(139, 361, 698 * _progress, 8), INK.lightened(0.28), Color.TRANSPARENT, 5)
	match _story:
		"balance": _balance()
		"calendar": _calendar()
		"elevator": _elevator()
		"sticks": _sticks()
		"circles": _circles()
		"wheel": _wheel()
		"cards": _cards()
		"car", "cake": _prices()
		"reverse": _reverse()
		"pencils": _pencils()
		"tea": _tea()
		"travel": _travel()
		"sleep": _sleep()
		"bank": _bank()
		"wardrobe", "kitchen", "care": _shopping()
		"hint": _hint()
		_: _settings_or_map()
	if _action > 0 and _progress > 0.75:
		for i in range(3):
			_spark(Vector2(150 + i * 29, 112 - i * 16), 7.0 + 7.0 * sin((_progress - 0.75) * TAU), GOLD)


## Функция `_hint`: часть поведения модуля; подробнее см. реализацию ниже.
func _hint() -> void:
	var count := mini(4, _body.size())
	if count == 0:
		return
	var chip_width := 624.0 / count - 14.0
	for index in count:
		var emotion := smoothstep(index * 0.12, 0.70 + index * 0.08, _progress)
		var at := Vector2(207 + (chip_width + 14) * index, 194 + 78 * (1.0 - emotion))
		var tint: Color = [SKY, MINT, GOLD, PLUM][index]
		_box(Rect2(at - Vector2(0, 42), Vector2(chip_width, 84)), tint, INK, 16)
		var line := str(_body[index])
		_text(line, at + Vector2(chip_width * 0.5, 0), 17 if line.length() > 20 else 22, INK, chip_width - 12)


## Функция `_ease`: часть поведения модуля; подробнее см. реализацию ниже.
func _ease(start: float = 0.0, end: float = 1.0) -> float:
	return smoothstep(start, end, _progress)


## Функция `_box`: часть поведения модуля; подробнее см. реализацию ниже.
func _box(rect: Rect2, tint: Color, edge: Color = INK, radius: int = 13) -> void:
	if rect.size.x < 0.2 or rect.size.y < 0.2:
		return
	draw_style_box(_ui.style(tint, edge, radius), rect)


## Функция `_line`: часть поведения модуля; подробнее см. реализацию ниже.
func _line(a: Vector2, b: Vector2, tint: Color = INK, width: float = 3.0) -> void:
	draw_line(a, b, tint, width, true)


## Функция `_arrow`: часть поведения модуля; подробнее см. реализацию ниже.
func _arrow(a: Vector2, b: Vector2, tint: Color = INK, width: float = 3.5) -> void:
	if a.distance_to(b) < 12.0:
		return
	_line(a, b, tint, width)
	var ray := (a - b).normalized() * 12
	_line(b, b + ray.rotated(-0.52), tint, width)
	_line(b, b + ray.rotated(0.52), tint, width)


## Функция `_text`: часть поведения модуля; подробнее см. реализацию ниже.
func _text(value: Variant, at: Vector2, font_size: int = 22, tint: Color = INK, wide: float = 700.0) -> void:
	var label := str(value)
	var measured := _ui.bold.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var points := maxi(10, floori(font_size * minf(1.0, (wide - 3.0) / maxf(1.0, measured))))
	draw_string(_ui.bold, at - Vector2(wide * 0.5, -points * 0.32), label,
		HORIZONTAL_ALIGNMENT_CENTER, wide, points, tint)


## Функция `_spark`: часть поведения модуля; подробнее см. реализацию ниже.
func _spark(at: Vector2, radius: float, tint: Color) -> void:
	var outline := PackedVector2Array()
	for i in range(8):
		outline.append(at + Vector2.RIGHT.rotated(i * PI / 4) * radius * (1.0 if i % 2 == 0 else 0.22))
	draw_colored_polygon(outline, tint)


## Функция `_token`: часть поведения модуля; подробнее см. реализацию ниже.
func _token(at: Vector2, value: Variant, tint: Color = GOLD, width: float = 46.0) -> void:
	_box(Rect2(at - Vector2(width * 0.5, 17), Vector2(width, 34)), tint, INK, 9)
	_text(value, at, 20, INK, width - 4)


## Функция `_eyes`: часть поведения модуля; подробнее см. реализацию ниже.
func _eyes(at: Vector2, radius: float = 4.0) -> void:
	for side in [-1.0, 1.0]:
		draw_circle(at + Vector2(side * radius * 1.6, 0), radius * 1.2, WHITE, true, -1, true)
		draw_circle(at + Vector2(side * radius * 1.6 + 1.3, 0.8), radius * 0.5, INK, true, -1, true)
	draw_arc(at + Vector2(0, 3), radius * 0.94, 0.05, PI - 0.05, 10, INK, 1.5, true)


## Функция `_balance`: часть поведения модуля; подробнее см. реализацию ниже.
func _balance() -> void:
	var left := 9 if _alternate else 10
	var right := 24 if _alternate else 30
	var last_shot := _step == 2
	var increment := 10 if _action == 1 or not _alternate else 5
	var current := left
	var missing := right - left
	if last_shot and _action > 0:
		current += int(roundf(_ease() * increment)) + (10 if _action > 1 else 0)
	var angle := float(right - current) / missing * 0.205
	var hinge := Vector2(513, 177)
	var arm := Vector2(233, 0).rotated(angle)
	_box(Rect2(442, 302, 144, 16), PLUM)
	_box(Rect2(504, 166, 18, 139), PLUM)
	_line(hinge - arm, hinge + arm, INK, 10)
	draw_circle(hinge, 12, GOLD, true, -1, true)
	for side: int in [-1, 1]:
		var end := hinge + arm * side
		var bottom := end + Vector2(0, 58)
		_line(end, bottom + Vector2(-78, 0))
		_line(end, bottom + Vector2(78, 0))
		_box(Rect2(bottom - Vector2(113, 6), Vector2(226, 17)), SKY if side < 0 else MINT)
		var original: Array = [2, 3, 4, "□"] if _alternate else [1, 2, 3, 4, "□"]
		var other: Array = [7, 8, 9] if _alternate else [6, 7, 8, 9]
		var groups: Array = original if side < 0 else other
		if _step == 1 and _ease() >= 0.52:
			groups = ([9] if _alternate else [5, 5]) if side < 0 else ([16, 8] if _alternate else [15, 15])
		if last_shot:
			groups = [left] if side < 0 else [right]
			if side < 0 and _action > 0:
				if _action > 1:
					groups.append(10)
				groups.append(int(roundf(_ease() * increment)))
		for i in groups.size():
			var start := 0.025 * i
			var fall := 0.0 if last_shot and i == 0 else 1.0 - _ease(start, 0.59 + start)
			var row_x := (i - (groups.size() - 1) * 0.5) * 42.0
			_token(bottom + Vector2(row_x, -22 - fall * 98), groups[i], (SKY if side < 0 else MINT).lightened(i * 0.06), 39)
	if last_shot:
		_text("Слева  %d     •     Справа  %d" % [current, right], Vector2(514, 65), 27)
		_text("Поровну!" if current == right else "Не хватает  %d" % (right - current), Vector2(514, 339), 22)
	elif _step == 1:
		_text("Слева  %d     •     Справа  %d" % [left, right], Vector2(514, 327), 24)
	else:
		_text("Что положим в пустое место?", Vector2(514, 65), 26)


## Функция `_calendar`: часть поведения модуля; подробнее см. реализацию ниже.
func _calendar() -> void:
	var first := 6 if _alternate else 8
	var second := 8 if _alternate else 4
	var count: int = [2, 3, 6][_step]
	var cell_w := 102
	var x0 := 490.0 - (count - 1) * 56.0
	for i in range(count):
		var at := Vector2(x0 + i * 112.0, 188)
		var hue := MINT if i % 2 else GOLD
		var visible_count := first if i % 2 == 0 else second
		var fill := 1.0 if i == 0 else _ease(float(i) / count * 0.55, minf(1.0, float(i + 2) / count))
		_box(Rect2(at - Vector2(cell_w * 0.5, 89), Vector2(cell_w, 178)), WHITE)
		_box(Rect2(at - Vector2(cell_w * 0.5, 88), Vector2(cell_w, 44)), hue, INK, 11)
		_text(["Пн", "Вт", "Ср", "Чт", "Пт", "Сб"][i], at - Vector2(0, 67), 24)
		for j in range(visible_count if _step > 0 or i != 1 else 0):
			var dot := at + Vector2(-24 + (j % 4) * 16, -12 + floori(j / 4.0) * 27)
			if fill > (j + 0.4) / (visible_count + 1.0):
				draw_circle(dot, 6.7, PINK if _alternate else Color("#ba793f"), true, -1, true)
				_line(dot - Vector2(0, 6), dot - Vector2(-3, 10), Color("#459858"), 2)
		_text("□" if _step == 0 and i == 1 else str(visible_count), at + Vector2(0, 58), 25)
		if i % 2 and fill > 0.8:
			_line(at - Vector2(160, -106), at - Vector2(-48, -106), hue.darkened(0.35), 5)
	_text("За любые два дня — %d" % (14 if _alternate else 12), Vector2(511, 56), 25)
	if _step == 2 and _progress > 0.9:
		_text("Суббота: %d" % second, Vector2(514, 331), 24)


## Функция `_elevator`: часть поведения модуля; подробнее см. реализацию ниже.
func _elevator() -> void:
	var first := 2 if _alternate else 1
	var interval := 5 if _alternate else 4
	var limit := 64 if _alternate else 67
	var last := 62 if _alternate else 65
	var floors: Array = [first, first + interval, first + interval * 2, first + interval * 3] if _step == 0 else [last - interval * 2, last - interval, last, last + interval]
	var climb := _ease() * (2.0 if _step == 2 else 3.0)
	if _step == 1:
		climb = _ease() * 2.0
	_box(Rect2(255, 57, 219, 276), SKY.darkened(0.11), INK, 14)
	_box(Rect2(277, 70, 76, 250), SKY.darkened(0.37), INK, 9)
	for i in 4:
		var y := 291.0 - 63.0 * i
		var invalid := _step > 0 and i == 3
		_box(Rect2(374, y - 19, 81, 38), Color("#eacbe4") if invalid else WHITE)
		_text(floors[i], Vector2(413, y), 23)
		if invalid:
			_line(Vector2(381, y + 13), Vector2(449, y - 13), Color("#a94765"), 3)
		_line(Vector2(277, y + 28), Vector2(352, y + 28), WHITE.darkened(0.2), 2)
	var cab_y := 291.0 - 63.0 * climb
	_box(Rect2(282, cab_y - 25, 65, 50), GOLD)
	_line(Vector2(314, cab_y - 22), Vector2(314, cab_y + 22))
	_eyes(Vector2(307, cab_y - 4), 3)
	_text("Шаг  +%d" % interval, Vector2(650, 119), 33)
	_text("Этажей в доме: %d" % limit, Vector2(650, 185), 24)
	if _step > 0:
		_text("%d ≤ %d < %d" % [last, limit, last + interval], Vector2(650, 251), 26)
		_text("Последняя остановка — %d" % last, Vector2(650, 298), 23)


## Функция `_stick`: часть поведения модуля; подробнее см. реализацию ниже.
func _stick(at: Vector2, width: float, tint: Color = GOLD) -> void:
	_box(Rect2(at - Vector2(width / 2.0, 9), Vector2(width, 18)), tint, INK, 8)
	_line(at + Vector2(-width * 0.32, -3), at + Vector2(width * 0.32, -3), WHITE.lightened(0.1), 2.6)


## Функция `_sticks`: часть поведения модуля; подробнее см. реализацию ниже.
func _sticks() -> void:
	var pieces := 4 if _alternate else 3
	var old := 10 if _alternate else 12
	var now := 25 if _alternate else 28
	var cut := 5 if _alternate else 8
	if _step == 0:
		_stick(Vector2(320, 197), 225)
		_arrow(Vector2(448, 197), Vector2(515, 197))
		for i in pieces:
			var split := (i - (pieces - 1) * 0.5) * (53 + 19 * _ease())
			_stick(Vector2(670 + split, 197 + (i % 2) * sin(_progress * PI) * 26), 48, MINT)
		_text("1 целая", Vector2(320, 250), 24)
		_text("%d короткие" % pieces, Vector2(670, 250), 24)
		_text("+%d за одну разрезанную палочку" % (pieces - 1), Vector2(508, 307), 24)
		return
	for i in old:
		var at := Vector2(204 + (i % 6) * 108, 128 + floori(i / 6.0) * 63)
		if _step == 2 and i < cut and _progress >= float(i + 1) / (cut + 1.0):
			for j in pieces:
				var start := at + Vector2((j - (pieces - 1) * 0.5) * 22.0, 0)
				_stick(start, 19, MINT)
		else:
			_stick(at, 81)
	_text("Было %d    →    стало %d" % [old, now], Vector2(513, 255), 27)
	_text("%d − %d = %d" % [now, old, now - old] if _step == 1 else "%d ÷ %d = %d" % [now - old, pieces - 1, cut],
		Vector2(513, 306), 30)


## Функция `_circles`: часть поведения модуля; подробнее см. реализацию ниже.
func _circles() -> void:
	var only_left := 2 if _alternate else 3
	var both := 6 if _alternate else 9
	var only_right := 6 if _alternate else 9
	var others := 6 if _alternate else 9
	var center := Vector2(514, 185)
	var offset := lerpf(155, 83, _ease())
	var a := center - Vector2(offset, 0)
	var b := center + Vector2(offset, 0)
	draw_circle(a, 128, Color("#b98ce696"), true, -1, true)
	draw_circle(b, 128, Color("#77d5bf91"), true, -1, true)
	draw_circle(a, 128, PLUM.darkened(0.18), false, 3.0, true)
	draw_circle(b, 128, MINT.darkened(0.32), false, 3.0, true)
	_text("Рисуют", Vector2(350, 69), 22)
	_text("Лепят" if _alternate else "Собирают", Vector2(687, 69), 22)
	var populations := [only_left, both, only_right, others if _step == 2 else 0]
	for group in populations.size():
		var tint: Color = [PLUM, GOLD, MINT, PINK][group]
		for i in populations[group]:
			var target := Vector2(353 + group * 135, 162) + Vector2(i % 3 * 22, floori(i / 3.0) * 25)
			if group == 3:
				target = Vector2(613 + i % 5 * 24, 314 + floori(i / 5.0) * 22)
			var arrival := _ease(0.04 * i, 0.45 + 0.04 * i)
			draw_circle(target.lerp(target - Vector2(10, 60), 1.0 - arrival), 8, tint, true, -1, true)
			_eyes(target.lerp(target - Vector2(10, 60), 1.0 - arrival), 2)
	if _step == 0:
		_text("Общие участники: %d" % both, Vector2(507, 327), 25)
	elif _step == 1:
		_text("%d        +        %d        +        %d" % [only_left, both, only_right], Vector2(507, 327), 25)
	else:
		_text("Снаружи: %d" % others, Vector2(413, 327), 26)


## Функция `_wheel`: часть поведения модуля; подробнее см. реализацию ниже.
func _wheel() -> void:
	var count := 13 if _alternate else 17
	var short_arc := 4 if _alternate else 6
	var long_arc := 7 if _alternate else 9
	var center := Vector2(493, 185)
	var rotate := -0.5 + _ease() * (TAU if _step == 0 else 0.57)
	var marked := short_arc + 1
	_line(center, Vector2(425, 323), INK, 9)
	_line(center, Vector2(561, 323), INK, 9)
	draw_circle(center, 124, INK, false, 6, true)
	draw_circle(center, 107, PLUM, false, 3, true)
	var visited := int(floorf(_ease() * count))
	for i in count:
		var node := center + Vector2.RIGHT.rotated(rotate + i * TAU / count) * 124
		_line(center, node, Color("#8a6fa4"), 1.9)
		var tint := (MINT if _alternate else PINK) if i == 0 else (GOLD if _alternate else SKY) if i == marked else WHITE
		if _step > 0 and i > 0 and i < visited and i != marked:
			tint = PLUM.lightened(0.38) if i < marked else MINT.lightened(0.25)
		_box(Rect2(node - Vector2(14, 12), Vector2(28, 24)), tint, INK, 7)
		if _step == 1 and i < visited and i != 0 and i != marked:
			_text(i if i < marked else i - marked, node, 12, INK, 26)
		if i == 0 or i == marked:
			_eyes(node, 2.5)
	draw_circle(center, 11, GOLD, true, -1, true)
	_text("Дуги", Vector2(731, 117), 28)
	_text("%d  и  %d" % [short_arc, long_arc], Vector2(731, 173), 34)
	if _step == 2:
		_text("%d + %d + 1 + 1" % [short_arc, long_arc], Vector2(731, 235), 24)
		_text("Всего %d" % count, Vector2(731, 288), 27)


## Функция `_person`: часть поведения модуля; подробнее см. реализацию ниже.
func _person(at: Vector2, tint: Color, caption: String = "") -> void:
	_box(Rect2(at - Vector2(28, 8), Vector2(56, 54)), tint, INK, 20)
	draw_circle(at - Vector2(0, 24), 26, CREAM, true, -1, true)
	draw_arc(at - Vector2(0, 24), 26, -PI, PI, 40, INK, 2.4, true)
	_eyes(at - Vector2(0, 21), 4)
	if not caption.is_empty():
		_text(caption, at + Vector2(0, 66), 22, INK, 158)


## Функция `_cards`: часть поведения модуля; подробнее см. реализацию ниже.
func _cards() -> void:
	var each := 7 if _alternate else 6
	var names := ["Ада", "Бек", "Лия"] if _alternate else ["Айдар", "Бек", "Ансар"]
	var shift := 2 if _alternate else 4
	var receive := 3 if _alternate else 2
	var send := 5 if _alternate else 3
	var left := 248.0
	var lane := 222.0
	for i in 3:
		_person(Vector2(left + lane * i, 79), [PLUM, MINT, PINK][i], names[i])
		var number := each
		if _step > 0:
			if i == 0:
				number -= int(roundf(shift * _ease()))
			elif i == 2:
				number += int(roundf(shift * _ease()))
			elif _step == 2:
				number += int(roundf(send * _ease(0.0, 0.52))) - int(roundf(receive * _ease(0.52, 1.0)))
		for j in number:
			var at := Vector2(left + lane * i + (j % 4 - 1.5) * 31, 211 + floori(j / 4.0) * 34)
			_token(at + Vector2(0, (1.0 - _ease(0.025 * j, 0.7)) * 31.0), "·", [PLUM, MINT, PINK][i].lightened(0.26), 25)
		_text(number, Vector2(left + lane * i, 310), 26)
	if _step > 0:
		var from := Vector2(left, 170)
		var to := Vector2(left + lane * 2, 170)
		var moving := shift
		if _step == 2:
			from = Vector2(left + lane * (2 if _progress < 0.5 else 1), 170)
			to = Vector2(left + lane * (1 if _progress < 0.5 else 0), 170)
			moving = send if _progress < 0.5 else receive
		_arrow(from, to, PLUM.darkened(0.21))
		_token(from.lerp(to, _ease()) - Vector2(0, 24 * sin(_progress * PI)), moving, GOLD)


## Функция `_basket`: часть поведения модуля; подробнее см. реализацию ниже.
func _basket(at: Vector2, count: int, tint: Color, kind: String) -> void:
	_box(Rect2(at - Vector2(157, 8), Vector2(314, 71)), tint, INK, 20)
	for i in 4:
		_line(at + Vector2(-116 + i * 77, 15), at + Vector2(-110 + i * 77, 49), tint.darkened(0.25), 3)
	for i in count:
		var offset := (i - (count - 1) * 0.5) * 41.0
		var rise := 47 * (1.0 - _ease(i * 0.035, minf(1.0, 0.78 + 0.035 * i)))
		_item(at + Vector2(offset, -24 - rise), kind, GOLD if i % 2 == 0 else PINK)


## Функция `_item`: часть поведения модуля; подробнее см. реализацию ниже.
func _item(at: Vector2, kind: String, tint: Color) -> void:
	match kind:
		"car":
			_box(Rect2(at - Vector2(19, 3), Vector2(38, 14)), tint, INK, 5)
			_box(Rect2(at - Vector2(13, 13), Vector2(25, 12)), SKY, INK, 5)
			draw_circle(at + Vector2(-11, 11), 4.5, INK, true, -1, true)
			draw_circle(at + Vector2(11, 11), 4.5, INK, true, -1, true)
		"book":
			_box(Rect2(at - Vector2(16, 20), Vector2(32, 40)), tint, INK, 5)
			_line(at - Vector2(9, 16), at + Vector2(-9, 16), PLUM.darkened(0.2))
			_spark(at, 8, WHITE)
		"bread":
			_box(Rect2(at - Vector2(23, 15), Vector2(46, 31)), tint, INK, 14)
			for i in 3:
				_line(at + Vector2(-10 + i * 10, -8), at + Vector2(-14 + i * 10, 0), tint.darkened(0.28), 2)
		"cake":
			_box(Rect2(at - Vector2(18, 2), Vector2(36, 17)), tint, INK, 5)
			_box(Rect2(at - Vector2(19, 8), Vector2(38, 10)), CREAM, INK, 5)
			draw_circle(at - Vector2(0, 11), 6, PINK.darkened(0.13), true, -1, true)
		"cookie":
			draw_circle(at, 15, tint, true, -1, true)
			draw_circle(at, 15, INK, false, 2, true)
			for i in 3:
				draw_circle(at + Vector2(0, 7).rotated(i * TAU / 3), 2.6, INK, true, -1, true)
		"medicine":
			_box(Rect2(at - Vector2(27, 19), Vector2(54, 38)), WHITE, INK, 7)
			_line(at - Vector2(11, 0), at + Vector2(11, 0), PINK.darkened(0.25), 7)
			_line(at - Vector2(0, 11), at + Vector2(0, 11), PINK.darkened(0.25), 7)
		_:
			_token(at, "•", tint, 29)


## Функция `_prices`: часть поведения модуля; подробнее см. реализацию ниже.
func _prices() -> void:
	var comparison := _story == "car"
	var first := (4 if _alternate else 3) if comparison else 2
	var second := (6 if _alternate else 5) if comparison else 3
	var price := (14 if _alternate else 16) if comparison else (16 if _alternate else 14)
	var remainder_a := (16 if _alternate else 18) if comparison else (28 if _alternate else 22)
	var remainder_b := (12 if _alternate else 14) if comparison else (12 if _alternate else 8)
	var item := ("book" if _alternate else "car") if comparison else ("cookie" if _alternate else "cake")
	var bought_a := first * price
	var bought_b := second * price
	var middle := Vector2(518, 65)
	_basket(Vector2(328, 205), first, PLUM.lightened(0.25), item)
	_basket(Vector2(708, 205), second, MINT.lightened(0.12), item)
	if _step >= 1:
		_arrow(Vector2(407, 114), Vector2(629, 114), PLUM.darkened(0.14))
		_token(Vector2(466, 114).lerp(Vector2(576, 114), _ease()), bought_b - bought_a, GOLD, 56)
	if comparison:
		_text("Осталось %d" % remainder_a, Vector2(328, 301), 24)
		_text("Не хватило %d" % remainder_b, Vector2(708, 301), 24)
		_text("Две лишние стоят %d" % (remainder_a + remainder_b) if _step == 1 else
			"%d × %d + %d = %d монет" % [first, price, remainder_a, bought_a + remainder_a] if _step == 2 else "Сравним две покупки", middle, 26)
	else:
		_text("Сдача %d" % remainder_a, Vector2(328, 298), 24)
		_text("Сдача %d" % remainder_b, Vector2(708, 298), 24)
		_text("Потратили %d и %d" % [bought_a, bought_b] if _step < 2 else
			"%d > %d: сдачи на ещё одно не хватит" % [price, remainder_b], middle, 25)


## Функция `_reverse`: часть поведения модуля; подробнее см. реализацию ниже.
func _reverse() -> void:
	var steps := ["□", "+4", "÷4", "×5", "−7", "13"] if _alternate else ["□", "+5", "÷3", "×4", "−6", "10"]
	var values := [12, 16, 4, 20, 13] if _alternate else [7, 12, 4, 16, 10]
	var across := 122.0
	var x0 := 207.0
	var direction := 1.0 if _step == 0 else -1.0
	var travel := _ease() * (5.0 if direction > 0 else 2.5)
	var moving := travel if direction > 0 else 5.0 - travel - (2.5 if _step == 2 else 0.0)
	_box(Rect2(151, 211, 685, 37), PLUM.lightened(0.36), INK, 15)
	for i in 6:
		var at := Vector2(x0 + i * across, 191)
		_token(at, steps[i], MINT if i in [0, 5] else GOLD, 64)
		if i < 5:
			var next := at + Vector2(across - 38, 0)
			var prev := at + Vector2(37, 0)
			_arrow(prev if direction > 0 else next, next if direction > 0 else prev, INK, 2.6)
	var puff := Vector2(x0 + moving * across, 132 - sin(fposmod(travel, 1.0) * PI) * 25)
	draw_circle(puff, 23, PINK, true, -1, true)
	_eyes(puff, 4)
	if _step == 1:
		_text("%d  →  %d  →  %d" % [values[4], values[3], values[2]], Vector2(512, 310), 30)
	elif _step == 2:
		_text("%d  →  %d  →  %d" % [values[2], values[1], values[0]], Vector2(512, 310), 30)
	else:
		_text("Где начало дорожки?", Vector2(512, 310), 26)


## Функция `_pencil`: часть поведения модуля; подробнее см. реализацию ниже.
func _pencil(at: Vector2, tint: Color) -> void:
	_box(Rect2(at - Vector2(6, 18), Vector2(12, 34)), tint, INK, 4)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-5, 15), at + Vector2(5, 15), at + Vector2(0, 23)]), INK)
	_line(at - Vector2(0, 12), at + Vector2(0, 7), WHITE.darkened(0.07), 2.3)


## Функция `_pencils`: часть поведения модуля; подробнее см. реализацию ниже.
func _pencils() -> void:
	var values := [11, 10, 9] if _alternate else [10, 6, 8]
	var pairs := ["Аня и Рома", "Рома и Лия", "Аня и Лия"] if _alternate else [
		"Нуралы и Даяна", "Даяна и Инжу", "Нуралы и Инжу"]
	var sum := int(values[0]) + int(values[1]) + int(values[2])
	var total := int(sum / 2.0)
	if _step == 0:
		for i in 3:
			var at := Vector2(257 + 241 * i, 200)
			_text(pairs[i], at - Vector2(0, 89), 20)
			for n in int(values[i]):
				var pile := at + Vector2(-71 + (n % 7) * 24, floori(n / 7.0) * 48)
				_pencil(pile - Vector2(0, (1.0 - _ease(n * 0.045, 0.61 + n * 0.035)) * 34),
					[PLUM, MINT, PINK][i])
			_text(values[i], at + Vector2(0, 104), 30)
		return
	for i in total:
		var start := Vector2(199 + i % 8 * 80, 119 + floori(i / 8.0) * 59)
		var excluded := i < int(values[0])
		if _step == 1:
			_pencil(start, PLUM)
			if _progress < 0.93:
				_pencil(start + Vector2(16, 29).lerp(Vector2(0, 0), _ease()), PINK)
		else:
			_pencil(start + Vector2(-40 * _ease(), 62 * _ease()) if excluded else start, PINK if excluded else MINT)
	_text("%d считают дважды  →  %d карандашей" % [sum, total] if _step == 1 else
		"%d − %d = %d" % [total, values[0], total - int(values[0])], Vector2(515, 307), 27)


## Функция `_cup`: часть поведения модуля; подробнее см. реализацию ниже.
func _cup(at: Vector2, filled: bool, hue: Color = GOLD) -> void:
	draw_arc(at + Vector2(7, 0), 7, -1.5, 1.5, 12, INK, 2, true)
	_box(Rect2(at - Vector2(9, 8), Vector2(18, 17)), hue if filled else WHITE, INK, 5)
	_line(at - Vector2(12, -10), at + Vector2(12, 10), hue.darkened(0.2), 2)


## Функция `_tea`: часть поведения модуля; подробнее см. реализацию ниже.
func _tea() -> void:
	var little := 35 if _alternate else 41
	var large := 51 if _alternate else 58
	var packets := 17 if _alternate else 20
	if _step == 0 or _step == 3:
		var numbers := [little, large]
		for side in 2:
			var x := 195.0 + side * 386.0
			var y := 124.0
			var number := int(numbers[side])
			var visible := int(ceilf(number * _ease()))
			_box(Rect2(x - 31, 90, 303, 182), MINT.lightened(0.36) if side == 1 else WHITE, INK, 12)
			for i in number:
				_cup(Vector2(x + (i % 10) * 25, y + floori(i / 10.0) * 23), i < visible, GOLD if side == 0 else PINK)
			_text(number, Vector2(x + 115, 55), 26)
		_text("Один пакетик даёт 2 или 3 чашки" if _step == 0 else "Подходят %d пакетиков" % packets, Vector2(514, 314), 28)
		return
	var old := packets - 1 if _step == 1 else packets + 1
	var unit := 3 if _step == 1 else 2
	var target := large if _step == 1 else little
	var old_cups := old * unit
	var new_cups := packets * unit
	var current := roundi(lerpf(old_cups, new_cups, _ease()))
	var x := 155.0
	var ratio := 10.0
	_box(Rect2(x, 168, 650, 38), WHITE)
	_box(Rect2(x, 168, current * ratio, 38), MINT if current >= target else GOLD)
	_line(Vector2(x + target * ratio, 133), Vector2(x + target * ratio, 227), INK, 3)
	_text("Нужно %d чашек" % target, Vector2(x + target * ratio - 34, 112), 21)
	_text("%d × %d = %d   →   %d × %d = %d" % [old, unit, old_cups, packets, unit, new_cups],
		Vector2(512, 284), 28)


## Функция `_travel`: часть поведения модуля; подробнее см. реализацию ниже.
func _travel() -> void:
	var left_speed := 8 if _alternate else 7
	var right_speed := 12
	var fly_speed := 18 if _alternate else 20
	var hours := 3 if _alternate else 5
	var distance := (left_speed + right_speed) * hours
	var elapsed := _ease() * (1 if _step == 0 else hours)
	var left := 205.0
	var right := 816.0
	var left_x := left + (right - left) * elapsed * left_speed / distance
	var right_x := right - (right - left) * elapsed * right_speed / distance
	_box(Rect2(left - 33, 225, right - left + 66, 48), Color("#e5c699"), INK, 19)
	for i in 13:
		_line(Vector2(left + i * 50, 250), Vector2(left + i * 50 + 17, 250), WHITE, 2.2)
	_person(Vector2(left_x, 181), PINK)
	_person(Vector2(right_x, 181), SKY)
	_arrow(Vector2(left_x + 29, 118), Vector2(minf(right_x - 20, left_x + 89), 118))
	_arrow(Vector2(right_x - 29, 118), Vector2(maxf(left_x + 20, right_x - 89), 118))
	if _step == 2:
		var t := absf(fposmod(_progress * 7.0, 2.0) - 1.0)
		var at := Vector2(lerpf(left_x, right_x, t), 90 - sin(_progress * 7 * PI) * 11)
		draw_circle(at, 11, PLUM, true, -1, true)
		draw_circle(at - Vector2(-3, 8), 6, WHITE, true, -1, true)
		_eyes(at, 2.2)
	_text("%d км/ч" % left_speed, Vector2(left + 20, 83), 23)
	_text("%d км/ч" % right_speed, Vector2(right - 35, 83), 23)
	_text("Между ними: %d км" % maxi(0, distance - roundi((left_speed + right_speed) * elapsed)) if _step == 0 else
		"Встреча через %d ч" % hours if _step == 1 else "%d × %d = %d км" % [fly_speed, hours, fly_speed * hours],
		Vector2(516, 315), 27)


## Функция `_stat`: часть поведения модуля; подробнее см. реализацию ниже.
func _stat(label: String, at: Vector2, value: int, hue: Color) -> void:
	_text(label, at - Vector2(0, 26), 22)
	for i in 10:
		_box(Rect2(at + Vector2(-68 + i * 14, 0), Vector2(12, 24)), hue if i < value else WHITE, Color("#604c766d"), 4)
	_text("%d/10" % value, at + Vector2(0, 48), 19)


## Функция `_sleep`: часть поведения модуля; подробнее см. реализацию ниже.
func _sleep() -> void:
	var midnight := _step == 1
	var energy := 2 + roundi(8 * _ease(0.37, 0.94)) if midnight else 10 if _step == 2 else 7
	var child := Vector2(362, 197).lerp(Vector2(664, 207), _ease(0.05, 0.49)) if midnight else Vector2(388, 187)
	_box(Rect2(573, 186, 221, 95), SKY, INK, 17)
	_box(Rect2(574, 186, 56, 43), WHITE, INK, 15)
	if not midnight or _progress < 0.35:
		_person(child, PINK)
	else:
		draw_circle(child - Vector2(67, 2), 25, CREAM, true, -1, true)
		draw_arc(child - Vector2(77, 1), 5, 0, PI, 9, INK, 1.7, true)
		_box(Rect2(child - Vector2(46, 15), Vector2(126, 51)), PLUM.lightened(0.24), INK, 14)
		for i in 3:
			var lift := _ease(0.33 + 0.12 * i, 0.63 + 0.12 * i) * 43
			_text("z", child - Vector2(53 - i * 19, 54 + lift), 18 + i * 3)
	draw_circle(Vector2(727, 77), 29, GOLD, true, -1, true)
	if midnight:
		draw_circle(Vector2(741, 68), 28, Color("#eae0f4"), true, -1, true)
	var hues := [GOLD, MINT, PINK]
	var labels := ["Силы", "Сытость", "Здоровье"]
	for i in 3:
		_stat(labels[i], Vector2(270 + i * 230, 305), [energy, 7, 8][i], hues[i])


## Функция `_money`: часть поведения модуля; подробнее см. реализацию ниже.
func _money(at: Vector2, amount: int, tint: Color) -> void:
	draw_circle(at, 23, tint, true, -1, true)
	draw_circle(at, 19, INK, false, 2.2, true)
	_text(amount, at, 18, INK, 38)


## Функция `_bank`: часть поведения модуля; подробнее см. реализацию ниже.
func _bank() -> void:
	var left := Vector2(294, 206)
	var right := Vector2(724, 206)
	var transfer := roundi(25 * _ease()) if _step > 0 else 0
	var wallet := 100 - transfer if _step <= 1 else 75 + transfer
	var saved := transfer if _step <= 1 else 25 - transfer
	_box(Rect2(left - Vector2(103, 63), Vector2(206, 123)), GOLD, INK, 25)
	_box(Rect2(left + Vector2(25, -19), Vector2(80, 40)), WHITE, INK, 12)
	draw_circle(left + Vector2(61, 1), 5, PLUM.darkened(0.24), true, -1, true)
	_box(Rect2(right - Vector2(102, 68), Vector2(204, 133)), PINK, INK, 39)
	_box(Rect2(right - Vector2(75, 80), Vector2(43, 31)), PINK, INK, 9)
	_box(Rect2(right + Vector2(55, -14), Vector2(53, 35)), PINK.lightened(0.22), INK, 12)
	_eyes(right + Vector2(29, -25), 6)
	_line(right - Vector2(25, 66), right + Vector2(24, -66), INK, 6)
	if _step > 0:
		var from := left if _step == 1 else right
		var to := right if _step == 1 else left
		var at := (from - Vector2(0, 68)).lerp(to - Vector2(0, 68), _ease())
		at.y -= sin(_progress * PI) * 97.0
		_money(at, 25, GOLD)
	_text("Кошелёк   %d" % wallet, left + Vector2(0, 107), 27)
	_text("Копилка   %d" % saved, right + Vector2(0, 107), 27)
	if _step == 2 and _progress >= 0.94:
		_text("После лекарства: 100 − 80 = 20", Vector2(510, 65), 25)


## Функция `_shopping`: часть поведения модуля; подробнее см. реализацию ниже.
func _shopping() -> void:
	var at := Vector2(306, 191)
	var buyer := Vector2(722, 188)
	var price := 150
	var wallet := 150
	var item := "book"
	var first := "Одежда"
	var detail := "Монеты"
	match _story:
		"wardrobe":
			first = "Примерка" if _step == 1 else "Одежда по погоде"
			price = 0 if _step <= 1 else 150
			item = "jacket"
		"kitchen":
			first = ["Хлеб", "Сыр и курица", "Торт"][ _step]
			price = [35, 45, 220][_step]
			wallet = 220
			item = "cake" if _step == 2 else "bread"
			detail = "Сытость"
		"care":
			first = "Бесплатная помощь" if _step == 1 else "Лекарство"
			price = 0 if _step == 1 else 80
			wallet = 80
			item = "medicine"
			detail = "Здоровье"
	var move := _ease(0.1, 0.67)
	_box(Rect2(at.x - 101, 223, 209, 58), GOLD.lightened(0.45), INK, 13)
	_box(Rect2(buyer.x - 111, 223, 215, 58), MINT.lightened(0.14), INK, 13)
	var product := at.lerp(buyer, move)
	product.y -= sin(move * PI) * 70.0
	if item == "jacket":
		_line(product + Vector2(-48, 5), product - Vector2(0, 31), PLUM, 24)
		_line(product + Vector2(48, 5), product - Vector2(0, 31), PLUM, 24)
		_box(Rect2(product - Vector2(30, 31), Vector2(60, 68)), (SKY if _progress > 0.52 else GOLD), INK, 10)
		_line(product - Vector2(0, 25), product + Vector2(0, 29), INK, 3.2)
	else:
		_item(product, item, GOLD)
	if price > 0:
		_money((buyer + Vector2(0, -81)).lerp(at + Vector2(0, -81), _ease()), price, GOLD)
	_text(first, Vector2(516, 59), 29)
	_text("Цена %d" % price, Vector2(at.x, 309), 25)
	_text("Осталось %d" % (wallet - roundi(price * _ease())), Vector2(buyer.x, 309), 25)
	if detail != "Монеты":
		var value := (6 + roundi(4 * _ease()) if _step != 1 else 3 + roundi(2 * _ease())) if _story == "care" else 7 + roundi(3 * _ease())
		_stat(detail, Vector2(509, 238), value, MINT if _story == "kitchen" else PINK)


## Функция `_settings_or_map`: часть поведения модуля; подробнее см. реализацию ниже.
func _settings_or_map() -> void:
	var scene := Array(_body)
	if scene.is_empty():
		return
	for i in mini(3, scene.size()):
		var at := Vector2(245 + 249 * i, 170)
		var hue: Color = [PLUM, MINT, PINK][i]
		var active := _progress >= float(i + 1) / (scene.size() + 1.0)
		draw_circle(at, 52, hue.lightened(0.3), true, -1, true)
		_eyes(at, 7)
		if active:
			_spark(at + Vector2(29, -30), 13, GOLD)
		var caption := str(scene[i])
		_text(caption, at + Vector2(0, 90), 19 if caption.length() > 18 else 23, INK, 235)
		if i > 0:
			_arrow(at - Vector2(195, 0), at - Vector2(56, 0), hue.darkened(0.31))
