import 'dart:math' as math;

import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart' show Printing;

import '../laporan.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../buku.dart';

const hijau = Color(0xff4e6544),
    merah = Color(0xffba1a1a),
    emas = Color(0xffc8a96b);
const jarak = SizedBox(height: 16);
String label(String s) => s[0].toUpperCase() + s.substring(1);
Widget judul(String s) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 10),
  child: Text(
    s,
    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
  ),
);
Widget panel(List<Widget> children) => Card(
  elevation: 0,
  margin: const EdgeInsets.only(bottom: 14),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  ),
);
Widget halaman(String title, List<Widget> children) => Scaffold(
  appBar: AppBar(title: Text(title)),
  body: SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: ListView(padding: const EdgeInsets.all(18), children: children),
      ),
    ),
  ),
);
Widget pilihan(
  String title,
  String? value,
  Map<String, String> options,
  ValueChanged<String> change,
) => DropdownButtonFormField<String>(
  key: ValueKey((title, value)),
  initialValue: value,
  isExpanded: true,
  decoration: InputDecoration(
    labelText: title,
    border: const OutlineInputBorder(),
  ),
  items: [
    for (final e in options.entries)
      DropdownMenuItem(
        value: e.key,
        child: Text(e.value, overflow: TextOverflow.ellipsis),
      ),
  ],
  onChanged: (v) {
    if (v != null) change(v);
  },
);
Widget chips(List<String> list, String selected, ValueChanged<String> change) =>
    Wrap(
      spacing: 6,
      children: [
        for (final s in list)
          ChoiceChip(
            label: Text(label(s)),
            selected: selected == s,
            onSelected: (_) => change(s),
          ),
      ],
    );
Widget periodeBar(DateTime date, ValueChanged<DateTime> change) {
  final now = DateTime.now();
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      IconButton(
        tooltip: 'Sebelumnya',
        onPressed: date.year == 2000 && date.month == 1
            ? null
            : () => change(DateTime(date.year, date.month - 1)),
        icon: const Icon(Icons.chevron_left),
      ),
      judul(periode(date)),
      IconButton(
        tooltip: 'Berikutnya',
        onPressed: DateTime(date.year, date.month + 1).isAfter(now)
            ? null
            : () => change(DateTime(date.year, date.month + 1)),
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );
}

class FormKas extends StatefulWidget {
  final Buku buku;
  final String tabel;
  final Baris? row;
  final String awal;
  const FormKas(
    this.buku, {
    this.tabel = 'transaksi',
    this.row,
    this.awal = keluar,
    super.key,
  });
  @override
  State<FormKas> createState() => _FormKasState();
}

