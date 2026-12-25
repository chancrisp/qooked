// Pieces of bodies (INST_CUT): blood that soaks into skin and cloth beside a cut, and the wet section itself. Include it after saw.glsl.
#ifndef CUT_GLSL
#define CUT_GLSL
// `near`: units to the nearest cut. `local`: place in the space of the piece.
void cut_look(inout Surf s, Inst i, uint section, float near, vec3 local, vec3 N) {
  float wet = uintBitsToFloat(i.frame);
  float n = saw_lump(local * 0.45), f = saw_lump(local * 1.7 + 31.0);
  vec3 blood = mix(vec3(0.050, 0.0045, 0.0035), vec3(0.135, 0.0060, 0.0050), wet);
  if (section != 0u) {
    // A film of blood fills what lies deep; bone and fat stay pale for the most part.
    float film = smoothstep(0.42, 0.78, 0.55 * n + 0.45 * f);
    s.albedo = mix(s.albedo * mix(0.55, 1.0, wet), blood, 0.65 * film);
    s.rough = mix(max(s.rough, 0.60), 0.14 + 0.22 * f, wet);
    s.metal = 0.0;
    s.f0 = 0.04;
    s.glow = vec3(0);
    return;
  }
  if (near > 14.0) return;
  float reach = 0.7 + 5.2 * n * n;
  float soak = 1.0 - smoothstep(reach * 0.55, reach, near);
  soak = max(soak, smoothstep(0.74, 0.82, f) * (1.0 - smoothstep(4.0, 13.0, near)));      // drops
  s.albedo = mix(s.albedo, blood, 0.93 * soak);
  s.rough = mix(s.rough, mix(0.72, 0.20, wet), soak);
  s.metal *= 1.0 - soak;
  s.f0 = mix(s.f0, 0.04, soak);
  s.glow *= 1.0 - soak;
  s.n = normalize(mix(s.n, N, 0.5 * soak * wet));
}
#endif
