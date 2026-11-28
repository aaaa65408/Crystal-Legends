extends Sprite2D
class_name BattleBackground
## 只負責顯示背景與依視窗尺寸等比例縮放，不管理戰鬥邏輯。

signal background_changed(stage_id: StringName, display_name: String)

@export var stages: Array[StageData] = []
@export var default_stage_id: StringName = &"forest_waterfall"

var _current_stage_id: StringName = &""

func _ready() -> void:
    centered = true
    texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    get_viewport().size_changed.connect(_fit_to_viewport)
    var requested_id: StringName = default_stage_id
    if is_instance_valid(GameSession) and GameSession.stage_id != &"":
        requested_id = GameSession.stage_id
    if not set_stage(requested_id):
        set_stage(default_stage_id)

func set_stage(stage_id: StringName) -> bool:
    for stage in stages:
        if stage != null and stage.stage_id == stage_id and stage.background_texture != null:
            texture = stage.background_texture
            _current_stage_id = stage.stage_id
            _fit_to_viewport()
            background_changed.emit(stage.stage_id, stage.display_name)
            return true
    push_warning("BattleBackground: unknown stage id: %s" % stage_id)
    return false

func get_current_stage_id() -> StringName:
    return _current_stage_id

func _fit_to_viewport() -> void:
    if texture == null:
        return
    var viewport_size := get_viewport_rect().size
    var texture_size := texture.get_size()
    if texture_size.x <= 0.0 or texture_size.y <= 0.0:
        return
    var scale_factor: float = maxf(viewport_size.x / texture_size.x, viewport_size.y / texture_size.y)
    scale = Vector2.ONE * scale_factor
    position = viewport_size * 0.5
