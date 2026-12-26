import 'package:flutter/material.dart';

import '../../../core/theme/finishx_colors.dart';
import '../../../core/theme/finishx_typography.dart';
import '../../../core/widgets/course_thumbnail_image.dart';
import '../../../data/datasources/course_catalogue_data.dart';
import '../../../domain/models/finishx_course.dart';

/// Searchable modal bottom sheet allowing users to optionally choose any of the
/// 150 FinishX courses during Sign Up or Journey Creation.
class CoursePickerBottomSheet extends StatefulWidget {
  const CoursePickerBottomSheet({super.key, this.selectedCourseId});

  final String? selectedCourseId;

  static Future<FinishXCourse?> show(
    BuildContext context, {
    String? selectedCourseId,
  }) {
    return showModalBottomSheet<FinishXCourse>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0B221E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) =>
          CoursePickerBottomSheet(selectedCourseId: selectedCourseId),
    );
  }

  @override
  State<CoursePickerBottomSheet> createState() =>
      _CoursePickerBottomSheetState();
}

class _CoursePickerBottomSheetState extends State<CoursePickerBottomSheet> {
  String _query = '';
  String _selectedCategory = FinishXCourseCategories.all;

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final matches = kFinishXCourseCatalogue.where((c) {
      if (_selectedCategory != FinishXCourseCategories.all &&
          c.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return c.title.toLowerCase().contains(q) ||
          c.provider.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q);
    }).toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.80,
        child: Column(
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Choose a FinishX Course',
                    style: TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${matches.length} courses',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: FinishXColors.kineticMint,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText:
                      'Search 150 courses by skill, topic, or provider...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF7B9B91),
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 19,
                    color: Color(0xFFA8C1B8),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF153B35).withValues(alpha: 0.7),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: BorderSide(
                      color: FinishXColors.kineticMint.withValues(alpha: 0.25),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final cat in [
                    FinishXCourseCategories.all,
                    ...FinishXCourseCategories.values,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedCategory == cat
                                ? FinishXColors.kineticMint
                                : const Color(
                                    0xFF153B35,
                                  ).withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            cat == FinishXCourseCategories.all
                                ? 'All'
                                : cat.split(',').first,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: _selectedCategory == cat
                                  ? const Color(0xFF061C19)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                itemCount: matches.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final course = matches[index];
                  final isSelected = course.id == widget.selectedCourseId;
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context).pop(course),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? FinishXColors.kineticMint.withValues(alpha: 0.14)
                            : const Color(0xFF153B35).withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? FinishXColors.kineticMint
                              : FinishXColors.kineticMint.withValues(
                                  alpha: 0.16,
                                ),
                        ),
                      ),
                      child: Row(
                        children: [
                          CourseThumbnailImage(
                            course: course,
                            width: 86,
                            height: 60,
                            borderRadius: 10,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: FinishXTypography.headingFont,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${course.shortProvider} · ${course.level} · ${course.totalWeeks} weeks',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFA8C1B8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isSelected
                                ? Icons.check_circle_rounded
                                : Icons.add_circle_outline_rounded,
                            color: FinishXColors.kineticMint,
                            size: 21,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
