extends Node
class_name CharacterManager
## 角色生成與生命週期管理；不控制回合或投擲。

signal character_spawned(character: CharacterBase)
signal character_spawn_failed(character_id: StringName, reason: String)
signal character_removed(faction_id: int)

@export var character_scenes: Array[PackedScene] = []

var _characters_by_faction: Dictionary = {}

func spawn_character(character_id: StringName, faction_id: int, spawn_position: Vector2, container: Node2D) -> CharacterBase:
    if faction_id not in [1, 2]:
        character_spawn_failed.emit(character_id, "Faction must be 1 or 2.")
        return null
    if not is_instance_valid(container):
        character_spawn_failed.emit(character_id, "Character container is invalid.")
        return null

    var existing: CharacterBase = get_character(faction_id)
    if existing != null:
        existing.queue_free()
        _characters_by_faction.erase(faction_id)

    for packed_scene in character_scenes:
        if packed_scene == null:
            continue
        var candidate := packed_scene.instantiate() as CharacterBase
        if candidate == null:
            continue
        if candidate.character_data == null or candidate.character_data.character_id != character_id:
            candidate.free()
            continue

        candidate.configure_faction(faction_id)
        container.add_child(candidate)
        candidate.global_position = spawn_position
        candidate.character_died.connect(_on_character_died)
        _characters_by_faction[faction_id] = candidate
        character_spawned.emit(candidate)
        return candidate

    character_spawn_failed.emit(character_id, "No registered character scene matches this id.")
    return null

func get_character(faction_id: int) -> CharacterBase:
    var value: Variant = _characters_by_faction.get(faction_id)
    if value is CharacterBase and is_instance_valid(value):
        return value
    return null

func get_all_characters() -> Array[CharacterBase]:
    var result: Array[CharacterBase] = []
    for value in _characters_by_faction.values():
        if value is CharacterBase and is_instance_valid(value):
            result.append(value)
    return result

func clear_characters() -> void:
    for faction_id in _characters_by_faction.keys():
        var character: CharacterBase = _characters_by_faction[faction_id]
        if is_instance_valid(character):
            character.queue_free()
        character_removed.emit(int(faction_id))
    _characters_by_faction.clear()

func _on_character_died(_character_id: StringName, faction_id: int) -> void:
    character_removed.emit(faction_id)
