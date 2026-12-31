import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../theme/pixhub_theme.dart';

/// Floating glassmorphic sliding-pill bottom navigation bar matching Stitch v3 (`#nav-sliding-pill`).
class GlassSlidingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GlassSlidingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    (label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home),
    (label: 'Events', icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month),
    (label: 'Gallery', icon: Icons.photo_library_outlined, activeIcon: Icons.photo_library),
    (label: 'Directory', icon: Icons.group_outlined, activeIcon: Icons.group),
    (label: 'Profile', icon: Icons.person_outline, activeIcon: Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset + 6 : 16),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 408),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
                  blurRadius: 30,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: (isDark ? cs.surfaceContainerHigh : cs.surfaceContainerLowest)
                        .withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: isDark ? 0.30 : 0.25),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final tabWidth = constraints.maxWidth / _items.length;
                      return SizedBox(
                        height: 50,
                        child: Stack(
                          children: [
                            // Smooth sliding monochrome pill indicator
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                              left: currentIndex * tabWidth,
                              top: 0,
                              bottom: 0,
                              width: tabWidth,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: cs.primary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                            Row(
                              children: List.generate(_items.length, (i) {
                                final item = _items[i];
                                final selected = i == currentIndex;
                                final fg = selected ? cs.onPrimary : cs.onSurfaceVariant;
                                return Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: () => onTap(i),
                                    child: SizedBox(
                                      height: 50,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            selected ? item.activeIcon : item.icon,
                                            size: 20,
                                            color: fg,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: PiXType.labelSm(fg).copyWith(
                                              fontSize: 11,
                                              height: 1.0,
                                              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
