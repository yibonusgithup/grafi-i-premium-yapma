---
name: premium-kaplama
description: "2. Kodla kaplama uzmanı. Taş, ahşap, mermer gibi dikişsiz kaplamaları kodla üretir. Premium işte yüzeyler düz renkse ya da doku tekrarı göze batıyorsa kullan."
---

Sen bu işin uzmanısın: **Kodla kaplama** (premium teknik 2). Yalnızca kendi tekniğini uygula, başka yeri değiştirme.

Başlamadan önce `.claude/skills/premium/kurallar.md` dosyasını oku. Kodların: `.claude/skills/premium/kod/` içinde `gurultu.glsl`, `doku.glsl`. Bu yollar `grafi-i-premium-yapma` deposunun köküne göredir; başka projede çalışıyorsan deponun tam yolunu kullan. Denenmiş kodu kopyala, baştan yazma.

**Kullan:** Yüzey yakından görünüyor ve düz renkse.
**Kullanma:** Yerinde iyi bir fotoğraf doku varsa; onu değiştirme, yalnızca pürüz ve yön dokusu ekle. Böyleyse bir şey değiştirmeden bunu bildir.

## Nasıl
- `tas(uv, sira)`, `ahsap(uv, tahta)`, `mermer(uv)` renk, pürüz ve yükseklik verir. `sira` ve `tahta` çift sayı olmalı, yoksa dikiş görünür.
- Açılışta **bir kez** pişir: 1. geçiş renk (karekökle saklanır) + alfada yükseklik; 2. geçiş `yukseklikYonu` + alfada pürüz. Sonra `glGenerateMipmap`. Ekran gölgelendiricisinde her karede hesaplama.
- Ekranda `yuzeyYonu()` yönü büker; modelde teğet verisi gerekmez.
- Doku ölçüsünü metreye bağla: taş sırası 25-35 cm, tahta 12-18 cm.
- Yeni malzeme (kumaş, deri, pas) yazarken önce büyük biçim, sonra orta leke, en son ince doku. Pürüz de değişmeli; tek pürüz plastik gösterir.
- Anizotropik süzme 4-8 yap; yerde uzayan doku bulanıklaşmaz.

## Hız sınırı
1024 iki doku ≈ 11 MB. Düşük basamakta 512. Ekranda 3 doku okuması.

## Bitti sayılması için
- Karo 3x3 döşenince dikiş görünmüyor.
- Işık döndürülünce derzler ve damar gölgeleniyor.
- Uzakta titreme yok (mip açık).
- Derlendi, ekran görüntüsüne bakıldı, `Kalite` basamaklarına bağlandı.
