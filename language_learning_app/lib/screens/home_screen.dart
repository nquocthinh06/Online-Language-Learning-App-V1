import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/course_service.dart';
import '../models/course.dart';
import '../models/user_model.dart';
import '../services/progress_service.dart';
import 'course/course_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserProgress? _userProgress;
  final _searchController = TextEditingController();
  String _selectedSort = 'newest';
  Map<String, CourseProgress> _courseProgress = {};
  StreamSubscription<void>? _progressSubscription;

  @override
  void initState() {
    super.initState();
    _progressSubscription =
        ProgressService.progressUpdates.listen((_) async {
      await _loadUserProgress();
      await _loadCourseProgress();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCourses();
      _loadUserProgress();
      _loadCourseProgress();
    });
  }

  @override
  void dispose() {
    _progressSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    await context.read<CourseService>().loadCourses(
      search: _searchController.text.trim(),
      sort: _selectedSort,
    );
  }

  Future<void> _loadUserProgress() async {
    final authService = context.read<AuthService>();
    if (authService.isLoggedIn) {
      final progress = await ProgressService.getUserProgress();
      if (mounted) {
        setState(() {
          _userProgress = progress;
        });
      }
    }
  }

  Future<void> _loadCourseProgress() async {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn) return;
    final progress = await ProgressService.getCourseProgress();
    if (mounted) {
      setState(() {
        _courseProgress = progress;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final courseService = context.watch<CourseService>();
    final userName = authService.currentUserName;
    final displayedCourses =
        courseService.courses.isNotEmpty
            ? courseService.courses
            : _getFallbackCourses();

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
          child: RefreshIndicator(
            onRefresh: () async {
              await _loadCourses();
              await _loadUserProgress();
              await _loadCourseProgress();
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Xin chào${userName != null ? ', $userName' : ''}!',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Hôm nay bạn muốn học gì?',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () {
                                // Navigate to notifications
                              },
                              child: Stack(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFF9D4EDD),
                                          Color(0xFF60A5FA),
                                        ],
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.person,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDailyGoalCard(context),
                            const SizedBox(height: 24),
                            _buildQuickStats(context),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Khóa học của bạn',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    setState(() {
                                      _selectedSort = value;
                                    });
                                    await _loadCourses();
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'newest',
                                      child: Text('Mới nhất'),
                                    ),
                                    PopupMenuItem(
                                      value: 'popular',
                                      child: Text('Phổ biến'),
                                    ),
                                    PopupMenuItem(
                                      value: 'rating',
                                      child: Text('Đánh giá cao'),
                                    ),
                                    PopupMenuItem(
                                      value: 'lessons',
                                      child: Text('Nhiều bài học'),
                                    ),
                                    PopupMenuItem(
                                      value: 'level',
                                      child: Text('Mức độ khó'),
                                    ),
                                  ],
                                  child: Row(
                                    children: [
                                      const Icon(Icons.tune, size: 18),
                                      const SizedBox(width: 6),
                                      Text(
                                        _getSortLabel(_selectedSort),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: const Color(0xFF7C3AED),
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Tìm kiếm khóa học',
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: Colors.grey,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade200,
                                    width: 2,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF7C3AED),
                                    width: 2,
                                  ),
                                ),
                                suffixIcon: _searchController.text.isEmpty
                                    ? null
                                    : IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () async {
                                          _searchController.clear();
                                          await _loadCourses();
                                          setState(() {});
                                        },
                                      ),
                              ),
                              onSubmitted: (_) async {
                                await _loadCourses();
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (courseService.isLoading)
                  const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildCourseCard(
                          context,
                          displayedCourses[index],
                        ),
                        childCount: displayedCourses.length,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDailyGoalCard(BuildContext context) {
    final streak = _userProgress?.currentStreak ?? 0;
    final totalMinutes = _userProgress?.totalTimeMinutes ?? 0;
    final goalMinutes = 15;
    final progress = (totalMinutes / goalMinutes).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF4F46E5),
            Color(0xFF7C3AED),
            Color(0xFF4338CA),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mục tiêu hôm nay',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  '$goalMinutes phút học',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        Container(
                          height: 8,
                          width: constraints.maxWidth * progress,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF472B6), Color(0xFFFDE047)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  '$totalMinutes/$goalMinutes phút hoàn thành',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Icon(Icons.local_fire_department,
                    color: Color(0xFFF97316), size: 30),
                const SizedBox(height: 4),
                Text(
                  '$streak',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'ngày',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    final wordsLearned = _userProgress?.wordsLearned ?? 0;
    final totalMinutes = _userProgress?.totalTimeMinutes ?? 0;
    final totalXp = _userProgress?.totalXp ?? 0;

    String timeDisplay;
    if (totalMinutes >= 60) {
      final hours = (totalMinutes / 60).toStringAsFixed(1);
      timeDisplay = '${hours}h';
    } else {
      timeDisplay = '${totalMinutes}m';
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            icon: Icons.book,
            value: '$wordsLearned',
            label: 'Từ đã học',
            gradient: const [Color(0xFF38BDF8), Color(0xFF22D3EE)],
            background: const Color(0xFFEFF6FF),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            icon: Icons.timer,
            value: timeDisplay,
            label: 'Thời gian học',
            gradient: const [Color(0xFF34D399), Color(0xFF10B981)],
            background: const Color(0xFFECFDF3),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            icon: Icons.star,
            value: '$totalXp',
            label: 'Điểm XP',
            gradient: const [Color(0xFFFACC15), Color(0xFFF97316)],
            background: const Color(0xFFFFFBEB),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required List<Color> gradient,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.grey.shade800,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(BuildContext context, Course course) {
    final gradients = [
      const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
      const [Color(0xFFF97316), Color(0xFFEF4444)],
      const [Color(0xFF38BDF8), Color(0xFF06B6D4)],
      const [Color(0xFF10B981), Color(0xFF34D399)],
    ];
    final gradient = gradients[course.id.hashCode % gradients.length];
    final isNetworkImage = course.imageUrl.startsWith('http');
    
    // Get actual progress from database
    final courseProgress = _courseProgress[course.id];
    final completedLessons = courseProgress?.completedLessons ?? 0;
    final totalLessons = courseProgress?.totalLessons ?? course.totalLessons;
    final progress = totalLessons > 0 
        ? (completedLessons / totalLessons).clamp(0.0, 1.0) 
        : 0.0;
    final progressPercent = (progress * 100).round();
    final isCompleted = progressPercent >= 100;
    final hasStarted = progressPercent > 0;

    // Progress bar colors based on completion status
    final progressColor = isCompleted 
        ? const Color(0xFF10B981) // Green for completed
        : gradient.first;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isCompleted 
            ? Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CourseDetailScreen(course: course),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Course Header with Image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: isNetworkImage
                        ? Opacity(
                            opacity: 0.4,
                            child: Image.network(
                              course.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox(),
                            ),
                          )
                        : Center(
                            child: Text(
                              course.imageUrl.isEmpty ? '📚' : course.imageUrl,
                              style: const TextStyle(fontSize: 48),
                            ),
                          ),
                  ),
                ),
                // Completion badge
                if (isCompleted)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Hoàn thành',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        _formatLevel(course.level),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: gradient.first,
                        ),
                      ),
                    ),
                  ),
                // Play button
                Positioned(
                  bottom: -24,
                  left: 20,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      isCompleted ? Icons.replay_rounded : Icons.play_arrow_rounded,
                      color: isCompleted ? const Color(0xFF10B981) : const Color(0xFF7C3AED),
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),
            // Course Content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Rating
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          course.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                            const SizedBox(width: 2),
                            Text(
                              course.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Color(0xFFB45309),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Description
                  Text(
                    course.description,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  // Meta info
                  Row(
                    children: [
                      _buildMetaChip(
                        icon: Icons.person_outline_rounded,
                        label: course.teacherName ?? 'Giảng viên',
                        color: const Color(0xFF6366F1),
                      ),
                      const SizedBox(width: 8),
                      _buildMetaChip(
                        icon: Icons.menu_book_rounded,
                        label: '${course.totalLessons} bài học',
                        color: const Color(0xFF8B5CF6),
                      ),
                    ],
                  ),
                  if (course.tags.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _buildTagChips(course.tags),
                  ],
                  const SizedBox(height: 16),
                  // Progress Section
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCompleted 
                          ? const Color(0xFFECFDF5)
                          : hasStarted 
                              ? const Color(0xFFF5F3FF)
                              : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isCompleted 
                                      ? Icons.emoji_events_rounded
                                      : hasStarted 
                                          ? Icons.trending_up_rounded
                                          : Icons.play_circle_outline_rounded,
                                  color: isCompleted 
                                      ? const Color(0xFF10B981)
                                      : hasStarted 
                                          ? const Color(0xFF7C3AED)
                                          : Colors.grey[500],
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isCompleted 
                                      ? 'Đã hoàn thành khóa học!'
                                      : hasStarted 
                                          ? 'Đang học: $completedLessons/$totalLessons bài'
                                          : 'Chưa bắt đầu',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted 
                                        ? const Color(0xFF059669)
                                        : hasStarted 
                                            ? const Color(0xFF6D28D9)
                                            : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isCompleted 
                                    ? const Color(0xFF10B981)
                                    : hasStarted 
                                        ? const Color(0xFF7C3AED)
                                        : Colors.grey[400],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$progressPercent%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Progress bar with animated gradient
                        Stack(
                          children: [
                            Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            FractionallySizedBox(
                              widthFactor: progress,
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isCompleted 
                                        ? [const Color(0xFF10B981), const Color(0xFF34D399)]
                                        : [progressColor, progressColor.withValues(alpha: 0.7)],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: progress > 0 ? [
                                    BoxShadow(
                                      color: progressColor.withValues(alpha: 0.4),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ] : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Action button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CourseDetailScreen(course: course),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isCompleted 
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF7C3AED),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isCompleted 
                                      ? Icons.replay_rounded
                                      : hasStarted 
                                          ? Icons.play_arrow_rounded
                                          : Icons.rocket_launch_rounded,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isCompleted 
                                      ? 'Học lại'
                                      : hasStarted 
                                          ? 'Tiếp tục học'
                                          : 'Bắt đầu học',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagChips(List<String> tags) {
    final visibleTags = tags.take(2).toList();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: visibleTags.map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            tag,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF4F46E5),
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  double _getCourseProgress(Course course) {
    final stored = _courseProgress[course.id];
    if (stored != null) {
      if (stored.totalLessons > 0) {
        return (stored.completedLessons / stored.totalLessons).clamp(0.0, 1.0);
      }
      return (stored.progressPercent / 100).clamp(0.0, 1.0);
    }
    return 0.0;
  }

  List<Course> _getFallbackCourses() {
    return [
      Course(
        id: 'demo-1',
        title: 'Tiếng Anh Giao Tiếp',
        description: 'Luyện phản xạ giao tiếp tiếng Anh hằng ngày.',
        language: 'English',
        level: 'intermediate',
        imageUrl:
            'https://images.unsplash.com/photo-1543109740-4bdb38fda756?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxlbmdsaXNoJTIwbGFuZ3VhZ2UlMjBib29rfGVufDF8fHx8MTc2ODc3MjY3Mnww&ixlib=rb-4.1.0&q=80&w=1080',
        teacherId: 't1',
        teacherName: 'Giảng viên A',
        totalLessons: 24,
        enrolledCount: 0,
        rating: 4.8,
        createdAt: DateTime.now(),
        tags: const ['giao tiếp'],
      ),
      Course(
        id: 'demo-2',
        title: 'Tiếng Nhật Cơ Bản',
        description: 'Làm quen Hiragana, Katakana và mẫu câu cơ bản.',
        language: 'Japanese',
        level: 'beginner',
        imageUrl:
            'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxqYXBhbmVzZSUyMGN1bHR1cmV8ZW58MXx8fHwxNzY4ODE4NDQxfDA&ixlib=rb-4.1.0&q=80&w=1080',
        teacherId: 't2',
        teacherName: 'Giảng viên B',
        totalLessons: 15,
        enrolledCount: 0,
        rating: 4.7,
        createdAt: DateTime.now(),
        tags: const ['cơ bản'],
      ),
      Course(
        id: 'demo-3',
        title: 'Tiếng Hàn Du Lịch',
        description: 'Giao tiếp tiếng Hàn khi đi du lịch.',
        language: 'Korean',
        level: 'beginner',
        imageUrl:
            'https://images.unsplash.com/photo-1624375308497-2e3bde9879f2?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxrb3JlYW4lMjB0cmFkaXRpb25hbHxlbnwxfHx8fDE3Njg4MDM2ODl8MA&ixlib=rb-4.1.0&q=80&w=1080',
        teacherId: 't3',
        teacherName: 'Giảng viên C',
        totalLessons: 18,
        enrolledCount: 0,
        rating: 4.6,
        createdAt: DateTime.now(),
        tags: const ['du lịch'],
      ),
    ];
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

  String _getSortLabel(String value) {
    switch (value) {
      case 'popular':
        return 'Phổ biến';
      case 'rating':
        return 'Đánh giá cao';
      case 'lessons':
        return 'Nhiều bài học';
      case 'level':
        return 'Mức độ khó';
      case 'newest':
      default:
        return 'Mới nhất';
    }
  }
}
