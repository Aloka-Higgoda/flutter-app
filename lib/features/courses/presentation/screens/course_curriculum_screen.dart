import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/course.dart';
import '../../domain/repositories/courses_repository.dart';

/// Premium Course Curriculum Overview screen — dark glassmorphic UI.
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
      final course = await getIt<CoursesRepository>().getCourseById(
        widget.courseId,
      );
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
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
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
      backgroundColor: const Color(0xFF0F172A), // Premium Dark Slate
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _course?.title ?? 'Course Details',
          style: AppTypography.titleLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF472B6)),
            )
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Error loading course',
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                    ),
                    onPressed: _loadCourse,
                    child: const Text(
                      'Retry',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF10B981).withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.1),
              blurRadius: 20,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                color: Color(0xFF10B981),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Course Complete! 🎉',
                    style: AppTypography.titleMedium.copyWith(
                      color: const Color(0xFF10B981),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You\'ve finished all modules. Well done!',
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white70,
                    ),
                  ),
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
        '/module/${nextModule!.id}?title=${Uri.encodeComponent(nextModule.title)}',
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continue Learning',
                    style: AppTypography.titleMedium.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    nextModule.completionPercent > 0
                        ? '${nextModule.title} — $pct% done'
                        : nextModule.title,
                    style: AppTypography.titleLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final course = _course!;
    final isEnrolled = course.isEnrolled;

    Color getLevelColor() => switch (course.level) {
      'A1' => const Color(0xFF2DD4BF),
      'A2' => const Color(0xFF60A5FA),
      'B1' => const Color(0xFFFB923C),
      'B2' => const Color(0xFFA78BFA),
      _ => const Color(0xFFF472B6),
    };

    final levelColor = getLevelColor();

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
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: levelColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: levelColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              course.level,
                              style: AppTypography.labelMedium.copyWith(
                                color: levelColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (isEnrolled)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF10B981,
                                ).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: Color(0xFF10B981),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Enrolled',
                                    style: AppTypography.labelMedium.copyWith(
                                      color: const Color(0xFF10B981),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              '${course.totalModules} modules • ${course.duration}',
                              style: AppTypography.labelMedium.copyWith(
                                color: Colors.white54,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        course.description,
                        style: AppTypography.bodyLarge.copyWith(
                          color: Colors.white70,
                          height: 1.6,
                        ),
                      ),
                      if (isEnrolled) ...[
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: course.progress,
                                  minHeight: 8,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.1,
                                  ),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    levelColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '${(course.progress * 100).round()}%',
                              style: AppTypography.titleMedium.copyWith(
                                color: levelColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // ── What You'll Learn ──
                if (!isEnrolled) ...[
                  const SizedBox(height: 32),
                  _WhatYoullLearn(level: course.level),
                ],

                // ── Continue Learning Card (for enrolled users) ──
                if (isEnrolled) ...[
                  const SizedBox(height: 32),
                  _buildContinueCard(course),
                ],

                const SizedBox(height: 48),
                Text(
                  'Syllabus Timeline',
                  style: AppTypography.titleLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isEnrolled
                      ? 'Complete each module to unlock the next one.'
                      : 'Enroll to unlock modules.',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 32),
                ...List.generate(course.modules.length, (index) {
                  final module = course.modules[index];
                  final isLast = index == course.modules.length - 1;
                  return _TimelineModuleItem(
                    module: module,
                    index: index,
                    isLast: isLast,
                    isEnrolled: isEnrolled,
                    levelColor: levelColor,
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
                height: 56,
                decoration: BoxDecoration(
                  gradient: _enrolling
                      ? null
                      : const LinearGradient(
                          colors: [Color(0xFFF472B6), Color(0xFFFB923C)],
                        ), // Warm gradient
                  color: _enrolling
                      ? Colors.white.withValues(alpha: 0.1)
                      : null,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _enrolling
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(
                              0xFFF472B6,
                            ).withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _enrolling ? null : _enroll,
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: _enrolling
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.school_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Enroll in This Course',
                                  style: AppTypography.titleMedium.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.lightbulb_rounded,
                  color: Color(0xFFA78BFA),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "What you'll learn",
                style: AppTypography.titleMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ..._items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: Color(0xFFA78BFA),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Premium dark timeline module item.
class _TimelineModuleItem extends StatelessWidget {
  final CourseModule module;
  final int index;
  final bool isLast;
  final bool isEnrolled;
  final Color levelColor;

  const _TimelineModuleItem({
    required this.module,
    required this.index,
    required this.isLast,
    required this.isEnrolled,
    required this.levelColor,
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
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? const Color(0xFF10B981) // Emerald Check
                        : isInProgress
                        ? levelColor
                        : Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCompleted || isInProgress
                          ? Colors.transparent
                          : Colors.white.withValues(alpha: 0.2),
                    ),
                    boxShadow: isCompleted || isInProgress
                        ? [
                            BoxShadow(
                              color:
                                  (isCompleted
                                          ? const Color(0xFF10B981)
                                          : levelColor)
                                      .withValues(alpha: 0.5),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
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
                        : Colors.white38,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isCompleted
                          ? const Color(0xFF10B981).withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: canTap
                  ? () => context.push(
                      '/module/${module.id}?title=${Uri.encodeComponent(module.title)}',
                    )
                  : null,
              child: Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: module.isLocked
                      ? Colors.white.withValues(alpha: 0.02)
                      : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: canTap
                        ? levelColor.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            module.title,
                            style: AppTypography.titleMedium.copyWith(
                              color: module.isLocked
                                  ? Colors.white38
                                  : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (isInProgress)
                          Text(
                            '${(module.completionPercent * 100).round()}%',
                            style: AppTypography.titleMedium.copyWith(
                              color: levelColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        if (canTap && !isCompleted && !isInProgress)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: levelColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Start →',
                              style: AppTypography.labelSmall.copyWith(
                                color: levelColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      module.description,
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white54,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.menu_book_rounded,
                          size: 16,
                          color: Colors.white38,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${module.lessonCount} lessons',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    ),
                    if (isInProgress) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: module.completionPercent,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(levelColor),
                        ),
                      ),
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
