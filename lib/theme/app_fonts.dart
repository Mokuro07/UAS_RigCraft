import 'package:google_fonts/google_fonts.dart';

/// Nama keluarga huruf design system — satu sumber untuk semua widget.
abstract final class AppFonts {
  static const String heading = 'Plus Jakarta Sans';
  static const String body = 'Inter';
  static const String mono = 'JetBrainsMono';
  static const List<String> fallback = ['Roboto', 'Segoe UI', 'sans-serif'];

  /// Rantai cadangan untuk teks yang memuat emoji (mis. sapaan 👋).
  static const List<String> fallbackEmoji = [
    'Segoe UI Emoji',
    'Noto Color Emoji',
    'Apple Color Emoji',
    'Roboto',
    'Segoe UI',
    'sans-serif',
  ];

  /// Memicu unduhan + registrasi keluarga huruf sekali. Dipanggil di `main()`.
  static void muat() {
    GoogleFonts.plusJakartaSans();
    GoogleFonts.inter();
  }
}
