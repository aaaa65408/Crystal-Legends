extends Control
## Optional runtime diagnostics. Hidden by default; press F3 on desktop to inspect performance.
## The overlay does not participate in gameplay state or Android touch input.

const SAMPLE_INTERVAL := 0.5
var _sample_elapsed := 0.0
var _label: Label

func _ready() -> void:
    visible = false
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_preset(Control.PRESET_TOP_LEFT)
    offset_left = 12.0
    offset_top = 98.0
    offset_right = 340.0
    offset_bottom = 218.0
    _build_label()
    set_process(false)

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
        visible = not visible
        set_process(visible)
        get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
    _sample_elapsed += delta
    if _sample_elapsed < SAMPLE_INTERVAL:
        return
    _sample_elapsed = 0.0
    _refresh_metrics()

func _build_label() -> void:
    var panel := PanelContainer.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.015, 0.025, 0.04, 0.88)
    style.border_color = Color(0.25, 0.72, 0.85, 0.9)
    style.set_border_width_all(1)
    style.set_corner_radius_all(8)
    panel.add_theme_stylebox_override("panel", style)
    add_child(panel)

    _label = Label.new()
    _label.add_theme_font_size_override("font_size", 13)
    _label.add_theme_color_override("font_color", Color(0.82, 0.95, 1.0))
    _label.add_theme_constant_override("line_spacing", 3)
    panel.add_child(_label)
    _refresh_metrics()

func _refresh_metrics() -> void:
    if _label == null:
        return
    var fps := int(Performance.get_monitor(Performance.TIME_FPS))
    var objects := int(Performance.get_monitor(Performance.OBJECT_COUNT))
    var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
    var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
    var memory_mb := float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0
    _label.text = "效能監控  (F3 關閉)\nFPS：%d\n物件：%d  節點：%d\nDraw Calls：%d\nStatic Memory：%.1f MB" % [fps, objects, nodes, draw_calls, memory_mb]
