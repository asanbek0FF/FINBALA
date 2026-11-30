extends Control

const UI = preload("res://scripts/arcade_ui.gd")
const GameState = preload("res://scripts/game_state.gd")
const CozyRoom = preload("res://scripts/cozy_room.gd")
const LessonNotebook = preload("res://scripts/lesson_notebook.gd")
const TieFace = preload("res://scripts/tie_face.gd")
const TieNotebook = preload("res://scripts/tie_notebook.gd")
const TieGuides = preload("res://scripts/tie_guides.gd")
const FRAME := Rect2(0, 0, 1440, 900)
const SEASONS := ["Весна", "Лето", "Осень", "Зима"]
const ITEMS := {
	"jacket": ["Защищает весной, осенью и зимой", Color("#478dba")],
	"hawaii": ["Защищает от летней жары", Color("#bc5272")],
	"carb": ["Сытость +3", Color("#cf894f")],
	"fat": ["Сытость +3", Color("#e9b741")],
	"protein": ["Сытость +4", Color("#a96636")],
	"dessert": ["Сытость до 10, здоровье −3", Color("#c76186")],
	"medkit": ["Восстанавливает здоровье до 10", Color("#bc5272")],
}
const SHOP_PAGES := [["jacket", "hawaii"], ["carb", "fat", "protein", "dessert"], ["medkit"]]
const CARE_ROOMS := ["wardrobe", "kitchen", "care"]
const STUDY_PAGES := ["map", "lesson"]
const CHROME := Color("#f5edddf5")
const CHROME_EDGE := Color("#ded1bc")

var ui := UI.new()
var state := GameState.new()
var home_room := CozyRoom.new()
var audio: Node
var stage: Control
var body: Control
var hud: Control
var navigation: Control
var overlay: Control
var toast_layer: Control
var effects: Control
var page := "home"
var shop_tab := 0
var preview_outfit := ""
var resting := false
var nap_number := 0
var pending_deer_reaction := ""
var map_chapter := 0
var lesson_index := 0
var practice := false
var reviewing := false
var phase := "read"
var question: Dictionary = {}
var answer_order: Array = []
var rejected: Array[int] = []
var result: Dictionary = {}
var feedback := ""
var toast_sequence := 0
var page_tween: Tween
var lesson_notebook: Control
var tie_button: Button
var tie_face: Control
var tie_notebook: Control
var leaving_lesson := false
var screen_content: Control
var screen_frame := FRAME
var screen_shield: ColorRect
var browser: JavaScriptObject
var safe_area_callback: JavaScriptObject
var logo_texture: Texture2D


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


func _exit_tree() -> void:
	if browser and safe_area_callback:
		browser.removeEventListener("finbala-safe-area", safe_area_callback)


func _safe_area_changed(_args: Array) -> void:
	_layout_screen()


func _process(_delta: float) -> void:
	if is_instance_valid(tie_button) and is_instance_valid(stage):
		_place_neck_tie()


func _layout_screen() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var margins := Vector2.ZERO
	if browser:
		var insets: Variant = browser.finbalaScreenMargins
		if insets:
			margins = Vector2(float(insets.x), float(insets.y))
	# Center the reference layout within the safe area to preserve its alignment with the room.
	var safe_size := size * (Vector2.ONE - 2.0 * margins.clamp(Vector2.ZERO, Vector2(0.4, 0.4)))
	var factor := minf(safe_size.x / FRAME.size.x, safe_size.y / FRAME.size.y)
	screen_content.scale = Vector2.ONE * factor
	screen_content.position = (size - FRAME.size * factor) * 0.5
	screen_frame = Rect2(-screen_content.position / factor, size / factor)
	hud.position = (FRAME.size - safe_size / factor) * 0.5
	hud.size = safe_size / factor
	if is_instance_valid(stage):
		stage.fit_screen(screen_frame, FRAME.size.y)
	if is_instance_valid(screen_shield):
		screen_shield.position = screen_frame.position
		screen_shield.size = screen_frame.size


func _block_screen(color: Color) -> void:
	screen_shield = ui.shade(overlay, screen_frame, color)
	screen_shield.mouse_filter = MOUSE_FILTER_STOP


func _close_game() -> void:
	if is_instance_valid(audio):
		audio.stop_all()
	get_tree().quit()


func layer() -> Control:
	var node := Control.new()
	node.mouse_filter = MOUSE_FILTER_IGNORE
	ui.place(screen_content, node, FRAME)
	return node


func clear(node: Node, preserve: Node = null) -> void:
	for child in node.get_children():
		if child == preserve:
			continue
		node.remove_child(child)
		child.queue_free()


