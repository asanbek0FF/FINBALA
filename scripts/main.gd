extends Control
## Модуль: Корневой контроллер приложения: маршрутизация страниц, игровая сессия и общая компоновка интерфейса.

## Константа `UI`: часть поведения модуля; подробнее см. реализацию ниже.
const UI = preload("res://scripts/arcade_ui.gd")
## Константа `GameState`: часть поведения модуля; подробнее см. реализацию ниже.
const GameState = preload("res://scripts/game_state.gd")
## Константа `CozyRoom`: часть поведения модуля; подробнее см. реализацию ниже.
const CozyRoom = preload("res://scripts/cozy_room.gd")
## Константа `LessonNotebook`: часть поведения модуля; подробнее см. реализацию ниже.
const LessonNotebook = preload("res://scripts/lesson_notebook.gd")
## Константа `TieFace`: часть поведения модуля; подробнее см. реализацию ниже.
const TieFace = preload("res://scripts/tie_face.gd")
## Константа `TieNotebook`: часть поведения модуля; подробнее см. реализацию ниже.
const TieNotebook = preload("res://scripts/tie_notebook.gd")
## Константа `TieGuides`: часть поведения модуля; подробнее см. реализацию ниже.
const TieGuides = preload("res://scripts/tie_guides.gd")
## Константа `MobileGameUI`: часть поведения модуля; подробнее см. реализацию ниже.
const MobileGameUI = preload("res://scripts/mobile_game_ui.gd")
## Константа `FRAME`: часть поведения модуля; подробнее см. реализацию ниже.
const FRAME := Rect2(0, 0, 1440, 900)
## Константа `SEASONS`: часть поведения модуля; подробнее см. реализацию ниже.
const SEASONS := ["Весна", "Лето", "Осень", "Зима"]
## Константа `ITEMS`: часть поведения модуля; подробнее см. реализацию ниже.
const ITEMS := {
	"jacket": ["Защищает весной, осенью и зимой", Color("#478dba")],
	"hawaii": ["Защищает от летней жары", Color("#bc5272")],
	"carb": ["Сытость +3", Color("#cf894f")],
	"fat": ["Сытость +3", Color("#e9b741")],
	"protein": ["Сытость +4", Color("#a96636")],
	"dessert": ["Сытость до 10, здоровье −3", Color("#c76186")],
	"medkit": ["Восстанавливает здоровье до 10", Color("#bc5272")],
}
## Константа `SHOP_PAGES`: часть поведения модуля; подробнее см. реализацию ниже.
const SHOP_PAGES := [["jacket", "hawaii"], ["carb", "fat", "protein", "dessert"], ["medkit"]]
## Константа `CARE_ROOMS`: часть поведения модуля; подробнее см. реализацию ниже.
const CARE_ROOMS := ["wardrobe", "kitchen", "care"]
## Константа `STUDY_PAGES`: часть поведения модуля; подробнее см. реализацию ниже.
const STUDY_PAGES := ["map", "lesson"]
## Константа `CHROME`: часть поведения модуля; подробнее см. реализацию ниже.
const CHROME := Color("#f5edddf5")
## Константа `CHROME_EDGE`: часть поведения модуля; подробнее см. реализацию ниже.
const CHROME_EDGE := Color("#ded1bc")

## Состояние `ui`: часть поведения модуля; подробнее см. реализацию ниже.
var ui := UI.new()
## Состояние `state`: часть поведения модуля; подробнее см. реализацию ниже.
var state := GameState.new()
## Состояние `home_room`: часть поведения модуля; подробнее см. реализацию ниже.
var home_room := CozyRoom.new()
## Состояние `phone_ui`: часть поведения модуля; подробнее см. реализацию ниже.
var phone_ui := MobileGameUI.new()
## Состояние `audio`: часть поведения модуля; подробнее см. реализацию ниже.
var audio: Node
## Состояние `stage`: часть поведения модуля; подробнее см. реализацию ниже.
var stage: Control
## Состояние `body`: часть поведения модуля; подробнее см. реализацию ниже.
var body: Control
## Состояние `hud`: часть поведения модуля; подробнее см. реализацию ниже.
var hud: Control
## Состояние `navigation`: часть поведения модуля; подробнее см. реализацию ниже.
var navigation: Control
## Состояние `overlay`: часть поведения модуля; подробнее см. реализацию ниже.
var overlay: Control
## Состояние `toast_layer`: часть поведения модуля; подробнее см. реализацию ниже.
var toast_layer: Control
## Состояние `effects`: часть поведения модуля; подробнее см. реализацию ниже.
var effects: Control
## Состояние `page`: часть поведения модуля; подробнее см. реализацию ниже.
var page := "home"
## Состояние `shop_tab`: часть поведения модуля; подробнее см. реализацию ниже.
var shop_tab := 0
## Состояние `preview_outfit`: часть поведения модуля; подробнее см. реализацию ниже.
var preview_outfit := ""
## Состояние `resting`: часть поведения модуля; подробнее см. реализацию ниже.
var resting := false
## Состояние `nap_number`: часть поведения модуля; подробнее см. реализацию ниже.
var nap_number := 0
## Состояние `pending_deer_reaction`: часть поведения модуля; подробнее см. реализацию ниже.
var pending_deer_reaction := ""
## Состояние `map_chapter`: часть поведения модуля; подробнее см. реализацию ниже.
var map_chapter := 0
## Состояние `lesson_index`: часть поведения модуля; подробнее см. реализацию ниже.
var lesson_index := 0
## Состояние `practice`: часть поведения модуля; подробнее см. реализацию ниже.
var practice := false
## Состояние `reviewing`: часть поведения модуля; подробнее см. реализацию ниже.
var reviewing := false
## Состояние `phase`: часть поведения модуля; подробнее см. реализацию ниже.
var phase := "read"
## Состояние `question`: часть поведения модуля; подробнее см. реализацию ниже.
var question: Dictionary = {}
## Состояние `assessment`: часть поведения модуля; подробнее см. реализацию ниже.
var assessment: Dictionary = {}
## Состояние `quiz_part`: часть поведения модуля; подробнее см. реализацию ниже.
var quiz_part := 0
## Состояние `hint_requested`: часть поведения модуля; подробнее см. реализацию ниже.
var hint_requested := false
## Состояние `retries`: часть поведения модуля; подробнее см. реализацию ниже.
var retries := 0
## Состояние `answer_order`: часть поведения модуля; подробнее см. реализацию ниже.
var answer_order: Array = []
## Состояние `result`: часть поведения модуля; подробнее см. реализацию ниже.
var result: Dictionary = {}
## Состояние `feedback`: часть поведения модуля; подробнее см. реализацию ниже.
var feedback := ""
## Состояние `toast_sequence`: часть поведения модуля; подробнее см. реализацию ниже.
var toast_sequence := 0
## Состояние `page_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var page_tween: Tween
## Состояние `lesson_notebook`: часть поведения модуля; подробнее см. реализацию ниже.
var lesson_notebook: Control
## Состояние `tie_button`: часть поведения модуля; подробнее см. реализацию ниже.
var tie_button: Button
## Состояние `tie_face`: часть поведения модуля; подробнее см. реализацию ниже.
var tie_face: Control
## Состояние `tie_notebook`: часть поведения модуля; подробнее см. реализацию ниже.
var tie_notebook: Control
## Состояние `leaving_lesson`: часть поведения модуля; подробнее см. реализацию ниже.
var leaving_lesson := false
## Состояние `screen_content`: часть поведения модуля; подробнее см. реализацию ниже.
var screen_content: Control
## Состояние `screen_frame`: часть поведения модуля; подробнее см. реализацию ниже.
var screen_frame := FRAME
## Состояние `safe_frame`: часть поведения модуля; подробнее см. реализацию ниже.
var safe_frame := FRAME
## Состояние `mobile_ui`: часть поведения модуля; подробнее см. реализацию ниже.
var mobile_ui := false
## Состояние `portrait_ui`: часть поведения модуля; подробнее см. реализацию ниже.
var portrait_ui := false
## Состояние `_pixel_scale`: часть поведения модуля; подробнее см. реализацию ниже.
var _pixel_scale := 1.0
## Состояние `_reduce_system_motion`: часть поведения модуля; подробнее см. реализацию ниже.
var _reduce_system_motion := false
## Состояние `_page_built`: часть поведения модуля; подробнее см. реализацию ниже.
var _page_built := false
## Состояние `_relayout_pending`: часть поведения модуля; подробнее см. реализацию ниже.
var _relayout_pending := false
## Состояние `screen_shield`: часть поведения модуля; подробнее см. реализацию ниже.
var screen_shield: ColorRect
## Состояние `confirmation`: часть поведения модуля; подробнее см. реализацию ниже.
var confirmation := {}
## Состояние `browser`: часть поведения модуля; подробнее см. реализацию ниже.
var browser: JavaScriptObject
## Состояние `safe_area_callback`: часть поведения модуля; подробнее см. реализацию ниже.
var safe_area_callback: JavaScriptObject
## Состояние `logo_texture`: часть поведения модуля; подробнее см. реализацию ниже.
var logo_texture: Texture2D


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(_close_game)
	logo_texture = load("res://assets/art/finbala-logo.svg")
	var audio_script = load("res://scripts/game_audio.gd") if ResourceLoader.exists("res://scripts/game_audio.gd") else null
	if audio_script:
		audio = audio_script.new()
		apply_audio_prefs()
		add_child(audio)
		if audio.has_signal("speech_started"):
			audio.speech_started.connect(mascot_speak)
		if audio.has_signal("speech_ended"):
			audio.speech_ended.connect(mascot_stop_speaking)
	var background := ui.shade(self, FRAME, UI.PAGE)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_content = Control.new()
	screen_content.mouse_filter = MOUSE_FILTER_IGNORE
	ui.place(self, screen_content, FRAME)
	body = layer()
	hud = layer()
	navigation = layer()
	var effect_path := "res://scripts/mascot_effects.gd"
	if ResourceLoader.exists(effect_path):
		effects = load(effect_path).new()
		ui.place(screen_content, effects, FRAME)
	overlay = layer()
	toast_layer = layer()
	if OS.has_feature("web"):
		browser = JavaScriptBridge.get_interface("window")
		if browser:
			safe_area_callback = JavaScriptBridge.create_callback(_safe_area_changed)
			browser.addEventListener("finbala-safe-area", safe_area_callback)
	resized.connect(_layout_screen)
	_layout_screen()
	open_page("home", false)
	_page_built = true
	if browser:
		browser.finbalaGameReady = true


