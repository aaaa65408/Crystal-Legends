extends CharacterBody2D
class_name CharacterBase
## 角色自身狀態與受擊處理；不控制回合、武器或 UI。

signal health_changed(character_id: StringName, faction_id: int, current: float, maximum: float)
signal character_died(character_id: StringName, faction_id: int)

@export var character_data: CharacterData
@export_range(1, 2, 1) var faction_id: int = 1

var character_id: StringName = &"unknown"
var display_name: String = "Character"
var max_health: float = 100.0
var current_health: float = 100.0
var is_alive: bool = true
var shield_points: float = 0.0
var next_shot_bonus: float = 0.0
var status_turns: int = 0
@export var move_speed: float = 210.0
@export var jump_velocity: float = -430.0
@export var gravity_strength: float = 1100.0
var _move_axis: float = 0.0
var _knockback_velocity: Vector2 = Vector2.ZERO
var frozen_turns: int = 0
var burn_turns: int = 0
var burn_damage: float = 0.0

@onready var visual_root: Node2D = $Visual
@onready var body_polygon: Polygon2D = $Visual/Placeholder/Body
@onready var head_polygon: Polygon2D = $Visual/Placeholder/Head
@onready var hair_polygon: Polygon2D = $Visual/Placeholder/Hair
@onready var accent_polygon: Polygon2D = $Visual/Placeholder/Accent
@onready var sprite: Sprite2D = $Visual/Sprite
@onready var placeholder: Node2D = $Visual/Placeholder
@onready var faction_ring: Polygon2D = $Visual/FactionRing
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
    _apply_character_data()
    _apply_faction_presentation()
    current_health = max_health
    is_alive = true
    health_changed.emit(character_id, faction_id, current_health, max_health)

func configure_faction(value: int) -> void:
    faction_id = clampi(value, 1, 2)
    if is_node_ready():
        _apply_faction_presentation()

func _physics_process(delta: float) -> void:
    if not is_alive:
        return
    if not is_on_floor():
        velocity.y += gravity_strength * delta
    elif velocity.y > 0.0:
        velocity.y = 0.0
    velocity.x = _move_axis * move_speed + _knockback_velocity.x
    if _knockback_velocity.length() > 1.0:
        _knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, 720.0 * delta)
    else:
        _knockback_velocity = Vector2.ZERO
    move_and_slide()
    if absf(_move_axis) > 0.05:
        visual_root.scale.x = absf(visual_root.scale.x) * signf(_move_axis)

func set_move_axis(axis: float) -> void:
    _move_axis = clampf(axis, -1.0, 1.0)

func request_jump() -> void:
    if is_alive and is_on_floor():
        velocity.y = jump_velocity

func apply_knockback(impulse: Vector2) -> void:
    if is_alive:
        _knockback_velocity += impulse

func apply_freeze(turns: int = 1) -> void:
    frozen_turns = maxi(frozen_turns, turns)
    _move_axis = 0.0

func apply_burn(damage_per_turn: float, turns: int = 2) -> void:
    burn_damage = maxf(burn_damage, damage_per_turn)
    burn_turns = maxi(burn_turns, turns)

func begin_own_turn() -> bool:
    if not is_alive:
        return false
    if burn_turns > 0:
        take_damage(burn_damage)
        burn_turns -= 1
        if burn_turns <= 0:
            burn_damage = 0.0
    if frozen_turns > 0:
        frozen_turns -= 1
        _move_axis = 0.0
        return true
    return false

func take_damage(amount: float) -> void:
    if not is_alive or amount <= 0.0:
        return
    var remaining := amount
    if shield_points > 0.0:
        var absorbed: float = minf(shield_points, remaining)
        shield_points -= absorbed
        remaining -= absorbed
    if remaining > 0.0:
        current_health = maxf(current_health - remaining, 0.0)
    health_changed.emit(character_id, faction_id, current_health, max_health)
    if is_zero_approx(current_health):
        _die()

func heal(amount: float) -> void:
    if not is_alive or amount <= 0.0:
        return
    current_health = minf(current_health + amount, max_health)
    health_changed.emit(character_id, faction_id, current_health, max_health)

func add_shield(amount: float, turns: int = 1) -> void:
    if not is_alive or amount <= 0.0:
        return
    shield_points += amount
    status_turns = maxi(status_turns, turns)

func empower_next_shot(bonus: float) -> void:
    next_shot_bonus = clampf(next_shot_bonus + bonus, 0.0, 0.75)
    status_turns = maxi(status_turns, 1)

func consume_shot_bonus() -> float:
    var bonus := next_shot_bonus
    next_shot_bonus = 0.0
    return bonus

func expire_turn_status() -> void:
    if status_turns > 0:
        status_turns -= 1
    if status_turns <= 0:
        shield_points = 0.0
        next_shot_bonus = 0.0

func restore_full_health() -> void:
    if not is_alive:
        return
    current_health = max_health
    health_changed.emit(character_id, faction_id, current_health, max_health)

func _apply_character_data() -> void:
    if character_data == null:
        push_warning("CharacterBase: character_data is not assigned.")
        return

    character_id = character_data.character_id
    display_name = character_data.display_name
    max_health = maxf(character_data.max_health, 1.0)

    body_polygon.color = character_data.body_color
    head_polygon.color = character_data.body_color.lightened(0.12)
    hair_polygon.color = character_data.hair_color
    accent_polygon.color = character_data.accent_color

    if character_data.sprite_texture != null:
        sprite.texture = character_data.sprite_texture
        sprite.visible = true
        placeholder.visible = false
    else:
        sprite.visible = false
        placeholder.visible = true

func _apply_faction_presentation() -> void:
    # 以左右陣營的外框色作為辨識，不改動角色原始配色。
    faction_ring.color = Color(0.28, 0.72, 1.0, 0.95) if faction_id == 1 else Color(1.0, 0.43, 0.38, 0.95)
    visual_root.scale.x = 1.0 if faction_id == 1 else -1.0

func _die() -> void:
    is_alive = false
    velocity = Vector2.ZERO
    set_physics_process(false)
    collision_layer = 0
    collision_mask = 0
    collision_shape.set_deferred("disabled", true)
    visual_root.modulate = Color(0.65, 0.65, 0.65, 0.7)
    character_died.emit(character_id, faction_id)
