import '../../domain/enums/app_enums.dart';
import '../../domain/models/finishx_course.dart';

/// Auto-classifies any free-text journey name into the best matching FinishX
/// category and assigns a sensible timeline horizon so users never have to
/// manually select categories or dates.
class JourneyAutoPlanner {
  const JourneyAutoPlanner._();

  static JourneyCategory inferCategory(
    String name, {
    FinishXCourse? course,
  }) {
    if (course != null) return course.journeyCategory;
    final lower = name.trim().toLowerCase();
    if (lower.isEmpty) return JourneyCategory.other;

    if (RegExp(
      r'(data|analytics|machine learning|\bml\b|\bai\b|sql|power bi|tableau|excel|statistics)',
    ).hasMatch(lower)) {
      return JourneyCategory.dataScience;
    }
    if (RegExp(
      r'(code|coding|python|javascript|typescript|flutter|react|aws|cloud|dev|software|web|app|java|rust|golang|backend|frontend|programming)',
    ).hasMatch(lower)) {
      return JourneyCategory.softwareEngineering;
    }
    if (RegExp(
      r'(cyber|security|network|ethical hack|pentest|\bsoc\b|infosec|comptia)',
    ).hasMatch(lower)) {
      return JourneyCategory.cybersecurity;
    }
    if (RegExp(
      r'(product|\bpm\b|agile|scrum|\bux\b|\bui\b|design|figma)',
    ).hasMatch(lower)) {
      return JourneyCategory.productManagement;
    }
    if (RegExp(
      r'(marketing|seo|social media|brand|content|copywriting|ads|sales)',
    ).hasMatch(lower)) {
      return JourneyCategory.marketing;
    }
    if (RegExp(
      r'(business|startup|founder|entrepreneur|agency|freelance|saas|finance|invest)',
    ).hasMatch(lower)) {
      return JourneyCategory.entrepreneurship;
    }
    if (RegExp(
      r'(french|spanish|german|japanese|korean|arabic|english|chinese|mandarin|language|ielts|toefl)',
    ).hasMatch(lower)) {
      return JourneyCategory.languages;
    }
    if (RegExp(
      r'(gym|fitness|workout|run|running|walk|yoga|weight|exercise|health|swim|cycling|sleep)',
    ).hasMatch(lower)) {
      return JourneyCategory.fitness;
    }
    if (RegExp(
      r'(book|read|write|study|exam|meditation|habit|morning|journal|focus|meeting|alarm|routine)',
    ).hasMatch(lower)) {
      return JourneyCategory.personalDevelopment;
    }
    return JourneyCategory.other;
  }

  /// Auto-assigns a realistic journey horizon in days.
  static int inferDurationDays(String name, {FinishXCourse? course}) {
    if (course != null) {
      return (course.estimatedWeeks * 7).clamp(14, 180);
    }
    final lower = name.trim().toLowerCase();
    if (RegExp(r'(alarm|meeting|call|standup|check-in|daily)').hasMatch(lower)) {
      return 30;
    }
    if (RegExp(r'(exam|certification|test|bootcamp|course|book)').hasMatch(lower)) {
      return 60;
    }
    return 60;
  }
}
