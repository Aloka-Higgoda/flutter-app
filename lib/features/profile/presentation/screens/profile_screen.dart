import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/profile.dart';
import '../cubit/profile_cubit.dart';

/// Profile & Grades screen — wired to ProfileCubit.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ProfileError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Failed to load profile',
                        style: AppTypography.bodyMedium),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<ProfileCubit>().loadProfile(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            if (state is ProfileLoaded) {
              return _buildContent(state.profile);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildContent(Profile p) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          // Header
          Center(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: p.avatarUrl == null
                            ? AppColors.primaryGradient
                            : null,
                        color: AppColors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                        image: p.avatarUrl != null
                            ? DecorationImage(
                                image: p.avatarUrl!.startsWith('http')
                                    ? NetworkImage(p.avatarUrl!) as ImageProvider
                                    : FileImage(File(p.avatarUrl!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: p.avatarUrl == null
                          ? Center(
                              child: Text(
                                  p.userName.isNotEmpty
                                      ? p.userName
                                          .split(' ')
                                          .map((w) => w.isNotEmpty ? w[0] : '')
                                          .take(2)
                                          .join()
                                          .toUpperCase()
                                      : '?',
                                  style: AppTypography.headlineSmall
                                      .copyWith(color: Colors.white)),
                            )
                          : null,
                    ),
                    Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () async {
                          final picker = ImagePicker();
                          final image = await picker.pickImage(
                              source: ImageSource.gallery);
                          if (image != null && mounted) {
                            if (context.mounted) {
                              context
                                  .read<ProfileCubit>()
                                  .updateProfile(avatarPath: image.path);
                            }
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.surface, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(p.userName, style: AppTypography.titleLarge),
                    const SizedBox(width: 8),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        final controller =
                            TextEditingController(text: p.userName);
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppColors.surfaceContainerHigh,
                            title: const Text('Edit Username',
                                style: TextStyle(color: Colors.white)),
                            content: TextField(
                              controller: controller,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: 'New Username',
                                hintStyle: TextStyle(
                                    color: AppColors.onSurfaceVariant),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  if (controller.text.trim().isNotEmpty) {
                                    context.read<ProfileCubit>().updateProfile(
                                        name: controller.text.trim());
                                  }
                                  Navigator.pop(ctx);
                                },
                                child: const Text('Save'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_rounded,
                          color: AppColors.outline, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Level ${p.level}',
                      style: AppTypography.labelMedium
                          .copyWith(color: AppColors.primary)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Stats
          Row(
            children: [
              _stat(Icons.local_fire_department_rounded,
                  '${p.streakDays}', 'Day Streak', AppColors.secondary),
              const SizedBox(width: 12),
              _stat(Icons.star_rounded, '${p.totalXp}', 'Total XP',
                  AppColors.onTertiaryContainer),
            ],
          ),
          const SizedBox(height: 32),
          // Achievements
          if (p.achievements.isNotEmpty) ...[
            Text('Achievements',
                style: AppTypography.titleLarge
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.9,
              children: p.achievements.map((a) => _achievementCard(a)).toList(),
            ),
            const SizedBox(height: 32),
          ],
          // Skills
          Text('Skill Proficiency',
              style: AppTypography.titleLarge
                  .copyWith(color: AppColors.primary)),
          const SizedBox(height: 16),
          _skillBar('Reading', p.skills.reading, AppColors.readingOrange),
          const SizedBox(height: 14),
          _skillBar('Writing', p.skills.writing, AppColors.writingBlue),
          const SizedBox(height: 14),
          _skillBar('Speaking', p.skills.speaking, AppColors.speakingTeal),
          const SizedBox(height: 14),
          _skillBar(
              'Listening', p.skills.listening, AppColors.listeningPurple),
          const SizedBox(height: 32),
          // Strategy
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color:
                  AppColors.onTertiaryContainer.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb_rounded,
                        color: AppColors.onTertiaryContainer, size: 20),
                    const SizedBox(width: 8),
                    Text('Next Step Strategy',
                        style: AppTypography.titleSmall.copyWith(
                            color: AppColors.onTertiaryContainer)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(p.nextStepStrategy,
                    style:
                        AppTypography.bodySmall.copyWith(height: 1.6)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Assignments
          if (p.recentAssignments.isNotEmpty) ...[
            Text('Recent Assignments',
                style: AppTypography.titleLarge
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: 16),
            ...p.recentAssignments.map((a) => _assignmentTile(a)),
            const SizedBox(height: 32),
          ],
          // Sign Out
          BlocListener<AuthCubit, AuthState>(
            listener: (context, state) {
              if (state is AuthUnauthenticated) {
                context.go('/welcome');
              }
            },
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.read<AuthCubit>().signOut(),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(
                      color: AppColors.error.withValues(alpha: 0.3)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String val, String label, Color c) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: c, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(val,
                    style: AppTypography.titleMedium
                        .copyWith(fontWeight: FontWeight.w700)),
                Text(label, style: AppTypography.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _skillBar(String name, double value, Color c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: AppTypography.titleSmall),
              Text('${(value * 100).round()}%',
                  style: AppTypography.labelLarge
                      .copyWith(color: c, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          AppProgressBar(
            progress: value,
            height: 8,
            fillGradient:
                LinearGradient(colors: [c, c.withValues(alpha: 0.5)]),
          ),
        ],
      ),
    );
  }

  Widget _assignmentTile(AssignmentResult a) {
    final pct = (a.score * 100).round();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title, style: AppTypography.titleSmall),
                const SizedBox(height: 2),
                Text(a.date,
                    style: AppTypography.labelSmall
                        .copyWith(color: AppColors.outline)),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: pct >= 80
                  ? AppColors.onTertiaryContainer
                      .withValues(alpha: 0.1)
                  : pct >= 60
                      ? AppColors.writingBlue.withValues(alpha: 0.1)
                      : AppColors.readingOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$pct%',
              style: AppTypography.labelMedium.copyWith(
                color: pct >= 80
                    ? AppColors.onTertiaryContainer
                    : pct >= 60
                        ? AppColors.writingBlue
                        : AppColors.readingOrange,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _achievementCard(Achievement a) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: a.isUnlocked
            ? AppColors.surfaceContainerLowest
            : AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: a.isUnlocked
              ? AppColors.primary.withValues(alpha: 0.3)
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: a.isUnlocked
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : AppColors.onSurfaceVariant.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Text(
              a.iconUrl,
              style: TextStyle(
                  fontSize: 28,
                  color: a.isUnlocked ? null : AppColors.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            a.title,
            style: AppTypography.titleSmall.copyWith(
              color: a.isUnlocked
                  ? AppColors.onSurface
                  : AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              a.description,
              style: AppTypography.labelSmall.copyWith(
                color: a.isUnlocked
                    ? AppColors.onSurfaceVariant
                    : AppColors.outline,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
