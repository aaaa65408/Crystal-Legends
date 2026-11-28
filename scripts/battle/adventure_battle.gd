extends Control
## 單人冒險戰鬥：方向移動、角度、蓄力、拋射、道具與敵人回合。
## Core gameplay safety improvements: synchronized trajectory sampling, directional aiming,
## action-state guards, and prevention of stale async callbacks after leaving the scene.

const STAGE_BACKGROUNDS := {
    &"forest_waterfall": "res://assets/backgrounds/01_森林瀑布.png",
    &"desert_ruins": "res://assets/backgrounds/02_沙漠遺跡.png",
    &"ice_kingdom": "res://assets/backgrounds/03_冰雪王國.png",
    &"lava_volcano": "res://assets/backgrounds/04_熔岩火山.png"
}
const CHARACTER_NAMES := {&"lia":"莉亞", &"mia":"米雅", &"eve":"艾芙"}
const CHARACTER_COLORS := {&"lia":Color(0.72,0.55,0.96), &"mia":Color(1.0,0.55,0.68), &"eve":Color(0.78,0.56,1.0)}
const GRAVITY := 520.0
const MUZZLE_OFFSET := Vector2(34, -38)
const POWER_SPEED_SCALE := 8.5
const TRAJECTORY_STEP := 0.04
const TRAJECTORY_SAMPLE_COUNT := 60
const PROJECTILE_HIT_RADIUS := 46.0
const PLAYER_MAX_HP := 540.0
const ENEMY_MAX_HP := 420.0
const MAX_STAMINA := 240.0
const ParticleProfileDBScript = preload("res://addons/ddt_battle_reference/particle_profile_db.gd")
const SourceParticleBurstScript = preload("res://scripts/effects/source_particle_burst.gd")
const DestructibleTerrainScript = preload("res://scripts/battle/destructible_terrain.gd")

var player: AnimatedSprite2D
var enemy_label: Label
var projectile_label: Label
var trajectory: Line2D
var terrain_manager: Node2D
var angle_slider: HSlider
var power_slider: HSlider
var angle_value: Label
var power_value: Label
var player_hp_bar: ProgressBar
var enemy_hp_bar: ProgressBar
var stamina_bar: ProgressBar
var status_label: Label
var turn_label: Label
var move_left := false
var move_right := false
var charge_held := false
var projectile_active := false
var projectile_velocity := Vector2.ZERO
var projectile_position := Vector2.ZERO
var player_position := Vector2(300,430)
var enemy_position := Vector2(930,420)
var player_hp := PLAYER_MAX_HP
var enemy_hp := ENEMY_MAX_HP
var stamina := MAX_STAMINA
var shield_active := false
var power_item_active := false
var battle_over := false
var shots := 0
var current_character: StringName = &"lia"
var enemy_turn_active: bool = false
var shot_damage_multiplier: float = 1.0
var particle_profile_db
var _leaving_scene := false
var _projectile_owner_position := Vector2.ZERO

func _ready() -> void:
    current_character = GameSession.player_character_id
    _build_world()
    _build_hud()
    _load_player_animation()
    particle_profile_db = ParticleProfileDBScript.new()
    particle_profile_db.load_json()
    _update_bars()
    _update_trajectory()

func _exit_tree() -> void:
    _leaving_scene = true
    move_left = false
    move_right = false
    charge_held = false

func _process(delta: float) -> void:
    if battle_over or enemy_turn_active or _leaving_scene:
        return

    if move_left:
        player_position.x = maxf(100.0, player_position.x - 190.0 * delta)
    if move_right:
        player_position.x = minf(650.0, player_position.x + 190.0 * delta)
    if player:
        player.position = player_position

    if charge_held and is_instance_valid(power_slider):
        power_slider.value = minf(100.0, power_slider.value + delta * 28.0)

    if projectile_active:
        _advance_projectile(delta)
    elif not move_left and not move_right:
        _update_trajectory()

