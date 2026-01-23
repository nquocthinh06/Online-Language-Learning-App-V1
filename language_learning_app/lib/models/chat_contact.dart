class ChatContact {
  final String id;
  final String displayName;
  final String? photoUrl;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastSenderId;
  final String? lastReceiverId;
  final int unreadCount;

  ChatContact({
    required this.id,
    required this.displayName,
    this.photoUrl,
    this.lastMessage,
    this.lastMessageAt,
    this.lastSenderId,
    this.lastReceiverId,
    this.unreadCount = 0,
  });

  factory ChatContact.fromJson(Map<String, dynamic> json) {
    final lastMessageAt = json['lastMessageAt'];
    return ChatContact(
      id: json['id'] ?? '',
      displayName: json['displayName'] ?? '',
      photoUrl: json['photoUrl'],
      lastMessage: json['lastMessage'],
      lastMessageAt:
          lastMessageAt != null ? DateTime.tryParse(lastMessageAt) : null,
      lastSenderId: json['lastSenderId'],
      lastReceiverId: json['lastReceiverId'],
      unreadCount: json['unreadCount'] ?? 0,
    );
  }
}
