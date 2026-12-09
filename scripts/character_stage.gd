extends TextureRect
## Модуль: Сцена с персонажем: 3D-модель, ракурсы камеры и анимационные состояния.

## Сигнал `pet_moved`: часть поведения модуля; подробнее см. реализацию ниже.
signal pet_moved(bounds: Rect2)
## Сигнал `bed_settled`: часть поведения модуля; подробнее см. реализацию ниже.
signal bed_settled
## Сигнал `projection_changed`: часть поведения модуля; подробнее см. реализацию ниже.
signal projection_changed

## Константа `MODEL`: часть поведения модуля; подробнее см. реализацию ниже.
const MODEL = preload("res://assets/character/tsunoda.glb")
## Константа `POSE_SHADER`: часть поведения модуля; подробнее см. реализацию ниже.
const POSE_SHADER = preload("res://assets/character/tsunoda_pose.gdshader")
## Константа `PLATFORM_SHADER`: часть поведения модуля; подробнее см. реализацию ниже.
const PLATFORM_SHADER = preload("res://assets/character/tsunoda_platform.gdshader")
## Константа `RoomSet`: часть поведения модуля; подробнее см. реализацию ниже.
const RoomSet = preload("res://scripts/room_set.gd")
## Константа `ROOM_SHOTS`: часть поведения модуля; подробнее см. реализацию ниже.
const ROOM_SHOTS := {
	"bedroom": [Vector3(0.65, 6.10, 16.90), Vector3(-0.07, 2.52, -0.74), 33.0],
	"wardrobe": [Vector3(6.70, 5.45, 16.15), Vector3(0.70, 2.49, -0.55), 32.0],
	"kitchen": [Vector3(-1.70, 4.72, 16.05), Vector3(0.74, 2.40, -0.44), 33.0],
	"care": [Vector3(5.50, 6.32, 15.98), Vector3(0.85, 2.43, -0.67), 34.0],
	"study": [Vector3(1.85, 5.04, 16.45), Vector3(0.15, 2.52, -0.78), 33.2],
}
## Константа `BED_SHOT`: часть поведения модуля; подробнее см. реализацию ниже.
const BED_SHOT := [Vector3(-1.84, 4.69, 12.57), Vector3(-3.41, 1.91, -1.24), 30.0]
## Константа `DETAIL_SHOTS`: часть поведения модуля; подробнее см. реализацию ниже.
const DETAIL_SHOTS := {
	"wardrobe": [Vector3(6.85, 5.09, 14.97), Vector3(0.99, 2.49, -0.47), 32.0],
	"kitchen": [Vector3(-0.79, 4.22, 14.90), Vector3(0.96, 2.34, -0.45), 32.5],
	"care": [Vector3(6.25, 5.57, 14.82), Vector3(1.34, 2.40, -0.67), 32.8],
	"study": [Vector3(2.68, 4.85, 15.78), Vector3(0.47, 2.54, -0.36), 32.6],
}
## Константа `BED_EDGE`: часть поведения модуля; подробнее см. реализацию ниже.
const BED_EDGE := Vector3(-4.61, 0, 0.46)
## Константа `BED_SPOT`: часть поведения модуля; подробнее см. реализацию ниже.
const BED_SPOT := Vector3(-4.61, 1.07, -0.73)
## Константа `BED_TILT`: часть поведения модуля; подробнее см. реализацию ниже.
const BED_TILT := Vector3(-1.38, 0.0, 0.0)
## Константа `BED_SCALE`: часть поведения модуля; подробнее см. реализацию ниже.
const BED_SCALE := Vector3.ONE * 0.76
## Константа `TIE_KNOT`: часть поведения модуля; подробнее см. реализацию ниже.
const TIE_KNOT := Vector3(0.045, 1.89, 0.83)
## Константа `TIE_TIP`: часть поведения модуля; подробнее см. реализацию ниже.
const TIE_TIP := Vector3(0.045, 1.24, 0.86)
## Константа `TIE_TIP_AT_DESK`: часть поведения модуля; подробнее см. реализацию ниже.
const TIE_TIP_AT_DESK := Vector3(0.045, 1.45, 0.86)
## Константа `STUDY_GESTURES`: часть поведения модуля; подробнее см. реализацию ниже.
const STUDY_GESTURES := ["ears", "look_around", "curiosity", "little_wave", "wink"]
## Константа `GESTURES`: часть поведения модуля; подробнее см. реализацию ниже.
const GESTURES := {
	"ears": 1.05, "look_around": 2.62, "stretch": 2.26, "sway": 2.8,
	"curiosity": 2.05, "little_wave": 1.9, "drowsy": 2.5, "wink": 1.28,
	"toe_bounce": 1.67, "small_bow": 2.05,
}
## Константа `REACTIONS`: часть поведения модуля; подробнее см. реализацию ниже.
const REACTIONS := {
	"correct": 1.25, "wrong": 1.65, "reward": 1.62, "hello": 1.8,
	"start": 1.15, "think": 2.75, "reassure": 2.05, "tired": 2.64,
	"delight": 1.94, "surprise": 1.03, "listen": 2.5,
	"first_try": 1.76, "correct_retry": 1.65, "wrong_first": 1.83, "wrong_second": 2.15,
	"level": 2.45, "achievement": 2.82, "eat": 2.25, "sleep": 2.20,
	"wake": 1.86, "dress": 1.75, "recover": 1.78, "spin": 1.72, "flip": 1.84,
}

## Вложенный тип `Pose`: часть поведения модуля; подробнее см. реализацию ниже.
class Pose:
	var offset := Vector3.ZERO
	var lean := Vector3.ZERO
	var face := Vector3.ZERO
	var stretch := Vector3.ZERO
	var arms := Vector2.ZERO
	var arm_raise := Vector2.ZERO
	var reach := Vector2.ZERO
	var ears := Vector2.ZERO
	var eye_open := 1.0
	var wink := 0.0
	var smile := 0.0
	var blush := 0.0
	var mouth_shape := 0.0
	var mouth_open := 0.0
	var bounce := 0.0
	var ripple := 0.0
	var turn := Vector3.ZERO

	## Функция `reset`: обработка отдельного шага логики модуля.
	func reset() -> void:
		offset = Vector3.ZERO
		lean = Vector3.ZERO
		face = Vector3.ZERO
		stretch = Vector3.ZERO
		arms = Vector2.ZERO
		arm_raise = Vector2.ZERO
		reach = Vector2.ZERO
		ears = Vector2.ZERO
		eye_open = 1.0
		wink = 0.0
		smile = 0.0
		blush = 0.0
		mouth_shape = 0.0
		mouth_open = 0.0
		bounce = 0.0
		ripple = 0.0
		turn = Vector3.ZERO

