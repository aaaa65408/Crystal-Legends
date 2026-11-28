extends Control
class_name CharacterHealthPanel
## 單一角色血量 HUD；只訂閱角色訊號，不修改角色生命值。

@onready var name_label: Label = $NameLabel
@onready var health_label: Label = $HealthLabel
@onready var health_bar: TextureProgressBar = $HealthBar

var _bound_character: CharacterBase

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func bind_character(character: CharacterBase) -> void:
    if character == null:
        return

    if _bound_character != null and is_instance_valid(_bound_character):
        if _bound_character.health_changed.is_connected(_on_health_changed):
            _bound_character.health_changed.disconnect(_on_health_changed)

    _bound_character = character
    _bound_character.health_changed.connect(_on_health_changed)
    _refresh(
        _bound_character.display_name,
        _bound_character.current_health,
        _bound_character.max_health
    )

func _on_health_changed(
    _character_id: StringName,
    _faction_id: int,
    current: float,
    maximum: float
) -> void:
    var display_name := _bound_character.display_name if is_instance_valid(_bound_character) else "角色"
    _refresh(display_name, current, maximum)

func _refresh(display_name: String, current: float, maximum: float) -> void:
    name_label.text = display_name
    health_label.text = "%d / %d" % [roundi(current), roundi(maximum)]
    health_bar.max_value = maxf(maximum, 1.0)
    health_bar.value = clampf(current, 0.0, maximum)
