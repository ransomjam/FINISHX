class GroupMember {
  const GroupMember({
    required this.id,
    required this.displayName,
    required this.initials,
    required this.joinedAt,
    this.avatarUrl,
    this.isCurrentUser = false,
    this.isAi = false,
    this.isAdmin = false,
  });

  final String id;
  final String displayName;
  final String initials;
  final DateTime joinedAt;
  final String? avatarUrl;
  final bool isCurrentUser;
  final bool isAi;
  final bool isAdmin;

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
    'initials': initials,
    'joinedAt': joinedAt.toIso8601String(),
    'avatarUrl': avatarUrl,
    'isCurrentUser': isCurrentUser,
    'isAi': isAi,
    'isAdmin': isAdmin,
  };

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    final name = json['displayName'] as String;
    return GroupMember(
      id: json['id'] as String,
      displayName: name,
      initials: json['initials'] as String,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      avatarUrl: json['avatarUrl'] as String?,
      isCurrentUser: json['isCurrentUser'] as bool? ?? false,
      isAi:
          (json['isAi'] as bool?) ??
          (name.trim().toLowerCase() == 'finishx coach'),
      isAdmin:
          (json['isAdmin'] as bool?) ??
          ((json['role'] as String?)?.toUpperCase() == 'LEADER'),
    );
  }
}
