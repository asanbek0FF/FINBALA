class_name FinniCharacter
extends Node3D

signal animation_started(clip: StringName)
signal animation_finished(clip: StringName)
signal emotion_changed(emotion: StringName, intensity: float)
signal speech_started(text: String)
signal speech_finished

const AnimationController = preload("res://assets/finni/scripts/animation_controller.gd")
const FacialController = preload("res://assets/finni/scripts/facial_controller.gd")
const EmotionController = preload("res://assets/finni/scripts/emotion_controller.gd")
const LookAtController = preload("res://assets/finni/scripts/look_at_controller.gd")
const ProceduralController = preload("res://assets/finni/scripts/procedural_animation.gd")
const LipSyncController = preload("res://assets/finni/scripts/lip_sync_controller.gd")
const InteractionController = preload("res://assets/finni/scripts/interaction_controller.gd")
const BoneLayers = preload("res://assets/finni/scripts/bone_layers.gd")

@export_enum("Low", "Medium", "High") var animation_quality := 2
@export var pause_offscreen := true
@export var idle_reactions := true

@onready var animations: AnimationController = $AnimationController
@onready var face: FacialController = $FacialAnimationController
@onready var emotions: EmotionController = $EmotionController
@onready var gaze: LookAtController = $LookAtController
@onready var procedural: ProceduralController = $ProceduralAnimationController
@onready var lip_sync: LipSyncController = $LipSyncController
@onready var interaction: InteractionController = $InteractionController
@onready var render_visibility: VisibleOnScreenNotifier3D = $Visibility

var skeleton: Skeleton3D
var wing_pose: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var wing_tip: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _wing_target: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _tip_target: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _bone_layers: SkeletonModifier3D
var _mouth_target := 0.0
var _quality_accumulator := 0.0


func _ready() -> void:
	var imported_player := $Model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	skeleton = $Model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var face_mesh: MeshInstance3D
	for mesh in $Model.find_children("*", "MeshInstance3D", true, false):
		if mesh.get_blend_shape_count() > 0:
			face_mesh = mesh
			break
	face.configure(face_mesh)
	animations.configure(imported_player, $AnimationPlayer, $AnimationTree)
	animations.clip_started.connect(func(clip: StringName) -> void: animation_started.emit(clip))
	animations.clip_finished.connect(func(clip: StringName) -> void: animation_finished.emit(clip))
	lip_sync.configure($AudioStreamPlayer3D)
	lip_sync.speech_started.connect(func(text: String) -> void: speech_started.emit(text))
	lip_sync.speech_finished.connect(func() -> void: speech_finished.emit())
	interaction.configure($InteractionArea)
	interaction.tapped.connect(func() -> void: react_to_touch())
	interaction.petted.connect(func() -> void: react_to_touch(true))
	interaction.idle_timeout.connect(_idle_reaction)
	var layers := BoneLayers.new()
	layers.name = "FinniBoneLayers"
	layers.configure(self, skeleton)
	skeleton.add_child(layers)
	_bone_layers = layers
	reset_pose()


func _process(delta: float) -> void:
	var on_screen := is_visible_in_tree() and (DisplayServer.get_name() == "headless" or render_visibility.is_on_screen())
	var paused := pause_offscreen and not on_screen
	if _bone_layers.active == paused:
		_bone_layers.active = not paused
	if paused:
		_quality_accumulator = 0.0
		lip_sync.advance(delta)
		return
	_quality_accumulator += delta
	var quality_rate := 0.0 if animation_quality == 2 else (1.0 / 30.0 if animation_quality == 1 else 1.0 / 20.0)
	if _quality_accumulator + .00001 < quality_rate:
		return
	var step := _quality_accumulator
	_quality_accumulator = 0.0
	advance_animation(step)


func advance_animation(delta: float) -> void:
	procedural.quality = animation_quality as ProceduralController.Quality
	emotions.advance(delta)
	procedural.update_motion(delta, emotions.tempo, emotions.blink_interval, emotions.head + gaze.gaze, lip_sync.active)
	gaze.update_look(delta, self, emotions.gaze, procedural.micro)
	lip_sync.advance(delta)
	var mix := 1.0 - exp(-delta * 11.0)
	face.mouth = lerpf(face.mouth, _mouth_target, mix)
	for i in 2:
		wing_pose[i] = wing_pose[i].lerp(_wing_target[i], mix)
		wing_tip[i] = wing_tip[i].lerp(_tip_target[i], mix)
	face.clear_imported_pose()
	animations.advance(delta, procedural.enabled)
	face.compose(delta, emotions.face, procedural.blink_amount, lip_sync.weights)
	if idle_reactions and procedural.enabled and animations.base == &"idle" and animations.shots.is_empty() and not lip_sync.active:
		interaction.tick(delta)


