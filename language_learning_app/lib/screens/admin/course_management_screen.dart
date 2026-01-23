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

  @override
  Widget build(BuildContext context) {
    final courseService = context.watch<CourseService>();
    final role = context.watch<AuthService>().currentUserRole ?? 'student';
    final isTeacher = role == 'teacher';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý khóa học'),
        actions: [
          IconButton(
            onPressed: () => _showAddCourseDialog(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: courseService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => courseService.loadCourses(
                includeUnpublished: true,
              ),
              child:
                  courseService.courses.isEmpty
                      ? ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            color: Colors.grey[400],
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isTeacher
                                ? 'Bạn chưa tạo khóa học nào.'
                                : 'Chưa có khóa học.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: courseService.courses.length,
                        itemBuilder: (context, index) {
                          final course = courseService.courses[index];
                          return _buildCourseItem(context, course, isTeacher);
                        },
                      ),
            ),
    );
  }

  Widget _buildCourseItem(
    BuildContext context,
    Course course,
    bool isTeacher,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(course.imageUrl, style: const TextStyle(fontSize: 24)),
          ),
        ),
        title: Text(
          course.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${course.language} • ${course.level}'),
            const SizedBox(height: 4),
            _buildStatusTag(course),
            Row(
              children: [
                Icon(Icons.people, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  '${course.enrolledCount} học viên',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
                const SizedBox(width: 12),
                Icon(Icons.star, size: 14, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  course.rating.toString(),
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) {
            final items = <PopupMenuItem<String>>[
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit),
                    SizedBox(width: 8),
                    Text('Chỉnh sửa'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'lessons',
                child: Row(
                  children: [
                    Icon(Icons.list),
                    SizedBox(width: 8),
                    Text('Quản lý bài học'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'quiz',
                child: Row(
                  children: [
                    Icon(Icons.quiz),
                    SizedBox(width: 8),
                    Text('Quản lý câu hỏi'),
                  ],
                ),
              ),
            ];

            if (isTeacher &&
                !course.isPublished &&
                course.approvalStatus != 'pending') {
              items.add(
                const PopupMenuItem(
                  value: 'request_approval',
                  child: Row(
                    children: [
                      Icon(Icons.send),
                      SizedBox(width: 8),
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
                    SizedBox(width: 8),
                    Text('Xóa', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            );
            return items;
          },
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _showEditCourseDialog(context, course);
                break;
              case 'lessons':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonManagementScreen(course: course),
                  ),
                );
                break;
              case 'quiz':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => QuizQuestionManagementScreen(course: course),
                  ),
                );
                break;
              case 'request_approval':
                _showRequestApprovalDialog(context, course);
                break;
              case 'delete':
                _showDeleteConfirmation(context, course);
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildStatusTag(Course course) {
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12),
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
        title: const Text('Gửi yêu cầu duyệt'),
        content: TextField(
          controller: noteController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Ghi chú cho quản trị (tuỳ chọn)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Gửi'),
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
      if (context.mounted && !success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gửi yêu cầu duyệt thất bại.')),
        );
      }
    }
  }

  void _showAddCourseDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String selectedLanguage = 'English';
    String selectedLevel = 'beginner';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm khóa học mới'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Tên khóa học',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Mô tả',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedLanguage,
                decoration: const InputDecoration(
                  labelText: 'Ngôn ngữ',
                  border: OutlineInputBorder(),
                ),
                items: ['English', 'Japanese', 'Korean', 'Chinese']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  selectedLanguage = value!;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedLevel,
                decoration: const InputDecoration(
                  labelText: 'Cấp độ',
                  border: OutlineInputBorder(),
                ),
                items: ['beginner', 'intermediate', 'advanced']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  selectedLevel = value!;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final description = descController.text.trim();
              if (title.length < 3 || description.length < 10) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Tên khóa học >= 3 ký tự và mô tả >= 10 ký tự.',
                      ),
                    ),
                  );
                }
                return;
              }

              final course = Course(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: title,
                description: description,
                language: selectedLanguage,
                level: selectedLevel,
                imageUrl: '📚',
                totalLessons: 0,
                createdAt: DateTime.now(),
              );

              final success = await context
                  .read<CourseService>()
                  .createCourse(course, includeUnpublished: true);
              if (context.mounted) {
                if (success) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tạo khóa học thất bại.')),
                  );
                }
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  void _showEditCourseDialog(BuildContext context, Course course) {
    final titleController = TextEditingController(text: course.title);
    final descController = TextEditingController(text: course.description);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chỉnh sửa khóa học'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Tên khóa học',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Mô tả',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final description = descController.text.trim();
              if (title.length < 3 || description.length < 10) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Tên khóa học >= 3 ký tự và mô tả >= 10 ký tự.',
                      ),
                    ),
                  );
                }
                return;
              }
              final updatedCourse = Course(
                id: course.id,
                title: title,
                description: description,
                language: course.language,
                level: course.level,
                imageUrl: course.imageUrl,
                totalLessons: course.totalLessons,
                createdAt: course.createdAt,
                updatedAt: DateTime.now(),
              );

              final success = await context
                  .read<CourseService>()
                  .updateCourse(updatedCourse, includeUnpublished: true);
              if (context.mounted) {
                if (success) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cập nhật thất bại.')),
                  );
                }
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Course course) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa khóa học "${course.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              final success =
                  await context.read<CourseService>().deleteCourse(course.id);
              if (context.mounted) {
                Navigator.pop(context);
                if (!success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Xóa khóa học thất bại.')),
                  );
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
