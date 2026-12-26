import 'package:supabase_flutter/supabase_flutter.dart';

import 'buku.dart';

/// Baca tabel lama dengan sesi pengguna. RLS tetap menentukan akses di server.
Future<Buku> bacaBuku(SupabaseClient db) async {
  final uid = db.auth.currentUser?.id;
  if (uid == null) throw StateError('Silakan masuk kembali.');
  Future<Data> ambil(String tabel) async {
    final hasil = <Baris>[];
    const ukuran = 500;
    while (true) {
      final awal = hasil.length;
      final q = db.from(tabel).select().eq('user_id', uid);
      final urut = switch (tabel) {
        'dompet' => q.order('dibuat_pada'),
        'kategori' => q.order('nama'),
        'transaksi' =>
          q
              .order('tanggal', ascending: false)
              .order('dibuat_pada', ascending: false),
        'target_tabungan' => q.order('dibuat_pada', ascending: false),
        'setoran_target' => q.order('tanggal', ascending: false),
        'anggaran' =>
          q.order('tahun', ascending: false).order('bulan', ascending: false),
        _ => throw ArgumentError(tabel),
      };
      final page = await urut.order('id').range(awal, awal + ukuran - 1);
      hasil.addAll(page);
      if (page.length < ukuran) return hasil;
    }
  }

  final hasil = await Future.wait(
    [
      'dompet',
      'kategori',
      'transaksi',
      'anggaran',
      'target_tabungan',
      'setoran_target',
    ].map(ambil),
  );
  final tambahan = kategoriKurang(hasil[1], uid);
  if (tambahan.isNotEmpty) {
    await db
        .from('kategori')
        .upsert(
          tambahan,
          onConflict: 'user_id,nama,jenis',
          ignoreDuplicates: true,
        );
    hasil[1] = await ambil('kategori');
  }
  if (db.auth.currentUser?.id != uid) {
    throw StateError('Sesi berubah. Silakan masuk kembali.');
  }
  return Buku({
    'dompet': hasil[0],
    'kategori': hasil[1],
    'transaksi': hasil[2],
    'anggaran': hasil[3],
    'target': hasil[4],
    'setoran': hasil[5],
  });
}
