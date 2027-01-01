// 9. PARCACIK. Kose golgelendiricisinde calisir, islemciye yuk binmez, bellekte veri tutulmaz. Once gurultu.glsl.
// glDrawArraysInstanced(GL_TRIANGLE_STRIP, 0, 4, adet); kose: vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2. - 1.
struct Parca { vec3 yer; vec3 hiz; float boy; float omur; float isi; float tohum; }; // omur 0..1; <0 ya da >1 ise cizme (boy 0)
Parca duman(int id, float t, vec3 ruzgar) {
  float i = float(id), sure = 3.5 + 2. * rast1(i, 1.), z = t / sure + rast1(i, 2.), tur = floor(z), o = z - tur, s = i + tur * 977., a = rast1(s, 3.) * 6.2831853, y = o * sure;
  vec3 v = ruzgar * (.4 + .6 * o) + vec3(0., 1.5 * (1. - .45 * o), 0.); vec3 p = vec3(cos(a), 0., sin(a)) * .14 * sqrt(rast1(s, 4.)) + v * y;
  p += vec3(sin(y * 1.7 + a), .3 * sin(y * 2.3 + a * 2.), cos(y * 1.3 + a)) * .28 * o; return Parca(p, v, .22 + 1.35 * o, o, 0., rast1(s, 5.));
}
// kutu: kameranin cevresindeki yagmur alani (yarim boylar). kamerayla birlikte tasinir ama damla dunyada sabit duser
Parca yagmur(int id, float t, vec3 goz, vec3 kutu, vec3 ruzgar) {
  float i = float(id); vec3 v = vec3(ruzgar.x, -9. - 3. * rast1(i, 4.), ruzgar.z), p = vec3(rast1(i, 1.), rast1(i, 2.), rast1(i, 3.)) * 2. * kutu + v * t;
  return Parca(goz + mod(p - goz, 2. * kutu) - kutu, v, .012, .5, 0., rast1(i, 5.));
}
Parca kivilcim(int id, float t, float guc) {
  float i = float(id), sure = .7 + .9 * rast1(i, 1.), z = t / sure + rast1(i, 2.), tur = floor(z), o = z - tur, s = i + tur * 977., a = rast1(s, 3.) * 6.2831853, y = o * sure, e = .25 + .75 * rast1(s, 4.);
  vec3 v0 = vec3(cos(a) * (1. - e * .6), 1.3 * e, sin(a) * (1. - e * .6)) * guc, v = v0 - vec3(0., 9.81 * y, 0.); return Parca(v0 * y - vec3(0., 4.905 * y * y, 0.), v, .014, o, 1. - o * .8, rast1(s, 5.));
}
// t: patlamadan beri gecen saniye. Ilk ucte biri alev, kalani duman
Parca patlama(int id, float t, float guc) {
  float i = float(id), sure = .9 + 1.4 * rast1(i, 1.), o = t / sure; if (t < 0. || o > 1.) return Parca(vec3(0.), vec3(0.), 0., 2., 0., 0.);
  float c = rast1(i, 2.) * 2. - .7, a = rast1(i, 3.) * 6.2831853, h = guc * (.35 + .65 * rast1(i, 4.)); c = min(c, 1.); float r = sqrt(max(0., 1. - c * c));
  vec3 d = vec3(cos(a) * r, c, sin(a) * r), p = d * h * (1. - exp(-4. * t)) / 4. + vec3(0., .55 * t * t, 0.); return Parca(p, d * h * exp(-4. * t), guc * (.05 + .13 * sqrt(o)), o, exp(-4.5 * o), rast1(i, 5.));
}
// Kameraya bakan kare. uzat > 0: hiz yonunde cizgi (yagmur, kivilcim)
vec3 kare(Parca p, vec2 kose, vec3 sag, vec3 yukari, vec3 goz, float uzat) {
  if (uzat > 0.) { vec3 y = normalize(p.hiz), k = normalize(cross(y, goz - p.yer)); return p.yer + k * kose.x * p.boy - y * (kose.y * .5 + .5) * length(p.hiz) * uzat; }
  float a = p.tohum * 6.2831853 + p.omur * (p.tohum - .5) * 2.; return p.yer + (sag * (cos(a) * kose.x - sin(a) * kose.y) + yukari * (sin(a) * kose.x + cos(a) * kose.y)) * p.boy;
}
// --- parca golgelendiricisi ---
// Isi 0..1 -> atesin rengi (HDR; parlama icin 1'i asar)
vec3 atesRengi(float i) { return vec3(5.5, 1.5, .22) * pow(i, 1.3) + vec3(3., 3.4, 1.8) * smoothstep(.45, 1., i); }
// q: -1..1. Yumusak ve yirtik duman; donen saydamsizlik
float dumanSekli(vec2 q, float tohum, float omur) { float d = length(q); vec2 p = q * 1.6 + tohum * 40.; float n = fbm(p + 8., vec2(256.), 4); return smoothstep(1., .15, d + (n - .5) * 1.5) * smoothstep(0., .08, omur) * pow(max(1. - omur, 0.), 1.4); }
// Cisme girdigi yerde keskin cizgi olmasin: sahneUzak - parcaUzak, metre
float yumusakKesisme(float fark, float pay) { return clamp(fark / pay, 0., 1.); }
