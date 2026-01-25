import 'api_service.dart';

class AdminService {
  /// Get dashboard statistics from database
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await ApiService.get('/admin/stats');
      if (response.success && response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
    } catch (_) {}
    // Return empty stats if failed
    return {
      'totalStudents': 0,
      'totalCourses': 0,
      'totalLessons': 0,
      'totalTeachers': 0,
      'totalQuizQuestions': 0,
      'pendingApprovals': 0,
      'averageCompletionRate': 0.0,
    };
  }

  /// Get student analytics stats
  static Future<Map<String, dynamic>> getAnalyticsStats({
    String period = 'today',
  }) async {
    try {
      final response = await ApiService.get('/admin/analytics/stats?period=$period');
      if (response.success && response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
    } catch (_) {}
    return {
      'newStudents': {'value': 0, 'change': 0},
      'activeUsers': {'value': 0, 'change': 0},
      'lessonsCompleted': {'value': 0, 'change': 0},
      'avgStudyTime': {'value': 0, 'change': 0},
    };
  }

  /// Get activity chart data
  static Future<List<Map<String, dynamic>>> getActivityChart({
    String period = '7days',
  }) async {
    try {
      final response = await ApiService.get('/admin/analytics/chart?period=$period');
      if (response.success && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data as List);
      }
    } catch (_) {}
    return [];
  }

  /// Get popular courses
  static Future<List<Map<String, dynamic>>> getPopularCourses({
    int limit = 5,
  }) async {
    try {
      final response = await ApiService.get('/admin/analytics/popular-courses?limit=$limit');
      if (response.success && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data as List);
      }
    } catch (_) {}
    return [];
  }

  /// Get recent activities
  static Future<List<Map<String, dynamic>>> getRecentActivities({
    int limit = 10,
  }) async {
    try {
      final response = await ApiService.get('/admin/analytics/recent-activities?limit=$limit');
      if (response.success && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data as List);
      }
    } catch (_) {}
    return [];
  }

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

  static Future<bool> rejectContent({
    required String type,
    required String id,
    String? reason,
  }) async {
    try {
      final response = await ApiService.post('/admin/content/reject', {
        'type': type,
        'id': id,
        if (reason != null) 'reason': reason,
      });
      return response.success;
    } catch (_) {
      return false;
    }
  }

  /// Get all courses for admin (including unpublished)
  static Future<List<Map<String, dynamic>>> getAllCourses() async {
    try {
      final response = await ApiService.get('/admin/courses');
      if (response.success && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data as List);
      }
    } catch (_) {}
    return [];
  }
}
