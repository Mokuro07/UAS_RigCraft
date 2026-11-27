# RigCraft — Revisi Spesifikasi Desain (v3)

Dokumen ini **menambah dan mengganti** bagian tertentu dari `rigcraft_v2/DESIGN.md`.
Yang tidak disebut di sini tetap berlaku apa adanya. Tidak ada warna, radius, tipografi,
atau durasi baru di revisi ini — semua memakai `RgColors` / `RgType` / `RgRadius` / `RgDur` v2.
Satu-satunya tambahan adalah 9 ukuran di `TOKEN_TAMBAHAN.dart`.

Target tidak berubah: Flutter 3.x, Android, 360–430 px, satu tema gelap hangat + tembaga.

---

## 0. Peta perubahan terhadap v2

| Bagian v2 | Status | Menjadi |
|---|---|---|
| §1.1 butir 5 "nomor bagian `01 —`" | **dicabut** | penanda bagian = judul sans 18 + hitungan `caption` di kanan (§4 dokumen ini) |
| §4 "maksimum 3 tingkat ukuran per layar" | **dilonggarkan** | maksimum 4 tingkat per layar, `numeric*` tidak dihitung (dasbor v2 sudah memakai 6) |
| §8.1 kartu komponen | **ditambah** | varian `assembly` (lama) + varian `browse` tanpa status (§7) |
| §8.3 chip filter | **diperluas** | dua lapis: chip kotak (lapis a) + tab garis bawah (lapis b) + chip `+N` (§5) |
| §8.4 bilah status | **ditambah** | varian `inline` mendapat chevron + garis bawah bila bisa diketuk (§8) |
| §8.2 tombol | **ditambah** | varian `textMuted` untuk Skip (bukan `accent`) |
| §9.1 Beranda | **diganti** | tanpa penomoran, 4 blok, blok penutup rata tengah (§4) |
| §9.3 builder | **diganti** | bilah saring dua lapis + bilah bawah tiga tombol, tanpa total sticky (§5, §6) |
| §9.2 daftar per kategori | **tetap** | masih berstatus; beda peran dengan layar jelajah (§7.0) |
| layar masuk / daftar | **baru** | §2, §3 |
| §12 anti-slop | **ditambah** | 10 larangan baru (§9) |

Rute yang berubah:

```
Belum masuk
  ├─ Masuk                    → Dasbor            (§2)
  ├─ Belum punya akun? Daftar → Daftar            (§3)
  └─ Masuk sebagai Guest      → Dasbor (tamu, lokal)

Dasbor
  ├─ ikon cari (app bar)      → Jelajah komponen  (§7, TANPA status)
  ├─ kartu kategori           → Daftar per kategori (§9.2 v2, BERSTATUS)
  └─ Lihat selengkapnya       → Rakitan tersimpan (§9.7 v2)
```

---

## 1. Sumber pencarian (hasil nyata, apa yang dipakai, apa yang ditolak)

Dijalankan dengan `C:/Users/sevar/AppData/Local/hermes/skills/creative/ui-ux-pro-max/scripts/search.py`.
`--design-system` **tidak** dijalankan ulang: arah visual sudah dikunci di v2, dan menjalankannya lagi
akan mengembalikan slate+emerald yang sudah ditolak §2 v2. Yang dicari hanya aturan UX dan implementasi.

| # | Perintah | Hasil | Keputusan |
|---|---|---|---|
| 1 | `"filter chip row horizontal scroll" --domain ux` | 4 hasil: *Horizontal Scroll* (Web), **Chip Collection Reflow** (High), *Smooth Scroll*, *Motion Sensitivity* | **Dipakai:** *Chip Collection Reflow* — "wrap the collection or use an operable +n disclosure for hidden overflow values; jangan memaksa satu baris terpotong atau menyembunyikan overflow". Ini yang jadi chip `+N` (§5.4). **Ditolak:** *Horizontal Scroll* (platform Web, larangan scroll horizontal tidak berlaku untuk baris chip mobile yang memang pola baku); *Smooth Scroll* (web anchor); *Motion Sensitivity* (tidak ada parallax di aplikasi ini) |
| 2 | `"sort control list mobile" --domain ux` | *Mobile Keyboards*, *Mobile First*, *Auto-Rotating Content Controls*, **Cancellable State Transitions** | **Dipakai:** *Cancellable State Transitions* — "set the final semantic state directly, jangan bergantung pada animationend". Jadi ganti preset langsung menerapkan state; tidak ada logika yang menunggu animasi. Sisanya ditolak (tidak relevan) |
| 3 | `"form validation inline error" --domain ux` | **Focusable Error Summary**, **Inline Validation**, **Error Placement**, **Error Messages** | **Dipakai keempatnya**, dengan satu modifikasi: *Inline Validation* menyarankan validasi saat blur; §8.7 v2 melarang validasi per ketikan. Kompromi: **submit dulu → setelah gagal, validasi saat berubah (debounce 300 ms) dan saat blur**. Ringkasan galat di atas form + fokus pindah (dari *Focusable Error Summary*), pesan di bawah field (dari *Error Placement*), diumumkan lewat `Semantics(liveRegion: true)` (dari *Error Messages*) |
| 4 | `"segmented control three actions" --domain ux` | *Confirmation Messages*, *Success Feedback*, *Confirmation Dialogs*, *Auto-Rotating Content Controls* | **Ditolak semua** — tidak ada satu pun tentang segmented control. Hirarki tiga tombol (§6) disusun dari §8.2 v2 + aturan "satu primer per layar", bukan dari hasil ini |
| 5 | `"chip filter list performance" --stack flutter` | *Profile with DevTools*, *Use Column and Row*, **Use keys for stateful items** | **Dipakai:** `ValueKey` untuk item daftar stateful (chip aktif ikut ter-rebuild benar). *Profile with DevTools* ditolak (bukan pedoman desain), *Column/Row* trivial |
| 6 | `"form text field validation" --stack flutter` | **Use Form widget**, **Validate on submit**, **Use TextEditingController** | **Dipakai ketiganya** untuk §3 |
| 7 | `"guest login authentication optional" --domain ux` | 1 hasil: **Accessible Authentication (Minimum)** (Critical) | **Dipakai:** jangan blokir paste/password manager; sediakan jalur non-kognitif. Konkret: `AutofillGroup` + `autofillHints`, paste diizinkan, tidak ada CAPTCHA di alur ini. Ini juga alasan tamu harus selalu tersedia sebagai jalan masuk |
| 8 | `"password field show hide visibility" --domain ux` | **Password Visibility**, **Error Placement**, *Breadcrumbs*, **Loading States** | **Dipakai:** toggle lihat sandi (§3.4), *Loading States* untuk spinner tombol. *Breadcrumbs* ditolak (aplikasi tanpa hierarki 3 level) |
| 9 | `"tap affordance disclosure chevron detail" --domain ux` | *Tap Delay*, **Input Affordance**, **Hover vs Tap** | **Dipakai sebagian:** *Input Affordance* ("kontrol harus terlihat interaktif") dan *Hover vs Tap* ("jangan andalkan hover") → penanda peringatan butuh affordance visual permanen (chevron + garis bawah), bukan hanya ripple. Tidak ada hasil yang membahas chevron; sisanya ditolak |
| 10 | `"button hierarchy primary secondary tertiary" --domain ux` | **Back Button** (High), *Breadcrumbs*, *Heading Hierarchy*, *Font Size Scale* | **Dipakai:** *Back Button* — "users expect back to work predictably" → dua arti kembali dibedakan tegas (§6.4). Sisanya ditolak |
| 11 | `"horizontal scroll affordance partial item peek" --domain ux` | 4 hasil sama dengan #1 | **Tidak ada match langsung.** Mekanisme `+N` diambil dari #1, bukan dari sini |
| 12 | `"empty state no saved items" --domain ux` | **Empty States**, *Active State*, *Deep Linking* | **Dipakai:** *Empty States* — pesan membantu + aksi, bukan layar kosong. Dipakai di §4.6, §5.6, §7.5 |
| 13 | `"confirm password mismatch field" --domain ux` | *Password Visibility*, *Error Placement*, *Confirmation Messages* | **Tidak ada match langsung** untuk "ulangi kata sandi". Aturan kecocokan (§3.3) ditulis dari default umum, bukan hasil pencarian |
| 14 | `"error summary validation" --domain ux` | **Focusable Error Summary**, **Error Messages**, **Error Placement** | **Dipakai ketiganya** untuk ringkasan galat daftar (§3.6) |
| 15 | `"filter chips horizontal list" --stack flutter` | **0 hasil** | Diulang lebih sempit: `"scroll list builder"` → **ListView.builder**, *SliverList*, **itemExtent**. Dipakai: `ListView.builder` + `itemExtent` untuk daftar kartu; `SliverList` untuk header yang ikut menggulir |
| 16 | `"chevron expand disclosure" --domain icons` | **0 hasil** | Diulang lebih sempit: `"arrow down expand"` → `caret-down` (Phosphor). Dipetakan ke `Icons.expand_more` Material. Sisanya (*arrows-out*, *thumbs-down*, *trend-down*, *compass*) ditolak |
| 17 | `"warning info help" --domain icons` | `warning-circle`, `info`, `warning` | **Dipakai:** `warning` → `Icons.warning_amber_rounded` (sudah ada di tabel §7 v2), `info` → `Icons.info_outline` untuk sheet penjelasan |

