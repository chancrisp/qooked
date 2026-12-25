# Chainsaw cuts: design

Status: built, results at the end. The creative decisions were delegated ("go all out").

## What the player gets

- Whoever the saw kills is sliced in two along the blade, in the pose that shows in that moment. The section shows skin, fat, muscle and
  bone. Both parts are bodies with weight: they fall, tumble, slide and come to rest.
- The player steers the cut. Turning or strafing sideways cuts across, looking up or down cuts from top to bottom, aiming high takes the
  head, and holding still cuts at a slant. The saw in the hands tilts with the swing.
- Everything dead can be cut further: pieces, and bodies that died of other weapons.
- The cut sprays a line across the room, stumps pump for some seconds, pieces that slide leave smears, and pools grow where they rest.
- The saw breaks free with a lurch; short freeze (`cl_killfreeze`), gamepad (`joy_rumble`), a sound for the rip and one for pieces that land.
- Explosions throw pieces.

## Who

Every monster that the saw can kill, zombies and shamblers among them, and players. Not Spawns, which explode, and not the end bosses.

## What stays

Damage, reach and speed of the saw, and all monsters. One change: half of all kills with the saw burst into gibs by chance; with cuts on
they are cut instead. With `saw_cut 0` it is as before.

## Settings

`saw_cut 1`, menu row "Cut bodies". "Classic look" turns it off. The server's setting decides whether bodies are cut, the player's own
whether he sees it.

## How

The game code only says "cut": two particle messages, colour 78 at the victim with the direction in which the plane faces, colour 79 at the
place of the cut with the direction of the swing. The victim dies its ordinary death on the server. Saved games, other engines and players
who switched it off see an ordinary body.

- `pkg/model/src/cut.blood`: a model in a pose as plain triangles, sliced by a plane; the section as closed outlines, filled, and painted.
- `pkg/cl/src/cut.blood`: who is cut and how; the body of the server is not drawn while its pieces are there.
- `pkg/cl/src/limbs.blood`: the pieces as rigid bodies: some corners against the map, doors and lifts; pushes, friction, rest.
- `pkg/render`: pieces are models without poses. Their corners go the same way as those of monsters, so shadows, mirrors, motion and
  antialiasing need nothing new.
- `pkg/render/src/effects_gore.blood`: the line across the room, pumping stumps, smears.

### Approaches

1. Slice the triangles when it happens (chosen). Real geometry: right in shadows and mirrors, can be cut again and again, any pose, any plane.
2. Hide a half with a plane in the shaders. Every ray would have to ask the plane, the section would still be missing, and a second cut needs
   a second plane.
3. Models that are cut beforehand, as in Quake's own gibs. One cut for each monster, never the player's, and new art for every one.

## Limits

48 pieces and 64 sections; then the oldest go. Models with more than 2,400 triangles are not cut. After loading a saved game bodies are whole.

## Done when

- The comparison with C finds nine games and 54 maps equal, and no test fails that passes today.
- Tests cover: both halves are closed and weigh what the whole did, the direction of the swing, what is not cut, `saw_cut 0`, a piece comes to
  rest on the floor and not in it, 48 pieces at most, a respawned player is seen, and a new map begins empty.
- Pictures of cuts through every monster, looked at.
- Ultra at 2400 x 1350 on the RTX 5070 Ti loses at most 0.5 ms a picture with 48 pieces in view.

## Results

On Windows 11 with an RTX 5070 Ti, 24 December 2026.

- The comparison with C: nine games and 54 maps equal. No test fails that passed before. 28 new tests.
- Seen in pictures: every kind of monster but Spawns, which explode; across, from top to bottom, at a slant, and heads.
- 48 pieces in view cost 0.0 to 0.3 ms a picture at 2400 x 1350, ultra. The cut itself takes the processor 1.3 to 3.1 ms once.
- 78 minutes of campaign without a fault.
- Not tried: a game over the network with two people, a gamepad, Linux. Nobody has listened to the two new sounds.
- In a game with others, a player killed by another weapon can be sawn up only until he comes back: the game then keeps his body as another entity.
