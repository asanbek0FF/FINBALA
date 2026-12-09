extends Node
## Модуль: Управление мимикой и морфами лица персонажа Finni.

## Константа `CLOSURE`: часть поведения модуля; подробнее см. реализацию ниже.
const CLOSURE := {
	&"blink_left": Vector2(1, 0), &"blink_right": Vector2(0, 1), &"blink_both": Vector2.ONE,
	&"wink_left": Vector2(1, 0), &"wink_right": Vector2(0, 1),
	&"squint_left": Vector2(.44, 0), &"squint_right": Vector2(0, .44),
	&"sleepy": Vector2(.66, .66), &"eyes_wide": Vector2(-.24, -.24),
}
## Константа `EXPRESSION_LIDS`: часть поведения модуля; подробнее см. реализацию ниже.
const EXPRESSION_LIDS := {
	&"angry": Vector2(.40, .40), &"sad": Vector2(.21, .21), &"confused": Vector2(.32, -.10),
	&"surprised": Vector2(-.20, -.20), &"scared": Vector2(-.18, -.18), &"excited": Vector2(-.14, -.14),
	&"laugh": Vector2(.55, .55), &"cheek_raise": Vector2(.11, .11),
}
## Константа `JAW`: часть поведения модуля; подробнее см. реализацию ниже.
const JAW: Array[StringName] = [&"mouth_open", &"mouth_closed", &"laugh", &"surprised", &"scared", &"excited",
	&"viseme_A", &"viseme_E", &"viseme_I", &"viseme_O", &"viseme_U", &"viseme_MBP", &"viseme_FV", &"viseme_L", &"viseme_REST"]

## Состояние `mesh`: часть поведения модуля; подробнее см. реализацию ниже.
var mesh: MeshInstance3D
## Состояние `indices`: часть поведения модуля; подробнее см. реализацию ниже.
var indices: Dictionary = {}
## Состояние `requested`: часть поведения модуля; подробнее см. реализацию ниже.
var requested: Dictionary = {}
## Состояние `mixed`: часть поведения модуля; подробнее см. реализацию ниже.
var mixed: Dictionary = {}
## Состояние `mouth`: часть поведения модуля; подробнее см. реализацию ниже.
var mouth := 0.0
## Состояние `left_closed`: часть поведения модуля; подробнее см. реализацию ниже.
var left_closed := 0.0
## Состояние `right_closed`: часть поведения модуля; подробнее см. реализацию ниже.
var right_closed := 0.0


## Функция `configure`: часть поведения модуля; подробнее см. реализацию ниже.
func configure(face_mesh: MeshInstance3D) -> void:
	mesh = face_mesh
	for i in mesh.get_blend_shape_count():
		indices[mesh.mesh.get_blend_shape_name(i)] = i


## Функция `set_expression`: часть поведения модуля; подробнее см. реализацию ниже.
func set_expression(name: StringName, amount: float) -> bool:
	if not indices.has(name):
		return false
	requested[name] = clampf(amount, 0.0, 1.0)
	return true


## Функция `clear_imported_pose`: часть поведения модуля; подробнее см. реализацию ниже.
func clear_imported_pose() -> void:
	for i in mesh.get_blend_shape_count():
		mesh.set_blend_shape_value(i, 0.0)


## Функция `compose`: часть поведения модуля; подробнее см. реализацию ниже.
func compose(delta: float, emotion: Dictionary, blink_amount: Vector2, speech: Dictionary) -> void:
	var weights: Dictionary = {}
	var k := 1.0 - exp(-delta * 13.0)
	for shape in indices:
		var v := mesh.get_blend_shape_value(indices[shape])
		if emotion.has(shape) or requested.has(shape) or mixed.has(shape):
			var target := float(requested.get(shape, emotion.get(shape, 0.0)))
			var filtered := lerpf(float(mixed.get(shape, 0.0)), target, k)
			if filtered > .001:
				mixed[shape] = filtered
			else:
				mixed.erase(shape)
			v = maxf(v, filtered)
		if v > .0001:
			weights[shape] = v

	# One closure budget per eye. Preserve the mouth part of expression morphs.
	var expression_lids := Vector2.ZERO
	for shape in EXPRESSION_LIDS:
		expression_lids += EXPRESSION_LIDS[shape] * float(weights.get(shape, 0.0))
	var lid_pose := Vector2.ZERO
	for shape in CLOSURE:
		var contribution: Vector2 = CLOSURE[shape]
		lid_pose += contribution * float(weights.get(shape, 0.0))
	var current := expression_lids + lid_pose
	var target := Vector2(lerpf(current.x, 1.0, blink_amount.x), lerpf(current.y, 1.0, blink_amount.y))
	for i in 2:
		var shape: StringName = &"blink_left" if i == 0 else &"blink_right"
		weights[shape] = clampf(float(weights.get(shape, 0.0)) + target[i] - current[i], 0.0, 1.0)
		if current[i] > 1.0:
			var excess := current[i] - 1.0
			weights[shape] = maxf(0.0, float(weights[shape]) - excess)
	left_closed = clampf(target.x, 0.0, 1.0)
	right_closed = clampf(target.y, 0.0, 1.0)

	if not speech.is_empty() or mouth > .001:
		for shape in JAW:
			if not weights.has(shape):
				continue
			if shape in [&"laugh", &"surprised", &"scared", &"excited"]:
				weights[shape] *= .24
			else:
				weights.erase(shape)
		for shape in speech:
			weights[shape] = speech[shape]
		if mouth > .001:
			for shape in speech:
				weights[shape] *= 1.0 - mouth
			weights[&"mouth_open"] = mouth
	var dilation := float(weights.get(&"pupil_dilate", 0.0)) - float(weights.get(&"pupil_contract", 0.0))
	weights[&"pupil_dilate"] = maxf(0, dilation)
	weights[&"pupil_contract"] = maxf(0, -dilation)
	for shape in indices:
		mesh.set_blend_shape_value(indices[shape], clampf(float(weights.get(shape, 0)), 0.0, 1.0))


## Функция `reset`: часть поведения модуля; подробнее см. реализацию ниже.
func reset() -> void:
	requested.clear()
	mixed.clear()
	mouth = 0.0
	clear_imported_pose()
