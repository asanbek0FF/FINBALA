extends Control
## Модуль: Вводная сцена и стартовый переход приложения.

## Константа `GAME_SCENE`: часть поведения модуля; подробнее см. реализацию ниже.
const GAME_SCENE := "res://scenes/main.tscn"

@onready var logo: TextureRect = $Center/Brand/Mark/Logo
@onready var title: Label = $Center/Brand/Title
@onready var status: Label = $Center/Brand/Status


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	if OS.has_feature("web"):
		var browser := JavaScriptBridge.get_interface("window")
		if browser and bool(browser.finbalaReduceMotion):
			call_deferred("_open_game")
			return
	logo.pivot_offset = logo.size * 0.5
	logo.scale = Vector2.ONE * 1.28
	logo.rotation = -0.14
	logo.modulate.a = 0.0
	title.modulate.a = 0.0
	var reveal := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(logo, "scale", Vector2.ONE, 1.25)
	reveal.tween_property(logo, "rotation", 0.0, 1.25)
	reveal.tween_property(logo, "modulate:a", 1.0, 0.8)
	reveal.tween_property(title, "modulate:a", 1.0, 0.8).set_delay(0.32)
	if logo.material is ShaderMaterial:
		reveal.tween_property(logo.material, "shader_parameter/light", 1.55, 1.0).from(-0.15).set_delay(0.42)
	await reveal.finished
	_open_game()


## Функция `_open_game`: часть поведения модуля; подробнее см. реализацию ниже.
func _open_game() -> void:
	if get_tree().change_scene_to_file(GAME_SCENE) != OK:
		status.text = "Не удалось загрузить игру."
