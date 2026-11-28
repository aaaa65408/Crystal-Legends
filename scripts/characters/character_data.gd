extends Resource
class_name CharacterData
## 單一角色的靜態設定；不保存戰鬥中的即時血量。

@export var character_id: StringName = &"unknown"
@export var display_name: String = "Character"
@export_range(1.0, 1000.0, 1.0) var max_health: float = 100.0
@export var body_color: Color = Color(0.45, 0.55, 0.8, 1.0)
@export var accent_color: Color = Color(0.95, 0.75, 0.35, 1.0)
@export var hair_color: Color = Color(0.25, 0.2, 0.35, 1.0)
@export var sprite_texture: Texture2D
@export var portrait_texture: Texture2D
