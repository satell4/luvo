import 'dart:convert';
import 'dart:io';

import '../models/laundry.dart';

class KatalogLaundryRepository {
  static const _endpoint = String.fromEnvironment('LUVO_CATALOG_URL');

  const KatalogLaundryRepository();

  bool get modeDemo => _endpoint.isEmpty;

  Future<List<Laundry>> ambilKatalog() async {
    if (modeDemo) return _katalogDemo;

    final uri = Uri.tryParse(_endpoint);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('LUVO_CATALOG_URL harus berupa URL HTTPS');
    }

    final client = HttpClient();
    try {
      return await _ambilDariServer(
        client,
        uri,
      ).timeout(const Duration(seconds: 12));
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Laundry>> _ambilDariServer(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${response.statusCode}', uri: uri);
    }

    final json = jsonDecode(await response.transform(utf8.decoder).join());
    if (json is! List) {
      throw const FormatException('Respons katalog harus berupa array');
    }

    return json
        .map((item) => Laundry.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}

const _katalogDemo = [
  Laundry(
    nama: 'Laundry Lauza',
    lokasi:
        'Jl. Batununggal Indah Raya No.172, Batununggal, Kec. Bandung Kidul, Kota Bandung, Jawa Barat 40266',
    jamOperasional: '08.00 - 20.00',
    rating: 4.7,
    jarakKm: 2.3,
    layanan: [
      Layanan(nama: 'Cuci Kiloan', harga: 'Rp7.000/kg', estimasi: '2 hari'),
      Layanan(nama: 'Cuci Setrika', harga: 'Rp10.000/kg', estimasi: '2 hari'),
    ],
  ),
];
