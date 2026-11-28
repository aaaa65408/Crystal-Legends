# Phase 8 — Character Physics, Jump, Knockback & Particle Profile Runtime

## Added in this phase
- CharacterBase now uses CharacterBody2D physics with gravity and move_and_slide().
- Active player movement uses A/D or left/right; jump uses Space/Enter (ui_accept), W or Up.
- Characters remain governed by the terrain collision rather than being teleported to the sampled surface every frame.
- Explosion damage applies distance-scaled knockback; characters can be pushed into craters or off balance.
- Removed the old post-explosion snap-to-surface behavior so terrain deformation can affect character position naturally.
- Reads the converted particle profile database and spawns a CPUParticles2D burst using parameters from profile 500231.

## Exact source-derived information from bomb.zip
- The ZIP contains 249 XML plist particle configuration files under `bomb/particle/`.
- Example `500231.plist` includes `angle=360`, `duration=-1`, `startParticleSize=55`, `maxParticles=10`, `particleLifespan=0.15`, `speed=0`, `startColorAlpha=0.541176`, and texture filename `500231.png`.
- The JSON database in `data/particle_profiles.json` preserves the parsed numeric fields and texture filename.
- The original texture payload is not used by the generic Godot particle burst; the emitter uses a generated color particle because the original packaged texture is custom-encoded.

## Inferred / newly implemented behavior (not claimed as exact reverse engineering)
- Character walking, jumping, gravity and explosion knockback are new Godot gameplay code inspired by artillery games.
- Particle profile values are mapped approximately to CPUParticles2D properties. This is not an exact Cocos2d particle renderer.
- Exact original game physics, terrain algorithm, damage, weapon balance, skills and turn rules remain unknown from the supplied bomb.zip.

## Controls
- A / D or Left / Right: move active character.
- Space / Enter / W / Up: jump.
- Mouse or touch drag and release: aim, charge and fire.
- Weapon selector: select one of the six prototype weapons.
- Skills: Power, Shield, Heal; once per turn.

## Verification
- ZIP CRC integrity is tested.
- No Godot executable/editor is available in this environment, so a Godot parser/runtime launch test could not be run. Please import into Godot 4 and report any parser or runtime errors.
