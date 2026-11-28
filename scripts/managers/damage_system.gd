extends Node
## 集中管理傷害入口；不播放特效、不管理回合。

signal damage_applied(target: Node, amount: float)

func apply_damage(target: Node, amount: float) -> void:
    if not is_instance_valid(target) or amount <= 0.0:
        return
    if target.has_method("take_damage"):
        target.take_damage(amount)
        damage_applied.emit(target, amount)
