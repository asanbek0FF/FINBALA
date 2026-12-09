extends SceneTree
## Модуль: Смок-тест сцены и базовой функциональности персонажа Finni.

## Константа `MODEL`: часть поведения модуля; подробнее см. реализацию ниже.
const MODEL = preload("res://assets/finni/models/finni_rigged.glb")
## Константа `CHARACTER`: часть поведения модуля; подробнее см. реализацию ниже.
const CHARACTER = preload("res://assets/finni/scenes/Finni.tscn")
## Константа `DEMO`: часть поведения модуля; подробнее см. реализацию ниже.
const DEMO = preload("res://assets/finni/demo/FinniDemo.tscn")
## Константа `MANIFEST`: часть поведения модуля; подробнее см. реализацию ниже.
const MANIFEST = "res://assets/finni/animations/clips.json"
## Константа `VOICE`: часть поведения модуля; подробнее см. реализацию ниже.
const VOICE = preload("res://assets/finni/demo/finni_greeting.wav")

## Состояние `failed`: часть поведения модуля; подробнее см. реализацию ниже.
var failed := false
## Состояние `started`: часть поведения модуля; подробнее см. реализацию ниже.
var started: Array[StringName] = []
## Состояние `finished`: часть поведения модуля; подробнее см. реализацию ниже.
var finished: Array[StringName] = []
## Состояние `speech_ended`: часть поведения модуля; подробнее см. реализацию ниже.
var speech_ended := false
## Состояние `tracked_emotion`: часть поведения модуля; подробнее см. реализацию ниже.
var tracked_emotion := false


## Функция `_initialize`: часть поведения модуля; подробнее см. реализацию ниже.
func _initialize() -> void:
	run.call_deferred()


