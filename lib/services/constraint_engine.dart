import '../models/build_config.dart';
import '../models/constraint_result.dart';
import '../models/pc_component.dart';

/// Constraint Engine: tujuh aturan deterministik pada sub-bab 3.6 dokumen
/// perancangan. Seluruh metode bersifat murni (tanpa keadaan internal) sehingga
/// hasilnya dapat diuji langsung pada berkas test.
class ConstraintEngine {
  const ConstraintEngine();

  /// Daya dasar sistem untuk motherboard, memori, penyimpanan, dan kipas.
  static const int dayaDasarWatt = 80;

  /// Batas cadangan daya (headroom) catu daya terhadap daya terpakai.
  ///
  /// Cadangan = (kapasitas - daya terpakai) / daya terpakai. Rentang 20-35
  /// persen adalah sasaran; sampai 50 persen masih wajar untuk ruang upgrade;
  /// di bawah 15 persen dinilai mepet.
  static const double marginMepet = 0.15;
  static const double marginIdealMin = 0.20;
  static const double marginIdealMaks = 0.35;
  static const double marginMaks = 0.50;

  /// Di atas batas ini cadangan daya dinilai mubazir. Kebutuhan 550 W dengan
  /// catu daya 1000 W menyisakan 82 persen, sedangkan 800 W hanya 45 persen
  /// sehingga masih wajar untuk ruang upgrade.
  static const double marginMubazir = 0.80;

  /// Ambang peringatan ruang bebas panjang kartu grafis.
  static const int deltaMm = 15;

  /// Ambang peringatan cadangan termal pendingin.
  static const double epsilon = 1.15;

