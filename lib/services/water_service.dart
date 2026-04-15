import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class WaterService {
  static const String boxName = 'water_box';
  Box get _box => Hive.box(boxName);

  String get _todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  int getTodayIntake() => _box.get(_todayKey, defaultValue: 0) as int;

  Future<void> addGlass(int ml) async {
    final current = getTodayIntake();
    await _box.put(_todayKey, current + ml);
  }

  Future<void> removeGlass(int ml) async {
    final current = getTodayIntake();
    await _box.put(_todayKey, (current - ml).clamp(0, 99999));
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

  static const int dailyGoalMl = 2500;
  double get todayProgress => getTodayIntake() / dailyGoalMl;
}
