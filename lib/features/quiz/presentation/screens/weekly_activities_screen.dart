import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/quiz_repository.dart';

/// Weekly Activities screen — loads from Supabase.
class WeeklyActivitiesScreen extends StatefulWidget {
  const WeeklyActivitiesScreen({super.key});

  @override
  State<WeeklyActivitiesScreen> createState() => _WeeklyActivitiesScreenState();
}

class _WeeklyActivitiesScreenState extends State<WeeklyActivitiesScreen> {
  List<Activity> _activities = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final acts = await getIt<QuizRepository>().getActivities();
      setState(() {
        _activities = acts;
        _loading = false;
      });
    } catch (_) {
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
        title: Text('Weekly Activities',
            style:
                AppTypography.titleLarge.copyWith(color: AppColors.primary)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _weekOverview(),
                  const SizedBox(height: 24),
                  Text('Activities',
                      style: AppTypography.titleLarge
                          .copyWith(color: AppColors.primary)),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.85,
                    children:
                        _activities.map((a) => _card(context, a)).toList(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _weekOverview() {
    final total =
        _activities.fold<int>(0, (s, a) => s + a.totalTasks);
    final done =
        _activities.fold<int>(0, (s, a) => s + a.completedTasks);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('This Week', style: AppTypography.titleMedium),
          const SizedBox(height: 6),
          Text('$done of $total activities completed',
              style: AppTypography.bodySmall
                  .copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: total > 0 ? done / total : 0,
              minHeight: 6,
              backgroundColor: AppColors.surfaceContainerHigh,
              valueColor: const AlwaysStoppedAnimation(
                  AppColors.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, Activity a) {
    final color = _colorFor(a.type);
    final icon = _iconFor(a.type);
    final prog = a.totalTasks > 0 ? a.completedTasks / a.totalTasks : 0.0;
    return GestureDetector(
      onTap: () => context.push('/quiz/${a.type}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(a.titleDe, style: AppTypography.titleSmall),
            Text(a.title,
                style: AppTypography.labelSmall.copyWith(color: color)),
            const Spacer(),
            Text(a.description,
                style: AppTypography.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: prog,
                minHeight: 4,
                backgroundColor: AppColors.surfaceContainerHigh,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorFor(String type) => switch (type) {
        'reading' => AppColors.readingOrange,
        'speaking' => AppColors.speakingTeal,
        'writing' => AppColors.writingBlue,
        'listening' => AppColors.listeningPurple,
        _ => AppColors.primary,
      };

  IconData _iconFor(String type) => switch (type) {
        'reading' => Icons.menu_book_rounded,
        'speaking' => Icons.mic_rounded,
        'writing' => Icons.edit_rounded,
        'listening' => Icons.headphones_rounded,
        _ => Icons.quiz_rounded,
      };
}
