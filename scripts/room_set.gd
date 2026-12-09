extends Node3D
## Модуль: Функциональная 3D-сцена комнаты: камеры, мебель, освещение и интерактивные точки.

## Константа `BACK`: часть поведения модуля; подробнее см. реализацию ниже.
const BACK := -4.8
## Константа `FLOOR_SHADER`: часть поведения модуля; подробнее см. реализацию ниже.
const FLOOR_SHADER = preload("res://assets/art/room_floor.gdshader")
## Константа `ATMOSPHERE_SHADER`: часть поведения модуля; подробнее см. реализацию ниже.
const ATMOSPHERE_SHADER = preload("res://assets/art/room_atmosphere.gdshader")
## Константа `BEAM_SHADER`: часть поведения модуля; подробнее см. реализацию ниже.
const BEAM_SHADER = preload("res://assets/art/room_light_beam.gdshader")
## Константа `MAPLE`: часть поведения модуля; подробнее см. реализацию ниже.
const MAPLE := Color("#d8a575")
## Константа `CREAM`: часть поведения модуля; подробнее см. реализацию ниже.
const CREAM := Color("#f2e5ce")
## Константа `PALETTES`: часть поведения модуля; подробнее см. реализацию ниже.
const PALETTES := {
	"bedroom": [Color("#e5dac7"), Color("#cfaa89"), Color("#86ad99")],
	"wardrobe": [Color("#dcd2e8"), Color("#c9a58f"), Color("#b6a3c7")],
	"kitchen": [Color("#d5e4da"), Color("#ccb099"), Color("#83b3b1")],
	"care": [Color("#e9dad4"), Color("#d1aa8e"), Color("#bb9aa9")],
	"study": [Color("#d9dfca"), Color("#caa082"), Color("#9dad87")],
}
## Константа `WINDOWS`: часть поведения модуля; подробнее см. реализацию ниже.
const WINDOWS := {
	"bedroom": Rect2(-6.30, 2.72, 3.30, 2.37),
	"wardrobe": Rect2(-1.47, 3.07, 2.06, 2.08),
	"kitchen": Rect2(-2.08, 3.07, 3.66, 1.79),
	"care": Rect2(-1.00, 2.68, 1.99, 2.50),
	"study": Rect2(2.29, 3.78, 2.6, 1.77),
}
## Константа `PROP_REGIONS`: часть поведения модуля; подробнее см. реализацию ниже.
const PROP_REGIONS := {
	"bedroom": {
		"bed": AABB(Vector3(-6.25, 0.16, -4.47), Vector3(3.27, 1.52, 4.03)),
		"wardrobe": AABB(Vector3(3.45, 0.32, -3.05), Vector3(2.05, 1.07, 0.54)),
		"food": AABB(Vector3(5.46, 1.34, -3.72), Vector3(0.92, 0.68, 0.86)),
	},
	"wardrobe": {"wardrobe": AABB(Vector3(3.51, 0.32, -4.72), Vector3(3.98, 3.32, 2.06))},
	"kitchen": {"food": AABB(Vector3(3.91, 0.50, 0.83), Vector3(1.40, 1.14, 1.35))},
	"care": {"care": AABB(Vector3(5.22, 1.48, -3.98), Vector3(1.62, 1.17, 0.79))},
	"study": {"book": AABB(Vector3(3.47, 1.48, 1.17), Vector3(1.82, 0.19, 1.23))},
}
## Константа `ROOM_LIGHTS`: часть поведения модуля; подробнее см. реализацию ниже.
const ROOM_LIGHTS := {
	"bedroom": [Vector3(-2.65, 5.46, 2.32), Color("#ffdec0"), Color("#fff4e6")],
	"wardrobe": [Vector3(0.30, 5.37, 3.41), Color("#ffe0cb"), Color("#eae2ff")],
	"kitchen": [Vector3(0.20, 5.31, 3.77), Color("#fff0ce"), Color("#e9faed")],
	"care": [Vector3(0.70, 5.60, 3.20), Color("#ffe0d0"), Color("#ffedf3")],
	"study": [Vector3(2.05, 5.68, 2.82), Color("#ffe8bf"), Color("#f3f7dc")],
}

## Состояние `room_id`: часть поведения модуля; подробнее см. реализацию ниже.
var room_id := "bedroom"
## Состояние `motion`: часть поведения модуля; подробнее см. реализацию ниже.
var motion := true
## Состояние `_materials`: часть поведения модуля; подробнее см. реализацию ниже.
var _materials: Dictionary = {}
## Состояние `_beveled_meshes`: часть поведения модуля; подробнее см. реализацию ниже.
var _beveled_meshes: Dictionary = {}
## Состояние `_environment`: часть поведения модуля; подробнее см. реализацию ниже.
var _environment: Environment
## Состояние `_key`: часть поведения модуля; подробнее см. реализацию ниже.
var _key: SpotLight3D
## Состояние `_fill`: часть поведения модуля; подробнее см. реализацию ниже.
var _fill: SpotLight3D
## Состояние `_lamp`: часть поведения модуля; подробнее см. реализацию ниже.
var _lamp: SpotLight3D
## Состояние `_beam_mesh`: часть поведения модуля; подробнее см. реализацию ниже.
var _beam_mesh: CylinderMesh
## Состояние `_sky`: часть поведения модуля; подробнее см. реализацию ниже.
var _sky: StandardMaterial3D
## Состояние `_floor`: часть поведения модуля; подробнее см. реализацию ниже.
var _floor: ShaderMaterial
## Состояние `_night_marks`: часть поведения модуля; подробнее см. реализацию ниже.
var _night_marks: Node3D
## Состояние `_wardrobe_doors`: часть поведения модуля; подробнее см. реализацию ниже.
var _wardrobe_doors: Array[Node3D] = []
## Состояние `_care_lid`: часть поведения модуля; подробнее см. реализацию ниже.
var _care_lid: Node3D
## Состояние `_food_piece`: часть поведения модуля; подробнее см. реализацию ниже.
var _food_piece: MeshInstance3D
## Состояние `_steam`: часть поведения модуля; подробнее см. реализацию ниже.
var _steam: MeshInstance3D
## Состояние `_page_corner`: часть поведения модуля; подробнее см. реализацию ниже.
var _page_corner: MeshInstance3D
## Состояние `_night`: часть поведения модуля; подробнее см. реализацию ниже.
var _night := 0.0
## Состояние `_night_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var _night_tween: Tween
## Состояние `_prop_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var _prop_tween: Tween


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	var palette: Array = PALETTES[room_id]
	_build_shell(palette[0], palette[1], palette[2], WINDOWS[room_id])
	if room_id != "study":
		_rug(pet_stand() - Vector3.UP * 0.026, palette[2])
	match room_id:
		"bedroom": _bedroom()
		"wardrobe": _wardrobe()
		"kitchen": _kitchen()
		"care": _care_room()
		"study": _study_room()
	_build_lights()


