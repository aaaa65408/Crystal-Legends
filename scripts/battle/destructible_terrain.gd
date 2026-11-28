extends Node2D
## 可破壞地形：以分段高度場建立視覺地表與對應碰撞形狀。
## 爆炸會降低局部地表高度（畫面座標向下），形成可累積的彈坑。

signal terrain_changed(center: Vector2, radius: float)

const WORLD_WIDTH: float = 1280.0
const WORLD_BOTTOM: float = 720.0
const CELL_WIDTH: float = 16.0
const INITIAL_SURFACE: float = 535.0

@export var terrain_color: Color = Color(0.10, 0.24, 0.10, 0.98)
@export var edge_color: Color = Color(0.35, 0.52, 0.19, 1.0)

var _surface_heights: PackedFloat32Array = PackedFloat32Array()
var _segments: Array[StaticBody2D] = []

func _ready() -> void:
    _initialize_surface()

func get_surface_y(world_x: float) -> float:
    if _surface_heights.is_empty():
        return INITIAL_SURFACE
    var index := clampi(floori(world_x / CELL_WIDTH), 0, _surface_heights.size() - 1)
    return _surface_heights[index]

func apply_explosion(center: Vector2, radius: float = 72.0, depth: float = 76.0) -> void:
    if _surface_heights.is_empty() or radius <= 0.0 or depth <= 0.0:
        return

    var first := clampi(floori((center.x - radius) / CELL_WIDTH), 0, _surface_heights.size() - 1)
    var last := clampi(floori((center.x + radius) / CELL_WIDTH), 0, _surface_heights.size() - 1)
    for index in range(first, last + 1):
        var cell_center := (float(index) + 0.5) * CELL_WIDTH
        var distance := absf(cell_center - center.x)
        if distance >= radius:
            continue
        var influence := 1.0 - distance / radius
        var cut_depth := depth * pow(influence, 0.68)
        _surface_heights[index] = minf(WORLD_BOTTOM - 12.0, _surface_heights[index] + cut_depth)
        _rebuild_segment(index)

    terrain_changed.emit(center, radius)

func _initialize_surface() -> void:
    var count := ceili(WORLD_WIDTH / CELL_WIDTH)
    _surface_heights.resize(count)
    _segments.resize(count)
    for index in range(count):
        var x := (float(index) + 0.5) * CELL_WIDTH
        _surface_heights[index] = INITIAL_SURFACE + sin(x * 0.008) * 7.0 + sin(x * 0.021) * 3.0
        _rebuild_segment(index)

func _rebuild_segment(index: int) -> void:
    if index < 0 or index >= _surface_heights.size():
        return
    var old_segment := _segments[index]
    if is_instance_valid(old_segment):
        remove_child(old_segment)
        old_segment.queue_free()

    var surface_y := _surface_heights[index]
    var segment_height := WORLD_BOTTOM - surface_y
    if segment_height <= 1.0:
        _segments[index] = null
        return

    var body := StaticBody2D.new()
    body.position = Vector2((float(index) + 0.5) * CELL_WIDTH, surface_y)
    body.collision_layer = 1
    body.collision_mask = 0
    body.name = "TerrainCell_%03d" % index

    var collision := CollisionShape2D.new()
    var rectangle := RectangleShape2D.new()
    rectangle.size = Vector2(CELL_WIDTH + 0.5, segment_height)
    collision.shape = rectangle
    collision.position = Vector2(0.0, segment_height * 0.5)
    body.add_child(collision)

    var fill := Polygon2D.new()
    fill.polygon = PackedVector2Array([
        Vector2(-CELL_WIDTH * 0.5, 0.0),
        Vector2(CELL_WIDTH * 0.5, 0.0),
        Vector2(CELL_WIDTH * 0.5, segment_height),
        Vector2(-CELL_WIDTH * 0.5, segment_height)
    ])
    fill.color = terrain_color
    body.add_child(fill)

    var edge := Line2D.new()
    edge.points = PackedVector2Array([Vector2(-CELL_WIDTH * 0.5, 0.0), Vector2(CELL_WIDTH * 0.5, 0.0)])
    edge.width = 3.0
    edge.default_color = edge_color
    body.add_child(edge)

    add_child(body)
    _segments[index] = body
