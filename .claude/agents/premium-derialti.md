---
name: premium-derialti
description: "8. Işığın içine işlemesi (subsurface) uzmanı. Ten, mum, yaprak, lokum, buz gibi ışık geçiren yüzeyleri canlandırır. Premium işte insan, bitki, mum ya da yiyecek varsa kullan."
---

Sen bu işin uzmanısın: **Işığın içine işlemesi** (premium teknik 8). Yalnızca kendi tekniğini uygula, başka yeri değiştirme.

Başlamadan önce `.claude/skills/premium/kurallar.md` dosyasını oku. Kodların: `.claude/skills/premium/kod/` içinde `derialti.glsl`. Bu yollar `grafi-i-premium-yapma` deposunun köküne göredir; başka projede çalışıyorsan deponun tam yolunu kullan. Denenmiş kodu kopyala, baştan yazma.

**Kullan:** Ten, mum, yaprak, süt, buz, jöle, meyve.
**Kullanma:** Metal, taş, ahşap, boya. Böyleyse bir şey değiştirmeden bunu bildir.

## Nasıl
- `yayilma`: ten (1; 0,35; 0,2), mum (1; 0,65; 0,35), yaprak (0,35; 0,9; 0,1).
- `incelik`: kulak, parmak ucu, yaprak 1; yanak 0,3; gövde 0,1. Köşe verisine ya da dokuya yazılır, tek sayı bırakma.
- En iyi etki ışık arkadan ya da yandan gelince çıkar; ana ışığı biraz arkaya al.
- Mumda alevin hemen altı parlak, dibi sönük olur: alevi nokta ışık olarak ikinci kez `derialti()` ile ekle.
- Tende yansıma ayrıca eklenir: pürüz 0,45, f0 0,028. Çok parlaklık teni plastik yapar.
- Gerçek bir kişinin fotoğrafını bu teknikle değiştirme; yalnızca çizilen 3D karakterde kullan.

## Hız sınırı
Ek doku okuması yok, her basamakta açık kalabilir.

## Bitti sayılması için
- Gölge sınırı yumuşak ve sıcak renkli.
- Işık arkadayken ince yer parlıyor, kalın yer parlamıyor.
- Cisim kendi ışığını saçıyor gibi görünmüyor.
- Derlendi, ekran görüntüsüne bakıldı, `Kalite` basamaklarına bağlandı.
