class Layanan {
  final String nama;
  final String harga;
  final String estimasi;

  const Layanan({
    required this.nama,
    required this.harga,
    required this.estimasi,
  });

  int? get hargaPerKg {
    final format = RegExp(
      r'^Rp\s*(\d{1,3}(?:\.\d{3})+|\d+)\s*/\s*kg$',
      caseSensitive: false,
    );
    final angka = format.firstMatch(harga.trim())?.group(1);
    return angka == null ? null : int.tryParse(angka.replaceAll('.', ''));
  }

  factory Layanan.fromJson(Map<String, dynamic> json) {
    return Layanan(
      nama: json['nama'] as String,
      harga: json['harga'] as String,
      estimasi: json['estimasi'] as String,
    );
  }
}

class Laundry {
  final int id;
  final String nama;
  final String lokasi;
  final String jamOperasional;
  final List<Layanan> layanan;
  final double rating;
  final double jarakKm;
  final double? latitude;
  final double? longitude;

  const Laundry({
    required this.id,
    required this.nama,
    required this.lokasi,
    required this.jamOperasional,
    required this.layanan,
    this.rating = 4.5,
    this.jarakKm = 1.0,
    this.latitude,
    this.longitude,
  });

  factory Laundry.fromJson(Map<String, dynamic> json) {
    final latitude = (json['latitude'] as num?)?.toDouble();
    final longitude = (json['longitude'] as num?)?.toDouble();
    if (latitude != null && (!latitude.isFinite || latitude.abs() > 90)) {
      throw const FormatException('Latitude laundry tidak valid');
    }
    if (longitude != null && (!longitude.isFinite || longitude.abs() > 180)) {
      throw const FormatException('Longitude laundry tidak valid');
    }

    return Laundry(
      id: json['id'] as int,
      nama: json['nama'] as String,
      lokasi: json['lokasi'] as String,
      jamOperasional: json['jam_operasional'] as String,
      layanan: List.unmodifiable(
        (json['layanan'] as List).map(
          (item) => Layanan.fromJson(item as Map<String, dynamic>),
        ),
      ),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      jarakKm: (json['jarak_km'] as num?)?.toDouble() ?? 1.0,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
