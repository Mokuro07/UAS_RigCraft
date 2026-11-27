# Laporan Harga Nyata — RigCraft

Diambil: 2026-11-28  
Sumber: daftar harga **Viraindo** (viraindo.com, daftar harga harian) dan **Rakitan** (rakitan.com). Setiap harga punya URL halaman sumber.

## Sumber yang dicoba

| Situs | Status | Catatan |
|---|---|---|
| viraindo.com | 200 | **dipakai** — daftar harga harian 8 kategori; URL bukti = halaman daftar harga |
| rakitan.com | 200/302 | **dipakai** — perlu cookie dari verifikasi JS; data via endpoint AJAX kategori; URL bukti = halaman produk |
| enterkomputer.com | 403 | diblokir Cloudflare ("Just a moment"), termasuk via browser |
| nanokomputer.com | 429 | rate limit Shopify pada /products.json dan /search |
| bhinneka.com | 200 | tidak menjual komponen DIY (hasil pencarian berupa laptop) |
| dns.co.id / duniakomputer.co.id / buzzcomp.co.id / centralcomputer.co.id / jayacomputer.com | 000 | DNS/koneksi gagal |
| Tokopedia / Shopee / Bukalapak | — | tidak dicoba (marketplace memblokir bot) |

Catatan bukti: Rakitan punya halaman detail per produk. Viraindo tidak punya halaman per produk — URL yang dicantumkan adalah halaman daftar harga kategori tempat baris harga itu berada (harga dicek ulang ada di halaman tersebut).

Cara pakai: `harga.json` berisi `harga: [{id, harga, url, cocok}]`; `cocok` = `persis` (merek+model sama) atau `mirip` (model sama, varian/warna/AIB berbeda). Komponen yang tidak ada di `harga.json` sengaja dibiarkan tanpa harga.

## Ringkasan per tipe

| Tipe | Katalog | Dapat harga | Persis | Mirip | Tidak dapat |
|---|---|---|---|---|---|
| cpu | 30 | 30 | 30 | 0 | 0 |
| gpu | 30 | 17 | 16 | 1 | 13 |
| motherboard | 30 | 14 | 10 | 4 | 16 |
| ram | 28 | 12 | 7 | 5 | 16 |
| storage | 28 | 15 | 9 | 6 | 13 |
| psu | 24 | 11 | 2 | 9 | 13 |
| casing | 30 | 25 | 18 | 7 | 5 |
| cooler | 24 | 19 | 8 | 11 | 5 |
| **total** | **224** | **143** | **100** | **43** | **81** |

## Harga perlu ditinjau (beda >40% antar sumber)

- `gpu-rog-astral-rtx-5080-oc` ASUS ROG Astral RTX 5080 OC: Rp30,500,000 (viraindo) vs Rp46,990,000 (sumber lain) — https://viraindo.com/vga.html
- `gpu-rog-astral-geforce-rtx-5090-32gb-gddr7-oc` ASUS ROG Astral GeForce RTX 5090 32GB GDDR7 OC Edition: Rp61,000,000 (viraindo) vs Rp170,000,000 (sumber lain) — https://viraindo.com/vga.html
- `gpu-prime-geforce-rtx-5070-12gb-gddr7-oc-editi` ASUS Prime GeForce RTX 5070 12GB GDDR7 OC Edition (SFF-Ready): Rp12,600,000 (viraindo) vs Rp18,900,000 (sumber lain) — https://viraindo.com/vga.html
- `gpu-dual-geforce-rtx-5060-8gb-gddr7-oc-edition` ASUS Dual GeForce RTX 5060 8GB GDDR7 OC Edition: Rp6,850,000 (viraindo) vs Rp9,990,000 (sumber lain) — https://viraindo.com/vga.html
- `gpu-challenger-radeon-rx-7600-oc-8gb-rx7600-cl` ASRock Challenger Radeon RX 7600 OC 8GB (RX7600 CL 8GO): Rp5,100,000 (viraindo) vs Rp7,650,000 (sumber lain) — https://viraindo.com/vga.html
- `ram-flare-x5-ddr5-32gb-2x16gb-6000mt-s-cl36-f5` G.Skill Flare X5 DDR5 32GB (2x16GB) 6000MT/s CL36 (F5-6000J3636F16GX2-FX5): Rp5,850,000 (viraindo) vs Rp10,190,000 (sumber lain) — https://viraindo.com/memory.html
- `ram-trident-z5-neo-rgb-ddr5-64gb-2x32gb-6000mt` G.Skill Trident Z5 Neo RGB DDR5 64GB (2x32GB) 6000MT/s CL36 (F5-6000J3636F32GX2-TZ5NR): Rp11,150,000 (viraindo) vs Rp20,380,000 (sumber lain) — https://viraindo.com/memory.html
- `ram-trident-z5-neo-rgb-ddr5-128gb-2x64gb-6000m` G.Skill Trident Z5 Neo RGB DDR5 128GB (2x64GB) 6000MT/s CL36 (F5-6000J3644D64GX2-TZ5NR): Rp25,800,000 (viraindo) vs Rp52,490,000 (sumber lain) — https://viraindo.com/memory.html

