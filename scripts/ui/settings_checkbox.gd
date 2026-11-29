extends Control
## 設定介面專用勾選框：本身大小即方框大小，點擊方框或右側文字都可切換。

signal toggled(checked: bool)

const CHECK_TEXTURE_PATH := "res://assets/ui/settings_check_on.png"
# 勾選圖中方框所占的區域（相對於整張 196x178 圖片）。
const TEXTURE_SIZE := Vector2(196.0, 178.0)
const BOX_IN_TEXTURE := Rect2(3.0, 8.0, 171.0, 169.0)

var checked: bool = false: set = set_checked
## 可點擊範圍向右延伸的寬度，用來涵蓋選項文字。
var label_hit_width: float = 0.0
## 單選群組：已勾選時再點一次不會取消。
var radio: bool = false

var _texture: Texture2D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	focus_mode = Control.FOCUS_NONE
	if ResourceLoader.exists(CHECK_TEXTURE_PATH):
		_texture = load(CHECK_TEXTURE_PATH) as Texture2D
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func set_checked(new_value: bool) -> void:
	if checked == new_value:
		return
	checked = new_value
	queue_redraw()

func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2(-4, -4), size + Vector2(8.0 + label_hit_width, 8.0)).has_point(point)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		accept_event()
		if radio and checked:
			return
		checked = not checked
		toggled.emit(checked)

func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.72, 0.66, 0.61) if not checked else Color(0.93, 0.85, 0.75)
	box.border_color = Color(0.45, 0.33, 0.24)
	box.set_border_width_all(2)
	box.set_corner_radius_all(int(minf(size.x, size.y) * 0.2))
	box.anti_aliasing = true
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	if not checked:
		return
	if _texture == null:
		var points := PackedVector2Array([size * Vector2(0.15, 0.5), size * Vector2(0.42, 0.8), size * Vector2(1.05, 0.05)])
		draw_polyline(points, Color(1.0, 0.82, 0.05), 6.0, true)
		return
	var scale_factor := size / BOX_IN_TEXTURE.size
	draw_texture_rect(_texture, Rect2(-BOX_IN_TEXTURE.position * scale_factor, TEXTURE_SIZE * scale_factor), false)
