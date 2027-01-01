// 6. YUMUSAK GOLGE + KOSE KARARTMASI. Once gurultu.glsl.
// Golge haritasi: derinlik dokusu, NEAREST, karsilastirma KAPALI. Her sampler kendi birimine baglanir.
// c: isik uzayinda 0..1 konum (dik izdusum: gunes). yari: haritada 1 derinlik farkinin yaptigi yumusaklik (uv).
// ara/ornek: iyi 10/18, orta 6/10, dusuk 0/4 (0 = sabit yumusaklik). don: tane(gl_FragCoord.xy)
float yumusakGolge(highp sampler2D harita, vec3 c, float yari, float pay, int ara, int ornek, float don) {
  if (c.x <= 0. || c.y <= 0. || c.x >= 1. || c.y >= 1. || c.z >= 1.) return 1.;
  float px = 1. / float(textureSize(harita, 0).x), z = c.z - pay, rot = don * 6.2831853, pen = px * 2.;
  if (ara > 0) { // golgeyi yapan cisim ne kadar uzakta? uzaksa golge yumusar
    float top = 0., say = 0., R = max(yari * .15, px * 3.);
    for (int i = 0; i < ara; i++) { float a = rot + float(i) * 2.399963, r = sqrt((float(i) + .5) / float(ara)) * R; float b = textureLod(harita, c.xy + vec2(cos(a), sin(a)) * r, 0.).r; if (b < z) { top += b; say++; } }
    if (say < .5) return 1.; pen = clamp((c.z - top / say) * yari, px * 1.2, R * 1.5);
  }
  float isik = 0.;
  for (int i = 0; i < ornek; i++) { float a = rot + float(i) * 2.399963, r = sqrt((float(i) + .5) / float(ornek)) * pen; isik += step(z, textureLod(harita, c.xy + vec2(cos(a), sin(a)) * r, 0.).r); }
  return isik / float(ornek);
}
// Kose karartmasi: yari cozunurlukte, yalnizca ORTAM isigini carpar (dogrudan gunesi degil).
// iz: (1/P[0][0], 1/P[1][1], yakin, uzak)
float derinlikAc(float d, vec4 iz) { return iz.z * iz.w / (iz.w - d * (iz.w - iz.z)); }
// uv nokta ortasina oturtulur: yoksa derinlik ile konum tutmaz, duz zeminde serit cikar
vec3 gozYeri(highp sampler2D dt, vec2 uv, vec4 iz) { ivec2 b = textureSize(dt, 0), q = clamp(ivec2(floor(uv * vec2(b))), ivec2(0), b - 1); uv = (vec2(q) + .5) / vec2(b); float z = derinlikAc(texelFetch(dt, q, 0).r, iz); return vec3((uv * 2. - 1.) * iz.xy * z, -z); }
float koseKarartma(highp sampler2D dt, vec2 uv, vec4 iz, float yaricap, int ornek, vec2 nokta) {
  vec2 px = 1. / vec2(textureSize(dt, 0)); vec3 p = gozYeri(dt, uv, iz); if (-p.z > iz.w * .98) return 1.;
  vec3 r = gozYeri(dt, uv + vec2(px.x, 0), iz) - p, l = p - gozYeri(dt, uv - vec2(px.x, 0), iz), u = gozYeri(dt, uv + vec2(0, px.y), iz) - p, d = p - gozYeri(dt, uv - vec2(0, px.y), iz);
  vec3 n = normalize(cross(abs(r.z) < abs(l.z) ? r : l, abs(u.z) < abs(d.z) ? u : d)); // kenarda yakin komsu secilir, hale olmaz
  vec2 R = min(yaricap / (-p.z * iz.xy * 2.), vec2(.12)); ivec2 q = ivec2(nokta) & 3; float rot = float((q.x * 5 + q.y * 11) & 15) / 16. * 6.2831853, s = 0.;
  for (int i = 0; i < ornek; i++) {
    float a = rot + float(i) * 2.399963, m = (float(i) + .5) / float(ornek); vec3 v = gozYeri(dt, uv + vec2(cos(a), sin(a)) * R * m, iz) - p;
    float vv = dot(v, v), f = max(1. - vv / (yaricap * yaricap), 0.); s += f * f * max(dot(v, n) - .003 * -p.z, 0.) / sqrt(vv + 1e-4);
  }
  return clamp(1. - 5.5 * s / float(ornek), 0., 1.);
}
// 4x4 deseni silen yumusatma; derinligi farkli komsuyu katmaz
float aoYumusat(sampler2D ao, highp sampler2D dt, vec2 uv, vec4 iz) {
  vec2 px = 1. / vec2(textureSize(ao, 0)); float z = derinlikAc(textureLod(dt, uv, 0.).r, iz), s = 0., w = 0.;
  for (int y = -2; y < 2; y++) for (int x = -2; x < 2; x++) { vec2 q = uv + (vec2(x, y) + .5) * px; float k = max(0., 1. - abs(derinlikAc(textureLod(dt, q, 0.).r, iz) - z) / (.04 * z)) + 1e-3; s += texture(ao, q).r * k; w += k; }
  return s / w;
}
// En ucuz hali: zemine cizilen koyu leke. q: cismin merkezine gore -1..1. AO acamayan telefonda nesneyi yere oturtur.
float temasGolgesi(vec2 q, float yukseklik) { float d = length(q); return 1. - .75 * exp(-d * d * 3.5 / (1. + yukseklik * 2.)) / (1. + yukseklik * 3.); }