func _advance_projectile(delta: float) -> void:
    if not is_instance_valid(projectile_label):
        _finish_projectile(false)
        return

    # Split large frame deltas into smaller steps so the swept segment cannot
    # skip the enemy during a brief frame hitch.
    var safe_delta := clampf(delta, 0.0, 0.25)
    var steps := maxi(1, ceili(safe_delta / 0.016))
    var step_delta := safe_delta / float(steps)

    for _step in range(steps):
        if not projectile_active:
            return
        var previous_position := projectile_position
        projectile_velocity.y += GRAVITY * step_delta
        projectile_position += projectile_velocity * step_delta
        projectile_label.position = projectile_position

        var closest_point := _closest_point_on_segment(enemy_position, previous_position, projectile_position)
        if closest_point.distance_to(enemy_position) <= PROJECTILE_HIT_RADIUS:
            projectile_position = closest_point
            projectile_label.position = projectile_position
            _hit_enemy()
            return

        # A return trajectory can damage the player after leaving the muzzle
        # clearance. This mirrors the self-hit rule in the two-player projectile.
        var self_point := _closest_point_on_segment(_projectile_owner_position, previous_position, projectile_position)
        if projectile_position.distance_to(_projectile_owner_position) >= 80.0 and self_point.distance_to(_projectile_owner_position) <= PROJECTILE_HIT_RADIUS:
            projectile_position = self_point
            projectile_label.position = projectile_position
            _hit_player_from_own_projectile()
            return

        if projectile_position.x > 1270.0 or projectile_position.x < 10.0:
            _missed()
            return

        # 以高度場檢查地面命中，不再用固定 y=555 的平面判定。
        var terrain_y := float(terrain_manager.call("get_surface_y", projectile_position.x))
        if projectile_velocity.y > 0.0 and projectile_position.y >= terrain_y:
            projectile_position.y = terrain_y
            projectile_label.position = projectile_position
            _impact_terrain()
            return

func _unhandled_input(event: InputEvent) -> void:
    if battle_over or enemy_turn_active or projectile_active or _leaving_scene:
        return
    var key_event := event as InputEventKey
    if key_event == null:
        return

    if not key_event.pressed:
        if key_event.keycode == KEY_LEFT or key_event.keycode == KEY_A:
            move_left = false
        elif key_event.keycode == KEY_RIGHT or key_event.keycode == KEY_D:
            move_right = false
        elif (key_event.keycode == KEY_SPACE or key_event.keycode == KEY_ENTER) and charge_held:
            charge_held = false
            _fire()
        return

    if key_event.echo:
        return
    if key_event.keycode == KEY_LEFT or key_event.keycode == KEY_A:
        move_left = true
    elif key_event.keycode == KEY_RIGHT or key_event.keycode == KEY_D:
        move_right = true
    elif key_event.keycode == KEY_SPACE or key_event.keycode == KEY_ENTER:
        if not charge_held:
            charge_held = true
            status_label.text = "蓄力中……放開按鍵即可發射。"

func _build_world() -> void:
    var bg := TextureRect.new()
    bg.texture = load(STAGE_BACKGROUNDS.get(GameSession.adventure_stage_id, STAGE_BACKGROUNDS[&"forest_waterfall"]))
    bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var dim := ColorRect.new()
    dim.color = Color(0.02,0.06,0.08,0.22)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(dim)

    # 冒險模式使用可變形地形；此處不載入中央牆或舊雙人 Arena。
    terrain_manager = DestructibleTerrainScript.new()
    terrain_manager.name = "DestructibleTerrain"
    terrain_manager.z_index = 2
    add_child(terrain_manager)

    player = AnimatedSprite2D.new()
    player.position = player_position
    player.scale = Vector2(1.22,1.22)
    player.z_index = 5
    add_child(player)

    enemy_label = Label.new()
    enemy_label.text = "🐝\\n毒針蜂"
    enemy_label.position = enemy_position-Vector2(50,90)
    enemy_label.size = Vector2(100,90)
    enemy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    enemy_label.add_theme_font_size_override("font_size",30)
    enemy_label.add_theme_color_override("font_color",Color(1,0.22,0.20))
    enemy_label.add_theme_color_override("font_shadow_color",Color(0,0,0,0.9))
    enemy_label.add_theme_constant_override("shadow_offset_x",2)
    enemy_label.add_theme_constant_override("shadow_offset_y",2)
    add_child(enemy_label)

    trajectory = Line2D.new()
    trajectory.width = 3
    trajectory.default_color = Color(1.0,0.92,0.35,0.92)
    trajectory.z_index = 8
    add_child(trajectory)

    projectile_label = Label.new()
    projectile_label.text = "✦"
    projectile_label.add_theme_font_size_override("font_size",24)
    projectile_label.add_theme_color_override("font_color",Color(1,0.88,0.35))
    projectile_label.visible = false
    projectile_label.z_index = 12
    add_child(projectile_label)

