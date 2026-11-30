import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/design_tokens.dart';

/// Pendaftaran akun baru. Mengembalikan nama pengguna lewat Navigator.pop
/// supaya layar masuk bisa mengisinya otomatis.
class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _pengguna = TextEditingController();
  final _sandi = TextEditingController();
  final _ulangi = TextEditingController();
  bool _lihat = false;
  bool _memproses = false;
  String? _galat;

  @override
  void dispose() {
    _nama.dispose();
    _pengguna.dispose();
    _sandi.dispose();
    _ulangi.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _memproses = true;
      _galat = null;
    });
    final pesan = await context.read<AuthProvider>().daftar(
      nama: _nama.text,
      pengguna: _pengguna.text,
      sandi: _sandi.text,
      ulangiSandi: _ulangi.text,
    );
    if (!mounted) return;
    setState(() => _memproses = false);
    if (pesan != null) {
      setState(() => _galat = pesan);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Akun dibuat. Silakan masuk.')),
    );
    Navigator.of(context).pop(_pengguna.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Daftar akun'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(RgSpace.s5),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Buat akun baru.', style: RgType.title),
                    const SizedBox(height: RgSpace.s2),
                    Text(
                      'Akun disimpan di perangkat ini. Tidak ada data yang '
                      'dikirim ke mana pun.',
                      style: RgType.caption,
                    ),
                    const SizedBox(height: RgSpace.s5),
                    Text('Nama lengkap', style: RgType.label),
                    const SizedBox(height: RgSpace.s2),
                    TextFormField(
                      controller: _nama,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(hintText: 'Nama kamu'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Wajib diisi.'
                          : null,
                    ),
                    const SizedBox(height: RgSpace.s4),
                    Text('Nama pengguna', style: RgType.label),
                    const SizedBox(height: RgSpace.s2),
                    TextFormField(
                      controller: _pengguna,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(
                        hintText: 'Tanpa spasi',
                        helperText: 'Minimal 3 karakter, dipakai untuk masuk.',
                      ),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return 'Wajib diisi.';
                        if (t.length < 3) return 'Minimal 3 karakter.';
                        if (t.contains(' ')) return 'Tidak boleh ada spasi.';
                        return null;
                      },
                    ),
                    const SizedBox(height: RgSpace.s4),
                    Text('Kata sandi', style: RgType.label),
                    const SizedBox(height: RgSpace.s2),
                    TextFormField(
                      controller: _sandi,
                      obscureText: !_lihat,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: '••••••',
                        helperText: 'Minimal 6 karakter.',
                        suffixIcon: IconButton(
                          tooltip: _lihat ? 'Sembunyikan sandi' : 'Lihat sandi',
                          icon: Icon(
                            _lihat
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: RgSize.iconMd,
                          ),
                          onPressed: () => setState(() => _lihat = !_lihat),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi.';
                        if (v.length < 6) return 'Minimal 6 karakter.';
                        return null;
                      },
                    ),
                    const SizedBox(height: RgSpace.s4),
                    Text('Ulangi kata sandi', style: RgType.label),
                    const SizedBox(height: RgSpace.s2),
                    TextFormField(
                      controller: _ulangi,
                      obscureText: !_lihat,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _kirim(),
                      decoration: const InputDecoration(hintText: '••••••'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi.';
                        if (v != _sandi.text) {
                          return 'Tidak sama dengan di atas.';
                        }
                        return null;
                      },
                    ),
                    if (_galat != null) ...[
                      const SizedBox(height: RgSpace.s3),
                      Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 16,
                            color: RgColors.danger,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _galat!,
                              style: RgType.caption.copyWith(
                                color: RgColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: RgSpace.s5),
                    FilledButton(
                      onPressed: _memproses ? null : _kirim,
                      child: _memproses
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Buat akun'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
