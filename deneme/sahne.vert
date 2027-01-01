layout(location=0) in vec3 aYer; layout(location=1) in vec3 aYon; layout(location=2) in vec2 aDoku;
uniform mat4 uVP, uM, uGunesVP; uniform int uOynat; uniform float uT, uGuc; uniform vec3 uGoz; uniform vec4 uBayrak;
out vec3 vYer, vYon, vGolge; out vec2 vDoku; out float vKopuk, vTepe;
void main() {
  vec3 p = aYer, n = aYon; vKopuk = 0.; vTepe = 0.;
  if (uOynat == 1) { vec3 y; vec2 o = floor(uGoz.xz); deniz(aYer.xz + o, uT, uGuc * exp(-length(aYer.xz) * .004), y, n, vKopuk); p = y; vTepe = smoothstep(-.3, 1.1, y.y); }
  if (uOynat == 2) { float e = .01; p = bayrak(aDoku, uT, uBayrak.xy, uBayrak.z); n = normalize(cross(bayrak(aDoku + vec2(e, 0), uT, uBayrak.xy, uBayrak.z) - p, bayrak(aDoku + vec2(0, e), uT, uBayrak.xy, uBayrak.z) - p)); }
  if (uOynat == 3) { const float O = .006, B = 46.; p.y = arazi(aYer.xz * O) * B * smoothstep(345., 230., max(abs(aYer.x), abs(aYer.z))) - 9.; n = araziYonu(aYer.xz * O, .004, O * 0. + .0035 * B * 2.); n = normalize(vec3(n.x, n.y * .35, n.z)); }
  vec4 w = uM * vec4(p, 1.); vYer = w.xyz; vYon = mat3(uM) * n; vDoku = aDoku;
  vec4 g = uGunesVP * vec4(w.xyz + normalize(vYon) * .04, 1.); vGolge = g.xyz * .5 + .5; gl_Position = uVP * w;
}
