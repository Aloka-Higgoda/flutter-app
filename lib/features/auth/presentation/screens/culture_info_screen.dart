import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Beautiful informational screen about German culture.
/// Built with a premium, magazine-style layout to WOW the user.
class CultureInfoScreen extends StatefulWidget {
  const CultureInfoScreen({super.key});

  @override
  State<CultureInfoScreen> createState() => _CultureInfoScreenState();
}

class _CultureInfoScreenState extends State<CultureInfoScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slideUp;

  final ScrollController _scrollController = ScrollController();

  // Images provided by user
  final String heroImage =
      'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/logo/culture%201.png';
  final List<String> galleryImages = [
    'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/logo/culture%202.png',
    'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/logo/culture%20%203.png',
    'https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/logo/culture%204.png',
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));

    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _slideUp = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Very dark slate (modern)
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // ── Premium Parallax Header ──
          SliverAppBar(
            expandedHeight: 400.0,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF0F172A),
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 24, bottom: 24, right: 24),
              title: Text(
                'Cultural Depth',
                style: AppTypography.headlineSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.6),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    heroImage,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) =>
                        Container(color: Colors.grey[900]),
                  ),
                  // Gradient to fade smoothly into the background
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.4),
                          Colors.transparent,
                          const Color(0xFF0F172A), // Matches Scaffold background
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Scrollable Body ──
          SliverToBoxAdapter(
            child: SlideTransition(
              position: _slideUp,
              child: FadeTransition(
                opacity: _fade,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Intro Text
                      Text(
                        'Experience Germany\nBeyond Words',
                        style: AppTypography.displaySmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Language is deeply intertwined with culture. To truly master German, you must understand the traditions, mindset, and historical context of the people who speak it.',
                        style: AppTypography.bodyLarge.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 48),

                      // ── Magazine Style Feature 1 ──
                      _MagazineFeature(
                        imageUrl: galleryImages[0],
                        title: 'Rich History & Arts',
                        subtitle: 'The Land of Poets and Thinkers',
                        description:
                            'From classical composers like Beethoven and Bach to modern Berlin street art. Explore the thoughts of Kant and Goethe, and discover how Germany\'s complex past shaped its modern identity.',
                        isReversed: false,
                        color: const Color(0xFFFBBF24),
                      ),
                      const SizedBox(height: 48),

                      // ── Magazine Style Feature 2 ──
                      _MagazineFeature(
                        imageUrl: galleryImages[1],
                        title: 'Traditions & Festivals',
                        subtitle: 'Celebrate Life Authentically',
                        description:
                            'Experience the magic of authentic Weihnachtsmarkte (Christmas markets), the global phenomenon of Oktoberfest, and regional dialects that change drastically from Bavaria to Hamburg.',
                        isReversed: true,
                        color: const Color(0xFFF472B6),
                      ),
                      const SizedBox(height: 48),

                      // ── Magazine Style Feature 3 ──
                      _MagazineFeature(
                        imageUrl: galleryImages[2],
                        title: 'German Etiquette',
                        subtitle: 'Directness & Respect',
                        description:
                            'Learn the unwritten rules: why punctuality is more than a stereotype, the difference between "Du" and "Sie", and how straightforward communication builds profound trust.',
                        isReversed: false,
                        color: const Color(0xFF34D399),
                      ),
                      const SizedBox(height: 56),

                      // ── Interactive Info Cards ──
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.08),
                              Colors.white.withValues(alpha: 0.03),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.psychology_alt_rounded,
                                color: Colors.white, size: 48),
                            const SizedBox(height: 16),
                            Text(
                              'Did you know?',
                              style: AppTypography.titleLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Knowing the culture drastically improves your language retention by creating emotional and visual connections to words.',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyMedium.copyWith(
                                color: Colors.white.withValues(alpha: 0.7),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      // ── CTA Button ──
                      Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: AppColors.splashButtonGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  const Color(0xFFF472B6).withValues(alpha: 0.3),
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
                      const SizedBox(height: 40),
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
//  MAGAZINE STYLE FEATURE WIDGET
// ─────────────────────────────────────────────

class _MagazineFeature extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String subtitle;
  final String description;
  final bool isReversed;
  final Color color;

  const _MagazineFeature({
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.isReversed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // ── Build Image Component ──
    final imageWidget = Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, stack) =>
                  Container(color: Colors.grey[800]),
            ),
          ),
          // Subtle gradient overlay for extra premium feel
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.5),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.4],
              ),
            ),
          ),
        ],
      ),
    );

    // ── Build Text Component ──
    final textWidget = Column(
      crossAxisAlignment:
          isReversed ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          subtitle.toUpperCase(),
          style: AppTypography.labelMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: AppTypography.headlineSmall.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          textAlign: isReversed ? TextAlign.right : TextAlign.left,
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white.withValues(alpha: 0.7),
            height: 1.6,
          ),
          textAlign: isReversed ? TextAlign.right : TextAlign.left,
        ),
      ],
    );

    return Column(
      children: [
        if (!isReversed) ...[
          imageWidget,
          const SizedBox(height: 24),
          textWidget,
        ] else ...[
          textWidget,
          const SizedBox(height: 24),
          imageWidget,
        ],
      ],
    );
  }
}
