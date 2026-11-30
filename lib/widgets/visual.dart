import 'package:flutter/material.dart';

import '../models/constraint_result.dart';
import '../models/pc_component.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';

/// Ikon pengganti bila berkas gambar komponen tidak ditemukan.
IconData ikonTipe(ComponentType t) => switch (t) {
  ComponentType.casing => Icons.inventory_2_outlined,
  ComponentType.cpu => Icons.memory,
  ComponentType.motherboard => Icons.developer_board_outlined,
  ComponentType.gpu => Icons.videogame_asset_outlined,
  ComponentType.cooler => Icons.ac_unit,
  ComponentType.ram => Icons.memory_outlined,
  ComponentType.storage => Icons.storage,
  ComponentType.psu => Icons.bolt_outlined,
};

/// Foto komponen di atas pelat kertas.
///
/// Foto dari katalog hampir selalu berlatar putih; pelat kertas membuatnya
/// menyatu tanpa perlu menghapus latar satu per satu.
class GambarKomponen extends StatelessWidget {
  const GambarKomponen({
    super.key,
    required this.komponen,
    this.ukuran = RgSize.photoPlate,
    this.radius = RgRadius.sm,
    this.padding = 4,
    this.latar,
    this.fit = BoxFit.contain,
    this.garis,
  });

  final PcComponent komponen;
  final double ukuran;
  final double radius;
  final double padding;

  /// Latar pelat; null = paper (putih). Set ke surfaceRaised bila foto
  /// berlatar putih menempel pada kartu putih supaya tetap terbaca sebagai
  /// ubin.
  final Color? latar;

  /// contain (bawaan) atau cover untuk thumbnail kecil.
  final BoxFit fit;

  /// Garis tepi tipis; null = tanpa garis.
  final Color? garis;

  Widget _dariBerkas(String? jalur) => jalur == null
      ? _pengganti()
      : Image.asset(jalur, fit: fit, errorBuilder: (_, _, _) => _pengganti());

  @override
  Widget build(BuildContext context) {
    final alamat = komponen.imageUrl;
    final jalur = komponen.imageAsset;
    return SizedBox(
      width: ukuran,
      height: ukuran,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: latar ?? RgColors.paper,
          borderRadius: BorderRadius.circular(radius),
          border: garis == null ? null : Border.all(color: garis!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: alamat != null && alamat.isNotEmpty
                ? Image.network(
                    alamat,
                    fit: fit,
                    errorBuilder: (_, _, _) => _dariBerkas(jalur),
                    loadingBuilder: (_, anak, progres) =>
                        progres == null ? anak : _pengganti(),
                  )
                : _dariBerkas(jalur),
          ),
        ),
      ),
    );
  }

  Widget _pengganti() => Center(
    child: Icon(
      ikonTipe(komponen.type),
      size: ukuran * 0.4,
      color: RgColors.textSecondary,
    ),
  );
}

/// Warna dan ikon untuk satu status kecocokan.
({Color warna, IconData ikon, String label}) _gayaStatus(CompatStatus s) =>
    switch (s) {
      CompatStatus.kompatibel => (
        warna: RgColors.success,
        ikon: Icons.check,
        label: 'Cocok',
      ),
      CompatStatus.terpilih => (
        warna: RgColors.accent,
        ikon: Icons.radio_button_checked,
        label: 'Dipilih',
      ),
      CompatStatus.peringatan => (
        warna: RgColors.warning,
        ikon: Icons.warning_amber,
        label: 'Perhatian',
      ),
      CompatStatus.tidakKompatibel => (
        warna: RgColors.danger,
        ikon: Icons.close,
        label: 'Tidak cocok',
      ),
    };

/// Status ringkas di dalam kartu: ikon + teks, tanpa latar.
class StatusInline extends StatelessWidget {
  const StatusInline({super.key, required this.status});
  final CompatStatus status;

