import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers/app_providers.dart';
import '../../application/providers/courses_provider.dart';
import '../../application/router/finishx_shell_scaffold.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/theme/finishx_typography.dart';
import '../../core/widgets/finishx_card.dart';
import '../../domain/models/finishx_course.dart';
import 'widgets/course_grid_card.dart';

class CoursesDiscoveryScreen extends ConsumerStatefulWidget {
  const CoursesDiscoveryScreen({super.key});

  @override
  ConsumerState<CoursesDiscoveryScreen> createState() =>
      _CoursesDiscoveryScreenState();
}

class _CoursesDiscoveryScreenState
    extends ConsumerState<CoursesDiscoveryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(coursesControllerProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCategoryPicker(BuildContext context, CoursesState state) {
    final notifier = ref.read(coursesControllerProvider.notifier);
    final counts = <String, int>{};
    for (final c in state.allCourses) {
      counts[c.category] = (counts[c.category] ?? 0) + 1;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0D2622),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final options = [
          FinishXCourseCategories.all,
          ...FinishXCourseCategories.values,
        ];
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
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
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    'Browse by Category',
                    style: TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final cat = options[index];
                      final isSelected = state.selectedCategory == cat;
                      final count = cat == FinishXCourseCategories.all
                          ? state.allCourses.length
                          : (counts[cat] ?? 0);
                      return ListTile(
                        dense: true,
                        onTap: () {
                          notifier.setSelectedCategory(cat);
                          Navigator.of(ctx).pop();
                        },
                        leading: Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.layers_outlined,
                          size: 19,
                          color: isSelected
                              ? FinishXColors.kineticMint
                              : const Color(0xFFA8C1B8),
                        ),
                        title: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? FinishXColors.kineticMint
                                : Colors.white,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFA8C1B8),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAdvancedFilterSheet(BuildContext context, CoursesState state) {
    var selectedCost = state.costTierFilter;
    var selectedLevel = state.levelFilter;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0D2622),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Courses',
                          style: TextStyle(
                            fontFamily: FinishXTypography.headingFont,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              selectedCost = null;
                              selectedLevel = null;
                            });
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(color: FinishXColors.kineticMint),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'COST TIER',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFA8C1B8),
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tier in [
                          null,
                          'Fully Free',
                          'Free Audit',
                          'Paid w/ Financial Aid',
                        ])
                          _FilterOptionChip(
                            label: tier ?? 'All Tiers',
                            selected: selectedCost == tier,
                            onTap: () =>
                                setSheetState(() => selectedCost = tier),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'SKILL LEVEL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFA8C1B8),
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final lvl in [null, 'Beginner', 'Intermediate'])
                          _FilterOptionChip(
                            label: lvl ?? 'All Levels',
                            selected: selectedLevel == lvl,
                            onTap: () =>
                                setSheetState(() => selectedLevel = lvl),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FinishXColors.kineticMint,
                          foregroundColor: const Color(0xFF061C19),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          ref
                              .read(coursesControllerProvider.notifier)
                              .setAdvancedFilters(
                                costTier: selectedCost,
                                level: selectedLevel,
                              );
                          Navigator.of(ctx).pop();
                        },
                        child: const Text(
                          'Apply Filters',
                          style: TextStyle(
                            fontFamily: FinishXTypography.headingFont,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final coursesState = ref.watch(coursesControllerProvider);
    final notifier = ref.read(coursesControllerProvider.notifier);
    final notifications = ref.watch(notificationsControllerProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    final filtered = coursesState.filteredCourses;
    final followed = coursesState.followedCourses;
    final hasActiveAdvancedFilter =
        coursesState.costTierFilter != null || coursesState.levelFilter != null;

    return Scaffold(
      backgroundColor: const Color(0xFF061C19),
      extendBody: true,
      bottomNavigationBar: FinishXFloatingBottomDock(
        currentIndex: -1,
        onSelectTab: (index) {
          switch (index) {
            case 0:
              context.go('/home');
            case 1:
              context.go('/journey');
            case 2:
              context.go('/group');
            case 3:
              context.go('/archive');
          }
        },
      ),
      body: FinishXAmbientBackground(
        child: SafeArea(
          bottom: false,
          child: ResponsiveContainer(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      // Top Header Icons (< Back & Bell) matching Stitch Courses Discovery Screen
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _GlassCircleIconButton(
                            icon: Icons.chevron_left_rounded,
                            tooltip: 'Go back',
                            onTap: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/home');
                              }
                            },
                          ),
                          _GlassCircleIconButton(
                            icon: Icons.notifications_none_rounded,
                            tooltip: 'Notifications',
                            showDot: unreadCount > 0,
                            onTap: () => context.push('/notifications'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Title & Subtitle
                      const Text(
                        'Courses',
                        style: TextStyle(
                          fontFamily: FinishXTypography.headingFont,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Learn in-demand skills and grow your career.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFA8C1B8),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Search Bar & Filter Settings Button matching Stitch screenshot
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(13),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: notifier.setSearchQuery,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF061C19),
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Search for courses, skills or topics...',
                                  hintStyle: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF6E857E),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    size: 18,
                                    color: Color(0xFF6E857E),
                                  ),
                                  suffixIcon:
                                      coursesState.searchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            size: 17,
                                            color: Color(0xFF6E857E),
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            notifier.setSearchQuery('');
                                          },
                                        )
                                      : null,
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            borderRadius: BorderRadius.circular(13),
                            onTap: () =>
                                _showAdvancedFilterSheet(context, coursesState),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF153B35,
                                ).withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: hasActiveAdvancedFilter
                                      ? FinishXColors.kineticMint
                                      : FinishXColors.kineticMint.withValues(
                                          alpha: 0.22,
                                        ),
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Icon(
                                    Icons.tune_rounded,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  if (hasActiveAdvancedFilter)
                                    Positioned(
                                      top: 9,
                                      right: 9,
                                      child: Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: FinishXColors.kineticMint,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Category Dropdown Pill & Filter Chips Row
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            // Category Dropdown Pill
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () =>
                                  _showCategoryPicker(context, coursesState),
                              child: Container(
                                height: 34,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF153B35,
                                  ).withValues(alpha: 0.68),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color:
                                        coursesState.selectedCategory !=
                                            FinishXCourseCategories.all
                                        ? FinishXColors.kineticMint
                                        : FinishXColors.kineticMint.withValues(
                                            alpha: 0.22,
                                          ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.layers_outlined,
                                      size: 15,
                                      color: FinishXColors.kineticMint,
                                    ),
                                    const SizedBox(width: 6),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 135,
                                      ),
                                      child: Text(
                                        coursesState.selectedCategory,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: Color(0xFFA8C1B8),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 20,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                            for (final chip in [
                              CourseDiscoveryChip.featured,
                              CourseDiscoveryChip.popular,
                              CourseDiscoveryChip.recent,
                              if (followed.isNotEmpty)
                                CourseDiscoveryChip.myCourses,
                              CourseDiscoveryChip.all,
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: _DiscoveryFilterChip(
                                  chip: chip,
                                  badgeCount:
                                      chip == CourseDiscoveryChip.myCourses
                                      ? followed.length
                                      : null,
                                  selected: coursesState.activeChip == chip,
                                  onTap: () => notifier.setActiveChip(chip),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Active Tracked Courses strip if user is following any
                      if (followed.isNotEmpty &&
                          coursesState.activeChip !=
                              CourseDiscoveryChip.myCourses &&
                          coursesState.searchQuery.isEmpty) ...[
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'My Tracked Courses (${followed.length})',
                              style: const TextStyle(
                                fontFamily: FinishXTypography.headingFont,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => notifier.setActiveChip(
                                CourseDiscoveryChip.myCourses,
                              ),
                              child: const Text(
                                'View All →',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 82,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: followed.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, idx) {
                              final c = followed[idx];
                              final prog = coursesState.progressFor(c.id);
                              final done = prog?.completedWeeks.length ?? 0;
                              final pct =
                                  prog?.progressPercentageForTotal(
                                    c.totalWeeks,
                                  ) ??
                                  0;
                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => context.push('/courses/${c.id}'),
                                child: Container(
                                  width: 245,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF183B36,
                                    ).withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: FinishXColors.kineticMint
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        c.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily:
                                              FinishXTypography.headingFont,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '$done/${c.totalWeeks} weeks · ${c.shortProvider}',
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              color: Color(0xFFA8C1B8),
                                            ),
                                          ),
                                          Text(
                                            '$pct%',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: FinishXColors.kineticMint,
                                            ),
                                          ),
                                        ],
                                      ),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(99),
                                        child: LinearProgressIndicator(
                                          value:
                                              prog?.progressRatioForTotal(
                                                c.totalWeeks,
                                              ) ??
                                              0,
                                          minHeight: 5,
                                          backgroundColor: const Color(
                                            0xFF061C19,
                                          ),
                                          valueColor:
                                              const AlwaysStoppedAnimation<
                                                Color
                                              >(FinishXColors.kineticMint),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),
                      // Section Header: Explore Courses + See All Courses →
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            coursesState.selectedCategory ==
                                    FinishXCourseCategories.all
                                ? 'Explore Courses (${filtered.length})'
                                : '${coursesState.selectedCategory.split(',').first} (${filtered.length})',
                            style: const TextStyle(
                              fontFamily: FinishXTypography.headingFont,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          if (coursesState.activeChip !=
                                  CourseDiscoveryChip.all ||
                              coursesState.selectedCategory !=
                                  FinishXCourseCategories.all)
                            GestureDetector(
                              onTap: notifier.resetFilters,
                              child: const Text(
                                'See All Courses →',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),

                if (filtered.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      child: FinishXCard(
                        padding: const EdgeInsets.all(FinishXSpacing.lg),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.school_outlined,
                              size: 36,
                              color: FinishXColors.kineticMint,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'No courses match your filters',
                              style: TextStyle(
                                fontFamily: FinishXTypography.headingFont,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Reset filters to browse all 150 curated courses across 9 domains.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFFA8C1B8),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextButton(
                              onPressed: notifier.resetFilters,
                              child: const Text(
                                'Show All 150 Courses',
                                style: TextStyle(
                                  color: FinishXColors.kineticMint,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.crossAxisExtent >= 620 ? 3 : 2;
                      return SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisExtent: 214,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final course = filtered[index];
                          return FinishXCourseGridCard(
                            course: course,
                            discoveryVariant: true,
                            progress: coursesState.progressFor(course.id),
                            onTap: () => context.push('/courses/${course.id}'),
                          );
                        }, childCount: filtered.length),
                      );
                    },
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassCircleIconButton extends StatelessWidget {
  const _GlassCircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF153B35).withValues(alpha: 0.65),
            shape: BoxShape.circle,
            border: Border.all(
              color: FinishXColors.kineticMint.withValues(alpha: 0.22),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 21, color: Colors.white),
              if (showDot)
                Positioned(
                  top: 9,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF153B35),
                        width: 1.5,
                      ),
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

class _DiscoveryFilterChip extends StatelessWidget {
  const _DiscoveryFilterChip({
    required this.chip,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  final CourseDiscoveryChip chip;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: selected
              ? FinishXColors.kineticMint
              : const Color(0xFF153B35).withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? FinishXColors.kineticMint
                : FinishXColors.kineticMint.withValues(alpha: 0.22),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(chip.symbol, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 5),
            Text(
              badgeCount != null ? '${chip.label} ($badgeCount)' : chip.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? const Color(0xFF061C19) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterOptionChip extends StatelessWidget {
  const _FilterOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? FinishXColors.kineticMint
              : const Color(0xFF153B35).withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? FinishXColors.kineticMint
                : FinishXColors.kineticMint.withValues(alpha: 0.22),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFF061C19) : Colors.white,
          ),
        ),
      ),
    );
  }
}
