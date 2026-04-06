import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/tasks_cubit.dart';
import 'task_activity_screen.dart';

/// Background image for the Tasks page (pre-blurred by user).
const String _kTaskBgUrl =
    'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/task-images/bg_img.png';

/// Tasks & Assignments screen — Visual Task Map (Bottom-to-Top journey).
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TasksCubit>().loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TasksCubit, TasksState>(
      listener: (context, state) {
        if (state is TasksLoaded && state.showStreakReward) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: AppColors.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                '🎉 Milestone Reached!',
                style: TextStyle(color: Colors.white),
              ),
              content: Text(
                'Amazing job! You have reached a ${state.streakDays}-day streak 🌟\n\nKeep up the consistency to earn more rewards!',
                style: const TextStyle(color: AppColors.onSurfaceVariant),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Awesome!'),
                ),
              ],
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is TasksLoading || state is TasksInitial) {
          return const Scaffold(
            backgroundColor: AppColors.surface,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is TasksError) {
          return Scaffold(
            backgroundColor: AppColors.surface,
            body: Center(child: Text(state.message)),
          );
        }

        final loaded = state as TasksLoaded;
        final allTasks = [...loaded.completed, ...loaded.upcoming];

        final hasBg = _kTaskBgUrl.isNotEmpty;

        return Scaffold(
          // Transparent so the Stack background shows through
          backgroundColor: hasBg ? Colors.transparent : AppColors.surface,
          body: Stack(
            children: [
              // ── 1. Background image (pre-blurred) ──
              if (hasBg)
                Positioned.fill(
                  child: Image.network(
                    _kTaskBgUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, e) =>
                        Container(color: AppColors.surface),
                  ),
                ),

              // ── 2. Subtle dark overlay for text readability ──
              if (hasBg)
                Positioned.fill(
                  child: Container(color: Colors.black.withValues(alpha: 0.40)),
                ),

              // ── 3. Actual content ──
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ──
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Journey',
                            style: AppTypography.headlineMedium.copyWith(
                              color: hasBg ? Colors.white : AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Complete all tasks to build your streak!',
                            style: AppTypography.bodySmall.copyWith(
                              color: hasBg
                                  ? Colors.white70
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Stats Banner ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _StatsBanner(
                        streakDays: loaded.streakDays,
                        totalXp: loaded.totalXp,
                        completed: loaded.completed.length,
                        total: allTasks.length,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ── Task Map ──
                    Expanded(
                      child: allTasks.isEmpty
                          ? Center(
                              child: Text(
                                'No tasks for today.\nCheck back tomorrow! 🌙',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: hasBg
                                      ? Colors.white70
                                      : AppColors.onSurfaceVariant,
                                ),
                              ),
                            )
                          : _TaskMap(
                              tasks: allTasks,
                              completedCount: loaded.completed.length,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  STATS BANNER
// ─────────────────────────────────────────────

class _StatsBanner extends StatelessWidget {
  final int streakDays;
  final int totalXp;
  final int completed;
  final int total;

  const _StatsBanner({
    required this.streakDays,
    required this.totalXp,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      padding: const EdgeInsets.all(18),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Progress',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.primaryFixedDim,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      completed == total && total > 0
                          ? 'All Done! 🎉'
                          : '$completed / $total tasks complete',
                      style: AppTypography.titleSmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: Colors.amber,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$streakDays',
                      style: AppTypography.titleSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.yellow,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$totalXp XP',
                      style: AppTypography.titleSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TASK MAP — Bottom-to-Top winding path
// ─────────────────────────────────────────────

enum _Lane { left, centre, right }

const List<_Lane> _lanePattern = [_Lane.left, _Lane.centre, _Lane.right];

double _laneXOf(double screenWidth, _Lane lane) => switch (lane) {
  _Lane.left => screenWidth * 0.22,
  _Lane.centre => screenWidth * 0.50,
  _Lane.right => screenWidth * 0.78,
};

class _TaskMap extends StatelessWidget {
  final List<TaskEntity> tasks;
  final int completedCount;

  const _TaskMap({required this.tasks, required this.completedCount});

  @override
  Widget build(BuildContext context) {
    const double nodeSpacing = 130.0;
    final double totalH = nodeSpacing * tasks.length + 60;
    final double screenW = MediaQuery.of(context).size.width;

    return SingleChildScrollView(
      reverse: true, // bottom = task 1 (first task)
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      child: SizedBox(
        height: totalH,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Draw dashed/solid connector lines between nodes
            CustomPaint(
              size: Size(screenW, totalH),
              painter: _PathPainter(
                taskCount: tasks.length,
                completedCount: completedCount,
                screenWidth: screenW,
                nodeSpacing: nodeSpacing,
              ),
            ),
            // Draw each node
            ...List.generate(tasks.length, (i) {
              final lane = _lanePattern[i % _lanePattern.length];
              final double cx = _laneXOf(screenW, lane);
              // i=0 → bottom, i=last → top
              final double topY = totalH - nodeSpacing * (i + 1) + 30;

              final _NodeStatus status;
              if (i < completedCount) {
                status = _NodeStatus.completed;
              } else if (i == completedCount) {
                status = _NodeStatus.active;
              } else {
                status = _NodeStatus.locked;
              }

              return Positioned(
                left: cx - 45, // node total width ~90
                top: topY,
                child: _TaskNode(task: tasks[i], status: status),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PATH PAINTER
// ─────────────────────────────────────────────

class _PathPainter extends CustomPainter {
  final int taskCount;
  final int completedCount;
  final double screenWidth;
  final double nodeSpacing;

  const _PathPainter({
    required this.taskCount,
    required this.completedCount,
    required this.screenWidth,
    required this.nodeSpacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (taskCount < 2) return;

    for (int i = 0; i < taskCount - 1; i++) {
      final bool segDone = i < completedCount;

      final paint = Paint()
        ..color = segDone
            ? AppColors.onTertiaryContainer
            : AppColors.outlineVariant
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final lane1 = _lanePattern[i % _lanePattern.length];
      final lane2 = _lanePattern[(i + 1) % _lanePattern.length];

      final double x1 = _laneXOf(screenWidth, lane1);
      final double y1 = size.height - nodeSpacing * (i + 1) + 66;

      final double x2 = _laneXOf(screenWidth, lane2);
      final double y2 = size.height - nodeSpacing * (i + 2) + 66;

      final path = Path()
        ..moveTo(x1, y1)
        ..cubicTo(x1, (y1 + y2) / 2, x2, (y1 + y2) / 2, x2, y2);

      if (segDone) {
        canvas.drawPath(path, paint);
      } else {
        _drawDashed(canvas, path, paint);
      }
    }
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    const double dash = 10;
    const double gap = 6;
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        final end = (d + dash).clamp(0, m.length).toDouble();
        canvas.drawPath(m.extractPath(d, end), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.completedCount != completedCount;
}

// ─────────────────────────────────────────────
//  NODE STATUS & WIDGET
// ─────────────────────────────────────────────

enum _NodeStatus { locked, active, completed }

class _TaskNode extends StatefulWidget {
  final TaskEntity task;
  final _NodeStatus status;
  const _TaskNode({required this.task, required this.status});

  @override
  State<_TaskNode> createState() => _TaskNodeState();
}

class _TaskNodeState extends State<_TaskNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 1.10,
    ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
    if (widget.status == _NodeStatus.active) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_TaskNode old) {
    super.didUpdateWidget(old);
    if (widget.status == _NodeStatus.active) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Color get _accent => switch (widget.task.type) {
    'vocabulary' => AppColors.readingOrange,
    'grammar' => AppColors.listeningPurple,
    'writing' => AppColors.writingBlue,
    'reading' => AppColors.readingOrange,
    _ => AppColors.primary,
  };

  IconData get _icon => switch (widget.task.type) {
    'vocabulary' => Icons.style_rounded,
    'grammar' => Icons.rule_rounded,
    'writing' => Icons.edit_rounded,
    'reading' => Icons.menu_book_rounded,
    _ => Icons.star_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final isDone = widget.status == _NodeStatus.completed;
    final isLocked = widget.status == _NodeStatus.locked;
    final isActive = widget.status == _NodeStatus.active;

    final borderColor = isDone
        ? AppColors.onTertiaryContainer
        : isLocked
        ? AppColors.outlineVariant
        : _accent;

    final bgColor = isDone
        ? AppColors.onTertiaryContainer
        : isLocked
        ? AppColors.surfaceContainerHigh
        : _accent.withValues(alpha: 0.12);

    Widget nodeContent = GestureDetector(
      onTap: isLocked
          ? () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  '🔒 Complete the previous task first!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            )
          : () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<TasksCubit>(),
                  child: TaskActivityScreen(task: widget.task),
                ),
              ),
            ),
      child: SizedBox(
        width: 90,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Ring glow for active node ──
            if (isActive)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 400),
                builder: (_, v, child) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: bgColor,
                    border: Border.all(color: borderColor, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withValues(alpha: 0.45),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: child,
                ),
                child: Icon(_icon, color: _accent, size: 32),
              )
            else
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: bgColor,
                  border: Border.all(color: borderColor, width: 2),
                  boxShadow: isDone
                      ? [
                          BoxShadow(
                            color: AppColors.onTertiaryContainer.withValues(
                              alpha: 0.3,
                            ),
                            blurRadius: 14,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  isDone
                      ? Icons.check_rounded
                      : isLocked
                      ? Icons.lock_rounded
                      : _icon,
                  color: isDone
                      ? Colors.white
                      : isLocked
                      ? AppColors.onSurfaceVariant
                      : _accent,
                  size: 28,
                ),
              ),
            const SizedBox(height: 6),
            Text(
              widget.task.title,
              style: AppTypography.labelSmall.copyWith(
                color: isLocked ? Colors.white70 : Colors.white,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (!isLocked) ...[
              const SizedBox(height: 2),
              Text(
                '+${widget.task.xpReward} XP',
                style: AppTypography.labelSmall.copyWith(
                  color: isDone ? AppColors.onTertiaryContainer : _accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return isActive
        ? ScaleTransition(scale: _scale, child: nodeContent)
        : nodeContent;
  }
}