**Yang harus ditulis jujur di dokumen ini:** butir 4, 11, 13, dan 15/16 (setelah retry) tidak
memberi aturan yang bisa dipakai. Bagian §6 (tiga tombol) dan §3.3 (ulangi kata sandi) karena itu
**disusun dari default umum** + aturan internal v2, bukan dari hasil pencarian.

---

## 2. Revisi 1 — Layar masuk

### 2.1 Yang dihapus (aturan keras)

Blok **"AKUN CONTOH"** dihapus seluruhnya, bukan disembunyikan. Yang ikut dihapus:

- teks nama pengguna dan kata sandi contoh, dalam bentuk apa pun (termasuk `hintText`, `helperText`,
  `SnackBar`, dialog, atau komentar yang dirender);
- `TextEditingController(text: ...)` berisi nilai awal;
- konstanta `demoUser` / `demoPass` di layer UI. Bila produk masih butuh akun demo, ia di-seed di
  database/repository dan **tidak pernah** dirender sebagai teks;
- tombol "Isi otomatis" / "Gunakan akun demo".

Alasan: kredensial yang tercetak di layar adalah kebocoran, dan bagi pengguna ia terbaca sebagai
aplikasi latihan. Tidak ada pengecualian `kDebugMode` untuk merender teks kredensial.

### 2.2 Tata letak (360 × 640, tanpa app bar)

```
┌──────────────────────────────────────────────┐  bg
│                                              │  s7 = 48 dari safe area
│ RIGCRAFT                          overline   │  mono 12, textSecondary
│ Masuk ke RigCraft                 display    │  32/38, maks 2 baris
│ Simpan rakitan, bandingkan        caption    │  13/18, textSecondary
│ harga, lanjut kapan saja.                    │  maks 2 baris
│                                              │  s6 = 32
│ Nama pengguna                     label      │  14/20 500 textPrimary
│ ┌──────────────────────────────────────────┐ │  s1 = 4
│ │                                          │ │  48, surface, border 1px
│ └──────────────────────────────────────────┘ │
│                                              │  s3 = 12
│ Kata sandi                        label      │
│ ┌─────────────────────────────────┬────────┐ │  48
│ │ ••••••••                        │  👁    │ │  toggle 48×48 di kanan
│ └─────────────────────────────────┴────────┘ │
│                                              │  s5 = 24
│ ┌──────────────────────────────────────────┐ │
│ │                  Masuk                   │ │  48, accent, onAccent
│ └──────────────────────────────────────────┘ │  ← SATU-SATUNYA primer
│                                              │  s1 = 4
│         Belum punya akun? Daftar             │  area sentuh 48, rata tengah
│                                              │  s5 = 24
│ ──────────────────  ATAU  ────────────────── │  hairline + overline di tengah
│                                              │  s5 = 24
│ ┌──────────────────────────────────────────┐ │
│ │  👤   Masuk sebagai Guest                │ │  48, sekunder (border 1.5)
│ └──────────────────────────────────────────┘ │
│ Data tamu disimpan di perangkat ini saja.    │  caption, 2 baris, s2 di bawah
└──────────────────────────────────────────────┘
```

- Wadah: `SafeArea` + `SingleChildScrollView` + `resizeToAvoidBottomInset: true`.
  Padding: 16 kiri/kanan, 48 atas, 24 bawah. Tanpa kartu pembungkus — form langsung di kanvas,
  karena satu kartu berisi empat elemen hanya menambah garis tanpa menambah arti.
- Lebar maksimum isi 400 px, rata tengah horizontal bila layar > 430 px.
- Tidak ada logo gambar, tidak ada ilustrasi. Wordmark = teks `overline` mono.

### 2.3 Field

Mengikuti §8.7 v2 apa adanya: label selalu terlihat di atas field, field 48 px, radius `rXs`,
latar `surface`, `border` 1 px `borderStrong`, fokus 2 px `accent`, galat 1,5 px `danger`.

| Field | Keyboard | Atribut |
|---|---|---|
| Nama pengguna | `text` | `autocorrect: false`, `enableSuggestions: false`, `textInputAction: next`, `autofillHints: [AutofillHints.username]`, `textCapitalization: none` |
| Kata sandi | `text` (bukan `number`) | `obscureText: _obscure`, `autofillHints: [AutofillHints.password]`, `textInputAction: done`, `onSubmitted: _submit`, `enableSuggestions: false`, `autocorrect: false` |

- Keduanya dibungkus `AutofillGroup` dan ditutup dengan `TextInput.finishAutofillContext()`
  setelah login sukses.
- Toggle sandi: `IconButton` 48×48 di dalam `suffixIcon`, ikon `Icons.visibility_outlined` /
  `Icons.visibility_off_outlined` 20 `textSecondary`, `tooltip` "Tampilkan kata sandi" /
  "Sembunyikan kata sandi". Padding kanan teks field 48 agar teks tidak tertutup ikon.
- Tanpa ikon di sisi kiri field. Tanpa `filled` dengan warna selain `surface`.

### 2.4 Tautan daftar

Satu baris, tinggi area sentuh **48**, rata tengah, `label` 500:
`"Belum punya akun? "` dalam `textSecondary` + `"Daftar"` dalam `accent`.
Seluruh baris adalah target ketuk (bukan hanya kata "Daftar"), `InkWell` + `Semantics(button: true,
label: 'Belum punya akun? Daftar')`. Tanpa garis bawah (aksen sudah menandai), tanpa chevron.
Tekan: overlay `pressedNeutral` (`#14F3EFE6`), radius `rXs`.

Kontras: `accent` di `bg` = **5,58:1** ✓.

### 2.5 Tombol tamu

- Sekunder §8.2: tinggi 48, latar transparan, `border` 1,5 px `borderStrong`, teks `textPrimary`.
- Label persis **"Masuk sebagai Guest"** (istilah produk, dipertahankan walau UI berbahasa Indonesia).
- Ikon `Icons.person_outline` 20 `textSecondary` di kiri, gap 8, `excludeFromSemantics: true`.
- Di bawahnya `caption` `textSecondary`: "Data tamu disimpan di perangkat ini saja."
  Ini konsekuensi, bukan dekorasi — tamu tidak punya sinkronisasi.
- Tekan tamu → masuk tanpa panggilan jaringan, buat sesi lokal, buka Dasbor. Tidak ada dialog
  konfirmasi: tamu bukan tindakan destruktif.

### 2.6 Pemisah "ATAU"

Hairline 1 px `border` selebar kolom, dengan teks `overline` "ATAU" (`textSecondary`) di tengah
di atas `bg` dan padding horizontal 8. Tinggi total 16, jarak 24 atas dan 24 bawah.

### 2.7 Keadaan

| Keadaan | Tampilan |
|---|---|
| Kosong (default) | seperti diagram; tombol "Masuk" aktif |
| Field kosong saat submit | galat inline di bawah field: "Isi nama pengguna." / "Isi kata sandi." Tidak ada ringkasan di atas (hanya 2 field) |
| Kredensial salah | strip `full` varian `danger` **di atas field pertama** (bukan di bawah tombol): judul "Nama pengguna atau kata sandi salah.", `caption` "Periksa ejaan, lalu coba lagi." Pesan tidak menyebut field mana yang salah — mencegah enumerasi akun. Fokus tetap di field sandi, isinya **tidak** dikosongkan |
| Memuat | label tombol tetap "Masuk", spinner 16 `onAccent` di kiri, `onPressed: null`, lebar tidak berubah, kedua field `enabled: false` |
| Galat jaringan | strip `full` `danger` yang sama + tombol teks "Coba lagi" di dalam strip. Bukan `SnackBar` |
| Keyboard terbuka | form bisa digulir sampai tombol "Masuk" 16 px di atas keyboard (`scrollPadding`) |

