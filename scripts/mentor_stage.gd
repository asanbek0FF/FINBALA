extends SubViewportContainer
## Модуль: Визуальная сцена наставника и анимационных реплик урока.

## Сигнал `greeted`: часть поведения модуля; подробнее см. реализацию ниже.
signal greeted

## Константа `INK`: часть поведения модуля; подробнее см. реализацию ниже.
const INK := Color("#443148")
## Константа `HAIR`: часть поведения модуля; подробнее см. реализацию ниже.
const HAIR := Color("#533044")
## Константа `SKIN`: часть поведения модуля; подробнее см. реализацию ниже.
const SKIN := Color("#efab7c")
## Константа `SLEEVE`: часть поведения модуля; подробнее см. реализацию ниже.
const SLEEVE := Color("#ffe5ad")
## Константа `VEST`: часть поведения модуля; подробнее см. реализацию ниже.
const VEST := Color("#426247")
## Константа `GREEN`: часть поведения модуля; подробнее см. реализацию ниже.
const GREEN := Color("#199c49")
## Константа `EYE`: часть поведения модуля; подробнее см. реализацию ниже.
const EYE := Color("#3f293b")

## Состояние `rig`: часть поведения модуля; подробнее см. реализацию ниже.
var rig: Node3D
## Состояние `pivot`: часть поведения модуля; подробнее см. реализацию ниже.
var pivot: Node3D
## Состояние `head`: часть поведения модуля; подробнее см. реализацию ниже.
var head: Node3D
## Состояние `torso`: часть поведения модуля; подробнее см. реализацию ниже.
var torso: Node3D
## Состояние `arms`: часть поведения модуля; подробнее см. реализацию ниже.
var arms: Array[Node3D] = []
## Состояние `elbows`: часть поведения модуля; подробнее см. реализацию ниже.
var elbows: Array[Node3D] = []
## Состояние `feet`: часть поведения модуля; подробнее см. реализацию ниже.
var feet: Array[Node3D] = []
## Состояние `eyes`: часть поведения модуля; подробнее см. реализацию ниже.
var eyes: Array[Node3D] = []
## Состояние `tie`: часть поведения модуля; подробнее см. реализацию ниже.
var tie: Node3D
## Состояние `tie_eyes`: часть поведения модуля; подробнее см. реализацию ниже.
var tie_eyes: Array[Node3D] = []
## Состояние `mouth`: часть поведения модуля; подробнее см. реализацию ниже.
var mouth: MeshInstance3D
## Состояние `camera`: часть поведения модуля; подробнее см. реализацию ниже.
var camera: Camera3D
## Состояние `materials`: часть поведения модуля; подробнее см. реализацию ниже.
var materials: Dictionary = {}
## Состояние `reduced`: часть поведения модуля; подробнее см. реализацию ниже.
var reduced := false
## Состояние `dragging`: часть поведения модуля; подробнее см. реализацию ниже.
var dragging := false
## Состояние `target_yaw`: часть поведения модуля; подробнее см. реализацию ниже.
var target_yaw := 0.0
## Состояние `yaw`: часть поведения модуля; подробнее см. реализацию ниже.
var yaw := 0.0
## Состояние `moved`: часть поведения модуля; подробнее см. реализацию ниже.
var moved := false
## Состояние `clock`: часть поведения модуля; подробнее см. реализацию ниже.
var clock := 0.0
## Состояние `age`: часть поведения модуля; подробнее см. реализацию ниже.
var age := 2.0
## Состояние `gesture`: часть поведения модуля; подробнее см. реализацию ниже.
var gesture := "idle"
## Состояние `speaking`: часть поведения модуля; подробнее см. реализацию ниже.
var speaking := 0.0


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	stretch = true
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_DRAG
	tooltip_text = "Потяни в сторону, чтобы повернуть наставницу. Нажми, чтобы поздороваться."
	accessibility_name = "Наставница. Перетащи, чтобы повернуть."
	var viewport := SubViewport.new()
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_2X
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(viewport)
	pivot = joint(viewport, Vector3(0, 2.22, 0))
	rig = joint(pivot, Vector3(0, -2.22, 0))
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	viewport.add_child(camera)
	camera.position = Vector3(0, 3.95, 10)
	camera.look_at(Vector3(0, 2.46, 0))
	camera.current = true
	resized.connect(fit_camera)
	fit_camera()
	var studio := DirectionalLight3D.new()
	viewport.add_child(studio)
	studio.rotation_degrees = Vector3(-32, 28, 0)
	studio.light_energy = 1.23
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("#fff1d9")
	environment.environment.ambient_light_energy = 0.77
	viewport.add_child(environment)
	build_model()


