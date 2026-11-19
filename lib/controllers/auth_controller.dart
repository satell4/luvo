import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  static final AuthController instance = AuthController._();
  AuthController._();

  final List<UserModel> _users = [
    UserModel(
      name: 'Demo User',
      email: 'user@test.com',
      password: '123',
      role: 'user',
      noHp: '081234567890',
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
      noHp: '089876543210',
      alamat: 'Jl. Telekomunikasi No. 1',
      lokasi: 'Dayeuhkolot, Kabupaten Bandung, Jawa Barat',
      pinLokasiMaps: '-6.9740, 107.6315',
      provinsi: 'JAWA BARAT',
      kota: 'KABUPATEN BANDUNG',
      kecamatan: 'DAYEUHKOLOT',
      desa: 'SUKAPURA',
    ),
  ];

  UserModel? currentUser;

  String? login(String email, String password) {
    if (email.isEmpty || password.isEmpty) {
      return 'Email dan password tidak boleh kosong!';
    }
    if (!email.contains('@')) {
      return 'Email harus mengandung karakter @';
    }
    try {
      currentUser = _users.firstWhere(
        (u) => u.email == email && u.password == password,
      );
      notifyListeners();
      return null;
    } catch (_) {
      return 'Email atau password salah!';
    }
  }

  String? register(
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
  }) {
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      return 'Semua bidang harus diisi!';
    }
    if (!email.contains('@')) {
      return 'Email harus mengandung karakter @';
    }
    if (_users.any((u) => u.email == email)) return 'Email sudah terdaftar!';
    final user = UserModel(
      name: name,
      email: email,
      password: password,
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
    _users.add(user);
    currentUser = user;
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }
}
