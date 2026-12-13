
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/picked_image.dart';
import '../../../exams/presentation/screens/exams_list_screen.dart';
import '../providers/categories_provider.dart';
import 'add_category_screen.dart';
import 'edit_category_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CategoriesProvider>().fetchCategories();
    });
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String categoryId,
    String categoryName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFD94B4B),
          size: 34,
        ),
        title: const Text('Delete Category?'),
        content: Text(
          'Are you sure you want to delete "$categoryName"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD94B4B),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<CategoriesProvider>().removeCategory(categoryId);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Category deleted successfully'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete category: $e'),
        ),
      );
    }
  }

  void _openAddCategory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddCategoryScreen(),
      ),
    );
  }

  void _openEditCategory(
    BuildContext context,
    dynamic category,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditCategoryScreen(category: category),
      ),
    );
  }

  void _openExams(
    BuildContext context,
    dynamic category,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExamsListScreen(category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoriesProvider>();
    final categories = provider.categories;
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('License Categories'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddCategory(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Category'),
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : provider.errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFD94B4B),
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Failed to load categories',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          provider.errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: provider.fetchCategories,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : categories.isEmpty
                  ? _EmptyCategories(
                      onAdd: () => _openAddCategory(context),
                    )
                  : CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            20,
                            16,
                            12,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Manage Categories',
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF173B67),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Choose a license category to view and manage its exams.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF718096),
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.category_outlined,
                                      color: Color(0xFF18A999),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${categories.length} ${categories.length == 1 ? 'Category' : 'Categories'}',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF173B67),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            4,
                            16,
                            100,
                          ),
                          sliver: SliverLayoutBuilder(
                            builder: (context, constraints) {
                              if (constraints.crossAxisExtent <= 0) {
                                return const SliverToBoxAdapter(
                                  child: SizedBox.shrink(),
                                );
                              }

                              return SliverGrid(
                                gridDelegate:
                                    SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: isWide ? 280 : 240,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 0.95,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final category = categories[index];

                                    return _CategoryCard(
                                      name: category.name,
                                      imagePath: category.imagePath,
                                      imageUrl: category.imageUrl,
                                      onTap: () {
                                        _openExams(context, category);
                                      },
                                      onEdit: () {
                                        _openEditCategory(
                                          context,
                                          category,
                                        );
                                      },
                                      onDelete: () {
                                        _confirmDelete(
                                          context,
                                          category.id,
                                          category.name,
                                        );
                                      },
                                    );
                                  },
                                  childCount: categories.length,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String name;
  final String? imagePath;
  final String? imageUrl;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.name,
    required this.imagePath,
    required this.imageUrl,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFEAF0F8),
      child: const Center(
        child: Icon(
          Icons.directions_car_rounded,
          size: 64,
          color: Color(0xFF173B67),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imagePath != null)
              PickedImage(path: imagePath!)
            else if (imageUrl != null && imageUrl!.isNotEmpty)
              Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _imagePlaceholder();
                },
              )
            else
              _imagePlaceholder(),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 34, 12, 14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xE6000000),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View exams',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white70,
                          size: 14,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Row(
                children: [
                  _CardActionButton(
                    icon: Icons.edit_outlined,
                    tooltip: 'Edit category',
                    color: const Color(0xFF173B67),
                    onPressed: onEdit,
                  ),
                  const SizedBox(width: 8),
                  _CardActionButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Delete category',
                    color: const Color(0xFFD94B4B),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _CardActionButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, color: color, size: 19),
        constraints: const BoxConstraints(
          minWidth: 38,
          minHeight: 38,
        ),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _EmptyCategories extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyCategories({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0F8),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.category_outlined,
                size: 58,
                color: Color(0xFF173B67),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Categories Yet',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B67),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your first license category to start creating exams.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF718096),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Category'),
            ),
          ],
        ),
      ),
    );
  }
}
