# RigCraft — Spesifikasi Desain UI Mobile (v2)

Target: Flutter 3.x, Android, lebar 360–430 px (360 = baseline), satu tema gelap.
Status dokumen: spesifikasi siap-implementasi. Semua nilai warna, ukuran, dan kontras di bawah
sudah dihitung, bukan perkiraan.

---

## 1. Arah visual

**RigCraft adalah buku katalog suku cadang, bukan aplikasi game.** Permukaannya hangat-gelap seperti
aluminium anodize dan papan kerja bengkel — bukan hitam pekat, bukan biru-slate Tailwind. Seluruh
pemisahan dilakukan dengan **garis rambut 1 px**, bukan bayangan dan bukan glow; tidak ada gradien,
tidak ada glassmorphism, tidak ada neon ungu. Angka harga dan spesifikasi memakai **JetBrains Mono
tabular** sehingga kolom angka rata seperti nota dinas, dan baris spesifikasi memakai **titik-titik
penuntun (dotted leader)** seperti daftar isi manual — ini yang membuat tampilan tidak mungkin
tertukar dengan template AI mana pun. Satu warna sinyal, **tembaga #E2703A**, dipakai hemat: hanya
untuk aksi primer, item navigasi aktif, dan nomor bagian. Tembaga dipilih karena itu warna heatpipe
dan jalur PCB — alasan teknis, bukan alasan dekoratif. Status kecocokan tidak pernah berupa pil
berwarna penuh: selalu **strip dengan batang tepi 3 px + ikon + teks**, sehingga informasi tetap
terbaca tanpa warna (WCAG 1.4.1). Foto komponen diletakkan di atas **pelat kertas #EFEAE0** —
bukan mengambang di latar gelap — karena foto dari marketplace hampir selalu berlatar putih; pelat
kertas menyelesaikan masalah itu sekaligus memberi rasa katalog cetak.

Kesan yang dituju: *alat ukur*, bukan *mainan*. Kalau sebuah layar terasa "ramai dan mengkilap",
itu bug desain, bukan selera.

### 1.1 Yang membuatnya tidak generik (harus dipertahankan)

1. Latar hangat `#1A1815` + permukaan `#22201C` dengan **garis 1 px**, elevasi nol.
2. Aksen **tembaga**, bukan ungu/biru/emerald.
3. **Mono tabular** untuk semua angka; sans untuk semua prosa.
4. **Dotted leader** pada baris spesifikasi & harga.
5. **Nomor bagian** `01 —`/`02 —` dalam mono sebagai penanda struktur (bukan garis dekoratif).
6. Sudut **3–10 px**, bukan 20–28 px.
7. Status = strip bertepi kiri, bukan chip bulat penuh warna.
8. Foto di pelat kertas, rasio tetap 1:1, `contain`, tanpa bayangan.

---

## 2. Sumber data skill (apa yang dipakai, apa yang ditolak)

Dijalankan dengan `ui-ux-pro-max/scripts/search.py`:

| Perintah | Hasil |
|---|---|
| `"pc builder tool mobile dark" --design-system -p RigCraft` | STYLE **Dark Mode (OLED)**; warna slate `#0F172A`/`#1E293B`/`#334155`, aksen `#22C55E`, destruktif `#EF4444`; tipografi **JetBrains Mono / IBM Plex Sans**; efek "minimal glow"; AVOID "light mode default" |
| `"hardware configurator utility mobile" --design-system` | STYLE **Minimalism & Swiss**; palet terang `#F8FAFC` + biru `#2563EB` + oranye `#EA580C`; tipografi Outfit / Work Sans |
| `"technical utility mobile" --domain typography` | #1 **Modern Dark Cinema (Inter System)**; #3 **Dashboard Data (Fira Code + Fira Sans)** — keduanya mono+sans untuk data teknis |
| `"dark technical tool" --domain color` | **Developer Tool / IDE** `#0F172A` + `#22C55E` ("code dark + run green") |
| `"bottom navigation mobile app" --domain ux` | back button predictable (High); sticky nav tidak menutupi konten; keyboard sesuai tipe input; mobile-first |
| `"confirmation dialog destructive delete" --domain ux` | **Confirmation Dialogs** — konfirmasi sebelum hapus (High) |
| `"empty state no content" --domain ux` | **Empty States** — pesan membantu + aksi, bukan layar kosong |
| `"search field accessible" --domain ux` | **No Results** — tampilkan "tidak ada hasil" + saran; autocomplete saat mengetik |
| `"status check warning" --domain icons` | `check`, `check-circle`, `warning`, `warning-circle`, `x-circle`, `info`, `clock`, `circle-notch` (Phosphor, outline) |
| `"device desktop monitor" --domain icons` | `monitor`, `laptop`, `device-mobile` |
| `--stack flutter` (`"form text field validation"`, `"list performance card layout"`, `"image asset cache"`) | `Form` + `GlobalKey`, validasi saat submit, `TextEditingController` + `dispose()`, `const` konstruktor, `ValueKey` untuk item list stateful, `RepaintBoundary` untuk animasi, `SizedBox` untuk jarak |

**Diterima:** DNA teknis (JetBrains Mono untuk angka, sans netral untuk prosa), tema gelap sebagai
satu-satunya tema, semantik hijau/kuning/merah untuk status, aturan UX navigasi & dialog & empty
state, keluarga ikon outline 20 px.

**Ditolak, dengan alasan:**
- Hex `#0F172A` / `#1E293B` / `#334155` / `#22C55E` — itu pasangan slate+emerald bawaan Tailwind yang
  muncul di hampir setiap template AI. Diganti palet hangat + tembaga.
- "Dark Mode (OLED)" menyarankan hitam pekat; hitam pekat + glow adalah klise aplikasi gaming.
  Latar `#1A1815` dipilih agar permukaan masih punya perbedaan tonal yang terbaca di layar AMOLED.
- **Minimalism & Swiss** (hasil pencarian kedua) — arah terang/biru korporat; cocok untuk SaaS, tapi
  menghapus seluruh karakter teknis yang dibutuhkan katalog komponen. Tidak dipakai.
- "Minimal glow / text-shadow" — dilarang di dokumen ini (lihat §12).
- `phosphor_flutter` sebagai dependensi baru — 8 glyph tidak sepadan dengan satu paket baru.
  Dipakai **Material Icons bawaan Flutter** (outline, sudah tree-shaken), dengan tabel pemetaan §7.
  Ini keputusan sadar, bukan kelalaian.

