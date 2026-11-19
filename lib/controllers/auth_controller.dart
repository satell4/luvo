import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../services/pesanan_service.dart';

class AuthController extends ChangeNotifier {
  static final AuthController instance = AuthController._();
  AuthController._();

  UserModel? currentUser;

  // Local fallback users jika backend tidak dapat dihubungi
  final List<UserModel> _localUsers = [
    UserModel(
      name: 'Demo User',
      email: 'user@test.com',
      password: '123',
      role: 'user',
      noHp: '628123456789',
      alamat: 'Jl. Sukabirus No. 12',
      lokasi: 'Dayeuhkolot, Kabupaten Bandung, Jawa Barat',
      pinLokasiMaps: '-6.9730, 107.6300',
      provinsi: 'JAWA BARAT',
      kota: 'KABUPATEN BANDUNG',
      kecamatan: 'DAYEUHKOLOT',
      desa: 'DAYEUHKOLOT',
    ),
    UserModel(
      name: 'Demo Merchant',
      email: 'merchant@test.com',
      password: '123',
      role: 'merchant',
      noHp: '628987654321',
      alamat: 'Jl. Telekomunikasi No. 1',
      lokasi: 'Dayeuhkolot, Kabupaten Bandung, Jawa Barat',
      pinLokasiMaps: '-6.9740, 107.6315',
      provinsi: 'JAWA BARAT',
      kota: 'KABUPATEN BANDUNG',
      kecamatan: 'DAYEUHKOLOT',
      desa: 'SUKAPURA',
    ),
  ];

  // 1. Login via Backend API
  Future<String?> login(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanEmail.isEmpty || cleanPass.isEmpty) {
      return 'Email dan password tidak boleh kosong!';
    }
    if (!cleanEmail.contains('@')) {
      return 'Email harus mengandung karakter @';
    }

    try {
      final url = Uri.parse('${PesananService.baseUrl}/api/auth/login');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': cleanEmail,
              'password': cleanPass,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['user'] != null) {
        currentUser = UserModel.fromJson(
          data['user'] as Map<String, dynamic>,
          password: cleanPass,
        );
        notifyListeners();
        return null;
      } else {
        return data['pesan']?.toString() ?? 'Email atau password salah!';
      }
    } catch (_) {
      // Fallback ke memory lokal jika koneksi ke backend gagal
      try {
        final local = _localUsers.firstWhere(
          (u) => u.email.toLowerCase() == cleanEmail && u.password == cleanPass,
        );
        currentUser = local;
        notifyListeners();
        return null;
      } catch (_) {
        return 'Email atau password salah (atau server backend offline)';
      }
    }
  }

  // 2. Register via Backend API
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
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password;

    if (cleanName.isEmpty || cleanEmail.isEmpty || cleanPass.isEmpty) {
      return 'Semua bidang harus diisi!';
    }
    if (!cleanEmail.contains('@')) {
      return 'Email harus mengandung karakter @';
    }

    try {
      final url = Uri.parse('${PesananService.baseUrl}/api/auth/register');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': cleanName,
              'email': cleanEmail,
              'password': cleanPass,
              'role': role,
              'noHp': noHp ?? '',
              'alamat': alamat ?? '',
              'lokasi': lokasi ?? '',
              'pinLokasiMaps': pinLokasiMaps ?? '',
              'provinsi': provinsi ?? '',
              'kota': kota ?? '',
              'kecamatan': kecamatan ?? '',
              'desa': desa ?? '',
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['user'] != null) {
        currentUser = UserModel.fromJson(
          data['user'] as Map<String, dynamic>,
          password: cleanPass,
        );
        notifyListeners();
        return null;
      } else {
        return data['pesan']?.toString() ??
            'Registrasi gagal (kode ${response.statusCode})';
      }
    } catch (_) {
      // Fallback register lokal jika backend belum terhubung
      if (_localUsers.any((u) => u.email.toLowerCase() == cleanEmail)) {
        return 'Email sudah terdaftar!';
      }
      final user = UserModel(
        name: cleanName,
        email: cleanEmail,
        password: cleanPass,
        role: role,
        noHp: noHp,
        alamat: alamat,
        lokasi: lokasi,
        pinLokasiMaps: pinLokasiMaps,
        provinsi: provinsi,
        kota: kota,
        kecamatan: kecamatan,
        desa: desa,
      );
      _localUsers.add(user);
      currentUser = user;
      notifyListeners();
      return null;
    }
  }

  // 3. Simpan / Perbarui Jam Pengantaran Default
  Future<String?> updateJamAntarDefault(String jam) async {
    if (currentUser == null) return 'Pengguna belum login';
    final user = currentUser!;
    final updatedUser = user.copyWith(jamAntarDefault: jam);
    currentUser = updatedUser;
    notifyListeners();

    try {
      final url = Uri.parse('${PesananService.baseUrl}/api/auth/jam-antar');
      final response = await http
          .patch(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': user.id,
              'email': user.email,
              'jamAntarDefault': jam,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['user'] != null) {
          currentUser = UserModel.fromJson(
            data['user'] as Map<String, dynamic>,
            password: user.password,
          );
          notifyListeners();
        }
        return null;
      }
    } catch (_) {
      // Perubahan lokal tetap tersimpan di session state saat offline
    }
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }
}
