extends SkeletonModifier3D
## Модуль: Настройка слоёв костей и безопасные операции со скелетом модели.

## Состояние `actor`: часть поведения модуля; подробнее см. реализацию ниже.
var actor: Node3D
## Состояние `skeleton`: часть поведения модуля; подробнее см. реализацию ниже.
var skeleton: Skeleton3D
## Состояние `indices`: часть поведения модуля; подробнее см. реализацию ниже.
var indices: Dictionary = {}
## Состояние `axes`: часть поведения модуля; подробнее см. реализацию ниже.
var axes: Dictionary = {}


## Функция `configure`: часть поведения модуля; подробнее см. реализацию ниже.
func configure(owner_node: Node3D, armature: Skeleton3D) -> void:
	actor = owner_node
	skeleton = armature
	for index in skeleton.get_bone_count():
		var key := skeleton.get_bone_name(index)
		indices[key] = index
		axes[key] = skeleton.get_bone_global_rest(index).basis.orthonormalized().inverse()


## Функция `_rotate`: часть поведения модуля; подробнее см. реализацию ниже.
func _rotate(name: StringName, euler: Vector3) -> void:
	if euler.length_squared() < 0.00000001:
		return
	var index: int = indices[name]
	var to_bone: Basis = axes[name]
	var local := (to_bone * Basis.from_euler(euler) * to_bone.inverse()).get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(index, (skeleton.get_bone_pose_rotation(index) * local).normalized())


## Функция `_process_modification`: часть поведения модуля; подробнее см. реализацию ниже.
func _process_modification() -> void:
	if not is_instance_valid(actor):
		return
	var p = actor.procedural
	var emotion = actor.emotions
	var look = actor.gaze
	var a = actor.animations
	var body := float(a.motion_weight())
	var wings := float(a.wing_weight())
	var is_sleeping: bool = a.base == &"sleep"
	var motion: float = body * (.40 if is_sleeping else 1.0)
	var gaze_weight := 0.14 if is_sleeping else 1.0
	var head: Vector2 = emotion.head
	var aim: Vector2 = look.gaze
	var manual_left: Vector2 = look.left
	var manual_right: Vector2 = look.right
	_rotate(&"Pelvis", Vector3(0, 0, float(p.sway) * .024 * motion))
	_rotate(&"Chest", Vector3((emotion.chest + p.breath * .026) * motion, 0, p.sway * -.024 * motion))
	_rotate(&"Neck_02", Vector3((head.x * .28 - aim.y * .26) * motion, aim.x * .19 * gaze_weight, 0))
	_rotate(&"Head", Vector3((head.x * .72 + sin(p.phase * 1.6) * p.breath * .015) * motion - aim.y * .27 * gaze_weight,
		aim.x * .36 * gaze_weight, head.y * motion + p.sway * .022 * motion))
	var left: Vector2 = (aim * .43 + manual_left) * (1.0 - actor.face.left_closed * .75) * gaze_weight
	var right: Vector2 = (aim * .43 + manual_right) * (1.0 - actor.face.right_closed * .75) * gaze_weight
	_rotate(&"Eye_L", Vector3(-clampf(left.y, -.23, .23), clampf(left.x, -.30, .30), 0))
	_rotate(&"Eye_R", Vector3(-clampf(right.y, -.23, .23), clampf(right.x, -.30, .30), 0))
	var index: int = indices[&"Chest"]
	var scale := skeleton.get_bone_pose_scale(index)
	var inhale := 1.0 + float(p.breath) * motion * .018
	skeleton.set_bone_pose_scale(index, scale * Vector3(inhale, 1.0 / (inhale * inhale), inhale))
	for i in 2:
		var suffix := "L" if i == 0 else "R"
		var side_sign := -1.0 if i == 0 else 1.0
		var lift: float = (emotion.wings[i] + p.wing[i]) * wings
		var manual: Vector3 = actor.wing_pose[i]
		var tip: Vector3 = actor.wing_tip[i]
		_rotate(StringName("Wing_%s_01" % suffix), manual + Vector3(0, 0, lift * side_sign))
		_rotate(StringName("Wing_%s_02" % suffix), Vector3(0, -manual.y * .18, lift * side_sign * .27))
		_rotate(StringName("Wing_%s_Tip" % suffix), tip + Vector3(0, p.tail * .22 * wings, lift * side_sign * -.21))
	for i in range(1, 4):
		_rotate(StringName("Crest_%02d" % i), Vector3(p.crest * (.67 + i * .16) * motion, 0, -p.tail * .24 * i))
		_rotate(StringName("Tail_%02d" % i), Vector3(p.tail * (.24 + i * .09) * motion, p.sway * -.026 * i * motion, 0))
