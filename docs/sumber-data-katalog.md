# RigCraft v2 - Laporan Katalog Komponen

Dibuat: 2026-11-27T20:49:29+07:00  |  Total item: **224**  |  Kurs: 1 EUR = 19500 IDR (bulat ke atas 5.000)

## Jumlah per tipe

| Tipe | Target | Hasil | Gambar asli | Ilustrasi | Harga dataset | Harga median |
|---|---|---|---|---|---|---|
| casing | 30 | 30 | 21 | 9 | 4 | 26 |
| cpu | 30 | 30 | 17 | 13 | 0 | 30 |
| motherboard | 30 | 30 | 20 | 10 | 0 | 30 |
| gpu | 30 | 30 | 14 | 16 | 2 | 28 |
| cooler | 24 | 24 | 20 | 4 | 0 | 24 |
| ram | 28 | 28 | 28 | 0 | 0 | 28 |
| storage | 28 | 28 | 20 | 8 | 0 | 28 |
| psu | 24 | 24 | 17 | 7 | 5 | 19 |
| **total** | 224 | **224** | **157** | **67** | **11** | **213** |

## Sumber data

- Spesifikasi utama: `lowellwoodiblessi_pc-builder-parts-dataset-2026` v2.3.0 (CC BY 4.0, TechFuelHQ) - 122 dari 126 item dipakai; 4 GPU family dibuang karena `length_mm` null.
- Tambahan: `adrianberindeie_computer-components` - 78 item (spesifikasi + foto Amazon) untuk variasi dan kategori yang kurang.
- Cooler: 24 unit, tinggi + TDP dari halaman produsen/retailer resmi (URL di `sumberSpesifikasi`).
- Harga: `thedevastator_pc-component-prices-comparison` (7.673 baris, EUR).
- Median EUR: Discos Duros=97.64, Torres=69.99, Memoria RAM=77.54, Fuentes Alimentacion=78.7, Tarjetas graficas=255.4, Placas Base=134.9, Procesadores=226.9.
- Cooler: median Procesadores 226.9 x 0.18 = 40.84 EUR -> Rp800,000 seragam untuk semua cooler (tidak ada data harga cooler).

## Item dijatuhkan (field tidak lengkap)

| Tipe | Nama | Alasan |
|---|---|---|
| gpu | NVIDIA AIB RTX 5060 Ti 16GB | lengthMm tidak ada di sumber |
| gpu | AMD AIB RX 9060 XT 16GB | lengthMm tidak ada di sumber |
| gpu | NVIDIA AIB RTX 5070 | lengthMm tidak ada di sumber |
| gpu | NVIDIA AIB RTX 5070 Ti 16GB | lengthMm tidak ada di sumber |

## Catatan kualitas data

- cpu.peakTdpWatt = baseTdpWatt x 1.35 dibulatkan ke atas 5W (sumber hanya satu angka TDP) - lihat catatanTdp
- motherboard.maxRamSpeed: sumber utama tidak mencantumkan kecepatan RAM; dipakai kecepatan board adrianberindeie socket/chipset sama, fallback plafon JEDEC (DDR5 6400 / DDR4 3200) - lihat catatanRamSpeed
- casing.psuFormFactor untuk case sumber utama: dugaan dari form factor case bila tidak ada di sumber - lihat catatanPsu
- cooler: hanya tipe Udara. AIO tidak disertakan karena tidak ada sumber yang mencantumkan maxTdpWatt/pump height (Lian Li bahkan menulis 'Cooling capacity (TDP): Not specified')
- Harga: hanya 11 item yang namanya cocok dengan baris thedevastator (dataset harga berasal dari 2023, katalog berisi hardware 2024-2026), sisanya median kategori.
- Konsekuensi aturan harga: harga dalam satu kategori seragam (mis. semua CPU Rp4.425.000, semua GPU Rp4.985.000) karena dataset harga tidak memuat produk 2024-2026. Harga per item butuh feed harga terpisah.
- `maxRamSpeed` motherboard: 16 board sumber utama memakai kecepatan board adrian socket/chipset sama atau plafon JEDEC; 14 board adrian memakai nilai asli bila ada.
- Gambar: 157 foto asli (Amazon/pccomponentes/og:image produsen), 67 ilustrasi geometris (Newegg/Intel/AMD memblokir unduhan atau produk 2026 belum ada fotonya di dataset).