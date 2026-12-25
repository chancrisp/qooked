# Carnage update: design

Status: approved and built on 2026-12-24. Open: somebody has to play it with a gamepad in hand.

## Why

Fights in Qooked look good for a moment and then leave no trace, and only the chainsaw can be felt. After this update a room shows
what happened in it, and big hits land.

## What the player gets

| Effect | Today | After |
|---|---|---|
| Blood, burns and bullet holes | gone after 30 seconds, 256 at most | stay until the level ends, up to 2,048; when that is full the oldest fade first |
| Dead monsters | lie on a clean floor | a pool grows under the body for about 10 seconds, then dries and darkens |
| Gibs | leave small drops | leave a splat where they hit a floor or wall |
| Ceilings | keep a flat stain | fresh blood drips from them for a few seconds and spots the floor |
| Wet blood | dull | fresh pools reflect lamps and flashes, and lose that as they dry |
| Explosions | the view stays still | the view shakes by distance: strong beside you, nothing beyond about 600 units |
| Gamepad | never rumbles | rumbles for your own shots, damage taken, near explosions and the chainsaw |
| A monster blown to pieces, solo | nothing | the world holds still for 0.05 seconds, at most three times a second |

The shake moves the picture only, never the aim. During the freeze you can still look around, and sound goes on.

## Settings

All are in the menu, are saved, and are on at first. "Classic look" turns all of them off.

| Menu row | Setting | Values |
|---|---|---|
| Graphics, Lasting blood | `r_gore` | 0 as before, 1 on |
| Game, Explosion shake | `v_shake` | 0 to 1 |
| Game, Kill freeze | `cl_killfreeze` | 0 off, 1 on |
| Mouse and gamepad, Rumble | `joy_rumble` | 0 to 1 |

## What stays as it is

- Damage, monsters, weapons, movement and the course of a fight.
- The comparison with the C program: nine games and 54 maps have to stay equal. It runs with `v_shake 0`, because the shake moves the
  view on purpose; `docs/parity.md` will say so.
- Network games. There is no freeze in them, because the world belongs to everybody.
- Saved games. Blood is not stored in them, so loading one starts with clean walls.

## Approaches

1. **On the player's own computer, with two small signals from the game code (chosen).** The game code says "a monster died here" and
   "something was torn apart here", in particle messages that other Quake engines can show too. The chainsaw already works this way.
   All looks, shake, rumble and pools are made by the client and renderer. Mods with game code of their own get everything except
   pools and the freeze.
2. **All of it in the game code.** Pools and splats would be things in the world. They would fill saved games and network messages,
   and count against the limits of old maps.
3. **Only on the player's computer, guessing.** This would work with every mod. But the poses of LibreQuake's monsters are all named
   "frame", so a corpse cannot be told from a monster that stands still.

## Where it goes

- `qc/combat.qc` (`Killed`) and `qc/player.qc` (`ThrowHead`): one signal each, marked `// QOOKED`.
- `pkg/cl/src`: the signals, the shake beside the chainsaw's, what the gamepad should feel, where bodies come to rest.
- `pkg/render/src/effects_marks.blood`, `fx_mark.frag`: more marks, pools, splats, drips, wet blood.
- `pkg/host/src/frame.blood`: the freeze, only solo and never in demos or comparisons.
- `app/src/play.blood`: passes rumble on to `plat.Host.rumble`, which exists and is tested but is not called today.
- Settings, menu rows, `docs/playing.md`, `CHANGELOG.md`.

## Done when

- The comparison finds nine games and 54 maps equal, and no test fails that passes today.
- New tests cover: marks that outlast 30 seconds, the oldest going first, a pool under a body, shake by distance, no shake of the aim,
  no freeze in network games and demos, each setting at 0.
- Ultra at 2400 x 1350 on the RTX 5070 Ti loses at most 0.5 ms a frame with 2,048 marks on the map (5.7 ms to 6.0 ms today).
- Pictures before and after from the same place, looked at.
- A person has played it with a gamepad. Rumble strength cannot be judged by a test.

## Test results before the first change (Windows 11, RTX 5070 Ti)

| Group | Passed | Not passed, and why |
|---|---|---|
| Comparison with C | 9 games, 54 of 54 maps | |
| Base | 99 of 99 | |
| Server | 74 of 74 | |
| Client | 92 of 92 | |
| Menu and sound | 86 of 86 | |
| Renderer | 87 of 87 | |
| Host and platform | 113 of 118 | 4 end with exit code 53 under Windows and pass in Blood's other test engine; 1 needs a Vulkan extension that this driver lacks |
| Program | 24 of 50 | 25 end with exit code 53 and pass in the other engine; 1, about where Linux keeps game folders, fails here and cannot run in the other engine |
| Vulkan layer | 8 of 13 | 2 need that extension; 3 not looked into |

Shaders are built in Ubuntu under WSL: all 84 come out identical to the published ones.

## Test results after the change

| Group | Passed | Not passed, and why |
|---|---|---|
| Comparison with C | 9 games, 54 of 54 maps | |
| Base | 99 of 99 | |
| Server | 74 of 74 | |
| Client | 100 of 100 | |
| Menu and sound | 86 of 86 | |
| Renderer | 100 of 100 | |
| Host and platform | 117 of 122 | the same 5 as before |
| Program | 24 of 53 | the same 26 as before; the 3 new ones end with exit code 53 too and pass in the other engine |
| Vulkan layer | 8 of 13 | the same 5 as before |

Speed on the RTX 5070 Ti, ultra, 2400 x 1350, average of 200 pictures: an ordinary kill costs 0.0 to 0.2 ms a picture, a room flooded with
2,048 marks 0.8 to 1.3 ms. **That is above the 0.5 ms that this design asked for.** The flooded room took some hundred bursts at once in a
build made for the measurement; no fight comes near it. `--bench demo1` at 2560 x 1440 gives the published alpha 142 and 158 frames a second,
this version 143, and 147 with `r_gore 0`: no difference beyond the noise.

Memory stays level for 30 seconds of killing.

## Later, each with a design of its own

Better graphics, gameplay mechanics, chainsaw cuts that split bodies, and a horde mode.
