import 'package:shared_preferences/shared_preferences.dart';

class XpService {
  static const String _keyTotalXp = 'total_xp';

  // XP required for each level (cumulative)
  // This creates a gentle progression curve
  static int xpForLevel(int level) {
    if (level <= 1) return 0;
    // Formula: 100 * (level - 1) * level / 2
    // Level 2: 100, Level 3: 300, Level 4: 600, Level 5: 1000
    return 100 * (level - 1) * level ~/ 2;
  }

  // Calculate current level from total XP
  static int calculateLevel(int totalXp) {
    int level = 1;
    while (xpForLevel(level + 1) <= totalXp) {
      level++;
    }
    return level;
  }

  // Calculate XP progress within current level
  static LevelProgress getLevelProgress(int totalXp) {
    final currentLevel = calculateLevel(totalXp);
    final xpForCurrentLevel = xpForLevel(currentLevel);
    final xpForNextLevel = xpForLevel(currentLevel + 1);
    final xpInCurrentLevel = totalXp - xpForCurrentLevel;
    final xpNeededForNextLevel = xpForNextLevel - xpForCurrentLevel;
    final progress = xpInCurrentLevel / xpNeededForNextLevel;

    return LevelProgress(
      currentLevel: currentLevel,
      xpInCurrentLevel: xpInCurrentLevel,
      xpNeededForNextLevel: xpNeededForNextLevel,
      progress: progress.clamp(0.0, 1.0),
      totalXp: totalXp,
    );
  }

  Future<SessionResult> commitSession({required int secondsSpent}) async {
    final prefs = await SharedPreferences.getInstance();

    // XP = 1 per second spent
    final xpEarned = secondsSpent;
    final currentXp = prefs.getInt(_keyTotalXp) ?? 0;
    final newTotalXp = currentXp + xpEarned;

    // Calculate level info before and after
    final oldLevelProgress = getLevelProgress(currentXp);
    final newLevelProgress = getLevelProgress(newTotalXp);
    final didLevelUp =
        newLevelProgress.currentLevel > oldLevelProgress.currentLevel;

    await prefs.setInt(_keyTotalXp, newTotalXp);

    return SessionResult(
      secondsSpent: secondsSpent,
      xpEarned: xpEarned,
      totalXp: newTotalXp,
      oldLevelProgress: oldLevelProgress,
      newLevelProgress: newLevelProgress,
      didLevelUp: didLevelUp,
    );
  }

  Future<int> getTotalXp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyTotalXp) ?? 0;
  }

  Future<LevelProgress> getCurrentLevelProgress() async {
    final totalXp = await getTotalXp();
    return getLevelProgress(totalXp);
  }
}

class SessionResult {
  final int secondsSpent;
  final int xpEarned;
  final int totalXp;
  final LevelProgress oldLevelProgress;
  final LevelProgress newLevelProgress;
  final bool didLevelUp;

  const SessionResult({
    required this.secondsSpent,
    required this.xpEarned,
    required this.totalXp,
    required this.oldLevelProgress,
    required this.newLevelProgress,
    required this.didLevelUp,
  });
}

class LevelProgress {
  final int currentLevel;
  final int xpInCurrentLevel;
  final int xpNeededForNextLevel;
  final double progress; // 0.0 to 1.0
  final int totalXp;

  const LevelProgress({
    required this.currentLevel,
    required this.xpInCurrentLevel,
    required this.xpNeededForNextLevel,
    required this.progress,
    required this.totalXp,
  });
}