## Функция `expect`: часть поведения модуля; подробнее см. реализацию ниже.
func expect(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


## Функция `run`: часть поведения модуля; подробнее см. реализацию ниже.
func run() -> void:
	var rig_model := MODEL.instantiate() as Node3D
	root.add_child(rig_model)
	var player := rig_model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var skel := rig_model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var meshes := rig_model.find_children("*", "MeshInstance3D", true, false)
	var face_mesh: MeshInstance3D
	var surface_count := 0
	var vertex_count := 0
	expect(skel.get_bone_count() == 42, "Unexpected deform-bone count")
	for link in [["Pelvis", "Root"], ["Head", "Neck_02"], ["Chest", "Spine_02"],
			["Eye_R", "Head"], ["Beak_Lower", "Head"], ["Wing_L_Tip", "Wing_L_02"],
			["Foot_R", "Shin_R"], ["Toe_R_03", "Foot_R"], ["Tail_03", "Tail_02"]]:
		var index := skel.find_bone(link[0])
		expect(index >= 0, "Missing bone %s" % link[0])
		if index >= 0:
			expect(skel.get_bone_name(skel.get_bone_parent(index)) == link[1], "Wrong parent for %s" % link[0])
	expect(meshes.size() == 2, "Expected two skinned meshes")
	for child in meshes:
		var mesh := child as MeshInstance3D
		expect(mesh.skin != null, "Missing skin")
		var material := mesh.get_active_material(0) as StandardMaterial3D
		expect(material != null and material.vertex_color_use_as_albedo, "Vertex palette is not active")
		if mesh.get_blend_shape_count() > 0:
			face_mesh = mesh
		for surface in mesh.mesh.get_surface_count():
			surface_count += 1
			var arrays := mesh.mesh.surface_get_arrays(surface)
			var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			expect(not colors.is_empty() and colors[0].r > .32, "Imported vertex color space")
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			vertex_count += vertices.size()
			expect(weights.size() == vertices.size() * 4 and bones.size() == weights.size(), "Influence width")
			for i in range(0, weights.size(), 4):
				var sum := 0.0
				for j in range(i, i + 4):
					sum += weights[j]
					if weights[j] > 0.0:
						expect(bones[j] < mesh.skin.get_bind_count() and bones[j] >= 0, "Invalid bind index")
				if absf(sum - 1.0) > .003:
					expect(false, "Unnormalized or missing weight at %s" % i)
					break
	expect(surface_count == 2, "Expected two render surfaces")
	expect(face_mesh != null and face_mesh.get_blend_shape_count() == 33, "Missing facial morphs")
	var clips: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	expect(clips.size() == 69, "Invalid animation manifest")
	for label in clips:
		var name := StringName(label)
		expect(player.has_animation(name), "Missing animation %s" % name)
		if not player.has_animation(name):
			continue
		var animation := player.get_animation(name)
		expect(animation.length > .12 and animation.get_track_count() > 0, "Empty animation %s" % name)
		var shaped: Dictionary = {}
		for track in animation.get_track_count():
			if animation.track_get_type(track) != Animation.TYPE_BLEND_SHAPE:
				continue
			var shape := animation.track_get_path(track).get_subname(0)
			var peak := 0.0
			var keys := animation.track_get_key_count(track)
			for index in keys:
				peak = maxf(peak, float(animation.track_get_key_value(track, index)))
			shaped[shape] = peak
			if clips[label].loop and keys > 1:
				expect(is_equal_approx(float(animation.track_get_key_value(track, 0)),
					float(animation.track_get_key_value(track, keys - 1))), "Morph loop seam in %s / %s" % [name, shape])
		for shape in clips[label].morphs:
			expect(float(shaped.get(StringName(shape), 0.0)) > .025, "Empty baked face %s / %s" % [name, shape])
		player.play(name)
		var first: Array[Transform3D] = []
		for index in skel.get_bone_count():
			first.append(Transform3D.IDENTITY)
		var samples := [0.0, .19, .42, .68, .86, 1.0]
		for f in samples:
			player.seek(animation.length * f, true)
			for index in skel.get_bone_count():
				var pose := skel.get_bone_pose(index)
				if f == 0.0:
					first[index] = pose
				expect(pose.is_finite(), "Invalid pose in %s" % name)
				if f == 1.0 and clips[label].loop:
					expect(pose.is_equal_approx(first[index]), "Loop seam in %s, bone %s" % [name, skel.get_bone_name(index)])
	rig_model.queue_free()
	await process_frame

	var finni := CHARACTER.instantiate() as FinniCharacter
	root.add_child(finni)
	finni.set_process(false)
	finni.idle_reactions = false
	finni.set_procedural_animation_enabled(false)
	finni.animation_started.connect(func(clip: StringName) -> void: started.append(clip))
	finni.animation_finished.connect(func(clip: StringName) -> void: finished.append(clip))
	finni.speech_finished.connect(func() -> void: speech_ended = true)
	finni.emotion_changed.connect(func(emo: StringName, amount: float) -> void:
		tracked_emotion = emo == &"happy" and is_equal_approx(amount, .85))
	expect(finni.get_animation_names().size() == clips.size(), "Runtime library count")
	expect(not finni.play_animation(&"invalid"), "Invalid animation accepted")
	expect(finni.set_emotion(&"HAPPY", .85) and tracked_emotion, "Emotion signal/validation")
	expect(finni.get_emotions().size() == 14, "Emotion count")
	finni.set_locomotion(1.25)
	finni.advance_animation(.14)
	expect(finni.animations.playback.get_current_node() == &"locomotion", "BlendSpace selection")
	expect(finni.play_animation(&"blink"), "Baked blink API")
	var baked_blink := false
	for step in 24:
		finni.advance_animation(1.0 / 60.0)
		baked_blink = baked_blink or _shape(finni, &"blink_both") > .65
	expect(baked_blink and finni.animations.base == &"locomotion", "Baked blink did not preserve locomotion")
	var wing := finni.skeleton.find_bone(&"Wing_R_01")
	var thigh := finni.skeleton.find_bone(&"Thigh_R")
	for step in 32:
		finni.advance_animation(1.0 / 60.0)
	var start_wing := finni.skeleton.get_bone_pose_rotation(wing)
	var start_thigh := finni.skeleton.get_bone_pose_rotation(thigh)
	expect(finni.wave(&"right"), "Wave API")
	finni.look_at_target(Vector3(3, 2.8, 5))
	expect(finni.speak("Привет!", VOICE), "Speech API")
	var saw_viseme := false
	var saw_blink := false
	var saw_leg := false
	var saw_wing := false
	finni.blink()
	for step in ceili(VOICE.get_length() * 60.0) + 24:
		finni.advance_animation(1.0 / 60.0)
		saw_wing = saw_wing or not start_wing.is_equal_approx(finni.skeleton.get_bone_pose_rotation(wing))
		saw_leg = saw_leg or not start_thigh.is_equal_approx(finni.skeleton.get_bone_pose_rotation(thigh))
		saw_viseme = saw_viseme or _shape(finni, &"viseme_I") > .1 or _shape(finni, &"viseme_E") > .1
		saw_blink = saw_blink or _shape(finni, &"blink_left") > .8
	expect(saw_leg and saw_wing and saw_viseme and saw_blink, "Layers did not all drive outputs")
	expect(absf(finni.gaze.gaze.x) > .08, "Gaze did not follow world target")
	expect(_shape(finni, &"smile") > .15, "Emotion did not animate face")
	expect(&"wave_hello" in started and &"wave_hello" in finished, "One-shot start or end not emitted")
	expect(speech_ended, "Speech did not finish")
	finni.reset_pose()
	expect(finni.wink(&"left"), "Wink API")
	finni.advance_animation(.055)
	expect(_shape(finni, &"blink_left") > .8 and _shape(finni, &"blink_right") < .1, "Wink is not independent")
	finni.set_mouth_open(.9)
	for step in 18:
		finni.advance_animation(1.0 / 60.0)
	expect(_shape(finni, &"mouth_open") > .7, "Manual jaw did not open")
	finni.reset_pose()
	finni.set_expression(&"blink_left", 1.0)
	finni.set_expression(&"blink_right", 1.0)
	for step in 24:
		finni.advance_animation(1.0 / 60.0)
	expect(_shape(finni, &"blink_left") > .92 and _shape(finni, &"blink_right") > .92, "Two independent lid closures")
	finni.reset_pose()
	finni.jump()
	for step in 110:
		finni.advance_animation(1.0 / 60.0)
	expect(&"jump_start" in finished and &"jump_air" in finished and &"jump_land" in finished
		and finni.animations.base == &"idle", "Jump chain did not return to idle")
	finni.reset_pose()
	finni.set_procedural_animation_enabled(true)
	finni.animation_quality = 2
	started.clear()
	finished.clear()
	finni.play_animation(&"celebration")
	finni.advance_animation(.2)
	finni.react_to_touch()
	finni.advance_animation(.2)
	expect(finni.animations.shots.get(&"reaction") == &"tap_reaction", "Reaction did not replace lower-priority state")
	var t0 := Time.get_ticks_usec()
	for i in 1800:
		finni.advance_animation(1.0 / 60.0)
	var mean := (Time.get_ticks_usec() - t0) / 1800.0
	print("FINNI DATA: ", skel.get_bone_count() if is_instance_valid(skel) else 42, " bones, ", vertex_count,
		" imported vertices, ", surface_count, " surfaces, ", clips.size(), " clips")
	print("FINNI PERF: ", snappedf(mean, .1), " us/character update (headless, excludes rendering and modifier pass)")
	finni.queue_free()
	await process_frame

	var demo := DEMO.instantiate() as Node3D
	root.add_child(demo)
	await process_frame
	await process_frame
	expect(demo.get_viewport().get_camera_3d() != null, "Demo camera is inactive")
	expect(demo.get_node("Interface/Margin/Panel/Scroll/Controls").get_child_count() > 25, "Demo controls absent")
	demo.queue_free()
	await process_frame
	print("FINNI SMOKE ", "FAIL" if failed else "PASS")
	quit(1 if failed else 0)


## Функция `_shape`: часть поведения модуля; подробнее см. реализацию ниже.
func _shape(finni: FinniCharacter, name: StringName) -> float:
	return finni.face.mesh.get_blend_shape_value(finni.face.indices[name])
