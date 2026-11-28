# RigCraft — Smart PC Configurator & Diagnostics

Aplikasi mobile Android berbasis **Flutter 3.44 / Dart 3.12** untuk merancang rakitan PC
sesuai kebutuhan, anggaran, dan kompatibilitas fisik-thermal, dikendalikan oleh
**Constraint Engine** tujuh aturan.

Mata kuliah Pemrograman Berbasis Mobile — Prodi Informatika, Universitas Singaperbangsa Karawang.
Kelompok 2: Seva Rasya Alifi · Sigit Permana · Zayyid Hasani.

---

## Cara menjalankan

### Cara cepat (klik dua kali)

| Berkas | Fungsi |
|---|---|
| `test.bat` | `flutter analyze` lalu `flutter test` |
| `build-apk.bat` | membangun berkas APK rilis |

Berkas bantu untuk menjalankan aplikasi (`run-chrome.bat`, `run-emulator.bat`)
dan mengunggah (`push-github.bat`) sengaja tidak disertakan di repositori karena
memuat setelan khusus laptop pengembang. Buat sendiri bila perlu, isinya cukup
`flutter run -d chrome` atau `flutter run -d emulator-5554`.

### Lewat terminal / VS Code

```bash
flutter pub get          # sekali saja, memasang dependensi
flutter analyze          # cek statis: harus "No issues found!"
flutter test             # 58 pengujian
flutter run              # jalankan pada perangkat yang terhubung
flutter run -d chrome    # jalankan di peramban
```

VS Code: buka folder ini, tekan F5. SDK sudah diarahkan ke `C:\flutter` lewat
`.vscode/settings.json`, dan empat konfigurasi tersedia di `.vscode/launch.json`.

---

## Akun

| Peran | Nama pengguna | Kata sandi | Hak |
|---|---|---|---|
| Pengguna | `user` | `user123` | Menyusun rakitan, melihat katalog dan bundle, menyimpan rakitan |
| Admin | `admin` | `admin123` | Tambah/ubah/hapus komponen dan bundle, dasbor katalog |
| Tamu | tombol "Lihat sebagai tamu" | — | Melihat katalog dan menyusun rakitan tanpa menyimpan |

Akun ditulis di layar masuk karena aplikasi belum tersambung ke peladen.
Verifikasi terpusat di `lib/providers/auth_provider.dart`.

---

## Katalog dan sumber data

`assets/data/catalog.json` berisi **173 komponen** pada delapan kategori
(prosesor 38, casing 25, kartu grafis 22, motherboard 22, pendingin 19,
memori 18, penyimpanan 18, catu daya 11) dan **6 bundle** siap pakai.

Katalog mencakup dua platform sekaligus: DDR5 dengan PCIe 4/5, dan **DDR4
dengan PCIe 3** supaya rakitan hemat tetap bisa disusun. Setiap kartu grafis
menyimpan generasi PCIe-nya, begitu pula jalur kartu grafis dan slot M.2 pada
papan induk, sehingga aplikasi bisa memberi catatan saat komponen yang lebih
baru dipasang pada jalur yang lebih tua.

Prosesornya mencakup AM5 dan LGA1851 untuk platform DDR5, serta AM4, LGA1700,
dan LGA1200 untuk platform DDR4. Semua prosesor DDR4 yang dipakai masih dijual
baru. Rakitan termurah di katalog ini sekarang sekitar Rp14,9 juta.

Setiap prosesor dan kartu grafis menyimpan kelas performa 1-10 dari hasil uji
1080p, sehingga aplikasi bisa memperingatkan prosesor yang membatasi kartu
grafis atau sebaliknya. Metodenya di `docs/bottleneck.md`.

Sumber:

- **Spesifikasi** — `lowellwoodiblessi/pc-builder-parts-dataset-2026` v2.3.0
  (CC BY 4.0, TechFuelHQ) dan `adrianberindeie/computer-components`, lalu
  **diverifikasi ulang terhadap halaman resmi produsen**. 254 sel diperiksa,
  52 dikoreksi, semuanya tercatat di `docs/verifikasi-spesifikasi.md`.
- **Harga** — Viraindo dan Rakitan, diambil 28 November 2026. Setiap komponen
  menyimpan URL bukti di kolom `hargaUrl`.

Aturan yang dipegang:

1. **Hanya komponen yang harganya terverifikasi di toko yang dipakai.**
   81 komponen yang harganya tidak ditemukan dikeluarkan dari katalog dan
   disimpan di `assets/data/catalog-lengkap-224.json`. Daftarnya ada di
   `docs/harga-komponen.md`.
2. Tidak ada harga hasil model atau interpolasi di katalog aktif.
3. Konsekuensi yang perlu diketahui: komponen yang harganya berhasil
   dicocokkan sebagian besar kelas menengah ke atas, sehingga rakitan termurah
   di katalog ini sekitar Rp28 juta. Untuk rakitan di bawah itu, katalog perlu
   ditambah komponen murah yang harganya terverifikasi.

Gambar: 157 foto produk asli, 67 ilustrasi kategori untuk produk yang fotonya
tidak tersedia. Semua tersimpan lokal di `assets/images/komponen/`, jadi aplikasi
tetap jalan tanpa internet.

### Membuat ulang bundle

