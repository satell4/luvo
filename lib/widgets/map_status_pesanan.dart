import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';

import '../../models/pesanan.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_fonts.dart';

class StatusMapWidget extends StatefulWidget {
  final Pesanan pesanan;

  const StatusMapWidget({super.key, required this.pesanan});

  @override
  State<StatusMapWidget> createState() => _StatusMapWidgetState();
}

class _StatusMapWidgetState extends State<StatusMapWidget> {
  final Geocoding _geocoding = Geocoding();

  static const String _alamatLaundry =
      'Jl. Batununggal Indah Raya No.172, Batununggal, Kec. Bandung Kidul, Kota Bandung, Jawa Barat 40266';

  late Future<_KoordinatPeta> _futureKoordinatPeta;

  @override
  void initState() {
    super.initState();
    _futureKoordinatPeta = _muatKoordinatPeta(widget.pesanan);
  }

  @override
  void didUpdateWidget(covariant StatusMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.pesanan.id != widget.pesanan.id) {
      _futureKoordinatPeta = _muatKoordinatPeta(widget.pesanan);
    }
  }

  Future<LatLng?> _koordinatDariAlamat(String alamat) async {
    if (alamat.trim().isEmpty) return null;

    try {
      final hasil = await _geocoding.locationFromAddress(alamat.trim());

      if (hasil.isEmpty) return null;

      final lokasi = hasil.first;

      if (!lokasi.latitude.isFinite || !lokasi.longitude.isFinite) {
        return null;
      }

      return LatLng(lokasi.latitude, lokasi.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<_KoordinatPeta> _muatKoordinatPeta(Pesanan pesanan) async {
    final hasil = await Future.wait<LatLng?>([
      _koordinatDariAlamat(pesanan.alamat),
      _koordinatDariAlamat(_alamatLaundry),
    ]);

    return _KoordinatPeta(
      pelanggan: hasil[0],
      laundry: hasil[1],
    );
  }

  Widget _marker(IconData ikon, Color warna, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: warna,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(ikon, color: Colors.white, size: 21),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: AppFonts.body(size: 9, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _tampilanMemuat() {
    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const CircularProgressIndicator(),
    );
  }

  Widget _tampilanLokasiTidakDitemukan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.location_off_outlined,
            size: 42,
            color: AppColors.teksAbu,
          ),
          const SizedBox(height: 10),
          Text(
            'Lokasi tidak dapat ditemukan dari alamat pesanan.',
            textAlign: TextAlign.center,
            style: AppFonts.body(
              size: 12,
              color: AppColors.teksAbu,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tampilanPeta(_KoordinatPeta data) {
    final markerPelanggan = data.pelanggan == null
        ? null
        : Marker(
            point: data.pelanggan!,
            width: 110,
            height: 78,
            child: _marker(
              Icons.person_pin_circle_rounded,
              AppColors.primary,
              'Pelanggan',
            ),
          );

    final markerLaundry = data.laundry == null
        ? null
        : Marker(
            point: data.laundry!,
            width: 110,
            height: 78,
            child: _marker(
              Icons.local_laundry_service_rounded,
              AppColors.accent,
              'Laundry',
            ),
          );

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: FlutterMap(
            options: MapOptions(
              initialCenter: data.points.first,
              initialZoom: 14,
              initialCameraFit: data.points.length > 1
                  ? CameraFit.coordinates(
                      coordinates: data.points,
                      padding: const EdgeInsets.all(48),
                      maxZoom: 14,
                    )
                  : null,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.luvo',
              ),
              MarkerLayer(
                markers: [
                  ?markerPelanggan,
                  ?markerLaundry,
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.map_outlined,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Peta Lokasi',
                  style: AppFonts.body(
                    size: 11,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '© OpenStreetMap contributors',
              style: AppFonts.body(
                size: 9,
                color: AppColors.teksAbu,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 265,
      child: FutureBuilder<_KoordinatPeta>(
        future: _futureKoordinatPeta,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _tampilanMemuat();
          }

          final data = snapshot.data;

          if (data == null || data.points.isEmpty) {
            return _tampilanLokasiTidakDitemukan();
          }

          return _tampilanPeta(data);
        },
      ),
    );
  }
}

class _KoordinatPeta {
  final LatLng? pelanggan;
  final LatLng? laundry;

  const _KoordinatPeta({
    this.pelanggan,
    this.laundry,
  });

  List<LatLng> get points => [
        if (pelanggan != null) pelanggan!,
        if (laundry != null) laundry!,
      ];
}
