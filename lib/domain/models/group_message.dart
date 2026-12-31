class GroupMessage {
  const GroupMessage({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.senderName,
    required this.senderFirstName,
    required this.content,
    required this.createdAt,
    this.senderAvatarUrl,
    this.isCurrentUser = false,
    this.isAi = false,
  });

  final String id;
  final String groupId;
  final String userId;
  final String senderName;
  final String senderFirstName;
  final String? senderAvatarUrl;
  final String content;
  final DateTime createdAt;
  final bool isCurrentUser;
  final bool isAi;

  static final RegExp _replyPrefixRegex = RegExp(
    r'^\[\[reply:([^|\]]+)\|([^\]]*)\]\]\n?',
  );

  /// Encodes a WhatsApp-style quoted reply into a single message string so
  /// tagged replies sync immediately across all clients without a DB migration.
  static String encodeReply({
    required String sender,
    required String snippet,
    required String body,
  }) {
    final cleanSender = sender
        .replaceAll('|', ' ')
        .replaceAll(']', '')
        .replaceAll('\n', ' ')
        .trim();
    final cleanSnippet = snippet
        .replaceAll('|', ' ')
        .replaceAll(']', '')
        .replaceAll('\n', ' ')
        .trim();
    final shortSnippet = cleanSnippet.length > 120
        ? '${cleanSnippet.substring(0, 117)}...'
        : cleanSnippet;
    return '[[reply:$cleanSender|$shortSnippet]]\n${body.trim()}';
  }

  String? get replyToSender {
    final match = _replyPrefixRegex.firstMatch(content);
    return match?.group(1)?.trim();
  }

  String? get replyToContent {
    final match = _replyPrefixRegex.firstMatch(content);
    final raw = match?.group(2)?.trim();
    return (raw == null || raw.isEmpty) ? null : raw;
  }

  String get displayContent {
    final match = _replyPrefixRegex.firstMatch(content);
    if (match == null) return content;
    return content.substring(match.end).trimLeft();
  }

  String get senderInitials {
    if (isAi) return 'FX';
    final parts = senderName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'FX';
    if (parts.length == 1) {
      final w = parts.first;
      return w.substring(0, w.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'userId': userId,
    'senderName': senderName,
    'senderFirstName': senderFirstName,
    'senderAvatarUrl': senderAvatarUrl,
    'content': content,
    'createdAt': createdAt.toIso8601String(),
    'isCurrentUser': isCurrentUser,
    'isAi': isAi,
  };

  factory GroupMessage.fromJson(Map<String, dynamic> json) {
    final senderName = (json['senderName'] as String?) ?? 'Member';
    final senderFirst =
        (json['senderFirstName'] as String?) ?? senderName.split(' ').first;
    final isAi =
        (json['senderIsAi'] as bool?) ??
        (json['isAi'] as bool?) ??
        (senderName.trim().toLowerCase() == 'finishx coach');
    return GroupMessage(
      id: (json['id'] as String?) ?? '',
      groupId: (json['groupId'] as String?) ?? '',
      userId: (json['userId'] as String?) ?? '',
      senderName: senderName,
      senderFirstName: senderFirst,
      senderAvatarUrl: json['senderAvatarUrl'] as String?,
      content: (json['content'] as String?) ?? '',
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      isCurrentUser: (json['isCurrentUser'] as bool?) ?? false,
      isAi: isAi,
    );
  }
}
