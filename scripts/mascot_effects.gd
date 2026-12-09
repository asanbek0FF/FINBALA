extends Control
## Модуль: Визуальные и звуковые эффекты для реакций талисмана.

## Константа `HEART`: часть поведения модуля; подробнее см. реализацию ниже.
const HEART := preload("res://assets/effects/heart.png")
## Константа `DIAMOND`: часть поведения модуля; подробнее см. реализацию ниже.
const DIAMOND := preload("res://assets/effects/diamond.png")
## Константа `STAR`: часть поведения модуля; подробнее см. реализацию ниже.
const STAR := preload("res://assets/effects/star.png")
## Константа `RING`: часть поведения модуля; подробнее см. реализацию ниже.
const RING := preload("res://assets/effects/ring.png")

## Константа `JADE`: часть поведения модуля; подробнее см. реализацию ниже.
const JADE := Color("#278b45")
## Константа `MINT`: часть поведения модуля; подробнее см. реализацию ниже.
const MINT := Color("#83d653")
## Константа `AMBER`: часть поведения модуля; подробнее см. реализацию ниже.
const AMBER := Color("#efac39")
## Константа `ROSE`: часть поведения модуля; подробнее см. реализацию ниже.
const ROSE := Color("#e57697")
## Константа `PERIWINKLE`: часть поведения модуля; подробнее см. реализацию ниже.
const PERIWINKLE := Color("#847cf2")
## Константа `BLUE`: часть поведения модуля; подробнее см. реализацию ниже.
const BLUE := Color("#55aee0")
## Константа `GLINT`: часть поведения модуля; подробнее см. реализацию ниже.
const GLINT := Color("#fff2ab")

## Константа `PALETTES`: часть поведения модуля; подробнее см. реализацию ниже.
const PALETTES := {
	"correct": [JADE, MINT, AMBER],
	"reward": [AMBER, JADE, AMBER],
	"hello": [ROSE, AMBER, ROSE],
	"wrong": [PERIWINKLE, MINT, PERIWINKLE],
	"save": [JADE, MINT, JADE],
	"buy": [JADE, AMBER, MINT],
	"level": [AMBER, JADE, ROSE],
	"care": [ROSE, JADE, ROSE],
	"first_try": [JADE, MINT, AMBER, BLUE],
	"correct_retry": [MINT, JADE, ROSE],
	"near_miss": [PERIWINKLE, ROSE, BLUE],
	"achievement": [AMBER, ROSE, MINT, BLUE, PERIWINKLE],
	"finish": [ROSE, AMBER, BLUE, MINT, PERIWINKLE],
	"eat": [AMBER, ROSE, GLINT],
	"sleep": [PERIWINKLE, BLUE, GLINT],
	"wake": [AMBER, MINT, GLINT],
	"dress": [PERIWINKLE, GLINT, MINT, ROSE],
	"recover": [ROSE, MINT, BLUE],
}

## Константа `TEXTURES`: часть поведения модуля; подробнее см. реализацию ниже.
const TEXTURES := {
	"correct": [STAR, DIAMOND, STAR],
	"reward": [DIAMOND, STAR, STAR],
	"hello": [HEART, DIAMOND, HEART],
	"wrong": [DIAMOND, DIAMOND, DIAMOND],
	"save": [DIAMOND, DIAMOND, STAR],
	"buy": [STAR, DIAMOND, STAR],
	"level": [STAR, DIAMOND, STAR],
	"care": [HEART, DIAMOND, HEART],
	"first_try": [STAR, DIAMOND, STAR, DIAMOND],
	"correct_retry": [STAR, HEART, DIAMOND],
	"near_miss": [HEART, DIAMOND],
	"achievement": [STAR, DIAMOND, STAR, DIAMOND, HEART],
	"finish": [STAR, DIAMOND, STAR, HEART, DIAMOND],
	"eat": [DIAMOND, HEART, DIAMOND],
	"sleep": [STAR, DIAMOND, STAR],
	"wake": [STAR, DIAMOND, STAR],
	"dress": [DIAMOND, STAR, DIAMOND],
	"recover": [HEART, STAR, DIAMOND],
}

## Состояние `_reduced_motion`: часть поведения модуля; подробнее см. реализацию ниже.
var _reduced_motion := false
## Состояние `_origin`: часть поведения модуля; подробнее см. реализацию ниже.
var _origin := Vector2.ZERO
## Состояние `_elapsed`: часть поведения модуля; подробнее см. реализацию ниже.
var _elapsed := 0.0
## Состояние `_duration`: часть поведения модуля; подробнее см. реализацию ниже.
var _duration := 0.0
## Состояние `_color`: часть поведения модуля; подробнее см. реализацию ниже.
var _color := JADE
## Состояние `_kind`: часть поведения модуля; подробнее см. реализацию ниже.
var _kind := "correct"
## Состояние `_particles`: часть поведения модуля; подробнее см. реализацию ниже.
var _particles: Array[Particle] = []