## Функция `fit_camera`: часть поведения модуля; подробнее см. реализацию ниже.
func fit_camera() -> void:
	camera.size = maxf(5.07, 3.4 / maxf(0.1, size.x / maxf(1.0, size.y)))


## Функция `set_reduced_motion`: часть поведения модуля; подробнее см. реализацию ниже.
func set_reduced_motion(value: bool) -> void:
	reduced = value


## Функция `speak`: часть поведения модуля; подробнее см. реализацию ниже.
func speak(duration: float) -> void:
	speaking = maxf(0.0, duration)


## Функция `react`: часть поведения модуля; подробнее см. реализацию ниже.
func react(kind: String) -> void:
	gesture = kind
	age = 0.0


## Функция `_gui_input`: часть поведения модуля; подробнее см. реализацию ниже.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		if dragging:
			moved = false
		elif not moved:
			target_yaw = snappedf(target_yaw, TAU)
			react("hello")
			greeted.emit()
		accept_event()
	elif event is InputEventMouseMotion and dragging and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		moved = moved or absf(event.relative.x) > 1.0
		target_yaw += event.relative.x * 0.017
		accept_event()


## Функция `build_model`: часть поведения модуля; подробнее см. реализацию ниже.
func build_model() -> void:
	torso = joint(rig, Vector3(0, 1.86, 0))
	shape(torso, Vector3(0, 0.22, 0), Vector3(0.69, 0.83, 0.39), VEST)
	shape(torso, Vector3(0, -0.43, 0), Vector3(0.68, 0.39, 0.37), Color("#2e4350"))
	shape(torso, Vector3(0, 0.95, 0.02), Vector3(0.25, 0.29, 0.25), SKIN)
	shape(torso, Vector3(0, -0.05, 0.365), Vector3(0.56, 0.13, 0.055), Color("#d69556"), false)
	for side in [-1, 1]:
		var collar := shape(torso, Vector3(side * 0.185, 0.72, 0.38), Vector3(0.21, 0.15, 0.07), SLEEVE)
		collar.rotation.z = side * 0.30
		var arm := joint(torso, Vector3(side * 0.58, 0.63, 0.0))
		arms.append(arm)
		shape(arm, Vector3(0, -0.28, 0), Vector3(0.225, 0.43, 0.23), SLEEVE)
		var elbow := joint(arm, Vector3(0, -0.63, 0.0))
		elbows.append(elbow)
		shape(elbow, Vector3(0, -0.21, 0), Vector3(0.19, 0.31, 0.18), SLEEVE)
		shape(elbow, Vector3(0, -0.37, 0.02), Vector3(0.20, 0.105, 0.19), VEST)
		shape(elbow, Vector3(0, -0.50, 0.04), Vector3(0.19, 0.19, 0.18), SKIN)
		shape(elbow, Vector3(-side * 0.14, -0.51, 0.12), Vector3(0.08, 0.13, 0.09), SKIN, false)
		var leg := joint(torso, Vector3(side * 0.29, -0.45, 0.0))
		feet.append(leg)
		shape(leg, Vector3(0, -0.51, 0), Vector3(0.26, 0.60, 0.27), Color("#354952"))
		shape(leg, Vector3(0, -1.12, 0.12), Vector3(0.27, 0.19, 0.42), Color("#b97b56"))
		shape(leg, Vector3(0, -1.23, 0.13), Vector3(0.29, 0.08, 0.44), Color("#ffe1b2"), false)
	tie = joint(torso, Vector3(0, 0.69, 0.44))
	build_tie()
	head = joint(torso, Vector3(0, 1.03, 0.02))
	shape(head, Vector3(0, 0.72, -0.12), Vector3(0.88, 0.91, 0.69), HAIR)
	shape(head, Vector3(0, 0.65, 0.14), Vector3(0.76, 0.78, 0.60), SKIN)
	for side in [-1, 1]:
		shape(head, Vector3(side * 0.74, 0.62, 0.12), Vector3(0.16, 0.23, 0.15), SKIN)
		shape(head, Vector3(side * 0.77, 0.43, 0.23), Vector3(0.062, 0.072, 0.051), Color("#ffdc83"))
		shape(head, Vector3(side * 0.52, 0.41, 0.57), Vector3(0.14, 0.073, 0.068), Color("#ea816a"), false)
		var eye := joint(head, Vector3(side * 0.283, 0.70, 0.654))
		eyes.append(eye)
		shape(eye, Vector3.ZERO, Vector3(0.182, 0.222, 0.10), Color("#fff9ee"))
		shape(eye, Vector3(0.024, -0.024, 0.084), Vector3(0.091, 0.132, 0.049), EYE, false)
		shape(eye, Vector3(0.051, 0.025, 0.127), Vector3(0.033, 0.047, 0.023), Color.WHITE, false)
		var brow := shape(head, Vector3(side * 0.29, 0.985, 0.63), Vector3(0.162, 0.041, 0.053), HAIR, false)
		brow.rotation.z = side * 0.10
	shape(head, Vector3(0, 0.51, 0.73), Vector3(0.106, 0.075, 0.105), Color("#ef9b76"), false)
	mouth = shape(head, Vector3(0, 0.31, 0.64), Vector3(0.139, 0.075, 0.049), EYE, false)
	shape(mouth, Vector3(0, -0.35, 0.60), Vector3(0.49, 0.22, 0.21), Color("#f7958f"), false)
	var fringe := shape(head, Vector3(-0.31, 1.125, 0.52), Vector3(0.53, 0.245, 0.295), HAIR)
	fringe.rotation.z = 0.34
	var short_fringe := shape(head, Vector3(0.41, 1.12, 0.47), Vector3(0.39, 0.25, 0.28), HAIR)
	short_fringe.rotation.z = -0.62
	var pony := shape(head, Vector3(0.72, 0.83, -0.29), Vector3(0.34, 0.62, 0.32), HAIR)
	pony.rotation.z = 0.27
	var clip := shape(head, Vector3(-0.57, 1.12, 0.67), Vector3(0.15, 0.048, 0.042), GREEN, false)
	clip.rotation.z = 0.49


