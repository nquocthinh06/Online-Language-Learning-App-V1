import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/course_service.dart';
import '../../models/course.dart';
import 'lesson_management_screen.dart';
import 'quiz_question_management_screen.dart';

class CourseManagementScreen extends StatefulWidget {
  const CourseManagementScreen({super.key});

  @override
  State<CourseManagementScreen> createState() => _CourseManagementScreenState();
}

class _CourseManagementScreenState extends State<CourseManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseService>().loadCourses(includeUnpublished: true);
    });
  }

  /// Fallback courses khi API không trả về dữ liệu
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
        enrolledCount: 150,
        rating: 4.8,
        isPublished: true,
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
        enrolledCount: 200,
        rating: 4.7,
        isPublished: true,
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
        enrolledCount: 120,
        rating: 4.6,
        isPublished: true,
        createdAt: DateTime.now(),
        tags: const ['du lịch'],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final courseService = context.watch<CourseService>();
    final role = context.watch<AuthService>().currentUserRole ?? 'student';
    final isTeacher = role == 'teacher';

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
              // Header
              _buildHeader(context, isTeacher),
              // Content
              Expanded(
                child: courseService.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: () => courseService.loadCourses(
                          includeUnpublished: true,
                        ),
                        child: Builder(
                          builder: (context) {
                            final displayedCourses = courseService.courses.isNotEmpty
                                ? courseService.courses
                                : _getFallbackCourses();
                            return displayedCourses.isEmpty
                                ? _buildEmptyState(context, isTeacher)
                                : _buildCourseList(context, displayedCourses, isTeacher);
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddCourse(context),
        backgroundColor: const Color(0xFF7C3AED),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Tạo khóa học',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isTeacher) {
    final isAdmin = context.watch<AuthService>().currentUserRole == 'admin';
    
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Back button for admin
              if (isAdmin) ...[
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFF9D4EDD)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTeacher ? 'Khóa học của tôi' : 'Quản lý khóa học',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isTeacher
                          ? 'Tạo và quản lý các khóa học của bạn'
                          : 'Quản lý tất cả khóa học trong hệ thống',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Stats row
          _buildQuickStats(context),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    final courseService = context.watch<CourseService>();
    final courses = courseService.courses;
    final publishedCount = courses.where((c) => c.isPublished).length;
    final pendingCount = courses.where((c) => c.approvalStatus == 'pending').length;
    final draftCount = courses.where((c) => !c.isPublished && c.approvalStatus != 'pending').length;

    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            icon: Icons.check_circle,
            label: 'Đã xuất bản',
            value: '$publishedCount',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            icon: Icons.pending,
            label: 'Chờ duyệt',
            value: '$pendingCount',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            icon: Icons.edit_note,
            label: 'Bản nháp',
            value: '$draftCount',
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isTeacher) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 60),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.menu_book_outlined,
                  color: const Color(0xFF7C3AED),
                  size: 56,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                isTeacher
                    ? 'Bạn chưa tạo khóa học nào'
                    : 'Chưa có khóa học nào',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isTeacher
                    ? 'Hãy bắt đầu tạo khóa học đầu tiên của bạn để chia sẻ kiến thức với học viên!'
                    : 'Chưa có khóa học nào trong hệ thống.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              if (isTeacher)
                FilledButton.icon(
                  onPressed: () => _navigateToAddCourse(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Tạo khóa học mới'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCourseList(BuildContext context, List<Course> courses, bool isTeacher) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        return _buildCourseCard(context, course, isTeacher);
      },
    );
  }

  Widget _buildCourseCard(BuildContext context, Course course, bool isTeacher) {
    final isAdmin = context.watch<AuthService>().currentUserRole == 'admin';
    final gradients = [
      const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
      const [Color(0xFFF97316), Color(0xFFEF4444)],
      const [Color(0xFF38BDF8), Color(0xFF06B6D4)],
      const [Color(0xFF10B981), Color(0xFF14B8A6)],
    ];
    final gradient = gradients[course.id.hashCode % gradients.length];
    final isNetworkImage = course.imageUrl.startsWith('http');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showCourseDetailSheet(context, course, isTeacher),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Course image and badge
            Stack(
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradient),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Center(
                    child: isNetworkImage
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                            child: Image.network(
                              course.imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 120,
                              errorBuilder: (_, __, ___) => Text(
                                course.imageUrl.isEmpty ? '📚' : course.imageUrl,
                                style: const TextStyle(fontSize: 48),
                              ),
                            ),
                          )
                        : Text(
                            course.imageUrl.isEmpty ? '📚' : course.imageUrl,
                            style: const TextStyle(fontSize: 48),
                          ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _buildStatusBadge(course),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: _buildLevelBadge(course.level),
                ),
              ],
            ),
            // Course info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Show teacher name for admin
                  if (isAdmin && course.teacherName != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person, size: 14, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(
                          'GV: ${course.teacherName}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    course.description,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildInfoChip(Icons.language, course.language),
                      const SizedBox(width: 8),
                      _buildInfoChip(Icons.menu_book, '${course.totalLessons} bài'),
                      const SizedBox(width: 8),
                      _buildInfoChip(Icons.people, '${course.enrolledCount}'),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            course.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _navigateToLessons(context, course),
                          icon: const Icon(Icons.list, size: 18),
                          label: const Text('Bài học'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF7C3AED),
                            side: const BorderSide(color: Color(0xFF7C3AED)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _navigateToQuiz(context, course),
                          icon: const Icon(Icons.quiz, size: 18),
                          label: const Text('Câu hỏi'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFF97316),
                            side: const BorderSide(color: Color(0xFFF97316)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert),
                        onSelected: (value) => _handleCourseAction(context, value, course, isTeacher),
                        itemBuilder: (context) => _buildMenuItems(course, isTeacher),
                      ),
                    ],
                  ),
                  // Admin: Quick approve button for pending courses
                  if (isAdmin && course.approvalStatus == 'pending') ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _approveCourse(context, course),
                        icon: const Icon(Icons.check),
                        label: const Text('Phê duyệt khóa học'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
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
  
  Future<void> _approveCourse(BuildContext context, Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.verified, color: Colors.green),
            SizedBox(width: 12),
            Text('Xác nhận phê duyệt'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn có chắc muốn phê duyệt khóa học:'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    course.imageUrl.isEmpty ? '📚' : course.imageUrl,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (course.teacherName != null)
                          Text(
                            'GV: ${course.teacherName}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.check),
            label: const Text('Phê duyệt'),
            style: FilledButton.styleFrom(backgroundColor: Colors.green),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      // Call approve API
      final success = await context.read<CourseService>().approveCourse(course.id);
      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã phê duyệt khóa học thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Phê duyệt thất bại.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Widget _buildStatusBadge(Course course) {
    String label = 'Bản nháp';
    Color color = Colors.grey;
    IconData icon = Icons.edit_note;

    if (course.isPublished) {
      label = 'Đã xuất bản';
      color = Colors.green;
      icon = Icons.check_circle;
    } else if (course.approvalStatus == 'pending') {
      label = 'Chờ duyệt';
      color = Colors.orange;
      icon = Icons.pending;
    } else if (course.approvalStatus == 'rejected') {
      label = 'Bị từ chối';
      color = Colors.red;
      icon = Icons.cancel;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelBadge(String level) {
    String label;
    switch (level) {
      case 'beginner':
        label = 'Sơ cấp';
        break;
      case 'intermediate':
        label = 'Trung cấp';
        break;
      case 'advanced':
        label = 'Nâng cao';
        break;
      default:
        label = level;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF7C3AED),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF7C3AED),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  List<PopupMenuItem<String>> _buildMenuItems(Course course, bool isTeacher) {
    final items = <PopupMenuItem<String>>[
      const PopupMenuItem(
        value: 'edit',
        child: Row(
          children: [
            Icon(Icons.edit, color: Color(0xFF7C3AED)),
            SizedBox(width: 12),
            Text('Chỉnh sửa'),
          ],
        ),
      ),
    ];

    if (isTeacher && !course.isPublished && course.approvalStatus != 'pending') {
      items.add(
        const PopupMenuItem(
          value: 'request_approval',
          child: Row(
            children: [
              Icon(Icons.send, color: Colors.blue),
              SizedBox(width: 12),
              Text('Gửi duyệt'),
            ],
          ),
        ),
      );
    }

    items.add(
      const PopupMenuItem(
        value: 'delete',
        child: Row(
          children: [
            Icon(Icons.delete, color: Colors.red),
            SizedBox(width: 12),
            Text('Xóa', style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );

    return items;
  }

  void _handleCourseAction(
    BuildContext context,
    String value,
    Course course,
    bool isTeacher,
  ) {
    switch (value) {
      case 'edit':
        _navigateToEditCourse(context, course);
        break;
      case 'request_approval':
        _showRequestApprovalDialog(context, course);
        break;
      case 'delete':
        _showDeleteConfirmation(context, course);
        break;
    }
  }

  void _navigateToAddCourse(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CourseFormScreen(),
      ),
    );
  }

  void _navigateToEditCourse(BuildContext context, Course course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseFormScreen(course: course),
      ),
    );
  }

  void _navigateToLessons(BuildContext context, Course course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LessonManagementScreen(course: course),
      ),
    );
  }

  void _navigateToQuiz(BuildContext context, Course course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizQuestionManagementScreen(course: course),
      ),
    );
  }

  void _showCourseDetailSheet(BuildContext context, Course course, bool isTeacher) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CourseDetailSheet(
        course: course,
        isTeacher: isTeacher,
        onEditPressed: () {
          Navigator.pop(context);
          _navigateToEditCourse(context, course);
        },
        onLessonsPressed: () {
          Navigator.pop(context);
          _navigateToLessons(context, course);
        },
        onQuizPressed: () {
          Navigator.pop(context);
          _navigateToQuiz(context, course);
        },
        onRequestApproval: () {
          Navigator.pop(context);
          _showRequestApprovalDialog(context, course);
        },
      ),
    );
  }

  Future<void> _showRequestApprovalDialog(
    BuildContext context,
    Course course,
  ) async {
    final noteController = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.send, color: Color(0xFF7C3AED)),
            SizedBox(width: 12),
            Text('Gửi yêu cầu duyệt'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Khóa học "${course.title}" sẽ được gửi đến quản trị viên để xét duyệt.',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Ghi chú cho quản trị (tuỳ chọn)',
                hintText: 'Nhập ghi chú nếu cần...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.send),
            label: const Text('Gửi duyệt'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
            ),
          ),
        ],
      ),
    );

    if (submitted == true) {
      final success = await context.read<CourseService>().requestCourseApproval(
            course.id,
            note: noteController.text.trim(),
            includeUnpublished: true,
          );
      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã gửi yêu cầu duyệt thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gửi yêu cầu duyệt thất bại.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context, Course course) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 12),
            Text('Xác nhận xóa'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn có chắc muốn xóa khóa học:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    course.imageUrl.isEmpty ? '📚' : course.imageUrl,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      course.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Hành động này không thể hoàn tác!',
              style: TextStyle(color: Colors.red[700], fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton.icon(
            onPressed: () async {
              final success =
                  await context.read<CourseService>().deleteCourse(course.id);
              if (context.mounted) {
                Navigator.pop(context);
                if (!success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Xóa khóa học thất bại.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã xóa khóa học thành công!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.delete),
            label: const Text('Xóa'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }
}

// Course Form Screen - Full page for adding/editing courses
class CourseFormScreen extends StatefulWidget {
  final Course? course;

  const CourseFormScreen({super.key, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedLanguage = 'English';
  String _selectedLevel = 'beginner';
  String _selectedEmoji = '📚';
  bool _isLoading = false;

  final List<String> _emojiOptions = ['📚', '📖', '📕', '📗', '📘', '📙', '🎓', '✏️', '📝', '🌟', '🎯', '💡', '🔤', '🗣️', '👂', '✍️'];
  final List<Map<String, String>> _languageOptions = [
    {'value': 'English', 'label': 'Tiếng Anh', 'flag': '🇬🇧'},
    {'value': 'Japanese', 'label': 'Tiếng Nhật', 'flag': '🇯🇵'},
    {'value': 'Korean', 'label': 'Tiếng Hàn', 'flag': '🇰🇷'},
    {'value': 'Chinese', 'label': 'Tiếng Trung', 'flag': '🇨🇳'},
    {'value': 'French', 'label': 'Tiếng Pháp', 'flag': '🇫🇷'},
    {'value': 'German', 'label': 'Tiếng Đức', 'flag': '🇩🇪'},
  ];
  final List<Map<String, String>> _levelOptions = [
    {'value': 'beginner', 'label': 'Sơ cấp', 'desc': 'Dành cho người mới bắt đầu'},
    {'value': 'intermediate', 'label': 'Trung cấp', 'desc': 'Dành cho người có kiến thức cơ bản'},
    {'value': 'advanced', 'label': 'Nâng cao', 'desc': 'Dành cho người học nâng cao'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.course != null) {
      _titleController.text = widget.course!.title;
      _descController.text = widget.course!.description;
      _selectedLanguage = widget.course!.language;
      _selectedLevel = widget.course!.level;
      _selectedEmoji = widget.course!.imageUrl.isEmpty ? '📚' : widget.course!.imageUrl;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.course != null;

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
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios),
                    ),
                    Expanded(
                      child: Text(
                        isEditing ? 'Chỉnh sửa khóa học' : 'Tạo khóa học mới',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Course icon selector
                        _buildSection(
                          title: 'Biểu tượng khóa học',
                          child: _buildEmojiSelector(),
                        ),
                        const SizedBox(height: 24),
                        // Course title
                        _buildSection(
                          title: 'Tên khóa học',
                          child: _buildTextField(
                            controller: _titleController,
                            hint: 'Nhập tên khóa học...',
                            validator: (value) {
                              if (value == null || value.trim().length < 3) {
                                return 'Tên khóa học phải có ít nhất 3 ký tự';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Course description
                        _buildSection(
                          title: 'Mô tả khóa học',
                          child: _buildTextField(
                            controller: _descController,
                            hint: 'Nhập mô tả chi tiết về khóa học...',
                            maxLines: 4,
                            validator: (value) {
                              if (value == null || value.trim().length < 10) {
                                return 'Mô tả phải có ít nhất 10 ký tự';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Language selector
                        _buildSection(
                          title: 'Ngôn ngữ',
                          child: _buildLanguageSelector(),
                        ),
                        const SizedBox(height: 24),
                        // Level selector
                        _buildSection(
                          title: 'Cấp độ',
                          child: _buildLevelSelector(),
                        ),
                        const SizedBox(height: 32),
                        // Submit button
                        _buildSubmitButton(isEditing),
                        const SizedBox(height: 100),
                      ],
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

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildEmojiSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Selected emoji display
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF7C3AED), Color(0xFF9D4EDD)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                _selectedEmoji,
                style: const TextStyle(fontSize: 40),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Emoji options
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _emojiOptions.map((emoji) {
              final isSelected = emoji == _selectedEmoji;
              return GestureDetector(
                onTap: () => setState(() => _selectedEmoji = emoji),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF7C3AED).withValues(alpha: 0.1)
                        : Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected
                        ? Border.all(color: const Color(0xFF7C3AED), width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: _languageOptions.map((lang) {
          final isSelected = lang['value'] == _selectedLanguage;
          return InkWell(
            onTap: () => setState(() => _selectedLanguage = lang['value']!),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF7C3AED).withValues(alpha: 0.1)
                    : null,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      lang['label']!,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected ? const Color(0xFF7C3AED) : null,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: Color(0xFF7C3AED)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLevelSelector() {
    return Column(
      children: _levelOptions.map((level) {
        final isSelected = level['value'] == _selectedLevel;
        return GestureDetector(
          onTap: () => setState(() => _selectedLevel = level['value']!),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: isSelected
                  ? Border.all(color: const Color(0xFF7C3AED), width: 2)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF7C3AED)
                        : Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      level['value'] == 'beginner'
                          ? Icons.star_outline
                          : level['value'] == 'intermediate'
                              ? Icons.star_half
                              : Icons.star,
                      color: isSelected ? Colors.white : Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level['label']!,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? const Color(0xFF7C3AED) : null,
                        ),
                      ),
                      Text(
                        level['desc']!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: Color(0xFF7C3AED)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSubmitButton(bool isEditing) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: _isLoading ? null : () => _submitForm(isEditing),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF7C3AED),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isEditing ? Icons.save : Icons.add),
                  const SizedBox(width: 8),
                  Text(
                    isEditing ? 'Lưu thay đổi' : 'Tạo khóa học',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _submitForm(bool isEditing) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final title = _titleController.text.trim();
    final description = _descController.text.trim();

    final courseService = context.read<CourseService>();

    if (isEditing) {
      // Update existing course
      final course = Course(
        id: widget.course!.id,
        title: title,
        description: description,
        language: _selectedLanguage,
        level: _selectedLevel,
        imageUrl: _selectedEmoji,
        totalLessons: widget.course?.totalLessons ?? 0,
        createdAt: widget.course?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final success = await courseService.updateCourse(course, includeUnpublished: true);

      if (mounted) {
        setState(() => _isLoading = false);

        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã cập nhật khóa học thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật thất bại.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      // Create new course - use temporary ID, backend will generate real one
      final tempCourse = Course(
        id: '', // Will be replaced by backend
        title: title,
        description: description,
        language: _selectedLanguage,
        level: _selectedLevel,
        imageUrl: _selectedEmoji,
        totalLessons: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final courseId = await courseService.createCourse(tempCourse, includeUnpublished: true);

      if (mounted) {
        setState(() => _isLoading = false);

        if (courseId != null) {
          // Create course object with real ID from backend
          final createdCourse = Course(
            id: courseId,
            title: title,
            description: description,
            language: _selectedLanguage,
            level: _selectedLevel,
            imageUrl: _selectedEmoji,
            totalLessons: 0,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          // Show success and navigate to course detail
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => CourseCreatedSuccessScreen(course: createdCourse),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tạo khóa học thất bại.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

// Course Created Success Screen - Shows after creating a course
class CourseCreatedSuccessScreen extends StatelessWidget {
  final Course course;

  const CourseCreatedSuccessScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Success animation
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 80,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Tạo khóa học thành công!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Khóa học của bạn đã được tạo. Bây giờ hãy thêm nội dung!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                // Course info card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7C3AED), Color(0xFF9D4EDD)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            course.imageUrl.isEmpty ? '📚' : course.imageUrl,
                            style: const TextStyle(fontSize: 40),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        course.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        course.description,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildInfoTag(course.language),
                          const SizedBox(width: 8),
                          _buildInfoTag(_getLevelLabel(course.level)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Next steps
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Bước tiếp theo',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Add lessons button
                _buildActionCard(
                  context,
                  icon: Icons.menu_book,
                  iconColor: const Color(0xFF7C3AED),
                  title: 'Thêm bài học',
                  description: 'Tạo các bài học cho khóa học của bạn',
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LessonManagementScreen(course: course),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                // Add quiz button
                _buildActionCard(
                  context,
                  icon: Icons.quiz,
                  iconColor: const Color(0xFFF97316),
                  title: 'Thêm câu hỏi quiz',
                  description: 'Tạo câu hỏi kiểm tra cho học viên',
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizQuestionManagementScreen(course: course),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                // Back to management
                _buildActionCard(
                  context,
                  icon: Icons.dashboard,
                  iconColor: const Color(0xFF10B981),
                  title: 'Quay lại quản lý',
                  description: 'Xem danh sách khóa học của bạn',
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF7C3AED),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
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
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  String _getLevelLabel(String level) {
    switch (level) {
      case 'beginner':
        return 'Sơ cấp';
      case 'intermediate':
        return 'Trung cấp';
      case 'advanced':
        return 'Nâng cao';
      default:
        return level;
    }
  }
}

// Course Detail Sheet - Shows when tapping a course
class CourseDetailSheet extends StatelessWidget {
  final Course course;
  final bool isTeacher;
  final VoidCallback onEditPressed;
  final VoidCallback onLessonsPressed;
  final VoidCallback onQuizPressed;
  final VoidCallback onRequestApproval;

  const CourseDetailSheet({
    super.key,
    required this.course,
    required this.isTeacher,
    required this.onEditPressed,
    required this.onLessonsPressed,
    required this.onQuizPressed,
    required this.onRequestApproval,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Course header
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C3AED), Color(0xFF9D4EDD)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          course.imageUrl.isEmpty ? '📚' : course.imageUrl,
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStatusBadge(),
                          const SizedBox(height: 8),
                          Text(
                            course.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Description
                Text(
                  course.description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                // Info chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildChip(Icons.language, course.language),
                    _buildChip(Icons.signal_cellular_alt, _getLevelLabel(course.level)),
                    _buildChip(Icons.menu_book, '${course.totalLessons} bài học'),
                    _buildChip(Icons.people, '${course.enrolledCount} học viên'),
                    _buildChip(Icons.star, course.rating.toStringAsFixed(1)),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                // Actions
                const Text(
                  'Quản lý nội dung',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.menu_book,
                        label: 'Bài học',
                        color: const Color(0xFF7C3AED),
                        onTap: onLessonsPressed,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.quiz,
                        label: 'Câu hỏi',
                        color: const Color(0xFFF97316),
                        onTap: onQuizPressed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        icon: Icons.edit,
                        label: 'Chỉnh sửa',
                        color: const Color(0xFF10B981),
                        onTap: onEditPressed,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (isTeacher && !course.isPublished && course.approvalStatus != 'pending')
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.send,
                          label: 'Gửi duyệt',
                          color: Colors.blue,
                          onTap: onRequestApproval,
                        ),
                      )
                    else
                      const Expanded(child: SizedBox()),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge() {
    String label = 'Bản nháp';
    Color color = Colors.grey;

    if (course.isPublished) {
      label = 'Đã xuất bản';
      color = Colors.green;
    } else if (course.approvalStatus == 'pending') {
      label = 'Chờ duyệt';
      color = Colors.orange;
    } else if (course.approvalStatus == 'rejected') {
      label = 'Bị từ chối';
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7C3AED),
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getLevelLabel(String level) {
    switch (level) {
      case 'beginner':
        return 'Sơ cấp';
      case 'intermediate':
        return 'Trung cấp';
      case 'advanced':
        return 'Nâng cao';
      default:
        return level;
    }
  }
}
