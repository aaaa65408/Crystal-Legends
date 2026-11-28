extends Node
class_name TurnManager
## 僅管理輪到哪一方，不負責生成武器或計算傷害。

signal turn_changed(player_id: int)
signal turn_finished

var current_player_id: int = 1
var turn_number: int = 0
var _started: bool = false

func start_turns() -> void:
    if _started:
        return
    _started = true
    current_player_id = 1
    turn_number = 1
    turn_changed.emit(current_player_id)

func finish_current_turn() -> void:
    if not _started:
        return
    turn_finished.emit()

func advance_turn() -> void:
    if not _started:
        return
    current_player_id = 2 if current_player_id == 1 else 1
    turn_number += 1
    turn_changed.emit(current_player_id)

func stop_turns() -> void:
    _started = false
