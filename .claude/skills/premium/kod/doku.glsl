// 2. KODLA KAPLAMA. Once gurultu.glsl. uv 0..1 = bir karo; kenarlari dikissiz doser.
// Yalnizca PARCA golgelendiricisine eklenir (dFdx kose golgelendiricisinde yoktur).
// Her karede degil, acilista bir kez dokuya pisirilir (bkz. ajan dosyasi).
struct Yuzey { vec3 renk; float puruz; float yukseklik; }; // renk dogrusal (linear)

// Yontulmus tas duvar. sira: karodaki tas sirasi (cift sayi)
Yuzey tas(vec2 uv, float sira) {
  vec2 per = vec2(sira * .5, sira), q = uv * per;
  q += (vec2(fbm(uv * 8., vec2(8.), 3), fbm(uv * 8. + 31., vec2(8.), 3)) - .5) * .16;
  float y = floor(q.y); q.x += .5 * mod(y, 2.) + (rast(vec2(3., mod(y, per.y))) - .5) * .3;
  vec2 h = vec2(floor(q.x), y), f = fract(q), id = mod(h, per);
  vec2 kenar = min(f, 1. - f) * vec2(2., 1.); float k = min(kenar.x, kenar.y);
  float govde = smoothstep(.02, .16, k), ince = fbm(uv * 24., vec2(24.), 5), iri = fbm(uv * 6. + 9., vec2(6.), 4);
  float ton = rast(id + 5.), sicak = rast(id + 71.);
  vec3 c = mix(vec3(.30, .27, .23), vec3(.52, .46, .38), ton); c = mix(c, c * vec3(1.12, .96, .80), sicak);
  c *= .55 + .9 * ince; c *= .8 + .4 * iri;
  float cukur = smoothstep(.62, .75, fbm(uv * 40., vec2(40.), 3)); c *= 1. - .35 * cukur;
  vec3 harc = vec3(.20, .18, .16) * (.6 + .8 * ince);
  return Yuzey(mix(harc, c, govde), mix(.97, .78 + .15 * ince, govde), govde * (.55 + .18 * ton + .30 * ince - .10 * cukur) + .12 * ince);
}

// Yan yana ahsap tahtalar; damar uv.y boyunca uzar. tahta: karodaki tahta sayisi
Yuzey ahsap(vec2 uv, float tahta) {
  float x = uv.x * tahta, n = mod(floor(x), tahta), f = fract(x), kay = floor(rast(vec2(n, 2.)) * 64.);
  vec2 p = vec2(uv.x * tahta, uv.y);
  float egri = fbm(vec2(p.x * 1.5, p.y * 3.) + vec2(0., kay), vec2(tahta * 1.5, 3.), 3);
  float halka = .5 + .5 * sin((f * 5. + egri * 9. + rast(vec2(n, 9.)) * 7.) * 6.2831853 * .55);
  float lif = fbm(vec2(p.x * 40., p.y * 4. + kay), vec2(tahta * 40., 4.), 4);
  float gozenek = smoothstep(.60, .72, gurultu(vec2(p.x * 60., p.y * 10. + kay), vec2(tahta * 60., 10.)));
  vec3 c = mix(vec3(.17, .070, .028), vec3(.44, .225, .095), .20 + .45 * halka + .35 * lif);
  c *= .75 + .5 * rast(vec2(n, 4.)); c *= 1. - .45 * gozenek;
  float k = min(f, 1. - f), ara = smoothstep(.008, .035, k); c *= .15 + .85 * ara;
  return Yuzey(c, .42 + .25 * lif + .15 * gozenek, ara * (.8 + .12 * lif - .15 * gozenek));
}

// Damarli mermer
Yuzey mermer(vec2 uv) {
  vec2 w = vec2(fbm(uv * 4., vec2(4.), 5), fbm(uv * 4. + 17., vec2(4.), 5)) - .5;
  float a = abs(fbm(uv * 3. + w * 2.2, vec2(3.), 5) - .5), b = abs(fbm(uv * 7. + w * 3., vec2(7.), 4) - .5);
  float damar = 1. - smoothstep(0., .05, a), ince = 1. - smoothstep(0., .03, b);
  vec3 c = mix(vec3(.80, .78, .75), vec3(.62, .61, .61), fbm(uv * 5. + w, vec2(5.), 4));
  c = mix(c, vec3(.20, .21, .23), damar * .65); c = mix(c, vec3(.38, .35, .31), ince * .30);
  return Yuzey(c, .16 + .08 * damar, .5);
}

// Pisirilmis yukseklikten (alfa kanali) teget uzayi yonu; ikinci pisirmede bir kez hesaplanir.
vec3 yukseklikYonu(sampler2D t, vec2 uv, vec2 px, float guc) {
  float l = texture(t, uv - vec2(px.x, 0)).a, r = texture(t, uv + vec2(px.x, 0)).a;
  float d = texture(t, uv - vec2(0, px.y)).a, u = texture(t, uv + vec2(0, px.y)).a;
  return normalize(vec3((l - r) * guc, (d - u) * guc, 1.));
}
// Teget verisi olmayan modelde yuzey yonunu dokuyla bukme (turevle)
vec3 yuzeyYonu(vec3 n, vec3 yer, vec2 uv, vec3 t) {
  vec3 a = dFdx(yer), b = dFdy(yer); vec2 c = dFdx(uv), d = dFdy(uv);
  vec3 e = cross(b, n), f = cross(n, a), T = e * c.x + f * d.x, B = e * c.y + f * d.y;
  float m = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-20)); return normalize(mat3(T * m, B * m, n) * t);
}