func _build_hud() -> void:
    var top := _panel(Vector2(20,14),Vector2(1240,72),Color(0.025,0.045,0.08,0.82))
    add_child(top)
    var name := _label("%s　Lv.01" % CHARACTER_NAMES.get(current_character,"冒險者"),20,Color(1,0.90,0.68))
    name.position=Vector2(38,24)
    name.size=Vector2(250,32)
    add_child(name)
    turn_label=_label("冒險關卡 01　｜　毒針蜂 × 1",17,Color(0.93,0.96,1))
    turn_label.position=Vector2(430,24)
    turn_label.size=Vector2(430,32)
    turn_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    add_child(turn_label)
    var exit := _button("離開",Color(0.32,0.19,0.20),40)
    exit.position=Vector2(1120,28)
    exit.size=Vector2(105,40)
    exit.pressed.connect(_leave_battle)
    add_child(exit)

    var enemy_panel := _panel(Vector2(825,92),Vector2(420,76),Color(0.06,0.035,0.04,0.78))
    add_child(enemy_panel)
    var enemy_title:=_label("毒針蜂　Lv.01",17,Color(1,0.72,0.60))
    enemy_title.position=Vector2(845,99)
    enemy_title.size=Vector2(380,24)
    add_child(enemy_title)
    enemy_hp_bar=_bar(Vector2(845,128),Vector2(380,22),Color(0.91,0.20,0.16))
    add_child(enemy_hp_bar)

    var left_control := _panel(Vector2(18,572),Vector2(360,130),Color(0.025,0.045,0.08,0.86))
    add_child(left_control)
    var move_title:=_label("移動",15,Color(0.88,0.93,1))
    move_title.position=Vector2(34,578)
    move_title.size=Vector2(90,24)
    add_child(move_title)
    var left_btn:=_button("◀",Color(0.20,0.31,0.45),70)
    left_btn.position=Vector2(38,610)
    left_btn.size=Vector2(110,76)
    left_btn.button_down.connect(func(): move_left=true)
    left_btn.button_up.connect(func(): move_left=false)
    add_child(left_btn)
    var right_btn:=_button("▶",Color(0.20,0.31,0.45),70)
    right_btn.position=Vector2(165,610)
    right_btn.size=Vector2(110,76)
    right_btn.button_down.connect(func(): move_right=true)
    right_btn.button_up.connect(func(): move_right=false)
    add_child(right_btn)

    var aim_panel:=_panel(Vector2(395,572),Vector2(465,130),Color(0.025,0.045,0.08,0.86))
    add_child(aim_panel)
    angle_value=_label("角度 32°",15,Color(1,0.91,0.66))
    angle_value.position=Vector2(414,578)
    angle_value.size=Vector2(170,22)
    add_child(angle_value)
    angle_slider=HSlider.new()
    angle_slider.min_value=5
    angle_slider.max_value=85
    angle_slider.value=32
    angle_slider.position=Vector2(414,602)
    angle_slider.size=Vector2(410,22)
    angle_slider.value_changed.connect(_on_angle_changed)
    add_child(angle_slider)
    power_value=_label("蓄力強度 78%",15,Color(0.79,0.94,1))
    power_value.position=Vector2(414,628)
    power_value.size=Vector2(170,22)
    add_child(power_value)
    power_slider=HSlider.new()
    power_slider.min_value=10
    power_slider.max_value=100
    power_slider.value=78
    power_slider.position=Vector2(414,652)
    power_slider.size=Vector2(410,22)
    power_slider.value_changed.connect(_on_power_changed)
    add_child(power_slider)

    var item_panel:=_panel(Vector2(885,572),Vector2(377,130),Color(0.025,0.045,0.08,0.86))
    add_child(item_panel)
    var item_title:=_label("道具快捷欄",15,Color(0.88,0.93,1))
    item_title.position=Vector2(902,578)
    item_title.size=Vector2(180,22)
    add_child(item_title)
    var heal:=_button("♥\\n補血",Color(0.56,0.17,0.28),58)
    heal.position=Vector2(900,610)
    heal.size=Vector2(82,76)
    heal.pressed.connect(_use_heal)
    add_child(heal)
    var boost:=_button("⚡\\n強化",Color(0.55,0.36,0.12),58)
    boost.position=Vector2(990,610)
    boost.size=Vector2(82,76)
    boost.pressed.connect(_use_power)
    add_child(boost)
    var shield:=_button("◆\\n護盾",Color(0.15,0.36,0.56),58)
    shield.position=Vector2(1080,610)
    shield.size=Vector2(82,76)
    shield.pressed.connect(_use_shield)
    add_child(shield)
    var fire:=_button("長按蓄力／發射",Color(0.08,0.45,0.78),68)
    fire.position=Vector2(1110,450)
    fire.size=Vector2(150,104)
    fire.add_theme_font_size_override("font_size",19)
    fire.button_down.connect(_begin_charge)
    fire.button_up.connect(_release_charge)
    add_child(fire)

    var bars:=_panel(Vector2(18,500),Vector2(470,58),Color(0.025,0.045,0.08,0.78))
    add_child(bars)
    var hp_text:=_label("生命",13,Color(1,0.76,0.74))
    hp_text.position=Vector2(30,503)
    hp_text.size=Vector2(52,20)
    add_child(hp_text)
    player_hp_bar=_bar(Vector2(85,505),Vector2(180,18),Color(0.90,0.20,0.18))
    add_child(player_hp_bar)
    var stamina_text:=_label("體力",13,Color(0.72,1,0.78))
    stamina_text.position=Vector2(280,503)
    stamina_text.size=Vector2(52,20)
    add_child(stamina_text)
    stamina_bar=_bar(Vector2(330,505),Vector2(145,18),Color(0.16,0.82,0.34))
    add_child(stamina_bar)
    status_label=_label("調整角度，長按開炮累積蓄力，放開發射。",14,Color(1,0.96,0.78))
    status_label.position=Vector2(500,520)
    status_label.size=Vector2(360,28)
    status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    add_child(status_label)

