// 10. PARLAMA + SINEMATIK TON. Once gurultu.glsl (tane). Sahne HDR dokuya (RGBA16F) cizilmis olmali.
// RGBA16F'ye cizemeyen telefonda GL_RGB10_A2 kullan: yazarken sikistir(), okurken ac().
vec3 sikistir(vec3 c) { return sqrt(c / (1. + c)); }
vec3 ac(vec3 c) { c *= c; return c / max(1. - c, 1e-3); }
float parlaklik(vec3 c) { return dot(c, vec3(.2126, .7152, .0722)); }
// Yalnizca cok parlak yer gecer; esik yumusaktir, kare kare yanip sonmez
vec3 parlakSec(vec3 c, float esik) { float l = max(max(c.r, c.g), c.b), d = esik * .5, y = clamp(l - esik + d, 0., 2. * d); y = y * y / (4. * d + 1e-4); return min(c, 60.) * max(y, l - esik) / max(l, 1e-4); }
// Kucultme (yarisina): 5 okuma. ilk: tek parlak nokta titremesin diye agirlikli ortalama
vec3 kucult(sampler2D t, vec2 uv, bool ilk, float esik) {
  vec2 p = 1. / vec2(textureSize(t, 0)); vec3 s = vec3(0.); float w = 0.; vec2 o[5] = vec2[5](vec2(0), vec2(-1, -1), vec2(1, -1), vec2(-1, 1), vec2(1, 1));
  for (int i = 0; i < 5; i++) { vec3 c = texture(t, uv + o[i] * p).rgb; if (ilk) c = parlakSec(c, esik); float k = i == 0 ? 4. : 1.; if (ilk) k /= 1. + parlaklik(c); s += c * k; w += k; }
  return s / w;
}
// Buyutme: 8 okuma. Her basamak bir ustune toplanir (GL_ONE, GL_ONE)
vec3 buyut(sampler2D t, vec2 uv) {
  vec2 p = .5 / vec2(textureSize(t, 0)); return (texture(t, uv + vec2(-2, 0) * p).rgb + texture(t, uv + vec2(2, 0) * p).rgb + texture(t, uv + vec2(0, -2) * p).rgb + texture(t, uv + vec2(0, 2) * p).rgb
    + 2. * (texture(t, uv + vec2(-1, 1) * p).rgb + texture(t, uv + vec2(1, 1) * p).rgb + texture(t, uv + vec2(-1, -1) * p).rgb + texture(t, uv + vec2(1, -1) * p).rgb)) / 12.;
}
// Film tonu (ACES yaklasimi, Hill): parlak yer yanmaz, renk doygunlugu dogal solar. Girdi ve cikti dogrusal.
vec3 filmTonu(vec3 c) {
  c = vec3(dot(c, vec3(.59719, .35458, .04823)), dot(c, vec3(.07600, .90834, .01566)), dot(c, vec3(.02840, .13383, .83777)));
  c = (c * (c + .0245786) - .000090537) / (c * (.983729 * c + .4329510) + .238081);
  return clamp(vec3(dot(c, vec3(1.60475, -.53108, -.07367)), dot(c, vec3(-.10208, 1.10813, -.00605)), dot(c, vec3(-.00327, -.07276, 1.07602))), 0., 1.);
}
vec3 srgb(vec3 c) { return mix(c * 12.92, 1.055 * pow(max(c, 1e-5), vec3(1. / 2.4)) - .055, step(.0031308, c)); }
// Son gecis. pozlama: sahneye gore .5-2. kenar: 0..0.4 kenar loslugu. Arayuz (yazi, dugme) bundan SONRA cizilir.
vec3 bitir(vec3 hdr, vec3 parlama, float parlamaGuc, float pozlama, float kenar, vec2 uv, vec2 nokta) {
  vec2 q = uv - .5; vec3 c = (hdr + parlama * parlamaGuc) * pozlama * (1. - kenar * smoothstep(.15, .75, dot(q, q) * 1.6));
  return srgb(filmTonu(c)) + (tane(nokta) - .5) / 255.;
}
