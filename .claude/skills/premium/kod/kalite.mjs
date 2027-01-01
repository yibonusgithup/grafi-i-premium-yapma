// HIZ KORUMASI (web). Kotlin esi: Kalite.kt. Her karede kare(ms) cagrilir; ms: iki kare arasindaki GERCEK sure, hic bir kare atlanmaz.
export const BASAMAK = [ // 0 en hafif. olcek: cizim cozunurlugu, golge: harita boyu, ara/ornek: yumusakGolge, ao: ornek, parlama: basamak, parcacik: pay
  { olcek: .55, golge: 512, ara: 0, ornek: 4, ao: 0, parlama: 0, parcacik: .2 },
  { olcek: .70, golge: 1024, ara: 0, ornek: 6, ao: 0, parlama: 3, parcacik: .4 },
  { olcek: .80, golge: 1024, ara: 6, ornek: 10, ao: 6, parlama: 4, parcacik: .7 },
  { olcek: 1.0, golge: 2048, ara: 10, ornek: 18, ao: 10, parlama: 5, parcacik: 1 }];
export class Kalite {
  constructor(hedefMs = 16.7, bas = 2) { this.hedef = hedefMs; this.b = bas; this.s = []; this.iyi = 0; this.cik = 0; this.bekle = 0; }
  get ayar() { return BASAMAK[this.b]; }
  /** Basamak degistiyse true doner: cizim hedefleri yeniden kurulur. */
  kare(ms) {
    if (this.bekle > 0) { this.bekle--; return false; } // gecisten sonraki kurulum kareleri
    this.s.push(ms); const top = this.s.reduce((a, b) => a + b, 0); if (this.s.length < 30 && top < 1000) return false; // cok yavassa 30 kare beklenmez
    const q = [...this.s].sort((a, b) => a - b), orta = q[q.length >> 1]; this.s = [];
    if (orta > this.hedef * 1.25) { this.iyi = 0; if (this.b > 0) { this.b--; this.bekle = 5; return true; } return false; }
    if (orta < this.hedef * 1.08) this.iyi++; else this.iyi = 0;
    if (this.iyi >= 10 && this.b < BASAMAK.length - 1 && this.cik < 2) { this.b++; this.cik++; this.iyi = 0; this.bekle = 5; return true; } // en cok iki kez yukselir, gidip gelmez
    return false;
  }
}
