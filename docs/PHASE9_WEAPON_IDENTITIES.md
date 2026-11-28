# Phase 9 — Weapon Identity & Status Effects

## Added
- Six weapon impact profiles:
  - Bomb: broad blast radius.
  - Dagger: small radius and concentrated damage.
  - Shuriken: balanced medium-radius hit.
  - Hatchet: increased knockback.
  - Ice crystal: applies a one-turn freeze when close enough to the blast center.
  - Fireball: applies burn damage over the target's next two turns.
- CharacterBase supports freeze turns and burn damage/turn counters.
- Turn-start processing applies burn and skips a frozen character's turn.
- Existing blast damage falloff and terrain crater deformation remain active.

## Important source boundary
The uploaded bomb.zip supports the existence of projectile (`bullet`), blast, crater and particle resource categories. The exact gameplay rules, status durations, damage multipliers and radii below are not present in the inspected bomb.zip files. These values are prototype design decisions inspired by artillery game conventions, not reverse-engineered original-game formulas.

## Verification
- Project ZIP CRC integrity tested.
- Static review performed on changed scripts.
- Godot executable/editor is unavailable in this environment, so this build has not been launched in Godot. Parser and gameplay validation remain necessary.
