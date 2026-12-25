# Smoke and fire: design

Status: built, results at the end. The creative decisions were delegated ("go all out").

## What the player gets

- Smoke is a thing in the room. It rolls along ceilings, stops at walls and closed doors, drifts through open ones, and thins out. Lamps light it, it
  shades itself, throws a soft shadow, and shows in mirrors and water.
- An explosion is a ball of fire that tears, rises and turns to smoke. Dust comes off the walls around it, burning pieces fly off, jump and trail smoke,
  and its wind blows older smoke away.
- Each gun has a flame of its own at the muzzle, then sparks, then a breath of smoke. Soldiers and ogres have one too.
- Rockets leave a trail that burns first and hangs in the air afterwards. Bullets and nails knock dust off the wall.
- Torches burn with moving flames that bend in the wind of explosions, and let embers go. Lava spits.
- Hits, cuts and torn bodies leave a red mist. The chainsaw smokes. Whoever walks through smoke parts it.

## What stays

Everything the game decides: damage, speed, monsters and what they see. Whoever stands in smoke stays in sight: it hides at most 62 percent of what is
behind it, except for the moment in which it burns.

## Settings

`r_smoke 1`, menu row "Smoke and fire". "Classic look" turns it off. With 0 every picture is what it was before.

## How

A block of cells lies around the eye, 96 x 96 x 48 to 176 x 176 x 96 of them, 10 to 6 units wide. Each holds soot, dust, heat and blood, and the air
moves them as a fluid at up to 60 steps a second. The graphics card does it all; nothing comes back.

- `pkg/render/src/air.blood`: the block, its images, when it steps, when it sleeps.
- `air_sources.blood`: who puts something in. `effects_fire.blood`: muzzles and torches. `effects_lava.blood`: embers.
- `shaders/air_*.comp`: walls, a step, the flow, light, the way through it for the eye, smoothing over time.
- `fx_blaze.frag`: flames that stand and flames that burst out of a gun.

### Approaches

1. A simulated block of air around the eye (chosen). Smoke that knows walls, wind and light costs one to three milliseconds, and only while there is any.
2. More and better particles. Cheap, but smoke would go through walls and ceilings, know nothing of wind, and show its edges where it meets a floor.
3. Smoke filmed or computed beforehand, played as pictures. Looks fine once and the same each time, and is art to be made or licensed.

## Limits

Smoke farther than 480 to 530 units to the side of the eye is not kept: there explosions look as before. 64 things put something in at once, then the
weakest gives way. Nothing smokes under water. After loading a saved game the air is clear.

## Done when

- With `r_smoke 0` pictures are equal to those of the version before.
- Tests cover: smoke is never in a wall, stays in place when the eye moves, rises when hot, is gone after 11 seconds and then costs nothing; the same
  smoke at any frame rate; the paper flames of every gun and torch are found.
- The validation layer has nothing to say at the lowest and highest quality, with and without rays, from map to map and under water.
- Pictures of every gun, explosions, torches, water, looked at.

## Results

- With `r_smoke 0` five of six pictures are equal to those of the version before, pixel for pixel (explosion, trail, muzzle, torch, water). The sixth, without rays,
  differs by 110 dB, which nobody can see: the triangles of the torches are drawn in another order.
- Cost on an RTX 5070 Ti while rockets fly into a hall without a pause: 2.9 ms at 2400 x 1350 with `r_quality 4`, 1.7 ms at 1080p with 3, 0.5 ms at 1080p with 1.
- The validation layer said nothing in nine runs: qualities 0, 2 and 4, without rays, switched on and off in between, two maps, under water, a demo, and three
  of 1,100 frames with all guns.
- Not tested: AMD and Intel cards, Linux, an HDR screen.
