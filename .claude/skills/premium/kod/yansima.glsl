// 5. EGIK BAKINCA ARTAN YANSIMA (su, cam). f0: su .02, cam .04, cila .05, altin/krom kendi rengi.
float fresnel(float f0, float nv) { float x = 1. - clamp(nv, 0., 1.), x2 = x * x; return f0 + (1. - f0) * x2 * x2 * x; }
vec3 fresnel3(vec3 f0, float nv) { float x = 1. - clamp(nv, 0., 1.), x2 = x * x; return f0 + (1. - f0) * x2 * x2 * x; }
// Cevre yansimasinda puruzlu yuzey egik bakinca bile ayna olmaz; bunsuz uzak zemin beyazlar.
vec3 fresnelPuruz(vec3 f0, float nv, float puruz) { float x = 1. - clamp(nv, 0., 1.), x2 = x * x; return f0 + max(vec3(1. - puruz) - f0, 0.) * x2 * x2 * x; }
// Bakis suyun altina dusen yonu ters cevirir: alcak acida yansima yukariyi gostermeli.
vec3 suYansimaYonu(vec3 v, vec3 n) { vec3 r = reflect(-v, n); r.y = abs(r.y) + .01; return normalize(r); }
// v: goze dogru, gunes: gunese dogru, yansiyan: suYansimaYonu'ndan okunan gokyuzu, tepe: dalga yuksekligi 0..1
vec3 su(vec3 n, vec3 v, vec3 gunes, vec3 gunesIsik, vec3 yansiyan, vec3 ortam, vec3 derin, vec3 sig, float tepe, float kopuk, float golge) {
  float nv = max(dot(n, v), .02), F = fresnel(.02, nv); vec3 h = normalize(v + gunes);
  float s = pow(max(dot(n, h), 0.), 420.) * 9.; // gunes piriltisi
  float gec = pow(max(dot(v, -normalize(gunes + n * .35)), 0.), 3.) * tepe; // dalga sirtindan gecen isik
  vec3 govde = derin * ortam + sig * (gunesIsik * (.06 * max(gunes.y, 0.) * golge + .35 * gec * golge) + ortam * .25 * tepe);
  vec3 c = mix(govde, yansiyan, F) + gunesIsik * s * golge * F * 12.;
  return mix(c, (ortam + gunesIsik * max(dot(n, gunes), 0.) * golge * .6) * .75, kopuk * .8);
}
// Cam: carpilmis alfa doner (glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA)). Parlak yansima saydam camda da kaybolmaz.
vec4 cam(vec3 n, vec3 v, vec3 yansiyan, vec3 boya, float saydamsizlik) { float F = fresnel(.04, abs(dot(n, v))); return vec4(boya * saydamsizlik * (1. - F) + yansiyan * F, mix(saydamsizlik, 1., F)); }
