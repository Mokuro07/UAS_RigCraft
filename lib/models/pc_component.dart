/// Jenis komponen. Delapan nilai ini sejajar dengan delapan tabel pada ERD
/// (Gambar 3.4) dan delapan tabel SQLite pada skema.sql.
enum ComponentType {
  casing, cpu, motherboard, gpu, cooler, ram, storage, psu;

  String get label => switch (this) {
        ComponentType.casing => 'Casing',
        ComponentType.cpu => 'Prosesor',
        ComponentType.motherboard => 'Motherboard',
        ComponentType.gpu => 'Kartu Grafis',
        ComponentType.cooler => 'Pendingin CPU',
        ComponentType.ram => 'Memori',
        ComponentType.storage => 'Penyimpanan',
        ComponentType.psu => 'PSU',
      };

  static ComponentType fromName(String name) => ComponentType.values.firstWhere(
        (e) => e.name == name,
        orElse: () => ComponentType.cpu,
      );
}

/// Entitas komponen tunggal dengan kolom spesifik per jenis bernilai null bila
/// tidak berlaku. Bentuk ini mencerminkan pola tabel terpisah (disjoint entity)
/// pada basis data: kolom bersama ada di semua jenis, kolom teknis hanya terisi
/// pada jenis yang memilikinya.
class PcComponent {
  final ComponentType type;
  final String id;
  final String nama;
  final int harga;

  // casing
  final String? supportedFormFactors;
  final int? maxGpuLengthMm;
  final int? maxCoolerHeightMm;
  final String? supportedRadiator;
  final String? psuFormFactor;

  // cpu / motherboard
  final String? socketType;
  final int? coreCount;
  final int? baseTdpWatt;
  final int? peakTdpWatt;
  final String? formFactor;
  final String? ramType;
  final int? ramSlots;
  final int? maxRamSpeed;

  // gpu
  final int? vramGb;
  final int? tdpWatt;
  final int? lengthMm;

  // cooler
  final String? coolerType;
  final int? maxTdpWatt;
  final int? heightMm;
  final int? radiatorSize;

  // ram / storage
  final int? capacityGb;
  final int? speedMhz;
  final int? modules;
  final int? readMbps;
  final String? storageInterface;

  // psu
  final int? wattage;
  final String? efficiency;

  // generasi PCIe: motherboard punya dua jalur terpisah, GPU dan SSD
  final int? pcieGenGpu;
  final int? pcieGenSsd;
  final int? pcieVersion; // pada kartu grafis
  final int? pcieGen; // pada penyimpanan

  // performa terukur, dipakai aturan keseimbangan prosesor dan kartu grafis
  final int? tierGaming; // 1-10, skala sama untuk CPU dan GPU
  final double? tierPersen; // posisi relatif terhadap part tercepat
  final int? skorSingle; // Cinebench R23 single-core
  final int? skorMulti; // Cinebench R23 multi-core
  final int? skorTimeSpy; // 3DMark Time Spy Graphics

  // pendingin
  final int? heatpipeCount;
  final String? material;
  final int? fanCount;
  final int? dayaSerapWatt;

  final String? kategoriId;
  final String? imageAsset;

  /// Alamat foto yang diisi admin. Dipakai lebih dulu daripada berkas bawaan.
  final String? imageUrl;

  /// Asal angka harga: "dataset" bila diambil langsung dari baris dataset,
  /// "median-kategori" bila memakai median kategori. Dipakai layar Sumber Data
  /// supaya aplikasi tidak menyajikan estimasi seolah harga pasar.
  final String? hargaSumber;

  /// Status stok di toko: "Tersedia", "PO", atau "Habis".
  final String ketersediaan;

  /// Spesifikasi teknis lengkap, urutan kolom dipertahankan seperti di berkas.
  /// Kunci sudah berupa label yang enak dibaca, mis. "CAS latency".
  final Map<String, String> spesifikasiLengkap;

  const PcComponent({
    required this.type,
    required this.id,
    required this.nama,
    required this.harga,
    this.supportedFormFactors,
    this.maxGpuLengthMm,
    this.maxCoolerHeightMm,
    this.supportedRadiator,
    this.psuFormFactor,
    this.socketType,
    this.coreCount,
    this.baseTdpWatt,
    this.peakTdpWatt,
    this.formFactor,
    this.ramType,
    this.ramSlots,
    this.maxRamSpeed,
    this.vramGb,
    this.tdpWatt,
    this.lengthMm,
    this.coolerType,
    this.maxTdpWatt,
    this.heightMm,
    this.radiatorSize,
    this.capacityGb,
    this.speedMhz,
    this.modules,
    this.readMbps,
    this.storageInterface,
    this.wattage,
    this.efficiency,
    this.kategoriId,
    this.imageAsset,
    this.imageUrl,
    this.hargaSumber,
    this.pcieGenGpu,
    this.pcieGenSsd,
    this.pcieVersion,
    this.pcieGen,
    this.tierGaming,
    this.tierPersen,
    this.skorSingle,
    this.skorMulti,
    this.skorTimeSpy,
    this.heatpipeCount,
    this.material,
    this.fanCount,
    this.dayaSerapWatt,
    this.ketersediaan = 'Tersedia',
    this.spesifikasiLengkap = const {},
  });

