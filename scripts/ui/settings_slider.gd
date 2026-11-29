extends Control
## 設定介面專用滑桿：自行繪製軌道、填色與握把，可用滑鼠或觸控拖曳。
## segments > 0 時為分段式（例如跑動速度 1~5）。

signal value_changed(value: float)

var min_value: float = 0.0
var max_value: float = 100.0
var step: float = 1.0
var segments: int = 0
var show_value: bool = true
var value: float = 0.0: set = set_value

var _dragging := false

const BORDER := Color(0.47, 0.25, 0.06)
const GROOVE := Color(0.80, 0.68, 0.53)
const FILL := Color(1.0, 0.60, 0.07)
const FILL_LIGHT := Color(1.0, 0.76, 0.20)
const KNOB_CORE := Color(1.0, 0.95, 0.84)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	focus_mode = Control.FOCUS_NONE

func set_value(new_value: float) -> void:
	var snapped_value := clampf(new_value, min_value, max_value)
	if step > 0.0:
		snapped_value = clampf(min_value + roundf((snapped_value - min_value) / step) * step, min_value, max_value)
	if is_equal_approx(snapped_value, value):
		return
	value = snapped_value
	queue_redraw()
	value_changed.emit(value)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.pressed:
			_set_from_x(event.position.x)
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_set_from_x(event.position.x)
		accept_event()

func _ratio() -> float:
	if is_equal_approx(max_value, min_value):
		return 0.0
	return (value - min_value) / (max_value - min_value)

func _set_from_x(x: float) -> void:
	if segments > 0:
		var track := _segment_track()
		var index := int(floor((x - track.position.x) / (track.size.x / float(segments))))
		set_value(min_value + float(clampi(index, 0, segments - 1)))
		return
	var radius := _knob_radius()
	var left := _track_left() + radius
	var right := size.x - radius - 4.0
	set_value(min_value + clampf((x - left) / maxf(1.0, right - left), 0.0, 1.0) * (max_value - min_value))

func _knob_radius() -> float:
	return minf(size.y * 0.5 - 4.0, 22.0)

func _track_left() -> float:
	return 6.0

func _box(color: Color, radius: float, border: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = BORDER
	box.set_border_width_all(int(border))
	box.set_corner_radius_all(int(radius))
	box.anti_aliasing = true
	return box

func _draw() -> void:
	if segments > 0:
		_draw_segmented()
	else:
		_draw_continuous()

func _draw_continuous() -> void:
	var radius := _knob_radius()
	var track_height := minf(24.0, size.y - 8.0)
	var top := (size.y - track_height) * 0.5
	var left := _track_left()
	var right_center := size.x - radius - 4.0
	var knob_x := lerpf(left + radius, right_center, _ratio())

	draw_style_box(_box(GROOVE, track_height * 0.5, 2.0), Rect2(left, top, right_center - left + radius * 0.5, track_height))
	var fill_width := maxf(track_height, knob_x - left)
	draw_style_box(_box(FILL, track_height * 0.5, 2.0), Rect2(left, top, fill_width, track_height))
	var shine := StyleBoxFlat.new()
	shine.bg_color = FILL_LIGHT
	shine.set_corner_radius_all(int(track_height * 0.25))
	shine.anti_aliasing = true
	draw_style_box(shine, Rect2(left + 5.0, top + 4.0, maxf(2.0, fill_width - 10.0), track_height * 0.36))

	if show_value:
		var font := get_theme_default_font()
		var font_size := 19
		var text := str(int(round(value)))
		var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		# 數字放在握把左側的填色區中央；填色區太窄時改放在握把右側。
		var center_x := (left + knob_x - radius) * 0.5
		if knob_x - radius - left < text_size.x + 14.0:
			center_x = (knob_x + radius + right_center + radius * 0.5) * 0.5
		var origin := Vector2(center_x - text_size.x * 0.5, size.y * 0.5 + font_size * 0.36)
		draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 5, Color(0.55, 0.26, 0.04))
		draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)

	var center := Vector2(knob_x, size.y * 0.5)
	draw_circle(center + Vector2(0, 2), radius, Color(0.35, 0.18, 0.05, 0.28), true, -1.0, true)
	draw_circle(center, radius, BORDER, true, -1.0, true)
	draw_circle(center, radius - 2.5, Color(1.0, 0.64, 0.10), true, -1.0, true)
	draw_circle(center, radius * 0.52, KNOB_CORE, true, -1.0, true)

func _segment_track() -> Rect2:
	var track_height := minf(26.0, size.y * 0.45)
	return Rect2(22.0, size.y - track_height - 6.0, size.x - 30.0, track_height)

func _draw_segmented() -> void:
	var track := _segment_track()
	var segment_width := track.size.x / float(segments)
	var active := int(round(value - min_value))
	draw_style_box(_box(GROOVE, 7.0, 2.0), track)
	var fill_rect := Rect2(track.position, Vector2(segment_width * float(active + 1), track.size.y))
	draw_style_box(_box(FILL, 7.0, 2.0), fill_rect)
	var shine := StyleBoxFlat.new()
	shine.bg_color = FILL_LIGHT
	shine.set_corner_radius_all(3)
	draw_style_box(shine, Rect2(fill_rect.position + Vector2(5, 4), Vector2(maxf(2.0, fill_rect.size.x - 10.0), track.size.y * 0.34)))
	for i in range(1, segments):
		var x := track.position.x + segment_width * float(i)
		draw_line(Vector2(x, track.position.y + 1.0), Vector2(x, track.end.y - 1.0), BORDER, 2.0)

	# 握把：指向目前所在的分段。
	var handle_x := track.position.x + segment_width * (float(active) + 0.5)
	var half := 16.0
	var top := track.position.y - 24.0
	var tip := track.position.y + 8.0
	var shape := PackedVector2Array([
		Vector2(handle_x - half, top + 4.0), Vector2(handle_x - half + 4.0, top),
		Vector2(handle_x + half - 4.0, top), Vector2(handle_x + half, top + 4.0),
		Vector2(handle_x + half, tip - 12.0), Vector2(handle_x, tip),
		Vector2(handle_x - half, tip - 12.0)
	])
	draw_colored_polygon(shape, Color(1.0, 0.62, 0.10))
	var outline := shape.duplicate()
	outline.append(shape[0])
	draw_polyline(outline, BORDER, 2.0, true)
	for i in range(3):
		var y := top + 6.0 + float(i) * 5.0
		draw_line(Vector2(handle_x - 8.0, y), Vector2(handle_x + 8.0, y), Color(1.0, 0.97, 0.88), 2.0, true)