class _FormKasState extends State<FormKas> {
  Buku get b => widget.buku;
  Baris? get old => widget.row;
  String get t => widget.tabel;
  bool get tx => t == 'transaksi';
  bool get wallet => t == 'dompet';
  bool get cat => t == 'kategori';
  bool get budget => t == 'anggaran';
  String get kolom => wallet
      ? 'saldo_awal'
      : budget
      ? 'batas_nominal'
      : 'nominal';
  late String jenis = old?['jenis'] ?? (wallet ? 'tunai' : widget.awal);
  late String? asal = old?['id_dompet'] ?? b.dompet.firstOrNull?['id'];
  late String? tujuan = old?['id_dompet_tujuan'];
  late String? kategori = old?['id_kategori'];
  late DateTime tanggal = old == null
      ? DateTime.now()
      : budget
      ? DateTime(old!['tahun'], old!['bulan'])
      : tx
      ? DateTime.parse(old!['tanggal'])
      : DateTime.now();
  late String nama = old?['nama'] ?? '';
  late String note = old?['catatan'] ?? '';
  late int nominal = old?[kolom] ?? 0;
  bool busy = false;
  String? error;
  void pesan(String s) => setState(() => error = s);
  Future<void> simpan({bool hapus = false}) async {
    if (busy) return;
    if (hapus) {
      if (await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text('Hapus $t?'),
                  content: const Text(
                    'Data yang dihapus tidak bisa dikembalikan.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Batal'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              ) !=
              true ||
          !mounted ||
          busy) {
        return;
      }
    } else {
      if ((wallet || cat) && nama.trim().isEmpty) {
        pesan('Nama harus diisi.');
        return;
      }
      if ((tx || budget) && nominal <= 0) {
        pesan('Nominal harus lebih dari nol.');
        return;
      }
      if (tx && asal == null) {
        pesan('Pilih dompet sumber.');
        return;
      }
      if (tx && jenis == pindah && (tujuan == null || asal == tujuan)) {
        pesan('Pilih dua dompet berbeda.');
        return;
      }
      if ((budget || (tx && jenis != pindah)) && kategori == null) {
        pesan('Pilih kategori.');
        return;
      }
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final ref = Supabase.instance.client.from(t);
      final data = <String, dynamic>{
        if (!budget) 'jenis': jenis,
        if (wallet || cat) 'nama': nama.trim(),
        if (!cat) kolom: nominal,
        if (tx || budget) 'id_kategori': jenis == pindah ? null : kategori,
        if (budget) ...{'tahun': tanggal.year, 'bulan': tanggal.month},
        if (tx) ...{
          'tanggal': hari(tanggal),
          'catatan': note.trim(),
          'id_dompet': asal,
          'id_dompet_tujuan': jenis == pindah ? tujuan : null,
        },
      };
      if (hapus) {
        await ref.delete().eq('id', old!['id']).select('id').single();
      } else if (old == null) {
        await ref.insert(data).select('id').single();
      } else {
        await ref.update(data).eq('id', old!['id']).select('id').single();
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = switch (e) {
          PostgrestException(code: '23505') =>
            'Nama atau anggaran bulan ini sudah ada. Ubah data yang ada.',
          PostgrestException(code: '23503') => 'Data masih dipakai atau sudah berubah. Periksa riwayat dan anggaran.',
          PostgrestException(:final message) => message,
          _ => 'Periksa koneksi. Muat ulang sebelum mencoba lagi untuk menghindari duplikasi.',
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final transfer = jenis == pindah;
    final title = tx ? 'Transaksi' : label(t);
    return PopScope(
      canPop: !busy,
      child: AbsorbPointer(
        absorbing: busy,
        child: halaman(old == null ? 'Tambah $title' : 'Detail $title', [
          if (!budget && !(cat && old != null)) ...[
            chips(
              wallet
                  ? ['tunai', 'rekening bank', 'e-wallet']
                  : [keluar, masuk, if (tx) pindah],
              jenis,
              (s) => setState(() {
                if (s != jenis) {
                  jenis = s;
                  kategori = null;
                  tujuan = null;
                  error = null;
                }
              }),
            ),
            jarak,
          ],
          if (cat || wallet) ...[
            TextFormField(
              initialValue: nama,
              maxLength: 60,
              onChanged: (v) => nama = v,
              decoration: InputDecoration(
                labelText: 'Nama $t',
                border: const OutlineInputBorder(),
              ),
            ),
            jarak,
          ],
          if (!cat) ...[
            TextFormField(
              initialValue: nominal == 0 ? '' : '$nominal',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
                labelText: wallet
                    ? 'Saldo awal'
                    : budget
                    ? 'Batas bulanan'
                    : 'Nominal',
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => nominal = int.tryParse(v) ?? 0),
            ),
            Text(rupiah(nominal)),
            jarak,
          ],
          if (budget || (tx && !transfer)) ...[
            judul('Kategori'),
            Wrap(
              spacing: 6,
              children: [
                for (final k in b.kategoriJenis(jenis))
                  ChoiceChip(
                    label: Text(k['nama']),
                    selected: kategori == k['id'],
                    onSelected: (_) => setState(() => kategori = k['id']),
                  ),
              ],
            ),
            jarak,
          ],
          if (budget) periodeBar(tanggal, (v) => setState(() => tanggal = v)),
          if (tx) ...[
            pilihan(
              transfer ? 'Dari dompet' : 'Dompet',
              asal,
              {
                for (final w in b.dompet)
                  w['id']: "${w['nama']} · ${rupiah(b.balances[w['id']]!)}",
              },
              (v) => setState(() {
                asal = v;
                if (tujuan == v) tujuan = null;
              }),
            ),
            jarak,
            if (transfer) ...[
              if (b.dompet.length < 2)
                const Text(
                  'Tambahkan dompet kedua melalui Sumber Dana di Beranda.',
                ),
              pilihan('Ke dompet', tujuan, {
                for (final w in b.dompet)
                  if (w['id'] != asal) w['id']: w['nama'],
              }, (v) => setState(() => tujuan = v)),
              jarak,
            ],
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('${tanggal.day} ${periode(tanggal)}'),
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: tanggal,
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );
                if (d != null && mounted) setState(() => tanggal = d);
              },
            ),
            jarak,
            TextFormField(
              initialValue: note,
              maxLength: 250,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => note = v,
            ),
          ],
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          jarak,
          FilledButton(
            onPressed: () => simpan(),
            child: Text(
              busy
                  ? 'Memproses…'
                  : old == null
                  ? 'Simpan $title'
                  : 'Simpan Perubahan',
            ),
          ),
          if (old != null)
            TextButton.icon(
              onPressed: () => simpan(hapus: true),
              icon: const Icon(Icons.delete_outline),
              label: Text('Hapus $title'),
            ),
        ]),
      ),
    );
  }
}

