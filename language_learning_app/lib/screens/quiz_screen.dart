import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/sample_data.dart';
import '../models/course.dart';
import '../services/auth_service.dart';
import '../services/course_service.dart';
import '../services/progress_service.dart';

class QuizScreen extends StatefulWidget {
  final String? courseId;
  final String? courseLanguage;

  const QuizScreen({super.key, this.courseId, this.courseLanguage});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<QuizQuestion> _questions = [];
  bool _isLoadingQuestions = false;
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;
  bool? _isFillBlankCorrect;
  final TextEditingController _fillBlankController = TextEditingController();
  DateTime? _startTime;

  @override
  void initState() {
    super.initState();
    final role = context.read<AuthService>().currentUserRole ?? 'student';
    final isInstructor = role == 'teacher' || role == 'admin';
    if (!isInstructor) {
      if (widget.courseId != null) {
        _isLoadingQuestions = true;
        _loadQuestionsFromCourse();
      } else {
        _questions = SampleData.getQuizQuestionsByCourseOrLanguage(
          courseId: widget.courseId,
          language: widget.courseLanguage,
        );
      }
    }
    _startTime = DateTime.now();
  }

  @override
  void dispose() {
    _fillBlankController.dispose();
    super.dispose();
  }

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
                  'Giảng viên không thực hiện bài kiểm tra.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: const Text('Quay lại'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_isLoadingQuestions) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            'Chưa có câu hỏi cho khóa học này',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }
    if (_currentIndex >= _questions.length) return _buildResultScreen();
    final question = _questions[_currentIndex];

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
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Text(
                        'Kiểm tra',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Câu ${_currentIndex + 1}/${_questions.length}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '$_score điểm',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (_currentIndex + 1) / _questions.length,
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF8B5CF6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _buildQuestionCard(question, _currentIndex + 1),
                    const SizedBox(height: 16),
                    if (question.type == 'fill_blank') ...[
                      TextField(
                        controller: _fillBlankController,
                        enabled: !_answered,
                        decoration: const InputDecoration(
                          hintText: 'Nhập đáp án',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              _answered ? null : () => _submitFillBlank(question),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: const Color(0xFF7C3AED),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text('Xác nhận'),
                        ),
                      ),
                    ] else ...[
                      ...List.generate(
                        question.options.length,
                        (index) => _buildOptionButton(question, index),
                      ),
                    ],
                    if (_answered) ...[
                      const SizedBox(height: 8),
                      _buildFeedbackCard(question),
                    ],
                  ],
                ),
              ),
              if (_answered)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF7C3AED),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _currentIndex < _questions.length - 1
                            ? 'Câu tiếp theo'
                            : 'Xem kết quả',
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton(QuizQuestion question, int index) {
    final isSelected = _selectedAnswer == index;
    final isCorrect = index == question.correctIndex;
    Color? bgColor, borderColor;

    if (_answered) {
      if (isCorrect) {
        bgColor = const Color(0xFFECFDF3);
        borderColor = const Color(0xFF10B981);
      } else if (isSelected && !isCorrect) {
        bgColor = const Color(0xFFFEE2E2);
        borderColor = const Color(0xFFEF4444);
      }
    } else if (isSelected) {
      bgColor = const Color(0xFFEDE9FE);
      borderColor = const Color(0xFF7C3AED);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: _answered ? null : () => _selectAnswer(index),
        borderRadius: BorderRadius.circular(18),
        child: AnimatedScale(
          scale: isSelected ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor ?? Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: borderColor ?? Colors.grey.shade300,
                width: isSelected || (_answered && isCorrect) ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        isSelected || (_answered && isCorrect)
                            ? (borderColor ?? const Color(0xFF7C3AED))
                            : Colors.grey.shade200,
                  ),
                  child: Center(
                    child: Text(
                      String.fromCharCode(65 + index),
                      style: TextStyle(
                        color:
                            isSelected || (_answered && isCorrect)
                                ? Colors.white
                                : Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    question.options[index],
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                if (_answered && isCorrect)
                  const Icon(Icons.check_circle, color: Color(0xFF10B981)),
                if (_answered && isSelected && !isCorrect)
                  const Icon(Icons.cancel, color: Color(0xFFEF4444)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionCard(QuizQuestion question, int number) {
    return Stack(
      children: [
        Positioned(
          top: -32,
          right: -32,
          child: Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFD8B4FE), Color(0xFFFBCFE8)],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -32,
          left: -32,
          child: Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFBFDBFE), Color(0xFFA5F3FC)],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        child: Center(
                          child: Text(
                            '$number',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getQuestionTypeLabel(question.type),
                          style: const TextStyle(
                            color: Color(0xFF2563EB),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.help_outline, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                question.question,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackCard(QuizQuestion question) {
    final isCorrect =
        question.type == 'fill_blank'
            ? (_isFillBlankCorrect ?? false)
            : _selectedAnswer == question.correctIndex;
    final bgGradient = isCorrect
        ? const [Color(0xFFECFDF3), Color(0xFFD1FAE5)]
        : const [Color(0xFFFEE2E2), Color(0xFFFBCFE8)];
    final borderColor =
        isCorrect ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5);
    final title = isCorrect ? '🎉 Chính xác!' : '😞 Chưa đúng!';

    final correctAnswer = question.options.isNotEmpty
        ? question.options[question.correctIndex.clamp(0, question.options.length - 1)]
        : '';

    return AnimatedScale(
      scale: _answered ? 1.0 : 0.98,
      duration: const Duration(milliseconds: 180),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: bgGradient),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isCorrect
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCorrect ? Icons.check : Icons.close,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isCorrect
                          ? const Color(0xFF065F46)
                          : const Color(0xFF991B1B),
                    ),
                  ),
                  if (question.explanation != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      question.explanation!,
                      style: TextStyle(
                        color: isCorrect
                            ? const Color(0xFF047857)
                            : const Color(0xFFB91C1C),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (!isCorrect && correctAnswer.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Đáp án đúng: $correctAnswer',
                      style: const TextStyle(
                        color: Color(0xFF374151),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectAnswer(int index) {
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == _questions[_currentIndex].correctIndex) _score += 10;
    });
  }

  void _nextQuestion() {
    setState(() {
      _currentIndex++;
      _selectedAnswer = null;
      _answered = false;
      _isFillBlankCorrect = null;
      _fillBlankController.clear();
    });
  }

  void _submitFillBlank(QuizQuestion question) {
    final answer = _fillBlankController.text.trim().toLowerCase();
    final correct =
        question.options.isNotEmpty
            ? question.options.first.trim().toLowerCase()
            : '';
    final isCorrect = answer.isNotEmpty && answer == correct;
    setState(() {
      _answered = true;
      _isFillBlankCorrect = isCorrect;
      if (isCorrect) _score += 10;
    });
  }

  Future<void> _saveQuizResult() async {
    final authService = context.read<AuthService>();
    final role = authService.currentUserRole ?? 'student';
    if (role == 'teacher' || role == 'admin') return;
    if (!authService.isLoggedIn) return;

    final timeSpent = DateTime.now().difference(_startTime!).inSeconds;
    await ProgressService.logActivity(
      activityType: 'quiz',
      courseId: widget.courseId,
      score: _score,
      timeSpentSeconds: timeSpent,
    );
  }

  Future<void> _loadQuestionsFromCourse() async {
    final courseId = widget.courseId;
    if (courseId == null) {
      setState(() {
        _isLoadingQuestions = false;
      });
      return;
    }
    final questions =
        await context.read<CourseService>().getQuizQuestions(courseId);
    if (!mounted) return;
    if (questions.isNotEmpty) {
      setState(() {
        _questions = questions;
        _isLoadingQuestions = false;
      });
      return;
    }

    String? fallbackLanguage = widget.courseLanguage;
    if (fallbackLanguage == null || fallbackLanguage.isEmpty) {
      final course = await context.read<CourseService>().getCourseById(courseId);
      fallbackLanguage = course?.language;
    }
    if (fallbackLanguage != null && fallbackLanguage.isNotEmpty) {
      _questions = SampleData.getQuizQuestionsByLanguage(fallbackLanguage);
    }
    if (!mounted) return;
    setState(() {
      _isLoadingQuestions = false;
    });
  }

  String _getQuestionTypeLabel(String type) {
    switch (type) {
      case 'true_false':
        return 'Đúng/Sai';
      case 'fill_blank':
        return 'Điền từ';
      case 'matching':
        return 'Ghép đôi';
      case 'multiple_choice':
      default:
        return 'Trắc nghiệm';
    }
  }

  Widget _buildResultScreen() {
    final totalQuestions = _questions.length;
    final correctAnswers = (_score / 10).floor();
    final scorePercent = ((correctAnswers / totalQuestions) * 100).round();
    final accuracy = scorePercent;
    const previousProgress = 65;
    final progressGain =
        ((correctAnswers / totalQuestions) * 10).round();
    final newProgress = (previousProgress + progressGain).clamp(0, 100);

    String message =
        scorePercent >= 90
            ? 'Xuất sắc!'
            : scorePercent >= 70
            ? 'Tốt lắm!'
            : scorePercent >= 50
            ? 'Khá tốt!'
            : 'Cố gắng lên!';
    String emoji =
        scorePercent >= 90
            ? '🏆'
            : scorePercent >= 70
            ? '🌟'
            : scorePercent >= 50
            ? '👍'
            : '💪';
    final performanceColors =
        scorePercent >= 90
            ? const [Color(0xFFFACC15), Color(0xFFF97316)]
            : scorePercent >= 70
            ? const [Color(0xFF34D399), Color(0xFF10B981)]
            : scorePercent >= 50
            ? const [Color(0xFF38BDF8), Color(0xFF22D3EE)]
            : const [Color(0xFF8B5CF6), Color(0xFFEC4899)];

    // Save result
    _saveQuizResult();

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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: performanceColors),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.emoji_events,
                          color: Colors.white, size: 60),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$emoji $message',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Bài kiểm tra',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: performanceColors),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: scorePercent.toDouble()),
                            duration: const Duration(milliseconds: 800),
                            builder: (context, value, _) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(
                                  fontSize: 52,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),
                          const Text(
                            '/ 100 điểm',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildResultStatCard(
                            icon: Icons.star,
                            title: '$correctAnswers',
                            subtitle: 'Câu đúng',
                            colors: const [
                              Color(0xFF34D399),
                              Color(0xFF10B981),
                            ],
                            background: const Color(0xFFECFDF3),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildResultStatCard(
                            icon: Icons.trending_up,
                            title: '$accuracy%',
                            subtitle: 'Độ chính xác',
                            colors: const [
                              Color(0xFF38BDF8),
                              Color(0xFF22D3EE),
                            ],
                            background: const Color(0xFFE0F2FE),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildResultStatCard(
                            icon: Icons.auto_awesome,
                            title: '+$progressGain%',
                            subtitle: 'Tiến độ',
                            colors: const [
                              Color(0xFF8B5CF6),
                              Color(0xFFEC4899),
                            ],
                            background: const Color(0xFFF5F3FF),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F3FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Tiến độ khóa học',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '$newProgress%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF7C3AED),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: previousProgress.toDouble(),
                                end: newProgress.toDouble(),
                              ),
                              duration: const Duration(milliseconds: 800),
                              builder: (context, value, _) {
                                return LinearProgressIndicator(
                                  value: value / 100,
                                  minHeight: 10,
                                  backgroundColor: Colors.white,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF7C3AED),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            newProgress >= 100
                                ? '🎉 Bạn đã hoàn thành khóa học!'
                                : 'Còn ${100 - newProgress}% để hoàn thành khóa học',
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() {
                              _currentIndex = 0;
                              _score = 0;
                              _selectedAnswer = null;
                              _answered = false;
                              _startTime = DateTime.now();
                            }),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Làm lại'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              foregroundColor: const Color(0xFF7C3AED),
                              side: const BorderSide(
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.home),
                            label: const Text('Về trang chủ'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: const Color(0xFF7C3AED),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultStatCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> colors,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
