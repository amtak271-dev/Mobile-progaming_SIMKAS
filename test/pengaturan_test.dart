import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_application_1/pages/pengaturan_page.dart';
import 'package:flutter_application_1/widgets/simkas_shell.dart';

void main() {
  final dummyClient = SupabaseClient(
    'https://example.supabase.co',
    'dummy-publishable-key',
  );

  setUp(() {
    SimkasThemeController.setLight(true);
  });

  tearDown(() {
    SimkasThemeController.setLight(true);
  });

  testWidgets('PengaturanView renders Stitch sections and 5-tab nav', (
    WidgetTester tester,
  ) async {
    int? tappedTab;

    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: SimkasThemeController.themeMode,
        builder: (_, mode, _) {
          return MaterialApp(
            themeMode: mode,
            theme: ThemeData.light(useMaterial3: true),
            darkTheme: ThemeData.dark(useMaterial3: true),
            home: Scaffold(
              backgroundColor: SimkasPalette.light.surface,
              extendBody: true,
              body: SafeArea(
                bottom: false,
                child: PengaturanView(
                  supabase: dummyClient,
                  overrideName: 'Raka Pratama',
                  overrideEmail: 'raka.pratama@email.com',
                  onLogout: () async {},
                ),
              ),
              bottomNavigationBar: SimkasFloatingNavBar(
                selectedIndex: 4,
                onDestinationSelected: (index) => tappedTab = index,
              ),
            ),
          );
        },
      ),
    );

    expect(find.text('SIMKAS'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('RP'), findsOneWidget);
    expect(find.text('Raka Pratama'), findsOneWidget);
    expect(find.text('raka.pratama@email.com'), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Belum diisi'), findsOneWidget);

    expect(find.text('Tampilan'), findsOneWidget);
    expect(find.text('Tema Aplikasi'), findsOneWidget);
    expect(find.text('Mode Terang aktif'), findsOneWidget);
    expect(find.text('Terang'), findsOneWidget);
    expect(find.text('Gelap'), findsOneWidget);

    expect(find.text('Informasi & Bantuan'), findsOneWidget);
    expect(find.text('Bantuan & FAQ'), findsOneWidget);
    expect(find.text('Tentang Aplikasi'), findsOneWidget);
    expect(find.text('Keluar dari Akun'), findsOneWidget);

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Tabungan'), findsOneWidget);
    expect(find.text('Atur'), findsOneWidget);

    await tester.tap(find.text('Tabungan'));
    expect(tappedTab, 3);
  });

  testWidgets('PengaturanView toggles profile form and theme mode', (
    WidgetTester tester,
  ) async {
    String savedPhone = '';
    String savedJob = '';
    bool loggedOut = false;

    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: SimkasThemeController.themeMode,
        builder: (_, mode, _) {
          return MaterialApp(
            themeMode: mode,
            theme: ThemeData.light(useMaterial3: true),
            darkTheme: ThemeData.dark(useMaterial3: true),
            home: Scaffold(
              body: SafeArea(
                child: PengaturanView(
                  supabase: dummyClient,
                  overrideName: 'Raka Pratama',
                  overrideEmail: 'raka.pratama@email.com',
                  onSaveProfile: (phone, job) async {
                    savedPhone = phone;
                    savedJob = job;
                  },
                  onLogout: () async {
                    loggedOut = true;
                  },
                ),
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '081234567890');
    await tester.enterText(find.byType(TextField).at(1), 'Desainer Produk');
    await tester.tap(find.text('Simpan Data Diri'));
    await tester.pumpAndSettle();

    expect(savedPhone, '081234567890');
    expect(savedJob, 'Desainer Produk');
    expect(find.text('Terisi'), findsOneWidget);

    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    expect(SimkasThemeController.themeMode.value, ThemeMode.dark);
    expect(find.text('Mode Gelap aktif'), findsOneWidget);

    await tester.ensureVisible(find.text('Keluar dari Akun'));
    await tester.tap(find.text('Keluar dari Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari Akun?'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(loggedOut, isTrue);
  });
}
