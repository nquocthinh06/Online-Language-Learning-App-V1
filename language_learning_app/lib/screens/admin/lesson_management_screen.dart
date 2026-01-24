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
          child: Column(
            children: [
              // Header
              _buildHeader(context),
              // Content
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadLessons,
                        child: _lessons.isEmpty
                            ? _buildEmptyState()
                            : _buildLessonList(),
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showLessonForm(),
        backgroundColor: const Color(0xFF7C3AED),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Thêm bài học',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quản lý bài học',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          widget.course.imageUrl.isEmpty
                              ? '📚'
                              : widget.course.imageUrl,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.course.title,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Stats
          Row(
            children: [
              _buildStatItem(
                icon: Icons.menu_book,
                label: 'Tổng bài học',
                value: '${_lessons.length}',
                color: const Color(0xFF7C3AED),
              ),
              const SizedBox(width: 12),
              _buildStatItem(
                icon: Icons.check_circle,
                label: 'Đã xuất bản',
                value: '${_lessons.where((l) => l.isPublished).length}',
                color: Colors.green,
              ),
              const SizedBox(width: 12),
              _buildStatItem(
                icon: Icons.pending,
                label: 'Chờ duyệt',
                value: '${_lessons.where((l) => !l.isPublished).length}',
                color: Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 18,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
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
                decoration: const BoxDecoration(
                  color: Color(0xFFF3E8FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.menu_book_outlined,
                  color: Color(0xFF7C3AED),
                  size: 56,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Chưa có bài học nào',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Hãy bắt đầu thêm bài học cho khóa học "${widget.course.title}"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _showLessonForm(),
                icon: const Icon(Icons.add),
                label: const Text('Thêm bài học đầu tiên'),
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

  Widget _buildLessonList() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _lessons.length,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex--;
          final item = _lessons.removeAt(oldIndex);
          _lessons.insert(newIndex, item);
          // Update order indices
          for (int i = 0; i < _lessons.length; i++) {
            // Note: You might want to persist this change
          }
        });
      },
      itemBuilder: (context, index) {
        final lesson = _lessons[index];
        return _buildLessonCard(lesson, index);
      },
    );
  }

  Widget _buildLessonCard(Lesson lesson, int index) {
    final typeInfo = _getTypeInfo(lesson.type);

    return Container(
      key: ValueKey(lesson.id),
      margin: const EdgeInsets.only(bottom: 12),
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
      child: InkWell(
        onTap: () => _showLessonForm(lesson: lesson),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Order number
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Color(0xFF7C3AED),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Lesson info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.description,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: typeInfo['color']
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                typeInfo['icon'],
                                size: 14,
                                color: typeInfo['color'],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                typeInfo['label'],
                                style: TextStyle(
                                  color: typeInfo['color'],
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.timer_outlined,
                          size: 14,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${lesson.durationMinutes} phút',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusTag(lesson.isPublished),
                      ],
                    ),
                  ],
                ),
              ),
              // Actions
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.grey),
                onSelected: (value) => _handleAction(value, lesson),
                itemBuilder: (context) => [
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _getTypeInfo(String type) {
    switch (type) {
      case 'vocabulary':
        return {
          'label': 'Từ vựng',
          'icon': Icons.abc,
          'color': const Color(0xFF7C3AED),
        };
      case 'grammar':
        return {
          'label': 'Ngữ pháp',
          'icon': Icons.format_quote,
          'color': Colors.blue,
        };
      case 'listening':
        return {
          'label': 'Nghe',
          'icon': Icons.headphones,
          'color': Colors.orange,
        };
      case 'speaking':
        return {
          'label': 'Nói',
          'icon': Icons.mic,
          'color': Colors.green,
        };
      case 'reading':
        return {
          'label': 'Đọc',
          'icon': Icons.menu_book,
          'color': Colors.teal,
        };
      default:
        return {
          'label': type,
          'icon': Icons.school,
          'color': Colors.grey,
        };
    }
  }

  Widget _buildStatusTag(bool isPublished) {
    final label = isPublished ? 'Đã xuất bản' : 'Chờ duyệt';
    final color = isPublished ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w500),
      ),
    );
  }

  void _handleAction(String action, Lesson lesson) {
    switch (action) {
      case 'edit':
        _showLessonForm(lesson: lesson);
        break;
      case 'delete':
        _showDeleteConfirmation(lesson);
        break;
    }
  }

  Future<void> _showLessonForm({Lesson? lesson}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => LessonFormScreen(
          course: widget.course,
          lesson: lesson,
        ),
      ),
    );

    if (result == true) {
      await _loadLessons();
    }
  }

  Future<void> _showDeleteConfirmation(Lesson lesson) async {
    final confirmed = await showDialog<bool>(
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
            const Text('Bạn có chắc muốn xóa bài học:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.menu_book, color: Colors.red),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      lesson.title,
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
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete),
            label: const Text('Xóa'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success =
          await context.read<CourseService>().deleteLesson(lesson.id);
      if (success) {
        await _loadLessons();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã xóa bài học thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Xóa bài học thất bại.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

// Lesson Form Screen
class LessonFormScreen extends StatefulWidget {
  final Course course;
  final Lesson? lesson;

  const LessonFormScreen({super.key, required this.course, this.lesson});

  @override
  State<LessonFormScreen> createState() => _LessonFormScreenState();
}

class _LessonFormScreenState extends State<LessonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _orderController = TextEditingController();
  final _durationController = TextEditingController();
  String _selectedType = 'vocabulary';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _typeOptions = [
    {
      'value': 'vocabulary',
      'label': 'Từ vựng',
      'icon': Icons.abc,
      'color': const Color(0xFF7C3AED),
      'desc': 'Học từ vựng mới',
    },
    {
      'value': 'grammar',
      'label': 'Ngữ pháp',
      'icon': Icons.format_quote,
      'color': Colors.blue,
      'desc': 'Học cấu trúc ngữ pháp',
    },
    {
      'value': 'listening',
      'label': 'Nghe',
      'icon': Icons.headphones,
      'color': Colors.orange,
      'desc': 'Luyện kỹ năng nghe',
    },
    {
      'value': 'speaking',
      'label': 'Nói',
      'icon': Icons.mic,
      'color': Colors.green,
      'desc': 'Luyện kỹ năng nói',
    },
    {
      'value': 'reading',
      'label': 'Đọc',
      'icon': Icons.menu_book,
      'color': Colors.teal,
      'desc': 'Luyện kỹ năng đọc',
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.lesson != null) {
      _titleController.text = widget.lesson!.title;
      _descController.text = widget.lesson!.description;
      _orderController.text = widget.lesson!.orderIndex.toString();
      _durationController.text = widget.lesson!.durationMinutes.toString();
      _selectedType = widget.lesson!.type;
    } else {
      _orderController.text = '0';
      _durationController.text = '10';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _orderController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.lesson != null;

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
                        isEditing ? 'Chỉnh sửa bài học' : 'Thêm bài học mới',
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
                        // Lesson title
                        _buildSection(
                          title: 'Tiêu đề bài học',
                          child: _buildTextField(
                            controller: _titleController,
                            hint: 'Nhập tiêu đề bài học...',
                            validator: (value) {
                              if (value == null || value.trim().length < 3) {
                                return 'Tiêu đề phải có ít nhất 3 ký tự';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Description
                        _buildSection(
                          title: 'Mô tả',
                          child: _buildTextField(
                            controller: _descController,
                            hint: 'Nhập mô tả bài học...',
                            maxLines: 3,
                            validator: (value) {
                              if (value == null || value.trim().length < 5) {
                                return 'Mô tả phải có ít nhất 5 ký tự';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Lesson type
                        _buildSection(
                          title: 'Loại bài học',
                          child: _buildTypeSelector(),
                        ),
                        const SizedBox(height: 20),
                        // Order and duration
                        Row(
                          children: [
                            Expanded(
                              child: _buildSection(
                                title: 'Thứ tự',
                                child: _buildTextField(
                                  controller: _orderController,
                                  hint: '0',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildSection(
                                title: 'Thời lượng (phút)',
                                child: _buildTextField(
                                  controller: _durationController,
                                  hint: '10',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ),
                          ],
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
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
        keyboardType: keyboardType,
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

  Widget _buildTypeSelector() {
    return Column(
      children: _typeOptions.map((type) {
        final isSelected = type['value'] == _selectedType;
        return GestureDetector(
          onTap: () => setState(() => _selectedType = type['value']),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: type['color'], width: 2)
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? type['color']
                        : (type['color'] as Color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    type['icon'],
                    color: isSelected ? Colors.white : type['color'],
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type['label'],
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? type['color'] : null,
                        ),
                      ),
                      Text(
                        type['desc'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: type['color']),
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
                    isEditing ? 'Lưu thay đổi' : 'Thêm bài học',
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

    final role = context.read<AuthService>().currentUserRole ?? 'student';
    final isTeacher = role == 'teacher';
    final order = int.tryParse(_orderController.text) ?? 0;
    final duration = int.tryParse(_durationController.text) ?? 10;

    final lesson = Lesson(
      id: widget.lesson?.id ?? '',
      courseId: widget.course.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      type: _selectedType,
      orderIndex: order,
      durationMinutes: duration,
      contents: widget.lesson?.contents ?? const [],
      isPublished: widget.lesson?.isPublished ?? !isTeacher,
    );

    final courseService = context.read<CourseService>();
    final success = isEditing
        ? await courseService.updateLesson(lesson)
        : await courseService.createLesson(lesson);

    if (mounted) {
      setState(() => _isLoading = false);

      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Đã cập nhật bài học thành công!'
                  : 'Đã thêm bài học thành công!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing ? 'Cập nhật thất bại.' : 'Thêm bài học thất bại.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
