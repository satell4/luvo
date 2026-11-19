class UserModel {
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

  UserModel({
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
  });
}
