import 'dart:convert';
import 'dart:io';

class WilayahItem {
  final String id;
  final String name;

  const WilayahItem({required this.id, required this.name});

  factory WilayahItem.fromJson(Map<String, dynamic> json) {
    return WilayahItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  // Format nama agar rapi (Title Case)
  String get formattedName {
    if (name.isEmpty) return '';
    return name.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WilayahItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => formattedName;
}

class WilayahService {
  static final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8);

  static const String _baseUrl =
      'https://www.emsifa.com/api-wilayah-indonesia/api';

  // Cache in-memory agar cepat dan tidak fetch berulang kali
  static List<WilayahItem>? _cachedProvinces;
  static final Map<String, List<WilayahItem>> _cachedRegencies = {};
  static final Map<String, List<WilayahItem>> _cachedDistricts = {};
  static final Map<String, List<WilayahItem>> _cachedVillages = {};

  /// 1. Ambil Semua Provinsi
  static Future<List<WilayahItem>> getProvinces() async {
    if (_cachedProvinces != null && _cachedProvinces!.isNotEmpty) {
      return _cachedProvinces!;
    }

    try {
      final uri = Uri.parse('$_baseUrl/provinces.json');
      final request = await _client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final List<dynamic> list = jsonDecode(body);
        final items = list.map((e) => WilayahItem.fromJson(e)).toList();
        if (items.isNotEmpty) {
          _cachedProvinces = items;
          return items;
        }
      }
    } catch (_) {}

    return _fallbackProvinces;
  }

  /// 2. Ambil Kota / Kabupaten berdasarkan ID Provinsi
  static Future<List<WilayahItem>> getRegencies(String provinceId) async {
    if (_cachedRegencies.containsKey(provinceId)) {
      return _cachedRegencies[provinceId]!;
    }

    try {
      final uri = Uri.parse('$_baseUrl/regencies/$provinceId.json');
      final request = await _client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final List<dynamic> list = jsonDecode(body);
        final items = list.map((e) => WilayahItem.fromJson(e)).toList();
        if (items.isNotEmpty) {
          _cachedRegencies[provinceId] = items;
          return items;
        }
      }
    } catch (_) {}

