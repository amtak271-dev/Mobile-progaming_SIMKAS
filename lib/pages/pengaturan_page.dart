import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/simkas_shell.dart';

/// Pengaturan screen implemented directly from Stitch Pengaturan.html.
class PengaturanView extends StatefulWidget {
  final ValueChanged<String>? onKelola;
  final SupabaseClient supabase;
  final Future<void> Function() onLogout;
  final String? overrideName;
  final String? overrideEmail;
  final String? overridePhone;
  final String? overrideOccupation;
  final Future<void> Function(String phone, String occupation)? onSaveProfile;

  const PengaturanView({
    super.key,
    this.onKelola,
    required this.supabase,
    required this.onLogout,
    this.overrideName,
    this.overrideEmail,
    this.overridePhone,
    this.overrideOccupation,
    this.onSaveProfile,
  });

  @override
  State<PengaturanView> createState() => _PengaturanViewState();
}

class _PengaturanViewState extends State<PengaturanView> {
  final _phoneController = TextEditingController();
  final _occupationController = TextEditingController();

  bool _isProfileExpanded = false;
  bool _isSavingProfile = false;
  late String _savedPhone;
  late String _savedOccupation;

  @override
  void initState() {
    super.initState();
    final meta = widget.supabase.auth.currentUser?.userMetadata;
    _savedPhone = (widget.overridePhone ?? meta?['phone_number'] ?? '')
        .toString()
        .trim();
    _savedOccupation = (widget.overrideOccupation ?? meta?['occupation'] ?? '')
        .toString()
        .trim();
    _phoneController.text = _savedPhone;
    _occupationController.text = _savedOccupation;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _occupationController.dispose();
    super.dispose();
  }

