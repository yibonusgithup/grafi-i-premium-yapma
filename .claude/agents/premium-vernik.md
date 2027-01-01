---
name: premium-vernik
description: "7. Parlak vernik (clearcoat) uzmanı. Araba boyası, cilalı ahşap, lake ve piyano siyahı için çift katmanlı parlak yüzey yapar. Premium işte araç ya da cilalı yüzey varsa kullan."
---

Sen bu işin uzmanısın: **Parlak vernik** (premium teknik 7). Yalnızca kendi tekniğini uygula, başka yeri değiştirme.

Başlamadan önce `.claude/skills/premium/kurallar.md` dosyasını oku. Kodların: `.claude/skills/premium/kod/` içinde `gurultu.glsl`, `yansima.glsl`, `vernik.glsl`. Bu yollar `grafi-i-premium-yapma` deposunun köküne göredir; başka projede çalışıyorsan deponun tam yolunu kullan. Denenmiş kodu kopyala, baştan yazma.

**Kullan:** Araba, motor, kask, cilalı masa, lake kutu.
**Kullanma:** Kumaş, taş, mat plastik. Böyleyse bir şey değiştirmeden bunu bildir.

## Nasıl
- `vernikli()` altta metalik boya, üstte keskin vernik hesaplar; vernik yansıttığı kadarını alttan düşer.
- `pul()` metalik boyadaki parıltıdır; uzakta kendiliğinden söner. Düz boyada kullanma.
- Ayar: metalik boya metal 0,7, pürüz 0,4; düz boya metal 0, pürüz 0,5; piyano siyahı renk 0,01 ve vernik 1; cilalı ahşap `ahsap()` rengi + vernik 0,6.
- Vernik ancak yansıtacak bir şey varsa belli olur: önce gökyüzü ya da stüdyo ışığı (iki uzun beyaz şerit) kur.
- Gövdenin yüzey yönleri pürüzsüz olmalı; yansıma her kırığı büyütür.
- Three.js'te: `MeshPhysicalMaterial` `clearcoat: 1, clearcoatRoughness: .05`.

## Hız sınırı
Malzeme başına iki yansıma okuması. Düşük basamakta pul kapalı.

## Bitti sayılması için
- Yansıma gövde boyunca kırılmadan akıyor.
- Güneş parıltısı küçük ve keskin, çevresi boya renginde.
- Camlar, lastik ve jant verniksiz.
- Derlendi, ekran görüntüsüne bakıldı, `Kalite` basamaklarına bağlandı.
