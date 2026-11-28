extends Node
## 跨場景保存的對局設定；不負責即時戰鬥流程。

enum MatchMode { LOCAL, AI, ONLINE }

var match_mode: MatchMode = MatchMode.LOCAL
var left_character_id: StringName = &"lia"
var right_character_id: StringName = &"eve"
var stage_id: StringName = &"forest_waterfall"

func configure_match(mode: MatchMode, left_id: StringName, right_id: StringName, selected_stage_id: StringName = &"forest_waterfall") -> void:
    match_mode = mode
    left_character_id = left_id
    right_character_id = right_id
    stage_id = selected_stage_id

var player_character_id: StringName = &"lia"
var adventure_stage_id: StringName = &"forest_waterfall"

func configure_adventure(character_id: StringName, selected_stage_id: StringName) -> void:
    player_character_id = character_id
    adventure_stage_id = selected_stage_id
    stage_id = selected_stage_id
