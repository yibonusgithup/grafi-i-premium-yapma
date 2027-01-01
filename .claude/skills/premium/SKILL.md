---
name: premium
description: Bir uygulamayı ya da oyunu premium görünüme kavuşturur. Kullanıcı "premium", "premium tarzda", "daha kaliteli görünsün", "gerçekçi grafik" dediğinde kullan. On grafik tekniğinden işe yarayanları seçer, ilgili uzman ajanları sırayla çalıştırır, hızı korur ve sonucu ekran görüntüsüyle denetler.
---

# Premium yöneticisi

Görevin on tekniği üst üste yığmak değil, **bu ekranda fark yaratacak olanları** seçip tek bir bütün gibi birleştirmek.
Kodlar bu dosyanın yanındaki `kod/` klasöründedir ve denenmiştir; baştan yazma, oradan al. Önce `kurallar.md` dosyasını oku.

## 1. Bak
- Uygulamayı çalıştır ya da ekran görüntüsünü al: **önceki hâl** kaydedilir.
- Çizim yolunu bul: OpenGL ES (Kotlin), Three.js/WebGL, Canvas/Compose, düz arayüz.
- Şimdiki kare süresini ölç.

## 2. Seç
Ekranda ne varsa ona göre seç. Genelde 3-5 teknik yeter. Her 3D sahnenin temeli **6 ve 10**'dur; önce onlar.

| Ekranda ne var? | Teknikler |
|---|---|
| Deniz, vapur, kıyı | 1 3 4 5 6 10 |
| Araba, motor | 5 6 7 10 |
| Masa, kart, tahta oyunu | 2 6 10 (cilalı ahşapsa 7) |
| Şehir, bina | 1 2 4 6 10 |
| Doğa, arazi | 3 4 6 10 (yaprak varsa 8) |
| İnsan, yüz, mum, yiyecek | 6 8 10 |
| Hava durumu, yağmur | 4 9 10 |
| Savaş, yarış, patlama | 6 9 10 |
| Cam, su bardağı, damla simge | 5 6 10 |
| Düz liste, form, ayar ekranı | Çoğu işe yaramaz; bunu kullanıcıya açıkça söyle |

| No | Ajan | Kod |
|---|---|---|
| 1 | `premium-modelleme` | `modelleme.mjs`, `Modelleme.kt` |
| 2 | `premium-kaplama` | `doku.glsl` |
| 3 | `premium-yuzey` | `dalga.glsl` |
| 4 | `premium-gokyuzu` | `gokyuzu.glsl` |
| 5 | `premium-yansima` | `yansima.glsl` |
| 6 | `premium-golge` | `golge.glsl` |
| 7 | `premium-vernik` | `vernik.glsl` |
| 8 | `premium-derialti` | `derialti.glsl` |
| 9 | `premium-parcacik` | `parcacik.glsl` |
| 10 | `premium-son` | `son.glsl` |

Seçtiklerini, seçmediklerini ve nedenini kullanıcıya kısa ve sade yaz. Kullanıcının genel talimatlarındaki çalışma düzenine uy.

## 3. Çalıştır
- Ajanlar **sırayla** çalışır, aynı anda değil: aynı gölgelendiriciye yazarlar. Sıra: 1 → 2 → 3 → 4 → 6 → 5 → 7 → 8 → 9 → 10.
- Her ajana şunları ver: projenin yolu, çizim dosyaları, `kod/` klasörünün tam yolu, kare süresi sınırı, önceki ajanın ne değiştirdiği.
- Ajan adıyla çağrılamıyorsa (bu depo başka bir oturuma sonradan eklendiyse) deponun `.claude/agents/<ajan>.md` dosyasını oku ve o adımı kendin yap ya da metnini genel amaçlı bir ajana ver.
- Tek teknik gerekiyorsa ajan açma, dosyasını okuyup kendin yap.
- Her adımdan sonra derle ve bir ekran görüntüsüne bak. Bozuksa sonrakine geçme.

## 4. Hızı koru
3D sahneye `kod/Kalite.kt` ya da `kod/kalite.mjs` bağlanır. Yavaş telefonda çözünürlük, gölge, köşe karartması ve parlama basamak basamak iner. Bu olmadan iş bitmiş sayılmaz.

## 5. Denetle
- Önceki ve yeni görüntüyü yan yana koy. Fark bir bakışta anlaşılmıyorsa ya da yazı okunmaz olduysa geri al.
- Görüntüye gerçekten bak: içe dönük yüzey, kamerası yerin altında kalan sahne, yanlış renkli pus sayılardan anlaşılmaz.
- Dar, yarım ve dikey ekranda dene. Kare süresini öncekiyle karşılaştır, sayıyı kullanıcıya dürüstçe söyle. Gerçek telefonda ölçülmediyse bunu da söyle.
