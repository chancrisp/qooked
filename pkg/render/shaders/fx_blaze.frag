#version 460
#extension GL_GOOGLE_include_directive : require
// Flames that stand (torches) and flames that burst out of a gun: small clouds of fire that a ray walks through. effects_fire.blood says
// what the fields of FxItem mean.
#include "common.glsl"
#include "fx_struct.glsl"
FX_PUSH
#include "view.glsl"
#include "fx_item.glsl"
#include "noise.glsl"
layout(location = 0) in vec2 i_uv;
layout(location = 1) in float i_z;
layout(location = 2) flat in uint i_i;
layout(location = 3) flat in vec4 i_air;
layout(location = 4) flat in vec3 i_light;       // flames: how far the wind pushes their tip
layout(location = 0) out vec4 o;

// Heat of a standing flame at q from its foot, 0 where there is none. Its foot is thin and still, its tip tears off in tongues.
float torch(FxItem p, vec3 q, out float blue_) {
  float H = length(p.dir), h = dot(q, p.dir) / (H * H), R = p.glow;   // R: half its width
  blue_ = 0.0;
  if (h < -0.06 || h > 1.5) return 0.0;
  float up = max(h, 0.0), t = F.time + float(p.seed & 1023u) * 0.137;
  q -= i_light * up * up;                                             // wind bends it
  // It sways, more at the tip, in waves that run upward.
  float s = 1.0 / max(R, 1.0);
  vec4 sway = fx_noise(vec3(float(p.seed & 255u) * 0.037, up * 0.32 - t * 0.55, t * 0.17));
  vec4 fast = fx_noise(vec3(0.41 + float(p.seed & 255u) * 0.053, up * 0.80 - t * 1.35, t * 0.31));
  q += (F.right * ((sway.r - 0.5) * 2.6 + (fast.r - 0.5) * 1.3) + F.fwd * ((sway.a - 0.5) * 2.0)) * R * up * 1.1;
  vec3 side = q - p.dir * h;
  float r = length(side) * s;
  vec4 n = fx_noise(vec3(q.xy * s * 0.10, q.z * s * 0.075 - t * 1.05) + float(p.seed & 63u) * 0.21);
  vec4 m = fx_noise(vec3(q.xy * s * 0.24, q.z * s * 0.15 - t * 1.75) + n.rga * 0.12 + 0.5);
  float tall = 0.95 + 0.50 * sway.b;                                  // how high it reaches right now
  float w = 1.02 * sqrt(clamp((up + 0.05) * 5.0, 0.0, 1.0)) * pow(clamp(1.0 - up / (1.32 * tall), 0.0, 1.0), 1.10);
  float d = w - r + ((n.r - 0.5) * 1.1 + (m.r - 0.5) * 0.9) * (0.20 + 1.15 * up);
  d -= smoothstep(0.55, 1.15, up / tall) * (0.55 + 1.3 * (1.0 - m.g));
  if (d <= 0.0) return 0.0;
  blue_ = exp(-up * 22.0) * smoothstep(0.0, 0.3, d) * 0.35;
  // Bright inside, orange at the rims and the tip. At the very foot it hardly glows.
  return clamp(0.34 + d * 1.05 - 0.34 * up, 0.0, 1.0) * smoothstep(0.0, 0.10, d) * smoothstep(-0.05, 0.13, h);
}