func _load_player_animation() -> void:
    var frames:=SpriteFrames.new()
    var root_path: String = "res://assets/characters/%s/" % String(current_character)
    var action_counts: Dictionary={ "idle":5, "aim":6, "throw":7, "hit":6, "down":6, "win":6 }
    for action in action_counts.keys():
        frames.add_animation(action)
        var idle_fps: float = 5.0 if current_character == &"mia" else 8.0
        frames.set_animation_speed(action, idle_fps if action == "idle" else 12.0)
        frames.set_animation_loop(action,action== "idle")
        for i in range(int(action_counts[action])):
            var frame_path: String = "%s%s/%02d.png" % [root_path, action, i]
            if ResourceLoader.exists(frame_path):
                frames.add_frame(action,load(frame_path))
    player.sprite_frames=frames
    if frames.get_frame_count("idle") == 0:
        push_warning("AdventureBattle: missing idle frames for %s" % String(current_character))
    else:
        player.play("idle")

func _get_aim_direction() -> Vector2:
    var angle: float = deg_to_rad(angle_slider.value if is_instance_valid(angle_slider) else 32.0)
    var facing := 1.0
    if is_instance_valid(player):
        facing = -1.0 if player.scale.x < 0.0 else 1.0
    return Vector2(facing * cos(angle), -sin(angle))

func _get_launch_velocity() -> Vector2:
    var charge: float = power_slider.value if is_instance_valid(power_slider) else 78.0
    var force: float = charge * POWER_SPEED_SCALE
    return _get_aim_direction() * force

func _get_launch_origin() -> Vector2:
    var direction := _get_aim_direction()
    return player_position + Vector2(direction.x * absf(MUZZLE_OFFSET.x), MUZZLE_OFFSET.y)

