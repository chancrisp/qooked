#version 460
#extension GL_GOOGLE_include_directive : require
// Lays smoke and fire over the picture: four of its larger pixels are blended, those that saw the same distance first.
#include "common.glsl"
#include "air_data.glsl"
PUSH(uint pad;)
#include "view.glsl"
#include "lights.glsl"
#include "fog.glsl"
#include "air.glsl"
layout(location = 0) out vec4 o;
void main() {
  ivec2 px = ivec2(gl_FragCoord.xy), half_ = ivec2(textureSize(tex2d[nonuniformEXT(AIR.seen)], 0));
  float here = FETCH(F.img.gb_viewz, px).r;
  vec2 p = (vec2(px) + 0.5) * 0.5 - 0.5;
  ivec2 b = ivec2(floor(p));
  vec2 f = p - vec2(b);
  vec4 sum = vec4(0);
  float z = 0.0, wz = 0.0, warm = 0.0, all_ = 0.0;
  // Three by three with a soft bell: hides the grain of the short steps.
  ivec2 mid = ivec2(floor(p + 0.5));
  for (int i = 0; i < 9; i++) {
    ivec2 q = mid + ivec2(i % 3 - 1, i / 3 - 1), s = clamp(q, ivec2(0), half_ - 1);
    vec2 d = vec2(q) - p;
    vec4 c = FETCH(AIR.seen, s);
    vec3 at = FETCH(AIR.seen_z, s).rgb;
    float there = 0.0;
    for (int j = 0; j < 4; j++) there = max(there, FETCH(F.img.gb_viewz, min(s * 2 + ivec2(j & 1, j >> 1), ivec2(F.size) - 1)).r);
    // Another depth does no harm where the smoke lies in front of both.
    float reach = at.x + at.y, off = abs(min(there, reach) - min(here, reach)) / (0.03 * min(here, reach) + 4.0);
    float w = exp(-1.1 * dot(d, d)) / (1.0 + off * off * 4.0) + 1e-5;
    sum += c * w; all_ += w;
    float h = w * (1.0 - c.a);
    z += at.x * h; warm += at.z * h; wz += h;
  }
  sum /= all_;
  float hide = 1.0 - sum.a;
  if (hide < 0.002 && max3(sum.rgb) < 1e-4) discard;
  z = wz > 0.0 ? z / wz : here;
  warm = wz > 0.0 ? clamp(warm / wz, 0.0, 1.0) : 0.0;
  // Whoever stands in it stays in sight. Only while it burns it hides as much as it likes, as the explosion of 1996 did.
  float most = mix(AIR.most, 0.97, warm);
  float kept = most * (1.0 - exp(-hide / most * 1.3)) / (1.0 - exp(-1.3 / most));
  sum.rgb *= kept / max(hide, 1e-4);
  vec4 air = vec4(0, 0, 0, 1);
  if (F.img.fog != 0) air = textureLod(S3D(F.img.fog, LINEAR_CLAMP), vec3((vec2(px) + 0.5) / vec2(F.size), fog_slice(z)), 0.0);
  o = vec4(sum.rgb * air.a + air.rgb * kept, clamp(kept, 0.0, 1.0));
}
