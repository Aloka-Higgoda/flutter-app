import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/course.dart';
import '../../domain/repositories/courses_repository.dart';

/// Course Curriculum Overview screen — loads from Supabase.
class CourseCurriculumScreen extends StatefulWidget {
  final String courseId;
  const CourseCurriculumScreen({super.key, required this.courseId});

  @override
  State<CourseCurriculumScreen> createState() => _CourseCurriculumScreenState();
}

class _CourseCurriculumScreenState extends State<CourseCurriculumScreen> {
  Course? _course;
  bool _loading = true;
  bool _enrolling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCourse();
  }

  Future<void> _loadCourse() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final course =
          await getIt<CoursesRepository>().getCourseById(widget.courseId);
      setState(() {
        _course = course;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _enroll() async {
    setState(() => _enrolling = true);
    try {
      await getIt<CoursesRepository>().enrollInCourse(widget.courseId);
      await _loadCourse(); // Refresh to show enrolled state
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎉 Enrolled in ${_course?.title ?? "course"}!'),
            backgroundColor: AppColors.onTertiaryContainer,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() => _enrolling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_rounded, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _course?.title ?? 'Course',
          style: AppTypography.titleLarge.copyWith(color: AppColors.primary),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Error loading course',
                          style: AppTypography.bodyMedium),
                      const SizedBox(height: 12),
                      ElevatedButton(
                          onPressed: _loadCourse,
                          child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  /// Finds the first incomplete, unlocked module and builds a "Continue" card.
  Widget _buildContinueCard(Course course) {
    CourseModule? nextModule;
    for (final m in course.modules) {
      if (!m.isLocked && m.completionPercent < 1.0) {
        nextModule = m;
        break;
      }
    }

    if (nextModule == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.onTertiaryContainer.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppColors.onTertiaryContainer.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.onTertiaryContainer.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.emoji_events_rounded,
                  color: AppColors.onTertiaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Course Complete! 🎉',
                      style: AppTypography.titleSmall
                          .copyWith(color: AppColors.onTertiaryContainer)),
                  const SizedBox(height: 4),
                  Text('You\'ve finished all modules. Well done!',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final pct = (nextModule.completionPercent * 100).round();
    return GestureDetector(
      onTap: () => context.push(
          '/module/${nextModule!.id}?title=${Uri.encodeComponent(nextModule.title)}'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.secondary.withValues(alpha: 0.08),
              AppColors.primary.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Continue Learning',
                      style: AppTypography.titleSmall
                          .copyWith(color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text(
                    nextModule.completionPercent > 0
                        ? '${nextModule.title} — $pct% done'
                        : nextModule.title,
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded,
                color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final course = _course!;
    final isEnrolled = course.isEnrolled;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // ── Hero Card ──
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(course.level,
                                style: AppTypography.labelMedium.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                          ),
                          const Spacer(),
                          if (isEnrolled)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.onTertiaryContainer
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text('Enrolled ✓',
                                  style: AppTypography.labelSmall.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                            )
                          else
                            Text(
                                '${course.totalModules} modules • ${course.duration}',
                                style: AppTypography.labelSmall
                                    .copyWith(color: AppColors.primaryFixedDim)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(course.description,
                          style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.primaryFixedDim, height: 1.5)),
                      if (isEnrolled) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: AppProgressBar(
                                progress: course.progress,
                                height: 6,
                                trackColor: Colors.white.withValues(alpha: 0.2),
                                fillGradient: const LinearGradient(colors: [
                                  AppColors.onTertiaryContainer,
                                  AppColors.tertiaryFixedDim,
                                ]),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('${(course.progress * 100).round()}%',
                                style: AppTypography.labelLarge.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // ── What You'll Learn ──
                if (!isEnrolled) ...[
                  const SizedBox(height: 24),
                  _WhatYoullLearn(level: course.level),
                ],

                // ── Continue Learning Card (for enrolled users) ──
                if (isEnrolled) ...[
                  const SizedBox(height: 20),
                  _buildContinueCard(course),
                ],

                const SizedBox(height: 32),
                Text('Curriculum',
                    style: AppTypography.titleLarge
                        .copyWith(color: AppColors.primary)),
                const SizedBox(height: 4),
                Text(
                  isEnrolled
                      ? 'Complete each module to unlock the next one.'
                      : 'Enroll to unlock modules.',
                  style: AppTypography.bodySmall
                      .copyWith(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                ...List.generate(course.modules.length, (index) {
                  final module = course.modules[index];
                  final isLast = index == course.modules.length - 1;
                  return _TimelineModuleItem(
                    module: module,
                    index: index,
                    isLast: isLast,
                    isEnrolled: isEnrolled,
                  );
                }),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        // ── Bottom Action ──
        if (!isEnrolled)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: _enrolling ? null : AppColors.primaryGradient,
                  color: _enrolling ? AppColors.outlineVariant : null,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: _enrolling
                      ? null
                      : [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _enrolling ? null : _enroll,
                    borderRadius: BorderRadius.circular(14),
                    child: Center(
                      child: _enrolling
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white))
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.school_rounded,
                                    color: Colors.white, size: 20),
                                const SizedBox(width: 8),
                                Text('Enroll in This Course',
                                    style: AppTypography.labelLarge.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "What you'll learn" section showing key topics.
class _WhatYoullLearn extends StatelessWidget {
  final String level;
  const _WhatYoullLearn({required this.level});

  List<String> get _items => switch (level) {
        'A1' => [
            'Greetings & introductions',
            'Numbers, dates & time',
            'Basic verbs (sein, haben)',
            'Daily routine vocabulary',
          ],
        'A2' => [
            'Shopping & ordering in restaurants',
            'Modal verbs (können, müssen, dürfen)',
            'Travel & directions vocabulary',
            'Prepositions with dative/accusative',
          ],
        'B1' => [
            'Media & news vocabulary',
            'Konjunktiv II (If I were...)',
            'Formal writing skills',
            'Complex sentence structures',
          ],
        'B2' => [
            'Academic German expressions',
            'Passive voice mastery',
            'Indirect speech (Konjunktiv I)',
            'Advanced debate & discussion',
          ],
        _ => ['Course content'],
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.onTertiaryContainer.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: AppColors.onTertiaryContainer.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What you'll learn",
              style: AppTypography.titleSmall
                  .copyWith(color: AppColors.onTertiaryContainer)),
          const SizedBox(height: 12),
          ..._items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        size: 16, color: AppColors.onTertiaryContainer),
                    const SizedBox(width: 10),
                    Expanded(
                        child:
                            Text(item, style: AppTypography.bodySmall)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

/// Timeline module item — tappable when enrolled.
class _TimelineModuleItem extends StatelessWidget {
  final CourseModule module;
  final int index;
  final bool isLast;
  final bool isEnrolled;

  const _TimelineModuleItem({
    required this.module,
    required this.index,
    required this.isLast,
    required this.isEnrolled,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = module.completionPercent >= 1.0;
    final isInProgress =
        module.completionPercent > 0 && module.completionPercent < 1.0;
    final canTap = isEnrolled && !module.isLocked;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.onTertiaryContainer
                        : isInProgress
                            ? AppColors.primary
                            : module.isLocked
                                ? AppColors.surfaceContainerHigh
                                : AppColors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCompleted
                        ? Icons.check_rounded
                        : module.isLocked
                            ? Icons.lock_rounded
                            : Icons.circle,
                    size: isCompleted || module.isLocked ? 16 : 8,
                    color: isCompleted || isInProgress
                        ? Colors.white
                        : AppColors.onSurfaceVariant,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isCompleted
                          ? AppColors.onTertiaryContainer
                              .withValues(alpha: 0.3)
                          : AppColors.surfaceContainerHigh,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: canTap
                  ? () => context.push(
                      '/module/${module.id}?title=${Uri.encodeComponent(module.title)}')
                  : null,
              child: Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: module.isLocked
                      ? AppColors.surfaceContainerLow
                      : AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: canTap
                      ? Border.all(
                          color: AppColors.primary.withValues(alpha: 0.15))
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(module.title,
                              style: AppTypography.titleSmall.copyWith(
                                  color: module.isLocked
                                      ? AppColors.onSurfaceVariant
                                      : AppColors.onSurface)),
                        ),
                        if (isInProgress)
                          Text(
                              '${(module.completionPercent * 100).round()}%',
                              style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700)),
                        if (canTap && !isCompleted && !isInProgress)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('Start →',
                                style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(module.description,
                        style: AppTypography.bodySmall.copyWith(
                            color: AppColors.onSurfaceVariant, height: 1.5)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.menu_book_rounded,
                            size: 14, color: AppColors.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text('${module.lessonCount} lessons',
                            style: AppTypography.labelSmall),
                      ],
                    ),
                    if (isInProgress) ...[
                      const SizedBox(height: 10),
                      AppProgressBar(
                          progress: module.completionPercent, height: 4),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