// Heat of a shot at q from the muzzle. p.a: which gun; p.glow: seconds since it went off.
float shot(FxItem p, vec3 q) {
  uint gun = p.a & 15u;
  float S = p.size, age = p.glow, g = 1.0 - exp(-age * 62.0 - 0.55);
  // Reach ahead, width there, number of side flames, their reach and how far they lean ahead.
  float L = 1.0, W = 0.36, side = 0.82, lean = 0.28;
  uint n = 3u;
  if (gun == 2u) { L = 1.15; W = 0.42; side = 0.80; n = 4u; }                    // super shotgun
  if (gun == 3u) { L = 0.75; W = 0.24; side = 0.95; n = 4u; lean = 0.10; }       // nails: a small star
  if (gun == 4u) { L = 0.95; W = 0.28; side = 1.05; n = 5u; lean = 0.05; }
  if (gun == 5u) { L = 0.60; W = 0.80; side = 0.62; n = 3u; lean = 0.4; }        // a grenade leaves with a cough
  if (gun == 6u) { L = 0.85; W = 0.62; side = 0.80; n = 6u; lean = 0.05; }       // a rocket blows to all sides
  vec3 ax = p.dir, t, b;
  basis(ax, t, b);
  float x = dot(q, ax);
  vec3 off = q - ax * x;
  float r = length(off);
  vec3 drift = q / S * 0.42 - ax * age * 2.6 + float(p.seed & 255u) * vec3(0.17, 0.29, 0.41);
  vec4 n0 = fx_noise(drift), n1 = fx_noise(drift * 2.6 + n0.rga * 0.25);
  float lump = n0.g * 0.6 + n1.g * 0.55;
  float reach = L * S * g, w = S * (0.07 + W * clamp(x / reach, 0.0, 1.0)) * (0.7 + 0.5 * n0.r);
  float d = x > -0.05 * S ? max(1.0 - x / reach, 0.0) * max(1.0 - r / w, 0.0) * 1.7 : 0.0;
  for (uint i = 0u; i < n; i++) {
    float a = (float(i) + 0.75 * fx_unit(p.seed, 30u + i)) * 6.2832 / float(n) + fx_unit(p.seed, 29u) * 6.2832;
    vec3 way = normalize((t * cos(a) + b * sin(a)) + ax * lean);
    float len = side * S * g * (0.45 + 0.75 * fx_unit(p.seed, 40u + i)), y = dot(q, way);
    if (y < 0.0 || y > len) continue;
    float rr = length(q - way * y), ww = S * (0.035 + 0.13 * sqrt(y / len) * (1.0 - 0.5 * y / len));
    d += max(0.0, 1.0 - rr / ww) * (1.0 - y / len) * 1.5;
  }
  d += 1.4 * exp(-dot(q, q) / sq(0.13 * S));
  float eaten = d - (1.0 - clamp(lump, 0.0, 1.0)) * (0.30 + 2.2 * age / 0.08 * 0.35);
  return clamp(eaten * 1.25, 0.0, 1.3) * p.life;
}

void main() {
  FxItem p = pc.items.at[i_i];
  ivec2 px = ivec2(gl_FragCoord.xy);
  bool flame = p.kind == FX_FLAME;
  vec3 ray = view_ray(px_uv(px));
  float k = length(ray);
  vec3 dir = ray / k, to = F.eye - p.pos;
  float b = dot(to, dir), det = b * b - dot(to, to) + p.size * p.size;
  if (det <= 0.0) discard;
  float solid = FETCH(F.img.gb_viewz, px).r * k;
  float t0 = max(-b - sqrt(det), 1.0), t1 = min(-b + sqrt(det), solid);
  if (t1 <= t0) discard;
  float front = F.img.fr_viewz != 0 ? FETCH(F.img.fr_viewz, px).r * k : 1e9;
  vec3 foot = flame ? p.pos - p.dir * 0.42 : p.pos - p.dir * (p.size * 0.32);
  const int STEPS = F.quality >= 3u ? 22 : 14;
  float dt = (t1 - t0) / float(STEPS), t = t0 + dt * blue(px, flame ? 9u : 11u).x;
  float unit = flame ? 1.0 / max(p.glow, 1.0) : 3.2 / p.size;
  vec3 sum = vec3(0);
  float left = 1.0;
  for (int i = 0; i < STEPS; i++, t += dt) {
    vec3 q = F.eye + dir * t - foot;
    float cold = 0.0, heat = flame ? torch(p, q, cold) : shot(p, q);
    if (heat <= 0.0 && cold <= 0.0) continue;
    float a = 1.0 - exp(-dt * unit * (flame ? 1.5 : 1.1) * (heat + cold));
    if (t > front) a *= 1.0 - front_cover(px);
    a *= clamp((solid - t) / 1.5, 0.0, 1.0);
    vec3 c = p.color * fx_heat(heat) * (flame ? 5.0 : 26.0) + vec3(0.10, 0.22, 1.0) * cold * 2.0;
    sum += left * a * c;
    left *= 1.0 - a * (flame ? 0.75 : 0.5);
  }
  if (max3(sum) < 1e-3) discard;
  o = vec4(sum * i_air.a, clamp((1.0 - left) * 0.9, 0.0, 1.0));
}
