extends Node
## Модуль: Управление эмоциональными состояниями и соответствующими анимациями.

# Face weights, chest lean, head pitch and roll, wing lift, gaze, tempo and blink interval.
## Константа `PROFILES`: часть поведения модуля; подробнее см. реализацию ниже.
const PROFILES := {
	&"neutral": [{}, 0.0, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 1.0, 3.6],
	&"happy": [{&"smile": .84, &"cheek_raise": .34}, -.07, Vector2(-.10, .05), Vector2(.15, .20), Vector2(0, .07), 1.12, 3.1],
	&"excited": [{&"excited": .82, &"eyes_wide": .22}, -.14, Vector2(-.17, -.06), Vector2(.38, .41), Vector2(.03, .12), 1.4, 2.45],
	&"sad": [{&"sad": .94}, .17, Vector2(.27, -.11), Vector2(-.13, -.18), Vector2(-.16, -.42), .66, 4.4],
	&"angry": [{&"angry": .96}, .24, Vector2(.14, .07), Vector2(.38, .33), Vector2(.02, -.16), 1.09, 3.9],
	&"scared": [{&"scared": .93}, -.24, Vector2(.08, -.15), Vector2(.42, .47), Vector2(-.22, .03), 1.51, 2.1],
	&"surprised": [{&"surprised": .87}, -.16, Vector2(-.21, .04), Vector2(.46, .43), Vector2(.02, .14), 1.22, 3.0],
	&"confused": [{&"confused": .98}, .07, Vector2(.05, .24), Vector2(.21, .35), Vector2(.25, .11), .85, 3.1],
	&"thinking": [{&"squint_left": .66, &"smile_right": .28}, .09, Vector2(-.09, -.20), Vector2(.29, .04), Vector2(-.36, .33), .79, 4.2],
	&"sleepy": [{&"sleepy": .96}, .14, Vector2(.21, .18), Vector2(-.16, -.16), Vector2(-.02, -.3), .54, 2.7],
	&"proud": [{&"smile": .88, &"pupil_contract": .16}, -.20, Vector2(-.22, -.08), Vector2(.27, .25), Vector2(.15, .13), .88, 4.3],
	&"curious": [{&"eyes_wide": .71, &"pupil_dilate": .21}, .15, Vector2(.07, -.25), Vector2(.05, .20), Vector2(.28, .10), 1.1, 3.4],
	&"bored": [{&"sleepy": .58, &"sad": .22}, .08, Vector2(.14, -.21), Vector2(-.08, .04), Vector2(.4, -.14), .63, 4.9],
	&"embarrassed": [{&"smile_left": .49, &"squint_right": .47, &"cheek_raise": .39}, .13, Vector2(.21, .12), Vector2(.05, .13), Vector2(-.34, -.30), .91, 2.51],
}

## Состояние `current`: часть поведения модуля; подробнее см. реализацию ниже.
var current: StringName = &"neutral"
## Состояние `intensity`: часть поведения модуля; подробнее см. реализацию ниже.
var intensity := 0.0
## Состояние `face`: часть поведения модуля; подробнее см. реализацию ниже.
var face: Dictionary = {}
## Состояние `chest`: часть поведения модуля; подробнее см. реализацию ниже.
var chest := 0.0
## Состояние `head`: часть поведения модуля; подробнее см. реализацию ниже.
var head := Vector2.ZERO
## Состояние `wings`: часть поведения модуля; подробнее см. реализацию ниже.
var wings := Vector2.ZERO
## Состояние `gaze`: часть поведения модуля; подробнее см. реализацию ниже.
var gaze := Vector2.ZERO
## Состояние `tempo`: часть поведения модуля; подробнее см. реализацию ниже.
var tempo := 1.0
## Состояние `blink_interval`: часть поведения модуля; подробнее см. реализацию ниже.
var blink_interval := 3.6


## Функция `select`: часть поведения модуля; подробнее см. реализацию ниже.
func select(name: StringName, power: float) -> bool:
	var key := StringName(String(name).to_lower())
	if not PROFILES.has(key):
		return false
	current = key
	intensity = clampf(power, 0, 1)
	return true


## Функция `advance`: часть поведения модуля; подробнее см. реализацию ниже.
func advance(delta: float) -> void:
	var k := 1.0 - exp(-delta * 8.0)
	var profile: Array = PROFILES[current]
	var wanted: Dictionary = profile[0]
	for shape in face.keys():
		face[shape] = lerpf(float(face[shape]), float(wanted.get(shape, 0.0)) * intensity, k)
		if float(face[shape]) < .001 and not wanted.has(shape):
			face.erase(shape)
	for shape in wanted:
		if not face.has(shape):
			face[shape] = float(wanted[shape]) * intensity * k
	chest = lerpf(chest, float(profile[1]) * intensity, k)
	var head_target: Vector2 = profile[2]
	var wing_target: Vector2 = profile[3]
	var gaze_target: Vector2 = profile[4]
	head = head.lerp(head_target * intensity, k)
	wings = wings.lerp(wing_target * intensity, k)
	gaze = gaze.lerp(gaze_target * intensity, k)
	tempo = lerpf(tempo, lerpf(1.0, float(profile[5]), intensity), k)
	blink_interval = lerpf(blink_interval, lerpf(3.6, float(profile[6]), intensity), k)


## Функция `reset`: часть поведения модуля; подробнее см. реализацию ниже.
func reset() -> void:
	select(&"neutral", 0)
	advance(5.0)
