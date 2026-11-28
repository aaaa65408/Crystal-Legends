extends Node2D
class_name EffectManager
## 只負責視覺特效的生成與清理。

@export var hit_effect_scene: PackedScene
@export_range(1, 64, 1) var max_active_effects: int = 24

func play_hit_effect(at_position: Vector2) -> void:
    if hit_effect_scene == null:
        return
    _trim_effects_if_needed()
    var effect := hit_effect_scene.instantiate()
    add_child(effect)
    if effect is Node2D:
        effect.global_position = at_position

func clear_effects() -> void:
    for child in get_children():
        child.queue_free()

func _trim_effects_if_needed() -> void:
    var active_effects := get_children()
    while active_effects.size() >= max_active_effects:
        var oldest := active_effects.pop_front()
        if is_instance_valid(oldest):
            oldest.queue_free()
