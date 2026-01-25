import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/course_service.dart';
import '../../services/progress_service.dart';
import '../lesson_detail_screen.dart';
import '../quiz_screen.dart';
import '../chat/chat_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  bool _isLoading = false;
  List<Lesson> _lessons = [];
  CourseProgress? _courseProgress;
  UserProgress? _userProgress;
  Set<String> _completedLessonIds = {};
  StreamSubscription<void>? _progressSubscription;

  // Design constants matching app design system
  static const _primaryPurple = Color(0xFF7C3AED);
  static const _gradientPurple = Color(0xFF8B5CF6);
  static const _gradientPink = Color(0xFFEC4899);
  static const _gradientBlue = Color(0xFF60A5FA);
  static const _indigoDark = Color(0xFF4F46E5);

  @override
  void initState() {
    super.initState();
    _progressSubscription = ProgressService.progressUpdates.listen((_) {
      _loadProgress();
    });
    _loadLessons();
    _loadProgress();
  }

  @override
  void dispose() {
    _progressSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn) return;
    
    final courseProgressMap = await ProgressService.getCourseProgress();
    final userProgress = await ProgressService.getUserProgress();
    
    if (!mounted) return;
    setState(() {
      _courseProgress = courseProgressMap[widget.course.id];
      _userProgress = userProgress;
      // Track completed lessons based on completed count
      if (_courseProgress != null && _lessons.isNotEmpty) {
        _completedLessonIds = _lessons
            .take(_courseProgress!.completedLessons)
            .map((l) => l.id)
            .toSet();
      }
    });
  }

  Future<void> _loadLessons() async {
    setState(() => _isLoading = true);
    final authService = context.read<AuthService>();
    final includeUnpublished =
        authService.currentUserRole == 'teacher' ||
        authService.currentUserRole == 'admin';
    final lessons = await context.read<CourseService>().loadLessonsForCourse(
          widget.course.id,
          includeUnpublished: includeUnpublished,
        );
    if (!mounted) return;
    setState(() {
      _lessons = lessons;
      _isLoading = false;
      // Update completed lessons set after loading lessons
      if (_courseProgress != null) {
        _completedLessonIds = lessons
            .take(_courseProgress!.completedLessons)
            .map((l) => l.id)
            .toSet();
      }
    });
  }

  Future<void> _openLessonDetail(Lesson lesson) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final detail =
        await context.read<CourseService>().getLessonDetail(lesson.id);
    if (!mounted) return;
    Navigator.pop(context);

    if (detail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tải được nội dung bài học.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LessonDetailScreen(lesson: detail)),
    );
  }

  List<Color> _getCourseGradient() {
    final gradients = [
      const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
      const [Color(0xFFF97316), Color(0xFFEF4444)],
      const [Color(0xFF38BDF8), Color(0xFF06B6D4)],
      const [Color(0xFF4F46E5), Color(0xFF7C3AED)],
      const [Color(0xFF10B981), Color(0xFF34D399)],
    ];
    return gradients[widget.course.id.hashCode % gradients.length];
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthService>().currentUserRole ?? 'student';
    final isInstructor = role == 'teacher' || role == 'admin';
    final course = widget.course;
    final isNetworkImage = course.imageUrl.startsWith('http');
    final gradient = _getCourseGradient();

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
          top: false,
          child: CustomScrollView(
            slivers: [
              // Custom Header with image/gradient
              SliverToBoxAdapter(
                child: _buildHeader(context, course, gradient, isNetworkImage),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Course info chips
                      Row(
                        children: [
                          _buildInfoChip(
                            Icons.signal_cellular_alt,
                            _formatLevel(course.level),
                            const Color(0xFFEDE9FE),
                            _primaryPurple,
                          ),
                          const SizedBox(width: 8),
                          _buildInfoChip(
                            Icons.book,
                            '${course.totalLessons} bài',
                            const Color(0xFFEFF6FF),
                            const Color(0xFF3B82F6),
                          ),
                          const SizedBox(width: 8),
                          _buildInfoChip(
                            Icons.people,
                            '${course.enrolledCount}',
                            const Color(0xFFECFDF5),
                            const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 8),
                          _buildInfoChip(
                            Icons.star,
                            course.rating.toStringAsFixed(1),
                            const Color(0xFFFEF3C7),
                            const Color(0xFFF59E0B),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Description
                      Text(
                        course.description,
                        style: TextStyle(
                          color: Colors.grey[700],
                          height: 1.5,
                          fontSize: 14,
                        ),
                      ),

                      // Tags
                      if (course.tags.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: course.tags.map((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF2FF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '#$tag',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF4F46E5),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Instructor warning
                      if (isInstructor)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFFFEF3C7).withValues(alpha: 0.8),
                                const Color(0xFFFDE68A).withValues(alpha: 0.5),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFFDE68A),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B)
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.info_outline,
                                  color: Color(0xFF92400E),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Tài khoản giảng viên không thực hiện học và làm bài.',
                                  style: TextStyle(
                                    color: Color(0xFF92400E),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (isInstructor) const SizedBox(height: 20),

                      // Teacher info card
                      _buildTeacherCard(context, course, isInstructor),

                      const SizedBox(height: 20),

                      if (!isInstructor) ...[
                        // Progress card
                        _buildProgressCard(context, course),
                        const SizedBox(height: 20),

                        // Quiz button
                        _buildQuizButton(context, course),
                        const SizedBox(height: 24),
                      ],

                      // Lessons header
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: gradient),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Danh sách bài học',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${_lessons.length} bài',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Lessons list
              if (_isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (_lessons.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Chưa có bài học cho khóa học này.',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildLessonItem(
                        context,
                        _lessons[index],
                        index,
                        isInstructor,
                      ),
                      childCount: _lessons.length,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          isInstructor
              ? null
              : _buildBottomButton(),
    );
  }

  Widget _buildBottomButton() {
    final completedCount = _courseProgress?.completedLessons ?? 0;
    final totalLessons = _courseProgress?.totalLessons ?? widget.course.totalLessons;
    final isCompleted = completedCount >= totalLessons && totalLessons > 0;
    final hasStarted = completedCount > 0;
    
    // Find the next lesson to continue
    final nextLessonIndex = completedCount < _lessons.length ? completedCount : 0;
    final nextLesson = _lessons.isNotEmpty ? _lessons[nextLessonIndex] : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isCompleted 
                  ? [const Color(0xFF10B981), const Color(0xFF34D399)]
                  : [const Color(0xFF7C3AED), const Color(0xFF8B5CF6)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (isCompleted 
                    ? const Color(0xFF10B981) 
                    : _primaryPurple).withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _lessons.isEmpty || nextLesson == null
                  ? null
                  : () => _openLessonDetail(nextLesson),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isCompleted 
                          ? Icons.replay_rounded
                          : hasStarted 
                              ? Icons.play_arrow_rounded
                              : Icons.rocket_launch_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isCompleted 
                          ? 'Học lại từ đầu'
                          : hasStarted 
                              ? 'Tiếp tục học (Bài ${nextLessonIndex + 1})'
                              : 'Bắt đầu học',
                      style: TextStyle(
                        color: _lessons.isEmpty
                            ? Colors.white60
                            : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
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

  Widget _buildHeader(
    BuildContext context,
    Course course,
    List<Color> gradient,
    bool isNetworkImage,
  ) {
    return Stack(
      children: [
        // Background image/gradient
        Container(
          height: 280,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // Network image if available
              if (isNetworkImage)
                Positioned.fill(
                  child: Image.network(
                    course.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox.shrink();
                    },
                  ),
                ),

              // Gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        gradient[0].withValues(alpha: 0.85),
                        gradient[1].withValues(alpha: 0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // Decorative elements
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
              Positioned(
                bottom: -30,
                left: -30,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),

              // Course emoji/icon
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: Text(
                      _getLanguageEmoji(course.language),
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Top bar with back button
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 12,
          right: 12,
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.bookmark_border, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.share_outlined, color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        // Title overlay at bottom
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.6),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    course.language,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  course.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTeacherCard(
    BuildContext context,
    Course course,
    bool isInstructor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF60A5FA)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text('👨‍🏫', style: TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.teacherName ?? 'Giáo viên',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Giảng viên ${course.language}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: isInstructor || (course.teacherId?.isEmpty ?? true)
                  ? null
                  : const LinearGradient(
                      colors: [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
                    ),
              color: isInstructor || (course.teacherId?.isEmpty ?? true)
                  ? Colors.grey[200]
                  : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isInstructor || (course.teacherId?.isEmpty ?? true)
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              partnerId: course.teacherId!,
                              partnerName: course.teacherName ?? 'Giảng viên',
                            ),
                          ),
                        );
                      },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 16,
                        color: isInstructor || (course.teacherId?.isEmpty ?? true)
                            ? Colors.grey
                            : Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Nhắn tin',
                        style: TextStyle(
                          color: isInstructor ||
                                  (course.teacherId?.isEmpty ?? true)
                              ? Colors.grey
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context, Course course) {
    // Use actual progress from database
    final completedLessons = _courseProgress?.completedLessons ?? 0;
    final totalLessons = _courseProgress?.totalLessons ?? course.totalLessons;
    final progress = totalLessons > 0 
        ? (completedLessons / totalLessons).clamp(0.0, 1.0) 
        : 0.0;
    final progressPercent = (progress * 100).round();
    final isCompleted = progressPercent >= 100;
    final hasStarted = progressPercent > 0;
    final streak = _userProgress?.currentStreak ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isCompleted 
            ? Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isCompleted 
                            ? [const Color(0xFF10B981), const Color(0xFF34D399)]
                            : [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isCompleted 
                          ? Icons.emoji_events_rounded
                          : hasStarted 
                              ? Icons.trending_up_rounded
                              : Icons.play_circle_outline_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCompleted 
                            ? 'Hoàn thành!' 
                            : hasStarted 
                                ? 'Tiến độ học' 
                                : 'Chưa bắt đầu',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isCompleted ? const Color(0xFF059669) : Colors.black87,
                        ),
                      ),
                      if (isCompleted)
                        const Text(
                          'Xuất sắc! Bạn đã hoàn thành khóa học',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF059669),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isCompleted 
                        ? [const Color(0xFF10B981), const Color(0xFF34D399)]
                        : hasStarted
                            ? [const Color(0xFF7C3AED), const Color(0xFF8B5CF6)]
                            : [Colors.grey.shade400, Colors.grey.shade500],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (isCompleted 
                          ? const Color(0xFF10B981) 
                          : _primaryPurple).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '$progressPercent%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Progress bar
          Stack(
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    height: 12,
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isCompleted 
                            ? [const Color(0xFF10B981), const Color(0xFF34D399)]
                            : [const Color(0xFF8B5CF6), const Color(0xFFEC4899)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: progress > 0 ? [
                        BoxShadow(
                          color: (isCompleted 
                              ? const Color(0xFF10B981)
                              : const Color(0xFF8B5CF6)).withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ] : null,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Stats row
          Row(
            children: [
              Expanded(
                child: _buildProgressStat(
                  icon: Icons.check_circle_rounded,
                  iconColor: const Color(0xFF10B981),
                  label: 'Bài đã học',
                  value: '$completedLessons/$totalLessons',
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.grey.shade200,
              ),
              Expanded(
                child: _buildProgressStat(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFF97316),
                  label: 'Chuỗi ngày',
                  value: '$streak ngày',
                ),
              ),
              if (isCompleted) ...[
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey.shade200,
                ),
                Expanded(
                  child: _buildProgressStat(
                    icon: Icons.workspace_premium_rounded,
                    iconColor: const Color(0xFFEAB308),
                    label: 'Trạng thái',
                    value: 'Hoàn tất',
                    valueColor: const Color(0xFF059669),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStat({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: valueColor ?? Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildQuizButton(BuildContext context, Course course) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryPurple.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuizScreen(
                  courseId: course.id,
                  courseLanguage: course.language,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.quiz_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Làm bài kiểm tra',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(
    IconData icon,
    String label,
    Color bgColor,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: iconColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonItem(
    BuildContext context,
    Lesson lesson,
    int index,
    bool isInstructor,
  ) {
    final completedCount = _courseProgress?.completedLessons ?? 0;
    final isCompleted = index < completedCount;
    final isCurrent = index == completedCount && index < _lessons.length;
    // Don't lock any lessons - let users learn at their own pace
    final isLocked = false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isCurrent
            ? Border.all(color: _primaryPurple, width: 2)
            : Border.all(
                color: isCompleted
                    ? const Color(0xFF10B981).withValues(alpha: 0.3)
                    : Colors.grey.shade200,
              ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLocked || isInstructor
              ? null
              : () => _openLessonDetail(lesson),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Index/Status indicator
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: isCompleted
                        ? const LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF34D399)],
                          )
                        : isLocked
                            ? null
                            : isCurrent
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF7C3AED),
                                      Color(0xFF8B5CF6)
                                    ],
                                  )
                                : null,
                    color: isLocked
                        ? Colors.grey.shade200
                        : isCompleted || isCurrent
                            ? null
                            : const Color(0xFFEDE9FE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 22)
                        : isLocked
                            ? Icon(Icons.lock, color: Colors.grey[400], size: 20)
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isCurrent
                                      ? Colors.white
                                      : _primaryPurple,
                                ),
                              ),
                  ),
                ),
                const SizedBox(width: 14),

                // Lesson info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              lesson.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isLocked ? Colors.grey : Colors.black87,
                              ),
                            ),
                          ),
                          if (isCurrent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDE9FE),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Đang học',
                                style: TextStyle(
                                  color: Color(0xFF7C3AED),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _buildLessonMeta(
                            Icons.timer_outlined,
                            '${lesson.durationMinutes} phút',
                            isLocked,
                          ),
                          const SizedBox(width: 12),
                          _buildLessonMeta(
                            _getLessonTypeIcon(lesson.type),
                            _getLessonTypeLabel(lesson.type),
                            isLocked,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Play button
                if (!isLocked)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: isCompleted
                          ? const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF34D399)],
                            )
                          : const LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
                            ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (isCompleted
                                  ? const Color(0xFF10B981)
                                  : _primaryPurple)
                              .withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      isCompleted ? Icons.replay : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLessonMeta(IconData icon, String label, bool isLocked) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: isLocked ? Colors.grey[400] : Colors.grey[500],
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: isLocked ? Colors.grey[400] : Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  String _formatLevel(String? level) {
    switch (level) {
      case 'beginner':
        return 'Sơ cấp';
      case 'intermediate':
        return 'Trung cấp';
      case 'advanced':
        return 'Nâng cao';
      default:
        return level?.isNotEmpty == true ? level! : 'Sơ cấp';
    }
  }

  String _getLanguageEmoji(String language) {
    switch (language.toLowerCase()) {
      case 'english':
        return '🇬🇧';
      case 'japanese':
        return '🇯🇵';
      case 'korean':
        return '🇰🇷';
      case 'chinese':
        return '🇨🇳';
      case 'french':
        return '🇫🇷';
      case 'spanish':
        return '🇪🇸';
      case 'german':
        return '🇩🇪';
      default:
        return '📚';
    }
  }

  IconData _getLessonTypeIcon(String type) {
    switch (type) {
      case 'vocabulary':
        return Icons.abc;
      case 'grammar':
        return Icons.menu_book;
      case 'listening':
        return Icons.headphones;
      case 'speaking':
        return Icons.mic;
      default:
        return Icons.book;
    }
  }

  String _getLessonTypeLabel(String type) {
    switch (type) {
      case 'vocabulary':
        return 'Từ vựng';
      case 'grammar':
        return 'Ngữ pháp';
      case 'listening':
        return 'Nghe';
      case 'speaking':
        return 'Nói';
      default:
        return 'Bài học';
    }
  }
}