Tidak ada keadaan kosong khusus: layar masuk selalu punya isi.

### 2.8 Interaksi

- `_submit()`: `if (_formKey.currentState!.validate())` → set loading → panggil auth.
  Kegagalan auth tidak pernah menutup keyboard paksa.
- Enter di field sandi = submit.
- Setelah login sukses: `Navigator.pushAndRemoveUntil` ke Dasbor; tidak ada animasi khusus
  (transisi halaman standar `mSlow`).
- Rotasi/`textScaler` 1,3×: `display` turun ke `title` bila ruang < 2 baris — gunakan
  `FittedBox` **tidak boleh**; cukup biarkan membungkus, maksimum 3 baris, lalu `ellipsis`.
- Tombol kembali sistem di layar masuk = keluar aplikasi (perilaku Android default). Tidak ada
  `PopScope`.

---

## 3. Revisi 2 — Layar daftar (register)

### 3.1 Tata letak

```
┌──────────────────────────────────────────────┐
│ ←        Daftar                              │  app bar 56, back 48×48
├──────────────────────────────────────────────┤  hairline 1px border
│ Buat akun untuk menyimpan        body        │  16/24, maks 2 baris
│ rakitan dan riwayat harga.                   │
│                                              │  s5 = 24
│ Nama                             label       │
│ ┌──────────────────────────────────────────┐ │  s1
│ │                                          │ │  48
│ └──────────────────────────────────────────┘ │
│                                              │  s3 = 12
│ Nama pengguna                    label       │
│ ┌──────────────────────────────────────────┐ │  48
│ └──────────────────────────────────────────┘ │  s1
│ 3–20 karakter: huruf kecil, angka, _        │  caption helper
│                                              │  s3 = 12
│ Kata sandi                       label       │
│ ┌─────────────────────────────────┬────────┐ │  48
│ │ ••••••••                        │  👁    │ │  satu toggle untuk dua field
│ └─────────────────────────────────┴────────┘ │  s1
│ Minimal 8 karakter, termasuk satu angka.     │  caption helper
│                                              │  s3 = 12
│ Ulangi kata sandi                label       │
│ ┌──────────────────────────────────────────┐ │  48
│ │ ••••••••                                 │ │  tanpa toggle (ikut field 3)
│ └──────────────────────────────────────────┘ │
│                                              │  s5 = 24
│ ┌──────────────────────────────────────────┐ │
│ │                Buat akun                 │ │  48, accent ← satu primer
│ └──────────────────────────────────────────┘ │  s1
│          Sudah punya akun? Masuk             │  area sentuh 48, rata tengah
│                                              │  s4 = 16
│ Dengan mendaftar kamu menyetujui             │  caption, textSecondary
│ ketentuan penggunaan.                        │  maks 2 baris
└──────────────────────────────────────────────┘
```

- Sama seperti layar masuk: `SafeArea` + `SingleChildScrollView`, gutter 16, lebar isi maks 400.
- **Tidak ada bilah CTA lengket.** Empat field masih pendek; bilah lengket menambah 72 px tetap
  dan menutupi field terakhir saat keyboard terbuka. Tombol berada di akhir form, dan
  `scrollPadding` menjaga field yang fokus 24 px di atas keyboard.
- Urutan field mengikuti permintaan produk: nama → nama pengguna → kata sandi → ulangi.
- Tanpa indikator kekuatan sandi. Aturan ditulis sebagai `helperText`; meter berwarna akan
  menduplikasi aturan yang sama dan menambah pemakaian warna status (§9 butir 9).

### 3.2 Field

| Field | Keyboard | Atribut |
|---|---|---|
| Nama | `text`, `textCapitalization: words` | `autofillHints: [AutofillHints.name]`, `textInputAction: next`, `maxLength: 40` (tanpa counter) |
| Nama pengguna | `text`, `textCapitalization: none` | `autofillHints: [AutofillHints.newUsername]`, `inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[a-z0-9_]'))]`, `autocorrect: false`, `enableSuggestions: false`, `textInputAction: next` |
| Kata sandi | `text` | `obscureText: _obscure`, `autofillHints: [AutofillHints.newPassword]`, `textInputAction: next` |
| Ulangi kata sandi | `text` | `obscureText: _obscure`, `autofillHints: [AutofillHints.newPassword]`, `textInputAction: done`, `onSubmitted: _submit` |

- `maxLength` pada nama pengguna 20, tetapi **counter hanya muncul** bila panjang > 16
  (`caption`, rata kanan, di baris helper). Di bawah itu counter hanya menambah derau.
- Huruf besar yang diketik di nama pengguna dibuang oleh formatter (tidak ada konversi diam-diam
  saat submit — pengguna melihat karakternya tidak masuk, itu umpan balik yang jujur).
- Field nama pengguna menampilkan ikon status ketersediaan **hanya** setelah cek server:
  `Icons.check_circle_outline` 16 `success` atau `Icons.cancel_outlined` 16 `danger` di
  `suffixIcon`, plus `Semantics` "Nama pengguna tersedia" / "Nama pengguna sudah dipakai".
  Tidak ada spinner di dalam field; cek berjalan saat submit.

### 3.3 Aturan validasi

| Field | Aturan | Pesan galat (persis) |
|---|---|---|
| Nama | `trim()`; 2–40 karakter; tidak boleh hanya spasi | kosong → "Isi nama, minimal 2 karakter." · > 40 → "Nama maksimal 40 karakter." |
| Nama pengguna | 3–20 karakter; `^[a-z0-9_]+$`; tidak diawali/diakhiri `_`; unik di server | kosong → "Isi nama pengguna." · < 3 → "Nama pengguna minimal 3 karakter." · pola → "Pakai huruf kecil, angka, atau garis bawah." · `_` di ujung → "Jangan mulai atau akhiri dengan garis bawah." · dipakai → "Nama pengguna sudah dipakai." |
| Kata sandi | 8–72 karakter; ≥ 1 huruf; ≥ 1 angka | kosong → "Isi kata sandi." · < 8 → "Kata sandi minimal 8 karakter." · > 72 → "Kata sandi maksimal 72 karakter." · tanpa angka → "Tambahkan satu angka." |
| Ulangi kata sandi | harus sama persis dengan kata sandi | kosong → "Ulangi kata sandi." · beda → "Kata sandi tidak sama." |

Aturan tambahan:
- Pesan galat **satu per field** (yang pertama gagal), bukan daftar. Daftar panjang di bawah field
  13 px sulit dibaca dan mendorong layout.
- Galat tidak pernah menyebut nilai yang diketik (jangan "kata sandi 'abc' terlalu pendek").
- Perbandingan sandi `case-sensitive`, tanpa `trim()` — spasi adalah karakter sah.
- Nama pengguna di-`trim()` sebelum validasi dan sebelum dikirim.

### 3.4 Kapan validasi berjalan

1. **Saat submit** — `_formKey.currentState!.validate()`. Tidak ada validasi saat mengetik
   sebelum submit pertama (§8.7 v2 dipertahankan).
2. **Setelah submit pertama gagal** — field yang sudah tersentuh divalidasi ulang saat berubah,
   di-debounce 300 ms, dan saat blur. Ini yang membuat pesan "Kata sandi tidak sama." hilang
   segera setelah diperbaiki.
3. **Field ulangi** — divalidasi saat blur; dan bila field kata sandi berubah sementara field
   ulangi sudah berisi, field ulangi divalidasi ulang seketika (bukan menunggu submit).
4. Cek ketersediaan nama pengguna hanya saat submit (satu panggilan), bukan per ketikan.

### 3.5 Satu toggle untuk dua field sandi

`_obscure` adalah satu `bool` untuk kedua field. Ikon mata hanya ada di field kata sandi;
field ulangi mengikuti. Alasan: dua ikon mata berdampingan adalah kontrol ganda untuk satu
keputusan, dan pengguna yang menampilkan sandi ingin melihat keduanya untuk membandingkan.

### 3.6 Keadaan galat

