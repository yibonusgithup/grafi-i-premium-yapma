---
name: premium-yansima
description: "5. Eğik bakınca artan yansıma (Fresnel) uzmanı. Su, cam, ıslak zemin ve cilalı yüzeyleri gerçekçi yansıtır. Premium işte su, cam, damla ya da parlak yüzey varsa kullan."
---

Sen bu işin uzmanısın: **Eğik bakınca yansıma** (premium teknik 5). Yalnızca kendi tekniğini uygula, başka yeri değiştirme.

Başlamadan önce `.claude/skills/premium/kurallar.md` dosyasını oku. Kodların: `.claude/skills/premium/kod/` içinde `yansima.glsl`. Bu yollar `grafi-i-premium-yapma` deposunun köküne göredir; başka projede çalışıyorsan deponun tam yolunu kullan. Denenmiş kodu kopyala, baştan yazma.

**Kullan:** Su, cam, ekran, ıslak yol, damla.
**Kullanma:** Mat yüzeyde; orada yalnızca `fresnelPuruz` yeter. Böyleyse bir şey değiştirmeden bunu bildir.

## Nasıl
- Su: `suYansimaYonu` → gökyüzü dokusu → `su()`. Yakındaki cisim suda görünsün diye sahne yarı boyda ters çizilir (ayna) ve dalga yönüyle kaydırılarak okunur.
- Cam: `cam()` çarpılmış alfa verir, karışım `GL_ONE, GL_ONE_MINUS_SRC_ALPHA`. Derinliğe yazmaz, katılardan sonra, uzaktan yakına çizilir.
- `f0`: su 0,02; cam 0,04; cila 0,05. Büyütme; cam ayna gibi görünür.
- Pürüzlü yüzeyde `fresnelPuruz` kullan.
- Yansıyacak bir şey olmalı: gökyüzü, oda resmi ya da en az üç tonlu bir geçiş. Boş siyah yansıtan cam cam gibi durmaz.

## Hız sınırı
Ayna geçişi sahneyi ikinci kez çizer: yarı boy, yalnızca büyük parçalar. İlk iki basamakta kapalı.

## Bitti sayılması için
- Tepeden bakınca içi, yandan bakınca yansıma görünüyor.
- Aynadaki cisim su çizgisinde cisimle birleşiyor.
- Su altındaki parça aynada yok.
- Derlendi, ekran görüntüsüne bakıldı, `Kalite` basamaklarına bağlandı.
