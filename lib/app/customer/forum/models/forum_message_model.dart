class ForumMessage {
  final String id;
  final String userId;
  final String userName;
  final String message;
  final DateTime createdAt;
  final String status; // sending | sent | delivered | read | failed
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

  /// ✅ INI YANG MEMPERBAIKI ERROR
  ForumMessage copyWith({
    String? id,
    String? userId,
    String? userName,
    String? message,
    DateTime? createdAt,
    String? status,
    String? avatarUrl,
  }) {
    return ForumMessage(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
