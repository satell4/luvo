import 'package:flutter/material.dart';

enum StatusPesanan {
  menungguKonfirmasi,
  diterima,
  dijemput,
  sedangDikerjakan,
  siapDiantar,
  selesai,
  ditolak,
  dibatalkan,
}

String teksStatus(StatusPesanan status) {
  switch (status) {
    case StatusPesanan.menungguKonfirmasi:
      return 'Menunggu Konfirmasi';
    case StatusPesanan.diterima:
      return 'Diterima';
    case StatusPesanan.dijemput:
      return 'Dijemput';
    case StatusPesanan.sedangDikerjakan:
      return 'Sedang Dikerjakan';
    case StatusPesanan.siapDiantar:
      return 'Siap Diantar';
    case StatusPesanan.selesai:
      return 'Selesai';
    case StatusPesanan.ditolak:
      return 'Ditolak';
    case StatusPesanan.dibatalkan:
      return 'Dibatalkan';
  }
}

StatusPesanan statusDariJson(dynamic value) {
  return StatusPesanan.values.firstWhere(
    (status) => status.name == value?.toString(),
    orElse: () => StatusPesanan.menungguKonfirmasi,
  );
}

class LayananPesanan {
  final String nama;
  final String deskripsi;
  final int hargaPerKg;
  final String estimasi;
  final IconData ikon;

  LayananPesanan({
    required this.nama,
    required this.deskripsi,
    required this.hargaPerKg,
    required this.estimasi,
    required this.ikon,
  });

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'deskripsi': deskripsi,
      'hargaPerKg': hargaPerKg,
      'estimasi': estimasi,
    };
  }

  factory LayananPesanan.fromJson(Map<String, dynamic> json) {
    return LayananPesanan(
      nama: json['nama']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      hargaPerKg: (json['hargaPerKg'] as num?)?.toInt() ?? 0,
      estimasi: json['estimasi']?.toString() ?? '',
      ikon: Icons.local_laundry_service,
    );
  }
}

class SlotWaktu {
  final String jam;
  final bool tersedia;

  SlotWaktu({required this.jam, required this.tersedia});
}

class Pesanan {
  int? id;
  int? userId;
  String namaPelanggan;
  String alamat;
  double jarakKm;
  LayananPesanan layanan;
  double beratKg;
  double? beratAkhirKg;
  String catatan;
  DateTime tanggalJemput;
  String jamJemput;
  TimeOfDay jamAntar;
  StatusPesanan status;
  String alasanTolak;
  DateTime? dibuatPada;
  int biayaLayanan;
  int biayaAntarJemput;
  int totalHarga;
  String estimasiSelesai;
  int tambahanEstimasiHari;
  String fotoDokumentasiUrl;

  Pesanan({
    this.id,
    this.userId,
    required this.namaPelanggan,
    required this.alamat,
    required this.jarakKm,
    required this.layanan,
    required this.beratKg,
    this.beratAkhirKg,
    required this.catatan,
    required this.tanggalJemput,
    required this.jamJemput,
    required this.jamAntar,
    this.status = StatusPesanan.menungguKonfirmasi,
    this.alasanTolak = '',
    this.dibuatPada,
    this.biayaLayanan = 0,
    this.biayaAntarJemput = 0,
    this.totalHarga = 0,
    this.estimasiSelesai = '',
    this.tambahanEstimasiHari = 0,
    this.fotoDokumentasiUrl = '',
  });

  Map<String, dynamic> toJson({int? userId}) {
    final jam = jamAntar.hour.toString().padLeft(2, '0');
    final menit = jamAntar.minute.toString().padLeft(2, '0');
    final idPengguna = userId ?? this.userId;

    final data = <String, dynamic>{
      'namaPelanggan': namaPelanggan,
      'alamat': alamat,
      'jarakKm': jarakKm,
      'layanan': layanan.toJson(),
      'beratKg': beratKg,
      'catatan': catatan,
      'tanggalJemput': tanggalJemput.toIso8601String().substring(0, 10),
      'jamJemput': jamJemput,
      'jamAntar': '$jam:$menit',
    };

    if (idPengguna != null) {
      data['userId'] = idPengguna;
    }

    return data;
  }

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    final layananJson = json['layanan'] is Map
        ? Map<String, dynamic>.from(json['layanan'])
        : <String, dynamic>{};

    final bagianJam = (json['jamAntar'] ?? '16:00').toString().split(':');
    final tanggalDibuat = json['dibuatPada']?.toString() ?? '';

