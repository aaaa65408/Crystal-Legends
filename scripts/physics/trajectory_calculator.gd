extends RefCounted
class_name TrajectoryCalculator
## 純計算工具：不讀取場景、不建立節點、不修改遊戲狀態。

static func calculate_position(origin: Vector2, initial_velocity: Vector2, gravity: Vector2, time: float) -> Vector2:
    return origin + initial_velocity * time + 0.5 * gravity * time * time

static func sample_points(origin: Vector2, initial_velocity: Vector2, gravity: Vector2, duration: float, steps: int = 24) -> PackedVector2Array:
    var points := PackedVector2Array()
    var safe_steps := maxi(steps, 1)
    for i in range(safe_steps + 1):
        var t := duration * float(i) / float(safe_steps)
        points.append(calculate_position(origin, initial_velocity, gravity, t))
    return points
