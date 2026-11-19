import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../models/laundry.dart';
import '../widgets/kartu_laundry.dart';
import 'detail_laundry_page.dart';

const List<Laundry> daftarLaundry = [
  Laundry(
    nama: 'Laundry Lauza',
    lokasi:
        'Jl. Batununggal Indah Raya No.172, Batununggal, Kec. Bandung Kidul, Kota Bandung, Jawa Barat 40266',
    jamOperasional: '08.00 - 20.00',
    rating: 4.7,
    jarakKm: 2.3,
    layanan: [
      Layanan(nama: 'Cuci Kiloan', harga: 'Rp7.000/kg', estimasi: '2 hari'),
      Layanan(nama: 'Cuci Setrika', harga: 'Rp10.000/kg', estimasi: '2 hari'),
    ],
  ),
  Laundry(
    nama: 'Ilham Laundry',
    lokasi:
        'Jl. Adhyaksa Raya No.11, Sukapura, Kec. Dayeuhkolot, Kota Bandung, Jawa Barat 40267',
    jamOperasional: '09.00 - 21.00',
    rating: 4.8,
    jarakKm: 1.5,
    layanan: [
      Layanan(nama: 'Setrika Saja', harga: 'Rp5.000/kg', estimasi: '1 hari'),
    ],
  ),
];

class KatalogLaundryPage extends StatefulWidget {
  const KatalogLaundryPage({super.key});

  @override
  State<KatalogLaundryPage> createState() => _KatalogLaundryPageState();
}

class _KatalogLaundryPageState extends State<KatalogLaundryPage> {
  String _query = '';

  List<Laundry> get _hasilPencarian {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return daftarLaundry;

    return daftarLaundry.where((laundry) {
      return laundry.nama.toLowerCase().contains(query) ||
          laundry.lokasi.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasilPencarian;

    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Laundry')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau lokasi laundry',
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary),
              ),
            ),
          ),
          Expanded(
            child: hasil.isEmpty
                ? Center(
                    child: Text(
                      'Laundry tidak ditemukan',
                      style: AppFonts.body(color: AppColors.teksAbu),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: hasil.length,
                    itemBuilder: (context, index) {
                      final laundry = hasil[index];
                      return KartuLaundry(
                        laundry: laundry,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DetailLaundryPage(laundry: laundry),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
