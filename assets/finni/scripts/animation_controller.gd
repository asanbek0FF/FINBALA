extends Node
## Модуль: Управление переходами и воспроизведением анимационных клипов Finni.

## Сигнал `clip_started`: часть поведения модуля; подробнее см. реализацию ниже.
signal clip_started(clip: StringName)
## Сигнал `clip_finished`: часть поведения модуля; подробнее см. реализацию ниже.
signal clip_finished(clip: StringName)

## Константа `BASE`: часть поведения модуля; подробнее см. реализацию ниже.
const BASE: Array[StringName] = [&"idle", &"idle_relaxed", &"idle_look_around", &"breathing", &"walk", &"run", &"sleep"]
## Константа `HELD`: часть поведения модуля; подробнее см. реализацию ниже.
const HELD: Array[StringName] = [&"sit", &"turn_left", &"turn_right", &"jump_start", &"jump_air"]
## Константа `RETURN_TO_IDLE`: часть поведения модуля; подробнее см. реализацию ниже.
const RETURN_TO_IDLE: Array[StringName] = [&"stand_up", &"wake_up", &"jump_land"]
## Константа `REACTIONS`: часть поведения модуля; подробнее см. реализацию ниже.
const REACTIONS: Array[StringName] = [&"tap_reaction", &"pet_reaction", &"celebration", &"correct_answer", &"incorrect_answer", &"achievement_unlocked", &"reward_received"]
## Константа `UPPER`: часть поведения модуля; подробнее см. реализацию ниже.
const UPPER: Array[StringName] = [&"wave_hello", &"wave_hello_left", &"wave_goodbye", &"wave_goodbye_left", &"nod_yes", &"shake_head_no", &"point_left", &"point_right", &"point_up", &"point_down", &"explain", &"talking_idle", &"talking_happy", &"listening", &"clap", &"shrug", &"hug", &"look_at_user"]
## Константа `SLOT_NAMES`: часть поведения модуля; подробнее см. реализацию ниже.
const SLOT_NAMES: Array[StringName] = [&"body", &"gesture", &"reaction", &"face"]

static var libraries: Dictionary = {}

## Состояние `player`: часть поведения модуля; подробнее см. реализацию ниже.
var player: AnimationPlayer
## Состояние `tree`: часть поведения модуля; подробнее см. реализацию ниже.
var tree: AnimationTree
## Состояние `states`: часть поведения модуля; подробнее см. реализацию ниже.
var states: AnimationNodeStateMachine
## Состояние `locomotion`: часть поведения модуля; подробнее см. реализацию ниже.
var locomotion: AnimationNodeBlendSpace1D
## Состояние `playback`: часть поведения модуля; подробнее см. реализацию ниже.
var playback: AnimationNodeStateMachinePlayback
## Состояние `selectors`: часть поведения модуля; подробнее см. реализацию ниже.
var selectors: Dictionary = {}
## Состояние `shots`: часть поведения модуля; подробнее см. реализацию ниже.
var shots: Dictionary = {}
## Состояние `base`: часть поведения модуля; подробнее см. реализацию ниже.
var base: StringName = &"idle"
## Состояние `speed`: часть поведения модуля; подробнее см. реализацию ниже.
var speed := 1.0
## Состояние `_base_clock`: часть поведения модуля; подробнее см. реализацию ниже.
var _base_clock := 0.0
## Состояние `_base_finished`: часть поведения модуля; подробнее см. реализацию ниже.
var _base_finished := false
## Состояние `_jumping`: часть поведения модуля; подробнее см. реализацию ниже.
var _jumping := false
## Состояние `_breath_amount`: часть поведения модуля; подробнее см. реализацию ниже.
var _breath_amount := 0.0


## Функция `configure`: часть поведения модуля; подробнее см. реализацию ниже.
func configure(imported: AnimationPlayer, runtime_player: AnimationPlayer, runtime_tree: AnimationTree) -> void:
	player = runtime_player
	tree = runtime_tree
	player.root_node = player.get_path_to(imported.get_node(imported.root_node))
	for library_name in imported.get_animation_library_list():
		var source_library := imported.get_animation_library(library_name)
		var key := source_library.get_instance_id()
		if not libraries.has(key):
			libraries[key] = _runtime_library(source_library)
		player.add_animation_library(library_name, libraries[key])
	imported.active = false
	_build_graph()
	reset()


