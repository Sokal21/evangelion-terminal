// EVA Amber: hex field behind the text, hazard tape in the padding,
// soft halation on amber/red glyphs, faint scanlines and a vignette.
// Ghostty custom shader (Shadertoy-style): iChannel0 is the terminal.

const vec3 BG    = vec3(0.0235, 0.0157, 0.0196); // #060405
const vec3 AMBER = vec3(0.941, 0.529, 0.141);    // #f08724
const vec3 RED   = vec3(0.890, 0.110, 0.094);    // #e31c18
const vec3 MINT  = vec3(0.369, 0.890, 0.608);    // #5ee39b
const vec3 BLUE  = vec3(0.298, 0.588, 1.0);      // #4c96ff

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float hexDist(vec2 p) {
  p = abs(p);
  return max(dot(p, normalize(vec2(1.0, 1.732))), p.x);
}

// returns (edge distance, cell id)
vec3 hexGrid(vec2 p) {
  vec2 r = vec2(1.0, 1.732);
  vec2 h = r * 0.5;
  vec2 a = mod(p, r) - h;
  vec2 b = mod(p - h, r) - h;
  vec2 gv = dot(a, a) < dot(b, b) ? a : b;
  return vec3(0.5 - hexDist(gv), p - gv);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 res = iResolution.xy;
  vec2 uv = fragCoord / res;
  vec4 term = texture(iChannel0, uv);
  vec3 col = term.rgb;

  // where the terminal shows bare background
  float bgMask = 1.0 - smoothstep(0.015, 0.06, distance(col, BG));

  // ---- hex field ----
  float scale = res.y / 26.0;                 // ~26 hexes tall
  vec3 hx = hexGrid(fragCoord / scale);
  float edge = 1.0 - smoothstep(0.0, 0.035, hx.x);
  vec2 id = hx.yz;
  float h = hash(id);

  // gradient across the field like the A.T. monitor: mint -> blue, very dim
  vec3 lineCol = mix(MINT, BLUE, uv.x) * 0.10 + AMBER * 0.05;

  // lit cluster drifting in the upper right, pulsing amber cells
  vec2 hot = vec2(res.x * 0.82, res.y * 0.78) / scale;
  float d = length(id - hot);
  float cluster = smoothstep(4.5, 0.0, d);
  float pulse = 0.5 + 0.5 * sin(iTime * 0.8 + h * 6.2831);
  float lit = cluster * step(0.35, h) * (0.35 + 0.65 * pulse);
  float sparse = step(0.985, h) * (0.5 + 0.5 * sin(iTime * 0.5 + h * 40.0));

  vec3 field = lineCol * edge * (0.6 + 0.4 * smoothstep(0.0, 1.0, uv.y));
  field += AMBER * (lit * 0.20 + sparse * 0.06) * (0.4 + 0.6 * smoothstep(0.08, 0.0, hx.x) + 0.5);
  field += AMBER * lit * edge * 0.35;

  // keep the middle calm so text reads
  float calm = smoothstep(0.15, 0.75, length((uv - vec2(0.42, 0.5)) * vec2(1.2, 1.0)));
  col += field * bgMask * (0.35 + 0.65 * calm);

  // ---- hexes light up around the text cursor (Ghostty has no mouse uniform) ----
  vec2 cellPx = id * scale;                                   // this hex's centre, in px
  vec2 cur  = iCurrentCursor.xy  + vec2(iCurrentCursor.z,  -iCurrentCursor.w)  * 0.5;
  vec2 prev = iPreviousCursor.xy + vec2(iPreviousCursor.z, -iPreviousCursor.w) * 0.5;
  float since = max(iTime - iTimeCursorChange, 0.0);
  float dCur = length(cellPx - cur) / scale;                   // in hex units

  // steady halo, brighter for a moment after each move
  float halo = smoothstep(2.6, 0.2, dCur) * (0.35 + 0.65 * exp(-since * 2.5));

  // trail along the jump from the previous cursor position
  vec2 pa = cellPx - prev, ba = cur - prev;
  float t = clamp(dot(pa, ba) / max(dot(ba, ba), 1.0), 0.0, 1.0);
  float dSeg = length(pa - ba * t) / scale;
  float trail = smoothstep(1.3, 0.0, dSeg) * exp(-since * 4.0) * step(0.001, length(ba));

  // one ripple out from the cursor when the window regains focus
  float sinceFocus = max(iTime - iTimeFocus, 0.0);
  float ring = exp(-pow(dCur - sinceFocus * 22.0, 2.0) * 0.6) * exp(-sinceFocus * 1.6);
  ring *= float(iFocus > 0);

  float hover = clamp(halo + trail + ring, 0.0, 1.2);
  vec3 hoverCol = AMBER * (0.22 + 0.9 * edge) + RED * 0.05 * ring;
  col += hoverCol * hover * (0.35 + 0.65 * bgMask) * 0.55;

  // ---- halation: glow around bright warm glyphs ----
  vec2 px = 1.0 / res;
  vec3 glow = vec3(0.0);
  for (int i = 0; i < 8; i++) {
    float a = float(i) * 0.7854;
    vec2 o = vec2(cos(a), sin(a));
    vec3 s1 = texture(iChannel0, uv + o * px * 2.5).rgb;
    vec3 s2 = texture(iChannel0, uv + o * px * 5.0).rgb;
    float w1 = max(s1.r - s1.b, 0.0);
    float w2 = max(s2.r - s2.b, 0.0);
    glow += s1 * w1 * 0.6 + s2 * w2 * 0.35;
  }
  col += glow / 8.0 * 0.55;

  // ---- hazard tape in the top and bottom padding ----
  float band = 7.0 * (res.y / 900.0 + 0.6);
  float yTop = res.y - fragCoord.y;
  float inBand = step(yTop, band) + step(fragCoord.y, band);
  float stripes = step(0.5, fract((fragCoord.x + fragCoord.y) / (band * 2.6) - iTime * 0.05));
  vec3 tape = mix(vec3(0.10, 0.03, 0.02), AMBER, stripes);
  col = mix(col, tape, clamp(inBand, 0.0, 1.0) * 0.9);

  // ---- scanlines + vignette ----
  col *= 0.94 + 0.06 * sin(fragCoord.y * 3.14159 * 0.5);
  float vig = smoothstep(1.25, 0.35, length((uv - 0.5) * vec2(1.1, 1.0)) * 1.4);
  col *= 0.75 + 0.25 * vig;

  fragColor = vec4(col, term.a);
}
