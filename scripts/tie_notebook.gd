extends Control

const UI = preload("res://scripts/arcade_ui.gd")
const Tie = preload("res://scripts/tie_face.gd")
const Topics = preload("res://scripts/tie_story_sticker.gd")
const FilmStage = preload("res://scripts/tie_cartoon_stage.gd")
const Backdrop = preload("res://scripts/tie_notebook_backdrop.gdshader")
const PAPER_SIZE := Vector2(1160, 716)
const INK := Color("#2f2942")
const GREEN := Color("#23674e")
const MUTED := Color("#645c70")

var _game: Variant
var _ui := UI.new()
var _steps: Array
var _story := ""
var _story_variant := false
var _on_close: Callable
var _on_finish: Callable
var _finished := false
var _screen := Rect2()
var _safe := Rect2()
var _pixels := 0.0
var _index := 0
var _playing := false
var _elapsed := 0.0
var _caption_time := 3.0
var _duration := 4.0
var _showing_proof := false
var _progress: ProgressBar
var _cut: Tween
var _caption := ""
var _proof := ""
var _shade: ColorRect
var _blur: ShaderMaterial
var _paper: Panel
var _rays: SpeedLines
var _scene: Control
var _flight: Control
var _opening: Tween
var _header: Label
var _step_title: Label
var _captions: ScrollContainer
var _subtitles: Label
var _source: Label


func show_lesson(game: Variant, title: String, steps: Array, source: String, origin: Vector2,
		on_close: Callable, on_finish: Callable) -> void:
	if _game != null or steps.is_empty():
		return
	_game = game
	_steps = steps
	_story = Topics.TOPICS.get(title, FilmStage.GUIDE_STORIES.get(title, ""))
	_story_variant = source.ends_with(" · вариант")
	_on_close = on_close
	_on_finish = on_finish
	_ui.motion = game.ui.motion
	mouse_filter = MOUSE_FILTER_IGNORE
	_shade = ColorRect.new()
	_shade.mouse_filter = MOUSE_FILTER_STOP
	_shade.gui_input.connect(_on_backdrop_input)
	_blur = ShaderMaterial.new()
	_blur.shader = Backdrop
	_shade.material = _blur
	add_child(_shade)
	_rays = SpeedLines.new()
	_rays.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_rays)
	_build_paper(title, source)
	_layout_screen()
	if _ui.motion:
		_zoom_from(origin)
	else:
		_set_blur(1.0)
		_reveal_paper()


func _on_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		close_lesson()


func close_lesson() -> void:
	_dismiss(false)


func _dismiss(completed: bool) -> void:
	if _finished:
		return
	_finished = true
	if is_instance_valid(_game.audio):
		_game.audio.stop_voice()
	if _opening and _opening.is_running():
		_opening.kill()
	hide()
	queue_free()
	if _on_close.is_valid():
		_on_close.call()
	if completed and _on_finish.is_valid():
		_on_finish.call()


func _process(delta: float) -> void:
	if _game == null or _finished:
		return
	_layout_screen()
	if not _playing:
		return
	_elapsed += delta
	_progress.value = (float(_index) + minf(1.0, _elapsed / _duration)) / float(_steps.size())
	if not _showing_proof and not _proof.is_empty() and _elapsed >= _caption_time and not _scene.is_playing():
		_showing_proof = true
		_subtitles.text = _proof
		_subtitles.add_theme_color_override("font_color", GREEN)
		_captions.scroll_vertical = 0
	if _elapsed >= _duration and not _scene.is_playing():
		_cut_to_next()