## Функция `_runtime_library`: часть поведения модуля; подробнее см. реализацию ниже.
func _runtime_library(source: AnimationLibrary) -> AnimationLibrary:
	var library := AnimationLibrary.new()
	for clip in source.get_animation_list():
		var animation := source.get_animation(clip).duplicate() as Animation
		if clip in BASE or clip in [&"dance", &"talking_idle", &"talking_happy"]:
			animation.loop_mode = Animation.LOOP_LINEAR
		if clip in [&"dance", &"talking_idle", &"talking_happy"]:
			var overlay := animation.duplicate() as Animation
			overlay.loop_mode = Animation.LOOP_NONE
			library.add_animation(StringName(String(clip) + "_once"), overlay)
		library.add_animation(clip, animation)
	return library


## Функция `_node`: часть поведения модуля; подробнее см. реализацию ниже.
func _node(clip: StringName) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = clip
	return node


## Функция `_build_graph`: часть поведения модуля; подробнее см. реализацию ниже.
func _build_graph() -> void:
	tree.anim_player = tree.get_path_to(player)
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var graph := AnimationNodeBlendTree.new()
	states = AnimationNodeStateMachine.new()
	var base_states := BASE + HELD + RETURN_TO_IDLE
	for i in base_states.size():
		states.add_node(base_states[i], _node(base_states[i]), Vector2(225 + 195 * (i % 5), 90 + 125 * floori(float(i) / 5)))
	locomotion = AnimationNodeBlendSpace1D.new()
	locomotion.min_space = 0.0
	locomotion.max_space = 2.0
	locomotion.add_blend_point(_node(&"idle"), 0.0, -1, &"idle")
	locomotion.add_blend_point(_node(&"walk"), 1.0, -1, &"walk")
	locomotion.add_blend_point(_node(&"run"), 2.0, -1, &"run")
	states.add_node(&"locomotion", locomotion, Vector2(410, 340))
	base_states.append(&"locomotion")
	for from in base_states:
		for to in base_states:
			if from == to:
				continue
			var transition := AnimationNodeStateMachineTransition.new()
			transition.xfade_time = 0.10 if from in HELD or to in RETURN_TO_IDLE else 0.22
			states.add_transition(from, to, transition)
	graph.add_node(&"base", states, Vector2(0, 0))
	var root := player.get_node(player.root_node)
	var skeleton := root.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var bone_path := root.get_path_to(skeleton)
	var additive := AnimationNodeAdd2.new()
	additive.filter_enabled = true
	additive.set_filter_path(NodePath("%s:Chest" % bone_path), true)
	graph.add_node(&"add_breath", additive, Vector2(170, 0))
	graph.add_node(&"breath_clip", _node(&"breathing"), Vector2(0, 170))
	graph.connect_node(&"add_breath", 0, &"base")
	graph.connect_node(&"add_breath", 1, &"breath_clip")
	var prior: StringName = &"add_breath"
	for i in SLOT_NAMES.size():
		var slot := SLOT_NAMES[i]
		var selector := _node(&"idle")
		selectors[slot] = selector
		var shot := AnimationNodeOneShot.new()
		shot.fadein_time = .035 if slot == &"face" else .11
		shot.fadeout_time = .055 if slot == &"face" else .17
		if slot == &"gesture" or slot == &"face":
			shot.filter_enabled = true
			if slot == &"gesture":
				for bone_index in skeleton.get_bone_count():
					var bone := String(skeleton.get_bone_name(bone_index))
					if bone.begins_with("Wing_") or bone.begins_with("Shoulder_") or bone.begins_with("Neck_") or bone.begins_with("Eye") or bone.begins_with("Crest") or bone == "Head":
						shot.set_filter_path(NodePath("%s:%s" % [bone_path, bone]), true)
			for clip in player.get_animation_list():
				var animation := player.get_animation(clip)
				for track in animation.get_track_count():
					var path := animation.track_get_path(track)
					if animation.track_get_type(track) == Animation.TYPE_BLEND_SHAPE and (slot == &"gesture" or String(path).ends_with(":blink_both")):
						shot.set_filter_path(path, true)
		graph.add_node(slot, shot, Vector2(245 * (i + 1), 0))
		var source := StringName(String(slot) + "_clip")
		graph.add_node(source, selector, Vector2(245 * i, 165))
		graph.connect_node(slot, 0, prior)
		graph.connect_node(slot, 1, source)
		prior = slot
	var time_scale := AnimationNodeTimeScale.new()
	graph.add_node(&"speed", time_scale, Vector2(245 * (SLOT_NAMES.size() + 1), 0))
	graph.connect_node(&"speed", 0, prior)
	graph.connect_node(&"output", 0, &"speed")
	tree.tree_root = graph
	tree.active = true
	tree.set("parameters/speed/scale", speed)
	playback = tree.get("parameters/base/playback") as AnimationNodeStateMachinePlayback


