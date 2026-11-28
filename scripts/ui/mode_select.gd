extends Control
## 模式大廳：參考原作「地圖路線＋關卡節點＋右側任務面板」的資訊層級，採原創素材與文字。

const SETUP_SCENE := "res://scenes/menu/MainMenu.tscn"
const BG := "res://assets/backgrounds/01_森林瀑布.png"
const STAGES := [
    {"id": &"forest_waterfall", "name": "森林瀑布", "chapter": "第一章・翠綠溪谷", "desc": "沿著溪谷前進，熟悉角度、風向與地形破壞。", "reward": "金幣 ×100　經驗 ×100"},
    {"id": &"desert_ruins", "name": "沙漠遺跡", "chapter": "第二章・失落沙海", "desc": "穿越古代遺跡，利用拋物線跨越高低地形。", "reward": "金幣 ×150　經驗 ×160"},
    {"id": &"ice_kingdom", "name": "冰雪王國", "chapter": "第三章・霜雪邊境", "desc": "在冰雪地形中調整射擊策略。", "reward": "金幣 ×200　經驗 ×220"},
    {"id": &"lava_volcano", "name": "熔岩火山", "chapter": "第四章・熾熱核心", "desc": "挑戰高難度地形與強力爆炸武器。", "reward": "金幣 ×250　經驗 ×300"}
]
var selected_stage := 0
var selected_mode := "冒險闖關"
var detail_dialog: AcceptDialog

func _ready() -> void:
    _build()

func _build() -> void:
    var bg := TextureRect.new()
    bg.texture = load(BG)
    bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var shade := ColorRect.new()
    shade.color = Color(0.025, 0.055, 0.045, 0.35)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(shade)

    var header := PanelContainer.new()
    header.anchor_right = 1.0
    header.offset_left = 24
    header.offset_top = 18
    header.offset_right = -24
    header.offset_bottom = 82
    header.add_theme_stylebox_override("panel", _panel(Color(0.10,0.15,0.12,0.88), Color(0.87,0.70,0.43), 16))
    add_child(header)
    var hr := HBoxContainer.new()
    hr.add_theme_constant_override("separation", 18)
    header.add_child(hr)
    var back := _button("‹ 返回大廳", Color(0.28,0.30,0.22), 42)
    back.pressed.connect(func(): SceneRouter.change_to("res://scenes/menu/GameHub.tscn"))
    hr.add_child(back)
    var title := _label("冒險模式", 28, Color(1.0,0.88,0.62))
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    hr.add_child(title)
    var mode_badge := _label("ADVENTURE SELECT", 13, Color(0.78,0.91,0.78))
    mode_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    hr.add_child(mode_badge)

    var left := PanelContainer.new()
    left.anchor_left = 0.035
    left.anchor_top = 0.16
    left.anchor_right = 0.68
    left.anchor_bottom = 0.88
    left.add_theme_stylebox_override("panel", _panel(Color(0.07,0.12,0.10,0.74), Color(0.82,0.69,0.46), 20))
    add_child(left)
    var map_col := VBoxContainer.new()
    map_col.add_theme_constant_override("separation", 12)
    left.add_child(map_col)
    var map_title := _label("探索旅程", 22, Color(1.0,0.91,0.70))
    map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    map_col.add_child(map_title)
    var map_hint := _label("選擇一個關卡，查看劇情與通關獎勵", 13, Color(0.83,0.88,0.80))
    map_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    map_col.add_child(map_hint)

    var path_row := HBoxContainer.new()
    path_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
    path_row.alignment = BoxContainer.ALIGNMENT_CENTER
    path_row.add_theme_constant_override("separation", 10)
    map_col.add_child(path_row)
    for i in range(STAGES.size()):
        var card := _stage_card(i)
        card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        card.size_flags_vertical = Control.SIZE_EXPAND_FILL
        path_row.add_child(card)

    var right := PanelContainer.new()
    right.anchor_left = 0.705
    right.anchor_top = 0.16
    right.anchor_right = 0.965
    right.anchor_bottom = 0.88
    right.add_theme_stylebox_override("panel", _panel(Color(0.95,0.88,0.70,0.96), Color(0.72,0.48,0.25), 18))
    add_child(right)
    var detail := VBoxContainer.new()
    detail.add_theme_constant_override("separation", 12)
    detail.add_theme_constant_override("margin_left", 18)
    detail.add_theme_constant_override("margin_right", 18)
    detail.add_theme_constant_override("margin_top", 16)
    detail.add_theme_constant_override("margin_bottom", 16)
    right.add_child(detail)
    var ribbon := _label("◆　關卡情報　◆", 20, Color(0.48,0.28,0.15))
    ribbon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail.add_child(ribbon)
    var stage_name := _label("森林瀑布", 25, Color(0.54,0.29,0.13))
    stage_name.name = "StageName"
    stage_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail.add_child(stage_name)
    var chapter := _label("第一章・翠綠溪谷", 14, Color(0.68,0.43,0.23))
    chapter.name = "Chapter"
    chapter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail.add_child(chapter)
    var sep := HSeparator.new()
    detail.add_child(sep)
    var story := _label("沿著溪谷前進，熟悉角度、風向與地形破壞。", 16, Color(0.34,0.29,0.23))
    story.name = "Story"
    story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    story.custom_minimum_size.y = 110
    detail.add_child(story)
    var reward_title := _label("◆　通關獎勵預覽　◆", 16, Color(0.57,0.35,0.19))
    reward_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail.add_child(reward_title)
    var reward := _label("金幣 ×100　經驗 ×100", 16, Color(0.62,0.36,0.13))
    reward.name = "Reward"
    reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail.add_child(reward)
    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    detail.add_child(spacer)
    var start := _button("挑戰關卡　➜", Color(0.83,0.29,0.12), 58)
    start.add_theme_font_size_override("font_size", 22)
    start.pressed.connect(_start_stage)
    detail.add_child(start)
    var prepare := _button("備戰／角色配置", Color(0.17,0.53,0.48), 48)
    prepare.pressed.connect(_open_setup)
    detail.add_child(prepare)

    var bottom := _label("單人冒險主線　　章節地圖　　敵人挑戰　　戰利品收集", 13, Color(1,0.95,0.82))
    bottom.anchor_left = 0.0
    bottom.anchor_top = 1.0
    bottom.anchor_right = 1.0
    bottom.anchor_bottom = 1.0
    bottom.offset_left = 20
    bottom.offset_top = -30
    bottom.offset_right = -20
    bottom.offset_bottom = -8
    bottom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(bottom)

    detail_dialog = AcceptDialog.new()
    add_child(detail_dialog)
    _update_detail()