class Riwayat extends StatefulWidget {
  final Buku buku;
  const Riwayat(this.buku, {super.key});
  @override
  State<Riwayat> createState() => _RiwayatState();
}

class _RiwayatState extends State<Riwayat> {
  String cari = '', jenis = 'semua', dompet = '', kategori = '';
  DateTime? tanggal;
  @override
  Widget build(BuildContext context) {
    final b = widget.buku;
    final grup = <String, Data>{};
    for (final r in b.transaksi) {
      if (jenis != 'semua' && r['jenis'] != jenis) continue;
      if (dompet != '' &&
          dompet != r['id_dompet'] &&
          dompet != r['id_dompet_tujuan']) {
        continue;
      }
      if (kategori != '' && kategori != r['id_kategori']) continue;
      if (tanggal != null && hari(tanggal!) != r['tanggal']) continue;
      if (!"${b.judul(r)} ${r['catatan'] ?? ''} ${r['nominal']}"
          .toLowerCase()
          .contains(cari)) {
        continue;
      }
      (grup[r['tanggal']] ??= []).add(r);
    }
    return halaman('Riwayat transaksi', [
      TextField(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Cari catatan, kategori, nominal…',
        ),
        onChanged: (v) => setState(() => cari = v.trim().toLowerCase()),
      ),
      chips(
        ['semua', keluar, masuk, pindah],
        jenis,
        (v) => setState(() {
          jenis = v;
          kategori = '';
        }),
      ),
      jarak,
      pilihan('Dompet', dompet, {
        '': 'Semua dompet',
        for (final r in b.dompet) r['id']: r['nama'],
      }, (v) => setState(() => dompet = v)),
      jarak,
      pilihan('Kategori', kategori, {
        '': 'Semua kategori',
        for (final r in b.kategori)
          if (jenis == 'semua' || jenis == r['jenis'])
            r['id']: "${r['nama']} · ${r['jenis']}",
      }, (v) => setState(() => kategori = v)),
      Row(
        children: [
          TextButton.icon(
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: tanggal ?? DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (d != null && mounted) setState(() => tanggal = d);
            },
            icon: const Icon(Icons.date_range),
            label: Text(tanggal == null ? 'Semua tanggal' : hari(tanggal!)),
          ),
          if (tanggal != null)
            IconButton(
              onPressed: () => setState(() => tanggal = null),
              icon: const Icon(Icons.clear),
            ),
        ],
      ),
      if (grup.isEmpty) const Text('Tidak ada transaksi yang cocok.'),
      for (final g in grup.entries)
        panel([
          Text(
            '${g.key}  ·  Bersih ${rupiah(jumlah(g.value, masuk) - jumlah(g.value, keluar))}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          for (final r in g.value)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(b.judul(r)),
              subtitle: Text(
                "${label(r['jenis'])}  ${r['catatan'] ?? ''}\n${rupiah(r['nominal'])}",
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final saved = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => FormKas(b, row: r)),
                );
                if (saved == true && context.mounted) {
                  Navigator.pop(context, true);
                }
              },
            ),
        ]),
    ]);
  }
}

