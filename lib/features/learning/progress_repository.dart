import 'package:shared_preferences/shared_preferences.dart';

// XP, étoiles par leçon et série de jours consécutifs
class ProgressRepository {
  final SharedPreferences _p;
  ProgressRepository(this._p);

  static Future<ProgressRepository> load() async =>
      ProgressRepository(await SharedPreferences.getInstance());

  int get xp => _p.getInt('xp') ?? 0;
  int get streak => _p.getInt('streak') ?? 0;
  int stars(int lesson) => _p.getInt('stars$lesson') ?? 0;
  bool isUnlocked(int lesson) => lesson == 0 || stars(lesson - 1) > 0;

  Future<void> saveResult(int lesson, int score, int total) async {
    final ratio = score / total;
    final n = score == total ? 3 : ratio >= .8 ? 2 : ratio >= .6 ? 1 : 0;
    if (n > stars(lesson)) await _p.setInt('stars$lesson', n);
    await _p.setInt('xp', xp + score * 10);
    await _updateStreak();
  }

  Future<void> _updateStreak() async {
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day)
            .millisecondsSinceEpoch ~/
        86400000;
    final last = _p.getInt('day') ?? 0;
    if (day == last) return;
    await _p.setInt('streak', day == last + 1 ? streak + 1 : 1);
    await _p.setInt('day', day);
  }
}
