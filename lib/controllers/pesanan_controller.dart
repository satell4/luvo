import 'package:flutter/material.dart';
import '../models/pesanan.dart';
import '../services/pesanan_service.dart';
import 'auth_controller.dart';

class PesananController extends ChangeNotifier {
  static final PesananController instance = PesananController._();

  PesananController._();

  List<Pesanan> _daftarPesanan = [];
  List<RiwayatStatusPesanan> _riwayatStatus = [];

  Pesanan? _pesananAktif;
  KapasitasHarian? _kapasitas;
  InformasiOverload? _informasiOverload;

  bool _sedangMemuat = false;
  bool _sedangMemuatRiwayat = false;
  bool _sedangMemuatKapasitas = false;
  bool _sedangMemperbarui = false;

  String? _pesanError;

  List<Pesanan> get daftarPesanan => _daftarPesanan;
  List<RiwayatStatusPesanan> get riwayatStatus => _riwayatStatus;

  Pesanan? get pesananAktif => _pesananAktif;
  KapasitasHarian? get kapasitas => _kapasitas;
  InformasiOverload? get informasiOverload => _informasiOverload;

  bool get sedangMemuat => _sedangMemuat;
  bool get sedangMemuatRiwayat => _sedangMemuatRiwayat;
  bool get sedangMemuatKapasitas => _sedangMemuatKapasitas;
  bool get sedangMemperbarui => _sedangMemperbarui;

  String? get pesanError => _pesanError;

