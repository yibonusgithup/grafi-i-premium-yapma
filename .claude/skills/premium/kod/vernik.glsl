// 7. PARLAK VERNIK (araba boyasi, cilali ahsap). Once gurultu.glsl ve yansima.glsl.
// Yalnizca PARCA golgelendiricisine eklenir (fwidth kose golgelendiricisinde yoktur).
float ggx(float nh, float nl, float nv, float puruz) { float a = puruz * puruz, a2 = a * a, d = nh * nh * (a2 - 1.) + 1., k = (puruz + 1.) * (puruz + 1.) / 8.; return a2 / (PPI * d * d) / (4. * (nl * (1. - k) + k) * (nv * (1. - k) + k)); }
// Metalik boyadaki pullar: pul yonunu hafif oynatir. uzakta solmali, yoksa kaynasir.
vec3 pul(vec3 n, vec2 uv, float siklik, float guc) { float w = fwidth(uv.x) + fwidth(uv.y); vec2 h = floor(uv * siklik); return normalize(n + (vec3(rast(h), rast(h + 31.), rast(h + 77.)) - .5) * guc * smoothstep(.9, .2, w * siklik)); }
// Iki katman: altta metalik boya, ustte duz ve keskin vernik. Vernigin yansittigi isik alttakinden eksilir.
// yansimaNet: cevrenin keskin okunusu, yansimaBulanik: bulanik okunusu (ust mip). ao: kose karartmasi
vec3 vernikli(vec3 boya, vec3 n, vec3 nPul, vec3 v, vec3 l, vec3 isik, vec3 ortam, vec3 yansimaNet, vec3 yansimaBulanik, float metal, float puruz, float vernik, float golge, float ao) {
  vec3 h = normalize(l + v); float nl = max(dot(n, l), 0.), nv = max(dot(n, v), .03), vh = max(dot(v, h), 0.);
  float pl = max(dot(nPul, l), 0.), pv = max(dot(nPul, v), .03), ph = max(dot(nPul, h), 0.);
  vec3 egik = mix(boya * .45, boya, pow(nv, .7)); // yandan koyulasan iki tonlu boya
  vec3 f0 = mix(vec3(.04), egik, metal), F = fresnel3(f0, vh);
  vec3 alt = (egik * (1. - metal) / PPI * (1. - F) + F * ggx(ph, pl, pv, puruz)) * isik * pl * golge + ortam * egik * (1. - metal) * ao + yansimaBulanik * fresnelPuruz(f0, nv, puruz) * ao;
  float Fv = fresnel(.04, nv) * vernik, Fi = fresnel(.04, vh) * vernik;
  vec3 ust = isik * nl * golge * min(ggx(max(dot(n, h), 0.), nl, nv, .06), 400.) * Fi + yansimaNet * Fv * mix(1., ao, .5);
  return alt * (1. - Fv) + ust;
}
