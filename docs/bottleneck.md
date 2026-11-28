# Aturan keseimbangan prosesor dan kartu grafis (R10)

Kelas performa 1-10 dipakai bersama oleh prosesor dan kartu grafis, sehingga
angkanya bisa dibandingkan langsung. Skalanya diturunkan dari kolom **1080p
Gaming Score** Tom's Hardware: prosesor diuji dengan RTX 5090 FE, kartu grafis
diuji dengan prosesor tercepat yang sama, lalu keduanya dinormalisasi ke part
tercepat. Artinya persen = berapa persen dari FPS 1080p maksimum.

Potongannya per 10 persen: `<10` jadi kelas 1, `10-20` kelas 2, sampai `>=90`
kelas 10.

## Pasangan yang dianggap seimbang

| Kelas kartu grafis | Kelas prosesor |
|---|---|
| 1 | 1-4 |
| 2 | 1-5 |
| 3 | 2-6 |
| 4 | 3-7 |
| 5 | 4-8 |
| 6 | 5-9 |
| 7 | 6-10 |
| 8 | 7-10 |
| 9 | 8-10 |
| 10 | 9-10 |

Di luar rentang itu, aplikasi memberi status **Perhatian** dengan kode R10,
bukan menolak. Dua arah yang diperingatkan: prosesor terlalu lemah untuk kartu
(prosesor membatasi FPS), dan kartu terlalu lemah untuk prosesor (kemampuan
prosesor terbuang).

## Batas kejujuran

- Dua APU, Ryzen 7 8700G dan Ryzen 5 8600G, tidak punya kelas performa karena
  tidak ada uji 1080p dengan kartu grafis terpisah di sumber mana pun. Untuk
  keduanya aturan R10 tidak menyala, bukan menebak.
- Delapan prosesor DDR4 baru tidak punya baris di tabel 1080p Tom's 2026.
  Angkanya diturunkan dari tabel persentase relatif di review Tom's, dijangkar
  ke prosesor yang ada di tabel 2026, dan tiap nilai punya rantai hitung di
  berkas sumber. Tiga di antaranya (13400F, 12100F, 10400F) berada di batas
  kelas sehingga bisa bergeser satu tingkat.
- Fungsi kelas direproduksi ulang terhadap 30 entri lama dan cocok seluruhnya.

---

# RigCraft v6 — Skor Benchmark 8 CPU DDR4 (Tambahan)

Berkas pendamping: `performa_tambahan.json`. Skrip: `perf_tambahan.py`. Tanggal: 2026-11-29.
Metode mengikuti `LAPORAN.md` apa adanya — skala, potongan tier, dan sumber sama.

## 1. Ringkasan

