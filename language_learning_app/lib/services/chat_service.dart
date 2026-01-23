import '../models/chat_contact.dart';
import '../models/chat_message.dart';
import 'api_service.dart';

class ChatService {
  static Future<List<ChatContact>> getContacts({String? role}) async {
    final query = role != null ? '?role=$role' : '';
    final response = await ApiService.get('/chat/contacts$query');
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatContact.fromJson(item)).toList();
  }

  static Future<List<ChatMessage>> getMessages(
    String partnerId, {
    int limit = 50,
  }) async {
    final response = await ApiService.get(
      '/chat/messages/$partnerId?limit=$limit',
    );
    if (!response.success || response.data == null) {
      return [];
    }
    final data = response.data as List<dynamic>;
    return data.map((item) => ChatMessage.fromJson(item)).toList();
  }

  static Future<ChatMessage?> sendMessage({
    required String receiverId,
    required String content,
    String type = 'text',
    String? mediaUrl,
  }) async {
    final response = await ApiService.post('/chat/messages', {
      'receiverId': receiverId,
      'content': content,
      'type': type,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
    });
    if (!response.success || response.data == null) {
      return null;
    }
    return ChatMessage.fromJson(response.data);
  }

  static Future<void> markRead(String partnerId) async {
    await ApiService.post('/chat/messages/$partnerId/read', {});
  }
}
