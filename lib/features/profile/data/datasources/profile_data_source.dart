import '../../domain/entities/profile.dart';

/// Mock profile data source.
class ProfileDataSource {
  static const Profile mockProfile = Profile(
    userName: 'Alex Schmidt',
    level: 'A2',
    totalXp: 2450,
    streakDays: 12,
    skills: SkillProficiency(
      reading: 0.82,
      writing: 0.64,
      speaking: 0.45,
      listening: 0.78,
    ),
    recentAssignments: [
      AssignmentResult(
        title: 'A2 Reading Comprehension',
        type: 'reading',
        score: 0.92,
        date: '2026-03-22',
      ),
      AssignmentResult(
        title: 'Grammar: Akkusativ',
        type: 'grammar',
        score: 0.88,
        date: '2026-03-18',
      ),
      AssignmentResult(
        title: 'Listening: Podcast Ep. 2',
        type: 'listening',
        score: 0.75,
        date: '2026-03-15',
      ),
      AssignmentResult(
        title: 'Writing: Informal Letter',
        type: 'writing',
        score: 0.70,
        date: '2026-03-12',
      ),
      AssignmentResult(
        title: 'Speaking: Self-Introduction',
        type: 'speaking',
        score: 0.85,
        date: '2026-03-10',
      ),
    ],
    nextStepStrategy:
        'Focus on improving your Speaking proficiency. Try completing 2 Sprechen exercises daily and practice with the pronunciation guide.',
    achievements: [
      Achievement(
        id: 'streak_3',
        title: '3-Day Streak',
        description: 'Complete tasks for 3 consecutive days.',
        iconUrl: '🔥',
        isUnlocked: true,
      ),
      Achievement(
        id: 'xp_1000',
        title: 'XP Hunter',
        description: 'Earn a total of 1000 XP.',
        iconUrl: '⭐',
        isUnlocked: true,
      ),
      Achievement(
        id: 'grammar_master',
        title: 'Grammar Master',
        description: 'Score 80% or higher on 5 grammar tasks.',
        iconUrl: '🧠',
        isUnlocked: false,
      ),
      Achievement(
        id: 'task_finisher',
        title: 'Task Finisher',
        description: 'Complete 20 tasks in total.',
        iconUrl: '✅',
        isUnlocked: false,
      ),
    ],
  );
}
