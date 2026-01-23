import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/sample_data.dart';
import '../../services/auth_service.dart';
import '../../services/course_service.dart';
import '../quiz_screen.dart';
import 'flashcard_screen.dart';
import 'fill_blank_screen.dart';
import 'listening_screen.dart';

class ExerciseScreen extends StatelessWidget {
  final String lessonId;
  final String lessonTitle;

  const ExerciseScreen({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthService>().currentUserRole ?? 'student';
    final isInstructor = role == 'teacher' || role == 'admin';
    if (isInstructor) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.block, size: 56, color: Color(0xFFEF4444)),
                const SizedBox(height: 16),
                const Text(
                  'Giảng viên không thực hiện bài tập.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Quay lại'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final exercises = SampleData.getExercises()
        .where((e) => e.lessonId == lessonId)
        .toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF3E8FF),
              Color(0xFFE0F2FE),
              Color(0xFFFCE7F3),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.white,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Text(
                        'Bài tập: $lessonTitle',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.school, color: Colors.grey),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildExerciseTypeCard(
                      context,
                      icon: Icons.style,
                      title: 'Flashcards',
                      description: 'Luyện nhớ từ vựng với thẻ ghi nhớ',
                      colors: const [Color(0xFF60A5FA), Color(0xFF3B82F6)],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FlashcardScreen(lessonId: lessonId),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildExerciseTypeCard(
                      context,
                      icon: Icons.quiz,
                      title: 'Trắc nghiệm',
                      description: 'Chọn đáp án đúng',
                      colors: const [Color(0xFF34D399), Color(0xFF10B981)],
                      onTap: () async {
                        final courseId = _getCourseIdForLesson(lessonId);
                        String? courseLanguage;
                        if (courseId != null) {
                          final course =
                              await context.read<CourseService>().getCourseById(
                                    courseId,
                                  );
                          courseLanguage = course?.language;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizScreen(
                              courseId: courseId,
                              courseLanguage: courseLanguage,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildExerciseTypeCard(
                      context,
                      icon: Icons.edit_note,
                      title: 'Điền từ',
                      description: 'Điền từ còn thiếu vào chỗ trống',
                      colors: const [Color(0xFFF59E0B), Color(0xFFF97316)],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FillBlankScreen(lessonId: lessonId),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildExerciseTypeCard(
                      context,
                      icon: Icons.headphones,
                      title: 'Nghe & Trả lời',
                      description: 'Nghe audio và chọn đáp án',
                      colors: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ListeningScreen(lessonId: lessonId),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildExerciseTypeCard(
                      context,
                      icon: Icons.mic,
                      title: 'Luyện nói',
                      description: 'Ghi âm và so sánh phát âm',
                      colors: const [Color(0xFFEF4444), Color(0xFFF43F5E)],
                      onTap: () {
                        // Navigate to speaking exercise
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseTypeCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Color(0xFF7C3AED),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _getCourseIdForLesson(String lessonId) {
    for (final lesson in SampleData.getLessons()) {
      if (lesson.id == lessonId) {
        return lesson.courseId;
      }
    }
    return null;
  }
}
