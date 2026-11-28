extends CharacterBody2D
class_name TBProjectile

signal impacted(point: Vector2, normal: Vector2)

@export var gravity: float = 980.0
@export var max_flight_time: float = 8.0
@export var rotate_to_velocity: bool = true
@export var owner_id: int = -1
@export var damage: float = 30.0
@export var blast_radius: float = 90.0

var launched := false
var elapsed := 0.0

func launch(initial_velocity: Vector2) -> void:
    velocity = initial_velocity
    launched = true
    elapsed = 0.0

func _physics_process(delta: float) -> void:
    if not launched:
        return
    elapsed += delta
    if elapsed >= max_flight_time:
        _impact(global_position, Vector2.UP)
        return

    velocity.y += gravity * delta
    if rotate_to_velocity and velocity.length_squared() > 1.0:
        rotation = velocity.angle()

    var collision := move_and_collide(velocity * delta)
    if collision:
        _impact(collision.get_position(), collision.get_normal())

func _impact(point: Vector2, normal: Vector2) -> void:
    if not launched:
        return
    launched = false
    impacted.emit(point, normal)
    set_physics_process(false)
