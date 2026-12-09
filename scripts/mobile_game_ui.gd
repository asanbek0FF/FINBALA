extends RefCounted
## Модуль: Адаптивная оболочка интерфейса для телефонов и других узких экранов.

## Константа `UI`: часть поведения модуля; подробнее см. реализацию ниже.
const UI = preload("res://scripts/arcade_ui.gd")
## Константа `PAD`: часть поведения модуля; подробнее см. реализацию ниже.
const PAD := 12.0
## Константа `TOP`: часть поведения модуля; подробнее см. реализацию ниже.
const TOP := 52.0
## Константа `DOCK`: часть поведения модуля; подробнее см. реализацию ниже.
const DOCK := 54.0
## Константа `SHELL`: часть поведения модуля; подробнее см. реализацию ниже.
const SHELL := Color("#fff9eef5")
## Константа `EDGE`: часть поведения модуля; подробнее см. реализацию ниже.
const EDGE := Color("#e3d9c4")


## Функция `mount`: часть поведения модуля; подробнее см. реализацию ниже.
func mount(game: Variant, parent: Control, frame: Rect2) -> Control:
	var host := Control.new()
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pixels: float = game.ui_pixel_scale()
	game.ui.place(parent, host, Rect2(frame.position, frame.size * pixels))
	host.scale = Vector2.ONE / pixels
	return host


## Функция `content_frame`: часть поведения модуля; подробнее см. реализацию ниже.
func content_frame(game: Variant) -> Rect2:
	var pixels: float = game.ui_pixel_scale()
	var margins := Vector2(PAD, TOP + 9) / pixels
	return Rect2(game.safe_frame.position + margins,
		game.safe_frame.size - Vector2(PAD * 2, TOP + DOCK + 19) / pixels)


## Функция `centered_panel_frame`: часть поведения модуля; подробнее см. реализацию ниже.
func centered_panel_frame(game: Variant) -> Rect2:
	var frame := content_frame(game)
	var width := minf(frame.size.x, 472.0 / game.ui_pixel_scale())
	frame.position.x += (frame.size.x - width) * 0.5
	frame.size.x = width
	return frame


## Функция `header`: часть поведения модуля; подробнее см. реализацию ниже.
func header(game: Variant) -> void:
	var frame: Rect2 = game.safe_frame
	var host := mount(game, game.hud, Rect2(Vector2.ZERO, frame.size))
	var width := host.size.x
	var ui: Variant = game.ui
	ui.panel(host, Rect2(0, 0, width, TOP), SHELL, EDGE, 15)
	var logo := TextureRect.new()
	logo.texture = game.logo_texture
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(host, logo, Rect2(12, 8, 23, 35))
	ui.label(host, "FINBALA", Rect2(43, 0, 102, TOP), 17, UI.INK, true)
	var account := "%d" % game.state.coins
	var wallet_width := maxf(66.0, 39.0 + account.length() * 11.0)
	var wallet: Panel = ui.panel(host, Rect2(width - 57 - wallet_width, 7, wallet_width, 38), UI.MINT, UI.BORDER, 13)
	ui.icon(wallet, "coin", Rect2(10, 9, 20, 20), UI.SUN)
	ui.label(wallet, account, Rect2(34, 0, wallet_width - 41, 38), 17, UI.GREEN, true, HORIZONTAL_ALIGNMENT_CENTER)
	var settings: Button = ui.button(host, "", Rect2(width - 51, 4, 44, 44),
		game.navigate.bind("settings"), Color("#eee9ff"), 16, game.page == "settings")
	settings.accessibility_name = "Настройки"
	ui.icon(settings, "gear", Rect2(11, 11, 22, 22), UI.GREEN)


## Функция `navigation`: часть поведения модуля; подробнее см. реализацию ниже.
func navigation(game: Variant) -> void:
	var frame: Rect2 = game.safe_frame
	var pixels: float = game.ui_pixel_scale()
	var host := mount(game, game.navigation, Rect2(
		Vector2(frame.position.x, frame.end.y - DOCK / pixels), Vector2(frame.size.x, DOCK / pixels)))
	var dock_width := minf(host.size.x, 492.0)
	var ui: Variant = game.ui
	var dock: Panel = ui.panel(host, Rect2((host.size.x - dock_width) * 0.5, 0, dock_width, DOCK), SHELL, EDGE, 19)
	var destinations := [
		["home", "Дом", "home", UI.LEAF], ["map", "Задачи", "book", UI.SUN],
		["shop", "Забота", "heart", UI.LAVENDER], ["bank", "Копилка", "bank", UI.SKY],
	]
	var width := (dock_width - 16) / destinations.size()
	for i in destinations.size():
		var item: Array = destinations[i]
		var selected: bool = game.page == item[0] or (game.page == "lesson" and i == 1)
		var tone: Color = item[3]
		var button: Button = ui.button(dock, "", Rect2(8 + i * width, 3, width - 2, 48),
			game.navigate.bind(item[0]), tone.lightened(0.47) if selected else SHELL, 13, game.resting)
		if not selected:
			button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		var color := UI.GREEN if selected else UI.MUTED
		button.accessibility_name = item[1]
		ui.icon(button, item[2], Rect2((width - 21) * 0.5, 5, 20, 20), color)
		ui.label(button, item[1], Rect2(0, 24, width - 2, 20), 13, color, true, HORIZONTAL_ALIGNMENT_CENTER)