## Функция `pet_stand`: часть поведения модуля; подробнее см. реализацию ниже.
func pet_stand() -> Vector3:
	if room_id == "study":
		return Vector3(4.56, 0.39, 0.21)
	return Vector3(0.10 if room_id == "bedroom" else 2.72, 0.052, 0.86)


## Функция `prop_region`: часть поведения модуля; подробнее см. реализацию ниже.
func prop_region(id: String) -> AABB:
	return PROP_REGIONS[room_id].get(id, AABB())


## Функция `set_motion`: часть поведения модуля; подробнее см. реализацию ниже.
func set_motion(enabled: bool) -> void:
	motion = enabled
	if is_instance_valid(_steam):
		(_steam.material_override as ShaderMaterial).set_shader_parameter("animate", enabled)
	if not enabled and _prop_tween and _prop_tween.is_running():
		_prop_tween.kill()
		_set_prop_progress(0.0, false)


## Функция `play_action`: часть поведения модуля; подробнее см. реализацию ниже.
func play_action(kind: String, animate: bool) -> void:
	var supported := kind in ["dress", "prepare", "eat", "inspect", "recover", "study", "start"]
	if not supported or room_id == "bedroom":
		return
	if _prop_tween and _prop_tween.is_running():
		_prop_tween.kill()
	var feed := kind == "eat"
	if not animate:
		_set_prop_progress(0.42, false)
		return
	_prop_tween = create_tween()
	_prop_tween.tween_method(_set_prop_progress.bind(feed), 0.0, 1.0, 1.85)
	_prop_tween.tween_callback(_set_prop_progress.bind(0.0, false))


## Функция `_set_prop_progress`: часть поведения модуля; подробнее см. реализацию ниже.
func _set_prop_progress(progress: float, feed: bool) -> void:
	var open := smoothstep(0.0, 0.24, progress) * (1.0 - smoothstep(0.67, 1.0, progress))
	for index in _wardrobe_doors.size():
		_wardrobe_doors[index].rotation.y = open * (-1.09 if index == 0 else 1.09)
	if is_instance_valid(_care_lid):
		_care_lid.rotation.x = -open * 1.0
	if is_instance_valid(_page_corner):
		_page_corner.rotation.x = -sin(progress * PI) * 0.18
	if is_instance_valid(_steam):
		(_steam.material_override as ShaderMaterial).set_shader_parameter("strength", 0.27 + open * 0.59)
	if is_instance_valid(_food_piece):
		_food_piece.visible = feed and progress > 0.13 and progress < 0.65
		if _food_piece.visible:
			var travel := smoothstep(0.15, 0.60, progress)
			_food_piece.position = Vector3(4.57, 1.14, 1.56).lerp(Vector3(2.75, 2.22, 1.53), travel)
			_food_piece.position.y += sin(travel * PI) * 0.4
			_food_piece.scale = Vector3.ONE * (1.0 - smoothstep(0.53, 0.65, progress) * 0.70)


## Функция `set_night`: часть поведения модуля; подробнее см. реализацию ниже.
func set_night(asleep: bool, animate: bool) -> void:
	if _night_tween and _night_tween.is_running():
		_night_tween.kill()
	var target := 1.0 if asleep else 0.0
	if animate and not is_equal_approx(_night, target):
		_night_tween = create_tween()
		_night_tween.tween_method(_apply_light, _night, target, 0.68).set_trans(Tween.TRANS_SINE)
	else:
		_apply_light(target)


## Функция `_build_shell`: часть поведения модуля; подробнее см. реализацию ниже.
func _build_shell(wall: Color, floor: Color, accent: Color, opening: Rect2) -> void:
	for area in [
		Rect2(-12, 0, opening.position.x + 12, 9),
		Rect2(opening.end.x, 0, 24 - (opening.end.x + 12), 9),
		Rect2(opening.position.x, 0, opening.size.x, opening.position.y),
		Rect2(opening.position.x, opening.end.y, opening.size.x, 9 - opening.end.y),
	]:
		var center: Vector2 = area.get_center()
		_block(Vector3(center.x, center.y, BACK - 0.12), Vector3(area.size.x, area.size.y, 0.24), wall, 0.0, false)
	_block(Vector3(8.22, 4.5, 2.3), Vector3(0.24, 9, 14.5), wall.darkened(0.045), 0.0, false)
	_block(Vector3(-9.4, 4.5, 2.3), Vector3(0.24, 9, 14.5), wall.darkened(0.02), 0.0, false)
	var lower := wall.lerp(accent.lightened(0.55), 0.68)
	_block(Vector3(-0.58, 0.99, BACK + 0.012), Vector3(17.36, 1.98, 0.042), lower, 0.0, false)
	_block(Vector3(8.082, 0.99, 2.30), Vector3(0.041, 1.98, 14.5), lower.darkened(0.045), 0.0, false)
	_block(Vector3(-9.258, 0.99, 2.30), Vector3(0.038, 1.98, 14.5), lower.darkened(0.02), 0.0, false)
	_wall_band(wall, lower, accent)
	_block(Vector3(-0.58, 0.105, BACK + 0.08), Vector3(17.36, 0.21, 0.16), CREAM, 0.035)
	_block(Vector3(8.04, 0.105, 2.3), Vector3(0.13, 0.21, 14.5), CREAM, 0.035)
	_block(Vector3(-9.20, 0.105, 2.3), Vector3(0.13, 0.21, 14.5), CREAM, 0.035)
	var slab := _block(Vector3(0, -0.11, 4), Vector3(24, 0.22, 20), floor, 0.0, false)
	_floor = ShaderMaterial.new()
	_floor.shader = FLOOR_SHADER
	_floor.set_shader_parameter("wood_color", floor)
	slab.material_override = _floor
	_window(opening)