func _unhandled_key_input(event: InputEvent) -> void:
	if leaving_lesson or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		if is_instance_valid(tie_notebook):
			tie_notebook.close_lesson()
		elif overlay.get_child_count() > 0:
			clear(overlay)
		elif page != "home":
			navigate("home")
		get_viewport().set_input_as_handled()
		return
	if page == "lesson" and phase == "quiz" and overlay.get_child_count() == 0:
		if event.keycode >= KEY_1 and event.keycode <= KEY_3:
			submit_answer(event.keycode - KEY_1)
			get_viewport().set_input_as_handled()


func sound(kind: String) -> void:
	if is_instance_valid(audio):
		audio.play(kind)


func apply_audio_prefs() -> void:
	if is_instance_valid(audio):
		audio.set_music_enabled(state.prefs.get("music", true))
		audio.set_effects_enabled(state.prefs.get("effects", true))
		audio.set_voice_enabled(state.prefs.get("voice", true))


func navigate(target: String) -> void:
	if page == target or resting or leaving_lesson:
		return
	sound("tab")
	if target == "map":
		map_chapter = mini(state.completed / 4, 3)
	elif target == "shop":
		preview_outfit = state.outfit
	if page in STUDY_PAGES and target not in STUDY_PAGES and ui.motion:
		await slide_lesson_out()
	open_page(target)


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


func open_page(target: String, animate: bool = true) -> void:
	if page_tween and page_tween.is_running():
		page_tween.kill()
	if page != target:
		clear(toast_layer)
		toast_sequence += 1
		if is_instance_valid(effects):
			effects.clear()
		if is_instance_valid(audio) and audio.has_method("stop_voice"):
			audio.stop_voice()
	if is_instance_valid(audio) and page == "lesson" and (target != "lesson" or phase == "done"):
		audio.set_mode("menu")
	var in_study := page in STUDY_PAGES
	var opening_study := target in STUDY_PAGES
	var preserve_stage := (page == target or (in_study and opening_study)) and is_instance_valid(stage)
	var entering_lesson := not in_study and opening_study
	page = target
	ui.motion = state.prefs.get("motion", true)
	if is_instance_valid(effects):
		effects.set_reduced_motion(not ui.motion)
	clear(body, stage if preserve_stage else null)
	lesson_notebook = null
	tie_button = null
	tie_face = null
	clear(hud)
	clear(navigation)
	clear(overlay)
	tie_notebook = null
	if not preserve_stage:
		stage = null
	match page:
		"home": make_home()
		"lesson": make_lesson()
		"map": make_map()
		"shop": make_shop()
		"bank": make_bank()
		"settings": make_settings()
	make_tie_button()
	if page == "home" and not resting and not pending_deer_reaction.is_empty():
		stage_react(pending_deer_reaction)
		show_effect(pending_deer_reaction, Vector2(735, 479))
		pending_deer_reaction = ""
	make_hud()
	make_navigation()
	body.modulate.a = 1.0
	body.position = Vector2.ZERO
	if animate and ui.motion and entering_lesson:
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


func coin_amount(value: int) -> String:
	var ending := "монет"
	if posmod(value, 100) not in range(11, 15):
		match posmod(value, 10):
			1: ending = "монета"
			2, 3, 4: ending = "монеты"
	return "%d %s" % [value, ending]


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


func make_home() -> void:
	home_room.build(self)


func room_status() -> void:
	var stats := [
		["Сон", "moon", state.energy, Color("#8066a6")],
		["Сытость", "food", state.food, Color("#a5652e")],
		["Здоровье", "heart", state.hp, Color("#b25c64")],
	]
	for i in stats.size():
		var stat: Array = stats[i]
		var chip := ui.panel(hud, Rect2(hud.size.x * 0.5 - 176 + i * 118, 25, 116, 46), CHROME, CHROME_EDGE, 17)
		chip.set_anchors_preset(Control.PRESET_CENTER_TOP)
		chip.mouse_filter = Control.MOUSE_FILTER_PASS
		chip.tooltip_text = "%s · %d из %d" % [stat[0], stat[2], GameState.MAX_STAT]
		ui.icon(chip, stat[1], Rect2(11, 9, 28, 28), stat[3])
		ui.meter(chip, Rect2(48, 19, 55, 8), float(stat[2]) / GameState.MAX_STAT, stat[3])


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


func _start_nap(nap: int) -> void:
	stage_react("sleep")
	sound("sleep")
	show_effect("sleep", Vector2(345, 509))
	get_tree().create_timer(1.95).timeout.connect(_finish_nap.bind(nap), CONNECT_ONE_SHOT)


