extends Node
## 主城玩家狀態：貨幣、通知、任務與設定集中管理。

signal currency_changed
signal stamina_changed(current: int, maximum: int)
signal notification_changed(module_id: String, visible: bool)
signal task_count_changed(count: int)
signal setting_changed(key: String, value)

var gold: int = 0
var diamonds: int = 0
var premium_gems: int = 0

## 體力：stamina 為目前剩餘值（分子），max_stamina 為上限（分母）。
var stamina: int = 200
var max_stamina: int = 200

var pending_task_count: int = 0
var _new_content: Dictionary = {}

var _settings_config := ConfigFile.new()
const SETTINGS_SAVE_PATH := "user://town_settings.cfg"

var settings := {
	"music_enabled": true,
	"music_volume": 100.0,
	"sfx_enabled": true,
	"sfx_volume": 100.0,
	"voice_enabled": true,
	"voice_volume": 100.0,
	"run_speed": 3,
	"language": "繁體中文",
	"fps_limit": "60 FPS",
	"vibration": true,
	"screen_shake": true,
	"show_damage": true,
	"fx_weapon": true,
	"fx_bond": false,
	"league_card": true,
	"high_fps_battle": true,
	"compass_mode": 1,
	"guide": true,
	"auto_power_gauge": true,
	"reject_friend_add": false,
	"reject_stranger_message": false,
	"reject_stranger_invite": false,
	"friend_online_notice": false,
	"mute_vip_online": false,
	"bag_red_dot": true,
	"reject_stranger_mail": true,
	"codex_expire_notice": false,
	"title_expire_notice": false
}

func _ready() -> void:
	_load_settings()
	for key in settings.keys():
		_apply_audio_setting(str(key), settings[key])

func _load_settings() -> void:
	var error := _settings_config.load(SETTINGS_SAVE_PATH)
	if error != OK:
		return
	for key in settings.keys():
		settings[key] = _settings_config.get_value("settings", str(key), settings[key])

func _save_settings() -> void:
	for key in settings.keys():
		_settings_config.set_value("settings", str(key), settings[key])
	_settings_config.save(SETTINGS_SAVE_PATH)

func set_currency(new_gold: int, new_diamonds: int, new_premium_gems: int) -> void:
	gold = maxi(0, new_gold)
	diamonds = maxi(0, new_diamonds)
	premium_gems = maxi(0, new_premium_gems)
	currency_changed.emit()

func set_stamina(current: int, maximum: int = -1) -> void:
	if maximum >= 0:
		max_stamina = maxi(1, maximum)
	stamina = clampi(current, 0, max_stamina)
	stamina_changed.emit(stamina, max_stamina)

## 扣除體力；不足時不扣並回傳 false。
func spend_stamina(amount: int) -> bool:
	var cost := maxi(0, amount)
	if stamina < cost:
		return false
	set_stamina(stamina - cost)
	return true

func restore_stamina(amount: int) -> void:
	set_stamina(stamina + maxi(0, amount))

func set_pending_task_count(count: int) -> void:
	pending_task_count = maxi(0, count)
	task_count_changed.emit(pending_task_count)

func add_pending_task(amount: int = 1) -> void:
	set_pending_task_count(pending_task_count + maxi(0, amount))

func complete_pending_task(amount: int = 1) -> void:
	set_pending_task_count(pending_task_count - maxi(0, amount))

func has_pending_tasks() -> bool:
	return pending_task_count > 0

func mark_new_content(module_id: String) -> void:
	_new_content[module_id] = true
	notification_changed.emit(module_id, true)

func acknowledge_module(module_id: String) -> void:
	if bool(_new_content.get(module_id, false)):
		_new_content[module_id] = false
		notification_changed.emit(module_id, false)

func has_new_content(module_id: String) -> bool:
	return bool(_new_content.get(module_id, false))

func set_setting(key: String, value) -> void:
	settings[key] = value
	_save_settings()
	setting_changed.emit(key, value)
	_apply_audio_setting(key, value)

func get_setting(key: String, fallback = null):
	return settings.get(key, fallback)

func _apply_audio_setting(key: String, value) -> void:
	var bus_name := ""
	if key.begins_with("music_"):
		bus_name = "Music"
	elif key.begins_with("sfx_"):
		bus_name = "SFX"
	elif key.begins_with("voice_"):
		bus_name = "Voice"
	if bus_name.is_empty():
		return
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	if key.ends_with("_enabled"):
		AudioServer.set_bus_mute(bus_index, not bool(value))
	elif key.ends_with("_volume"):
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(clampf(float(value) / 100.0, 0.0, 1.0)))