func play_animation(clip: StringName) -> bool:
	interaction.register_activity()
	return animations.play(clip)


func get_animation_names() -> PackedStringArray:
	var names := PackedStringArray()
	for clip in animations.clips():
		if clip != "RESET" and not clip.ends_with("_once"):
			names.append(clip)
	return names


func jump() -> void:
	interaction.register_activity()
	animations.play_jump()


func set_locomotion(amount: float) -> void:
	animations.set_locomotion(amount)


func set_animation_speed(multiplier: float) -> void:
	animations.set_speed(multiplier)


func set_emotion(emotion: StringName, intensity: float = 1.0) -> bool:
	if not emotions.select(emotion, intensity):
		return false
	emotion_changed.emit(emotions.current, emotions.intensity)
	return true


func get_emotions() -> PackedStringArray:
	var names := PackedStringArray()
	for key in EmotionController.PROFILES:
		names.append(String(key))
	return names


func look_at_target(target_position: Vector3) -> void:
	gaze.world_target = target_position
	gaze.world_enabled = true
	gaze.target_node = null


func look_at_object(target: Node3D) -> void:
	gaze.target_node = target
	gaze.world_enabled = false


func clear_look_target() -> void:
	gaze.world_enabled = false
	gaze.target_node = null


func follow_cursor(enabled: bool) -> void:
	gaze.cursor_enabled = enabled


func follow_camera(enabled: bool) -> void:
	gaze.camera_enabled = enabled


func set_eye_direction(side: StringName, direction: Vector2) -> bool:
	var index := _side_index(side)
	var bounded := direction.clamp(Vector2(-.30, -.23), Vector2(.30, .23))
	if index == 0:
		gaze.left = bounded
	elif index == 1:
		gaze.right = bounded
	return index >= 0


func blink(double_blink: bool = false) -> void:
	procedural.trigger_blink(Vector2.ONE, 2 if double_blink else 1)


func wink(side: StringName) -> bool:
	var index := _side_index(side)
	if index < 0:
		return false
	procedural.trigger_blink(Vector2(1.0, 0.0) if index == 0 else Vector2(0.0, 1.0))
	return true


func wave(side: StringName = &"right") -> bool:
	var index := _side_index(side)
	if index < 0:
		return false
	return play_animation(&"wave_hello_left" if index == 0 else &"wave_hello")


func speak(text: String, stream: AudioStream = null, cues: Array[Dictionary] = []) -> bool:
	interaction.register_activity()
	return lip_sync.speak(text, stream, cues)


func set_mouth_open(amount: float) -> void:
	_mouth_target = clampf(amount, 0.0, 1.0)


func set_expression(expression: StringName, amount: float) -> bool:
	return face.set_expression(expression, amount)


func set_wing_pose(side: StringName, wing_rotation: Vector3) -> bool:
	var index := _side_index(side)
	if index < 0:
		return false
	_wing_target[index] = wing_rotation.clamp(Vector3(-.82, -1.2, -1.3), Vector3(.82, 1.2, 1.3))
	return true


func set_wing_tip(side: StringName, tip_rotation: Vector3) -> bool:
	var index := _side_index(side)
	if index < 0:
		return false
	_tip_target[index] = tip_rotation.clamp(Vector3(-.70, -.70, -.82), Vector3(.70, .70, .82))
	return true


func react_to_touch(petting: bool = false) -> void:
	play_animation(&"pet_reaction" if petting else &"tap_reaction")
	if petting:
		set_emotion(&"happy", .5)


func celebrate() -> void:
	play_animation(&"celebration")


func reset_pose() -> void:
	animations.reset()
	face.reset()
	emotions.reset()
	procedural.reset()
	gaze.reset()
	lip_sync.stop()
	interaction.register_activity()
	_mouth_target = 0.0
	wing_pose = [Vector3.ZERO, Vector3.ZERO]
	wing_tip = [Vector3.ZERO, Vector3.ZERO]
	_wing_target = [Vector3.ZERO, Vector3.ZERO]
	_tip_target = [Vector3.ZERO, Vector3.ZERO]


func set_procedural_animation_enabled(enabled: bool) -> void:
	procedural.enabled = enabled


func _side_index(side: StringName) -> int:
	match String(side).to_lower():
		"left", "l": return 0
		"right", "r": return 1
		_: return -1


func _idle_reaction() -> void:
	play_animation(&"look_at_user" if fmod(procedural.phase, 3.0) > 1.5 else &"curious")