**Pencarian yang gagal:** `--domain icons "component category icons"`, `"cpu chip hardware"`, dan
`"navigation icon set"` mengembalikan **0 hasil**. Dataset ikon hanya berisi 105 ikon umum
(navigasi/aksi/status/perangkat) dan tidak punya ikon per kategori komponen PC. Pemetaan ikon
kategori di §7 karena itu **buatan sendiri** berdasarkan ikon Material yang tersedia — bukan hasil
pencarian. Domain `icons` yang berhasil dipakai hanya untuk ikon status dan perangkat.

---

## 3. Token warna

Nama token = nama kelas di `DESIGN_TOKENS.dart`.

| Token | Hex | Fungsi |
|---|---|---|
| `bg` | `#1A1815` | latar aplikasi (scaffold) |
| `surface` | `#22201C` | kartu, kolom input, app bar, nav bar |
| `surfaceRaised` | `#2B2823` | sheet, dialog, menu, kartu terpilih |
| `border` | `#3E3A33` | garis rambut 1 px, pemisah dekoratif |
| `borderStrong` | `#847C6E` | batas kontrol interaktif (input, tombol sekunder, chip) |
| `paper` | `#EFEAE0` | pelat foto komponen |
| `textPrimary` | `#F3EFE6` | judul, isi, angka utama |
| `textSecondary` | `#9A9285` | label, keterangan, satuan |
| `textDisabled` | `#6A635A` | kontrol nonaktif (dikecualikan WCAG) |
| `accent` | `#E2703A` | aksi primer, nav aktif, nomor bagian |
| `accentPressed` | `#C85F2C` | state tekan aksen |
| `onAccent` | `#1A1815` | teks/ikon di atas `accent` |
| `success` | `#5FCB84` | "Cocok" |
| `warning` | `#E9B949` | "Perhatian" |
| `danger` | `#F2705F` | "Tidak cocok", hapus |
| `focusRing` | `#E2703A` | fokus keyboard/TV 2 px |
| `scrim` | `#000000` @ 62% | di belakang sheet/dialog |

### 3.1 Kontras terukur (WCAG 2.1)

Teks normal butuh ≥ 4,5:1; batas kontrol non-teks butuh ≥ 3:1.

| Pasangan | Rasio | Lolos |
|---|---|---|
| `textPrimary` #F3EFE6 di `bg` #1A1815 | **15,44:1** | AA, AAA |
| `textPrimary` di `surface` #22201C | **14,17:1** | AA, AAA |
| `textPrimary` di `surfaceRaised` #2B2823 | **12,79:1** | AA, AAA |
| `textSecondary` #9A9285 di `bg` | **5,76:1** | AA |
| `textSecondary` di `surface` | **5,28:1** | AA |
| `textSecondary` di `surfaceRaised` | **4,77:1** | AA |
| `accent` #E2703A di `bg` | **5,58:1** | AA |
| `accent` di `surface` | **5,12:1** | AA |
| `accent` di `surfaceRaised` | **4,62:1** | AA (batas bawah — jangan dipakai untuk teks < 14 px) |
| `onAccent` #1A1815 di atas `accent` | **5,58:1** | AA |
| `success` #5FCB84 di `surface` | **8,02:1** | AA, AAA |
| `warning` #E9B949 di `surface` | **8,91:1** | AA, AAA |
| `danger` #F2705F di `surface` | **5,62:1** | AA |
| `borderStrong` #847C6E di `surface` | **3,94:1** | ≥3:1 untuk batas kontrol |
| `paper` #EFEAE0 vs `bg` | **14,78:1** | pemisahan pelat jelas |
| `textPrimary` di `paper` | **14,78:1** | AA, AAA |
| `textDisabled` #6A635A di `bg` | 2,99:1 | dikecualikan (disabled) |

**Aturan keras turunan pengukuran:**
- Di atas permukaan bertinta (tint 14 %), label **wajib** `textPrimary` (10,5–11,7:1). Teks berwarna
  di atas tint-nya sendiri gagal: `accent` di tint aksen hanya **4,23:1** → dilarang.
- `accent` sebagai warna teks hanya di `bg`/`surface`, tidak pernah di `surfaceRaised` untuk teks < 14 px.
- `paper` hanya untuk gambar. Teks `accent` di atas `paper` = **2,65:1** → dilarang.
- Warna tidak pernah menjadi satu-satunya penanda status (selalu + ikon + teks).

---

## 4. Tipografi

Dua keluarga, keduanya di-bundle sebagai aset (`assets/fonts/`), bukan `google_fonts` (hindari
unduhan runtime di jaringan lambat).

- **IBM Plex Sans** — 400, 500, 600. Semua prosa, judul, label.
- **JetBrains Mono** — 400, 500, 700. Semua angka, satuan, kode status, nomor bagian.

Fallback bila aset gagal dimuat: `Roboto` (sans) dan `monospace`.

| Token | px / tinggi baris | Bobot | Letter-spacing | Pakai |
|---|---|---|---|---|
| `display` | 32 / 38 (1.19) | 600 | −0,8 | judul layar utama (Beranda, nama bundle) |
| `title` | 24 / 30 (1.25) | 600 | −0,4 | judul bagian, judul sheet |
| `subtitle` | 18 / 24 (1.33) | 600 | −0,2 | nama komponen di kartu, judul grup form |
| `body` | 16 / 24 (1.5) | 400 | 0 | isi, deskripsi, teks penjelasan |
| `bodyMedium` | 16 / 24 | 500 | 0 | isi yang perlu ditekankan (nilai field) |
| `label` | 14 / 20 (1.43) | 500 | 0 | label field, tombol, item nav |
| `caption` | 13 / 18 (1.38) | 400 | 0 | keterangan, helper text, alasan sekunder |
| `overline` | 12 / 16 (1.33) | 500 mono | +0,6, UPPERCASE | penanda bagian, label kolom, badge |
| `numeric` | 16 / 20 | 500 mono | 0 | harga, watt, mm, GB |
| `numericLg` | 22 / 28 | 600 mono | −0,2 | total harga, angka statistik |
| `micro` | 11 / 15 | 500 | +0,2 | teks di dalam chip/ikon, satuan kecil |

Aturan:
- Angka **selalu** `fontFeatures: [FontFeature.tabularFigures()]` + keluarga mono. Tidak ada angka
  proporsional di kolom mana pun (mencegah harga "melompat" saat berubah).
