import 'package:flutter/material.dart';
import '../models/pesanan.dart';

const int tarifAntarJemputPerKm = 2000;
const TimeOfDay jamAntarDefault = TimeOfDay(hour: 16, minute: 0);

// Pilihan jam tetap; ketersediaan tanggal diperiksa lewat API kapasitas.
final List<SlotWaktu> daftarSlotJemput = [
  SlotWaktu(jam: '08.00 - 10.00', tersedia: true),
  SlotWaktu(jam: '10.00 - 12.00', tersedia: true),
  SlotWaktu(jam: '13.00 - 15.00', tersedia: true),
  SlotWaktu(jam: '15.00 - 17.00', tersedia: true),
];
