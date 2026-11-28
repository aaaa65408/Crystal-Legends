extends Node2D
class_name TBTerrainDeformer
## Runtime alpha-mask terrain helper. Supply a mutable ImageTexture and matching collision polygons.

@export var terrain_texture: Sprite2D
@export var collision_root: Node2D
@export var alpha_threshold: float = 0.15

func carve_crater(world_position: Vector2, radius: float) -> void:
    if terrain_texture == null or terrain_texture.texture == null:
        push_warning("TerrainDeformer: assign terrain_texture first.")
        return
    var image := terrain_texture.texture.get_image()
    if image == null or image.is_empty():
        return

    var local := terrain_texture.to_local(world_position)
    var tex_size := Vector2(image.get_width(), image.get_height())
    var center := local + tex_size * 0.5
    var r := maxi(1, int(radius))
    var min_x := maxi(0, int(center.x) - r)
    var max_x := mini(image.get_width() - 1, int(center.x) + r)
    var min_y := maxi(0, int(center.y) - r)
    var max_y := mini(image.get_height() - 1, int(center.y) + r)

    for y in range(min_y, max_y + 1):
        for x in range(min_x, max_x + 1):
            if Vector2(x, y).distance_to(center) <= radius:
                var c := image.get_pixel(x, y)
                c.a = 0.0
                image.set_pixel(x, y, c)

    terrain_texture.texture = ImageTexture.create_from_image(image)
    # Collision must be rebuilt by the host game after carving; this helper does not guess
    # the project's terrain representation.
    if collision_root and collision_root.has_method("rebuild_from_texture"):
        collision_root.rebuild_from_texture(image, alpha_threshold)