## Функция `_wall_band`: часть поведения модуля; подробнее см. реализацию ниже.
func _wall_band(wall: Color, lower: Color, accent: Color) -> void:
	var trim := wall.lerp(lower, 0.52)
	_block(Vector3(-0.58, 1.98, BACK + 0.046), Vector3(17.36, 0.044, 0.056), trim, 0.015, false)
	var ink := lower.lerp(accent, 0.41)
	for column in range(-5, 6):
		var x := column * 1.52
		_diamond(Vector3(x, 1.78, BACK + 0.043), 0.137, ink)
		for side in [-1.0, 1.0]:
			_diamond(Vector3(x + side * 0.20, 1.78, BACK + 0.043), 0.062, ink)


## Функция `_diamond`: часть поведения модуля; подробнее см. реализацию ниже.
func _diamond(at: Vector3, width: float, color: Color) -> void:
	var detail := _block(at, Vector3(width, width, 0.022), color, 0.008, false)
	detail.rotation.z = PI * 0.25


## Функция `_window`: часть поведения модуля; подробнее см. реализацию ниже.
func _window(opening: Rect2) -> void:
	var center := opening.get_center()
	var pane := _block(Vector3(center.x, center.y, BACK - 0.50),
		Vector3(opening.size.x + 1.0, opening.size.y + 1.0, 0.07), Color("#b7dfe8"), 0.0, false)
	_sky = StandardMaterial3D.new()
	_sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pane.material_override = _sky
	var horizon := opening.position.y
	var mountain := _block(Vector3(center.x - 0.45, horizon - 0.05, BACK - 0.39), Vector3(2.55, 2.55, 0.07), Color("#a7c7ce"), 0.03, false)
	mountain.rotation.z = PI * 0.25
	var distant := _ball(Vector3(center.x - 1.50, horizon - 0.10, BACK - 0.35), Vector3(2.6, 1.56, 0.12), Color("#9cbdac"), false)
	distant.rotation.z = 0.19
	var foothill := _ball(Vector3(center.x + 1.22, horizon - 0.02, BACK - 0.33), Vector3(4.4, 1.50, 0.16), Color("#aed0b9"), false)
	foothill.rotation.z = -0.18
	_ball(Vector3(center.x - 0.82, center.y + 0.59, BACK - 0.33), Vector3(1.02, 0.23, 0.12), Color("#eff7f2"), false)
	_ball(Vector3(center.x - 0.95, center.y + 0.68, BACK - 0.34), Vector3(0.44, 0.26, 0.11), Color("#eff7f2"), false)
	var frame_z := BACK + 0.05
	for x in [opening.position.x, center.x, opening.end.x]:
		_block(Vector3(x, center.y, frame_z), Vector3(0.13, opening.size.y + 0.18, 0.20), CREAM, 0.04)
	for y in [opening.position.y, opening.end.y]:
		_block(Vector3(center.x, y, frame_z), Vector3(opening.size.x + 0.20, 0.13, 0.20), CREAM, 0.04)
	_block(Vector3(center.x, opening.position.y - 0.10, frame_z + 0.14),
		Vector3(opening.size.x + 0.31, 0.14, 0.48), MAPLE, 0.055)
	if room_id == "bedroom":
		_night_marks = Node3D.new()
		add_child(_night_marks)
		var moon := _ball(Vector3(center.x + 0.73, center.y + 0.49, BACK - 0.26),
			Vector3(0.39, 0.39, 0.10), Color("#e0e8ff"), false)
		moon.reparent(_night_marks)
		for offset in [Vector2(-0.93, 0.54), Vector2(0.14, 0.77), Vector2(1.12, 0.17), Vector2(-0.36, 0.26)]:
			var star := _block(Vector3(center.x + offset.x, center.y + offset.y, BACK - 0.20),
				Vector3(0.082, 0.082, 0.020), Color("#f1f1ff"), 0.005, false)
			star.rotation.z = PI * 0.25
			star.reparent(_night_marks)


## Функция `_bedroom`: часть поведения модуля; подробнее см. реализацию ниже.
func _bedroom() -> void:
	var x := -4.62
	var peach := Color("#eaa88e")
	var seam := Color("#f3c0a8")
	_block(Vector3(x, 0.48, -2.47), Vector3(3.18, 0.42, 4.06), MAPLE, 0.14)
	for foot_x in [x - 1.34, x + 1.34]:
		for foot_z in [-4.08, -0.85]:
			_block(Vector3(foot_x, 0.22, foot_z), Vector3(0.26, 0.44, 0.28), MAPLE.darkened(0.13), 0.055)
	_block(Vector3(x, 1.02, -4.41), Vector3(3.20, 1.87, 0.25), MAPLE, 0.12)
	_block(Vector3(x, 1.19, -4.26), Vector3(2.89, 1.28, 0.14), Color("#d2dbbd"), 0.065)
	_block(Vector3(x, 0.76, -2.49), Vector3(3.02, 0.37, 3.87), CREAM, 0.17)
	for i in 2:
		var pillow := _block(Vector3(x - 0.73 + i * 1.46, 1.08, -3.81), Vector3(1.24, 0.33, 0.88), Color("#fff8e9"), 0.15)
		pillow.rotation.y = -0.09 + i * 0.13
		pillow.rotation.x = -0.15
	_block(Vector3(x, 0.97, -1.92), Vector3(3.08, 0.30, 2.76), peach, 0.14)
	_block(Vector3(x, 1.105, -3.04), Vector3(2.96, 0.13, 0.44), seam, 0.061)
	_block(Vector3(x, 0.81, -0.61), Vector3(2.97, 0.32, 0.20), peach, 0.088)
	for line in [-1.21, 1.21]:
		_block(Vector3(x + line, 1.118, -1.69), Vector3(0.027, 0.012, 1.94), seam, 0.005, false)

	_block(Vector3(-2.32, 0.56, -3.49), Vector3(1.26, 0.96, 1.11), MAPLE, 0.12)
	_block(Vector3(-2.32, 0.64, -2.91), Vector3(1.05, 0.59, 0.11), Color("#edd6ad"), 0.051)
	_ball(Vector3(-2.32, 0.64, -2.83), Vector3(0.13, 0.13, 0.09), Color("#9e745e"))
	_lamp_model(Vector3(-2.32, 1.04, -3.54))

	_low_cabinet(Vector3(5.12, 0.0, -3.47), Color("#b0c8a7"))
	_books(Vector3(4.28, 1.36, -3.38))
	_fruit_bowl(Vector3(5.90, 1.36, -3.30))
	_wall_print(Vector2(5.12, 3.52), Color("#718f7c"))


