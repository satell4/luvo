import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../services/notifikasi_service.dart';
import '../services/pesanan_service.dart';

class AuthController extends ChangeNotifier {
  AuthController._();
  static final instance = AuthController._();
  UserModel? currentUser;

  Future<String?> _masuk(Uri uri, Map<String, dynamic> body, int sukses) async {
    try {
      final response = await http
          .post(uri, headers: PesananService.header, body: jsonEncode(body))
          .timeout(PesananService.batasWaktu);
      if (response.statusCode != sukses)
        return PesananService.ambilPesanError(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final token = data['token']?.toString();
      if (token == null || token.isEmpty)
        return 'Sesi tidak diterima dari server';
      PesananService.token = token;
      currentUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      notifyListeners();
      NotifikasiService.instance.pilihUser(currentUser?.id);
      return null;
    } catch (error) {
      return PesananService.pesanGagal(error);
    }
  }

  Future<String?> login(String email, String password) {
    if (email.trim().isEmpty || password.isEmpty) {
      return Future.value('Email dan password wajib diisi');
    }
    return _masuk(Uri.parse('${PesananService.baseUrl}/api/auth/login'), {
      'email': email.trim().toLowerCase(),
      'password': password,
    }, 200);
  }

  Future<String?> register(
    String name,
    String email,
    String password,
    String role, {
    String? noHp,
    String? alamat,
    String? lokasi,
    String? pinLokasiMaps,
    String? provinsi,
    String? kota,
    String? kecamatan,
    String? desa,
    String? merchantCode,
  }) {
    return _masuk(Uri.parse('${PesananService.baseUrl}/api/auth/register'), {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'role': role,
      'merchantCode': merchantCode,
      'noHp': noHp,
      'alamat': alamat,
      'lokasi': lokasi,
      'pinLokasiMaps': pinLokasiMaps,
      'provinsi': provinsi,
      'kota': kota,
      'kecamatan': kecamatan,
      'desa': desa,
    }, 201);
  }

  Future<String?> updateProfil(Map<String, dynamic> perubahan) async {
    if (currentUser == null) return 'Silakan login kembali';
    try {
      final response = await http
          .patch(
            Uri.parse('${PesananService.baseUrl}/api/auth/me'),
            headers: PesananService.header,
            body: jsonEncode(perubahan),
          )
          .timeout(PesananService.batasWaktu);
      if (response.statusCode != 200)
        return PesananService.ambilPesanError(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      currentUser = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      notifyListeners();
      return null;
    } catch (error) {
      return PesananService.pesanGagal(error);
    }
  }

  Future<String?> updateJamAntarDefault(String jam) =>
      updateProfil({'jamAntarDefault': jam});

  Future<void> _cabutSesi(String token) async {
    try {
      await http
          .post(
            Uri.parse('${PesananService.baseUrl}/api/auth/logout'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(PesananService.batasWaktu);
    } catch (_) {}
  }

  void logout() {
    final token = PesananService.token;
    if (token != null) _cabutSesi(token);
    PesananService.token = null;
    currentUser = null;
    NotifikasiService.instance.pilihUser(null);
    notifyListeners();
  }
}
