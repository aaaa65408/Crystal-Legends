extends Node2D
class_name EffectManager
## 只負責視覺特效的生成與清理。

@export var hit_effect_scene: PackedScene

func play_hit_effect(at_position: Vector2) -> void:
    if hit_effect_scene == null:
        return
    var effect := hit_effect_scene.instantiate()
    add_child(effect)
    if effect is Node2D:
        effect.global_position = at_position

func clear_effects() -> void:
    for child in get_children():
        child.queue_free()
