extends Control
## 主城圖片互動層：只載入原圖，覆蓋透明熱區與動態狀態元件。

signal module_requested(module_id: String)

const BACKGROUND_PATH := "res://assets/ui/遊戲主畫面.webp"
const RED_DOT_PATH := "res://assets/ui/紅色閃亮通知圓點徽章.png"
const TASK_MARK_PATH := "res://assets/ui/金色邊框紅色驚嘆號通知徽章.png"
const REFERENCE_SIZE := Vector2(1536.0, 864.0)
const VIEW_SIZE := Vector2(1280.0, 720.0)
const SCALE_FACTOR := VIEW_SIZE / REFERENCE_SIZE

var _notification_badges: Dictionary = {}
var _task_badge: TextureRect

func _ready() -> void:
	_build()
	TownState.notification_changed.connect(_on_notification_changed)
	TownState.task_count_changed.connect(_on_task_count_changed)
	_sync_all_notifications()
	_sync_task_badge()

func _build() -> void:
	var background := TextureRect.new()
	background.name = "OriginalMainTownArtwork"
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(BACKGROUND_PATH):
		background.texture = load(BACKGROUND_PATH)
	else:
		push_error("Missing main town artwork: " + BACKGROUND_PATH)
	add_child(background)

	# 體力與貨幣數值一律由玩家狀態提供；底圖上已不含任何示意數字。
	_add_currency_display("stamina", Rect2(636, 8, 110, 40))
	_add_currency_display("gold", Rect2(856, 8, 132, 40))
	_add_currency_display("diamonds", Rect2(1102, 8, 94, 40))
	_add_currency_display("premium_gems", Rect2(1316, 8, 82, 40))
	TownState.currency_changed.connect(_refresh_currency)
	TownState.stamina_changed.connect(_on_stamina_changed)
	_refresh_currency()
	_refresh_stamina()

	# 建築透明熱區，座標以原始 1536x864 美術為準。
	_add_hotspot("smithy", Rect2(345, 205, 220, 100), "鐵匠鋪｜武器製作與強化")
	_add_hotspot("guild", Rect2(700, 145, 205, 95), "公會")
	_add_hotspot("shop", Rect2(990, 170, 190, 105), "商城")
	_add_hotspot("research", Rect2(1125, 270, 205, 110), "研究所")
	_add_hotspot("missions", Rect2(205, 285, 230, 155), "任務大廳")
	_add_hotspot("adventure", Rect2(300, 430, 235, 225), "冒險出征｜主線關卡")
	_add_hotspot("training", Rect2(535, 490, 225, 170), "訓練場")
	_add_hotspot("fashion", Rect2(825, 485, 225, 170), "時裝屋")
	_add_hotspot("inventory", Rect2(1060, 485, 205, 175), "背包")
	_add_hotspot("arena", Rect2(1070, 365, 230, 115), "競技場")
	_add_hotspot("profile", Rect2(680, 390, 215, 78), "主城中心")

	# 右側活動與設定入口。
	_add_hotspot("login_rewards", Rect2(1195, 65, 120, 120), "七日登入")
	_add_hotspot("events", Rect2(1300, 65, 120, 120), "精彩活動")
	_add_hotspot("event_center", Rect2(1400, 65, 125, 120), "限時活動")
	_add_hotspot("event_center", Rect2(1400, 175, 125, 100), "活動中心")
	_add_hotspot("welfare", Rect2(1400, 265, 125, 95), "福利")
	_add_hotspot("topup", Rect2(1400, 355, 125, 100), "儲值")
	_add_hotspot("settings", Rect2(1440, 0, 95, 70), "設定")

	# 左上玩家與社交入口。
	_add_hotspot("profile", Rect2(0, 0, 150, 115), "玩家資料")
	_add_hotspot("mail", Rect2(15, 125, 70, 70), "信件")
	_add_hotspot("friends", Rect2(85, 125, 70, 70), "好友")
	_add_hotspot("leaderboard", Rect2(160, 120, 70, 70), "排行")
	_add_hotspot("missions", Rect2(235, 120, 75, 70), "每日簽到與任務")

	# 左下聊天窗。
	_add_hotspot("chat", Rect2(0, 675, 470, 185), "聊天頻道")

	# 底部功能列。
	_add_hotspot("battle", Rect2(525, 730, 115, 130), "對戰")
	_add_hotspot("dungeons", Rect2(635, 730, 115, 130), "副本")
	_add_hotspot("inventory", Rect2(745, 730, 115, 130), "背包")
	_add_hotspot("fashion", Rect2(855, 730, 115, 130), "時裝")
	_add_hotspot("equipment", Rect2(965, 730, 115, 130), "強化")
	_add_hotspot("skills", Rect2(1075, 730, 115, 130), "技能")
	_add_hotspot("codex", Rect2(1185, 730, 105, 130), "圖鑑")
	_add_hotspot("achievements", Rect2(1285, 730, 105, 130), "成就")
	_add_hotspot("leaderboard", Rect2(1385, 730, 100, 130), "排行")
	_add_hotspot("other", Rect2(1480, 730, 56, 130), "其他")

	# 紅點僅代表有尚未查看的新內容；點開對應入口即清除。
	_add_notification_badge("login_rewards", Rect2(1280, 72, 30, 30))
	_add_notification_badge("events", Rect2(1385, 72, 30, 30))
	_add_notification_badge("event_center", Rect2(1490, 72, 30, 30))
	_add_notification_badge("event_center", Rect2(1490, 180, 30, 30))
	_add_notification_badge("welfare", Rect2(1490, 270, 30, 30))
	_add_notification_badge("topup", Rect2(1490, 360, 30, 30))
	_add_notification_badge("settings", Rect2(1490, 0, 30, 30))
	_add_notification_badge("battle", Rect2(620, 735, 28, 28))
	_add_notification_badge("dungeons", Rect2(735, 735, 28, 28))
	_add_notification_badge("inventory", Rect2(845, 735, 28, 28))
	_add_notification_badge("fashion", Rect2(955, 735, 28, 28))
	_add_notification_badge("equipment", Rect2(1065, 735, 28, 28))
	_add_notification_badge("skills", Rect2(1175, 735, 28, 28))
	_add_notification_badge("codex", Rect2(1285, 735, 28, 28))
	_add_notification_badge("achievements", Rect2(1390, 735, 28, 28))
	_add_notification_badge("leaderboard", Rect2(1490, 735, 28, 28))
	_add_notification_badge("other", Rect2(1510, 735, 24, 24))

	# 任務驚嘆號與紅點不同：只依目前可處理任務數量顯示。
	_task_badge = TextureRect.new()
	_task_badge.texture = load(TASK_MARK_PATH) if ResourceLoader.exists(TASK_MARK_PATH) else null
	_task_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_task_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	_task_badge.position = Vector2(365, 295) * SCALE_FACTOR
	_task_badge.size = Vector2(52, 52) * SCALE_FACTOR
	_task_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_task_badge)

