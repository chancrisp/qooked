// The air around the eye as a block of cells: smoke, dust, heat and blood that a flow carries along. Written by air.blood, moved by
// air_step.comp and its neighbours, drawn by air_march.comp. Include it between common.glsl and PUSH(...). The structs are those of air.blood.
#ifndef AIR_DATA_GLSL
#define AIR_DATA_GLSL
// Something that puts smoke, heat or motion into the air: a thick line from a to b.
struct AirSource {
  vec3 a; float radius;
  vec3 b; float push;       // speed away from the line
  vec3 vel; float drag;     // speed that the air takes on, and how much of it, 0..1
  vec4 add;                 // soot, dust, heat, blood that come into the air in this step
  float swell;              // the air grows: 1 per second
  float whirl;              // dust that comes off walls nearby
  uint seed; uint pad;
};
struct AirBox { vec3 lo; float a; vec3 hi; float b; };     // doors and lifts, in the world
#define AIR_SOURCES 64
#define AIR_BOXES 48
layout(buffer_reference, scalar, buffer_reference_align = 4) readonly buffer AirRef {
  vec3 org; float cell;     // corner of the block, edge of a cell in units
  uvec3 dim; float dt;      // cells; seconds of this step
  ivec3 shift; float lead;  // cells that the block has moved since the last step; seconds that the picture is ahead of the last step
  uint vel;                 // RGBA16F  units per second; a: how fast the air grows
  uint fld;                 // RGBA16F  soot, dust, heat, blood
  uint wall;                // R8       share of a cell that is wall or liquid
  uint light;               // RGBA16F  half as fine: light that a white cloud there sends to all sides
  uint bricks;              // R8       8 cells each way: is there anything?
  uint seen;                // RGBA16F  what the eye sees of it, half the picture's size: light, a what is left of the light behind
  uint seen_z;              // RGBA16F  how far away its middle is, how deep it is, how much of it still burns
  uint noise;               // fx_noise.comp
  uint sources; uint boxes;
  float time; float most;   // most: the share of the light behind that smoke may take away
  AirSource source[AIR_SOURCES];
  AirBox box[AIR_BOXES];
};
#endif