`tool/gen_bundle.dart` memilih kombinasi yang lolos tujuh syarat memakai
`ConstraintEngine` yang sama dengan aplikasi:

```bash
flutter pub get
dart run tool/gen_bundle.dart
```

---

## Struktur kode

```
lib/
├─ main.dart                          titik masuk, memasang Provider
├─ models/
│  ├─ pc_component.dart               entitas komponen + JSON + copyWith
│  ├─ constraint_result.dart          status kompatibilitas + alasan
│  ├─ build_config.dart               BuildConfig, BuildMode, SavedBuild
│  └─ bundle.dart                     rakitan siap pakai
├─ services/
│  ├─ constraint_engine.dart          tujuh aturan
│  ├─ price_calculator.dart           total harga dan pemantauan anggaran
│  └─ thermal_analyzer.dart           rasio cadangan termal
├─ providers/
│  ├─ auth_provider.dart              peran pengguna dan sesi
│  └─ configurator_provider.dart      ConfiguratorState + auto-reset
├─ data/
│  ├─ component_repository.dart       katalog, CRUD, penyimpanan lokal
│  ├─ field_spec.dart                 definisi kolom formulir per jenis
│  └─ seed_data.dart                  cadangan bila aset gagal dimuat
├─ screens/
│  ├─ masuk_screen.dart               layar masuk dua peran
│  ├─ kerangka.dart                   navigasi bawah sesuai peran
│  ├─ beranda_screen.dart             rakitan aktif, kategori, riwayat
│  ├─ katalog_screen.dart             daftar komponen satu kategori
│  ├─ penyusun_screen.dart            penyusun langkah demi langkah
│  ├─ ringkasan_screen.dart           delapan slot, daya, catatan, total
│  ├─ bundle_screen.dart              rakitan siap pakai
│  ├─ profil_screen.dart              identitas, istilah, keluar
│  └─ admin/
│     ├─ admin_ringkasan_screen.dart  dasbor statistik
│     ├─ admin_komponen_screen.dart   daftar + hapus
│     ├─ admin_form_komponen_screen.dart  tambah/ubah komponen
│     └─ admin_bundle_screen.dart     daftar + formulir bundle
├─ widgets/
│  ├─ visual.dart                     kartu, strip status, meter, baris titik
│  ├─ daftar_komponen.dart            daftar + cari + saring
│  └─ sheet_alasan.dart               lembar penjelasan penolakan
├─ theme/
│  ├─ design_tokens.dart              warna, huruf, jarak, radius
│  └─ app_theme.dart                  tema Material 3
└─ utils/
   └─ currency_formatter.dart         format Rupiah, Watt, mm, GB
```

Perubahan admin disimpan sebagai tambalan di `shared_preferences`, jadi berkas
aset tetap utuh. Katalog bisa dikembalikan ke kondisi awal lewat
Profil → Atur ulang katalog.

---

## Tujuh aturan Constraint Engine

| Aturan | Isi | Implementasi |
|---|---|---|
| 1 | Form factor casing terhadap papan induk | `periksaFormFactor` |
| 2 | Panjang kartu grafis terhadap ruang casing | `periksaPanjangGpu` |
| 3 | Soket prosesor dan tipe memori | `periksaSoket`, `periksaTipeRam` |
| 4 | Kapasitas disipasi pendingin terhadap TDP puncak | `periksaTermal` |
| 5 | Dimensi pendingin udara atau radiator terhadap casing | `periksaDimensiCooler` |
| 6 | Daya total, rekomendasi PSU, dan anggaran | `dayaTotal`, `rekomendasiPsu`, `periksaPsu` |
| 7 | Resolusi konflik otomatis | `resolusiKonflik` |

Ambang batas: daya dasar sistem 80 W, margin keamanan daya 1,3 (30 persen),
ruang bebas minimum 15 mm, dan cadangan termal minimum 1,15 kali.

---

## Pengujian

```bash
flutter test
```

58 pengujian dalam tiga berkas:

| Berkas | Isi |
|---|---|
| `test/constraint_engine_test.dart` | 34 pengujian tujuh aturan, termasuk kasus batas |
| `test/widget_test.dart` | 18 pengujian layar masuk, peran, kartu komponen, alur admin tambah/hapus, bundle |
| `test/catalog_test.dart` | 6 pengujian kontrak katalog: kolom wajib per jenis, id unik, gambar ada, bundle lolos pemeriksaan |

`test/catalog_test.dart` membaca `assets/data/catalog.json` yang sebenarnya
dipakai aplikasi, sehingga katalog rusak ketahuan sebelum aplikasi dibuka.

---

## Catatan pengembangan

- `seed_data.dart` hanya cadangan bila aset katalog gagal dimuat. Sumber
  kebenaran katalog ada di `assets/data/catalog.json`.
- Katalog dimuat di dalam memori, jadi aplikasi tetap jalan tanpa jaringan.
- Pendingin pada katalog seluruhnya bertipe udara. Pendingin cairan tidak
  disertakan karena tidak ada sumber yang mencantumkan angka TDP-nya secara
  bertanggung jawab; jalur pemeriksaan radiator tetap ada di engine.
- `tool/gen_bundle.dart` dijalankan ulang setiap kali katalog berubah, karena
  bundle menyimpan id komponen.
