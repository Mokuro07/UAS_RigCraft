import '../models/pc_component.dart';

/// Jenis isian pada formulir komponen admin.
enum JenisField { teks, angka, pilihan }

/// Satu baris isian pada formulir tambah/ubah komponen.
///
/// Formulir admin dibangun dari daftar ini, bukan dari delapan layar terpisah,
/// sehingga menambah kolom baru cukup diubah di satu tempat.
class FieldSpec {
  const FieldSpec({
    required this.kunci,
    required this.label,
    required this.jenis,
    this.satuan,
    this.pilihan = const [],
    this.wajib = false,
    this.bantuan,
  });

  final String kunci;
  final String label;
  final JenisField jenis;
  final String? satuan;
  final List<String> pilihan;
  final bool wajib;
  final String? bantuan;

  /// Mengambil nilai kolom ini dari komponen.
  Object? baca(PcComponent c) => switch (kunci) {
        'nama' => c.nama,
        'harga' => c.harga,
        'supportedFormFactors' => c.supportedFormFactors,
        'maxGpuLengthMm' => c.maxGpuLengthMm,
        'maxCoolerHeightMm' => c.maxCoolerHeightMm,
        'supportedRadiator' => c.supportedRadiator,
        'psuFormFactor' => c.psuFormFactor,
        'socketType' => c.socketType,
        'coreCount' => c.coreCount,
        'baseTdpWatt' => c.baseTdpWatt,
        'peakTdpWatt' => c.peakTdpWatt,
        'formFactor' => c.formFactor,
        'ramType' => c.ramType,
        'ramSlots' => c.ramSlots,
        'maxRamSpeed' => c.maxRamSpeed,
        'vramGb' => c.vramGb,
        'tdpWatt' => c.tdpWatt,
        'lengthMm' => c.lengthMm,
        'coolerType' => c.coolerType,
        'maxTdpWatt' => c.maxTdpWatt,
        'heightMm' => c.heightMm,
        'radiatorSize' => c.radiatorSize,
        'capacityGb' => c.capacityGb,
        'speedMhz' => c.speedMhz,
        'modules' => c.modules,
        'readMbps' => c.readMbps,
        'storageInterface' => c.storageInterface,
        'wattage' => c.wattage,
        'efficiency' => c.efficiency,
        _ => null,
      };
}

