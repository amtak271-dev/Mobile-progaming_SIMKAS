import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'buku.dart';

typedef Titik = ({String label, int debit, int kredit});

class Rekap {
  final Buku buku;
  final DateTime akhir;
  final int lama;
  final String dompet, jenis;
  Rekap(
    this.buku,
    this.akhir, {
    this.lama = 1,
    this.dompet = '',
    this.jenis = 'semua',
  });
  late final awal = DateTime(akhir.year, akhir.month - lama + 1);
  late final batas = DateTime(akhir.year, akhir.month + 1);
  String get rentang =>
      lama == 1 ? periode(akhir) : '${periode(awal)} - ${periode(akhir)}';
  String get sumber => buku.nama[dompet] ?? 'Semua dompet';
  late final rows =
      buku.transaksi.where((r) {
        final d = DateTime.parse(r['tanggal']);
        return !d.isBefore(awal) &&
            d.isBefore(batas) &&
            (jenis == 'semua' || jenis == r['jenis']) &&
            (dompet.isEmpty ||
                r['id_dompet'] == dompet ||
                r['id_dompet_tujuan'] == dompet);
      }).toList()..sort(
        (a, b) => ("${b['tanggal']} ${b['dibuat_pada'] ?? ''}").compareTo(
          "${a['tanggal']} ${a['dibuat_pada'] ?? ''}",
        ),
      );
  late final income = jumlah(rows, masuk);
  late final expense = jumlah(rows, keluar);
  int get net => income - expense;
  late final seri = List<Titik>.generate(
    lama == 1
        ? (DateTime(akhir.year, akhir.month + 1, 0).day / 7).ceil()
        : lama,
    (i) {
      final m = DateTime(awal.year, awal.month + (lama == 1 ? 0 : i));
      final part = lama == 1
          ? rows
                .where((r) => (DateTime.parse(r['tanggal']).day - 1) ~/ 7 == i)
                .toList()
          : perBulan(rows, m);
      final last = DateTime(akhir.year, akhir.month + 1, 0).day;
      final start = i * 7 + 1, end = (start + 6).clamp(1, last);
      return (
        label: lama == 1
            ? (end == start ? '$start' : '$start-$end')
            : bulan[m.month - 1],
        debit: jumlah(part, masuk),
        kredit: jumlah(part, keluar),
      );
    },
  );
  List<MapEntry<String, int>> kategori(String type) {
    final map = <String, int>{};
    for (final r in rows.where((r) => r['jenis'] == type)) {
      final key = buku.nama[r['id_kategori']] ?? 'Lainnya';
      map[key] = (map[key] ?? 0) + (r['nominal'] as int);
    }
    return map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }
}

// Gunakan karakter yang didukung Helvetica bawaan PDF.
String _teks(Object? t) => (t ?? '')
    .toString()
    .replaceAll('→', '->')
    .replaceAll('·', '/')
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(RegExp(r'[^ -~]', unicode: true), '?');
Future<Uint8List> buatPdf(Rekap r) async {
  final doc = pw.Document(title: 'SIMKAS - Laporan keuangan');
  final sage = PdfColor.fromHex('#365844');
  final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold, color: sage);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      maxPages: r.rows.length + 5,
      header: (c) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 14),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('SIMKAS   /   LAPORAN KEUANGAN', style: bold),
            pw.Text(r.rentang),
          ],
        ),
      ),
      footer: (c) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Dicetak ${hari(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Halaman ${c.pageNumber} / ${c.pagesCount}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      ),
      build: (c) => [
        pw.Text(
          '${_teks(r.sumber)}   |   Jenis: ${r.jenis}   |   ${r.rows.length} transaksi',
        ),
        pw.SizedBox(height: 12),
        pw.Row(
          children: [
            for (final item in [
              ('Pemasukan', r.income),
              ('Pengeluaran', r.expense),
              ('Selisih', r.net),
            ])
              pw.Expanded(
                child: pw.Container(
                  color: PdfColor.fromHex('#EFF4ED'),
                  padding: const pw.EdgeInsets.all(9),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(item.$1, style: const pw.TextStyle(fontSize: 9)),
                      pw.SizedBox(height: 5),
                      pw.Text(rupiah(item.$2), style: bold),
                    ],
                  ),
                ),
              ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Ringkasan mengikuti filter. Transfer antar dompet dan saldo awal tidak dihitung dalam selisih.',
          style: const pw.TextStyle(fontSize: 9),
        ),
        pw.SizedBox(height: 14),
        pw.TableHelper.fromTextArray(
          headers: [
            'Tanggal',
            'Jenis',
            'Kategori / Dompet',
            'Catatan',
            'Nominal',
          ],
          data: [
            for (final x in r.rows)
              [
                x['tanggal'],
                x['jenis'],
                _teks(r.buku.judul(x)),
                _teks(x['catatan']),
                rupiah(x['nominal']),
              ],
          ],
          border: null,
          headerDecoration: pw.BoxDecoration(color: sage),
          headerStyle: pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 9,
          ),
          cellStyle: const pw.TextStyle(fontSize: 8.5),
          cellPadding: const pw.EdgeInsets.all(6),
          oddRowDecoration: pw.BoxDecoration(
            color: PdfColor.fromHex('#F4F6F2'),
          ),
          cellAlignments: {4: pw.Alignment.topRight},
          columnWidths: {
            for (final e in [65, 70, 123, 166, 107].asMap().entries)
              e.key: pw.FlexColumnWidth(e.value.toDouble()),
          },
        ),
      ],
    ),
  );
  return doc.save();
}
