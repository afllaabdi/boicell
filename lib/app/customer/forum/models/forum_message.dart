class ForumMessage {
  final String id;
  final String userId;
  final String userName;
  final String message;
  final DateTime createdAt;
  final String status;
  final String? avatarUrl;

  ForumMessage({
    required this.id,
    required this.userId,
    required this.userName,
    required this.message,
    required this.createdAt,
    required this.status,
    this.avatarUrl,
  });

  factory ForumMessage.fromJson(Map<String, dynamic> json) {
    return ForumMessage(
      id: json['id'].toString(),
      userId: json['user_id'],
      userName: json['user_name'] ?? 'User',
      message: json['message'],
      createdAt: DateTime.parse(json['created_at']),
      status: json['status'] ?? 'sent',
      avatarUrl: json['avatar_url'],
    );
  }

  /// 🔥 FIX ERROR: copyWith
  ForumMessage copyWith({
    String? status,
  }) {
    return ForumMessage(
      id: id,
      userId: userId,
      userName: userName,
      message: message,
      createdAt: createdAt,
      status: status ?? this.status,
      avatarUrl: avatarUrl,
    );
  }
}
