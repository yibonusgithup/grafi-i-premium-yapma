// HIZ KORUMASI (Android). Web esi: kalite.mjs. Her karede kare(ms) cagrilir; ms: iki kare arasindaki GERCEK sure, hic bir kare atlanmaz.
package premium

/** olcek: cizim cozunurlugu, golge: harita boyu, ara/ornek: yumusakGolge, ao: ornek, parlama: basamak, parcacik: pay */
data class Ayar(val olcek: Float, val golge: Int, val ara: Int, val ornek: Int, val ao: Int, val parlama: Int, val parcacik: Float)

class Kalite(private val hedef: Double = 16.7, bas: Int = 2) {
    companion object { val BASAMAK = listOf(Ayar(.55f, 512, 0, 4, 0, 0, .2f), Ayar(.70f, 1024, 0, 6, 0, 3, .4f), Ayar(.80f, 1024, 6, 10, 6, 4, .7f), Ayar(1f, 2048, 10, 18, 10, 5, 1f)) } // 0 en hafif
    var b = bas; private set
    val ayar get() = BASAMAK[b]
    private val s = ArrayList<Double>(); private var iyi = 0; private var cik = 0; private var bekle = 0
    /** Basamak degistiyse true doner: cizim hedefleri yeniden kurulur. */
    fun kare(ms: Double): Boolean {
        if (bekle > 0) { bekle--; return false } // gecisten sonraki kurulum kareleri
        s += ms; if (s.size < 30 && s.sum() < 1000) return false // cok yavassa 30 kare beklenmez
        val orta = s.sorted()[s.size shr 1]; s.clear()
        if (orta > hedef * 1.25) { iyi = 0; if (b > 0) { b--; bekle = 5; return true }; return false }
        if (orta < hedef * 1.08) iyi++ else iyi = 0
        if (iyi >= 10 && b < BASAMAK.size - 1 && cik < 2) { b++; cik++; iyi = 0; bekle = 5; return true } // en cok iki kez yukselir, gidip gelmez
        return false
    }
}
