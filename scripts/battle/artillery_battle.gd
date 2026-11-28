extends Node2D
## DDT-inspired artillery battle loop: shared destructible terrain, wind, angle/power aiming, turn-based fire.

const WEAPON_DATA: Array[WeaponData] = [
    preload("res://resources/weapons/bomb.tres"),
    preload("res://resources/weapons/dagger.tres"),
    preload("res://resources/weapons/shuriken.tres"),
    preload("res://resources/weapons/hatchet.tres"),
    preload("res://resources/weapons/ice_crystal.tres"),
    preload("res://resources/weapons/fireball.tres")
]
const WEAPON_NAMES := ["炸彈", "飛刀", "手裏劍", "飛斧", "冰晶", "火球"]
const WORLD_W := 1280.0
const BLAST_RADIUS := 92.0

@onready var turn_manager: TurnManager = $Managers/TurnManager
@onready var battle_manager: BattleManager = $Managers/BattleManager
@onready var character_manager: CharacterManager = $Managers/CharacterManager
@onready var weapon_manager: WeaponManager = $Managers/WeaponManager
@onready var terrain: TerrainField = $Arena/Terrain
@onready var camera: Camera2D = $Camera2D
@onready var aim_line: Line2D = $AimLine

var left_character: CharacterBase
var right_character: CharacterBase
var wind: float = 0.0
var aiming := false
var aim_pointer := Vector2.ZERO
var charge := 0.0
var charging := false
var current_weapon := 0
var active_projectile: ProjectileBase
var impact_resolved := false
var status_label: Label
var wind_label: Label
var angle_label: Label
var charge_bar: ProgressBar
var weapon_selector: OptionButton
var angle_slider: HSlider
var power_slider: HSlider
var left_hp_bar: ProgressBar
var right_hp_bar: ProgressBar
var left_hp_label: Label
var right_hp_label: Label
var move_left_button: Button
var move_right_button: Button
var _ui: CanvasLayer
var turn_timer: Timer
var turn_time_label: Label
var skill_used_this_turn := false
var _turn_owner_last := 0
var particle_profiles := TBParticleProfileDB.new()

func _ready() -> void:
    _build_hud()
    particle_profiles.load_json()
    weapon_manager.projectile_container = $Projectiles
    weapon_manager.projectile_spawned.connect(_on_projectile_spawned)
    battle_manager.setup_battle(turn_manager)
    left_character = character_manager.spawn_character(GameSession.left_character_id, 1, Vector2(180, terrain.get_surface_y(180.0) - 48.0), $Characters)
    right_character = character_manager.spawn_character(GameSession.right_character_id, 2, Vector2(1100, terrain.get_surface_y(1100.0) - 48.0), $Characters)
    if left_character:
        left_character.character_died.connect(_on_character_died)
    if right_character:
        right_character.character_died.connect(_on_character_died)
    _refresh_health_ui()
    _roll_wind()
    battle_manager.phase_changed.connect(_on_phase_changed)
    turn_manager.turn_changed.connect(_on_turn_changed)
    turn_timer = Timer.new()
    turn_timer.one_shot = true
    turn_timer.wait_time = 30.0
    add_child(turn_timer)
    turn_timer.timeout.connect(_on_turn_timeout)
    battle_manager.start_battle()
    _update_status()

func _process(delta: float) -> void:
    _process_active_player_movement(delta)
    if charging:
        charge = minf(charge + delta / 1.7, 1.0)
        charge_bar.value = charge * 100.0
    _update_aim_preview()
    if is_instance_valid(turn_timer) and turn_time_label and not turn_timer.is_stopped():
        turn_time_label.text = "回合：%d 秒" % int(ceil(turn_timer.time_left))

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed and _can_control():
            aiming = true
            charging = true
            charge = 0.0
            aim_pointer = get_global_mouse_position()
        elif not event.pressed and aiming:
            aiming = false
            charging = false
            _fire()
    elif event is InputEventMouseMotion and aiming:
        aim_pointer = get_global_mouse_position()
    elif event is InputEventScreenTouch:
        if event.pressed and _can_control():
            aiming = true
            charging = true
            charge = 0.0
            aim_pointer = get_global_mouse_position()
        elif not event.pressed and aiming:
            aiming = false
            charging = false
            _fire()
    elif event is InputEventScreenDrag and aiming:
        aim_pointer = get_global_mouse_position()