  @override
  Widget build(BuildContext context) {
    final g = _gayaStatus(status);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(g.ikon, size: RgSize.iconSm, color: g.warna),
        const SizedBox(width: 4),
        Text(
          g.label,
          style: RgType.micro.copyWith(
            color: g.warna,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Strip status penuh dengan batang tepi kiri 3 px.
///
/// Status tidak pernah berupa pil berwarna penuh supaya informasinya tetap
/// terbaca tanpa warna (WCAG 1.4.1).
class StripStatus extends StatelessWidget {
  const StripStatus({
    super.key,
    required this.status,
    required this.judul,
    required this.keterangan,
  });

  final CompatStatus status;
  final String judul;
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    final g = _gayaStatus(status);
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        color: RgColors.surface,
        borderRadius: BorderRadius.circular(RgRadius.sm),
        border: Border.all(color: RgColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Container(width: RgSize.statusBarEdge, color: g.warna),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(g.ikon, size: RgSize.iconMd, color: g.warna),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(judul, style: RgType.label),
                        const SizedBox(height: 2),
                        Text(keterangan, style: RgType.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Meter kebutuhan daya: rel + teks angka mono.
class MeterDaya extends StatelessWidget {
  const MeterDaya({super.key, required this.dipakai, required this.kapasitas});

  final int dipakai;
  final int kapasitas;

  @override
  Widget build(BuildContext context) {
    final rasio = kapasitas == 0 ? 0.0 : (dipakai / kapasitas).clamp(0.0, 1.2);
    final warna = rasio <= 0.8
        ? RgColors.success
        : (rasio <= 0.95 ? RgColors.warning : RgColors.danger);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Kebutuhan daya', style: RgType.caption)),
            Text(
              '$dipakai W / $kapasitas W',
              style: RgType.numeric.copyWith(color: warna),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(RgRadius.pill),
          child: LinearProgressIndicator(
            value: rasio.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: RgColors.surfaceRaised,
            valueColor: AlwaysStoppedAnimation<Color>(warna),
          ),
        ),
      ],
    );
  }
}

/// Lencana status stok: Tersedia, PO, atau Habis.
class LencanaStok extends StatelessWidget {
  const LencanaStok({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (warna, tint) = switch (status.toLowerCase()) {
      'habis' => (RgColors.danger, RgColors.dangerTint),
      'po' => (RgColors.warning, RgColors.warningTint),
      _ => (RgColors.success, RgColors.successTint),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(RgRadius.xs),
        border: Border.all(color: warna.withValues(alpha: 0.55)),
      ),
      child: Text(
        status,
        style: RgType.micro.copyWith(color: warna, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Penanda bahwa kartu bisa diketuk untuk melihat spesifikasi lengkap.
class LabelDetail extends StatelessWidget {
  const LabelDetail({super.key, this.teks = 'Detail spesifikasi'});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          teks,
          style: RgType.micro.copyWith(
            color: RgColors.accent,
            decoration: TextDecoration.underline,
            decorationColor: RgColors.accent,
          ),
        ),
        Icon(Icons.chevron_right, size: 14, color: RgColors.accent),
      ],
    );
  }
}

/// Kartu komponen pada daftar pemilihan (spesifikasi §8.1).
class KartuKomponen extends StatelessWidget {
  const KartuKomponen({
    super.key,
    required this.komponen,
    required this.status,
    required this.terpilih,
    required this.onTap,
    this.onLihatAlasan,
    this.onKetukStatus,
    this.onDetail,
  });

  final PcComponent komponen;
  final ConstraintResult status;
  final bool terpilih;
  final VoidCallback onTap;
  final VoidCallback? onDetail;
  final VoidCallback? onLihatAlasan;

  /// Mengetuk lencana status membuka penjelasan, tanpa memilih komponen.
  final VoidCallback? onKetukStatus;

  @override
  Widget build(BuildContext context) {
    final boleh = status.bolehDipilih;
    return Semantics(
      button: true,
      selected: terpilih,
      label:
          '${komponen.nama}, ${Fmt.rupiah(komponen.harga)}, '
          '${_gayaStatus(status.status).label}',
      child: Material(
        color: terpilih ? RgColors.surfaceRaised : RgColors.surface,
        borderRadius: BorderRadius.circular(RgRadius.sm),
        child: InkWell(
          onTap: boleh ? onTap : onLihatAlasan,
          borderRadius: BorderRadius.circular(RgRadius.sm),
          splashColor: RgColors.ripple,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: RgSize.componentCardMin,
            ),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(RgRadius.sm),
              border: Border.all(
                color: terpilih ? RgColors.accent : RgColors.border,
                width: terpilih ? 1.5 : 1,
              ),
            ),
            child: Opacity(
              opacity: boleh ? 1 : 0.55,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GambarKomponen(komponen: komponen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                komponen.nama,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: RgType.subtitle.copyWith(fontSize: 15),
                              ),
                            ),
                            if (terpilih)
                              Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: Icon(
                                  Icons.radio_button_checked,
                                  size: RgSize.iconSm,
                                  color: RgColors.accent,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          komponen.specRingkas.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RgType.caption,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                Fmt.rupiah(komponen.harga),
                                style: RgType.numeric,
                              ),
                            ),
                            if (onKetukStatus != null &&
                                status.status != CompatStatus.kompatibel)
                              InkWell(
                                onTap: onKetukStatus,
                                borderRadius: BorderRadius.circular(
                                  RgRadius.xs,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                    vertical: 2,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      StatusInline(status: status.status),
                                      Icon(
                                        Icons.info_outline,
                                        size: 12,
                                        color: RgColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              StatusInline(status: status.status),
                          ],
                        ),
                        if (onDetail != null) ...[
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: onDetail,
                            borderRadius: BorderRadius.circular(RgRadius.xs),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 2),
                              child: LabelDetail(),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Judul bagian: nomor mono, label huruf besar, garis memanjang ke kanan.
class JudulBagian extends StatelessWidget {
  const JudulBagian(this.teks, {super.key, this.nomor, this.aksi});

  final String teks;
  final String? nomor;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: RgSpace.s3),
      child: Row(
        children: [
          if (nomor != null) ...[
            Text(
              nomor!,
              style: RgType.overline.copyWith(color: RgColors.accent),
            ),
            const SizedBox(width: 6),
            Text('—', style: RgType.overline),
            const SizedBox(width: 6),
          ],
          Text(teks.toUpperCase(), style: RgType.overline),
          const Spacer(),
          ?aksi,
        ],
      ),
    );
  }
}

/// Tampilan saat daftar kosong atau pencarian tidak menemukan hasil.
class KeadaanKosong extends StatelessWidget {
  const KeadaanKosong({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.aksi,
  });

  final IconData ikon;
  final String judul;
  final String pesan;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(RgSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 40, color: RgColors.textDisabled),
            const SizedBox(height: RgSpace.s4),
            Text(
              judul.toUpperCase(),
              style: RgType.overline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: RgSpace.s2),
            Text(pesan, style: RgType.caption, textAlign: TextAlign.center),
            if (aksi != null) ...[const SizedBox(height: RgSpace.s4), aksi!],
          ],
        ),
      ),
    );
  }
}

/// Kartu statistik dasbor admin (spesifikasi §8.10).
class KartuStatistik extends StatelessWidget {
  const KartuStatistik({
    super.key,
    required this.label,
    required this.nilai,
    required this.keterangan,
    this.sorot,
  });

