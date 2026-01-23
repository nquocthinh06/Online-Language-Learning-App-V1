import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course.dart';
import '../../services/auth_service.dart';
import '../../services/course_service.dart';

class QuizQuestionManagementScreen extends StatefulWidget {
  final Course course;

  const QuizQuestionManagementScreen({super.key, required this.course});

  @override
  State<QuizQuestionManagementScreen> createState() =>
      _QuizQuestionManagementScreenState();
}

class _QuizQuestionManagementScreenState
    extends State<QuizQuestionManagementScreen> {
  bool _isLoading = false;
  List<QuizQuestion> _questions = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    final questions = await context
        .read<CourseService>()
        .getQuizQuestionsForCourse(widget.course.id);
    if (mounted) {
      setState(() {
        _questions = questions;
        _isLoading = false;
      });
    }
  }

  Future<void> _showQuestionDialog({QuizQuestion? question}) async {
    final role = context.read<AuthService>().currentUserRole ?? 'student';
    final isTeacher = role == 'teacher';
    String type = question?.type ?? 'multiple_choice';
    final questionController = TextEditingController(
      text: question?.question ?? '',
    );
    final explanationController = TextEditingController(
      text: question?.explanation ?? '',
    );
    final answerController = TextEditingController(
      text:
          type == 'fill_blank' && (question?.options.isNotEmpty ?? false)
              ? question!.options.first
              : '',
    );
    final optionControllers = List.generate(
      4,
      (index) =>
          TextEditingController(text: question?.options.elementAt(index) ?? ''),
    );
    int correctIndex = question?.correctIndex ?? 0;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            question == null ? 'Thêm câu hỏi' : 'Chỉnh sửa câu hỏi',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(
                    labelText: 'Loại câu hỏi',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'multiple_choice',
                      child: Text('Chọn đáp án (ABCD)'),
                    ),
                    DropdownMenuItem(
                      value: 'true_false',
                      child: Text('Đúng/Sai'),
                    ),
                    DropdownMenuItem(
                      value: 'fill_blank',
                      child: Text('Điền từ còn thiếu'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      type = value;
                      correctIndex = 0;
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: questionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Câu hỏi',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                if (type == 'multiple_choice') ...[
                  ...List.generate(
                    optionControllers.length,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: optionControllers[index],
                        decoration: InputDecoration(
                          labelText: 'Đáp án ${String.fromCharCode(65 + index)}',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ),
                  DropdownButtonFormField<int>(
                    initialValue: correctIndex,
                    decoration: const InputDecoration(
                      labelText: 'Đáp án đúng',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(
                      4,
                      (index) => DropdownMenuItem(
                        value: index,
                        child: Text('Đáp án ${String.fromCharCode(65 + index)}'),
                      ),
                    ),
                    onChanged: (value) {
                      correctIndex = value ?? 0;
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                if (type == 'true_false') ...[
                  DropdownButtonFormField<int>(
                    initialValue: correctIndex.clamp(0, 1),
                    decoration: const InputDecoration(
                      labelText: 'Đáp án đúng',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('Đúng')),
                      DropdownMenuItem(value: 1, child: Text('Sai')),
                    ],
                    onChanged: (value) {
                      correctIndex = value ?? 0;
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                if (type == 'fill_blank') ...[
                  TextField(
                    controller: answerController,
                    decoration: const InputDecoration(
                      labelText: 'Đáp án đúng',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: explanationController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Giải thích (tuỳ chọn)',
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
                final questionText = questionController.text.trim();
                if (questionText.isEmpty) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Vui lòng nhập câu hỏi.')),
                    );
                  }
                  return;
                }

                List<String> options = [];
                if (type == 'multiple_choice') {
                  options = optionControllers
                      .map((controller) => controller.text.trim())
                      .where((value) => value.isNotEmpty)
                      .toList();
                  if (options.length < 2) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Vui lòng nhập ít nhất 2 đáp án.'),
                        ),
                      );
                    }
                    return;
                  }
                } else if (type == 'true_false') {
                  options = const ['Đúng', 'Sai'];
                  correctIndex = correctIndex.clamp(0, 1);
                } else if (type == 'fill_blank') {
                  final answer = answerController.text.trim();
                  if (answer.isEmpty) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Vui lòng nhập đáp án đúng.'),
                        ),
                      );
                    }
                    return;
                  }
                  options = [answer];
                  correctIndex = 0;
                }

                final courseService = context.read<CourseService>();
                final success = question == null
                    ? await courseService.createQuizQuestion(
                        courseId: widget.course.id,
                        question: questionText,
                        options: options,
                        correctIndex: correctIndex,
                        explanation: explanationController.text.trim().isEmpty
                            ? null
                            : explanationController.text.trim(),
                        type: type,
                        isPublished: !isTeacher,
                      )
                    : await courseService.updateQuizQuestion(
                        questionId: question.id,
                        question: questionText,
                        options: options,
                        correctIndex: correctIndex,
                        explanation: explanationController.text.trim().isEmpty
                            ? null
                            : explanationController.text.trim(),
                        type: type,
                      );

                if (context.mounted) {
                  if (success) {
                    Navigator.pop(context, success);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Lưu câu hỏi thất bại.')),
                    );
                  }
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await _loadQuestions();
    }
  }

  Future<void> _deleteQuestion(QuizQuestion question) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa câu hỏi "${question.question}"?'),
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
      final success = await context
          .read<CourseService>()
          .deleteQuizQuestion(question.id);
      if (success) {
        await _loadQuestions();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Xóa câu hỏi thất bại.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Câu hỏi - ${widget.course.title}'),
        actions: [
          IconButton(
            onPressed: () => _showQuestionDialog(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadQuestions,
              child:
                  _questions.isEmpty
                      ? ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Icon(Icons.help_outline, color: Colors.grey[400], size: 48),
                          const SizedBox(height: 12),
                          Text(
                            'Chưa có câu hỏi cho khóa học này.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _questions.length,
                        itemBuilder: (context, index) {
                          final question = _questions[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              title: Text(question.question),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  _buildStatusTag(question.isPublished),
                                  const SizedBox(height: 4),
                                  Text(
                                    _getAnswerLabel(question),
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    await _showQuestionDialog(question: question);
                                  } else if (value == 'delete') {
                                    await _deleteQuestion(question);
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

  String _getAnswerLabel(QuizQuestion question) {
    switch (question.type) {
      case 'true_false':
        return 'Đáp án đúng: ${question.correctIndex == 0 ? 'Đúng' : 'Sai'}';
      case 'fill_blank':
        return question.options.isNotEmpty
            ? 'Đáp án đúng: ${question.options.first}'
            : 'Đáp án đúng: (chưa có)';
      default:
        return 'Đáp án đúng: ${String.fromCharCode(65 + question.correctIndex)}';
    }
  }
}
