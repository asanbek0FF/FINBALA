extends Node
## Модуль: Процедурные движения, компенсирующие базовую анимацию персонажа.

## Перечисление `Quality`: часть поведения модуля; подробнее см. реализацию ниже.
enum Quality { LOW, MEDIUM, HIGH }

## Состояние `enabled`: часть поведения модуля; подробнее см. реализацию ниже.
var enabled := true
## Состояние `quality`: часть поведения модуля; подробнее см. реализацию ниже.
var quality: Quality = Quality.HIGH
## Состояние `phase`: часть поведения модуля; подробнее см. реализацию ниже.
var phase := 0.0
## Состояние `breath`: часть поведения модуля; подробнее см. реализацию ниже.
var breath := 0.0
## Состояние `sway`: часть поведения модуля; подробнее см. реализацию ниже.
var sway := 0.0
## Состояние `micro`: часть поведения модуля; подробнее см. реализацию ниже.
var micro := Vector2.ZERO
## Состояние `blink_amount`: часть поведения модуля; подробнее см. реализацию ниже.
var blink_amount := Vector2.ZERO
## Состояние `crest`: часть поведения модуля; подробнее см. реализацию ниже.
var crest := 0.0
## Состояние `tail`: часть поведения модуля; подробнее см. реализацию ниже.
var tail := 0.0
## Состояние `wing`: часть поведения модуля; подробнее см. реализацию ниже.
var wing := Vector2.ZERO
## Состояние `_blink_elapsed`: часть поведения модуля; подробнее см. реализацию ниже.
var _blink_elapsed := 1.0
## Состояние `_blink_next`: часть поведения модуля; подробнее см. реализацию ниже.
var _blink_next := 2.3
## Состояние `_blink_side`: часть поведения модуля; подробнее см. реализацию ниже.
var _blink_side := Vector2.ONE
## Состояние `_blink_count`: часть поведения модуля; подробнее см. реализацию ниже.
var _blink_count := 1
## Состояние `_eye_tick`: часть поведения модуля; подробнее см. реализацию ниже.
var _eye_tick := 0.0
## Состояние `_eye_target`: часть поведения модуля; подробнее см. реализацию ниже.
var _eye_target := Vector2.ZERO
## Состояние `_head_previous`: часть поведения модуля; подробнее см. реализацию ниже.
var _head_previous := Vector2.ZERO
## Состояние `_head_velocity`: часть поведения модуля; подробнее см. реализацию ниже.
var _head_velocity := 0.0
## Состояние `_rng`: часть поведения модуля; подробнее см. реализацию ниже.
var _rng := RandomNumberGenerator.new()


## Функция `trigger_blink`: часть поведения модуля; подробнее см. реализацию ниже.
func trigger_blink(side: Vector2 = Vector2.ONE, count: int = 1) -> void:
	_blink_side = side
	_blink_count = clampi(count, 1, 2)
	_blink_elapsed = 0.0


## Функция `update_motion`: часть поведения модуля; подробнее см. реализацию ниже.
func update_motion(delta: float, tempo: float, interval: float, head: Vector2, speaking: bool) -> void:
	_blink_elapsed += delta
	if enabled:
		phase += delta * tempo
		_blink_next -= delta
		if _blink_next <= 0:
			trigger_blink(Vector2.ONE, 2 if _rng.randf() < .11 else 1)
			_blink_next = _rng.randf_range(.63, 1.42) * interval
	blink_amount = Vector2.ZERO
	for count in _blink_count:
		var t := _blink_elapsed - count * .22
		if t >= 0.0 and t < .19:
			var pulse := smoothstep(0.0, .052, t) * (1.0 - smoothstep(.074, .19, t))
			blink_amount += _blink_side * pulse
	var blend := 1.0 - exp(-delta * 8)
	breath = lerpf(breath, sin(phase * 1.87) if enabled else 0.0, blend)
	sway = lerpf(sway, sin(phase * 1.08) if enabled and quality != Quality.LOW else 0.0, blend)
	_eye_tick -= delta
	if _eye_tick <= 0.0 and enabled and quality != Quality.LOW:
		_eye_target = Vector2(_rng.randf_range(-.027, .027), _rng.randf_range(-.021, .021))
		_eye_tick = _rng.randf_range(.45, 1.45)
	micro = micro.lerp(_eye_target if enabled and quality != Quality.LOW else Vector2.ZERO, blend)
	var movement := head.x + head.y - _head_previous.x - _head_previous.y
	var goal := clampf(movement / maxf(delta, .001), -2.0, 2.0)
	_head_velocity = lerpf(_head_velocity, goal, blend)
	_head_previous = head
	var detail := enabled and quality == Quality.HIGH
	crest = lerpf(crest, sin(phase * 2.81) * .031 - _head_velocity * .13 if detail else 0.0, blend)
	tail = lerpf(tail, sin(phase * 1.3 - .7) * .06 + sway * .045 if detail else 0.0, blend)
	var speech_pulse := (.5 + .5 * sin(phase * 7.9)) * .15 if speaking else 0.0
	var flap := Vector2(sin(phase * 1.9) * .032 + speech_pulse,
		sin(phase * 1.7 + .6) * .041 + speech_pulse * (.5 + .5 * cos(phase * 2)))
	wing = wing.lerp(flap if enabled and (detail or speaking) else Vector2.ZERO, blend)


## Функция `reset`: часть поведения модуля; подробнее см. реализацию ниже.
func reset() -> void:
	phase = 0
	breath = 0
	sway = 0
	micro = Vector2.ZERO
	blink_amount = Vector2.ZERO
	crest = 0
	tail = 0
	wing = Vector2.ZERO
	_blink_elapsed = 1
	_blink_next = 2.3
	_head_previous = Vector2.ZERO
	_head_velocity = 0
