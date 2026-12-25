// Reading the air: how thick smoke is at a place, how hot, and what a ray collects on its way through it. Include it after PUSH(...), with
// view.glsl and lights.glsl before it.
#ifndef AIR_GLSL
#define AIR_GLSL
#define AIR AirRef(F.air)
vec3 air_uvw(vec3 p) { return (p - AIR.org) / (AIR.cell * vec3(AIR.dim)); }
bool air_in(vec3 u) { return all(greaterThan(u, vec3(0))) && all(lessThan(u, vec3(1))); }

// Colour of hot soot at 0 (dark red) .. 1 (yellow), brightness included, 1.0 at the top. Hotter than that is only brighter: pale fire
// seen through smoke looks like grey rags.
vec3 air_heat(float t) {
  t = clamp(t, 0.0, 1.3);
  float c = min(t, 1.0);
  return vec3(1.0, 0.56, 0.20) * vec3(1.0, pow(c, 1.4), pow(c, 3.4)) * pow(t, 1.6);
}
#define SOOT_DARK vec3(0.105, 0.098, 0.092)
#define DUST_PALE vec3(0.42, 0.385, 0.34)
#define BLOOD_RED vec3(0.21, 0.008, 0.006)

// Soot, dust, heat, blood. Walls hold nothing, so next to one the free cells count alone.
vec4 air_fields(vec3 u) {
  float free = 1.0 - textureLod(S3D(AIR.wall, LINEAR_CLAMP), u, 0.0).r;
  return textureLod(S3D(AIR.fld, LINEAR_CLAMP), u, 0.0) / max(free, 0.35);
}
struct AirSpot { vec3 light; float thick; float warm; };   // light sent out per unit of `thick`, extinction per unit of way, how fresh
// `fine`: with the small curls that the cells are too coarse for.
AirSpot air_spot(vec3 p, bool fine) {
  AirSpot s;
  s.light = vec3(0); s.thick = 0.0; s.warm = 0.0;
  vec3 u = air_uvw(p);
  if (!air_in(u)) return s;
  vec3 v = vec3(0);
  vec4 f;
  if (fine) {
    v = textureLod(S3D(AIR.vel, LINEAR_CLAMP), u, 0.0).xyz;
    u -= v * (AIR.lead / (AIR.cell * vec3(AIR.dim)));
    f = air_fields(u);
  } else f = textureLod(S3D(AIR.fld, LINEAR_CLAMP), u, 0.0);
  if (max(max3(f.rgb), f.a) < 0.004) return s;
  vec3 stuff = f.xyw;
  float all_ = stuff.x + stuff.y + stuff.z, n = 0.5, m = 0.5;
  if (fine) {
    // Curls drift with the flow. Two sets take turns, so that none is stretched for long.
    float t = AIR.time * 1.3, w = abs(fract(t) * 2.0 - 1.0);
    vec3 slow = v * min(1.0, 70.0 / max(length(v), 1.0));       // fast flow would tear them to stripes
    vec4 big = vec4(0), small = vec4(0), tiny = vec4(0);
    for (int i = 0; i < 2; i++) {
      float at = t + 0.5 * float(i), k = i == 0 ? 1.0 - w : w;
      vec3 q = (p - slow * ((fract(at) - 0.5) / 1.3)) * 0.0100 + vec3(0.37, 0.21, 0.53) * floor(at) + 0.19 * float(i);
      vec4 a = textureLod(S3D(AIR.noise, LINEAR_REPEAT), q, 0.0);
      vec4 b = textureLod(S3D(AIR.noise, LINEAR_REPEAT), q * 2.7 + (a.rga - 0.5) * 0.30, 0.0);
      vec4 c = textureLod(S3D(AIR.noise, LINEAR_REPEAT), q * 6.3 + (b.rga - 0.5) * 0.35, 0.0);
      big += a * k; small += b * k; tiny += c * k;
    }
    // Mixing two sets makes the middle more likely than it was: that is taken back.
    float wide = 1.0 / sqrt(w * w + (1.0 - w) * (1.0 - w));
    n = 0.5 + (big.g * 0.55 + small.g * 0.45 + tiny.g * 0.25 - 0.60) * 1.25 * wide;
    m = 0.5 + ((small.r - 0.5) * 0.75 + (big.a - 0.5) * 0.65 + (tiny.r - 0.5) * 0.35) * wide;
    n = clamp(n, 0.0, 1.0); m = clamp(m, 0.0, 1.0);
    // Noise tears smoke apart where it is thin and only dents it where it is thick.
    stuff *= clamp((sqrt(min(all_, 1.5)) * 1.55 + n - 1.02) * 2.1, 0.0, 1.0) * (0.55 + 0.9 * n);
  }
  float hot = clamp(f.z * 1.45 - 1.15 * (1.0 - m) + 0.22, 0.0, 1.3) * smoothstep(0.03, 0.16, f.z);
  vec3 lit = textureLod(S3D(AIR.light, LINEAR_CLAMP), u, 0.0).rgb * (0.45 + 0.95 * n);
  vec3 k = stuff * vec3(0.075, 0.034, 0.050);
  s.warm = smoothstep(0.02, 0.35, f.z);
  float fire = 0.050 * smoothstep(0.05, 0.50, hot);
  s.thick = k.x + k.y + k.z + fire;
  if (s.thick <= 0.0) return s;
  vec3 back = (SOOT_DARK * k.x + DUST_PALE * k.y + BLOOD_RED * k.z) * lit;
  s.light = (back + fire * air_heat(hot) * (6.5 + 9.0 * smoothstep(0.75, 1.25, f.z))) / s.thick;
  return s;
}

