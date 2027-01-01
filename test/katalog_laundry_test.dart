import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:luvo/data/katalog_laundry_repository.dart';
import 'package:luvo/pages/dashboard_page.dart';
import 'package:luvo/pages/detail_laundry_page.dart';

const _laundry = {
  'id': 17,
  'nama': 'Laundry dari Server',
  'lokasi': 'Alamat mitra',
  'jam_operasional': '08.00 - 20.00',
  'latitude': -6.9,
  'longitude': 107.6,
  'layanan': [
    {'nama': 'Cuci Kiloan', 'harga': 'Rp8.500/kg', 'estimasi': '2 hari'},
  ],
};

void main() {
  const maps = MethodChannel('luvo/maps');

  testWidgets('Beranda mengambil katalog dan detail mengambil data terbaru', (
    tester,
  ) async {
    final paths = <String>[];
    final client = MockClient((request) async {
      paths.add(request.url.path);
      expect(request.method, 'GET');

      if (request.url.path == '/api/laundry') {
        return http.Response(jsonEncode([_laundry]), 200);
      }
      expect(request.url.path, '/api/laundry/17');
      return http.Response(
        jsonEncode({..._laundry, 'jam_operasional': '09.00 - 21.00'}),
        200,
      );
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      MaterialApp(
        home: DashboardPage(
          repository: KatalogLaundryRepository(client: client),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Laundry dari Server'), findsOneWidget);
    expect(find.text('Cuci Kiloan'), findsOneWidget);
    expect(find.text('Rp8.500/kg'), findsOneWidget);
    expect(find.text('Estimasi 2 hari'), findsOneWidget);
    await tester.tap(find.text('Buat Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Cuci Kiloan'), findsOneWidget);
    expect(find.textContaining('8.500/kg'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cuci Kiloan'));
    await tester.pumpAndSettle();

    expect(paths, ['/api/laundry', '/api/laundry/17']);
    expect(find.text('Detail Laundry'), findsOneWidget);
    expect(find.text('09.00 - 21.00'), findsOneWidget);
    expect(find.text('Rp8.500/kg'), findsOneWidget);
  });

  testWidgets('Detail bisa dicoba ulang dan memakai koordinat dari API', (
    tester,
  ) async {
    var requests = 0;
    final client = MockClient((request) async {
      expect(request.url.path, '/api/laundry/17');
      if (++requests == 1) return http.Response('{"pesan":"Gagal"}', 503);
      return http.Response(jsonEncode(_laundry), 200);
    });
    addTearDown(client.close);
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(maps, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(maps, null));

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: DetailLaundryPage(
          laundryId: 17,
          repository: KatalogLaundryRepository(client: client),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Detail laundry gagal dimuat.'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Estimasi 2 hari'), findsOneWidget);

    await tester.tap(find.text('Buka di Google Maps'));
    await tester.pumpAndSettle();

    expect(calls.single.method, 'openLaundryLocation');
    expect(calls.single.arguments, {'query': '-6.9,107.6'});
  });
}
