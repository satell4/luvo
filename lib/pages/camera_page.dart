import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../theme/app_colors.dart';
import 'preview_page.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;

  bool _isInitializing = true;
  bool _isTakingPicture = false;
  bool _isClosing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _isClosing) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      if (mounted) {
        setState(() => _controller = null);
      }
    } else if (state == AppLifecycleState.resumed) {
      _setupCameraController(_selectedCameraIndex);
    }
  }

  Future<void> _initCamera() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isInitializing = false;
          _errorMessage = 'Kamera tidak tersedia pada perangkat ini.';
        });
        return;
      }

      final backIndex = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      _selectedCameraIndex = backIndex != -1 ? backIndex : 0;

      await _setupCameraController(_selectedCameraIndex);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage = 'Gagal mengakses kamera: ${_formatCameraError(e)}';
      });
    }
  }

  Future<void> _setupCameraController(int cameraIndex) async {
    if (_isClosing) return;

    final prevController = _controller;
    _controller = null;
    await prevController?.dispose();

    final newController = CameraController(
      _cameras[cameraIndex],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await newController.initialize();
      if (!mounted || _isClosing) {
        await newController.dispose();
        return;
      }

      setState(() {
        _controller = newController;
        _isInitializing = false;
        _errorMessage = null;
      });
    } catch (e) {
      await newController.dispose();
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage = _formatCameraError(e);
      });
    }
  }

  String _formatCameraError(Object e) {
    if (e is CameraException) {
      switch (e.code) {
        case 'CameraAccessDenied':
        case 'CameraAccessDeniedWithoutPrompt':
          return 'Izin akses kamera ditolak. Silakan aktifkan izin kamera di pengaturan perangkat.';
        case 'CameraAccessRestricted':
          return 'Akses kamera dibatasi oleh sistem perangkat.';
        default:
          return e.description ??
              'Terjadi kesalahan pada perangkat kamera (${e.code}).';
      }
    }
    return e.toString();
  }

  Future<void> _kembali([String? resultPath]) async {
    if (_isClosing) return;
    setState(() => _isClosing = true);

    final controller = _controller;
    _controller = null;
    await controller?.dispose();

    if (mounted) {
      Navigator.pop(context, resultPath);
    }
  }

  Future<void> _gantiKamera() async {
    if (_cameras.length < 2 || _isInitializing || _isTakingPicture) return;
    setState(() => _isInitializing = true);
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupCameraController(_selectedCameraIndex);
  }

  Future<void> _ambilFoto() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _isTakingPicture ||
        _isClosing) {
      return;
    }

    setState(() => _isTakingPicture = true);

    try {
      final XFile rawFile = await controller.takePicture();

      final directory = await getApplicationDocumentsDirectory();
      final folderDokumentasi = Directory(
        '${directory.path}/dokumentasi_cucian',
      );
      if (!await folderDokumentasi.exists()) {
        await folderDokumentasi.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final savedPath = '${folderDokumentasi.path}/kamera_$timestamp.jpg';
      final savedFile = await File(rawFile.path).copy(savedPath);

      if (!mounted) return;

      final hasilKonfirmasi = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => PreviewPage(imagePath: savedFile.path),
        ),
      );

      if (!mounted) return;

      if (hasilKonfirmasi != null && hasilKonfirmasi.isNotEmpty) {
        await _kembali(hasilKonfirmasi);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: ${_formatCameraError(e)}'),
          backgroundColor: AppColors.merah,
        ),
      );
    } finally {
      if (mounted && !_isClosing) {
        setState(() => _isTakingPicture = false);
      }
    }
  }

  Widget _buildBody() {
    if (_isClosing) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                size: 64,
                color: Colors.white70,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => _kembali(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    child: const Text('Kembali'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _initCamera,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final controller = _controller;
    final siapTampil =
        !_isInitializing &&
        controller != null &&
        controller.value.isInitialized;

    if (!siapTampil) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Menyiapkan kamera...',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: 1 / controller.value.aspectRatio,
            child: CameraPreview(controller),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 32,
          child: SafeArea(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const SizedBox(width: 56),
                GestureDetector(
                  onTap: _isTakingPicture ? null : _ambilFoto,
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    padding: const EdgeInsets.all(5),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isTakingPicture ? Colors.grey : Colors.white,
                      ),
                      child: _isTakingPicture
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: _cameras.length > 1
                      ? IconButton(
                          onPressed: _gantiKamera,
                          icon: const Icon(
                            Icons.cameraswitch,
                            color: Colors.white,
                            size: 30,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _kembali();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text('Dokumentasi Cucian'),
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _kembali(),
          ),
        ),
        body: _buildBody(),
      ),
    );
  }
}
