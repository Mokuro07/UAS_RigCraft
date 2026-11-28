# Laporan Detail Pendingin RigCraft

Data dikumpulkan 29 November 2026 dari halaman spesifikasi resmi produsen (Noctua, be quiet!, Thermalright, Cooler Master, Cryorig), memakai arsip Wayback untuk produk yang halaman resminya sudah dihapus.

## Metodologi `dayaSerapWatt`

`dayaSerapWatt` = beban panas berkelanjutan yang benar-benar bisa dibuang pendingin sambil menjaga CPU di bawah titik throttle (~95-100 C) pada ambient ~23-25 C.

- **keyakinan "tinggi"** = ada uji independen yang mengukur watt maksimum yang berhasil dibuang (Tom's Hardware, metode "No Power Limits Thermal Results" pada i7-13700K: CPU dibiarkan menyentuh suhu puncak, lalu package power dicatat sebagai watt maksimum yang terdinginkan).
- **keyakinan "sedang"** = hanya klaim TDP pemasaran. Angka tetap dipakai, tapi tidak diverifikasi uji independen.

## Tabel

| id | jenis | heatpipe | dayaSerapWatt | keyakinan | sumber |
|---|---|---|---|---|---|
| `cooler-nh-d15-chromax-black` | Udara | 6 | 225 | sedang | https://noctua.at/en/nh-d15-chromax-black/specification |
| `cooler-nh-u12s-redux` | Udara | 4 | 160 | sedang | https://noctua.at/en/nh-u12s-redux/specification |
| `cooler-nh-l12s` | Udara | 4 | 110 | sedang | https://noctua.at/en/nh-l12s/specification |
| `cooler-nh-l9i-17xx-chromax-black` | Udara | 2 | 75 | sedang | https://noctua.at/en/nh-l9i-17xx-chromax-black/specification |
| `cooler-nh-l9x65` | Udara | 4 | 85 | sedang | https://noctua.at/en/nh-l9x65/specification |
| `cooler-dark-rock-pro-5` | Udara | 7 | 220 | tinggi | https://www.tomshardware.com/pc-components/cooling/be-quiet-dark-rock-pro-v-and-dark-rock-elite-review-kings-of-quiet-cooling/2 |
| `cooler-dark-rock-slim` | Udara | 4 | 180 | sedang | https://www.bequiet.com/en-us/products/dark-rock-slim |
| `cooler-pure-rock-3-black` | Udara | 4 | 190 | sedang | https://www.bequiet.com/en-us/products/pure-rock-3-black |
| `cooler-pure-rock-lp` | Udara | 3 | 100 | sedang | https://www.bequiet.com/en-us/products/pure-rock-lp |
| `cooler-peerless-assassin-120-se` | Udara | 6 | 200 | tinggi | https://www.tomshardware.com/reviews/thermalright-peerless-assassin-120-se/2 |
| `cooler-phantom-spirit-120-se` | Udara | 7 | 280 | sedang | https://www.thermalright.com/product/phantom-spirit-120-se/ |
| `cooler-hyper-212-black` | Udara | 4 | 210 | sedang | https://www.coolermaster.com/en-global/products/hyper-212-black/ |
| `cooler-hyper-212-rgb-black-edition` | Udara | 4 | 140 | sedang | https://web.archive.org/web/20260213134812/https://www.coolermaster.com/en-global/products/hyper-212-rgb-black-edition/ |
| `cooler-hyper-212-3dhp-black` | Udara | 2 | 230 | sedang | https://www.coolermaster.com/en-us/products/hyper-212-3dhp-black.html |
| `cooler-h7` | Udara | 3 | 140 | sedang | https://web.archive.org/web/20180401000000/http://www.cryorig.com/h7.php |
| `cooler-shadow-rock-3` | Udara | 5 | 190 | sedang | https://web.archive.org/web/20250103082327/https://www.bequiet.com/en/cpucooler/1743 |
| `cooler-shadow-rock-lp` | Udara | 4 | 130 | sedang | https://web.archive.org/web/2024/https://www.bequiet.com/en/cpucooler/570 |
| `cooler-dark-rock-4` | Udara | 6 | 200 | sedang | https://web.archive.org/web/20241213033643/https://www.bequiet.com/en/cpucooler/1376 |
| `cooler-pure-rock-2` | Udara | 4 | 150 | sedang | https://web.archive.org/web/2024/https://www.bequiet.com/en/cpucooler/1841 |

## Temuan penting

- **be quiet! Dark Rock Pro 5**: klaim pemasaran 270 W, hasil ukur Tom's Hardware hanya **220-225 W**. Selisih ~45 W.
- **Thermalright Peerless Assassin 120 SE**: klaim 265 W, hasil ukur lolos **200 W** (61 C di atas ambient) dan gagal di ~230 W tanpa batas daya. Tetap pendingin terbaik di kelas Rp500 ribu, tapi bukan pengganti 265 W.
- **Cooler Master Hyper 212 3DHP Black**: hanya **2 heatpipe** (3DHP = pipa lebar, bukan tambahan pipa) tapi diklaim 230 W. Belum diverifikasi uji independen, kemungkinan besar terlalu tinggi.
- **Cryorig H7**: hanya **3 heatpipe** (bukan 4 seperti dugaan umum), TDP resmi 140 W. Situs Cryorig sudah mati; data dari arsip 2018.
- Semua 19 pendingin berjenis udara. Tidak ada AIO di katalog, jadi `radiatorSizeMm` = null untuk semuanya.

## Data yang tidak ketemu / perlu verifikasi

| id | field | keterangan |
|---|---|---|
| `cooler-hyper-212-rgb-black-edition` | `noiseDba` | Halaman resmi Cooler Master memuat spesifikasi via JavaScript; versi arsip tidak memuat tabel kebisingan. Fan SF120R RGB 650-2000 RPM, dBA tidak tercantum. |
| `cooler-peerless-assassin-120-se`, `cooler-phantom-spirit-120-se` | `fanCount` | Halaman resmi Thermalright hanya mencantumkan satu model fan (TL-C12C / TL-C12B V2), tidak menyebut jumlah. Nilai 2 diambil dari foto produk resmi dan konfigurasi pabrik (dual-fan). |
| 5 pendingin Noctua | `dayaSerapWatt` | Noctua tidak mempublikasikan TDP. Angka 225/160/110/75/85 W berasal dari penjual (avadirect) yang dikutip katalog, jadi keyakinan "sedang". |
| `cooler-h7` | seluruh data | Hanya tersedia dari arsip Wayback 2018; produsen sudah tidak aktif. |

## Foto produk

Tidak ada berkas gambar pendingin di `assets/images/komponen/` yang berukuran di bawah 12 KB, jadi tidak ada yang dikategorikan ilustrasi dan tidak ada penggantian foto yang dilakukan. Pemeriksaan visual: gambar Peerless Assassin 120 SE (26 KB) adalah render produk resmi Thermalright yang akurat (6 heatpipe, dual tower, dua kipas).

Catatan kualitas aset (di luar lingkup tugas): `cooler-dark-rock-4.jpg`, `cooler-dark-rock-5.jpg`, dan `cooler-dark-rock-pro-5.jpg` memakai berkas identik (md5 `40b10cf4...`); demikian juga `cooler-hyper-212-black.jpg` dan `cooler-hyper-212-rgb-black-edition.jpg` (`b0c8012a...`).