Widget batang(
  String nama,
  num nilai,
  num maks,
  Color warna, {
  String extra = '',
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          children: [
            Text(nama, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${rupiah(nilai)}$extra'),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: maks == 0 ? 0 : (nilai / maks).clamp(0.0, 1.0).toDouble(),
          minHeight: 10,
          borderRadius: BorderRadius.circular(8),
          color: warna,
          backgroundColor: Colors.grey.withAlpha(42),
        ),
      ],
    ),
  );
}

Widget batas(Buku b, DateTime d) {
  final daftar = b.anggaran.where(
    (r) => r['bulan'] == d.month && r['tahun'] == d.year,
  );
  final by = rincian(perBulan(b.transaksi, d));
  if (daftar.isEmpty) return const Text('Belum ada anggaran bulan ini.');
  return panel([
    for (final a in daftar)
      progres(
        b.nama[a['id_kategori']]!,
        by[a['id_kategori']] ?? 0,
        a['batas_nominal'],
      ),
  ]);
}

Widget progres(String nama, int n, int max) {
  final status = n > max
      ? 'Melebihi batas'
      : n == max
      ? 'Batas tercapai'
      : n * 5 >= max * 4
      ? 'Hampir habis'
      : '';
  return batang(
    nama,
    n,
    max,
    n >= max
        ? merah
        : status.isEmpty
        ? hijau
        : emas,
    extra: ' / ${rupiah(max)}  $status',
  );
}

class Grafik extends StatefulWidget {
  final Buku buku;
  final Future<void> Function() refresh;
  const Grafik(this.buku, this.refresh, {super.key});
  @override
  State<Grafik> createState() => _GrafikState();
}

class _GrafikState extends State<Grafik> {
  DateTime akhir = DateTime.now();
  int lama = 1, tab = 0, mode = 0, page = 0, idx = -1;
  String dompet = '', jenis = 'semua', tipe = keluar;
  bool busy = false;
  void ubah(VoidCallback f) => setState(() {
    f();
    page = 0;
    idx = -1;
  });
  Future<void> filter() async {
    var w = dompet;
    var j = jenis;
    var n = lama;
    final now = DateTime.now();
    var d = akhir;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              judul('Filter periode'),
              Wrap(
                spacing: 6,
                children: [
                  for (final i in [1, 3, 6, 12])
                    ChoiceChip(
                      label: Text('$i bln'),
                      selected: i == n,
                      onSelected: (_) => update(() => n = i),
                    ),
                ],
              ),
              jarak,
              Text(n == 1 ? 'Bulan' : 'Bulan terakhir dalam rentang'),
              Row(
                children: [
                  Expanded(
                    child: pilihan('Bulan', d.month.toString(), {
                      for (
                        int i = 1;
                        i <= (d.year == now.year ? now.month : 12);
                        i++
                      )
                        '$i': bulan[i - 1],
                    }, (s) => update(() => d = DateTime(d.year, int.parse(s)))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: pilihan(
                      'Tahun',
                      d.year.toString(),
                      {for (int i = now.year; i >= 1900; i--) '$i': '$i'},
                      (s) => update(() {
                        final y = int.parse(s);
                        d = DateTime(
                          y,
                          y == now.year
                              ? math.min(d.month, now.month)
                              : d.month,
                        );
                      }),
                    ),
                  ),
                ],
              ),
              jarak,
              pilihan('Dompet', w, {
                '': 'Semua dompet',
                for (final a in widget.buku.dompet) a['id']: a['nama'],
              }, (v) => update(() => w = v)),
              jarak,
              if (tab == 1) ...[
                pilihan('Jenis transaksi', j, {
                  'semua': 'Semua jenis',
                  masuk: 'Pemasukan',
                  keluar: 'Pengeluaran',
                  pindah: 'Transfer',
                }, (s) => update(() => j = s)),
                jarak,
              ],
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Terapkan filter'),
              ),
              TextButton(
                onPressed: () => update(() {
                  d = now;
                  n = 1;
                  w = '';
                  j = 'semua';
                }),
                child: const Text('Atur ulang'),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true && mounted) {
      ubah(() {
        dompet = w;
        jenis = j;
        lama = n;
        akhir = d;
      });
    }
  }