## Функция `home`: часть поведения модуля; подробнее см. реализацию ниже.
func home(game: Variant) -> void:
	var view := content_frame(game)
	var host := mount(game, game.body, view)
	var ui: Variant = game.ui
	var width := host.size.x
	var stat_width := minf(360.0, width)
	var stats: Array = [
		["Силы", "moon", game.state.energy, Color("#73579b")],
		["Сытость", "food", game.state.food, Color("#935224")],
		["Здоровье", "heart", game.state.hp, Color("#a64559")],
	]
	var left := (width - stat_width) * 0.5
	for index in stats.size():
		var stat: Array = stats[index]
		var card_width := stat_width / 3.0 - 4.0
		var card: Panel = ui.panel(host, Rect2(left + index * stat_width / 3.0, 0, card_width, 42), SHELL, EDGE, 12)
		ui.icon(card, stat[1], Rect2(6, 9, 17, 17), stat[3])
		ui.label(card, stat[0], Rect2(25, 4, card_width - 28, 19), 12, UI.INK, true)
		ui.meter(card, Rect2(25, 28, card_width - 33, 6), stat[2] / 10.0, stat[3])
	if game.resting:
		return
	var actions_width := minf(width, 410.0)
	var start := (width - actions_width) * 0.5
	var action_y := host.size.y - 49
	var ready_action: Array = game.next_home_action()
	ui.button(host, ready_action[0], Rect2(start, action_y, actions_width - 109, 48),
		ready_action[1], UI.GREEN, 16)
	ui.button(host, "Галстук", Rect2(start + actions_width - 101, action_y, 101, 48),
		game.open_tie_mentor, Color("#e3edda"), 15)


## Функция `shop`: часть поведения модуля; подробнее см. реализацию ниже.
func shop(game: Variant) -> void:
	var view := content_frame(game)
	var pixels: float = game.ui_pixel_scale()
	if game.portrait_ui:
		var height := maxf(view.size.y * 0.55, 260 / pixels)
		height = minf(height, view.size.y)
		view.position.y = view.end.y - height
		view.size.y = height
	else:
		view.size.x = minf(view.size.x * 0.62, 446 / pixels)
	var ui: Variant = game.ui
	var host := mount(game, game.body, view)
	var titles := ["Гардероб", "Кухня", "Аптечка"]
	var tabs := ["Одежда", "Еда", "Лечение"]
	var width := host.size.x
	var list := scroll_content(game, host, 9, 112 + game.SHOP_PAGES[game.shop_tab].size() * 85
		+ (58 if game.state.hp < 5 or game.state.food < 5 else 0)
		+ (53 if game.shop_tab == 0 and not game.state.outfit.is_empty() else 0))
	width = list.custom_minimum_size.x
	ui.label(list, titles[game.shop_tab], Rect2(8, 0, width - 110, 40), 22, UI.INK, true)
	ui.button(list, "Галстук", Rect2(width - 91, 0, 87, 44), game.open_tie_mentor, UI.MINT, 14)
	for index in tabs.size():
		var slot := width / 3.0
		ui.button(list, tabs[index], Rect2(index * slot + 3, 49, slot - 6, 44),
			game.open_care_tab.bind(index), Color("#ebe1fc") if index == game.shop_tab else UI.WHITE, 14)
	var y := 102.0
	for key: String in game.SHOP_PAGES[game.shop_tab]:
		shop_item(game, list, key, y, width)
		y += 85.0
	if game.shop_tab == 0 and not game.state.outfit.is_empty():
		ui.button(list, "Домашняя одежда", Rect2(4, y, width - 8, 46), game.wear_home_outfit, UI.WHITE, 15)
		y += 54.0
	if game.state.hp < 5 or game.state.food < 5:
		ui.button(list, "Помочь бесплатно", Rect2(4, y, width - 8, 46), game.rescue_pet, UI.MINT, 15)


