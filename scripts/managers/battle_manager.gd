extends Node
class_name BattleManager
## 協調戰鬥流程；不處理物理、傷害公式或 UI 排版。

signal battle_started
signal battle_finished(winner_id: int)
signal phase_changed(new_phase: Phase)

enum Phase { SETUP, PLAYER_ONE_TURN, PLAYER_TWO_TURN, PROJECTILE_IN_FLIGHT, RESOLVING, FINISHED }

var current_phase: Phase = Phase.SETUP
var _turn_manager: Node

func setup_battle(turn_manager: Node) -> void:
    _turn_manager = turn_manager
    _turn_manager.turn_changed.connect(_on_turn_changed)
    _turn_manager.turn_finished.connect(_on_turn_finished)
    _set_phase(Phase.SETUP)

func start_battle() -> void:
    if current_phase != Phase.SETUP:
        return
    battle_started.emit()
    _turn_manager.start_turns()

func notify_projectile_launched() -> void:
    if current_phase not in [Phase.PLAYER_ONE_TURN, Phase.PLAYER_TWO_TURN]:
        return
    _set_phase(Phase.PROJECTILE_IN_FLIGHT)

func notify_projectile_resolved() -> void:
    if current_phase != Phase.PROJECTILE_IN_FLIGHT:
        return
    _set_phase(Phase.RESOLVING)
    _turn_manager.finish_current_turn()

func finish_battle(winner_id: int) -> void:
    if current_phase == Phase.FINISHED:
        return
    _set_phase(Phase.FINISHED)
    battle_finished.emit(winner_id)

func _on_turn_changed(player_id: int) -> void:
    if current_phase == Phase.FINISHED:
        return
    _set_phase(Phase.PLAYER_ONE_TURN if player_id == 1 else Phase.PLAYER_TWO_TURN)

func _on_turn_finished() -> void:
    if current_phase == Phase.FINISHED:
        return
    _turn_manager.advance_turn()

func _set_phase(value: Phase) -> void:
    current_phase = value
    phase_changed.emit(value)
