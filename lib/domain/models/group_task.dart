class GroupTask {
  const GroupTask({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.title,
    required this.createdAt,
    this.description,
    this.isCompleted = false,
    this.assignedToId,
    this.assignedToName,
    this.assignedToFirstName,
    this.isAssignedToMe = false,
    this.createdById,
    this.createdByName,
    this.dueDate,
    this.completedAt,
  });

  final String id;
  final String groupId;
  final String groupName;
  final String title;
  final String? description;
  final bool isCompleted;
  final String? assignedToId;
  final String? assignedToName;
  final String? assignedToFirstName;
  final bool isAssignedToMe;
  final String? createdById;
  final String? createdByName;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final DateTime createdAt;

  GroupTask copyWith({
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return GroupTask(
      id: id,
      groupId: groupId,
      groupName: groupName,
      title: title,
      description: description,
      isCompleted: isCompleted ?? this.isCompleted,
      assignedToId: assignedToId,
      assignedToName: assignedToName,
      assignedToFirstName: assignedToFirstName,
      isAssignedToMe: isAssignedToMe,
      createdById: createdById,
      createdByName: createdByName,
      dueDate: dueDate,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'groupName': groupName,
    'title': title,
    'description': description,
    'isCompleted': isCompleted,
    'status': isCompleted ? 'COMPLETED' : 'PENDING',
    'assignedToId': assignedToId,
    'assignedToName': assignedToName,
    'assignedToFirstName': assignedToFirstName,
    'isAssignedToMe': isAssignedToMe,
    'createdById': createdById,
    'createdByName': createdByName,
    'dueDate': dueDate?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory GroupTask.fromJson(Map<String, dynamic> json) {
    final statusStr = (json['status'] as String?)?.toUpperCase();
    final completed =
        (json['isCompleted'] as bool?) ?? (statusStr == 'COMPLETED');
    return GroupTask(
      id: (json['id'] as String?) ?? '',
      groupId: (json['groupId'] as String?) ?? '',
      groupName: (json['groupName'] as String?) ?? 'Group',
      title: (json['title'] as String?) ?? '',
      description: json['description'] as String?,
      isCompleted: completed,
      assignedToId: json['assignedToId'] as String?,
      assignedToName: json['assignedToName'] as String?,
      assignedToFirstName: json['assignedToFirstName'] as String?,
      isAssignedToMe: (json['isAssignedToMe'] as bool?) ?? false,
      createdById: json['createdById'] as String?,
      createdByName: json['createdByName'] as String?,
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