## Функция `_exit_tree`: часть поведения модуля; подробнее см. реализацию ниже.
func _exit_tree() -> void:
	if browser and safe_area_callback:
		browser.removeEventListener("finbala-safe-area", safe_area_callback)


## Функция `_safe_area_changed`: часть поведения модуля; подробнее см. реализацию ниже.
func _safe_area_changed(_args: Array) -> void:
	_layout_screen()


## Функция `_process`: часть поведения модуля; подробнее см. реализацию ниже.
func _process(_delta: float) -> void:
	if is_instance_valid(tie_button) and is_instance_valid(stage):
		_place_neck_tie()


## Функция `_layout_screen`: часть поведения модуля; подробнее см. реализацию ниже.
func _layout_screen() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var inset_start := Vector2.ZERO
	var inset_end := Vector2.ZERO
	var visible_size := Vector2(get_window().size)
	var previous_reduced := _reduce_system_motion
	if browser:
		var layout: Variant = browser.finbalaScreenLayout
		if layout and float(layout.width) > 0.0 and float(layout.height) > 0.0:
			visible_size = Vector2(float(layout.width), float(layout.height))
			inset_start = Vector2(float(layout.left), float(layout.top)) / visible_size
			inset_end = Vector2(float(layout.right), float(layout.bottom)) / visible_size
		else:
			visible_size = Vector2(float(browser.innerWidth), float(browser.innerHeight))
		_reduce_system_motion = bool(browser.finbalaReduceMotion)
	var previous_frame := safe_frame
	var previous_mobile := mobile_ui
	var previous_portrait := portrait_ui
	var previous_scale := _pixel_scale
	var safe_start := size * inset_start.clamp(Vector2.ZERO, Vector2(0.4, 0.4))
	var safe_end := size * (Vector2.ONE - inset_end.clamp(Vector2.ZERO, Vector2(0.4, 0.4)))
	var safe_size := safe_end - safe_start
	var factor := minf(safe_size.x / FRAME.size.x, safe_size.y / FRAME.size.y)
	screen_content.scale = Vector2.ONE * factor
	screen_content.position = safe_start + (safe_size - FRAME.size * factor) * 0.5
	screen_frame = Rect2(-screen_content.position / factor, size / factor)
	safe_frame = Rect2((safe_start - screen_content.position) / factor, safe_size / factor)
	_pixel_scale = maxf(0.06, visible_size.x / screen_frame.size.x)
	mobile_ui = visible_size.x <= 960 or visible_size.y <= 560
	portrait_ui = mobile_ui and visible_size.x < visible_size.y
	hud.position = safe_frame.position
	hud.size = safe_frame.size
	if is_instance_valid(stage):
		if stage.has_method("set_portrait"):
			stage.set_portrait(portrait_ui)
		stage.fit_screen(screen_frame, FRAME.size.y, get_window().size, mobile_ui)
	if is_instance_valid(screen_shield):
		screen_shield.position = screen_frame.position
		screen_shield.size = screen_frame.size
	var layout_changed := (previous_frame != safe_frame or previous_mobile != mobile_ui
		or previous_portrait != portrait_ui or previous_reduced != _reduce_system_motion
		or not is_equal_approx(previous_scale, _pixel_scale))
	if _page_built and not _relayout_pending and layout_changed:
		_relayout_pending = true
		_relayout_page.call_deferred()


## Функция `ui_pixel_scale`: часть поведения модуля; подробнее см. реализацию ниже.
func ui_pixel_scale() -> float:
	return _pixel_scale