- Maksimum 3 tingkat ukuran per layar. Jangan campur `display` dan `numericLg` di satu blok.
- Body minimal 16 px. Tidak ada teks < 11 px di seluruh aplikasi.
- Dukungan `textScaler` sistem sampai 1,3×: semua tinggi baris memakai `height` relatif, semua kartu
  memakai tinggi minimum (bukan tinggi tetap), label boleh membungkus 2 baris.
- Jangan pernah memakai `letterSpacing` negatif pada `body`/`caption`.
- Prosa panjang (penjelasan alasan) dibatasi 46 karakter per baris efektif dengan padding 16 px;
  pada 360 px ini otomatis tercapai.

---

## 5. Spasial, radius, bayangan

### 5.1 Jarak (kelipatan 4)

| Token | Nilai | Pakai |
|---|---|---|
| `s1` | 4 | jarak ikon–teks, dalam chip |
| `s2` | 8 | jarak antar elemen sekawan, gap baris |
| `s3` | 12 | padding dalam kartu, gap antar kartu |
| `s4` | 16 | gutter layar kiri/kanan, padding section |
| `s5` | 24 | jarak antar section |
| `s6` | 32 | jarak sebelum blok CTA / antar grup besar |
| `s7` | 48 | ruang atas layar kosong (empty state) |

Gutter horizontal: **16 px** pada 360–430 px. Tidak ada layar yang memakai gutter berbeda.
Tidak ada nilai ganjil (5, 7, 10, 14, 18) di mana pun.

### 5.2 Radius

| Token | Nilai | Pakai |
|---|---|---|
| `rXs` | 3 | chip filter, kolom input, badge |
| `rSm` | 6 | kartu komponen, tombol, pelat foto |
| `rMd` | 10 | bottom sheet, dialog, kartu statistik |
| `rPill` | 999 | **hanya** titik status 8 px dan avatar |

Tidak ada sudut > 12 px pada elemen persegi. Kartu dengan radius 20+ px langsung ditolak.

### 5.3 Bayangan

- Kartu, tombol, app bar, nav bar, chip: **tanpa bayangan**. Pemisahan = `border` 1 px.
- Bottom sheet: `BoxShadow(color: Color(0x80000000), offset: Offset(0, -8), blurRadius: 24)`.
- Dialog: `BoxShadow(color: Color(0x8C000000), offset: Offset(0, 16), blurRadius: 40)`.
- Tidak ada `BoxShadow` berwarna, tidak ada `blurRadius` < 16 pada overlay, tidak ada glow.

### 5.4 Target sentuh

Minimum **48×48 dp** (Material/Android; melebihi ambang 44 pt). Bila ikon visual 20–24 px, bungkus
dengan `SizedBox(width: 48, height: 48)` + `IconButton` atau `InkWell`. Jarak antar target ≥ 8 px.
Baris daftar memiliki tinggi minimum **64 px** agar seluruh baris bisa ditekan.

---

## 6. Elevasi & kedalaman

Hanya 3 tingkat, dan semuanya dibedakan oleh warna + garis, bukan bayangan:

| Tingkat | Permukaan | Penanda |
|---|---|---|
| 0 — kanvas | `bg` | — |
| 1 — kartu/blok | `surface` | `border` 1 px, `rSm` |
| 2 — overlay | `surfaceRaised` | `border` 1 px + bayangan §5.3 + `scrim` 62 % |

Tidak ada tingkat 3. Tidak ada kartu di dalam kartu; bila butuh sub-blok, pakai pemisah 1 px
`border` di dalam kartu, bukan kartu baru.

---

## 7. Ikon

Keluarga: **Material Icons** bawaan Flutter, gaya outline, ketebalan seragam.
Ukuran token: `iconSm` 16, `iconMd` 20 (default), `iconLg` 24, `iconXl` 32.
Satu layar hanya memakai satu ukuran ikon untuk satu hierarki.

| Kebutuhan | Ikon |
|---|---|
| Beranda | `Icons.home_outlined` / aktif `Icons.home` |
| Rakit (builder) | `Icons.build_outlined` |
| Siap pakai (bundle) | `Icons.inventory_2_outlined` |
| Profil | `Icons.person_outline` |
| Admin — Ringkasan | `Icons.dashboard_outlined` |
| Admin — Komponen | `Icons.memory` |
| Admin — Bundle | `Icons.inventory_2_outlined` |
| Cari | `Icons.search` |
| Filter | `Icons.tune` |
| Kembali | `Icons.arrow_back` |
| Tambah | `Icons.add` |
| Ubah | `Icons.edit_outlined` |
| Hapus | `Icons.delete_outline` |
| Cocok | `Icons.check_circle_outline` |
| Perhatian | `Icons.warning_amber_rounded` |
| Tidak cocok | `Icons.cancel_outlined` |
| Dipilih | `Icons.radio_button_checked` |
| Tutup sheet | `Icons.close` |
| Muat ulang | `Icons.refresh` |

**Ikon kategori komponen (pemetaan buatan sendiri — tidak ada di dataset skill):**

| Tipe | Ikon |
|---|---|
| casing | `Icons.desktop_windows_outlined` |
| cpu | `Icons.memory` |
| motherboard | `Icons.developer_board_outlined` |
| gpu | `Icons.videogame_asset_outlined` |
| cooler | `Icons.ac_unit` |
| ram | `Icons.dns_outlined` |
| storage | `Icons.storage` |
| psu | `Icons.bolt` |

Aturan: tidak ada emoji sebagai ikon; ikon dekoratif di samping teks diberi `excludeFromSemantics: true`;
ikon tunggal yang bisa ditekan wajib punya `tooltip`/`Semantics(label:)`; ikon bermakna minimal 3:1
terhadap latar (semua ikon di sini memakai `textSecondary` 5,28:1 atau warna status ≥ 5:1).

---

## 8. Spesifikasi komponen

Semua ukuran dalam dp. Semua state wajib ada: default, pressed, focused, disabled, dan (bila data)
loading/empty/error.

### 8.1 Kartu komponen (dengan gambar)

