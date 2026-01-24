/// Trạng thái gửi tin nhắn
enum MessageStatus {
  sending,   // Đang gửi
  sent,      // Đã gửi
  delivered, // Đã nhận
  read,      // Đã đọc
  failed,    // Gửi thất bại
}

/// Loại tin nhắn
enum MessageType {
  text,       // Văn bản
  image,      // Hình ảnh
  audio,      // Âm thanh
  file,       // Tệp đính kèm
  system,     // Tin nhắn hệ thống
  broadcast,  // Tin nhắn phát sóng (teacher only)
}

/// Model tin nhắn chat
class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final MessageType type;
  final String? mediaUrl;
  final String? fileName;
  final int? fileSize;
  final int? audioDuration; // Thời lượng audio (giây)
  final DateTime createdAt;
  final DateTime? updatedAt;
  final MessageStatus status;
  final bool isRead;
  final bool isEdited;
  final bool isDeleted;
  final String? replyToId;      // ID tin nhắn được trả lời
  final String? replyToContent; // Nội dung tin nhắn được trả lời
  final String? replyToSenderId;
  final List<String>? reactions; // Danh sách reactions
  final Map<String, int>? reactionCounts; // Số lượng mỗi reaction
  final String? senderName;     // Tên người gửi (cho broadcast)
  final String? senderRole;     // Vai trò người gửi

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.type = MessageType.text,
    this.mediaUrl,
    this.fileName,
    this.fileSize,
    this.audioDuration,
    required this.createdAt,
    this.updatedAt,
    this.status = MessageStatus.sent,
    this.isRead = false,
    this.isEdited = false,
    this.isDeleted = false,
    this.replyToId,
    this.replyToContent,
    this.replyToSenderId,
    this.reactions,
    this.reactionCounts,
    this.senderName,
    this.senderRole,
  });

  /// Kiểm tra tin nhắn có phải của mình không
  bool isMine(String userId) => senderId == userId;

  /// Kiểm tra có phải tin nhắn hệ thống không
  bool get isSystemMessage => type == MessageType.system;

  /// Kiểm tra có phải tin nhắn broadcast không
  bool get isBroadcast => type == MessageType.broadcast;

  /// Kiểm tra có phải tin nhắn media không
  bool get isMediaMessage => 
      type == MessageType.image || 
      type == MessageType.audio || 
      type == MessageType.file;

  /// Lấy text hiển thị cho loại tin nhắn
  String get typeDisplayText {
    switch (type) {
      case MessageType.image:
        return '📷 Hình ảnh';
      case MessageType.audio:
        return '🎵 Tin nhắn thoại';
      case MessageType.file:
        return '📎 Tệp đính kèm';
      case MessageType.system:
        return '⚙️ Thông báo hệ thống';
      case MessageType.broadcast:
        return '📢 Thông báo';
      default:
        return content;
    }
  }

  /// Format file size
  String get fileSizeFormatted {
    if (fileSize == null) return '';
    if (fileSize! < 1024) return '$fileSize B';
    if (fileSize! < 1024 * 1024) return '${(fileSize! / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Format audio duration
  String get audioDurationFormatted {
    if (audioDuration == null) return '0:00';
    final minutes = audioDuration! ~/ 60;
    final seconds = audioDuration! % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      receiverId: json['receiverId'] ?? '',
      content: json['content'] ?? '',
      type: _parseMessageType(json['type']),
      mediaUrl: json['mediaUrl'],
      fileName: json['fileName'],
      fileSize: json['fileSize'],
      audioDuration: json['audioDuration'],
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.tryParse(json['updatedAt']) 
          : null,
      status: _parseMessageStatus(json['status']),
      isRead: json['isRead'] ?? false,
      isEdited: json['isEdited'] ?? false,
      isDeleted: json['isDeleted'] ?? false,
      replyToId: json['replyToId'],
      replyToContent: json['replyToContent'],
      replyToSenderId: json['replyToSenderId'],
      reactions: json['reactions'] != null 
          ? List<String>.from(json['reactions']) 
          : null,
      reactionCounts: json['reactionCounts'] != null
          ? Map<String, int>.from(json['reactionCounts'])
          : null,
      senderName: json['senderName'],
      senderRole: json['senderRole'],
    );
  }

  static MessageType _parseMessageType(String? type) {
    switch (type) {
      case 'image':
        return MessageType.image;
      case 'audio':
        return MessageType.audio;
      case 'file':
        return MessageType.file;
      case 'system':
        return MessageType.system;
      case 'broadcast':
        return MessageType.broadcast;
      default:
        return MessageType.text;
    }
  }

  static MessageStatus _parseMessageStatus(String? status) {
    switch (status) {
      case 'sending':
        return MessageStatus.sending;
      case 'delivered':
        return MessageStatus.delivered;
      case 'read':
        return MessageStatus.read;
      case 'failed':
        return MessageStatus.failed;
      default:
        return MessageStatus.sent;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'type': type.name,
      'mediaUrl': mediaUrl,
      'fileName': fileName,
      'fileSize': fileSize,
      'audioDuration': audioDuration,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'status': status.name,
      'isRead': isRead,
      'isEdited': isEdited,
      'isDeleted': isDeleted,
      'replyToId': replyToId,
      'replyToContent': replyToContent,
      'replyToSenderId': replyToSenderId,
      'reactions': reactions,
      'reactionCounts': reactionCounts,
      'senderName': senderName,
      'senderRole': senderRole,
    };
  }

  /// Tạo bản copy với các thay đổi
  ChatMessage copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? content,
    MessageType? type,
    String? mediaUrl,
    String? fileName,
    int? fileSize,
    int? audioDuration,
    DateTime? createdAt,
    DateTime? updatedAt,
    MessageStatus? status,
    bool? isRead,
    bool? isEdited,
    bool? isDeleted,
    String? replyToId,
    String? replyToContent,
    String? replyToSenderId,
    List<String>? reactions,
    Map<String, int>? reactionCounts,
    String? senderName,
    String? senderRole,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      type: type ?? this.type,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      audioDuration: audioDuration ?? this.audioDuration,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      isRead: isRead ?? this.isRead,
      isEdited: isEdited ?? this.isEdited,
      isDeleted: isDeleted ?? this.isDeleted,
      replyToId: replyToId ?? this.replyToId,
      replyToContent: replyToContent ?? this.replyToContent,
      replyToSenderId: replyToSenderId ?? this.replyToSenderId,
      reactions: reactions ?? this.reactions,
      reactionCounts: reactionCounts ?? this.reactionCounts,
      senderName: senderName ?? this.senderName,
      senderRole: senderRole ?? this.senderRole,
    );
  }

  /// Tạo tin nhắn tạm thời (optimistic)
  factory ChatMessage.optimistic({
    required String tempId,
    required String senderId,
    required String receiverId,
    required String content,
    MessageType type = MessageType.text,
    String? mediaUrl,
    String? fileName,
    int? fileSize,
    int? audioDuration,
    String? replyToId,
    String? replyToContent,
    String? replyToSenderId,
  }) {
    return ChatMessage(
      id: tempId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      type: type,
      mediaUrl: mediaUrl,
      fileName: fileName,
      fileSize: fileSize,
      audioDuration: audioDuration,
      createdAt: DateTime.now(),
      status: MessageStatus.sending,
      replyToId: replyToId,
      replyToContent: replyToContent,
      replyToSenderId: replyToSenderId,
    );
  }
}