func _process_active_player_movement(delta: float) -> void:
    var active := _active_character()
    if active == null:
        return
    if active_projectile != null or aiming or not _can_control():
        active.set_move_axis(0.0)
        return
    var axis := 0.0
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        axis -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        axis += 1.0
    active.set_move_axis(axis)
    if Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        active.request_jump()
    for inactive in [left_character, right_character]:
        if inactive != active and is_instance_valid(inactive):
            inactive.set_move_axis(0.0)

func _can_control() -> bool:
    return not aiming and active_projectile == null and battle_manager.current_phase in [BattleManager.Phase.PLAYER_ONE_TURN, BattleManager.Phase.PLAYER_TWO_TURN]

func _active_character() -> CharacterBase:
    return left_character if turn_manager.current_player_id == 1 else right_character

func _active_direction_sign() -> float:
    return 1.0 if turn_manager.current_player_id == 1 else -1.0

func _get_launch_origin() -> Vector2:
    var c := _active_character()
    return c.global_position + Vector2(_active_direction_sign() * 25.0, -42.0)

func _update_aim_preview() -> void:
    if not aiming:
        aim_line.clear_points()
        return
    var origin := _get_launch_origin()
    var raw := aim_pointer - origin
    raw.x = absf(raw.x) * _active_direction_sign()
    if raw.length() < 12.0:
        raw = Vector2(_active_direction_sign() * 1.0, -0.8)
    var direction := raw.normalized()
    var power := 0.45 + 0.55 * maxf(charge, power_slider.value / 100.0)
    var speed := WEAPON_DATA[current_weapon].launch_speed * power
    var velocity := direction * speed
    var g := Vector2(wind * 65.0, 980.0 * WEAPON_DATA[current_weapon].gravity_scale)
    aim_line.clear_points()
    for p in TrajectoryCalculator.sample_points(origin, velocity, g, 2.2, 40):
        aim_line.add_point(p)
        if p.y > 900.0 or p.x < 0.0 or p.x > WORLD_W:
            break
    var deg := -rad_to_deg(direction.angle()) if direction.x > 0.0 else rad_to_deg(direction.angle())
    angle_label.text = "瞄準角度：%.1f°" % absf(deg)

func _fire() -> void:
    if not _can_fire_after_release():
        return
    var origin := _get_launch_origin()
    var raw := aim_pointer - origin
    raw.x = absf(raw.x) * _active_direction_sign()
    if raw.length() < 12.0:
        raw = Vector2(_active_direction_sign(), -0.8)
    var direction := raw.normalized()
    var active := _active_character()
    var skill_bonus := active.consume_shot_bonus() if active != null else 0.0
    var power := minf(1.0, 0.45 + 0.55 * maxf(charge, power_slider.value / 100.0) + skill_bonus)
    var velocity := direction * WEAPON_DATA[current_weapon].launch_speed * power
    var projectile := weapon_manager.launch_projectile(origin, velocity, WEAPON_DATA[current_weapon], turn_manager.current_player_id, power)
    if projectile:
        projectile.wind_acceleration = wind * 65.0
        active_projectile = projectile
        impact_resolved = false
        battle_manager.notify_projectile_launched()
        status_label.text = "投射物飛行中…"
        aim_line.clear_points()

func _can_fire_after_release() -> bool:
    return active_projectile == null and battle_manager.current_phase in [BattleManager.Phase.PLAYER_ONE_TURN, BattleManager.Phase.PLAYER_TWO_TURN]

func _on_projectile_spawned(node: Node) -> void:
    if node is ProjectileBase:
        node.target_hit.connect(_on_projectile_target_hit)
        node.projectile_finished.connect(_on_projectile_finished, CONNECT_ONE_SHOT)

func _on_projectile_target_hit(target: Node, _amount: float, hit_position: Vector2) -> void:
    _resolve_explosion(hit_position, target)