```
┌──────────────────────────────────────────────┐  surface, border 1px, rSm, TANPA bayangan
│ ┌────────┐  Nama komponen (subtitle, 2 baris  │  padding 12
│ │ foto   │  maks, ellipsis)                   │  gap 12
│ │ 1:1    │  ─────────────────────────         │
│ │ paper  │  Socket AM5 · DDR5 · 65 W          │  caption textSecondary
│ │ 72×72  │  Rp 2.549.000            [Cocok]   │  numeric mono + strip
│ └────────┘                                     │
└──────────────────────────────────────────────┘
```

- Tinggi minimum 96 px. Pelat foto: 72×72, `paper`, `rSm`, `Image.asset(fit: BoxFit.contain)`,
  padding dalam 4 px. Placeholder saat gambar gagal/muat: kotak `paper` + `Icons.memory`
  berwarna `textDisabled`, **ukuran tetap** (tidak ada layout shift).
- Nama: `subtitle`, maksimum 2 baris, `TextOverflow.ellipsis`, `maxLines: 2`.
- Baris spesifikasi: `caption`, satu baris, `ellipsis`, pemisah `·` (U+00B7).
- Harga: `numeric` mono rata kiri; status di kanan memakai varian `inline` (§8.4).
- State terpilih: `border` 1,5 px `accent` + latar `surfaceRaised` + ikon `Icons.radio_button_checked`
  di kanan atas. **Bukan** border tebal berwarna + glow.
- State tidak cocok: opasitas isi 0,55, harga tetap terbaca, ketuk membuka sheet alasan (§8.5),
  **tidak** memilih komponen. Kunci (`lock`) tidak dipakai; cukup status.
- Tekan: `InkWell` dengan `splashColor: Color(0x1AE2703A)`, `highlightColor: Color(0x0FE2703A)`,
  radius mengikuti kartu. Tidak ada perubahan ukuran/posisi (tidak ada `scale`).

### 8.2 Tombol

**Primer** — tinggi 48, radius `rSm`, latar `accent`, teks `onAccent` `label` 500, padding horizontal 20,
lebar penuh pada layar form/sheet. Pressed: `accentPressed` + `InkWell` overlay 8 % hitam.
Disabled: latar `surfaceRaised`, teks `textDisabled`, tanpa ripple, `Semantics(enabled: false)`.
Loading: label tetap, spinner 16 px `onAccent` di kiri, tombol nonaktif (`onPressed: null`), lebar
tidak berubah.

**Sekunder** — tinggi 48, latar transparan, `border` 1,5 px `borderStrong`, teks `textPrimary`
`label` 500. Pressed: latar `Color(0x14F3EFE6)`. Dipakai untuk "Batal", "Ubah", "Lihat semua".

**Ikon** — kotak 48×48, ikon 20 `textPrimary`, tanpa latar. Pressed: lingkaran 40 px
`Color(0x14F3EFE6)`. Wajib `tooltip`. Varian destruktif: ikon `danger`.

**Teks** — tanpa kotak, `label` 500 `accent`, tinggi area sentuh 48. Hanya untuk aksi tersier
("Bersihkan", "Muat ulang").

Aturan: satu tombol primer per layar. Aksi destruktif tidak pernah memakai `accent`.

### 8.3 Chip filter

- Tinggi 36, radius `rXs` (3), padding horizontal 12, `label` 500.
- Tidak aktif: latar transparan, `border` 1 px `borderStrong`, teks `textSecondary`.
- Aktif: latar `accent`, teks `onAccent`, tanpa border. **Tanpa** centang (warna + posisi cukup,
  tapi status dibacakan lewat `Semantics(selected: true)`).
- Baris chip: `SingleChildScrollView(horizontal)` dengan `padding: EdgeInsets.symmetric(horizontal: 16)`,
  gap 8. Tidak pernah membungkus ke 2 baris (menghindari tinggi header berubah).
- Chip tidak boleh memuat lebih dari 18 karakter; label lebih panjang dipendekkan di sumber data.
- Scrollbar tidak ditampilkan; beri `fade` tepi kanan 16 px bila masih ada item tersembunyi.

### 8.4 Bilah status kecocokan

Tiga varian, semuanya **bukan** pil penuh warna.

**`full`** (ringkasan rakitan, di atas daftar):
```
▌ ✓  Semua komponen cocok                                    surface, border 1px, rSm
▌    8 dari 8 komponen lolos pemeriksaan                      batang kiri 3px = success
```
- Tinggi minimum 56, padding 12 (kiri 15 = 12 + 3 batang), batang tepi kiri 3 px warna status,
  ikon 20 warna status, judul `label` 500 `textPrimary`, subjudul `caption` `textSecondary`.
- Warna status: `success` / `warning` / `danger`. Untuk "Dipilih" jangan pakai strip status;
  gunakan penanda terpilih pada kartu.

**`inline`** (di dalam kartu komponen): ikon 16 + teks `micro` 500, warna status, tanpa latar.
Tinggi 20. Contoh: `✓ Cocok`, `! Perhatian`, `✕ Tidak cocok`.

**`meter`** (kebutuhan daya, di ringkasan): rel tinggi 6 px `surfaceRaised` dengan `rPill`,
isi `success` (≤ 80 %), `warning` (80–95 %), `danger` (> 95 %), teks di kanan `numeric` mono:
`412 W / 650 W`. Selalu disertai label teks, tidak hanya warna.

### 8.5 Sheet alasan penolakan

`showModalBottomSheet(isScrollControlled: true, backgroundColor: Colors.transparent)`.
- Wadah: `surfaceRaised`, radius atas `rMd`, `border` 1 px, `scrim` 62 %, tinggi maksimum 85 % layar,
  `SafeArea(top: false)`.
- Urutan: gagang 32×4 `border` (di tengah, margin atas 8) → judul `title` ("Kenapa tidak cocok?") →
  nama komponen `caption textSecondary` → daftar alasan → saran → tombol.
- Satu alasan = satu blok: baris `overline` mono (`KODE: GPU_PANJANG`) → `body` pesan (kalimat
  lengkap) → `caption textSecondary` nilai yang bertentangan, contoh
  `Panjang kartu 320 mm · batas casing 300 mm` → bila ada saran, strip `success` tipis berisi
  `Ganti ke: RTX 4060 (240 mm)`.
- Pemisah antar alasan: `border` 1 px, jarak 16.
- Tombol bawah: sekunder "Tutup" lebar penuh; bila ada saran, tombol primer "Pakai saran".
- `DraggableScrollableSheet` tidak dipakai; cukup `ListView` di dalam `ConstrainedBox`.

### 8.6 Kolom pencarian

