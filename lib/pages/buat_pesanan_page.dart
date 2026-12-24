import 'dart:async';
import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../controllers/pesanan_controller.dart';
import '../data/opsi_pesanan.dart';
import '../models/pesanan.dart';
import '../models/laundry.dart';
import '../theme/app_colors.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import '../utils/hitung_jarak.dart';
import '../widgets/kartu_bagian.dart';
import '../widgets/pilihan_layanan.dart';
import 'ringkasan_pesanan_page.dart';

class BuatPesananPage extends StatefulWidget {
  final Laundry laundry;

  const BuatPesananPage({super.key, required this.laundry});

  @override
  State<BuatPesananPage> createState() => _BuatPesananPageState();
}

class _BuatPesananPageState extends State<BuatPesananPage> {
  final controller = PesananController.instance;

  late final _layanan = widget.laundry.layanan
      .map((layanan) {
        final harga = layanan.hargaPerKg;
        if (harga == null) return null;

        return LayananPesanan(
          nama: layanan.nama,
          deskripsi: widget.laundry.nama,
          hargaPerKg: harga,
          estimasi: layanan.estimasi,
          ikon: Icons.local_laundry_service_rounded,
        );
      })
      .whereType<LayananPesanan>()
      .toList();

  LayananPesanan? layananDipilih;
  final beratController = TextEditingController();
  final catatanController = TextEditingController();

  DateTime? tanggalJemput;
  String? jamJemput;
  TimeOfDay jamAntar = jamAntarDefault;

  double jarakKm = 0;
  bool jarakDariPin = false;

  Timer? _timerKapasitas;
  int _nomorPemeriksaan = 0;
  bool _sedangPeriksaKapasitas = false;
  bool _kapasitasTerverifikasi = false;
  String? _errorKapasitas;

  @override
  void initState() {
    super.initState();
    _inisialisasiJamAntar();
    _hitungJarak();
  }

  void _hitungJarak() {
    final user = AuthController.instance.currentUser;
    final pinPelanggan = ambilKoordinat(user?.pinLokasiMaps);

    if (pinPelanggan == null) return;

    final hasil = hitungJarakKm(
      pinPelanggan[0],
      pinPelanggan[1],
      widget.laundry.latitude,
      widget.laundry.longitude,
    );

    if (hasil == null) return;

    jarakKm = hasil;
    jarakDariPin = true;
  }

  String get alamatPelanggan {
    final alamat = AuthController.instance.currentUser?.alamat ?? '';
    return alamat;
  }

  void _inisialisasiJamAntar() {
    final user = AuthController.instance.currentUser;

    if (user != null && user.jamAntarDefault.isNotEmpty) {
      final parts = user.jamAntarDefault.split(':');

      if (parts.length >= 2) {
        final h = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);

        if (h != null && m != null) {
          jamAntar = TimeOfDay(hour: h, minute: m);
          return;
        }
      }
    }

