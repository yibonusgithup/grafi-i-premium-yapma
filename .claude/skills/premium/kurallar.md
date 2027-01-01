# Ortak kurallar (her uzman ajan önce bunu okur)

## Kodu alma
- Kitaplıklar GLSL ES 3.00'dır; Android'de GLES 3.0, webde WebGL2 ile aynen çalışır. Başlık: `#version 300 es`, `precision highp float; precision highp int; precision highp sampler2D;`
- Önce gerekenler eklenir: `gurultu` → doku, dalga, golge, parcacik, son. `gurultu` + `yansima` → vernik. gokyuzu, yansima, derialti tek başına yeter.
- `doku`, `vernik` yalnızca parça gölgelendiricisine eklenir. Köşeye yalnızca `gurultu`, `dalga`, `parcacik`.
- Kod bu depodan projeye **kopyalanır**; uygulama bu depoya bağlı kalmaz. Yalnızca kullanılan dosyalar alınır.
- Three.js'te `ShaderMaterial({ glslVersion: GLSL3 })` ya da `onBeforeCompile` ile `#include <common>` ardına eklenir. Three.js'in hazırı varsa önce o kullanılır: `MeshPhysicalMaterial` (clearcoat, transmission), `UnrealBloomPass`, `OutputPass`, `Sky`, ton için `ACESFilmicToneMapping` ya da `AgXToneMapping`. Hazır köşe karartma geçişi sürüme göre bulunmayabilir; yoksa `golge.glsl` kullanılır.
- Canvas/Compose ekranında: doku ve gökyüzü bir kez resme çizilir; API 33 ve üstünde `RuntimeShader` (AGSL) kullanılabilir ama dili farklıdır, `uint` ve `textureLod` yoktur, çevrilmesi gerekir.

## Çizim sırası
gölge haritası → derinlik → köşe karartması (yarı boy) → su varsa ayna → sahne HDR → saydamlar → parçacık → parlama → son geçiş → arayüz.
Tam çalışan örnek bu deponun `deneme/motor.mjs` dosyasındadır.

## Renk
- Işık hesabı doğrusal renkte yapılır; sRGB'ye yalnızca `bitir()` çevirir. İki kez çevirme, hiç çevirmeme: ikisi de premium görünümü bozar.
- HDR hedef `GL_RGBA16F`; `EXT_color_buffer_half_float`, `EXT_color_buffer_float` ya da GLES 3.2 yoksa çizilemez. O zaman `GL_RGB10_A2` ve `sikistir()/ac()`.
- Kenar yumuşatma: HDR hedefe çizince ekranın MSAA'sı işlemez. 4 örnekli renderbuffer'a çizilip `glBlitFramebuffer` ile indirilir.

## Hız
- Hedef 60 kare = 16,7 ms, bütün sahne için. Orta telefonda grafik payı 10 ms'yi aşmasın.
- Pahalı ve değişmeyen her şey (doku, gökyüzü) bir kez pişirilir. Sahne duruyorsa çizim de durur.
- `Kalite` basamakları bağlanır; her ajan kendi etkisinin en hafif hâlini de kurar.

## Bilinen tuzaklar (yanlışı → doğrusu)
- Her sampler, kullanılmasa da kendi birimine bağlanır; aynı birimde iki tür doku varsa hiçbir şey çizilmez.
- Yarı çözünürlükte derinlik kenardan okundu, düz zemin şerit şerit oldu → Derinlik nokta ortasından `texelFetch` ile okunur.
- Parlak pus kanal kanal kısıldı, renk yeşile döndü → Parlaklık bütün kanallar aynı sayıyla çarpılarak kısılır.
- Pürüzlü zemin eğik bakınca beyazladı → Çevre yansımasında `fresnelPuruz` kullanılır.
- Kesitten kurulan gövdenin yüzeyleri içe döndü, sayısal deneme geçti → Ekran görüntüsüne bakılır; ışığın üstten geldiği görülür.
- İki köşesi üst üste gelen dörtgende yön sıfır çıktı → Yön köşegenlerden hesaplanır (`Ag.yuz`).
- Ağ 65535 köşeyi geçti → Parçalara bölünür.
- Parlama arayüzün üstüne de uygulandı, yazı bulanıklaştı → Arayüz son geçişten sonra çizilir.

## Teslim
Kısa yaz: ne değişti (dosyalar), hangi ayar neyi yapar, ölçülen kare süresi, bakılan ekran görüntüsü, kalan eksik. Denemediğini denedim deme.
