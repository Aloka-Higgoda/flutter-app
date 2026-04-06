import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Beautiful informational screen about German language levels A1→B2.
/// Explains what each level covers, why to study it, and the benefits.
class CurriculumInfoScreen extends StatefulWidget {
  const CurriculumInfoScreen({super.key});

  @override
  State<CurriculumInfoScreen> createState() => _CurriculumInfoScreenState();
}

class _CurriculumInfoScreenState extends State<CurriculumInfoScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _headerFade;
  late final Animation<double> _card1Fade;
  late final Animation<double> _card2Fade;
  late final Animation<double> _card3Fade;
  late final Animation<double> _card4Fade;
  late final Animation<Offset> _card1Slide;
  late final Animation<Offset> _card2Slide;
  late final Animation<Offset> _card3Slide;
  late final Animation<Offset> _card4Slide;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _headerFade = _fade(0.0, 0.25);
    _card1Fade = _fade(0.15, 0.35);
    _card2Fade = _fade(0.25, 0.45);
    _card3Fade = _fade(0.35, 0.55);
    _card4Fade = _fade(0.45, 0.65);
    _card1Slide = _slide(0.15, 0.4);
    _card2Slide = _slide(0.25, 0.5);
    _card3Slide = _slide(0.35, 0.6);
    _card4Slide = _slide(0.45, 0.7);
    _footerFade = _fade(0.6, 0.85);

    _ctrl.forward();
  }

  Animation<double> _fade(double start, double end) {
    return Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Interval(start, end, curve: Curves.easeOut)),
    );
  }

  Animation<Offset> _slide(double start, double end) {
    return Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: Interval(start, end, curve: Curves.easeOutCubic)),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Gradient background ──
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1E1B4B), // Deep indigo
                  Color(0xFF312E81), // Indigo 900
                  Color(0xFF3B0764), // Purple 950
                ],
              ),
            ),
          ),

          // ── Decorative elements ──
          Positioned(
            top: -60,
            left: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF7C3AED).withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF4F46E5).withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Content ──
          Positioned.fill(
              child: SafeArea(
                child: Column(
              children: [
                // ── App Bar ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: FadeTransition(
                    opacity: _headerFade,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                            ),
                            child: const Icon(Icons.arrow_back_rounded,
                                color: Colors.white, size: 20),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Our Curriculum',
                          style: AppTypography.titleLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: AppColors.splashButtonGradient,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.school_rounded, color: Colors.white, size: 14),
                              const SizedBox(width: 6),
                              Text('4 Levels',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Scrollable Body ──
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),

                        // ── Hero Section ──
                        FadeTransition(
                          opacity: _headerFade,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withValues(alpha: 0.1),
                                  Colors.white.withValues(alpha: 0.04),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Column(
                              children: [
                                // Logo
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                                        blurRadius: 24,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Image.network(
                                      'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/logo/logo.png',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Your Path to German Fluency',
                                  style: AppTypography.headlineSmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Our structured curriculum takes you from complete beginner to upper-intermediate level, one step at a time.',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    height: 1.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),

                                // Progress path visual
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _LevelDot(label: 'A1', color: const Color(0xFF34D399)),
                                    _PathLine(),
                                    _LevelDot(label: 'A2', color: const Color(0xFF60A5FA)),
                                    _PathLine(),
                                    _LevelDot(label: 'B1', color: const Color(0xFFFBBF24)),
                                    _PathLine(),
                                    _LevelDot(label: 'B2', color: const Color(0xFFF472B6)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Section Title ──
                        FadeTransition(
                          opacity: _card1Fade,
                          child: Text(
                            'Explore Each Level',
                            style: AppTypography.titleLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FadeTransition(
                          opacity: _card1Fade,
                          child: Text(
                            'Tap to learn more about each course level',
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ── A1 Card ──
                        SlideTransition(
                          position: _card1Slide,
                          child: FadeTransition(
                            opacity: _card1Fade,
                            child: _LevelCard(
                              level: 'A1',
                              title: 'Beginner',
                              subtitle: 'Start from Zero',
                              gradientColors: const [Color(0xFF059669), Color(0xFF34D399)],
                              icon: Icons.rocket_launch_rounded,
                              description:
                                  'Start your German journey! Learn to introduce yourself, order food, ask for directions, and handle everyday conversations. You\'ll master basic grammar, essential vocabulary (500+ words), and key phrases for survival in German-speaking countries.',
                              benefits: const [
                                'Greet people and introduce yourself confidently',
                                'Navigate daily situations — shopping, dining, travel',
                                'Understand basic German texts and signs',
                                'Build a strong foundation in pronunciation & grammar',
                              ],
                              duration: '8-12 weeks',
                              modules: '6 Modules, 48 Lessons',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── A2 Card ──
                        SlideTransition(
                          position: _card2Slide,
                          child: FadeTransition(
                            opacity: _card2Fade,
                            child: _LevelCard(
                              level: 'A2',
                              title: 'Elementary',
                              subtitle: 'Build Confidence',
                              gradientColors: const [Color(0xFF2563EB), Color(0xFF60A5FA)],
                              icon: Icons.trending_up_rounded,
                              description:
                                  'Expand your horizons! Discuss your hobbies, describe your work, talk about past events, and express your opinions. Dive deeper into German grammar including past tense, modal verbs, and subordinate clauses.',
                              benefits: const [
                                'Have meaningful conversations about familiar topics',
                                'Write emails, messages, and short paragraphs',
                                'Understand the main points of clear spoken German',
                                'Express plans, experiences, and preferences',
                              ],
                              duration: '10-14 weeks',
                              modules: '8 Modules, 56 Lessons',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── B1 Card ──
                        SlideTransition(
                          position: _card3Slide,
                          child: FadeTransition(
                            opacity: _card3Fade,
                            child: _LevelCard(
                              level: 'B1',
                              title: 'Intermediate',
                              subtitle: 'Gain Independence',
                              gradientColors: const [Color(0xFFD97706), Color(0xFFFBBF24)],
                              icon: Icons.auto_awesome_rounded,
                              description:
                                  'Become an independent German speaker! Handle complex conversations, understand news and articles, discuss abstract topics, and write detailed texts. This level is the gateway to living and working in Germany.',
                              benefits: const [
                                'Travel independently in German-speaking countries',
                                'Discuss news, culture, and current events',
                                'Write coherent texts on familiar subjects',
                                'Required for many German visa applications',
                              ],
                              duration: '12-16 weeks',
                              modules: '10 Modules, 64 Lessons',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── B2 Card ──
                        SlideTransition(
                          position: _card4Slide,
                          child: FadeTransition(
                            opacity: _card4Fade,
                            child: _LevelCard(
                              level: 'B2',
                              title: 'Upper Intermediate',
                              subtitle: 'Master Fluency',
                              gradientColors: const [Color(0xFFDB2777), Color(0xFFF472B6)],
                              icon: Icons.workspace_premium_rounded,
                              description:
                                  'Achieve near-fluency! Understand complex technical and academic texts, engage in debates, express nuanced viewpoints, and communicate spontaneously with native speakers. This is the level for university studies and professional careers in Germany.',
                              benefits: const [
                                'Study at German universities (admission requirement)',
                                'Work professionally in German-speaking environments',
                                'Understand complex texts, films, and literature',
                                'Express yourself fluently and spontaneously',
                              ],
                              duration: '14-20 weeks',
                              modules: '12 Modules, 72 Lessons',
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Why Learn German Section ──
                        FadeTransition(
                          opacity: _footerFade,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  const Color(0xFFF472B6).withValues(alpha: 0.15),
                                  const Color(0xFFFBBF24).withValues(alpha: 0.1),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text('🇩🇪', style: TextStyle(fontSize: 40)),
                                const SizedBox(height: 12),
                                Text(
                                  'Why Learn German?',
                                  style: AppTypography.titleLarge.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _WhyBullet(
                                  emoji: '💼',
                                  text: 'Germany has Europe\'s largest economy — open massive career opportunities',
                                ),
                                _WhyBullet(
                                  emoji: '🎓',
                                  text: 'Free or low-cost university education in Germany for international students',
                                ),
                                _WhyBullet(
                                  emoji: '🌍',
                                  text: '130+ million German speakers worldwide — the most spoken native language in Europe',
                                ),
                                _WhyBullet(
                                  emoji: '🧠',
                                  text: 'German precision thinking enhances your cognitive and analytical abilities',
                                ),
                                _WhyBullet(
                                  emoji: '🏛️',
                                  text: 'Access rich culture — Goethe, Kafka, Beethoven, and cutting-edge science',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── CTA Button ──
                        FadeTransition(
                          opacity: _footerFade,
                          child: Container(
                            width: double.infinity,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: AppColors.splashButtonGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFF472B6).withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => context.pop(),
                                borderRadius: BorderRadius.circular(16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.arrow_back_rounded,
                                        color: Colors.white, size: 20),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Back to NovaLingua',
                                      style: AppTypography.titleMedium.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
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
);
  }
}

// ─────────────────────────────────────────────
//  LEVEL CARD — Expandable course info
// ─────────────────────────────────────────────

class _LevelCard extends StatefulWidget {
  final String level;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final IconData icon;
  final String description;
  final List<String> benefits;
  final String duration;
  final String modules;

  const _LevelCard({
    required this.level,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.icon,
    required this.description,
    required this.benefits,
    required this.duration,
    required this.modules,
  });

  @override
  State<_LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<_LevelCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _expandCtrl;
  late final Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _expandCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _expandAnim = CurvedAnimation(parent: _expandCtrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _expandCtrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _expandCtrl.forward();
    } else {
      _expandCtrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainColor = widget.gradientColors.last;

    return GestureDetector(
      onTap: _toggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _expanded
                ? widget.gradientColors
                : [
                    Colors.white.withValues(alpha: 0.08),
                    Colors.white.withValues(alpha: 0.04),
                  ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _expanded
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.1),
            width: _expanded ? 1.5 : 1,
          ),
          boxShadow: _expanded
              ? [
                  BoxShadow(
                    color: widget.gradientColors.first.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header Row ──
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: widget.gradientColors),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: widget.gradientColors.first.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.level,
                      style: AppTypography.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: AppTypography.titleSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white.withValues(alpha: 0.7),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),

            // ── Expandable Content ──
            SizeTransition(
              sizeFactor: _expandAnim,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // Duration & Modules row
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.timer_outlined,
                        label: widget.duration,
                        color: mainColor,
                      ),
                      const SizedBox(width: 10),
                      _InfoChip(
                        icon: Icons.library_books_outlined,
                        label: widget.modules,
                        color: mainColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Description
                  Text(
                    widget.description,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Benefits header
                  Row(
                    children: [
                      Icon(widget.icon, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'What You\'ll Achieve',
                        style: AppTypography.titleSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Benefits list
                  ...widget.benefits.map((b) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 14),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                b,
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HELPER WIDGETS
// ─────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LevelDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _PathLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.15),
            Colors.white.withValues(alpha: 0.4),
            Colors.white.withValues(alpha: 0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}

class _WhyBullet extends StatelessWidget {
  final String emoji;
  final String text;

  const _WhyBullet({required this.emoji, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
