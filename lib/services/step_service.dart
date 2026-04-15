import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:health/health.dart';

class StepService {
  static const String boxName = 'steps_box';
  Box get _box => Hive.box(boxName);
  String get _todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());
  static const int dailyGoal = 10000;

  final Health _health = Health();

  int getTodaySteps() => _box.get(_todayKey, defaultValue: 0) as int;
  double get todayProgress => getTodaySteps() / dailyGoal;

  /// Sync steps from Google Fit / Health Connect / Apple Health
  Future<int> syncFromHealthPlatform() async {
    try {
      final types = [HealthDataType.STEPS];
      final permissions = [HealthDataAccess.READ];
      bool ok = await _health.hasPermissions(types, permissions: permissions) ?? false;
      if (!ok) {
        ok = await _health.requestAuthorization(types, permissions: permissions);
        if (!ok) return getTodaySteps();
      }
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);
      final steps = await _health.getTotalStepsInInterval(midnight, now);
      if (steps != null && steps > 0) {
        await _box.put(_todayKey, steps);
        return steps;
      }
    } catch (_) {}
    return getTodaySteps();
  }

  Future<void> addSteps(int steps) async {
    final current = getTodaySteps();
    await _box.put(_todayKey, current + steps);
  }

  Future<void> reset() async => await _box.put(_todayKey, 0);

  Map<String, int> getWeeklyData() {
    final data = <String, int>{};
    for (int i = 6; i >= 0; i--) {
      final d = DateTime.now().subtract(Duration(days: i));
      final key = DateFormat('yyyy-MM-dd').format(d);
      data[DateFormat('E').format(d)] = _box.get(key, defaultValue: 0) as int;
    }
    return data;
  }
}
