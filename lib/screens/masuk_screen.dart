import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/design_tokens.dart';
import '../widgets/mascot_bubble.dart';
import '../widgets/pressable.dart';
import 'daftar_screen.dart';

/// Layar masuk. Tidak menampilkan kredensial apa pun di layar.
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

  Future<void> _bukaDaftar() async {
    final pengguna = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const DaftarScreen()));
    if (pengguna != null && mounted) {
      _nama.text = pengguna;
      _sandi.clear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    // ------------------------------------------------- logo
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: RgColors.gradientPrimary,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                            boxShadow: AppShadows.glowPrimary,
                          ),
                          child: Icon(
                            Icons.grid_view_rounded,
                            color: RgColors.onAccent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: RgSpace.s3),
                        Text(
                          'RIGCRAFT',
                          style: RgType.overline.copyWith(
                            color: RgColors.textPrimary,
                            letterSpacing: 2.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: RgSpace.s5),

                    // ------------------------------------------------- kartu
                    Container(
                      padding: const EdgeInsets.fromLTRB(
                        RgSpace.s4 + 2,
                        RgSpace.s4 + 4,
                        RgSpace.s4 + 2,
                        RgSpace.s4 + 2,
                      ),
                      decoration: BoxDecoration(
                        color: RgColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        boxShadow: AppShadows.card,
                        border: Border.all(color: RgColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Masuk ke bengkel.',
                                      style: RgType.title.copyWith(
                                        fontSize: 22,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Susun rakitan, periksa kecocokan, dan '
                                      'kelola katalog.',
                                      style: RgType.caption,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 56,
                                height: 56,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: RgColors.accentTint,
                                  shape: BoxShape.circle,
                                ),
                                child: const MaskotRigCraft(ukuran: 46),
                              ),
                            ],
                          ),
                          const SizedBox(height: RgSpace.s5),

                          Text('Nama pengguna', style: RgType.label),
                          const SizedBox(height: RgSpace.s2),
                          TextFormField(
                            controller: _nama,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            enableSuggestions: false,
                            decoration: const InputDecoration(
                              hintText: 'mis. budi',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Wajib diisi.'
                                : null,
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
                                tooltip: _lihatSandi
                                    ? 'Sembunyikan sandi'
                                    : 'Lihat sandi',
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
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: RgSpace.s5),
                          FilledButton(
                            onPressed: _kirim,
                            child: const Text('Masuk'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: RgSpace.s4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Belum punya akun?', style: RgType.caption),
                        Pressable(
                          onTap: _bukaDaftar,
                          scale: 0.95,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Text(
                              'Daftar',
                              style: RgType.label.copyWith(
                                color: RgColors.accent,
                              ),
                            ),
                          ),
                        ),
                      ],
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
