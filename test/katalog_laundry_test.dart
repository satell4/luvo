import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luvo/models/laundry.dart';
import 'package:luvo/pages/dashboard_page.dart';
import 'package:luvo/pages/detail_laundry_page.dart';

void main() {
  const maps = MethodChannel('luvo/maps');

  testWidgets('Dashboard filters services and opens the selected laundry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: const DashboardPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Katalog Layanan'), findsOneWidget);
    expect(find.text('Cuci Kiloan'), findsOneWidget);
    expect(find.text('Rp7.000/kg'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'tidak tersedia');
    await tester.pumpAndSettle();
    expect(find.text('Hasil pencarian tidak ditemukan.'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Setrika'));
    await tester.pumpAndSettle();
    expect(find.text('Cuci Kiloan'), findsNothing);
    expect(find.text('Cuci Setrika'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
    await tester.pumpAndSettle();
    expect(find.text('Cuci Kiloan'), findsOneWidget);

    await tester.tap(find.text('Cuci Kiloan'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Laundry'), findsOneWidget);
    expect(find.text('Laundry Lauza'), findsOneWidget);
    expect(find.text('08.00 - 20.00'), findsOneWidget);
    expect(find.textContaining('Batununggal'), findsOneWidget);
  });

  testWidgets('Detail passes server coordinates to Google Maps on Android', (
    tester,
  ) async {
    final laundry = Laundry.fromJson({
      'nama': 'Laundry Contoh',
      'lokasi': 'Alamat mitra',
      'jam_operasional': '08.00 - 20.00',
      'latitude': -6.9,
      'longitude': 107.6,
      'layanan': [
        {'nama': 'Cuci Kiloan', 'harga': 'Rp7.000/kg', 'estimasi': '2 hari'},
      ],
    });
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
        home: DetailLaundryPage(laundry: laundry),
      ),
    );
    expect(find.text('Rp7.000/kg'), findsOneWidget);
    expect(find.text('Estimasi 2 hari'), findsOneWidget);
    await tester.tap(find.text('Buka di Google Maps'));
    await tester.pumpAndSettle();

    expect(calls.single.method, 'openLaundryLocation');
    expect(calls.single.arguments, {'query': '-6.9,107.6'});
  });
}
