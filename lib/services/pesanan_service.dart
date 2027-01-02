import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pesanan.dart';

class PersetujuanOverloadDiperlukan implements Exception {
  final InformasiOverload informasi;

  PersetujuanOverloadDiperlukan(this.informasi);

  @override
  String toString() => informasi.pesan;
}

class PesananService {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static const Duration batasWaktu = Duration(seconds: 15);

  static String? token;
  static Map<String, String> get header => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  static String pesanGagal(Object galat) {
    if (galat is TimeoutException) {
      return 'Server tidak merespons, coba lagi';
    }

    final teks = galat.toString();

    if (teks.startsWith('Exception: ')) {
      return teks.replaceFirst('Exception: ', '');
    }

    return 'Tidak dapat terhubung ke server';
  }

  static String ambilPesanError(http.Response respon) {
    try {
      final data = jsonDecode(respon.body);
      return data['pesan']?.toString() ??
          'Terjadi kesalahan (kode ${respon.statusCode})';
    } catch (_) {
      return 'Terjadi kesalahan (kode ${respon.statusCode})';
    }
  }

  static Future<Pesanan> kirimPesanan(
    Pesanan pesanan, {
    int? userId,
    bool setujuOverload = false,
    String pilihanOverload = 'tambahEstimasi',
  }) async {
    final data = pesanan.toJson(userId: userId);

    data['setujuOverload'] = setujuOverload;
    data['pilihanOverload'] = pilihanOverload;

    final respon = await http
        .post(
          Uri.parse('$baseUrl/api/pesanan'),
          headers: header,
          body: jsonEncode(data),
        )
        .timeout(batasWaktu);

    if (respon.statusCode == 201) {
      return Pesanan.fromJson(jsonDecode(respon.body));
    }

    if (respon.statusCode == 409) {
      final dataError = jsonDecode(respon.body);

      if (dataError['perluPersetujuan'] == true) {
        throw PersetujuanOverloadDiperlukan(
          InformasiOverload.fromJson(dataError),
        );
      }
    }

    throw Exception(ambilPesanError(respon));
  }

  static Future<List<Pesanan>> ambilSemuaPesanan({
    int? userId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/pesanan').replace(
      queryParameters: userId == null
          ? null
          : {'userId': userId.toString()},
    );

    final respon = await http.get(uri, headers: header).timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }

    final List<dynamic> data = jsonDecode(respon.body);

    return data.map((item) => Pesanan.fromJson(item)).toList();
  }

  static Future<List<Pesanan>> ambilRiwayatPesanan({
    int? userId,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/pesanan/riwayat',
    ).replace(
      queryParameters: userId == null
          ? null
          : {'userId': userId.toString()},
    );

    final respon = await http.get(uri, headers: header).timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }

    final List<dynamic> data = jsonDecode(respon.body);

    return data.map((item) => Pesanan.fromJson(item)).toList();
  }

  static Future<Pesanan> ambilDetailPesanan(int id) async {
    final respon = await http
        .get(Uri.parse('$baseUrl/api/pesanan/$id'), headers: header)
        .timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }

    return Pesanan.fromJson(jsonDecode(respon.body));
  }

  static Future<List<RiwayatStatusPesanan>> ambilRiwayatStatus(
    int pesananId,
  ) async {
    final respon = await http
        .get(Uri.parse('$baseUrl/api/pesanan/$pesananId/riwayat'), headers: header)
        .timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }

    final List<dynamic> data = jsonDecode(respon.body);

    return data
        .map((item) => RiwayatStatusPesanan.fromJson(item))
        .toList();
  }

  static Future<Pesanan> ubahStatus(
    int id,
    StatusPesanan status,
    String alasanTolak, {
    String keterangan = '',
  }) async {
    final respon = await http
        .patch(
          Uri.parse('$baseUrl/api/pesanan/$id/status'),
          headers: header,
          body: jsonEncode({
            'status': status.name,
            'alasanTolak': alasanTolak,
            'keterangan': keterangan,
          }),
        )
        .timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }

    return Pesanan.fromJson(jsonDecode(respon.body));
  }

  static Future<Pesanan> simpanBeratAkhir(
    int id,
    double beratAkhirKg,
  ) async {
    final respon = await http
        .patch(
          Uri.parse('$baseUrl/api/pesanan/$id/berat-akhir'),
          headers: header,
          body: jsonEncode({'beratAkhirKg': beratAkhirKg}),
        )
        .timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }

    return Pesanan.fromJson(jsonDecode(respon.body));
  }

  static Future<KapasitasHarian> ambilKapasitas({
    String? tanggal,
    double beratKg = 0,
  }) async {
    final uri = Uri.parse('$baseUrl/api/kapasitas').replace(
      queryParameters: {
        'tanggal': ?tanggal,
        'beratKg': beratKg.toString(),
      },
    );

    final respon = await http.get(uri, headers: header).timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }

    return KapasitasHarian.fromJson(jsonDecode(respon.body));
  }

  static Future<void> ubahKapasitas(
    double kapasitasHarianKg,
  ) async {
    final respon = await http
        .patch(
          Uri.parse('$baseUrl/api/kapasitas'),
          headers: header,
          body: jsonEncode({
            'kapasitasHarianKg': kapasitasHarianKg,
          }),
        )
        .timeout(batasWaktu);

    if (respon.statusCode != 200) {
      throw Exception(ambilPesanError(respon));
    }
  }
}
