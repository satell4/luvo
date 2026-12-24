import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';

class PinLocationResult {
  final String coordinates;
  final String label;
  final String alamatSaran;
  final String lokasiSaran;

  const PinLocationResult({
    required this.coordinates,
    required this.label,
    this.alamatSaran = '',
    this.lokasiSaran = '',
  });
}

class MapPinPickerDialog extends StatefulWidget {
  final String initialCoordinates;
  const MapPinPickerDialog({super.key, this.initialCoordinates = ''});

  static Future<PinLocationResult?> show(
    BuildContext context, {
    String initialCoordinates = '',
  }) => showModalBottomSheet<PinLocationResult>(
    context: context,
    isScrollControlled: true,
    builder: (_) => MapPinPickerDialog(initialCoordinates: initialCoordinates),
  );

  @override
  State<MapPinPickerDialog> createState() => _MapPinPickerDialogState();
}

class _MapPinPickerDialogState extends State<MapPinPickerDialog> {
  LatLng? pin;

  @override
  void initState() {
    super.initState();
    final parts = widget.initialCoordinates.split(',');
    if (parts.length == 2) {
      final lat = double.tryParse(parts[0].trim());
      final lon = double.tryParse(parts[1].trim());
      if (lat != null && lon != null && lat.abs() <= 90 && lon.abs() <= 180) {
        pin = LatLng(lat, lon);
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.pin_drop_outlined),
            title: Text('Pilih pin lokasi'),
            subtitle: Text(
              'Ketuk peta pada alamat Anda. Ini bukan GPS otomatis.',
            ),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: pin ?? const LatLng(-6.9175, 107.6191),
                initialZoom: 13,
                onTap: (_, point) => setState(() => pin = point),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.luvo.app',
                ),
                if (pin != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: pin!,
                        width: 48,
                        height: 48,
                        child: const Icon(
                          Icons.location_on,
                          color: AppColors.primary,
                          size: 42,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('© OpenStreetMap contributors'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: FilledButton.icon(
              onPressed: pin == null
                  ? null
                  : () {
                      final coordinates =
                          '${pin!.latitude.toStringAsFixed(6)}, ${pin!.longitude.toStringAsFixed(6)}';
                      Navigator.pop(
                        context,
                        PinLocationResult(
                          coordinates: coordinates,
                          label: 'Pin dipilih di peta',
                        ),
                      );
                    },
              icon: const Icon(Icons.check),
              label: const Text('Gunakan lokasi ini'),
            ),
          ),
        ],
      ),
    ),
  );
}
