extends Control
## 使用同一個固定畫布呈現兩個設定頁，所有互動控制項都保持可見且可操作。

signal closed

const BASIC_ART := "res://assets/ui/卡通風格中文遊戲設置介面.png"
const FUNCTION_ART := "res://assets/ui/卡通風格遊戲設定介面.png"
const REFERENCE_SIZE := Vector2(1536.0, 864.0)
const SCALE_FACTOR := Vector2(1280.0, 720.0) / REFERENCE_SIZE

var _background: TextureRect
var _controls_layer: Control
var _tab := "basic"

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
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_background)

	_controls_layer = Control.new()
	_controls_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_controls_layer.mouse_filter = Control.MOUSE_FILTER_PASS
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

	# 兩個頁籤、關閉及返回按鈕使用固定座標與固定尺寸，不隨頁面切換改變。
	_add_tab_button("基礎", "basic", Rect2(1390, 250, 125, 105))
	_add_tab_button("功能", "function", Rect2(1390, 365, 125, 105))
	_add_overlay_button("✕", Rect2(1450, 160, 75, 75), func(): closed.emit(), 28)
	_add_overlay_button("返回主城", Rect2(1030, 755, 230, 65), func(): closed.emit(), 19)

	if _tab == "basic":
		_add_audio_row("音樂", "music", 100, 260)
		_add_audio_row("音效", "sfx", 100, 335)
		_add_audio_row("語音", "voice", 100, 410)
		_add_slider("跑動速度", "run_speed", 1, 5, 3, Rect2(830, 485, 300, 44))
	else:
		_add_option_row("語言", "language", ["繁體中文", "简体中文", "English"], Rect2(790, 260, 340, 48))
		_add_option_row("FPS 上限", "fps_limit", ["30 FPS", "60 FPS", "90 FPS", "120 FPS"], Rect2(790, 335, 340, 48))
		_add_toggle_row("畫面震動", "screen_shake", Rect2(790, 410, 340, 50))
		_add_toggle_row("受擊傷害數字", "show_damage", Rect2(790, 475, 340, 50))
		_add_toggle_row("震動回饋", "vibration", Rect2(790, 540, 340, 50))

func _add_audio_row(_label_text: String, prefix: String, default_value: float, y: float) -> void:
	var enabled_key := prefix + "_enabled"
	var volume_key := prefix + "_volume"
	_add_toggle_row("", enabled_key, Rect2(720, y, 52, 48))
	_add_slider("", volume_key, 0, 100, default_value, Rect2(820, y + 3, 310, 42))

func _add_slider(label_text: String, key: String, minimum: float, maximum: float, fallback: float, rect: Rect2) -> void:
	if not label_text.is_empty():
		var label := _label(label_text, 18)
		label.position = (rect.position - Vector2(150, 0)) * SCALE_FACTOR
		label.size = Vector2(145, 42) * SCALE_FACTOR
		_controls_layer.add_child(label)

	var slider := HSlider.new()
	slider.position = rect.position * SCALE_FACTOR
	slider.size = rect.size * SCALE_FACTOR
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 1
	slider.value = float(TownState.get_setting(key, fallback))
	slider.focus_mode = Control.FOCUS_ALL

	var value_label := _label(str(int(slider.value)), 15)
	value_label.position = (rect.position + Vector2(rect.size.x - 35, -5)) * SCALE_FACTOR
	value_label.size = Vector2(35, 40) * SCALE_FACTOR
	_controls_layer.add_child(value_label)

	slider.value_changed.connect(func(value: float):
		value_label.text = str(int(value))
		if key == "run_speed":
			TownState.set_setting(key, int(value))
		else:
			TownState.set_setting(key, value)
	)
	_controls_layer.add_child(slider)

func _add_toggle_row(label_text: String, key: String, rect: Rect2) -> void:
	var check_image := TextureRect.new()
	var check_path := "res://assets/ui/金色勾選方框圖示.png"
	check_image.texture = null
	if ResourceLoader.exists(check_path):
		check_image.texture = load(check_path) as Texture2D
	check_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	check_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	check_image.position = rect.position * SCALE_FACTOR
	check_image.size = Vector2(42, 42) * SCALE_FACTOR
	check_image.visible = bool(TownState.get_setting(key, true))
	check_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_controls_layer.add_child(check_image)

	var hit := Button.new()
	hit.position = rect.position * SCALE_FACTOR
	hit.size = Vector2(48, 48) * SCALE_FACTOR
	hit.flat = true
	hit.text = ""
	hit.focus_mode = Control.FOCUS_NONE
	hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus"]:
		hit.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	hit.pressed.connect(func():
		var next_value: bool = not bool(TownState.get_setting(key, true))
		TownState.set_setting(key, next_value)
		check_image.visible = next_value
	)
	_controls_layer.add_child(hit)

	if not label_text.is_empty():
		var label := _label(label_text, 18)
		label.position = (rect.position + Vector2(55, 0)) * SCALE_FACTOR
		label.size = Vector2(230, 48) * SCALE_FACTOR
		_controls_layer.add_child(label)

func _add_option_row(label_text: String, key: String, options: Array, rect: Rect2) -> void:
	var label := _label(label_text, 18)
	label.position = (rect.position - Vector2(140, 0)) * SCALE_FACTOR
	label.size = Vector2(135, 48) * SCALE_FACTOR
	_controls_layer.add_child(label)

	var option := OptionButton.new()
	option.position = rect.position * SCALE_FACTOR
	option.size = rect.size * SCALE_FACTOR
	option.focus_mode = Control.FOCUS_ALL
	for item in options:
		option.add_item(str(item))
	var current := str(TownState.get_setting(key, options[0]))
	for i in range(options.size()):
		if str(options[i]) == current:
			option.select(i)
	option.item_selected.connect(func(index: int):
		TownState.set_setting(key, options[index])
	)
	_controls_layer.add_child(option)

func _add_tab_button(text_value: String, tab_name: String, rect: Rect2) -> void:
	var button := _button(text_value, rect, 18)
	button.pressed.connect(func(): _show_tab(tab_name))
	_controls_layer.add_child(button)

func _add_overlay_button(text_value: String, rect: Rect2, callback: Callable, font_size: int) -> void:
	var button := _button(text_value, rect, font_size)
	button.pressed.connect(callback)
	_controls_layer.add_child(button)

func _button(text_value: String, rect: Rect2, font_size: int) -> Button:
	var button := Button.new()
	button.text = text_value
	button.tooltip_text = text_value
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.position = rect.position * SCALE_FACTOR
	button.size = rect.size * SCALE_FACTOR
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(0.30, 0.17, 0.07))
	button.add_theme_color_override("font_hover_color", Color(0.12, 0.08, 0.03))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.96, 0.82, 0.54, 0.92)
	normal.border_color = Color(0.52, 0.30, 0.10, 0.95)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(1.0, 0.91, 0.68, 0.98)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.83, 0.66, 0.37, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button

func _label(text_value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.34, 0.22, 0.13))
	return label