    return Pesanan(
      id: int.tryParse(json['id']?.toString() ?? ''),
      userId: int.tryParse(json['userId']?.toString() ?? ''),
      namaPelanggan: json['namaPelanggan']?.toString() ?? '',
      alamat: json['alamat']?.toString() ?? '',
      jarakKm: (json['jarakKm'] as num?)?.toDouble() ?? 0,
      layanan: LayananPesanan.fromJson(layananJson),
      beratKg: (json['beratKg'] as num?)?.toDouble() ?? 0,
      beratAkhirKg: (json['beratAkhirKg'] as num?)?.toDouble(),
      catatan: json['catatan']?.toString() ?? '',
      tanggalJemput:
          DateTime.tryParse(json['tanggalJemput']?.toString() ?? '') ??
          DateTime.now(),
      jamJemput: json['jamJemput']?.toString() ?? '',
      jamAntar: TimeOfDay(
        hour: int.tryParse(bagianJam[0]) ?? 16,
        minute: bagianJam.length > 1 ? int.tryParse(bagianJam[1]) ?? 0 : 0,
      ),
      status: statusDariJson(json['status']),
      alasanTolak: json['alasanTolak']?.toString() ?? '',
      dibuatPada: tanggalDibuat.isEmpty
          ? null
          : DateTime.tryParse(tanggalDibuat)?.toLocal(),
      biayaLayanan: (json['biayaLayanan'] as num?)?.toInt() ?? 0,
      biayaAntarJemput: (json['biayaAntarJemput'] as num?)?.toInt() ?? 0,
      totalHarga: (json['totalHarga'] as num?)?.toInt() ?? 0,
      estimasiSelesai: json['estimasiSelesai']?.toString() ?? '',
      tambahanEstimasiHari:
          (json['tambahanEstimasiHari'] as num?)?.toInt() ?? 0,
      fotoDokumentasiUrl: json['fotoDokumentasiUrl']?.toString() ?? '',
    );
  }

  double get beratDipakai => beratAkhirKg ?? beratKg;
}

class RiwayatStatusPesanan {
  final int id;
  final int pesananId;
  final StatusPesanan status;
  final String keterangan;
  final DateTime dibuatPada;

  RiwayatStatusPesanan({
    required this.id,
    required this.pesananId,
    required this.status,
    required this.keterangan,
    required this.dibuatPada,
  });

  factory RiwayatStatusPesanan.fromJson(Map<String, dynamic> json) {
    return RiwayatStatusPesanan(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      pesananId: int.tryParse(json['pesananId']?.toString() ?? '') ?? 0,
      status: statusDariJson(json['status']),
      keterangan: json['keterangan']?.toString() ?? '',
      dibuatPada:
          DateTime.tryParse(json['dibuatPada']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }
}

class KapasitasHarian {
  final String tanggal;
  final double? kapasitasHarianKg;
  final double terpakaiKg;
  final double? sisaKg;
  final double proyeksiKg;
  final double kelebihanKg;
  final int tambahanEstimasiHari;
  final bool slotTersedia;
  final bool overload;

  KapasitasHarian({
    required this.tanggal,
    required this.kapasitasHarianKg,
    required this.terpakaiKg,
    required this.sisaKg,
    this.proyeksiKg = 0,
    this.kelebihanKg = 0,
    this.tambahanEstimasiHari = 0,
    this.slotTersedia = true,
    required this.overload,
  });

  factory KapasitasHarian.fromJson(Map<String, dynamic> json) {
    return KapasitasHarian(
      tanggal: json['tanggal']?.toString() ?? '',
      kapasitasHarianKg: (json['kapasitasHarianKg'] as num?)?.toDouble(),
      terpakaiKg: (json['terpakaiKg'] as num?)?.toDouble() ?? 0,
      sisaKg: (json['sisaKg'] as num?)?.toDouble(),
      proyeksiKg: (json['proyeksiKg'] as num?)?.toDouble() ?? 0,
      kelebihanKg: (json['kelebihanKg'] as num?)?.toDouble() ?? 0,
      tambahanEstimasiHari:
          (json['tambahanEstimasiHari'] as num?)?.toInt() ?? 0,
      slotTersedia: json['slotTersedia'] != false,
      overload: json['overload'] == true,
    );
  }
}

class InformasiOverload {
  final String pesan;
  final KapasitasHarian? kapasitas;
  final int tambahanEstimasiHari;
  final String estimasiSelesai;
  final String? tanggalJemputAlternatif;
  final String? estimasiSelesaiAlternatif;

  InformasiOverload({
    required this.pesan,
    this.kapasitas,
    required this.tambahanEstimasiHari,
    required this.estimasiSelesai,
    this.tanggalJemputAlternatif,
    this.estimasiSelesaiAlternatif,
  });

  factory InformasiOverload.fromJson(Map<String, dynamic> json) {
    final kapasitasJson = json['kapasitas'] is Map
        ? Map<String, dynamic>.from(json['kapasitas'])
        : null;

    final opsiJson = json['opsiPenyesuaian'] is Map
        ? Map<String, dynamic>.from(json['opsiPenyesuaian'])
        : <String, dynamic>{};

    final tambahJson = opsiJson['tambahEstimasi'] is Map
        ? Map<String, dynamic>.from(opsiJson['tambahEstimasi'])
        : <String, dynamic>{};

    final geserJson = opsiJson['geserJadwal'] is Map
        ? Map<String, dynamic>.from(opsiJson['geserJadwal'])
        : null;

    return InformasiOverload(
      pesan: json['pesan']?.toString() ?? 'Kapasitas harian terlampaui',
      kapasitas: kapasitasJson == null
          ? null
          : KapasitasHarian.fromJson(kapasitasJson),
      tambahanEstimasiHari:
          (tambahJson['tambahanEstimasiHari'] as num?)?.toInt() ?? 0,
      estimasiSelesai: tambahJson['estimasiSelesai']?.toString() ?? '',
      tanggalJemputAlternatif: geserJson?['tanggalJemput']?.toString(),
      estimasiSelesaiAlternatif: geserJson?['estimasiSelesai']?.toString(),
    );
  }
}