/// Kolom formulir per jenis komponen. Urutan di sini adalah urutan tampil.
const Map<ComponentType, List<FieldSpec>> fieldPerTipe = {
  ComponentType.casing: [
    FieldSpec(
      kunci: 'supportedFormFactors',
      label: 'Dukungan motherboard',
      jenis: JenisField.teks,
      wajib: true,
      bantuan: 'Pisahkan dengan koma, contoh: ATX,mATX,ITX',
    ),
    FieldSpec(
      kunci: 'maxGpuLengthMm',
      label: 'Panjang GPU maksimum',
      jenis: JenisField.angka,
      satuan: 'mm',
      wajib: true,
    ),
    FieldSpec(
      kunci: 'maxCoolerHeightMm',
      label: 'Tinggi pendingin maksimum',
      jenis: JenisField.angka,
      satuan: 'mm',
      wajib: true,
    ),
    FieldSpec(
      kunci: 'supportedRadiator',
      label: 'Dukungan radiator AIO',
      jenis: JenisField.teks,
      bantuan: 'Pisahkan dengan koma, contoh: 120,240,360',
    ),
    FieldSpec(
      kunci: 'psuFormFactor',
      label: 'Bentuk catu daya',
      jenis: JenisField.pilihan,
      pilihan: ['ATX', 'SFX', 'TFX'],
      wajib: true,
    ),
  ],
  ComponentType.cpu: [
    FieldSpec(
      kunci: 'socketType',
      label: 'Soket',
      jenis: JenisField.pilihan,
      pilihan: ['AM4', 'AM5', 'LGA1700', 'LGA1851'],
      wajib: true,
    ),
    FieldSpec(kunci: 'coreCount', label: 'Jumlah inti', jenis: JenisField.angka, wajib: true),
    FieldSpec(
      kunci: 'baseTdpWatt',
      label: 'Daya panas dasar',
      jenis: JenisField.angka,
      satuan: 'W',
      wajib: true,
    ),
    FieldSpec(
      kunci: 'peakTdpWatt',
      label: 'Daya panas puncak',
      jenis: JenisField.angka,
      satuan: 'W',
      wajib: true,
      bantuan: 'Dipakai memeriksa kemampuan pendingin',
    ),
    FieldSpec(
      kunci: 'ramType',
      label: 'Jenis memori',
      jenis: JenisField.pilihan,
      pilihan: ['DDR4', 'DDR5'],
      wajib: true,
    ),
    FieldSpec(kunci: 'maxRamSpeed', label: 'Kecepatan memori', jenis: JenisField.angka, satuan: 'MHz'),
  ],
  ComponentType.motherboard: [
    FieldSpec(
      kunci: 'socketType',
      label: 'Soket',
      jenis: JenisField.pilihan,
      pilihan: ['AM4', 'AM5', 'LGA1700', 'LGA1851'],
      wajib: true,
    ),
    FieldSpec(
      kunci: 'formFactor',
      label: 'Ukuran papan',
      jenis: JenisField.pilihan,
      pilihan: ['ATX', 'mATX', 'ITX'],
      wajib: true,
    ),
    FieldSpec(
      kunci: 'ramType',
      label: 'Jenis memori',
      jenis: JenisField.pilihan,
      pilihan: ['DDR4', 'DDR5'],
      wajib: true,
    ),
    FieldSpec(kunci: 'ramSlots', label: 'Slot memori', jenis: JenisField.angka, wajib: true),
    FieldSpec(kunci: 'maxRamSpeed', label: 'Kecepatan memori', jenis: JenisField.angka, satuan: 'MHz'),
  ],
  ComponentType.gpu: [
    FieldSpec(kunci: 'vramGb', label: 'Memori grafis', jenis: JenisField.angka, satuan: 'GB', wajib: true),
    FieldSpec(
      kunci: 'tdpWatt',
      label: 'Daya panas',
      jenis: JenisField.angka,
      satuan: 'W',
      wajib: true,
    ),
    FieldSpec(
      kunci: 'lengthMm',
      label: 'Panjang kartu',
      jenis: JenisField.angka,
      satuan: 'mm',
      wajib: true,
    ),
  ],
  ComponentType.cooler: [
    FieldSpec(
      kunci: 'coolerType',
      label: 'Jenis pendingin',
      jenis: JenisField.pilihan,
      pilihan: ['Udara', 'AIO'],
      wajib: true,
    ),
    FieldSpec(
      kunci: 'maxTdpWatt',
      label: 'Mampu mendinginkan',
      jenis: JenisField.angka,
      satuan: 'W',
      wajib: true,
    ),
    FieldSpec(
      kunci: 'heightMm',
      label: 'Tinggi',
      jenis: JenisField.angka,
      satuan: 'mm',
      wajib: true,
      bantuan: 'Untuk AIO, isi tinggi blok pompa',
    ),
    FieldSpec(
      kunci: 'radiatorSize',
      label: 'Ukuran radiator',
      jenis: JenisField.pilihan,
      pilihan: ['120', '240', '280', '360'],
      bantuan: 'Hanya untuk pendingin AIO',
    ),
  ],
  ComponentType.ram: [
    FieldSpec(
      kunci: 'ramType',
      label: 'Jenis memori',
      jenis: JenisField.pilihan,
      pilihan: ['DDR4', 'DDR5'],
      wajib: true,
    ),
    FieldSpec(kunci: 'capacityGb', label: 'Kapasitas', jenis: JenisField.angka, satuan: 'GB', wajib: true),
    FieldSpec(kunci: 'speedMhz', label: 'Kecepatan', jenis: JenisField.angka, satuan: 'MHz', wajib: true),
    FieldSpec(kunci: 'modules', label: 'Jumlah keping', jenis: JenisField.angka, wajib: true),
  ],
  ComponentType.storage: [
    FieldSpec(kunci: 'capacityGb', label: 'Kapasitas', jenis: JenisField.angka, satuan: 'GB', wajib: true),
    FieldSpec(kunci: 'readMbps', label: 'Baca berurutan', jenis: JenisField.angka, satuan: 'MB/s', wajib: true),
    FieldSpec(
      kunci: 'storageInterface',
      label: 'Antarmuka',
      jenis: JenisField.pilihan,
      pilihan: ['NVMe Gen4 x4', 'NVMe Gen5 x4', 'NVMe Gen3 x4', 'SATA III'],
      wajib: true,
    ),
  ],
  ComponentType.psu: [
    FieldSpec(kunci: 'wattage', label: 'Daya', jenis: JenisField.angka, satuan: 'W', wajib: true),
    FieldSpec(
      kunci: 'efficiency',
      label: 'Efisiensi',
      jenis: JenisField.pilihan,
      pilihan: ['80+ White', '80+ Bronze', '80+ Gold', '80+ Platinum', '80+ Titanium'],
      wajib: true,
    ),
    FieldSpec(
      kunci: 'psuFormFactor',
      label: 'Bentuk',
      jenis: JenisField.pilihan,
      pilihan: ['ATX', 'SFX', 'TFX'],
      wajib: true,
    ),
  ],
};

/// Field bersama di awal setiap formulir.
const List<FieldSpec> fieldUmum = [
  FieldSpec(kunci: 'nama', label: 'Nama komponen', jenis: JenisField.teks, wajib: true),
  FieldSpec(kunci: 'harga', label: 'Harga', jenis: JenisField.angka, satuan: 'Rp', wajib: true),
];

/// Menyusun [PcComponent] dari isian formulir.
///
/// Nilai mentah dikirim lewat [PcComponent.fromJson] supaya penguraian tipe
/// (teks ke angka, kolom kosong menjadi null) hanya ditulis di satu tempat.
PcComponent bangunKomponen({
  required ComponentType tipe,
  required String id,
  required Map<String, String> nilai,
  String? imageAsset,
}) {
  final json = <String, dynamic>{
    'id': id,
    'type': tipe.name,
    'imageAsset': ?imageAsset,
  };
  for (final f in [...fieldUmum, ...fieldPerTipe[tipe]!]) {
    final v = nilai[f.kunci]?.trim() ?? '';
    if (v.isEmpty) continue;
    json[f.kunci] = v;
  }
  return PcComponent.fromJson(json);
}

/// Memeriksa isian wajib. Mengembalikan pesan galat per kolom.
Map<String, String> validasiIsian(
  ComponentType tipe,
  Map<String, String> nilai,
) {
  final galat = <String, String>{};
  for (final f in [...fieldUmum, ...fieldPerTipe[tipe]!]) {
    final v = nilai[f.kunci]?.trim() ?? '';
    if (f.wajib && v.isEmpty) {
      galat[f.kunci] = '${f.label} wajib diisi.';
      continue;
    }
    if (v.isEmpty) continue;
    if (f.jenis == JenisField.angka) {
      final n = int.tryParse(v);
      if (n == null || n <= 0) {
        galat[f.kunci] = '${f.label} harus angka lebih dari nol.';
      }
    }
  }
  return galat;
}

