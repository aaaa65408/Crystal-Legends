extends Node2D
## 場景組裝器：組合管理器、角色、輸入與 HUD；不承擔物理或傷害公式。

signal stage_changed(stage_id: StringName, display_name: String)
signal characters_spawned(left_character: CharacterBase, right_character: CharacterBase)

const WEAPON_DATA: Array[WeaponData] = [
    preload("res://resources/weapons/dagger.tres"),
    preload("res://resources/weapons/shuriken.tres"),
    preload("res://resources/weapons/hatchet.tres"),
    preload("res://resources/weapons/bomb.tres"),
    preload("res://resources/weapons/ice_crystal.tres"),
    preload("res://resources/weapons/fireball.tres"),
]
const WEAPON_NAMES: Array[String] = ["飛刀", "手裏劍", "飛斧", "炸彈", "冰晶", "火球"]
const CHARGE_DURATION: float = 1.5
const PREVIEW_DURATION: float = 2.0

@onready var battle_manager: BattleManager = $Managers/BattleManager
@onready var turn_manager: TurnManager = $Managers/TurnManager
@onready var character_manager: CharacterManager = $Managers/CharacterManager
@onready var weapon_manager: WeaponManager = $Managers/WeaponManager
@onready var damage_system: Node = $Managers/DamageSystem
@onready var effect_manager: Node2D = $Managers/EffectManager
@onready var background: BattleBackground = $Background
@onready var center_wall: CenterWall = $Arena/CenterWall
@onready var left_spawn: Marker2D = $Arena/SpawnPoints/LeftSpawn
@onready var right_spawn: Marker2D = $Arena/SpawnPoints/RightSpawn
@onready var stage_selector: OptionButton = $HUD/TopBar/TopBarContent/StageSelector
@onready var weapon_selector: OptionButton = $HUD/TopBar/TopBarContent/WeaponSelector
@onready var stage_label: Label = $HUD/TopBar/TopBarContent/StageLabel
@onready var status_label: Label = $HUD/TopBar/TopBarContent/StatusLabel
@onready var help_label: Label = $HUD/HelpLabel
@onready var charge_bar: ProgressBar = $HUD/ChargeBar
@onready var aim_line: Line2D = $AimTrajectory
@onready var battle_camera: Camera2D = $BattleCamera
@onready var left_health_panel: CharacterHealthPanel = $HUD/LeftHealthPanel
@onready var right_health_panel: CharacterHealthPanel = $HUD/RightHealthPanel
@onready var result_panel: Control = $HUD/ResultPanel
@onready var result_label: Label = $HUD/ResultPanel/PanelContent/ResultLabel

var _aiming: bool = false
var _aim_start: Vector2 = Vector2.ZERO
var _aim_pointer: Vector2 = Vector2.ZERO
var _aim_direction: Vector2 = Vector2.RIGHT
var _charge_time: float = 0.0
var _active_pointer: int = -1
var _active_mouse: bool = false
var _camera_focus: Node2D
var _camera_focus_offset: Vector2 = Vector2.ZERO
var _camera_follow_speed: float = 5.0
var _active_projectiles: int = 0
var _battle_ended: bool = false

func _ready() -> void:
    result_panel.visible = false
    battle_manager.setup_battle(turn_manager)
    background.background_changed.connect(_on_background_changed)
    stage_selector.item_selected.connect(_on_stage_selected)
    weapon_selector.item_selected.connect(_on_weapon_selected)
    weapon_manager.projectile_spawned.connect(_on_projectile_spawned)
    battle_manager.phase_changed.connect(_on_phase_changed)
    weapon_manager.projectile_container = $Projectiles
    battle_camera.enabled = true
    battle_camera.zoom = Vector2(2.0, 2.0)
    battle_camera.global_position = Vector2(260.0, 445.0)

    _populate_weapon_selector()
    _position_health_panels()
    center_wall.set_stage(background.get_current_stage_id())
    _sync_stage_selector()
    _spawn_selected_characters()

