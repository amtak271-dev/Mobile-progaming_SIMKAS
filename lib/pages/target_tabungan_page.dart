import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared SIMKAS color tokens aligned with Stitch DESIGN.md.
class SimkasTokens {
  static const Color sageGreen = Color(0xFF8FA882);
  static const Color sageMist = Color(0xFFC7D3C0);
  static const Color warmCream = Color(0xFFF7F4ED);
  static const Color warmGold = Color(0xFFC8A96B);
  static const Color primary = Color(0xFF4E6544);
  static const Color primaryContainer = Color(0xFFD0EAC0);
  static const Color onPrimaryContainer = Color(0xFF0C2006);
  static const Color secondary = Color(0xFF735B25);
  static const Color secondaryContainer = Color(0xFFFFEFD5);
  static const Color onSecondaryContainer = Color(0xFF261A00);
  static const Color surfaceLowest = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFF0F2E9);
  static const Color surfaceContainer = Color(0xFFE1E3DB);
  static const Color onSurface = Color(0xFF191C17);
  static const Color onSurfaceVariant = Color(0xFF454842);
  static const Color outlineVariant = Color(0xFFC5C7BF);
  static const Color success = Color(0xFF374D2E);
  static const Color error = Color(0xFFBA1A1A);
}

/// Compact 36x36 SIMKAS mark matching the Stitch shared destination header.
class SimkasHeaderMark extends StatelessWidget {
  const SimkasHeaderMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: SimkasTokens.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(7),
      child: CustomPaint(painter: _SimkasMarkPainter()),
    );
  }
}