## Вложенный тип `Particle`: часть поведения модуля; подробнее см. реализацию ниже.
class Particle:
	var texture: Texture2D
	var color: Color
	var direction: Vector2
	var spread: float
	var size: float
	var rotation: float
	var delay: float


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(not _particles.is_empty())


## Функция `set_reduced_motion`: часть поведения модуля; подробнее см. реализацию ниже.
func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if enabled:
		clear()


## Функция `clear`: часть поведения модуля; подробнее см. реализацию ниже.
func clear() -> void:
	_particles.clear()
	set_process(false)
	queue_redraw()


## Функция `burst`: часть поведения модуля; подробнее см. реализацию ниже.
func burst(kind: String, origin: Vector2) -> void:
	if _reduced_motion:
		return
	if not PALETTES.has(kind):
		return
	_particles.clear()
	_kind = kind
	_origin = origin
	_elapsed = 0.0
	_duration = 0.82

	var tones: Array = PALETTES[kind]
	var textures: Array = TEXTURES[kind]
	_color = tones[0]
	var count := 13
	var distance := 118.0
	match kind:
		"achievement", "finish", "level", "reward":
			count = 39 if kind == "finish" else 29
			distance = 233.0 if kind == "finish" else 194.0
			_duration = 1.68
		"first_try":
			count = 23
			distance = 172.0
			_duration = 1.28
		"wrong", "near_miss":
			count = 6
			distance = 57.0
			_duration = 0.88
		"hello", "care":
			count = 11
			distance = 105.0
			_duration = 1.14
		"sleep":
			count = 11
			distance = 154.0
			_duration = 3.0
		"eat", "dress", "wake", "recover":
			count = 16
			distance = 122.0
			_duration = 1.28

	for index in count:
		var part := Particle.new()
		var angle := TAU * index / count + randf_range(-0.19, 0.19)
		part.direction = Vector2(cos(angle), sin(angle) * 0.54 - 0.37)
		if kind == "sleep":
			part.direction = Vector2(randf_range(0.05, 0.72), randf_range(-1.0, -0.46))
		part.spread = distance * randf_range(0.64, 1.15)
		part.size = randf_range(16.0, 32.0)
		part.rotation = randf_range(-0.8, 0.8)
		part.delay = randf_range(0.0, 1.65 if kind == "sleep" else 0.34)
		part.texture = textures[index % textures.size()]
		part.color = tones[index % tones.size()]
		_particles.append(part)

	set_process(true)
	queue_redraw()


## Функция `_process`: часть поведения модуля; подробнее см. реализацию ниже.
func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= _duration:
		clear()
		return
	queue_redraw()


## Функция `_draw`: часть поведения модуля; подробнее см. реализацию ниже.
func _draw() -> void:
	if _particles.is_empty():
		return
	var progress := _elapsed / _duration
	var ease_out := 1.0 - pow(1.0 - progress, 3.0)
	var major := _kind in ["achievement", "finish", "level"]
	if _kind != "sleep":
		var ring_width := lerpf(34.0, 260.0 if major else 172.0, ease_out)
		var ring_alpha := 0.38 * sin(PI * progress) * (1.0 - progress)
		draw_texture_rect(RING, Rect2(_origin - Vector2.ONE * ring_width / 2.0, Vector2.ONE * ring_width),
			false, Color(_color, ring_alpha))
		if major:
			for index in range(10):
				var direction := Vector2.RIGHT.rotated(index * TAU / 10.0 + 0.22)
				var ray_start := _origin + direction * (36.0 + 90.0 * ease_out)
				var ray_end := ray_start + direction * lerpf(48.0, 18.0, ease_out)
				draw_line(ray_start, ray_end, Color(GLINT, ring_alpha * 1.8), 5.0, true)

	for part in _particles:
		var t := clampf((_elapsed - part.delay) / (_duration - part.delay), 0.0, 1.0)
		if t <= 0.0:
			continue
		var travel := 1.0 - pow(1.0 - t, 2.5)
		var gravity := 75.0 if major else 21.0
		var position_2d := _origin + part.direction * part.spread * travel + Vector2.DOWN * (gravity * t * t)
		var alpha := smoothstep(0.0, 0.20, t) * (1.0 - smoothstep(0.48, 1.0, t))
		var extent := Vector2.ONE * part.size * lerpf(0.65, 1.18, sin(PI * t))
		draw_set_transform(position_2d, part.rotation * travel)
		draw_texture_rect(part.texture, Rect2(-extent / 2.0, extent), false, Color(part.color, alpha))
	draw_set_transform(Vector2.ZERO)
