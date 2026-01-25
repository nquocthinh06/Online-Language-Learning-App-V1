import 'package:flutter/material.dart';
import '../models/course.dart';
import 'api_service.dart';

/// Course service using backend API
class CourseService extends ChangeNotifier {
  List<Course> _courses = [];
  List<Lesson> _lessons = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Course> get courses => _courses;
  List<Lesson> get lessons => _lessons;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all courses from API
  Future<void> loadCourses({
    String? search,
    String? sort,
    String? language,
    String? level,
    bool includeUnpublished = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (sort != null && sort.isNotEmpty) queryParams['sort'] = sort;
      if (language != null && language.isNotEmpty) {
        queryParams['language'] = language;
      }
      if (level != null && level.isNotEmpty) queryParams['level'] = level;
      if (includeUnpublished) {
        queryParams['includeUnpublished'] = 'true';
      }
      final queryString = _buildQueryString(queryParams);
      final response = await ApiService.get('/courses$queryString');

      if (response.success && response.data != null) {
        _courses =
            (response.data as List)
                .map((json) => Course.fromJson(json))
                .toList();
      } else {
        _error = response.message ?? 'Failed to load courses';
        // Use mock data only for unauthenticated demo mode
        _courses = ApiService.isAuthenticated ? [] : _getMockCourses();
      }
    } catch (e) {
      _error = 'Network error: $e';
      // Use mock data only for unauthenticated demo mode
      _courses = ApiService.isAuthenticated ? [] : _getMockCourses();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _buildQueryString(Map<String, String> params) {
    if (params.isEmpty) return '';
    final entries = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    return '?$entries';
  }

  /// Get course by ID
  Future<Course?> getCourseById(String courseId) async {
    try {
      final response = await ApiService.get('/courses/$courseId');

      if (response.success && response.data != null) {
        return Course.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Load lessons for a course
  Future<List<Lesson>> loadLessonsForCourse(
    String courseId, {
    bool includeUnpublished = false,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get(
        '/lessons/course/$courseId${includeUnpublished ? '?includeUnpublished=true' : ''}',
      );

      if (response.success && response.data != null) {
        _lessons =
            (response.data as List)
                .map((json) => Lesson.fromJson(json))
                .toList();
      } else {
        // Use mock data only for unauthenticated demo mode
        _lessons =
            ApiService.isAuthenticated ? [] : _getMockLessons(courseId);
      }
    } catch (e) {
      // Use mock data only for unauthenticated demo mode
      _lessons = ApiService.isAuthenticated ? [] : _getMockLessons(courseId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return _lessons;
  }

  /// Get lesson detail with contents
  Future<Lesson?> getLessonDetail(String lessonId) async {
    try {
      final response = await ApiService.get('/lessons/$lessonId');

      if (response.success && response.data != null) {
        return Lesson.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Create lesson (teacher/admin only)
  Future<bool> createLesson(Lesson lesson) async {
    try {
      final response = await ApiService.post('/lessons', {
        'courseId': lesson.courseId,
        'title': lesson.title,
        'description': lesson.description,
        'type': lesson.type,
        'orderIndex': lesson.orderIndex,
        'durationMinutes': lesson.durationMinutes,
        'videoUrl': lesson.videoUrl,
        'audioUrl': lesson.audioUrl,
        'isPublished': lesson.isPublished,
      });
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Update lesson (teacher/admin only)
  Future<bool> updateLesson(Lesson lesson) async {
    try {
      final response = await ApiService.put('/lessons/${lesson.id}', {
        'title': lesson.title,
        'description': lesson.description,
        'type': lesson.type,
        'orderIndex': lesson.orderIndex,
        'durationMinutes': lesson.durationMinutes,
        'videoUrl': lesson.videoUrl,
        'audioUrl': lesson.audioUrl,
        'isPublished': lesson.isPublished,
      });
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Delete lesson (teacher/admin only)
  Future<bool> deleteLesson(String lessonId) async {
    try {
      final response = await ApiService.delete('/lessons/$lessonId');
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Enroll in a course
  Future<bool> enrollCourse(String userId, String courseId) async {
    try {
      final response = await ApiService.post('/courses/$courseId/enroll', {});
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Get quiz questions
  Future<List<QuizQuestion>> getQuizQuestions(
    String courseId, {
    int limit = 10,
  }) async {
    try {
      final response = await ApiService.get(
        '/lessons/quiz/$courseId?limit=$limit',
      );

      if (response.success && response.data != null) {
        return (response.data as List)
            .map((json) => QuizQuestion.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get all quiz questions for a course (teacher/admin)
  Future<List<QuizQuestion>> getQuizQuestionsForCourse(
    String courseId,
  ) async {
    try {
      final response = await ApiService.get(
        '/lessons/quiz-questions?courseId=$courseId',
      );
      if (response.success && response.data != null) {
        return (response.data as List)
            .map((json) => QuizQuestion.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Create quiz question (teacher/admin)
  /// Returns a map with 'success' and optionally 'message' and 'isPublished'
  Future<Map<String, dynamic>> createQuizQuestion({
    required String courseId,
    String? lessonId,
    required String question,
    required List<String> options,
    required int correctIndex,
    String? explanation,
    String type = 'multiple_choice',
    String difficulty = 'medium',
    bool? isPublished,
  }) async {
    try {
      final response = await ApiService.post('/lessons/quiz-questions', {
        'courseId': courseId,
        if (lessonId != null) 'lessonId': lessonId,
        'question': question,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
        'type': type,
        'difficulty': difficulty,
        if (isPublished != null) 'isPublished': isPublished,
      });
      return {
        'success': response.success,
        'message': response.message,
        'isPublished': response.data?['isPublished'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  /// Update quiz question (teacher/admin)
  Future<bool> updateQuizQuestion({
    required String questionId,
    required String question,
    required List<String> options,
    required int correctIndex,
    String? explanation,
    String type = 'multiple_choice',
    String difficulty = 'medium',
  }) async {
    try {
      final response = await ApiService.put(
        '/lessons/quiz-questions/$questionId',
        {
          'question': question,
          'options': options,
          'correctIndex': correctIndex,
          'explanation': explanation,
          'type': type,
          'difficulty': difficulty,
        },
      );
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Delete quiz question (teacher/admin)
  Future<bool> deleteQuizQuestion(String questionId) async {
    try {
      final response = await ApiService.delete(
        '/lessons/quiz-questions/$questionId',
      );
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Approve quiz question (admin only)
  Future<bool> approveQuizQuestion(String questionId) async {
    try {
      final response = await ApiService.post('/admin/content/approve', {
        'type': 'question',
        'id': questionId,
      });
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Reject quiz question (admin only)
  Future<bool> rejectQuizQuestion(String questionId, {String? reason}) async {
    try {
      final response = await ApiService.post('/admin/content/reject', {
        'type': 'question',
        'id': questionId,
        if (reason != null) 'reason': reason,
      });
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Create a new course (admin/teacher only)
  /// Returns the created course ID if successful, null otherwise
  Future<String?> createCourse(
    Course course, {
    bool includeUnpublished = false,
  }) async {
    try {
      final response = await ApiService.post('/courses', course.toJson());
      if (response.success) {
        await loadCourses(includeUnpublished: includeUnpublished);
        // Return the actual course ID from the backend
        return response.data?['id'] as String?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Update existing course
  Future<bool> updateCourse(
    Course course, {
    bool includeUnpublished = false,
  }) async {
    try {
      final response = await ApiService.put(
        '/courses/${course.id}',
        course.toJson(),
      );
      if (response.success) {
        await loadCourses(includeUnpublished: includeUnpublished);
      }
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Request admin approval for a course (teacher/admin only)
  Future<bool> requestCourseApproval(
    String courseId, {
    String? note,
    bool includeUnpublished = false,
  }) async {
    try {
      final response = await ApiService.post(
        '/courses/$courseId/request-approval',
        {if (note != null && note.isNotEmpty) 'note': note},
      );
      if (response.success) {
        await loadCourses(includeUnpublished: includeUnpublished);
      }
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Delete course
  Future<bool> deleteCourse(String courseId) async {
    try {
      final response = await ApiService.delete('/courses/$courseId');
      if (response.success) {
        _courses.removeWhere((c) => c.id == courseId);
        notifyListeners();
      }
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Approve course (admin only)
  Future<bool> approveCourse(String courseId) async {
    try {
      final response = await ApiService.post('/admin/content/approve', {
        'type': 'course',
        'id': courseId,
      });
      if (response.success) {
        await loadCourses(includeUnpublished: true);
      }
      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Reject course (admin only)
  Future<bool> rejectCourse(String courseId, {String? reason}) async {
    try {
      final response = await ApiService.post('/admin/content/reject', {
        'type': 'course',
        'id': courseId,
        if (reason != null) 'reason': reason,
      });
      if (response.success) {
        await loadCourses(includeUnpublished: true);
      }
      return response.success;
    } catch (e) {
      return false;
    }
  }

  // ==================== MOCK DATA (Fallback) ====================

  List<Course> _getMockCourses() {
    return [
      Course(
        id: 'course_1',
        title: 'Tiếng Anh cơ bản',
        description: 'Khóa học tiếng Anh dành cho người mới bắt đầu.',
        language: 'English',
        level: 'beginner',
        imageUrl: '🇬🇧',
        teacherId: 't1',
        teacherName: 'Nguyễn Văn A',
        totalLessons: 20,
        enrolledCount: 150,
        rating: 4.8,
        isPublished: true,
        createdAt: DateTime.now(),
        tags: ['giao tiếp', 'từ vựng'],
      ),
      Course(
        id: 'course_2',
        title: 'Tiếng Nhật N5',
        description: 'Chuẩn bị cho kỳ thi JLPT N5.',
        language: 'Japanese',
        level: 'beginner',
        imageUrl: '🇯🇵',
        teacherId: 't2',
        teacherName: 'Trần Thị B',
        totalLessons: 25,
        enrolledCount: 200,
        rating: 4.9,
        isPublished: true,
        createdAt: DateTime.now(),
        tags: ['JLPT', 'N5'],
      ),
    ];
  }

  List<Lesson> _getMockLessons(String courseId) {
    return [
      Lesson(
        id: 'lesson_1',
        courseId: courseId,
        title: 'Chào hỏi cơ bản',
        description: 'Học cách chào hỏi',
        type: 'vocabulary',
        orderIndex: 1,
        durationMinutes: 15,
        contents: [
          LessonContent(
            id: 'c1',
            word: 'Hello',
            translation: 'Xin chào',
            pronunciation: '/həˈloʊ/',
            example: 'Hello, how are you?',
            exampleTranslation: 'Xin chào, bạn khỏe không?',
          ),
        ],
      ),
    ];
  }
}
