extends RefCounted

const QUESTION_PATH := "res://data/questions.json"
const SAVE_PATH := "user://finbala_save.json"
const TEMP_PATH := "user://finbala_save.tmp"
const BACKUP_PATH := "user://finbala_save.backup.json"

const MAX_STAT := 10
const MIN_STAT := 3
const STUDY_MIN := 5
const STUDY_ENERGY := 3
const LESSON_COMPLETION_REWARD := 10
const PAID_PRACTICES_PER_TOPIC := 3
const CHALLENGE_ROUTE := 2
const ROUTES := [
	["money", "needs", "saving", "change"],
	["planning", "skills", "budget", "prices", "discount"],
	["reserve", "tradeoff", "goal", "finale"],
]

const DEFAULT_PREFS := {"music": true, "effects": true, "voice": true, "motion": true}
const SHOP := {
	"jacket": {"name": "Синяя куртка", "price": 150, "kind": "clothes"},
	"hawaii": {"name": "Гавайская рубашка", "price": 150, "kind": "clothes"},
	"protein": {"name": "Курица", "price": 55, "kind": "food", "food": 4},
	"fat": {"name": "Сыр", "price": 45, "kind": "food", "food": 3},
	"carb": {"name": "Хлеб", "price": 35, "kind": "food", "food": 3},
	"dessert": {"name": "Торт-делюкс", "price": 220, "kind": "food", "food": 10, "hp": -3},
	"medkit": {"name": "Лекарство", "price": 80, "kind": "med"}
}

var lessons: Array = []
var coins := 200
var savings := 0
var hp := MAX_STAT
var food := MAX_STAT
var energy := MAX_STAT
var completed := 0
var streak := 0
var best_streak := 0
var practice_wins := 0
var claimed := 0
var outfit := ""
var owned: Array = []
var protection_ticks := 0
var prefs: Dictionary = DEFAULT_PREFS.duplicate()
var practice_date := ""
var practice_counts: Dictionary = {}
var lesson_results: Dictionary = {}
var practice_results: Dictionary = {}
var save_error := false


func _init() -> void:
	if FileAccess.file_exists(QUESTION_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(QUESTION_PATH))
		if parsed is Array:
			lessons = parsed
	var data := _read_save(SAVE_PATH)
	if data.is_empty():
		data = _read_save(TEMP_PATH)
	if data.is_empty():
		data = _read_save(BACKUP_PATH)
	if not data.is_empty():
		_restore(data)


func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	var parsed: Variant = json.data
	if parsed is Dictionary and parsed.has("coins"):
		return parsed
	return {}


func _number(value: Variant, fallback: int = 0) -> int:
	if value is int:
		return value
	if value is float and is_finite(value) and absf(value) <= 2_147_483_647.0:
		return int(value)
	return fallback


func _restore(data: Dictionary) -> void:
	coins = maxi(0, _number(data.get("coins"), 200))
	savings = maxi(0, _number(data.get("savings")))
	hp = clampi(_number(data.get("hp"), MAX_STAT), MIN_STAT, MAX_STAT)
	food = clampi(_number(data.get("food"), MAX_STAT), MIN_STAT, MAX_STAT)
	energy = clampi(_number(data.get("energy"), MAX_STAT), 0, MAX_STAT)
	var legacy_completed := clampi(_number(data.get("completed", data.get("lessons"))), 0, lessons.size())
	lesson_results = _load_learning_results(data.get("lesson_results"))
	practice_results = _load_learning_results(data.get("practice_results"))
	if not data.get("lesson_results") is Dictionary:
		for index in legacy_completed:
			lesson_results[str(lessons[index].id)] = "legacy"
	completed = lesson_results.size()
	streak = clampi(_number(data.get("streak")), 0, completed)
	best_streak = clampi(_number(data.get("best_streak")), streak, completed)
	practice_wins = maxi(0, _number(data.get("practice_wins")))
	claimed = clampi(_number(data.get("claimed", data.get("lastBonus"))), 0, completed)
	protection_ticks = clampi(_number(data.get("protection_ticks")), 0, 2)
	owned = []
	var stored_owned: Variant = data.get("owned", [])
	if stored_owned is Array:
		for identifier in ["jacket", "hawaii"]:
			if identifier in stored_owned:
				owned.append(identifier)
	outfit = str(data.get("outfit", ""))
	if outfit == "summer":
		outfit = "hawaii"
	if outfit in ["jacket", "hawaii"]:
		if outfit not in owned:
			owned.append(outfit)
	else:
		outfit = ""
	prefs = DEFAULT_PREFS.duplicate()
	var stored_prefs: Variant = data.get("prefs", {})
	if stored_prefs is Dictionary:
		for key in DEFAULT_PREFS:
			var value: Variant = stored_prefs.get(key)
			if value is bool:
				prefs[key] = value
	practice_date = str(data.get("practice_date", ""))
	practice_counts = {}
	var stored_counts: Variant = data.get("practice_counts", {})
	if stored_counts is Dictionary:
		for lesson in lessons:
			var key := str(lesson.get("id", ""))
			if stored_counts.has(key):
				practice_counts[key] = clampi(
					_number(stored_counts[key]), 0, PAID_PRACTICES_PER_TOPIC
				)