func _closest_point_on_segment(point: Vector2, segment_start: Vector2, segment_end: Vector2) -> Vector2:
    var segment: Vector2 = segment_end - segment_start
    var length_squared: float = segment.length_squared()
    if length_squared <= 0.0001:
        return segment_start
    var weight: float = clampf((point - segment_start).dot(segment) / length_squared, 0.0, 1.0)
    return segment_start + segment * weight

func _spawn_source_burst(at_position: Vector2, profile_id: String) -> void:
    if particle_profile_db == null:
        return
    var profile: Dictionary = particle_profile_db.get_profile(profile_id)
    if profile.is_empty():
        return
    var burst = SourceParticleBurstScript.new()
    burst.position = at_position
    add_child(burst)
    burst.configure(profile)

func _on_angle_changed(value: float) -> void:
    angle_value.text="角度 %d°" % roundi(value)
    _update_trajectory()

func _on_power_changed(value: float) -> void:
    power_value.text="蓄力強度 %d%%" % roundi(value)
    _update_trajectory()

func _update_trajectory() -> void:
    if projectile_active or not is_instance_valid(trajectory):
        return
    trajectory.clear_points()
    var origin := _get_launch_origin()
    var velocity := _get_launch_velocity()
    var gravity := Vector2(0.0, GRAVITY)
    for i in range(TRAJECTORY_SAMPLE_COUNT):
        var time := TRAJECTORY_STEP * float(i)
        trajectory.add_point(origin + velocity * time + 0.5 * gravity * time * time)

func _begin_charge() -> void:
    if projectile_active or battle_over or enemy_turn_active or _leaving_scene or charge_held:
        return
    if stamina < 20.0:
        status_label.text = "體力不足！"
        return
    charge_held = true
    status_label.text = "蓄力中……放開按鈕即可發射。"

func _release_charge() -> void:
    if not charge_held:
        return
    charge_held = false
    _fire()

func _fire() -> void:
    if projectile_active or battle_over or enemy_turn_active or _leaving_scene or enemy_hp <= 0.0:
        return
    if stamina < 20.0:
        status_label.text = "體力不足！"
        return

    stamina = maxf(0.0, stamina - 20.0)
    _update_bars()
    if is_instance_valid(player) and player.sprite_frames != null and player.sprite_frames.has_animation("throw") and player.sprite_frames.get_frame_count("throw") > 0:
        player.play("throw")

    shot_damage_multiplier = 1.25 if power_item_active else 1.0
    power_item_active = false
    projectile_velocity = _get_launch_velocity()
    projectile_position = _get_launch_origin()
    _projectile_owner_position = player_position
    _spawn_source_burst(projectile_position, "51036")
    projectile_label.position = projectile_position
    projectile_label.visible = true
    projectile_active = true
    trajectory.clear_points()
    status_label.text = "發射！"

func _hit_enemy() -> void:
    if not projectile_active:
        return
    _spawn_source_burst(projectile_position, "500231")
    _spawn_source_burst(projectile_position, "51036")
    _finish_projectile(true)
    var damage: int = roundi((85.0 + power_slider.value * 1.5) * shot_damage_multiplier)
    enemy_hp = maxf(0.0, enemy_hp - damage)
    if is_instance_valid(enemy_hp_bar):
        enemy_hp_bar.value = enemy_hp
    status_label.text = "命中！造成 %d 點傷害" % damage
    shots += 1

    if enemy_hp <= 0.0:
        battle_over = true
        _play_player_animation("win")
        status_label.text = "勝利！毒針蜂已被擊敗。"
        turn_label.text = "關卡完成　｜　獲得經驗與金幣"
        _show_battle_result(true)
    else:
        _enemy_turn()