## Состояние `outline_tint`: часть поведения модуля; подробнее см. реализацию ниже.
var outline_tint := Color("#392b39")
## Состояние `platform_tint`: часть поведения модуля; подробнее см. реализацию ниже.
var platform_tint := Color("#64b29c")
## Состояние `_reduced_motion`: часть поведения модуля; подробнее см. реализацию ниже.
var _reduced_motion := false
## Состояние `_outfit`: часть поведения модуля; подробнее см. реализацию ниже.
var _outfit := ""
## Состояние `_resting_mood`: часть поведения модуля; подробнее см. реализацию ниже.
var _resting_mood := "calm"
## Состояние `_pending_outfit`: часть поведения модуля; подробнее см. реализацию ниже.
var _pending_outfit := ""
## Состояние `_changing_outfit`: часть поведения модуля; подробнее см. реализацию ниже.
var _changing_outfit := false
## Состояние `_world`: часть поведения модуля; подробнее см. реализацию ниже.
var _world: SubViewport
## Состояние `_camera`: часть поведения модуля; подробнее см. реализацию ниже.
var _camera: Camera3D
## Состояние `_reference_height`: часть поведения модуля; подробнее см. реализацию ниже.
var _reference_height := 900.0
## Состояние `_portrait`: часть поведения модуля; подробнее см. реализацию ниже.
var _portrait := false
## Состояние `_shot_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var _shot_tween: Tween
## Состояние `_camera_center`: часть поведения модуля; подробнее см. реализацию ниже.
var _camera_center := Vector3.ZERO
## Состояние `_camera_fov`: часть поведения модуля; подробнее см. реализацию ниже.
var _camera_fov := 33.0
## Состояние `_light_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var _light_tween: Tween
## Состояние `_room_light`: часть поведения модуля; подробнее см. реализацию ниже.
var _room_light := 0.0
## Состояние `_room`: часть поведения модуля; подробнее см. реализацию ниже.
var _room: Node3D
## Состояние `_room_id`: часть поведения модуля; подробнее см. реализацию ниже.
var _room_id := "bedroom"
## Состояние `_asleep`: часть поведения модуля; подробнее см. реализацию ниже.
var _asleep := false
## Состояние `_actor`: часть поведения модуля; подробнее см. реализацию ниже.
var _actor: Node3D
## Состояние `_move_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var _move_tween: Tween
## Состояние `_shadow`: часть поведения модуля; подробнее см. реализацию ниже.
var _shadow: MeshInstance3D
## Состояние `_turn`: часть поведения модуля; подробнее см. реализацию ниже.
var _turn := 0.0
## Состояние `_stride_phase`: часть поведения модуля; подробнее см. реализацию ниже.
var _stride_phase := 0.0
## Состояние `_stride_strength`: часть поведения модуля; подробнее см. реализацию ниже.
var _stride_strength := 0.0
## Состояние `_bed_transition`: часть поведения модуля; подробнее см. реализацию ниже.
var _bed_transition := false
## Состояние `_return_spot`: часть поведения модуля; подробнее см. реализацию ниже.
var _return_spot := Vector3(0.10, 0.052, 0.86)
## Состояние `_puppet`: часть поведения модуля; подробнее см. реализацию ниже.
var _puppet: Node3D
## Состояние `_platform_material`: часть поведения модуля; подробнее см. реализацию ниже.
var _platform_material: ShaderMaterial
## Состояние `_pose_materials`: часть поведения модуля; подробнее см. реализацию ниже.
var _pose_materials: Array[ShaderMaterial] = []
## Состояние `_target`: часть поведения модуля; подробнее см. реализацию ниже.
var _target := Pose.new()
## Состояние `_displayed`: часть поведения модуля; подробнее см. реализацию ниже.
var _displayed := Pose.new()
## Состояние `_time`: часть поведения модуля; подробнее см. реализацию ниже.
var _time := 0.0
## Состояние `_action`: часть поведения модуля; подробнее см. реализацию ниже.
var _action := ""
## Состояние `_action_started`: часть поведения модуля; подробнее см. реализацию ниже.
var _action_started := 0.0
## Состояние `_action_duration`: часть поведения модуля; подробнее см. реализацию ниже.
var _action_duration := 0.0
## Состояние `_action_side`: часть поведения модуля; подробнее см. реализацию ниже.
var _action_side := 1.0
## Состояние `_action_is_reaction`: часть поведения модуля; подробнее см. реализацию ниже.
var _action_is_reaction := false
## Состояние `_gesture_bag`: часть поведения модуля; подробнее см. реализацию ниже.
var _gesture_bag: Array = []
## Состояние `_last_gesture`: часть поведения модуля; подробнее см. реализацию ниже.
var _last_gesture := ""
## Состояние `_next_gesture`: часть поведения модуля; подробнее см. реализацию ниже.
var _next_gesture := 1.9
## Состояние `_look`: часть поведения модуля; подробнее см. реализацию ниже.
var _look := Vector2.ZERO
## Состояние `_next_blink`: часть поведения модуля; подробнее см. реализацию ниже.
var _next_blink := 1.05
## Состояние `_blink_time`: часть поведения модуля; подробнее см. реализацию ниже.
var _blink_time := -1.0
## Состояние `_speech_started`: часть поведения модуля; подробнее см. реализацию ниже.
var _speech_started := 0.0
## Состояние `_speech_duration`: часть поведения модуля; подробнее см. реализацию ниже.
var _speech_duration := 0.0


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	_world = SubViewport.new()
	_world.name = "RoomWorld"
	_world.own_world_3d = true
	_world.gui_disable_input = true
	_world.msaa_3d = Viewport.MSAA_2X if OS.has_feature("web") else Viewport.MSAA_4X
	_world.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(_world)
	texture = _world.get_texture()

	_actor = Node3D.new()
	_actor.name = "PetStand"
	_world.add_child(_actor)

	_puppet = Node3D.new()
	_puppet.name = "Tsunoda"
	_actor.add_child(_puppet)
	_puppet.add_child(MODEL.instantiate())
	_install_pose_materials()

	_camera = Camera3D.new()
	_world.add_child(_camera)
	_camera.current = true

	_build_platform()
	_build_room()
	_set_camera(_room_shot())
	_place_actor(false)
	set_outfit(_outfit)
	_enter_room()
	_next_gesture = randf_range(1.75, 3.1)
	_next_blink = randf_range(0.8, 2.0)


## Функция `set_room`: часть поведения модуля; подробнее см. реализацию ниже.
func set_room(id: String, asleep: bool) -> void:
	var room_changed := _room_id != id
	var sleep_changed := _asleep != asleep
	_room_id = id
	_asleep = asleep
	if not is_instance_valid(_world):
		return
	if room_changed:
		_build_room()
		_gesture_bag.clear()
	if room_changed or sleep_changed:
		_turn = 0.0
		if room_changed:
			_enter_room()
		else:
			_move_camera(_room_shot(), 0.80 if _asleep else 1.0)
		_place_actor(not room_changed and not _reduced_motion)


## Функция `turn`: часть поведения модуля; подробнее см. реализацию ниже.
func turn(radians: float) -> void:
	_turn = wrapf(_turn + radians, -PI, PI)


## Функция `is_approaching_bed`: часть поведения модуля; подробнее см. реализацию ниже.
func is_approaching_bed() -> bool:
	return _asleep and _bed_transition


## Функция `fit_screen`: часть поведения модуля; подробнее см. реализацию ниже.
func fit_screen(bounds: Rect2, reference_height: float, raster_size: Vector2i, mobile: bool) -> void:
	position = bounds.position
	size = bounds.size
	_reference_height = maxf(1.0, reference_height)
	if OS.has_feature("web"):
		# Budget the 3D framebuffer separately so text stays at canvas resolution.
		var budget := 2_350_000.0 if mobile else 4_500_000.0
		var pixel_count := maxf(1.0, float(raster_size.x) * raster_size.y)
		var density := minf(1.0, sqrt(budget / pixel_count))
		_world.size = Vector2i((Vector2(raster_size) * density).round()).max(Vector2i(2, 2))
	else:
		_world.size = Vector2i(size.round()).max(Vector2i(2, 2))
	_update_camera_projection()