    jamAntar = jamAntarDefault;
  }

  @override
  void dispose() {
    _timerKapasitas?.cancel();
    beratController.dispose();
    catatanController.dispose();
    super.dispose();
  }

  String _tanggalApi(DateTime tanggal) {
    final tahun = tanggal.year.toString().padLeft(4, '0');
    final bulan = tanggal.month.toString().padLeft(2, '0');
    final hari = tanggal.day.toString().padLeft(2, '0');

    return '$tahun-$bulan-$hari';
  }

  Future<void> pilihTanggal() async {
    final hariIni = DateTime.now();

    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggalJemput ?? hariIni,
      firstDate: DateTime(hariIni.year, hariIni.month, hariIni.day),
      lastDate: hariIni.add(const Duration(days: 7)),
    );

    if (hasil == null || !mounted) return;

    setState(() {
      tanggalJemput = hasil;
      jamJemput = null;
    });

    _jadwalkanPemeriksaanKapasitas(langsung: true);
  }

  Future<void> pilihJamAntar() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: jamAntar,
    );

    if (hasil != null) {
      setState(() {
        jamAntar = hasil;
      });
    }
  }

  double ambilBerat() {
    final teks = beratController.text.replaceAll(',', '.');
    return double.tryParse(teks) ?? 0;
  }

  void _jadwalkanPemeriksaanKapasitas({
    bool langsung = false,
  }) {
    _timerKapasitas?.cancel();
    _nomorPemeriksaan++;

    setState(() {
      _kapasitasTerverifikasi = false;
      _errorKapasitas = null;
    });

    if (tanggalJemput == null || ambilBerat() <= 0) {
      setState(() {
        _sedangPeriksaKapasitas = false;
      });
      return;
    }

    final nomor = _nomorPemeriksaan;

    _timerKapasitas = Timer(
      langsung ? Duration.zero : const Duration(milliseconds: 500),
      () => _periksaKapasitas(nomor),
    );
  }

  Future<void> _periksaKapasitas(int nomor) async {
    if (tanggalJemput == null || ambilBerat() <= 0) return;

    final tanggal = _tanggalApi(tanggalJemput!);
    final berat = ambilBerat();

    setState(() {
      _sedangPeriksaKapasitas = true;
    });

    await controller.periksaKapasitas(
      tanggal: tanggal,
      beratKg: berat,
    );

    if (!mounted || nomor != _nomorPemeriksaan) return;

    setState(() {
      _sedangPeriksaKapasitas = false;

      if (controller.pesanError != null) {
        _errorKapasitas = controller.pesanError;
        _kapasitasTerverifikasi = false;
      } else if (controller.kapasitas == null ||
          controller.kapasitas!.tanggal != tanggal) {
        _errorKapasitas = 'Data kapasitas belum tersedia';
        _kapasitasTerverifikasi = false;
      } else {
        _kapasitasTerverifikasi = true;

        if (!controller.kapasitas!.slotTersedia) {
          jamJemput = null;
        }
      }
    });
  }

  String? pesanKurang() {
    if (namaPelanggan.isEmpty || alamatPelanggan.isEmpty || !jarakDariPin) {
      return 'Lengkapi alamat dan pin lokasi di profil terlebih dahulu';
    }

    if (layananDipilih == null) {
      return 'Pilih layanan terlebih dahulu';
    }

    if (ambilBerat() <= 0) {
      return 'Isi perkiraan berat lebih dari 0 kg';
    }

    if (ambilBerat() > 100) {
      return 'Berat cucian maksimal 100 kg';
    }

    if (tanggalJemput == null) {
      return 'Pilih tanggal penjemputan';
    }

    if (_sedangPeriksaKapasitas || !_kapasitasTerverifikasi) {
      return 'Tunggu pemeriksaan kapasitas';
    }

    if (_errorKapasitas != null) {
      return 'Kapasitas belum dapat diperiksa';
    }

    if (controller.kapasitas?.slotTersedia != true) {
      return 'Kapasitas laundry pada tanggal tersebut sudah penuh';
    }

    if (jamJemput == null) {
      return 'Pilih jam penjemputan';
    }

    return null;
  }

  int hitungBiayaLayanan() {
    if (layananDipilih == null) return 0;

    return (layananDipilih!.hargaPerKg * ambilBerat()).round();
  }

  int hitungBiayaAntarJemput() {
    return (tarifAntarJemputPerKm * jarakKm).round();
  }

  int hitungTotal() {
    return hitungBiayaLayanan() + hitungBiayaAntarJemput();
  }

  String get namaPelanggan {
    final nama = AuthController.instance.currentUser?.name ?? '';
    return nama;
  }

  void lihatRingkasan() {
    if (pesanKurang() != null) return;

    FocusManager.instance.primaryFocus?.unfocus();

    final pesanan = Pesanan(
      namaPelanggan: namaPelanggan,
      alamat: alamatPelanggan,
      jarakKm: jarakKm,
      layanan: layananDipilih!,
      beratKg: ambilBerat(),
      catatan: catatanController.text.trim(),
      tanggalJemput: tanggalJemput!,
      jamJemput: jamJemput!,
      jamAntar: jamAntar,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RingkasanPesananPage(
          pesanan: pesanan,
        ),
      ),
    );
  }

  Widget barisHarga(String label, int harga, bool tebal) {
    final gaya = TextStyle(
      fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: gaya),
          Text(formatRupiah(harga), style: gaya),
        ],
      ),
    );
  }

  Widget _informasiKapasitas() {
    if (_sedangPeriksaKapasitas) {
      return const Row(
        children: [
          SizedBox(
            width: 17,
            height: 17,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 10),
          Expanded(child: Text('Memeriksa kapasitas laundry...')),
        ],
      );
    }

    if (_errorKapasitas != null) {
      return Text(
        _errorKapasitas!,
        style: const TextStyle(
          color: AppColors.merah,
          fontSize: 12,
        ),
      );
    }

    if (!_kapasitasTerverifikasi || controller.kapasitas == null) {
      return const Text(
        'Pilih tanggal dan isi berat cucian untuk memeriksa kapasitas.',
        style: TextStyle(
          color: AppColors.teksAbu,
          fontSize: 12,
        ),
      );
    }

    final kapasitas = controller.kapasitas!;

    if (kapasitas.kapasitasHarianKg == null) {
      return const Text(
        'Mitra belum menetapkan batas kapasitas harian.',
        style: TextStyle(
          color: AppColors.teksAbu,
          fontSize: 12,
        ),
      );
    }

    if (!kapasitas.slotTersedia) {
      return Text(
        'Kapasitas penuh. ${kapasitas.terpakaiKg} kg dari ${kapasitas.kapasitasHarianKg} kg sudah digunakan. Silakan pilih tanggal lain.',
        style: const TextStyle(
          color: AppColors.merah,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    if (kapasitas.overload) {
      return Text(
        'Perkiraan pesanan membuat kapasitas terlampaui sebesar ${kapasitas.kelebihanKg} kg. Estimasi akan disesuaikan dan memerlukan persetujuanmu pada halaman ringkasan.',
        style: const TextStyle(
          color: AppColors.kuning,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return Text(
      'Kapasitas: ${kapasitas.terpakaiKg} kg terpakai dari ${kapasitas.kapasitasHarianKg} kg. Sisa ${kapasitas.sisaKg} kg.',
      style: const TextStyle(
        color: AppColors.accent,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _pilihanSlot() {
    final kapasitas = controller.kapasitas;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: daftarSlotJemput.map((slot) {
        final tanggalSudahDicek = _kapasitasTerverifikasi &&
            kapasitas != null;

        final kapasitasTersedia = tanggalSudahDicek &&
            kapasitas.slotTersedia;

        final tersedia = slot.tersedia && kapasitasTersedia;
        final dipilih = jamJemput == slot.jam;

        return ChoiceChip(
          label: Text(
            !slot.tersedia
                ? '${slot.jam} (penuh)'
                : !kapasitasTersedia && tanggalJemput != null
                    ? '${slot.jam} (tidak tersedia)'
                    : slot.jam,
          ),
          selected: dipilih,
          selectedColor: AppColors.primary,
          checkmarkColor: AppColors.putih,
          labelStyle: TextStyle(
            color: dipilih ? AppColors.putih : AppColors.teks,
          ),
          onSelected: tersedia
              ? (pilih) {
                  setState(() {
                    jamJemput = pilih ? slot.jam : null;
                  });
                }
              : null,
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pesan = pesanKurang();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Pesanan'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pesan != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    pesan,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.merah,
                      fontSize: 12,
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: pesan == null ? lihatRingkasan : null,
                  child: const Text('Lihat Ringkasan'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KartuBagian(
            judul: 'Alamat Penjemputan',
            ikon: Icons.location_on,
            isi: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  namaPelanggan,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  alamatPelanggan,
                  style: const TextStyle(
                    color: AppColors.teksAbu,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Jarak ke laundry: $jarakKm km'),
                if (!jarakDariPin)
                  const Text(
                    'Pin lokasi belum diatur, jarak memakai perkiraan',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.teksAbu,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Pilih Layanan',
            ikon: Icons.local_laundry_service,
            isi: Column(
              children: _layanan.map((layanan) {
                return PilihanLayanan(
                  layanan: layanan,
                  dipilih: layananDipilih == layanan,
                  onTap: () {
                    setState(() {
                      layananDipilih = layanan;
                    });
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Perkiraan Berat',
            ikon: Icons.scale,
            isi: TextField(
              controller: beratController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Contoh: 3',
                suffixText: 'kg',
                helperText: 'Berat akhir dikonfirmasi setelah ditimbang mitra',
                errorText: beratController.text.isNotEmpty &&
                        ambilBerat() <= 0
                    ? 'Berat harus angka lebih dari 0'
                    : null,
              ),
              onChanged: (teks) {
                setState(() {});
                _jadwalkanPemeriksaanKapasitas();
              },
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Catatan Khusus',
            ikon: Icons.edit_note,
            isi: TextField(
              controller: catatanController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Contoh: pisahkan pakaian putih (opsional)',
              ),
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Jadwal Penjemputan',
            ikon: Icons.calendar_month,
            isi: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: pilihTanggal,
                  icon: const Icon(Icons.event),
                  label: Text(
                    tanggalJemput == null
                        ? 'Pilih tanggal'
                        : formatTanggal(tanggalJemput!),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Pilih jam penjemputan:'),
                const SizedBox(height: 8),
                _pilihanSlot(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Kapasitas Harian Laundry',
            ikon: Icons.scale_rounded,
            isi: _informasiKapasitas(),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Jadwal Pengantaran',
            ikon: Icons.delivery_dining,
            isi: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Diantar pukul ${formatJam(jamAntar)}'),
              trailing: TextButton(
                onPressed: pilihJamAntar,
                child: const Text('Ubah'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Rincian Harga',
            ikon: Icons.payments,
            isi: layananDipilih == null || ambilBerat() <= 0
                ? const Text(
                    'Pilih layanan dan isi berat untuk melihat harga',
                    style: TextStyle(
                      color: AppColors.teksAbu,
                    ),
                  )
                : Column(
                    children: [
                      barisHarga(
                        'Layanan (${beratController.text} kg x ${formatRupiah(layananDipilih!.hargaPerKg)})',
                        hitungBiayaLayanan(),
                        false,
                      ),
                      barisHarga(
                        'Antar-jemput ($jarakKm km)',
                        hitungBiayaAntarJemput(),
                        false,
                      ),
                      const Divider(),
                      barisHarga(
                        'Total Estimasi',
                        hitungTotal(),
                        true,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Harga akhir dikonfirmasi setelah cucian ditimbang mitra.',
                        style: TextStyle(
                          color: AppColors.teksAbu,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
