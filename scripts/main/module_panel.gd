extends Control
## 模組介面層：依模組目錄產生獨立內容面板；不直接操作戰鬥核心。

signal closed
signal adventure_requested

const Catalog = preload("res://scripts/main/town_module_catalog.gd")
const SettingsPanelScript = preload("res://scripts/main/settings_panel.gd")

var _module_id := ""
var _status_label: Label
var _content: VBoxContainer

func open_module(module_id: String) -> void:
	_module_id = module_id
	_build()

func _build() -> void:
	for child in get_children():
		child.queue_free()

	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _module_id == "settings":
		var settings_view := SettingsPanelScript.new()
		settings_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		settings_view.closed.connect(func(): closed.emit())
		add_child(settings_view)
		return
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.025, 0.045, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var data: Dictionary = Catalog.get_module(_module_id)
	if data.is_empty():
		data = {"title":"功能", "subtitle":"模組入口", "description":"此功能尚未建立設定資料。", "features":[], "actions":[]}

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -420
	panel.offset_top = -300
	panel.offset_right = 420
	panel.offset_bottom = 300
	panel.add_theme_stylebox_override("panel", _style(Color(0.045, 0.075, 0.11, 0.98), Color(0.95, 0.75, 0.40)))
	add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	var heading := Label.new()
	heading.text = str(data.get("title", "功能"))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", Color(1.0, 0.87, 0.57))
	header.add_child(heading)
	var close := Button.new()
	close.text = "✕ 關閉"
	close.custom_minimum_size = Vector2(110, 42)
	close.pressed.connect(func(): closed.emit())
	header.add_child(close)

	var subtitle := _label(str(data.get("subtitle", "")), 17, Color(0.72, 0.91, 0.96))
	layout.add_child(subtitle)
	var description := _label(str(data.get("description", "")), 15, Color(0.90, 0.92, 0.95))
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size = Vector2(760, 56)
	layout.add_child(description)
	layout.add_child(HSeparator.new())

	var section := _label("功能內容", 18, Color(1.0, 0.82, 0.48))
	layout.add_child(section)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 7)
	layout.add_child(_content)
	for feature in data.get("features", []):
		var line := _label("• " + str(feature), 14, Color(0.88, 0.91, 0.96))
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_content.add_child(line)

	layout.add_child(HSeparator.new())
	var actions_title := _label("快速入口", 17, Color(1.0, 0.82, 0.48))
	layout.add_child(actions_title)
	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", 8)
	actions.add_theme_constant_override("v_separation", 8)
	layout.add_child(actions)
	for action in data.get("actions", []):
		var button := Button.new()
		button.text = str(action)
		button.custom_minimum_size = Vector2(155, 40)
		button.pressed.connect(_on_action.bind(str(action)))
		actions.add_child(button)

	_status_label = _label("選擇上方功能入口以查看內容。", 13, Color(0.67, 0.91, 0.72))
	layout.add_child(_status_label)

func _on_action(action_name: String) -> void:
	if _module_id == "adventure" and action_name == "進入主線冒險":
		adventure_requested.emit()
	elif _module_id == "dungeons" or _module_id == "battle" or _module_id == "training":
		_status_label.text = action_name + "：戰鬥入口已保留，接下來會串接共用 BattleSystem。"
	elif _module_id == "guild" or _module_id == "arena" or _module_id == "leaderboard" or _module_id == "chat":
		_status_label.text = action_name + "：需要線上伺服器支援，目前顯示本機介面規格。"
	elif _module_id == "topup":
		_status_label.text = "尚未串接付款服務，不會執行任何真實交易。"
	else:
		_status_label.text = action_name + "：已選取。此入口已接通，資料操作將依對應系統逐步實作。"

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(20)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	return style
