
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'pages/location_page.dart';
import 'pages/pengaturan_page.dart';
import 'pages/target_tabungan_page.dart';

// =====================================================
// WARNA SIMKAS
// =====================================================

const Color sageGreen = Color(0xFF8FA882);
const Color sageMist = Color(0xFFC7D3C0);
const Color warmCream = Color(0xFFF7F4ED);
const Color warmGold = Color(0xFFC8A96B);
const Color primaryGreen = Color(0xFF4E6544);
const Color textDark = Color(0xFF191C17);
const Color errorRed = Color(0xFFBA1A1A);

final supabase = Supabase.instance.client;

// =====================================================
// MAIN
// =====================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
  url: SupabaseConfig.supabaseUrl,
  publishableKey: SupabaseConfig.supabasePublishableKey,
);

  runApp(const SimkasApp());
}

// =====================================================
// APLIKASI UTAMA
// =====================================================

class SimkasApp extends StatelessWidget {
  const SimkasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SimkasThemeController.themeMode,
      builder: (context, themeMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SIMKAS',
          themeMode: themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: warmCream,
            fontFamily: 'Arial',
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryGreen,
              primary: primaryGreen,
              surface: warmCream,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: SimkasPalette.dark.surface,
            fontFamily: 'Arial',
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryGreen,
              brightness: Brightness.dark,
              primary: primaryGreen,
              surface: SimkasPalette.dark.surface,
            ),
          ),
          home: const LoadingPage(),
        );
      },
    );
  }
}

// =====================================================
// LOGO SIMKAS
// =====================================================

class SimkasLogo extends StatelessWidget {
  final double size;