func _load_learning_results(stored: Variant) -> Dictionary:
	var valid := {}
	if stored is Dictionary:
		for lesson: Dictionary in lessons:
			var id := str(lesson.id)
			var result: Variant = stored.get(id)
			if result in ["independent", "helped", "legacy"]:
				valid[id] = result
	return valid


func _legacy_progress() -> int:
	for index in lessons.size():
		if not is_lesson_done(index):
			return index
	return lessons.size()


func save() -> bool:
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		save_error = true
		return false
	file.store_string(JSON.stringify({
		"coins": coins,
		"savings": savings,
		"hp": hp,
		"food": food,
		"energy": energy,
		"completed": _legacy_progress(),
		"streak": streak,
		"best_streak": best_streak,
		"practice_wins": practice_wins,
		"claimed": claimed,
		"outfit": outfit,
		"owned": owned,
		"protection_ticks": protection_ticks,
		"prefs": prefs,
		"practice_date": practice_date,
		"practice_counts": practice_counts,
		"lesson_results": lesson_results,
		"practice_results": practice_results
	}, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or _read_save(TEMP_PATH).is_empty():
		save_error = true
		return false

	var primary := ProjectSettings.globalize_path(SAVE_PATH)
	if not _read_save(SAVE_PATH).is_empty():
		var backup := ProjectSettings.globalize_path(BACKUP_PATH)
		if DirAccess.rename_absolute(primary, backup) != OK:
			save_error = true
			return false
	var incoming := ProjectSettings.globalize_path(TEMP_PATH)
	save_error = DirAccess.rename_absolute(incoming, primary) != OK
	return not save_error


func season() -> int:
	return mini(3, floori(completed / 4.0))


func required_outfit() -> String:
	if season() == 1:
		return "hawaii"
	return "jacket"


func _apply_weather() -> bool:
	if completed == 0:
		return false
	if protection_ticks > 0:
		protection_ticks -= 1
		return false
	if outfit == required_outfit() or hp <= 4:
		return false
	hp -= 1
	return true


func rest() -> void:
	energy = MAX_STAT
	save()


func wear_home_outfit() -> void:
	outfit = ""
	save()


func route_indices(chapter: int) -> Array[int]:
	var indices: Array[int] = []
	if chapter >= 0 and chapter < ROUTES.size():
		for id: String in ROUTES[chapter]:
			var index := lessons.find_custom(func(lesson: Dictionary) -> bool: return lesson.id == id)
			if index >= 0:
				indices.append(index)
	return indices


func lesson_route(index: int) -> int:
	if index >= 0 and index < lessons.size():
		for chapter in ROUTES.size():
			if lessons[index].id in ROUTES[chapter]:
				return chapter
	return -1


func is_lesson_done(index: int) -> bool:
	return index >= 0 and index < lessons.size() and lesson_results.has(lessons[index].id)


func core_size() -> int:
	return route_indices(0).size() + route_indices(1).size()


func core_completed() -> int:
	var solved := 0
	for chapter in range(CHALLENGE_ROUTE):
		for index in route_indices(chapter):
			if is_lesson_done(index):
				solved += 1
	return solved


func next_lesson_index() -> int:
	for chapter in range(CHALLENGE_ROUTE):
		for index in route_indices(chapter):
			if not is_lesson_done(index):
				return index
	return -1


func can_start_lesson(index: int, alternate: bool = false) -> bool:
	var route := lesson_route(index)
	if route < 0:
		return false
	if is_lesson_done(index):
		return true
	return not alternate and (route == CHALLENGE_ROUTE or index == next_lesson_index())


func assessment_for(index: int, alternate: bool) -> Dictionary:
	if index < 0 or index >= lessons.size():
		return {}
	var lesson: Dictionary = lessons[index].alternate if alternate else lessons[index]
	return lesson.get("assessment", {})


func finish_lesson(index: int, independent: bool) -> Dictionary:
	if not can_start_lesson(index) or is_lesson_done(index):
		return {"ok": false, "reward": 0, "message": "Этот урок уже пройден или ещё закрыт."}
	var previous_season := season()
	var challenge := lesson_route(index) == CHALLENGE_ROUTE
	var weather_hurt := not challenge and _apply_weather()
	var base := int(lessons[index]["reward"])
	var reward := base + LESSON_COMPLETION_REWARD
	coins += reward
	lesson_results[str(lessons[index].id)] = "independent" if independent else "helped"
	completed = lesson_results.size()
	if not challenge:
		food = maxi(MIN_STAT, food - 1)
		energy = maxi(0, energy - 2)
	save()
	return {
		"ok": true,
		"reward": reward,
		"base": base,
		"independent": independent,
		"season_changed": previous_season != season(),
		"weather_hurt": weather_hurt,
		"message": ""
	}


func finish_practice(index: int, independent: bool) -> Dictionary:
	if not is_lesson_done(index):
		return {"ok": false, "reward": 0, "message": "Сначала пройди этот урок."}
	var today := Time.get_date_string_from_system()
	if today > practice_date:
		practice_date = today
		practice_counts.clear()
	var topic := str(lessons[index]["id"])
	var count := int(practice_counts.get(topic, 0))
	var reward := 0
	if count < PAID_PRACTICES_PER_TOPIC:
		reward = 14 if count == 0 else 5
		practice_counts[topic] = count + 1
		coins += reward
	var message := ""
	if reward == 0:
		message = "Дневные награды за эту тему уже получены."
	practice_results[topic] = "independent" if independent else "helped"
	practice_wins += 1
	save()
	return {"ok": true, "reward": reward, "base": reward, "independent": independent, "message": message}


func rescue() -> bool:
	if hp >= STUDY_MIN and food >= STUDY_MIN:
		return false
	hp = maxi(hp, STUDY_MIN)
	food = maxi(food, STUDY_MIN)
	protection_ticks = 2
	save()
	return true


func pending_bonus() -> int:
	var bonus := 0
	for milestone in range(claimed + 1, completed + 1):
		bonus += milestone * 15
	return bonus


func claim_bonus() -> int:
	var bonus := pending_bonus()
	if bonus > 0:
		claimed = completed
		coins += bonus
		save()
	return bonus


func buy(id: String) -> String:
	if not SHOP.has(id):
		return "Товар не найден."
	var item: Dictionary = SHOP[id]
	var kind := str(item["kind"])
	var price := int(item["price"])
	var already_owned := id in owned
	if kind == "clothes":
		if outfit == id:
			return "Оленёнок уже в этой одежде."
		if already_owned:
			price = 0
	elif kind == "med" and hp == MAX_STAT:
		return "Здоровье уже полное."
	elif kind == "food" and food == MAX_STAT and not item.has("hp"):
		return "Оленёнок уже сыт."
	if coins < price:
		return "Не хватает %d монет." % (price - coins)

	coins -= price
	match kind:
		"clothes":
			outfit = id
			if not already_owned:
				owned.append(id)
		"food":
			food = clampi(food + int(item["food"]), MIN_STAT, MAX_STAT)
			hp = clampi(hp + int(item.get("hp", 0)), MIN_STAT, MAX_STAT)
		"med":
			hp = MAX_STAT
	save()
	return ""


func transfer(amount: int) -> bool:
	if amount == 0 or amount > coins or amount < -savings:
		return false
	coins -= amount
	savings += amount
	save()
	return true


func reset() -> void:
	var preferences := prefs.duplicate()
	_restore({"coins": 200, "prefs": preferences})
	if save():
		var primary := ProjectSettings.globalize_path(SAVE_PATH)
		var backup := ProjectSettings.globalize_path(BACKUP_PATH)
		save_error = DirAccess.copy_absolute(primary, backup) != OK