## Функция `_wardrobe`: часть поведения модуля; подробнее см. реализацию ниже.
func _wardrobe() -> void:
	var x := 5.57
	var lilac := Color("#bfb0d1")
	_block(Vector3(x, 1.80, -4.48), Vector3(3.86, 3.32, 0.16), lilac.darkened(0.18), 0.072)
	for side in [-1.0, 1.0]:
		_block(Vector3(x + side * 1.88, 1.80, -3.65), Vector3(0.17, 3.35, 1.70), lilac, 0.068)
		var hinge := Node3D.new()
		hinge.position = Vector3(x + side * 1.83, 1.94, -2.81)
		add_child(hinge)
		_wardrobe_doors.append(hinge)
		_block(Vector3(x + side * 0.93, 1.94, -2.81), Vector3(1.80, 2.93, 0.14), Color("#e3d6ef"), 0.069).reparent(hinge)
		_ball(Vector3(x + side * 0.30, 1.89, -2.68), Vector3(0.19, 0.19, 0.13), Color("#b48373")).reparent(hinge)
	_block(Vector3(x, 0.61, -3.61), Vector3(3.62, 0.14, 1.61), lilac, 0.058)
	_rod(Vector3(x - 1.64, 2.96, -3.69), Vector3(x + 1.64, 2.96, -3.69), 0.04, MAPLE.lightened(0.10))
	_hanging_shirt(Vector3(x - 0.84, 2.27, -3.63), Color("#5ca9d9"))
	_hanging_shirt(Vector3(x + 0.78, 2.27, -3.60), Color("#ec9f8f"))
	_block(Vector3(x - 0.80, 0.76, -3.45), Vector3(1.04, 0.16, 0.71), Color("#f1cb91"), 0.06)
	_block(Vector3(x + 0.65, 0.77, -3.45), Vector3(0.96, 0.19, 0.68), Color("#bfd5bd"), 0.06)
	_block(Vector3(x, 0.42, -2.80), Vector3(3.58, 0.40, 0.16), lilac.darkened(0.035), 0.072)
	_block(Vector3(x, 0.50, -2.69), Vector3(0.43, 0.09, 0.12), CREAM, 0.044)
	_block(Vector3(x, 3.51, -3.68), Vector3(3.97, 0.16, 1.75), MAPLE, 0.071)
	_books(Vector3(x - 0.78, 3.60, -3.56))
	_wall_print(Vector2(5.85, 4.66), Color("#927fa4"))
	_cylinder(Vector3(6.47, 0.65, -0.17), 0.55, 0.42, 0.19, Color("#f2bf9d"))
	for step in 3:
		var angle := step * TAU / 3.0 + 0.4
		var leg := _block(Vector3(6.47 + sin(angle) * 0.29, 0.28, -0.17 + cos(angle) * 0.29), Vector3(0.13, 0.56, 0.13), MAPLE, 0.049)
		leg.rotation.x = -0.12 * cos(angle)
		leg.rotation.z = 0.12 * sin(angle)


## Функция `_hanging_shirt`: часть поведения модуля; подробнее см. реализацию ниже.
func _hanging_shirt(at: Vector3, color: Color) -> void:
	_rod(at + Vector3.UP * 0.28, at + Vector3.UP * 0.66, 0.032, MAPLE)
	_block(at, Vector3(0.74, 0.83, 0.14), color, 0.095)
	for side in [-1.0, 1.0]:
		var sleeve := _block(at + Vector3(side * 0.46, 0.16, 0), Vector3(0.36, 0.47, 0.12), color, 0.081)
		sleeve.rotation.z = side * 0.36
	_cylinder(at + Vector3(0, 0.35, 0.095), 0.12, 0.12, 0.043, color.lightened(0.25), 16).rotation.x = PI * 0.5


