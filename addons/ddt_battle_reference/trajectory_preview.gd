extends Node2D
class_name TBTrajectoryPreview

@export var gravity: float = 980.0
@export_range(4, 128, 1) var point_count: int = 32
@export var step_time: float = 0.08
@export var dot_radius: float = 2.5

func draw_trajectory(start: Vector2, initial_velocity: Vector2) -> void:
    queue_redraw()
    _start = start
    _velocity = initial_velocity

var _start := Vector2.ZERO
var _velocity := Vector2.ZERO

func _draw() -> void:
    for i in range(point_count):
        var t := float(i) * step_time
        var p := _start + _velocity * t + Vector2(0.0, 0.5 * gravity * t * t)
        draw_circle(to_local(p), dot_radius, Color(1.0, 0.9, 0.35, 0.8))
