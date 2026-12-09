extends SceneTree
## Модуль: Проверка рендеринга и корректности сценовых ресурсов Finni.

## Константа `DEMO`: часть поведения модуля; подробнее см. реализацию ниже.
const DEMO = preload("res://assets/finni/demo/FinniDemo.tscn")
## Константа `GREETING`: часть поведения модуля; подробнее см. реализацию ниже.
const GREETING = preload("res://assets/finni/demo/finni_greeting.wav")


## Функция `_initialize`: часть поведения модуля; подробнее см. реализацию ниже.
func _initialize() -> void:
	run.call_deferred()


## Функция `run`: часть поведения модуля; подробнее см. реализацию ниже.
func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Render check requires a real display driver")
		quit(1)
		return
	var scene := DEMO.instantiate()
	root.add_child(scene)
	var actor := scene.get_node("Finni") as FinniCharacter
	actor.idle_reactions = false
	actor.set_procedural_animation_enabled(false)
	for frame in 8:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var size := image.get_size()
	if image.is_empty() or size.x < 400 or size.y < 300:
		push_error("The viewport did not render")
		quit(1)
		return
	var brown_samples := 0
	var yellow_samples := 0
	for y in range(size.y / 2, size.y * 93 / 100, 5):
		for x in range(size.x * 42 / 100, size.x * 78 / 100, 5):
			var c := image.get_pixel(x, y)
			if c.r > c.g * 1.22 and c.g > c.b * 1.09:
				if c.g > .45 and c.b < c.g * .76:
					yellow_samples += 1
				elif c.r > .16 and c.r < .77:
					brown_samples += 1
	if brown_samples < 150 or yellow_samples < 45:
		push_error("The runtime palette is missing: brown=%s yellow=%s" % [brown_samples, yellow_samples])
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		image.save_png(args[0])
	var t0 := Time.get_ticks_usec()
	for frame in 70:
		await RenderingServer.frame_post_draw
	print("FINNI RENDER ", RenderingServer.get_current_rendering_method(), " ",
		RenderingServer.get_video_adapter_name(), ", ", size, ", ",
		snappedf((Time.get_ticks_usec() - t0) / 70000.0, .1), " ms/frame over 70 frames")
	actor.set_process(false)
	actor.set_emotion(&"happy", .8)
	actor.set_mouth_open(.8)
	actor.wave(&"right")
	actor.look_at_target(Vector3(4, 2.7, 5))
	actor.set_wing_pose(&"left", Vector3(0, -.35, -.3))
	for frame in 45:
		actor.advance_animation(1.0 / 60.0)
		await process_frame
	await RenderingServer.frame_post_draw
	var pose := root.get_texture().get_image()
	if not args.is_empty() and args.size() > 1:
		pose.save_png(args[1])
	var response := 0
	for y in range(size.y / 5, size.y * 4 / 5, 5):
		for x in range(size.x / 3, size.x * 5 / 6, 5):
			var a := image.get_pixel(x, y)
			var b := pose.get_pixel(x, y)
			if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > .17:
				response += 1
	if response < 150:
		push_error("Rendered pose did not change sufficiently")
		quit(1)
		return
	actor.reset_pose()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = root.get_camera_3d().unproject_position(actor.to_global(Vector3(0, 1.5, 0)))
	root.push_input(click, true)
	for frame in 4:
		await physics_frame
	if actor.animations.shots.get(&"reaction") != &"tap_reaction":
		push_error("Area3D picking did not trigger the tap reaction")
		quit(1)
		return
	actor.lip_sync.audio.volume_db = -80.0
	actor.set_process(true)
	if not actor.speak("Привет! Я Фини.", GREETING) or not actor.lip_sync.audio.playing:
		push_error("Demo audio did not start")
		quit(1)
		return
	await create_timer(GREETING.get_length() + .7).timeout
	if actor.lip_sync.active:
		push_error("Lip sync continued after the recording ended")
		quit(1)
		return
	print("FINNI RENDER PASS, changed pixel samples ", response)
	quit()