## Функция `set_portrait`: часть поведения модуля; подробнее см. реализацию ниже.
func set_portrait(enabled: bool) -> void:
	if _portrait == enabled:
		return
	_portrait = enabled
	if is_instance_valid(_camera):
		_move_camera(_room_shot(), 0.42)


## Функция `_room_shot`: часть поведения модуля; подробнее см. реализацию ниже.
func _room_shot(detail := false) -> Array:
	var shot: Array = BED_SHOT if _asleep and _room_id == "bedroom" else ROOM_SHOTS[_room_id]
	if detail and DETAIL_SHOTS.has(_room_id):
		shot = DETAIL_SHOTS[_room_id]
	if _portrait:
		var center := Vector3(0.0, 2.45, -0.20)
		match _room_id:
			"bedroom":
				center.x = -3.75 if _asleep else -0.30
			"study":
				center.x = 4.25
				center.y = 2.73
			_:
				center.x = 3.48
		if detail and _room_id in ["wardrobe", "care"]:
			center.x += 0.66
		var origin: Vector3 = shot[0]
		var target: Vector3 = shot[1]
		return [origin + (center - target) * 0.87, center, float(shot[2]) + 3.5]
	return shot


## Функция `_enter_room`: часть поведения модуля; подробнее см. реализацию ниже.
func _enter_room() -> void:
	var shot := _room_shot()
	if _reduced_motion:
		_set_camera(shot)
		return
	var origin: Vector3 = shot[0]
	_set_camera([origin + Vector3(0.25, 0.15, 0.75), shot[1], float(shot[2]) + 1.7])
	_move_camera(shot, 0.72)


## Функция `_move_camera`: часть поведения модуля; подробнее см. реализацию ниже.
func _move_camera(shot: Array, duration: float, return_after := -1.0) -> void:
	if _shot_tween and _shot_tween.is_running():
		_shot_tween.kill()
	if _reduced_motion:
		_set_camera(_room_shot())
		return
	var before := [_camera.position, _camera_center, _camera_fov]
	_shot_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_shot_tween.tween_method(_between_shots.bind(before, shot), 0.0, 1.0, duration)
	if return_after > 0.0:
		_shot_tween.tween_interval(return_after)
		_shot_tween.tween_callback(_return_camera)


## Функция `_return_camera`: часть поведения модуля; подробнее см. реализацию ниже.
func _return_camera() -> void:
	_shot_tween = null
	_move_camera(_room_shot(), 0.75)


## Функция `_between_shots`: часть поведения модуля; подробнее см. реализацию ниже.
func _between_shots(weight: float, start: Array, finish: Array) -> void:
	var origin: Vector3 = start[0]
	var center: Vector3 = start[1]
	_set_camera([origin.lerp(finish[0], weight), center.lerp(finish[1], weight),
		lerpf(start[2], finish[2], weight)])


## Функция `_set_camera`: часть поведения модуля; подробнее см. реализацию ниже.
func _set_camera(shot: Array) -> void:
	_camera.position = shot[0]
	_camera_center = shot[1]
	_camera_fov = shot[2]
	_camera.look_at(_camera_center)
	_update_camera_projection()


## Функция `_update_camera_projection`: часть поведения модуля; подробнее см. реализацию ниже.
func _update_camera_projection() -> void:
	if not is_instance_valid(_camera) or size.y < 2.0:
		return
	var half_fov := deg_to_rad(_camera_fov * 0.5)
	var height_scale := maxf(1.0, size.y) / _reference_height
	if _portrait:
		height_scale = minf(height_scale, 1.85)
	_camera.fov = rad_to_deg(2.0 * atan(tan(half_fov) * height_scale))
	pet_moved.emit(pet_bounds())
	projection_changed.emit()


## Функция `prop_bounds`: часть поведения модуля; подробнее см. реализацию ниже.
func prop_bounds(id: String) -> Rect2:
	if not is_instance_valid(_room):
		return Rect2()
	var region: AABB = _room.prop_region(id)
	if not region.has_volume():
		return Rect2()
	var first := position + _camera.unproject_position(region.position) * _viewport_scale()
	var projected := Rect2(first, Vector2.ZERO)
	for corner in range(1, 8):
		projected = projected.expand(position + _camera.unproject_position(region.get_endpoint(corner)) * _viewport_scale())
	return projected


## Функция `show_prop`: часть поведения модуля; подробнее см. реализацию ниже.
func show_prop() -> void:
	var kind: String = {"wardrobe": "dress", "kitchen": "prepare", "care": "inspect", "study": "study"}.get(_room_id, "")
	if kind.is_empty() or not is_instance_valid(_room):
		return
	_room.play_action(kind, not _reduced_motion)
	_move_camera(_room_shot(true), 0.56, 0.95)


## Функция `pet_bounds`: часть поведения модуля; подробнее см. реализацию ниже.
func pet_bounds() -> Rect2:
	var viewport_scale := _viewport_scale()
	var feet := _camera.unproject_position(_actor.position) * viewport_scale
	var head := _camera.unproject_position(_actor.position + Vector3.UP * (4.55 * _actor.scale.y)) * viewport_scale
	var height := maxf(105.0, feet.y - head.y)
	var width := height * 0.90
	return Rect2(position + Vector2(head.x - width * 0.5, head.y - 8), Vector2(width, height + 19))


## Функция `tie_bounds`: часть поведения модуля; подробнее см. реализацию ниже.
func tie_bounds() -> Rect2:
	if not is_instance_valid(_puppet) or _asleep or _bed_transition:
		return Rect2()
	var knot := _puppet.to_global(TIE_KNOT)
	var tip := _puppet.to_global(TIE_TIP_AT_DESK if _room_id == "study" else TIE_TIP)
	var facing := _puppet.global_basis.z.normalized().dot((_camera.global_position - knot).normalized())
	if facing < 0.32:
		return Rect2()
	var viewport_scale := _viewport_scale()
	var top := position + _camera.unproject_position(knot) * viewport_scale
	var bottom := position + _camera.unproject_position(tip) * viewport_scale
	var height := maxf(36.0, bottom.distance_to(top) * 1.23)
	var width := height * 0.84 * lerpf(0.58, 1.0, facing)
	return Rect2(Vector2(top.x - width * 0.5, top.y), Vector2(width, height))


## Функция `walk_to_floor`: часть поведения модуля; подробнее см. реализацию ниже.
func walk_to_floor(point: Vector2) -> void:
	if _room_id != "bedroom" or _asleep or _bed_transition:
		return
	var viewport_point := (point - position) / _viewport_scale()
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(
		_camera.project_ray_origin(viewport_point), _camera.project_ray_normal(viewport_point))
	if hit is Vector3 and hit.z > -0.12:
		var goal := Vector3(clampf(hit.x, -4.65, 4.85), 0.0, clampf(hit.z, 0.50, 3.05))
		_walk_to(goal, _face_front)


## Функция `_viewport_scale`: часть поведения модуля; подробнее см. реализацию ниже.
func _viewport_scale() -> Vector2:
	return Vector2(
		maxf(1.0, size.x) / maxi(1, _world.size.x),
		maxf(1.0, size.y) / maxi(1, _world.size.y)
	)


