# Verifikasi Ulang Kolom Teknis Katalog RigCraft

Tanggal: 28 November 2026
Katalog: `C:/Kuliah/Semester 5/Mobile Programing/Project/RigCraft/assets/data/catalog.json` (versi 1.0.0, 224 komponen)
Hasil mesin: `koreksi.json` (50 koreksi, semua ber-URL)

## Ringkasan

| Tipe | Item | Kolom diverifikasi | Sel diperiksa | Cocok | Dikoreksi | Tidak terverifikasi |
|---|---:|---|---:|---:|---:|---:|
| cpu | 30 | socketType, coreCount, baseTdpWatt, peakTdpWatt, ramType | 150 | 114 | 36 | 30 |
| gpu | 30 | vramGb, tdpWatt, lengthMm | 29 | 29 | 0 | 61 |
| casing | 30 | supportedFormFactors, maxGpuLengthMm, maxCoolerHeightMm | 6 | 6 | 0 | 144 |
| motherboard | 30 | socketType, formFactor, ramType, ramSlots, maxRamSpeed | 65 | 51 | 14 | 85 |
| cooler | 24 | coolerType, maxTdpWatt, heightMm | 4 | 2 | 2 | 68 |
| psu | 24 | wattage, efficiency, psuFormFactor | 0 | 0 | 0 | 72 |
| ram | 28 | ramType, capacityGb, speedMhz, modules | 0 | 0 | 0 | 112 |
| storage | 28 | capacityGb, readMbps, storageInterface | 0 | 0 | 0 | 84 |
| **Total** | **224** | | **254** | **202** | **52** | **656** |

Catatan hitung: cpu punya 6 kolom di daftar tugas, tetapi `maxRamSpeed` tidak ada di skema item cpu (30 sel tidak tersedia). Angka 656 = 910 sel dalam cakupan dikurangi 254 yang diperiksa.

## Temuan utama

1. **Semua 11 CPU Intel memakai MTP sebagai `baseTdpWatt`, lalu `peakTdpWatt = base x 1.35`.** Akibatnya daya dasar dan puncak sama-sama terlalu tinggi. Contoh i9-14900K: katalog 253/345 W, resmi Intel 125/253 W. Ini kesalahan terbesar untuk aturan PSU dan cooler.
2. **AMD `peakTdpWatt` mendekati PPT, tetapi dibulatkan ke atas 5 W.** Contoh 65 W TDP: katalog 90 W, PPT 88 W; 105 W: 145 vs 142; 120 W: 165 vs 162. Selisih 2-3 W, dampak kecil.
3. **Dua motherboard salah tipe RAM.** MSI X670E Tomahawk WiFi dan Gigabyte B650 tercatat DDR4; keduanya DDR5. Board ini akan menolak semua kit DDR5 di constraint engine.
4. **`motherboard.maxRamSpeed` sistematis dibatasi 6400 MT/s (plafon JEDEC), padahal board resmi mendukung 7200-9200+ MT/s OC.** 12 board sudah dikoreksi; 17 board lain belum diperiksa dan hampir pasti juga salah.
5. **Panjang GPU yang diperiksa cocok semua.** 13 kartu (10 ASUS/NVIDIA + 3 AIB) panjangnya sama dengan halaman produsen. Tidak ada koreksi `lengthMm`.
6. **Casing yang diperiksa cocok.** NZXT H7 Flow 2024 (410 mm GPU / 185 mm cooler) dan Fractal Ridge (335 mm / 70 mm, SFX/SFX-L) sesuai. Dugaan `psuFormFactor` untuk casing ATX umumnya benar, tetapi Ridge/Terra/NR200 hanya ditulis "SFX" padahal resmi mendukung SFX-L juga (incomplete, bukan salah).
7. **Dua tinggi cooler salah.** Noctua NH-D15 chromax.black resmi 168 mm (katalog 165 mm), dan NH-L12S resmi 86 mm dengan fan di atas (katalog 70 mm, yaitu tinggi tanpa fan / mode low-profile). Ini bisa meloloskan cooler ke casing yang sebenarnya tidak muat.
8. **Rating TDP cooler belum terverifikasi.** Noctua tidak menerbitkan rating TDP; angka 225 W/160 W/110 W di katalog berasal dari retailer avadirect. Halaman be quiet! dirender JavaScript sehingga belum bisa dibaca sebagai tabel.

## 10 koreksi paling penting

