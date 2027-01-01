import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../models/laundry.dart';
import '../data/katalog_laundry_repository.dart';
import '../widgets/kartu_laundry.dart';
import 'detail_laundry_page.dart';

class KatalogLaundryPage extends StatefulWidget {
  const KatalogLaundryPage({super.key});

  @override
  State<KatalogLaundryPage> createState() => _KatalogLaundryPageState();
}

class _KatalogLaundryPageState extends State<KatalogLaundryPage> {
  String _query = '';

  final _repository = const KatalogLaundryRepository();
  late Future<List<Laundry>> _katalog;

  @override
  void initState() {
    super.initState();
    _katalog = _repository.ambilKatalog();
  }

  List<Laundry> _hasilPencarian(List<Laundry> daftarLaundry) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return daftarLaundry;

    return daftarLaundry.where((laundry) {
      return laundry.nama.toLowerCase().contains(query) ||
          laundry.lokasi.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Laundry>>(
              future: _katalog,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Katalog gagal dimuat.'),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _katalog = _repository.ambilKatalog();
                            });
                          },
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final hasil = _hasilPencarian(snapshot.data ?? const []);
                return hasil.isEmpty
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
                                  builder: (context) => DetailLaundryPage(
                                    laundryId: laundry.id,
                                    repository: _repository,
                                  ),
                                ),
                              );
                            },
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