## Sanity check CPU (urut harga)

| Harga | Komponen | Sumber |
|---|---|---|
| Rp2,700,000 | Intel Core Ultra 5 225F | viraindo |
| Rp3,300,000 | AMD Ryzen 5 7600 | viraindo |
| Rp3,300,000 | AMD Ryzen 5 8600G | viraindo |
| Rp3,350,000 | Intel Core Ultra 5 225 | viraindo |
| Rp3,400,000 | Intel Core Ultra 5 245KF | viraindo |
| Rp4,050,000 | AMD Ryzen 5 7600X | viraindo |
| Rp4,100,000 | AMD Ryzen 5 9600X | viraindo |
| Rp4,500,000 | Intel Core i5-14600K | viraindo |
| Rp5,000,000 | AMD Ryzen 7 8700G | viraindo |
| Rp5,600,000 | Intel Core Ultra 7 265KF | viraindo |
| Rp5,700,000 | Intel Core Ultra 7 265K | viraindo |
| Rp5,800,000 | AMD Ryzen 7 7700X | viraindo |
| Rp5,850,000 | AMD Ryzen 9 7900 | viraindo |
| Rp5,900,000 | AMD Ryzen 7 9700X | viraindo |
| Rp6,400,000 | Intel Core i7-14700KF | viraindo |
| Rp6,700,000 | Intel Core i7-14700K | viraindo |
| Rp7,400,000 | AMD Ryzen 9 7900X | viraindo |
| Rp7,400,000 | AMD Ryzen 7 7800X3D | viraindo |
| Rp7,800,000 | Intel Core i9-14900KF | viraindo |
| Rp7,900,000 | AMD Ryzen 9 9900X | viraindo |
| Rp8,600,000 | AMD Ryzen 7 9800X3D | viraindo |
| Rp8,700,000 | Intel Core i9-14900K | viraindo |
| Rp8,700,000 | AMD Ryzen 9 7950X | viraindo |
| Rp9,300,000 | AMD Ryzen 7 9850X3D | viraindo |
| Rp11,100,000 | AMD Ryzen 9 9950X | viraindo |
| Rp11,200,000 | AMD Ryzen 9 7950X3D | viraindo |
| Rp11,300,000 | AMD Ryzen 9 9900X3D | viraindo |
| Rp11,900,000 | Intel Core Ultra 9 285K | viraindo |
| Rp12,900,000 | AMD Ryzen 9 9950X3D | viraindo |
| Rp17,500,000 | AMD Ryzen 9 9950X3D2 Dual Edition | viraindo |

### Perlu ditinjau (generasi lebih baru lebih murah, kelas sama)

- Tidak ada inversi antar generasi pada kelas yang sama.

## Sanity check GPU (urut harga)

