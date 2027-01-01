// 8. ISIGIN ICINE ISLEMESI (ten, mum, yaprak, buz, lokum). Tek basina yeter.
// yayilma: her rengin ne kadar icerden cikacagi. ten (1,.35,.2), mum (1,.65,.35), yaprak (.35,.9,.1)
// incelik: 1 = ince ve isik geciren yer (kulak, yaprak, mum ucu), 0 = kalin. golge: yumusakGolge sonucu
vec3 derialti(vec3 renk, vec3 yayilma, vec3 n, vec3 v, vec3 l, vec3 isik, vec3 ortam, float incelik, float golge, float ao) {
  float nl = dot(n, l); vec3 w = yayilma * .45;
  vec3 yay = max((vec3(nl) + w) / ((1. + w) * (1. + w)), 0.); // isik sinirindan oteye tasar, uzun dalga (kirmizi) daha cok
  vec3 g = mix(vec3(golge), vec3(1.), yayilma * .25);
  float gecen = pow(clamp(dot(v, -normalize(l + n * .35)), 0., 1.), 3.) + .18; // arkadan gelen isik
  return renk * (isik * yay * g / 3.14159265 + isik * yayilma * gecen * incelik * .9 + ortam * mix(vec3(ao), vec3(1.), yayilma * .3));
}