func _finish_nap(nap: int) -> void:
	if nap != nap_number:
		return
	state.rest()
	resting = false
	if page == "home":
		open_page("home", false)
		stage_react("wake")
		sound("wake")
		show_effect("wake", Vector2(350, 545))
		notify_player("Оленёнок выспался!", UI.GREEN)


func weather_note() -> String:
	if state.outfit == state.required_outfit():
		return "Оленёнок одет по погоде."
	if state.completed == 0:
		return "После первого урока выбери одежду по погоде."
	return "%s. Пригодится %s." % [SEASONS[state.season()], "лёгкая рубашка" if state.season() == 1 else "куртка"]


func make_stage(room_id: String) -> void:
	var existing := is_instance_valid(stage)
	if not existing:
		var character_script = preload("res://scripts/character_stage.gd")
		stage = character_script.new()
	stage.set_outfit(preview_outfit if page == "shop" and shop_tab == 0 else state.outfit)
	stage.set_reduced_motion(not ui.motion)
	stage.set_room(room_id, page == "home" and resting)
	if stage.has_method("set_resting_mood"):
		var tired: bool = state.hp < 5 or state.food < 5 or state.energy < GameState.STUDY_ENERGY
		stage.set_resting_mood("sleeping" if page == "home" and resting else ("tired" if tired else "calm"))
	if existing:
		body.move_child(stage, -1)
	else:
		ui.place(body, stage, screen_frame)
	stage.fit_screen(screen_frame, FRAME.size.y)


func make_tie_button() -> void:
	if resting:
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
		ui.label(tie_button, "Галстук-наставник", Rect2(62, 0, bounds.size.x - 73, bounds.size.y),
			20, UI.GREEN, true)


func _place_neck_tie() -> void:
	var art: Rect2 = stage.tie_bounds()
	tie_button.visible = art.has_area() and is_inside_tree()
	if not tie_button.visible:
		return
	var hit_size := art.size.max(Vector2(54, 62))
	tie_button.position = art.get_center() - hit_size * 0.5
	tie_button.size = hit_size
	tie_button.pivot_offset = hit_size * 0.5
	tie_face.position = (hit_size - art.size) * 0.5
	tie_face.size = art.size


func open_tie_mentor() -> void:
	if resting or leaving_lesson or overlay.get_child_count() > 0:
		return
	var context: Dictionary = TieGuides.get_guide(page, shop_tab)
	var source := ""
	var finish: Callable = Callable()
	var action_text := "Понятно"
	if page == "lesson" and not question.is_empty():
		context = {"title": state.lessons[lesson_index].title, "steps": question.get("steps", [])}
		source = str(question.get("source", ""))
		if phase == "read":
			finish = open_quiz
			action_text = "К тесту"
		elif phase == "quiz":
			action_text = "К задаче"
	elif page == "map" and not state.lessons.is_empty():
		var next := mini(state.completed, state.lessons.size() - 1)
		var next_lesson: Dictionary = state.lessons[next]
		context = {"title": next_lesson.title, "steps": next_lesson.get("steps", [])}
		source = str(next_lesson.get("source", ""))
		if state.completed < state.lessons.size():
			finish = start_lesson.bind(next, false)
			action_text = "Открыть урок"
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
	tie_notebook.show_lesson(self, context.title, steps, source, origin, action_text,
		_tie_notebook_closed.bind(previous_focus), finish)


func _tie_notebook_closed(previous_focus: Control) -> void:
	# Remove immediately so the test and other screen actions can resume this frame.
	if is_instance_valid(tie_notebook):
		overlay.remove_child(tie_notebook)
		tie_notebook.queue_free()
		tie_notebook = null
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()


func stage_react(kind: String) -> void:
	if is_instance_valid(stage):
		stage.react(kind)


func mascot_speak(seconds: float) -> void:
	if is_instance_valid(stage) and stage.has_method("speak"):
		stage.speak(seconds)


func mascot_stop_speaking() -> void:
	if is_instance_valid(stage) and stage.has_method("speak"):
		stage.speak(0.0)


func greet() -> void:
	if resting:
		return
	sound("hello")
	stage_react("hello")
	show_effect("hello", Vector2(739, 481))
	if state.hp < 5 or state.food < 5:
		notify_player("Оленёнку нужна забота.", UI.PINK)


func section(title: String, subtitle: String) -> void:
	ui.label(body, title, Rect2(100, 126, 1240, 70), 52, UI.INK, true)
	ui.label(body, subtitle, Rect2(102, 198, 1234, 50), 24, UI.MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true)


func make_map() -> void:
	make_stage("study")
	lesson_notebook = LessonNotebook.new().build_index(self)