- Tinggi 44 (boleh 48 pada layar admin), radius `rXs`, latar `surface`, `border` 1 px `borderStrong`
  (2 px `accent` saat fokus), ikon `search` 20 `textSecondary` di kiri (padding 12).
- Placeholder `caption` `textSecondary`: "Cari komponen, mis. RTX 4060".
- Ikon hapus (`Icons.close`) 20 di kanan, hanya muncul bila teks tidak kosong; area sentuh 44.
- `textInputAction: TextInputAction.search`, `keyboardType: TextInputType.text`,
  `autocorrect: false`, `enableSuggestions: false`.
- Debounce 250 ms sebelum memfilter. Saat kosong dan fokus: tampilkan "Pencarian terakhir" (maks 5,
  dari `shared_preferences`) sebagai baris 48 px dengan ikon `history`.
- Tanpa hasil: bukan layar kosong — tampilkan `overline` "TIDAK ADA HASIL", `body` "Tidak ada
  komponen yang cocok dengan «kata kunci»", `caption` saran ("Coba kata yang lebih pendek, atau
  hapus filter kategori"), dan tombol teks "Hapus filter".

### 8.7 Formulir (tambah/ubah komponen, bundle)

- Label **selalu terlihat di atas field** (`label` 500 `textPrimary`), bukan placeholder-only.
  Placeholder hanya contoh format.
- Field: tinggi 48, radius `rXs`, latar `surface`, `border` 1 px `borderStrong`; fokus 2 px `accent`;
  error 1,5 px `danger` + ikon 16 + pesan `caption` `danger` di bawah field (jarak 4).
- Helper text `caption` `textSecondary` di bawah field, jarak 4, menjelaskan satuan:
  "Panjang kartu dalam mm (contoh: 320)".
- Field angka: `keyboardType: TextInputType.number`, `inputFormatters` hanya digit, suffix satuan
  (`mm`, `W`, `GB`) dalam `numeric` `textSecondary`. Field harga: prefix `Rp `.
- Field wajib ditandai `*` setelah label (`danger`), dan form menyatakan "Field bertanda * wajib diisi"
  sekali di atas.
- Grup field memakai judul `overline` + pemisah 1 px, jarak 24 antar grup. Field yang tidak relevan
  untuk tipe terpilih **disembunyikan**, bukan dinonaktifkan (formulir punya banyak field teknis per tipe).
- Validasi saat submit (`_formKey.currentState!.validate()`), bukan tiap ketikan. Setelah gagal:
  scroll ke field pertama yang salah + fokus, dan tampilkan ringkasan error di atas form.
- Perubahan belum disimpan → konfirmasi sebelum keluar (`PopScope` + dialog).
- Keyboard: `resizeToAvoidBottomInset: true`, aksi form di `SafeArea` + `padding` 16, tombol simpan
  tetap terlihat (bukan tertutup keyboard).
- Field read-only (mis. ID) dirender `readOnly: true` dengan latar `surfaceRaised` + keterangan asal
  nilai — bukan `enabled: false`.

### 8.8 Dialog konfirmasi hapus

`showDialog` + `AlertDialog` kustom.
- Wadah `surfaceRaised`, radius `rMd`, padding 24, lebar maksimum 320 (pada 360 px otomatis 328 − 32 gutter).
- Ikon `delete_outline` 24 `danger` di atas, judul `title` "Hapus komponen?", isi `body`
  menyebut **nama konkret**: "«RTX 4060 8 GB» akan dihapus dari katalog. Tindakan ini tidak bisa
  dibatalkan." Bila komponen dipakai bundle: tambahkan `caption` `warning`
  "Dipakai di 3 bundle — bundle tersebut akan kehilangan komponen ini."
- Aksi: "Batal" (sekunder, kiri) dan "Hapus" (primer **berlatar `danger`, teks `onAccent`**, kanan).
  Tombol hapus tidak pernah `accent`.
- Fokus awal pada "Batal"; `barrierDismissible: false` untuk hapus; Escape/back = Batal.
- Setelah sukses: `SnackBar` 4 detik "Komponen dihapus" + aksi "Urungkan" (undo) bila memungkinkan.
- `SnackBar`: latar `surfaceRaised`, `border` 1 px, teks `label` `textPrimary`, radius `rSm`,
  margin 16, tidak menutupi nav bar (`behavior: SnackBarBehavior.floating` + margin bawah = tinggi nav + 16).

### 8.9 Navigasi bawah

- Tinggi 64 + `MediaQuery.padding.bottom`; latar `surface`; **hanya** garis atas 1 px `border`,
  tanpa bayangan, tanpa `elevation`.
- 4 item maksimum, selalu ikon + label (`label` 12/16 500). Ikon 24.
- Item aktif: ikon terisi + label `accent` + indikator 2 px `accent` selebar 24 di atas ikon
  (bukan pil latar penuh, bukan titik).
- Item nonaktif: `textSecondary`. Pressed: `Color(0x14F3EFE6)`.
- Area sentuh tiap item minimal 64×48; `Semantics(selected: true)` pada item aktif.
- Nav user: Beranda · Rakit · Siap Pakai · Profil.
  Nav admin: Ringkasan · Komponen · Bundle · Profil.
- Konten daftar wajib punya `padding.bottom = 64 + safe area + 16` agar tidak tertutup nav.
- Nav tidak pernah disembunyikan saat scroll dan tidak pernah dipakai untuk sub-navigasi.

### 8.10 Kartu statistik admin

```
┌───────────────────┐
│ KOMPONEN          │  overline mono textSecondary
│ 42                │  numericLg mono textPrimary
│ 8 kategori        │  caption textSecondary
└───────────────────┘  surface, border 1px, rSm, padding 16
```
- Grid 2 kolom pada 360 px (`childAspectRatio` ≈ 1.35), gap 12.
- Angka wajib mono tabular; tidak ada ikon besar dekoratif di dalam kartu (angka adalah fokusnya).
- Varian "perlu perhatian" memakai batang tepi kiri 3 px `warning` + ikon 16 `warning` di samping
  `overline`, bukan latar kuning penuh.
- Bila angka 0: tetap tampil `0` + `caption` penjelas ("Belum ada bundle"), bukan kartu kosong.
- Loading: skeleton 3 kartu dengan blok `surfaceRaised` berdenyut halus (opacity 0,4→0,7, 900 ms),
  ukuran identik dengan kartu asli.

---

## 9. Tata letak per layar

