in vec3 vYer, vYon, vGolge; in vec2 vDoku; in float vKopuk, vTepe; out vec4 O;
uniform int uTur, uDoku, uAcik, uAra, uOrnek, uAyna; uniform vec3 uGoz, uGunes, uGunesIsik, uRenk, uYayilma, uLamba, uLambaIsik; uniform vec4 uAyar; // puruz, metal, incelik, doku olcegi
uniform vec2 uEkran; uniform float uT, uPus, uYumusak;
uniform sampler2D uGok, uRenkD, uYonD, uAO, uYansi; uniform highp sampler2D uGolge;
// uAcik bitleri: 1 golge, 2 ao, 4 gokyuzu/pus, 8 egik yansima, 16 vernik, 32 deri alti, 64 doku
bool acik(int b) { return (uAcik & b) != 0; }
vec3 gok(vec3 y, float l) { return acik(4) ? textureLod(uGok, gokUV(y), l).rgb : vec3(.30, .36, .42); }
// Ortam cekimi: yukari yon gokyuzu, asagi yon yerden seken isik
vec3 ortamIsik(vec3 n) { vec3 u = gok(vec3(0, 1, 0), 5.), h = .5 * (gok(vec3(n.x + .01, .25, n.z), 5.) + u); h = mix(h * .30 + uGunesIsik * .05, mix(h, u, max(n.y, 0.)), n.y * .5 + .5); return mix(vec3(dot(h, vec3(.3, .6, .1))), h, .6) * .9; }
vec3 cevre(vec3 r, float l) { vec3 c = gok(vec3(r.x, abs(r.y), r.z), l); return r.y < 0. ? c * mix(1., .25, smoothstep(0., -.25, r.y)) : c; }
void main() {
  if (uAyna == 1 && vYer.y < -.15) discard;
  vec3 V = uGoz - vYer; float uzak = length(V); V /= uzak; vec3 n = normalize(vYon); if (!gl_FrontFacing && (uTur == 2 || uTur == 5)) n = -n;
  if (uTur == 9) { O = vec4(uRenk, 1.); return; } // kendi isiyan
  float g = 1., ao = 1.; if (acik(1)) g = yumusakGolge(uGolge, vGolge, uYumusak, .0012, uAra, uOrnek, tane(gl_FragCoord.xy));
  if (acik(2) && uAyna == 0) ao = texture(uAO, gl_FragCoord.xy / uEkran).r;
  vec3 renk = uRenk; float puruz = uAyar.x;
  if (acik(64) && uDoku > 0) { vec3 b = abs(n); vec2 uv = vDoku * uAyar.w; vec4 c = texture(uRenkD, uv), y = texture(uYonD, uv); renk = c.rgb * c.rgb * uRenk; n = yuzeyYonu(n, vYer, uv, normalize(y.xyz * 2. - 1.)); puruz = y.a; }
  float cam_ = 0.; if (uTur == 4) { vec2 q = vDoku; // kabin camlari: egik kenarli bolge
    float k = min(min(q.y - .90, 1.215 - q.y), min(.95 - (q.y - .9) * 1.5 - q.x, q.x + 1.62 - (q.y - .9) * 1.2)); k = min(k, max(abs(q.x + .38) - .035, abs(n.x) - .5)); cam_ = smoothstep(0., fwidth(k) * 1.5, k) * step(n.y, .96); renk = mix(renk, vec3(.008, .010, .013), cam_); }
  vec3 L = uGunes, I = uGunesIsik, A = ortamIsik(n);
  vec3 lam = uLamba - vYer; float ld = dot(lam, lam); lam /= sqrt(ld); vec3 LI = uLambaIsik / (.25 + ld * 1.6); vec3 c;
  if (uTur == 1) { // su
    vec3 nw = acik(8) ? kirisik(n, vYer.xz, uT, uzak) : n; vec3 r = suYansimaYonu(V, nw), y = gok(r, 1.5);
    if (acik(8)) { vec4 m = texture(uYansi, gl_FragCoord.xy / uEkran + vec2(nw.x, nw.z * .6) * .10); y = mix(y, m.rgb, m.a); c = su(nw, V, L, I, y, A, vec3(.006, .035, .050), vec3(.02, .16, .15), vTepe, vKopuk, g); }
    else c = vec3(.03, .14, .22) * (A + I * max(dot(n, L), 0.) * .4 * g) * 2.;
  } else if (uTur == 4 && acik(16)) { puruz = mix(.38, .1, cam_); float metal = uAyar.y * (1. - cam_); vec3 r = reflect(-V, n); c = vernikli(renk, n, pul(n, vDoku, 420., .30 * (1. - cam_)), V, L, I, A, cevre(r, 0.), cevre(r, 4.), metal, puruz, 1., g, ao); }
  else if (uTur == 5 && acik(32)) { c = derialti(renk, uYayilma, n, V, L, I, A, uAyar.z, g, ao) + derialti(renk, uYayilma, n, V, lam, LI, vec3(0.), uAyar.z, 1., ao); vec3 h = normalize(L + V); c += I * pow(max(dot(n, h), 0.), 60.) * .25 * g * step(0., dot(n, L)); }
  else {
    float nl = max(dot(n, L), 0.), nv = max(dot(n, V), .03); vec3 h = normalize(L + V), f0 = mix(vec3(.04), renk, uAyar.y); vec3 F = fresnel3(f0, max(dot(V, h), 0.));
    c = renk * (1. - uAyar.y) * (I * nl * g / PPI + A * ao) + F * min(ggx(max(dot(n, h), 0.), nl, nv, max(puruz, .08)), 50.) * I * nl * g;
    c += renk * LI * max(dot(n, lam), 0.) / PPI;
    if (acik(8) || acik(64)) c += cevre(reflect(-V, n), puruz * 7.) * fresnelPuruz(f0, nv, puruz) * ao;
  }
  if (acik(4) && uPus > 0.) c = pus(c, uGoz, vYer, gok(vec3(-V.x, .03, -V.z), 2.), uPus, .03);
  if (uTur == 6) { vec4 q = acik(8) ? cam(n, V, cevre(reflect(-V, n), 0.) + I * pow(max(dot(n, normalize(L + V)), 0.), 900.) * 8. * g, uRenk, uAyar.z) : vec4(uRenk * .5, .5); O = q; return; }
  O = vec4(c, 1.);
}
