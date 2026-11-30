extends Node

var cursor_enabled := false
var camera_enabled := false
var world_enabled := false
var world_target := Vector3.ZERO
var target_node: Node3D
var manual := Vector2.ZERO
var gaze := Vector2.ZERO
var left := Vector2.ZERO
var right := Vector2.ZERO


func update_look(delta: float, actor: Node3D, mood: Vector2, micro: Vector2) -> void:
	var target := mood + manual + micro
	var camera := actor.get_viewport().get_camera_3d()
	var has_point := is_instance_valid(target_node) or world_enabled
	var point := target_node.global_position if is_instance_valid(target_node) else world_target
	if not has_point and cursor_enabled and camera:
		var cursor := actor.get_viewport().get_mouse_position()
		var anchor := actor.to_global(Vector3(0, 2.46, .36))
		if not camera.is_position_behind(anchor):
			var origin := camera.project_ray_origin(cursor)
			var direction := camera.project_ray_normal(cursor)
			var depth := maxf(1.0, camera.global_position.distance_to(anchor) * .65)
			point = origin + direction * depth
			has_point = true
	if not has_point and camera_enabled and camera:
		point = camera.global_position
		has_point = true
	if has_point:
		var aim := actor.to_local(point) - Vector3(0, 2.46, .36)
		if aim.length_squared() > .001:
			target += Vector2(atan2(aim.x, maxf(.25, aim.z)), atan2(aim.y, maxf(.25, absf(aim.z))))
	target = target.clamp(Vector2(-.43, -.27), Vector2(.43, .28))
	gaze = gaze.lerp(target, 1.0 - exp(-delta * 10.0))


func reset() -> void:
	cursor_enabled = false
	camera_enabled = false
	world_enabled = false
	target_node = null
	manual = Vector2.ZERO
	gaze = Vector2.ZERO
	left = Vector2.ZERO
	right = Vector2.ZERO