| Item | Hasil |
|---|---|
| CPU yang dilengkapi | 8 / 8 |
| `skorSingle` + `skorMulti` (Cinebench R23) | 8 / 8 terisi, semua dari CPU-Monkey |
| `tierGaming` | 8 / 8 terisi: 1 baris langsung, 7 turunan (semua dijejak ke tabel Tom's) |
| Kosong / gagal | tidak ada |

## 2. Metode (identik dengan 30 CPU sebelumnya)

1. **R23**: halaman CPU-Monkey per CPU, field `Cinebench R23 Single-Core` dan `Cinebench R23 Multi-Core` — parser sama (`"name": ..., "value": ...`).
2. **Gaming**: kolom *1080p Gaming Score* Tom's, dinormalisasi ke **Ryzen 7 9850X3D = 100%**.
3. **Tier**: `<10 → 1, 10–20 → 2, …, 60–70 → 7, 70–80 → 8, 80–90 → 9, ≥90 → 10`.
   Fungsi `ceil(persen/10)` diverifikasi ulang terhadap 30 entri lama: **0 ketidakcocokan**
   (9600X 72,6 → 8; Core Ultra 5 225 62,5 → 7).

Masalahnya: tabel 1080p Tom's 2026 hanya memuat 30 CPU kelas atas. Dari delapan CPU ini hanya
**Ryzen 7 5700X3D** yang punya baris. Tujuh sisanya diturunkan dari **tabel relatif FPS 1080p milik
Tom's sendiri** (baris `%age Relative to ...` di halaman review), lalu dijangkar ke CPU yang ada di
tabel 2026. Tidak ada angka yang dikarang: setiap nilai punya rantai hitung yang bisa diulang.

Jangkar yang dipakai (tabel 1080p Tom's 2026, 9850X3D = 100%):
12600K 60,8 · 7600 67,3 · 7600X 67,3 · 7700X 70,6 · 13600K 70,9 · 14400 58,0.

## 3. Hasil

| # | Tier | % 1080p | CPU | R23 Single | R23 Multi | Dasar angka |
|---|---|---|---|---|---|---|
| 1 | 7 | 67,5% | AMD Ryzen 7 5700X3D | 1365 | 13786 | baris Tom's langsung |
| 2 | 6 | 58,6% | Intel Core i5-13400F | 1794 | 15890 | turunan (2 hitungan) |
| 3 | 6 | 54,8% | Intel Core i5-12400F | 1623 | 12454 | turunan (2 hitungan) |
| 4 | 6 | 54,5% | AMD Ryzen 7 5700X | 1531 | 14309 | turunan (rasio review) |
| 5 | 6 | 53,8% | AMD Ryzen 5 5600 | 1504 | 11077 | turunan (rasio review) |
| 6 | 5 | 48,5% | Intel Core i3-12100F | 1658 | 8443 | turunan (rasio review) |
| 7 | 5 | 45,3% | AMD Ryzen 5 5500 | 1396 | 10940 | turunan (2 hitungan) |
| 8 | 5 | 43,0% | Intel Core i5-10400F | 1120 | 8191 | turunan (legacy + koreksi clock) |

Urutan masuk akal dan konsisten dengan batas yang diminta: semuanya **di bawah tier 8**
(Ryzen 5 9600X, 72,6%) dan di bawah Core Ultra 5 225 (62,5%, tier 7) kecuali 5700X3D —
yang memang CPU gaming, tapi tetap tier 7, bukan 8.

## 4. Rantai hitung per CPU

Faktor skala tiap review = median(`skor Tom's 2026` ÷ `persen di tabel review`) atas CPU yang beririsan.

**a. Intel Core i5-13400F — 58,6%**
- Review Core i5-13400 (2023, basis 13900KS = 100): 12600K 77,2 · 13600K 90,9 · 7700X 88,0 · 7600X 84,5 · 7600 80,5 · **13400 DDR4 75,0** · 12400 69,6.
- k = median(60,8/77,2; 70,9/90,9; 70,6/88,0; 67,3/84,5; 67,3/80,5) = **0,7964** → 75,0 × 0,7964 = 59,7.
- Hitungan kedua: baris **14400 = 58,0** di tabel 2026, 13400F ≈ 14400 − 1% (boost 4,6 vs 4,7 GHz) = 57,4.
- Dipakai rata-rata: **58,6**. `13400F = 13400` (F hanya mematikan iGPU).

**b. Intel Core i5-12400F — 54,8%**
- Review yang sama: 12400 = 69,6 × 0,7964 = 55,4.
- Hitungan kedua: Tom's menyatakan 13400 **7% lebih cepat** dari 12400 → 58,0 / 1,07 = 54,2.
- Rata-rata: **54,8**. `12400F = 12400`.

**c. AMD Ryzen 7 5700X — 54,5%**
- Review 5700X (2022, basis 5800X3D = 100): 5700X 76,7 · 12400 77,1 · 5600X 76,1 · 12600K 80,1.
- 5700X/12400 = 76,7/77,1 = 0,9948 → 0,9948 × 54,8 = **54,5**.
- Cek silang: Tom's menulis 13400 **7% di atas 5700X** → 58,6/1,07 = 54,8. Selisih 0,3 poin.

**d. AMD Ryzen 5 5600 — 53,8%**
- Review 5600/5500 (2022, basis 12400 = 100): 12400 100 · 5600X 98,71 · **5600 98,1** · 12100 88,4 · 5600G 84,5 · 5500 83,2.
- 5600 = 0,981 × 54,8 = **53,8**. (5600X = 54,1 — dipakai sebagai jangkar kalibrasi tabel legacy.)

**e. AMD Ryzen 5 5500 — 45,3%**
- Dari review 2022: 0,832 × 54,8 = 45,6.
- Dari uji *$100 CPU Shootout* (Mei 2026, RTX 5090 FE, DDR4-3200): 14100F 11,8% di atas 5500, 14100F 3,8% di atas 12100F → 12100F/5500 = 1,118/1,038 = 1,077 → 48,5/1,077 = 45,0.
- Rata-rata: **45,3**.

**f. Intel Core i3-12100F — 48,5%**
- Review i3-12100 (2022, basis 12600K DDR4 = 100): 12400 97,1 · 5600X 95,36 · 11600K 88,9 · **12100 (stock) 86,0**.
- 0,86 × 60,8 = 52,3 (via 12600K) dan 0,884 × 54,8 = 48,4 (via 12400). Dua jalur berbeda 3,9 poin karena rig 2022 (RTX 3090) memampatkan selisih; jalur 12400 dipakai karena sudah dikalibrasi ke rig 2026 → **48,5**.
- `12100F = 12100` (F hanya mematikan iGPU).

**g. AMD Ryzen 7 5700X3D — 67,5%**
- Baris Tom's 2025 (basis 9800X3D = 100): **5700X3D 67,46%**.
- Konversi ke skala 9850X3D: k = median(2026/2025) atas 14 CPU beririsan = **1,0002** (rentang 0,970–1,033) → **67,5**.
- Satu-satunya dari delapan ini yang tidak butuh rantai rasio review.

**h. Intel Core i5-10400F — 43,0%**
- Tom's tidak pernah menguji 10400F untuk gaming. Dipakai 10600K dari tabel legacy Tom's (basis 12900K = 100): 10600K 75,42 · 5600X 88,51.
- Kalibrasi legacy → skala 9850X3D: k = 54,1 / 88,51 = **0,6114** → 10600K = 46,1.
- 10400F = 10600K − 7% (clock 4,3 vs 4,8 GHz, core/thread sama 6/12) = 42,9.
- Cek silang: 10400F ≈ 12100F − 11% = 43,1. Rata-rata **43,0**.
- `10400F = 10400`.

## 5. Pengecualian & ketidakpastian

| CPU | Pengecualian | Toleransi |
|---|---|---|
| 5700X3D | baris dari snapshot Tom's 2025, bukan tabel 2026 | ±0,5 poin, tier 7 aman |
| 13400F | tidak ada baris; 2 hitungan (59,7 vs 57,4) | ±1,5 poin — **batas tier 6/7**, bisa jadi 7 kalau ≥60,0 |
| 12100F | tidak ada baris; jalur 12600K (52,3) vs jalur 12400 (48,4) | ±2 poin — **batas tier 5/6**, bisa jadi 6 kalau ≥50 |
| 10400F | tidak ada baris Tom's sama sekali; turunan dari 10600K + koreksi clock | ±2 poin, tier 5 aman |
| 12400F, 5600, 5500, 5700X | tidak ada baris; rasio dari review 2022 (RTX 3090) yang sudah dikalibrasi | ±1 poin, tier tidak berubah |

Semua nilai F-variant (12100F, 12400F, 13400F, 10400F) memakai silikon yang sama dengan versi non-F,
mengikuti aturan yang sudah dipakai untuk 5 varian F/KF di `performa.json`.

## 6. Yang gagal / kosong

Tidak ada yang kosong. Catatan kualitas data:

- **Ryzen 5 5500 R23 Multi 10.940** hampir sama dengan Ryzen 5 5600 (11.077), padahal 5500 punya L3 16 MB
  (5600: 32 MB) dan boost 4,2 vs 4,4 GHz. Ini nilai agregat CPU-Monkey apa adanya — tidak diubah,
  karena seluruh 30 CPU lain juga memakai agregat yang sama.
- **Tom's tidak punya baris 1080p** untuk 7 dari 8 CPU ini di tabel hierarchy (2022–2026, semua snapshot
  yang dicek: 2022-06, 2022-10, 2023-12, 2024-11, 2025-06, 2026-11). Karena itu dipakai tabel relatif
  review, bukan dikosongkan.

## 7. Sumber

**Cinebench R23** (CPU-Monkey, diambil 2026-11-29):

| CPU | URL |
|---|---|
| Ryzen 5 5600 | https://www.cpu-monkey.com/en/cpu-amd_ryzen_5_5600 |
| Ryzen 5 5500 | https://www.cpu-monkey.com/en/cpu-amd_ryzen_5_5500 |
| Ryzen 7 5700X | https://www.cpu-monkey.com/en/cpu-amd_ryzen_7_5700x |
| Ryzen 7 5700X3D | https://www.cpu-monkey.com/en/cpu-amd_ryzen_7_5700x3d |
| Core i3-12100F | https://www.cpu-monkey.com/en/cpu-intel_core_i3_12100f |
| Core i5-12400F | https://www.cpu-monkey.com/en/cpu-intel_core_i5_12400f |
| Core i5-13400F | https://www.cpu-monkey.com/en/cpu-intel_core_i5_13400f |
| Core i5-10400F | https://www.cpu-monkey.com/en/cpu-intel_core_i5_10400f |

**Gaming / tier**:

- Tabel 1080p 2026: https://www.tomshardware.com/reviews/cpu-hierarchy,4312.html
- Tabel legacy 110 baris: https://www.tomshardware.com/reviews/cpu-hierarchy,4312-2.html
- Snapshot 2025 (baris 5700X3D): https://web.archive.org/web/20250602043810/https://www.tomshardware.com/reviews/cpu-hierarchy,4312.html
- Review 5600 & 5500: https://www.tomshardware.com/reviews/amd-ryzen-5-5600-and-ryzen-5-5500-review/3
- Review 5700X: https://www.tomshardware.com/reviews/amd-ryzen-7-5700x-cpu-review/3
- Review i3-12100: https://www.tomshardware.com/reviews/intel-core-i3-12100-12100f-review/3
- Review i5-13400/F: https://www.tomshardware.com/news/intel-core-i5-13400-core-i5-13400f-cpu-review
- $100 CPU Shootout (2026, RTX 5090): https://www.tomshardware.com/pc-components/cpus/100-budget-cpu-shootout-ddr4

## 8. Cara pakai

`performa_tambahan.json` berbentuk `{"cpu": {...}}` persis seperti bagian `cpu` di `performa.json`.
Gabungkan dengan `perf["cpu"].update(tambahan["cpu"])` — tidak ada ID yang bentrok dengan 30 entri lama.
Field `_catatan` berisi rantai hitung singkat supaya bisa diaudit tanpa membuka laporan ini.
