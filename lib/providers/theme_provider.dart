import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/design_tokens.dart';

/// Mode tampilan aplikasi (terang/gelap), disimpan di perangkat.
///
/// Selain memberi tahu MaterialApp, provider ini menyetel [RgColors.gelap]
/// supaya widget yang menulis token langsung ikut berubah warna.
class TemaProvider extends ChangeNotifier {
  static const String _kunci = 'rigcraft.temaGelap';

  bool _gelap = false;

  bool get gelap => _gelap;
  ThemeMode get mode => _gelap ? ThemeMode.dark : ThemeMode.light;

  TemaProvider() {
    RgColors.gelap = _gelap;
  }

  Future<void> muat() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final v = sp.getBool(_kunci);
      if (v != null && v != _gelap) {
        _gelap = v;
        RgColors.gelap = v;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Tema gagal dimuat: $e');
    }
  }

  Future<void> atur(bool gelap) async {
    if (_gelap == gelap) return;
    _gelap = gelap;
    RgColors.gelap = gelap;
    notifyListeners();
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setBool(_kunci, gelap);
    } catch (e) {
      debugPrint('Tema gagal disimpan: $e');
    }
  }

  Future<void> balik() => atur(!_gelap);
}
