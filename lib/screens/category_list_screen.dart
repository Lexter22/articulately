import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/difficulty.dart';
import '../providers/content_provider.dart';
import '../theme.dart';
import '../widgets/category_tile.dart';

class CategoryListScreen extends ConsumerStatefulWidget {
  final String difficulty;

  const CategoryListScreen({super.key, required this.difficulty});

  @override
  ConsumerState<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends ConsumerState<CategoryListScreen> {
  String get difficulty => widget.difficulty;

  void _onCategoryTapped(
    BuildContext context,
    WidgetRef ref,
    String categoryId,
  ) {
    context.push(
      '/card-count-selector?categoryId=$categoryId&difficulty=$difficulty',
    );
  }

  IconData _difficultyIcon(Difficulty difficulty) => switch (difficulty) {
    Difficulty.easy => Icons.sentiment_satisfied_alt_rounded,
    Difficulty.medium => Icons.local_fire_department_rounded,
    Difficulty.hard => Icons.bolt_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(contentRepositoryProvider);
    final diff = DifficultyParsing.fromString(difficulty);
    final color = AppTheme.difficultyColor(diff);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
          tooltip: 'Back',
        ),
        automaticallyImplyLeading: false,
        title: const Text('Choose a Category'),
        titleTextStyle: Theme.of(context).textTheme.headlineMedium,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacing16,
            vertical: AppTheme.spacing16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Difficulty badge header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing16,
                  vertical: AppTheme.spacing12,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: color.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(_difficultyIcon(diff), color: color, size: 20),
                    const SizedBox(width: AppTheme.spacing8),
                    Text(
                      '${diff.label} difficulty selected',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacing16),
              // Category list
              FutureBuilder(
                future: repo.getCategories(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: AppTheme.spacing24,
                      ),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (snapshot.hasError) {
                    return _ErrorRetry(
                      onRetry: () => setState(() {}),
                    );
                  }

                  final categories = snapshot.data ?? const [];
                  if (categories.isEmpty) {
                    return Text(
                      'No categories available yet.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    );
                  }

                  return Column(
                    children: List.generate(categories.length, (index) {
                      final category = categories[index];
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.spacing12,
                        ),
                        child: CategoryTile(
                          category: category,
                          onTap: () =>
                              _onCategoryTapped(context, ref, category.id),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorRetry({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacing24),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, size: 48, color: AppTheme.colorTextSecondary),
          const SizedBox(height: AppTheme.spacing12),
          Text(
            'Could not load categories.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
