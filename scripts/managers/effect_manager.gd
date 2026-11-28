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
    # queue_free() 會在本幀結束時才真正移除節點，因此排除已排程刪除的特效，
    # 並在建立新特效前從最舊的有效子節點開始回收。
    var effect_limit := maxi(1, max_active_effects)
    var active_effects: Array[Node] = []
    for child in get_children():
        if is_instance_valid(child) and not child.is_queued_for_deletion():
            active_effects.append(child)

    while active_effects.size() >= effect_limit:
        var oldest: Node = active_effects[0]
        active_effects.remove_at(0)
        if is_instance_valid(oldest) and not oldest.is_queued_for_deletion():
            oldest.queue_free()
