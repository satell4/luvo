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
  static final Map<String, List<WilayahItem>> _cache = {};

  static Future<List<WilayahItem>> _ambil(String path) async {
    if (_cache.containsKey(path)) return _cache[path]!;
    final request = await _client.getUrl(Uri.parse('$_baseUrl/$path.json'));
    final response = await request.close().timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw Exception('Data wilayah gagal dimuat');
    final body = await response.transform(utf8.decoder).join();
    final data = (jsonDecode(body) as List)
        .map((item) => WilayahItem.fromJson(item as Map<String, dynamic>))
        .toList();
    _cache[path] = data;
    return data;
  }

  static Future<List<WilayahItem>> getProvinces() => _ambil('provinces');
  static Future<List<WilayahItem>> getRegencies(String id) => _ambil('regencies/$id');
  static Future<List<WilayahItem>> getDistricts(String id) => _ambil('districts/$id');
  static Future<List<WilayahItem>> getVillages(String id) => _ambil('villages/$id');
}