## Функция `_build_room`: часть поведения модуля; подробнее см. реализацию ниже.
func _build_room() -> void:
	if is_instance_valid(_room):
		_world.remove_child(_room)
		_room.queue_free()
	_room = RoomSet.new()
	_room.room_id = _room_id
	_room.motion = not _reduced_motion
	_world.add_child(_room)


## Функция `_place_actor`: часть поведения модуля; подробнее см. реализацию ниже.
func _place_actor(animate: bool) -> void:
	var stand: Vector3 = _room.pet_stand()
	if animate and _room_id == "bedroom":
		_bed_transition = true
		if _asleep:
			_return_spot = _actor.position
			_walk_to(BED_EDGE, _climb_into_bed)
		else:
			_lighting(true)
			_move_bed_pose(BED_EDGE, Vector3.ZERO, Vector3.ONE, _walk_back_from_bed)
		return
	_cancel_move()
	_bed_transition = false
	_actor.position = BED_SPOT if _asleep else stand
	_actor.rotation = BED_TILT if _asleep else Vector3.ZERO
	_actor.scale = BED_SCALE if _asleep else (Vector3.ONE * 0.88 if _room_id == "study" else Vector3.ONE)
	_shadow.visible = not _asleep and _room_id != "study"
	_lighting(false)
	_update_pet_position()


## Функция `_lighting`: часть поведения модуля; подробнее см. реализацию ниже.
func _lighting(animate: bool) -> void:
	_room.set_night(_asleep, animate and not _reduced_motion)
	if _light_tween and _light_tween.is_running():
		_light_tween.kill()
	var target := 1.0 if _asleep else 0.0
	if animate and not _reduced_motion:
		_light_tween = create_tween().set_trans(Tween.TRANS_SINE)
		_light_tween.tween_method(_shade_character, _room_light, target, 0.68)
	else:
		_shade_character(target)


## Функция `_shade_character`: часть поведения модуля; подробнее см. реализацию ниже.
func _shade_character(value: float) -> void:
	_room_light = value
	var tint := Color("#fffaf3").lerp(Color("#c8cef0"), value)
	for material in _pose_materials:
		material.set_shader_parameter("room_tint", tint)
		material.set_shader_parameter("bedtime", value)


## Функция `_cancel_move`: часть поведения модуля; подробнее см. реализацию ниже.
func _cancel_move() -> void:
	if _move_tween and _move_tween.is_running():
		_move_tween.kill()
	_stride_strength = 0.0


## Функция `_walk_to`: часть поведения модуля; подробнее см. реализацию ниже.
func _walk_to(goal: Vector3, finish: Callable) -> void:
	_cancel_move()
	if not _action_is_reaction:
		_action = ""
	var origin := _actor.position
	var direction := Vector2(goal.x - origin.x, goal.z - origin.z)
	var distance := direction.length()
	if distance < 0.065 or _reduced_motion:
		_place_on_floor(goal)
		finish.call()
		return
	_turn = 0.0
	var yaw := _actor.rotation.y
	var facing := atan2(direction.x, direction.y)
	var seconds := clampf(distance / 3.65, 0.32, 1.95)
	_move_tween = create_tween()
	_move_tween.tween_method(_walk_step.bind(origin, goal, distance, yaw, facing), 0.0, 1.0, seconds)
	_move_tween.tween_callback(_arrive.bind(finish))


## Функция `_walk_step`: часть поведения модуля; подробнее см. реализацию ниже.
func _walk_step(progress: float, origin: Vector3, goal: Vector3, distance: float, yaw: float, facing: float) -> void:
	var travel := lerpf(progress, smoothstep(0.0, 1.0, progress), 0.40)
	_stride_phase = travel * distance * TAU / 1.25
	_stride_strength = smoothstep(0.0, 0.11, progress) * (1.0 - smoothstep(0.88, 1.0, progress))
	_actor.rotation.y = lerp_angle(yaw, facing, smoothstep(0.0, 0.23, progress))
	_place_on_floor(origin.lerp(goal, travel))


## Функция `_place_on_floor`: часть поведения модуля; подробнее см. реализацию ниже.
func _place_on_floor(goal: Vector3) -> void:
	var rug := Vector2((goal.x - 0.10) / 3.275, (goal.z - 0.86) / 2.30).length()
	goal.y = 0.052 * (1.0 - smoothstep(0.95, 1.05, rug))
	_actor.position = goal
	_update_pet_position()


## Функция `_arrive`: часть поведения модуля; подробнее см. реализацию ниже.
func _arrive(finish: Callable) -> void:
	_stride_strength = 0.0
	finish.call()


## Функция `_face_front`: часть поведения модуля; подробнее см. реализацию ниже.
func _face_front() -> void:
	if _reduced_motion:
		_actor.rotation.y = 0.0
		return
	_move_tween = create_tween()
	var yaw := _actor.rotation.y
	_move_tween.tween_property(_actor, "rotation:y", yaw + angle_difference(yaw, 0.0), 0.25).set_trans(Tween.TRANS_SINE)


## Функция `_climb_into_bed`: часть поведения модуля; подробнее см. реализацию ниже.
func _climb_into_bed() -> void:
	_lighting(true)
	_move_bed_pose(BED_SPOT, BED_TILT, BED_SCALE, _settled_in_bed)


## Функция `_move_bed_pose`: часть поведения модуля; подробнее см. реализацию ниже.
func _move_bed_pose(destination: Vector3, tilt: Vector3, scale_value: Vector3, finish: Callable) -> void:
	_shadow.visible = false
	var origin := _actor.position
	var target_tilt := tilt
	target_tilt.y = _actor.rotation.y + angle_difference(_actor.rotation.y, tilt.y)
	_move_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	_move_tween.tween_method(_lift_between.bind(origin, destination), 0.0, 1.0, 0.61)
	_move_tween.tween_property(_actor, "rotation", target_tilt, 0.61)
	_move_tween.tween_property(_actor, "scale", scale_value, 0.61)
	_move_tween.chain().tween_callback(finish)


## Функция `_lift_between`: часть поведения модуля; подробнее см. реализацию ниже.
func _lift_between(progress: float, origin: Vector3, destination: Vector3) -> void:
	_actor.position = origin.lerp(destination, progress) + Vector3.UP * (0.22 * sin(progress * PI))
	_update_pet_position()


## Функция `_settled_in_bed`: часть поведения модуля; подробнее см. реализацию ниже.
func _settled_in_bed() -> void:
	_bed_transition = false
	bed_settled.emit()


## Функция `_walk_back_from_bed`: часть поведения модуля; подробнее см. реализацию ниже.
func _walk_back_from_bed() -> void:
	_bed_transition = false
	_shadow.visible = true
	_walk_to(_return_spot, _face_front)


## Функция `_update_pet_position`: часть поведения модуля; подробнее см. реализацию ниже.
func _update_pet_position() -> void:
	_shadow.position = _actor.position + Vector3(0.08, 0.009, 0.11)
	pet_moved.emit(pet_bounds())