  List<String> get formFactors =>
      (supportedFormFactors ?? '').split(',').where((e) => e.isNotEmpty).toList();

  List<int> get radiators => (supportedRadiator ?? '')
      .split(',')
      .where((e) => e.isNotEmpty)
      .map(int.parse)
      .toList();

  /// Pendingin udara dikenali dari beberapa penulisan: "AIR" (kode lama),
  /// "Udara" (data katalog), atau "Air". Tanpa ini, pendingin udara salah
  /// diperiksa sebagai pendingin cairan dan selalu ditolak.
  bool get pendinginUdara {
    final t = (coolerType ?? '').trim().toLowerCase();
    return t == 'air' || t == 'udara';
  }

  /// Spesifikasi kunci untuk ditampilkan pada kartu komponen.
  List<String> get specRingkas => switch (type) {
        ComponentType.casing => [
            ?supportedFormFactors,
            if (maxGpuLengthMm != null) 'GPU maks $maxGpuLengthMm mm',
            if (maxCoolerHeightMm != null) 'Cooler maks $maxCoolerHeightMm mm',
            ?supportedRadiator == null ? null : 'AIO $supportedRadiator mm',
          ],
        ComponentType.cpu => [
            ?socketType,
            if (coreCount != null) '$coreCount inti',
            if (peakTdpWatt != null) 'TDP puncak $peakTdpWatt W',
          ],
        ComponentType.motherboard => [
            ?socketType,
            ?formFactor,
            ?ramType,
          ],
        ComponentType.gpu => [
            if (vramGb != null) '$vramGb GB',
            if (lengthMm != null) '$lengthMm mm',
            if (tdpWatt != null) '$tdpWatt W',
          ],
        ComponentType.cooler => [
            ?coolerType,
            if (maxTdpWatt != null) 'hingga $maxTdpWatt W',
            if (heightMm != null) 'tinggi $heightMm mm',
            if (radiatorSize != null) 'radiator $radiatorSize mm',
          ],
        ComponentType.ram => [
            ?ramType,
            if (capacityGb != null) '$capacityGb GB',
            if (speedMhz != null) '$speedMhz MHz',
          ],
        ComponentType.storage => [
            ?storageInterface,
            if (capacityGb != null) '$capacityGb GB',
            if (readMbps != null) '$readMbps MB/s',
          ],
        ComponentType.psu => [
            if (wattage != null) '$wattage W',
            ?efficiency,
            ?psuFormFactor,
          ],
      };

  /// Kalimat pencarian gabungan untuk kotak cari.
  String get teksCari =>
      '$nama ${type.label} ${specRingkas.join(' ')}'.toLowerCase();

  /// Merek untuk saringan. Diambil dari kata pertama nama, dengan pengecualian
  /// merek yang memang terdiri atas dua kata.
  String get merek {
    const duaKata = [
      'be quiet',
      'Cooler Master',
      'Fractal Design',
      'Team Group',
      'Silicon Power',
      'Western Digital',
      'G.Skill',
      'Thermal Grizzly',
      'Arctic Cooling',
    ];
    final n = nama.trim();
    final kecil = n.toLowerCase();
    for (final d in duaKata) {
      if (kecil.startsWith(d.toLowerCase())) return d;
    }
    final kata = n.split(RegExp(r'\s+'));
    return kata.isEmpty ? '' : kata.first;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'nama': nama,
        'harga': harga,
        if (supportedFormFactors != null) 'supportedFormFactors': supportedFormFactors,
        if (maxGpuLengthMm != null) 'maxGpuLengthMm': maxGpuLengthMm,
        if (maxCoolerHeightMm != null) 'maxCoolerHeightMm': maxCoolerHeightMm,
        if (supportedRadiator != null) 'supportedRadiator': supportedRadiator,
        if (psuFormFactor != null) 'psuFormFactor': psuFormFactor,
        if (socketType != null) 'socketType': socketType,
        if (coreCount != null) 'coreCount': coreCount,
        if (baseTdpWatt != null) 'baseTdpWatt': baseTdpWatt,
        if (peakTdpWatt != null) 'peakTdpWatt': peakTdpWatt,
        if (formFactor != null) 'formFactor': formFactor,
        if (ramType != null) 'ramType': ramType,
        if (ramSlots != null) 'ramSlots': ramSlots,
        if (maxRamSpeed != null) 'maxRamSpeed': maxRamSpeed,
        if (vramGb != null) 'vramGb': vramGb,
        if (tdpWatt != null) 'tdpWatt': tdpWatt,
        if (lengthMm != null) 'lengthMm': lengthMm,
        if (coolerType != null) 'coolerType': coolerType,
        if (maxTdpWatt != null) 'maxTdpWatt': maxTdpWatt,
        if (heightMm != null) 'heightMm': heightMm,
        if (radiatorSize != null) 'radiatorSize': radiatorSize,
        if (capacityGb != null) 'capacityGb': capacityGb,
        if (speedMhz != null) 'speedMhz': speedMhz,
        if (modules != null) 'modules': modules,
        if (readMbps != null) 'readMbps': readMbps,
        if (storageInterface != null) 'storageInterface': storageInterface,
        if (wattage != null) 'wattage': wattage,
        if (efficiency != null) 'efficiency': efficiency,
        if (kategoriId != null) 'kategoriId': kategoriId,
        'imageAsset': ?imageAsset,
        if (hargaSumber != null) 'hargaSumber': hargaSumber,
      };

