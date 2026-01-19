import 'api_service.dart';

class AdminService {
  static Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      final response = await ApiService.get('/admin/users');
      if (response.success && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data as List);
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> createUser({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) async {
    try {
      final response = await ApiService.post('/admin/users', {
        'email': email,
        'password': password,
        'displayName': displayName,
        'role': role,
      });
      return response.success;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> updateUser(
    String userId, {
    String? displayName,
    String? role,
    bool? isLocked,
  }) async {
    try {
      final response = await ApiService.put('/admin/users/$userId', {
        if (displayName != null) 'displayName': displayName,
        if (role != null) 'role': role,
        if (isLocked != null) 'isLocked': isLocked,
      });
      return response.success;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> deleteUser(String userId) async {
    try {
      final response = await ApiService.delete('/admin/users/$userId');
      return response.success;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> getPendingContent() async {
    try {
      final response = await ApiService.get('/admin/content/pending');
      if (response.success && response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
    } catch (_) {}
    return {
      'courses': [],
      'lessons': [],
      'questions': [],
    };
  }

  static Future<bool> approveContent({
    required String type,
    required String id,
  }) async {
    try {
      final response = await ApiService.post('/admin/content/approve', {
        'type': type,
        'id': id,
      });
      return response.success;
    } catch (_) {
      return false;
    }
  }
}
