extends RefCounted
class_name SourceAssetCatalog
## Read-only index of resources found in the supplied bomb.zip archive.
const CATALOG_PATH := "res://data/source_asset_catalog.json"
var _catalog: Dictionary = {}

func load_catalog() -> bool:
    if not FileAccess.file_exists(CATALOG_PATH):
        push_warning("Source asset catalog is missing.")
        return false
    var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
    if file == null:
        return false
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if not parsed is Dictionary:
        push_warning("Source asset catalog JSON is invalid.")
        return false
    _catalog = parsed
    return true

func get_archive_summary() -> Dictionary:
    return {
        "archive_entries": int(_catalog.get("archive_entries", 0)),
        "distinct_ids": int(_catalog.get("distinct_numeric_resource_ids", 0)),
        "file_extensions": _catalog.get("file_extensions", {}),
        "category_file_counts": _catalog.get("category_file_counts", {})
    }

func get_resource_ids(category: String = "") -> Array[String]:
    var result: Array[String] = []
    var ids: Dictionary = _catalog.get("resource_ids", {})
    for resource_id in ids.keys():
        var categories: Dictionary = ids[resource_id].get("categories", {})
        if category.is_empty() or categories.has(category):
            result.append(str(resource_id))
    result.sort()
    return result

func get_resource_record(resource_id: String) -> Dictionary:
    var ids: Dictionary = _catalog.get("resource_ids", {})
    return ids.get(resource_id, {})

func get_crater_mask_path(resource_id: String) -> String:
    return "res://assets/source_crater_masks/%s__crater.bomb" % resource_id

func has_crater_mask(resource_id: String) -> bool:
    return FileAccess.file_exists(get_crater_mask_path(resource_id))

func load_crater_mask(resource_id: String) -> Dictionary:
    var path := get_crater_mask_path(resource_id)
    if not FileAccess.file_exists(path):
        return {"ok": false, "error": "No validated crater mask for ID " + resource_id}
    return BombCraterMaskReader.decode_file(path)
