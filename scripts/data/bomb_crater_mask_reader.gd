extends RefCounted
class_name BombCraterMaskReader
## Reader for the simple .bomb mask variant confirmed by exact file-length checks.
## Layout: u32 LE width, u32 LE height, then ceil(width/8) bytes per row.
## Bit order is currently assumed MSB-first and must be visually validated.

static func decode_bytes(data: PackedByteArray) -> Dictionary:
    if data.size() < 8:
        return {"ok": false, "error": "File is shorter than the 8-byte header."}
    var width: int = int(data.decode_u32(0))
    var height: int = int(data.decode_u32(4))
    if width <= 0 or height <= 0 or width > 4096 or height > 4096:
        return {"ok": false, "error": "Invalid dimensions."}
    var row_bytes: int = int(ceil(float(width) / 8.0))
    var expected_size: int = 8 + row_bytes * height
    if data.size() != expected_size:
        return {
            "ok": false,
            "error": "Unsupported .bomb variant or extra payload.",
            "width": width,
            "height": height,
            "expected_size": expected_size,
            "actual_size": data.size()
        }
    var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
    for y in range(height):
        var row_offset: int = 8 + y * row_bytes
        for x in range(width):
            var packed: int = int(data[row_offset + int(x / 8)])
            var mask: int = 1 << (7 - (x % 8))
            var filled: bool = (packed & mask) != 0
            var alpha: float = 1.0 if filled else 0.0
            image.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
    return {
        "ok": true,
        "width": width,
        "height": height,
        "image": image,
        "bit_order": "MSB-first (provisional)"
    }

static func decode_file(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {"ok": false, "error": "File not found: " + path}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {"ok": false, "error": "Unable to open file."}
    return decode_bytes(file.get_buffer(file.get_length()))
