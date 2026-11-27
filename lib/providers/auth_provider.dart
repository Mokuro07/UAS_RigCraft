import 'package:flutter/foundation.dart';

/// Peran pengguna yang didukung aplikasi.
enum Peran {
  tamu('Tamu'),
  user('Pengguna'),
  admin('Admin');

  const Peran(this.label);
  final String label;

  bool get bisaAdmin => this == Peran.admin;
}

/// Status sesi masuk.
///
/// Tahap MVP memakai akun contoh yang ditulis di layar masuk, karena aplikasi
/// belum tersambung ke peladen. Verifikasi kata sandi tetap dilakukan di satu
/// tempat ([masuk]) supaya penggantian ke autentikasi daring tidak mengubah
/// layar.
class AuthProvider extends ChangeNotifier {
  AuthProvider({Peran awal = Peran.tamu}) : _peran = awal;

  Peran _peran;
  String _nama = '';
  String? _pesanGalat;
  bool _aktif = false;

  Peran get peran => _peran;
  String get nama => _nama;
  String? get pesanGalat => _pesanGalat;

  /// Tamu juga dianggap sudah masuk: ia memakai aplikasi dengan hak lihat saja.
  bool get sudahMasuk => _aktif;
  bool get admin => _peran == Peran.admin;

  /// Akun contoh. Kata sandi sengaja sederhana karena ini demo mata kuliah.
  static const Map<String, ({String sandi, Peran peran, String nama})> _akun = {
    'user': (sandi: 'user123', peran: Peran.user, nama: 'Seva'),
    'admin': (sandi: 'admin123', peran: Peran.admin, nama: 'Admin RigCraft'),
  };

  bool masuk(String namaPengguna, String sandi) {
    final akun = _akun[namaPengguna.trim().toLowerCase()];
    if (akun == null || akun.sandi != sandi) {
      _pesanGalat = 'Nama pengguna atau kata sandi salah.';
      notifyListeners();
      return false;
    }
    _peran = akun.peran;
    _nama = akun.nama;
    _pesanGalat = null;
    _aktif = true;
    notifyListeners();
    return true;
  }

  /// Masuk sebagai tamu, hanya boleh melihat katalog.
  void masukTamu() {
    _peran = Peran.tamu;
    _nama = 'Tamu';
    _pesanGalat = null;
    _aktif = true;
    notifyListeners();
  }

  void keluar() {
    _peran = Peran.tamu;
    _nama = '';
    _pesanGalat = null;
    _aktif = false;
    notifyListeners();
  }
}
