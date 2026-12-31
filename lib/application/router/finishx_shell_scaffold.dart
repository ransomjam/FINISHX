import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_typography.dart';
import '../../domain/models/session.dart';
import '../providers/app_providers.dart';

/// Custom floating glass bottom navigation shell matching the Stitch screens:
/// 1. Home
/// 2. Journey
///    [+] Center Quick-Action Button
/// 3. Group
/// 4. Archive
class FinishXShellScaffold extends ConsumerWidget {
  const FinishXShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(journeyWorkspaceProvider);
    final activeSession = workspace.activeInProgressSession;
    final journeyName = workspace.openJourney?.name ?? 'Focus Session';

    return Scaffold(
      backgroundColor: const Color(0xFF061C19),
      extendBody: true,
      body: Column(
        children: [
          if (activeSession != null)
            _MinimizedFocusTopBar(
              session: activeSession,
              journeyName: journeyName,
              onTap: () => context.push('/focus'),
            ),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: FinishXFloatingBottomDock(
        currentIndex: navigationShell.currentIndex,
        onSelectTab: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}

class _MinimizedFocusTopBar extends StatefulWidget {
  const _MinimizedFocusTopBar({
    required this.session,
    required this.journeyName,
    required this.onTap,
  });

  final Session session;
  final String journeyName;
  final VoidCallback onTap;

  @override
  State<_MinimizedFocusTopBar> createState() => _MinimizedFocusTopBarState();
}

class _MinimizedFocusTopBarState extends State<_MinimizedFocusTopBar> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startedAt = widget.session.startedAt ?? DateTime.now();
    final totalSecs = widget.session.durationMinutes.clamp(5, 240) * 60;
    final elapsedSecs = DateTime.now().difference(startedAt).inSeconds;
    final remSecs = (totalSecs - elapsedSecs).clamp(0, totalSecs);
    final mins = (remSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (remSecs % 60).toString().padLeft(2, '0');
    final timeLabel = remSecs > 0 ? '$mins:$secs left' : 'Complete';

    return Material(
      color: const Color(0xFF0D2E27),
      child: SafeArea(
        bottom: false,
        child: InkWell(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.35),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: FinishXColors.kineticMint,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Focusing · ${widget.journeyName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  timeLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: FinishXColors.kineticMint,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: FinishXColors.kineticMint,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    'Open',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF061C19),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FinishXFloatingBottomDock extends StatelessWidget {
  const FinishXFloatingBottomDock({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;

  static const _destinations = [
    _NavItem(
      label: 'Home',
      inactiveIcon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavItem(
      label: 'Journey',
      inactiveIcon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
    ),
    _NavItem(
      label: 'Group',
      inactiveIcon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
    ),
    _NavItem(
      label: 'Archive',
      inactiveIcon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2_rounded,
    ),
  ];

  void _showQuickActionsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: const Color(0xFF0D2622),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'FinishX Quick Actions',
                  style: TextStyle(
                    fontFamily: FinishXTypography.headingFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                _QuickActionTile(
                  icon: Icons.school_rounded,
                  title: 'Explore FinishX Courses',
                  subtitle:
                      'Browse 150 curated courses with weekly milestones & prompts',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    context.push('/courses');
                  },
                ),
                const SizedBox(height: 10),
                _QuickActionTile(
                  icon: Icons.flag_rounded,
                  title: 'Create or Queue a Journey',
                  subtitle: 'Plan a focused commitment schedule',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    context.push('/wizard');
                  },
                ),
                const SizedBox(height: 10),
                _QuickActionTile(
                  icon: Icons.edit_note_rounded,
                  title: 'Log a Journey Update',
                  subtitle: 'Record progress and share a milestone with peers',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    context.push('/journey-update');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SizedBox(
              height: 76,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  // Frosted Glass Pill Bar
                  Container(
                    height: 62,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF183B36).withValues(alpha: 0.92),
                          const Color(0xFF0A201C).withValues(alpha: 0.96),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: FinishXColors.kineticMint.withValues(
                          alpha: 0.22,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _DockTabButton(
                            item: _destinations[0],
                            isSelected: currentIndex == 0,
                            onTap: () => onSelectTab(0),
                          ),
                        ),
                        Expanded(
                          child: _DockTabButton(
                            item: _destinations[1],
                            isSelected: currentIndex == 1,
                            onTap: () => onSelectTab(1),
                          ),
                        ),
                        const SizedBox(width: 60),
                        Expanded(
                          child: _DockTabButton(
                            item: _destinations[2],
                            isSelected: currentIndex == 2,
                            onTap: () => onSelectTab(2),
                          ),
                        ),
                        Expanded(
                          child: _DockTabButton(
                            item: _destinations[3],
                            isSelected: currentIndex == 3,
                            onTap: () => onSelectTab(3),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Center Prominent Plus (+) Button matching Stitch screenshot
                  Positioned(
                    top: 0,
                    child: Tooltip(
                      message: 'Quick actions',
                      child: GestureDetector(
                        onTap: () => _showQuickActionsSheet(context),
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                              colors: [Color(0xFFFF8A00), Color(0xFFFBBF24)],
                            ),
                            border: Border.all(
                              color: const Color(0xFF061C19),
                              width: 3.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFFF8A00,
                                ).withValues(alpha: 0.38),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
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

class _DockTabButton extends StatelessWidget {
  const _DockTabButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      label: item.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? item.activeIcon : item.inactiveIcon,
                size: 21,
                color: isSelected
                    ? FinishXColors.kineticMint
                    : const Color(0xFFA8C1B8),
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: FinishXTypography.headingFont,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? FinishXColors.kineticMint
                      : const Color(0xFFA8C1B8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF153B35).withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FinishXColors.kineticMint.withValues(alpha: 0.20),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 21, color: FinishXColors.kineticMint),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFFA8C1B8),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: FinishXColors.kineticMint,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.inactiveIcon,
    required this.activeIcon,
  });

  final String label;
  final IconData inactiveIcon;
  final IconData activeIcon;
}
