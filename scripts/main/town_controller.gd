extends Control
## 主城控制層：協調主城視圖、功能模組與場景路由。

const TownViewScript = preload("res://scripts/main/town_view.gd")
const ModulePanelScript = preload("res://scripts/main/module_panel.gd")

var _town_view: Control
var _module_panel: Control

func _ready() -> void:
	_town_view = TownViewScript.new()
	_town_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_town_view.module_requested.connect(_open_module)
	add_child(_town_view)

	_module_panel = ModulePanelScript.new()
	_module_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_module_panel.closed.connect(_close_module)
	_module_panel.adventure_requested.connect(_open_adventure)
	_module_panel.visible = false
	add_child(_module_panel)

func _open_module(module_id: String) -> void:
	_module_panel.open_module(module_id)
	_module_panel.visible = true
	_town_view.visible = false

func _close_module() -> void:
	_module_panel.visible = false
	_town_view.visible = true

func _open_adventure() -> void:
	SceneRouter.change_to("res://scenes/menu/ModeSelect.tscn")
