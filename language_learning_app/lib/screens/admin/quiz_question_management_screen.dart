import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course.dart';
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
    final questionController = TextEditingController(
      text: question?.question ?? '',
    );
    final explanationController = TextEditingController(
      text: question?.explanation ?? '',
    );
    final optionControllers = List.generate(
      4,
      (index) =>
          TextEditingController(text: question?.options.elementAt(index) ?? ''),
    );
    int correctIndex = question?.correctIndex ?? 0;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          question == null ? 'Thêm câu hỏi' : 'Chỉnh sửa câu hỏi',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: questionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Câu hỏi',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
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
                value: correctIndex,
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
              final options = optionControllers
                  .map((controller) => controller.text.trim())
                  .where((value) => value.isNotEmpty)
                  .toList();

              if (questionController.text.trim().isEmpty || options.length < 2) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Vui lòng nhập câu hỏi và ít nhất 2 đáp án.',
                      ),
                    ),
                  );
                }
                return;
              }

              final courseService = context.read<CourseService>();
              final success = question == null
                  ? await courseService.createQuizQuestion(
                      courseId: widget.course.id,
                      question: questionController.text.trim(),
                      options: options,
                      correctIndex: correctIndex,
                      explanation: explanationController.text.trim().isEmpty
                          ? null
                          : explanationController.text.trim(),
                    )
                  : await courseService.updateQuizQuestion(
                      questionId: question.id,
                      question: questionController.text.trim(),
                      options: options,
                      correctIndex: correctIndex,
                      explanation: explanationController.text.trim().isEmpty
                          ? null
                          : explanationController.text.trim(),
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
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final question = _questions[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(question.question),
                      subtitle: Text(
                        'Đáp án đúng: ${String.fromCharCode(65 + question.correctIndex)}',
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
}