func choose_chapter(index: int) -> void:
	map_chapter = index
	sound("click")
	open_page("map", false)


func claim_map_bonus() -> void:
	var amount: int = state.claim_bonus()
	if amount > 0:
		sound("reward")
		open_page("map", false)
		notify_player("Бонус за уроки: +%s" % coin_amount(amount), UI.GREEN)
		show_effect("reward", Vector2(1135, 403))


func start_lesson(index: int, alternate: bool) -> void:
	if index < 0 or index >= state.lessons.size():
		return
	var is_review := not alternate and index < state.completed
	var is_new := not alternate and not is_review
	if resting or index > state.completed or (alternate and index >= state.completed):
		return
	if is_new and state.energy < GameState.STUDY_ENERGY:
		if page != "home":
			open_page("home")
		notify_player("Перед уроком можно поспать дома.", UI.LILAC)
		return
	if is_new and (state.hp < GameState.STUDY_MIN or state.food < GameState.STUDY_MIN):
		open_page("home")
		return
	lesson_index = index
	practice = alternate
	reviewing = is_review
	phase = "read"
	feedback = ""
	rejected.clear()
	result = {}
	question = state.lessons[index].alternate if practice else state.lessons[index]
	answer_order = range(question.opts.size())
	answer_order.shuffle()
	open_page("lesson")
	sound("start")
	stage_react("start")


func make_lesson() -> void:
	make_stage("study")
	lesson_notebook = LessonNotebook.new().build(self)


func open_quiz() -> void:
	if is_instance_valid(audio) and audio.has_method("stop_voice"):
		audio.stop_voice()
	sound("click")
	phase = "quiz"
	open_page("lesson", false)
	stage_react("think")


func submit_answer(slot: int) -> void:
	if phase != "quiz" or slot < 0 or slot >= answer_order.size() or slot in rejected:
		return
	if answer_order[slot] != int(question.ok):
		rejected.append(slot)
		var second_attempt := rejected.size() > 1
		feedback = "Остался один вариант. Попробуй его!" if second_attempt else "Ничего страшного. Попробуй другой ответ."
		pending_deer_reaction = "near_miss" if second_attempt else "wrong"
		sound("near_miss" if second_attempt else "wrong")
		open_page("lesson", false)
		stage_react("wrong_second" if second_attempt else "wrong_first")
		show_effect("near_miss" if second_attempt else "wrong", Vector2(1135, 401))
		return
	var first_try := rejected.is_empty()
	var previous_best: int = state.best_streak
	if reviewing:
		result = {"ok": true, "reward": 0}
	elif practice:
		result = state.finish_practice(lesson_index, first_try)
	else:
		result = state.finish_lesson(lesson_index, first_try)
	if not result.get("ok", false):
		notify_player(result.get("message", "Не удалось завершить урок."), UI.PINK)
		return
	phase = "done"
	var beat := "first_try" if first_try else "correct_retry"
	var cue := "correct" if first_try else "reward"
	if not practice and not reviewing:
		if state.completed == state.lessons.size():
			beat = "finish"
			cue = "finish"
			result["achievement"] = "Достижение: весь маршрут пройден"
		elif result.get("season_changed", false):
			beat = "level"
			cue = "level"
		elif state.completed == 1 or (state.best_streak > previous_best and state.best_streak % 3 == 0):
			beat = "achievement"
			cue = "reward"
			result["achievement"] = "Достижение: первый урок" if state.completed == 1 else "Достижение: %d верных с первой попытки подряд" % state.best_streak
	open_page("lesson", false)
	pending_deer_reaction = "achievement" if beat == "finish" else beat
	sound(cue)
	stage_react(beat)
	show_effect(beat, Vector2(1151, 400))


func make_shop() -> void:
	make_stage(CARE_ROOMS[shop_tab])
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


func care_item(card: Control, item: Dictionary, key: String, visual: Array, accent: Color) -> void:
	ui.panel(card, Rect2(11, 13, 45, 46), accent, accent, 13)
	ui.icon(card, key, Rect2(18, 21, 31, 31), visual[1])
	ui.label(card, item.name, Rect2(65, 10, card.size.x - 75, 32), 19, UI.INK, true)
	ui.label(card, visual[0], Rect2(65, 43, card.size.x - 75, 35), 15, UI.MUTED,
		false, HORIZONTAL_ALIGNMENT_LEFT, true)
	var action := ("Покормить" if shop_tab == 1 else "Лечить") + " · %d" % item.price
	ui.button(card, action, Rect2(10, 85, card.size.x - 20, 39), choose_item.bind(key), accent, 17)


