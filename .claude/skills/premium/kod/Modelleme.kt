// 1. KODLA 3D MODEL (Android). Web esi: modelleme.mjs; ikisi ayni sayilari uretir (deneme/esitlik.sh denetler).
// Kose duzeni: konum 3, yon 3, doku 2 = 32 bayt. y yukari, olcu metre, on yuz saat yonunun tersi.
// Kurulum arka planda yapilir, yalnizca yukleme cizim is parcaciginda. Paket satirini projeye gore degistir.
package premium

import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

private fun d(vararg k: Double) = k
private fun carp(a: DoubleArray, b: DoubleArray) = d(a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
private fun fark(a: DoubleArray, b: DoubleArray) = d(a[0] - b[0], a[1] - b[1], a[2] - b[2])
private fun boy(a: DoubleArray) = sqrt(a.sumOf { it * it }).let { if (it == 0.0) 1.0 else it }

class Ag {
    private var v = DoubleArray(4096); private var vn = 0
    private var i = IntArray(4096); private var n = 0
    val say get() = vn / 8
    val dizin get() = n
    fun al(k: Int) = v[k]
    fun dizinAl(k: Int) = i[k]
    fun kose(x: Double, y: Double, z: Double, nx: Double, ny: Double, nz: Double, s: Double, t: Double): Int {
        if (vn + 8 > v.size) v = v.copyOf(v.size * 2)
        v[vn++] = x; v[vn++] = y; v[vn++] = z; v[vn++] = nx; v[vn++] = ny; v[vn++] = nz; v[vn++] = s; v[vn++] = t; return say - 1
    }
    fun uc(a: Int, b: Int, c: Int) { if (n + 3 > i.size) i = i.copyOf(i.size * 2); i[n++] = a; i[n++] = b; i[n++] = c }
    fun dort(a: Int, b: Int, c: Int, e: Int) { uc(a, b, c); uc(a, c, e) }
    /** Duz dortgen; koseler disaridan bakinca saat yonunun tersine. Doku olcusu metre. */
    fun yuz(a: DoubleArray, b: DoubleArray, c: DoubleArray, e: DoubleArray) {
        val m = carp(fark(c, a), fark(e, b)) // kosegenler: iki kosesi ust uste gelse de yon bozulmaz
        val l = boy(m); val en = sqrt(fark(b, a).sumOf { it * it }); val h = sqrt(fark(e, a).sumOf { it * it }); val k = say
        fun p(q: DoubleArray, s: Double, t: Double) = kose(q[0], q[1], q[2], m[0] / l, m[1] / l, m[2] / l, s, t)
        p(a, 0.0, 0.0); p(b, en, 0.0); p(c, en, h); p(e, 0.0, h); dort(k, k + 1, k + 2, k + 3)
    }
    /** Baska agi yerine koyar: once y ekseninde doner, sonra tasinir. */
    fun ekle(o: Ag, x: Double = 0.0, y: Double = 0.0, z: Double = 0.0, don: Double = 0.0): Ag {
        val b = say; val c = cos(don); val s = sin(don); val w = o.v
        for (k in 0 until o.vn step 8) kose(w[k] * c + w[k + 2] * s + x, w[k + 1] + y, -w[k] * s + w[k + 2] * c + z, w[k + 3] * c + w[k + 5] * s, w[k + 4], -w[k + 3] * s + w[k + 5] * c, w[k + 6], w[k + 7])
        for (k in 0 until o.n step 3) uc(o.i[k] + b, o.i[k + 1] + b, o.i[k + 2] + b); return this
    }
    /** Izgara yuzeyin yonlerini komsu ucgenlerden yumusakca hesaplar. */
    fun yumusat(bas: Int = 0) {
        val m = DoubleArray(say * 3); fun p(j: Int) = d(v[j * 8], v[j * 8 + 1], v[j * 8 + 2])
        for (k in 0 until n step 3) { if (i[k] < bas) continue; val a = p(i[k]); val c = carp(fark(p(i[k + 1]), a), fark(p(i[k + 2]), a)); for (q in 0..2) for (e in 0..2) m[i[k + q] * 3 + e] += c[e] }
        for (j in bas until say) { val l = boy(d(m[j * 3], m[j * 3 + 1], m[j * 3 + 2])); for (e in 0..2) v[j * 8 + 3 + e] = m[j * 3 + e] / l }
    }
    fun koseler() = FloatArray(vn) { v[it].toFloat() }
    /** GL_UNSIGNED_SHORT icin. 65535 koseden buyukse bol: her telefon 32 bit dizin cizemeyebilir. */
    fun dizinler(): ShortArray { require(say <= 65535) { "ag cok buyuk: $say" }; return ShortArray(n) { i[it].toShort() } }
}

object Modelleme {
    private val S = intArrayOf(-1, 1)

    /** Kenarlari pahli kutu; merkezde. Pah isigi yakalar, kutu "bilgisayar isi" gorunmez. 24 kose, 44 ucgen. */
    fun kutu(en: Double, boy: Double, derin: Double, pahIstek: Double = .03): Ag {
        val m = Ag(); val h = d(en / 2, boy / 2, derin / 2); val pah = min(min(pahIstek, h[0]), min(h[1], h[2]))
        fun id(e: Int, c: IntArray) = e * 8 + (if (c[0] > 0) 4 else 0) + (if (c[1] > 0) 2 else 0) + (if (c[2] > 0) 1 else 0)
        for (e in 0..2) for (x in S) for (y in S) for (z in S) { val s = intArrayOf(x, y, z); val p = DoubleArray(3) { s[it] * (if (it == e) h[it] else h[it] - pah) }; val nn = DoubleArray(3) { if (it == e) s[it].toDouble() else 0.0 }
            val a = (e + 1) % 3; val b = (e + 2) % 3; val k = if (e == 0) b else a; val l = if (e == 0) a else b; m.kose(p[0], p[1], p[2], nn[0], nn[1], nn[2], p[k] + h[k], p[l] + h[l]) }
        fun ciz(vararg q: Int) { val P = q.map { j -> DoubleArray(3) { m.al(j * 8 + it) } }; val c = carp(fark(P[1], P[0]), fark(P[2], P[0])); val t = (0..2).sumOf { e -> c[e] * q.sumOf { j -> m.al(j * 8 + 3 + e) } }; if (t < 0) q.reverse(); if (q.size == 4) m.dort(q[0], q[1], q[2], q[3]) else m.uc(q[0], q[1], q[2]) }
        for (e in 0..2) for (s in S) { fun k(a: Int, b: Int): Int { val c = IntArray(3); c[e] = s; c[(e + 1) % 3] = a; c[(e + 2) % 3] = b; return id(e, c) }; ciz(k(-1, -1), k(1, -1), k(1, 1), k(-1, 1)) }
        for (e in 0..2) for (a in S) for (b in S) { val e1 = (e + 1) % 3; val e2 = (e + 2) % 3; fun k(yz: Int, u: Int): Int { val c = IntArray(3); c[e] = u; c[e1] = a; c[e2] = b; return id(yz, c) }; ciz(k(e1, -1), k(e1, 1), k(e2, 1), k(e2, -1)) }
        for (x in S) for (y in S) for (z in S) { val c = intArrayOf(x, y, z); ciz(id(0, c), id(1, c), id(2, c)) }
        return m
    }

    /** Tornadan cikmis gibi: {yaricap, y} asagidan yukari, y ekseninde doner. keskin: katlar arasi sert kenar */
    fun torna(profil: List<DoubleArray>, dilim: Int = 24, keskin: Boolean = true): Ag {
        val m = Ag()
        fun halka(p: DoubleArray, nr: Double, ny: Double, t: Double): Int { val b = m.say; for (k in 0..dilim) { val a = k.toDouble() / dilim * 2 * PI; val c = cos(a); val s = sin(a); m.kose(p[0] * c, p[1], p[0] * s, nr * c, ny, nr * s, k.toDouble() / dilim, t) }; return b }
        fun bag(a: Int, b: Int) { for (k in 0 until dilim) m.dort(a + k, b + k, b + k + 1, a + k + 1) }
        fun uz(p: DoubleArray, q: DoubleArray) = sqrt((q[0] - p[0]).pow(2) + (q[1] - p[1]).pow(2))
        fun yon(p: DoubleArray, q: DoubleArray): DoubleArray { val l = uz(p, q).let { if (it == 0.0) 1.0 else it }; return d((q[1] - p[1]) / l, -(q[0] - p[0]) / l) }
        var t = 0.0
        if (keskin) for (j in 0 until profil.size - 1) { val p = profil[j]; val q = profil[j + 1]; val n = yon(p, q); val a = halka(p, n[0], n[1], t); t += uz(p, q); bag(a, halka(q, n[0], n[1], t)) }
        else { var o = -1; for ((j, p) in profil.withIndex()) { val n = yon(profil[max(j - 1, 0)], profil[min(j + 1, profil.size - 1)]); if (j > 0) t += uz(profil[j - 1], p); val b = halka(p, n[0], n[1], t); if (o >= 0) bag(o, b); o = b } }
        return m
    }

    /** Pencereli duvar: +z'ye bakar, sol alt kosesi (0,0,0). Pencereler iceri cokuktur, derinligi golge verir. cam ayri aga gider. */
    fun pencereliDuvar(duvar: Ag, cam: Ag, en: Double, boy: Double, sutun: Int, kat: Int, pen: Double, penBoy: Double, derin: Double = .18) {
        val a = en / sutun; val b = boy / kat
        for (j in 0 until kat) for (k in 0 until sutun) {
            val x0 = k * a; val x1 = x0 + a; val y0 = j * b; val y1 = y0 + b; val p0 = x0 + (a - pen) / 2; val p1 = p0 + pen; val q0 = y0 + (b - penBoy) * .55; val q1 = q0 + penBoy; val D = -derin; val o = 0.0
            duvar.yuz(d(x0, y0, o), d(x1, y0, o), d(x1, q0, o), d(x0, q0, o)); duvar.yuz(d(x0, q1, o), d(x1, q1, o), d(x1, y1, o), d(x0, y1, o)); duvar.yuz(d(x0, q0, o), d(p0, q0, o), d(p0, q1, o), d(x0, q1, o)); duvar.yuz(d(p1, q0, o), d(x1, q0, o), d(x1, q1, o), d(p1, q1, o))
            duvar.yuz(d(p0, q0, o), d(p1, q0, o), d(p1, q0, D), d(p0, q0, D)); duvar.yuz(d(p0, q1, D), d(p1, q1, D), d(p1, q1, o), d(p0, q1, o)); duvar.yuz(d(p0, q0, D), d(p0, q1, D), d(p0, q1, o), d(p0, q0, o)); duvar.yuz(d(p1, q0, o), d(p1, q1, o), d(p1, q1, D), d(p1, q0, D))
            cam.yuz(d(p0, q0, D), d(p1, q0, D), d(p1, q1, D), d(p0, q1, D))
        }
    }

    private fun parcalar(vararg a: String) = LinkedHashMap<String, Ag>().apply { a.forEach { put(it, Ag()) } }
    /** en x der olculu kutunun dort yanina duvar yerlestirir */
    private fun yanlar(en: Double, der: Double, is_: (w: Double, aci: Double, x: Double, z: Double, kisa: Boolean) -> Unit) {
        for ((w, r, aci) in listOf(Triple(en, der / 2, 0.0), Triple(der, en / 2, PI / 2), Triple(en, der / 2, PI), Triple(der, en / 2, -PI / 2))) { val c = cos(aci); val s = sin(aci); is_(w, aci, -w / 2 * c + r * s, w / 2 * s + r * c, aci != 0.0 && aci != PI) }
    }

    /** Bina: duvar, cam, soge (pervaz, kornis), cati. Tabani y=0, merkezde. */
    fun bina(en: Double = 9.0, derin: Double = 8.0, kat: Int = 4, katBoy: Double = 3.0): Map<String, Ag> {
        val p = parcalar("duvar", "cam", "soge", "cati"); val H = kat * katBoy; val sg = p.getValue("soge")
        yanlar(en, derin) { w, aci, X, Z, _ ->
            val s = max(2, (w / 2.2).roundToInt()); val dv = Ag(); val c = Ag(); val g = Ag(); pencereliDuvar(dv, c, w, H, s, kat, 1.05, 1.6)
            for (j in 0 until kat) for (k in 0 until s) { val x = (k + .5) * w / s; val y = j * katBoy + (katBoy - 1.6) * .55; g.ekle(kutu(1.35, .12, .22, .025), x, y - .06, .06); g.ekle(kutu(1.3, .16, .14, .025), x, y + 1.68, .03); g.ekle(kutu(.05, 1.6, .05, .01), x, y + .8, -.14); g.ekle(kutu(1.05, .05, .05, .01), x, y + 1.05, -.14) }
            for (j in 1 until kat) g.ekle(kutu(w + .16, .14, .16, .03), w / 2, j * katBoy, 0.0)
            p.getValue("duvar").ekle(dv, X, 0.0, Z, aci); p.getValue("cam").ekle(c, X, 0.0, Z, aci); sg.ekle(g, X, 0.0, Z, aci)
        }
        sg.ekle(kutu(en + .9, .28, derin + .9, .07), 0.0, H + .14, 0.0); sg.ekle(kutu(en + .5, .22, derin + .5, .06), 0.0, H - .1, 0.0)
        val x = en / 2 + .4; val z = derin / 2 + .4; val y = H + .28; val t = y + min(en, derin) * .28; val k = max(0.0, x - z); val c = p.getValue("cati") // kirma cati
        c.yuz(d(-x, y, z), d(x, y, z), d(k, t, 0.0), d(-k, t, 0.0)); c.yuz(d(x, y, -z), d(-x, y, -z), d(-k, t, 0.0), d(k, t, 0.0)); c.yuz(d(x, y, z), d(x, y, -z), d(k, t, 0.0), d(k, t, 0.0)); c.yuz(d(-x, y, -z), d(-x, y, z), d(-k, t, 0.0), d(-k, t, 0.0))
        sg.ekle(kutu(.8, 2.0, .8, .05), en * .25, t - .5, derin * .12); return p
    }

    /** Sehir hatlari vapuru, boyu 2*L, x yonune bakar. Su cizgisi y=0. Parcalar: govde, serit, beyaz, cam, ahsap, baca, koyu */
    fun vapur(L: Double = 16.0, B: Double = 3.4): Map<String, Ag> {
        val p = parcalar("govde", "serit", "beyaz", "cam", "ahsap", "baca", "koyu"); val N = 40; val M = 10
        val g = p.getValue("govde"); val serit = p.getValue("serit"); val beyaz = p.getValue("beyaz"); val cam = p.getValue("cam"); val ahsap = p.getValue("ahsap"); val koyu = p.getValue("koyu")
        fun gen(t: Double) = B * max(0.0, 1 - abs(t).pow(2.8)).pow(.62)
        fun ust(t: Double) = 1.7 + .9 * t * t
        for (y in intArrayOf(1, -1)) { val b = g.say
            for (k in 0..N) for (j in 0..M) { val t = k.toDouble() / N * 2 - 1; val f = j.toDouble() / M; val X = t * L * (1 - .06 * (1 - f)); val Y = -1.3 + (ust(t) + 1.3) * f; g.kose(X, Y, y * gen(t) * f.pow(.34), 0.0, 0.0, 0.0, X, Y) }
            for (k in 0 until N) for (j in 0 until M) { val a = b + k * (M + 1) + j; val c = a + M + 1; if (y > 0) g.dort(a, c, c + 1, a + 1) else g.dort(a, a + 1, c + 1, c) }
            g.yumusat(b) }
        for (k in 0 until N) { val t0 = k.toDouble() / N * 2 - 1; val t1 = (k + 1.0) / N * 2 - 1; val a = gen(t0); val b = gen(t1); val x0 = t0 * L; val x1 = t1 * L; val y0 = ust(t0); val y1 = ust(t1) // guverte ve kupeste
            ahsap.yuz(d(x0, y0 - .02, a), d(x1, y1 - .02, b), d(x1, y1 - .02, -b), d(x0, y0 - .02, -a))
            for (y in intArrayOf(1, -1)) { val A = d(x0, y0 - .1, y * (a + .05)); val C = d(x1, y1 - .1, y * (b + .05)); val D = d(x1, y1 + .55, y * (b + .05)); val E = d(x0, y0 + .55, y * (a + .05)); fun i(q: DoubleArray) = d(q[0], q[1], q[2] - y * .1)
                if (y > 0) { serit.yuz(A, C, D, E); serit.yuz(i(C), i(A), i(E), i(D)); serit.yuz(E, D, i(D), i(E)) } else { serit.yuz(C, A, E, D); serit.yuz(i(A), i(C), i(D), i(E)); serit.yuz(D, E, i(E), i(D)) } } }
        fun katman(en: Double, der: Double, y: Double, boy: Double, n: Int, m: Int, pw: Double, ph: Double) = yanlar(en, der) { w, aci, X, Z, kisa -> val dv = Ag(); val c = Ag(); pencereliDuvar(dv, c, w, boy, if (kisa) m else n, 1, pw, ph, .1); beyaz.ekle(dv, X, y, Z, aci); cam.ekle(c, X, y, Z, aci) }
        katman(L * 1.24, B * 1.56, 1.66, 2.3, 18, 3, .8, .95); beyaz.ekle(kutu(L * 1.5, .16, B * 1.84, .05), 0.0, 4.02, 0.0); ahsap.ekle(kutu(L * 1.46, .04, B * 1.78, .01), 0.0, 4.12, 0.0)
        katman(L * 1.0, B * 1.24, 4.12, 2.1, 14, 2, .76, .95); beyaz.ekle(kutu(L * 1.16, .14, B * 1.56, .05), 0.0, 6.28, 0.0)
        for (s in intArrayOf(1, -1)) { val dv = Ag(); val c = Ag(); val sx = s * L * .42; beyaz.ekle(kutu(2.1, .5, 2.9, .06), sx, 6.58, 0.0)
            yanlar(2.0, 2.8) { w, aci, X, Z, kisa -> val D = Ag(); val C = Ag(); pencereliDuvar(D, C, w, 1.3, if (kisa) 3 else 2, 1, .78, .8, .06); dv.ekle(D, X, 0.0, Z, aci); c.ekle(C, X, 0.0, Z, aci) }
            beyaz.ekle(dv, sx, 6.8, 0.0); cam.ekle(c, sx, 6.8, 0.0); beyaz.ekle(kutu(2.6, .12, 3.3, .04), sx, 8.15, 0.0); koyu.ekle(torna(listOf(d(.07, 0.0), d(.05, 3.2), d(0.0, 3.25)), 8), sx, 8.2, 0.0) }
        p.getValue("baca").ekle(torna(listOf(d(1.02, 0.0), d(.98, 2.5)), 28), 0.0, 6.3, 0.0); koyu.ekle(torna(listOf(d(1.0, 2.5), d(.96, 3.3), d(.84, 3.32), d(.80, 2.6), d(0.0, 2.58)), 28), 0.0, 6.3, 0.0); serit.ekle(torna(listOf(d(1.06, 1.1), d(1.06, 1.5)), 28), 0.0, 6.3, 0.0)
        for (y in intArrayOf(1, -1)) { val z = y * B * .87; for (k in 0..22) beyaz.ekle(kutu(.05, 1.0, .05, .01), (k / 11.0 - 1) * L * .73, 4.62, z); for (h in doubleArrayOf(.35, .68, 1.0)) beyaz.ekle(kutu(L * 1.46, .045, .045, .01), 0.0, 4.12 + h, z)
            for (k in -2..2) serit.ekle(torna(listOf(d(0.0, -.42), d(.3, -.3), d(.42, 0.0), d(.3, .3), d(0.0, .42)), 12), k * L * .17, 3.1, y * (B * .78 + .06)) }
        return p
    }

    /** dalga.glsl icindeki deniz() ile ayni dalga: yuzen cismin yuksekligi ve egimi icin. */
    private val DALGA = arrayOf(d(.80, .60, 23.0, .20), d(.96, -.28, 13.7, .17), d(.28, .96, 8.3, .15), d(-.60, .80, 4.9, .12), d(.98, .20, 2.9, .10))
    fun dalgaYukseklik(x: Double, z: Double, t: Double, guc: Double): Double {
        var px = x; var pz = z; var y = 0.0 // yana kaymayi geri alarak gercek x,z'deki yuksekligi bulur
        for (tur in 0..3) { var dx = 0.0; var dz = 0.0; y = 0.0; for (w in DALGA) { val k = 2 * PI / w[2]; val f = k * (w[0] * px + w[1] * pz) - sqrt(9.81 * k) * t; val a = w[3] * guc / k; dx += w[0] * a * cos(f); dz += w[1] * a * cos(f); y += a * sin(f) }; if (tur < 3) { px = x - dx; pz = z - dz } }
        return y
    }
}