func _impact_terrain() -> void:
    if not projectile_active:
        return
    const BLAST_RADIUS: float = 76.0
    const CRATER_DEPTH: float = 82.0
    _spawn_source_burst(projectile_position, "500231")
    _spawn_source_burst(projectile_position, "51036")
    terrain_manager.call("apply_explosion", projectile_position, BLAST_RADIUS, CRATER_DEPTH)

    var enemy_distance := projectile_position.distance_to(enemy_position)
    var dealt_damage := 0
    if enemy_distance <= BLAST_RADIUS + PROJECTILE_HIT_RADIUS:
        var falloff := 1.0 - clampf(enemy_distance / (BLAST_RADIUS + PROJECTILE_HIT_RADIUS), 0.0, 1.0)
        dealt_damage = roundi((35.0 + 85.0 * falloff) * shot_damage_multiplier)
        enemy_hp = maxf(0.0, enemy_hp - dealt_damage)
        if is_instance_valid(enemy_hp_bar):
            enemy_hp_bar.value = enemy_hp

    _finish_projectile(true)
    shot_damage_multiplier = 1.0
    shots += 1
    if dealt_damage > 0:
        status_label.text = "爆炸挖出彈坑！範圍傷害 %d" % dealt_damage
    else:
        status_label.text = "爆炸挖出彈坑！地形已改變。"

    if enemy_hp <= 0.0:
        battle_over = true
        _play_player_animation("win")
        turn_label.text = "關卡完成　｜　獲得經驗與金幣"
        _show_battle_result(true)
    else:
        _enemy_turn()

func _hit_player_from_own_projectile() -> void:
    if not projectile_active:
        return
    _spawn_source_burst(projectile_position, "500231")
    _finish_projectile(true)
    player_hp = maxf(0.0, player_hp - roundf(45.0 * shot_damage_multiplier))
    shot_damage_multiplier = 1.0
    _update_bars()
    status_label.text = "投射物反彈命中自己！"
    shots += 1
    if player_hp <= 0.0:
        _end_battle(false)
    else:
        _enemy_turn()

func _finish_projectile(hit: bool) -> void:
    projectile_active = false
    if is_instance_valid(projectile_label):
        projectile_label.visible = false
    if not hit:
        shot_damage_multiplier = 1.0
    if is_instance_valid(trajectory):
        trajectory.clear_points()

func _missed() -> void:
    if not projectile_active:
        return
    _spawn_source_burst(projectile_position, "51036")
    _finish_projectile(false)
    shots += 1
    status_label.text = "沒有命中，再調整角度與蓄力。"
    _enemy_turn()

func _enemy_turn() -> void:
    if battle_over or enemy_turn_active or _leaving_scene:
        return
    enemy_turn_active = true
    charge_held = false
    move_left = false
    move_right = false
    turn_label.text = "敵人行動中　｜　請稍候"
    await get_tree().create_timer(0.9).timeout
    if not is_inside_tree() or _leaving_scene or battle_over:
        enemy_turn_active = false
        return

    _play_player_animation("hit")
    var damage := 18.0 if shield_active else 32.0
    shield_active = false
    player_hp = maxf(0.0, player_hp - damage)
    stamina = minf(MAX_STAMINA, stamina + 25.0)
    _update_bars()

    if player_hp <= 0.0:
        enemy_turn_active = false
        _end_battle(false)
    else:
        _play_player_animation("idle")
        status_label.text = "敵人攻擊造成 %d 點傷害，體力恢復。" % roundi(damage)
        turn_label.text = "你的回合　｜　調整角度與蓄力"
        enemy_turn_active = false
        _update_trajectory()

func _use_heal() -> void:
    if not _can_use_item():
        return
    var healed := minf(120.0, PLAYER_MAX_HP - player_hp)
    if healed <= 0.0:
        status_label.text = "生命值已滿，不需要補血。"
        return
    player_hp += healed
    _update_bars()
    status_label.text = "使用治療藥水，恢復 %d 生命。" % roundi(healed)

func _use_power() -> void:
    if not _can_use_item():
        return
    power_item_active = true
    status_label.text = "威力強化已啟用，下一發傷害提升 25%。"

func _use_shield() -> void:
    if not _can_use_item():
        return
    shield_active = true
    status_label.text = "護盾已啟用，下次受到的傷害降低。"

func _can_use_item() -> bool:
    return not battle_over and not enemy_turn_active and not projectile_active and not _leaving_scene and player_hp > 0.0

