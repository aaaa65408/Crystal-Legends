extends Control
## 原創登入入口：社群登入目前為展示按鈕，訪客體驗可直接進入本機遊戲。

const HUB_SCENE := "res://scenes/menu/GameHub.tscn"
const BG_PATH := "res://assets/backgrounds/03_冰雪王國.png"

var _dialog: AcceptDialog

func _ready() -> void:
	_build_screen()

func _build_screen() -> void:
	var bg := TextureRect.new()
	bg.texture = load(BG_PATH)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var tint := ColorRect.new()
	tint.color = Color(0.035, 0.045, 0.12, 0.43)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tint)

	var decor := Label.new()
	decor.text = "✦   ✧       ❋       ✦"
	decor.add_theme_font_size_override("font_size", 30)
	decor.add_theme_color_override("font_color", Color(1.0, 0.88, 0.68, 0.75))
	decor.position = Vector2(50, 42)
	add_child(decor)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(430, 470)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -215
	panel.offset_top = -235
	panel.offset_right = 215
	panel.offset_bottom = 235
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.045, 0.055, 0.10, 0.92), Color(0.92, 0.72, 0.38, 0.9), 24))
	add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	content.add_theme_constant_override("margin_left", 26)
	content.add_theme_constant_override("margin_right", 26)
	content.add_theme_constant_override("margin_top", 24)
	content.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(content)

	var emblem := Label.new()
	emblem.text = "✧  A R C A N E   A R E N A  ✧"
	emblem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	emblem.add_theme_font_size_override("font_size", 27)
	emblem.add_theme_color_override("font_color", Color(1.0, 0.82, 0.48))
	content.add_child(emblem)

	var subtitle := Label.new()
	subtitle.text = "冒險即將開始・選擇你的登入方式"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.83, 0.87, 0.98))
	content.add_child(subtitle)

	var line := HSeparator.new()
	content.add_child(line)

	_add_login_button(content, "使用 Apple 登入", "◆", Color(0.94, 0.95, 1.0), Color(0.10, 0.12, 0.18), _on_external_login)
	_add_login_button(content, "使用 Facebook 登入", "f", Color(0.18, 0.43, 0.82), Color.WHITE, _on_external_login)
	_add_login_button(content, "使用 Google 登入", "G", Color(0.96, 0.96, 0.98), Color(0.16, 0.18, 0.22), _on_external_login)

	var guest := Button.new()
	guest.text = "立即體驗　›"
	guest.custom_minimum_size = Vector2(0, 54)
	guest.add_theme_font_size_override("font_size", 22)
	guest.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
	guest.add_theme_stylebox_override("normal", _panel_style(Color(0.76, 0.30, 0.12), Color(1.0, 0.78, 0.37), 16))
	guest.add_theme_stylebox_override("hover", _panel_style(Color(0.91, 0.40, 0.15), Color(1.0, 0.9, 0.55), 16))
	guest.pressed.connect(_enter_game)
	content.add_child(guest)

	var note := Label.new()
	note.text = "訪客模式：資料儲存於本機裝置"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color(0.72, 0.75, 0.86))
	content.add_child(note)

	_dialog = AcceptDialog.new()
	_dialog.title = "登入服務"
	_dialog.dialog_text = "第三方帳號驗證尚未串接。\n目前可使用「立即體驗」進入本機遊戲。"
	add_child(_dialog)

	var version := Label.new()
	version.text = "CLIENT 0.1.0  ·  ORIGINAL PROJECT"
	version.add_theme_font_size_override("font_size", 12)
	version.add_theme_color_override("font_color", Color(1, 1, 1, 0.72))
	version.anchor_left = 1.0
	version.anchor_top = 1.0
	version.anchor_right = 1.0
	version.anchor_bottom = 1.0
	version.offset_left = -300
	version.offset_top = -34
	version.offset_right = -24
	version.offset_bottom = -12
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)

func _add_login_button(parent: VBoxContainer, title: String, symbol: String, fill: Color, text_color: Color, callback: Callable) -> void:
	var button := Button.new()
	button.text = symbol + "     " + title
	button.custom_minimum_size = Vector2(0, 52)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_stylebox_override("normal", _panel_style(fill, Color(0.78, 0.82, 0.92, 0.8), 12))
	button.add_theme_stylebox_override("hover", _panel_style(fill.lightened(0.10), Color(1, 0.85, 0.48), 12))
	button.pressed.connect(callback)
	parent.add_child(button)

func _on_external_login() -> void:
	_dialog.popup_centered()

func _enter_game() -> void:
	SceneRouter.change_to(HUB_SCENE)

func _panel_style(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style
