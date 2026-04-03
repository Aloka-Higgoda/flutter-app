import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/course.dart';
import '../cubit/courses_cubit.dart';

/// Course Selection screen — wired to CoursesCubit.
class CourseSelectionScreen extends StatefulWidget {
  const CourseSelectionScreen({super.key});

  @override
  State<CourseSelectionScreen> createState() => _CourseSelectionScreenState();
}

class _CourseSelectionScreenState extends State<CourseSelectionScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CoursesCubit>().loadCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocBuilder<CoursesCubit, CoursesState>(
          builder: (context, state) {
            if (state is CoursesLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is CoursesError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, style: AppTypography.bodySmall),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<CoursesCubit>().loadCourses(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            return _buildList(state is CoursesLoaded ? state : null);
          },
        ),
      ),
    );
  }

  Widget _buildList(CoursesLoaded? state) {
    bool hasTakenPlacement = state?.hasTakenPlacementTest ?? false;
    final courses = state?.courses ?? [];
    final totalXp = state?.totalXp ?? 0;
    final streakDays = state?.streakDays ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          // Gamification Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Courses',
                      style: AppTypography.headlineMedium
                          .copyWith(color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text('Choose your academic trajectory.',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.onSurfaceVariant)),
                ],
              ),
              Row(
                children: [
                  // Streak Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.readingOrange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.readingOrange.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text('$streakDays', style: AppTypography.labelMedium.copyWith(color: AppColors.readingOrange, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // XP Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.listeningPurple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.listeningPurple.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('⚡', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text('$totalXp XP', style: AppTypography.labelMedium.copyWith(color: AppColors.listeningPurple, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (state?.nextLesson != null) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  )
                ]
              ),
              child: Row(
                children: [
                   Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Resume Learning',
                            style: AppTypography.labelMedium.copyWith(color: Colors.white70)),
                        const SizedBox(height: 4),
                        Text(state!.nextLesson!.title,
                            style: AppTypography.titleMedium.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () => context.push('/lesson/${state.nextLesson!.id}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(16),
                    ),
                    child: const Icon(Icons.play_arrow_rounded, size: 28),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          if (!hasTakenPlacement) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          AppColors.onTertiaryContainer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.psychology_rounded,
                        color: AppColors.onTertiaryContainer, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Unsure of your level?',
                            style: AppTypography.titleSmall),
                        const SizedBox(height: 4),
                        Text(
                            'Take a placement assessment to find the perfect course.',
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            AppPrimaryButton(
              label: 'Begin Assessment',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => context.push('/assessment'),
            ),
            const SizedBox(height: 32),
          ],
          ...courses.map((course) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _CourseCard(course: course),
              )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Course course;
  const _CourseCard({required this.course});

  Color _getLevelColor() => switch (course.level) {
        'A1' => AppColors.onTertiaryContainer,
        'A2' => AppColors.writingBlue,
        'B1' => AppColors.readingOrange,
        'B2' => AppColors.listeningPurple,
        _ => AppColors.primary,
      };

  @override
  Widget build(BuildContext context) {
    final levelColor = _getLevelColor();
    final isActive = course.progress > 0 && course.progress < 1.0;
    final isCompleted = course.progress >= 1.0;

    return GestureDetector(
      onTap: () => context.push('/courses/curriculum/${course.id}'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: isActive
              ? Border.all(
                  color: levelColor.withValues(alpha: 0.3), width: 1.5)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Hero(
                  tag: 'course_badge_${course.id}',
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: levelColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(course.level,
                          style: AppTypography.labelMedium.copyWith(
                              color: levelColor, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const Spacer(),
                if (isCompleted)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.onTertiaryContainer
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 14,
                            color: AppColors.onTertiaryContainer),
                        const SizedBox(width: 4),
                        Text('Completed',
                            style: AppTypography.labelSmall.copyWith(
                                color: AppColors.onTertiaryContainer)),
                      ],
                    ),
                  ),
                if (isActive)
                  Text('${(course.progress * 100).round()}%',
                      style: AppTypography.labelMedium.copyWith(
                          color: levelColor, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 14),
            Text(course.title, style: AppTypography.titleMedium),
            const SizedBox(height: 6),
            Text(course.description,
                style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onSurfaceVariant, height: 1.5)),
            if (isActive) ...[
              const SizedBox(height: 14),
              AppProgressBar(
                progress: course.progress,
                height: 6,
                fillGradient: LinearGradient(
                    colors: [levelColor, levelColor.withValues(alpha: 0.6)]),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.schedule_rounded,
                    size: 14, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(course.duration, style: AppTypography.labelSmall),
                const SizedBox(width: 16),
                const Icon(Icons.layers_rounded,
                    size: 14, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 4),
                Text('${course.totalModules} Modules',
                    style: AppTypography.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