func _on_projectile_finished() -> void:
    if active_projectile == null:
        return
    var impact := active_projectile.global_position
    if not impact_resolved:
        _resolve_explosion(impact, null)
    active_projectile = null
    if battle_manager.current_phase == BattleManager.Phase.PROJECTILE_IN_FLIGHT:
        battle_manager.notify_projectile_resolved()

func _resolve_explosion(position: Vector2, direct_target: Node) -> void:
    if impact_resolved:
        return
    impact_resolved = true
    # 每種武器有不同爆炸半徑、傷害倍率及附加效果。
    var radius: float = BLAST_RADIUS
    var damage_multiplier: float = 1.0
    var knockback_multiplier: float = 1.0
    match current_weapon:
        0: # 炸彈：大範圍
            radius = 118.0
            damage_multiplier = 1.0
        1: # 飛刀：小範圍、集中傷害
            radius = 58.0
            damage_multiplier = 1.25
        2: # 手裏劍：中範圍、較均衡
            radius = 82.0
            damage_multiplier = 0.9
        3: # 飛斧：較強擊退
            radius = 88.0
            damage_multiplier = 1.15
            knockback_multiplier = 1.55
        4: # 冰晶：低傷害但凍結
            radius = 76.0
            damage_multiplier = 0.8
        5: # 火球：中範圍並造成燃燒
            radius = 96.0
            damage_multiplier = 0.95
    for target in [left_character, right_character]:
        if not is_instance_valid(target) or not target.is_alive:
            continue
        var distance: float = target.global_position.distance_to(position)
        if distance <= radius:
            var falloff: float = 1.0 - 0.55 * (distance / radius)
            var base_damage: float = float(WEAPON_DATA[current_weapon].damage) * damage_multiplier
            if target == direct_target:
                falloff = maxf(falloff, 0.9)
            var final_damage: float = base_damage * falloff
            target.take_damage(final_damage)
            if current_weapon == 4 and distance <= radius * 0.72:
                target.apply_freeze(1)
            elif current_weapon == 5 and distance <= radius:
                target.apply_burn(maxf(3.0, final_damage * 0.18), 2)
            var away: Vector2 = target.global_position - position
            if away.length() < 0.01:
                away = Vector2(0.0, -1.0)
            var impulse_strength: float = 520.0 * falloff * knockback_multiplier
            target.apply_knockback(away.normalized() * impulse_strength + Vector2(0.0, -170.0 * falloff * knockback_multiplier))
    terrain.deform_crater(position, radius * 0.78)
    _spawn_blast_visual(position, radius)
    _spawn_plist_particle_burst(position, "500231")
    _refresh_health_ui()
    _update_status()

func _spawn_blast_visual(pos: Vector2, radius: float) -> void:
    var flash := Polygon2D.new()
    flash.polygon = PackedVector2Array([Vector2(0,-radius),Vector2(radius*0.7,-radius*0.7),Vector2(radius,0),Vector2(radius*0.7,radius*0.7),Vector2(0,radius),Vector2(-radius*0.7,radius*0.7),Vector2(-radius,0),Vector2(-radius*0.7,-radius*0.7)])
    match current_weapon:
        4:
            flash.color = Color(0.35, 0.82, 1.0, 0.78)
        5:
            flash.color = Color(1.0, 0.28, 0.08, 0.78)
        1:
            flash.color = Color(0.88, 0.92, 1.0, 0.78)
        _:
            flash.color = Color(1.0, 0.66, 0.2, 0.72)
    flash.global_position = pos
    flash.z_index = 30
    add_child(flash)
    var tween := create_tween()
    tween.tween_property(flash, "scale", Vector2(1.7,1.7), 0.22)
    tween.parallel().tween_property(flash, "modulate:a", 0.0, 0.28)
    tween.tween_callback(flash.queue_free)

