extends Node2D
class_name TBSourceParticleBurst
## One-shot Godot rendering adapter for the source plist particle profile values.
## Texture payloads from the reference APK are not standard PNGs, so this adapter
## deliberately uses procedural dots while preserving emitter motion/lifetime/color values.

var _particles: Array[Dictionary] = []
var _gravity := Vector2.ZERO

func configure(profile: Dictionary, particle_cap: int = 80) -> void:
    _particles.clear()
    _gravity = Vector2(
        float(profile.get("gravityx", 0.0)),
        -float(profile.get("gravityy", 0.0))
    )

    var amount: int = clampi(roundi(float(profile.get("maxParticles", 16.0))), 1, particle_cap)
    var life_base: float = maxf(0.05, float(profile.get("particleLifespan", 0.35)))
    var life_variance: float = maxf(0.0, float(profile.get("particleLifespanVariance", 0.0)))
    var start_size: float = maxf(0.0, float(profile.get("startParticleSize", 12.0)))
    var start_size_variance: float = maxf(0.0, float(profile.get("startParticleSizeVariance", 0.0)))
    var finish_size: float = maxf(0.0, float(profile.get("finishParticleSize", 0.0)))
    var finish_size_variance: float = maxf(0.0, float(profile.get("finishParticleSizeVariance", 0.0)))
    var angle_center: float = deg_to_rad(float(profile.get("angle", 0.0)))
    var angle_variance: float = deg_to_rad(maxf(0.0, float(profile.get("angleVariance", 0.0))))
    var speed_base: float = float(profile.get("speed", 0.0))
    var speed_variance: float = maxf(0.0, float(profile.get("speedVariance", 0.0)))

    var start_color := Color(
        float(profile.get("startColorRed", 1.0)),
        float(profile.get("startColorGreen", 1.0)),
        float(profile.get("startColorBlue", 1.0)),
        float(profile.get("startColorAlpha", 1.0))
    )
    var finish_color := Color(
        float(profile.get("finishColorRed", 1.0)),
        float(profile.get("finishColorGreen", 1.0)),
        float(profile.get("finishColorBlue", 1.0)),
        float(profile.get("finishColorAlpha", 0.0))
    )

    for _index in range(amount):
        var angle: float = angle_center + randf_range(-angle_variance, angle_variance)
        var speed: float = maxf(0.0, speed_base + randf_range(-speed_variance, speed_variance))
        var life: float = maxf(0.05, life_base + randf_range(-life_variance, life_variance))
        var initial_size: float = maxf(0.0, start_size + randf_range(-start_size_variance, start_size_variance))
        var final_size: float = maxf(0.0, finish_size + randf_range(-finish_size_variance, finish_size_variance))
        _particles.append({
            "position": Vector2.ZERO,
            "velocity": Vector2.RIGHT.rotated(angle) * speed,
            "age": 0.0,
            "life": life,
            "start_size": initial_size,
            "finish_size": final_size,
            "start_color": start_color,
            "finish_color": finish_color
        })

    set_process(true)
    queue_redraw()

func _process(delta: float) -> void:
    var alive: Array[Dictionary] = []
    for particle in _particles:
        var age: float = float(particle["age"]) + delta
        var life: float = float(particle["life"])
        if age >= life:
            continue
        var particle_position: Vector2 = particle["position"]
        var particle_velocity: Vector2 = particle["velocity"]
        particle_position += particle_velocity * delta
        particle_velocity += _gravity * delta
        particle["position"] = particle_position
        particle["velocity"] = particle_velocity
        particle["age"] = age
        alive.append(particle)

    _particles = alive
    queue_redraw()
    if _particles.is_empty():
        queue_free()

func _draw() -> void:
    for particle in _particles:
        var age: float = float(particle["age"])
        var life: float = maxf(0.001, float(particle["life"]))
        var progress: float = clampf(age / life, 0.0, 1.0)
        var start_color: Color = particle["start_color"]
        var finish_color: Color = particle["finish_color"]
        var particle_position: Vector2 = particle["position"]
        var particle_color: Color = start_color.lerp(finish_color, progress)
        var particle_size: float = lerpf(float(particle["start_size"]), float(particle["finish_size"]), progress)
        var radius: float = maxf(0.7, particle_size * 0.16)
        draw_circle(particle_position, radius, particle_color)