## Функция `_kitchen`: часть поведения модуля; подробнее см. реализацию ниже.
func _kitchen() -> void:
	var x := 4.66
	var teal := Color("#b5d3c8")
	for row in 4:
		for column in 10:
			var tile := Color("#dce9e6") if (column + row * 3) % 5 == 0 else Color("#f1f4e9")
			_block(Vector3(x - 2.43 + column * 0.54, 1.88 + row * 0.39, BACK + 0.07), Vector3(0.528, 0.378, 0.10), tile, 0.022, false)
			if row == 2 and column % 2 == 0:
				_diamond(Vector3(x - 2.43 + column * 0.54, 2.66, BACK + 0.13), 0.153, Color("#85a8a2"))
	_block(Vector3(x, 0.76, -3.68), Vector3(5.47, 1.39, 1.88), teal.darkened(0.10), 0.12)
	for door in 3:
		var center := x + (door - 1) * 1.74
		_block(Vector3(center, 0.79, -2.69), Vector3(1.67, 1.25, 0.16), teal, 0.079)
		_block(Vector3(center, 1.17, -2.57), Vector3(0.41, 0.09, 0.14), CREAM, 0.043)
	_block(Vector3(x, 1.49, -3.66), Vector3(5.68, 0.22, 1.99), MAPLE, 0.092)
	_block(Vector3(5.95, 1.605, -3.57), Vector3(1.38, 0.05, 0.97), Color("#6f918d"), 0.024)
	_block(Vector3(5.95, 1.63, -3.57), Vector3(1.20, 0.036, 0.79), Color("#adc8c8"), 0.017)
	var tap := Color("#789d9e")
	_rod(Vector3(5.95, 1.61, -4.13), Vector3(5.95, 2.19, -4.13), 0.065, tap)
	_rod(Vector3(5.95, 2.19, -4.13), Vector3(5.95, 2.20, -3.65), 0.067, tap)
	_ball(Vector3(5.95, 2.19, -3.65), Vector3(0.14, 0.17, 0.14), tap)
	_fruit_bowl(Vector3(3.74, 1.61, -3.38))
	_block(Vector3(5.52, 3.32, -4.44), Vector3(2.97, 0.15, 0.67), MAPLE, 0.061)
	for i in 3:
		_cylinder(Vector3(5.92 - i * 0.48, 3.53, -4.37), 0.17, 0.15, 0.28, [Color("#e4b28d"), Color("#a5c3bb"), CREAM][i])
	_cylinder(Vector3(4.57, 0.68, 1.53), 0.67, 0.54, 0.17, Color("#eeb786"))
	for side in [-1.0, 1.0]:
		_block(Vector3(4.57 + side * 0.39, 0.31, 1.57), Vector3(0.13, 0.61, 0.15), MAPLE, 0.045)
	_cylinder(Vector3(4.57, 0.92, 1.53), 0.43, 0.24, 0.31, Color("#7bbdb0"))
	_cylinder(Vector3(4.57, 1.08, 1.53), 0.385, 0.35, 0.042, Color("#efc781"))
	_food_piece = _ball(Vector3(4.57, 1.14, 1.56), Vector3(0.28, 0.20, 0.23), Color("#ecb25d"), false)
	_food_piece.hide()
	_steam = _steam_effect(Vector3(4.57, 1.61, 1.57), Vector2(0.82, 1.04), Color("#fff6e9"))
	(_steam.material_override as ShaderMaterial).set_shader_parameter("strength", 0.27)


## Функция `_care_room`: часть поведения модуля; подробнее см. реализацию ниже.
func _care_room() -> void:
	_low_cabinet(Vector3(5.52, 0, -3.66), Color("#d4b7c2"))
	for i in 3:
		_block(Vector3(4.70, 1.46 + i * 0.19, -3.65), Vector3(1.15, 0.18, 0.73), [Color("#b9d1be"), CREAM, Color("#d5c4e2")][i], 0.083)
	var x := 6.03
	var rose := Color("#f3b9b0")
	_block(Vector3(x, 1.60, -3.60), Vector3(1.50, 0.43, 0.64), rose, 0.096)
	_block(Vector3(x, 1.91, -3.90), Vector3(1.50, 0.44, 0.12), rose, 0.050)
	_block(Vector3(x, 1.91, -3.32), Vector3(1.50, 0.44, 0.12), rose, 0.050)
	for side in [-1.0, 1.0]:
		_block(Vector3(x + side * 0.69, 1.91, -3.60), Vector3(0.14, 0.44, 0.62), rose, 0.053)
		_cylinder(Vector3(x + side * 0.31, 1.98, -3.61), 0.18, 0.18, 0.31, CREAM if side < 0 else Color("#b9d1be"), 20)
	_care_lid = Node3D.new()
	_care_lid.position = Vector3(x, 2.15, -3.88)
	add_child(_care_lid)
	_block(Vector3(x, 2.17, -3.60), Vector3(1.53, 0.19, 0.68), rose.lightened(0.10), 0.08).reparent(_care_lid)
	_block(Vector3(x, 2.31, -3.60), Vector3(0.53, 0.13, 0.17), Color("#9d716d"), 0.056).reparent(_care_lid)
	_block(Vector3(x, 1.90, -3.266), Vector3(0.52, 0.15, 0.06), CREAM, 0.028)
	_block(Vector3(x, 1.90, -3.263), Vector3(0.15, 0.52, 0.06), CREAM, 0.028)
	_wall_print(Vector2(5.52, 3.80), Color("#a37c88"))


## Функция `_study_room`: часть поведения модуля; подробнее см. реализацию ниже.
func _study_room() -> void:
	var x := 4.56
	var upholstery := Color("#86a08b")
	_block(Vector3(x, 0.52, -0.31), Vector3(1.96, 0.25, 1.45), upholstery, 0.117)
	_block(Vector3(x, 1.35, -1.06), Vector3(2.02, 1.51, 0.22), upholstery, 0.104)
	for chair_x in [x - 0.69, x + 0.69]:
		for chair_z in [-0.85, 0.25]:
			_block(Vector3(chair_x, 0.23, chair_z), Vector3(0.20, 0.46, 0.20), MAPLE.darkened(0.16), 0.066)

	for desk_x in [x - 1.91, x + 1.91]:
		for desk_z in [0.96, 2.28]:
			_block(Vector3(desk_x, 0.65, desk_z), Vector3(0.25, 1.30, 0.26), MAPLE.darkened(0.08), 0.071)
	_block(Vector3(x, 1.02, 2.30), Vector3(4.23, 0.44, 0.20), Color("#be8967"), 0.088)
	_block(Vector3(x, 1.37, 1.62), Vector3(4.68, 0.24, 2.12), MAPLE, 0.106)
	var cover := _block(Vector3(x - 0.22, 1.505, 1.84), Vector3(1.81, 0.064, 1.13), Color("#79988c"), 0.028)
	cover.rotation.y = -0.09
	for side in [-1.0, 1.0]:
		var sheet := _block(Vector3(x - 0.22 + side * 0.42, 1.552, 1.84), Vector3(0.83, 0.058, 1.05), CREAM, 0.026)
		sheet.rotation.z = side * 0.035
		for line in 5:
			_block(sheet.position + Vector3(0, 0.030, -0.32 + line * 0.151),
				Vector3(0.59, 0.013, 0.015), Color("#b7bca3"), 0.004, false)
	_page_corner = _block(Vector3(x + 0.28, 1.591, 2.16), Vector3(0.65, 0.023, 0.32), Color("#fff6e6"), 0.011, false)
	_rod(Vector3(x + 0.43, 1.61, 2.12), Vector3(x + 0.98, 1.61, 1.70), 0.035, Color("#bd8058"))
	_cylinder(Vector3(x + 1.58, 1.64, 1.24), 0.20, 0.16, 0.30, Color("#b9a6c9"))
	for i in 3:
		_rod(Vector3(x + 1.49 + i * 0.076, 1.70, 1.25), Vector3(x + 1.43 + i * 0.135, 2.12 - i * 0.075, 1.24),
			0.029, [Color("#c98f83"), Color("#b6a26e"), Color("#6c9287")][i])
	_wall_print(Vector2(6.53, 4.85), Color("#7e9c83"))


