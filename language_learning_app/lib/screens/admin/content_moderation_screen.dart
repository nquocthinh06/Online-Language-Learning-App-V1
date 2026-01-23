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
    final totalPending = _courses.length + _lessons.length + _questions.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Duyệt nội dung')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPending,
              child: totalPending == 0
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          color: Colors.grey[400],
                          size: 52,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Không có nội dung chờ duyệt.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    )
                  : ListView(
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            _buildCountChip(items.length),
          ],
        ),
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
    final note = item['note'] as String?;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item['title'] ?? 'Khóa học'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Giáo viên: ${item['teacher_name'] ?? 'N/A'}'),
            if (item['requested_at'] != null)
              Text('Gửi lúc: ${item['requested_at']}'),
            if (note != null && note.isNotEmpty) Text('Ghi chú: $note'),
          ],
        ),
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

  Widget _buildCountChip(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: Color(0xFF7C3AED),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
