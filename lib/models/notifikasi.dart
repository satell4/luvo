enum TipeNotifikasi {
  konfirmasi,
  perubahanStatus,
  pesananBaru,
  ditolak,
  info,
}

class ItemNotifikasi {
  final String id;
  final int? userId;
  final String judul;
  final String pesan;
  final DateTime waktu;
  final TipeNotifikasi tipe;
  final int? pesananId;
  bool dibaca;

  ItemNotifikasi({
    required this.id,
    this.userId,
    required this.judul,
    required this.pesan,
    required this.waktu,
    required this.tipe,
    this.pesananId,
    this.dibaca = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'judul': judul,
    'pesan': pesan,
    'waktu': waktu.toIso8601String(),
    'tipe': tipe.name,
    'pesananId': pesananId,
    'dibaca': dibaca,
  };

  factory ItemNotifikasi.fromJson(Map<String, dynamic> json) => ItemNotifikasi(
    id: json['id']?.toString() ?? '',
    userId: json['userId'] is int
        ? json['userId'] as int
        : int.tryParse(json['userId']?.toString() ?? ''),
    judul: json['judul']?.toString() ?? '',
    pesan: json['pesan']?.toString() ?? '',
    waktu: json['waktu'] != null
        ? DateTime.tryParse(json['waktu'].toString()) ?? DateTime.now()
        : DateTime.now(),
    tipe: TipeNotifikasi.values.firstWhere(
      (t) => t.name == json['tipe'],
      orElse: () => TipeNotifikasi.info,
    ),
    pesananId: json['pesananId'] is int
        ? json['pesananId'] as int
        : int.tryParse(json['pesananId']?.toString() ?? ''),
    dibaca: json['dibaca'] == true,
  );
}
