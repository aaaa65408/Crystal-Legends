extends Node
## 唯一負責場景切換的服務。

signal scene_change_started(target_path: String)
signal scene_change_failed(target_path: String, reason: String)

var _is_changing: bool = false

func change_to(target_path: String) -> void:
    if _is_changing:
        return
    if not ResourceLoader.exists(target_path):
        scene_change_failed.emit(target_path, "Scene resource does not exist.")
        return

    _is_changing = true
    scene_change_started.emit(target_path)
    var error := get_tree().change_scene_to_file(target_path)
    if error != OK:
        _is_changing = false
        scene_change_failed.emit(target_path, "Godot error code: %s" % error)
        return
    _is_changing = false
