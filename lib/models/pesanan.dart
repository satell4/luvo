import 'package:flutter/material.dart';

enum StatusPesanan { menungguKonfirmasi, diterima, ditolak }

String teksStatus(StatusPesanan status) {
  switch (status) {
    case StatusPesanan.menungguKonfirmasi:
      return 'Menunggu Konfirmasi';
    case StatusPesanan.diterima:
      return 'Diterima';
    case StatusPesanan.ditolak:
      return 'Ditolak';
  }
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
      nama: json['nama'],
      deskripsi: json['deskripsi'] ?? '',
      hargaPerKg: json['hargaPerKg'],
      estimasi: json['estimasi'] ?? '',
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
  String namaPelanggan;
  String alamat;
  double jarakKm;
  LayananPesanan layanan;
  double beratKg;
  String catatan;
  DateTime tanggalJemput;
  String jamJemput;
  TimeOfDay jamAntar;
  StatusPesanan status;
  String alasanTolak;
  DateTime? dibuatPada;

  Pesanan({
    this.id,
    required this.namaPelanggan,
    required this.alamat,
    required this.jarakKm,
    required this.layanan,
    required this.beratKg,
    required this.catatan,
    required this.tanggalJemput,
    required this.jamJemput,
    required this.jamAntar,
    this.status = StatusPesanan.menungguKonfirmasi,
    this.alasanTolak = '',
    this.dibuatPada,
  });

  Map<String, dynamic> toJson() {
    final String jam = jamAntar.hour.toString().padLeft(2, '0');
    final String menit = jamAntar.minute.toString().padLeft(2, '0');

    return {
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
  }

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    final List<String> bagianJam = json['jamAntar'].split(':');

    return Pesanan(
      id: json['id'],
      namaPelanggan: json['namaPelanggan'],
      alamat: json['alamat'],
      jarakKm: (json['jarakKm'] as num).toDouble(),
      layanan: LayananPesanan.fromJson(json['layanan']),
      beratKg: (json['beratKg'] as num).toDouble(),
      catatan: json['catatan'] ?? '',
      tanggalJemput: DateTime.parse(json['tanggalJemput']),
      jamJemput: json['jamJemput'],
      jamAntar: TimeOfDay(
        hour: int.parse(bagianJam[0]),
        minute: int.parse(bagianJam[1]),
      ),
      status: StatusPesanan.values.byName(json['status']),
      alasanTolak: json['alasanTolak'] ?? '',
      dibuatPada: DateTime.parse(json['dibuatPada']).toLocal(),
    );
  }
}