## Функция `_low_cabinet`: часть поведения модуля; подробнее см. реализацию ниже.
func _low_cabinet(at: Vector3, color: Color) -> void:
	for x in [-1.37, 1.37]:
		for z in [-0.54, 0.54]:
			_block(at + Vector3(x, 0.16, z), Vector3(0.18, 0.32, 0.20), MAPLE.darkened(0.13), 0.044)
	_block(at + Vector3(0, 0.78, 0), Vector3(3.16, 1.15, 1.39), color.darkened(0.09), 0.106)
	for x in [-0.75, 0.75]:
		_block(at + Vector3(x, 0.78, 0.73), Vector3(1.43, 0.98, 0.15), color, 0.072)
		_ball(at + Vector3(x * 0.31, 0.78, 0.84), Vector3(0.16, 0.16, 0.11), CREAM)
	_block(at + Vector3(0, 1.30, 0), Vector3(3.28, 0.15, 1.51), MAPLE, 0.072)


## Функция `_books`: часть поведения модуля; подробнее см. реализацию ниже.
func _books(at: Vector3) -> void:
	var spines := [Color("#ad938f"), Color("#eab87f"), Color("#88aca0")]
	for i in 3:
		var height := 0.59 - i * 0.10
		var center := at + Vector3(i * 0.19, height * 0.5, 0)
		_block(center, Vector3(0.16, height, 0.41), spines[i], 0.026)
		_block(center + Vector3(0.0, 0.01, 0.212), Vector3(0.096, height - 0.07, 0.025), CREAM, 0.010)


## Функция `_fruit_bowl`: часть поведения модуля; подробнее см. реализацию ниже.
func _fruit_bowl(at: Vector3) -> void:
	var dish := Color("#eac388")
	_cylinder(at + Vector3(0, 0.13, 0), 0.44, 0.25, 0.26, dish)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.394
	rim.outer_radius = 0.46
	rim.rings = 32
	rim.ring_segments = 10
	_mesh(rim, at + Vector3(0, 0.257, 0), dish.lightened(0.08))
	_ball(at + Vector3(0.12, 0.41, 0.04), Vector3(0.35, 0.34, 0.35), Color("#db8169"))
	_ball(at + Vector3(-0.18, 0.38, -0.07), Vector3(0.34, 0.31, 0.33), Color("#efba5f"))
	_rod(at + Vector3(0.12, 0.55, 0.04), at + Vector3(0.14, 0.64, 0.05), 0.016, Color("#795c45"))
	var leaf := _ball(at + Vector3(0.21, 0.60, 0.04), Vector3(0.16, 0.043, 0.08), Color("#809960"))
	leaf.rotation.z = 0.38


## Функция `_wall_print`: часть поведения модуля; подробнее см. реализацию ниже.
func _wall_print(center: Vector2, color: Color) -> void:
	var at := Vector3(center.x, center.y, BACK + 0.09)
	_block(at, Vector3(2.17, 1.48, 0.14), MAPLE.darkened(0.10), 0.062)
	_block(at + Vector3(0, 0, 0.092), Vector3(2.02, 1.32, 0.054), CREAM, 0.025)
	var curl := Curve2D.new()
	curl.bake_interval = 0.031
	curl.add_point(Vector2(0.039, -0.45), Vector2.ZERO, Vector2(0.05, 0.17))
	curl.add_point(Vector2(0.39, -0.13), Vector2(-0.18, -0.02), Vector2(0.20, 0.025))
	curl.add_point(Vector2(0.76, 0.105), Vector2(0.029, -0.22), Vector2(0.0, 0.17))
	curl.add_point(Vector2(0.46, 0.38), Vector2(0.16, 0.01), Vector2(-0.16, 0.0))
	curl.add_point(Vector2(0.31, 0.18), Vector2(-0.02, 0.11), Vector2(0.0, -0.088))
	curl.add_point(Vector2(0.49, 0.13), Vector2(-0.066, -0.052), Vector2.ZERO)
	var points := curl.get_baked_points()
	var motif := SurfaceTool.new()
	motif.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		var strip := PackedVector2Array()
		var mirror := Vector2(side, 1.0)
		for i in points.size():
			var tangent := ((points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) * mirror).normalized()
			var edge := Vector2(-tangent.y, tangent.x) * 0.043
			strip.append(points[i] * mirror + edge)
			strip.append(points[i] * mirror - edge)
		for i in points.size() - 1:
			var index := i * 2
			for vertex in [index, index + 2, index + 1, index + 1, index + 2, index + 3]:
				motif.set_normal(Vector3.BACK)
				motif.add_vertex(Vector3(strip[vertex].x, strip[vertex].y, 0))
	_mesh(motif.commit(), at + Vector3(0, 0, 0.129), color, false)
	_diamond(at + Vector3(0, 0.19, 0.134), 0.24, Color("#b8825e"))
	for side in [-1.0, 1.0]:
		_diamond(at + Vector3(side * 0.78, -0.28, 0.134), 0.11, color)