  static int? _i(dynamic v) => switch (v) {
        int() => v,
        num() => v.toInt(),
        String() => int.tryParse(v),
        _ => null,
      };

  static String? _s(dynamic v) => v?.toString();

  factory PcComponent.fromJson(Map<String, dynamic> j) => PcComponent(
        type: ComponentType.fromName(j['type'] as String? ?? 'cpu'),
        id: j['id'] as String,
        nama: j['nama'] as String,
        harga: _i(j['harga']) ?? 0,
        supportedFormFactors: _s(j['supportedFormFactors']),
        maxGpuLengthMm: _i(j['maxGpuLengthMm']),
        maxCoolerHeightMm: _i(j['maxCoolerHeightMm']),
        supportedRadiator: _s(j['supportedRadiator']),
        psuFormFactor: _s(j['psuFormFactor']),
        socketType: _s(j['socketType']),
        coreCount: _i(j['coreCount']),
        baseTdpWatt: _i(j['baseTdpWatt']),
        peakTdpWatt: _i(j['peakTdpWatt']),
        formFactor: _s(j['formFactor']),
        ramType: _s(j['ramType']),
        ramSlots: _i(j['ramSlots']),
        maxRamSpeed: _i(j['maxRamSpeed']),
        vramGb: _i(j['vramGb']),
        tdpWatt: _i(j['tdpWatt']),
        lengthMm: _i(j['lengthMm']),
        coolerType: _s(j['coolerType']),
        maxTdpWatt: _i(j['maxTdpWatt']),
        heightMm: _i(j['heightMm']),
        radiatorSize: _i(j['radiatorSize']),
        capacityGb: _i(j['capacityGb']),
        speedMhz: _i(j['speedMhz']),
        modules: _i(j['modules']),
        readMbps: _i(j['readMbps']),
        storageInterface: _s(j['storageInterface']),
        wattage: _i(j['wattage']),
        efficiency: _s(j['efficiency']),
        kategoriId: _s(j['kategoriId']),
        imageAsset: _s(j['imageAsset']),
        imageUrl: _s(j['imageUrl']),
        hargaSumber: _s(j['hargaSumber']),
        pcieGenGpu: _i(j['pcieGenGpu']),
        pcieGenSsd: _i(j['pcieGenSsd']),
        pcieVersion: _i(j['pcieVersion']),
        pcieGen: _i(j['pcieGen']),
        tierGaming: _i(j['tierGaming']),
        tierPersen: (j['tierPersen'] as num?)?.toDouble(),
        skorSingle: _i(j['skorSingle']),
        skorMulti: _i(j['skorMulti']),
        skorTimeSpy: _i(j['skorTimeSpy']),
        heatpipeCount: _i(j['heatpipeCount']),
        material: _s(j['material']),
        fanCount: _i(j['fanCount']),
        dayaSerapWatt: _i(j['dayaSerapWatt']),
        ketersediaan: _s(j['ketersediaan']) ?? 'Tersedia',
        spesifikasiLengkap: <String, String>{
          for (final e in ((j['spesifikasi'] as Map?) ?? const {}).entries)
            e.key.toString(): (e.value ?? '').toString(),
        },
      );

