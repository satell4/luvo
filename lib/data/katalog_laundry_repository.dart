import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/laundry.dart';
import '../services/pesanan_service.dart';

class KatalogLaundryRepository {
  final http.Client? client;

  const KatalogLaundryRepository({this.client});

  Future<List<Laundry>> ambilKatalog() async {
    final json = await _ambilJson('/api/laundry');
    if (json is! List) {
      throw const FormatException('Respons katalog harus berupa array');
    }
    return json
        .map((item) => Laundry.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<Laundry> ambilDetail(int id) async {
    final json = await _ambilJson('/api/laundry/$id');
    return Laundry.fromJson(json as Map<String, dynamic>);
  }

  Future<Object?> _ambilJson(String path) async {
    final koneksi = client ?? http.Client();
    try {
      final baseUrl = PesananService.baseUrl.replaceFirst(RegExp(r'/+$'), '');
      final response = await koneksi
          .get(
            Uri.parse('$baseUrl$path'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(PesananService.batasWaktu);
      if (response.statusCode != 200) {
        throw Exception(PesananService.ambilPesanError(response));
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } finally {
      if (client == null) koneksi.close();
    }
  }
}
