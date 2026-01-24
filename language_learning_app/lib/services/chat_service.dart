import '../models/chat_contact.dart';
import '../models/chat_message.dart';
import 'api_service.dart';

/// Service quản lý chat với phân quyền đầy đủ
class ChatService {
  // ==================== CONTACTS ====================

  /// Lấy danh sách liên hệ chat
  /// [role] - Lọc theo vai trò: 'teacher', 'student', null (tất cả)
  static Future<List<ChatContact>> getContacts({String? role}) async {
    final query = role != null ? '?role=$role' : '';
    final response = await ApiService.get('/chat/contacts$query');
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatContact.fromJson(item)).toList();
  }

  /// Tìm kiếm liên hệ
  static Future<List<ChatContact>> searchContacts({
    required String query,
    String? role,
  }) async {
    final roleParam = role != null ? '&role=$role' : '';
    final response = await ApiService.get(
      '/chat/contacts/search?q=${Uri.encodeComponent(query)}$roleParam',
    );
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatContact.fromJson(item)).toList();
  }

  /// Lấy tổng số tin nhắn chưa đọc
  static Future<int> getTotalUnreadCount() async {
    final response = await ApiService.get('/chat/unread-count');
    if (!response.success || response.data == null) {
      return 0;
    }
    return response.data['count'] ?? 0;
  }

  // ==================== MESSAGES ====================

  /// Lấy tin nhắn với một người
  /// [partnerId] - ID người chat cùng
  /// [limit] - Số tin nhắn tối đa
  /// [before] - Lấy tin nhắn trước thời điểm này (pagination)
  static Future<List<ChatMessage>> getMessages(
    String partnerId, {
    int limit = 50,
    DateTime? before,
  }) async {
    String query = '?limit=$limit';
    if (before != null) {
      query += '&before=${before.toIso8601String()}';
    }
    final response = await ApiService.get('/chat/messages/$partnerId$query');
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatMessage.fromJson(item)).toList();
  }

  /// Gửi tin nhắn văn bản
  static Future<ChatMessage?> sendMessage({
    required String receiverId,
    required String content,
    String? replyToId,
  }) async {
    final response = await ApiService.post('/chat/messages', {
      'receiverId': receiverId,
      'content': content,
      'type': 'text',
      if (replyToId != null) 'replyToId': replyToId,
    });
    if (!response.success || response.data == null) {
      return null;
    }
    return ChatMessage.fromJson(response.data);
  }

  /// Gửi tin nhắn hình ảnh
  static Future<ChatMessage?> sendImageMessage({
    required String receiverId,
    required String imageUrl,
    String? caption,
  }) async {
    final response = await ApiService.post('/chat/messages', {
      'receiverId': receiverId,
      'content': caption ?? '',
      'type': 'image',
      'mediaUrl': imageUrl,
    });
    if (!response.success || response.data == null) {
      return null;
    }
    return ChatMessage.fromJson(response.data);
  }

  /// Gửi tin nhắn âm thanh
  static Future<ChatMessage?> sendAudioMessage({
    required String receiverId,
    required String audioUrl,
    required int duration,
  }) async {
    final response = await ApiService.post('/chat/messages', {
      'receiverId': receiverId,
      'content': 'Tin nhắn thoại',
      'type': 'audio',
      'mediaUrl': audioUrl,
      'audioDuration': duration,
    });
    if (!response.success || response.data == null) {
      return null;
    }
    return ChatMessage.fromJson(response.data);
  }

  /// Gửi tin nhắn file
  static Future<ChatMessage?> sendFileMessage({
    required String receiverId,
    required String fileUrl,
    required String fileName,
    required int fileSize,
  }) async {
    final response = await ApiService.post('/chat/messages', {
      'receiverId': receiverId,
      'content': fileName,
      'type': 'file',
      'mediaUrl': fileUrl,
      'fileName': fileName,
      'fileSize': fileSize,
    });
    if (!response.success || response.data == null) {
      return null;
    }
    return ChatMessage.fromJson(response.data);
  }

  /// Chỉnh sửa tin nhắn (chỉ chủ tin nhắn)
  static Future<bool> editMessage({
    required String messageId,
    required String newContent,
  }) async {
    final response = await ApiService.put('/chat/messages/$messageId', {
      'content': newContent,
    });
    return response.success;
  }

  /// Xóa tin nhắn (chỉ chủ tin nhắn hoặc admin)
  static Future<bool> deleteMessage(String messageId) async {
    final response = await ApiService.delete('/chat/messages/$messageId');
    return response.success;
  }

  /// Đánh dấu đã đọc
  static Future<void> markRead(String partnerId) async {
    await ApiService.post('/chat/messages/$partnerId/read', {});
  }

  /// Thêm reaction vào tin nhắn
  static Future<bool> addReaction({
    required String messageId,
    required String emoji,
  }) async {
    final response = await ApiService.post(
      '/chat/messages/$messageId/reactions',
      {'emoji': emoji},
    );
    return response.success;
  }

  /// Xóa reaction khỏi tin nhắn
  static Future<bool> removeReaction({
    required String messageId,
    required String emoji,
  }) async {
    final response = await ApiService.delete(
      '/chat/messages/$messageId/reactions/$emoji',
    );
    return response.success;
  }

  // ==================== TEACHER ONLY ====================

  /// [TEACHER] Gửi tin nhắn broadcast đến tất cả học viên của khóa học
  static Future<bool> sendBroadcastMessage({
    required String courseId,
    required String content,
    String? mediaUrl,
    String type = 'text',
  }) async {
    final response = await ApiService.post('/chat/broadcast', {
      'courseId': courseId,
      'content': content,
      'type': type,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
    });
    return response.success;
  }

  /// [TEACHER] Lấy danh sách học viên đang học khóa của mình
  static Future<List<ChatContact>> getMyStudents({String? courseId}) async {
    String query = courseId != null ? '?courseId=$courseId' : '';
    final response = await ApiService.get('/chat/my-students$query');
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatContact.fromJson(item)).toList();
  }

  /// [TEACHER] Lấy thống kê chat
  static Future<Map<String, dynamic>> getChatStatistics() async {
    final response = await ApiService.get('/chat/statistics');
    if (!response.success || response.data == null) {
      return {};
    }
    return response.data as Map<String, dynamic>;
  }

  /// [TEACHER] Xuất lịch sử chat với học viên
  static Future<String?> exportChatHistory(String studentId) async {
    final response = await ApiService.get('/chat/export/$studentId');
    if (!response.success || response.data == null) {
      return null;
    }
    return response.data['downloadUrl'];
  }

  // ==================== STUDENT ONLY ====================

  /// [STUDENT] Lấy danh sách giảng viên của các khóa đang học
  static Future<List<ChatContact>> getMyTeachers() async {
    final response = await ApiService.get('/chat/my-teachers');
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatContact.fromJson(item)).toList();
  }

  /// [STUDENT] Gửi câu hỏi đến giảng viên
  static Future<ChatMessage?> askTeacher({
    required String teacherId,
    required String question,
    String? lessonId,
  }) async {
    final response = await ApiService.post('/chat/ask-teacher', {
      'teacherId': teacherId,
      'content': question,
      if (lessonId != null) 'lessonId': lessonId,
    });
    if (!response.success || response.data == null) {
      return null;
    }
    return ChatMessage.fromJson(response.data);
  }

  // ==================== ADMIN ONLY ====================

  /// [ADMIN] Lấy tất cả cuộc trò chuyện
  static Future<List<Map<String, dynamic>>> getAllConversations({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await ApiService.get(
      '/chat/admin/conversations?page=$page&limit=$limit',
    );
    if (!response.success || response.data == null) {
      return [];
    }
    return List<Map<String, dynamic>>.from(response.data);
  }

  /// [ADMIN] Xem tin nhắn giữa 2 người
  static Future<List<ChatMessage>> getConversationMessages({
    required String user1Id,
    required String user2Id,
    int limit = 50,
  }) async {
    final response = await ApiService.get(
      '/chat/admin/messages?user1=$user1Id&user2=$user2Id&limit=$limit',
    );
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatMessage.fromJson(item)).toList();
  }

  /// [ADMIN] Gửi thông báo hệ thống đến tất cả người dùng
  static Future<bool> sendSystemNotification({
    required String content,
    String? targetRole, // null = tất cả, 'teacher', 'student'
  }) async {
    final response = await ApiService.post('/chat/admin/system-notification', {
      'content': content,
      if (targetRole != null) 'targetRole': targetRole,
    });
    return response.success;
  }

  /// [ADMIN] Xóa toàn bộ cuộc trò chuyện
  static Future<bool> deleteConversation({
    required String user1Id,
    required String user2Id,
  }) async {
    final response = await ApiService.delete(
      '/chat/admin/conversation?user1=$user1Id&user2=$user2Id',
    );
    return response.success;
  }

  // ==================== REALTIME (Optional) ====================

  /// Gửi trạng thái đang gõ
  static Future<void> sendTypingStatus({
    required String partnerId,
    required bool isTyping,
  }) async {
    await ApiService.post('/chat/typing', {
      'partnerId': partnerId,
      'isTyping': isTyping,
    });
  }

  /// Cập nhật trạng thái online
  static Future<void> updateOnlineStatus(bool isOnline) async {
    await ApiService.post('/chat/online-status', {
      'isOnline': isOnline,
    });
  }

  // ==================== MEDIA UPLOAD ====================

  /// Upload hình ảnh
  static Future<String?> uploadImage(String filePath) async {
    final response = await ApiService.uploadFile(
      '/chat/upload/image',
      filePath,
    );
    if (!response.success || response.data == null) {
      return null;
    }
    return response.data['url'];
  }

  /// Upload file âm thanh
  static Future<String?> uploadAudio(String filePath) async {
    final response = await ApiService.uploadFile(
      '/chat/upload/audio',
      filePath,
    );
    if (!response.success || response.data == null) {
      return null;
    }
    return response.data['url'];
  }

  /// Upload file
  static Future<String?> uploadFile(String filePath) async {
    final response = await ApiService.uploadFile(
      '/chat/upload/file',
      filePath,
    );
    if (!response.success || response.data == null) {
      return null;
    }
    return response.data['url'];
  }

  // ==================== SETTINGS ====================

  /// Lấy cài đặt chat
  static Future<Map<String, dynamic>> getChatSettings() async {
    final response = await ApiService.get('/chat/settings');
    if (!response.success || response.data == null) {
      return {};
    }
    return response.data as Map<String, dynamic>;
  }

  /// Cập nhật cài đặt chat
  static Future<bool> updateChatSettings(Map<String, dynamic> settings) async {
    final response = await ApiService.put('/chat/settings', settings);
    return response.success;
  }

  /// Chặn người dùng
  static Future<bool> blockUser(String userId) async {
    final response = await ApiService.post('/chat/block/$userId', {});
    return response.success;
  }

  /// Bỏ chặn người dùng
  static Future<bool> unblockUser(String userId) async {
    final response = await ApiService.delete('/chat/block/$userId');
    return response.success;
  }

  /// Lấy danh sách người bị chặn
  static Future<List<ChatContact>> getBlockedUsers() async {
    final response = await ApiService.get('/chat/blocked');
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatContact.fromJson(item)).toList();
  }

  /// Tắt/bật thông báo với một người
  static Future<bool> muteConversation({
    required String partnerId,
    required bool mute,
    Duration? duration, // null = vĩnh viễn
  }) async {
    final response = await ApiService.post('/chat/mute/$partnerId', {
      'mute': mute,
      if (duration != null) 'duration': duration.inMinutes,
    });
    return response.success;
  }

  /// Ghim cuộc trò chuyện
  static Future<bool> pinConversation({
    required String partnerId,
    required bool pin,
  }) async {
    final response = await ApiService.post('/chat/pin/$partnerId', {
      'pin': pin,
    });
    return response.success;
  }
}