    return _fallbackRegencies[provinceId] ??
        _defaultRegenciesForUnknown(provinceId);
  }

  /// 3. Ambil Kecamatan berdasarkan ID Kota / Kabupaten
  static Future<List<WilayahItem>> getDistricts(String regencyId) async {
    if (_cachedDistricts.containsKey(regencyId)) {
      return _cachedDistricts[regencyId]!;
    }

    try {
      final uri = Uri.parse('$_baseUrl/districts/$regencyId.json');
      final request = await _client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final List<dynamic> list = jsonDecode(body);
        final items = list.map((e) => WilayahItem.fromJson(e)).toList();
        if (items.isNotEmpty) {
          _cachedDistricts[regencyId] = items;
          return items;
        }
      }
    } catch (_) {}

    return _fallbackDistricts[regencyId] ??
        _defaultDistrictsForUnknown(regencyId);
  }

  /// 4. Ambil Desa / Kelurahan berdasarkan ID Kecamatan
  static Future<List<WilayahItem>> getVillages(String districtId) async {
    if (_cachedVillages.containsKey(districtId)) {
      return _cachedVillages[districtId]!;
    }

    try {
      final uri = Uri.parse('$_baseUrl/villages/$districtId.json');
      final request = await _client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final List<dynamic> list = jsonDecode(body);
        final items = list.map((e) => WilayahItem.fromJson(e)).toList();
        if (items.isNotEmpty) {
          _cachedVillages[districtId] = items;
          return items;
        }
      }
    } catch (_) {}

    return _fallbackVillages[districtId] ??
        _defaultVillagesForUnknown(districtId);
  }

  // --- FALLBACK DATA OFFLINE (Bila jaringan offline atau lambat) ---

  static final List<WilayahItem> _fallbackProvinces = const [
    WilayahItem(id: '32', name: 'JAWA BARAT'),
    WilayahItem(id: '31', name: 'DKI JAKARTA'),
    WilayahItem(id: '33', name: 'JAWA TENGAH'),
    WilayahItem(id: '34', name: 'DI YOGYAKARTA'),
    WilayahItem(id: '35', name: 'JAWA TIMUR'),
    WilayahItem(id: '36', name: 'BANTEN'),
    WilayahItem(id: '51', name: 'BALI'),
    WilayahItem(id: '12', name: 'SUMATERA UTARA'),
    WilayahItem(id: '13', name: 'SUMATERA BARAT'),
    WilayahItem(id: '16', name: 'SUMATERA SELATAN'),
    WilayahItem(id: '73', name: 'SULAWESI SELATAN'),
  ];

  static final Map<String, List<WilayahItem>> _fallbackRegencies = {
    '32': const [
      WilayahItem(id: '3204', name: 'KABUPATEN BANDUNG'),
      WilayahItem(id: '3273', name: 'KOTA BANDUNG'),
      WilayahItem(id: '3277', name: 'KOTA CIMAHI'),
      WilayahItem(id: '3217', name: 'KABUPATEN BANDUNG BARAT'),
      WilayahItem(id: '3201', name: 'KABUPATEN BOGOR'),
      WilayahItem(id: '3271', name: 'KOTA BOGOR'),
      WilayahItem(id: '3275', name: 'KOTA BEKASI'),
      WilayahItem(id: '3276', name: 'KOTA DEPOK'),
    ],
    '31': const [
      WilayahItem(id: '3171', name: 'KOTA ADM. JAKARTA SELATAN'),
      WilayahItem(id: '3172', name: 'KOTA ADM. JAKARTA TIMUR'),
      WilayahItem(id: '3173', name: 'KOTA ADM. JAKARTA PUSAT'),
      WilayahItem(id: '3174', name: 'KOTA ADM. JAKARTA BARAT'),
      WilayahItem(id: '3175', name: 'KOTA ADM. JAKARTA UTARA'),
    ],
  };

  static final Map<String, List<WilayahItem>> _fallbackDistricts = {
    '3204': const [
      WilayahItem(id: '3204270', name: 'DAYEUHKOLOT'),
      WilayahItem(id: '3204280', name: 'BOJONGSOANG'),
      WilayahItem(id: '3204140', name: 'BALEENDAH'),
      WilayahItem(id: '3204190', name: 'SOREANG'),
      WilayahItem(id: '3204180', name: 'KATAPANG'),
      WilayahItem(id: '3204260', name: 'MARGAHAYU'),
    ],
    '3273': const [
      WilayahItem(id: '3273110', name: 'COBLONG'),
      WilayahItem(id: '3273010', name: 'SUKASARI'),
      WilayahItem(id: '3273050', name: 'LENGKONG'),
      WilayahItem(id: '3273150', name: 'BUAHBATU'),
    ],
  };

  static final Map<String, List<WilayahItem>> _fallbackVillages = {
    '3204270': const [
      WilayahItem(id: '3204270004', name: 'DAYEUHKOLOT'),
      WilayahItem(id: '3204270006', name: 'SUKAPURA'),
      WilayahItem(id: '3204270005', name: 'CITEUREUP'),
      WilayahItem(id: '3204270003', name: 'PASAWAHAN'),
      WilayahItem(id: '3204270001', name: 'CANGKUANG KULON'),
      WilayahItem(id: '3204270002', name: 'CANGKUANG WETAN'),
    ],
    '3204280': const [
      WilayahItem(id: '3204280001', name: 'BOJONGSOANG'),
      WilayahItem(id: '3204280002', name: 'BOJONGSARI'),
      WilayahItem(id: '3204280003', name: 'LENGKONSARI'),
      WilayahItem(id: '3204280004', name: 'BUAHBATU'),
    ],
  };

  static List<WilayahItem> _defaultRegenciesForUnknown(String provinceId) => [
        WilayahItem(id: '${provinceId}01', name: 'KABUPATEN PUSAT'),
        WilayahItem(id: '${provinceId}71', name: 'KOTA UTAMA'),
      ];

  static List<WilayahItem> _defaultDistrictsForUnknown(String regencyId) => [
        WilayahItem(id: '${regencyId}01', name: 'KECAMATAN PUSAT'),
        WilayahItem(id: '${regencyId}02', name: 'KECAMATAN SELATAN'),
      ];

  static List<WilayahItem> _defaultVillagesForUnknown(String districtId) => [
        WilayahItem(id: '${districtId}01', name: 'KELURAHAN SATU'),
        WilayahItem(id: '${districtId}02', name: 'DESA DUA'),
      ];
}