func _add_hotspot(module_id: String, reference_rect: Rect2, hint: String) -> void:
	var button := Button.new()
	button.name = "Hotspot_" + module_id
	button.position = reference_rect.position * SCALE_FACTOR
	button.size = reference_rect.size * SCALE_FACTOR
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.text = ""
	button.tooltip_text = hint
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.modulate = Color(1.0, 1.0, 1.0, 0.01)
	button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.pressed.connect(func():
		TownState.acknowledge_module(module_id)
		module_requested.emit(module_id)
	)
	add_child(button)

func _add_currency_display(currency_key: String, reference_rect: Rect2) -> void:
	# 不建立額外底框，保留原本圖示與底板，只顯示一組動態數字。
	var value := Label.new()
	value.name = "Currency_" + currency_key
	value.text = "0"
	value.position = reference_rect.position * SCALE_FACTOR
	value.size = reference_rect.size * SCALE_FACTOR
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value.add_theme_font_size_override("font_size", 19)
	value.add_theme_color_override("font_color", Color.WHITE)
	value.add_theme_color_override("font_shadow_color", Color(0.02, 0.025, 0.04, 0.95))
	value.add_theme_constant_override("shadow_offset_x", 1)
	value.add_theme_constant_override("shadow_offset_y", 1)
	value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(value)

func _refresh_currency() -> void:
	for key in ["gold", "diamonds", "premium_gems"]:
		var value := get_node_or_null("Currency_" + key) as Label
		if value != null:
			value.text = _format_number(int(TownState.get(key)))

func _refresh_stamina() -> void:
	var value := get_node_or_null("Currency_stamina") as Label
	if value != null:
		value.text = "%d/%d" % [TownState.stamina, TownState.max_stamina]

func _on_stamina_changed(_current: int, _maximum: int) -> void:
	_refresh_stamina()

## 加上千分位逗號，例如 19800000 -> 19,800,000。
func _format_number(amount: int) -> String:
	var digits := str(absi(amount))
	var result := ""
	while digits.length() > 3:
		result = "," + digits.substr(digits.length() - 3) + result
		digits = digits.substr(0, digits.length() - 3)
	result = digits + result
	return ("-" + result) if amount < 0 else result

func _add_notification_badge(module_id: String, reference_rect: Rect2) -> void:
	var badge := TextureRect.new()
	badge.texture = load(RED_DOT_PATH) if ResourceLoader.exists(RED_DOT_PATH) else null
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	badge.position = reference_rect.position * SCALE_FACTOR
	badge.size = reference_rect.size * SCALE_FACTOR
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.visible = TownState.has_new_content(module_id)
	add_child(badge)
	if not _notification_badges.has(module_id):
		_notification_badges[module_id] = []
	_notification_badges[module_id].append(badge)

func _sync_all_notifications() -> void:
	for module_id in _notification_badges.keys():
		_on_notification_changed(str(module_id), TownState.has_new_content(str(module_id)))

func _on_notification_changed(module_id: String, should_show_badge: bool) -> void:
	if not _notification_badges.has(module_id):
		return
	for badge in _notification_badges[module_id]:
		if is_instance_valid(badge):
			badge.visible = should_show_badge

func _sync_task_badge() -> void:
	if is_instance_valid(_task_badge):
		_task_badge.visible = TownState.has_pending_tasks()

func _on_task_count_changed(_count: int) -> void:
	_sync_task_badge()
