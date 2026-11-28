extends RefCounted
class_name TBWeaponCatalog
## Metadata-only catalog generated from the supplied bomb.zip inventory.
## Original game assets are not bundled; map your own licensed/original assets by ID.

var groups := {
    "bullet": "Projectile / weapon visuals and animation resources",
    "blast": "Impact / explosion animation resources",
    "crater": "Terrain crater resources",
    "particle": "Particle emitter configurations",
    "skill": "Combat skill icon and reference resources",
    "buff": "Buff and status-effect icons",
    "livings": "Combat living/entity visual and animation resources",
    "animation": "Grouped combat effect animation resources",
    "emotion": "Battle emote and expression resources"
}

func get_group_names() -> Array[String]:
    var result: Array[String] = []
    for key in groups.keys():
        result.append(str(key))
    return result

func get_group_description(group_name: String) -> String:
    return str(groups.get(group_name, "Unknown group"))