  // ---------------------------------------------------------------- Aturan 1
  /// kompatibel1(M, C) benar bila form factor motherboard termasuk himpunan
  /// form factor yang didukung casing.
  ConstraintResult periksaFormFactor(PcComponent mb, PcComponent? casing) {
    if (casing == null) return const ConstraintResult(CompatStatus.kompatibel);
    if (casing.formFactors.contains(mb.formFactor)) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    return ConstraintResult(
      CompatStatus.tidakKompatibel,
      alasan: [
        ConstraintReason(
          kode: 'R1',
          pesan: 'Tidak muat di casing',
          terperinci:
              'Motherboard berukuran ${mb.formFactor} tidak dapat dipasang '
              'pada ${casing.nama} yang hanya mendukung '
              '${casing.formFactors.join(", ")}.',
          saran:
              'Pilih motherboard berukuran '
              '${casing.formFactors.join(" atau ")}, atau ganti casing.',
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Aturan 2
  /// kompatibel2(G, C) benar bila panjang kartu grafis tidak melebihi ruang
  /// bebas casing; status peringatan bila ruang sisa lebih kecil dari delta.
  ConstraintResult periksaPanjangGpu(PcComponent gpu, PcComponent? casing) {
    if (casing == null || casing.maxGpuLengthMm == null) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    final int batas = casing.maxGpuLengthMm!;
    final int panjang = gpu.lengthMm ?? 0;
    if (panjang > batas) {
      return ConstraintResult(
        CompatStatus.tidakKompatibel,
        alasan: [
          ConstraintReason(
            kode: 'R2',
            pesan: 'Kepanjangan! ($panjang mm > $batas mm)',
            terperinci:
                'Kartu grafis ${gpu.nama} panjangnya $panjang mm, '
                'sedangkan ruang bebas ${casing.nama} hanya $batas mm.',
            saran: 'Pilih kartu grafis dengan panjang maksimal $batas mm.',
          ),
        ],
      );
    }
    final int ruang = batas - panjang;
    if (ruang < deltaMm) {
      return ConstraintResult(
        CompatStatus.peringatan,
        alasan: [
          ConstraintReason(
            kode: 'R2',
            pesan: 'Ruang tinggal $ruang mm',
            terperinci:
                'Kartu grafis masih masuk, tetapi sisa ruang hanya $ruang mm '
                'sehingga penataan kabel akan rapat.',
            saran: 'Pertimbangkan kartu grafis yang sedikit lebih pendek.',
            fatal: false,
          ),
        ],
      );
    }
    return const ConstraintResult(CompatStatus.kompatibel);
  }

  // ---------------------------------------------------------------- Aturan 3
  /// kompatibel3(M, P) benar bila soket motherboard sama dengan soket prosesor.
  ConstraintResult periksaSoket(PcComponent mb, PcComponent? cpu) {
    if (cpu == null) return const ConstraintResult(CompatStatus.kompatibel);
    if (mb.socketType == cpu.socketType) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    return ConstraintResult(
      CompatStatus.tidakKompatibel,
      alasan: [
        ConstraintReason(
          kode: 'R3',
          pesan: 'Soket beda',
          terperinci:
              'Prosesor ${cpu.nama} memakai soket ${cpu.socketType}, '
              'sedangkan motherboard ini memakai ${mb.socketType}.',
          saran: 'Pilih motherboard bersoket ${cpu.socketType}.',
        ),
      ],
    );
  }

  /// kompatibel3(R, M) benar bila generasi memori sama dengan tipe memori
  /// yang didukung motherboard.
  ConstraintResult periksaTipeRam(PcComponent ram, PcComponent? mb) {
    if (mb == null) return const ConstraintResult(CompatStatus.kompatibel);
    if (ram.ramType == mb.ramType) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    return ConstraintResult(
      CompatStatus.tidakKompatibel,
      alasan: [
        ConstraintReason(
          kode: 'R3',
          pesan: 'Generasi memori beda',
          terperinci:
              'Modul ${ram.nama} bertipe ${ram.ramType}, sedangkan '
              'motherboard hanya mendukung ${mb.ramType}.',
          saran: 'Pilih modul ${mb.ramType}.',
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Aturan 4
  /// kompatibel4(K, P) benar bila kapasitas disipasi pendingin paling sedikit
  /// sama dengan TDP puncak prosesor; peringatan bila cadangan lebih kecil dari
  /// epsilon.
  ConstraintResult periksaTermal(PcComponent cooler, PcComponent? cpu) {
    if (cpu == null || cpu.peakTdpWatt == null || cooler.maxTdpWatt == null) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    final int puncak = cpu.peakTdpWatt!;
    // Angka serap hasil uji lebih dipercaya daripada klaim TDP pemasaran.
    final int kapasitas = cooler.dayaSerapWatt ?? cooler.maxTdpWatt!;
    final String bentuk = _bentukPendingin(cooler);
    if (kapasitas < puncak) {
      return ConstraintResult(
        CompatStatus.tidakKompatibel,
        alasan: [
          ConstraintReason(
            kode: 'R4',
            pesan: 'Risiko throttling!',
            terperinci:
                'Pendingin ${cooler.nama} ($bentuk) hanya mampu membuang '
                '$kapasitas W, sedangkan TDP puncak ${cpu.nama} mencapai $puncak W '
                'sehingga prosesor akan menurunkan kecepatan saat beban penuh.',
            saran: 'Pilih pendingin dengan kapasitas minimal $puncak W.',
          ),
        ],
      );
    }
    final double cadangan = kapasitas / puncak;
    if (cadangan < epsilon) {
      return ConstraintResult(
        CompatStatus.peringatan,
        alasan: [
          ConstraintReason(
            kode: 'R4',
            pesan: 'Cadangan termal tipis',
            terperinci:
                'Kapasitas $kapasitas W pada ${cooler.nama} ($bentuk) hanya '
                '${cadangan.toStringAsFixed(2)} kali TDP puncak $puncak W, sehingga '
                'pendingin bekerja mendekati batas.',
            saran:
                'Pendingin dengan kapasitas di atas ${(puncak * epsilon).round()} W '
                'lebih aman untuk beban kerja panjang.',
            fatal: false,
          ),
        ],
      );
    }
    return const ConstraintResult(CompatStatus.kompatibel);
  }

  // ---------------------------------------------------------------- Aturan 5
  /// kompatibel5(K, C) bercabang: pendingin udara diperiksa tingginya,
  /// pendingin cairan diperiksa ukuran radiatornya.
  ConstraintResult periksaDimensiCooler(
    PcComponent cooler,
    PcComponent? casing,
  ) {
    if (casing == null) return const ConstraintResult(CompatStatus.kompatibel);
    if (cooler.pendinginUdara) {
      if (casing.maxCoolerHeightMm == null || cooler.heightMm == null) {
        return const ConstraintResult(CompatStatus.kompatibel);
      }
      final int batas = casing.maxCoolerHeightMm!;
      final int tinggi = cooler.heightMm!;
      if (tinggi <= batas) {
        return const ConstraintResult(CompatStatus.kompatibel);
      }
      return ConstraintResult(
        CompatStatus.tidakKompatibel,
        alasan: [
          ConstraintReason(
            kode: 'R5',
            pesan: 'Terlalu tinggi ($tinggi mm > $batas mm)',
            terperinci:
                'Tinggi menara ${cooler.nama} mencapai $tinggi mm, '
                'sedangkan ${casing.nama} hanya menerima setinggi $batas mm.',
            saran: 'Pilih pendingin udara dengan tinggi maksimal $batas mm.',
          ),
        ],
      );
    }
    final List<int> braket = casing.radiators;
    if (braket.isEmpty) {
      return ConstraintResult(
        CompatStatus.tidakKompatibel,
        alasan: [
          ConstraintReason(
            kode: 'R5',
            pesan: 'Tanpa braket radiator',
            terperinci:
                '${casing.nama} tidak menyediakan braket untuk pendingin cairan.',
            saran:
                'Gunakan pendingin udara, atau pilih casing yang mendukung AIO.',
          ),
        ],
      );
    }
    final int? radiator = cooler.radiatorSize;
    if (radiator != null && braket.contains(radiator)) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    return ConstraintResult(
      CompatStatus.tidakKompatibel,
      alasan: [
        ConstraintReason(
          kode: 'R5',
          pesan: 'Radiator tidak didukung',
          terperinci:
              'Radiator ${radiator}mm tidak termasuk braket yang tersedia pada '
              '${casing.nama} (${braket.join(", ")} mm).',
          saran: 'Pilih radiator ${braket.join(" atau ")} mm.',
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Aturan 6
  /// daya_total = p(P) + g(G) + dasar.
  int dayaTotal({PcComponent? cpu, PcComponent? gpu, int tambahan = 0}) =>
      (cpu?.peakTdpWatt ?? 0) + (gpu?.tdpWatt ?? 0) + dayaDasarWatt + tambahan;

  /// Batas atas anjuran catu daya: 1,9 kali daya terpakai, dibulatkan ke atas
  /// pada kelipatan 50. Dipakai untuk menyajikan rentang, bukan satu angka.
  int rekomendasiPsuMaks(int daya) => ((daya * 1.9) / 50).ceil() * 50;

  /// rekomendasi = daya terpakai + cadangan minimum 20 persen, dibulatkan ke
  /// atas pada kelipatan 50 W. Dengan begitu catu daya yang dipilih selalu
  /// menyisakan ruang listrik, bukan sekadar pas.
  int rekomendasiPsu(int dayaTotal) =>
      50 * ((dayaTotal * (1 + marginIdealMin)) / 50).ceil();

  /// Cadangan daya relatif terhadap daya terpakai.
  double cadanganDaya(int kapasitas, int daya) =>
      daya <= 0 ? 0 : (kapasitas - daya) / daya;

  /// Keterangan singkat cadangan daya, dipakai pada ringkasan rakitan.
  String labelCadangan(int kapasitas, int daya) {
    if (daya <= 0 || kapasitas <= 0) return 'Belum dihitung';
    final persen = (cadanganDaya(kapasitas, daya) * 100).round();
    if (persen < marginMepet * 100) return 'Mepet, cadangan $persen%';
    if (persen < marginIdealMin * 100) return 'Cadangan tipis $persen%';
    if (persen <= marginIdealMaks * 100) return 'Ideal, cadangan $persen%';
    if (persen <= marginMaks * 100) return 'Siap upgrade, cadangan $persen%';
    return 'Berlebihan, cadangan $persen%';
  }

  /// Status catu daya: aman, peringatan, atau tidak layak.
  ///
  /// Tiga zona peringatan: kapasitas di bawah kebutuhan (fatal), cadangan di
  /// bawah 15 persen (mepet), dan cadangan di atas 50 persen (berlebihan).
  ConstraintResult periksaPsu(PcComponent psu, int dayaTotal, int rekomendasi) {
    final int kapasitas = psu.wattage ?? 0;
    if (kapasitas < dayaTotal) {
      return ConstraintResult(
        CompatStatus.tidakKompatibel,
        alasan: [
          ConstraintReason(
            kode: 'R6',
            pesan: 'Daya tidak cukup',
            terperinci:
                'Kebutuhan daya sistem $dayaTotal W, sedangkan ${psu.nama} '
                'hanya menyediakan $kapasitas W sehingga sistem berisiko mati mendadak.',
            saran: 'Pilih catu daya minimal $rekomendasi W.',
          ),
        ],
      );
    }

    final double cadangan = cadanganDaya(kapasitas, dayaTotal);
    final int persen = (cadangan * 100).round();

    if (cadangan < marginMepet) {
      return ConstraintResult(
        CompatStatus.peringatan,
        alasan: [
          ConstraintReason(
            kode: 'R6',
            pesan: 'Cadangan daya mepet ($persen%)',
            terperinci:
                'Kebutuhan $dayaTotal W tertutup, tetapi sisa daya hanya '
                '$persen persen. Saat kartu grafis menarik daya puncak, catu daya '
                'bekerja mendekati batas dan kipasnya berbunyi lebih keras.',
            saran:
                'Pilih catu daya minimal $rekomendasi W agar ada ruang 20-35 persen.',
            fatal: false,
          ),
        ],
      );
    }

    if (cadangan < marginIdealMin) {
      return ConstraintResult(
        CompatStatus.peringatan,
        alasan: [
          ConstraintReason(
            kode: 'R6',
            pesan: 'Cadangan tipis ($persen%)',
            terperinci:
                'Kebutuhan $dayaTotal W tertutup, tetapi cadangan $persen '
                'persen masih di bawah sasaran 20 persen.',
            saran: 'Naik ke $rekomendasi W bila ingin ruang yang lebih lega.',
            fatal: false,
          ),
        ],
      );
    }

    if (cadangan > marginMubazir) {
      return ConstraintResult(
        CompatStatus.peringatan,
        alasan: [
          ConstraintReason(
            kode: 'R6',
            pesan: 'Daya jauh berlebih ($persen%)',
            terperinci:
                'Kebutuhan hanya $dayaTotal W, sedangkan catu daya '
                '$kapasitas W menyisakan $persen persen. Selisih sebesar itu '
                'jarang terpakai bahkan setelah upgrade besar, dan harganya lebih '
                'mahal tanpa manfaat.',
            saran:
                'Catu daya sekitar ${(dayaTotal * 1.5).round()} W sudah cukup '
                'bahkan untuk rencana upgrade.',
            fatal: false,
          ),
        ],
      );
    }

    if (cadangan > marginMaks) {
      // Bukan larangan: ruang sebesar ini wajar bila pemilik berencana
      // mengganti prosesor atau kartu grafis yang lebih boros.
      return ConstraintResult(
        CompatStatus.kompatibel,
        alasan: [
          ConstraintReason(
            kode: 'R6',
            pesan: 'Ruang upgrade jangka panjang',
            terperinci:
                'Kebutuhan $dayaTotal W, catu daya $kapasitas W menyisakan '
                '$persen persen. Masih wajar bila rakitan ini nanti diupgrade, '
                'tetapi berlebihan bila tidak ada rencana itu.',
            saran: 'Tidak perlu diganti.',
            fatal: false,
          ),
        ],
      );
    }

    return const ConstraintResult(CompatStatus.kompatibel);
  }

  // ---------------------------------------------------------------- Aturan 8
  /// Generasi PCIe kartu grafis lebih baru dari slot motherboard: tetap bisa
  /// dipasang, tetapi bandwidth terbatas sehingga performa tidak maksimal.
  ConstraintResult periksaPcieGpu(PcComponent? gpu, PcComponent? mb) {
    if (gpu?.pcieVersion == null || mb?.pcieGenGpu == null) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    final int kartu = gpu!.pcieVersion!;
    final int slot = mb!.pcieGenGpu!;
    if (kartu <= slot) return const ConstraintResult(CompatStatus.kompatibel);
    return ConstraintResult(
      CompatStatus.peringatan,
      alasan: [
        ConstraintReason(
          kode: 'R8',
          pesan: 'Slot PCIe lebih tua (Gen$slot)',
          terperinci:
              '${gpu.nama} memakai PCIe $kartu.0, sedangkan ${mb.nama} '
              'hanya menyediakan jalur PCIe $slot.0 untuk kartu grafis. Kartu tetap '
              'terpasang dan berjalan, tetapi bandwidth terbatas sehingga performa '
              'tidak maksimal pada resolusi tinggi.',
          saran:
              'Pilih motherboard dengan PCIe $kartu.0 bila ingin performa penuh.',
          fatal: false,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Aturan 9
  /// Generasi PCIe penyimpanan lebih baru dari slot M.2 motherboard.
  ConstraintResult periksaPcieSsd(PcComponent? ssd, PcComponent? mb) {
    if (ssd?.pcieGen == null || mb?.pcieGenSsd == null) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    final int disk = ssd!.pcieGen!;
    final int slot = mb!.pcieGenSsd!;
    if (disk <= slot) return const ConstraintResult(CompatStatus.kompatibel);
    return ConstraintResult(
      CompatStatus.peringatan,
      alasan: [
        ConstraintReason(
          kode: 'R9',
          pesan: 'Kecepatan SSD dibatasi (slot Gen$slot)',
          terperinci:
              '${ssd.nama} adalah SSD PCIe $disk.0, sedangkan slot M.2 pada '
              '${mb.nama} hanya PCIe $slot.0. SSD tetap terbaca dan bisa dipakai '
              'sebagai sistem, tetapi kecepatan puncaknya tidak tercapai.',
          saran:
              'Pakai SSD PCIe $slot.0, atau pilih motherboard dengan slot M.2 '
              'PCIe $disk.0.',
          fatal: false,
        ),
      ],
    );
  }

  // --------------------------------------------------------------- Aturan 10
  /// Rentang tier prosesor yang dianggap seimbang untuk tiap tier kartu grafis.
  /// Disusun dari hasil uji 1080p Tom's Hardware: batas bawah mencegah prosesor
  /// membatasi kartu, batas atas mencegah kartu terlalu lemah untuk prosesor.
  static const Map<int, (int, int)> pasanganSeimbang = {
    1: (1, 4),
    2: (1, 5),
    3: (2, 6),
    4: (3, 7),
    5: (4, 8),
    6: (5, 9),
    7: (6, 10),
    8: (7, 10),
    9: (8, 10),
    10: (9, 10),
  };

  /// Keseimbangan prosesor dan kartu grafis. Keduanya memakai skala tier 1-10
  /// yang sama, jadi angkanya bisa dibandingkan langsung.
  ConstraintResult periksaBottleneck(PcComponent? cpu, PcComponent? gpu) {
    if (cpu?.tierGaming == null || gpu?.tierGaming == null) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    final int tierCpu = cpu!.tierGaming!;
    final int tierGpu = gpu!.tierGaming!;
    final (int min, int maks) = pasanganSeimbang[tierGpu] ?? (1, 10);

    if (tierCpu < min) {
      final int selisih = min - tierCpu;
      return ConstraintResult(
        CompatStatus.peringatan,
        alasan: [
          ConstraintReason(
            kode: 'R10',
            pesan: 'Prosesor membatasi kartu grafis',
            terperinci:
                '${gpu.nama} berada di kelas $tierGpu dari 10, sedangkan '
                '${cpu.nama} hanya kelas $tierCpu. Pada resolusi 1080p prosesor '
                'ini akan menahan laju kartu grafis sekitar $selisih tingkat, '
                'sehingga FPS tidak sebanding dengan harga kartunya.',
            saran:
                'Naikkan prosesor ke kelas $min sampai $maks, atau turunkan '
                'kartu grafis ke kelas yang sepadan.',
            fatal: false,
          ),
        ],
      );
    }

    if (tierCpu > maks) {
      return ConstraintResult(
        CompatStatus.peringatan,
        alasan: [
          ConstraintReason(
            kode: 'R10',
            pesan: 'Kartu grafis terlalu lemah untuk prosesor',
            terperinci:
                '${cpu.nama} berada di kelas $tierCpu dari 10, sedangkan '
                '${gpu.nama} hanya kelas $tierGpu. Kemampuan prosesor terbuang '
                'karena kartu grafis menjadi penentu batas FPS.',
            saran:
                'Kartu grafis kelas $min sampai $maks lebih sepadan untuk '
                'prosesor ini.',
            fatal: false,
          ),
        ],
      );
    }

    return const ConstraintResult(CompatStatus.kompatibel);
  }

  /// Ringkasan bentuk pendingin untuk pesan pemeriksaan.
  String _bentukPendingin(PcComponent k) {
    if (!k.pendinginUdara) {
      final r = k.radiatorSize;
      return r == null ? 'pendingin cairan' : 'AIO radiator $r mm';
    }
    final bagian = <String>[
      if (k.heatpipeCount != null) '${k.heatpipeCount} heatpipe',
      if (k.fanCount != null) '${k.fanCount} kipas',
      if (k.material != null) k.material!,
    ];
    return bagian.isEmpty
        ? 'pendingin udara'
        : 'pendingin udara ${bagian.join(', ')}';
  }

  /// Status form factor catu daya terhadap casing.
  ConstraintResult periksaPsuFormFactor(PcComponent psu, PcComponent? casing) {
    if (casing == null) return const ConstraintResult(CompatStatus.kompatibel);
    if (psu.psuFormFactor == casing.psuFormFactor) {
      return const ConstraintResult(CompatStatus.kompatibel);
    }
    return ConstraintResult(
      CompatStatus.tidakKompatibel,
      alasan: [
        ConstraintReason(
          kode: 'R6',
          pesan: 'Ukuran catu daya beda',
          terperinci:
              '${casing.nama} memerlukan catu daya berukuran '
              '${casing.psuFormFactor}, sedangkan komponen ini ${psu.psuFormFactor}.',
          saran: 'Pilih catu daya berukuran ${casing.psuFormFactor}.',
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- gabungan
  /// Menjalankan seluruh aturan yang berlaku bagi satu komponen kandidat.
  ConstraintResult periksa(PcComponent kandidat, BuildConfig config) {
    final a = <ConstraintReason>[];

    switch (kandidat.type) {
      case ComponentType.motherboard:
        a.addAll(periksaFormFactor(kandidat, config.casing).alasan);
        a.addAll(periksaSoket(kandidat, config.cpu).alasan);
        a.addAll(periksaPcieGpu(config.gpu, kandidat).alasan);
        for (final st in config.storage) {
          a.addAll(periksaPcieSsd(st, kandidat).alasan);
        }
      case ComponentType.gpu:
        a.addAll(periksaPanjangGpu(kandidat, config.casing).alasan);
        a.addAll(periksaPcieGpu(kandidat, config.motherboard).alasan);
        a.addAll(periksaBottleneck(config.cpu, kandidat).alasan);
      case ComponentType.cooler:
        a.addAll(periksaTermal(kandidat, config.cpu).alasan);
        a.addAll(periksaDimensiCooler(kandidat, config.casing).alasan);
      case ComponentType.ram:
        a.addAll(periksaTipeRam(kandidat, config.motherboard).alasan);
      case ComponentType.psu:
        final int total = dayaTotal(
          cpu: config.cpu,
          gpu: config.gpu,
          tambahan: config.periferalWatt,
        );
        a.addAll(periksaPsu(kandidat, total, rekomendasiPsu(total)).alasan);
        a.addAll(periksaPsuFormFactor(kandidat, config.casing).alasan);
      case ComponentType.storage:
        a.addAll(periksaPcieSsd(kandidat, config.motherboard).alasan);
      case ComponentType.casing:
        // Casing sering dipilih paling akhir (Mode Kebutuhan), jadi pemeriksaan
        // harus berjalan dua arah: komponen yang sudah terpasang diuji terhadap
        // casing yang baru diketuk.
        if (config.motherboard != null) {
          a.addAll(periksaFormFactor(config.motherboard!, kandidat).alasan);
        }
        if (config.gpu != null) {
          a.addAll(periksaPanjangGpu(config.gpu!, kandidat).alasan);
        }
        if (config.cooler != null) {
          a.addAll(periksaDimensiCooler(config.cooler!, kandidat).alasan);
        }
        if (config.psu != null) {
          a.addAll(periksaPsuFormFactor(config.psu!, kandidat).alasan);
        }
      case ComponentType.cpu:
        a.addAll(periksaBottleneck(kandidat, config.gpu).alasan);
    }

    // Alasan fatal diperiksa lebih dahulu, bahkan untuk komponen yang sedang
    // terpilih. Tanpa urutan ini, pergantian komponen hulu tidak akan pernah
    // memicu auto-reset karena komponen hilir selalu berstatus terpilih.
    if (a.any((r) => r.fatal)) {
      return ConstraintResult(CompatStatus.tidakKompatibel, alasan: a);
    }
    if (config.slot(kandidat.type)?.id == kandidat.id) {
      return ConstraintResult(CompatStatus.terpilih, alasan: a);
    }
    if (a.isNotEmpty) {
      return ConstraintResult(CompatStatus.peringatan, alasan: a);
    }
    return const ConstraintResult(CompatStatus.kompatibel);
  }

  // ---------------------------------------------------------------- Aturan 7
  /// reset(C_baru, P_baru): mengosongkan slot hilir yang menjadi tidak
  /// kompatibel setelah komponen hulu berubah. Seluruh slot hilir divalidasi
  /// ulang satu per satu mengikuti arah ketergantungan, sehingga tidak perlu
  /// mengetahui slot hulu mana yang berubah. Mengembalikan daftar pesan
  /// notifikasi untuk ditampilkan sebagai SnackBar.
  List<({ComponentType slot, String pesan})> resolusiKonflik(
    BuildConfig config,
  ) {
    final hasil = <({ComponentType slot, String pesan})>[];
    final urutan = <ComponentType>[
      ComponentType.motherboard,
      ComponentType.ram,
      ComponentType.gpu,
      ComponentType.cooler,
      ComponentType.psu,
    ];

    var kerja = config;
    for (final slot in urutan) {
      final terpilih = kerja.slot(slot);
      if (terpilih == null) continue;
      final hasil1 = periksa(terpilih, kerja);
      if (hasil1.status != CompatStatus.tidakKompatibel) continue;
      final alasan = hasil1.alasanUtama;
      final String sebab = alasan?.pesan ?? 'tidak lagi kompatibel';
      hasil.add((slot: slot, pesan: '${slot.label} direset: $sebab'));
      kerja = switch (slot) {
        ComponentType.motherboard => kerja.copyWith(hapusMotherboard: true),
        ComponentType.gpu => kerja.copyWith(hapusGpu: true),
        ComponentType.cooler => kerja.copyWith(hapusCooler: true),
        ComponentType.psu => kerja.copyWith(hapusPsu: true),
        ComponentType.ram => kerja.copyWith(ram: const []),
        _ => kerja,
      };
    }
    return hasil;
  }
}