class _SimkasMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);

    final creamStroke = Paint()
      ..color = SimkasTokens.warmCream
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final goldStroke = Paint()
      ..color = SimkasTokens.warmGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final goldFill = Paint()
      ..color = SimkasTokens.warmGold
      ..style = PaintingStyle.fill;

    final topPath = Path()
      ..moveTo(44, 16)
      ..lineTo(26, 16)
      ..cubicTo(19.3726, 16, 14, 21.3726, 14, 28)
      ..cubicTo(14, 34.6274, 19.3726, 40, 26, 40)
      ..lineTo(36, 40);

    final bottomPath = Path()
      ..moveTo(20, 48)
      ..lineTo(38, 48)
      ..cubicTo(44.6274, 48, 50, 42.6274, 50, 36)
      ..cubicTo(50, 29.3726, 44.6274, 24, 38, 24)
      ..lineTo(28, 24);

    canvas.drawPath(topPath, creamStroke);
    canvas.drawPath(bottomPath, goldStroke);
    canvas.drawCircle(const Offset(46, 16), 4.5, goldFill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Shared floating bottom navigation capsule from Stitch.
class SimkasFloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const SimkasFloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 358),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: SimkasTokens.surfaceLowest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: SimkasTokens.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _NavTabButton(
                      label: 'Beranda',
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      selected: selectedIndex == 0,
                      onTap: () => onDestinationSelected(0),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _NavTabButton(
                      label: 'Grafik',
                      icon: Icons.analytics_outlined,
                      activeIcon: Icons.analytics,
                      selected: selectedIndex == 1,
                      onTap: () => onDestinationSelected(1),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _NavTabButton(
                      label: 'Catat',
                      icon: Icons.add_circle_outline,
                      activeIcon: Icons.add_circle,
                      selected: false,
                      isPrimaryAction: true,
                      onTap: () => onDestinationSelected(2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _NavTabButton(
                      label: 'Tabungan',
                      icon: Icons.savings_outlined,
                      activeIcon: Icons.savings,
                      selected: selectedIndex == 3,
                      onTap: () => onDestinationSelected(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final bool isPrimaryAction;
  final VoidCallback onTap;

  const _NavTabButton({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
    this.isPrimaryAction = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor;
    final Color foregroundColor;

    if (isPrimaryAction) {
      backgroundColor = SimkasTokens.primary;
      foregroundColor = Colors.white;
    } else if (selected) {
      backgroundColor = SimkasTokens.sageMist;
      foregroundColor = SimkasTokens.onSurface;
    } else {
      backgroundColor = Colors.transparent;
      foregroundColor = SimkasTokens.onSurfaceVariant;
    }

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        hoverColor: isPrimaryAction ? SimkasTokens.success : SimkasTokens.surfaceLow,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 22,
                color: foregroundColor,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 14 / 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Target Tabungan screen implemented directly from Stitch TargetTabungan.html.
class TargetTabunganView extends StatelessWidget {
  final SupabaseClient supabase;
  final List<Map<String, dynamic>> targets;
  final List<Map<String, dynamic>> deposits;
  final List<Map<String, dynamic>> wallets;
  final Map<String, double> targetDeposits;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLogout;
  final String Function(num value) formatMoney;
  final double Function(dynamic value) toDouble;

  const TargetTabunganView({
    super.key,
    required this.supabase,
    required this.targets,
    required this.deposits,
    required this.wallets,
    required this.targetDeposits,
    required this.onRefresh,
    required this.onLogout,
    required this.formatMoney,
    required this.toDouble,
  });

  static const List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _formatDeadline(dynamic rawDate) {
    if (rawDate == null) return 'Tanpa tenggat';
    final parsed = DateTime.tryParse(rawDate.toString());
    if (parsed == null) return 'Tanpa tenggat';
    return 'Target: ${_shortMonths[parsed.month - 1]} ${parsed.year}';
  }

  String _formatFullDate(dynamic rawDate) {
    if (rawDate == null) return '-';
    final parsed = DateTime.tryParse(rawDate.toString());
    if (parsed == null) return '-';
    return '${parsed.day} ${_shortMonths[parsed.month - 1]} ${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final periodLabel = '${_shortMonths[now.month - 1]} ${now.year}';

    final totalTarget = targets.fold<double>(
      0,
      (sum, item) => sum + toDouble(item['target_nominal']),
    );
    final totalSaved = targets.fold<double>(
      0,
      (sum, item) => sum + (targetDeposits[item['id'].toString()] ?? 0),
    );
    final overallPercent = totalTarget <= 0
        ? 0
        : ((totalSaved / totalTarget) * 100).clamp(0, 100).round();

    return RefreshIndicator(
      color: SimkasTokens.primary,
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(periodLabel),
                const SizedBox(height: 18),
                _buildSummaryCard(
                  context: context,
                  totalSaved: totalSaved,
                  totalTarget: totalTarget,
                  overallPercent: overallPercent,
                ),
                const SizedBox(height: 24),
                _buildSectionHeader(),
                const SizedBox(height: 12),
                if (targets.isEmpty)
                  _buildEmptyState(context)
                else
                  ..._buildTargetCards(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String periodLabel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: Row(
            children: [
              SimkasHeaderMark(),
              SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SIMKAS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: SimkasTokens.onSurface,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Target Tabungan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 14 / 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                        color: SimkasTokens.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: SimkasTokens.surfaceLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: SimkasTokens.outlineVariant),
              ),
              child: Text(
                periodLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.25,
                  color: SimkasTokens.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: SimkasTokens.surfaceLowest,
                shape: BoxShape.circle,
                border: Border.all(color: SimkasTokens.outlineVariant),
              ),
              child: PopupMenuButton<String>(
                tooltip: 'Menu akun',
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  size: 20,
                  color: SimkasTokens.onSurface,
                ),
                onSelected: (value) {
                  if (value == 'logout') onLogout();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 18, color: SimkasTokens.error),
                        SizedBox(width: 9),
                        Text('Keluar akun'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required BuildContext context,
    required double totalSaved,
    required double totalTarget,
    required int overallPercent,
  }) {
    final subtitleText = targets.isEmpty
        ? 'Belum ada target aktif. Mulai buat target pertamamu.'
        : '$overallPercent% tercapai dari total target ${formatMoney(totalTarget)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SimkasTokens.warmGold,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Tabungan Terkumpul',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.25,
                  color: SimkasTokens.onSurface,
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: SimkasTokens.warmCream,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.savings_outlined,
                  size: 20,
                  color: SimkasTokens.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatMoney(totalSaved),
              style: const TextStyle(
                fontSize: 30,
                height: 36 / 30,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: SimkasTokens.onSurface,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitleText,
            style: const TextStyle(
              fontSize: 12,
              height: 16 / 12,
              letterSpacing: 0.1,
              color: SimkasTokens.onSurface,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openTargetFormSheet(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Buat Target Baru',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: SimkasTokens.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Target Aktif',
          style: TextStyle(
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.15,
            color: SimkasTokens.onSurface,
          ),
        ),
        Text(
          '${targets.length} Target',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.25,
            color: SimkasTokens.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SimkasTokens.surfaceLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SimkasTokens.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: SimkasTokens.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.savings_outlined,
              color: SimkasTokens.secondary,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada target tabungan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: SimkasTokens.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Buat target dana darurat atau kebutuhan lainnya untuk mulai menabung secara terarah.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              color: SimkasTokens.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTargetCards(BuildContext context) {
    final cards = <Widget>[];
    for (int i = 0; i < targets.length; i++) {
      final target = targets[i];
      if (i > 0) cards.add(const SizedBox(height: 12));
      cards.add(_buildTargetCard(context, target, i));
    }
    return cards;
  }

  Widget _buildTargetCard(
    BuildContext context,
    Map<String, dynamic> target,
    int index,
  ) {
    final id = target['id'].toString();
    final name = (target['nama'] ?? 'Target Tabungan').toString();
    final jenis = (target['jenis'] ?? 'umum').toString().toLowerCase();
    final targetNominal = toDouble(target['target_nominal']);
    final saved = targetDeposits[id] ?? 0;
    final progress = targetNominal <= 0
        ? 0.0
        : (saved / targetNominal).clamp(0.0, 1.0).toDouble();
    final percent = (progress * 100).round();
    final visual = _resolveVisualStyle(name: name, jenis: jenis, index: index);

    return Material(
      color: SimkasTokens.surfaceLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: SimkasTokens.outlineVariant),
      ),
      child: InkWell(
        onTap: () => _openTargetDetailSheet(context, target, visual),
        borderRadius: BorderRadius.circular(20),
        hoverColor: SimkasTokens.surfaceLow,
        splashColor: SimkasTokens.surfaceLow,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: visual.iconBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            visual.icon,
                            size: 20,
                            color: visual.iconColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 22 / 16,
                                  fontWeight: FontWeight.w600,
                                  color: SimkasTokens.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatDeadline(target['tenggat']),
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 16 / 12,
                                  color: SimkasTokens.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: visual.badgeBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$percent%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.25,
                        color: visual.badgeText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: SimkasTokens.surfaceContainer,
                  color: visual.barColor,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatMoney(saved),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.25,
                          color: SimkasTokens.onSurface,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        'dari ${formatMoney(targetNominal)}',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
                          color: SimkasTokens.onSurfaceVariant,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  _TargetVisualStyle _resolveVisualStyle({
    required String name,
    required String jenis,
    required int index,
  }) {
    final lowerName = name.toLowerCase();
    IconData icon = Icons.savings_outlined;
    if (jenis == 'dana darurat' || lowerName.contains('darurat')) {
      icon = Icons.shield_outlined;
    } else if (lowerName.contains('laptop') || lowerName.contains('komputer')) {
      icon = Icons.laptop_mac;
    } else if (lowerName.contains('liburan') || lowerName.contains('travel')) {
      icon = Icons.flight_takeoff;
    } else if (lowerName.contains('motor') || lowerName.contains('mobil')) {
      icon = Icons.directions_car_outlined;
    } else if (lowerName.contains('rumah') || lowerName.contains('kos')) {
      icon = Icons.home_outlined;
    } else if (lowerName.contains('kuliah') || lowerName.contains('pendidikan')) {
      icon = Icons.school_outlined;
    }

    if (jenis == 'dana darurat') {
      return _TargetVisualStyle(
        icon: icon,
        iconBg: SimkasTokens.secondaryContainer,
        iconColor: SimkasTokens.secondary,
        badgeBg: SimkasTokens.secondaryContainer,
        badgeText: SimkasTokens.onSecondaryContainer,
        barColor: SimkasTokens.warmGold,
      );
    }

    if (index.isOdd) {
      return _TargetVisualStyle(
        icon: icon,
        iconBg: SimkasTokens.sageMist,
        iconColor: SimkasTokens.onSurface,
        badgeBg: SimkasTokens.sageMist,
        badgeText: SimkasTokens.onSurface,
        barColor: SimkasTokens.sageGreen,
      );
    }

    return _TargetVisualStyle(
      icon: icon,
      iconBg: SimkasTokens.primaryContainer,
      iconColor: SimkasTokens.onPrimaryContainer,
      badgeBg: SimkasTokens.primaryContainer,
      badgeText: SimkasTokens.onPrimaryContainer,
      barColor: SimkasTokens.primary,
    );
  }

  Future<void> _openTargetFormSheet(
    BuildContext parentContext, {
    Map<String, dynamic>? existing,
  }) async {
    final isEdit = existing != null;
    final nameController = TextEditingController(
      text: existing?['nama']?.toString() ?? '',
    );
    final amountController = TextEditingController(
      text: existing != null
          ? toDouble(existing['target_nominal']).round().toString()
          : '',
    );
    String selectedJenis =
        (existing?['jenis'] ?? 'umum').toString().toLowerCase();
    if (selectedJenis != 'dana darurat') selectedJenis = 'umum';
    DateTime? selectedDeadline = existing?['tenggat'] != null
        ? DateTime.tryParse(existing!['tenggat'].toString())
        : null;
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: SimkasTokens.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: SimkasTokens.outlineVariant,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isEdit ? 'Ubah Target Tabungan' : 'Buat Target Baru',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: SimkasTokens.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _sheetInputDecoration(
                          label: 'Nama target',
                          hint: 'Contoh: Dana Darurat, Laptop Baru',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama target wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Jenis target',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: SimkasTokens.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Umum'),
                            selected: selectedJenis == 'umum',
                            selectedColor: SimkasTokens.sageMist,
                            backgroundColor: SimkasTokens.surfaceLowest,
                            side: BorderSide(
                              color: selectedJenis == 'umum'
                                  ? SimkasTokens.sageGreen
                                  : SimkasTokens.outlineVariant,
                            ),
                            onSelected: (_) =>
                                setSheetState(() => selectedJenis = 'umum'),
                          ),
                          ChoiceChip(
                            label: const Text('Dana Darurat'),
                            selected: selectedJenis == 'dana darurat',
                            selectedColor: SimkasTokens.secondaryContainer,
                            backgroundColor: SimkasTokens.surfaceLowest,
                            side: BorderSide(
                              color: selectedJenis == 'dana darurat'
                                  ? SimkasTokens.warmGold
                                  : SimkasTokens.outlineVariant,
                            ),
                            onSelected: (_) => setSheetState(
                              () => selectedJenis = 'dana darurat',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: _sheetInputDecoration(
                          label: 'Target nominal (Rp)',
                          hint: 'Contoh: 15000000',
                        ),
                        validator: (value) {
                          final cleaned = (value ?? '').replaceAll(
                            RegExp(r'[^0-9]'),
                            '',
                          );
                          final parsed = double.tryParse(cleaned) ?? 0;
                          if (parsed <= 0) {
                            return 'Nominal target harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final now = DateTime.now();
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: selectedDeadline ??
                                      DateTime(now.year, now.month + 3, now.day),
                                  firstDate: DateTime(now.year - 1),
                                  lastDate: DateTime(now.year + 20),
                                );
                                if (picked != null) {
                                  setSheetState(() => selectedDeadline = picked);
                                }
                              },
                              icon: const Icon(Icons.calendar_today_outlined, size: 16),
                              label: Text(
                                selectedDeadline == null
                                    ? 'Pilih tenggat (opsional)'
                                    : 'Tenggat: ${_formatFullDate(selectedDeadline.toString())}',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: SimkasTokens.onSurface,
                                backgroundColor: SimkasTokens.surfaceLowest,
                                side: const BorderSide(
                                  color: SimkasTokens.outlineVariant,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          if (selectedDeadline != null) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Hapus tenggat',
                              onPressed: () =>
                                  setSheetState(() => selectedDeadline = null),
                              icon: const Icon(Icons.close, size: 20),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setSheetState(() => isSaving = true);
                                  final messenger =
                                      ScaffoldMessenger.of(parentContext);
                                  try {
                                    final nominal = double.parse(
                                      amountController.text.replaceAll(
                                        RegExp(r'[^0-9]'),
                                        '',
                                      ),
                                    );
                                    final payload = <String, dynamic>{
                                      'nama': nameController.text.trim(),
                                      'jenis': selectedJenis,
                                      'target_nominal': nominal,
                                      'tenggat': selectedDeadline
                                          ?.toIso8601String()
                                          .split('T')
                                          .first,
                                    };
                                    if (isEdit) {
                                      await supabase
                                          .from('target_tabungan')
                                          .update(payload)
                                          .eq('id', existing['id']);
                                    } else {
                                      await supabase
                                          .from('target_tabungan')
                                          .insert(payload);
                                    }
                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                    await onRefresh();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isEdit
                                              ? 'Target tabungan diperbarui.'
                                              : 'Target tabungan berhasil dibuat.',
                                        ),
                                        backgroundColor: SimkasTokens.primary,
                                      ),
                                    );
                                  } catch (e) {
                                    setSheetState(() => isSaving = false);
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text('Gagal menyimpan target: $e'),
                                        backgroundColor: SimkasTokens.error,
                                      ),
                                    );
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: SimkasTokens.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            isSaving
                                ? 'Menyimpan...'
                                : isEdit
                                    ? 'Simpan Perubahan'
                                    : 'Simpan Target',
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
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openTargetDetailSheet(
    BuildContext parentContext,
    Map<String, dynamic> target,
    _TargetVisualStyle visual,
  ) async {
    final targetId = target['id'].toString();
    final name = (target['nama'] ?? 'Target Tabungan').toString();
    final targetNominal = toDouble(target['target_nominal']);
    final saved = targetDeposits[targetId] ?? 0;
    final remaining = (targetNominal - saved).clamp(0, double.infinity);
    final progress = targetNominal <= 0
        ? 0.0
        : (saved / targetNominal).clamp(0.0, 1.0).toDouble();
    final percent = (progress * 100).round();

    final targetDepositRows = deposits
        .where((row) => row['id_target']?.toString() == targetId)
        .toList()
      ..sort((a, b) {
        final dateA = DateTime.tryParse(a['tanggal']?.toString() ?? '') ??
            DateTime(2000);
        final dateB = DateTime.tryParse(b['tanggal']?.toString() ?? '') ??
            DateTime(2000);
        return dateB.compareTo(dateA);
      });

    await showModalBottomSheet<void>(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: SimkasTokens.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: SimkasTokens.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: visual.iconBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(visual.icon, color: visual.iconColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: SimkasTokens.onSurface,
                              ),
                            ),
                            Text(
                              _formatDeadline(target['tenggat']),
                              style: const TextStyle(
                                fontSize: 12,
                                color: SimkasTokens.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: visual.badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$percent%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: visual.badgeText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: SimkasTokens.surfaceLowest,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: SimkasTokens.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  formatMoney(saved),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: SimkasTokens.onSurface,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'dari ${formatMoney(targetNominal)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: SimkasTokens.onSurfaceVariant,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: SimkasTokens.surfaceContainer,
                            color: visual.barColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          remaining <= 0
                              ? 'Target tabungan sudah tercapai!'
                              : 'Kurang ${formatMoney(remaining)} lagi untuk mencapai target.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: SimkasTokens.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _openDepositSheet(parentContext, target);
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Setor Tabungan'),
                          style: FilledButton.styleFrom(
                            backgroundColor: SimkasTokens.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _openTargetFormSheet(parentContext, existing: target);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SimkasTokens.onSurface,
                          backgroundColor: SimkasTokens.surfaceLowest,
                          side: const BorderSide(
                            color: SimkasTokens.outlineVariant,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Icon(Icons.edit_outlined, size: 18),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () async {
                          final confirmed = await _confirmDeleteTarget(
                            sheetContext,
                            name,
                          );
                          if (confirmed != true) return;
                          try {
                            await supabase
                                .from('setoran_target')
                                .delete()
                                .eq('id_target', target['id']);
                            await supabase
                                .from('target_tabungan')
                                .delete()
                                .eq('id', target['id']);
                            if (sheetContext.mounted) {
                              Navigator.pop(sheetContext);
                            }
                            await onRefresh();
                            if (parentContext.mounted) {
                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                const SnackBar(
                                  content: Text('Target tabungan dihapus.'),
                                  backgroundColor: SimkasTokens.primary,
                                ),
                              );
                            }
                          } catch (e) {
                            if (parentContext.mounted) {
                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal menghapus target: $e'),
                                  backgroundColor: SimkasTokens.error,
                                ),
                              );
                            }
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SimkasTokens.error,
                          backgroundColor: SimkasTokens.surfaceLowest,
                          side: const BorderSide(
                            color: SimkasTokens.outlineVariant,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Icon(Icons.delete_outline, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Riwayat Setoran',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: SimkasTokens.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (targetDepositRows.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: SimkasTokens.surfaceLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: SimkasTokens.outlineVariant),
                      ),
                      child: const Text(
                        'Belum ada setoran untuk target ini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: SimkasTokens.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: SimkasTokens.surfaceLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: SimkasTokens.outlineVariant),
                      ),
                      child: Column(
                        children: targetDepositRows.map((row) {
                          final walletId = row['id_dompet']?.toString();
                          final wallet = wallets
                              .cast<Map<String, dynamic>?>()
                              .firstWhere(
                                (w) => w?['id']?.toString() == walletId,
                                orElse: () => null,
                              );
                          final walletName =
                              wallet?['nama']?.toString() ?? 'Dompet';
                          final note = row['catatan']?.toString().trim() ?? '';

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        note.isNotEmpty ? note : 'Setoran tabungan',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: SimkasTokens.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$walletName • ${_formatFullDate(row['tanggal'])}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: SimkasTokens.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '+${formatMoney(toDouble(row['nominal']))}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: SimkasTokens.success,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openDepositSheet(
    BuildContext parentContext,
    Map<String, dynamic> target,
  ) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? selectedWalletId =
        wallets.isNotEmpty ? wallets.first['id'].toString() : null;
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: SimkasTokens.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: SimkasTokens.outlineVariant,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Setor ke ${target['nama'] ?? 'Target'}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: SimkasTokens.onSurface,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: _sheetInputDecoration(
                          label: 'Nominal setoran (Rp)',
                          hint: 'Contoh: 500000',
                        ),
                        validator: (value) {
                          final cleaned = (value ?? '').replaceAll(
                            RegExp(r'[^0-9]'),
                            '',
                          );
                          final parsed = double.tryParse(cleaned) ?? 0;
                          if (parsed <= 0) {
                            return 'Nominal setoran harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [100000, 250000, 500000, 1000000].map((preset) {
                          return ActionChip(
                            label: Text(formatMoney(preset)),
                            backgroundColor: SimkasTokens.surfaceLowest,
                            side: const BorderSide(
                              color: SimkasTokens.outlineVariant,
                            ),
                            onPressed: () {
                              amountController.text = preset.toString();
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      if (wallets.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          initialValue: selectedWalletId,
                          decoration: _sheetInputDecoration(
                            label: 'Sumber dompet',
                            hint: 'Pilih dompet',
                          ),
                          items: wallets.map((wallet) {
                            final id = wallet['id'].toString();
                            return DropdownMenuItem(
                              value: id,
                              child: Text((wallet['nama'] ?? 'Dompet').toString()),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setSheetState(() => selectedWalletId = value);
                          },
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: noteController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _sheetInputDecoration(
                          label: 'Catatan (opsional)',
                          hint: 'Contoh: Sisihan gaji bulan ini',
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setSheetState(() => isSaving = true);
                                  try {
                                    final nominal = double.parse(
                                      amountController.text.replaceAll(
                                        RegExp(r'[^0-9]'),
                                        '',
                                      ),
                                    );
                                    final note = noteController.text.trim();
                                    await supabase.from('setoran_target').insert({
                                      'id_target': target['id'],
                                      'id_dompet': ?selectedWalletId,
                                      'nominal': nominal,
                                      'tanggal': DateTime.now()
                                          .toIso8601String()
                                          .split('T')
                                          .first,
                                      if (note.isNotEmpty) 'catatan': note,
                                    });
                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                    await onRefresh();
                                    if (parentContext.mounted) {
                                      ScaffoldMessenger.of(parentContext)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Setoran tabungan berhasil dicatat.',
                                          ),
                                          backgroundColor: SimkasTokens.primary,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    setSheetState(() => isSaving = false);
                                    if (parentContext.mounted) {
                                      ScaffoldMessenger.of(parentContext)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Gagal mencatat setoran: $e'),
                                          backgroundColor: SimkasTokens.error,
                                        ),
                                      );
                                    }
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: SimkasTokens.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            isSaving ? 'Menyimpan...' : 'Simpan Setoran',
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
              ),
            );
          },
        );
      },
    );
  }

  Future<bool?> _confirmDeleteTarget(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: SimkasTokens.surfaceLowest,
          title: const Text('Hapus Target Tabungan?'),
          content: Text(
            'Target "$name" beserta riwayat setorannya akan dihapus.',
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
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  InputDecoration _sheetInputDecoration({
    required String label,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: SimkasTokens.surfaceLowest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: SimkasTokens.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: SimkasTokens.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: SimkasTokens.primary, width: 1.5),
      ),
    );
  }
}

class _TargetVisualStyle {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color badgeBg;
  final Color badgeText;
  final Color barColor;

  const _TargetVisualStyle({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badgeBg,
    required this.badgeText,
    required this.barColor,
  });
}
