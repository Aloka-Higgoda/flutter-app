import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../courses/domain/repositories/courses_repository.dart';
import '../cubit/dashboard_cubit.dart';

/// Dashboard & Progress screen — vibrant design with hero image.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _headerFade;
  late final Animation<double> _statsFade;
  late final Animation<Offset> _statsSlide;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<DashboardCubit>().loadDashboard();

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _headerFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );
    _statsFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
      ),
    );
    _statsSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.2, 0.6, curve: Curves.easeOutCubic),
    ));
    _contentFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
      ),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.4, 0.8, curve: Curves.easeOutCubic),
    ));

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh dashboard when app comes back to foreground
    if (state == AppLifecycleState.resumed) {
      context.read<DashboardCubit>().refreshDashboard();
    }
  }

  String _getGermanGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Guten Morgen';
    if (hour < 18) return 'Guten Tag';
    return 'Guten Abend';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/home/course%20bg1.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(color: Colors.black.withValues(alpha: 0.8)),
            ),
          ),
          SafeArea(
            child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoading) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary));
            }
            if (state is DashboardError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded,
                        size: 48, color: AppColors.outline),
                    const SizedBox(height: 12),
                    Text('Failed to load',
                        style: AppTypography.bodyMedium.copyWith(color: Colors.white)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<DashboardCubit>().loadDashboard(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            final data = state is DashboardLoaded ? state : null;
            return _buildContent(context, data);
          },
        ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, DashboardLoaded? data) {
    final userName = data?.userName ?? 'Scholar';
    final streak = data?.streakDays ?? 0;
    final xp = data?.totalXp ?? 0;
    final course = data?.activeCourse;
    final completedCourses = data?.completedCourses ?? [];
    final nextSuggested = data?.nextSuggestedCourse;

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<DashboardCubit>().refreshDashboard();
      },
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),

            // ── Top Bar ──
            FadeTransition(
              opacity: _headerFade,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/logo/logo.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text('NovaLingua',
                          style: AppTypography.titleSmall.copyWith(
                              color: AppColors.primary,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: const Icon(Icons.notifications_none_rounded,
                        color: Colors.white, size: 24),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Greeting (Time-Aware German) ──
            FadeTransition(
              opacity: _headerFade,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${_getGermanGreeting()}, $userName 👋',
                      style: AppTypography.headlineSmall
                          .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Your linguistic journey continues.',
                      style: AppTypography.bodyMedium
                          .copyWith(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Hero Illustration ──
            FadeTransition(
              opacity: _headerFade,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Image.network(
                      'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/home/cbg2.png',
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black.withValues(alpha: 0.85),
                              Colors.black.withValues(alpha: 0.4),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Continue Learning',
                                style: AppTypography.labelMedium
                                    .copyWith(color: AppColors.primaryFixedDim)),
                            const SizedBox(height: 6),
                            Text(
                                course != null
                                    ? '${course.title} — ${course.level}'
                                    : 'German A2',
                                style: AppTypography.titleLarge
                                    .copyWith(color: Colors.white)),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () {
                                if (course != null) {
                                  context.push(
                                      '/courses/curriculum/${course.id}');
                                } else {
                                  context.go('/courses');
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.play_arrow_rounded,
                                        color: Colors.white, size: 16),
                                    SizedBox(width: 4),
                                    Text('Resume',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Stats Row (Animated) ──
            SlideTransition(
              position: _statsSlide,
              child: FadeTransition(
                opacity: _statsFade,
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: AppColors.secondary,
                        label: 'Streak',
                        value: '$streak Days',
                        gradient: AppColors.warmGradient,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.star_rounded,
                        iconColor: AppColors.onTertiaryContainer,
                        label: 'Total XP',
                        value: _formatXp(xp),
                        gradient: AppColors.progressGradient,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Daily Goal Ring ──
            SlideTransition(
              position: _statsSlide,
              child: FadeTransition(
                opacity: _statsFade,
                child: _DailyGoalCard(streak: streak),
              ),
            ),
            const SizedBox(height: 24),

            // ── Quick Actions ──
            SlideTransition(
              position: _contentSlide,
              child: FadeTransition(
                opacity: _contentFade,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quick Actions',
                        style: AppTypography.titleLarge
                            .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _QuickActionChip(
                            icon: Icons.quiz_rounded,
                            label: 'Quick Quiz',
                            color: AppColors.listeningPurple,
                            onTap: () => context.push('/quiz/grammar'),
                          ),
                          const SizedBox(width: 10),
                          _QuickActionChip(
                            icon: Icons.mic_rounded,
                            label: 'Practice Speaking',
                            color: AppColors.speakingTeal,
                            onTap: () => context.push('/speaking'),
                          ),
                          const SizedBox(width: 10),
                          _QuickActionChip(
                            icon: Icons.menu_book_rounded,
                            label: 'Reading',
                            color: AppColors.readingOrange,
                            onTap: () => context.push('/quiz/reading'),
                          ),
                          const SizedBox(width: 10),
                          _QuickActionChip(
                            icon: Icons.assignment_rounded,
                            label: 'Activities',
                            color: AppColors.writingBlue,
                            onTap: () => context.push('/activities'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Course Completion Celebration Cards ──
            ...completedCourses.map((completed) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _CourseCompletionCard(info: completed),
                )),

            // ── Next Level Suggestion Card ──
            if (nextSuggested != null && completedCourses.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: _NextLevelSuggestionCard(course: nextSuggested),
              ),

            // ── Active Course Card ──
            SlideTransition(
              position: _contentSlide,
              child: FadeTransition(
                opacity: _contentFade,
                child: _buildActiveCourseSection(course, completedCourses),
              ),
            ),
            const SizedBox(height: 28),

            // ── Start Learning Button ──
            SlideTransition(
              position: _contentSlide,
              child: FadeTransition(
                opacity: _contentFade,
                child: Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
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
                      onTap: () => context.push('/activities'),
                      borderRadius: BorderRadius.circular(14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.play_circle_filled_rounded,
                              color: Colors.white, size: 22),
                          const SizedBox(width: 10),
                          Text('Start Learning Session',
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
            const SizedBox(height: 28),

            // ── Motivational Quote ──
            SlideTransition(
              position: _contentSlide,
              child: FadeTransition(
                opacity: _contentFade,
                child: const _MotivationalQuoteCard(),
              ),
            ),
            const SizedBox(height: 28),

            // ── Next Up ──
            SlideTransition(
              position: _contentSlide,
              child: FadeTransition(
                opacity: _contentFade,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Next Up',
                        style: AppTypography.titleLarge
                            .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _NextUpItem(
                      icon: Icons.menu_book_rounded,
                      iconColor: AppColors.readingOrange,
                      title: 'Lesen (Reading)',
                      subtitle: 'Topic: Der Berliner Mauer',
                      onTap: () => context.push('/quiz/reading'),
                    ),
                    const SizedBox(height: 10),
                    _NextUpItem(
                      icon: Icons.mic_rounded,
                      iconColor: AppColors.speakingTeal,
                      title: 'Sprechen (Speaking)',
                      subtitle: "Pronunciation: 'Umlauts'",
                      onTap: () => context.push('/speaking'),
                    ),
                    const SizedBox(height: 10),
                    _NextUpItem(
                      icon: Icons.quiz_rounded,
                      iconColor: AppColors.listeningPurple,
                      title: 'Grammar Quiz',
                      subtitle: 'Refining Dative Case usage',
                      onTap: () => context.push('/quiz/grammar'),
                    ),
                  ],
                ),
              ),
            ),

            // ── Weekly Activity Heatmap ──
            const SizedBox(height: 28),
            SlideTransition(
              position: _contentSlide,
              child: FadeTransition(
                opacity: _contentFade,
                child: _WeeklyHeatmap(streak: streak),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveCourseSection(
      dynamic course, List<CompletedCourseInfo> completedCourses) {
    if (course != null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Active Course',
                    style: AppTypography.labelMedium
                        .copyWith(color: AppColors.primaryFixedDim)),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(course.level,
                      style: AppTypography.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(course.title,
                style: AppTypography.titleLarge
                    .copyWith(color: Colors.white)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppProgressBar(
                    progress: course.progress,
                    height: 8,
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
        ),
      );
    } else if (completedCourses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.school_rounded,
                  size: 32, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text('No active course',
                style: AppTypography.titleSmall.copyWith(color: Colors.white)),
            const SizedBox(height: 4),
            Text('Enroll in a course to start learning!',
                style: AppTypography.bodySmall
                    .copyWith(color: Colors.white70)),
            const SizedBox(height: 16),
            AppPrimaryButton(
              label: 'Browse Courses',
              onPressed: () => context.go('/courses'),
              isExpanded: false,
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  String _formatXp(int xp) {
    if (xp >= 1000) return '${(xp / 1000).toStringAsFixed(1)}k';
    return '$xp';
  }
}

// ─────────────────────────────────────────────
//  DAILY GOAL RING
// ─────────────────────────────────────────────

class _DailyGoalCard extends StatelessWidget {
  final int streak;
  const _DailyGoalCard({required this.streak});

  @override
  Widget build(BuildContext context) {
    // Simulated daily goal progress
    final completedToday = min(streak % 5 + 1, 5);
    const totalGoal = 5;
    final progress = completedToday / totalGoal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          // Circular progress
          SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 70,
                  height: 70,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 6,
                    backgroundColor: AppColors.surfaceContainerHigh,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.tertiaryContainer),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$completedToday/$totalGoal',
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.tertiaryContainer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Goal',
                    style: AppTypography.titleSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    )),
                const SizedBox(height: 4),
                Text(
                  completedToday >= totalGoal
                      ? 'Awesome! You hit your daily goal 🎉'
                      : 'Complete ${totalGoal - completedToday} more ${totalGoal - completedToday == 1 ? 'activity' : 'activities'} today',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                // Mini progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.surfaceContainerHigh,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.tertiaryContainer),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  QUICK ACTION CHIP
// ─────────────────────────────────────────────

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MOTIVATIONAL QUOTE CARD
// ─────────────────────────────────────────────

class _MotivationalQuoteCard extends StatelessWidget {
  const _MotivationalQuoteCard();

  static const List<Map<String, String>> _quotes = [
    {
      'de': 'Übung macht den Meister.',
      'en': 'Practice makes perfect.',
    },
    {
      'de': 'Wer fremde Sprachen nicht kennt, weiß nichts von seiner eigenen.',
      'en': 'Those who know nothing of foreign languages know nothing of their own.',
    },
    {
      'de': 'Aller Anfang ist schwer.',
      'en': 'Every beginning is hard.',
    },
    {
      'de': 'Die Sprache ist der Schlüssel zur Welt.',
      'en': 'Language is the key to the world.',
    },
    {
      'de': 'Ohne Fleiß kein Preis.',
      'en': 'No pain, no gain.',
    },
    {
      'de': 'Steter Tropfen höhlt den Stein.',
      'en': 'Constant dripping wears away the stone.',
    },
    {
      'de': 'Man lernt nie aus.',
      'en': 'You never stop learning.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Select quote based on day of year for consistency within a day
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    final quote = _quotes[dayOfYear % _quotes.length];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.06),
            AppColors.tertiaryContainer.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.format_quote_rounded,
                    color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text('Quote of the Day',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '"${quote['de']}"',
            style: AppTypography.titleMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            quote['en']!,
            style: AppTypography.bodySmall.copyWith(
              color: Colors.white70,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  WEEKLY ACTIVITY HEATMAP
// ─────────────────────────────────────────────

class _WeeklyHeatmap extends StatelessWidget {
  final int streak;
  const _WeeklyHeatmap({required this.streak});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = now.weekday; // 1 = Mon, 7 = Sun

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('This Week',
                  style: AppTypography.titleSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  )),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryContainer.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department_rounded,
                        color: AppColors.tertiaryContainer, size: 14),
                    const SizedBox(width: 4),
                    Text('$streak day streak',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.tertiaryContainer,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final dayNum = i + 1;
              final isToday = dayNum == today;
              // Days before today within streak count are "active"
              final isActive = dayNum <= today &&
                  (today - dayNum) < streak;
              final isFuture = dayNum > today;

              return Column(
                children: [
                  Text(
                    dayLabels[i],
                    style: AppTypography.labelSmall.copyWith(
                      color: isToday
                          ? AppColors.primary
                          : Colors.white54,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.tertiaryContainer
                          : isFuture
                              ? AppColors.surfaceContainerHigh
                              : AppColors.surfaceContainerHigh
                                  .withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                      border: isToday
                          ? Border.all(color: AppColors.primary, width: 2)
                          : null,
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: AppColors.tertiaryContainer
                                    .withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: isActive
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 18)
                          : isToday
                              ? Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              : null,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  COURSE COMPLETION CELEBRATION CARD
// ─────────────────────────────────────────────

class _CourseCompletionCard extends StatelessWidget {
  final CompletedCourseInfo info;
  const _CourseCompletionCard({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2E7D32), // deep green
            Color(0xFF43A047), // medium green
            Color(0xFF66BB6A), // light green
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E7D32).withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Trophy row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('🏆', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Level Completed!',
                        style: AppTypography.labelMedium.copyWith(
                            color: Colors.white.withValues(alpha: 0.8))),
                    const SizedBox(height: 4),
                    Text('${info.title} — ${info.level}',
                        style: AppTypography.titleMedium
                            .copyWith(color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Celebration message
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '🎉 You have successfully completed level ${info.level}!',
                  style: AppTypography.titleSmall.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  _durationText(info.durationDays),
                  style: AppTypography.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.9)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CompletionStat(
                  icon: Icons.timer_rounded,
                  label: _durationShort(info.durationDays)),
              _CompletionStat(
                  icon: Icons.check_circle_rounded, label: '100%'),
              _CompletionStat(
                  icon: Icons.emoji_events_rounded,
                  label: info.level),
            ],
          ),
        ],
      ),
    );
  }

  String _durationText(int days) {
    if (days <= 1) return 'Completed within a day — amazing speed! ⚡';
    if (days < 7) return 'Completed within $days days — incredible pace! 🚀';
    if (days < 30) return 'Completed within $days days — well done! 💪';
    final weeks = (days / 7).round();
    return 'Completed in about $weeks weeks — steady progress! 📈';
  }

  String _durationShort(int days) {
    if (days <= 1) return '1 day';
    if (days < 7) return '$days days';
    final weeks = (days / 7).round();
    return '$weeks weeks';
  }
}

class _CompletionStat extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CompletionStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 20),
        const SizedBox(height: 4),
        Text(label,
            style: AppTypography.labelSmall.copyWith(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  NEXT LEVEL SUGGESTION CARD
// ─────────────────────────────────────────────

class _NextLevelSuggestionCard extends StatelessWidget {
  final dynamic course; // Course entity
  const _NextLevelSuggestionCard({required this.course});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.08),
            AppColors.onTertiaryContainer.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_upward_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ready for the next challenge?',
                        style: AppTypography.labelMedium
                            .copyWith(color: AppColors.primary)),
                    const SizedBox(height: 2),
                    Text(
                      'Start ${course.title} to improve your language further!',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () =>
                    context.push('/courses/curriculum/${course.id}'),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.rocket_launch_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text('Start ${course.level} Now →',
                          style: AppTypography.labelLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STAT CARD
// ─────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final LinearGradient gradient;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 14),
          Text(label, style: AppTypography.labelSmall.copyWith(color: Colors.white70)),
          const SizedBox(height: 4),
          Text(value,
              style: AppTypography.titleMedium
                  .copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  NEXT UP ITEM
// ─────────────────────────────────────────────

class _NextUpItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _NextUpItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.titleSmall.copyWith(color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: AppTypography.bodySmall
                            .copyWith(color: Colors.white70)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.chevron_right_rounded,
                    color: iconColor, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
