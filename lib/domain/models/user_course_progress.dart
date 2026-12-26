class UserCourseProgress {
  const UserCourseProgress({
    required this.courseId,
    required this.isFollowing,
    required this.startedAt,
    required this.lastUpdatedAt,
    this.completedWeeks = const [],
    this.weekReflections = const {},
    this.sharedPromptWeeks = const [],
  });

  final String courseId;
  final bool isFollowing;
  final DateTime startedAt;
  final DateTime lastUpdatedAt;
  final List<int> completedWeeks;
  final Map<int, String> weekReflections;
  final List<int> sharedPromptWeeks;

  bool isWeekCompleted(int weekNumber) => completedWeeks.contains(weekNumber);

  double progressRatioForTotal(int totalWeeks) {
    if (totalWeeks <= 0) return 0;
    return (completedWeeks.length / totalWeeks).clamp(0.0, 1.0);
  }

  int progressPercentageForTotal(int totalWeeks) {
    return (progressRatioForTotal(totalWeeks) * 100).round();
  }

  int currentWeekForTotal(int totalWeeks) {
    for (var w = 1; w <= totalWeeks; w++) {
      if (!completedWeeks.contains(w)) return w;
    }
    return totalWeeks > 0 ? totalWeeks : 1;
  }

  UserCourseProgress copyWith({
    bool? isFollowing,
    DateTime? startedAt,
    DateTime? lastUpdatedAt,
    List<int>? completedWeeks,
    Map<int, String>? weekReflections,
    List<int>? sharedPromptWeeks,
  }) {
    return UserCourseProgress(
      courseId: courseId,
      isFollowing: isFollowing ?? this.isFollowing,
      startedAt: startedAt ?? this.startedAt,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      completedWeeks: completedWeeks ?? this.completedWeeks,
      weekReflections: weekReflections ?? this.weekReflections,
      sharedPromptWeeks: sharedPromptWeeks ?? this.sharedPromptWeeks,
    );
  }

  Map<String, dynamic> toJson() => {
    'courseId': courseId,
    'isFollowing': isFollowing,
    'startedAt': startedAt.toIso8601String(),
    'lastUpdatedAt': lastUpdatedAt.toIso8601String(),
    'completedWeeks': completedWeeks,
    'weekReflections': weekReflections.map((k, v) => MapEntry(k.toString(), v)),
    'sharedPromptWeeks': sharedPromptWeeks,
  };

  factory UserCourseProgress.fromJson(Map<String, dynamic> json) {
    final rawReflections =
        json['weekReflections'] as Map<String, dynamic>? ?? const {};
    return UserCourseProgress(
      courseId: json['courseId'] as String,
      isFollowing: (json['isFollowing'] as bool?) ?? true,
      startedAt: DateTime.parse(json['startedAt'] as String),
      lastUpdatedAt: DateTime.parse(json['lastUpdatedAt'] as String),
      completedWeeks:
          (json['completedWeeks'] as List<dynamic>? ?? const [])
              .map((e) => (e as num).toInt())
              .toList()
            ..sort(),
      weekReflections: {
        for (final entry in rawReflections.entries)
          if (int.tryParse(entry.key) != null)
            int.parse(entry.key): entry.value as String,
      },
      sharedPromptWeeks:
          (json['sharedPromptWeeks'] as List<dynamic>? ?? const [])
              .map((e) => (e as num).toInt())
              .toList(),
    );
  }
}
