import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/exams_provider.dart';

class ExamDetailsScreen extends StatelessWidget {
  final String examId;
  const ExamDetailsScreen({super.key, required this.examId});

  Future<void> _addQuestion(BuildContext context) async {
    final controller = TextEditingController();
    bool answer = true;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add question'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Question text'),
              ),
              const SizedBox(height: 12),
              const Text('Correct answer'),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('True')),
                  ButtonSegment(value: false, label: Text('False')),
                ],
                selected: {answer},
                onSelectionChanged: (s) => setState(() => answer = s.first),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && controller.text.trim().isNotEmpty && context.mounted) {
      context
          .read<ExamsProvider>()
          .addQuestion(examId, controller.text.trim(), answer);
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exam = context.watch<ExamsProvider>().byId(examId);
    if (exam == null) {
      return const Scaffold(body: Center(child: Text('Exam not found')));
    }

    return Scaffold(
      appBar: AppBar(title: Text(exam.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addQuestion(context),
        icon: const Icon(Icons.add),
        label: const Text('Question'),
      ),
      body: exam.questions.isEmpty
          ? const Center(child: Text('No questions yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: exam.questions.length,
              itemBuilder: (context, i) {
                final q = exam.questions[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(q.text),
                    subtitle: Text(
                        'Correct: ${q.correctAnswer ? "True" : "False"}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => context
                          .read<ExamsProvider>()
                          .removeQuestion(exam.id, q.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}