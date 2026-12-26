import 'package:flutter/material.dart';

import '../../../core/theme/finishx_colors.dart';
import '../../../core/theme/finishx_typography.dart';
import '../../../core/widgets/course_thumbnail_image.dart';
import '../../../domain/models/finishx_course.dart';
import '../../../domain/models/user_course_progress.dart';

/// Ambient obsidian-emerald glow backdrop matching the Stitch Obsidian Emerald Precision canvas.
class FinishXAmbientBackground extends StatelessWidget {
  const FinishXAmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF061C19),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      FinishXColors.kineticMint.withValues(alpha: 0.13),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 260,
            left: -90,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF285B50).withValues(alpha: 0.28),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Course card matching both the Home Dashboard ("Courses for You") 2-column grid
/// and the Courses Discovery Screen ("Explore Courses") 2-column grid.
class FinishXCourseGridCard extends StatelessWidget {
  const FinishXCourseGridCard({
    super.key,
    required this.course,
    required this.onTap,
    this.onPlayTap,
    this.progress,
    this.discoveryVariant = false,
  });

  final FinishXCourse course;
  final VoidCallback onTap;
  final VoidCallback? onPlayTap;
  final UserCourseProgress? progress;

  /// When true, places the circular Kinetic Mint play button beside the title
  /// and a subtle divider above the level/duration row (Courses Discovery screen).
  /// When false, places the play button in the bottom-right corner (Home Dashboard).
  final bool discoveryVariant;

  @override
  Widget build(BuildContext context) {
    final isTracking = progress?.isFollowing == true;
    final pct = isTracking
        ? progress!.progressPercentageForTotal(course.totalWeeks)
        : null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF183B36).withValues(alpha: 0.62),
                const Color(0xFF0C2420).withValues(alpha: 0.76),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isTracking
                  ? FinishXColors.kineticMint.withValues(alpha: 0.45)
                  : FinishXColors.kineticMint.withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: discoveryVariant
              ? _buildDiscoveryLayout(pct)
              : _buildHomeLayout(pct),
        ),
      ),
    );
  }

  Widget _buildHomeLayout(int? pct) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CourseThumbnailImage(
              course: course,
              height: 82,
              borderRadius: 12,
              progressPercentage: pct,
            ),
            const SizedBox(height: 9),
            Text(
              course.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: FinishXTypography.headingFont,
                fontSize: 12.8,
                fontWeight: FontWeight.w700,
                height: 1.25,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              course.shortProvider,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFFA8C1B8)),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: FinishXColors.kineticMint,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            course.level,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFFA8C1B8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 11.5,
                          color: Color(0xFFA8C1B8),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            course.shortDuration,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFFA8C1B8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _PlayCircleButton(size: 28, onTap: onPlayTap ?? onTap),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDiscoveryLayout(int? pct) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CourseThumbnailImage(
              course: course,
              height: 92,
              borderRadius: 12,
              showProviderBadge: course.isFullyFree,
              progressPercentage: pct,
            ),
            const SizedBox(height: 9),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _PlayCircleButton(size: 25, onTap: onPlayTap ?? onTap),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              course.shortProvider,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFFA8C1B8)),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.only(top: 7),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: FinishXColors.kineticMint,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        course.level,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFFA8C1B8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                course.shortDuration,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFFA8C1B8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlayCircleButton extends StatelessWidget {
  const _PlayCircleButton({required this.size, required this.onTap});

  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: FinishXColors.kineticMint,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.play_arrow_rounded,
          size: size * 0.62,
          color: const Color(0xFF061C19),
        ),
      ),
    );
  }
}
