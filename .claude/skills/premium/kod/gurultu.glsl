// ORTAK: rastgelelik ve gurultu. Diger dosyalardan once eklenir.
// sin() tabanli karma bazi telefonlarda serit yapar; burada tam sayi karma kullanilir. highp gerekir.
const float PPI = 3.14159265;
uint karma(uvec2 p) { p *= uvec2(1597334673u, 3812015801u); uint h = (p.x ^ p.y) * 1597334673u; h ^= h >> 15; h *= 2246822519u; return h ^ (h >> 13); }
float rast(vec2 hucre) { return float(karma(uvec2(ivec2(floor(hucre)))) >> 8) / 16777215.; }
float rast1(float id, float tohum) { return rast(vec2(id, tohum * 131. + 7.)); }
// Ekran noktasina gore sabit desen; ornekleri dondurmek ve renk seritlerini dagitmak icin.
float tane(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(.06711056, .00583715)))); }

vec2 egim_(vec2 c, vec2 per) { float a = rast(mod(c, per)) * 6.2831853; return vec2(cos(a), sin(a)); }
// Egimli gurultu, 0..1. per: kac hucrede bir tekrar edecegi (doku kenarsiz dosensin diye tam sayi).
float gurultu(vec2 p, vec2 per) {
  vec2 i = floor(p), f = p - i, u = f * f * f * (f * (f * 6. - 15.) + 10.);
  float a = dot(egim_(i, per), f), b = dot(egim_(i + vec2(1, 0), per), f - vec2(1, 0));
  float c = dot(egim_(i + vec2(0, 1), per), f - vec2(0, 1)), d = dot(egim_(i + vec2(1, 1), per), f - vec2(1, 1));
  return .5 + .7 * mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}
float fbm(vec2 p, vec2 per, int oktav) {
  float s = 0., g = .5, t = 0.;
  for (int i = 0; i < oktav; i++) { s += g * gurultu(p, per); t += g; g *= .5; p *= 2.; per *= 2.; }
  return s / t;
}
// x: en yakin merkeze uzaklik, y: hucre sinirina yakinlik (0 = sinir), z: hucrenin rastgele sayisi
vec3 hucreler(vec2 p, vec2 per) {
  vec2 i = floor(p), f = p - i; float a = 9., b = 9., id = 0.;
  for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
    vec2 o = vec2(x, y), c = mod(i + o, per); vec2 m = vec2(rast(c), rast(c + 57.)) * .8 + .1;
    float d = length(o + m - f); if (d < a) { b = a; a = d; id = rast(c + 113.); } else b = min(b, d);
  }
  return vec3(a, b - a, id);
}
