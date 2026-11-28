# Phase 10 — Impact Behaviors & Weapon Handling

## Added
- WeaponData now stores terrain bounce count, bounce damping, and impact fuse.
- Bomb: on terrain contact, stops and waits 0.35 seconds before exploding.
- Shuriken: one terrain bounce with 0.78 velocity retention.
- Hatchet: one terrain bounce with 0.62 velocity retention.
- Ice and fire impacts use different blast flash colors.
- Existing weapon damage/status profiles remain in place.

## Source inspection
The supplied `bomb.zip` contains extensive projectile resources under `bomb/bullet/` (7,188 archive entries including folders) and blast resources under `bomb/blast/` (1,150 entries including folders). Example bullet IDs include `50011` and `50023`, with paired `.atlas`, `.png`, and `.skel` files such as `bomb.atlas`, `bomb.png`, and `bomb1.skel`. This confirms the source organizes projectile visuals and animation as per-ID Spine resource sets.

The inspected asset archive does not by itself reveal exact collision rules, fuse durations, bounce counts, or weapon balance. The bomb fuse and ricochet values in this phase are prototype choices, not claims about the original game's exact behavior.

## Still pending
- Decode and render original Spine skeleton/atlas assets in Godot.
- Read original game data/config files to map IDs to weapon names and animation timelines.
- Multi-projectile volleys and split shots.
- Skill/item/pet and progression systems.
- Runtime validation in Godot 4.3+; no Godot executable is available in this environment.
