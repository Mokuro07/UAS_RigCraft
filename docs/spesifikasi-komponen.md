# Spesifikasi komponen

Setiap komponen punya kolom `spesifikasi` di `assets/data/catalog.json`. Isinya
label yang enak dibaca beserta nilainya, dan ditampilkan di lembar **Detail
spesifikasi** yang terbuka saat kartu komponen diketuk, baik di layar Jelajah
maupun di layar perakitan.

Sumber: halaman resmi produsen untuk 122 komponen (keyakinan tinggi), halaman
retailer atau agregator untuk 21 komponen (keyakinan sedang). Alamat sumber
disimpan di `spesifikasi.json` pada folder kerja agen, tidak ikut ke repositori.

## Yang belum ada, dan kenapa

**Pabrikan chip memori (SK Hynix, Micron, Samsung) kosong untuk seluruh 12 kit
RAM.** G.Skill, Corsair, TeamGroup, dan ADATA tidak mencantumkan pabrikan die di
halaman produk mereka. Satu-satunya kemunculan kata "Micron" di halaman
TeamGroup ternyata nama negara, bukan nama pabrikan. Nilai ini bervariasi
menurut batch produksi bahkan untuk SKU yang sama, jadi mengisinya dari ingatan
akan menyesatkan. Kalau nanti dibutuhkan, sumbernya harus basis data komunitas
atau pembacaan label pada barang fisik, bukan halaman produsen.

Kolom lain yang paling sering kosong: `controller` dan `dramCache` pada
penyimpanan (2 dari 15 dan 0 dari 15), `tgpWatt` pada kartu grafis (0 dari 17),
`rearPorts` pada motherboard (0 dari 14), dan `radiatorSize` pada pendingin
(0 dari 19).

---

# Laporan Spesifikasi RigCraft (v4)

Sumber: halaman resmi produsen; bila tidak tersedia, halaman retailer yang memuat tabel spesifikasi.
Nilai hanya diisi bila tertulis di halaman yang dibaca. Tidak ada nilai hasil perkiraan.
Total: 143 komponen, 926 nilai kolom terisi (66% dari 1405 slot kolom yang diminta).


## RAM — 12 item

- Rata-rata kolom terisi: 6.7 dari 10
- Paling lengkap: `ramType` 12/12, `capacityGb` 12/12, `kit` 12/12, `casLatency` 12/12
- Paling bolong: `dieManufacturer` 0/12, `dieArsitektur` 0/12, `tinggiMm` 0/12
- Belum tersentuh (0): tidak ada

## CPU — 30 item

- Rata-rata kolom terisi: 10.9 dari 12
- Paling lengkap: `arsitektur` 30/30, `jumlahCore` 30/30, `jumlahThread` 30/30, `baseClockGhz` 30/30
- Paling bolong: `maxTurboPowerWatt` 9/30
- Belum tersentuh (0): tidak ada

## Storage — 15 item

- Rata-rata kolom terisi: 4.0 dari 10
- Paling lengkap: `capacityGb` 15/15, `nandType` 14/15, `formFactor` 11/15, `interface` 5/15
- Paling bolong: `interface` 5/15, `controller` 2/15, `dramCache` 0/15, `readMbps` 5/15, `writeMbps` 4/15
- Belum tersentuh (0): tidak ada

## GPU — 17 item

- Rata-rata kolom terisi: 5.6 dari 9
- Paling lengkap: `busBit` 16/17, `boostClockMhz` 16/17, `vramGb` 14/17, `vramType` 14/17
- Paling bolong: `tgpWatt` 0/17
- Belum tersentuh (0): tidak ada

## Motherboard — 14 item

- Rata-rata kolom terisi: 8.4 dari 12
- Paling lengkap: `chipset` 14/14, `pcieGen` 14/14, `lanChip` 14/14, `m2Slots` 12/14
- Paling bolong: `rearPorts` 0/14
- Belum tersentuh (0): tidak ada

## PSU — 11 item

- Rata-rata kolom terisi: 4.5 dari 7
- Paling lengkap: `wattage` 11/11, `modular` 8/11, `atxVersion` 8/11, `efficiency` 7/11
- Paling bolong: `fanSizeMm` 3/11
- Belum tersentuh (0): tidak ada

## Casing — 25 item

- Rata-rata kolom terisi: 5.2 dari 9
- Paling lengkap: `formFactor` 20/25, `maxGpuLengthMm` 20/25, `maxCoolerHeightMm` 20/25, `material` 19/25
- Paling bolong: `radiatorSupport` 7/25, `dimensiMm` 3/25, `frontPanel` 6/25
- Belum tersentuh (0): tidak ada

## Cooler — 19 item

- Rata-rata kolom terisi: 3.6 dari 8
- Paling lengkap: `coolerType` 18/19, `fanRpm` 15/19, `socketSupport` 11/19, `fanSizeMm` 8/19
- Paling bolong: `heightMm` 5/19, `maxTdpWatt` 6/19, `noiseDba` 5/19, `radiatorSize` 0/19
- Belum tersentuh (1): be quiet! Pure Rock 3 Black

## Kualitas sumber

- keyakinan tinggi (domain produsen): 122
- keyakinan sedang (retailer/agregator): 21
- Domain teratas: amd.com (19), pcbuilder.net (19), intel.com (11), asus.com (9), gskill.com (8), bequiet.com (8), rog.asus.com (7), asrock.com (7)

## Catatan

- `dieManufacturer`/`dieArsitektur` RAM **kosong di semua item**: G.Skill, Corsair, TeamGroup, dan XPG tidak mencantumkan pabrikan die (SK Hynix/Micron/Samsung/Nanya) di halaman spesifikasi resmi mereka. Nilai hanya bisa diisi dari basis data komunitas (mis. Thaiphoon Burner) atau review, di luar cakupan aturan sumber.
- `arsitektur` GPU kosong untuk kartu NVIDIA/ASUS karena halaman ASUS hanya menyebut nama chip, bukan arsitektur.
- Beberapa halaman retailer (avadirect, sebagian bequiet) tidak dapat diakses; item terkait hanya terisi sebagian.
