import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/repositories/lessons_repository.dart';
import '../../domain/entities/lesson.dart';

/// Module Lessons list — shows vocabulary, grammar, practice, review lessons.
class ModuleLessonsScreen extends StatefulWidget {
  final String moduleId;
  final String moduleTitle;

  const ModuleLessonsScreen({
    super.key,
    required this.moduleId,
    required this.moduleTitle,
  });

  @override
  State<ModuleLessonsScreen> createState() => _ModuleLessonsScreenState();
}

class _ModuleLessonsScreenState extends State<ModuleLessonsScreen> {
  List<Lesson> _lessons = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final lessons =
          await getIt<LessonsRepository>().getLessonsForModule(widget.moduleId);
      setState(() {
        _lessons = lessons;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.moduleTitle,
            style: AppTypography.titleMedium
                .copyWith(color: AppColors.primary)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _lessons.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.book_outlined,
                          size: 48, color: AppColors.outline),
                      const SizedBox(height: 12),
                      Text('No lessons available yet',
                          style: AppTypography.bodyMedium),
                    ],
                  ),
                )
              : _buildList(),
    );
  }

  Widget _buildList() {
    final completedCount =
        _lessons.where((l) => l.isCompleted).length;
    final progress =
        _lessons.isNotEmpty ? completedCount / _lessons.length : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Module Progress',
                          style: AppTypography.labelMedium
                              .copyWith(color: AppColors.primaryFixedDim)),
                      const SizedBox(height: 6),
                      Text('$completedCount of ${_lessons.length} lessons done',
                          style: AppTypography.titleSmall
                              .copyWith(color: Colors.white)),
                    ],
                  ),
                ),
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  child: Center(
                    child: Text('${(progress * 100).round()}%',
                        style: AppTypography.labelMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Lesson list
          ...List.generate(_lessons.length, (i) {
            final lesson = _lessons[i];
            final isLocked = i > 0 &&
                !_lessons[i - 1].isCompleted &&
                !lesson.isCompleted;




            return _LessonTile(
              lesson: lesson,
              index: i,
              isLocked: isLocked,
              onTap: isLocked
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🔒 Please complete the previous lesson first.'),
                          backgroundColor: AppColors.surfaceContainerHighest,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  : () => _openLesson(lesson),
              onComplete: () => _completeLesson(lesson),
            );
          }),
        ],
      ),
    );
  }

  void _openLesson(Lesson lesson) async {
    if (lesson.type == 'review') {
      _completeLesson(lesson);
      return;
    }
    final result = await context.push<bool>('/lesson/${lesson.id}');
    // Refresh lessons when returning (lesson may have been completed)
    if (result == true || mounted) {
      _load();
    }
  }

  Future<void> _completeLesson(Lesson lesson) async {
    try {
      await getIt<LessonsRepository>().completeLesson(lesson.id);
      await _load(); // Refresh
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${lesson.title} completed! +${lesson.xpReward} XP'),
            backgroundColor: AppColors.onTertiaryContainer,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppColors.error),
        );
      }
    }
  }
}

class _LessonTile extends StatelessWidget {
  final Lesson lesson;
  final int index;
  final bool isLocked;
  final VoidCallback onTap;
  final VoidCallback onComplete;

  const _LessonTile({
    required this.lesson,
    required this.index,
    this.isLocked = false,
    required this.onTap,
    required this.onComplete,
  });

  Color get _typeColor => switch (lesson.type) {
        'vocabulary' => AppColors.readingOrange,
        'grammar' => AppColors.writingBlue,
        'practice' => AppColors.listeningPurple,
        'review' => AppColors.onTertiaryContainer,
        _ => AppColors.primary,
      };

  IconData get _typeIcon => switch (lesson.type) {
        'vocabulary' => Icons.abc_rounded,
        'grammar' => Icons.rule_rounded,
        'practice' => Icons.quiz_rounded,
        'review' => Icons.check_circle_outline_rounded,
        _ => Icons.article_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: lesson.isCompleted
            ? AppColors.onTertiaryContainer.withValues(alpha: 0.05)
            : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: lesson.isCompleted ? null : onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Type icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isLocked 
                        ? AppColors.surfaceContainerHigh 
                        : _typeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isLocked ? Icons.lock_rounded : _typeIcon, 
                    color: isLocked ? AppColors.onSurfaceVariant : _typeColor, 
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lesson.title,
                          style: AppTypography.titleSmall.copyWith(
                            decoration: lesson.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          )),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _typeColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(lesson.typeLabel.label,
                                style: AppTypography.labelSmall
                                    .copyWith(color: _typeColor, fontSize: 10)),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.star_rounded,
                              size: 12, color: _typeColor),
                          const SizedBox(width: 2),
                          Text('+${lesson.xpReward} XP',
                              style: AppTypography.labelSmall
                                  .copyWith(color: _typeColor)),
                        ],
                      ),
                    ],
                  ),
                ),
                // Status
                if (lesson.isCompleted)
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.onTertiaryContainer, size: 24)
                else
                  Icon(Icons.chevron_right_rounded,
                      color: _typeColor, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
