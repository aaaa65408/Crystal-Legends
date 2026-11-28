extends Node
## 音效服務預留；之後由事件呼叫，不讓戰鬥邏輯直接管理 AudioStreamPlayer。

func play_ui_sound(_sound_id: StringName) -> void:
    pass

func play_game_sound(_sound_id: StringName) -> void:
    pass