Semua layar: `SafeArea` (kecuali area yang memang di bawah nav), gutter 16, `ListView`/`CustomScrollView`
dengan `padding.bottom` yang memperhitungkan nav bar, dan app bar tinggi 56 tanpa bayangan dengan
garis bawah 1 px `border` (hilang saat daftar di-scroll ke atas, tanpa animasi warna).

**1. Beranda (user).** App bar: kiri `overline` "RIGCRAFT" + judul `title` sapaan singkat; kanan tombol
ikon cari 48×48. Isi dari atas: (a) kartu ringkasan rakitan berjalan — `overline` "RAKITAN AKTIF",
nama build `subtitle`, progress 8 langkah sebagai 8 blok 4 px (terisi `accent`, kosong `surfaceRaised`),
`numeric` "5/8 komponen", total harga `numericLg`, strip status `full`, tombol primer "Lanjut merakit"
48 px; (b) judul bagian `01 — MULAI` (`overline` mono + garis 1 px memanjang ke kanan) lalu dua tombol
sekunder selebar kolom ("Rakit dari nol", "Pilih dari bundle"); (c) `02 — KATEGORI` berisi grid 2×4
kartu kategori (ikon 20 + nama `label` + jumlah `caption`), tinggi kartu 72; (d) `03 — RAKITAN
TERSAVED` berisi 2 kartu terakhir + tombol teks "Lihat semua". Bila belum ada rakitan: ganti (a) dengan
blok kosong 160 px berisi `overline` "BELUM ADA RAKITAN", `body` penjelas, tombol primer "Mulai rakit".

**2. Daftar komponen per kategori.** App bar: kembali 48×48, judul kategori `title`, kanan tombol
filter 48×48 dengan badge jumlah filter aktif (`micro` di lingkaran 16 `accent`). Di bawah app bar:
kolom pencarian (§8.6), lalu baris chip filter (merek/socket/rentang harga) 36 px, lalu baris hasil
`caption` "24 komponen · urut: harga terendah" dengan tombol teks "Ubah urutan". Isi: daftar kartu
komponen (§8.1) gap 12, masing-masing 96 px. Footer daftar: `caption` "Sudah semua" bila habis.
Empty state (§8.6). Seluruh kartu bisa ditekan; yang tidak cocok membuka sheet alasan.

**3. Pemilih langkah demi langkah (builder).** App bar: kembali (dengan konfirmasi bila ada perubahan),
judul `overline` "LANGKAH 3 DARI 8", kanan tombol teks "Bersihkan". Di bawah: judul langkah `title`
("Pilih Motherboard") + `caption` ringkas syarat yang sudah terkunci ("Socket AM5 · DDR5 · maks. 4 slot")
dalam satu baris yang bisa digulir horizontal, bukan kotak. Lalu stepper ringkas: 8 blok 4 px
(terisi/aktif/kosong) + label `micro` nama langkah aktif. Lalu daftar kartu komponen (§8.1) dengan
komponen tidak cocok tetap tampil (opasitas 0,55) di urutan bawah. Bawah layar: bar ringkasan tetap
(tinggi 72 + safe area, latar `surface`, garis atas 1 px) berisi `overline` "TOTAL", `numericLg` harga,
dan tombol primer "Lanjut" 48×120 di kanan; bila langkah opsional, tombol sekunder "Lewati" di kiri.

**4. Ringkasan rakitan.** App bar: judul "Ringkasan", kanan tombol ikon "Simpan" 48×48. Isi: strip
status `full` paling atas (§8.4), lalu baris 8 slot komponen — tiap baris 64 px: ikon kategori 20,
nama komponen `body`, harga `numeric` mono rata kanan, garis pemisah 1 px; slot kosong menampilkan
`overline` "BELUM DIPILIH" + tombol teks "Pilih" (48 px). Setelah slot: meter daya (§8.4) dengan
`412 W / 650 W`, lalu blok "Catatan" berisi daftar `warning`/`danger` (bila ada) memakai strip `full`
varian ringkas. Paling bawah: total `numericLg` + `caption` "Estimasi harga, belum termasuk ongkir",
lalu dua tombol: primer "Simpan rakitan", sekunder "Bagikan ringkasan". Bar total tidak dibuat sticky
di sini karena halaman ini memang halaman total.

**5. Alasan komponen ditolak.** Bukan layar; sheet §8.5.

**6. Daftar bundle siap pakai.** App bar: judul "Siap Pakai", kanan tombol ikon cari. Di bawah: baris
chip kategori bundle ("Semua", "Gaming 1080p", "Kerja & Kuliah") 36 px. Isi: kartu bundle tinggi
minimum 132 px — `overline` kategori, nama `subtitle` (2 baris), `caption` deskripsi (2 baris),
lalu baris bawah: total `numeric` mono + `caption` "8 komponen" + tombol teks "Lihat isi" (48 px).
Kartu bisa ditekan untuk membuka detail; di detail, daftar komponen memakai baris 56 px + tombol
primer "Pakai bundle ini" yang menyalin ke rakitan aktif (dengan konfirmasi bila rakitan aktif
sudah berisi). Empty state: `overline` "BELUM ADA BUNDLE" + `caption` "Admin belum menambahkan
bundle." (user tidak diberi tombol tambah).

**7. Rakitan tersimpan.** App bar: judul "Rakitan Saya". Isi: baris 72 px per rakitan — nama `body`
500, `caption` "Diperbarui 12 Nov · 8 komponen", harga `numeric` mono, garis 1 px; geser kiri untuk
hapus **tidak** dipakai (tersembunyi); hapus lewat menu `⋮` 48×48 di kanan baris → dialog §8.8.
Ketuk baris = muat rakitan (dengan konfirmasi bila ada rakitan aktif belum disimpan). Empty state
dengan tombol primer "Mulai rakit".

**8. Profil.** App bar: judul "Profil". Isi: blok identitas (avatar 48 lingkaran `surfaceRaised` +
inisial `subtitle` mono, nama `subtitle`, peran `overline` "PENGGUNA" / "ADMIN"), lalu daftar baris
56 px: "Rakitan tersimpan", "Tentang aplikasi", "Bantuan & istilah" (membuka daftar istilah teknis),
"Keluar". Tiap baris: ikon 20, label `body`, chevron 16 `textSecondary`. "Keluar" dipisah garis
1 px dan diberi warna `danger` (§9 aturan destructive separation). Tidak ada kartu bersarang.

