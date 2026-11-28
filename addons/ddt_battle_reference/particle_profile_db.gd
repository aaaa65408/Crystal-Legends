extends RefCounted
class_name TBParticleProfileDB

var profiles: Dictionary = {}

func load_json(path: String = "res://data/particle_profiles.json") -> bool:
    if not FileAccess.file_exists(path):
        push_error("Particle profile JSON not found: " + path)
        return false
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
    if typeof(parsed) != TYPE_DICTIONARY:
        push_error("Particle profile JSON has invalid structure.")
        return false
    profiles = parsed
    return true

func get_profile(profile_id: String) -> Dictionary:
    return profiles.get(profile_id, {})