## Функция `clips`: часть поведения модуля; подробнее см. реализацию ниже.
func clips() -> PackedStringArray:
	return player.get_animation_list()


## Функция `play`: часть поведения модуля; подробнее см. реализацию ниже.
func play(clip: StringName) -> bool:
	if not player.has_animation(clip) or clip == &"RESET" or String(clip).ends_with("_once"):
		return false
	if clip in BASE or clip in HELD or clip in RETURN_TO_IDLE:
		_jumping = false
		_set_base(clip)
		return true
	if clip in [&"blink", &"double_blink"]:
		return _fire(clip, &"face")
	var slot: StringName = &"reaction" if clip in REACTIONS else (&"gesture" if clip in UPPER else &"body")
	return _fire(clip, slot)


## Функция `_set_base`: часть поведения модуля; подробнее см. реализацию ниже.
func _set_base(clip: StringName) -> void:
	if base == clip and not _base_finished:
		return
	if base != &"" and not _base_finished:
		clip_finished.emit(base)
	var restart := base == clip
	base = clip
	_base_clock = 0.0
	_base_finished = false
	if restart:
		playback.start(clip)
	else:
		playback.travel(clip)
	clip_started.emit(clip)


## Функция `_fire`: часть поведения модуля; подробнее см. реализацию ниже.
func _fire(clip: StringName, slot: StringName) -> bool:
	var previous: StringName = shots.get(slot, &"")
	if previous != &"":
		clip_finished.emit(previous)
	var selected: StringName = clip
	var finite := StringName(String(clip) + "_once")
	if player.has_animation(finite):
		selected = finite
	var selector: AnimationNodeAnimation = selectors[slot]
	selector.animation = selected
	shots[slot] = clip
	tree.set("parameters/%s/request" % slot, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	clip_started.emit(clip)
	return true


## Функция `set_locomotion`: часть поведения модуля; подробнее см. реализацию ниже.
func set_locomotion(amount: float) -> void:
	tree.set("parameters/base/locomotion/blend_position", clampf(amount, 0.0, 2.0))
	_set_base(&"locomotion")


## Функция `set_speed`: часть поведения модуля; подробнее см. реализацию ниже.
func set_speed(value: float) -> void:
	speed = clampf(value, 0.1, 3.0)
	tree.set("parameters/speed/scale", speed)


## Функция `play_jump`: часть поведения модуля; подробнее см. реализацию ниже.
func play_jump() -> void:
	_jumping = true
	_set_base(&"jump_start")


## Функция `advance`: часть поведения модуля; подробнее см. реализацию ниже.
func advance(delta: float, additive_breath: bool) -> void:
	var breath := .22 if additive_breath and base in [&"idle", &"idle_relaxed", &"idle_look_around", &"sleep"] else 0.0
	_breath_amount = lerpf(_breath_amount, breath, 1.0 - exp(-delta * 7.0))
	tree.set("parameters/add_breath/add_amount", _breath_amount)
	tree.advance(delta)
	for slot in SLOT_NAMES:
		if shots.has(slot) and not bool(tree.get("parameters/%s/active" % slot)):
			var clip: StringName = shots[slot]
			shots.erase(slot)
			clip_finished.emit(clip)
	_base_clock += delta * speed
	if not _base_finished and (base in HELD or base in RETURN_TO_IDLE) and _base_clock >= player.get_animation(base).length:
		_base_finished = true
		clip_finished.emit(base)
		if _jumping and base == &"jump_start":
			_set_base(&"jump_air")
		elif _jumping and base == &"jump_air":
			_set_base(&"jump_land")
		elif base in RETURN_TO_IDLE:
			_jumping = false
			_set_base(&"idle")


## Функция `motion_weight`: часть поведения модуля; подробнее см. реализацию ниже.
func motion_weight() -> float:
	if shots.has(&"reaction"):
		return 0.12
	if shots.has(&"body") or base in [&"walk", &"run", &"locomotion"]:
		return 0.35
	return 1.0


## Функция `wing_weight`: часть поведения модуля; подробнее см. реализацию ниже.
func wing_weight() -> float:
	return motion_weight() * (0.30 if shots.has(&"gesture") else 1.0)


## Функция `reset`: часть поведения модуля; подробнее см. реализацию ниже.
func reset() -> void:
	for slot in SLOT_NAMES:
		tree.set("parameters/%s/request" % slot, AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	shots.clear()
	_base_finished = false
	_base_clock = 0.0
	_jumping = false
	_breath_amount = 0.0
	tree.set("parameters/add_breath/add_amount", 0.0)
	base = &"idle"
	playback.start(base)
	tree.advance(0.0)
