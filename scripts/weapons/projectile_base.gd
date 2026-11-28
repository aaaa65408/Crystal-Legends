extends Area2D
class_name ProjectileBase
## 投射物本體：飛行、旋轉與掃掠碰撞；傷害交由 DamageSystem。

signal target_hit(target: Node, damage: float, hit_position: Vector2)
signal wall_contact(projectile: ProjectileBase)
signal projectile_finished

enum WallResponse { STOP, BOUNCE }

@export var damage: float = 10.0
@export var wall_response: WallResponse = WallResponse.STOP
@export var max_lifetime: float = 8.0

@onready var weapon_visual: Polygon2D = $WeaponVisual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var velocity: Vector2 = Vector2.ZERO
var gravity_scale: float = 1.0
var wind_acceleration: float = 0.0
var terrain_bounces_remaining: int = 0
var wall_bounces_remaining: int = 3
var bounce_damping: float = 0.72
var impact_fuse: float = 0.0
var _fuse_remaining: float = -1.0
var rotation_speed: float = 8.0
var owner_faction_id: int = 0
var weapon_id: StringName = &"dagger"
var _age: float = 0.0
var _finished: bool = false
var _spin_phase: float = 0.0
var _distance_travelled: float = 0.0
const OWNER_SPAWN_CLEARANCE: float = 80.0
const SWEEP_STEP: float = 6.0
const MIN_BOUNCE_SPEED: float = 45.0

func _ready() -> void:
    # 使用物理空間形狀查詢逐段掃掠，避免高速 Area2D 單幀跨過窄碰撞體。
    # 關閉訊號式監測，避免掃掠查詢與 body_entered/area_entered 重複結算。
    monitoring = false
    monitorable = false
    _build_visual()

func configure(
    initial_velocity: Vector2,
    weapon_data: Resource,
    faction_id: int = 0,
    charge_power: float = 1.0
) -> void:
    velocity = initial_velocity
    owner_faction_id = faction_id
    if weapon_data != null:
        var value: Variant
        value = weapon_data.get("damage")
        if value != null: damage = float(value)
        value = weapon_data.get("wall_response")
        if value != null: wall_response = int(value) as WallResponse
        value = weapon_data.get("gravity_scale")
        if value != null: gravity_scale = float(value) * charge_power * charge_power
        value = weapon_data.get("rotation_speed")
        if value != null: rotation_speed = float(value)
        value = weapon_data.get("weapon_id")
        if value != null: weapon_id = StringName(value)
        value = weapon_data.get("terrain_bounces")
        if value != null: terrain_bounces_remaining = int(value)
        value = weapon_data.get("bounce_damping")
        if value != null: bounce_damping = clampf(float(value), 0.1, 0.95)
        value = weapon_data.get("impact_fuse")
        if value != null: impact_fuse = maxf(0.0, float(value))
    _build_visual()

func _physics_process(delta: float) -> void:
    if _finished:
        return
    _age += delta
    if _fuse_remaining >= 0.0:
        _fuse_remaining -= delta
        if _fuse_remaining <= 0.0:
            finish()
        return
    if _age >= max_lifetime:
        finish()
        return

    var gravity_acceleration: float = float(ProjectSettings.get_setting("physics/2d/default_gravity", 980.0))
    velocity.y += gravity_acceleration * gravity_scale * delta
    velocity.x += wind_acceleration * delta
    _spin_phase += rotation_speed * delta
    rotation = velocity.angle() + _spin_phase

    var previous_position := global_position
    var next_position := previous_position + velocity * delta
    _move_with_swept_collision(previous_position, next_position)

func _move_with_swept_collision(from_position: Vector2, to_position: Vector2) -> void:
    if collision_shape == null or collision_shape.shape == null or collision_shape.disabled:
        global_position = to_position
        _distance_travelled += from_position.distance_to(to_position)
        return

    var distance := from_position.distance_to(to_position)
    var steps := maxi(1, ceili(distance / SWEEP_STEP))
    var query := PhysicsShapeQueryParameters2D.new()
    query.shape = collision_shape.shape
    query.collision_mask = collision_mask
    query.collide_with_bodies = true
    query.collide_with_areas = true
    query.exclude = [get_rid()]

    for step_index in range(1, steps + 1):
        var sample_position := from_position.lerp(to_position, float(step_index) / float(steps))
        # 以投射物完整全域基底為基礎，只替換取樣位置，再乘上碰撞形狀的本地變換。
        # 這同時保留父節點旋轉／縮放，避免只用 rotation 丟失全域座標資訊。
        var projectile_transform := global_transform
        projectile_transform.origin = sample_position
        query.transform = projectile_transform * collision_shape.transform
        var hits := get_world_2d().direct_space_state.intersect_shape(query, 8)
        _distance_travelled += global_position.distance_to(sample_position)
        global_position = sample_position

        for hit in hits:
            var collider := hit.get("collider") as Node
            if collider == null or not is_instance_valid(collider):
                continue
            if _resolve_collider(collider):
                return

    global_position = to_position