**Galat field** (§8.7 v2): border 1,5 px `danger`, ikon `Icons.warning_amber_rounded` 16 `danger`
di `suffixIcon` (menggantikan ikon mata saat galat — mata tetap bisa diakses lewat tombol
terpisah? **tidak**: saat galat, ikon mata diganti ikon galat, dan `obscureText` tetap seperti
sebelumnya; toggle kembali muncul setelah galat hilang), pesan `caption` `danger` 4 px di bawah
field. Tinggi field tetap 48 — pesan berada di luar kotak, jadi tidak ada teks terpotong.

**Ringkasan galat** (dari *Focusable Error Summary*): saat submit gagal, sisipkan strip `full`
varian `danger` **di atas field pertama**, tinggi minimum 56:

```
▌ ✕  4 isian perlu diperbaiki
▌    Ketuk untuk ke isian pertama.
```

- `Semantics(liveRegion: true, label: '4 isian perlu diperbaiki')`.
- Ketuk strip → `Scrollable.ensureVisible` + `FocusScope.requestFocus` ke field pertama yang salah.
- Strip hilang begitu semua field valid.
- Fokus otomatis dipindah ke strip setelah submit gagal (TalkBack membacakan ringkasan dulu),
  lalu ketukan pengguna memindahkan fokus ke field.

**Galat server**:
- Nama pengguna dipakai → galat field, bukan strip (pesannya milik field itu).
- Lainnya (jaringan/500) → strip `full` `danger` di atas form: judul "Akun belum bisa dibuat.",
  `caption` "Periksa koneksi, lalu coba lagi." + tombol teks "Coba lagi" di dalam strip.
  Isian tidak dikosongkan.

### 3.7 Keadaan lain

| Keadaan | Tampilan |
|---|---|
| Memuat | tombol "Buat akun" → spinner 16 `onAccent`, `onPressed: null`, keempat field `enabled: false`, lebar tombol tetap |
| Sukses | auto-login, `pushAndRemoveUntil` ke Dasbor, `SnackBar` 4 dtk "Akun dibuat" (gaya §8.8 v2) |
| Keyboard | `resizeToAvoidBottomInset: true`; daftar bisa digulir sampai tombol di atas keyboard |
| Keluar dengan isian | `PopScope` + dialog §8.8 v2: "Buang isian?" — "Tetap di sini" (sekunder) / "Buang" (`danger`) |

Tidak ada keadaan kosong: form selalu punya isi.

---

## 4. Revisi 3 — Dasbor tanpa penomoran

### 4.1 Aturan struktur baru

- **Dilarang** angka urut bagian: `01 —`, `02 —`, `03 —`, atau padanannya (`1.`, `Bagian 1`).
- Penanda bagian baru: judul `subtitle` 18/24 600 `textPrimary`, rata kiri, satu baris;
  di kanan baris yang sama boleh ada hitungan `caption` `textSecondary` (mis. "8 kategori").
  Tidak ada garis memanjang, tidak ada overline di atas judul.
- Satu-satunya garis horizontal di dasbor adalah pemisah sebelum blok penutup (§4.5).
- `overline` tetap dipakai **di dalam** kartu (label "RAKITAN AKTIF"), bukan sebagai penanda bagian.

### 4.2 Susunan atas → bawah

```
┌──────────────────────────────────────────────┐
│ RIGCRAFT                    [ 🔍 48×48 ]     │  app bar 56: overline + ikon
│ Selamat pagi                                 │  title 24/30
├──────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────┐ │  s4 = 16 dari app bar
│ │ RAKITAN AKTIF                 overline   │ │  kartu surface, border, rSm
│ │ PC Kuliah 2026                subtitle   │ │  padding 16
│ │ ▮▮▮▮▮▯▯▯   5/8 komponen      8 blok 4px  │ │  terisi accent, kosong surfaceRaised
│ │ Rp 8.240.000                  numericLg  │ │
│ │ ▌ ✓ Semua komponen cocok      strip full │ │
│ │ ┌──────────────────────────────────────┐ │ │  s3
│ │ │            Lanjut merakit            │ │ │  48 accent ← satu primer
│ │ └──────────────────────────────────────┘ │ │
│ └──────────────────────────────────────────┘ │
│                                              │  s3 = 12
│ ┌───────────────────┐ ┌───────────────────┐  │  dua sekunder, gap 12
│ │  Rakit dari nol   │ │   Dari bundle     │  │  48, border 1.5
│ └───────────────────┘ └───────────────────┘  │
│                                              │  s5 = 24
│ Kategori                        8 kategori   │  subtitle + caption kanan
│ ┌──────────────┐ ┌──────────────┐            │  s3 = 12
│ │ 🧠 CPU    12 │ │ ▤ Mother…  9 │            │  grid 2 kolom, tinggi 72
│ └──────────────┘ └──────────────┘            │  gap 12
│ ┌──────────────┐ ┌──────────────┐            │
│ │ … 4 baris grid (8 kategori)  │            │
│ └──────────────┘ └──────────────┘            │
│                                              │  s6 = 32
│ ──────────────────────────────────────────── │  hairline 1px border
│                                              │  s5 = 24
│           Rakitan Yang Tersimpan             │  subtitle, RATA TENGAH
│                 3 rakitan                    │  caption, rata tengah
│                                              │  s3 = 12
│ PC Kantor · 12 Nov            Rp 4.100.000   │  baris 64, nama body 500
│ ──────────────────────────────────────────── │  hairline
│ PC Adik · 03 Nov              Rp 3.850.000   │  baris 64
│                                              │  s3 = 12
│ ┌──────────────────────────────────────────┐ │
│ │           Lihat selengkapnya             │ │  48 sekunder, lebar penuh
│ └──────────────────────────────────────────┘ │
└──────────────────────────────────────────────┘
```

Jarak antar blok: `s5` = 24. Sebelum blok penutup: `s6` = 32 + hairline + `s5` = 24.
Padding bawah daftar: `navBar` 64 + `MediaQuery.padding.bottom` + 16.

### 4.3 Kartu rakitan aktif

Tidak berubah dari v2 §9.1 butir (a), kecuali:
- label `overline` "RAKITAN AKTIF" tetap (itu label di dalam kartu, bukan nomor bagian);
- tombol primer "Lanjut merakit" tetap 48 px penuh — **satu-satunya** `accent` di layar;
- 8 blok progres: lebar `(328 − 7×4) / 8 = 37,5` → pakai `Expanded` di dalam `Row` dengan gap 4,
  tinggi 4, radius 2 (bukan `rXs`, karena 3 px pada tinggi 4 terlihat sebagai potongan);
  terisi `accent`, kosong `surfaceRaised`. Blok tidak bisa diketuk.

### 4.4 Dua tombol aksi

`Row` dua `Expanded`, gap 12 (`s3`), tinggi 48, gaya sekunder §8.2. Label: **"Rakit dari nol"**
dan **"Dari bundle"**. Pada 360 px tiap tombol = 158 px; "Pilih dari bundle" (v2) butuh ~150 px
teks + 40 padding = melampaui, karena itu dipendekkan. Tidak ada ikon di dalam tombol.

### 4.5 Blok penutup "Rakitan Yang Tersimpan"

- Judul `subtitle` **rata tengah**, satu baris, `textPrimary`. Kapitalisasi persis seperti diminta:
  "Rakitan Yang Tersimpan".
- Di bawahnya `caption` rata tengah: `"3 rakitan"` (mono? tidak — `caption` sans, angka di dalam
  prosa tidak wajib mono; ini bukan kolom angka).
- Pratinjau maksimum **2 baris**, tinggi 64, isi: nama `body` 500 + `caption`
  "Diperbarui 12 Nov · 8 komponen" di kiri, harga `numeric` mono di kanan. Hairline 1 px antar baris.
  Baris bisa diketuk → muat rakitan (konfirmasi bila ada rakitan aktif belum disimpan).
- Tombol **"Lihat selengkapnya"**: sekunder §8.2, lebar penuh, tinggi 48, tanpa ikon.
- Blok ini **tidak** memakai kartu (`surface` + border). Ia duduk langsung di `bg` dengan hairline
  di atas — supaya tidak bersaing dengan kartu rakitan aktif dan tidak menjadi kartu ketiga
  bertumpuk.

### 4.6 Keadaan kosong