func _build_paper(title: String, source: String) -> void:
	_paper = _ui.panel(self, Rect2(Vector2.ZERO, PAPER_SIZE), Color("#fffdf5"), Color("#dbccea"), 24)
	_paper.mouse_filter = MOUSE_FILTER_STOP
	_paper.hide()
	var style := _ui.style(Color("#fffdf5"), Color("#dbccea"), 24)
	style.shadow_color = Color("#25183360")
	style.shadow_size = 24
	style.shadow_offset = Vector2(0, 10)
	_paper.add_theme_stylebox_override("panel", style)
	_scene = FilmStage.new()
	_paper.add_child(_scene)
	_scene.shot_finished.connect(_scene_finished)
	_header = _ui.label(_paper, title, Rect2(), 31, INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	_step_title = _ui.label(_paper, "", Rect2(), 24, GREEN, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	for label in [_header, _step_title]:
		label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		label.max_lines_visible = 2
		label.clip_text = true
	_captions = ScrollContainer.new()
	_captions.mouse_filter = MOUSE_FILTER_PASS
	_captions.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_captions.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_paper.add_child(_captions)
	var lines := VBoxContainer.new()
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 9)
	_captions.add_child(lines)
	_subtitles = _ui.label(lines, "", Rect2(), 23, INK, false, HORIZONTAL_ALIGNMENT_LEFT, true)
	_source = _ui.label(_paper, source, Rect2(), 14, MUTED)
	_progress = ProgressBar.new()
	_progress.mouse_filter = MOUSE_FILTER_IGNORE
	_progress.show_percentage = false
	_progress.max_value = 1.0
	_progress.step = 0.0
	_progress.add_theme_stylebox_override("background", _ui.style(Color("#eadfeb"), Color.TRANSPARENT, 5))
	_progress.add_theme_stylebox_override("fill", _ui.style(GREEN, Color.TRANSPARENT, 5))
	_paper.add_child(_progress)
	_paper.focus_mode = Control.FOCUS_ALL


func _layout_screen() -> void:
	var screen: Rect2 = _game.screen_frame
	var safe: Rect2 = _game.safe_frame
	var pixels: float = _game.ui_pixel_scale()
	if screen == _screen and safe == _safe and is_equal_approx(pixels, _pixels):
		return
	_screen = screen
	_safe = safe
	_pixels = pixels
	_shade.position = screen.position
	_shade.size = screen.size
	_rays.position = screen.position
	_rays.size = screen.size
	_rays.center = safe.get_center() - screen.position
	_rays.queue_redraw()
	var compact: bool = _game.mobile_ui
	var portrait: bool = _game.portrait_ui
	var canvas := PAPER_SIZE
	var fit := minf(1.0, minf((safe.size.x - 45.0) / canvas.x, (safe.size.y - 55.0) / canvas.y))
	if compact:
		var usable := safe.size * pixels - Vector2(14, 14)
		canvas = usable.max(Vector2(295, 298))
		if portrait:
			canvas = canvas.min(Vector2(520, 657))
		fit = minf(1.0 / pixels, minf((safe.size.x - 12) / canvas.x, (safe.size.y - 14) / canvas.y))
	_paper.size = canvas
	_paper.scale = Vector2.ONE * fit
	_paper.position = safe.get_center() - canvas * fit * 0.5
	var foot := canvas.y - 29.0
	_place(_progress, Rect2(13, canvas.y - 12, canvas.x - 26, 4))
	if compact and not portrait:
		var split := canvas.x * 0.60
		var side := canvas.x - split - 22
		_place(_header, Rect2(14, 4, canvas.x - 28, 39), 21)
		_place(_scene, Rect2(9, 46, split - 13, foot - 51))
		_place(_step_title, Rect2(split + 8, 46, side, 44), 17)
		_caption_layout(Rect2(split + 8, 95, side, foot - 96), 16)
		_place(_source, Rect2(split + 8, foot + 1, side, 13), 10)
		return
	var margin := 13.0 if portrait else 22.0
	var width := canvas.x - margin * 2
	var head := 56.0 if portrait else 66.0
	var scene_height := minf(width / 1.98, canvas.y * 0.46) if portrait else 436.0
	_place(_header, Rect2(margin, 3, width, head - 6), 22 if portrait else 34)
	_place(_scene, Rect2(margin, head, width, scene_height))
	var text_y := head + scene_height + 13
	_place(_step_title, Rect2(margin, text_y, width, 43), 19 if portrait else 26)
	_caption_layout(Rect2(margin, text_y + 49, width, foot - text_y - 54), 19 if portrait else 23)
	_place(_source, Rect2(margin, foot + 1, width, 14), 11 if portrait else 13)


func _place(node: Control, rect: Rect2, points: int = 0) -> void:
	if points > 0:
		node.add_theme_font_size_override("font_size", points)
	node.position = rect.position
	node.size = rect.size
	node.pivot_offset = node.size * 0.5


func _caption_layout(rect: Rect2, points: int) -> void:
	_place(_captions, rect)
	_subtitles.add_theme_font_size_override("font_size", points)


func _zoom_from(origin: Vector2) -> void:
	var center := _safe.get_center()
	var flight_size := Vector2(194, 287) * clampf((_paper.size * _paper.scale).y / 700.0, 0.65, 1.8)
	_rays.modulate.a = 0.0
	_flight = Tie.new()
	_ui.place(self, _flight, Rect2(origin - flight_size * 0.5, flight_size))
	_flight.pivot_offset = flight_size * 0.5
	_flight.scale = Vector2.ONE * 0.18
	_flight.rotation = -0.25
	_opening = create_tween().set_parallel()
	_opening.tween_property(_flight, "position", center - flight_size * 0.5, 0.33).set_trans(Tween.TRANS_CUBIC)
	_opening.tween_property(_flight, "scale", Vector2.ONE * 1.15, 0.37).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_opening.tween_property(_flight, "rotation", 0.08, 0.36)
	_opening.tween_method(_set_blur, 0.0, 1.0, 0.34)
	_opening.tween_property(_rays, "modulate:a", 1.0, 0.18)
	_opening.chain().tween_callback(_reveal_paper)


func _set_blur(value: float) -> void:
	_blur.set_shader_parameter("amount", value)


func _reveal_paper() -> void:
	_paper.show()
	_paper.grab_focus()
	_show_step()
	if not _ui.motion:
		_rays.hide()
		return
	_paper.modulate.a = 0.0
	_opening = create_tween().set_parallel()
	_opening.tween_property(_paper, "modulate:a", 1.0, 0.2)
	_opening.tween_property(_flight, "scale", Vector2.ONE * 1.35, 0.21)
	_opening.tween_property(_flight, "modulate:a", 0.0, 0.20)
	_opening.tween_property(_rays, "modulate:a", 0.0, 0.21)
	_opening.chain().tween_callback(_clear_zoom)


func _clear_zoom() -> void:
	_rays.hide()
	_flight.queue_free()


func _cut_to_next() -> void:
	_playing = false
	if _index + 1 >= _steps.size():
		_dismiss(true)
		return
	_index += 1
	if not _ui.motion:
		_show_step()
		return
	_cut = create_tween()
	_cut.tween_property(_scene, "modulate:a", 0.28, 0.13)
	_cut.tween_callback(_show_step)
	_cut.tween_property(_scene, "modulate:a", 1.0, 0.24)


func _show_step() -> void:
	var step: Dictionary = _steps[_index]
	_caption = str(step.get("text", ""))
	_proof = str(step.get("result", ""))
	_step_title.text = str(step.get("title", ""))
	_subtitles.text = _caption
	_subtitles.add_theme_color_override("font_color", INK)
	_captions.scroll_vertical = 0
	_elapsed = 0.0
	_showing_proof = false
	var length := 0.0
	if is_instance_valid(_game.audio):
		length = _game.audio.narrate(_caption)
	_caption_time = maxf(maxf(3.7, length + 0.38), 1.8 + float(_caption.length()) / 20.0)
	_duration = _caption_time + (0.0 if _proof.is_empty() else maxf(2.25, 0.8 + float(_proof.length()) / 17.0))
	var shot := "hint" if step.get("mode", "") == "hint" else _story
	_scene.setup(shot, _story_variant, _index, _ui.motion, step.get("board", []))
	_playing = true
	if _ui.motion:
		_scene.play()
		var cue := "mentor_scale" if shot == "balance" else "mentor_coin" if shot in ["bank", "car", "cake", "kitchen", "wardrobe"] else "mentor_prop"
		_game.sound(cue)
	else:
		_scene.show_end()


func _scene_finished() -> void:
	if _playing and _scene.can_act():
		_scene.play()


class SpeedLines extends Control:
	var center := Vector2.ZERO

	func _draw() -> void:
		var radius := size.length() * 0.59
		var inner_size := minf(size.x, size.y) * 0.16
		for i in 29:
			var direction := Vector2.RIGHT.rotated(i * TAU / 29.0 + 0.05 * sin(i * 2.5))
			var start := inner_size * (1.0 + 0.36 * absf(sin(i * 7.4)))
			var color := Color("#f8e8ffa0") if i % 3 else Color("#fff0abb0")
			var near := center + direction * start
			var far := center + direction * minf(radius, start + 112.0 + 560.0 * absf(sin(i * 4.3)))
			var perpendicular := direction.orthogonal()
			draw_colored_polygon(PackedVector2Array([near, far - perpendicular * 3, far + perpendicular * 4]), color)
