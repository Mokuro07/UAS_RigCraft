import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Peran pengguna yang didukung aplikasi.
enum Peran {
  tamu('Guest'),
  user('Pengguna'),
  admin('Admin');

  const Peran(this.label);
  final String label;

  bool get bisaAdmin => this == Peran.admin;
}

/// Satu akun yang terdaftar di perangkat ini.
class Akun {
  const Akun({
    required this.nama,
    required this.pengguna,
    required this.sandi,
    required this.peran,
  });

  final String nama;
  final String pengguna;
  final String sandi;
  final Peran peran;

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'pengguna': pengguna,
        'sandi': sandi,
        'peran': peran.name,
      };

  factory Akun.fromJson(Map<String, dynamic> j) => Akun(
        nama: j['nama'] as String? ?? '',
        pengguna: j['pengguna'] as String? ?? '',
        sandi: j['sandi'] as String? ?? '',
        peran: Peran.values.firstWhere(
          (e) => e.name == j['peran'],
          orElse: () => Peran.user,
        ),
      );
}

/// Status sesi masuk dan daftar akun lokal.
///
/// Aplikasi belum tersambung ke peladen, jadi akun disimpan di perangkat.
/// Kata sandi disimpan apa adanya karena ini demo mata kuliah; pada aplikasi
/// sungguhan nilai ini wajib di-hash di sisi peladen, bukan di perangkat.
class AuthProvider extends ChangeNotifier {
  AuthProvider({Peran awal = Peran.tamu}) : _peran = awal;

  static const String _kunciAkun = 'rigcraft.akun';

  /// Akun admin bawaan. Sengaja tidak ditampilkan di layar masuk.
  static const Akun _adminBawaan = Akun(
    nama: 'Admin RigCraft',
    pengguna: 'admin',
    sandi: 'admin123',
    peran: Peran.admin,
  );

  Peran _peran;
  String _nama = '';
  String _pengguna = '';
  String? _pesanGalat;
  bool _aktif = false;
  List<Akun> _akun = [];
  bool _siap = false;

  Peran get peran => _peran;
  String get nama => _nama;

  /// Kunci akun yang dipakai menyimpan rakitan. Guest punya kuncinya sendiri.
  String get pengguna => _pengguna.isEmpty ? 'tamu' : _pengguna;
  String? get pesanGalat => _pesanGalat;
  bool get sudahMasuk => _aktif;
  bool get admin => _peran == Peran.admin;
  bool get siap => _siap;

  /// Memuat akun yang pernah didaftarkan di perangkat ini.
  Future<void> muat() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final mentah = sp.getString(_kunciAkun);
      if (mentah != null) {
        _akun = (jsonDecode(mentah) as List)
            .map((e) => Akun.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Akun lokal gagal dimuat: $e');
    }
    _siap = true;
    notifyListeners();
  }

  Future<void> _simpan() async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString(
        _kunciAkun,
        jsonEncode(_akun.map((e) => e.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Akun lokal gagal disimpan: $e');
    }
  }

  Akun? _cari(String pengguna) {
    final p = pengguna.trim().toLowerCase();
    if (p == _adminBawaan.pengguna) return _adminBawaan;
    for (final a in _akun) {
      if (a.pengguna.toLowerCase() == p) return a;
    }
    return null;
  }

  bool masuk(String namaPengguna, String sandi) {
    final akun = _cari(namaPengguna);
    if (akun == null || akun.sandi != sandi) {
      _pesanGalat = 'Nama pengguna atau kata sandi salah.';
      notifyListeners();
      return false;
    }
    _peran = akun.peran;
    _nama = akun.nama;
    _pengguna = akun.pengguna;
    _pesanGalat = null;
    _aktif = true;
    notifyListeners();
    return true;
  }

  /// Mendaftarkan akun baru. Mengembalikan null bila berhasil, atau pesan galat.
  Future<String?> daftar({
    required String nama,
    required String pengguna,
    required String sandi,
    required String ulangiSandi,
  }) async {
    final n = nama.trim();
    final p = pengguna.trim();
    if (n.isEmpty) return 'Nama lengkap wajib diisi.';
    if (p.isEmpty) return 'Nama pengguna wajib diisi.';
    if (p.length < 3) return 'Nama pengguna minimal 3 karakter.';
    if (p.contains(' ')) return 'Nama pengguna tidak boleh mengandung spasi.';
    if (sandi.length < 6) return 'Kata sandi minimal 6 karakter.';
    if (sandi != ulangiSandi) return 'Kata sandi dan ulangannya tidak sama.';
    if (_cari(p) != null) return 'Nama pengguna sudah dipakai.';

    _akun = [..._akun, Akun(nama: n, pengguna: p, sandi: sandi, peran: Peran.user)];
    _pesanGalat = null;
    notifyListeners();
    await _simpan();
    return null;
  }

  /// Masuk sebagai guest: hanya boleh melihat beranda dan profil.
  void masukTamu() {
    _peran = Peran.tamu;
    _nama = 'Guest';
    _pengguna = 'tamu';
    _pesanGalat = null;
    _aktif = true;
    notifyListeners();
  }

  bool get tamu => _peran == Peran.tamu;

  /// Guest mencoba memulai rakitan: sesi guest ditutup dan layar masuk dibuka.
  /// Tombol guest sudah tidak ada di layar masuk, jadi tidak bisa berputar balik.
  void tolakTamu(String yangDiminta) {
    _peran = Peran.tamu;
    _nama = '';
    _pengguna = '';
    _aktif = false;
    _pesanGalat = 'Masuk dulu untuk $yangDiminta. Akun guest hanya bisa melihat '
        'beranda dan profil.';
    notifyListeners();
  }

  void keluar() {
    _peran = Peran.tamu;
    _nama = '';
    _pengguna = '';
    _pesanGalat = null;
    _aktif = false;
    notifyListeners();
  }
}
