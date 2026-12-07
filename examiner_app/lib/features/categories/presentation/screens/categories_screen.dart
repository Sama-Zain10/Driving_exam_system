import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/categories_provider.dart';
import 'add_category_screen.dart';
import '../../../exams/presentation/screens/exams_list_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesProvider>().categories;

    return Scaffold(
      appBar: AppBar(title: const Text('License Categories')),
      floatingActionButton: FloatingActionButton(
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AddCategoryScreen()),
  ),
  child: const Icon(Icons.add),
),
      body: categories.isEmpty
          ? const Center(child: Text('No categories yet'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: categories.length,
              itemBuilder: (context, i) {
                final c = categories[i];
                return Card(
                  clipBehavior: Clip.antiAlias,
  child: InkWell(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ExamsListScreen(category: c)),
    ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      c.imagePath != null
                          ? Image.file(File(c.imagePath!), fit: BoxFit.cover)
                          : const Icon(Icons.directions_car, size: 48),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          color: Colors.black54,
                          padding: const EdgeInsets.all(8),
                          child: Text(c.name,
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => context
                              .read<CategoriesProvider>()
                              .removeCategory(c.id),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}