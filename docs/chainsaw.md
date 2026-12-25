# The chainsaw

You start every game with it. It shares key 1 with the axe: press 1 to take the saw, press 1 again for the axe. It needs no ammunition, and when everything else is empty the game puts it into your hands.

## Using it

- Taking it out pulls the rope twice; then the engine idles. Monsters do not hear it idle.
- Hold fire and it revs. Everything that sees you, and everything right behind a door, hears that.
- It reaches 68 units, a hand's breadth more than the axe. The bar is wide: it also catches what stands a little to the side or lies low.
- It bites ten times a second, for about 100 points of damage in a second (Quad Damage counts). That kills a grunt in a third of a second, an ogre in two.
- The chain drags you towards what it cuts, at half your running speed. You can always walk away.
- Monsters flinch more often than from other weapons, except on Nightmare.
- Zombies fall apart after about half a second, also while they lie on the ground: bend over them.
- Under water it works, with a third less damage, and the blood washes off.
- It cuts no walls, but it leaves marks in them. Metal throws more and whiter sparks than stone. Wood gives chips.

## It cuts bodies in two

Whoever dies of the saw is cut where the blade went, and both parts fall.

- Swing it sideways, or step aside: across. Look up or down while it bites: from top to bottom. Hold it still: at a slant. The saw leans over with your swing.
- The cut goes where you aim. Aim high enough and only the head comes off.
- What lies there can be cut again, piece by piece, also bodies that died of other weapons.
- Explosions throw pieces, lifts carry them. 48 of them stay; then the oldest go.
- Spawns still explode, and the last boss is not for the saw. After a saved game is loaded the dead are whole again: pieces are only for the eye, and monsters, damage and speed are as before.

## Settings

| Setting | Meaning |
| --- | --- |
| `saw_cut 0` | Nobody is cut in two: who dies of the saw falls down or bursts. Options, Game, "Cut bodies". |
| `v_sawshake 1` | How much the view shakes while the saw bites, 0 to 1. At 1 it is half a degree at the most. 0 if it makes you sick. |
| `r_decals 0` | No cuts, burns or blood on walls. |
| `r_gore 0` | Cuts, burns and blood go away after 30 seconds. |
| `saw_away 1` | Nobody starts with the saw, for a server or a single game that shall play as in 1996. Set it before the map starts: `set saw_away 1`. |

## In multiplayer

Everybody has one, and everybody sees and hears the saws of others where they are. The Ring of Shadows hides the saw as well, but not its noise. Kills have their own messages.

## For makers of maps and mods

- `weapon_chainsaw` is the saw to pick up (`progs/g_saw.mdl`). The maps of LibreQuake have none, because everybody starts with one. With `saw_away 1` a map can decide where it is found.
- `impulse 210` puts one before you, in single player.
- The game program is `qc/chainsaw.qc`. It tells the client only two things, in ways that other Quake engines can show as well: entity effect 128 on a player means "holds the saw, and can be seen", and particles of colour 75 or 234 mean "bites flesh" or "bites something hard", with the direction out of the wall. All movement, smoke, light, sparks and blood are made on your own computer (`pkg/cl/src/saw.blood`, `pkg/render/src/effects_saw.blood`).
- Models and sounds are made by `tools/assets/make_saw.py` and `make_saw_sounds.py`. They are our own work: nothing is taken from DOOM.