  Future<void> cetak(Rekap r, bool share) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final bytes = await buatPdf(r);
      final name =
          'SIMKAS_${hari(r.awal)}_${hari(DateTime(r.batas.year, r.batas.month, 0))}.pdf';
      if (share) {
        await Printing.sharePdf(bytes: bytes, filename: name);
      } else {
        await Printing.layoutPdf(
          name: name,
          format: PdfPageFormat.a4,
          dynamicLayout: false,
          onLayout: (_) => bytes,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('PDF belum bisa dibuka. $e')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = Rekap(
      widget.buku,
      akhir,
      lama: lama,
      dompet: dompet,
      jenis: tab == 1 ? jenis : 'semua',
    );
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: widget.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 132),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: judul('Keuangan')),
                      TextButton.icon(
                        onPressed: filter,
                        icon: const Icon(Icons.tune, size: 19),
                        label: const Text('Filter'),
                      ),
                    ],
                  ),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        label: Text('Grafik'),
                        icon: Icon(Icons.bar_chart),
                      ),
                      ButtonSegment(
                        value: 1,
                        label: Text('Laporan'),
                        icon: Icon(Icons.table_rows_outlined),
                      ),
                    ],
                    selected: {tab},
                    onSelectionChanged: (s) => ubah(() => tab = s.first),
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Mundur satu bulan',
                        onPressed: akhir.year == 1900 && akhir.month == 1
                            ? null
                            : () => ubah(
                                () => akhir = DateTime(
                                  akhir.year,
                                  akhir.month - 1,
                                ),
                              ),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: filter,
                          child: Column(
                            children: [
                              Text(
                                r.rentang,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${r.sumber}${tab == 1 ? ' · ${label(jenis)}' : ''}',
                                style: theme.textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Maju satu bulan',
                        onPressed: r.batas.isAfter(DateTime.now())
                            ? null
                            : () => ubah(() => akhir = r.batas),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xff34543f),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DefaultTextStyle(
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text('Selisih masuk dan keluar'),
                              ),
                              Text('${r.rows.length} transaksi'),
                            ],
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              rupiah(r.net),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 25,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              for (final v in [
                                (
                                  'Pemasukan',
                                  r.income,
                                  const Color(0xffb9ecbf),
                                ),
                                (
                                  'Pengeluaran',
                                  r.expense,
                                  const Color(0xffffc2ac),
                                ),
                              ])
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(v.$1, style: TextStyle(color: v.$3)),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          rupiah(v.$2),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (tab == 0) ...[
                    panel([
                      Row(
                        children: [
                          for (final e in [
                            'Batang',
                            'Garis',
                            'Donat',
                          ].asMap().entries)
                            Expanded(
                              child: InkWell(
                                onTap: () => ubah(() => mode = e.key),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 9,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: mode == e.key
                                        ? theme.colorScheme.primaryContainer
                                        : null,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    e.value,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: mode == e.key
                                          ? theme.colorScheme.onPrimaryContainer
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (mode == 2)
                        donat(r)
                      else if (r.income + r.expense == 0)
                        kosong('Belum ada pemasukan atau pengeluaran.')
                      else
                        arus(r),
                      Text(
                        'Transfer tidak dihitung dalam selisih.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ]),
                    if (lama == 1 && dompet.isEmpty)
                      ExpansionTile(
                        title: const Text('Anggaran bulanan'),
                        children: [batas(widget.buku, akhir)],
                      ),
                  ] else
                    ...tabel(r),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget kosong(String s) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Text(s, textAlign: TextAlign.center),
  );
  Widget arus(Rekap r) {
    final list = r.seri;
    final selected = idx < 0 ? list.length - 1 : idx;
    final t = list[selected];
    final maxY = list.fold<int>(
      1,
      (m, p) => math.max(m, math.max(p.debit, p.kredit)),
    );
    final ink = Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(
          lama == 1 ? 'Arus kas per minggu' : 'Arus kas per bulan',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 174,
          child: LayoutBuilder(
            builder: (c, box) {
              void pilih(double x) => setState(
                () => idx = ((x - 44) / (box.maxWidth - 44) * list.length)
                    .floor()
                    .clamp(0, list.length - 1),
              );
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (e) => pilih(e.localPosition.dx),
                onHorizontalDragUpdate: (e) => pilih(e.localPosition.dx),
                child: CustomPaint(
                  size: box.biggest,
                  painter: _Plot(list, maxY, mode, selected, ink),
                ),
              );
            },
          ),
        ),
        Text(
          '${lama == 1 ? 'Tgl. ' : ''}${t.label}  ·  Ketuk grafik untuk rincian',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            kunci('Masuk ${rupiah(t.debit)}', _warna[0]),
            kunci('Keluar ${rupiah(t.kredit)}', _warna[1]),
          ],
        ),
        jarak,
      ],
    );
  }

  Widget kunci(String teks, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, size: 10, color: color),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          teks,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
  Widget donat(Rekap r) {
    final all = r.kategori(tipe);
    final total = tipe == keluar ? r.expense : r.income;
    final top = all.length <= 5
        ? all
        : [
            ...all.take(4),
            MapEntry(
              'Kategori lain (${all.length - 4})',
              all.skip(4).fold<int>(0, (s, e) => s + e.value),
            ),
          ];
    return Column(
      children: [
        chips([keluar, masuk], tipe, (s) => setState(() => tipe = s)),
        if (total == 0)
          kosong('Belum ada $tipe.')
        else ...[
          SizedBox.square(
            dimension: 150,
            child: CustomPaint(
              painter: _Cincin([for (final e in top) e.value / total]),
              child: Center(
                child: Text(
                  '${all.length}\nkategori',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          for (final e in top.asMap().entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: kunci(e.value.key, _warna[e.key])),
                  Text(
                    '${rupiah(e.value.value)}  ·  ${(e.value.value * 100 / total).toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
        jarak,
      ],
    );
  }

  List<Widget> tabel(Rekap r) {
    final n = r.rows.length;
    if (n == 0) return [kosong('Tidak ada transaksi. Coba ubah filter.')];
    final pages = (n / 5).ceil();
    final current = math.min(page, pages - 1);
    return [
      Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: busy ? null : () => cetak(r, false),
              icon: const Icon(Icons.print_outlined, size: 18),
              label: const Text('Cetak'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: busy ? null : () => cetak(r, true),
              icon: const Icon(Icons.share_outlined, size: 16),
              label: const Text('Kirim PDF'),
            ),
          ),
        ],
      ),
      if (busy) const LinearProgressIndicator(),
      Text(
        'PDF memuat seluruh $n transaksi sesuai filter. Transfer tidak masuk selisih.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      jarak,
      Table(
        columnWidths: const {
          0: FlexColumnWidth(1.1),
          1: FlexColumnWidth(1.6),
          2: FlexColumnWidth(1.6),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(
          horizontalInside: BorderSide(color: Theme.of(context).dividerColor),
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            children: [
              for (final h in ['Tanggal', 'Transaksi', 'Nominal'])
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    h,
                    textAlign: h == 'Nominal'
                        ? TextAlign.right
                        : TextAlign.left,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          for (final x in r.rows.skip(current * 5).take(5))
            TableRow(
              children: [
                Text(x['tanggal'], style: const TextStyle(fontSize: 11)),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 4,
                  ),
                  child: Text(
                    "${label(x['jenis'])}\n${r.buku.judul(x)}",
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    rupiah(x['nominal']),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: current == 0
                ? null
                : () => setState(() => page = current - 1),
            icon: const Icon(Icons.chevron_left),
          ),
          Text('Halaman ${current + 1} / $pages'),
          IconButton(
            onPressed: current + 1 >= pages
                ? null
                : () => setState(() => page = current + 1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    ];
  }
}

const _warna = [
  Color(0xff52926c),
  Color(0xffcf644b),
  Color(0xffc19b49),
  Color(0xff6383b4),
  Color(0xff9c73a2),
];

class _Cincin extends CustomPainter {
  final List<double> p;
  _Cincin(this.p);
  @override
  void paint(Canvas c, Size s) {
    final rect = (Offset.zero & s).deflate(19);
    double angle = -math.pi / 2;
    for (final e in p.asMap().entries) {
      final arc = e.value * 2 * math.pi;
      c.drawArc(
        rect,
        angle,
        arc,
        false,
        Paint()
          ..color = _warna[e.key]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 23,
      );
      angle += arc;
    }
  }

  @override
  bool shouldRepaint(_Cincin old) => true;
}

class _Plot extends CustomPainter {
  final List<Titik> list;
  final int maxY, mode, selected;
  final Color ink;
  _Plot(this.list, this.maxY, this.mode, this.selected, this.ink);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height - 27, dx = (w - 44) / list.length;
    if (dx <= 0) return;
    double x(int i) => 44 + (i + .5) * dx;
    double y(num n) => h - (h - 11) * n / maxY;
    void teks(String text, double mid, double top, {bool right = false}) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(fontSize: 10, color: ink),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 44);
      tp.paint(c, Offset(mid - (right ? tp.width : tp.width / 2), top));
    }

    String pendek(num n) {
      for (final z in [
        (1000000000000, 'T'),
        (1000000000, 'M'),
        (1000000, 'jt'),
        (1000, 'rb'),
      ]) {
        if (n >= z.$1) {
          return '${(n / z.$1).toStringAsFixed(n % z.$1 == 0 || n / z.$1 >= 100 ? 0 : 1)}${z.$2}';
        }
      }
      return n.toStringAsFixed(n % 1 == 0 ? 0 : 1);
    }

    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(44 + selected * dx, 4, dx, h - 4),
        const Radius.circular(6),
      ),
      Paint()..color = ink.withAlpha(14),
    );
    for (final n in [0, maxY / 2, maxY]) {
      c.drawLine(
        Offset(44, y(n)),
        Offset(w, y(n)),
        Paint()..color = ink.withAlpha(38),
      );
      teks(pendek(n), 39, y(n) - 6, right: true);
    }
    for (int i = 0; i < list.length; i++) {
      if (dx >= 30 || i % 2 == 0) teks(list[i].label, x(i), h + 6);
    }
    for (int a = 0; a < 2; a++) {
      final pen = Paint()
        ..color = _warna[a]
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      Offset? prev;
      for (int i = 0; i < list.length; i++) {
        final v = a == 0 ? list[i].debit : list[i].kredit;
        final point = Offset(x(i), y(v));
        if (mode == 0) {
          final width = math.min(16.0, dx * .31);
          if (v > 0) {
            c.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(
                  point.dx + (a == 0 ? -width - 1 : 1),
                  point.dy,
                  width,
                  h - point.dy,
                ),
                const Radius.circular(3),
              ),
              pen,
            );
          }
        } else {
          if (prev != null) c.drawLine(prev, point, pen);
          c.drawCircle(point, i == selected ? 4 : 2.7, pen);
          prev = point;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Plot old) => true;
}

class Kelola extends StatelessWidget {
  final Buku b;
  final String tabel;
  const Kelola(this.b, this.tabel, {super.key});
  @override
  Widget build(BuildContext context) {
    Future<void> edit([Baris? r]) async {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => FormKas(b, tabel: tabel, row: r),
        ),
      );
      if (result == true && context.mounted) Navigator.pop(context, true);
    }

    final list = tabel == 'dompet'
        ? b.dompet
        : tabel == 'kategori'
        ? b.kategori
        : b.anggaran;
    return halaman('Kelola $tabel', [
      FilledButton.icon(
        onPressed: () => edit(),
        icon: const Icon(Icons.add),
        label: Text('Tambah $tabel'),
      ),
      jarak,
      if (tabel == 'anggaran') batas(b, DateTime.now()),
      for (final r in list)
        ListTile(
          title: Text(r['nama'] ?? b.nama[r['id_kategori']]!),
          subtitle: Text(switch (tabel) {
            'dompet' => "${r['jenis']} · Saldo ${rupiah(b.balances[r['id']]!)}",
            'kategori' => r['jenis'],
            _ =>
              "${bulan[r['bulan'] - 1]} ${r['tahun']} · ${rupiah(r['batas_nominal'])}",
          }),
          trailing: r['bawaan'] == true
              ? const Text('Bawaan')
              : const Icon(Icons.edit_outlined),
          onTap: r['bawaan'] == true ? null : () => edit(r),
        ),
    ]);
  }
}