## Функция `set_outfit`: часть поведения модуля; подробнее см. реализацию ниже.
func set_outfit(id: String) -> void:
	_outfit = id
	var style := 0
	var color := Color("#e877a7")
	match id:
		"jacket":
			style = 1
			color = Color("#20aee9")
		"hawaii":
			style = 2
			color = Color("#fb6b66")
	for material in _pose_materials:
		material.set_shader_parameter("wardrobe", style)
		material.set_shader_parameter("wardrobe_color", color)


## Функция `set_reduced_motion`: часть поведения модуля; подробнее см. реализацию ниже.
func set_reduced_motion(enabled: bool) -> void:
	if _reduced_motion == enabled:
		return
	_reduced_motion = enabled
	if is_instance_valid(_room):
		_room.set_motion(not enabled)
		if enabled:
			_move_camera(_room_shot(), 0)
			_lighting(false)
	if enabled and not _action_is_reaction:
		_action = ""
	elif not enabled:
		_next_gesture = _time + randf_range(1.8, 3.8)


## Функция `set_resting_mood`: часть поведения модуля; подробнее см. реализацию ниже.
func set_resting_mood(kind: String) -> void:
	_resting_mood = kind if kind in ["tired", "sleeping"] else "calm"


## Функция `dress_to`: часть поведения модуля; подробнее см. реализацию ниже.
func dress_to(id: String) -> void:
	react("dress")
	_pending_outfit = id
	_changing_outfit = true


## Функция `speak`: часть поведения модуля; подробнее см. реализацию ниже.
func speak(duration: float) -> void:
	_speech_started = _time
	_speech_duration = maxf(0.0, duration)


## Функция `react`: часть поведения модуля; подробнее см. реализацию ниже.
func react(kind: String) -> void:
	match kind:
		"happy", "success", "win":
			kind = "correct"
		"sad", "incorrect", "timeout":
			kind = "wrong"
		"chest", "purchase", "celebrate":
			kind = "reward"
		"wave", "greet", "talk":
			kind = "hello"
		"thinking":
			kind = "think"
		"sleepy":
			kind = "tired"
		"victory":
			kind = "first_try"
		"milestone":
			kind = "achievement"
		"nap":
			kind = "sleep"
		"somersault":
			kind = "flip"
	if _changing_outfit:
		_finish_dress()
	if not REACTIONS.has(kind):
		_action = ""
		_next_gesture = _time + randf_range(1.8, 3.8)
		return
	_start_action(kind, REACTIONS[kind], true)
	if is_instance_valid(_room):
		_room.play_action(kind, not _reduced_motion)
		if (kind == "dress" and _room_id == "wardrobe") or (kind == "eat" and _room_id == "kitchen") \
				or (kind == "recover" and _room_id == "care") or (kind == "start" and _room_id == "study"):
			_move_camera(_room_shot(true), 0.55, 1.00)


## Функция `_install_pose_materials`: часть поведения модуля; подробнее см. реализацию ниже.
func _install_pose_materials() -> void:
	for node in _puppet.find_children("*", "MeshInstance3D", true, false):
		var model_part := node as MeshInstance3D
		var original := model_part.get_active_material(0) as BaseMaterial3D
		if original == null:
			continue
		var material := ShaderMaterial.new()
		material.shader = POSE_SHADER
		var mesh_to_puppet := _puppet.global_transform.affine_inverse() * model_part.global_transform
		material.set_shader_parameter("mesh_to_puppet", mesh_to_puppet)
		material.set_shader_parameter("puppet_to_mesh", mesh_to_puppet.affine_inverse())
		material.set_shader_parameter("eye_center", mesh_to_puppet * model_part.get_aabb().get_center())
		material.set_shader_parameter("is_eye", original.resource_name.begins_with("Eye"))
		material.set_shader_parameter("is_outline", original.resource_name == "Outline")
		material.set_shader_parameter("outline_tint", outline_tint)
		material.set_shader_parameter("color_texture", original.albedo_texture)
		material.set_shader_parameter("tint", original.albedo_color)
		model_part.set_surface_override_material(0, material)
		model_part.extra_cull_margin = 1.5
		_pose_materials.append(material)


## Функция `_build_platform`: часть поведения модуля; подробнее см. реализацию ниже.
func _build_platform() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(4.62, 3.72)
	_shadow = MeshInstance3D.new()
	_shadow.name = "GroundShadow"
	_shadow.mesh = plane
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_platform_material = ShaderMaterial.new()
	_platform_material.shader = PLATFORM_SHADER
	_platform_material.set_shader_parameter("platform_tint", platform_tint)
	_shadow.material_override = _platform_material
	_world.add_child(_shadow)


## Функция `_process`: часть поведения модуля; подробнее см. реализацию ниже.
func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var step := minf(delta, 0.12)
	_time += step
	_schedule_actions()
	var intensity := 1.0 - exp(-step * 10.0)
	var motion := 0.16 if _reduced_motion else 1.0
	_target.reset()
	_apply_rest()
	if not _action.is_empty():
		var elapsed := _time - _action_started
		var progress := clampf(elapsed / _action_duration, 0.0, 1.0)
		var expression := smoothstep(0.0, 0.20, progress) * (1.0 - smoothstep(0.58, 1.0, progress))
		if _action_is_reaction:
			_apply_reaction(elapsed, progress, expression)
		else:
			_apply_gesture(progress, expression)

	_update_look(intensity, motion)
	_target.face += Vector3(-_look.y * 0.065, -_look.x * 0.11, 0.0)
	_target.lean.y -= _look.x * 0.032
	_apply_speech()
	_render_pose(step, intensity, motion)


## Функция `_start_action`: часть поведения модуля; подробнее см. реализацию ниже.
func _start_action(kind: String, duration: float, is_reaction: bool) -> void:
	_action = kind
	_action_started = _time
	_action_duration = duration
	_action_side = -1.0 if randf() < 0.5 else 1.0
	_action_is_reaction = is_reaction


## Функция `_schedule_actions`: часть поведения модуля; подробнее см. реализацию ниже.
func _schedule_actions() -> void:
	if not _action.is_empty():
		if _time - _action_started < _action_duration:
			return
		if _action == "dress" and _changing_outfit:
			_finish_dress()
		_action = ""
		_next_gesture = _time + randf_range(2.15, 5.20)
	if _reduced_motion or _resting_mood == "sleeping" or _stride_strength > 0.0 or _bed_transition or _time < _next_gesture:
		return
	if _gesture_bag.is_empty():
		_gesture_bag = STUDY_GESTURES.duplicate() if _room_id == "study" else GESTURES.keys()
		_gesture_bag.shuffle()
		if _gesture_bag.back() == _last_gesture:
			_gesture_bag.push_front(_gesture_bag.pop_back())
	var next: String = _gesture_bag.pop_back()
	_last_gesture = next
	_start_action(next, GESTURES[next], false)


## Функция `_apply_rest`: часть поведения модуля; подробнее см. реализацию ниже.
func _apply_rest() -> void:
	var breath := sin(_time * 1.93) * 0.65 + sin(_time * 0.68) * 0.35
	_target.offset.y = breath * 0.019
	_target.stretch = Vector3(breath * 0.009, breath * 0.014, breath * 0.012)
	_target.lean.y = sin(_time * 0.74) * 0.029
	_target.lean.z = sin(_time * 1.06) * 0.012
	_target.face.z = sin(_time * 1.13) * 0.019
	if _resting_mood == "tired":
		_target.face.x = 0.07
		_target.ears = Vector2(-0.12, -0.16)
		_target.eye_open = 0.84
	elif _resting_mood == "sleeping" and not _bed_transition:
		_sleep_pose(1.0)
	if _room_id == "study":
		_target.face.x += 0.12 + sin(_time * 1.34) * 0.026
		_target.lean.x += 0.037
	if _stride_strength > 0.0:
		var swing := sin(_stride_phase) * _stride_strength
		_target.lean.z += 0.09 * swing
		_target.arms += Vector2(swing * 0.38, -swing * 0.38)
		_target.offset.y += absf(cos(_stride_phase)) * 0.057 * _stride_strength


