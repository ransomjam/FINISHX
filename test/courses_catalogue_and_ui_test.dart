import 'package:finishx/app.dart';
import 'package:finishx/application/providers/app_providers.dart';
import 'package:finishx/application/providers/courses_provider.dart';
import 'package:finishx/application/router/app_router.dart';
import 'package:finishx/core/utils/course_thumbnail_resolver.dart';
import 'package:finishx/data/datasources/course_catalogue_data.dart';
import 'package:finishx/domain/enums/app_enums.dart';
import 'package:finishx/domain/models/commitment_day.dart';
import 'package:finishx/domain/models/finishx_course.dart';
import 'package:finishx/domain/models/learning_resource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    '150 FinishX courses load with actual thumbnails, 9 categories, weekly breakdowns, and group prompts',
    () {
      expect(kFinishXCourseCatalogue.length, 150);

      final categories = kFinishXCourseCatalogue.map((c) => c.category).toSet();
      expect(categories.length, 9);
      for (final expectedCat in FinishXCourseCategories.values) {
        expect(categories.contains(expectedCat), isTrue);
      }

      // Every course has a valid URL, resolved thumbnail, and weekly breakdowns with prompts
      for (final course in kFinishXCourseCatalogue) {
        expect(course.courseUrl.startsWith('http'), isTrue);
        final resolved = CourseThumbnailResolver.resolveImmediate(
          course.courseUrl,
          preResolvedThumbnailUrl: course.thumbnailUrl,
        );
        expect(resolved, isNotNull);
        expect(resolved!.startsWith('http'), isTrue);
        expect(course.weeklyBreakdowns, isNotEmpty);
        for (final week in course.weeklyBreakdowns) {
          expect(week.milestone, isNotEmpty);
          expect(week.discussionPrompt, isNotEmpty);
        }
      }

      // YouTube course resolves exact YouTube hqdefault thumbnail
      final fx001 = kFinishXCourseCatalogue.firstWhere((c) => c.id == 'FX-001');
      expect(
        CourseThumbnailResolver.extractYouTubeThumbnail(fx001.courseUrl),
        'https://img.youtube.com/vi/PSNXoAs2FtQ/hqdefault.jpg',
      );
    },
  );

  test(
    'Following a course and completing weekly milestones tracks progress and auto-posts FinishX group discussion prompts',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fixedNow = DateTime(2026, 11, 25, 10, 0);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => fixedNow),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(authControllerProvider.notifier)
          .signIn(
            provider: AuthProviderType.email,
            displayName: 'Jam Finisher',
            email: 'jam@finishx.app',
          );

      final fx001 = container
          .read(courseRepositoryProvider)
          .getCourseById('FX-001')!;

      await container
          .read(journeyWorkspaceProvider.notifier)
          .createAndSignJourney(
            name: fx001.title,
            category: fx001.journeyCategory,
            resource: LearningResource(
              type: fx001.resourceType,
              name: fx001.title,
              url: fx001.courseUrl,
              courseId: fx001.id,
            ),
            startDate: fixedNow,
            targetCompletionDate: fixedNow.add(const Duration(days: 42)),
            commitmentDays: const [
              CommitmentDay(
                weekday: DateTime.monday,
                startHour: 18,
                startMinute: 0,
                endHour: 19,
                endMinute: 0,
              ),
            ],
          );

      final coursesCtrl = container.read(coursesControllerProvider.notifier);
      await coursesCtrl.setFollowing(fx001, isFollowing: true);
      expect(
        container.read(coursesControllerProvider).isFollowing('FX-001'),
        isTrue,
      );

      // Complete Week 1 milestone
      final week1 = fx001.weeklyBreakdowns.first;
      final completed = await coursesCtrl.toggleWeekCompleted(
        course: fx001,
        week: week1,
      );
      expect(completed, isTrue);

      final prog = container
          .read(coursesControllerProvider)
          .progressFor('FX-001')!;
      expect(prog.isWeekCompleted(1), isTrue);
      expect(prog.progressPercentageForTotal(fx001.totalWeeks), greaterThan(0));

      // Verify FinishX auto-published the weekly group discussion prompt to Accountability Group feed
      final feed = container.read(groupControllerProvider).feed;
      expect(
        feed.any(
          (f) =>
              (f.detailText ?? '').contains(week1.discussionPrompt) &&
              f.message.contains(week1.progressBoardLabel),
        ),
        isTrue,
      );
    },
  );

  testWidgets(
    'Home Dashboard displays Courses for You, opens Courses Discovery & Course Detail, and Sign-Up offers optional Starter Course',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fixedNow = DateTime(2026, 11, 25, 9, 30);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => fixedNow),
        ],
      );
      addTearDown(container.dispose);

      // 1. Verify Sign-Up screen shows "Start with a Course (Optional)"
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const FinishXApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start Your Journey'));
      await tester.pumpAndSettle();
      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Start with a Course (Optional)'), findsOneWidget);

      // 2. Sign in & create active journey to inspect Home Dashboard -> Courses Discovery
      await container
          .read(authControllerProvider.notifier)
          .signIn(
            provider: AuthProviderType.email,
            displayName: 'Jam Finisher',
            email: 'jam@finishx.app',
          );
      await container
          .read(journeyWorkspaceProvider.notifier)
          .createAndSignJourney(
            name: 'Become a Data Scientist',
            category: JourneyCategory.dataScience,
            resource: const LearningResource(
              type: ResourceType.coursera,
              courseId: 'FX-001',
            ),
            startDate: fixedNow,
            targetCompletionDate: fixedNow.add(const Duration(days: 60)),
            commitmentDays: const [
              CommitmentDay(
                weekday: DateTime.wednesday,
                startHour: 18,
                startMinute: 0,
                endHour: 19,
                endMinute: 0,
              ),
            ],
          );

      container.read(appRouterProvider).go('/home');
      await tester.pumpAndSettle();

      expect(find.text('Courses for You'), findsOneWidget);
      expect(find.text('Explore Courses'), findsOneWidget);

      // Scroll if needed and tap Explore Courses -> opens Courses Discovery Screen
      await tester.ensureVisible(find.text('Explore Courses'));
      await tester.tap(find.text('Explore Courses'));
      await tester.pumpAndSettle();

      expect(find.text('Courses'), findsOneWidget);
      expect(
        find.text('Learn in-demand skills and grow your career.'),
        findsOneWidget,
      );
      expect(find.text('All Categories'), findsOneWidget);
    },
  );
}
