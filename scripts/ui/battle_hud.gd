extends Control
## HUD 只呈現資料、發出玩家意圖，不直接呼叫角色 take_damage。

signal aim_changed(angle_radians: float)
signal charge_changed(charge_ratio: float)
signal throw_requested(angle_radians: float, charge_ratio: float)

func submit_aim(angle_radians: float) -> void:
    aim_changed.emit(angle_radians)

func submit_charge(charge_ratio: float) -> void:
    charge_changed.emit(clampf(charge_ratio, 0.0, 1.0))

func request_throw(angle_radians: float, charge_ratio: float) -> void:
    throw_requested.emit(angle_radians, clampf(charge_ratio, 0.0, 1.0))
