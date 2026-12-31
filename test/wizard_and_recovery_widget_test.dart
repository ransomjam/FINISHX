import 'package:finishx/app.dart';
import 'package:finishx/application/providers/app_providers.dart';
import 'package:finishx/domain/enums/app_enums.dart';
import 'package:finishx/domain/models/commitment_day.dart';
import 'package:finishx/domain/models/learning_resource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Fast 2-step Journey Creation Wizard accepts custom journey, auto-assigns category/timeline/group, and opens Dashboard',
    (WidgetTester tester) async {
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

      // Sign in user with no existing journey -> routes to Wizard after Splash
      await container
          .read(authControllerProvider.notifier)
          .signIn(
            provider: AuthProviderType.email,
            displayName: 'Morgan Vance',
            email: 'morgan@example.com',
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const FinishXApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();

      // Step 1: Any custom journey name (zero limits) + optional course list
      expect(find.text('What do you want to finish?'), findsOneWidget);
      expect(find.text('Other / Custom'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Learn Python');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Schedule & Commit (category, timeline & group auto-assigned)
      expect(find.text('Pick your schedule'), findsOneWidget);
      expect(find.text('Commit & Start'), findsOneWidget);
      await tester.tap(find.text('Commit & Start'));
      await tester.pumpAndSettle();

      // Lands directly on Dashboard with auto-assigned Software Engineering group
      expect(find.text('Learn Python'), findsOneWidget);
      final group = container.read(groupControllerProvider).group;
      expect(group, isNotNull);
      expect(group!.category, JourneyCategory.softwareEngineering);
      expect(group.memberCount, 2);
      expect(
        group.members.any((m) => m.isAi && m.displayName == 'FinishX Coach'),
        isTrue,
      );

      // Account isolation check: signing into a different account wipes prior account data
      await container.read(authControllerProvider.notifier).signOut();
      await container
          .read(authControllerProvider.notifier)
          .signIn(
            provider: AuthProviderType.email,
            displayName: 'New User',
            email: 'newuser@example.com',
          );
      expect(container.read(journeyWorkspaceProvider).openJourney, isNull);
      expect(container.read(groupControllerProvider).group, isNull);
    },
  );

  testWidgets(
    'Missed session displays supportive recovery message on Dashboard',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final wednesdayMorning = DateTime(2026, 11, 25, 8, 0);
      var currentNow = wednesdayMorning;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => currentNow),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(authControllerProvider.notifier)
          .signIn(
            provider: AuthProviderType.email,
            displayName: 'Samira Ali',
            email: 'samira@example.com',
          );
      await container
          .read(journeyWorkspaceProvider.notifier)
          .createAndSignJourney(
            name: 'Write a Book',
            category: JourneyCategory.personalDevelopment,
            resource: const LearningResource(
              type: ResourceType.personalStudyPlan,
            ),
            startDate: wednesdayMorning,
            targetCompletionDate: wednesdayMorning.add(
              const Duration(days: 60),
            ),
            commitmentDays: const [
              CommitmentDay(
                weekday: DateTime.wednesday,
                startHour: 9,
                startMinute: 0,
                endHour: 10,
                endMinute: 0,
              ),
              CommitmentDay(
                weekday: DateTime.friday,
                startHour: 9,
                startMinute: 0,
                endHour: 10,
                endMinute: 0,
              ),
            ],
          );

      // Advance time past Wednesday's 9-10am session so it becomes Missed
      currentNow = DateTime(2026, 11, 26, 9, 0);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const FinishXApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "One missed session doesn't define your journey. You can catch up now before your next commitment.",
        ),
        findsOneWidget,
      );
      expect(find.text('Catch Up Now'), findsOneWidget);
      expect(find.text('Resume My Journey'), findsOneWidget);

      await tester.tap(find.byType(Scrollable).first, warnIfMissed: false);
      await tester.tap(find.text('Resume My Journey'));
      await tester.pumpAndSettle();

      expect(find.text('Resume My Journey'), findsNothing);
    },
  );
}
