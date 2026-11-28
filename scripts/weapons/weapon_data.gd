extends Resource
class_name WeaponData
## 武器靜態設定；不包含執行期節點或回合狀態。

@export var weapon_id: StringName = &"weapon"
@export var display_name: String = "Weapon"
@export var damage: float = 10.0
@export var launch_speed: float = 700.0
@export var gravity_scale: float = 1.0
@export var rotation_speed: float = 9.0
@export var wall_response: ProjectileBase.WallResponse = ProjectileBase.WallResponse.STOP

@export_range(0, 3, 1) var terrain_bounces: int = 0
@export_range(0.0, 1.0, 0.05) var bounce_damping: float = 0.72
@export_range(0.0, 2.0, 0.05) var impact_fuse: float = 0.0
