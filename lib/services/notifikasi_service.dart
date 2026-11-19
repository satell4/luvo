import 'package:flutter/material.dart';
import '../models/notifikasi.dart';

class NotifikasiService extends ChangeNotifier {
  NotifikasiService._() {
    _inisialisasiDummy();
  }

  static final NotifikasiService instance = NotifikasiService._();

  final List<ItemNotifikasi> _daftar = [];

  List<ItemNotifikasi> get daftar => List.unmodifiable(_daftar);

  int get jumlahBelumDibaca => _daftar.where((n) => !n.dibaca).length;

  void _inisialisasiDummy() {
    _daftar.addAll([
      ItemNotifikasi(
        id: 'notif-1',
        judul: 'Pesanan Dikonfirmasi',
        pesan:
            'Pesanan laundry kilat Anda #102 telah dikonfirmasi dan siap diproses.',
        waktu: DateTime.now().subtract(const Duration(minutes: 15)),
        tipe: TipeNotifikasi.konfirmasi,
        pesananId: 102,
        dibaca: false,
      ),
      ItemNotifikasi(
        id: 'notif-2',
        judul: 'Status: Sedang Dikerjakan',
        pesan: 'Pakaian Anda di pesanan #101 sedang dicuci dan disetrika rapi.',
        waktu: DateTime.now().subtract(const Duration(hours: 2)),
        tipe: TipeNotifikasi.perubahanStatus,
        pesananId: 101,
        dibaca: false,
      ),
      ItemNotifikasi(
        id: 'notif-3',
        judul: 'Pesanan Baru Masuk',
        pesan:
            'Anda memiliki 1 pesanan baru dari Rizkya menunggu konfirmasi.',
        waktu: DateTime.now().subtract(const Duration(hours: 5)),
        tipe: TipeNotifikasi.pesananBaru,
        pesananId: 103,
        dibaca: true,
      ),
      ItemNotifikasi(
        id: 'notif-4',
        judul: 'Selamat Datang di Luvo!',
        pesan:
            'Atur jam pengantaran default di menu profil untuk kemudahan pemesanan.',
        waktu: DateTime.now().subtract(const Duration(days: 1)),
        tipe: TipeNotifikasi.info,
        dibaca: true,
      ),
    ]);
  }

  void tambahNotifikasi({
    required String judul,
    required String pesan,
    required TipeNotifikasi tipe,
    int? pesananId,
    BuildContext? context,
  }) {
    final item = ItemNotifikasi(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      judul: judul,
      pesan: pesan,
      waktu: DateTime.now(),
      tipe: tipe,
      pesananId: pesananId,
      dibaca: false,
    );

    _daftar.insert(0, item);
    notifyListeners();

    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.notifications_active_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      pesan,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void tandaiDibaca(String id) {
    final index = _daftar.indexWhere((n) => n.id == id);
    if (index != -1 && !_daftar[index].dibaca) {
      _daftar[index].dibaca = true;
      notifyListeners();
    }
  }

  void tandaiSemuaDibaca() {
    bool adaPerubahan = false;
    for (final item in _daftar) {
      if (!item.dibaca) {
        item.dibaca = true;
        adaPerubahan = true;
      }
    }
    if (adaPerubahan) {
      notifyListeners();
    }
  }

  void hapusNotifikasi(String id) {
    _daftar.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void bersihkanSemua() {
    _daftar.clear();
    notifyListeners();
  }
}