| Harga | Komponen | Sumber |
|---|---|---|
| Rp1,950,000 | Sapphire Technology Radeon RX 590 | viraindo |
| Rp4,300,000 | ASRock Challenger Intel Arc B570 OC 10GB (B570 CL 10GO) | viraindo |
| Rp5,100,000 | ASRock Challenger Radeon RX 7600 OC 8GB (RX7600 CL 8GO) | viraindo |
| Rp5,850,000 | ASRock Challenger Intel Arc B580 OC 12GB (B580 CL 12GO) | viraindo |
| Rp5,950,000 | ASUS Dual GeForce RTX 5050 8GB GDDR6 | viraindo |
| Rp6,300,000 | ASUS Prime GeForce RTX 5050 8GB GDDR6 OC Edition (SFF-Ready) | viraindo |
| Rp6,850,000 | ASUS Dual GeForce RTX 5060 8GB GDDR7 OC Edition | viraindo |
| Rp8,200,000 | SAPPHIRE PULSE Radeon RX 9060 XT OC 8GB (11350-04-20G) | viraindo |
| Rp8,600,000 | SAPPHIRE PULSE Radeon RX 7800 XT 16GB (11330-02-20G) | viraindo |
| Rp8,700,000 | ASUS Dual GeForce RTX 5060 Ti 8GB GDDR7 OC Edition | viraindo |
| Rp9,700,000 | ASUS TUF Gaming GeForce RTX 5060 Ti 8GB GDDR7 OC Edition | viraindo |
| Rp11,435,000 | SAPPHIRE PULSE Radeon RX 9070 GRE OC 12GB (11354-01-20G) | rakitan |
| Rp12,200,000 | ASRock Challenger Radeon RX 9070 16GB (RX9070 CL 16G) | viraindo |
| Rp12,600,000 | ASUS Prime GeForce RTX 5070 12GB GDDR7 OC Edition (SFF-Ready) | viraindo |
| Rp13,000,000 | SAPPHIRE PULSE Radeon RX 9070 XT 16GB (11348-03-20G) | viraindo |
| Rp30,500,000 | ASUS ROG Astral RTX 5080 OC | viraindo |
| Rp61,000,000 | ASUS ROG Astral GeForce RTX 5090 32GB GDDR7 OC Edition | viraindo |

### Perlu ditinjau (seri lebih baru lebih murah, tier sama)

- Tidak ada inversi antar seri pada tier yang sama.

## Komponen tanpa harga (tidak dicocokkan)

Sengaja dibiarkan kosong — tidak ada harga yang dikarang. Silakan putuskan manual.

### gpu (13)

- NVIDIA FE RTX 5080 Founders Edition
- ASUS TUF Gaming GeForce RTX 5080 16GB GDDR7 OC Edition
- XFX Speedster MERC 310 Radeon RX 7900 XTX Black Edition 24GB (RX-79XMERCB9)
- PowerColor Fighter Radeon RX 7900 GRE OC 16GB (RX 7900 GRE 16G-F/OC)
- ASRock Challenger Radeon RX 7700 XT OC 12GB (RX7700XT CL 12GO)
- EVGA GeForce GTX Titan Z
- ASUS GeForce GTX Titan X
- ASUS GeForce RTX 2060
- ZOTAC GeForce GTX 1080 Ti
- NVIDIA GeForce RTX 2080 Ti
- ASUS Radeon RX VEGA 64
- Sapphire Technology Radeon RX 5700 XT
- EVGA GeForce RTX 2080 SUPER

### motherboard (16)

- MSI B850 Edge WiFi
- MSI Z790 Tomahawk WiFi
- ASRock A620AM-X
- ASUS Prime B860-PLUS WiFi-CSM
- Gigabyte X670 AORUS ELITE AX
- ASUS PRIME X670E-PRO WIFI
- ASUS ROG STRIX X670E-F
- ASUS TUF GAMING X670E-PLUS WIFI
- ASUS ROG CROSSHAIR X670E HERO
- MSI PRO X670-P
- ASRock X670E PRO RS
- ASRock X670E PG LIGHTNING
- ASRock X670E STEEL LEGEND
- MSI MPG X670E Carbon WiFi
- ASUS PROART X670E-CREATOR WIFI
- Gigabyte B650