## Функция `shop_item`: часть поведения модуля; подробнее см. реализацию ниже.
func shop_item(game: Variant, parent: Control, key: String, y: float, width: float) -> void:
	var ui: Variant = game.ui
	var item: Dictionary = game.GameState.SHOP[key]
	var visual: Array = game.ITEMS[key]
	var card: Panel = ui.panel(parent, Rect2(3, y, width - 6, 79), Color("#fffaf0"), EDGE, 13)
	ui.icon(card, key, Rect2(8, 13, 25, 25), visual[1])
	ui.label(card, item.name, Rect2(42, 4, width - 169, 34), 15, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
	var caption: String = str(visual[0])
	if key == game.state.required_outfit():
		caption = "По погоде"
	ui.label(card, caption, Rect2(11, 36, width - 136, 37), 12, UI.MUTED, false, HORIZONTAL_ALIGNMENT_LEFT, true)
	var action := "%d монет" % item.price
	var callback: Callable = game.choose_item.bind(key)
	var equipped: bool = key == game.state.outfit
	if item.kind == "clothes":
		if equipped:
			action = "Надето"
		elif key in game.state.owned:
			action = "Надеть"
		elif game.preview_outfit != key:
			action = "Примерить"
			callback = game.try_outfit.bind(key)
	ui.button(card, action, Rect2(width - 119, 17, 105, 44), callback, UI.MINT, 14, equipped)


## Функция `bank`: часть поведения модуля; подробнее см. реализацию ниже.
func bank(game: Variant) -> void:
	var host := mount(game, game.body, centered_panel_frame(game))
	var ui: Variant = game.ui
	var list := scroll_content(game, host, 11, 357)
	var width := list.custom_minimum_size.x
	ui.label(list, "Копилка", Rect2(6, 0, width - 100, 46), 24, UI.INK, true)
	ui.button(list, "Галстук", Rect2(width - 91, 0, 87, 44), game.open_tie_mentor, UI.MINT, 14)
	for i in 2:
		var withdraw := i == 1
		var amount: int = game.state.savings if withdraw else game.state.coins
		var card: Panel = ui.panel(list, Rect2(3, 56 + i * 147, width - 6, 137),
			UI.MINT if withdraw else Color("#fffaf0"), EDGE, 15)
		ui.icon(card, "bank" if withdraw else "coin", Rect2(12, 12, 24, 24), UI.GREEN)
		ui.label(card, "В копилке" if withdraw else "В кошельке", Rect2(43, 7, width - 147, 35), 17, UI.INK, true)
		ui.label(card, str(amount), Rect2(width - 105, 5, 84, 36), 23, UI.GREEN, true, HORIZONTAL_ALIGNMENT_RIGHT)
		ui.label(card, "Вернуть в кошелёк" if withdraw else "Отложить в копилку", Rect2(12, 45, width - 30, 27), 15, UI.MUTED)
		var slot := (width - 28) / 3.0
		for j in 3:
			var coins: int = [25, 100, amount][j]
			ui.button(card, "Всё" if j == 2 else str(coins), Rect2(10 + j * slot, 81, slot - 4, 44),
				game.move_coins.bind(-coins if withdraw else coins), UI.WHITE if withdraw else UI.GREEN,
				16, coins == 0 or coins > amount)


## Функция `settings`: часть поведения модуля; подробнее см. реализацию ниже.
func settings(game: Variant) -> void:
	var host := mount(game, game.body, centered_panel_frame(game))
	var ui: Variant = game.ui
	var list := scroll_content(game, host, 12, 427 if OS.has_feature("web") else 368)
	var width := list.custom_minimum_size.x
	ui.label(list, "Настройки", Rect2(6, 0, width - 101, 47), 24, UI.INK, true)
	ui.button(list, "Галстук", Rect2(width - 91, 0, 87, 44), game.open_tie_mentor, UI.MINT, 14)
	var options := [
		["music", "Музыка"], ["effects", "Звуки игры"], ["voice", "Голос и реплики"], ["motion", "Движение и эффекты"],
	]
	for i in options.size():
		var option: Array = options[i]
		var active: bool = game.state.prefs.get(option[0], true)
		var row_y := 59 + i * 61
		ui.label(list, option[1], Rect2(7, row_y, width - 122, 45), 16, UI.INK, true, HORIZONTAL_ALIGNMENT_LEFT, true)
		ui.button(list, "Вкл" if active else "Выкл", Rect2(width - 105, row_y, 98, 45),
			game.toggle_pref.bind(option[0]), UI.MINT if active else UI.TILE, 16)
	ui.button(list, "Сбросить прогресс", Rect2(5, 308, width - 10, 45), game.ask_reset, Color("#f4ecee"), 16)
	if OS.has_feature("web"):
		ui.button(list, "Лицензии", Rect2(5, 364, width - 10, 45), game._open_licenses, UI.TILE, 15)


## Функция `scroll_content`: часть поведения модуля; подробнее см. реализацию ниже.
func scroll_content(game: Variant, host: Control, margin: float, height: float) -> Control:
	var ui: Variant = game.ui
	var shell: Panel = ui.panel(host, Rect2(Vector2.ZERO, host.size), SHELL, EDGE, 17)
	shell.mouse_filter = Control.MOUSE_FILTER_STOP
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.follow_focus = true
	ui.place(shell, scroll, Rect2(Vector2(margin, margin), host.size - Vector2.ONE * margin * 2))
	var content := Control.new()
	content.mouse_filter = Control.MOUSE_FILTER_PASS
	content.custom_minimum_size = Vector2(scroll.size.x, height)
	scroll.add_child(content)
	return content