  final String label;
  final String nilai;
  final String keterangan;
  final Color? sorot;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RgColors.surface,
        borderRadius: BorderRadius.circular(RgRadius.sm),
        border: Border.all(color: RgColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: sorot == null
              ? null
              : Border(
                  left: BorderSide(color: sorot!, width: RgSize.statusBarEdge),
                ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(RgSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (sorot != null) ...[
                    Icon(Icons.warning_amber, size: 14, color: sorot),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label.toUpperCase(),
                      style: RgType.overline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: RgSpace.s2),
              Text(nilai, style: RgType.numericLg, textAlign: TextAlign.center),
              const SizedBox(height: 2),
              Text(
                keterangan,
                style: RgType.caption,
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak pemberitahuan dengan batang tepi berwarna.
class KotakPesan extends StatelessWidget {
  const KotakPesan({
    super.key,
    required this.pesan,
    this.jenis = JenisPesan.info,
  });

  final String pesan;
  final JenisPesan jenis;

  @override
  Widget build(BuildContext context) {
    final (Color warna, IconData ikon) = switch (jenis) {
      JenisPesan.info => (RgColors.accent, Icons.info_outline),
      JenisPesan.sukses => (RgColors.success, Icons.check_circle_outline),
      JenisPesan.peringatan => (RgColors.warning, Icons.warning_amber),
      JenisPesan.bahaya => (RgColors.danger, Icons.error_outline),
    };
    return Container(
      decoration: BoxDecoration(
        color: RgColors.surface,
        borderRadius: BorderRadius.circular(RgRadius.sm),
        border: Border.all(color: RgColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: warna, width: RgSize.statusBarEdge),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(RgSpace.s3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon, size: RgSize.iconSm, color: warna),
              const SizedBox(width: 8),
              Expanded(child: Text(pesan, style: RgType.caption)),
            ],
          ),
        ),
      ),
    );
  }
}

enum JenisPesan { info, sukses, peringatan, bahaya }

/// Chip saring yang dipakai di semua layar.
///
/// Teks diletakkan di dalam [Center] dengan `widthFactor: 1` supaya benar-benar
/// berada di tengah kotak tanpa memaksa chip melebar memenuhi induk. Memakai
/// `alignment` pada Container akan membuat chip selebar layar; membiarkannya
/// tanpa perataan membuat teks menempel di atas.
class ChipSaring extends StatelessWidget {
  const ChipSaring({
    super.key,
    required this.label,
    required this.aktif,
    required this.onTap,
    this.ikon,
    this.aktifTerang = false,
  });

  final String label;
  final bool aktif;

  /// Null membuat chip tidak dapat ditekan (mis. jenis komponen saat menyunting).
  final VoidCallback? onTap;
  final IconData? ikon;

  /// Benar bila chip aktif memakai latar aksen penuh (bukan hanya garis).
  final bool aktifTerang;

  @override
  Widget build(BuildContext context) {
    final latar = aktif
        ? (aktifTerang ? RgColors.accent : RgColors.surfaceRaised)
        : Colors.transparent;
    final teks = aktif
        ? (aktifTerang ? RgColors.onAccent : RgColors.textPrimary)
        : RgColors.textSecondary;

    return Semantics(
      selected: aktif,
      button: true,
      child: Material(
        color: latar,
        borderRadius: BorderRadius.circular(RgRadius.xs),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(RgRadius.xs),
          splashColor: RgColors.ripple,
          child: Container(
            height: RgSize.chipHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(RgRadius.xs),
              border: Border.all(
                color: aktif
                    ? (aktifTerang ? RgColors.accent : RgColors.accent)
                    : RgColors.borderStrong,
                width: aktif ? 1.5 : 1,
              ),
            ),
            child: Center(
              widthFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ikon != null) ...[
                    Icon(ikon, size: 13, color: teks),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    label,
                    maxLines: 1,
                    style: RgType.label.copyWith(color: teks),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris label dan nilai dengan titik penuntun, seperti daftar isi manual.
/// Baris label-nilai dua kolom. Label memakai lebar tetap supaya seluruh nilai
/// mulai pada posisi x yang sama; nilai yang panjang turun ke baris baru di
/// dalam kolomnya sendiri, bukan mendorong label.
class BarisSpesifikasi extends StatelessWidget {
  const BarisSpesifikasi({
    super.key,
    required this.label,
    required this.nilai,
    this.lebarLabel = 138,
  });

  final String label;
  final String nilai;
  final double lebarLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: lebarLabel,
            child: Text(
              label,
              style: RgType.caption.copyWith(color: RgColors.textSecondary),
            ),
          ),
          const SizedBox(width: RgSpace.s3),
          Expanded(
            child: Text(nilai, style: RgType.body, textAlign: TextAlign.left),
          ),
        ],
      ),
    );
  }
}

class BarisTitik extends StatelessWidget {
  const BarisTitik({
    super.key,
    required this.label,
    required this.nilai,
    this.warna,
  });

  final String label;
  final String nilai;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(child: Text(label, style: RgType.caption)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: LayoutBuilder(
                builder: (context, c) {
                  final lebar = c.maxWidth;
                  final n = (lebar / 5).floor().clamp(0, 200);
                  return Text(
                    '.' * n,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: RgType.caption.copyWith(
                      color: RgColors.border,
                      letterSpacing: 1,
                    ),
                  );
                },
              ),
            ),
          ),
          Text(nilai, style: RgType.numeric.copyWith(color: warna)),
        ],
      ),
    );
  }
}