// The part of a ray that lies in the block: x where it begins, y where it ends.
vec2 air_span(vec3 org, vec3 dir) {
  vec3 inv = 1.0 / (abs(dir) + 1e-6) * mix(vec3(-1), vec3(1), greaterThanEqual(dir, vec3(0)));
  vec3 a = (AIR.org + AIR.cell - org) * inv, b = (AIR.org + AIR.cell * (vec3(AIR.dim) - 1.0) - org) * inv;
  vec3 lo = min(a, b), hi = max(a, b);
  return vec2(max(max(lo.x, max(lo.y, lo.z)), 0.0), min(hi.x, min(hi.y, hi.z)));
}
bool air_brick(vec3 p) {
  ivec3 b = ivec3(floor((p - AIR.org) / (AIR.cell * 8.0)));
  if (any(lessThan(b, ivec3(0))) || any(greaterThanEqual(b, ivec3(AIR.dim / 8u)))) return false;
  return texelFetch(tex3d[nonuniformEXT(AIR.bricks)], b, 0).r > 0.0;
}
// Where the ray leaves the brick that p lies in.
float air_brick_end(vec3 p, vec3 dir) {
  float size = AIR.cell * 8.0;
  vec3 q = (p - AIR.org) / size, f = q - floor(q);
  vec3 way = mix(f, 1.0 - f, greaterThanEqual(dir, vec3(0))) * size / max(abs(dir), vec3(1e-6));
  return max(min3(way), 0.0) + 0.05;
}
// What smoke leaves of the light of a lamp `far` away: its shadow. Coarse and random, for a pass that is denoised.
float air_shade(vec3 org, vec3 dir, float far, float shake) {
  vec2 span = air_span(org, dir);
  span.y = min(span.y, far);
  float sum = 0.0, step_ = max((span.y - span.x) / 10.0, AIR.cell * 2.0), t = span.x + step_ * shake;
  for (int i = 0; i < 10 && t < span.y; i++, t += step_) {
    vec3 p = org + dir * t;
    if (air_brick(p)) sum += dot(textureLod(S3D(AIR.fld, LINEAR_CLAMP), air_uvw(p), 0.0).xyw, vec3(0.034, 0.015, 0.022)) * step_;
  }
  return mix(0.3, 1.0, exp(-sum));               // never all of it: a room full of smoke must not go black
}
// What a mirror sees of it: rgb light on the way, a what is left of the light behind. Coarse, a few steps.
vec4 air_along(vec3 org, vec3 dir, float far, float shake) {
  if (F.air == 0ul) return vec4(0, 0, 0, 1);
  vec2 span = air_span(org, dir);
  span.y = min(span.y, far);
  if (span.y <= span.x) return vec4(0, 0, 0, 1);
  vec3 sum = vec3(0);
  float left = 1.0, t = span.x, step_ = AIR.cell * 3.0;
  t += step_ * shake;
  for (int i = 0; i < 28 && t < span.y; i++) {
    vec3 p = org + dir * t;
    if (!air_brick(p)) { t += air_brick_end(p, dir); continue; }
    AirSpot s = air_spot(p, false);
    float a = 1.0 - exp(-s.thick * step_);
    sum += left * a * s.light;
    left *= 1.0 - a;
    if (left < 0.05) break;
    t += step_;
  }
  return vec4(sum, left);
}
#endif
