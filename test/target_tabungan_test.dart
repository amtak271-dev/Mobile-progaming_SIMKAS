import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_application_1/pages/target_tabungan_page.dart';

String _testMoney(num value) {
  final raw = value.round().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < raw.length; i++) {
    buffer.write(raw[i]);
    final remaining = raw.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
  }
  return 'Rp $buffer';
}

double _testToDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

void main() {
  final dummyClient = SupabaseClient(
    'https://example.supabase.co',
    'dummy-publishable-key',
  );

  testWidgets('TargetTabunganView renders Stitch summary and active goals', (
    WidgetTester tester,
  ) async {
    int? tappedTab;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: SimkasTokens.warmCream,
          extendBody: true,
          body: SafeArea(
            bottom: false,
            child: TargetTabunganView(
              supabase: dummyClient,
              targets: const [
                {
                  'id': 't1',
                  'nama': 'Dana Darurat',
                  'jenis': 'dana darurat',
                  'target_nominal': 15000000,
                  'tenggat': '2027-03-01',
                },
                {
                  'id': 't2',
                  'nama': 'Laptop Kerja Baru',
                  'jenis': 'umum',
                  'target_nominal': 12000000,
                  'tenggat': '2027-08-01',
                },
                {
                  'id': 't3',
                  'nama': 'Liburan Akhir Tahun',
                  'jenis': 'umum',
                  'target_nominal': 5000000,
                  'tenggat': '2027-12-01',
                },
              ],
              deposits: const [],
              wallets: const [
                {'id': 'w1', 'nama': 'Bank BCA'},
              ],
              targetDeposits: const {
                't1': 10800000,
                't2': 5500000,
                't3': 3000000,
              },
              onRefresh: () async {},
              onLogout: () async {},
              formatMoney: _testMoney,
              toDouble: _testToDouble,
            ),
          ),
          bottomNavigationBar: SimkasFloatingNavBar(
            selectedIndex: 3,
            onDestinationSelected: (index) => tappedTab = index,
          ),
        ),
      ),
    );

    expect(find.text('SIMKAS'), findsOneWidget);
    expect(find.text('Target Tabungan'), findsOneWidget);
    expect(find.text('Total Tabungan Terkumpul'), findsOneWidget);
    expect(find.text('Rp 19.300.000'), findsOneWidget);
    expect(
      find.text('60% tercapai dari total target Rp 32.000.000'),
      findsOneWidget,
    );
    expect(find.text('Buat Target Baru'), findsOneWidget);
    expect(find.text('Target Aktif'), findsOneWidget);
    expect(find.text('3 Target'), findsOneWidget);

    expect(find.text('Dana Darurat'), findsOneWidget);
    expect(find.text('Target: Mar 2027'), findsOneWidget);
    expect(find.text('72%'), findsOneWidget);
    expect(find.text('Laptop Kerja Baru'), findsOneWidget);
    expect(find.text('46%'), findsOneWidget);
    expect(find.text('Liburan Akhir Tahun'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    expect(tappedTab, 0);
  });

  testWidgets('TargetTabunganView renders empty state when no targets', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: SimkasTokens.warmCream,
          body: TargetTabunganView(
            supabase: dummyClient,
            targets: const [],
            deposits: const [],
            wallets: const [],
            targetDeposits: const {},
            onRefresh: () async {},
            onLogout: () async {},
            formatMoney: _testMoney,
            toDouble: _testToDouble,
          ),
        ),
      ),
    );

    expect(find.text('Belum ada target tabungan'), findsOneWidget);
    expect(find.text('0 Target'), findsOneWidget);
    expect(find.text('Rp 0'), findsOneWidget);
  });
}
