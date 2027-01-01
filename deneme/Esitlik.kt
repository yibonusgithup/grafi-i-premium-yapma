import premium.*
import java.util.Locale
fun yaz(ad: String, a: Ag) { val n = a.say * 8; var s = 0.0; for (k in 0 until n) s += a.al(k) * ((k * 7) % 13 + 1); a.koseler(); a.dizinler(); println("$ad ${a.say} ${a.dizin / 3} ${String.format(Locale.ROOT, "%.1f", s)}") }
fun iz(ad: String, f: (Int, Int) -> Double) { val k = Kalite(16.7, 3); val o = StringBuilder(); for (i in 0 until 2000) if (k.kare(f(i, k.b))) o.append("$i:${k.b} "); println("kalite $ad ${if (o.isEmpty()) "-" else o} son ${k.b}") }
fun main() { val M = Modelleme
    yaz("kutu", M.kutu(2.0, 3.0, 4.0, .05)); yaz("kutu0", M.kutu(1.0, 1.0, 1.0, .2)); yaz("torna", M.torna(listOf(doubleArrayOf(0.0, 0.0), doubleArrayOf(1.0, 0.0), doubleArrayOf(1.0, 2.0), doubleArrayOf(0.0, 2.0)), 64)); yaz("tornaYumusak", M.torna(listOf(doubleArrayOf(0.0, 0.0), doubleArrayOf(1.0, 1.0), doubleArrayOf(0.0, 2.0)), 16, false))
    M.bina().forEach { (a, g) -> yaz("bina.$a", g) }; M.vapur().forEach { (a, g) -> yaz("vapur.$a", g) }
    println("dalga " + String.format(Locale.ROOT, "%.4f", M.dalgaYukseklik(3.3, -7.1, 12.5, 1.0)))
    iz("hizli") { _, _ -> 16.6 }; iz("donuk") { _, _ -> 900.0 }; iz("orta") { _, b -> if (b > 1) 33.3 else 16.6 }; iz("takilma") { i, _ -> if (i % 20 != 0) 16.6 else 80.0 } }