func _resolve_collider(collider: Node) -> bool:
    if _finished:
        return true

    if collider.is_in_group("arena_wall"):
        wall_contact.emit(self)
        if wall_response == WallResponse.BOUNCE and wall_bounces_remaining > 0:
            wall_bounces_remaining -= 1
            var normal := Vector2(-signf(velocity.x), 0.0)
            var wall_shape := collider.get_node_or_null("CollisionShape2D") as CollisionShape2D
            var wall_node := collider as Node2D
            if wall_shape != null and wall_shape.shape is RectangleShape2D and wall_node != null:
                var half_size: Vector2 = (wall_shape.shape as RectangleShape2D).size * 0.5
                var local_position: Vector2 = wall_node.to_local(global_position)
                var x_ratio := absf(local_position.x) / maxf(half_size.x, 1.0)
                var y_ratio := absf(local_position.y) / maxf(half_size.y, 1.0)
                if y_ratio > x_ratio:
                    normal = Vector2(0.0, -signf(local_position.y))
                else:
                    normal = Vector2(-signf(local_position.x), 0.0)
            if normal.length_squared() < 0.5:
                normal = Vector2.LEFT
            velocity = velocity.bounce(normal) * bounce_damping
            global_position += normal * 18.0
            if velocity.length() < MIN_BOUNCE_SPEED:
                finish()
            return true
        finish()
        return true

    if collider.is_in_group("arena_ground"):
        if terrain_bounces_remaining > 0 and absf(velocity.y) > 90.0:
            terrain_bounces_remaining -= 1
            velocity.y = -absf(velocity.y) * bounce_damping
            velocity.x *= bounce_damping
            global_position.y -= 16.0
            if velocity.length() < MIN_BOUNCE_SPEED:
                finish()
            return true
        if impact_fuse > 0.0:
            _fuse_remaining = impact_fuse
            velocity = Vector2.ZERO
            return true
        finish()
        return true

    if collider.is_in_group("arena_bounds") or collider.is_in_group("arena_boundary"):
        finish()
        return true

    var target: Node = collider
    if collider is Area2D:
        target = collider.get_parent()
    if is_instance_valid(target) and target.has_method("take_damage"):
        var target_faction: Variant = target.get("faction_id")
        # 出生區內短暫重疊不算命中；離開出生區後回頭打中自己仍正常造成傷害。
        if target_faction != null and int(target_faction) == owner_faction_id and _distance_travelled < OWNER_SPAWN_CLEARANCE:
            return false
        target_hit.emit(target, damage, global_position)
        finish()
        return true

    return false

func finish() -> void:
    if _finished:
        return
    _finished = true
    projectile_finished.emit()
    queue_free()

func _build_visual() -> void:
    if not is_node_ready():
        return
    var points := PackedVector2Array()
    var angle: float = 0.0
    var radius: float = 0.0
    match weapon_id:
        &"dagger":
            points = PackedVector2Array([Vector2(-22, 0), Vector2(9, -5), Vector2(23, 0), Vector2(9, 5)])
            weapon_visual.color = Color(0.78, 0.88, 0.98, 1)
        &"shuriken":
            for i in range(8):
                angle = TAU * float(i) / 8.0
                radius = 23.0 if i % 2 == 0 else 7.0
                points.append(Vector2(cos(angle), sin(angle)) * radius)
            weapon_visual.color = Color(0.78, 0.85, 1.0, 1)
        &"hatchet":
            points = PackedVector2Array([Vector2(-19, -3), Vector2(7, -3), Vector2(11, -20), Vector2(25, -17), Vector2(23, 4), Vector2(12, 14), Vector2(5, 4), Vector2(-19, 4)])
            weapon_visual.color = Color(0.72, 0.48, 0.28, 1)
        &"bomb":
            for i in range(16):
                angle = TAU * float(i) / 16.0
                points.append(Vector2(cos(angle), sin(angle)) * 15.0)
            weapon_visual.color = Color(0.35, 0.20, 0.48, 1)
        &"ice_crystal":
            points = PackedVector2Array([Vector2(0, -25), Vector2(12, -8), Vector2(8, 16), Vector2(0, 24), Vector2(-8, 16), Vector2(-12, -8)])
            weapon_visual.color = Color(0.25, 0.78, 1.0, 1)
        &"fireball":
            for i in range(12):
                angle = TAU * float(i) / 12.0
                radius = 18.0 if i % 2 == 0 else 13.0
                points.append(Vector2(cos(angle), sin(angle)) * radius)
            weapon_visual.color = Color(1.0, 0.40, 0.08, 1)
        _:
            points = PackedVector2Array([Vector2(-12, -12), Vector2(12, -12), Vector2(12, 12), Vector2(-12, 12)])
            weapon_visual.color = Color.WHITE
    weapon_visual.polygon = points
