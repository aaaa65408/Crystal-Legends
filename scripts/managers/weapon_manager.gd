extends Node2D
class_name WeaponManager
## 負責投射物生成與回收；不控制回合或傷害公式。

signal projectile_spawned(projectile: Node)
signal all_projectiles_cleared

@export var projectile_scene: PackedScene
@export var projectile_container: Node2D

func launch_projectile(
    origin: Vector2,
    initial_velocity: Vector2,
    weapon_data: Resource,
    owner_faction_id: int = 0,
    charge_power: float = 1.0
) -> ProjectileBase:
    if projectile_scene == null:
        push_error("WeaponManager: projectile_scene is not assigned.")
        return null

    var projectile := projectile_scene.instantiate() as ProjectileBase
    if projectile == null:
        push_error("WeaponManager: projectile scene root must be ProjectileBase.")
        return null

    var container: Node = projectile_container if is_instance_valid(projectile_container) else self
    container.add_child(projectile)
    projectile.global_position = origin
    projectile.configure(initial_velocity, weapon_data, owner_faction_id, charge_power)
    projectile_spawned.emit(projectile)
    return projectile

func clear_projectiles() -> void:
    var container: Node = projectile_container if is_instance_valid(projectile_container) else self
    for child in container.get_children():
        child.queue_free()
    all_projectiles_cleared.emit()
