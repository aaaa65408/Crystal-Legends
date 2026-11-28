extends Area2D
class_name ProjectileBase
## 投射物本體：飛行、旋轉與碰撞；傷害交由 DamageSystem。

signal target_hit(target: Node, damage: float, hit_position: Vector2)
signal wall_contact(projectile: ProjectileBase)
signal projectile_finished

enum WallResponse { STOP, BOUNCE }

@export var damage: float = 10.0
@export var wall_response: WallResponse = WallResponse.STOP
@export var max_lifetime: float = 8.0

@onready var weapon_visual: Polygon2D = $WeaponVisual

var velocity: Vector2 = Vector2.ZERO
var gravity_scale: float = 1.0
var wind_acceleration: float = 0.0
var terrain_bounces_remaining: int = 0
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

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    area_entered.connect(_on_area_entered)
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
        if value != null: wall_response = int(value)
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

    var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity", 980.0))
    velocity.y += gravity * gravity_scale * delta
    velocity.x += wind_acceleration * delta
    var previous_position := global_position
    global_position += velocity * delta
    _distance_travelled += previous_position.distance_to(global_position)
    _spin_phase += rotation_speed * delta
    rotation = velocity.angle() + _spin_phase

func _on_body_entered(body: Node2D) -> void:
    if _finished:
        return
    if body.is_in_group("arena_wall"):
        wall_contact.emit(self)
        if wall_response == WallResponse.BOUNCE:
            velocity.x = -velocity.x
            global_position.x += signf(velocity.x) * 8.0
            return
        finish()
        return
    if body.is_in_group("arena_ground"):
        if terrain_bounces_remaining > 0 and absf(velocity.y) > 90.0:
            terrain_bounces_remaining -= 1
            velocity.y = -absf(velocity.y) * bounce_damping
            velocity.x *= bounce_damping
            global_position.y -= 9.0
            return
        if impact_fuse > 0.0:
            _fuse_remaining = impact_fuse
            velocity = Vector2.ZERO
            return
        finish()
        return
    if body.is_in_group("arena_bounds") or body.is_in_group("arena_boundary"):
        finish()
        return

    if body.has_method("take_damage"):
        var target_faction: Variant = body.get("faction_id")
        # 發射時投射物可能與自己的碰撞體短暫重疊；先讓它離開出生區，
        # 之後若真的回頭打中自己，就照常造成傷害。
        if target_faction != null and int(target_faction) == owner_faction_id and _distance_travelled < OWNER_SPAWN_CLEARANCE:
            return
        target_hit.emit(body, damage, global_position)
        finish()

func _on_area_entered(area: Area2D) -> void:
    if _finished:
        return
    var target := area.get_parent()
    if is_instance_valid(target) and target.has_method("take_damage"):
        var target_faction: Variant = target.get("faction_id")
        if target_faction != null and int(target_faction) == owner_faction_id and _distance_travelled < OWNER_SPAWN_CLEARANCE:
            return
        target_hit.emit(target, damage, global_position)
        finish()

func finish() -> void:
    if _finished:
        return
    _finished = true
    projectile_finished.emit()
    set_deferred("monitoring", false)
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