  /// Menyalin komponen dengan sebagian kolom diganti. Kolom bertipe nullable
  /// yang ingin dikosongkan diisi lewat [kosongkan] agar tetap bisa dibedakan
  /// dari "tidak diubah".
  PcComponent copyWith({
    String? nama,
    int? harga,
    Map<String, Object?> kosongkan = const {},
    String? supportedFormFactors,
    int? maxGpuLengthMm,
    int? maxCoolerHeightMm,
    String? supportedRadiator,
    String? psuFormFactor,
    String? socketType,
    int? coreCount,
    int? baseTdpWatt,
    int? peakTdpWatt,
    String? formFactor,
    String? ramType,
    int? ramSlots,
    int? maxRamSpeed,
    int? vramGb,
    int? tdpWatt,
    int? lengthMm,
    String? coolerType,
    int? maxTdpWatt,
    int? heightMm,
    int? radiatorSize,
    int? capacityGb,
    int? speedMhz,
    int? modules,
    int? readMbps,
    String? storageInterface,
    int? wattage,
    String? efficiency,
    String? imageAsset,
    String? imageUrl,
    int? pcieGenGpu,
    int? pcieGenSsd,
    int? pcieVersion,
    int? pcieGen,
    int? tierGaming,
    double? tierPersen,
    int? skorSingle,
    int? skorMulti,
    int? skorTimeSpy,
    int? heatpipeCount,
    String? material,
    int? fanCount,
    int? dayaSerapWatt,
  }) {
    T? pilih<T>(String kunci, T? baru, T? lama) =>
        kosongkan.containsKey(kunci) ? null : (baru ?? lama);

    return PcComponent(
      type: type,
      id: id,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      supportedFormFactors:
          pilih('supportedFormFactors', supportedFormFactors, this.supportedFormFactors),
      maxGpuLengthMm: pilih('maxGpuLengthMm', maxGpuLengthMm, this.maxGpuLengthMm),
      maxCoolerHeightMm:
          pilih('maxCoolerHeightMm', maxCoolerHeightMm, this.maxCoolerHeightMm),
      supportedRadiator:
          pilih('supportedRadiator', supportedRadiator, this.supportedRadiator),
      psuFormFactor: pilih('psuFormFactor', psuFormFactor, this.psuFormFactor),
      socketType: pilih('socketType', socketType, this.socketType),
      coreCount: pilih('coreCount', coreCount, this.coreCount),
      baseTdpWatt: pilih('baseTdpWatt', baseTdpWatt, this.baseTdpWatt),
      peakTdpWatt: pilih('peakTdpWatt', peakTdpWatt, this.peakTdpWatt),
      formFactor: pilih('formFactor', formFactor, this.formFactor),
      ramType: pilih('ramType', ramType, this.ramType),
      ramSlots: pilih('ramSlots', ramSlots, this.ramSlots),
      maxRamSpeed: pilih('maxRamSpeed', maxRamSpeed, this.maxRamSpeed),
      vramGb: pilih('vramGb', vramGb, this.vramGb),
      tdpWatt: pilih('tdpWatt', tdpWatt, this.tdpWatt),
      lengthMm: pilih('lengthMm', lengthMm, this.lengthMm),
      coolerType: pilih('coolerType', coolerType, this.coolerType),
      maxTdpWatt: pilih('maxTdpWatt', maxTdpWatt, this.maxTdpWatt),
      heightMm: pilih('heightMm', heightMm, this.heightMm),
      radiatorSize: pilih('radiatorSize', radiatorSize, this.radiatorSize),
      capacityGb: pilih('capacityGb', capacityGb, this.capacityGb),
      speedMhz: pilih('speedMhz', speedMhz, this.speedMhz),
      modules: pilih('modules', modules, this.modules),
      readMbps: pilih('readMbps', readMbps, this.readMbps),
      storageInterface:
          pilih('storageInterface', storageInterface, this.storageInterface),
      wattage: pilih('wattage', wattage, this.wattage),
      efficiency: pilih('efficiency', efficiency, this.efficiency),
      kategoriId: kategoriId,
      imageAsset: pilih('imageAsset', imageAsset, this.imageAsset),
      hargaSumber: hargaSumber,
      pcieGenGpu: pcieGenGpu ?? this.pcieGenGpu,
      pcieGenSsd: pcieGenSsd ?? this.pcieGenSsd,
      pcieVersion: pcieVersion ?? this.pcieVersion,
      pcieGen: pcieGen ?? this.pcieGen,
      tierGaming: tierGaming ?? this.tierGaming,
      tierPersen: tierPersen ?? this.tierPersen,
      skorSingle: skorSingle ?? this.skorSingle,
      skorMulti: skorMulti ?? this.skorMulti,
      skorTimeSpy: skorTimeSpy ?? this.skorTimeSpy,
      heatpipeCount: heatpipeCount ?? this.heatpipeCount,
      material: material ?? this.material,
      fanCount: fanCount ?? this.fanCount,
      dayaSerapWatt: dayaSerapWatt ?? this.dayaSerapWatt,
      ketersediaan: ketersediaan,
      spesifikasiLengkap: spesifikasiLengkap,
    );
  }
}

