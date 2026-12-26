typedef Baris = Map<String, dynamic>;
typedef Data = List<Baris>;
const masuk = 'pemasukan', keluar = 'pengeluaran', pindah = 'transfer';
const bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];
String hari(DateTime d) => d.toIso8601String().split('T').first;
String periode(DateTime d) => '${bulan[d.month - 1]} ${d.year}';
String rupiah(num n) =>
    "${n < 0 ? '-' : ''}Rp ${n.abs().round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}";
int jumlah(Data data, String jenis) => data
    .where((r) => r['jenis'] == jenis)
    .fold<int>(0, (a, r) => a + (r['nominal'] as int));
Data perBulan(Data data, DateTime d) => data
    .where((r) => r['tanggal'].toString().startsWith(hari(d).substring(0, 7)))
    .toList();
Map<String, int> rincian(Data rows) {
  final out = <String, int>{};
  for (final r in rows.where((r) => r['jenis'] == keluar)) {
    final k = r['id_kategori'] as String;
    out[k] = (out[k] ?? 0) + (r['nominal'] as int);
  }
  return out;
}

Map<String, int> saldo(Data wallets, Data rows) {
  final hasil = <String, int>{
    for (final w in wallets) w['id'] as String: w['saldo_awal'] as int,
  };
  for (final r in rows) {
    final n = r['nominal'] as int;
    final id = r['id_dompet'] as String;
    hasil[id] = hasil[id]! + (r['jenis'] == masuk ? n : -n);
    if (r['jenis'] == pindah) {
      final tujuan = r['id_dompet_tujuan'] as String;
      hasil[tujuan] = hasil[tujuan]! + n;
    }
  }
  return hasil;
}

class Buku {
  final Data dompet, kategori, transaksi, anggaran, target, setoran;
  static Data rows(Baris json, String key) {
    final data = List<Baris>.from(json[key] ?? []);
    return [
      for (final row in data)
        <String, dynamic>{
          ...row,
          for (final k in [
            'saldo_awal',
            'nominal',
            'target_nominal',
            'batas_nominal',
          ])
            if (row[k] != null) k: num.parse(row[k].toString()).round(),
        },
    ];
  }

  Buku(Baris json)
    : dompet = rows(json, 'dompet'),
      kategori = rows(json, 'kategori'),
      transaksi = rows(json, 'transaksi'),
      anggaran = rows(json, 'anggaran'),
      target = rows(json, 'target'),
      setoran = rows(json, 'setoran');
  late final nama = <String, String>{
    for (final r in [...dompet, ...kategori])
      r['id'] as String: r['nama'] as String,
  };
  late final balances = saldo(dompet, transaksi);
  Data kategoriJenis(String jenis) =>
      kategori.where((r) => r['jenis'] == jenis).toList();
  String judul(Baris r) => r['jenis'] == pindah
      ? "${nama[r['id_dompet']]} → ${nama[r['id_dompet_tujuan']]}"
      : "${nama[r['id_kategori']]} · ${nama[r['id_dompet']]}";
}

Data kategoriKurang(Data ada, String uid) {
  const daftar = {
    keluar: [
      'Makan',
      'Transportasi',
      'Belanja',
      'Tagihan',
      'Hiburan',
      'Kesehatan',
      'Pendidikan',
      'Lainnya',
    ],
    masuk: ['Gaji', 'Uang saku', 'Bonus', 'Lainnya'],
  };
  return [
    for (final e in daftar.entries)
      for (final nama in e.value)
        if (!ada.any((r) => r['jenis'] == e.key && r['nama'] == nama))
          {'user_id': uid, 'jenis': e.key, 'nama': nama, 'bawaan': true},
  ];
}
