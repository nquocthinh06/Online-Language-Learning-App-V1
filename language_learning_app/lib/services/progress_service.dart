import 'dart:async';

import '../models/user_model.dart';
import 'api_service.dart';

class ProgressService {
  static final StreamController<void> _progressUpdates =
      StreamController<void>.broadcast();

  static Stream<void> get progressUpdates => _progressUpdates.stream;

  static Future<UserProgress?> getUserProgress() async {
    try {
      final response = await ApiService.get('/progress');
      if (response.success && response.data != null) {
        return UserProgress.fromJson(response.data as Map<String, dynamic>);
      }
    } catch (_) {}
    return null;
  }

  static Future<Map<String, CourseProgress>> getCourseProgress() async {
    try {
      final response = await ApiService.get('/progress/courses');
      if (response.success && response.data != null) {
        final items = response.data as List<dynamic>;
        final mapped = <String, CourseProgress>{};
        for (final item in items) {
          final json = item as Map<String, dynamic>;
          final courseId = json['courseId']?.toString() ?? '';
          if (courseId.isEmpty) continue;
          mapped[courseId] = CourseProgress(
            courseId: courseId,
            completedLessons: json['completedLessons'] ?? 0,
            totalLessons: json['totalLessons'] ?? 0,
            progressPercent: (json['progressPercent'] ?? 0.0).toDouble(),
            lastAccessedAt:
                json['lastAccessedAt'] != null
                    ? DateTime.tryParse(json['lastAccessedAt'].toString())
                    : null,
          );
        }
        return mapped;
      }
    } catch (_) {}
    return {};
  }

  static Future<bool> logActivity({
    required String activityType,
    String? courseId,
    String? lessonId,
    int score = 0,
    int timeSpentSeconds = 0,
    int wordsLearned = 0,
  }) async {
    try {
      final normalizedCourseId = _normalizeId(courseId);
      final normalizedLessonId = _normalizeId(lessonId);
      final response = await ApiService.post('/progress/activity', {
        'activityType': activityType,
        if (normalizedCourseId != null) 'courseId': normalizedCourseId,
        if (normalizedLessonId != null) 'lessonId': normalizedLessonId,
        if (score > 0) 'score': score,
        if (timeSpentSeconds > 0) 'timeSpentSeconds': timeSpentSeconds,
        if (wordsLearned > 0) 'wordsLearned': wordsLearned,
      });
      if (response.success) {
        _progressUpdates.add(null);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static String? _normalizeId(String? id) {
    if (id == null || id.isEmpty) return null;
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
    );
    if (!uuidRegex.hasMatch(id)) return null;
    return id;
  }
}
