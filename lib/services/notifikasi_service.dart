import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/notifikasi.dart';
import 'pesanan_service.dart';

class NotifikasiService extends ChangeNotifier {
  NotifikasiService._();
  static final instance = NotifikasiService._();

  int? _userId;
  int _versiMuat = 0;
  List<ItemNotifikasi> _daftar = [];
  List<ItemNotifikasi> get daftar => List.unmodifiable(_daftar);
  int get jumlahBelumDibaca => _daftar.where((item) => !item.dibaca).length;

  void pilihUser(int? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _versiMuat++;
    _daftar = [];
    notifyListeners();
    if (userId != null) muatUlang();
  }

  Future<void> muatUlang() async {
    final userId = _userId;
    if (userId == null) return;
    final versi = ++_versiMuat;
    try {
      final uri = Uri.parse('${PesananService.baseUrl}/api/notifikasi');
      final response = await http
          .get(uri, headers: PesananService.header)
          .timeout(PesananService.batasWaktu);
      if (response.statusCode != 200) return;
      final items = (jsonDecode(response.body) as List)
          .map((item) => ItemNotifikasi.fromJson(item as Map<String, dynamic>))
          .toList();
      if (_userId != userId || _versiMuat != versi) return;
      _daftar = items;
      notifyListeners();
    } catch (_) {
      // Data terakhir tetap tampil saat jaringan terputus.
    }
  }

  Future<void> tandaiDibaca(String id) async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final uri = Uri.parse(
        '${PesananService.baseUrl}/api/notifikasi/$id/dibaca',
      );
      final response = await http
          .patch(uri, headers: PesananService.header)
          .timeout(PesananService.batasWaktu);
      if (response.statusCode == 200) await muatUlang();
    } catch (_) {}
  }

  Future<void> tandaiSemuaDibaca() async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final uri = Uri.parse(
        '${PesananService.baseUrl}/api/notifikasi/dibaca-semua',
      );
      final response = await http
          .patch(uri, headers: PesananService.header)
          .timeout(PesananService.batasWaktu);
      if (response.statusCode == 200) await muatUlang();
    } catch (_) {}
  }
}
