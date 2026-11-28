# Phase 12 — Crater Binary Research & Mask Reader

## Direct source inspection
The original `bomb.zip` was reopened and 462 files ending in `crater.bomb` were examined.

A repeatable binary layout was found in 396 of those files:
- bytes 0–3: little-endian uint32 width
- bytes 4–7: little-endian uint32 height
- remaining bytes: row-packed bitmap data
- row stride: ceil(width / 8)
- exact file length: 8 + ceil(width / 8) * height

Examples:
- `5001/crater.bomb`: 131 × 83, 1,419 bytes
- `51027/crater.bomb`: 294 × 294, 10,886 bytes
- `510491/crater.bomb`: 130 × 130, 2,218 bytes

66 files do not match this simple length rule and are not fed to the new decoder. They may be extended or alternate variants.

## Important uncertainty
The header/dimensions and row stride are strongly supported by exact file-size matches. The bit order (MSB-first) is a provisional hypothesis and still needs visual comparison against the corresponding crater image. The decoded mask should therefore be treated as a technical preview, not confirmed original terrain semantics.

## Integrated into the Godot project
- Added `scripts/data/bomb_crater_mask_reader.gd`.
- Added 396 structurally matching `.bomb` files to `assets/source_crater_masks/`.
- Extended `SourceAssetCatalog` with `get_crater_mask_path()`, `has_crater_mask()` and `load_crater_mask()`.
- Added dimension/layout metadata to `data/source_asset_catalog.json`.

## How to use
```gdscript
var result := SourceAssetCatalog.new()
result.load_catalog()
var mask_data: Dictionary = result.load_crater_mask("5001")
if mask_data.get("ok", false):
    var crater_image: Image = mask_data["image"]
    var crater_texture := ImageTexture.create_from_image(crater_image)
```

The reader refuses unsupported sizes rather than guessing. Before using the mask for live terrain destruction, compare decoded alpha orientation and filled/empty polarity with the matching crater PNG after its custom texture format is decoded.

## What this does not yet do
- It does not replace the live procedural terrain crater system automatically.
- It does not decode the custom `.png`, `.atlas`, or `.skel` formats.
- It does not identify exact gameplay meaning of numeric IDs.
- It does not claim the 66 unmatched masks are corrupt; they are simply unsupported by this first layout.