**9. Admin — Dashboard.** App bar: `overline` "ADMIN", judul "Ringkasan", kanan tombol ikon refresh.
Isi: grid 2 kolom kartu statistik (§8.10) — "Komponen 42 / 8 kategori", "Bundle 6 / 3 kategori";
lalu strip `full` varian `warning` bila ada data tidak lengkap ("3 komponen belum punya foto");
lalu bagian `01 — AKSI CEPAT` berisi dua tombol sekunder lebar penuh ("Tambah komponen",
"Tambah bundle"); lalu `02 — TERBARU` berisi 3 baris komponen terakhir diubah (48 px, nama + waktu
`caption`). Tidak ada grafik di dashboard ini — datanya terlalu kecil untuk grafik.

**10. Admin — Daftar komponen.** App bar: judul "Komponen", kanan tombol ikon tambah 48×48. Di bawah:
kolom pencarian + chip filter tipe (8 chip, horizontal scroll). Isi: baris 72 px per komponen —
pelat foto 40×40 `paper`, nama `body` (1 baris ellipsis) + `caption` "CPU · Socket AM5 · Rp 2.549.000",
lalu dua tombol ikon 48×48 (ubah, hapus) di kanan. Baris dipisah 1 px, tanpa kartu per baris (daftar
padat, bukan kartu bertumpuk). Hapus → dialog §8.8. Swipe-to-delete tidak dipakai. Empty state
dengan tombol primer "Tambah komponen".

**11. Admin — Form komponen.** App bar: kembali (konfirmasi bila berubah), judul "Tambah komponen" /
"Ubah komponen", kanan tombol teks "Simpan" (48 px). Isi: pemilih tipe sebagai 8 chip di atas
(mengubah tipe menyembunyikan field tak relevan, dengan konfirmasi bila sudah ada isian); grup
"Umum" (nama, harga, foto, deskripsi singkat); grup "Teknis" sesuai tipe (socket, TDP, panjang,
slot, dsb., dengan satuan di suffix); grup "Catatan internal" (opsional, `caption` penjelas).
Jarak antar grup 24, pemisah 1 px. Tombol simpan lebar penuh 48 di akhir + `SafeArea`.
Bila field > 12, tetap satu halaman dengan grup yang bisa dilipat (`ExpansionTile` tanpa border
bawaan, indikator chevron sendiri) — bukan wizard, karena admin sering mengubah satu field saja.

