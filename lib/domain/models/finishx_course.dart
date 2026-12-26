import '../enums/app_enums.dart';

/// Canonical 9 FinishX Course Catalogue categories matching the Excel catalogue
/// and Stitch discovery dropdown.
abstract final class FinishXCourseCategories {
  static const String all = 'All Categories';
  static const String dataAnalytics = 'Data Analytics & Data Science';
  static const String aiAndMl =
      'Artificial Intelligence, Machine Learning & Generative AI';
  static const String cybersecurity = 'Cybersecurity';
  static const String uxDesign = 'UX Design & Product Design';
  static const String digitalMarketing = 'Digital Marketing & Content';
  static const String softSkills =
      'Soft Skills, Communication & Professional Development';
  static const String webDevelopment = 'Web Development & Programming';
  static const String projectManagement =
      'Project Management, IT Support & Business Fundamentals';
  static const String otherHighValue = 'Other High-Value Courses';

  static const List<String> values = [
    dataAnalytics,
    aiAndMl,
    cybersecurity,
    uxDesign,
    digitalMarketing,
    softSkills,
    webDevelopment,
    projectManagement,
    otherHighValue,
  ];
}

class CourseWeekBreakdown {
  const CourseWeekBreakdown({
    required this.weekNumber,
    required this.weekLabel,
    required this.milestone,
    required this.topicsCovered,
    required this.progressBoardLabel,
    required this.discussionPrompt,
  });

  final int weekNumber;
  final String weekLabel;
  final String milestone;
  final String topicsCovered;
  final String progressBoardLabel;
  final String discussionPrompt;

  Map<String, dynamic> toJson() => {
    'weekNumber': weekNumber,
    'weekLabel': weekLabel,
    'milestone': milestone,
    'topicsCovered': topicsCovered,
    'progressBoardLabel': progressBoardLabel,
    'discussionPrompt': discussionPrompt,
  };

  factory CourseWeekBreakdown.fromJson(Map<String, dynamic> json) =>
      CourseWeekBreakdown(
        weekNumber: (json['weekNumber'] as num).toInt(),
        weekLabel: json['weekLabel'] as String,
        milestone: json['milestone'] as String,
        topicsCovered: json['topicsCovered'] as String,
        progressBoardLabel: json['progressBoardLabel'] as String,
        discussionPrompt: json['discussionPrompt'] as String,
      );
}

class FinishXCourse {
  const FinishXCourse({
    required this.id,
    required this.title,
    required this.category,
    required this.provider,
    required this.shortProvider,
    required this.duration,
    required this.shortDuration,
    required this.estimatedWeeks,
    required this.level,
    required this.costTier,
    required this.costDetails,
    required this.bestFor,
    required this.courseUrl,
    required this.thumbnailUrl,
    required this.journeyCategory,
    required this.resourceType,
    required this.isFeatured,
    required this.isPopular,
    required this.weeklyBreakdowns,
  });

  final String id;
  final String title;
  final String category;
  final String provider;
  final String shortProvider;
  final String duration;
  final String shortDuration;
  final int estimatedWeeks;
  final String level;
  final String costTier;
  final String costDetails;
  final String bestFor;
  final String courseUrl;
  final String thumbnailUrl;
  final JourneyCategory journeyCategory;
  final ResourceType resourceType;
  final bool isFeatured;
  final bool isPopular;
  final List<CourseWeekBreakdown> weeklyBreakdowns;

  int get totalWeeks => weeklyBreakdowns.length;

  bool get isFullyFree => costTier.toLowerCase().contains('fully free');

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'provider': provider,
    'shortProvider': shortProvider,
    'duration': duration,
    'shortDuration': shortDuration,
    'estimatedWeeks': estimatedWeeks,
    'level': level,
    'costTier': costTier,
    'costDetails': costDetails,
    'bestFor': bestFor,
    'courseUrl': courseUrl,
    'thumbnailUrl': thumbnailUrl,
    'journeyCategory': journeyCategory.name,
    'resourceType': resourceType.name,
    'isFeatured': isFeatured,
    'isPopular': isPopular,
    'weeklyBreakdowns': weeklyBreakdowns.map((w) => w.toJson()).toList(),
  };

  factory FinishXCourse.fromJson(Map<String, dynamic> json) => FinishXCourse(
    id: json['id'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    provider: json['provider'] as String,
    shortProvider:
        (json['shortProvider'] as String?) ?? (json['provider'] as String),
    duration: json['duration'] as String,
    shortDuration:
        (json['shortDuration'] as String?) ?? (json['duration'] as String),
    estimatedWeeks: (json['estimatedWeeks'] as num?)?.toInt() ?? 4,
    level: json['level'] as String,
    costTier: json['costTier'] as String,
    costDetails: (json['costDetails'] as String?) ?? '',
    bestFor: (json['bestFor'] as String?) ?? '',
    courseUrl: json['courseUrl'] as String,
    thumbnailUrl: (json['thumbnailUrl'] as String?) ?? '',
    journeyCategory: JourneyCategory.values.firstWhere(
      (c) => c.name == json['journeyCategory'],
      orElse: () => JourneyCategory.other,
    ),
    resourceType: ResourceType.values.firstWhere(
      (r) => r.name == json['resourceType'],
      orElse: () => ResourceType.other,
    ),
    isFeatured: (json['isFeatured'] as bool?) ?? false,
    isPopular: (json['isPopular'] as bool?) ?? false,
    weeklyBreakdowns: (json['weeklyBreakdowns'] as List<dynamic>? ?? const [])
        .map((e) => CourseWeekBreakdown.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}
