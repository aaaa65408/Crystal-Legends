extends Control
## 設定介面：底圖只保留外框與文字，滑桿與勾選框皆為可操作的實際控制項。
## 所有座標以各頁底圖的原始像素為準，再依畫面大小換算。

signal closed

const SliderScript = preload("res://scripts/ui/settings_slider.gd")
const CheckboxScript = preload("res://scripts/ui/settings_checkbox.gd")

const BASIC_ART := "res://assets/ui/卡通風格中文遊戲設置介面.png"
const FUNCTION_ART := "res://assets/ui/卡通風格遊戲設定介面.png"
const VIEW_SIZE := Vector2(1280.0, 720.0)
const LOGIN_SCENE := "res://scenes/menu/Login.tscn"

# 功能頁勾選框：[設定鍵, 欄位(0 左 / 1 右), 方框底邊 y, 文字寬度]
const FUNCTION_TOGGLES := [
	["fx_weapon", 0, 215, 150], ["fx_bond", 1, 215, 150],
	["league_card", 0, 282, 190], ["high_fps_battle", 1, 282, 260],
	["guide", 0, 524, 150], ["auto_power_gauge", 1, 524, 260],
	["reject_friend_add", 0, 583, 230], ["reject_stranger_message", 1, 583, 260],
	["reject_stranger_invite", 0, 641, 260], ["friend_online_notice", 1, 641, 230],
	["mute_vip_online", 0, 700, 290], ["bag_red_dot", 1, 700, 370],
	["vibration", 0, 760, 300], ["reject_stranger_mail", 1, 760, 260],
	["codex_expire_notice", 0, 821, 370], ["title_expire_notice", 1, 821, 230],
]
# 羅盤模式為單選：[模式, 欄位, 方框底邊 y]
const COMPASS_MODES := [[1, 0, 373], [2, 1, 373], [3, 0, 436]]
const FUNCTION_COLUMN_X := [484.0, 947.0]

var _background: TextureRect
var _controls_layer: Control
var _tab := "basic"
var _scale := Vector2.ONE

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()

func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.free()

	_background = TextureRect.new()
	_background.name = "UploadedSettingsArtwork"
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_SCALE
	_background.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_background)

	_controls_layer = Control.new()
	_controls_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_controls_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_controls_layer)
	_show_tab(_tab)

func _show_tab(tab_name: String) -> void:
	_tab = tab_name
	var art_path := BASIC_ART if _tab == "basic" else FUNCTION_ART
	_background.texture = null
	if ResourceLoader.exists(art_path):
		_background.texture = load(art_path) as Texture2D

	for child in _controls_layer.get_children():
		_controls_layer.remove_child(child)
		child.queue_free()

	if _background.texture == null:
		var warning := Label.new()
		warning.text = "設定介面圖片尚未匯入，請確認 assets/ui 內的兩張設定圖片。"
		warning.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warning.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_controls_layer.add_child(warning)
		_scale = Vector2.ONE
		_add_hotspot(Rect2(VIEW_SIZE.x - 90.0, 10.0, 80.0, 80.0), func(): closed.emit(), "關閉")
		return

	_scale = VIEW_SIZE / _background.texture.get_size()
	if _tab == "basic":
		_build_basic_page()
	else:
		_build_function_page()

func _build_basic_page() -> void:
	# 底圖上既有的關閉、頁籤與返回登入按鈕，以透明熱區接上功能。
	_add_hotspot(Rect2(1398, 46, 102, 98), func(): closed.emit(), "關閉")
	_add_hotspot(Rect2(1380, 158, 106, 210), func(): _show_tab("basic"), "基礎")
	_add_hotspot(Rect2(1380, 378, 106, 212), func(): _show_tab("function"), "功能")
	_add_hotspot(Rect2(912, 752, 336, 100), func(): SceneRouter.change_to(LOGIN_SCENE), "返回登入")

	var row_centers := [243.0, 339.0, 435.0]
	var prefixes := ["music", "sfx", "voice"]
	for i in range(prefixes.size()):
		var center_y: float = row_centers[i]
		var prefix: String = prefixes[i]
		_add_checkbox(prefix + "_enabled", Rect2(735, center_y - 22, 46, 44), 110.0)
		_add_slider(prefix + "_volume", 0, 100, 100, Rect2(918, center_y - 37, 428, 74), 0)
	_add_slider("run_speed", 1, 5, 3, Rect2(898, 496, 450, 90), 5)

func _build_function_page() -> void:
	_add_hotspot(Rect2(1508, 32, 94, 94), func(): closed.emit(), "關閉")
	_add_hotspot(Rect2(1458, 152, 124, 176), func(): _show_tab("basic"), "基礎")
	_add_hotspot(Rect2(1458, 338, 124, 184), func(): _show_tab("function"), "功能")

	for entry in FUNCTION_TOGGLES:
		var x: float = FUNCTION_COLUMN_X[int(entry[1])]
		_add_checkbox(str(entry[0]), Rect2(x, float(entry[2]) - 46.0, 52, 46), float(entry[3]))

	var compass_boxes: Array = []
	for entry in COMPASS_MODES:
		var mode := int(entry[0])
		var x: float = FUNCTION_COLUMN_X[int(entry[1])]
		var box := CheckboxScript.new()
		box.radio = true
		box.label_hit_width = 110.0 * _scale.x
		box.checked = int(TownState.get_setting("compass_mode", 1)) == mode
		_place(box, Rect2(x, float(entry[2]) - 46.0, 52, 46))
		box.toggled.connect(func(_checked: bool):
			TownState.set_setting("compass_mode", mode)
			for other in compass_boxes:
				if other != box:
					other.checked = false
		)
		compass_boxes.append(box)
		_controls_layer.add_child(box)

func _place(control: Control, art_rect: Rect2) -> void:
	control.position = art_rect.position * _scale
	control.size = art_rect.size * _scale

func _add_checkbox(key: String, art_rect: Rect2, label_width: float) -> void:
	var box := CheckboxScript.new()
	box.label_hit_width = label_width * _scale.x
	box.checked = bool(TownState.get_setting(key, true))
	_place(box, art_rect)
	box.toggled.connect(func(checked: bool): TownState.set_setting(key, checked))
	_controls_layer.add_child(box)

func _add_slider(key: String, minimum: float, maximum: float, fallback: float, art_rect: Rect2, segments: int) -> void:
	var slider := SliderScript.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 1.0
	slider.segments = segments
	slider.value = float(TownState.get_setting(key, fallback))
	_place(slider, art_rect)
	slider.value_changed.connect(func(value: float):
		if segments > 0:
			TownState.set_setting(key, int(value))
		else:
			TownState.set_setting(key, value)
	)
	_controls_layer.add_child(slider)

func _add_hotspot(art_rect: Rect2, callback: Callable, hint: String) -> void:
	var button := Button.new()
	button.flat = true
	button.text = ""
	button.tooltip_text = hint
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_place(button, art_rect)
	button.pressed.connect(callback)
	_controls_layer.add_child(button)