| # | ID | Kolom | Lama | Baru | Dampak | Sumber |
|---|---|---|---:|---:|---|---|
| 1 | cpu-core-i9-14900k | baseTdpWatt | 253 | 125 | Aturan PSU melebihkan 128 W | intel.com SKU 236773 |
| 2 | cpu-core-i9-14900k | peakTdpWatt | 345 | 253 | Aturan PSU melebihkan 92 W | intel.com SKU 236773 |
| 3 | cpu-core-i7-14700k | baseTdpWatt | 253 | 125 | Aturan PSU melebihkan 128 W | intel.com SKU 236783 |
| 4 | cpu-core-i7-14700k | peakTdpWatt | 345 | 253 | Aturan PSU melebihkan 92 W | intel.com SKU 236783 |
| 5 | cpu-core-ultra-9-285k | baseTdpWatt | 250 | 125 | Aturan PSU melebihkan 125 W | intel.com SKU 241060 |
| 6 | cpu-core-ultra-9-285k | peakTdpWatt | 340 | 250 | Aturan PSU melebihkan 90 W | intel.com SKU 241060 |
| 7 | cpu-core-ultra-7-265k | baseTdpWatt | 250 | 125 | Aturan PSU melebihkan 125 W | intel.com SKU 241063 |
| 8 | mb-x670etmahawifi | ramType | DDR4 | DDR5 | Semua kit DDR5 gagal cocok | msi.com MAG-X670E-TOMAHAWK-WIFI |
| 9 | mb-b650 | ramType | DDR4 | DDR5 | Semua kit DDR5 gagal cocok | gigabyte.com B650 EAGLE |
| 10 | cooler-nh-l12s | heightMm | 70 | 86 | 16 mm lebih tinggi; bisa lolos casing yang tak muat | noctua.at NH-L12S |

## Rincian per tipe

### cpu (30 item)

Diperiksa 5 kolom per item terhadap halaman produk AMD dan Intel.

- **Cocok:** socketType 30/30, coreCount 30/30, ramType 30/30 (catatan: Intel 14th gen resmi mendukung DDR5 *dan* DDR4; katalog hanya menulis DDR5 sehingga DDR4 tidak akan pernah cocok), baseTdpWatt 21/30, peakTdpWatt 3/30.
- **Dikoreksi:** 36 sel.
  - Intel 11 CPU: 9 koreksi `baseTdpWatt` (PBP) + 11 koreksi `peakTdpWatt` (MTP). i5-14600K 181/245 -> 125/181; i7-14700K/KF 253/345 -> 125/253; i9-14900K/KF 253/345 -> 125/253; Ultra 7 265K/KF 250/340 -> 125/250; Ultra 9 285K 250/340 -> 125/250; Ultra 5 245KF 159/215 -> 125/159; Ultra 5 225/225F peak 90 -> 121 (base 65 sudah benar).
  - AMD 16 CPU: `peakTdpWatt` 90->88 (65 W), 145->142 (105 W), 165->162 (120 W), 230->200 (9950X dan 9950X3D, default PPT). 7950X/7900X/9950X3D2 sudah benar (230/230/270).