## Функция `build_tie`: часть поведения модуля; подробнее см. реализацию ниже.
func build_tie() -> void:
	shape(tie, Vector3(0, -0.045, 0.018), Vector3(0.156, 0.119, 0.083), Color("#16834c"))
	var points := [Vector3(-0.102, -0.105, 0.031), Vector3(-0.219, -0.51, 0.053),
		Vector3(0, -0.692, 0.051), Vector3(0.219, -0.51, 0.053), Vector3(0.102, -0.105, 0.031)]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in range(1, points.size() - 1):
		for vertex in [points[0], points[index], points[index + 1]]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	var front := MeshInstance3D.new()
	front.mesh = surface.commit()
	front.material_override = pigment(GREEN)
	tie.add_child(front)
	for side in [-1, 1]:
		var eye := joint(tie, Vector3(side * 0.086, -0.407, 0.061))
		tie_eyes.append(eye)
		shape(eye, Vector3.ZERO, Vector3(0.075, 0.088, 0.029), Color("#fbffef"), false)
		shape(eye, Vector3(-side * 0.012, 0, 0.026), Vector3(0.034, 0.049, 0.015), Color("#18312a"), false)
	shape(tie, Vector3(0, -0.538, 0.064), Vector3(0.041, 0.031, 0.024), Color("#18503a"), false)