func _stage_card(index: int) -> PanelContainer:
    var data: Dictionary = STAGES[index]
    var panel := PanelContainer.new()
    panel.add_theme_stylebox_override("panel", _panel(Color(0.14,0.22,0.16,0.92), Color(0.72,0.66,0.43), 14))
    var col := VBoxContainer.new()
    col.alignment = BoxContainer.ALIGNMENT_CENTER
    col.add_theme_constant_override("separation", 12)
    panel.add_child(col)
    var number := _label("STAGE %02d" % (index + 1), 12, Color(0.84,0.85,0.68))
    number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(number)
    var marker := Button.new()
    marker.text = ["🌿","🏜","❄","🔥"][index]
    marker.custom_minimum_size = Vector2(0, 76)
    marker.add_theme_font_size_override("font_size", 34)
    marker.add_theme_stylebox_override("normal", _panel(Color(0.25,0.34,0.22), Color(0.94,0.78,0.44), 40))
    marker.pressed.connect(func(): _select_stage(index))
    col.add_child(marker)
    var name_label := _label(str(data.name), 17, Color(1.0,0.91,0.69))
    name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(name_label)
    var choose := _button("查看關卡", Color(0.43,0.37,0.23), 38)
    choose.pressed.connect(func(): _select_stage(index))
    col.add_child(choose)
    return panel

func _select_stage(index: int) -> void:
    selected_stage = clampi(index, 0, STAGES.size()-1)
    _update_detail()

func _update_detail() -> void:
    var data: Dictionary = STAGES[selected_stage]
    var name_label := find_child("StageName", true, false) as Label
    var chapter := find_child("Chapter", true, false) as Label
    var story := find_child("Story", true, false) as Label
    var reward := find_child("Reward", true, false) as Label
    if name_label: name_label.text = str(data.name)
    if chapter: chapter.text = str(data.chapter)
    if story: story.text = str(data.desc)
    if reward: reward.text = str(data.reward)

func _start_stage() -> void:
    GameSession.stage_id = STAGES[selected_stage].id
    _open_setup()

func _open_setup() -> void:
    GameSession.stage_id = STAGES[selected_stage].id
    SceneRouter.change_to(SETUP_SCENE)

func _label(value: String, size: int, color: Color) -> Label:
    var l := Label.new()
    l.text = value
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    return l

func _button(value: String, fill: Color, height: float) -> Button:
    var b := Button.new()
    b.text = value
    b.custom_minimum_size = Vector2(0,height)
    b.add_theme_font_size_override("font_size", 16)
    b.add_theme_color_override("font_color", Color(1,0.95,0.83))
    b.add_theme_stylebox_override("normal", _panel(fill, Color(0.94,0.76,0.45), 12))
    b.add_theme_stylebox_override("hover", _panel(fill.lightened(0.15), Color(1,0.9,0.62), 12))
    return b

func _panel(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = fill
    s.border_color = border
    s.set_border_width_all(2)
    s.set_corner_radius_all(radius)
    s.content_margin_left = 12
    s.content_margin_right = 12
    s.content_margin_top = 8
    s.content_margin_bottom = 8
    return s
