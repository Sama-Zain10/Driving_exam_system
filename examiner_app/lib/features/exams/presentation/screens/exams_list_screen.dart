import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../categories/data/models/category_model.dart';
import '../providers/exams_provider.dart';
import 'create_exam_screen.dart';
import 'exam_details_screen.dart';

class ExamsListScreen extends StatelessWidget {
  final CategoryModel category;
  const ExamsListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final exams = context.watch<ExamsProvider>().examsOf(category.id);

    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => CreateExamScreen(categoryId: category.id)),
        ),
        child: const Icon(Icons.add),
      ),
      body: exams.isEmpty
          ? const Center(child: Text('No exams yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: exams.length,
              itemBuilder: (context, i) {
                final e = exams[i];
                return Card(
                  child: ListTile(
                    title: Text(e.title),
                    subtitle: Text(
                      '${DateFormat.yMMMd().format(e.date)} • '
                      '${e.durationMinutes} min • '
                      '${e.questions.length} questions',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () =>
                          context.read<ExamsProvider>().removeExam(e.id),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ExamDetailsScreen(examId: e.id)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}