## Функция `_apply_gesture`: часть поведения модуля; подробнее см. реализацию ниже.
func _apply_gesture(progress: float, amount: float) -> void:
	var side := _action_side
	match _action:
		"ears":
			var flick := sin(progress * TAU * 1.65) * amount * 0.20
			_target.ears = _sided(flick, flick * 0.36)
			_target.face.z += amount * side * 0.036
		"look_around":
			var scan := sin(progress * TAU) * amount
			_target.face.y = scan * 0.30 * side
			_target.face.x = -amount * 0.07
			_target.lean.y += scan * 0.14 * side
			_target.ears = _sided(amount * 0.075, -amount * 0.055)
		"stretch":
			_target.offset.y += amount * 0.10
			_target.stretch.y += amount * 0.065
			_target.arms = Vector2(0.55, 0.61) * amount
			_target.face.x = -amount * 0.10
			_target.eye_open = 1.0 - amount * 0.53
			_target.ears = Vector2(0.11, 0.13) * amount
			_target.mouth_open = amount * 0.26
		"sway":
			var shift := (0.68 + sin(progress * TAU) * 0.32) * amount * side
			_target.offset.x += shift * 0.21
			_target.lean.z -= shift * 0.10
			_target.face.z += shift * 0.07
			_target.arms = _sided(0.11, -0.06) * amount
		"curiosity":
			_target.face.z += amount * 0.17 * side
			_target.face.x -= amount * 0.07
			_target.lean.y += amount * 0.055 * side
			_target.ears = _sided(0.12, -0.17) * amount
			_target.eye_open = 1.0 + amount * 0.045
		"little_wave":
			_target.arms = _sided((0.38 + sin(progress * TAU * 2.25) * 0.17) * amount)
			_target.face.z += amount * 0.065 * side
			_target.smile = amount * 0.32
		"drowsy":
			_target.face.x = (0.07 + sin(progress * PI) * 0.095) * amount
			_target.offset.y -= amount * 0.10
			_target.ears = Vector2(-0.15, -0.19) * amount
			_target.eye_open = 1.0 - amount * 0.86
			_target.mouth_open = sin(progress * PI) * amount * 0.52
		"wink":
			_target.wink = pow(sin(progress * PI), 6.0) * side * 0.89
			_target.face.z -= amount * side * 0.10
			_target.smile = amount * 0.46
			_target.blush = amount * 0.44
		"toe_bounce":
			_target.bounce = _hop(progress, 0.14, 0.46) * 0.19
			_target.lean.z = sin(progress * TAU) * amount * side * 0.09
			_target.ears = _sided(0.14, -0.05) * amount
			_target.smile = amount * 0.61
		"small_bow":
			_target.face.x = amount * 0.20
			_target.lean.x = amount * 0.06
			_target.arms = _sided(amount * 0.30, amount * 0.11)
			_target.eye_open = 1.0 - amount * 0.58
			_target.blush = amount * 0.49


