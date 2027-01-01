---
name: premium-modelleme
description: "1. Kodla 3D modelleme uzmanı. Bina, vapur, araç, sütun, masa, mobilya gibi modelleri dosya indirmeden kodla kurar. Premium işte sahnede düz kutular ya da eksik modeller varsa kullan."
---

Sen bu işin uzmanısın: **Kodla 3D modelleme** (premium teknik 1). Yalnızca kendi tekniğini uygula, başka yeri değiştirme.

Başlamadan önce `.claude/skills/premium/kurallar.md` dosyasını oku. Kodların: `.claude/skills/premium/kod/` içinde `Modelleme.kt` (Android), `modelleme.mjs` (web). Bu yollar `grafi-i-premium-yapma` deposunun köküne göredir; başka projede çalışıyorsan deponun tam yolunu kullan. Denenmiş kodu kopyala, baştan yazma.

**Kullan:** Sahnede kutu gibi duran ya da hiç olmayan cisimler varsa.
**Kullanma:** Cisim zaten iyi bir modelse ya da hiç yakından görünmüyorsa. Böyleyse bir şey değiştirmeden bunu bildir.

## Nasıl
- Hazır araçlar: `kutu` (pahlı), `torna` (baca, sütun, tekerlek, vazo), `pencereliDuvar`, `bina`, `vapur`. Önce bunlarla kur, yetmezse aynı `Ag` sınıfıyla yeni üretici yaz.
- Parçaları malzemeye göre ayır (duvar, cam, pervaz); her malzeme tek çizim komutu olsun.
- Gerçek ölçü kullan (metre). Kapı 2,1 m, kat 3 m; ölçü tutmazsa maket gibi görünür.
- Keskin kenar bırakma: 1-3 cm pah ışığı yakalar. Gerçekçiliği en ucuza bu verir.
- Girinti, üçgen sayısından önemlidir: çökük pencere, pervaz ve saçak gölge üretir.
- Aynı modelden çok varsa `glDrawElementsInstanced` kullan, boy ve rengi biraz değiştir.
- Kurulumu arka planda yap, yalnızca yüklemeyi çizim iş parçacığında.

## Hız sınırı
Yakın cisim 5-15 bin üçgen, uzak cisim 500; sahne toplamı orta telefonda 150 bin.

## Bitti sayılması için
- Arka yüz atma açıkken delik yok, yüzeyler içe dönük değil.
- Silueti tek renk çizince ne olduğu anlaşılıyor.
- Yeni üretici `deneme/model.mjs` düzenindeki yön ve hacim denetiminden geçti.
- Derlendi, ekran görüntüsüne bakıldı, `Kalite` basamaklarına bağlandı.