func open_care_tab(index: int) -> void:
	if resting or index < 0 or index >= SHOP_PAGES.size():
		return
	shop_tab = index
	preview_outfit = state.outfit
	open_page("shop")
	sound("wardrobe" if index == 0 else "tab")


func try_outfit(key: String) -> void:
	preview_outfit = key
	open_page("shop", false)
	sound("dress")
	stage_react("dress")
	show_effect("dress", Vector2(1107, 431))


func wear_home_outfit() -> void:
	state.wear_home_outfit()
	try_outfit("")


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
	confirm_dialog(item.name, "%s. Цена: %s." % [ITEMS[key][0], coin_amount(item.price)], "Купить", buy_item.bind(key))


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
	show_effect(event, Vector2(1104, 442))
	notify_player("%s · готово" % GameState.SHOP[key].name, UI.GREEN)


func rescue_pet() -> void:
	if state.rescue():
		sound("care")
		open_page(page, false)
		stage_react("recover")
		show_effect("care", Vector2(735, 479) if page == "home" else Vector2(1104, 442))
		notify_player("Оленёнку лучше!", UI.GREEN)


func make_bank() -> void:
	section("Копилка", "Откладывай игровые монеты или возвращай их в кошелёк.")
	var wallet := ui.panel(body, Rect2(100, 277, 600, 396), UI.WHITE, UI.BORDER, 28)
	var bank := ui.panel(body, Rect2(740, 277, 600, 396), UI.MINT, UI.MINT, 28)
	bank_card(wallet, "Кошелёк", state.coins, false)
	bank_card(bank, "Накопления", state.savings, true)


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


func move_coins(amount: int) -> void:
	if state.transfer(amount):
		sound("save")
		open_page("bank", false)
		show_effect("save", Vector2(326 if amount < 0 else 950, 435))
		notify_player("%s: %s" % ["Возвращено" if amount < 0 else "Отложено", coin_amount(absi(amount))], UI.GREEN)


func make_settings() -> void:
	section("Настройки", "Выбери, что тебе удобно.")
	var settings := [["music", "Музыка"], ["effects", "Звуки игры"], ["voice", "Голос оленёнка"], ["motion", "Анимации и частицы"]]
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


func _open_licenses() -> void:
	if browser:
		browser.open("credits.html", "_blank", "noopener")


func toggle_pref(key: String) -> void:
	state.prefs[key] = not state.prefs.get(key, true)
	state.save()
	apply_audio_prefs()
	sound("click")
	open_page("settings", false)


func ask_reset() -> void:
	confirm_dialog("Сбросить прогресс?", "Уроки, монеты и покупки вернутся к начальному состоянию. Настройки звука сохранятся.",
		"Сбросить", reset_progress)


func reset_progress() -> void:
	nap_number += 1
	resting = false
	pending_deer_reaction = ""
	state.reset()
	sound("click")
	open_page("home")
	notify_player("Начата новая игра.", UI.GREEN)


func confirm_dialog(title: String, details: String, action: String, callback: Callable) -> void:
	clear(overlay)
	_block_screen(Color("#18332b70"))
	var former_focus := get_viewport().gui_get_focus_owner()
	if former_focus:
		former_focus.release_focus()
	var card := ui.panel(overlay, Rect2(392, 275, 656, 322), UI.WHITE, UI.BORDER, 25)
	ui.label(card, title, Rect2(32, 26, 591, 66), 33, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.label(card, details, Rect2(32, 104, 587, 94), 23, UI.MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true)
	var cancel := ui.button(card, "Отмена", Rect2(32, 228, 270, 58), clear.bind(overlay), UI.TILE, 23)
	var accept := ui.button(card, action, Rect2(325, 228, 297, 58), callback, UI.GREEN, 23)
	cancel.focus_next = cancel.get_path_to(accept)
	cancel.focus_previous = cancel.get_path_to(accept)
	accept.focus_next = accept.get_path_to(cancel)
	accept.focus_previous = accept.get_path_to(cancel)
	cancel.grab_focus()


func notify_player(message: String, color: Color) -> void:
	clear(toast_layer)
	toast_sequence += 1
	var sequence := toast_sequence
	var toast := ui.panel(toast_layer, Rect2(379, 729, 682, 60), UI.WHITE, UI.BORDER, 15)
	ui.label(toast, message, Rect2(15, 3, 652, 54), 20, color, true, HORIZONTAL_ALIGNMENT_CENTER, true)
	await get_tree().create_timer(3.35).timeout
	if sequence == toast_sequence:
		clear(toast_layer)


func show_effect(kind: String, origin: Vector2) -> void:
	if is_instance_valid(effects):
		effects.burst(kind, origin)
