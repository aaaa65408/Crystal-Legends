extends Control
## 遊戲主城入口：以原作主畫面的資訊層級為參考，採用原創美術與名稱。

const BATTLE_SETUP := "res://scenes/menu/ModeSelect.tscn"
const BG_PATH := "res://assets/backgrounds/01_森林瀑布.png"

var _dialog: AcceptDialog
var _server_label: Label

func _ready() -> void:
	_build_hub()

func _build_hub() -> void:
	var bg := TextureRect.new()
	bg.texture = load(BG_PATH)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.055, 0.075, 0.24)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var top := HBoxContainer.new()
	top.anchor_right = 1.0
	top.offset_left = 22
	top.offset_top = 18
	top.offset_right = -22
	top.offset_bottom = 92
	top.add_theme_constant_override("separation", 12)
	add_child(top)

	var profile := PanelContainer.new()
	profile.custom_minimum_size = Vector2(310, 66)
	profile.add_theme_stylebox_override("panel", _style(Color(0.035, 0.06, 0.09, 0.86), Color(0.88, 0.70, 0.40), 16))
	top.add_child(profile)
	var profile_row := HBoxContainer.new()
	profile_row.add_theme_constant_override("separation", 12)
	profile.add_child(profile_row)
	var avatar := Label.new()
	avatar.text = "✦"
	avatar.add_theme_font_size_override("font_size", 34)
	avatar.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
	profile_row.add_child(avatar)
	var identity := VBoxContainer.new()
	identity.add_theme_constant_override("separation", 1)
	profile_row.add_child(identity)
	var player := _label("冒險者　Lv. 01", 18, Color(1, 0.93, 0.78))
	identity.add_child(player)
	var power := _label("戰力： 120　　 金幣： 1,000", 12, Color(0.82, 0.9, 0.93))
	identity.add_child(power)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var currency := _label("✧  1,000     ◈  20", 18, Color(1.0, 0.91, 0.65))
	currency.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(currency)

	var title := _label("冒險者大廳", 36, Color(1.0, 0.91, 0.69))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.anchor_left = 0.5
	title.anchor_right = 0.5
	title.offset_left = -230
	title.offset_right = 230
	title.offset_top = 112
	title.offset_bottom = 160
	add_child(title)

	var subtitle := _label("選擇你的旅程，踏上下一場冒險", 16, Color(0.95, 0.96, 0.88))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.anchor_left = 0.5
	subtitle.anchor_right = 0.5
	subtitle.offset_left = -250
	subtitle.offset_right = 250
	subtitle.offset_top = 160
	subtitle.offset_bottom = 190
	add_child(subtitle)

	var center_panel := PanelContainer.new()
	center_panel.anchor_left = 0.5
	center_panel.anchor_top = 0.5
	center_panel.anchor_right = 0.5
	center_panel.anchor_bottom = 0.5
	center_panel.offset_left = -250
	center_panel.offset_top = -48
	center_panel.offset_right = 250
	center_panel.offset_bottom = 208
	center_panel.add_theme_stylebox_override("panel", _style(Color(0.04, 0.08, 0.10, 0.82), Color(0.95, 0.76, 0.43), 22))
	add_child(center_panel)
	var center := VBoxContainer.new()
	center.add_theme_constant_override("separation", 12)
	center_panel.add_child(center)
	var server_title := _label("目前伺服器", 15, Color(0.82, 0.9, 0.88))
	server_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(server_title)
	_server_label = _label("●  新手旅團  S01", 20, Color(0.56, 1.0, 0.66))
	_server_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(_server_label)
	var change_server := _make_button("切換伺服器", Color(0.22, 0.42, 0.48), 42)
	change_server.pressed.connect(_show_server_dialog)
	center.add_child(change_server)
	var enter := _make_button("進入冒險　➜", Color(0.83, 0.28, 0.12), 64)
	enter.add_theme_font_size_override("font_size", 25)
	enter.pressed.connect(_open_battle_setup)
	center.add_child(enter)

	var bottom := HBoxContainer.new()
	bottom.anchor_left = 0.5
	bottom.anchor_right = 0.5
	bottom.anchor_top = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_left = -430
	bottom.offset_top = -100
	bottom.offset_right = 430
	bottom.offset_bottom = -22
	bottom.add_theme_constant_override("separation", 12)
	add_child(bottom)
	_add_module(bottom, "角色", "查看角色資料與外觀", "♙")
	_add_module(bottom, "背包", "查看武器與道具", "▣")
	_add_module(bottom, "任務", "每日目標與冒險獎勵", "✧")
	_add_module(bottom, "圖鑑", "收集角色與敵人資訊", "◇")
	_add_module(bottom, "設定", "音效與遊戲選項", "⚙")

	var right := VBoxContainer.new()
	right.anchor_left = 1.0
	right.anchor_right = 1.0
	right.offset_left = -118
	right.offset_right = -18
	right.offset_top = 150
	right.offset_bottom = 440
	right.add_theme_constant_override("separation", 10)
	add_child(right)
	_add_side_button(right, "公告", "最新消息")
	_add_side_button(right, "活動", "限時活動")
	_add_side_button(right, "信箱", "冒險者郵件")

	_dialog = AcceptDialog.new()
	_dialog.title = "冒險大廳"
	add_child(_dialog)

	var logout := Button.new()
	logout.text = "登出"
	logout.anchor_left = 1.0
	logout.anchor_right = 1.0
	logout.offset_left = -92
	logout.offset_right = -20
	logout.offset_top = 22
	logout.offset_bottom = 58
	logout.add_theme_stylebox_override("normal", _style(Color(0.10, 0.13, 0.17, 0.85), Color(0.75, 0.79, 0.85), 10))
	logout.pressed.connect(func(): SceneRouter.change_to("res://scenes/menu/Login.tscn"))
	add_child(logout)

func _add_module(parent: HBoxContainer, name: String, description: String, symbol: String) -> void:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(145, 74)
	button.text = symbol + "  " + name + "\n" + description
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80))
	button.add_theme_stylebox_override("normal", _style(Color(0.035, 0.07, 0.09, 0.88), Color(0.82, 0.68, 0.42), 14))
	button.add_theme_stylebox_override("hover", _style(Color(0.12, 0.20, 0.20, 0.96), Color(1.0, 0.84, 0.48), 14))
	button.pressed.connect(func(): _show_module(name, description))
	parent.add_child(button)

func _add_side_button(parent: VBoxContainer, name: String, description: String) -> void:
	var button := _make_button(name, Color(0.11, 0.17, 0.22), 58)
	button.pressed.connect(func(): _show_module(name, description))
	parent.add_child(button)

func _show_module(name: String, description: String) -> void:
	_dialog.title = name
	_dialog.dialog_text = description + "\n此功能已預留介面入口，內容將在後續版本實作。"
	_dialog.popup_centered()

func _show_server_dialog() -> void:
	_dialog.title = "選擇伺服器"
	_dialog.dialog_text = "目前為本機展示版本。\n已選擇：新手旅團 S01\n伺服器列表與連線服務尚未串接。"
	_dialog.popup_centered()

func _open_battle_setup() -> void:
	SceneRouter.change_to(BATTLE_SETUP)

func _label(text_value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _make_button(text_value: String, fill: Color, height: float) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(0, height)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color(1.0, 0.95, 0.84))
	button.add_theme_stylebox_override("normal", _style(fill, Color(0.92, 0.73, 0.42), 14))
	button.add_theme_stylebox_override("hover", _style(fill.lightened(0.14), Color(1.0, 0.87, 0.55), 14))
	return button

func _style(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style