**12. Admin — Kelola bundle.** App bar: judul "Bundle", kanan tombol ikon tambah. Isi: baris 80 px per
bundle — nama `body` 500, `caption` "Gaming 1080p · 8 komponen", total `numeric` mono, tombol ikon
ubah/hapus 48×48. Form bundle: nama, kategori (chip pilihan + opsi "baru"), deskripsi, lalu pemilih
komponen per slot (8 baris 56 px; ketuk membuka sheet pencarian komponen bertipe itu). Validasi:
semua slot wajib terisi sebelum simpan aktif (tombol disabled + `caption` penjelas "3 slot belum
diisi" di atas tombol). Hapus → dialog §8.8 dengan nama bundle.

---

## 10. Gerak (motion)

| Token | Durasi | Kurva | Pakai |
|---|---|---|---|
| `mFast` | 120 ms | `Curves.easeOut` | ripple, state tekan, perubahan ikon nav |
| `mBase` | 180 ms | `Curves.easeOutCubic` | expand/collapse grup, fade ganti filter, snackbar masuk |
| `mSlow` | 260 ms | `Curves.easeOutCubic` | sheet/dialog masuk, transisi halaman |
| keluar | 70 % dari masuk | `Curves.easeInCubic` | sheet/dialog keluar |

- Hanya `opacity` dan `transform` yang dianimasikan. Tidak ada animasi `height`, `width`, `top`, `left`.
- Tidak ada animasi masuk berurutan (stagger) pada daftar — daftar harus langsung terbaca.
- Tidak ada `Curves.elasticOut`/`bounceOut` (kesan mainan).
- Sheet muncul dari bawah (slide 24 px + fade), dialog `scale` 0,98→1 + fade.
- Hormati `MediaQuery.disableAnimations` dan `AccessibilityFeatures.disableAnimations` →
  semua durasi jadi `Duration.zero`.
- Animasi tidak pernah memblokir input; ketukan kedua membatalkan animasi yang berjalan.

---

## 11. Bahasa & format

- Bahasa Indonesia, sapaan "kamu", bukan "Anda" dan bukan "user". Kalimat pendek, tanpa tanda seru.
- Status: **Cocok**, **Perhatian**, **Tidak cocok**, **Dipilih** (huruf awal kapital, sisanya kecil).
- Harga: `Rp 2.549.000` — `NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)`.
  Selalu mono, selalu tanpa ",00". Angka besar tetap penuh (tidak "2,5 jt") kecuali di kartu statistik
  yang sempit, dan bila disingkat tulis `Rp 2,5 jt` dengan `caption` nilai penuh di tooltip/semantics.
- Satuan menempel angka dengan spasi: `65 W`, `320 mm`, `16 GB`, `5600 MHz`.
- Penjelasan penolakan selalu 3 bagian: apa yang salah → angka yang bertentangan → apa yang harus
  dilakukan. Contoh: "Kartu grafis ini panjangnya 320 mm, sedangkan casing hanya muat 300 mm.
  Pilih kartu di bawah 300 mm atau ganti casing."
- Tidak ada teks "Oops", "Ups", "Yay", "Selamat!", dan tidak ada emoji di UI.

---

## 12. Aturan anti-slop (larangan konkret)

1. **Dilarang** hitam pekat `#000000`/`#0A0E17` sebagai latar, dan dilarang gradien latar apa pun.
2. **Dilarang** ungu/indigo/neon (`#7C3AED`, `#6366F1`, `#A855F7`) dan glow/`BoxShadow` berwarna.
3. **Dilarang** `BoxShadow` pada kartu, tombol, app bar, dan nav bar. Pemisahan hanya garis 1 px.
4. **Dilarang** radius > 12 px pada elemen persegi; dilarang radius 20/24/28 px "friendly".
5. **Dilarang** kartu di dalam kartu, dan dilarang tiga tingkat elevasi.
6. **Dilarang** ikon besar dekoratif di dalam kartu statistik atau di header section.
7. **Dilarang** emoji sebagai ikon, dan dilarang ikon campur keluarga (Material + FontAwesome + gambar PNG).
8. **Dilarang** status hanya berupa warna: setiap status wajib ikon + teks.
9. **Dilarang** pil/`Chip` bulat penuh warna untuk status kecocokan; status = strip bertepi.
10. **Dilarang** placeholder-only label pada form; dilarang validasi per ketikan.
11. **Dilarang** FAB mengambang dengan bayangan besar; aksi utama = tombol penuh di dalam alur.
12. **Dilarang** `Curves.elasticOut`/`bounceOut`, animasi stagger pada daftar, dan animasi transisi
    > 300 ms. (Pengecualian tunggal: denyut skeleton loading, karena itu indikator berulang,
    bukan transisi.)
13. **Dilarang** teks < 11 px, angka proporsional di kolom harga, dan `letterSpacing` negatif pada body.
14. **Dilarang** hero/ilustrasi vektor besar di beranda; beranda dimulai dengan keadaan rakitan, bukan hiasan.

---

## 13. Checklist sebelum kirim (disesuaikan untuk Flutter)

**Proses**
- [ ] Sudah membaca `pro-rules.md` §Icons, §Interaction, §Light/Dark, §Layout.
- [ ] Diuji di 360 px dan 430 px, portrait **dan** landscape.
- [ ] Diuji dengan `textScaler` 1,3× dan 1,5× (tidak ada teks terpotong/overflow).
- [ ] Diuji dengan animasi dimatikan (Developer options → "Remove animations").
- [ ] Diuji dengan TalkBack: urutan fokus = urutan visual.
- [ ] Kontras dicek ulang di perangkat (bukan hanya di dokumen ini).

**Warna & permukaan**
- [ ] Tidak ada hex mentah di `lib/screens/**` atau `lib/widgets/**`; semua lewat `RgColors`.
- [ ] Tidak ada `Colors.black`, `Colors.white`, `Colors.grey` di kode layar.
- [ ] `ThemeData.brightness = Brightness.dark` dan **tidak** ada `ColorScheme.fromSeed` (seed
      menghasilkan turunan warna yang tidak terkontrol); `ColorScheme` diisi eksplisit dari token.
- [ ] `scaffoldBackgroundColor = RgColors.bg`.
- [ ] Semua teks normal ≥ 4,5:1 terhadap latar kompositnya (termasuk di atas tint 14 %).

**Tipografi**
- [ ] Semua harga/angka memakai `RgType.numeric*` + `FontFeature.tabularFigures()`.
- [ ] Font di-bundle di `pubspec.yaml` (`family: IBMPlexSans`, `family: JetBrainsMono`), bukan
      `google_fonts`, dan `fontFamilyFallback: ['Roboto']` diset.
- [ ] Body ≥ 16 px; tidak ada teks < 11 px.
- [ ] `maxLines` + `overflow` diset pada setiap `Text` di dalam `Row`/kartu sempit.

**Komponen & interaksi**
- [ ] Setiap target sentuh ≥ 48×48 (`IconButton` default 48; `InkWell` dibungkus `SizedBox`).
- [ ] Setiap elemen yang bisa ditekan punya state tekan terlihat (ripple/overlay) < 100 ms.
- [ ] Tombol async: `onPressed: null` + spinner saat memuat, lebar tidak berubah.
- [ ] State disabled benar-benar tidak bisa ditekan dan punya `Semantics(enabled: false)`.
- [ ] `ValueKey(id)` pada item daftar stateful; `RepaintBoundary` pada widget beranimasi.
- [ ] `TextEditingController` di-`dispose()`; `Form` + `GlobalKey` untuk validasi.

**Navigasi & layout**
- [ ] Nav bawah ≤ 4 item, ikon + label, item aktif ditandai warna + indikator 2 px.
- [ ] `padding.bottom` daftar = 64 + `MediaQuery.padding.bottom` + 16 (tidak ada item tertutup nav).
- [ ] `SafeArea` pada app bar, sheet, dan bar bawah; tidak ada tombol di area gesture.
- [ ] Back behavior konsisten: `PopScope` untuk perubahan belum disimpan; tidak ada reset stack diam-diam.
- [ ] `resizeToAvoidBottomInset` dan form bisa digulir sampai field terakhir di atas keyboard.

**Aksesibilitas**
- [ ] Ikon dekoratif di samping teks: `excludeFromSemantics: true`.
- [ ] Tombol ikon: `tooltip` atau `Semantics(label:)`.
- [ ] Status dibacakan lengkap: `Semantics(label: 'Status: tidak cocok. Kartu grafis terlalu panjang.')`.
- [ ] Warna bukan satu-satunya penanda (status = batang + ikon + teks).
- [ ] Dialog hapus: fokus awal di "Batal", nama item disebut di dalam pesan.
- [ ] `MediaQuery.disableAnimations` → durasi 0.

**Data & keadaan**
- [ ] Ada state loading (skeleton berukuran tetap), empty (pesan + aksi), dan error (pesan + "Coba lagi").
- [ ] Gambar punya placeholder berukuran tetap → tidak ada layout shift.
- [ ] Harga diformat lewat satu util (`currency_formatter.dart`), tidak diformat ad-hoc di widget.

---

## 14. Catatan implementasi Flutter

- Tempel `DESIGN_TOKENS.dart` sebagai `lib/utils/design_tokens.dart`. Tidak ada dependensi baru.
- `ThemeData` dibangun sekali di `main.dart` dari token; jangan menimpa warna per layar.
- Susun ulang widget yang sudah ada: `component_card.dart` → §8.1, `compatibility_badge.dart` →
  §8.4, `sticky_bottom_summary_bar.dart` → §9.3, `explanation_sheet.dart` → §8.5,
  `power_meter.dart` → §8.4 `meter`. `app_colors.dart` diganti seluruhnya oleh token.
- **Dotted leader** (opsional, 15 baris): `Row([Text(label), Expanded(child: CustomPaint(painter:
  _DotLeader())), Text(value)])`, `_DotLeader` menggambar titik 1×1 tiap 4 px di baseline.
  Bila ditunda, ganti dengan `spaceBetween` + `numeric` mono — jangan pakai string `'.....'`.
  → ditunda boleh; tambahkan saat baris spesifikasi sudah stabil.
- Daftar komponen memakai `ListView.builder` + `itemExtent` tetap (96) agar scroll mulus di
  perangkat kelas bawah.
