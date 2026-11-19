import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/dummy_pesanan.dart';
import '../models/pesanan.dart';
import 'format_rupiah.dart';
import 'format_tanggal.dart';

// Dipakai di KonfirmasiPesananMitraPage (pakai objek model Pesanan)
Future<void> cetakStrukPesananPdf(Pesanan pesanan) async {
  final int biayaLayanan = (pesanan.layanan.hargaPerKg * pesanan.beratKg)
      .round();
  final int biayaAntarJemput = (tarifAntarJemputPerKm * pesanan.jarakKm)
      .round();
  final int total = biayaLayanan + biayaAntarJemput;

  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text(
                'LUVO LAUNDRY',
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Center(
              child: pw.Text(
                'Struk Bukti Transaksi Pesanan',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
            pw.Divider(),
            pw.Text(
              'Status    : ${teksStatus(pesanan.status)}',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Pelanggan : ${pesanan.namaPelanggan}',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Alamat    : ${pesanan.alamat}',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Jarak     : ${pesanan.jarakKm} km',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Layanan   : ${pesanan.layanan.nama}',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Berat     : ${pesanan.beratKg} kg',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Jemput    : ${formatTanggal(pesanan.tanggalJemput)}, ${pesanan.jamJemput}',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Antar     : Pukul ${formatJam(pesanan.jamAntar)}',
              style: const pw.TextStyle(fontSize: 9),
            ),
            if (pesanan.catatan.isNotEmpty)
              pw.Text(
                'Catatan   : ${pesanan.catatan}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Biaya Layanan',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  formatRupiah(biayaLayanan),
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Antar-Jemput', style: const pw.TextStyle(fontSize: 9)),
                pw.Text(
                  formatRupiah(biayaAntarJemput),
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL ESTIMASI',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  formatRupiah(total),
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: pw.Text(
                'Terima kasih telah menggunakan Luvo!',
                style: const pw.TextStyle(fontSize: 8),
              ),
            ),
          ],
        );
      },
    ),
  );

  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
    name: 'Struk_Luvo_${pesanan.namaPelanggan.replaceAll(' ', '_')}.pdf',
  );
}

// Dipakai di RiwayatPesananPage (pakai `Map<String, String>`)
Future<void> cetakStrukRiwayatPdf(Map<String, String> riwayat) async {
  final String laundry = riwayat['laundry'] ?? 'Luvo Laundry';
  final String layanan = riwayat['layanan'] ?? '-';
  final String tanggal = riwayat['tanggal'] ?? '-';
  final String harga = riwayat['harga'] ?? 'Rp0';
  final String status = riwayat['status'] ?? '-';

  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text(
                'LUVO LAUNDRY',
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Center(
              child: pw.Text(
                'Struk Riwayat Transaksi',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
            pw.Divider(),
            pw.Text(
              'Mitra     : $laundry',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Tanggal   : $tanggal',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Status    : $status',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Layanan   : $layanan',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL PEMBAYARAN',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  harga,
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: pw.Text(
                'Terima kasih telah menggunakan Luvo!',
                style: const pw.TextStyle(fontSize: 8),
              ),
            ),
          ],
        );
      },
    ),
  );

  final String namaFile = laundry.replaceAll(' ', '_');
  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
    name: 'Struk_Riwayat_$namaFile.pdf',
  );
}
