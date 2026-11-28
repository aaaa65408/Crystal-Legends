# Phase 7 — Battle Loop & Skills

This update adds a basic turn timer and selectable tactical skills on top of Phase 6.

## Added
- 30-second per-turn countdown; timeout automatically ends the current turn.
- Explicit End Turn button.
- Once-per-turn skill use:
  - 強力射擊: adds a 25% next-shot power bonus (consumed on launch).
  - 護盾: grants 24 shield points for one turn; shield absorbs incoming damage before HP.
  - 急救: restores 18 HP, capped by max HP.
- Shield and next-shot buff state stored on CharacterBase.
- Status expiry when the opponent's turn starts.
- HP UI refresh after skill and explosion damage.

## Source boundary
The provided `bomb.zip` supports analysis of bullet/blast/crater/particle asset categories. It does not include the game's skill or buff configuration. These three tactical skills are original prototype mechanics inspired by the genre, not reverse-engineered values from the source game.

## Still pending
- Real character locomotion physics, jump, fall, slope handling, knockback and terrain-aware collision.
- More weapon-specific behaviors (multi-shot, delayed explosion, bounce, freeze/burn).
- Exact turn/skill rules, item inventory, pets, progression, matchmaking and online play.
- Runtime validation in Godot 4.3+; the build environment does not contain the Godot editor/runtime.
