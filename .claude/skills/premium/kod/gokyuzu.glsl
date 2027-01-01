// 4. GERCEKCI GOKYUZU. Tek baslarina yeter. Olcu km, y yukari, gunes: gunese dogru birim yon.
// gokyuzu() pahalidir: kucuk bir dokuya (256x128) yalnizca gunes yer degistirince cizilir, ekranda o doku okunur.
const vec3 RAY = vec3(.005802, .013558, .0331), OZON = vec3(.00065, .001881, .000085); const float MIE = .003996, DUNYA = 6371., HAVA = 6471.;
float cikis_(vec3 o, vec3 d, float r) { float b = dot(o, d), c = dot(o, o) - r * r, h = b * b - c; return h < 0. ? -1. : -b + sqrt(h); }
float giris_(vec3 o, vec3 d, float r) { float b = dot(o, d), c = dot(o, o) - r * r, h = b * b - c; return h < 0. ? -1. : -b - sqrt(h); }
vec3 yogun_(float h) { h = max(h, 0.); return vec3(exp(-h / 8.), exp(-h / 1.2), max(0., 1. - abs(h - 25.) / 15.)); }
vec3 sonme_(vec3 d) { return exp(-(RAY * d.x + MIE * 1.11 * d.y + OZON * d.z)); }
vec3 gunesGecirgen(vec3 o, vec3 g) { // o: dunya merkezinden konum
  if (giris_(o, g, DUNYA) > 0.) return vec3(0.);
  float L = cikis_(o, g, HAVA) / 8.; vec3 d = vec3(0.);
  for (int i = 0; i < 8; i++) d += yogun_(length(o + g * (float(i) + .5) * L) - DUNYA) * L;
  return sonme_(d);
}
// Yerdeki gunes isiginin rengi: gunes alcaldikca kendiliginden turunculasir.
vec3 gunesRengi(vec3 g) { return gunesGecirgen(vec3(0., DUNYA + .05, 0.), normalize(vec3(g.x, max(g.y, .005), g.z))); }
vec3 gokyuzu(vec3 yon, vec3 g) {
  yon = normalize(vec3(yon.x, max(yon.y, .002), yon.z)); vec3 o = vec3(0., DUNYA + .05, 0.), d = vec3(0.), R = vec3(0.), M = vec3(0.);
  float L = cikis_(o, yon, HAVA), onceki = 0., mu = dot(yon, g);
  for (int i = 0; i < 20; i++) {
    float u = float(i + 1) / 20., s = L * u * u, ds = s - onceki; vec3 p = o + yon * (onceki + ds * .5); onceki = s; // sik ornek gozun yakininda
    vec3 y = yogun_(length(p) - DUNYA) * ds; vec3 T = sonme_(d + y * .5) * gunesGecirgen(p, g); d += y; R += T * y.x; M += T * y.y;
  }
  float fr = .0596831 * (1. + mu * mu), G = .8, fm = .1193662 * (1. - G * G) * (1. + mu * mu) / ((2. + G * G) * pow(max(1. + G * G - 2. * G * mu, 1e-4), 1.5));
  vec3 cok = (RAY * R + MIE * M) * .055; // tek sacilmanin eksik biraktigi dolayli isik
  return 20. * (RAY * R * fr + MIE * M * fm + cok);
}
vec3 gunesDiski(vec3 yon, vec3 g) { float m = dot(normalize(yon), g); return gunesRengi(g) * (smoothstep(.99990, .99996, m) * 120. + pow(max(m, 0.), 900.) * 2.); }
// Gokyuzu dokusunun adresleri; ufuk cevresine daha cok nokta duser.
vec2 gokUV(vec3 y) { y = normalize(y); return vec2(atan(y.z, y.x) / 6.2831853 + .5, sqrt(clamp(y.y, 0., 1.))); }
vec3 gokYon(vec2 uv) { float y = uv.y * uv.y, r = sqrt(max(0., 1. - y * y)), a = (uv.x - .5) * 6.2831853; return vec3(cos(a) * r, y, sin(a) * r); }
// Uzaktaki pus: ufuk = gokyuzu dokusunun o yondeki ufuk rengi. Parlakligi rengi bozmadan 1.6'da kisilir, yoksa gunesin onundeki yakin cisim bogulur. yogunluk 1/birim, yukseldikce azalir.
vec3 pus(vec3 c, vec3 goz, vec3 p, vec3 ufuk, float yogunluk, float azalma) {
  ufuk *= min(1., 1.6 / max(max(ufuk.r, ufuk.g), max(ufuk.b, 1e-3))); vec3 v = p - goz; float dy = v.y * azalma, k = abs(dy) < 1e-3 ? 1. : (1. - exp(-dy)) / dy;
  return mix(ufuk, c, exp(-length(v) * yogunluk * exp(-max(goz.y, 0.) * azalma) * clamp(k, 0., 20.)));
}
