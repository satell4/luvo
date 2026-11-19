import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import 'preview_page.dart';

class CameraPage extends StatefulWidget {
  final List<CameraDescription>? cameras;

  const CameraPage({super.key, this.cameras});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  String? _errorMessage;
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      setState(() => _errorMessage = null);

      final availableCams = widget.cameras ?? await availableCameras();
      if (availableCams.isEmpty) {
        setState(() => _errorMessage = 'Perangkat kamera tidak ditemukan.');
        return;
      }

      final controller = CameraController(
        availableCams.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      _controller = controller;
      _initializeControllerFuture = controller.initialize();
      await _initializeControllerFuture;

      if (mounted) setState(() {});
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.code == 'CameraAccessDenied'
            ? 'Izin kamera ditolak. Silakan aktifkan izin kamera di pengaturan.'
            : 'Gagal mengakses kamera: ${e.description ?? e.code}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Terjadi kesalahan kamera: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _isTakingPicture) {
      return;
    }

    setState(() => _isTakingPicture = true);

    try {
      await _initializeControllerFuture;
      final image = await _controller!.takePicture();

      if (!mounted) return;

      final hasilSimpan = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PreviewPage(imagePath: image.path),
        ),
      );

      if (hasilSimpan != null && mounted) {
        Navigator.pop(context, hasilSimpan);
      }
    } on CameraException catch (e) {
      _tampilkanError('Gagal mengambil foto: ${e.description ?? e.code}');
    } catch (e) {
      _tampilkanError('Terjadi kesalahan saat memotret: $e');
    } finally {
      if (mounted) setState(() => _isTakingPicture = false);
    }
  }

  void _tampilkanError(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), backgroundColor: AppColors.merah),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Dokumentasi Cucian',
          style: AppFonts.heading(size: 18, color: AppColors.putih),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: AppColors.putih),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.videocam_off_outlined,
                size: 64,
                color: AppColors.merah,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: AppFonts.body(size: 14, color: AppColors.teks),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _initCamera,
                icon: const Icon(Icons.refresh),
                label: Text(
                  'Coba Lagi',
                  style: AppFonts.body(
                    weight: FontWeight.w600,
                    color: AppColors.putih,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.putih,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller == null || _initializeControllerFuture == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return FutureBuilder<void>(
      future: _initializeControllerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return Column(
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: CameraPreview(_controller!),
                ),
              ),
              Container(
                height: 120,
                width: double.infinity,
                color: AppColors.border,
                child: Center(
                  child: FloatingActionButton(
                    backgroundColor: AppColors.primary,
                    onPressed: _isTakingPicture ? null : _takePicture,
                    child: _isTakingPicture
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: AppColors.putih,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt,
                            color: AppColors.putih,
                            size: 28,
                          ),
                  ),
                ),
              ),
            ],
          );
        } else if (snapshot.hasError) {
          return Center(
            child: Text(
              'Gagal memuat kamera: ${snapshot.error}',
              style: AppFonts.body(color: AppColors.merah),
            ),
          );
        } else {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
      },
    );
  }
}
