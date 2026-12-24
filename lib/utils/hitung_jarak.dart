import 'dart:math';

double? hitungJarakKm(
  double? lat1,
  double? lng1,
  double? lat2,
  double? lng2,
) {
  if (lat1 == null || lng1 == null || lat2 == null || lng2 == null) {
    return null;
  }

  const jariJariBumiKm = 6371.0;

  final selisihLat = (lat2 - lat1) * pi / 180;
  final selisihLng = (lng2 - lng1) * pi / 180;

  final a = sin(selisihLat / 2) * sin(selisihLat / 2) +
      cos(lat1 * pi / 180) *
          cos(lat2 * pi / 180) *
          sin(selisihLng / 2) *
          sin(selisihLng / 2);

  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  final jarak = jariJariBumiKm * c;

  return (jarak * 10).round() / 10;
}

List<double>? ambilKoordinat(String? teks) {
  if (teks == null || teks.trim().isEmpty) return null;

  final bagian = teks.split(',');
  if (bagian.length != 2) return null;

  final lat = double.tryParse(bagian[0].trim());
  final lng = double.tryParse(bagian[1].trim());
  if (lat == null || lng == null) return null;

  return [lat, lng];
}