## Функция `_lamp_model`: часть поведения модуля; подробнее см. реализацию ниже.
func _lamp_model(at: Vector3) -> void:
	_cylinder(at + Vector3(0, 0.045, 0), 0.25, 0.28, 0.09, MAPLE)
	_rod(at + Vector3(0, 0.07, -0.15), at + Vector3(0, 0.82, -0.15), 0.044, Color("#ad8261"))
	_lamp_shade(at + Vector3(0, 0.70, 0), 0.27, 0.43, 0.47, Color("#ffdd9c"))
	var color := Color("#ffdfb6")
	var bulb := _ball(at + Vector3(0, 0.46, 0.03), Vector3(0.18, 0.14, 0.17), color, false)
	_lamp = _fixture_light("BedsideLamp", bulb, at + Vector3(-1.48, -0.24, 0.74), color, 58.0, 6.1, 1.05)
	_lamp.spot_attenuation = 2.0


## Функция `_rug`: часть поведения модуля; подробнее см. реализацию ниже.
func _rug(at: Vector3, color: Color) -> void:
	var rug := _cylinder(at, 0.5, 0.497, 0.052, color, 64)
	rug.scale = Vector3(6.55, 1.0, 4.60)
	var stitch := TorusMesh.new()
	stitch.inner_radius = 0.456
	stitch.outer_radius = 0.462
	stitch.rings = 64
	stitch.ring_segments = 6
	var border := _mesh(stitch, at + Vector3(0, 0.028, 0), color.lightened(0.35), false)
	border.scale = Vector3(6.55, 0.68, 4.60)


## Функция `_build_lights`: часть поведения модуля; подробнее см. реализацию ниже.
func _build_lights() -> void:
	var world_light := WorldEnvironment.new()
	_environment = Environment.new()
	_environment.background_mode = Environment.BG_COLOR
	_environment.background_color = Color("#c8beb7")
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_sky_contribution = 0.0
	world_light.environment = _environment
	add_child(world_light)

	var lighting: Array = ROOM_LIGHTS[room_id]
	var source: Vector3 = lighting[0]
	var warm: Color = lighting[1]
	var cool: Color = lighting[2]
	var fill_source := Vector3(3.10, 4.28, 3.80) if room_id == "bedroom" else Vector3(6.24, 4.75, 3.25)
	var key_diffuser := _hanging_lamp(source, warm, 0.69)
	var fill_diffuser := _hanging_lamp(fill_source, cool, 0.48)
	_key = _fixture_light("CeilingKey", key_diffuser, pet_stand() + Vector3(0.05, 1.85, -0.70),
		warm, 59.0, 15.5, 2.0)
	_key.shadow_enabled = true
	_key.shadow_bias = 0.07
	_key.shadow_normal_bias = 0.52
	_key.shadow_opacity = 0.46
	_fill = _fixture_light("CeilingFill", fill_diffuser, fill_source + Vector3(-1.45, -4.25, -2.25),
		cool, 62.0, 12.5, 1.55)
	_apply_light(0.0)


## Функция `_hanging_lamp`: часть поведения модуля; подробнее см. реализацию ниже.
func _hanging_lamp(at: Vector3, color: Color, width: float) -> MeshInstance3D:
	_rod(at + Vector3.UP * 0.38, at + Vector3.UP * 2.9, 0.029, Color("#806257"))
	_lamp_shade(at + Vector3.UP * 0.25, width * 0.53, width, 0.43, Color("#c79a7c"))
	return _cylinder(at + Vector3.UP * 0.05, width * 0.88, width * 0.88, 0.075, color)


## Функция `_lamp_shade`: часть поведения модуля; подробнее см. реализацию ниже.
func _lamp_shade(at: Vector3, top: float, bottom: float, height: float, color: Color) -> void:
	var shade := CylinderMesh.new()
	shade.top_radius = top
	shade.bottom_radius = bottom
	shade.height = height
	shade.cap_bottom = false
	shade.radial_segments = 24
	shade.rings = 0
	_mesh(shade, at, color, false)


## Функция `_fixture_light`: часть поведения модуля; подробнее см. реализацию ниже.
func _fixture_light(fixture_name: String, bulb: MeshInstance3D, target: Vector3, color: Color,
		angle: float, reach: float, beam_length: float) -> SpotLight3D:
	var light := SpotLight3D.new()
	light.name = fixture_name
	light.position = bulb.position
	light.basis = Basis.looking_at(bulb.position.direction_to(target))
	light.light_color = color
	light.light_specular = 0.32
	light.spot_range = reach
	light.spot_angle = angle
	light.spot_attenuation = 1.65
	light.spot_angle_attenuation = 1.20
	add_child(light)

	var diffuser := StandardMaterial3D.new()
	diffuser.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bulb.material_override = diffuser
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bulb.reparent(light)
	bulb.name = "Diffuser"

	if _beam_mesh == null:
		_beam_mesh = CylinderMesh.new()
		_beam_mesh.height = 1.0
		_beam_mesh.top_radius = 0.0
		_beam_mesh.bottom_radius = 1.0
		_beam_mesh.cap_top = false
		_beam_mesh.cap_bottom = false
		_beam_mesh.radial_segments = 12
		_beam_mesh.rings = 0
	var beam := MeshInstance3D.new()
	beam.name = "Beam"
	beam.mesh = _beam_mesh
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Rotate the cone so its apex is at the diffuser and its axis is the light's local -Z.
	var radius := tan(deg_to_rad(angle)) * beam_length
	beam.rotation.x = PI * 0.5
	beam.scale = Vector3(radius, beam_length, radius)
	beam.position = Vector3.FORWARD * (beam_length * 0.5)
	var material := ShaderMaterial.new()
	material.shader = BEAM_SHADER
	material.set_shader_parameter("tint", color)
	beam.material_override = material
	light.add_child(beam)
	return light


