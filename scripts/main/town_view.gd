extends Control
## 主城圖片互動層。
## 正式背景必須使用使用者提供的 1536x864 原圖：
## res://assets/ui/main_town.webp
## 圖片內已經包含建築、資源 HUD、聊天與底部圖示；此腳本不重畫任何視覺元素，
## 只在原圖上覆蓋透明點擊熱區。

signal module_requested(module_id: String)

const BACKGROUND_PATH := "res://assets/ui/main_town.webp"
const REFERENCE_SIZE := Vector2(1536.0, 864.0)
const VIEW_SIZE := Vector2(1280.0, 720.0)
const SCALE_FACTOR := VIEW_SIZE / REFERENCE_SIZE

func _ready() -> void:
	_build()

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
		var missing := ColorRect.new()
		missing.color = Color(0.08, 0.10, 0.14, 1.0)
		missing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		missing.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(missing)
		var warning := Label.new()
		warning.text = "缺少主城原圖：請將你提供的 1536×864 圖片放到 assets/ui/main_town.webp"
		warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warning.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warning.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		warning.add_theme_color_override("font_color", Color.WHITE)
		warning.add_theme_font_size_override("font_size", 24)
		add_child(warning)
	add_child(background)

	# 建築熱區：以下座標全部以使用者提供的 1536x864 原圖為基準。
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
	_add_hotspot("profile", Rect2(665, 205, 245, 275), "主城中心")

	# 右側活動圖示與上方設定按鈕。
	_add_hotspot("login_rewards", Rect2(1195, 65, 120, 120), "七日登入")
	_add_hotspot("events", Rect2(1300, 65, 120, 120), "精彩活動")
	_add_hotspot("event_center", Rect2(1400, 65, 125, 120), "限時活動")
	_add_hotspot("event_center", Rect2(1400, 175, 125, 100), "活動中心")
	_add_hotspot("welfare", Rect2(1400, 265, 125, 95), "福利")
	_add_hotspot("topup", Rect2(1400, 355, 125, 100), "儲值")
	_add_hotspot("settings", Rect2(1440, 0, 95, 70), "設定")

	# 左上角玩家資訊、信件、好友、排行、日曆；不改動原圖文字與圖示。
	_add_hotspot("profile", Rect2(0, 0, 360, 130), "玩家資料")
	_add_hotspot("chat", Rect2(15, 125, 290, 70), "信件、好友與社交")
	_add_hotspot("leaderboard", Rect2(160, 120, 70, 70), "排行")
	_add_hotspot("missions", Rect2(235, 120, 75, 70), "每日簽到與任務")

	# 左下聊天窗。
	_add_hotspot("chat", Rect2(0, 675, 470, 185), "聊天頻道")

	# 底部功能列。保留原圖圖示，透明熱區只負責接收點擊。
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
	button.pressed.connect(func(): module_requested.emit(module_id))
	add_child(button)
