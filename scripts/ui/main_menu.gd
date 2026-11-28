extends Control
## 單人冒險戰前整備：選擇主角與關卡，不再要求配置第二名玩家。

const CHARACTER_IDS: Array[StringName] = [&"lia", &"mia", &"eve"]
const CHARACTER_NAMES: Array[String] = ["莉亞", "米雅", "艾芙"]
const PORTRAITS := {
    &"lia": "res://assets/characters/lia/portrait.png",
    &"mia": "res://assets/characters/mia/portrait.png",
    &"eve": "res://assets/characters/eve/portrait.png"
}
const STAGES := [
    {"id": &"forest_waterfall", "name": "森林瀑布", "path": "res://assets/backgrounds/01_森林瀑布.png"},
    {"id": &"desert_ruins", "name": "沙漠遺跡", "path": "res://assets/backgrounds/02_沙漠遺跡.png"},
    {"id": &"ice_kingdom", "name": "冰雪王國", "path": "res://assets/backgrounds/03_冰雪王國.png"},
    {"id": &"lava_volcano", "name": "熔岩火山", "path": "res://assets/backgrounds/04_熔岩火山.png"}
]
var selected_character := 0
var selected_stage := 0
var portrait: TextureRect
var stage_preview: TextureRect
var character_name_label: Label
var stage_name_label: Label

func _ready() -> void:
    _build()

func _build() -> void:
    var bg := TextureRect.new()
    bg.texture = load("res://assets/backgrounds/03_冰雪王國.png")
    bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var shade := ColorRect.new()
    shade.color = Color(0.025,0.04,0.10,0.40)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(shade)

    var header := _panel("本機雙人・戰前整備", 24, 18, 1232, 76, Color(0.05,0.08,0.14,0.88))
    add_child(header)
    var back := _button("‹ 返回關卡", Color(0.26,0.34,0.43), 42)
    back.position = Vector2(40,32)
    back.size = Vector2(190,44)
    back.pressed.connect(func(): SceneRouter.change_to("res://scenes/menu/ModeSelect.tscn"))
    add_child(back)

    var title := _label("選擇左方出戰角色", 29, Color(1,0.89,0.65))
    title.position = Vector2(0,112)
    title.size = Vector2(1280,44)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(title)

    var left_panel := _panel("", 54, 178, 530, 440, Color(0.06,0.09,0.15,0.88))
    add_child(left_panel)
    portrait = TextureRect.new()
    portrait.position = Vector2(95,194)
    portrait.size = Vector2(280,365)
    portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    add_child(portrait)
    character_name_label = _label("莉亞", 30, Color(1,0.88,0.65))
    character_name_label.position = Vector2(80,565)
    character_name_label.size = Vector2(320,42)
    character_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(character_name_label)

    var character_buttons := HBoxContainer.new()
    character_buttons.position = Vector2(76,625)
    character_buttons.size = Vector2(490,54)
    character_buttons.add_theme_constant_override("separation", 10)
    add_child(character_buttons)
    for i in range(CHARACTER_NAMES.size()):
        var b := _button(CHARACTER_NAMES[i], [Color(0.37,0.22,0.55),Color(0.64,0.25,0.39),Color(0.34,0.22,0.56)][i], 48)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.pressed.connect(func(): _select_character(i))
        character_buttons.add_child(b)

    var right_panel := _panel("", 625, 178, 600, 440, Color(0.95,0.89,0.74,0.96))
    add_child(right_panel)
    stage_preview = TextureRect.new()
    stage_preview.position = Vector2(650,205)
    stage_preview.size = Vector2(550,270)
    stage_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    stage_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    add_child(stage_preview)
    stage_name_label = _label("森林瀑布", 24, Color(0.46,0.28,0.15))
    stage_name_label.position = Vector2(650,490)
    stage_name_label.size = Vector2(550,38)
    stage_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(stage_name_label)
    var stage_row := HBoxContainer.new()
    stage_row.position = Vector2(650,540)
    stage_row.size = Vector2(550,48)
    stage_row.add_theme_constant_override("separation", 8)
    add_child(stage_row)
    for i in range(STAGES.size()):
        var b := _button(str(STAGES[i].name), Color(0.42,0.39,0.27), 42)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.add_theme_font_size_override("font_size",13)
        b.pressed.connect(func(): _select_stage(i))
        stage_row.add_child(b)

    var start := _button("開始雙人對戰　➜", Color(0.86,0.29,0.10), 62)
    start.position = Vector2(790,625)
    start.size = Vector2(260,58)
    start.add_theme_font_size_override("font_size",23)
    start.pressed.connect(_start_adventure)
    add_child(start)
    _select_character(0)
    var initial_stage := 0
    for i in range(STAGES.size()):
        if STAGES[i].id == GameSession.stage_id:
            initial_stage = i
            break
    _select_stage(initial_stage)

func _select_character(index: int) -> void:
    selected_character = clampi(index,0,CHARACTER_IDS.size()-1)
    portrait.texture = load(PORTRAITS[CHARACTER_IDS[selected_character]])
    character_name_label.text = CHARACTER_NAMES[selected_character]

func _select_stage(index: int) -> void:
    selected_stage = clampi(index,0,STAGES.size()-1)
    stage_preview.texture = load(STAGES[selected_stage].path)
    stage_name_label.text = str(STAGES[selected_stage].name)

func _start_adventure() -> void:
    var left_id: StringName = CHARACTER_IDS[selected_character]
    var right_id: StringName = &"eve" if left_id == &"lia" else &"lia"
    GameSession.configure_match(GameSession.MatchMode.LOCAL, left_id, right_id, STAGES[selected_stage].id)
    SceneRouter.change_to("res://scenes/battle/BattleScene.tscn")

func _panel(_unused: String, x: float, y: float, w: float, h: float, fill: Color) -> Panel:
    var p := Panel.new()
    p.position=Vector2(x,y)
    p.size=Vector2(w,h)
    var s:=StyleBoxFlat.new()
    s.bg_color=fill
    s.border_color=Color(0.86,0.70,0.43)
    s.set_border_width_all(2)
    s.set_corner_radius_all(18)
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
    b.add_theme_color_override("font_color",Color(1,0.95,0.83))
    var s:=StyleBoxFlat.new()
    s.bg_color=fill
    s.border_color=Color(0.95,0.77,0.48)
    s.set_border_width_all(2)
    s.set_corner_radius_all(12)
    b.add_theme_stylebox_override("normal",s)
    var h:=s.duplicate()
    h.bg_color=fill.lightened(0.15)
    b.add_theme_stylebox_override("hover",h)
    return b
