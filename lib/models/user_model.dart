class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String role;
  final String? noHp;
  final String? alamat;
  final String? lokasi;
  final String? pinLokasiMaps;
  final String? provinsi;
  final String? kota;
  final String? kecamatan;
  final String? desa;
  final String jamAntarDefault;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.noHp,
    this.alamat,
    this.lokasi,
    this.pinLokasiMaps,
    this.provinsi,
    this.kota,
    this.kecamatan,
    this.desa,
    this.jamAntarDefault = '16:00',
  });

  factory UserModel.fromJson(Map<String, dynamic> json, {String password = ''}) {
    return UserModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString() ?? password,
      role: json['role']?.toString() ?? 'user',
      noHp: json['noHp']?.toString() ?? json['no_hp']?.toString(),
      alamat: json['alamat']?.toString(),
      lokasi: json['lokasi']?.toString(),
      pinLokasiMaps: json['pinLokasiMaps']?.toString() ??
          json['pin_lokasi_maps']?.toString(),
      provinsi: json['provinsi']?.toString(),
      kota: json['kota']?.toString(),
      kecamatan: json['kecamatan']?.toString(),
      desa: json['desa']?.toString(),
      jamAntarDefault: json['jamAntarDefault']?.toString() ??
          json['jam_antar_default']?.toString() ??
          '16:00',
    );
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? role,
    String? noHp,
    String? alamat,
    String? lokasi,
    String? pinLokasiMaps,
    String? provinsi,
    String? kota,
    String? kecamatan,
    String? desa,
    String? jamAntarDefault,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      noHp: noHp ?? this.noHp,
      alamat: alamat ?? this.alamat,
      lokasi: lokasi ?? this.lokasi,
      pinLokasiMaps: pinLokasiMaps ?? this.pinLokasiMaps,
      provinsi: provinsi ?? this.provinsi,
      kota: kota ?? this.kota,
      kecamatan: kecamatan ?? this.kecamatan,
      desa: desa ?? this.desa,
      jamAntarDefault: jamAntarDefault ?? this.jamAntarDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'noHp': noHp ?? '',
      'alamat': alamat ?? '',
      'lokasi': lokasi ?? '',
      'pinLokasiMaps': pinLokasiMaps ?? '',
      'provinsi': provinsi ?? '',
      'kota': kota ?? '',
      'kecamatan': kecamatan ?? '',
      'desa': desa ?? '',
      'jamAntarDefault': jamAntarDefault,
    };
  }
}