  String _initialsFrom(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _saveOptionalProfile() async {
    final phone = _phoneController.text.trim();
    final occupation = _occupationController.text.trim();

    setState(() => _isSavingProfile = true);
    final messenger = ScaffoldMessenger.of(context);
    final palette = SimkasPalette.of(context);

    try {
      if (widget.onSaveProfile != null) {
        await widget.onSaveProfile!(phone, occupation);
      } else if (widget.supabase.auth.currentUser != null) {
        final existingMeta = Map<String, dynamic>.from(
          widget.supabase.auth.currentUser?.userMetadata ?? const {},
        );
        existingMeta['phone_number'] = phone;
        existingMeta['occupation'] = occupation;
        await widget.supabase.auth.updateUser(
          UserAttributes(data: existingMeta),
        );
      }

      if (!mounted) return;
      setState(() {
        _savedPhone = phone;
        _savedOccupation = occupation;
        _isProfileExpanded = false;
      });
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Data diri berhasil disimpan.'),
          backgroundColor: palette.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data diri: $e'),
          backgroundColor: palette.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingProfile = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = SimkasPalette.of(context);
    final user = widget.supabase.auth.currentUser;
    final fullName =
        (widget.overrideName ??
                user?.userMetadata?['full_name'] ??
                'Pengguna SIMKAS')
            .toString()
            .trim();
    final email = (widget.overrideEmail ?? user?.email ?? '-').toString();
    final initials = _initialsFrom(fullName);
    final hasOptionalData =
        _savedPhone.isNotEmpty || _savedOccupation.isNotEmpty;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SimkasAppHeader(
                subtitle: 'Pengaturan',
                onLogout: widget.onLogout,
              ),
              const SizedBox(height: 18),
              _buildProfileCard(
                palette: palette,
                initials: initials,
                fullName: fullName.isEmpty ? 'Pengguna SIMKAS' : fullName,
                email: email,
                hasOptionalData: hasOptionalData,
              ),
              const SizedBox(height: 24),
              if (widget.onKelola != null)
                for (final t in ['dompet', 'kategori', 'anggaran'])
                  ListTile(
                    title: Text('Kelola $t'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => widget.onKelola!(t),
                  ),
              _buildThemeSection(palette),
              const SizedBox(height: 24),
              _buildInfoSection(palette),
              const SizedBox(height: 24),
              _buildLogoutButton(palette),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard({
    required SimkasPalette palette,
    required String initials,
    required String fullName,
    required String email,
    required bool hasOptionalData,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: palette.sageGreen,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initials,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: palette.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              height: 24 / 18,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 16 / 12,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () =>
                    setState(() => _isProfileExpanded = !_isProfileExpanded),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.sageMist,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.sageGreen),
                  ),
                  child: Text(
                    _isProfileExpanded ? 'Tutup' : 'Edit Profil',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: palette.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: palette.outlineVariant),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Data diri tambahan bersifat opsional',
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                hasOptionalData ? 'Terisi' : 'Belum diisi',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: palette.success,
                ),
              ),
            ],
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(height: 1, color: palette.outlineVariant),
                  const SizedBox(height: 12),
                  Text(
                    'Nomor HP (Opsional)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(fontSize: 14, color: palette.onSurface),
                    decoration: _inputDecoration(
                      palette: palette,
                      hint: 'Contoh: 081234567890',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pekerjaan (Opsional)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _occupationController,
                    textCapitalization: TextCapitalization.words,
                    style: TextStyle(fontSize: 14, color: palette.onSurface),
                    decoration: _inputDecoration(
                      palette: palette,
                      hint: 'Contoh: Desainer Produk',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSavingProfile ? null : _saveOptionalProfile,
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _isSavingProfile ? 'Menyimpan...' : 'Simpan Data Diri',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: _isProfileExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 240),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSection(SimkasPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tampilan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: palette.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        ValueListenableBuilder<ThemeMode>(
          valueListenable: SimkasThemeController.themeMode,
          builder: (context, mode, _) {
            final isLight = mode != ThemeMode.dark;
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surfaceLowest,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: palette.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.palette_outlined,
                          size: 20,
                          color: palette.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tema Aplikasi',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: palette.onSurface,
                              ),
                            ),
                            Text(
                              isLight
                                  ? 'Mode Terang aktif'
                                  : 'Mode Gelap aktif',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: palette.surfaceLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ThemeOptionButton(
                            label: 'Terang',
                            icon: Icons.light_mode_outlined,
                            selected: isLight,
                            palette: palette,
                            onTap: () => SimkasThemeController.setLight(true),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _ThemeOptionButton(
                            label: 'Gelap',
                            icon: Icons.dark_mode_outlined,
                            selected: !isLight,
                            palette: palette,
                            onTap: () => SimkasThemeController.setLight(false),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInfoSection(SimkasPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informasi & Bantuan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: palette.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: palette.surfaceLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Column(
            children: [
              _InfoRowTile(
                palette: palette,
                icon: Icons.help_outline,
                title: 'Bantuan & FAQ',
                subtitle: 'Panduan catat transaksi & tabungan',
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                onTap: () => _showFaqSheet(context),
              ),
              Divider(height: 1, color: palette.outlineVariant),
              _InfoRowTile(
                palette: palette,
                icon: Icons.info_outline,
                title: 'Tentang Aplikasi',
                subtitle: 'SIMKAS v1.0.0 • Manajemen Keuangan',
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                onTap: () => _showAboutSheet(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutButton(SimkasPalette palette) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: palette.errorContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.error.withValues(alpha: 0.2)),
        ),
        child: InkWell(
          onTap: () => _confirmLogout(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout, size: 20, color: palette.onErrorContainer),
                const SizedBox(width: 8),
                Text(
                  'Keluar dari Akun',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: palette.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required SimkasPalette palette,
    required String hint,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 14, color: palette.onSurfaceVariant),
      filled: true,
      fillColor: palette.surfaceLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: palette.primary, width: 1.5),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final palette = SimkasPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: palette.surfaceLowest,
          title: Text(
            'Keluar dari Akun?',
            style: TextStyle(color: palette.onSurface),
          ),
          content: Text(
            'Kamu perlu masuk kembali untuk melihat catatan keuanganmu.',
            style: TextStyle(color: palette.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: SimkasTokens.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await widget.onLogout();
    }
  }

  void _showFaqSheet(BuildContext context) {
    final palette = SimkasPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Bantuan & FAQ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              _faqItem(
                palette,
                'Bagaimana cara membuat target tabungan?',
                'Buka tab Tabungan di navigasi bawah, lalu ketuk tombol Buat Target Baru dan isi nama, jenis target, serta nominalnya.',
              ),
              const SizedBox(height: 10),
              _faqItem(
                palette,
                'Bagaimana cara mencatat setoran ke target?',
                'Ketuk salah satu kartu target di halaman Tabungan, lalu pilih Setor Tabungan dan masukkan nominal setoran beserta dompet sumbernya.',
              ),
              const SizedBox(height: 10),
              _faqItem(
                palette,
                'Apakah nomor HP dan pekerjaan wajib diisi?',
                'Tidak. Data diri tambahan di halaman Pengaturan bersifat opsional dan dapat diperbarui kapan saja.',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _faqItem(SimkasPalette palette, String question, String answer) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: palette.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              color: palette.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutSheet(BuildContext context) {
    final palette = SimkasPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 18),
              const SimkasHeaderMark(),
              const SizedBox(height: 12),
              Text(
                'SIMKAS v1.0.0',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sistem Aplikasi Manajemen Keuangan Pribadi untuk mencatat pemasukan, pengeluaran, dompet, dan target tabungan dengan tenang.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 18 / 12,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final SimkasPalette palette;
  final VoidCallback onTap;

  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? palette.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : palette.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.25,
                  color: selected ? Colors.white : palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRowTile extends StatelessWidget {
  final SimkasPalette palette;
  final IconData icon;
  final String title;
  final String subtitle;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  const _InfoRowTile({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: palette.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: palette.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
