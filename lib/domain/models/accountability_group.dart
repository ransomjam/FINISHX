import '../enums/app_enums.dart';
import 'feed_activity.dart';
import 'group_member.dart';
import 'group_message.dart';

class AccountabilityGroup {
  const AccountabilityGroup({
    required this.id,
    required this.name,
    required this.category,
    required this.memberCount,
    required this.league,
    required this.sampleHealthScore,
    required this.members,
    this.description,
    this.isPublic = true,
    this.isMember = true,
    this.isCurrentUserAdmin = false,
    this.messageCount = 0,
    this.activityCount = 0,
    this.recentFeed = const [],
    this.recentMessages = const [],
    this.isDemoGroup = false,
  });

  final String id;
  final String name;
  final String? description;
  final JourneyCategory category;
  final int memberCount;
  final LeagueTier league;
  final int sampleHealthScore;
  final List<GroupMember> members;
  final bool isPublic;
  final bool isMember;
  final bool isCurrentUserAdmin;
  final int messageCount;
  final int activityCount;
  final List<FeedActivity> recentFeed;
  final List<GroupMessage> recentMessages;
  final bool isDemoGroup;

  AccountabilityGroup copyWith({
    int? memberCount,
    List<GroupMember>? members,
    bool? isMember,
    bool? isCurrentUserAdmin,
    int? messageCount,
    int? activityCount,
    List<FeedActivity>? recentFeed,
    List<GroupMessage>? recentMessages,
  }) {
    return AccountabilityGroup(
      id: id,
      name: name,
      description: description,
      category: category,
      memberCount: memberCount ?? this.memberCount,
      league: league,
      sampleHealthScore: sampleHealthScore,
      members: members ?? this.members,
      isPublic: isPublic,
      isMember: isMember ?? this.isMember,
      isCurrentUserAdmin: isCurrentUserAdmin ?? this.isCurrentUserAdmin,
      messageCount: messageCount ?? this.messageCount,
      activityCount: activityCount ?? this.activityCount,
      recentFeed: recentFeed ?? this.recentFeed,
      recentMessages: recentMessages ?? this.recentMessages,
      isDemoGroup: isDemoGroup,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category.name,
    'memberCount': memberCount,
    'league': league.name,
    'sampleHealthScore': sampleHealthScore,
    'members': members.map((m) => m.toJson()).toList(),
    'isPublic': isPublic,
    'isMember': isMember,
    'isCurrentUserAdmin': isCurrentUserAdmin,
    'messageCount': messageCount,
    'activityCount': activityCount,
    'isDemoGroup': isDemoGroup,
  };

  factory AccountabilityGroup.fromJson(Map<String, dynamic> json) =>
      AccountabilityGroup(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        category: JourneyCategory.values.byName(json['category'] as String),
        memberCount: json['memberCount'] as int,
        league: LeagueTier.values.byName(json['league'] as String),
        sampleHealthScore: json['sampleHealthScore'] as int,
        members: (json['members'] as List<dynamic>? ?? [])
            .map((e) => GroupMember.fromJson(e as Map<String, dynamic>))
            .toList(),
        isPublic: json['isPublic'] as bool? ?? true,
        isMember: json['isMember'] as bool? ?? true,
        isCurrentUserAdmin: json['isCurrentUserAdmin'] as bool? ?? false,
        messageCount: json['messageCount'] as int? ?? 0,
        activityCount: json['activityCount'] as int? ?? 0,
        isDemoGroup: json['isDemoGroup'] as bool? ?? false,
      );
}
