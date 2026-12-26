import 'package:flutter/material.dart';

import '../../domain/models/finishx_course.dart';
import '../theme/finishx_colors.dart';
import '../utils/course_thumbnail_resolver.dart';

/// Displays the actual thumbnail of a [FinishXCourse] (YouTube video cover,
/// Coursera/NetAcad/Microsoft/CS50/freeCodeCamp OpenGraph cover, or live page preview)
/// with smooth fade-in and an obsidian-emerald branded fallback when offline.
class CourseThumbnailImage extends StatefulWidget {
  const CourseThumbnailImage({
    super.key,
    required this.course,
    this.height = 92,
    this.width = double.infinity,
    this.borderRadius = 12,
    this.showProviderBadge = false,
    this.progressPercentage,
  });

  final FinishXCourse course;
  final double height;
  final double width;
  final double borderRadius;
  final bool showProviderBadge;
  final int? progressPercentage;

  @override
  State<CourseThumbnailImage> createState() => _CourseThumbnailImageState();
}

class _CourseThumbnailImageState extends State<CourseThumbnailImage> {
  String? _resolvedUrl;

  @override
  void initState() {
    super.initState();
    _initThumbnail();
  }

  @override
  void didUpdateWidget(covariant CourseThumbnailImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.course.id != widget.course.id ||
        oldWidget.course.courseUrl != widget.course.courseUrl ||
        oldWidget.course.thumbnailUrl != widget.course.thumbnailUrl) {
      _initThumbnail();
    }
  }

  void _initThumbnail() {
    final immediate = CourseThumbnailResolver.resolveImmediate(
      widget.course.courseUrl,
      preResolvedThumbnailUrl: widget.course.thumbnailUrl,
    );
    _resolvedUrl = immediate;
    if (immediate == null || immediate.isEmpty) {
      CourseThumbnailResolver.resolveAsync(
        widget.course.courseUrl,
        preResolvedThumbnailUrl: widget.course.thumbnailUrl,
      ).then((url) {
        if (mounted && url != null && url.isNotEmpty) {
          setState(() => _resolvedUrl = url);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);

    return Container(
      height: widget.height,
      width: widget.width,
      decoration: BoxDecoration(
        color: FinishXColors.cardSurfaceLight,
        borderRadius: radius,
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_resolvedUrl != null && _resolvedUrl!.isNotEmpty)
            Image.network(
              _resolvedUrl!,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded || frame != null) {
                  return child;
                }
                return _BrandedThumbnailFallback(course: widget.course);
              },
              errorBuilder: (context, error, stackTrace) {
                return _BrandedThumbnailFallback(course: widget.course);
              },
            )
          else
            _BrandedThumbnailFallback(course: widget.course),

          // Subtle dark bottom gradient for crisp contrast
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    const Color(0xFF061C19).withValues(alpha: 0.42),
                  ],
                ),
              ),
            ),
          ),

          // Optional provider or cost pill
          if (widget.showProviderBadge)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF061C19).withValues(alpha: 0.80),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: FinishXColors.kineticMint.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  widget.course.costTier,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: FinishXColors.kineticMint,
                  ),
                ),
              ),
            ),

          // Optional progress badge when user is actively tracking the course
          if (widget.progressPercentage != null)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: FinishXColors.kineticMint,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${widget.progressPercentage}%',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF061C19),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BrandedThumbnailFallback extends StatelessWidget {
  const _BrandedThumbnailFallback({required this.course});

  final FinishXCourse course;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 64 || constraints.maxWidth < 90;
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF183B36), Color(0xFF0A2420)],
            ),
          ),
          padding: EdgeInsets.all(compact ? 6 : 10),
          child: compact
              ? Center(
                  child: Icon(
                    course.journeyCategory.icon,
                    size: 22,
                    color: FinishXColors.kineticMint,
                  ),
                )
              : Stack(
                  children: [
                    Positioned(
                      right: -8,
                      bottom: -8,
                      child: Icon(
                        course.journeyCategory.icon,
                        size: 56,
                        color: FinishXColors.kineticMint.withValues(alpha: 0.14),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: FinishXColors.kineticMint.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            course.shortProvider,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: FinishXColors.kineticMint,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Icon(
                              course.journeyCategory.icon,
                              size: 16,
                              color: FinishXColors.kineticMint,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                course.id,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
        );
      },
    );
  }
}
