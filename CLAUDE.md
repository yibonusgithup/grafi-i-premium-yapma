# Premium grafik ajanları
Uygulama ve oyunları daha kaliteli göstermek için on uzman ajan, bir yönetici ve denenmiş ortak kod.

- Kullanıcı "premium" derse `premium` becerisi çalışır (`.claude/skills/premium/SKILL.md`), gereken ajanları (`.claude/agents/premium-*.md`) o seçer.
- Bu depo bir uygulama değildir. Uygulamalar kendi depolarındadır; gereken kod oraya kopyalanır.

## Kararlar
- On tekniğin hepsi birden kullanılmaz; sahneye göre genelde 3-5 tanesi seçilir. 3D sahnenin temeli gölge (6) ve son geçiştir (10).
- Kod tek dilde tutulur: GLSL ES 3.00. Aynı dosya Android GLES 3.0'da ve WebGL2'de çalışır.
- Model ve hız koruması Kotlin ve JS olarak iki kopyadır; birini değiştiren ötekini de değiştirir, `deneme/esitlik.sh` denetler.
- Dışarıdan model, doku ya da kütüphane alınmaz; her şey hesapla üretilir.
- Ajanlar sırayla çalışır, çünkü aynı gölgelendiriciyi değiştirirler.
- Kod adları Türkçe ve ASCII'dir; açıklama belgeleri Türkçe harflidir.

## Deneme (değişiklikten sonra)
- `node deneme/model.mjs`: modellerin yönü, hacmi ve hız korumasının kararları.
- `node deneme/dene.mjs [ad]`: bütün kitaplıkları derler, sahneleri çizer, `deneme/resim/` altına koyar. Playwright ve Chromium ister. **"TAMAM" yazması yetmez, resimlere bakılır.**
- `KOTLINC=... deneme/esitlik.sh`: Kotlin ve JS aynı sonucu veriyor mu.
- Çizimler bilgisayarda yapılır; telefondaki hız bu depoda ölçülmemiştir.
