import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class ContentModerationScreen extends StatefulWidget {
  const ContentModerationScreen({super.key});

  @override
  State<ContentModerationScreen> createState() =>
      _ContentModerationScreenState();
}

class _ContentModerationScreenState extends State<ContentModerationScreen> {
  bool _isLoading = false;
  List<dynamic> _courses = [];
  List<dynamic> _lessons = [];
  List<dynamic> _questions = [];

  @override
  void initState() {
    super.initState();
    _loadPending();
  }

  Future<void> _loadPending() async {
    setState(() => _isLoading = true);
    final data = await AdminService.getPendingContent();
    if (mounted) {
      setState(() {
        _courses = (data['courses'] as List?) ?? [];
        _lessons = (data['lessons'] as List?) ?? [];
        _questions = (data['questions'] as List?) ?? [];
        _isLoading = false;
      });
    }
  }

  Future<void> _approve(String type, String id) async {
    final success = await AdminService.approveContent(type: type, id: id);
    if (success) {
      await _loadPending();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Duyệt nội dung')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPending,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSection(
                    title: 'Khóa học chờ duyệt',
                    items: _courses,
                    itemBuilder: (item) => _buildCourseItem(item),
                  ),
                  _buildSection(
                    title: 'Bài học chờ duyệt',
                    items: _lessons,
                    itemBuilder: (item) => _buildLessonItem(item),
                  ),
                  _buildSection(
                    title: 'Câu hỏi quiz chờ duyệt',
                    items: _questions,
                    itemBuilder: (item) => _buildQuestionItem(item),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<dynamic> items,
    required Widget Function(dynamic) itemBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Text(
            'Không có mục chờ duyệt',
            style: TextStyle(color: Colors.grey[600]),
          )
        else
          ...items.map(itemBuilder),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCourseItem(dynamic item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item['title'] ?? 'Khóa học'),
        subtitle: Text('Giáo viên: ${item['teacher_name'] ?? 'N/A'}'),
        trailing: TextButton(
          onPressed: () => _approve('course', item['id'] as String),
          child: const Text('Duyệt'),
        ),
      ),
    );
  }

  Widget _buildLessonItem(dynamic item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item['title'] ?? 'Bài học'),
        subtitle: Text('Khóa: ${item['course_title'] ?? 'N/A'}'),
        trailing: TextButton(
          onPressed: () => _approve('lesson', item['id'] as String),
          child: const Text('Duyệt'),
        ),
      ),
    );
  }

  Widget _buildQuestionItem(dynamic item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item['question'] ?? 'Câu hỏi'),
        subtitle: Text('Khóa: ${item['course_title'] ?? 'N/A'}'),
        trailing: TextButton(
          onPressed: () => _approve('question', item['id'] as String),
          child: const Text('Duyệt'),
        ),
      ),
    );
  }
}
