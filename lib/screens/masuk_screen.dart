import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/design_tokens.dart';

/// Layar masuk. Dua peran disediakan: pengguna biasa dan admin.
///
/// Akun contoh ditulis di layar karena aplikasi belum tersambung ke peladen;
/// verifikasinya tetap terpusat di [AuthProvider.masuk].
class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _sandi = TextEditingController();
  bool _lihatSandi = false;

  @override
  void dispose() {
    _nama.dispose();
    _sandi.dispose();
    super.dispose();
  }

  void _kirim() {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    if (!auth.masuk(_nama.text, _sandi.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.pesanGalat ?? 'Gagal masuk.')),
      );
    }
  }

  void _isiCepat(String nama, String sandi) {
    setState(() {
      _nama.text = nama;
      _sandi.text = sandi;
    });
  }

  @override
  Widget build(BuildContext context) {
    final galat = context.select<AuthProvider, String?>((a) => a.pesanGalat);
    return Scaffold(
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
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: RgColors.accent,
                            borderRadius: BorderRadius.circular(RgRadius.sm),
                          ),
                          child: const Icon(Icons.grid_view_rounded,
                              color: RgColors.onAccent, size: 22),
                        ),
                        const SizedBox(width: RgSpace.s3),
                        Text('RIGCRAFT',
                            style: RgType.overline.copyWith(
                              color: RgColors.textPrimary,
                              letterSpacing: 2,
                            )),
                      ],
                    ),
                    const SizedBox(height: RgSpace.s6),
                    Text('Masuk ke bengkel.', style: RgType.display),
                    const SizedBox(height: RgSpace.s2),
                    Text(
                      'Susun rakitan, periksa kecocokan, dan kelola katalog.',
                      style: RgType.caption,
                    ),
                    const SizedBox(height: RgSpace.s6),
                    Text('Nama pengguna', style: RgType.label),
                    const SizedBox(height: RgSpace.s2),
                    TextFormField(
                      controller: _nama,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(hintText: 'user atau admin'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Wajib diisi.' : null,
                    ),
                    const SizedBox(height: RgSpace.s4),
                    Text('Kata sandi', style: RgType.label),
                    const SizedBox(height: RgSpace.s2),
                    TextFormField(
                      controller: _sandi,
                      obscureText: !_lihatSandi,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _kirim(),
                      decoration: InputDecoration(
                        hintText: '••••••',
                        suffixIcon: IconButton(
                          tooltip: _lihatSandi ? 'Sembunyikan sandi' : 'Lihat sandi',
                          icon: Icon(
                            _lihatSandi
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: RgSize.iconMd,
                          ),
                          onPressed: () =>
                              setState(() => _lihatSandi = !_lihatSandi),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Wajib diisi.' : null,
                    ),
                    if (galat != null) ...[
                      const SizedBox(height: RgSpace.s3),
                      Row(
                        children: [
                          const Icon(Icons.error_outline,
                              size: 16, color: RgColors.danger),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              galat,
                              style: RgType.caption
                                  .copyWith(color: RgColors.danger),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: RgSpace.s5),
                    FilledButton(onPressed: _kirim, child: const Text('Masuk')),
                    const SizedBox(height: RgSpace.s3),
                    OutlinedButton(
                      onPressed: () => context.read<AuthProvider>().masukTamu(),
                      child: const Text('Lihat sebagai tamu'),
                    ),
                    const SizedBox(height: RgSpace.s6),
                    const Divider(height: 1),
                    const SizedBox(height: RgSpace.s4),
                    Text('AKUN CONTOH', style: RgType.overline),
                    const SizedBox(height: RgSpace.s2),
                    _AkunContoh(
                      label: 'Pengguna',
                      pengguna: 'user',
                      sandi: 'user123',
                      onPilih: () => _isiCepat('user', 'user123'),
                    ),
                    _AkunContoh(
                      label: 'Admin',
                      pengguna: 'admin',
                      sandi: 'admin123',
                      onPilih: () => _isiCepat('admin', 'admin123'),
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

class _AkunContoh extends StatelessWidget {
  const _AkunContoh({
    required this.label,
    required this.pengguna,
    required this.sandi,
    required this.onPilih,
  });

  final String label;
  final String pengguna;
  final String sandi;
  final VoidCallback onPilih;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPilih,
      borderRadius: BorderRadius.circular(RgRadius.xs),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(child: Text(label, style: RgType.label)),
            Text('$pengguna / $sandi', style: RgType.numeric.copyWith(
              fontSize: 13,
              color: RgColors.textSecondary,
            )),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 14, color: RgColors.accent),
          ],
        ),
      ),
    );
  }
}