func _process(delta: float) -> void:
    _update_camera_follow(delta)
    if not _aiming:
        return
    _charge_time = minf(_charge_time + delta, CHARGE_DURATION)
    charge_bar.value = _charge_time / CHARGE_DURATION * 100.0
    _draw_trajectory()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            if _active_pointer == -1 and _begin_aim(event.position):
                _active_pointer = event.index
        elif event.index == _active_pointer:
            _release_aim()
            _active_pointer = -1
    elif event is InputEventScreenDrag:
        if event.index == _active_pointer:
            _update_aim(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            if not _active_mouse:
                _active_mouse = _begin_aim(event.position)
        elif _active_mouse:
            _release_aim()
            _active_mouse = false
    elif event is InputEventMouseMotion and _active_mouse:
        _update_aim(event.position)

func set_stage(stage_id: StringName) -> bool:
    var changed := background.set_stage(stage_id)
    if changed:
        GameSession.stage_id = stage_id
    return changed

func get_spawn_position(faction_id: int) -> Vector2:
    return left_spawn.global_position if faction_id == 1 else right_spawn.global_position

func _populate_weapon_selector() -> void:
    weapon_selector.clear()
    for weapon_name in WEAPON_NAMES:
        weapon_selector.add_item(weapon_name)
    weapon_selector.select(0)

func _position_health_panels() -> void:
    var panel_scale := Vector2(0.78, 0.78)
    left_health_panel.scale = panel_scale
    right_health_panel.scale = panel_scale
    left_health_panel.position = Vector2(20.0, 105.0)
    right_health_panel.position = Vector2(1054.0, 105.0)

func _spawn_selected_characters() -> void:
    var left_character: CharacterBase = character_manager.spawn_character(
        GameSession.left_character_id, 1, get_spawn_position(1), $Characters
    )
    var right_character: CharacterBase = character_manager.spawn_character(
        GameSession.right_character_id, 2, get_spawn_position(2), $Characters
    )

    if left_character == null or right_character == null:
        status_label.text = "角色生成失敗：請檢查角色註冊資料"
        push_error("BattleScene: failed to spawn both selected characters.")
        return

    left_health_panel.bind_character(left_character)
    right_health_panel.bind_character(right_character)
    left_character.character_died.connect(_on_character_died)
    right_character.character_died.connect(_on_character_died)
    status_label.text = "準備開始"
    battle_manager.start_battle()
    characters_spawned.emit(left_character, right_character)

func _begin_aim(pointer: Vector2) -> bool:
    if _battle_ended or _aiming:
        return false
    # 相機已經只顯示當前玩家領地，因此整個可視戰場都可用來瞄準。
    # 頂端 125 px 保留給固定 HUD，避免點選武器/場景選單時誤發射。
    if pointer.y < 205.0:
        return false
    if battle_manager.current_phase not in [BattleManager.Phase.PLAYER_ONE_TURN, BattleManager.Phase.PLAYER_TWO_TURN]:
        return false

    _aiming = true
    _aim_start = pointer
    _aim_pointer = pointer
    _charge_time = 0.0
    _update_aim(pointer)
    help_label.text = "拖曳調整角度，持續按住蓄力，放開即可投擲"
    _draw_trajectory()
    return true

func _update_aim(pointer: Vector2) -> void:
    _aim_pointer = pointer
    var delta := pointer - _aim_start
    var player_id := turn_manager.current_player_id
    var horizontal_sign := 1.0 if player_id == 1 else -1.0
    # 不限制仰角：可從朝上、水平到朝下自由瞄準。
    # 水平方向維持朝向對手；垂直分量完全由拖曳距離決定。
    var aim_vector := Vector2(horizontal_sign * absf(delta.x), delta.y)
    if aim_vector.length_squared() < 64.0:
        # 手指剛按下尚未拖曳時，提供一個可辨識的預設高拋方向。
        aim_vector = Vector2(horizontal_sign, -1.0)
    _aim_direction = aim_vector.normalized()
    _draw_trajectory()

func _draw_trajectory() -> void:
    if not _aiming:
        aim_line.clear_points()
        return
    var player := character_manager.get_character(turn_manager.current_player_id)
    if player == null:
        aim_line.clear_points()
        return
    var origin := _get_projectile_origin(player)
    var weapon := _get_selected_weapon()
    var power := 0.95 + 0.10 * (_charge_time / CHARGE_DURATION)
    var initial_velocity := _aim_direction * weapon.launch_speed * power
    var gravity_value: float = float(ProjectSettings.get_setting("physics/2d/default_gravity", 980.0))
    var gravity := Vector2(0.0, gravity_value * weapon.gravity_scale * power * power)
    var points := TrajectoryCalculator.sample_points(origin, initial_velocity, gravity, PREVIEW_DURATION, 48)
    aim_line.clear_points()
    for point in points:
        aim_line.add_point(point)
        if point.y >= 600.0:
            break

func _release_aim() -> void:
    if not _aiming:
        return
    _aiming = false
    aim_line.clear_points()
    charge_bar.value = 0.0
    if _battle_ended:
        return

    var player_id := turn_manager.current_player_id
    var player := character_manager.get_character(player_id)
    if player == null or not player.is_alive:
        return

    var weapon := _get_selected_weapon()
    var power := 0.95 + 0.10 * (_charge_time / CHARGE_DURATION)
    var initial_velocity := _aim_direction * weapon.launch_speed * power
    var origin := _get_projectile_origin(player)
    var projectile := weapon_manager.launch_projectile(origin, initial_velocity, weapon, player_id, power)
    if projectile != null:
        _set_camera_focus(projectile, Vector2(0.0, 110.0))
        battle_manager.notify_projectile_launched()
        status_label.text = "第 %d 回合｜%s 投擲中" % [turn_manager.turn_number, "左方" if player_id == 1 else "右方"]
        help_label.text = "等待投擲物命中或落地……"

func _get_projectile_origin(player: CharacterBase) -> Vector2:
    var x_offset := 23.0 if player.faction_id == 1 else -23.0
    return player.global_position + Vector2(x_offset, -85.0)

func _get_selected_weapon() -> WeaponData:
    var index := clampi(weapon_selector.selected, 0, WEAPON_DATA.size() - 1)
    return WEAPON_DATA[index]

func _on_weapon_selected(_index: int) -> void:
    if not _aiming:
        help_label.text = "在目前畫面拖曳調整拋物線，按住蓄力，放開投擲"

func _on_projectile_spawned(projectile: Node) -> void:
    if projectile is ProjectileBase:
        _active_projectiles += 1
        projectile.target_hit.connect(_on_projectile_target_hit)
        projectile.projectile_finished.connect(_on_projectile_finished, CONNECT_ONE_SHOT)

func _on_projectile_target_hit(target: Node, amount: float, hit_position: Vector2) -> void:
    damage_system.apply_damage(target, amount)
    effect_manager.play_hit_effect(hit_position)

func _on_projectile_finished() -> void:
    _active_projectiles = maxi(_active_projectiles - 1, 0)
    if _battle_ended:
        return
    if battle_manager.current_phase == BattleManager.Phase.PROJECTILE_IN_FLIGHT:
        battle_manager.notify_projectile_resolved()

func _on_character_died(character_id: StringName, faction_id: int) -> void:
    _battle_ended = true
    _aiming = false
    aim_line.clear_points()
    var winner_id := 2 if faction_id == 1 else 1
    status_label.text = "%s 倒下｜%s 獲勝" % [character_id, "右方" if winner_id == 2 else "左方"]
    result_label.text = "%s 獲勝！" % ("右方" if winner_id == 2 else "左方")
    result_panel.visible = true
    battle_manager.finish_battle(winner_id)

func _on_phase_changed(phase: BattleManager.Phase) -> void:
    match phase:
        BattleManager.Phase.PLAYER_ONE_TURN:
            _focus_on_player(1)
            status_label.text = "第 %d 回合｜輪到左方" % turn_manager.turn_number
            help_label.text = "左方回合：目前畫面就是你的領地，拖曳瞄準、按住蓄力後放開"
        BattleManager.Phase.PLAYER_TWO_TURN:
            _focus_on_player(2)
            status_label.text = "第 %d 回合｜輪到右方" % turn_manager.turn_number
            help_label.text = "右方回合：鏡頭已切到你的領地，拖曳瞄準、按住蓄力後放開"
        BattleManager.Phase.PROJECTILE_IN_FLIGHT:
            help_label.text = "投擲物飛行中，操作暫時鎖定"
        BattleManager.Phase.FINISHED:
            help_label.text = "對戰結束"

func _focus_on_player(player_id: int) -> void:
    var player := character_manager.get_character(player_id)
    if player == null:
        return
    var horizontal_offset := 110.0 if player_id == 1 else -110.0
    _set_camera_focus(player, Vector2(horizontal_offset, -145.0))

func _set_camera_focus(target: Node2D, offset: Vector2) -> void:
    _camera_focus = target
    _camera_focus_offset = offset
    _camera_follow_speed = 16.0 if target is ProjectileBase else 5.0

func _update_camera_follow(delta: float) -> void:
    if not is_instance_valid(_camera_focus):
        return
    var destination := _camera_focus.global_position + _camera_focus_offset
    var blend := 1.0 - exp(-_camera_follow_speed * delta)
    battle_camera.global_position = battle_camera.global_position.lerp(destination, blend)

func _sync_stage_selector() -> void:
    var ids: Array[StringName] = [&"forest_waterfall", &"desert_ruins", &"ice_kingdom", &"lava_volcano"]
    var names: Array[String] = ["森林瀑布", "沙漠遺跡", "冰雪王國", "熔岩火山"]
    stage_selector.clear()
    for stage_name in names:
        stage_selector.add_item(stage_name)
    for index in range(ids.size()):
        if ids[index] == background.get_current_stage_id():
            stage_selector.select(index)
            stage_label.text = "場景：%s" % ["森林瀑布", "沙漠遺跡", "冰雪王國", "熔岩火山"][index]
            return

func _on_stage_selected(index: int) -> void:
    var ids: Array[StringName] = [&"forest_waterfall", &"desert_ruins", &"ice_kingdom", &"lava_volcano"]
    if index >= 0 and index < ids.size():
        set_stage(ids[index])

func _on_background_changed(stage_id: StringName, display_name: String) -> void:
    stage_label.text = "場景：%s" % display_name
    center_wall.set_stage(stage_id)
    stage_changed.emit(stage_id, display_name)

func _on_restart_pressed() -> void:
    SceneRouter.change_to("res://scenes/battle/BattleScene.tscn")

func _on_menu_pressed() -> void:
    SceneRouter.change_to("res://scenes/menu/GameHub.tscn")
