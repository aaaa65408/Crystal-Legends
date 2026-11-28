extends Node
class_name TBDamageResolver

func apply_radial_damage(
    impact_position: Vector2,
    radius: float,
    base_damage: float,
    targets: Array[Node2D],
    owner_id: int = -1,
    self_damage: bool = true
) -> Array[Dictionary]:
    var results: Array[Dictionary] = []
    if radius <= 0.0:
        return results

    for target in targets:
        if not is_instance_valid(target):
            continue
        if not self_damage and int(target.get_meta("player_id", -999)) == owner_id:
            continue
        var distance := impact_position.distance_to(target.global_position)
        if distance > radius:
            continue
        var falloff := clampf(1.0 - distance / radius, 0.0, 1.0)
        var dealt := base_damage * falloff
        if target.has_method("take_damage"):
            target.take_damage(dealt)
        results.append({
            "target": target,
            "distance": distance,
            "damage": dealt
        })
    return results
