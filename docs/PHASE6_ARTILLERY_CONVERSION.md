# Phase 6 — Artillery Gameplay Conversion

This project converts the prior wall-separated throw battle into a shared-terrain, turn-based artillery prototype.

## Gameplay now implemented
- Removed the central indestructible wall from the battle scene.
- Shared 1280px destructible terrain height profile with collision polygon rebuild.
- Two factions spawn on opposite sides of the same terrain.
- Turn-based alternating fire through the existing TurnManager/BattleManager.
- Aim by dragging toward the intended firing direction; hold to charge, release to fire.
- Per-turn wind changes; wind acceleration is applied to projectile horizontal velocity.
- Weapon selector for bomb, dagger, shuriken, hatchet, ice crystal, fireball.
- Explosion radius damage with distance falloff.
- Crater deformation and terrain collision rebuild after impact.
- Characters are repositioned to the terrain surface after terrain deformation.
- A/D or left/right arrows move the active character along the terrain.

## Controls
- Mouse/touch drag: set direction.
- Hold: charge shot.
- Release: fire.
- A/D or arrow keys: move active character before firing.
- Weapon dropdown: choose projectile.
- Power slider: set minimum/desired shot power.

## Source-derived vs new implementation
The uploaded `bomb.zip` contains categorized `bullet`, `blast`, `crater`, and `particle` resources; Spine 3.8.95 `.skel` / `.atlas` assets and `.plist` particle configs were observed in the archive analysis. This conversion uses those categories as design references. It does not claim to decode or redistribute the original encrypted/custom asset payloads. The terrain deformation, wind, and radius damage are newly implemented game systems inspired by the genre, not verified exact formulas from the source game.

## Known limitations
- Terrain is a procedural height-profile surface, not the original game's exact terrain mesh or crater format.
- Wind is a simple horizontal acceleration model, not a reverse-engineered exact wind formula.
- Blast radius and damage falloff are tunable prototype values.
- Character movement is direct horizontal repositioning to the terrain surface; jumping, slopes physics, shields, buffs, skill inventory, multiplayer and exact turn timer are not yet implemented.
- No Godot executable is available in this build environment for editor/runtime testing. Open with Godot 4.3+ and check the debugger. The ZIP archive is integrity-tested.
