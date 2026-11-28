extends Control
## 主城呈現層：只負責畫面、建築熱區與介面事件，不直接處理遊戲資料。

signal module_requested(module_id: String)
signal adventure_requested

const BACKGROUND_PATH := "res://assets/backgrounds/01_森林瀑布.png"

func _ready() -> void:
	_build()

func _build() -> void:
	var background := TextureRect.new()
	background.texture = load(BACKGROUND_PATH)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var tint := ColorRect.new()
	tint.color = Color(0.025, 0.07, 0.09, 0.30)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)

	_add_top_hud()
	_add_building("smithy", "⚒  鐵匠鋪", Vector2(255, 178), Vector2(190, 48))
	_add_building("guild", "⚑  公會", Vector2(555, 82), Vector2(170, 48))
	_add_building("shop", "🎁  商城", Vector2(875, 174), Vector2(170, 48))
	_add_building("research", "⚗  研究所", Vector2(1015, 285), Vector2(190, 48))
	_add_building("missions", "❕  任務大廳", Vector2(155, 330), Vector2(210, 48))
	_add_building("adventure", "⚔  冒險出征", Vector2(260, 520), Vector2(210, 50), true)
	_add_building("training", "◎  訓練場", Vector2(505, 548), Vector2(190, 50))
	_add_building("fashion", "♟  時裝屋", Vector2(735, 548), Vector2(190, 50))
	_add_building("inventory", "▣  背包", Vector2(975, 510), Vector2(170, 50))
	_add_building("arena", "⚔  競技場", Vector2(1005, 395), Vector2(190, 48))
	_add_building("profile", "✦  主城 / 個人資料", Vector2(515, 365), Vector2(250, 54))

	_add_right_menu()
	_add_bottom_bar()
	_add_chat()

func _add_top_hud() -> void:
	var profile := _panel(Vector2(16, 12), Vector2(260, 82))
	add_child(profile)
	var profile_text := _label("冒險者　Lv.01\n戰力 120　經驗 0 / 100", 17, Color(1.0, 0.92, 0.75))
	profile_text.position = Vector2(28, 22)
	profile_text.size = Vector2(230, 60)
	add_child(profile_text)
	var profile_button := _hotspot(Vector2(16, 12), Vector2(260, 82), "玩家個人資料")
	profile_button.pressed.connect(func(): module_requested.emit("profile"))
	add_child(profile_button)

	var resources := _panel(Vector2(292, 18), Vector2(800, 58))
	add_child(resources)
	var resource_text := _label("⚡  200 / 200     ◉  1,000,000     ◆  1,000     ✧  20", 19, Color(1.0, 0.91, 0.62))
	resource_text.position = Vector2(315, 30)
	resource_text.size = Vector2(750, 38)
	add_child(resource_text)
	var resource_button := _hotspot(Vector2(292, 18), Vector2(800, 58), "資源詳情與取得途徑")
	resource_button.pressed.connect(func(): module_requested.emit("welfare"))
	add_child(resource_button)

	var settings := _gold_button("⚙", Vector2(1180, 18), Vector2(76, 58))
	settings.pressed.connect(func(): module_requested.emit("settings"))
	add_child(settings)

func _add_right_menu() -> void:
	var entries := [
		["login_rewards", "🎁  七日登入"],
		["events", "🎀  精彩活動"],
		["event_center", "📣  限時活動"],
		["welfare", "🎁  福利"],
		["topup", "💎  儲值"]
	]
	for i in range(entries.size()):
		var button := _gold_button(entries[i][1], Vector2(1120, 100 + i * 83), Vector2(145, 58))
		button.add_theme_font_size_override("font_size", 16)
		var module_id: String = entries[i][0]
		button.pressed.connect(func(): module_requested.emit(module_id))
		add_child(button)

func _add_bottom_bar() -> void:
	var entries := [
		["battle", "◎\n對戰"], ["dungeons", "▣\n副本"], ["inventory", "▤\n背包"],
		["fashion", "♟\n時裝"], ["equipment", "⚒\n強化"], ["skills", "✧\n技能"],
		["codex", "◇\n圖鑑"], ["achievements", "♛\n成就"], ["leaderboard", "▦\n排行"],
		["other", "☷\n其他"]
	]
	var bar := _panel(Vector2(390, 620), Vector2(866, 86))
	add_child(bar)
	for i in range(entries.size()):
		var button := Button.new()
		button.text = entries[i][1]
		button.position = Vector2(400 + i * 85, 625)
		button.size = Vector2(80, 76)
		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_color_override("font_color", Color(1.0, 0.93, 0.75))
		button.add_theme_stylebox_override("normal", _button_style(Color(0.08, 0.12, 0.18, 0.94)))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.24, 0.20, 0.15, 0.98)))
		var module_id: String = entries[i][0]
		button.pressed.connect(func(): module_requested.emit(module_id))
		add_child(button)

func _add_chat() -> void:
	var chat := _panel(Vector2(18, 600), Vector2(350, 105))
	add_child(chat)
	var text := _label("【世界】歡迎來到冒險者主城！\n【系統】完成任務可獲得金幣與材料。", 13, Color(0.85, 0.95, 0.98))
	text.position = Vector2(30, 610)
	text.size = Vector2(325, 66)
	add_child(text)
	var chat_button := _hotspot(Vector2(18, 600), Vector2(350, 105), "開啟聊天頻道")
	chat_button.pressed.connect(func(): module_requested.emit("chat"))
	add_child(chat_button)

func _add_building(module_id: String, title: String, position: Vector2, size: Vector2, highlighted: bool = false) -> void:
	var button := _gold_button(title, position, size)
	if highlighted:
		button.add_theme_stylebox_override("normal", _button_style(Color(0.66, 0.25, 0.10, 0.98)))
		button.add_theme_font_size_override("font_size", 19)
	button.pressed.connect(func(): module_requested.emit(module_id))
	add_child(button)

func _panel(position: Vector2, size: Vector2) -> Panel:
	var panel := Panel.new()
	panel.position = position
	panel.size = size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _button_style(Color(0.025, 0.055, 0.09, 0.80)))
	return panel

func _gold_button(text_value: String, position: Vector2, size: Vector2) -> Button:
	var button := Button.new()
	button.text = text_value
	button.position = position
	button.size = size
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
	button.add_theme_stylebox_override("normal", _button_style(Color(0.10, 0.13, 0.17, 0.94)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.25, 0.21, 0.14, 0.98)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.45, 0.27, 0.12, 1.0)))
	return button

func _hotspot(position: Vector2, size: Vector2, hint: String) -> Button:
	var button := Button.new()
	button.position = position
	button.size = size
	button.tooltip_text = hint
	button.flat = true
	button.modulate = Color(1, 1, 1, 0.01)
	return button

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color(0.94, 0.75, 0.42, 0.98)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style
