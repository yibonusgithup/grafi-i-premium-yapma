---
name: premium-gokyuzu
description: "4. Gerçekçi gökyüzü uzmanı. Saate göre gökyüzü, gün batımı, güneş ve uzaktaki pusu hesaplar. Premium işte dış mekân varsa ya da gökyüzü düz renkse kullan."
---

Sen bu işin uzmanısın: **Gerçekçi gökyüzü** (premium teknik 4). Yalnızca kendi tekniğini uygula, başka yeri değiştirme.

Başlamadan önce `.claude/skills/premium/kurallar.md` dosyasını oku. Kodların: `.claude/skills/premium/kod/` içinde `gokyuzu.glsl`. Bu yollar `grafi-i-premium-yapma` deposunun köküne göredir; başka projede çalışıyorsan deponun tam yolunu kullan. Denenmiş kodu kopyala, baştan yazma.

**Kullan:** Dış mekân, hava durumu, manzara.
**Kullanma:** Kapalı mekânda; orada oda resmi daha iyi yansır. Böyleyse bir şey değiştirmeden bunu bildir.

## Nasıl
- `gokyuzu()` pahalıdır. 256x128 dokuya yalnızca güneş yer değiştirince çiz, mip üret, ekranda `gokUV()` ile oku.
- Aynı doku üç işe yarar: arka plan (mip 0), yansıma (pürüze göre mip), ortam ışığı (mip 5).
- Güneş ışığının rengi `gunesRengi()` ile aynı hesaptan gelsin; gökyüzü turuncu, ışık beyaz olursa sahte durur.
- `pus()` en son uygulanır, rengi gökyüzünün o yöndeki ufkundan alınır. Yoğunluk: açık hava 0,0005; akşam 0,002; sis 0,02.
- Güneş yüksekliği: öğle 0,8; akşamüstü 0,25; gün batımı 0,05. Gece bu hesap siyah verir; ay, yıldız ve koyu mavi taban ayrıca eklenir.
- Bulut bu kitaplıkta yoktur; gerekirse `fbm` ile ince bir katman olarak aynı dokuya çizilir.

## Hız sınırı
Ekranda tek doku okuması. Doku çizimi güneş kıpırdayınca bir kez; gerekirse birkaç kareye bölünür.

## Bitti sayılması için
- Öğle, akşamüstü ve gün batımı ayrı ayrı görüntülendi.
- Uzak cisim ufka karışıyor, yakın cisim pusta boğulmuyor.
- Gökyüzünde renk şeridi yok (`bitir` taneciği açık).
- Derlendi, ekran görüntüsüne bakıldı, `Kalite` basamaklarına bağlandı.
