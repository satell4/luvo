import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/pesanan.dart';

class PesananService {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static const Duration batasWaktu = Duration(seconds: 15);

  static const Map<String, String> header = {
    'Content-Type': 'application/json',
  };

  static String pesanGagal(Object galat) {
    if (galat is TimeoutException) {
      return 'Server tidak merespons, coba lagi';
    }
    final String teks = galat.toString();
    if (teks.startsWith('Exception: ')) {
      return teks.replaceFirst('Exception: ', '');
    }
    return 'Tidak dapat terhubung ke server';
  }

  static String ambilPesanError(http.Response respon) {
    try {
      return jsonDecode(respon.body)['pesan'];
    } catch (e) {
      return 'Terjadi kesalahan (kode ${respon.statusCode})';
    }
  }

  static Future<Pesanan> kirimPesanan(Pesanan pesanan) async {
    final respon = await http
        .post(
          Uri.parse('$baseUrl/api/pesanan'),
          headers: header,
          body: jsonEncode(pesanan.toJson()),
        )
        .timeout(batasWaktu);

    if (respon.statusCode != 201) {
      throw Exception(ambilPesanError(respon));
    }
    return Pesanan.fromJson(jsonDecode(respon.body));
  }

  static Future<List<Pesanan>> ambilSemuaPesanan() async {
    final respon = await http
        .get(Uri.parse('$baseUrl/api/pesanan'))
        .timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }
    final List<dynamic> data = jsonDecode(respon.body);
    return data.map((item) => Pesanan.fromJson(item)).toList();
  }

  static Future<Pesanan> ubahStatus(
    int id,
    StatusPesanan status,
    String alasanTolak,
  ) async {
    final respon = await http
        .patch(
          Uri.parse('$baseUrl/api/pesanan/$id/status'),
          headers: header,
          body: jsonEncode({'status': status.name, 'alasanTolak': alasanTolak}),
        )
        .timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }
    return Pesanan.fromJson(jsonDecode(respon.body));
  }
}