## Функция `_fixture_energy`: часть поведения модуля; подробнее см. реализацию ниже.
func _fixture_energy(light: SpotLight3D, energy: float, beam_strength: float) -> void:
	light.light_energy = energy
	var bulb := light.get_node("Diffuser") as MeshInstance3D
	(bulb.material_override as StandardMaterial3D).albedo_color = \
		Color("#918277").lerp(light.light_color.lightened(0.30), clampf(energy * 0.82, 0.0, 1.0))
	var beam := light.get_node("Beam") as MeshInstance3D
	beam.visible = beam_strength > 0.005
	(beam.material_override as ShaderMaterial).set_shader_parameter("strength", beam_strength)


## Функция `_apply_light`: часть поведения модуля; подробнее см. реализацию ниже.
func _apply_light(night: float) -> void:
	_night = night
	_environment.ambient_light_color = Color("#fff7eb").lerp(Color("#e6e9ff"), night)
	_environment.ambient_light_energy = lerpf(0.74, 0.49, night)
	_environment.background_color = Color("#c8beb7").lerp(Color("#7d788b"), night)
	_fixture_energy(_key, lerpf(2.20, 0.24, night), lerpf(0.046, 0.0, night))
	_fixture_energy(_fill, lerpf(1.55, 0.22, night), lerpf(0.029, 0.0, night))
	_sky.albedo_color = Color("#a8c9df").lerp(Color("#5d668b"), night)
	if is_instance_valid(_night_marks) and _night_marks.is_inside_tree():
		_night_marks.visible = night > 0.57
	if is_instance_valid(_lamp):
		_fixture_energy(_lamp, lerpf(0.65, 2.25, night), lerpf(0.025, 0.060, night))


## Функция `_steam_effect`: часть поведения модуля; подробнее см. реализацию ниже.
func _steam_effect(at: Vector3, dimensions: Vector2, color: Color) -> MeshInstance3D:
	var plane := QuadMesh.new()
	plane.size = dimensions
	var effect := _mesh(plane, at, color, false)
	var material := ShaderMaterial.new()
	material.shader = ATMOSPHERE_SHADER
	material.set_shader_parameter("tint", color)
	material.set_shader_parameter("animate", motion)
	effect.material_override = material
	return effect


## Функция `_mesh`: часть поведения модуля; подробнее см. реализацию ниже.
func _mesh(geometry: Mesh, at: Vector3, color: Color, shadows := true) -> MeshInstance3D:
	if not _materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.85
		material.metallic_specular = 0.20
		_materials[color] = material
	var node := MeshInstance3D.new()
	node.mesh = geometry
	node.material_override = _materials[color]
	node.position = at
	if not shadows:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## Функция `_block`: часть поведения модуля; подробнее см. реализацию ниже.
func _block(at: Vector3, dimensions: Vector3, color: Color, radius := 0.0, shadows := true) -> MeshInstance3D:
	var bevel := minf(radius, minf(dimensions.x, minf(dimensions.y, dimensions.z)) * 0.48)
	var key := Vector4(dimensions.x, dimensions.y, dimensions.z, bevel)
	if not _beveled_meshes.has(key):
		if bevel > 0.0:
			_beveled_meshes[key] = _round_box(dimensions, bevel)
		else:
			var box := BoxMesh.new()
			box.size = dimensions
			_beveled_meshes[key] = box
	return _mesh(_beveled_meshes[key], at, color, shadows)


## Функция `_ball`: часть поведения модуля; подробнее см. реализацию ниже.
func _ball(at: Vector3, dimensions: Vector3, color: Color, shadows := true) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = 0.50
	sphere.height = 1.0
	sphere.radial_segments = 24
	sphere.rings = 12
	var node := _mesh(sphere, at, color, shadows)
	node.scale = dimensions
	return node


## Функция `_cylinder`: часть поведения модуля; подробнее см. реализацию ниже.
func _cylinder(at: Vector3, top: float, bottom: float, height: float, color: Color, segments := 28) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = top
	cylinder.bottom_radius = bottom
	cylinder.height = height
	cylinder.radial_segments = segments
	cylinder.rings = 0
	return _mesh(cylinder, at, color)


## Функция `_rod`: часть поведения модуля; подробнее см. реализацию ниже.
func _rod(from: Vector3, to: Vector3, radius: float, color: Color) -> void:
	var direction := to - from
	var rod := _cylinder((from + to) * 0.5, radius, radius, direction.length(), color, 14)
	rod.quaternion = Quaternion(Vector3.UP, direction.normalized())


## Функция `_round_box`: часть поведения модуля; подробнее см. реализацию ниже.
func _round_box(dimensions: Vector3, radius: float) -> ArrayMesh:
	# Sample the six faces of a box and round their edges around an inset core.
	var half := dimensions * 0.5
	var core := half - Vector3.ONE * radius
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var first := 0
	for normal: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]:
		var horizontal := Vector3.FORWARD if absf(normal.x) > 0.5 else Vector3.RIGHT
		var vertical := normal.cross(horizontal)
		var columns := _bevel_steps((half * horizontal).length(), radius)
		var rows := _bevel_steps((half * vertical).length(), radius)
		for y in rows:
			for x in columns:
				var raw := half * normal + horizontal * x + vertical * y
				var inside := raw.clamp(-core, core)
				var outward := (raw - inside).normalized()
				surface.set_normal(outward)
				surface.add_vertex(inside + outward * radius)
		var stride := columns.size()
		for row in rows.size() - 1:
			for column in stride - 1:
				var index := first + row * stride + column
				for vertex in [index, index + stride, index + 1, index + 1, index + stride, index + stride + 1]:
					surface.add_index(vertex)
		first += rows.size() * stride
	return surface.commit()


## Функция `_bevel_steps`: часть поведения модуля; подробнее см. реализацию ниже.
func _bevel_steps(half: float, radius: float) -> PackedFloat32Array:
	return PackedFloat32Array([
		-half, -half + radius * 0.35, -half + radius * 0.68, -half + radius,
		half - radius, half - radius * 0.68, half - radius * 0.35, half,
	])
