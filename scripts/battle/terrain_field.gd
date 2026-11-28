extends Node2D
class_name TerrainField
## Procedural destructible terrain: height profile + polygon rendering + collision rebuild.

@export var world_width: float = 1280.0
@export var ground_bottom: float = 900.0
@export var sample_step: float = 8.0
@export var base_height: float = 555.0
@export var terrain_color: Color = Color("#5b8b49")
@export var dirt_color: Color = Color("#79543b")

var heights: PackedFloat32Array = PackedFloat32Array()
var terrain_polygon: Polygon2D
var dirt_polygon: Polygon2D
var terrain_body: StaticBody2D
var terrain_collision: CollisionPolygon2D

func _ready() -> void:
    _build_nodes()
    _generate_profile()
    _rebuild_geometry()

func _build_nodes() -> void:
    terrain_polygon = Polygon2D.new()
    terrain_polygon.color = terrain_color
    terrain_polygon.z_index = -2
    add_child(terrain_polygon)

    dirt_polygon = Polygon2D.new()
    dirt_polygon.color = dirt_color
    dirt_polygon.z_index = -3
    add_child(dirt_polygon)

    terrain_body = StaticBody2D.new()
    terrain_body.name = "DestructibleGround"
    terrain_body.add_to_group("arena_ground")
    terrain_body.collision_layer = 1
    terrain_body.collision_mask = 0
    add_child(terrain_body)

    terrain_collision = CollisionPolygon2D.new()
    terrain_collision.build_mode = CollisionPolygon2D.BUILD_SOLIDS
    terrain_body.add_child(terrain_collision)

func _generate_profile() -> void:
    var count := int(ceil(world_width / sample_step)) + 1
    heights.resize(count)
    for i in range(count):
        var x := float(i) * sample_step
        var wave := sin(x * 0.006) * 24.0 + sin(x * 0.017 + 1.2) * 10.0
        var mound := -42.0 * exp(-pow((x - world_width * 0.5) / 190.0, 2.0))
        heights[i] = base_height + wave + mound

func get_surface_y(x: float) -> float:
    if heights.is_empty():
        return base_height
    var index := clampf(x / sample_step, 0.0, float(heights.size() - 1))
    var a := int(floor(index))
    var b := mini(a + 1, heights.size() - 1)
    return lerpf(heights[a], heights[b], index - float(a))

func deform_crater(center: Vector2, radius: float) -> void:
    if heights.is_empty():
        return
    var left := maxi(0, int(floor((center.x - radius) / sample_step)))
    var right := mini(heights.size() - 1, int(ceil((center.x + radius) / sample_step)))
    for i in range(left, right + 1):
        var x := float(i) * sample_step
        var dx := x - center.x
        var inside := radius * radius - dx * dx
        if inside <= 0.0:
            continue
        var depth := sqrt(inside) * 0.82
        var crater_floor := center.y + depth
        heights[i] = maxf(heights[i], crater_floor)
    _rebuild_geometry()

func _rebuild_geometry() -> void:
    if heights.is_empty() or not is_instance_valid(terrain_polygon):
        return
    var top := PackedVector2Array()
    var bottom := PackedVector2Array()
    for i in range(heights.size()):
        top.append(Vector2(float(i) * sample_step, heights[i]))
    for i in range(heights.size() - 1, -1, -1):
        bottom.append(Vector2(float(i) * sample_step, ground_bottom))
    var poly := top + bottom
    terrain_polygon.polygon = poly
    terrain_collision.set_deferred("polygon", poly)
    var dirt_top := PackedVector2Array()
    for i in range(heights.size()):
        dirt_top.append(Vector2(float(i) * sample_step, heights[i] + 10.0))
    var dirt_bottom := PackedVector2Array()
    for i in range(heights.size() - 1, -1, -1):
        dirt_bottom.append(Vector2(float(i) * sample_step, ground_bottom))
    dirt_polygon.polygon = dirt_top + dirt_bottom