## Функция `_apply_reaction`: часть поведения модуля; подробнее см. реализацию ниже.
func _apply_reaction(elapsed: float, progress: float, amount: float) -> void:
	var side := _action_side
	match _action:
		"correct":
			_target.bounce = _hop(elapsed, 0.08, 0.64) * 0.24
			_target.lean.z -= amount * 0.07 * side
			_target.face.x = sin(progress * TAU * 1.6) * amount * 0.085
			_target.arms = Vector2(0.19, 0.27) * amount
			_target.ears = Vector2(0.10, 0.14) * amount
			_target.eye_open = 1.0 - amount * 0.35
			_target.smile = amount * 0.65
			_target.blush = amount * 0.42
			_target.mouth_shape = amount * 0.82
			_target.mouth_open = amount * 0.59
			_target.ripple = _hop(elapsed, 0.42, 0.78) * 0.62
		"wrong":
			_target.face.x = amount * 0.17
			_target.face.z = amount * side * 0.07
			_target.lean.z += amount * side * 0.035
			_target.ears = Vector2(-0.22, -0.18) * amount
			_target.eye_open = 1.0 - amount * 0.41
			_target.offset.y -= amount * 0.10
			_target.mouth_shape = -amount * 0.58
		"reward":
			_target.bounce = _hop(elapsed, 0.06, 0.62) * 0.39 + _hop(elapsed, 0.78, 0.50) * 0.21
			_target.lean.y += sin(progress * TAU) * amount * 0.20 * side
			_target.arms = Vector2(0.45, 0.53) * amount
			_target.ears = Vector2(0.13, 0.14) * amount
			_target.eye_open = 1.0 - amount * 0.54
			_target.smile = amount * 0.88
			_target.blush = amount * 0.77
			_target.mouth_shape = amount * 0.98
			_target.mouth_open = amount * 0.74
			_target.ripple = _hop(elapsed, 0.50, 1.05)
		"hello":
			_target.face.z -= amount * 0.10 * side
			_target.arms = _sided((0.60 + 0.23 * sin(progress * TAU * 3.0)) * amount, amount * 0.05)
			_target.lean.y -= amount * 0.11 * side
			_target.eye_open = 1.0 - amount * 0.20
			_target.smile = amount * 0.44
			_target.blush = amount * 0.35
			_target.mouth_shape = amount * 0.40
		"start":
			_target.face.x = sin(progress * TAU * 1.2) * amount * 0.13
			_target.ears = Vector2(0.12, 0.17) * amount
			_target.arms = _sided(amount * 0.20)
			_target.eye_open = 1.0 + amount * 0.06
			_target.smile = amount * 0.20
		"think":
			_target.face.z += amount * side * 0.12
			_target.face.x -= amount * 0.09
			_target.face.y = amount * side * 0.16
			_target.arms = _sided(amount * 0.27)
			_target.ears = _sided(-0.10, 0.15) * amount
			_target.eye_open = 1.0 - amount * 0.16
			_target.mouth_shape = -amount * 0.21
		"reassure":
			_target.face.x = sin(progress * TAU * 1.3) * amount * 0.095
			_target.face.z += amount * side * 0.10
			_target.ears = Vector2(-0.08, -0.04) * amount
			_target.eye_open = 1.0 - amount * 0.27
			_target.arms = Vector2(0.12, 0.16) * amount
			_target.smile = amount * 0.45
			_target.blush = amount * 0.48
			_target.mouth_shape = amount * 0.62
		"tired":
			_target.face.x = amount * 0.19
			_target.face.z = amount * side * 0.12
			_target.offset.y -= amount * 0.14
			_target.ears = Vector2(-0.22, -0.25) * amount
			_target.eye_open = 1.0 - amount * 0.78
			_target.mouth_shape = -amount * 0.37
			_target.mouth_open = amount * 0.33
		"delight":
			_target.lean.z -= (0.57 + 0.43 * sin(progress * TAU)) * amount * side * 0.12
			_target.face.z += amount * side * 0.11
			_target.arms = _sided(0.43, 0.22) * amount
			_target.ears = _sided(0.17, -0.03) * amount
			_target.eye_open = 1.0 - amount * 0.57
			_target.smile = amount * 0.89
			_target.blush = amount * 0.98
			_target.mouth_shape = amount * 0.84
			_target.mouth_open = amount * 0.70
			_target.ripple = amount * 0.38
		"surprise":
			_target.face.x -= amount * 0.16
			_target.stretch.y += amount * 0.039
			_target.ears = Vector2(0.22, 0.19) * amount
			_target.arms = Vector2(0.14, 0.14) * amount
			_target.eye_open = 1.0 + amount * 0.12
			_target.mouth_open = amount * 0.9
		"listen":
			_target.face.z += amount * side * 0.15
			_target.face.y = amount * side * 0.064
			_target.ears = _sided(0.20, -0.10) * amount
			_target.eye_open = 1.0 - amount * 0.08
		"first_try", "level", "achievement":
			_apply_celebration(elapsed, progress, amount)
		"correct_retry":
			_target.bounce = _hop(elapsed, 0.19, 0.64) * 0.38
			_target.arm_raise = _sided(0.80, 0.25) * amount
			_target.arms = _sided(0.43, 0.14) * amount
			_target.face.z = -0.10 * amount * side
			_target.smile = amount * 0.77
			_target.wink = _hop(elapsed, 0.54, 0.40) * side * 0.75
			_target.mouth_shape = amount * 0.72
			_target.mouth_open = amount * 0.51
			_target.blush = amount * 0.66
			_target.ripple = _hop(elapsed, 0.65, 0.71) * 0.64
		"wrong_first":
			var surprise := _hop(elapsed, 0.0, 0.55)
			_target.face.x = -surprise * 0.13 + amount * 0.03
			_target.face.z = side * amount * 0.18
			_target.eye_open = 1.0 + surprise * 0.12 - amount * 0.12
			_target.ears = _sided(0.18, -0.13) * amount
			_target.reach = _sided(amount * 0.53)
			_target.mouth_open = surprise * 0.55
			_target.mouth_shape = amount * 0.51
		"wrong_second":
			var nod := sin(progress * TAU * 1.7)
			_target.face.x = amount * (0.046 + nod * 0.09)
			_target.face.z = side * amount * 0.10
			_target.arm_raise = Vector2(0.35, 0.29) * amount
			_target.reach = Vector2(0.34, 0.40) * amount
			_target.ears = Vector2(-0.11, -0.08) * amount
			_target.eye_open = 1.0 - amount * 0.22
			_target.smile = amount * 0.61
			_target.blush = amount * 0.57
			_target.mouth_shape = amount * 0.67
		"eat":
			var offering := _held(elapsed, 0.0, 0.38, 1.40, 1.67)
			var chew := absf(sin(elapsed * 10.5)) * _held(elapsed, 0.38, 0.52, 1.41, 1.62)
			_target.reach = Vector2(offering, offering * 0.22)
			_target.arm_raise = Vector2(offering * 0.43, offering * 0.10)
			_target.face.x = 0.07 * offering + 0.04 * chew
			_target.face.z = side * amount * 0.065
			_target.eye_open = 1.0 - amount * 0.45
			_target.smile = amount * 0.76
			_target.blush = amount * 0.86
			_target.mouth_shape = amount * 0.79
			_target.mouth_open = chew * 0.53
			_target.ripple = _hop(elapsed, 1.36, 0.66) * 0.51
		"sleep":
			_sleep_pose(_held(elapsed, 0.07, 1.03, 1.82, 2.2))
			_target.mouth_open = _hop(elapsed, 0.02, 0.81) * 0.59
		"wake":
			var rise := _held(elapsed, 0.16, 0.67, 1.21, 1.74)
			_target.arm_raise = Vector2(0.78, 0.84) * rise
			_target.arms = Vector2(0.41, 0.51) * rise
			_target.stretch.y += rise * 0.09
			_target.bounce = _hop(elapsed, 0.63, 0.62) * 0.21
			_target.ears = Vector2(0.15, 0.19) * rise
			_target.face.x = -rise * 0.15
			_target.eye_open = 1.0 - _hop(elapsed, 0.02, 0.77) * 0.85
			_target.mouth_open = rise * 0.57
			_target.mouth_shape = amount * 0.78
		"dress":
			if _changing_outfit and elapsed >= 0.51:
				_finish_dress()
			var turn := smoothstep(0.12, 1.08, elapsed)
			_target.turn.y = TAU * turn * side
			_target.bounce = _hop(elapsed, 0.22, 0.83) * 0.31
			_target.arm_raise = _sided(0.58, 0.22) * amount
			_target.arms = Vector2(0.48, 0.59) * amount
			_target.smile = amount * 0.82
			_target.mouth_shape = amount * 0.63
			_target.blush = amount * 0.53
			_target.ripple = _hop(elapsed, 0.71, 0.82) * 0.65
		"recover":
			_target.bounce = _hop(elapsed, 0.46, 0.66) * 0.28
			_target.arm_raise = Vector2(0.37, 0.42) * amount
			_target.reach = Vector2(0.43, 0.36) * amount
			_target.face.x = amount * sin(progress * TAU) * 0.10
			_target.eye_open = 1.0 - amount * 0.43
			_target.smile = amount * 0.73
			_target.blush = amount * 0.93
			_target.mouth_shape = amount * 0.78
		"spin", "flip":
			var turn := smoothstep(0.18, 1.23, elapsed)
			_target.bounce = _hop(elapsed, 0.17, 1.10) * 0.70
			if _action == "flip":
				_target.turn.x = TAU * turn
			else:
				_target.turn.y = TAU * turn * side
			_target.arm_raise = Vector2(0.61, 0.71) * amount
			_target.mouth_shape = amount * 0.71
			_target.mouth_open = amount * 0.56


## Функция `_apply_celebration`: часть поведения модуля; подробнее см. реализацию ниже.
func _apply_celebration(elapsed: float, progress: float, amount: float) -> void:
	var crouch := _hop(elapsed, 0.03, 0.25)
	var main_jump := _hop(elapsed, 0.26, 0.73)
	var cheer := _held(elapsed, 0.20, 0.41, 0.94, 1.24)
	var tail_jump := 0.0
	if _action in ["achievement", "level"]:
		tail_jump = _hop(elapsed, 1.14, 0.68)
		cheer = maxf(cheer, _held(elapsed, 1.0, 1.22, 1.82, 2.12))
	if _action == "achievement":
		_target.turn.y = TAU * smoothstep(1.05, 1.94, elapsed) * _action_side
		_target.wink = _hop(elapsed, 2.0, 0.52) * _action_side * 0.8
	_target.offset.y -= crouch * 0.19
	_target.stretch.y += (main_jump + tail_jump) * 0.065 - crouch * 0.085
	_target.stretch.x += crouch * 0.04
	_target.bounce = main_jump * 0.65 + tail_jump * 0.46
	_target.arm_raise = Vector2(1.0, 1.0) * cheer
	_target.arms = Vector2(0.31, 0.49) * cheer
	_target.lean.z = _action_side * sin(progress * TAU) * amount * 0.095
	_target.face.x = 0.05 * crouch - cheer * 0.10
	_target.ears = Vector2(0.14, 0.21) * (main_jump + tail_jump)
	_target.eye_open = 1.0 - cheer * 0.40
	_target.smile = maxf(amount, cheer) * 0.91
	_target.blush = maxf(amount, cheer) * 0.78
	_target.mouth_shape = maxf(amount, cheer) * 0.93
	_target.mouth_open = cheer * 0.79
	_target.ripple = maxf(_hop(elapsed, 0.81, 0.94) * 0.89, tail_jump)