func _leave_battle() -> void:
    if _leaving_scene:
        return
    _leaving_scene = true
    SceneRouter.change_to("res://scenes/menu/ModeSelect.tscn")

func _show_battle_result(victory: bool) -> void:
    var result := _panel(Vector2(440,250), Vector2(400,190), Color(0.025,0.045,0.08,0.94))
    result.z_index = 30
    add_child(result)
    var title := _label("冒險勝利！" if victory else "冒險失敗", 28, Color(1.0,0.88,0.58))
    title.position = Vector2(470,270)
    title.size = Vector2(340,40)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(title)
    var detail := _label("總投擲次數：%d" % shots, 17, Color(0.90,0.93,1.0))
    detail.position = Vector2(470,322)
    detail.size = Vector2(340,30)
    detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(detail)
    var back := _button("返回關卡地圖", Color(0.22,0.44,0.40), 46)
    back.position = Vector2(525,370)
    back.size = Vector2(230,48)
    back.pressed.connect(func(): SceneRouter.change_to("res://scenes/menu/ModeSelect.tscn"))
    add_child(back)

func _end_battle(victory: bool) -> void:
    if battle_over:
        return
    battle_over = true
    enemy_turn_active = false
    _play_player_animation("down" if not victory else "win")
    status_label.text = "冒險勝利！" if victory else "冒險失敗！請重新挑戰。"
    turn_label.text = "關卡完成" if victory else "挑戰失敗"
    _show_battle_result(victory)

func _play_player_animation(animation_name: StringName) -> void:
    if not is_instance_valid(player) or player.sprite_frames == null:
        return
    if player.sprite_frames.has_animation(animation_name) and player.sprite_frames.get_frame_count(animation_name) > 0:
        player.play(animation_name)

func _update_bars() -> void:
    if is_instance_valid(player_hp_bar):
        player_hp_bar.max_value = PLAYER_MAX_HP
        player_hp_bar.value = player_hp
    if is_instance_valid(enemy_hp_bar):
        enemy_hp_bar.max_value = ENEMY_MAX_HP
        enemy_hp_bar.value = enemy_hp
    if is_instance_valid(stamina_bar):
        stamina_bar.max_value = MAX_STAMINA
        stamina_bar.value = stamina

func _bar(pos: Vector2, size: Vector2, fill: Color) -> ProgressBar:
    var b:=ProgressBar.new()
    b.position=pos
    b.size=size
    b.show_percentage=false
    var bg:=StyleBoxFlat.new()
    bg.bg_color=Color(0.08,0.09,0.10,0.95)
    bg.set_corner_radius_all(8)
    var fg:=StyleBoxFlat.new()
    fg.bg_color=fill
    fg.set_corner_radius_all(8)
    b.add_theme_stylebox_override("background",bg)
    b.add_theme_stylebox_override("fill",fg)
    return b

func _panel(pos: Vector2, size: Vector2, fill: Color) -> Panel:
    var p:=Panel.new()
    p.position=pos
    p.size=size
    var s:=StyleBoxFlat.new()
    s.bg_color=fill
    s.border_color=Color(0.84,0.71,0.47,0.85)
    s.set_border_width_all(2)
    s.set_corner_radius_all(15)
    p.add_theme_stylebox_override("panel",s)
    return p

func _label(value: String, size: int, color: Color) -> Label:
    var l:=Label.new()
    l.text=value
    l.add_theme_font_size_override("font_size",size)
    l.add_theme_color_override("font_color",color)
    return l

func _button(value: String, fill: Color, height: float) -> Button:
    var b:=Button.new()
    b.text=value
    b.custom_minimum_size=Vector2(0,height)
    b.add_theme_font_size_override("font_size",16)
    b.add_theme_color_override("font_color",Color(1,0.96,0.86))
    var s:=StyleBoxFlat.new()
    s.bg_color=fill
    s.border_color=Color(0.94,0.77,0.49)
    s.set_border_width_all(2)
    s.set_corner_radius_all(13)
    b.add_theme_stylebox_override("normal",s)
    var h:=s.duplicate()
    h.bg_color=fill.lightened(0.13)
    b.add_theme_stylebox_override("hover",h)
    return b