### ram (16)

- Corsair Vengeance DDR5 16GB (2x8GB) 6000MT/s CL36 (CMK16GX5M2E6000Z36)
- Corsair Vengeance RGB RS DDR5 64GB (2x32GB) 6000MT/s CL40 (CMG64GX5M2D6000Z40)
- G.Skill Trident Z5 CK RGB DDR5 48GB (2x24GB) 8200MT/s CL40 CU-DIMM (F5-8200C4052G24GX2-TZ5CRK)
- TEAMGROUP FF3D548G8200HC38EDC01
- G.Skill F5-8200J4052F24GX2-TZ5RW
- G.Skill F5-8000J4048F24GX2-TZ5RS
- Patriot Memory PVXR532G80C38K
- G.Skill F5-8000J4048F24GX2-TZ5RW
- G.Skill F5-7800J3646H16GX2-TZ5RK
- G.Skill F5-7800J3646H16GX2-TZ5RS
- G.Skill F5-7600J3646G16GX2-TZ5RK
- G.Skill F5-7600J3646G16GX2-TZ5RS
- G.Skill F5-7600J3852F24GX2-TZ5RK
- G.Skill F5-7600J3848F24GX2-TZ5RW
- TEAMGROUP FF4D532G7200HC34ADC01
- TEAMGROUP CTCWD532G7200HC34ADC01

### storage (13)

- Western Digital WD Blue SA510 2TB
- Samsung EVO 970 1TB PCIe Gen3 x4 NVMe M.2-2280 Internal
- Samsung EVO 970. 500GB PCIe NVMe M.2-2280 Internal Solid
- Crucial P1 500GB PCIe Gen3 x4 NVMe M.2-2280 Internal Solid
- Western Digital WD Blue 1TB SATA 3 6Gb/s. M.2-2280 3D NAND Internal
- Samsung EVO 860. 500GB SATA 3 6Gb/s. 2.5" Internal Solid
- Samsung EVO 970 Plus 1TB PCIe Gen3 x4 NVMe M.2-2280
- Samsung EVO 970 Plus 250GB PCIe NVMe M.2-2280 Internal
- Crucial MX500 1TB 3D NAND SATA 3 6Gb/s. 2.5" Internal Solid
- Samsung EVO 970 Plus 500GB PCIe M.2-2280 NVMe Internal
- Samsung SSD 860 EVO 2TB SATA 6Gb/s. 2.5" Internal Solid
- Western Digital WD Blue 1TB SATA 6Gb/s 3D NAND 2.5" Internal Solid
- Sabrent Rocket 1TB PCIe Gen4 NVMe M.2-2280 Extreme

### psu (13)

- be quiet! Power Zone 2 1000W
- ASRock Phantom Gaming PG-1600G
- Thermaltake PS-TPD-0850NNFAGU-3
- Thermaltake Toughpower PF1
- Thermaltake SPD-0700NP
- Thermaltake Toughpower GX1
- Thermaltake PS-SPD-0500NPCWUS-W
- Thermaltake PS-SPD-0430NPCWUS-W
- EVGA 220-G6-0850-X1
- EVGA 220-GT-0650-Y1
- EVGA 220-GT-1300-X1
- EVGA 220-GT-0750-Y1
- EVGA SuperNOVA 1000 G6

### casing (5)

- Lian Li Vector V100RX (Black)
- be quiet! Pure Base 501 Black (BG073)
- Cooler Master MasterBox MB530P ATX Mid-Tower with Three Tempered
- Thermaltake V200 Tempered Glass RGB Edition 12V MB Sync Capable
- be quiet! Pure Base 500 Window Black. ATX. midi tower

### cooler (5)

- Noctua NH-C14S
- be quiet! Dark Rock 5
- be quiet! Pure Rock Slim 3
- Thermaltake TOUGHAIR 310
- SilverStone Argon AR11