| Kondisi | Tampilan |
|---|---|
| Belum ada rakitan aktif | blok (a) diganti kotak `surface` + border, tinggi 160: `overline` "BELUM ADA RAKITAN", `body` "Mulai dari nol atau pakai bundle siap pakai.", tombol primer "Mulai rakit" 48. Tombol "Rakit dari nol" di bawahnya **disembunyikan** (duplikat aksi yang sama) |
| 0 rakitan tersimpan | judul tetap, `caption` "Belum ada rakitan tersimpan.", tombol "Lihat selengkapnya" **tidak dirender** |
| 1 rakitan tersimpan | satu baris pratinjau, tombol tetap ada (mengarah ke daftar penuh) |
| Memuat | skeleton: kartu 240 px + dua tombol 48 + grid 4×72, blok `surfaceRaised` berdenyut 0,4→0,7 / 900 ms (§8.10 v2) |

### 4.7 Interaksi

- Ikon cari 48×48 di app bar → layar Jelajah (§7), **bukan** daftar per kategori.
- Kartu kategori → daftar per kategori berstatus (v2 §9.2).
- Tarik-untuk-muat-ulang tidak dipakai; tidak ada data jaringan di dasbor ini selain rakitan
  tersimpan (muat saat layar dibuka, `FutureBuilder`).

---

## 5. Revisi 4 — Bilah saring dua lapis (layar perakitan)

### 5.1 Bentuk

```
┌──────────────────────────────────────────────┐
│                                              │  8
│ [ Semua ][ AMD ][ Intel ]            [ +3 ]  │  lapis a: 36, chip kotak
│                                              │  8
│  Semua   Harga terendah   Harga tertinggi …  │  lapis b: 32, tab garis bawah
│                                              │  8
├──────────────────────────────────────────────┤  hairline 1px border
│  daftar kartu komponen                       │
```

Tinggi total `filterBar` = 8 + 36 + 8 + 32 + 8 = **92**, belum termasuk hairline bawah.
Bila lapis a hanya punya satu pilihan ("Semua"), baris itu tidak dirender dan tinggi menjadi
`filterBarSingle` = 8 + 32 + 8 = **48**.

Kedua baris memakai gutter 16 di kiri; padding kanan 16 bila tidak ada `+N`, dan 16 + lebar `+N` + 8
bila ada.

### 5.2 Lapis a — merek/vendor (chip kotak)

Gaya: §8.3 v2 apa adanya (tinggi 36, radius `rXs`, padding horizontal 12, `label` 500,
tidak aktif = border 1 px `borderStrong` + `textSecondary`, aktif = latar `accent` + `onAccent`).

Isi berubah per langkah. **Sumbernya data, bukan konstanta**, kecuali CPU dan GPU:

| Langkah | Isi lapis a | Field sumber |
|---|---|---|
| CPU | Semua · AMD · Intel | `vendor` (bukan merek) |
| GPU | Semua · Nvidia · AMD · Intel | `vendor` (bukan merek) |
| Motherboard | Semua + merek yang ada di data | `brand` |
| RAM | idem | `brand` |
| Storage | idem | `brand` |
| PSU | idem | `brand` |
| Casing | idem | `brand` |
| Cooler | idem | `brand` |

Aturan pembentukan:
1. Ambil `distinct(brand)` dari dataset langkah itu, hitung jumlah per merek.
2. Urutkan: jumlah terbanyak dulu, lalu alfabetis.
3. Maksimum **12 chip** termasuk "Semua". Bila lebih, ambil 10 merek teratas; sisanya tetap bisa
   dicapai lewat sheet `+N` (yang dihitung dari chip yang dirender, bukan dari data).
4. Label chip maksimum 18 karakter (§8.3). Merek lebih panjang dipotong di sumber data, bukan
   dengan `ellipsis` di dalam chip.
5. Kapitalisasi merek **tidak diubah** ("be quiet!" tetap "be quiet!").
6. Bila hasil distinct = 0 (data kosong) → baris a tidak dirender; lapis b tetap.

### 5.3 Lapis b — preset tampilan (tab garis bawah)

Enam pilihan, satu aktif, urutan tetap:
**Semua · Harga terendah · Harga tertinggi · Best seller · Cocok · Pertimbangan**.

Visual (sengaja berbeda dari lapis a supaya dua baris tidak terbaca sebagai satu daftar panjang):

| Properti | Nilai |
|---|---|
| Tinggi | 32 (`sortRow`) |
| Radius | 0 |
| Border | tidak ada |
| Padding horizontal | 10 |
| Label | `label` 500 14; tidak aktif `textSecondary`, aktif `textPrimary` |
| Indikator aktif | batang 2 px `accent` di bawah label, inset 8 kiri/kanan, jarak 4 dari baseline teks |
| Ikon | hanya untuk tiga status: `check_circle_outline` 16 `success` (Cocok), `warning_amber_rounded` 16 `warning` (Pertimbangan), tanpa ikon (Semua). Ikon 16, gap 4, `excludeFromSemantics: true` |
| Tekan | overlay `pressedNeutral`, radius 0 |

Kontras: `textSecondary` di `bg` 5,76:1 ✓, `textPrimary` 15,44:1 ✓, `accent` 5,58:1 ✓.
Ikon status: `success` 8,74:1, `warning` 9,70:1 di `bg` ✓.

**Enam label ini secara data adalah preset, bukan murni urutan.** Pemetaannya:

| Chip aktif | Filter status | Urutan |
|---|---|---|
| Semua | tidak ada | cocok → perhatian → tidak cocok, lalu harga naik |
| Harga terendah | tidak ada | harga naik |
| Harga tertinggi | tidak ada | harga turun |
| Best seller | tidak ada | `soldCount` turun, lalu harga naik |
| Cocok | `status == cocok` | harga naik |
| Pertimbangan | `status == pertimbangan` | harga naik |

Labelnya tetap seperti diminta produk. Di `Semantics` baris ini diberi nama
"Urutkan dan tampilkan" supaya pembaca layar tidak menyebutnya "urutan" padahal ia memfilter.

**Tidak ada chip "Tidak cocok".** Komponen tidak cocok hanya muncul di preset "Semua"
(opasitas 0,55, urutan paling bawah, tetap membuka sheet alasan bila diketuk).

### 5.4 Penanda chip tersembunyi (`+N`)

