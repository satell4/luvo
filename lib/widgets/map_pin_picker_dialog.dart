import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';

class PinLocationResult {
  final String coordinates;
  final String label;
  final String alamatSaran;
  final String lokasiSaran;

  const PinLocationResult({
    required this.coordinates,
    required this.label,
    required this.alamatSaran,
    required this.lokasiSaran,
  });
}

class MapPinPickerDialog extends StatefulWidget {
  final String initialCoordinates;

  const MapPinPickerDialog({
    super.key,
    this.initialCoordinates = '-6.9730, 107.6300',
  });

  static Future<PinLocationResult?> show(
    BuildContext context, {
    String initialCoordinates = '-6.9730, 107.6300',
  }) {
    return showModalBottomSheet<PinLocationResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MapPinPickerDialog(
        initialCoordinates: initialCoordinates,
      ),
    );
  }

  @override
  State<MapPinPickerDialog> createState() => _MapPinPickerDialogState();
}

class _MapPinPickerDialogState extends State<MapPinPickerDialog>
    with SingleTickerProviderStateMixin {
  late Offset _mapOffset;
  double _zoomLevel = 1.0;
  late AnimationController _pulseController;

  final List<Map<String, dynamic>> _presets = [
    {
      'name': 'Lokasi Saya (GPS)',
      'coords': '-6.9730, 107.6300',
      'alamat': 'Jl. Sukabirus No. 12, Dayeuhkolot',
      'lokasi': 'Dayeuhkolot, Bandung',
      'offset': const Offset(0, 0),
    },
    {
      'name': 'Telkom University',
      'coords': '-6.9740, 107.6303',
      'alamat': 'Jl. Telekomunikasi Terusan Buahbatu',
      'lokasi': 'Bandung, Jawa Barat',
      'offset': const Offset(45, -30),
    },
    {
      'name': 'Buah Batu',
      'coords': '-6.9450, 107.6350',
      'alamat': 'Jl. Terusan Buah Batu No. 88',
      'lokasi': 'Bandung Selatan',
      'offset': const Offset(-50, -60),
    },
    {
      'name': 'Dago Atas',
      'coords': '-6.8830, 107.6140',
      'alamat': 'Jl. Ir. H. Juanda No. 142',
      'lokasi': 'Coblong, Kota Bandung',
      'offset': const Offset(60, 70),
    },
  ];

  late String _currentCoordinates;
  late String _currentLabel;
  late String _currentAlamat;
  late String _currentLokasi;

  @override
  void initState() {
    super.initState();
    _mapOffset = const Offset(0, 0);
    _currentCoordinates = widget.initialCoordinates.isNotEmpty
        ? widget.initialCoordinates
        : '-6.9730, 107.6300';
    _currentLabel = 'Titik Lokasi Terpilih';
    _currentAlamat = 'Jl. Sukabirus No. 12, Dayeuhkolot';
    _currentLokasi = 'Dayeuhkolot, Bandung';

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _updateFromOffset(Offset offset) {
    // Hitung koordinat perkiraan berdasarkan pergeseran peta
    const double baseLat = -6.9730;
    const double baseLng = 107.6300;
    final double lat = baseLat - (offset.dy * 0.00018);
    final double lng = baseLng + (offset.dx * 0.00018);

    setState(() {
      _currentCoordinates =
          '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
      _currentLabel = 'Pin Kustom di Peta';
      _currentAlamat = 'Area sekitar (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})';
      _currentLokasi = 'Bandung, Jawa Barat';
    });
  }

  void _selectPreset(Map<String, dynamic> preset) {
    setState(() {
      _mapOffset = preset['offset'] as Offset;
      _currentCoordinates = preset['coords'] as String;
      _currentLabel = preset['name'] as String;
      _currentAlamat = preset['alamat'] as String;
      _currentLokasi = preset['lokasi'] as String;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag indicator
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.pin_drop_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tentukan Pin Lokasi Maps',
                        style: AppFonts.heading(size: 16),
                      ),
                      Text(
                        'Geser atau ketuk peta untuk memindahkan pin',
                        style: AppFonts.body(size: 12, color: AppColors.teksAbu),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          // Preset Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: _presets.map((preset) {
                final isSelected = _currentCoordinates == preset['coords'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      preset['name'] as String,
                      style: AppFonts.body(
                        size: 12,
                        weight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected ? AppColors.primary : AppColors.teks,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: const Color(0xFFF3F4F6),
                    checkmarkColor: AppColors.primary,
                    onSelected: (_) => _selectPreset(preset),
                  ),
                );
              }).toList(),
            ),
          ),

          // Interactive Map Canvas Area
          Expanded(
            child: Stack(
              children: [
                // Map Gesture area
                Positioned.fill(
                  child: ClipRRect(
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        setState(() {
                          _mapOffset += details.delta / _zoomLevel;
                        });
                        _updateFromOffset(_mapOffset);
                      },
                      onTapDown: (details) {
                        final RenderBox box = context.findRenderBox();
                        final center = Offset(box.size.width / 2, box.size.height / 2);
                        final tapOffset = (details.localPosition - center) / _zoomLevel;
                        setState(() {
                          _mapOffset -= tapOffset;
                        });
                        _updateFromOffset(_mapOffset);
                      },
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: _StyledMapPainter(
                              panOffset: _mapOffset,
                              zoom: _zoomLevel,
                              pulseValue: _pulseController.value,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Center Fixed Pin (drops onto the map as user pans)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 34),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1F2937),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.my_location,
                                size: 12,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _currentCoordinates,
                                style: AppFonts.body(
                                  size: 11,
                                  color: Colors.white,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Icon(
                          Icons.location_on,
                          color: Color(0xFFEF4444),
                          size: 42,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        // Shadow under pin
                        Container(
                          width: 14,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Map Controls (Zoom in/out, Re-center)
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'zoom_in_btn',
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.teks,
                        elevation: 3,
                        onPressed: () {
                          setState(() {
                            _zoomLevel = (_zoomLevel + 0.2).clamp(0.6, 2.5);
                          });
                        },
                        child: const Icon(Icons.add),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: 'zoom_out_btn',
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.teks,
                        elevation: 3,
                        onPressed: () {
                          setState(() {
                            _zoomLevel = (_zoomLevel - 0.2).clamp(0.6, 2.5);
                          });
                        },
                        child: const Icon(Icons.remove),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: 'recenter_gps_btn',
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 3,
                        onPressed: () => _selectPreset(_presets.first),
                        child: const Icon(Icons.gps_fixed),
                      ),
                    ],
                  ),
                ),

                // Hint tooltip at top
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Text(
                        'Ketuk atau geser peta untuk tentukan lokasi tepat Anda',
                        style: AppFonts.body(size: 11, color: AppColors.teksAbu),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Confirmation Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  offset: const Offset(0, -4),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.place_rounded,
                          color: AppColors.accent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentLabel,
                              style: AppFonts.heading(size: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _currentAlamat,
                              style: AppFonts.body(
                                size: 12,
                                color: AppColors.teksAbu,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        PinLocationResult(
                          coordinates: _currentCoordinates,
                          label: _currentLabel,
                          alamatSaran: _currentAlamat,
                          lokasiSaran: _currentLokasi,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: Text(
                      'Gunakan Titik Pin Ini',
                      style: AppFonts.heading(size: 15, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension _BuildContextX on BuildContext {
  RenderBox findRenderBox() {
    return findRenderObject() as RenderBox;
  }
}

class _StyledMapPainter extends CustomPainter {
  final Offset panOffset;
  final double zoom;
  final double pulseValue;

  _StyledMapPainter({
    required this.panOffset,
    required this.zoom,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background land
    final landPaint = Paint()..color = const Color(0xFFF4F3F0);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), landPaint);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(zoom);
    canvas.translate(-size.width / 2 + panOffset.dx, -size.height / 2 + panOffset.dy);

    // Green parks / spaces
    final parkPaint = Paint()..color = const Color(0xFFE5F5E0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-120, -180, 220, 160),
        const Radius.circular(18),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(200, 120, 240, 200),
        const Radius.circular(24),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-280, 180, 190, 150),
        const Radius.circular(16),
      ),
      parkPaint,
    );

    // River / Water body
    final waterPaint = Paint()
      ..color = const Color(0xFFD4E8F8)
      ..strokeWidth = 28
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final waterPath = Path();
    waterPath.moveTo(-400, -260);
    waterPath.cubicTo(-100, -100, 100, 20, 420, 320);
    canvas.drawPath(waterPath, waterPaint);

    // Secondary streets
    final streetPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.square;

    for (double y = -400; y <= 800; y += 90) {
      canvas.drawLine(Offset(-600, y), Offset(800, y), streetPaint);
    }
    for (double x = -400; x <= 800; x += 110) {
      canvas.drawLine(Offset(x, -500), Offset(x, 700), streetPaint);
    }

    // Main Avenues / Highways
    final mainRoadBorder = Paint()
      ..color = const Color(0xFFE2D6C0)
      ..strokeWidth = 18;
    final mainRoad = Paint()
      ..color = const Color(0xFFFFE082)
      ..strokeWidth = 14;

    // Horizontal Highway
    canvas.drawLine(const Offset(-600, 40), const Offset(800, 40), mainRoadBorder);
    canvas.drawLine(const Offset(-600, 40), const Offset(800, 40), mainRoad);

    // Diagonal Highway
    canvas.drawLine(const Offset(-300, -400), const Offset(500, 600), mainRoadBorder);
    canvas.drawLine(const Offset(-300, -400), const Offset(500, 600), mainRoad);

    // Vertical Highway
    canvas.drawLine(const Offset(30, -500), const Offset(30, 700), mainRoadBorder);
    canvas.drawLine(const Offset(30, -500), const Offset(30, 700), mainRoad);

    // Landmark / Building blocks
    final buildingPaint = Paint()..color = const Color(0xFFE9E5DD);
    final blocks = [
      Rect.fromLTWH(60, -90, 70, 50),
      Rect.fromLTWH(60, 60, 65, 80),
      Rect.fromLTWH(-90, 65, 75, 60),
      Rect.fromLTWH(-160, -80, 80, 70),
      Rect.fromLTWH(150, -50, 90, 60),
      Rect.fromLTWH(-180, 70, 70, 80),
    ];
    for (final rect in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        buildingPaint,
      );
    }

    canvas.restore();

    // Pulse animation at center pin target
    final center = Offset(size.width / 2, size.height / 2);
    final pulsePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: max(0.0, 0.35 * (1.0 - pulseValue)))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 20 + (pulseValue * 30), pulsePaint);

    final innerCirclePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 4, innerCirclePaint);
  }

  @override
  bool shouldRepaint(covariant _StyledMapPainter oldDelegate) {
    return oldDelegate.panOffset != panOffset ||
        oldDelegate.zoom != zoom ||
        oldDelegate.pulseValue != pulseValue;
  }
}