  Future<void> muatDaftarPesanan() async {
    final user = AuthController.instance.currentUser;

    if (user == null) {
      _pesanError = 'Pengguna belum login';
      notifyListeners();
      return;
    }

    if (user.role != 'merchant' && user.id == null) {
      _pesanError = 'ID pengguna tidak ditemukan';
      notifyListeners();
      return;
    }

    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    try {
      final userId = user.role == 'merchant' ? null : user.id;

      _daftarPesanan = await PesananService.ambilRiwayatPesanan(
        userId: userId,
      );
    } catch (e) {
      _pesanError = PesananService.pesanGagal(e);
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  Future<void> muatDetailPesanan(int id) async {
    _pesanError = null;
    notifyListeners();

    try {
      _pesananAktif = await PesananService.ambilDetailPesanan(id);
      await muatRiwayatStatus(id);
    } catch (e) {
      _pesanError = PesananService.pesanGagal(e);
      notifyListeners();
    }
  }

  Future<void> muatRiwayatStatus(int pesananId) async {
    _sedangMemuatRiwayat = true;
    notifyListeners();

    try {
      _riwayatStatus = await PesananService.ambilRiwayatStatus(
        pesananId,
      );
    } catch (e) {
      _pesanError = PesananService.pesanGagal(e);
    } finally {
      _sedangMemuatRiwayat = false;
      notifyListeners();
    }
  }

  Future<Pesanan?> buatPesanan(
    Pesanan pesanan, {
    bool setujuOverload = false,
    String pilihanOverload = 'tambahEstimasi',
  }) async {
    final user = AuthController.instance.currentUser;

    if (user == null || user.id == null) {
      _pesanError = 'Silakan login kembali';
      notifyListeners();
      return null;
    }

    _pesanError = null;
    _informasiOverload = null;
    _sedangMemperbarui = true;
    notifyListeners();

    try {
      final hasil = await PesananService.kirimPesanan(
        pesanan,
        userId: user.id,
        setujuOverload: setujuOverload,
        pilihanOverload: pilihanOverload,
      );

      _daftarPesanan.removeWhere(
        (item) => item.id == hasil.id,
      );

      _daftarPesanan.insert(0, hasil);
      _pesananAktif = hasil;

      return hasil;
    } on PersetujuanOverloadDiperlukan catch (e) {
      _informasiOverload = e.informasi;
      return null;
    } catch (e) {
      _pesanError = PesananService.pesanGagal(e);
      return null;
    } finally {
      _sedangMemperbarui = false;
      notifyListeners();
    }
  }

  Future<void> periksaKapasitas({
    required String tanggal,
    required double beratKg,
  }) async {
    _sedangMemuatKapasitas = true;
    _pesanError = null;
    notifyListeners();

    try {
      _kapasitas = await PesananService.ambilKapasitas(
        tanggal: tanggal,
        beratKg: beratKg,
      );
    } catch (e) {
      _pesanError = PesananService.pesanGagal(e);
    } finally {
      _sedangMemuatKapasitas = false;
      notifyListeners();
    }
  }

  Future<void> muatKapasitas({
    String? tanggal,
    double beratKg = 0,
  }) async {
    final tanggalDipilih = tanggal ??
        DateTime.now().toIso8601String().substring(0, 10);

    await periksaKapasitas(
      tanggal: tanggalDipilih,
      beratKg: beratKg,
    );
  }

  Future<bool> ubahStatus(
    int pesananId,
    StatusPesanan status, {
    String alasanTolak = '',
    String keterangan = '',
  }) async {
    final user = AuthController.instance.currentUser;

    if (user?.role != 'merchant') {
      _pesanError = 'Hanya mitra yang dapat mengubah status';
      notifyListeners();
      return false;
    }

    _sedangMemperbarui = true;
    _pesanError = null;
    notifyListeners();

    try {
      final hasil = await PesananService.ubahStatus(
        pesananId,
        status,
        alasanTolak,
        keterangan: keterangan,
      );

      _pesananAktif = hasil;

      final index = _daftarPesanan.indexWhere(
        (pesanan) => pesanan.id == pesananId,
      );

      if (index != -1) {
        _daftarPesanan[index] = hasil;
      }

      await muatRiwayatStatus(pesananId);

      return true;
    } catch (e) {
      _pesanError = PesananService.pesanGagal(e);
      return false;
    } finally {
      _sedangMemperbarui = false;
      notifyListeners();
    }
  }

  Future<bool> simpanBeratAkhir(
    int pesananId,
    double beratAkhirKg,
  ) async {
    final user = AuthController.instance.currentUser;

    if (user?.role != 'merchant') {
      _pesanError = 'Hanya mitra yang dapat mengisi berat akhir';
      notifyListeners();
      return false;
    }

    _sedangMemperbarui = true;
    _pesanError = null;
    notifyListeners();

    try {
      final hasil = await PesananService.simpanBeratAkhir(
        pesananId,
        beratAkhirKg,
      );

      _pesananAktif = hasil;

      final index = _daftarPesanan.indexWhere(
        (pesanan) => pesanan.id == pesananId,
      );

      if (index != -1) {
        _daftarPesanan[index] = hasil;
      }

      await muatRiwayatStatus(pesananId);

      return true;
    } catch (e) {
      _pesanError = PesananService.pesanGagal(e);
      return false;
    } finally {
      _sedangMemperbarui = false;
      notifyListeners();
    }
  }

  Future<bool> ubahKapasitas(double kapasitasHarianKg) async {
    final user = AuthController.instance.currentUser;

    if (user?.role != 'merchant') {
      _pesanError = 'Hanya mitra yang dapat mengubah kapasitas';
      notifyListeners();
      return false;
    }

    _pesanError = null;
    _sedangMemperbarui = true;
    notifyListeners();

    try {
      await PesananService.ubahKapasitas(kapasitasHarianKg);
      await muatKapasitas();
      return true;
    } catch (e) {
      _pesanError = PesananService.pesanGagal(e);
      return false;
    } finally {
      _sedangMemperbarui = false;
      notifyListeners();
    }
  }

  void bersihkanInformasiOverload() {
    _informasiOverload = null;
    _pesanError = null;
    notifyListeners();
  }

  void bersihkanError() {
    _pesanError = null;
    notifyListeners();
  }

  void reset() {
    _daftarPesanan = [];
    _riwayatStatus = [];
    _pesananAktif = null;
    _kapasitas = null;
    _informasiOverload = null;
    _pesanError = null;
    _sedangMemuat = false;
    _sedangMemuatRiwayat = false;
    _sedangMemuatKapasitas = false;
    _sedangMemperbarui = false;
    notifyListeners();
  }
}