## Функция `study_frame`: часть поведения модуля; подробнее см. реализацию ниже.
func study_frame() -> Rect2:
	if not mobile_ui:
		return Rect2(70, 115, 814, 638)
	var frame := phone_ui.content_frame(self)
	if not portrait_ui:
		frame.size.x = minf(frame.size.x, maxf(frame.size.x * 0.69, 412.0 / _pixel_scale))
	return frame


## Функция `_relayout_page`: часть поведения модуля; подробнее см. реализацию ниже.
func _relayout_page() -> void:
	_relayout_pending = false
	if leaving_lesson:
		return
	var dialog := confirmation.duplicate()
	open_page(page, false, is_instance_valid(tie_notebook))
	if not dialog.is_empty():
		confirm_dialog(dialog.title, dialog.details, dialog.action, dialog.callback)


## Функция `_block_screen`: часть поведения модуля; подробнее см. реализацию ниже.
func _block_screen(color: Color) -> void:
	screen_shield = ui.shade(overlay, screen_frame, color)
	screen_shield.mouse_filter = MOUSE_FILTER_STOP


## Функция `_close_game`: часть поведения модуля; подробнее см. реализацию ниже.
func _close_game() -> void:
	if is_instance_valid(audio):
		audio.stop_all()
	get_tree().quit()


## Функция `layer`: часть поведения модуля; подробнее см. реализацию ниже.
func layer() -> Control:
	var node := Control.new()
	node.mouse_filter = MOUSE_FILTER_IGNORE
	ui.place(screen_content, node, FRAME)
	return node


## Функция `clear`: часть поведения модуля; подробнее см. реализацию ниже.
func clear(node: Node, preserve: Node = null) -> void:
	for child in node.get_children():
		if child == preserve:
			continue
		node.remove_child(child)
		child.queue_free()


## Функция `_unhandled_key_input`: часть поведения модуля; подробнее см. реализацию ниже.
func _unhandled_key_input(event: InputEvent) -> void:
	if leaving_lesson or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		if is_instance_valid(tie_notebook):
			tie_notebook.close_lesson()
		elif overlay.get_child_count() > 0:
			_dismiss_confirmation()
		elif page != "home":
			navigate("home")
		get_viewport().set_input_as_handled()
		return
	if page == "lesson" and phase == "quiz" and overlay.get_child_count() == 0:
		if event.keycode >= KEY_1 and event.keycode <= KEY_3:
			submit_answer(event.keycode - KEY_1)
			get_viewport().set_input_as_handled()


## Функция `sound`: часть поведения модуля; подробнее см. реализацию ниже.
func sound(kind: String) -> void:
	if is_instance_valid(audio):
		audio.play(kind)


## Функция `narrate_text`: часть поведения модуля; подробнее см. реализацию ниже.
func narrate_text(text: String) -> void:
	if is_instance_valid(audio):
		audio.narrate(text)


## Функция `apply_audio_prefs`: часть поведения модуля; подробнее см. реализацию ниже.
func apply_audio_prefs() -> void:
	if is_instance_valid(audio):
		audio.set_music_enabled(state.prefs.get("music", true))
		audio.set_effects_enabled(state.prefs.get("effects", true))
		audio.set_voice_enabled(state.prefs.get("voice", true))


## Функция `navigate`: часть поведения модуля; подробнее см. реализацию ниже.
func navigate(target: String) -> void:
	if page == target or resting or leaving_lesson:
		return
	sound("tab")
	if target == "map":
		var current := state.next_lesson_index()
		map_chapter = state.lesson_route(current) if current >= 0 else 2
	elif target == "shop":
		preview_outfit = state.outfit
	if page in STUDY_PAGES and target not in STUDY_PAGES and ui.motion and not mobile_ui and is_instance_valid(lesson_notebook):
		await slide_lesson_out()
	open_page(target)


## Функция `slide_lesson_out`: часть поведения модуля; подробнее см. реализацию ниже.
func slide_lesson_out() -> void:
	leaving_lesson = true
	if page_tween and page_tween.is_running():
		page_tween.kill()
	var focus := get_viewport().gui_get_focus_owner()
	if focus:
		focus.release_focus()
	_block_screen(Color.TRANSPARENT)
	var slide := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	slide.tween_property(lesson_notebook, "position:x", screen_frame.position.x - lesson_notebook.size.x, 0.31)
	slide.tween_property(body, "modulate:a", 0.0, 0.31)
	await slide.finished
	leaving_lesson = false


