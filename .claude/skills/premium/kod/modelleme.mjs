// 1. KODLA 3D MODEL (web). Kotlin esi: Modelleme.kt; ikisi ayni sayilari uretir (deneme/esitlik.sh denetler).
// Kose duzeni: konum 3, yon 3, doku 2 = 32 bayt. y yukari, olcu metre, on yuz saat yonunun tersi.
export class Ag {
  constructor() { this.v = []; this.i = []; }
  get say() { return this.v.length / 8; }
  kose(x, y, z, nx, ny, nz, s, t) { this.v.push(x, y, z, nx, ny, nz, s, t); return this.say - 1; }
  uc(a, b, c) { this.i.push(a, b, c); }
  dort(a, b, c, d) { this.uc(a, b, c); this.uc(a, c, d); }
  /** Duz dortgen; koseler disaridan bakinca saat yonunun tersine. Doku olcusu metre. */
  yuz(a, b, c, d) {
    const u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], w = [d[0] - a[0], d[1] - a[1], d[2] - a[2]];
    const g = [c[0] - a[0], c[1] - a[1], c[2] - a[2]], f = [d[0] - b[0], d[1] - b[1], d[2] - b[2]]; // kosegenler: iki kosesi ust uste gelse de yon bozulmaz
    let n = [g[1] * f[2] - g[2] * f[1], g[2] * f[0] - g[0] * f[2], g[0] * f[1] - g[1] * f[0]]; const l = Math.hypot(...n) || 1; n = n.map(k => k / l);
    const en = Math.hypot(...u), boy = Math.hypot(...w), k = this.say;
    [[a, 0, 0], [b, en, 0], [c, en, boy], [d, 0, boy]].forEach(([p, s, t]) => this.kose(p[0], p[1], p[2], n[0], n[1], n[2], s, t)); this.dort(k, k + 1, k + 2, k + 3);
  }
  /** Baska agi yerine koyar: once y ekseninde doner, sonra tasinir. */
  ekle(o, x = 0, y = 0, z = 0, don = 0) {
    const b = this.say, c = Math.cos(don), s = Math.sin(don), v = o.v;
    for (let k = 0; k < v.length; k += 8) this.kose(v[k] * c + v[k + 2] * s + x, v[k + 1] + y, -v[k] * s + v[k + 2] * c + z, v[k + 3] * c + v[k + 5] * s, v[k + 4], -v[k + 3] * s + v[k + 5] * c, v[k + 6], v[k + 7]);
    for (const k of o.i) this.i.push(k + b); return this;
  }
  /** Izgara yuzeyin yonlerini komsu ucgenlerden yumusakca hesaplar. */
  yumusat(bas = 0) {
    const v = this.v, n = new Float64Array(v.length / 8 * 3);
    for (let k = 0; k < this.i.length; k += 3) { const q = [this.i[k], this.i[k + 1], this.i[k + 2]]; if (q[0] < bas) continue; const [a, b, c] = q.map(j => j * 8);
      const u = [0, 1, 2].map(e => v[b + e] - v[a + e]), w = [0, 1, 2].map(e => v[c + e] - v[a + e]), m = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
      for (const j of q) for (let e = 0; e < 3; e++) n[j * 3 + e] += m[e]; }
    for (let j = bas; j < this.say; j++) { const l = Math.hypot(n[j * 3], n[j * 3 + 1], n[j * 3 + 2]) || 1; for (let e = 0; e < 3; e++) v[j * 8 + 3 + e] = n[j * 3 + e] / l; }
  }
  /** Ekran kartina gidecek hali. 65535 koseden buyukse bol: her telefon 32 bit dizin cizemeyebilir. */
  dizi() { if (this.say > 65535) throw new Error('ag cok buyuk: ' + this.say); return { v: new Float32Array(this.v), i: new Uint16Array(this.i) }; }
}
/** Kenarlari pahli kutu; merkezde. Pah isigi yakalar, kutu "bilgisayar isi" gorunmez. 24 kose, 44 ucgen. */
export function kutu(en, boy, derin, pah = .03) {
  const m = new Ag(), h = [en / 2, boy / 2, derin / 2]; pah = Math.min(pah, h[0], h[1], h[2]); const id = (e, x, y, z) => e * 8 + (x > 0 ? 4 : 0) + (y > 0 ? 2 : 0) + (z > 0 ? 1 : 0);
  for (let e = 0; e < 3; e++) for (const x of [-1, 1]) for (const y of [-1, 1]) for (const z of [-1, 1]) {
    const s = [x, y, z], p = s.map((k, a) => k * (a === e ? h[a] : h[a] - pah)), n = s.map((k, a) => a === e ? k : 0), a = (e + 1) % 3, b = (e + 2) % 3; m.kose(...p, ...n, p[e === 0 ? b : a] + h[e === 0 ? b : a], p[e === 0 ? a : b] + h[e === 0 ? a : b]); }
  const d = (q) => { const P = q.map(j => m.v.slice(j * 8, j * 8 + 3)), o = [0, 1, 2].map(e => q.reduce((t, j) => t + m.v[j * 8 + 3 + e], 0)), u = [0, 1, 2].map(e => P[1][e] - P[0][e]), w = [0, 1, 2].map(e => P[2][e] - P[0][e]);
    const t = (u[1] * w[2] - u[2] * w[1]) * o[0] + (u[2] * w[0] - u[0] * w[2]) * o[1] + (u[0] * w[1] - u[1] * w[0]) * o[2]; if (t < 0) q.reverse(); q.length === 4 ? m.dort(...q) : m.uc(...q); };
  const S = [-1, 1];
  for (let e = 0; e < 3; e++) for (const s of S) { const k = (a, b) => { const c = [0, 0, 0]; c[e] = s; c[(e + 1) % 3] = a; c[(e + 2) % 3] = b; return id(e, ...c); }; d([k(-1, -1), k(1, -1), k(1, 1), k(-1, 1)]); }
  for (let e = 0; e < 3; e++) for (const a of S) for (const b of S) { const e1 = (e + 1) % 3, e2 = (e + 2) % 3, k = (yz, u) => { const c = [0, 0, 0]; c[e] = u; c[e1] = a; c[e2] = b; return id(yz, ...c); }; d([k(e1, -1), k(e1, 1), k(e2, 1), k(e2, -1)]); }
  for (const x of S) for (const y of S) for (const z of S) d([id(0, x, y, z), id(1, x, y, z), id(2, x, y, z)]);
  return m;
}
/** Tornadan cikmis gibi: [[yaricap, y], ...] asagidan yukari, y ekseninde doner. keskin: katlar arasi sert kenar */
export function torna(profil, dilim = 24, keskin = true) {
  const m = new Ag(); const halka = (r, y, nr, ny, t) => { const b = m.say; for (let k = 0; k <= dilim; k++) { const a = k / dilim * 2 * Math.PI, c = Math.cos(a), s = Math.sin(a); m.kose(r * c, y, r * s, nr * c, ny, nr * s, k / dilim, t); } return b; };
  const bag = (a, b) => { for (let k = 0; k < dilim; k++) m.dort(a + k, b + k, b + k + 1, a + k + 1); }, yon = (p, q) => { const dr = q[0] - p[0], dy = q[1] - p[1], l = Math.hypot(dr, dy) || 1; return [dy / l, -dr / l]; };
  if (keskin) { let t = 0; for (let j = 0; j + 1 < profil.length; j++) { const p = profil[j], q = profil[j + 1], n = yon(p, q), a = halka(p[0], p[1], ...n, t); t += Math.hypot(q[0] - p[0], q[1] - p[1]); bag(a, halka(q[0], q[1], ...n, t)); } }
  else { let o = -1, t = 0; profil.forEach((p, j) => { const q = yon(profil[Math.max(j - 1, 0)], profil[Math.min(j + 1, profil.length - 1)]); if (j) t += Math.hypot(p[0] - profil[j - 1][0], p[1] - profil[j - 1][1]); const b = halka(p[0], p[1], ...q, t); if (o >= 0) bag(o, b); o = b; }); }
  return m;
}
/** Pencereli duvar: +z'ye bakar, sol alt kosesi (0,0,0). Pencereler iceri cokuktur, derinligi golge verir. cam ayri aga gider. */
export function pencereliDuvar(duvar, cam, en, boy, sutun, kat, pen, penBoy, derin = .18) {
  const a = en / sutun, b = boy / kat;
  for (let j = 0; j < kat; j++) for (let k = 0; k < sutun; k++) {
    const x0 = k * a, x1 = x0 + a, y0 = j * b, y1 = y0 + b, p0 = x0 + (a - pen) / 2, p1 = p0 + pen, q0 = y0 + (b - penBoy) * .55, q1 = q0 + penBoy, D = -derin;
    duvar.yuz([x0, y0, 0], [x1, y0, 0], [x1, q0, 0], [x0, q0, 0]); duvar.yuz([x0, q1, 0], [x1, q1, 0], [x1, y1, 0], [x0, y1, 0]); duvar.yuz([x0, q0, 0], [p0, q0, 0], [p0, q1, 0], [x0, q1, 0]); duvar.yuz([p1, q0, 0], [x1, q0, 0], [x1, q1, 0], [p1, q1, 0]);
    duvar.yuz([p0, q0, 0], [p1, q0, 0], [p1, q0, D], [p0, q0, D]); duvar.yuz([p0, q1, D], [p1, q1, D], [p1, q1, 0], [p0, q1, 0]); duvar.yuz([p0, q0, D], [p0, q1, D], [p0, q1, 0], [p0, q0, 0]); duvar.yuz([p1, q0, 0], [p1, q1, 0], [p1, q1, D], [p1, q0, D]);
    cam.yuz([p0, q0, D], [p1, q0, D], [p1, q1, D], [p0, q1, D]);
  }
}
const parcalar = (...a) => Object.fromEntries(a.map(k => [k, new Ag()]));
/** Bina: duvar, cam, soge (pervaz, kornis), cati. Tabani y=0, merkezde. */
export function bina(en = 9, derin = 8, kat = 4, katBoy = 3) {
  const p = parcalar('duvar', 'cam', 'soge', 'cati'), H = kat * katBoy, yanlar = [[en, derin / 2, 0], [derin, en / 2, Math.PI / 2], [en, derin / 2, Math.PI], [derin, en / 2, -Math.PI / 2]];
  for (const [w, r, aci] of yanlar) { const s = Math.max(2, Math.round(w / 2.2)), d = new Ag(), c = new Ag(), g = new Ag(); pencereliDuvar(d, c, w, H, s, kat, 1.05, 1.6);
    for (let j = 0; j < kat; j++) for (let k = 0; k < s; k++) { const x = (k + .5) * w / s, y = j * katBoy + (katBoy - 1.6) * .55; g.ekle(kutu(1.35, .12, .22, .025), x, y - .06, .06); g.ekle(kutu(1.3, .16, .14, .025), x, y + 1.68, .03); g.ekle(kutu(.05, 1.6, .05, .01), x, y + .8, -.14); g.ekle(kutu(1.05, .05, .05, .01), x, y + 1.05, -.14); }
    for (let j = 1; j < kat; j++) g.ekle(kutu(w + .16, .14, .16, .03), w / 2, j * katBoy, 0);
    const c0 = Math.cos(aci), s0 = Math.sin(aci), X = -w / 2 * c0 + r * s0, Z = w / 2 * s0 + r * c0; p.duvar.ekle(d, X, 0, Z, aci); p.cam.ekle(c, X, 0, Z, aci); p.soge.ekle(g, X, 0, Z, aci); }
  p.soge.ekle(kutu(en + .9, .28, derin + .9, .07), 0, H + .14, 0); p.soge.ekle(kutu(en + .5, .22, derin + .5, .06), 0, H - .1, 0);
  const x = en / 2 + .4, z = derin / 2 + .4, y = H + .28, t = y + Math.min(en, derin) * .28, k = Math.max(0, x - z), c = p.cati; // kirma cati
  c.yuz([-x, y, z], [x, y, z], [k, t, 0], [-k, t, 0]); c.yuz([x, y, -z], [-x, y, -z], [-k, t, 0], [k, t, 0]); c.yuz([x, y, z], [x, y, -z], [k, t, 0], [k, t, 0]); c.yuz([-x, y, -z], [-x, y, z], [-k, t, 0], [-k, t, 0]);
  p.soge.ekle(kutu(.8, 2, .8, .05), en * .25, t - .5, derin * .12); return p;
}
/** Sehir hatlari vapuru, boyu 2*L, x yonune bakar. Su cizgisi y=0. Parcalar: govde, serit, beyaz, cam, ahsap, baca, koyu */
export function vapur(L = 16, B = 3.4) {
  const p = parcalar('govde', 'serit', 'beyaz', 'cam', 'ahsap', 'baca', 'koyu'), N = 40, M = 10, g = p.govde;
  const gen = (t) => B * Math.pow(Math.max(0, 1 - Math.pow(Math.abs(t), 2.8)), .62), ust = (t) => 1.7 + .9 * t * t, nok = (t, j, y) => { const f = j / M, Y = -1.3 + (ust(t) + 1.3) * f; return [t * L * (1 - .06 * (1 - f)), Y, y * gen(t) * Math.pow(f, .34)]; };
  for (const y of [1, -1]) { const b = g.say; for (let k = 0; k <= N; k++) for (let j = 0; j <= M; j++) { const q = nok(k / N * 2 - 1, j, y); g.kose(...q, 0, 0, 0, q[0], q[1]); } for (let k = 0; k < N; k++) for (let j = 0; j < M; j++) { const a = b + k * (M + 1) + j, c = a + M + 1; y > 0 ? g.dort(a, c, c + 1, a + 1) : g.dort(a, a + 1, c + 1, c); } g.yumusat(b); }
  for (let k = 0; k < N; k++) { const t0 = k / N * 2 - 1, t1 = (k + 1) / N * 2 - 1, a = gen(t0), b = gen(t1), x0 = t0 * L, x1 = t1 * L, y0 = ust(t0), y1 = ust(t1); // guverte ve kupeste
    p.ahsap.yuz([x0, y0 - .02, a], [x1, y1 - .02, b], [x1, y1 - .02, -b], [x0, y0 - .02, -a]);
    for (const y of [1, -1]) { const A = [x0, y0 - .1, y * (a + .05)], C = [x1, y1 - .1, y * (b + .05)], D = [x1, y1 + .55, y * (b + .05)], E = [x0, y0 + .55, y * (a + .05)]; y > 0 ? p.serit.yuz(A, C, D, E) : p.serit.yuz(C, A, E, D);
      const i = (q) => [q[0], q[1], q[2] - y * .1]; y > 0 ? p.serit.yuz(i(C), i(A), i(E), i(D)) : p.serit.yuz(i(A), i(C), i(D), i(E)); y > 0 ? p.serit.yuz(E, D, i(D), i(E)) : p.serit.yuz(D, E, i(E), i(D)); } }
  const katman = (en, der, y, boy, n, m, pw, ph) => { for (const [w, r, aci, s] of [[en, der / 2, 0, n], [der, en / 2, Math.PI / 2, m], [en, der / 2, Math.PI, n], [der, en / 2, -Math.PI / 2, m]]) { const d = new Ag(), c = new Ag(); pencereliDuvar(d, c, w, boy, s, 1, pw, ph, .1); const c0 = Math.cos(aci), s0 = Math.sin(aci), X = -w / 2 * c0 + r * s0, Z = w / 2 * s0 + r * c0; p.beyaz.ekle(d, X, y, Z, aci); p.cam.ekle(c, X, y, Z, aci); } };
  katman(L * 1.24, B * 1.56, 1.66, 2.3, 18, 3, .8, .95); p.beyaz.ekle(kutu(L * 1.5, .16, B * 1.84, .05), 0, 4.02, 0); p.ahsap.ekle(kutu(L * 1.46, .04, B * 1.78, .01), 0, 4.12, 0);
  katman(L * 1.0, B * 1.24, 4.12, 2.1, 14, 2, .76, .95); p.beyaz.ekle(kutu(L * 1.16, .14, B * 1.56, .05), 0, 6.28, 0);
  for (const s of [1, -1]) { const d = new Ag(), c = new Ag(); p.beyaz.ekle(kutu(2.1, .5, 2.9, .06), s * L * .42, 6.58, 0); for (const [w, r, aci, n] of [[2, 1.4, 0, 2], [2.8, 1, Math.PI / 2, 3], [2, 1.4, Math.PI, 2], [2.8, 1, -Math.PI / 2, 3]]) { const D = new Ag(), C = new Ag(); pencereliDuvar(D, C, w, 1.3, n, 1, .78, .8, .06); const c0 = Math.cos(aci), s0 = Math.sin(aci), X = -w / 2 * c0 + r * s0, Z = w / 2 * s0 + r * c0; d.ekle(D, X, 0, Z, aci); c.ekle(C, X, 0, Z, aci); } p.beyaz.ekle(d, s * L * .42, 6.8, 0); p.cam.ekle(c, s * L * .42, 6.8, 0); p.beyaz.ekle(kutu(2.6, .12, 3.3, .04), s * L * .42, 8.15, 0); p.koyu.ekle(torna([[.07, 0], [.05, 3.2], [0, 3.25]], 8), s * L * .42, 8.2, 0); }
  p.baca.ekle(torna([[1.02, 0], [.98, 2.5]], 28), 0, 6.3, 0); p.koyu.ekle(torna([[1.0, 2.5], [.96, 3.3], [.84, 3.32], [.80, 2.6], [0, 2.58]], 28), 0, 6.3, 0); p.serit.ekle(torna([[1.06, 1.1], [1.06, 1.5]], 28), 0, 6.3, 0);
  for (const y of [1, -1]) { const z = y * B * .87; for (let k = 0; k <= 22; k++) p.beyaz.ekle(kutu(.05, 1, .05, .01), (k / 11 - 1) * L * .73, 4.62, z); for (const h of [.35, .68, 1]) p.beyaz.ekle(kutu(L * 1.46, .045, .045, .01), 0, 4.12 + h, z);
    for (let k = -2; k <= 2; k++) { const s = torna([[0, -.42], [.3, -.3], [.42, 0], [.3, .3], [0, .42]], 12); p.serit.ekle(s, k * L * .17, 3.1, y * (B * .78 + .06)); } }
  return p;
}
/** dalga.glsl icindeki deniz() ile ayni dalga: yuzen cismin yuksekligi ve egimi icin. */
export const DALGA = [[.80, .60, 23, .20], [.96, -.28, 13.7, .17], [.28, .96, 8.3, .15], [-.60, .80, 4.9, .12], [.98, .20, 2.9, .10]];
export function dalgaYukseklik(x, z, t, guc) {
  let px = x, pz = z, y = 0; // yana kaymayi geri alarak gercek x,z'deki yuksekligi bulur
  for (let tur = 0; tur < 4; tur++) { let dx = 0, dz = 0; y = 0; for (const [a, b, l, q] of DALGA) { const k = 2 * Math.PI / l, f = k * (a * px + b * pz) - Math.sqrt(9.81 * k) * t, A = q * guc / k; dx += a * A * Math.cos(f); dz += b * A * Math.cos(f); y += A * Math.sin(f); } if (tur < 3) { px = x - dx; pz = z - dz; } }
  return y;
}
