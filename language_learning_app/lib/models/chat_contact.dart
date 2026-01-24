/// Model liên hệ chat với đầy đủ thông tin
class ChatContact {
  final String id;
  final String displayName;
  final String? photoUrl;
  final String? role;
  final String? email;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastSenderId;
  final String? lastReceiverId;
  final String? lastMessageType; // text, image, audio, file
  final int unreadCount;
  final bool isOnline;
  final DateTime? lastSeenAt;
  final bool isPinned;
  final bool isMuted;
  final DateTime? mutedUntil;
  final bool isBlocked;
  final bool isTyping;
  final String? courseName; // Tên khóa học (nếu là teacher/student)

  ChatContact({
    required this.id,
    required this.displayName,
    this.photoUrl,
    this.role,
    this.email,
    this.lastMessage,
    this.lastMessageAt,
    this.lastSenderId,
    this.lastReceiverId,
    this.lastMessageType,
    this.unreadCount = 0,
    this.isOnline = false,
    this.lastSeenAt,
    this.isPinned = false,
    this.isMuted = false,
    this.mutedUntil,
    this.isBlocked = false,
    this.isTyping = false,
    this.courseName,
  });

  /// Kiểm tra có phải giảng viên không
  bool get isTeacher => role == 'teacher';
  
  /// Kiểm tra có phải học viên không
  bool get isStudent => role == 'student';
  
  /// Kiểm tra có phải admin không
  bool get isAdmin => role == 'admin';

  /// Lấy text hiển thị cho tin nhắn cuối
  String get lastMessageDisplayText {
    if (lastMessage == null || lastMessage!.isEmpty) {
      return 'Bắt đầu cuộc trò chuyện...';
    }
    
    switch (lastMessageType) {
      case 'image':
        return '📷 Hình ảnh';
      case 'audio':
        return '🎵 Tin nhắn thoại';
      case 'file':
        return '📎 Tệp đính kèm';
      case 'broadcast':
        return '📢 Thông báo';
      default:
        return lastMessage!;
    }
  }

  /// Lấy text hiển thị cho thời gian online
  String get onlineStatusText {
    if (isOnline) return 'Đang hoạt động';
    if (lastSeenAt == null) return 'Offline';
    
    final diff = DateTime.now().difference(lastSeenAt!);
    if (diff.inMinutes < 1) return 'Vừa truy cập';
    if (diff.inMinutes < 60) return 'Hoạt động ${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return 'Hoạt động ${diff.inHours} giờ trước';
    if (diff.inDays < 7) return 'Hoạt động ${diff.inDays} ngày trước';
    return 'Offline';
  }

  /// Kiểm tra tắt thông báo còn hiệu lực không
  bool get isCurrentlyMuted {
    if (!isMuted) return false;
    if (mutedUntil == null) return true; // Tắt vĩnh viễn
    return DateTime.now().isBefore(mutedUntil!);
  }

  factory ChatContact.fromJson(Map<String, dynamic> json) {
    final lastMessageAt = json['lastMessageAt'];
    final lastSeenAt = json['lastSeenAt'];
    final mutedUntil = json['mutedUntil'];
    
    return ChatContact(
      id: json['id'] ?? '',
      displayName: json['displayName'] ?? '',
      photoUrl: json['photoUrl'],
      role: json['role'],
      email: json['email'],
      lastMessage: json['lastMessage'],
      lastMessageAt:
          lastMessageAt != null ? DateTime.tryParse(lastMessageAt) : null,
      lastSenderId: json['lastSenderId'],
      lastReceiverId: json['lastReceiverId'],
      lastMessageType: json['lastMessageType'],
      unreadCount: json['unreadCount'] ?? 0,
      isOnline: json['isOnline'] ?? false,
      lastSeenAt: lastSeenAt != null ? DateTime.tryParse(lastSeenAt) : null,
      isPinned: json['isPinned'] ?? false,
      isMuted: json['isMuted'] ?? false,
      mutedUntil: mutedUntil != null ? DateTime.tryParse(mutedUntil) : null,
      isBlocked: json['isBlocked'] ?? false,
      isTyping: json['isTyping'] ?? false,
      courseName: json['courseName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'role': role,
      'email': email,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt?.toIso8601String(),
      'lastSenderId': lastSenderId,
      'lastReceiverId': lastReceiverId,
      'lastMessageType': lastMessageType,
      'unreadCount': unreadCount,
      'isOnline': isOnline,
      'lastSeenAt': lastSeenAt?.toIso8601String(),
      'isPinned': isPinned,
      'isMuted': isMuted,
      'mutedUntil': mutedUntil?.toIso8601String(),
      'isBlocked': isBlocked,
      'isTyping': isTyping,
      'courseName': courseName,
    };
  }

  /// Tạo bản copy với các thay đổi
  ChatContact copyWith({
    String? id,
    String? displayName,
    String? photoUrl,
    String? role,
    String? email,
    String? lastMessage,
    DateTime? lastMessageAt,
    String? lastSenderId,
    String? lastReceiverId,
    String? lastMessageType,
    int? unreadCount,
    bool? isOnline,
    DateTime? lastSeenAt,
    bool? isPinned,
    bool? isMuted,
    DateTime? mutedUntil,
    bool? isBlocked,
    bool? isTyping,
    String? courseName,
  }) {
    return ChatContact(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      email: email ?? this.email,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastSenderId: lastSenderId ?? this.lastSenderId,
      lastReceiverId: lastReceiverId ?? this.lastReceiverId,
      lastMessageType: lastMessageType ?? this.lastMessageType,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
      mutedUntil: mutedUntil ?? this.mutedUntil,
      isBlocked: isBlocked ?? this.isBlocked,
      isTyping: isTyping ?? this.isTyping,
      courseName: courseName ?? this.courseName,
    );
  }
}
