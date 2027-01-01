// 3. YUZEYI OYNATMA (kose golgelendiricisinde). Once gurultu.glsl. y yukari, olcu metre.
// Denizdeki 5 dalga: yon.xy, dalga boyu, diklik. Diklikler toplami 1'i gecerse yuzey kendi icine girer.
// Ayni sayilar Modelleme.kt / modelleme.mjs icindeki dalgaYukseklik'te de durur; biri degisirse oteki de degisir.
const vec4 DALGA[5] = vec4[5](vec4(.80, .60, 23., .20), vec4(.96, -.28, 13.7, .17), vec4(.28, .96, 8.3, .15), vec4(-.60, .80, 4.9, .12), vec4(.98, .20, 2.9, .10));
void deniz(vec2 p, float t, float guc, out vec3 yer, out vec3 n, out float kopuk) {
  yer = vec3(p.x, 0., p.y); vec3 tx = vec3(1, 0, 0), tz = vec3(0, 0, 1);
  for (int i = 0; i < 5; i++) {
    vec2 d = DALGA[i].xy; float k = 6.2831853 / DALGA[i].z, q = DALGA[i].w * guc, f = k * dot(d, p) - sqrt(9.81 * k) * t, s = sin(f), c = cos(f);
    yer += vec3(d.x * c, s, d.y * c) * (q / k);
    tx += vec3(-d.x * d.x * s, d.x * c, -d.x * d.y * s) * q; tz += vec3(-d.x * d.y * s, d.y * c, -d.y * d.y * s) * q;
  }
  n = normalize(cross(tz, tx)); kopuk = smoothstep(.62, .30, tx.x * tz.z - tx.z * tz.x);
}
// Parca golgelendiricisinde ince kirisik: agin gosteremedigi kucuk dalgalar. uzaklikla solar, yoksa ufuk titrer.
vec3 kirisik(vec3 n, vec2 p, float t, float uzak) {
  const vec2 P = vec2(4096.); vec2 a = p * 1.3 + vec2(t * .5, t * .3), b = p * 2.9 - vec2(t * .4, -t * .6); const float e = .06;
  float h = gurultu(a, P) + .5 * gurultu(b, P), hx = gurultu(a + vec2(e * 1.3, 0), P) + .5 * gurultu(b + vec2(e * 2.9, 0), P), hz = gurultu(a + vec2(0, e * 1.3), P) + .5 * gurultu(b + vec2(0, e * 2.9), P);
  return normalize(n + vec3(h - hx, 0., h - hz) * (.12 / e) * exp(-uzak * .018));
}
// Direge x=0'dan bagli bayrak. uv 0..1; donen: yerel konum (z: savrulma)
vec3 bayrak(vec2 uv, float t, vec2 boy, float ruzgar) {
  float x = uv.x, k = x * (1.2 - .2 * uv.y);
  float z = (sin(x * 7. - t * 5. * ruzgar + uv.y * 1.3) * .17 + sin(x * 13. - t * 8.3 * ruzgar - uv.y * 2.) * .05) * k;
  return vec3((x - .07 * x * x) * boy.x, uv.y * boy.y - (.06 + .10 * (1. - ruzgar)) * x * x * boy.x, z * boy.x);
}
// Sirtli arazi yuksekligi, 0..1 dolayi
float arazi(vec2 p) {
  const vec2 P = vec2(4096.); float s = 0., g = .55, w = 1.; p += 2048.;
  for (int i = 0; i < 6; i++) { float r = 1. - abs(gurultu(p, P) * 2. - 1.) * 1.35; r = max(r, 0.); r *= r; s += r * g * w; w = clamp(r * 1.6, 0., 1.); g *= .5; p = mat2(1.6, 1.2, -1.2, 1.6) * p; }
  return s;
}
vec3 araziYonu(vec2 p, float e, float olcek) { float h = arazi(p); return normalize(vec3(h - arazi(p + vec2(e, 0)), e / olcek, h - arazi(p + vec2(0, e)))); }