Ini penerapan langsung dari *Chip Collection Reflow* (hasil pencarian #1): overflow tidak boleh
disembunyikan tanpa penanda yang bisa dioperasikan.

- Chip `+N` **ditempel di tepi kanan** baris (bukan ikut menggulir), di atas `Stack`:
  tinggi 36 (lapis a) / 32 (lapis b), lebar minimum `overflowChipMin` = 44, padding horizontal 8,
  radius `rXs`, latar **`bg` opast** (chip lain menggulir di bawahnya), border 1 px `borderStrong`,
  teks `overline` `textPrimary` (`"+3"`).
- `N` = jumlah chip yang tepi kanannya melewati tepi kanan viewport, dihitung setelah frame pertama
  dengan `GlobalKey` per chip + `RenderBox.localToGlobal`. Dihitung ulang saat: langkah berubah,
  ukuran berubah, dan 80 ms setelah scroll berhenti. Jumlah chip ≤ 12, jadi biayanya kecil.
- `N == 0` → chip tidak dirender; padding kanan baris kembali 16.
- Ketuk `+N` → bottom sheet **"Semua filter"** (lapis a) / **"Semua urutan"** (lapis b):
  `surfaceRaised`, radius atas `rMd`, gagang 32×4, judul `title`, isi `Wrap(spacing: 8,
  runSpacing: 8)` berisi **semua** chip baris itu dengan gaya yang sama seperti inlinya,
  chip aktif ditandai, tombol tutup `Icons.close` 48×48 di kanan judul. Memilih chip menutup sheet
  dan menerapkan pilihan.
- `Semantics(button: true, label: '3 filter lagi tersembunyi')` pada chip `+N`.
- Alasan memakai sheet, bukan auto-scroll: auto-scroll hanya menggeser, tidak memberi tahu berapa
  banyak yang tersisa; sheet sekaligus menjadi jalur alternatif bagi pengguna TalkBack yang
  sulit melakukan swipe horizontal.

### 5.5 Keadaan aktif & interaksi

- **Satu chip aktif per baris**, maksimum 2 aktif di seluruh bilah (satu per lapis).
  `Semantics(selected: true)` pada masing-masing.
- Mengetuk chip yang sudah aktif = tidak terjadi apa-apa (tidak membatalkan pilihan).
  Reset dilakukan lewat chip "Semua", bukan lewat toggle tak terlihat.
- Mengganti langkah: lapis a **reset ke "Semua"** dan offset scroll kembali 0 (daftar merek
  berbeda per langkah, mempertahankan pilihan akan menghasilkan filter kosong);
  lapis b **dipertahankan** (preferensi urutan tidak boleh hilang saat pindah langkah).
- Menerapkan filter: daftar langsung diganti tanpa animasi masuk, dan `jumpTo(0)`
  (bukan `animateTo`) supaya pengguna tidak mendarat di tengah daftar.
- Perubahan state diterapkan langsung; tidak ada logika yang menunggu `animationend`
  (hasil pencarian #2).
- Filter berjalan lokal di memori (`List.where`), tanpa panggilan jaringan, tanpa debounce.

### 5.6 Keadaan kosong

| Kondisi | Tampilan |
|---|---|
| Tidak ada merek (distinct = 0) | lapis a tidak dirender, tinggi bilah 48 |
| Kombinasi filter = 0 hasil | blok §8.6 v2 di area daftar: `overline` "TIDAK ADA HASIL", `body` "Tidak ada komponen AMD di langkah ini.", tombol teks "Hapus filter" (mereset lapis a ke "Semua") |
| Data langkah kosong seluruhnya | `overline` "BELUM ADA KOMPONEN", `body` "Admin belum menambahkan komponen untuk langkah ini.", tanpa tombol (pengguna tidak bisa menambah) |
| Memuat | 4 skeleton kartu 96 px, bukan spinner di tengah |

### 5.7 Dampak tinggi layar perakitan

Karena bilah saring menambah 92 px, stepper ringkas dipangkas: **8 blok 4 px saja**, tanpa label
`micro` di bawahnya (label "LANGKAH 3 DARI 8" sudah ada di app bar sebagai `overline`).
Hemat 20 px. Anggaran vertikal pada 360×640:

```
56 app bar + 92 bilah saring + 30 judul + 18 caption + 8 + 4 stepper + 16 + 72 bilah bawah = 296
→ sisa daftar 344 px ≈ 3,5 kartu 96 px
```

Tidak ada jarak yang boleh dikurangi lagi; bila layar < 600 px, judul langkah turun ke `subtitle`.

---

## 6. Revisi 5 — Bilah bawah tiga tombol

### 6.1 Susunan & lebar

```
┌──────────────────────────────────────────────┐  surface, garis atas 1px border
│                                              │  12
│ [Skip]   [  Back  ]   [       Next       ]   │  48
│  64 px     88 px            sisa             │
│                                              │  12
└──────────────────────────────────────────────┘  72 + safe area
   ↑ gap 8     ↑ gap 8
```

| Tombol | Lebar | Gaya | Peran |
|---|---|---|---|
| Skip | **64** (tetap) | teks `textMuted` | tersier |
| Back | **88** (tetap) | sekunder (border 1,5 `borderStrong`) | sekunder |
| Next | **`Expanded`** → 160 px @360, 230 px @430 | primer (`accent`, `onAccent`) | **primer** |

Perhitungan 360: 16 + 64 + 8 + 88 + 8 + 160 + 16 = 360 ✓.
Lebar Next tidak boleh < 132; bila layar sangat sempit, Back turun ke 80 dan Skip ke 56 lebih dulu.

**Hierarki:** hanya Next yang berisi warna aksen. Back adalah kotak bergaris (bobot menengah,
lebar tetap supaya posisinya tidak bergeser antar langkah). Skip adalah teks tanpa kotak —
ia tidak boleh terlihat sebagai tombol kedua yang penting, karena melewati langkah bukan
tindakan yang dirayakan.

**Urutan kiri→kanan: Skip, Back, Next.** Dua ketukan paling sering (Back, Next) berdampingan
di sisi jempol; Skip sengaja dijauhkan dari Next agar tidak salah tekan.

### 6.2 Gaya `textMuted` (varian baru §8.2)

- Tinggi area sentuh 48, tanpa kotak, `label` 500, warna `textSecondary` (5,76:1).
- Tekan: overlay `pressedNeutral`, radius `rXs`.
- Nonaktif: `textDisabled` (2,99:1, dikecualikan WCAG), tanpa ripple, `Semantics(enabled: false)`.
- Alasan tidak memakai `accent` seperti tombol teks §8.2: aksen di layar ini milik Next.
  Dua elemen aksen dalam satu bilah = dua "primer" secara persepsi.

### 6.3 Matriks keadaan

| Kondisi | Skip | Back | Next |
|---|---|---|---|
| Langkah 1, langkah wajib | nonaktif | nonaktif (tidak ada langkah sebelumnya) | aktif bila ada pilihan |
| Langkah 1, langkah opsional | aktif | nonaktif | aktif |
| Langkah tengah, wajib | nonaktif | aktif | aktif bila ada pilihan |
| Langkah tengah, opsional | aktif | aktif | aktif |
| Langkah 8 (terakhir) | nonaktif (tidak ada langkah setelahnya) | aktif | aktif bila ada pilihan; label tetap "Next", membuka Ringkasan |

- **Next nonaktif** bila langkah wajib dan belum ada komponen terpilih. Nonaktif **selalu**
  disertai `caption` `textSecondary` di akhir isi daftar: "Pilih satu komponen untuk lanjut."
  dan `Semantics(hint: 'Pilih satu komponen dulu')` pada tombol. Tombol nonaktif tanpa penjelasan
  adalah kegagalan UX yang diketahui, jadi penjelasannya wajib.
- **Skip selalu dirender**, walau nonaktif. Bilah tidak boleh berubah geometri antar langkah —
  itu inti dari tiga tombol tetap: posisi Next sama di semua langkah.
- Tombol tidak pernah berubah lebar saat state berubah (`onPressed: null` bukan `Visibility`).

### 6.4 Dua arti "kembali" dibedakan tegas

| Kontrol | Arti | Perilaku |
|---|---|---|
| Panah di app bar (48×48) | **keluar** dari perakit | konfirmasi §8.8 v2 bila ada perubahan belum disimpan; `Navigator.pop` |
| Tombol **Back** di bilah | **langkah sebelumnya** | pindah ke langkah `n−1`; komponen yang sudah dipilih tetap tersimpan; tanpa konfirmasi |

Keduanya tidak boleh dipanggil dengan fungsi yang sama. Back di bilah tidak pernah menutup layar.
Tombol back sistem Android = perilaku panah app bar (`PopScope`).

### 6.5 Yang hilang dari bilah lama

Total harga **tidak lagi lengket** di bilah bawah. Tiga tombol + total tidak muat di 328 px tanpa
mengecilkan target sentuh. Konsekuensinya:
- total sementara ditampilkan sebagai baris `caption` di akhir daftar: "Total sementara Rp 8.240.000";
- total final milik layar Ringkasan (v2 §9.4), yang memang "halaman total".
Bilah ini hanya navigasi. Jangan menambahkan baris total di atas tombol — tingginya naik ke 104
dan daftar kehilangan satu kartu.

---

## 7. Revisi 6 — Layar jelajah komponen (tanpa status)

### 7.0 Beda peran dengan daftar per kategori

| | Jelajah (ikon cari di dasbor) | Daftar per kategori (kartu kategori) |
|---|---|---|
| Tujuan | cek harga & spesifikasi | memilih komponen untuk dirakit |
| Status kecocokan | **tidak ada sama sekali** | ada (strip + opasitas) |
| Ketuk kartu | buka detail baca-saja | pilih komponen / buka sheet alasan |
| Sortir | tidak ada | ada (bilah §5) |
| Filter | kategori + pencarian | merek + preset |

Keduanya **widget berbeda**, bukan satu widget dengan flag `showStatus`.
`BrowseComponentCard` tidak punya field status di konstruktornya — kebocoran status jadi
mustahil secara tipe, bukan sekadar disiplin.

### 7.1 Tata letak

Urutan dari atas ke bawah (semua lebar penuh, gutter 16):

| # | Elemen | Tinggi | Jarak ke bawah |
|---|---|---|---|
| 1 | app bar: back 48×48 + judul `title` "Jelajah" | 56 | hairline 1 px |
| 2 | kolom pencarian §8.6 (ikon `search` 20, placeholder "Cari komponen, mis. RTX 4060", ikon hapus 20) | 48 | 12 |
| 3 | baris chip kategori (gaya lapis a §5.2, satu baris, `+N` §5.4) | 36 | 12 |
| 4 | hitungan hasil `caption`: "42 komponen · CPU" | 18 | 8 |
| 5 | daftar kartu jelajah §7.2, `ListView.builder` + `itemExtent` 88 | 88/kartu | 12 antar kartu |
| 6 | footer `caption` "Sudah semua" (hanya bila daftar habis) | 18 | 16 |

Padding bawah daftar: `navBar` 64 + safe area + 16 (nav bar tetap terlihat di layar ini).

- Tanpa bilah saring dua lapis. Tanpa baris urutan. Jelajah adalah pencarian, bukan perbandingan.
- Chip kategori memakai gaya lapis a §5.2 (kotak) + mekanisme `+N` §5.4 yang sama, satu baris.
- Padding bawah: 16 (tanpa nav bar — layar ini halaman penuh di atas nav, nav tetap terlihat
  sehingga padding bawah = 64 + safe + 16).

### 7.2 Kartu versi jelajah

```
┌──────────────────────────────────────────────┐
│ ┌──────┐  CPU                   Rp 2.549.000 │
│ │ 64   │  Ryzen 5 7600                       │
│ │ paper│  Socket AM5 · 6 core · 65 W         │
│ └──────┘                                     │
└──────────────────────────────────────────────┘
```

Anotasi: baris atas = kategori `overline` + harga `numeric` mono rata kanan; baris kedua = nama
`body` 500; baris ketiga = spesifikasi `caption`. Pelat foto `paper` 64×64 di kiri, padding 12.

| Properti | Nilai |
|---|---|
| Tinggi minimum | **88** (`browseCardMin`), tumbuh bila nama 2 baris |
| Padding | 12 |
| Pelat foto | **64×64** (`browsePhoto`), `paper`, `rSm`, `contain`, padding dalam 4, placeholder `Icons.memory` `textDisabled` |
| Baris 1 kiri | kategori `overline` (mono 12, `textSecondary`), 1 baris |
| Baris 1 kanan | harga `numeric` mono, rata kanan, **selalu** di baris atas — supaya kolom harga rata antar kartu |
| Nama | `body` 500 (bukan `subtitle`), maks 2 baris, `ellipsis` |
| Spesifikasi | `caption` 1 baris, `ellipsis`, pemisah `·` |
| Radius | `rSm` |
| Tekan | `InkWell` `ripple`/`pressedNeutral`, radius kartu |

**Yang tidak ada di kartu ini (dilarang):**
- batang tepi status 3 px, ikon status, teks "Cocok"/"Perhatian"/"Tidak cocok";
- opasitas 0,55 untuk komponen tidak cocok — semua kartu 100 % opasitas;
- `Icons.radio_button_checked` / penanda terpilih;
- chevron status, badge jumlah alasan.

Kartu tetap bisa diketuk → sheet detail baca-saja (§7.3). Ini bukan aksi pemilihan.

### 7.3 Sheet detail (baca-saja)

`showModalBottomSheet` dengan wadah §8.5 v2 (`surfaceRaised`, `rMd`, gagang, maks 85 %).
Isi, berurutan:
1. `overline` kategori;
2. nama `subtitle` (maks 3 baris);
3. pelat foto 96×96 `paper` di tengah;
4. daftar spesifikasi memakai **dotted leader** (v2 §14): label `caption` `textSecondary` kiri,
   nilai `numeric` mono kanan, tinggi baris 32, hairline 1 px antar baris;
5. harga `numericLg` + `caption` "Harga dapat berubah.";
6. satu tombol: **"Tutup"** (sekunder, lebar penuh).

Tidak ada tombol primer di sheet ini karena tidak ada aksi — "satu tombol primer per layar"
adalah batas atas, bukan kewajiban. Tidak ada bagian kecocokan, tidak ada "Pakai di rakitan".

### 7.4 Keadaan

| Keadaan | Tampilan |
|---|---|
| Memuat | 5 skeleton baris 88 px (`surfaceRaised` berdenyut), bukan spinner |
| Pencarian kosong & fokus | "Pencarian terakhir" (maks 5, `shared_preferences`), baris 48 + ikon `history` |
| Tidak ada hasil | §8.6 v2: `overline` "TIDAK ADA HASIL", `body` "Tidak ada komponen yang cocok dengan «kata kunci»", `caption` saran, tombol teks "Hapus filter" |
| Kategori kosong | `overline` "BELUM ADA KOMPONEN", `body` "Kategori ini belum punya isi.", tanpa tombol |
| Galat muat | strip `full` `danger` + tombol teks "Coba lagi", bukan layar kosong |

### 7.5 Interaksi

- Pencarian: debounce 250 ms, `TextInputAction.search`, `autocorrect: false`.
- Ganti kategori: `jumpTo(0)` pada daftar.
- Kembali: `Navigator.pop`, tanpa konfirmasi (tidak ada state yang bisa hilang).
- Tidak ada pemilihan ganda, tidak ada keranjang, tidak ada perbandingan.

---

## 8. Revisi 7 — Penanda peringatan yang bisa diketuk

### 8.1 Perilaku

| Status | Ketuk kartu | Penanda bisa diketuk? |
|---|---|---|
| Cocok | memilih komponen | tidak — tidak ada penjelasan yang perlu dibuka |
| **Pertimbangan** | **membuka sheet penjelasan** (tidak langsung memilih) | **ya** |
| Tidak cocok | membuka sheet alasan (tidak memilih) | ya, affordance sama |

Karena kartu berstatus Pertimbangan membuka sheet (bukan memilih), penanda tidak butuh target
sentuh terpisah 48×48: seluruh kartu sudah menjadi target untuk aksi yang sama. Ini menghindari
kartu tumbuh dari 96 ke 142 px hanya untuk memuat kotak sentuh 48.

Pemilihan komponen berstatus Pertimbangan dilakukan **di dalam sheet**, lewat tombol primer
"Tetap pakai" — keputusan sadar, bukan ketukan tidak sengaja.

### 8.2 Affordance (tanpa mengubah warna status)

```
┌──────────────────────────────────────────────┐
│ ┌────────┐  Nama komponen (2 baris)          │
│ │  72    │  ─────────────────────────        │
│ │ paper  │  Socket AM5 · DDR5 · 65 W          │
│ └────────┘  Rp 2.549.000   ! Perhatian  ⌄    │  badge inline 20
│                            ▔▔▔▔▔▔▔▔▔▔▔▔▔▔     │  garis bawah 1px warning
└──────────────────────────────────────────────┘
```

Tiga penanda, semuanya memakai warna status yang sudah ada:

1. **Chevron** `Icons.expand_more` 16, warna status (`warning`), di kanan teks badge,
   gap 2, `excludeFromSemantics: true`. (Dari pencarian ikon #16: `caret-down` → `expand_more`.)
2. **Garis bawah** 1 px warna status, hanya selebar teks badge, jarak 2 px di bawah baseline.
   Ini yang membedakan "teks status" dari "tautan" tanpa menambah warna baru.
3. **Ripple kartu** saat ditekan (sudah ada) + `Semantics`.

Yang **tidak** berubah: latar badge tetap transparan, teks tetap `warning`, ikon tetap
`warning_amber_rounded` 16. Tidak ada pil berwarna penuh, tidak ada latar tint di badge
(tint hanya untuk strip `full`).

Kontras: `warning` di `surface` 8,91:1 ✓ — chevron dan garis bawah memakai warna yang sama.

### 8.3 Semantik

- Kartu: `Semantics(button: true, label: 'Status: Pertimbangan. Ketuk untuk penjelasan.',
  hint: 'Buka alasan dan saran')`.
- Badge sendiri tidak punya `Semantics` terpisah (anak dari kartu yang sudah berlabel) —
  mencegah pembacaan ganda "Perhatian, Perhatian".
- Untuk status Tidak cocok, label: 'Status: tidak cocok. Ketuk untuk penjelasan.'

### 8.4 Sheet penjelasan "Pertimbangan"

Struktur §8.5 v2, dengan judul dan aksi berbeda:

```
gagang 32×4
Kenapa perlu diperhatikan?          title
Ryzen 5 7600                        caption textSecondary
──────────────────────────────────  hairline
KODE: TDP_MENDEKATI_BATAS           overline mono
TDP 105 W terhadap batas 95 W.      body, kalimat lengkap
TDP prosesor 105 W · batas 95 W     caption textSecondary
▌ ✓ Ganti ke: Ryzen 5 7600E (65 W)  strip success tipis (bila ada saran)
──────────────────────────────────
[ Tutup ]  (sekunder)  [ Tetap pakai ]  (primer, accent)
```

- Tombol: "Tutup" sekunder di kiri, "Tetap pakai" primer di kanan — **satu** primer.
- "Tetap pakai" menutup sheet, memilih komponen, dan menampilkan strip `warning` ringkas di atas
  daftar: "1 komponen perlu diperhatikan." (bukan `SnackBar`).
- Sheet status Tidak cocok tetap memakai judul "Kenapa tidak cocok?" dan tanpa "Tetap pakai"
  (hanya "Tutup", plus "Pakai saran" bila ada saran).
- Tinggi maksimum 85 %, `SafeArea(top: false)`, `isScrollControlled: true`.
- Fokus awal pada "Tutup"; back/Escape menutup tanpa memilih.

### 8.5 Keadaan

| Keadaan | Tampilan |
|---|---|
| Tidak ada komponen Pertimbangan | tidak ada chevron/garis bawah di mana pun; tidak ada elemen kosong |
| Sheet terbuka | `scrim` 62 %, daftar tidak bisa digulir di belakang |
| Saran tidak ada | strip success tidak dirender; hanya alasan + "Tetap pakai" |
| Lebih dari 3 alasan | daftar alasan menggulir di dalam sheet; tombol tetap di bawah (tidak ikut menggulir) |

### 8.6 Larangan khusus

- Jangan memakai `Tooltip` sebagai satu-satunya penjelasan (tidak muncul di sentuh).
- Jangan memakai ikon `info_outline` untuk status Pertimbangan — ikon status tetap
  `warning_amber_rounded`; `info_outline` hanya untuk penjelasan netral (mis. istilah teknis).
- Jangan mengubah badge menjadi tombol berisi (`ElevatedButton`) — tinggi kartu berubah dan
  badge berhenti terlihat seperti status.

---

## 9. Aturan anti-slop tambahan

Tambahan untuk §12 v2. Semua berlaku mutlak.

1. **Dilarang** merender kredensial apa pun di UI: akun contoh, teks hint berisi sandi,
   `TextEditingController(text: ...)` terisi, `SnackBar` "gunakan admin/admin", tombol isi-otomatis.
   Kredensial demo hanya boleh hidup di seed database dan dokumentasi.
2. **Dilarang** angka urut bagian (`01 —`, `1.`, "Bagian 2") di layar mana pun.
   Struktur ditandai judul + hitungan, bukan nomor.
3. **Dilarang** dua baris chip dengan gaya visual identik. Lapis a = kotak, lapis b = garis bawah.
   Dua baris kotak berdampingan terbaca sebagai satu baris yang terpotong.
4. **Dilarang** menyembunyikan chip overflow tanpa penanda `+N` yang bisa dioperasikan.
   Fade/gradien tepi sebagai satu-satunya penanda juga dilarang (gradien latar, §12 v2).
5. **Dilarang** tiga tombol dengan bobot visual setara di bilah bawah. Hanya Next berisi `accent`.
6. **Dilarang** menampilkan status kecocokan di layar jelajah — termasuk lewat opasitas, warna
   teks, atau urutan. Bila data membawa status, ia dibuang di mapper, bukan di widget.
7. **Dilarang** menandai "bisa diketuk" dengan mengubah warna status. Affordance = chevron +
   garis bawah + ripple, warna tetap warna status.
8. **Dilarang** `SnackBar`/toast untuk galat validasi. Galat selalu di dekat field + ringkasan
   di atas form.
9. **Dilarang** meter kekuatan kata sandi berwarna. Aturan sandi ditulis sebagai teks.
10. **Dilarang** dua ikon mata pada dua field sandi dalam satu form.
11. **Dilarang** satu widget kartu dengan flag `showStatus` untuk melayani dua peran.
    Dua widget, dua konstruktor, tipe berbeda.
12. **Dilarang** tombol nonaktif tanpa penjelasan teks di layar yang sama.

---

## 10. Token baru

Lihat `TOKEN_TAMBAHAN.dart` (9 nilai, semuanya ukuran; tidak ada warna/tipe/radius/durasi baru).

| Token | Nilai | Dipakai di |
|---|---|---|
| `filterBar` | 92 | tinggi bilah saring dua lapis (§5.1) |
| `filterBarSingle` | 48 | bilah saring tanpa lapis a (§5.1, §5.6) |
| `sortRow` | 32 | tinggi baris preset (§5.3) |
| `overflowChipMin` | 44 | lebar minimum chip `+N` (§5.4) |
| `builderBar` | 72 | tinggi bilah tiga tombol, tanpa safe area (§6.1) |
| `skipButton` | 64 | lebar Skip (§6.1) |
| `backButton` | 88 | lebar Back (§6.1) |
| `browseCardMin` | 88 | tinggi minimum kartu jelajah (§7.2) |
| `browsePhoto` | 64 | pelat foto kartu jelajah (§7.2) |

Yang **tidak** perlu token baru karena sudah ada: tinggi field (48 = `fieldHeight`),
tinggi chip (36 = `chipHeight`), target sentuh (48 = `touchMin`), radius chip/tab (3 = `xs`,
0 untuk tab), gutter (16 = `gutter`), gap 8/12/24 (`s2`/`s3`/`s5`).

---

## 11. Checklist tambahan

- [ ] Tidak ada string kredensial di `lib/**` (`grep -ri "admin123\|password.*contoh\|akun contoh"`).
- [ ] Tidak ada `TextEditingController(text:` dengan nilai awal di layar masuk/daftar.
- [ ] `AutofillGroup` + `autofillHints` terpasang; paste tidak diblokir.
- [ ] Kata sandi: satu toggle untuk dua field; `obscureText` tidak di-reset saat galat muncul.
- [ ] Validasi: submit dulu, baru on-change setelah gagal; tidak ada validasi per ketikan sebelum submit.
- [ ] Ringkasan galat punya `Semantics(liveRegion: true)` dan memindahkan fokus ke field pertama.
- [ ] Dasbor: tidak ada `01 —`/`02 —`/`03 —`; blok penutup rata tengah; tombolnya hilang saat 0 rakitan.
- [ ] Bilah saring: lapis a dari `distinct(brand)` data, bukan konstanta (kecuali CPU/GPU).
- [ ] Lapis a reset saat ganti langkah; lapis b dipertahankan.
- [ ] `+N` dihitung dari chip yang benar-benar terpotong, dan membuka sheet berisi semua chip.
- [ ] Bilah tiga tombol: geometri identik di semua langkah (Skip tetap dirender walau nonaktif).
- [ ] Hanya Next berwarna `accent`; Skip `textSecondary`; Back bergaris.
- [ ] Panah app bar = keluar (konfirmasi), Back di bilah = langkah sebelumnya. Dua fungsi berbeda.
- [ ] Kartu jelajah: tidak ada field status di konstruktor; tidak ada opasitas 0,55.
- [ ] Badge Pertimbangan: chevron + garis bawah + `Semantics(button: true)`; warna tidak berubah.
- [ ] Kartu 96 px tidak bertambah tinggi karena penanda.
- [ ] Diuji 360 px: bilah saring 92 + bilah bawah 72 menyisakan ≥ 3 kartu terlihat.
- [ ] `textScaler` 1,3×: label chip 18 karakter tidak meluber (chip tumbuh horizontal, bukan vertikal).

---

## 12. Berkas implementasi yang tersentuh

Tidak ada perubahan yang dilakukan pada proyek dalam tugas ini. Daftar untuk pelaksana:

```
lib/screens/auth/login_screen.dart        §2 (hapus blok AKUN CONTOH)
lib/screens/auth/register_screen.dart     §3 (baru)
lib/screens/home/home_screen.dart         §4 (hapus penomoran, blok penutup)
lib/widgets/filter_bar.dart               §5 (baru: dua lapis + +N + sheet)
lib/widgets/builder_action_bar.dart       §6 (baru: Skip/Back/Next)
lib/widgets/component_card.dart           §7.2 (pisahkan assembly vs browse)
lib/widgets/browse_component_card.dart    §7.2 (baru, tanpa status)
lib/widgets/status_badge.dart             §8 (chevron + underline, varian tappable)
lib/theme/design_tokens.dart              + isi TOKEN_TAMBAHAN.dart
```