## Функция `open_page`: часть поведения модуля; подробнее см. реализацию ниже.
func open_page(target: String, animate: bool = true, keep_overlay: bool = false) -> void:
	if page_tween and page_tween.is_running():
		page_tween.kill()
	if page != target:
		clear(toast_layer)
		toast_sequence += 1
		if is_instance_valid(effects):
			effects.clear()
		if is_instance_valid(audio) and audio.has_method("stop_voice"):
			audio.stop_voice()
	var in_study := page in STUDY_PAGES
	var opening_study := target in STUDY_PAGES
	var preserve_stage := (page == target or (in_study and opening_study)) and is_instance_valid(stage)
	var entering_lesson := not in_study and opening_study
	page = target
	ui.motion = state.prefs.get("motion", true) and not _reduce_system_motion
	if is_instance_valid(effects):
		effects.set_reduced_motion(not ui.motion)
	clear(body, stage if preserve_stage else null)
	lesson_notebook = null
	tie_button = null
	tie_face = null
	clear(hud)
	clear(navigation)
	if not keep_overlay:
		if is_instance_valid(tie_notebook) and is_instance_valid(audio):
			audio.stop_voice()
		clear(overlay)
		tie_notebook = null
		confirmation = {}
	if not preserve_stage:
		stage = null
	match page:
		"home": make_home()
		"lesson": make_lesson()
		"map": make_map()
		"shop": make_shop()
		"bank":
			if mobile_ui:
				phone_ui.bank(self)
			else:
				make_bank()
		"settings":
			if mobile_ui:
				phone_ui.settings(self)
			else:
				make_settings()
	make_tie_button()
	if is_instance_valid(audio):
		var audio_mode := "menu"
		match page:
			"shop": audio_mode = CARE_ROOMS[shop_tab]
			"bank": audio_mode = "bank"
			"map", "lesson": audio_mode = "study"
			"home": audio_mode = "night" if resting else "menu"
		audio.set_mode(audio_mode)
	if page == "home" and not resting and not pending_deer_reaction.is_empty():
		stage_react(pending_deer_reaction)
		show_effect(pending_deer_reaction, Vector2(735, 479))
		pending_deer_reaction = ""
	if mobile_ui:
		phone_ui.header(self)
		phone_ui.navigation(self)
	else:
		make_hud()
		make_navigation()
	body.modulate.a = 1.0
	body.position = Vector2.ZERO
	if animate and ui.motion and entering_lesson and not mobile_ui:
		var landing := lesson_notebook.position.y
		lesson_notebook.position.y = -lesson_notebook.size.y * 0.82
		body.modulate.a = 0.68
		page_tween = create_tween().bind_node(body).set_parallel(true)
		page_tween.tween_property(lesson_notebook, "position:y", landing, 0.47).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		page_tween.tween_property(body, "modulate:a", 1.0, 0.25)
	elif animate and ui.motion:
		body.modulate.a = 0.82
		page_tween = create_tween().bind_node(body).set_parallel()
		page_tween.tween_property(body, "modulate:a", 1.0, 0.16)
		if not is_instance_valid(stage):
			body.position.y = 5
			page_tween.tween_property(body, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Функция `make_hud`: часть поведения модуля; подробнее см. реализацию ниже.
func make_hud() -> void:
	var dark_room := page == "home" and resting
	var logo := TextureRect.new()
	logo.texture = logo_texture
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.mouse_filter = MOUSE_FILTER_IGNORE
	ui.place(hud, logo, Rect2(43, 20, 38, 52))
	ui.label(hud, "FINBALA", Rect2(91, 24, 166, 46), 27, CHROME if dark_room else UI.INK, true)
	if page in ["home", "shop"]:
		room_status()
	var amount := str(state.coins)
	var wallet_width := maxi(123, 52 + amount.length() * 15)
	var wallet := ui.panel(hud, Rect2(hud.size.x - 110 - wallet_width, 23, wallet_width, 49), CHROME, CHROME_EDGE, 19)
	wallet.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	wallet.mouse_filter = Control.MOUSE_FILTER_PASS
	wallet.tooltip_text = coin_amount(state.coins)
	ui.icon(wallet, "coin", Rect2(12, 10, 29, 29), UI.SUN)
	ui.label(wallet, amount, Rect2(46, 0, wallet_width - 56, 49), 22, UI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	var settings := ui.button(hud, "", Rect2(hud.size.x - 99, 23, 55, 49), navigate.bind("settings"), CHROME)
	settings.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	settings.tooltip_text = "Настройки"
	settings.accessibility_name = "Настройки"
	ui.icon(settings, "gear", Rect2(14, 11, 27, 27), UI.GREEN)


## Функция `coin_amount`: часть поведения модуля; подробнее см. реализацию ниже.
func coin_amount(value: int) -> String:
	var ending := "монет"
	if posmod(value, 100) not in range(11, 15):
		match posmod(value, 10):
			1: ending = "монета"
			2, 3, 4: ending = "монеты"
	return "%d %s" % [value, ending]


## Функция `make_navigation`: часть поведения модуля; подробнее см. реализацию ниже.
func make_navigation() -> void:
	var dock := ui.panel(navigation, Rect2(501, 801, 438, 76), CHROME, CHROME_EDGE, 27)
	var tabs := [["home", "Дом", "home", UI.LEAF], ["map", "Уроки", "book", UI.SUN],
		["shop", "Забота", "heart", UI.LAVENDER], ["bank", "Копилка", "bank", UI.SKY]]
	for i in tabs.size():
		var tab: Array = tabs[i]
		var current: bool = page == tab[0] or (page == "lesson" and i == 1)
		var button := ui.button(dock, "", Rect2(9 + i * 106, 7, 102, 62),
			navigate.bind(tab[0]), tab[3].lightened(0.49) if current else CHROME)
		button.accessibility_name = tab[1]
		if not current:
			button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		var ink: Color = UI.GREEN if current else UI.MUTED
		ui.icon(button, tab[2], Rect2(38, 7, 26, 26), ink)
		ui.label(button, tab[1], Rect2(0, 34, 102, 23), 17, ink, true, HORIZONTAL_ALIGNMENT_CENTER)


## Функция `make_home`: часть поведения модуля; подробнее см. реализацию ниже.
func make_home() -> void:
	home_room.build(self)
	if mobile_ui:
		phone_ui.home(self)
	elif not resting:
		ui.button(body, "Галстук-наставник", Rect2(45, 807, 237, 62), open_tie_mentor, UI.MINT, 18)


## Функция `next_home_action`: часть поведения модуля; подробнее см. реализацию ниже.
func next_home_action() -> Array:
	if state.energy < GameState.STUDY_ENERGY:
		return ["Поспать", rest_pet]
	if state.hp < GameState.STUDY_MIN or state.food < GameState.STUDY_MIN:
		return ["Помочь Цуноде", rescue_pet]
	var index := state.next_lesson_index()
	return ["К задаче", start_lesson.bind(index, false)] if index >= 0 else ["Выбрать задачу", navigate.bind("map")]


## Функция `room_status`: часть поведения модуля; подробнее см. реализацию ниже.
func room_status() -> void:
	var stats := [
		["Силы", "moon", state.energy, Color("#8066a6")],
		["Сытость", "food", state.food, Color("#a5652e")],
		["Здоровье", "heart", state.hp, Color("#b25c64")],
	]
	for i in stats.size():
		var stat: Array = stats[i]
		var chip := ui.panel(hud, Rect2(hud.size.x * 0.5 - 209 + i * 140, 23, 135, 49), CHROME, CHROME_EDGE, 17)
		chip.set_anchors_preset(Control.PRESET_CENTER_TOP)
		chip.mouse_filter = Control.MOUSE_FILTER_PASS
		chip.tooltip_text = "%s · %d из %d" % [stat[0], stat[2], GameState.MAX_STAT]
		ui.icon(chip, stat[1], Rect2(11, 9, 28, 28), stat[3])
		ui.label(chip, stat[0], Rect2(45, 3, 83, 23), 15, UI.INK, true)
		ui.meter(chip, Rect2(45, 31, 73, 7), float(stat[2]) / GameState.MAX_STAT, stat[3])


## Функция `rest_pet`: часть поведения модуля; подробнее см. реализацию ниже.
func rest_pet() -> void:
	if resting:
		return
	var walks_to_bed := page == "home" and is_instance_valid(stage) and ui.motion
	resting = true
	nap_number += 1
	var nap := nap_number
	open_page("home", false)
	if walks_to_bed:
		stage.bed_settled.connect(_start_nap.bind(nap), CONNECT_ONE_SHOT)
	else:
		_start_nap(nap)


## Функция `_start_nap`: часть поведения модуля; подробнее см. реализацию ниже.
func _start_nap(nap: int) -> void:
	stage_react("sleep")
	sound("sleep")
	show_effect("sleep", prop_effect_origin("bed", Vector2(345, 509)))
	get_tree().create_timer(1.95).timeout.connect(_finish_nap.bind(nap), CONNECT_ONE_SHOT)


## Функция `_finish_nap`: часть поведения модуля; подробнее см. реализацию ниже.
func _finish_nap(nap: int) -> void:
	if nap != nap_number:
		return
	state.rest()
	resting = false
	if page == "home":
		open_page("home", false)
		stage_react("wake")
		sound("wake")
		show_effect("wake", prop_effect_origin("bed", Vector2(350, 545)))
		notify_player("Оленёнок выспался!", UI.GREEN)


## Функция `weather_note`: часть поведения модуля; подробнее см. реализацию ниже.
func weather_note() -> String:
	if state.outfit == state.required_outfit():
		return "Оленёнок одет по погоде."
	if state.completed == 0:
		return "После первого урока выбери одежду по погоде."
	return "%s. Пригодится %s." % [SEASONS[state.season()], "лёгкая рубашка" if state.season() == 1 else "куртка"]


## Функция `make_stage`: часть поведения модуля; подробнее см. реализацию ниже.
func make_stage(room_id: String) -> void:
	var existing := is_instance_valid(stage)
	if not existing:
		var character_script = preload("res://scripts/character_stage.gd")
		stage = character_script.new()
	stage.set_outfit(preview_outfit if page == "shop" and shop_tab == 0 else state.outfit)
	stage.set_reduced_motion(not ui.motion)
	stage.set_room(room_id, page == "home" and resting)
	stage.set_portrait(portrait_ui)
	if stage.has_method("set_resting_mood"):
		var tired: bool = state.hp < 5 or state.food < 5 or state.energy < GameState.STUDY_ENERGY
		stage.set_resting_mood("sleeping" if page == "home" and resting else ("tired" if tired else "calm"))
	if existing:
		body.move_child(stage, -1)
	else:
		ui.place(body, stage, screen_frame)
	stage.fit_screen(screen_frame, FRAME.size.y, get_window().size, mobile_ui)


## Функция `make_tie_button`: часть поведения модуля; подробнее см. реализацию ниже.
func make_tie_button() -> void:
	if resting or (mobile_ui and not is_instance_valid(stage)):
		return
	var on_deer := is_instance_valid(stage)
	var bounds := Rect2(1069, 695, 268, 61) if page == "bank" else Rect2(902, 650, 297, 64)
	tie_button = ui.button(body, "", bounds, open_tie_mentor, UI.MINT)
	tie_button.tooltip_text = "Галстук-наставник"
	tie_button.accessibility_name = "Открыть подсказку галстука-наставника"
	tie_face = TieFace.new()
	tie_face.reduced_motion = not ui.motion
	ui.place(tie_button, tie_face, Rect2(13, 8, 38, 45))
	if on_deer:
		for status in ["normal", "hover", "pressed"]:
			tie_button.add_theme_stylebox_override(status, StyleBoxEmpty.new())
		_place_neck_tie()
	else:
		ui.label(tie_button, "Галстук-наставник", Rect2(62, 0, bounds.size.x - 73, bounds.size.y), 20, UI.GREEN, true)


## Функция `_place_neck_tie`: часть поведения модуля; подробнее см. реализацию ниже.
func _place_neck_tie() -> void:
	var art: Rect2 = stage.tie_bounds()
	tie_button.visible = art.has_area() and is_inside_tree()
	if not tie_button.visible:
		return
	var min_hit := Vector2.ONE * 44.0 / _pixel_scale if mobile_ui else Vector2(54, 62)
	var hit_size := art.size.max(min_hit)
	tie_button.position = art.get_center() - hit_size * 0.5
	tie_button.size = hit_size
	tie_button.pivot_offset = hit_size * 0.5
	tie_face.position = (hit_size - art.size) * 0.5
	tie_face.size = art.size


## Функция `open_tie_mentor`: часть поведения модуля; подробнее см. реализацию ниже.
func open_tie_mentor() -> void:
	if resting or leaving_lesson or overlay.get_child_count() > 0:
		return
	var context: Dictionary = TieGuides.get_guide(page, shop_tab)
	var source := ""
	var finish: Callable = Callable()
	if page == "lesson" and not question.is_empty():
		context = {"title": state.lessons[lesson_index].title, "steps": question.get("steps", [])}
		source = str(question.get("source", ""))
		if phase == "read":
			finish = open_quiz
		elif phase == "quiz":
			hint_requested = true
			var active := quiz_question()
			var hint := str(active.get("hint", "Посмотри, что уже известно."))
			context.steps = [{"title": "Посмотри на условие", "text": hint,
				"board": assessment.get("board", []), "mode": "hint"}]
	elif page == "map" and not state.lessons.is_empty():
		var next := state.next_lesson_index()
		if next >= 0:
			var next_lesson: Dictionary = state.lessons[next]
			context = {"title": next_lesson.title, "steps": next_lesson.get("steps", [])}
			source = str(next_lesson.get("source", ""))
			finish = start_lesson.bind(next, false)
	var steps: Array = context.get("steps", [])
	if steps.is_empty():
		return
	var origin := Vector2(1140, 500)
	if is_instance_valid(tie_button) and tie_button.visible:
		origin = tie_button.position + tie_face.position + tie_face.size * 0.5
	var previous_focus := get_viewport().gui_get_focus_owner()
	if previous_focus:
		previous_focus.release_focus()
	sound("click")
	tie_notebook = TieNotebook.new()
	overlay.add_child(tie_notebook)
	tie_notebook.show_lesson(self, context.title, steps, source, origin,
		_tie_notebook_closed.bind(previous_focus), finish)


## Функция `_tie_notebook_closed`: часть поведения модуля; подробнее см. реализацию ниже.
func _tie_notebook_closed(previous_focus: Control) -> void:
	# Remove immediately so the test and other screen actions can resume this frame.
	if is_instance_valid(tie_notebook):
		overlay.remove_child(tie_notebook)
		tie_notebook.queue_free()
		tie_notebook = null
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()


## Функция `stage_react`: часть поведения модуля; подробнее см. реализацию ниже.
func stage_react(kind: String) -> void:
	if is_instance_valid(stage):
		stage.react(kind)


## Функция `prop_effect_origin`: часть поведения модуля; подробнее см. реализацию ниже.
func prop_effect_origin(id: String, fallback: Vector2) -> Vector2:
	if is_instance_valid(stage):
		var bounds: Rect2 = stage.prop_bounds(id)
		if bounds.has_area():
			return bounds.get_center()
		if mobile_ui:
			return stage.pet_bounds().get_center()
	return fallback


## Функция `mascot_speak`: часть поведения модуля; подробнее см. реализацию ниже.
func mascot_speak(seconds: float) -> void:
	if is_instance_valid(stage) and stage.has_method("speak"):
		stage.speak(seconds)


## Функция `mascot_stop_speaking`: часть поведения модуля; подробнее см. реализацию ниже.
func mascot_stop_speaking() -> void:
	if is_instance_valid(stage) and stage.has_method("speak"):
		stage.speak(0.0)


## Функция `greet`: часть поведения модуля; подробнее см. реализацию ниже.
func greet() -> void:
	if resting:
		return
	sound("hello")
	stage_react("hello")
	show_effect("hello", Vector2(739, 481))
	if state.hp < 5 or state.food < 5:
		notify_player("Оленёнку нужна забота.", UI.PINK)


## Функция `section`: часть поведения модуля; подробнее см. реализацию ниже.
func section(title: String, subtitle: String) -> void:
	ui.label(body, title, Rect2(100, 126, 1240, 70), 52, UI.INK, true)
	ui.label(body, subtitle, Rect2(102, 198, 1234, 50), 24, UI.MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true)


## Функция `make_map`: часть поведения модуля; подробнее см. реализацию ниже.
func make_map() -> void:
	make_stage("study")
	if not mobile_ui:
		home_room.add_study_hotspot(self)
	lesson_notebook = LessonNotebook.new().build_index(self)


## Функция `choose_chapter`: часть поведения модуля; подробнее см. реализацию ниже.
func choose_chapter(index: int) -> void:
	map_chapter = index
	sound("click")
	open_page("map", false)


## Функция `claim_map_bonus`: часть поведения модуля; подробнее см. реализацию ниже.
func claim_map_bonus() -> void:
	var amount: int = state.claim_bonus()
	if amount > 0:
		sound("reward")
		open_page("map", false)
		notify_player("Бонус за уроки: +%s" % coin_amount(amount), UI.GREEN)
		show_effect("reward", Vector2(1135, 403))


## Функция `start_lesson`: часть поведения модуля; подробнее см. реализацию ниже.
func start_lesson(index: int, alternate: bool) -> void:
	if resting or not state.can_start_lesson(index, alternate):
		return
	lesson_index = index
	practice = alternate
	reviewing = not alternate and state.is_lesson_done(index)
	phase = "read"
	quiz_part = 0
	hint_requested = false
	retries = 0
	feedback = ""
	result = {}
	question = state.lessons[index].alternate if practice else state.lessons[index]
	assessment = state.assessment_for(index, alternate)
	open_page("lesson")
	sound("start")
	stage_react("start")


## Функция `make_lesson`: часть поведения модуля; подробнее см. реализацию ниже.
func make_lesson() -> void:
	make_stage("study")
	if not mobile_ui:
		home_room.add_study_hotspot(self)
	lesson_notebook = LessonNotebook.new().build(self)


## Функция `open_quiz`: часть поведения модуля; подробнее см. реализацию ниже.
func open_quiz() -> void:
	if phase != "read" or assessment.is_empty():
		return
	if is_instance_valid(audio) and audio.has_method("stop_voice"):
		audio.stop_voice()
	sound("click")
	phase = "quiz"
	_set_quiz_part(0)
	open_page("lesson", false)
	stage_react("think")


## Функция `quiz_question`: часть поведения модуля; подробнее см. реализацию ниже.
func quiz_question() -> Dictionary:
	return assessment.get("first_step", assessment) if quiz_part == 0 else assessment


## Функция `_set_quiz_part`: часть поведения модуля; подробнее см. реализацию ниже.
func _set_quiz_part(part: int) -> void:
	quiz_part = part
	var step := quiz_question()
	answer_order = range(step.get("opts", []).size())
	answer_order.shuffle()


## Функция `submit_answer`: часть поведения модуля; подробнее см. реализацию ниже.
func submit_answer(slot: int) -> void:
	if phase != "quiz" or slot < 0 or slot >= answer_order.size() or overlay.get_child_count() > 0:
		return
	var step := quiz_question()
	var chosen: int = answer_order[slot]
	if chosen != int(step.ok):
		retries += 1
		var messages: Array = step.get("feedback", [])
		feedback = str(messages[chosen]) if chosen < messages.size() else str(step.get("hint", "Попробуй ещё раз."))
		var scroll_y := 0
		var scroll := lesson_notebook.find_children("*", "ScrollContainer", true, false)
		if not scroll.is_empty():
			scroll_y = scroll[0].scroll_vertical
		sound("wrong")
		open_page("lesson", false)
		scroll = lesson_notebook.find_children("*", "ScrollContainer", true, false)
		if not scroll.is_empty():
			scroll[0].set_deferred("scroll_vertical", scroll_y)
		stage_react("reassure")
		return
	if quiz_part == 0:
		feedback = ""
		_set_quiz_part(1)
		open_page("lesson", false)
		sound("mentor_prop")
		stage_react("think")
		return
	var independent := retries == 0 and not hint_requested
	if reviewing:
		result = {"ok": true, "reward": 0, "independent": independent}
	elif practice:
		result = state.finish_practice(lesson_index, independent)
	else:
		result = state.finish_lesson(lesson_index, independent)
	if not result.get("ok", false):
		notify_player(result.get("message", "Не удалось завершить урок."), UI.PINK)
		return
	phase = "done"
	var beat := "correct" if independent else "correct_retry"
	var cue := "correct"
	if not practice and not reviewing:
		if state.next_lesson_index() < 0 and state.lesson_route(lesson_index) < 2:
			beat = "finish"
			cue = "finish"
			result["achievement"] = "Основной маршрут пройден"
		elif result.get("season_changed", false):
			beat = "level"
			cue = "level"
	open_page("lesson", false)
	pending_deer_reaction = "achievement" if beat == "finish" else beat
	sound(cue)
	stage_react(beat)
	show_effect(beat, Vector2(1151, 400))


## Функция `make_shop`: часть поведения модуля; подробнее см. реализацию ниже.
func make_shop() -> void:
	make_stage(CARE_ROOMS[shop_tab])
	home_room.add_shop_hotspot(self)
	if mobile_ui:
		phone_ui.shop(self)
		return
	var wardrobe := shop_tab == 0
	var room_titles := ["Гардероб", "Кухня", "Аптечка"]
	var tabs := ["Одежда", "Еда", "Лечение"]
	var accents := [Color("#ecdef2"), Color("#fbe4bd"), Color("#f1dbe0")]
	var emergency := state.hp < GameState.STUDY_MIN or state.food < GameState.STUDY_MIN
	var home_clothes := wardrobe and not state.outfit.is_empty()
	var tabs_y := 109 if wardrobe else 76
	var items_y := tabs_y + 58
	var inventory: Array = SHOP_PAGES[shop_tab]
	var card_height := 218 if wardrobe else 134
	var rows := ceili(inventory.size() / 2.0)
	var footer_y := items_y + rows * (card_height + 11)
	var panel_height := footer_y + (61 if home_clothes or emergency else 9)
	var panel := ui.panel(body, Rect2(44, 135, 493, panel_height), CHROME, CHROME_EDGE, 27)
	ui.label(panel, room_titles[shop_tab], Rect2(23, 14, 442, 51), 37, UI.INK, true)
	if wardrobe:
		ui.label(panel, weather_note(), Rect2(24, 62, 441, 36), 17, UI.MUTED,
			false, HORIZONTAL_ALIGNMENT_LEFT, true)
	for i in tabs.size():
		ui.button(panel, tabs[i], Rect2(22 + i * 151, tabs_y, 143, 46), open_care_tab.bind(i),
			accents[i] if i == shop_tab else UI.WHITE, 19)

	for i in inventory.size():
		var key: String = inventory[i]
		var item: Dictionary = GameState.SHOP[key]
		var visual: Array = ITEMS[key]
		var offset := Vector2(22 + (i % 2) * 228, items_y + floori(i / 2.0) * (card_height + 11))
		var width := 449 if shop_tab == 2 else 221
		var card := ui.panel(panel, Rect2(offset, Vector2(width, card_height)), Color("#f6efdf"), CHROME_EDGE, 17)
		if wardrobe:
			wardrobe_item(card, key, item, visual, accents[shop_tab])
		else:
			care_item(card, item, key, visual, accents[shop_tab])
	if home_clothes:
		ui.button(panel, "Домашний наряд", Rect2(22, footer_y, 221, 44), wear_home_outfit, UI.WHITE, 18)
	if emergency:
		var left := 250 if home_clothes else 22
		ui.button(panel, "Помочь бесплатно", Rect2(left, footer_y, 221, 44), rescue_pet, UI.MINT, 18)
	if wardrobe and preview_outfit != state.outfit:
		var title: String = GameState.SHOP[preview_outfit].name
		var tag := ui.panel(body, Rect2(900, 718, 276, 44), CHROME, CHROME_EDGE, 17)
		ui.label(tag, title, Rect2(8, 0, 260, 44), 18, UI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)


## Функция `wardrobe_item`: часть поведения модуля; подробнее см. реализацию ниже.
func wardrobe_item(card: Control, key: String, item: Dictionary, visual: Array, accent: Color) -> void:
	ui.panel(card, Rect2(84, 10, 53, 44), accent, accent, 12)
	ui.icon(card, key, Rect2(95, 16, 31, 31), visual[1])
	ui.label(card, item.name, Rect2(8, 57, 205, 30), 19, UI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	ui.label(card, "По погоде" if key == state.required_outfit() else visual[0],
		Rect2(11, 87, 199, 37), 15, UI.MUTED, false, HORIZONTAL_ALIGNMENT_CENTER, true)
	var equipped: bool = key == state.outfit
	ui.button(card, "Примерено" if preview_outfit == key else "Примерить", Rect2(10, 129, 201, 34),
		try_outfit.bind(key), UI.WHITE, 16, preview_outfit == key)
	var action := "Надето" if equipped else ("Надеть" if key in state.owned else "Купить · %d" % item.price)
	ui.button(card, action, Rect2(10, 170, 201, 38), choose_item.bind(key), accent, 17, equipped)


## Функция `care_item`: часть поведения модуля; подробнее см. реализацию ниже.
func care_item(card: Control, item: Dictionary, key: String, visual: Array, accent: Color) -> void:
	ui.panel(card, Rect2(11, 13, 45, 46), accent, accent, 13)
	ui.icon(card, key, Rect2(18, 21, 31, 31), visual[1])
	ui.label(card, item.name, Rect2(65, 10, card.size.x - 75, 32), 19, UI.INK, true)
	ui.label(card, visual[0], Rect2(65, 43, card.size.x - 75, 35), 15, UI.MUTED,
		false, HORIZONTAL_ALIGNMENT_LEFT, true)
	var action := ("Покормить" if shop_tab == 1 else "Лечить") + " · %d" % item.price
	ui.button(card, action, Rect2(10, 85, card.size.x - 20, 39), choose_item.bind(key), accent, 17)


## Функция `open_care_tab`: часть поведения модуля; подробнее см. реализацию ниже.
func open_care_tab(index: int) -> void:
	if resting or index < 0 or index >= SHOP_PAGES.size():
		return
	shop_tab = index
	preview_outfit = state.outfit
	open_page("shop")
	sound("wardrobe" if index == 0 else "tab")


## Функция `try_outfit`: часть поведения модуля; подробнее см. реализацию ниже.
func try_outfit(key: String) -> void:
	preview_outfit = key
	open_page("shop", false)
	sound("dress")
	stage_react("dress")
	show_effect("dress", Vector2(1107, 431))


## Функция `wear_home_outfit`: часть поведения модуля; подробнее см. реализацию ниже.
func wear_home_outfit() -> void:
	state.wear_home_outfit()
	try_outfit("")


## Функция `choose_item`: часть поведения модуля; подробнее см. реализацию ниже.
func choose_item(key: String) -> void:
	if key in state.owned:
		buy_item(key)
		return
	var item: Dictionary = GameState.SHOP[key]
	if state.coins < int(item.price):
		notify_player("Не хватает монет. Их можно заработать в уроках.", UI.PINK)
		sound("wrong")
		return
	sound("click")
	var payment := "%s → %s в кошельке" % [coin_amount(state.coins), coin_amount(state.coins - int(item.price))]
	var impact: String = ITEMS[key][0]
	match item.kind:
		"food":
			var next_food := mini(GameState.MAX_STAT, state.food + int(item.food))
			impact = "Сытость %d → %d" % [state.food, next_food]
			if item.has("hp"):
				impact += " · Здоровье %d → %d" % [state.hp, maxi(GameState.MIN_STAT, state.hp + int(item.hp))]
		"med":
			impact = "Здоровье %d → %d" % [state.hp, GameState.MAX_STAT]
	confirm_dialog(item.name, "%s\n%s" % [payment, impact], "Купить", buy_item.bind(key))


## Функция `buy_item`: часть поведения модуля; подробнее см. реализацию ниже.
func buy_item(key: String) -> void:
	clear(overlay)
	var error: String = state.buy(key)
	if not error.is_empty():
		sound("wrong")
		notify_player(error, UI.PINK)
		return
	preview_outfit = state.outfit
	open_page("shop", false)
	var kind: String = GameState.SHOP[key].kind
	var event := "dress" if kind == "clothes" else ("eat" if kind == "food" else "recover")
	sound("care" if event == "recover" else event)
	stage_react(event)
	var prop: String = ["wardrobe", "food", "care"][shop_tab]
	show_effect(event, prop_effect_origin(prop, Vector2(1104, 442)))
	notify_player("%s · готово" % GameState.SHOP[key].name, UI.GREEN)


## Функция `rescue_pet`: часть поведения модуля; подробнее см. реализацию ниже.
func rescue_pet() -> void:
	if state.rescue():
		sound("care")
		open_page(page, false)
		stage_react("recover")
		show_effect("care", Vector2(735, 479) if page == "home" else Vector2(1104, 442))
		notify_player("Оленёнку лучше!", UI.GREEN)


## Функция `make_bank`: часть поведения модуля; подробнее см. реализацию ниже.
func make_bank() -> void:
	section("Копилка", "Откладывай игровые монеты или возвращай их в кошелёк.")
	var wallet := ui.panel(body, Rect2(100, 277, 600, 396), UI.WHITE, UI.BORDER, 28)
	var bank := ui.panel(body, Rect2(740, 277, 600, 396), UI.MINT, UI.MINT, 28)
	bank_card(wallet, "Кошелёк", state.coins, false)
	bank_card(bank, "Накопления", state.savings, true)


## Функция `bank_card`: часть поведения модуля; подробнее см. реализацию ниже.
func bank_card(card: Panel, title: String, amount: int, withdraw: bool) -> void:
	ui.icon(card, "bank" if withdraw else "coin", Rect2(36, 36, 49, 49), UI.GREEN if withdraw else Color("#ffd27e"))
	ui.label(card, title, Rect2(105, 30, 457, 64), 31, UI.INK, true)
	ui.label(card, "%d" % amount, Rect2(36, 108, 518, 100), 75, UI.INK, true)
	ui.label(card, "Вернуть в кошелёк" if withdraw else "Отложить в копилку", Rect2(38, 229, 520, 46), 24, UI.MUTED, true)
	for i in 3:
		var count: int = [25, 100, amount][i]
		var caption: String = "Всё" if i == 2 else str(count)
		ui.button(card, caption, Rect2(37 + i * 178, 299, 166, 58),
			move_coins.bind(-count if withdraw else count), UI.WHITE if withdraw else UI.GREEN, 23, count == 0 or count > amount)


## Функция `move_coins`: часть поведения модуля; подробнее см. реализацию ниже.
func move_coins(amount: int) -> void:
	if state.transfer(amount):
		sound("save")
		open_page("bank", false)
		show_effect("save", Vector2(326 if amount < 0 else 950, 435))
		notify_player("%s: %s" % ["Возвращено" if amount < 0 else "Отложено", coin_amount(absi(amount))], UI.GREEN)


## Функция `make_settings`: часть поведения модуля; подробнее см. реализацию ниже.
func make_settings() -> void:
	section("Настройки", "Выбери, что тебе удобно.")
	var settings := [["music", "Музыка"], ["effects", "Звуки игры"], ["voice", "Голос и реплики"], ["motion", "Анимации и частицы"]]
	ui.panel(body, Rect2(100, 273, 754, 467), UI.WHITE, UI.BORDER, 24)
	for i in settings.size():
		var key: String = settings[i][0]
		var active: bool = state.prefs.get(key, true)
		var line := 304 + i * 84
		ui.label(body, settings[i][1], Rect2(135, line, 448, 57), 27, UI.INK, true)
		ui.button(body, "Включено" if active else "Выключено", Rect2(594, line, 226, 55), toggle_pref.bind(key),
			UI.MINT if active else UI.TILE, 21)
	ui.button(body, "Сбросить прогресс", Rect2(135, 654, 290, 52), ask_reset, Color("#f4ecee"), 22)
	ui.panel(body, Rect2(885, 273, 455, 353), UI.WHITE, UI.BORDER, 24)
	ui.label(body, "Твоя игра", Rect2(921, 311, 378, 56), 31, UI.INK, true)
	ui.label(body, "Уроки, покупки и монеты сохраняются на этом устройстве.",
		Rect2(921, 383, 370, 103), 23, UI.MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true)
	if OS.has_feature("web"):
		ui.button(body, "Лицензии", Rect2(921, 514, 158, 39), _open_licenses, UI.TILE, 17)


## Функция `_open_licenses`: часть поведения модуля; подробнее см. реализацию ниже.
func _open_licenses() -> void:
	if browser:
		browser.open("credits.html", "_blank", "noopener")


## Функция `toggle_pref`: часть поведения модуля; подробнее см. реализацию ниже.
func toggle_pref(key: String) -> void:
	state.prefs[key] = not state.prefs.get(key, true)
	state.save()
	apply_audio_prefs()
	sound("click")
	open_page("settings", false)


## Функция `ask_reset`: часть поведения модуля; подробнее см. реализацию ниже.
func ask_reset() -> void:
	confirm_dialog("Сбросить прогресс?", "Уроки, монеты и покупки вернутся к начальному состоянию. Настройки звука сохранятся.",
		"Сбросить", reset_progress)


## Функция `reset_progress`: часть поведения модуля; подробнее см. реализацию ниже.
func reset_progress() -> void:
	nap_number += 1
	resting = false
	pending_deer_reaction = ""
	state.reset()
	sound("click")
	open_page("home")
	notify_player("Начата новая игра.", UI.GREEN)


## Функция `confirm_dialog`: часть поведения модуля; подробнее см. реализацию ниже.
func confirm_dialog(title: String, details: String, action: String, callback: Callable) -> void:
	clear(overlay)
	confirmation = {"title": title, "details": details, "action": action, "callback": callback}
	_block_screen(Color("#18332b70"))
	var former_focus := get_viewport().gui_get_focus_owner()
	if former_focus:
		former_focus.release_focus()
	var card: Control
	var cancel: Button
	var accept: Button
	if mobile_ui:
		var width := minf(376.0, safe_frame.size.x * _pixel_scale - 22.0)
		var height := 231.0
		var size_in_game := Vector2(width, height) / _pixel_scale
		var host := phone_ui.mount(self, overlay, Rect2(safe_frame.get_center() - size_in_game * 0.5, size_in_game))
		card = ui.panel(host, Rect2(0, 0, width, height), UI.WHITE, UI.BORDER, 19)
		ui.label(card, title, Rect2(15, 10, width - 30, 53), 22, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
		ui.label(card, details, Rect2(15, 65, width - 30, 99), 16, UI.MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true)
		cancel = ui.button(card, "Отмена", Rect2(14, 176, width * 0.5 - 20, 45), _dismiss_confirmation, UI.TILE, 16)
		accept = ui.button(card, action, Rect2(width * 0.5 + 5, 176, width * 0.5 - 20, 45),
			_accept_confirmation.bind(callback), UI.GREEN, 16)
	else:
		card = ui.panel(overlay, Rect2(392, 275, 656, 322), UI.WHITE, UI.BORDER, 25)
		ui.label(card, title, Rect2(32, 26, 591, 66), 33, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
		ui.label(card, details, Rect2(32, 104, 587, 94), 23, UI.MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true)
		cancel = ui.button(card, "Отмена", Rect2(32, 228, 270, 58), _dismiss_confirmation, UI.TILE, 23)
		accept = ui.button(card, action, Rect2(325, 228, 297, 58), _accept_confirmation.bind(callback), UI.GREEN, 23)
	cancel.focus_next = cancel.get_path_to(accept)
	cancel.focus_previous = cancel.get_path_to(accept)
	accept.focus_next = accept.get_path_to(cancel)
	accept.focus_previous = accept.get_path_to(cancel)
	cancel.grab_focus()


## Функция `_dismiss_confirmation`: часть поведения модуля; подробнее см. реализацию ниже.
func _dismiss_confirmation() -> void:
	confirmation = {}
	clear(overlay)


## Функция `_accept_confirmation`: часть поведения модуля; подробнее см. реализацию ниже.
func _accept_confirmation(callback: Callable) -> void:
	_dismiss_confirmation()
	callback.call()


## Функция `notify_player`: часть поведения модуля; подробнее см. реализацию ниже.
func notify_player(message: String, color: Color) -> void:
	clear(toast_layer)
	toast_sequence += 1
	var sequence := toast_sequence
	if mobile_ui:
		var width := minf(390.0, safe_frame.size.x * _pixel_scale - 24.0)
		var area := safe_frame.size * _pixel_scale
		var offset := Vector2((area.x - width) * 0.5, area.y - 120.0)
		var host := phone_ui.mount(self, toast_layer, Rect2(safe_frame.position + offset / _pixel_scale,
			Vector2(width, 50) / _pixel_scale))
		var toast := ui.panel(host, Rect2(0, 0, width, 50), UI.WHITE, UI.BORDER, 14)
		ui.label(toast, message, Rect2(10, 3, width - 20, 44), 15, color, true, HORIZONTAL_ALIGNMENT_CENTER, true)
	else:
		var toast := ui.panel(toast_layer, Rect2(379, 729, 682, 60), UI.WHITE, UI.BORDER, 15)
		ui.label(toast, message, Rect2(15, 3, 652, 54), 20, color, true, HORIZONTAL_ALIGNMENT_CENTER, true)
	await get_tree().create_timer(3.35).timeout
	if sequence == toast_sequence:
		clear(toast_layer)


## Функция `show_effect`: часть поведения модуля; подробнее см. реализацию ниже.
func show_effect(kind: String, origin: Vector2) -> void:
	if is_instance_valid(effects):
		effects.burst(kind, origin)