- **Tidak terverifikasi:** kolom `maxRamSpeed` tidak ada di skema cpu (30 sel).
- **Keyakinan:** Intel tinggi (ARK). AMD sedang: AMD tidak menerbitkan PPT per SKU di halaman produk; nilai diambil dari tabel socket AM5 (Puget Systems untuk 9000, Tom's Hardware untuk 7000).

### gpu (30 item)

- **Diperiksa 13 kartu:** RTX 5080 FE (304 mm/360 W), 9 kartu ASUS (ROG Astral 5080/5090, TUF 5080, Prime 5070, TUF 5060 Ti, Dual 5060 Ti/5060/5050, Prime 5050), ASRock RX 9070 (290 mm/220 W), Sapphire RX 9070 GRE (280 mm/240 W), Sapphire RX 7800 XT (280 mm).
- **Cocok:** 29 sel (13 lengthMm, 13 vramGb, 3 tdpWatt). Tidak ada koreksi.
- **Tidak terverifikasi:** 17 kartu lain (Sapphire 9070 XT/9060 XT, XFX 7900 XTX, PowerColor 7900 GRE, ASRock 7700 XT/7600/B580/B570, dan 9 kartu lama dari pcbuilder.net). Halaman Newegg marketplace tidak menampilkan tabel spesifikasi lengkap; halaman XFX tidak memuat TBP.
- **Catatan penting:** ASUS tidak menerbitkan TGP board di halaman techspec (hanya "Recommended PSU"). `tdpWatt` AIB NVIDIA di katalog disamakan dengan TGP chip vendor; itu asumsi, bukan angka board AIB. Jangan anggap terverifikasi.

### casing (30 item)

- **Diperiksa 2 casing:** NZXT H7 Flow 2024 (GPU 410 mm, cooler 185 mm, ATX/mATX/ITX) dan Fractal Ridge (GPU 335 mm, cooler 70 mm, SFX/SFX-L).
- **Cocok:** 6 sel. Tidak ada koreksi.
- **Tidak terverifikasi:** 28 casing (144 sel). Dugaan `psuFormFactor` untuk 15 casing belum dicek satu per satu. Ridge/Terra/NR200 resmi mendukung SFX **dan SFX-L**, katalog hanya "SFX" (incomplete).

### motherboard (30 item)

- **Diperiksa 13 board:** MAG B650 Tomahawk WiFi, MPG B850 Edge TI WiFi, ROG Crosshair X870E Hero, MAG Z890 Tomahawk WiFi, MAG Z790 Tomahawk WiFi, Prime B860-PLUS WiFi-CSM, Prime Z890-P WiFi, TUF X870-PLUS WiFi, TUF B850-PLUS WiFi, ROG Strix B850-I, ROG Strix B650-A, MAG X670E Tomahawk WiFi, Gigabyte B650 EAGLE.
- **Cocok:** 51 sel (socket, form factor, slots, sebagian ramType/maxRamSpeed).
- **Dikoreksi:** 14 sel.
  - maxRamSpeed 6400 -> 7600/7800/8000/8200/8400/8666/9200 sesuai board.
  - X670E Tomahawk: DDR4 -> DDR5 dan 3200 -> 7800.
  - Gigabyte B650: DDR4 -> DDR5 (nama model di katalog ambigu; dipakai B650 EAGLE, keyakinan sedang).
- **Tidak terverifikasi:** 17 board (85 sel), termasuk 6 ASRock (halaman spec diblokir), 5 ASUS X670E, MSI PRO X670-P, Gigabyte X670 AORUS Elite AX, dan beberapa lainnya.
- **Pola:** seluruh 30 board memakai 6400/3200 (plafon JEDEC). Hampir semua board modern mendukung lebih tinggi; 12 sudah dikoreksi, sisanya perlu dicek.

### cooler (24 item)

- **Diperiksa 2 item (4 sel):** Noctua NH-D15 chromax.black dan NH-L12S, sumber halaman spesifikasi resmi Noctua.
- **Cocok:** coolerType 2/2, heightMm 0/2. **Dikoreksi:** 2.
  - NH-D15 chromax.black 165 -> 168 mm (total height dengan fan; 160 mm tanpa fan).
  - NH-L12S 70 -> 86 mm (total height dengan fan di atas; 70 mm hanya tanpa fan / mode low-profile).
- **Tidak terverifikasi:** 68 sel. `maxTdpWatt` Noctua tidak diterbitkan produsen; angka 225 W/110 W berasal dari retailer avadirect. Halaman be quiet! dirender JavaScript sehingga tabel TDP/tinggi belum terbaca.
- **Catatan:** NH-U12S Redux 158 mm cocok dengan katalog. NH-D15 (non-chromax) 165 mm, tetapi item katalog adalah chromax.black yang resmi 168 mm.

### psu (24 item)

- **0 sel terverifikasi.** Wattage/efficiency/form factor tampak konsisten dengan nama model (RM750x 750 W Gold ATX, SP750 V2 750 W Gold SFX, Dark Power 13 750 W Titanium ATX), tetapi halaman produsen belum dibuka.

### ram (28 item) dan storage (28 item)

- **0 sel terverifikasi.** Semua nilai RAM/storage di katalog konsisten dengan nama model (kapasitas, tipe, kecepatan, antarmuka). Tidak ditemukan kontradiksi internal, tetapi belum dicocokkan ke halaman G.Skill/Corsair/Samsung/WD/Crucial.

## Caveat metodologi

- Sumber resmi produsen diprioritaskan: amd.com, intel.com, nvidia.com, asus.com/rog.asus.com, msi.com, gigabyte.com, nzxt.com, fractal-design.com, lian-li.com.
- Untuk AMD PPT, produsen tidak menerbitkan angka per SKU. Nilai `peakTdpWatt` memakai relasi socket AM5 yang dipublikasikan di review guide (65 W -> 88 W, 105 W -> 142 W, 120 W -> 162 W, 170 W -> 230 W; 9950X/9950X3D default 200 W; 9950X3D2 270 W). Keyakinan sedang.
- Untuk GPU, `tdpWatt` adalah TGP/TBP chip atau board sesuai sumber. Panjang hanya diambil dari halaman model/AIB spesifik.
- `catalog.json` tidak diubah. Penerapan koreksi dilakukan pemilik proyek.

## Skrip rerunnable

- `fetch.py` — HTTP GET + User-Agent.
- `amdscan2.py` — scan 30 halaman CPU AMD (socket, core, TDP, memori).
- `mb_asus.py` — scan halaman motherboard ASUS.
- `build_koreksi.py` — validasi nilai lama terhadap katalog lalu menulis `koreksi.json`.