func _spawn_plist_particle_burst(world_position: Vector2, profile_id: String) -> void:
    var profile := particle_profiles.get_profile(profile_id)
    if profile.is_empty():
        return
    var particles := CPUParticles2D.new()
    particles.name = "PlistBurst_" + profile_id
    particles.position = world_position
    particles.amount = clampi(int(profile.get("maxParticles", 18.0)), 8, 96)
    particles.lifetime = clampf(float(profile.get("particleLifespan", 0.45)), 0.12, 2.5)
    particles.one_shot = true
    particles.explosiveness = 1.0
    particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
    particles.emission_sphere_radius = 5.0
    particles.direction = Vector2.RIGHT.rotated(deg_to_rad(float(profile.get("angle", 360.0))))
    particles.spread = clampf(float(profile.get("angleVariance", 360.0)), 0.0, 180.0)
    var speed := float(profile.get("speed", 180.0))
    particles.initial_velocity_min = maxf(20.0, speed * 0.45)
    particles.initial_velocity_max = maxf(60.0, speed * 1.35)
    particles.gravity = Vector2(float(profile.get("gravityx", 0.0)), float(profile.get("gravityy", 0.0)) + 280.0)
    var size := maxf(2.0, float(profile.get("startParticleSize", 18.0)) * 0.22)
    particles.scale_amount_min = size * 0.55
    particles.scale_amount_max = size
    particles.color = Color(
        float(profile.get("startColorRed", 1.0)),
        float(profile.get("startColorGreen", 0.65)),
        float(profile.get("startColorBlue", 0.2)),
        clampf(float(profile.get("startColorAlpha", 0.85)), 0.1, 1.0)
    )
    particles.z_index = 35
    add_child(particles)
    particles.emitting = true
    get_tree().create_timer(particles.lifetime + 0.25).timeout.connect(particles.queue_free)

func _on_phase_changed(phase: BattleManager.Phase) -> void:
    if phase == BattleManager.Phase.PLAYER_ONE_TURN or phase == BattleManager.Phase.PLAYER_TWO_TURN:
        _roll_wind()
        skill_used_this_turn = false
        if is_instance_valid(turn_timer):
            turn_timer.start(30.0)
        _update_status()
        camera.global_position = Vector2(640.0, 360.0)

func _on_turn_changed(player_id: int) -> void:
    _turn_owner_last = player_id
    var active := left_character if player_id == 1 else right_character
    if not is_instance_valid(active):
        return
    active.expire_turn_status()
    var skipped := active.begin_own_turn()
    _refresh_health_ui()
    if skipped and active.is_alive:
        status_label.text = "%s 被冰凍，跳過本回合" % active.display_name
        call_deferred("_skip_frozen_turn")
    elif not active.is_alive:
        _refresh_health_ui()

func _skip_frozen_turn() -> void:
    if battle_manager.current_phase in [BattleManager.Phase.PLAYER_ONE_TURN, BattleManager.Phase.PLAYER_TWO_TURN]:
        turn_manager.finish_current_turn()

func _on_turn_timeout() -> void:
    if active_projectile != null or battle_manager.current_phase == BattleManager.Phase.FINISHED:
        return
    status_label.text = "回合時間到！自動換人"
    turn_manager.finish_current_turn()

func _use_skill(skill: String) -> void:
    if not _can_control() or skill_used_this_turn:
        return
    var c := _active_character()
    if c == null:
        return
    match skill:
        "power":
            c.empower_next_shot(0.25)
            status_label.text = "強力射擊：下一發傷害與力度提升"
        "shield":
            c.add_shield(24.0, 1)
            status_label.text = "防護屏障：獲得 24 點護盾"
        "heal":
            c.heal(18.0)
            status_label.text = "急救：恢復 18 點生命"
    skill_used_this_turn = true
    _refresh_health_ui()

func _end_turn_pressed() -> void:
    if not _can_control():
        return
    if is_instance_valid(turn_timer):
        turn_timer.stop()
    turn_manager.finish_current_turn()

func _roll_wind() -> void:
    wind = randf_range(-1.0, 1.0)
    var direction := "→" if wind > 0.12 else ("←" if wind < -0.12 else "無風")
    wind_label.text = "風力：%s  %.1f" % [direction, absf(wind)]