  const SimkasLogo({
    super.key,
    this.size = 55,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: sageMist,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primaryGreen,
          borderRadius: BorderRadius.circular(size * 0.17),
        ),
        child: Text(
          'S',
          style: TextStyle(
            color: warmGold,
            fontSize: size * 0.42,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// =====================================================
// LOADING PAGE
// =====================================================

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  @override
  void initState() {
    super.initState();
    startLoading();
  }

  Future<void> startLoading() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final session = supabase.auth.currentSession;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => session != null
            ? LocationPage(onContinue: () => const DashboardPage())
            : const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warmCream,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SimkasLogo(size: 85),
            const SizedBox(height: 18),
            const Text(
              'SIMKAS',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: textDark,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Manajemen Keuangan Pribadi',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 55),
            SizedBox(
              width: 140,
              child: LinearProgressIndicator(
                backgroundColor: sageMist,
                color: primaryGreen,
                minHeight: 5,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Menyiapkan catatan keuanganmu...',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// LOGIN PAGE
// =====================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // PROSES LOGIN SUPABASE

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => LocationPage(
            onContinue: () => const DashboardPage(),
          ),
        ),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: errorRed,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: errorRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warmCream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 750;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 35,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1050,
                  ),
                  child: isDesktop
                      ? Row(
                          children: [
                            Expanded(child: buildBrand()),
                            const SizedBox(width: 65),
                            Expanded(child: buildLoginSection()),
                          ],
                        )
                      : Column(
                          children: [
                            buildBrand(),
                            const SizedBox(height: 35),
                            buildLoginSection(),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildBrand() {
    return Column(
      children: [
        const SimkasLogo(size: 100),
        const SizedBox(height: 18),
        const Text(
          'SIMKAS',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Manajemen Keuangan Pribadi',
          style: TextStyle(
            fontSize: 13,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget buildLoginSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            SimkasLogo(size: 38),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SIMKAS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: primaryGreen,
                  ),
                ),
                Text(
                  'Keuangan Pribadi',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 30),
        const Text(
          'Selamat datang kembali',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Masuk untuk mencatat dan mengelola target tabunganmu.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: sageMist),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alamat Email',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: inputDecoration(
                    hint: 'nama@email.com',
                    icon: Icons.email_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email wajib diisi';
                    }
                    if (!value.contains('@')) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'Kata Sandi',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: inputDecoration(
                    hint: 'Masukkan kata sandi',
                    icon: Icons.lock_outline,
                  ).copyWith(
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: sageGreen,
                        size: 19,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Kata sandi wajib diisi';
                    }
                    if (value.length < 6) {
                      return 'Minimal 6 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 23),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Masuk ke SIMKAS',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                const Row(
                  children: [
                    Expanded(child: Divider(color: sageMist)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'atau',
                        style: TextStyle(
                          color: Colors.black45,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: sageMist)),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text(
                        'Belum punya akun? ',
                        style: TextStyle(fontSize: 12),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterPage(),
                            ),
                          );
                        },
                        child: const Text(
                          'Daftar sekarang',
                          style: TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        const Center(
          child: Text(
            'SIMKAS - Manajemen Keuangan Pribadi',
            style: TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================
// REGISTER PAGE
// =====================================================

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirm = true;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final response = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text,
        data: {
          'full_name': nameController.text.trim(),
        },
      );

      if (!mounted) return;

      if (response.session != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => LocationPage(
              onContinue: () => const DashboardPage(),
            ),
          ),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registrasi berhasil. Silakan periksa email untuk konfirmasi, kemudian login.',
            ),
            backgroundColor: primaryGreen,
            duration: Duration(seconds: 5),
          ),
        );

        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: errorRed,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registrasi gagal: $e'),
          backgroundColor: errorRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warmCream,
      appBar: AppBar(
        backgroundColor: warmCream,
        foregroundColor: primaryGreen,
        elevation: 0,
        title: const Text(
          'Buat Akun SIMKAS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: primaryGreen,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  const SimkasLogo(size: 75),
                  const SizedBox(height: 18),
                  const Text(
                    'Mulai Kelola Keuanganmu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Buat akun untuk menggunakan SIMKAS.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: sageMist),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildLabel('Nama Lengkap'),
                          TextFormField(
                            controller: nameController,
                            decoration: inputDecoration(
                              hint: 'Masukkan nama lengkap',
                              icon: Icons.person_outline,
                            ),
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Nama wajib diisi';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          buildLabel('Alamat Email'),
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: inputDecoration(
                              hint: 'nama@email.com',
                              icon: Icons.email_outlined,
                            ),
                            validator: (value) {
                              if (value == null ||
                                  !value.contains('@') ||
                                  !value.contains('.')) {
                                return 'Masukkan email yang valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          buildLabel('Kata Sandi'),
                          TextFormField(
                            controller: passwordController,
                            obscureText: obscurePassword,
                            decoration: inputDecoration(
                              hint: 'Minimal 6 karakter',
                              icon: Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscurePassword =
                                        !obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: sageGreen,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.length < 6) {
                                return 'Password minimal 6 karakter';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          buildLabel('Konfirmasi Kata Sandi'),
                          TextFormField(
                            controller: confirmController,
                            obscureText: obscureConfirm,
                            decoration: inputDecoration(
                              hint: 'Ulangi kata sandi',
                              icon: Icons.lock_reset_outlined,
                            ).copyWith(
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscureConfirm =
                                        !obscureConfirm;
                                  });
                                },
                                icon: Icon(
                                  obscureConfirm
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: sageGreen,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value != passwordController.text) {
                                return 'Kata sandi tidak sama';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      'Daftar Sekarang',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: TextStyle(fontSize: 12),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
      ),
    );
  }
}

// =====================================================
// INPUT DECORATION
// =====================================================

InputDecoration inputDecoration({
  required String hint,
  required IconData icon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontSize: 11,
      color: Colors.black38,
    ),
    prefixIcon: Icon(
      icon,
      size: 18,
      color: sageGreen,
    ),
    filled: true,
    fillColor: warmCream,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 14,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: sageMist),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(
        color: primaryGreen,
        width: 1.5,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: errorRed),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: errorRed),
    ),
  );
}

// =====================================================
// DASHBOARD PAGE - TERHUBUNG KE SUPABASE
// =====================================================

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool isLoading = true;
  String? loadError;
  String selectedFilter = 'Semua';
  int currentNavIndex = 0;

  List<Map<String, dynamic>> wallets = [];
  List<Map<String, dynamic>> recentTransactions = [];
  List<Map<String, dynamic>> targets = [];
  List<Map<String, dynamic>> targetDepositRows = [];
  Map<String, String> categoryNames = {};
  Map<String, double> walletBalances = {};
  Map<String, double> targetDeposits = {};

  double totalBalance = 0;
  double monthlyIncome = 0;
  double monthlyExpense = 0;

  final List<String> monthNames = const [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  double toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  String money(num value) {
    final raw = value.round().toString();
    final result = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      result.write(raw[i]);
      final remaining = raw.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) result.write('.');
    }
    return 'Rp ${result.toString()}';
  }

  DateTime? parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  String dateLabel(dynamic value) {
    final date = parseDate(value);
    if (date == null) return '-';
    return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
  }

  Future<void> loadDashboard() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        loadError = null;
      });
    }

    try {
      final walletRows = List<Map<String, dynamic>>.from(
        await supabase.from('dompet').select().order('dibuat_pada'),
      );
      final transactionRows = List<Map<String, dynamic>>.from(
        await supabase
            .from('transaksi')
            .select()
            .order('tanggal', ascending: false)
            .order('dibuat_pada', ascending: false),
      );
      final categoryRows = List<Map<String, dynamic>>.from(
        await supabase.from('kategori').select(),
      );
      final targetRows = List<Map<String, dynamic>>.from(
        await supabase
            .from('target_tabungan')
            .select()
            .order('dibuat_pada', ascending: false),
      );
      final depositRows = List<Map<String, dynamic>>.from(
        await supabase.from('setoran_target').select(),
      );

      final now = DateTime.now();
      final thisMonth = DateTime(now.year, now.month, 1);

      final newCategoryNames = <String, String>{};
      for (final row in categoryRows) {
        newCategoryNames[row['id'].toString()] =
            (row['nama'] ?? 'Kategori').toString();
      }

      final newWalletBalances = <String, double>{};
      for (final wallet in walletRows) {
        final id = wallet['id'].toString();
        newWalletBalances[id] = toDouble(wallet['saldo_awal']);
      }

      double income = 0;
      double expense = 0;

      for (final transaction in transactionRows) {
        final type = (transaction['jenis'] ?? '').toString();
        final amount = toDouble(transaction['nominal']);
        final sourceWallet = transaction['id_dompet']?.toString();
        final destinationWallet =
            transaction['id_dompet_tujuan']?.toString();
        final transactionDate = parseDate(transaction['tanggal']);

        if (transactionDate != null &&
            !transactionDate.isBefore(thisMonth) &&
            transactionDate.year == now.year &&
            transactionDate.month == now.month) {
          if (type == 'pemasukan') income += amount;
          if (type == 'pengeluaran') expense += amount;
        }

        if (type == 'pemasukan' && sourceWallet != null) {
          newWalletBalances[sourceWallet] =
              (newWalletBalances[sourceWallet] ?? 0) + amount;
        } else if (type == 'pengeluaran' && sourceWallet != null) {
          newWalletBalances[sourceWallet] =
              (newWalletBalances[sourceWallet] ?? 0) - amount;
        } else if (type == 'transfer') {
          if (sourceWallet != null) {
            newWalletBalances[sourceWallet] =
                (newWalletBalances[sourceWallet] ?? 0) - amount;
          }
          if (destinationWallet != null) {
            newWalletBalances[destinationWallet] =
                (newWalletBalances[destinationWallet] ?? 0) + amount;
          }
        }
      }

      final newTargetDeposits = <String, double>{};
      for (final deposit in depositRows) {
        final targetId = deposit['id_target']?.toString();
        if (targetId != null) {
          newTargetDeposits[targetId] =
              (newTargetDeposits[targetId] ?? 0) +
              toDouble(deposit['nominal']);
        }
      }

      final sortedTransactions = [...transactionRows];
      sortedTransactions.sort((a, b) {
        final dateA = parseDate(a['tanggal']) ?? DateTime(2000);
        final dateB = parseDate(b['tanggal']) ?? DateTime(2000);
        return dateB.compareTo(dateA);
      });

      if (!mounted) return;
      setState(() {
        wallets = walletRows;
        recentTransactions = sortedTransactions.take(8).toList();
        targets = targetRows;
        targetDepositRows = depositRows;
        categoryNames = newCategoryNames;
        walletBalances = newWalletBalances;
        targetDeposits = newTargetDeposits;
        monthlyIncome = income;
        monthlyExpense = expense;
        totalBalance =
            newWalletBalances.values.fold<double>(0, (sum, value) => sum + value);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadError = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> logout() async {
    try {
      await supabase.auth.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: errorRed),
      );
    }
  }

  String walletTypeLabel(dynamic type) {
    switch ((type ?? '').toString()) {
      case 'rekening bank':
        return 'Bank';
      case 'e-wallet':
        return 'E-Wallet';
      case 'tunai':
        return 'Tunai';
      default:
        return (type ?? 'Dompet').toString();
    }
  }

  IconData walletIcon(dynamic type) {
    switch ((type ?? '').toString()) {
      case 'rekening bank':
        return Icons.account_balance_outlined;
      case 'e-wallet':
        return Icons.account_balance_wallet_outlined;
      case 'tunai':
        return Icons.payments_outlined;
      default:
        return Icons.wallet_outlined;
    }
  }

  List<Map<String, dynamic>> get filteredTransactions {
    if (selectedFilter == 'Semua') return recentTransactions;
    return recentTransactions
        .where((item) => item['jenis'] == selectedFilter.toLowerCase())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final fullName =
        (user?.userMetadata?['full_name'] ?? 'Pengguna').toString();
    final firstName = fullName.trim().split(' ').first;
    final now = DateTime.now();

    final palette = SimkasPalette.of(context);

    return Scaffold(
      backgroundColor: palette.surface,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: currentNavIndex == 4
            ? PengaturanView(
                supabase: supabase,
                onLogout: logout,
              )
            : isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: primaryGreen),
                  )
                : loadError != null
                    ? RefreshIndicator(
                        color: primaryGreen,
                        onRefresh: loadDashboard,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.8,
                            child: _buildError(),
                          ),
                        ),
                      )
                    : currentNavIndex == 3
                        ? TargetTabunganView(
                            supabase: supabase,
                            targets: targets,
                            deposits: targetDepositRows,
                            wallets: wallets,
                            targetDeposits: targetDeposits,
                            onRefresh: loadDashboard,
                            onLogout: logout,
                            formatMoney: money,
                            toDouble: toDouble,
                          )
                        : RefreshIndicator(
                        color: primaryGreen,
                        onRefresh: loadDashboard,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 112),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(firstName, now),
                              const SizedBox(height: 18),
                              _buildBalanceCard(),
                              const SizedBox(height: 22),
                              _buildSectionTitle(
                                'Sumber Dana',
                                trailing: '${wallets.length} Dompet Aktif',
                              ),
                              const SizedBox(height: 11),
                              _buildWallets(),
                              const SizedBox(height: 23),
                              _buildSectionTitle(
                                'Target Tabungan',
                                action: 'Lihat Semua',
                                onAction: () =>
                                    setState(() => currentNavIndex = 3),
                              ),
                              const SizedBox(height: 11),
                              _buildTargets(),
                              const SizedBox(height: 23),
                              _buildSectionTitle(
                                'Transaksi Terbaru',
                                action: 'Lihat Semua',
                                onAction: () =>
                                    _showComingSoon('Riwayat transaksi'),
                              ),
                              const SizedBox(height: 10),
                              _buildTransactionFilters(),
                              const SizedBox(height: 8),
                              _buildTransactions(),
                            ],
                          ),
                        ),
                      ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 45, color: errorRed),
            const SizedBox(height: 12),
            const Text(
              'Data dashboard belum dapat dimuat',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, color: textDark),
            ),
            const SizedBox(height: 7),
            Text(
              loadError ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: loadDashboard,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String firstName, DateTime now) {
    return Row(
      children: [
        const SimkasLogo(size: 42),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SIMKAS',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: primaryGreen,
                  letterSpacing: 0.4,
                ),
              ),
              Text(
                'Halo, $firstName',
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sageMist),
          ),
          child: Text(
            '${monthNames[now.month - 1].substring(0, 3)} ${now.year}',
            style: const TextStyle(
              color: primaryGreen,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ),
        const SizedBox(width: 8),
        PopupMenuButton<String>(
          tooltip: 'Menu akun',
          onSelected: (value) {
            if (value == 'logout') logout();
          },
          icon: const Icon(Icons.notifications_none_rounded, color: primaryGreen),
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, size: 18, color: errorRed),
                  SizedBox(width: 9),
                  Text('Keluar akun'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: sageGreen,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withValues(alpha: 0.12),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Saldo Semua Dompet',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            money(totalBalance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _summaryBox(
                  title: 'Pemasukan',
                  amount: monthlyIncome,
                  icon: Icons.south_west_rounded,
                  amountColor: primaryGreen,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _summaryBox(
                  title: 'Pengeluaran',
                  amount: monthlyExpense,
                  icon: Icons.north_east_rounded,
                  amountColor: errorRed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryBox({
    required String title,
    required double amount,
    required IconData icon,
    required Color amountColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: warmCream,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: amountColor),
              const SizedBox(width: 4),
              Text(title, style: const TextStyle(fontSize: 9, color: Colors.black54)),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              money(amount),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: amountColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title, {
    String? trailing,
    String? action,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: textDark,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
        if (trailing != null)
          Text(trailing, style: const TextStyle(fontSize: 9, color: Colors.black54)),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: primaryGreen,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(action, style: const TextStyle(fontSize: 9)),
          ),
      ],
    );
  }

  Widget _buildWallets() {
    if (wallets.isEmpty) {
      return _emptyCard('Belum ada dompet. Tambahkan dompet untuk melihat sumber dana.');
    }

    return SizedBox(
      height: 91,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: wallets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final wallet = wallets[index];
          final id = wallet['id'].toString();
          final type = wallet['jenis'];
          final balance = walletBalances[id] ?? toDouble(wallet['saldo_awal']);
          return Container(
            width: 119,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: sageMist),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(walletIcon(type), size: 16, color: primaryGreen),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        walletTypeLabel(type),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 9, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  (wallet['nama'] ?? 'Dompet').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    money(balance),
                    style: const TextStyle(
                      color: primaryGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTargets() {
    if (targets.isEmpty) {
      return _emptyCard('Belum ada target tabungan. Target yang kamu buat akan tampil di sini.');
    }

    return Column(
      children: targets.take(2).map((target) {
        final id = target['id'].toString();
        final targetAmount = toDouble(target['target_nominal']);
        final saved = targetDeposits[id] ?? 0;
        final progress = targetAmount <= 0
            ? 0.0
            : (saved / targetAmount).clamp(0.0, 1.0).toDouble();
        final percent = (progress * 100).round();

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: sageMist),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 31,
                    height: 31,
                    decoration: const BoxDecoration(
                      color: warmCream,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.savings_outlined, color: warmGold, size: 17),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (target['nama'] ?? 'Target tabungan').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${money(saved)} / ${money(targetAmount)}',
                          style: const TextStyle(fontSize: 9, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: warmCream,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$percent%',
                      style: const TextStyle(
                        color: primaryGreen,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: sageMist,
                  color: sageGreen,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTransactionFilters() {
    return Wrap(
      spacing: 6,
      children: ['Semua', 'Pengeluaran', 'Pemasukan'].map((filter) {
        final selected = selectedFilter == filter;
        return ChoiceChip(
          label: Text(filter, style: const TextStyle(fontSize: 9)),
          selected: selected,
          onSelected: (_) => setState(() => selectedFilter = filter),
          selectedColor: primaryGreen,
          backgroundColor: Colors.white,
          labelStyle: TextStyle(
            color: selected ? Colors.white : Colors.black54,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
          side: BorderSide(color: selected ? primaryGreen : sageMist),
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 3),
        );
      }).toList(),
    );
  }

  Widget _buildTransactions() {
    final items = filteredTransactions;
    if (items.isEmpty) {
      return _emptyCard('Belum ada transaksi pada kategori ini.');
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: sageMist),
      ),
      child: Column(
        children: items.map((transaction) {
          final type = (transaction['jenis'] ?? '').toString();
          final amount = toDouble(transaction['nominal']);
          final isIncome = type == 'pemasukan';
          final isTransfer = type == 'transfer';
          final categoryId = transaction['id_kategori']?.toString();
          final category = categoryNames[categoryId] ??
              (isTransfer ? 'Transfer Dompet' : 'Transaksi');
          final walletId = transaction['id_dompet']?.toString();
          final wallet = wallets.cast<Map<String, dynamic>?>().firstWhere(
                (item) => item?['id']?.toString() == walletId,
                orElse: () => null,
              );
          final walletName = wallet?['nama']?.toString() ?? 'Dompet';
          final title = (transaction['catatan']?.toString().trim().isNotEmpty ?? false)
              ? transaction['catatan'].toString()
              : category;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isIncome ? sageMist : warmCream,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isIncome
                        ? Icons.south_west_rounded
                        : isTransfer
                            ? Icons.swap_horiz_rounded
                            : Icons.north_east_rounded,
                    color: isIncome ? primaryGreen : warmGold,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$walletName • ${dateLabel(transaction['tanggal'])}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 8, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${isIncome ? '+' : isTransfer ? '' : '-'}${money(amount)}',
                  style: TextStyle(
                    color: isIncome ? primaryGreen : isTransfer ? warmGold : errorRed,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _emptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: sageMist),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 10, color: Colors.black54),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return SimkasFloatingNavBar(
      selectedIndex: currentNavIndex,
      onDestinationSelected: (index) {
        if (index == 0) {
          setState(() => currentNavIndex = 0);
        } else if (index == 1) {
          _showComingSoon('Grafik keuangan');
        } else if (index == 2) {
          _showComingSoon('Catat transaksi');
        } else if (index == 3) {
          setState(() => currentNavIndex = 3);
        } else if (index == 4) {
          setState(() => currentNavIndex = 4);
        }
      },
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature akan kita aktifkan pada tahap berikutnya.'),
        duration: const Duration(seconds: 2),
        backgroundColor: primaryGreen,
      ),
    );
  }
}