## Функция `joint`: часть поведения модуля; подробнее см. реализацию ниже.
func joint(parent: Node, position_3d: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = position_3d
	parent.add_child(node)
	return node


## Функция `shape`: часть поведения модуля; подробнее см. реализацию ниже.
func shape(parent: Node, position_3d: Vector3, radius: Vector3, color: Color, outline: bool = true) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radial_segments = 28
	ball.rings = 14
	ball.radius = 1.0
	ball.height = 2.0
	node.mesh = ball
	node.scale = radius
	node.position = position_3d
	node.material_override = pigment(color)
	parent.add_child(node)
	if outline:
		var silhouette := MeshInstance3D.new()
		silhouette.mesh = ball
		silhouette.scale = Vector3.ONE + Vector3(0.024 / radius.x, 0.024 / radius.y, 0.024 / radius.z)
		silhouette.material_override = pigment(INK, true)
		node.add_child(silhouette)
	return node


## Функция `pigment`: часть поведения модуля; подробнее см. реализацию ниже.
func pigment(color: Color, outline: bool = false) -> Material:
	var key := color.to_html() + ("-edge" if outline else "")
	if materials.has(key):
		return materials[key]
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 0.96
	paint.cull_mode = BaseMaterial3D.CULL_FRONT if outline else BaseMaterial3D.CULL_DISABLED
	paint.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	paint.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if outline:
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materials[key] = paint
	return paint


## Функция `_process`: часть поведения модуля; подробнее см. реализацию ниже.
func _process(delta: float) -> void:
	clock += delta
	age += delta
	speaking = maxf(0.0, speaking - delta)
	yaw = lerpf(yaw, target_yaw, 1.0 - exp(-delta * 15.0))
	var jump := 0.0
	var twist := 0.0
	var flip := 0.0
	var lift := 0.0
	var wave := 0.0
	var pitch := 0.0
	var mouth_open := 0.0
	var t := clampf(age / 1.42, 0.0, 1.0)
	var beat := sin(t * PI)
	var zoom_out := 0.0
	if not reduced:
		match gesture:
			"first_try", "correct", "achievement", "level", "finish":
				var major := gesture in ["achievement", "level", "finish"]
				var p := smoothstep(0.18, 0.87, t)
				jump = beat * (0.74 if major else 0.42)
				lift = beat * (2.68 if major else 2.44)
				flip = TAU * p if gesture in ["level", "finish"] else 0.0
				twist = TAU * p if gesture == "achievement" else 0.0
				zoom_out = beat * 0.58 if major else beat * 0.25
				mouth_open = beat
			"correct_retry", "recover":
				lift = beat * 0.85
				jump = beat * 0.20
				pitch = sin(t * TAU * 2.0) * beat * 0.16
			"wrong_first", "wrong_second", "reassure":
				pitch = sin(t * TAU) * beat * 0.17
				wave = beat * (0.67 if gesture == "wrong_first" else 1.05)
			"hello", "start":
				wave = beat * (1.88 + sin(age * 16.0) * 0.31)
			"think":
				pitch = -beat * 0.14
				wave = beat * 0.82
	pivot.position.y = 2.22 + jump + sin(clock * 2.4) * (0.019 if not reduced else 0.0)
	pivot.rotation = Vector3(flip, yaw + twist + (sin(clock * 0.6) * 0.075 if not reduced else 0.0), 0)
	camera.size = lerpf(camera.size, maxf(5.07, 3.4 / maxf(0.1, size.x / maxf(1.0, size.y))) + zoom_out,
		1.0 - exp(-delta * 12.0))
	head.rotation = Vector3(pitch, 0, sin(clock * 1.5) * (0.026 if not reduced else 0.0))
	tie.rotation.x = sin(clock * 3.7) * (0.043 + jump * 0.3) if not reduced else 0.0
	for i in range(2):
		var side := -1.0 if i == 0 else 1.0
		arms[i].rotation.z = side * (0.24 + lift + (wave if i == 1 else 0.0))
		elbows[i].rotation.z = side * (0.13 + beat * (wave + lift) * 0.08)
		feet[i].rotation.x = side * jump * 0.53
		var blink := maxf(0.14, absf(fmod(clock + i * 0.012, 4.33) - 0.11) * 13.0)
		eyes[i].scale.y = minf(1.0, blink)
		tie_eyes[i].scale.y = minf(1.0, blink + 0.16)
	mouth.scale.y = lerpf(0.060, 0.135, maxf(mouth_open, absf(sin(clock * 13.0)) * 0.68 if speaking > 0.0 else 0.0))
