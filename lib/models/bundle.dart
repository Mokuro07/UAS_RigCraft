import 'pc_component.dart';

/// Rakitan siap pakai yang disusun admin (tabel bundle pada basis data).
///
/// Menyimpan id komponen, bukan objeknya, supaya bundle tetap sahih ketika
/// admin menyunting harga sebuah komponen.
class Bundle {
  final String id;
  final String nama;
  final String deskripsi;
  final String kategori; // Contoh: "Gaming 1080p", "Kerja & Kuliah"
  final List<String> komponenIds;

  const Bundle({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.kategori,
    required this.komponenIds,
  });

  /// Total harga dihitung dari katalog terkini.
  int totalHarga(List<PcComponent> katalog) {
    var total = 0;
    for (final c in katalog) {
      if (komponenIds.contains(c.id)) total += c.harga;
    }
    return total;
  }

  /// Komponen yang id-nya sudah tidak ada di katalog (dihapus admin).
  List<String> idHilang(List<PcComponent> katalog) {
    final ada = katalog.map((e) => e.id).toSet();
    return komponenIds.where((id) => !ada.contains(id)).toList();
  }

  Bundle copyWith({
    String? nama,
    String? deskripsi,
    String? kategori,
    List<String>? komponenIds,
  }) =>
      Bundle(
        id: id,
        nama: nama ?? this.nama,
        deskripsi: deskripsi ?? this.deskripsi,
        kategori: kategori ?? this.kategori,
        komponenIds: komponenIds ?? this.komponenIds,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'deskripsi': deskripsi,
        'kategori': kategori,
        'komponenIds': komponenIds,
      };

  factory Bundle.fromJson(Map<String, dynamic> j) => Bundle(
        id: j['id'] as String,
        nama: j['nama'] as String? ?? '',
        deskripsi: j['deskripsi'] as String? ?? '',
        kategori: j['kategori'] as String? ?? 'Umum',
        komponenIds: (j['komponenIds'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}
