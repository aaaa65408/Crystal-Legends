extends StaticBody2D
class_name CenterWall
## 不可破壞的中央石牆。美術依地圖切換，碰撞維持獨立矩形。

@export_range(0.1, 0.9, 0.01) var viewport_height_ratio: float = 0.45
@export var floor_y: float = 600.0
@export_range(0.5, 1.0, 0.01) var collision_width_ratio: float = 0.88

@onready var wall_sprite: Sprite2D = $WallSprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var _wall_textures: Dictionary = {
    &"forest_waterfall": preload("res://assets/walls/森林瀑布石牆.png"),
    &"desert_ruins": preload("res://assets/walls/沙漠遺跡石牆.png"),
    &"ice_kingdom": preload("res://assets/walls/冰雪王國石牆.png"),
    &"lava_volcano": preload("res://assets/walls/熔岩火山石牆.png"),
}

func _ready() -> void:
    collision_layer = 1
    collision_mask = 0
    add_to_group("arena_wall")
    _fit_wall()

func set_stage(stage_id: StringName) -> void:
    var tex: Texture2D = _wall_textures.get(stage_id)
    if tex == null:
        push_warning("CenterWall: no wall texture for stage %s" % stage_id)
        return
    wall_sprite.texture = tex
    _fit_wall()

func _fit_wall() -> void:
    var viewport_size := get_viewport_rect().size
    var wall_height := viewport_size.y * viewport_height_ratio
    var floor_line := floor_y
    if is_instance_valid(get_parent()):
        var ground := get_parent().get_node_or_null("Ground")
        if ground != null:
            var ground_shape := ground.get_node_or_null("CollisionShape2D") as CollisionShape2D
            if ground_shape != null and ground_shape.shape is RectangleShape2D:
                floor_line = ground.global_position.y - (ground_shape.shape as RectangleShape2D).size.y * 0.5

    global_position = Vector2(viewport_size.x * 0.5, floor_line - wall_height * 0.5)

    var wall_width := 42.0
    if wall_sprite.texture != null:
        var tex_size := wall_sprite.texture.get_size()
        if tex_size.y > 0.0:
            var uniform_scale := wall_height / tex_size.y
            wall_sprite.scale = Vector2.ONE * uniform_scale
            wall_width = tex_size.x * uniform_scale * collision_width_ratio

    var shape := collision_shape.shape as RectangleShape2D
    if shape == null:
        shape = RectangleShape2D.new()
        collision_shape.shape = shape
    shape.size = Vector2(wall_width, wall_height)
