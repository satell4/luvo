import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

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

    if (oldWidget.pesanan.id != widget.pesanan.id ||
        oldWidget.pesanan.alamat != widget.pesanan.alamat) {
      _futureKoordinatPeta = _muatKoordinatPeta(widget.pesanan);
    }
  }

  Future<gmaps.LatLng?> _koordinatDariAlamat(String alamat) async {
    if (alamat.trim().isEmpty) return null;

    try {
      final hasil = await _geocoding.locationFromAddress(alamat.trim());

      if (hasil.isEmpty) return null;

      final lokasi = hasil.first;

      if (!lokasi.latitude.isFinite || !lokasi.longitude.isFinite) {
        return null;
      }

      return gmaps.LatLng(lokasi.latitude, lokasi.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<_KoordinatPeta> _muatKoordinatPeta(Pesanan pesanan) async {
    final hasil = await Future.wait<gmaps.LatLng?>([
      _koordinatDariAlamat(pesanan.alamat),
      _koordinatDariAlamat(_alamatLaundry),
    ]);

    return _KoordinatPeta(
      pelanggan: hasil[0],
      laundry: hasil[1],
    );
  }

  gmaps.LatLng _pusatAwal(_KoordinatPeta data) {
    if (data.points.length == 1) {
      return data.points.first;
    }

    final pertama = data.points[0];
    final kedua = data.points[1];

    return gmaps.LatLng(
      (pertama.latitude + kedua.latitude) / 2,
      (pertama.longitude + kedua.longitude) / 2,
    );
  }

  Future<void> _aturKamera(
    gmaps.GoogleMapController controller,
    _KoordinatPeta data,
  ) async {
    if (data.points.length < 2) return;

    final pertama = data.points[0];
    final kedua = data.points[1];

    final jarakLatitude =
        (pertama.latitude - kedua.latitude).abs();
    final jarakLongitude =
        (pertama.longitude - kedua.longitude).abs();

    try {
      if (jarakLatitude < 0.0001 && jarakLongitude < 0.0001) {
        await controller.animateCamera(
          gmaps.CameraUpdate.newCameraPosition(
            gmaps.CameraPosition(
              target: pertama,
              zoom: 15,
            ),
          ),
        );
        return;
      }

      final batas = gmaps.LatLngBounds(
        southwest: gmaps.LatLng(
          math.min(pertama.latitude, kedua.latitude),
          math.min(pertama.longitude, kedua.longitude),
        ),
        northeast: gmaps.LatLng(
          math.max(pertama.latitude, kedua.latitude),
          math.max(pertama.longitude, kedua.longitude),
        ),
      );

      await controller.animateCamera(
        gmaps.CameraUpdate.newLatLngBounds(batas, 64),
      );
    } catch (_) {}
  }

  Set<gmaps.Marker> _buatMarker(_KoordinatPeta data) {
    final markerPelanggan = data.pelanggan == null
        ? null
        : gmaps.Marker(
            markerId: const gmaps.MarkerId('lokasi_pelanggan'),
            position: data.pelanggan!,
            icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
              gmaps.BitmapDescriptor.hueAzure,
            ),
            infoWindow: const gmaps.InfoWindow(
              title: 'Lokasi Pelanggan',
              snippet: 'Lokasi penjemputan pesanan',
            ),
          );

    final markerLaundry = data.laundry == null
        ? null
        : gmaps.Marker(
            markerId: const gmaps.MarkerId('lokasi_laundry'),
            position: data.laundry!,
            icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
              gmaps.BitmapDescriptor.hueGreen,
            ),
            infoWindow: const gmaps.InfoWindow(
              title: 'Lokasi Laundry',
              snippet: 'Lokasi mitra laundry',
            ),
          );

    return {
      ?markerPelanggan,
      ?markerLaundry,
    };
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

  Widget _legendaLokasi() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                color: Colors.blue,
                size: 16,
              ),
              const SizedBox(width: 5),
              Text(
                'Pelanggan',
                style: AppFonts.body(
                  size: 10,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                color: Colors.green,
                size: 16,
              ),
              const SizedBox(width: 5),
              Text(
                'Laundry',
                style: AppFonts.body(
                  size: 10,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tampilanPeta(_KoordinatPeta data) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          gmaps.GoogleMap(
            key: ValueKey(
              '${widget.pesanan.id}_${widget.pesanan.alamat}',
            ),
            initialCameraPosition: gmaps.CameraPosition(
              target: _pusatAwal(data),
              zoom: data.points.length > 1 ? 12 : 15,
            ),
            markers: _buatMarker(data),
            mapType: gmaps.MapType.normal,
            zoomControlsEnabled: true,
            compassEnabled: true,
            mapToolbarEnabled: false,
            myLocationButtonEnabled: false,
            onMapCreated: (controller) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                _aturKamera(controller, data);
              });
            },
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
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.map_rounded,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Google Maps',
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
            top: 12,
            right: 12,
            child: _legendaLokasi(),
          ),
        ],
      ),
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
  final gmaps.LatLng? pelanggan;
  final gmaps.LatLng? laundry;

  const _KoordinatPeta({
    this.pelanggan,
    this.laundry,
  });

  List<gmaps.LatLng> get points => [
      ?pelanggan,
      ?laundry,
    ];
}
