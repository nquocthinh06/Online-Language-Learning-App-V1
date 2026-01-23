import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course.dart';
import '../../services/auth_service.dart';
import '../../services/course_service.dart';

class LessonManagementScreen extends StatefulWidget {
  final Course course;

  const LessonManagementScreen({super.key, required this.course});

  @override
  State<LessonManagementScreen> createState() => _LessonManagementScreenState();
}

class _LessonManagementScreenState extends State<LessonManagementScreen> {
  bool _isLoading = false;
  List<Lesson> _lessons = [];

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    setState(() => _isLoading = true);
    final lessons = await context
        .read<CourseService>()
        .loadLessonsForCourse(widget.course.id, includeUnpublished: true);
    if (mounted) {
      setState(() {
        _lessons = lessons;
        _isLoading = false;
      });
    }
  }

  Future<void> _showLessonDialog({Lesson? lesson}) async {
    final role = context.read<AuthService>().currentUserRole ?? 'student';
    final isTeacher = role == 'teacher';
    final titleController = TextEditingController(text: lesson?.title ?? '');
    final descController = TextEditingController(
      text: lesson?.description ?? '',
    );
    final orderController = TextEditingController(
      text: lesson?.orderIndex.toString() ?? '0',
    );
    final durationController = TextEditingController(
      text: lesson?.durationMinutes.toString() ?? '10',
    );
    String type = lesson?.type ?? 'vocabulary';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lesson == null ? 'Thêm bài học' : 'Chỉnh sửa bài học'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Mô tả',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(
                  labelText: 'Loại bài học',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'vocabulary', child: Text('Từ vựng')),
                  DropdownMenuItem(value: 'grammar', child: Text('Ngữ pháp')),
                  DropdownMenuItem(value: 'listening', child: Text('Nghe')),
                  DropdownMenuItem(value: 'speaking', child: Text('Nói')),
                  DropdownMenuItem(value: 'reading', child: Text('Đọc')),
                ],
                onChanged: (value) {
                  type = value ?? 'vocabulary';
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: orderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Thứ tự',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Thời lượng (phút)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final description = descController.text.trim();
              if (title.length < 3 || description.length < 5) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Tiêu đề >= 3 ký tự và mô tả >= 5 ký tự.',
                      ),
                    ),
                  );
                }
                return;
              }
              final order = int.tryParse(orderController.text) ?? 0;
              final duration = int.tryParse(durationController.text) ?? 10;
              final newLesson = Lesson(
                id: lesson?.id ?? '',
                courseId: widget.course.id,
                title: title,
                description: description,
                type: type,
                orderIndex: order,
                durationMinutes: duration,
                contents: lesson?.contents ?? const [],
                isPublished: lesson?.isPublished ?? !isTeacher,
              );
              final courseService = context.read<CourseService>();
              final success = lesson == null
                  ? await courseService.createLesson(newLesson)
                  : await courseService.updateLesson(newLesson);
              if (context.mounted) {
                if (success) {
                  Navigator.pop(context, success);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lưu bài học thất bại.')),
                  );
                }
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await _loadLessons();
    }
  }

  Future<void> _deleteLesson(Lesson lesson) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa bài học "${lesson.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success =
          await context.read<CourseService>().deleteLesson(lesson.id);
      if (success) {
        await _loadLessons();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Xóa bài học thất bại.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bài học - ${widget.course.title}'),
        actions: [
          IconButton(
            onPressed: () => _showLessonDialog(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadLessons,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _lessons.length,
                itemBuilder: (context, index) {
                  final lesson = _lessons[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(lesson.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${lesson.type} • ${lesson.durationMinutes} phút'),
                          const SizedBox(height: 4),
                          _buildStatusTag(lesson.isPublished),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            await _showLessonDialog(lesson: lesson);
                          } else if (value == 'delete') {
                            await _deleteLesson(lesson);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Chỉnh sửa'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              'Xóa',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildStatusTag(bool isPublished) {
    final label = isPublished ? 'Đã xuất bản' : 'Chờ duyệt';
    final color = isPublished ? Colors.green : Colors.orange;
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
}