## Функция `_sleep_pose`: часть поведения модуля; подробнее см. реализацию ниже.
func _sleep_pose(amount: float) -> void:
	var level := clampf(amount, 0.0, 1.0)
	_target.offset.y = minf(_target.offset.y, -level * 0.26)
	_target.stretch.y = minf(_target.stretch.y, -level * 0.16)
	_target.lean.z = -level * 0.12
	_target.face.x = level * 0.27
	_target.face.z = level * 0.16
	_target.ears = Vector2(-0.20, -0.24) * level
	_target.eye_open = 1.0 - level * 0.91
	_target.smile = level * 0.38
	_target.mouth_shape = level * 0.45


## Функция `_finish_dress`: часть поведения модуля; подробнее см. реализацию ниже.
func _finish_dress() -> void:
	set_outfit(_pending_outfit)
	_pending_outfit = ""
	_changing_outfit = false


## Функция `_apply_speech`: часть поведения модуля; подробнее см. реализацию ниже.
func _apply_speech() -> void:
	var elapsed := _time - _speech_started
	if elapsed >= _speech_duration:
		return
	var envelope := smoothstep(0.0, 0.10, elapsed) * (1.0 - smoothstep(_speech_duration - 0.18, _speech_duration, elapsed))
	var cadence := absf(sin(elapsed * 13.9 + 0.40 * sin(elapsed * 9.1)))
	_target.mouth_open = maxf(_target.mouth_open * 0.45, envelope * pow(cadence, 1.7) * 0.74)
	_target.mouth_shape = lerpf(_target.mouth_shape, 0.34, envelope * 0.55)


## Функция `_render_pose`: часть поведения модуля; подробнее см. реализацию ниже.
func _render_pose(delta: float, intensity: float, motion: float) -> void:
	var goal_bounce := _target.bounce * 0.26 if _room_id == "study" else _target.bounce
	if _bed_transition:
		goal_bounce = 0.0
	_displayed.bounce = lerpf(_displayed.bounce, goal_bounce, intensity)
	var offset := _target.offset + Vector3.UP * _displayed.bounce
	var stunt := _target.turn if not _reduced_motion else Vector3.ZERO
	if _action == "flip" and not _reduced_motion:
		var pivot := Vector3(0.0, 2.17, 0.0)
		offset += pivot - pivot.rotated(Vector3.RIGHT, stunt.x)
	_puppet.position = _puppet.position.lerp(offset * motion, intensity)
	var rotation := _target.lean * motion + stunt
	rotation.y += _turn
	_puppet.rotation = Vector3(
		lerp_angle(_puppet.rotation.x, rotation.x, intensity),
		lerp_angle(_puppet.rotation.y, rotation.y, intensity),
		lerp_angle(_puppet.rotation.z, rotation.z, intensity)
	)
	_puppet.scale = _puppet.scale.lerp(Vector3.ONE + _target.stretch * motion, intensity)
	var blink := _update_blink(delta)
	_displayed.face = _displayed.face.lerp(_target.face * motion, intensity)
	_displayed.arms = _displayed.arms.lerp(_target.arms * motion, intensity)
	_displayed.arm_raise = _displayed.arm_raise.lerp(_target.arm_raise * motion, intensity)
	_displayed.reach = _displayed.reach.lerp(_target.reach * motion, intensity)
	_displayed.ears = _displayed.ears.lerp(_target.ears * motion, intensity)
	_displayed.eye_open = lerpf(_displayed.eye_open, _target.eye_open, intensity)
	_displayed.wink = lerpf(_displayed.wink, _target.wink, intensity)
	_displayed.smile = lerpf(_displayed.smile, _target.smile, intensity)
	_displayed.blush = lerpf(_displayed.blush, _target.blush, intensity)
	_displayed.mouth_shape = lerpf(_displayed.mouth_shape, _target.mouth_shape, intensity)
	_displayed.mouth_open = lerpf(_displayed.mouth_open, _target.mouth_open, intensity)
	for material in _pose_materials:
		material.set_shader_parameter("face_pose", _displayed.face)
		material.set_shader_parameter("arm_pose", _displayed.arms)
		material.set_shader_parameter("arm_raise", _displayed.arm_raise)
		material.set_shader_parameter("arm_reach", _displayed.reach)
		material.set_shader_parameter("ear_pose", _displayed.ears)
		material.set_shader_parameter("eye_open", maxf(0.036, _displayed.eye_open * blink))
		material.set_shader_parameter("wink", _displayed.wink)
		material.set_shader_parameter("smile_amount", _displayed.smile)
		material.set_shader_parameter("blush_amount", _displayed.blush)
		material.set_shader_parameter("mouth_shape", _displayed.mouth_shape)
		material.set_shader_parameter("mouth_open", _displayed.mouth_open)
		material.set_shader_parameter("walk_phase", _stride_phase)
		material.set_shader_parameter("walk_strength", _stride_strength)
	if _platform_material != null:
		_platform_material.set_shader_parameter("ring_pulse", _target.ripple * motion)
		_platform_material.set_shader_parameter("shadow_amount", 1.0 - _displayed.bounce * motion * 1.1)


## Функция `_sided`: часть поведения модуля; подробнее см. реализацию ниже.
func _sided(lead: float, follow: float = 0.0) -> Vector2:
	return Vector2(lead, follow) if _action_side < 0.0 else Vector2(follow, lead)


## Функция `_hop`: часть поведения модуля; подробнее см. реализацию ниже.
func _hop(elapsed: float, start: float, duration: float) -> float:
	var phase := clampf((elapsed - start) / duration, 0.0, 1.0)
	return sin(phase * PI)


## Функция `_held`: часть поведения модуля; подробнее см. реализацию ниже.
func _held(elapsed: float, start: float, full: float, release: float, finish: float) -> float:
	return smoothstep(start, full, elapsed) * (1.0 - smoothstep(release, finish, elapsed))


## Функция `_update_look`: часть поведения модуля; подробнее см. реализацию ниже.
func _update_look(intensity: float, motion: float) -> void:
	var cursor := get_local_mouse_position()
	var target := Vector2.ZERO
	if Rect2(Vector2.ZERO, size).has_point(cursor):
		target = ((cursor - size * 0.5) / (size * 0.5)).limit_length()
	_look = _look.lerp(target * motion, intensity * 0.46)


## Функция `_update_blink`: часть поведения модуля; подробнее см. реализацию ниже.
func _update_blink(delta: float) -> float:
	if _blink_time < 0.0 and _time >= _next_blink:
		_blink_time = 0.0
		_next_blink = _time + randf_range(2.45, 5.35)
	if _blink_time < 0.0:
		return 1.0
	_blink_time += delta
	if _blink_time >= 0.19:
		_blink_time = -1.0
		return 1.0
	return 1.0 - sin(PI * _blink_time / 0.19) * 0.96