func _refresh_health_ui() -> void:
    if left_character and left_hp_bar:
        left_hp_bar.max_value = left_character.max_health
        left_hp_bar.value = left_character.current_health
        left_hp_label.text = "左方｜%s｜HP %.0f/%.0f" % [left_character.display_name, left_character.current_health, left_character.max_health]
    if right_character and right_hp_bar:
        right_hp_bar.max_value = right_character.max_health
        right_hp_bar.value = right_character.current_health
        right_hp_label.text = "右方｜%s｜HP %.0f/%.0f" % [right_character.display_name, right_character.current_health, right_character.max_health]

func _update_status() -> void:
    if status_label == null:
        return
    var name := "左方" if turn_manager.current_player_id == 1 else "右方"
    status_label.text = "第 %d 回合｜輪到%s｜拖曳瞄準，放開發射" % [turn_manager.turn_number, name]

func _on_character_died(character_id: StringName, faction_id: int) -> void:
    var winner := 2 if faction_id == 1 else 1
    status_label.text = "%s 戰敗！%s 獲勝" % [character_id, "右方" if winner == 2 else "左方"]
    battle_manager.finish_battle(winner)

func _build_hud() -> void:
    _ui = CanvasLayer.new()
    add_child(_ui)
    var top := PanelContainer.new()
    top.position = Vector2(14, 12)
    top.size = Vector2(1252, 116)
    _ui.add_child(top)
    var row := VBoxContainer.new()
    top.add_child(row)
    status_label = Label.new()
    status_label.add_theme_font_size_override("font_size", 20)
    row.add_child(status_label)
    var controls := HBoxContainer.new()
    row.add_child(controls)
    wind_label = Label.new()
    wind_label.custom_minimum_size.x = 190
    controls.add_child(wind_label)
    weapon_selector = OptionButton.new()
    for n in WEAPON_NAMES:
        weapon_selector.add_item(n)
    weapon_selector.item_selected.connect(func(i): current_weapon = i)
    controls.add_child(weapon_selector)
    angle_label = Label.new()
    angle_label.text = "瞄準角度：拖曳調整"
    angle_label.custom_minimum_size.x = 190
    controls.add_child(angle_label)
    charge_bar = ProgressBar.new()
    charge_bar.custom_minimum_size = Vector2(190, 22)
    charge_bar.max_value = 100
    controls.add_child(charge_bar)
    power_slider = HSlider.new()
    power_slider.min_value = 0
    power_slider.max_value = 100
    power_slider.value = 60
    power_slider.custom_minimum_size = Vector2(150, 24)
    power_slider.tooltip_text = "基本發射力度"
    controls.add_child(power_slider)
    var skill_row := HBoxContainer.new()
    row.add_child(skill_row)
    turn_time_label = Label.new()
    turn_time_label.text = "回合：30 秒"
    skill_row.add_child(turn_time_label)
    var power_skill := Button.new()
    power_skill.text = "強力射擊"
    power_skill.pressed.connect(_use_skill.bind("power"))
    skill_row.add_child(power_skill)
    var shield_skill := Button.new()
    shield_skill.text = "護盾"
    shield_skill.pressed.connect(_use_skill.bind("shield"))
    skill_row.add_child(shield_skill)
    var heal_skill := Button.new()
    heal_skill.text = "急救"
    heal_skill.pressed.connect(_use_skill.bind("heal"))
    skill_row.add_child(heal_skill)
    var end_turn_button := Button.new()
    end_turn_button.text = "結束回合"
    end_turn_button.pressed.connect(_end_turn_pressed)
    skill_row.add_child(end_turn_button)

    var help := Label.new()
    help.text = "操作：拖曳瞄準、按住蓄力後放開；炸彈落地延遲爆炸、手裏劍／飛斧可反彈；冰晶凍結、火球燃燒。"
    help.position = Vector2(24, 142)
    help.add_theme_font_size_override("font_size", 15)
    _ui.add_child(help)
    var bottom := Label.new()
    bottom.text = "玩家移動：A/D 或 ←/→（目前為基礎地面定位）；風向每回合改變"
    bottom.position = Vector2(24, 680)
    _ui.add_child(bottom)
