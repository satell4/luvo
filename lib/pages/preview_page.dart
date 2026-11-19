import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';

class PreviewPage extends StatefulWidget {
  final String imagePath;

  const PreviewPage({super.key, required this.imagePath});

  @override
  State<PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  bool _isSaving = false;

  Future<void> _simpanDanGunakanFoto() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final sourceFile = File(widget.imagePath);
      if (!await sourceFile.exists()) {
        throw Exception('File foto sementara tidak ditemukan.');
      }

      final directory = await getApplicationDocumentsDirectory();
      final folderDokumentasi = Directory(
        '${directory.path}/dokumentasi_cucian',
      );

      if (!await folderDokumentasi.exists()) {
        await folderDokumentasi.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final targetPath = '${folderDokumentasi.path}/cucian_$timestamp.jpg';
      final savedFile = await sourceFile.copy(targetPath);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto berhasil disimpan ke penyimpanan lokal!'),
          backgroundColor: AppColors.secondary,
          duration: Duration(seconds: 2),
        ),
      );

      Navigator.pop(context, savedFile.path);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan foto: $e'),
          backgroundColor: AppColors.merah,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Preview Foto Cucian',
          style: AppFonts.heading(size: 18, color: AppColors.putih),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: AppColors.putih),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(widget.imagePath),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        'Gagal memuat preview gambar.',
                        style: AppFonts.body(color: AppColors.merah),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            color: AppColors.border,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.putih,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    'Foto Ulang',
                    style: AppFonts.body(
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.putih,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _isSaving ? null : _simpanDanGunakanFoto,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.putih,
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    _isSaving ? 'Menyimpan...' : 'Gunakan Foto',
                    style: AppFonts.body(
                      weight: FontWeight.w600,
                      color: AppColors.putih,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
