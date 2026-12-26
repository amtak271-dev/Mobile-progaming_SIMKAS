import 'dart:io';

import 'package:flutter_application_1/buku.dart';

void cek(bool ok, String label) {
  if (!ok) throw StateError(label);
  stdout.writeln('OK · $label');
}

void main() {
  final d = <Baris>[
    {'id': 'A', 'saldo_awal': 100000},
    {'id': 'B', 'saldo_awal': 0},
  ];
  final t = <Baris>[
    {
      'jenis': masuk,
      'nominal': 500000,
      'id_dompet': 'A',
      'tanggal': '2026-12-01',
    },
    {
      'jenis': keluar,
      'nominal': 25000,
      'id_dompet': 'A',
      'id_kategori': 'Makan',
      'tanggal': '2026-12-02',
    },
    {
      'jenis': pindah,
      'nominal': 100000,
      'id_dompet': 'A',
      'id_dompet_tujuan': 'B',
      'tanggal': '2026-12-03',
    },
  ];
  final balances = saldo(d, t);
  cek(
    balances['A'] == 475000 && balances['B'] == 100000,
    'Transfer antara dua dompet',
  );
  cek(
    jumlah(t, masuk) == 500000 && jumlah(t, keluar) == 25000,
    'Transfer tidak masuk arus bulanan',
  );
  cek(rincian(t)['Makan'] == 25000, 'Rekap kategori');
  cek(
    rupiah(575000) == 'Rp 575.000' && rupiah(-1234567) == '-Rp 1.234.567',
    'Format Rupiah',
  );
  t[1]['nominal'] = 30000;
  cek(saldo(d, t)['A'] == 470000, 'Ubah pengeluaran');
  t.removeAt(1);
  cek(saldo(d, t)['A'] == 500000, 'Hapus pengeluaran');
  t.add({
    'jenis': keluar,
    'nominal': 20000,
    'id_dompet': 'B',
    'tanggal': '2027-01-01',
    'id_kategori': 'Makan',
  });
  cek(
    jumlah(perBulan(t, DateTime(2026, 12)), keluar) == 0 &&
        jumlah(perBulan(t, DateTime(2027, 1)), keluar) == 20000 &&
        saldo(d, t)['B'] == 80000,
    'Pergantian tahun',
  );
  cek(Buku({}).balances.isEmpty, 'Akun kosong');

  final k = kategoriKurang([], 'akun');
  cek(
    k.length == 12 && kategoriKurang(k, 'akun').isEmpty,
    '12 kategori, tidak berulang',
  );
  cek(
    kategoriKurang(k.sublist(1), 'akun').length == 1,
    'Hanya kategori yang kurang',
  );
  final b = Buku({
    'dompet': [
      {'id': 'A', 'saldo_awal': 100000.00},
    ],
    'transaksi': [
      {'jenis': keluar, 'nominal': 25000.00, 'id_dompet': 'A'},
    ],
    'anggaran': [
      {'batas_nominal': '30000.00'},
    ],
  });
  cek(
    b.balances['A'] == 75000 && b.anggaran.first['batas_nominal'] == 30000,
    'Kolom numeric Supabase',
  );
}
