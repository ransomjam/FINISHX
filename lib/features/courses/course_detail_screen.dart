import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../application/providers/app_providers.dart';
import '../../application/providers/courses_provider.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/theme/finishx_typography.dart';
import '../../core/widgets/course_thumbnail_image.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../domain/models/finishx_course.dart';
import 'widgets/course_grid_card.dart';
import 'widgets/course_weekly_breakdown_section.dart';

class CourseDetailScreen extends ConsumerStatefulWidget {
  const CourseDetailScreen({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends ConsumerState<CourseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(coursesControllerProvider.notifier)
          .recordCourseViewed(widget.courseId);
    });
  }

  Future<void> _openExternalCourseLink(FinishXCourse course) async {
    final uri = Uri.tryParse(course.courseUrl);
    if (uri == null) return;
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Course link: ${course.courseUrl}')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Course link: ${course.courseUrl}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(courseRepositoryProvider);
    final course = repo.getCourseById(widget.courseId);
    final coursesState = ref.watch(coursesControllerProvider);
    final notifier = ref.read(coursesControllerProvider.notifier);
    final workspace = ref.watch(journeyWorkspaceProvider);

    if (course == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF061C19),
        appBar: AppBar(title: const Text('Course Not Found')),
        body: Center(
          child: FinishXSecondaryButton(
            label: 'Back to Courses',
            onPressed: () => context.go('/courses'),
          ),
        ),
      );
    }

    final progress = coursesState.progressFor(course.id);
    final isFollowing = progress?.isFollowing == true;
    final completedWeeks = progress?.completedWeeks.length ?? 0;
    final pct = progress?.progressPercentageForTotal(course.totalWeeks) ?? 0;
    final openJourney = workspace.openJourney;
    final isLinkedToOpenJourney = openJourney?.resource.courseId == course.id;

    return Scaffold(
      backgroundColor: const Color(0xFF061C19),
      body: FinishXAmbientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 40),
            child: ResponsiveContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  // Top bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(
                            0xFF153B35,
                          ).withValues(alpha: 0.7),
                        ),
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/courses');
                          }
                        },
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF153B35).withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: FinishXColors.kineticMint.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        child: Text(
                          '${course.id} · ${course.costTier}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: FinishXColors.kineticMint,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Actual Course Thumbnail Hero
                  CourseThumbnailImage(
                    course: course,
                    height: 196,
                    borderRadius: 20,
                    showProviderBadge: true,
                    progressPercentage: isFollowing ? pct : null,
                  ),
                  const SizedBox(height: 16),

                  // Category Pill
                  Text(
                    course.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: FinishXColors.kineticMint,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Course Title
                  Text(
                    course.title,
                    style: const TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Metadata Badges Row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MetaBadge(
                        icon: Icons.school_outlined,
                        label: course.provider,
                      ),
                      _MetaBadge(
                        icon: Icons.schedule_rounded,
                        label: course.duration,
                      ),
                      _MetaBadge(
                        icon: Icons.signal_cellular_alt_rounded,
                        label: course.level,
                      ),
                      if (course.costDetails.isNotEmpty)
                        _MetaBadge(
                          icon: Icons.sell_outlined,
                          label: course.costDetails,
                        ),
                    ],
                  ),

                  if (course.bestFor.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF153B35).withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: FinishXColors.kineticMint.withValues(
                            alpha: 0.18,
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: FinishXColors.kineticMint,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'BEST FOR ON FINISHX',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                    color: FinishXColors.kineticMint,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  course.bestFor,
                                  style: const TextStyle(
                                    fontSize: 12.8,
                                    color: Colors.white,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Action & Progress Tracking Card
                  FinishXCard(
                    padding: const EdgeInsets.all(FinishXSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isFollowing
                                  ? 'Tracking Progress on FinishX'
                                  : 'Track & Finish This Course',
                              style: const TextStyle(
                                fontFamily: FinishXTypography.headingFont,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            if (isFollowing)
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  fontFamily: FinishXTypography.headingFont,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isFollowing
                              ? '$completedWeeks of ${course.totalWeeks} weekly milestones completed.'
                              : 'Follow this course to track all ${course.totalWeeks} weekly milestones and unlock auto group discussion prompts.',
                          style: const TextStyle(
                            fontSize: 12.2,
                            color: Color(0xFFA8C1B8),
                          ),
                        ),
                        if (isFollowing) ...[
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: progress!.progressRatioForTotal(
                                course.totalWeeks,
                              ),
                              minHeight: 7,
                              backgroundColor: const Color(0xFF061C19),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                FinishXColors.kineticMint,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),

                        // Primary External Course Launch CTA + Follow/Journey CTAs
                        FinishXPrimaryButton(
                          label: course.resourceType.name == 'youtube'
                              ? 'Watch Course on YouTube'
                              : 'Open Course on ${course.shortProvider}',
                          icon: Icons.open_in_new_rounded,
                          useMintFill: true,
                          onPressed: () async {
                            if (!isFollowing) {
                              await notifier.setFollowing(
                                course,
                                isFollowing: true,
                              );
                            }
                            await _openExternalCourseLink(course);
                          },
                        ),
                        const SizedBox(height: 10),

                        if (openJourney == null)
                          FinishXSecondaryButton(
                            label: 'Start Active Journey with This Course',
                            icon: Icons.flag_outlined,
                            onPressed: () async {
                              await notifier.setFollowing(
                                course,
                                isFollowing: true,
                              );
                              if (context.mounted) {
                                context.push(
                                  '/wizard?courseId=${Uri.encodeComponent(course.id)}',
                                );
                              }
                            },
                          )
                        else if (isLinkedToOpenJourney)
                          FinishXSecondaryButton(
                            label: 'Linked to Active Journey · View Journey',
                            icon: Icons.check_circle_outline_rounded,
                            onPressed: () => context.go('/journey'),
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: FinishXSecondaryButton(
                                  label: 'Link to Journey',
                                  compact: true,
                                  icon: Icons.link_rounded,
                                  onPressed: () async {
                                    await notifier.linkCourseToActiveJourney(
                                      course,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Linked "${course.title}" to your active journey!',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FinishXSecondaryButton(
                                  label: 'Queue Next',
                                  compact: true,
                                  icon: Icons.layers_outlined,
                                  onPressed: () async {
                                    await notifier.setFollowing(
                                      course,
                                      isFollowing: true,
                                    );
                                    if (context.mounted) {
                                      context.push(
                                        '/wizard?mode=queue&courseId=${Uri.encodeComponent(course.id)}',
                                      );
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),

                        const SizedBox(height: 8),
                        Center(
                          child: TextButton.icon(
                            onPressed: () async {
                              final nextState = !isFollowing;
                              await notifier.setFollowing(
                                course,
                                isFollowing: nextState,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      nextState
                                          ? 'Following "${course.title}" on FinishX!'
                                          : 'Paused tracking for "${course.title}".',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: Icon(
                              isFollowing
                                  ? Icons.bookmark_added_rounded
                                  : Icons.bookmark_add_outlined,
                              size: 17,
                              color: FinishXColors.kineticMint,
                            ),
                            label: Text(
                              isFollowing
                                  ? 'Following on FinishX (Tap to unfollow)'
                                  : 'Follow & Track Weekly Breakdowns',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: FinishXColors.kineticMint,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Interactive Weekly Breakdowns & FinishX Group Prompts
                  CourseWeeklyBreakdownSection(course: course),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF153B35).withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: FinishXColors.kineticMint),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
