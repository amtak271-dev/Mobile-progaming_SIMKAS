import 'package:flutter/material.dart';

/// App-wide light/dark theme controller toggled from Pengaturan.
class SimkasThemeController {
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier<ThemeMode>(
    ThemeMode.light,
  );

  static void setLight(bool isLight) {
    themeMode.value = isLight ? ThemeMode.light : ThemeMode.dark;
  }
}

/// Static light-mode SIMKAS tokens aligned with Stitch DESIGN.md.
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
  static const Color outline = Color(0xFF757871);
  static const Color outlineVariant = Color(0xFFC5C7BF);
  static const Color success = Color(0xFF374D2E);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF410002);
}

/// Theme-aware palette resolving light and dark surfaces cleanly.
class SimkasPalette {
  final bool isDark;
  final Color surface;
  final Color surfaceLowest;
  final Color surfaceLow;
  final Color surfaceContainer;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outlineVariant;
  final Color sageGreen;
  final Color sageMist;
  final Color warmGold;
  final Color primary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color success;
  final Color error;
  final Color errorContainer;
  final Color onErrorContainer;

  const SimkasPalette({
    required this.isDark,
    required this.surface,
    required this.surfaceLowest,
    required this.surfaceLow,
    required this.surfaceContainer,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outlineVariant,
    required this.sageGreen,
    required this.sageMist,
    required this.warmGold,
    required this.primary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.success,
    required this.error,
    required this.errorContainer,
    required this.onErrorContainer,
  });

  static const SimkasPalette light = SimkasPalette(
    isDark: false,
    surface: SimkasTokens.warmCream,
    surfaceLowest: SimkasTokens.surfaceLowest,
    surfaceLow: SimkasTokens.surfaceLow,
    surfaceContainer: SimkasTokens.surfaceContainer,
    onSurface: SimkasTokens.onSurface,
    onSurfaceVariant: SimkasTokens.onSurfaceVariant,
    outlineVariant: SimkasTokens.outlineVariant,
    sageGreen: SimkasTokens.sageGreen,
    sageMist: SimkasTokens.sageMist,
    warmGold: SimkasTokens.warmGold,
    primary: SimkasTokens.primary,
    primaryContainer: SimkasTokens.primaryContainer,
    onPrimaryContainer: SimkasTokens.onPrimaryContainer,
    secondary: SimkasTokens.secondary,
    secondaryContainer: SimkasTokens.secondaryContainer,
    onSecondaryContainer: SimkasTokens.onSecondaryContainer,
    success: SimkasTokens.success,
    error: SimkasTokens.error,
    errorContainer: SimkasTokens.errorContainer,
    onErrorContainer: SimkasTokens.onErrorContainer,
  );

  static const SimkasPalette dark = SimkasPalette(
    isDark: true,
    surface: Color(0xFF141712),
    surfaceLowest: Color(0xFF1E221B),
    surfaceLow: Color(0xFF272C23),
    surfaceContainer: Color(0xFF33392E),
    onSurface: Color(0xFFF2EFE8),
    onSurfaceVariant: Color(0xFFB8BDB1),
    outlineVariant: Color(0xFF3B4136),
    sageGreen: Color(0xFF7B946E),
    sageMist: Color(0xFF34422E),
    warmGold: SimkasTokens.warmGold,
    primary: SimkasTokens.primary,
    primaryContainer: Color(0xFF2E4327),
    onPrimaryContainer: Color(0xFFD0EAC0),
    secondary: Color(0xFFD9BC82),
    secondaryContainer: Color(0xFF42341A),
    onSecondaryContainer: Color(0xFFFFEFD5),
    success: Color(0xFF9AC487),
    error: Color(0xFFFFB4AB),
    errorContainer: Color(0xFF5A1A1A),
    onErrorContainer: Color(0xFFFFDAD6),
  );

  static SimkasPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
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

/// Shared Stitch top app header for destination screens.
class SimkasAppHeader extends StatelessWidget {
  final String subtitle;
  final Future<void> Function() onLogout;

  const SimkasAppHeader({
    super.key,
    required this.subtitle,
    required this.onLogout,
  });

  static const List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = SimkasPalette.of(context);
    final now = DateTime.now();
    final periodLabel = '${_shortMonths[now.month - 1]} ${now.year}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              const SimkasHeaderMark(),
              const SizedBox(width: 8),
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
                        color: palette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 14 / 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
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
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Text(
                periodLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.25,
                  color: palette.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.surfaceLowest,
                shape: BoxShape.circle,
                border: Border.all(color: palette.outlineVariant),
              ),
              child: PopupMenuButton<String>(
                tooltip: 'Menu akun',
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.notifications_none_rounded,
                  size: 20,
                  color: palette.onSurface,
                ),
                onSelected: (value) {
                  if (value == 'logout') onLogout();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 18, color: palette.error),
                        const SizedBox(width: 9),
                        const Text('Keluar akun'),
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
}

/// Shared 5-tab floating bottom navigation capsule from Stitch Pengaturan.html.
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
    final palette = SimkasPalette.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 358),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                color: palette.surfaceLowest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: palette.outlineVariant),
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
                  const SizedBox(width: 4),
                  Expanded(
                    child: _NavTabButton(
                      label: 'Atur',
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings,
                      selected: selectedIndex == 4,
                      onTap: () => onDestinationSelected(4),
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
    final palette = SimkasPalette.of(context);
    final Color backgroundColor;
    final Color foregroundColor;

    if (isPrimaryAction) {
      backgroundColor = palette.primary;
      foregroundColor = Colors.white;
    } else if (selected) {
      backgroundColor = palette.sageMist;
      foregroundColor = palette.onSurface;
    } else {
      backgroundColor = Colors.transparent;
      foregroundColor = palette.onSurfaceVariant;
    }

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        hoverColor: isPrimaryAction ? SimkasTokens.success : palette.surfaceLow,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 20,
                color: foregroundColor,
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
