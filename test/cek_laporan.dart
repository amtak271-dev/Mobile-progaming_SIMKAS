import 'dart:io';

import 'package:flutter_application_1/buku.dart';
import 'package:flutter_application_1/laporan.dart';

Future<void> main() async {
  final b = Buku({
    'dompet': [
      {'id': 'a', 'nama': 'Tunai'},
      {'id': 'b', 'nama': 'Bank'},
    ],
    'kategori': [
      {'id': 'k', 'nama': 'Makan'},
    ],
    'transaksi': [
      for (var i = 0; i < 103; i++)
        {
          'tanggal': i == 0
              ? '2025-12-31'
              : i == 102
              ? '2026-02-01'
              : '2026-01-31',
          'jenis': i == 1
              ? pindah
              : i == 2
              ? masuk
              : keluar,
          'nominal': i == 2 ? 100000 : 500,
          'id_kategori': i == 1 ? null : 'k',
          'id_dompet': 'a',
          'id_dompet_tujuan': i == 1 ? 'b' : null,
          'catatan': 'Nota-$i',
        },
    ],
  });
  final d = DateTime(2026, 1);
  final r = Rekap(b, d);
  if (r.rows.length != 101 ||
      r.net != 50500 ||
      r.seri.last.debit != 100000 ||
      r.seri.last.kredit != 49500 ||
      r.kategori(keluar).single.value != 49500 ||
      Rekap(b, d, dompet: 'b').rows.length != 1 ||
      Rekap(b, d, lama: 3).rows.length != 102 ||
      Rekap(b, d, jenis: masuk).rows.length != 1 ||
      Rekap(b, DateTime(2024, 2)).seri.length != 5) {
    throw StateError('Rekap salah');
  }
  final bytes = await buatPdf(r);
  await File('uji_simkas.pdf').writeAsBytes(bytes);
  stdout.writeln(
    'OK - 101 transaksi, selisih 50.500, PDF ${bytes.length} byte.',
  );
}
