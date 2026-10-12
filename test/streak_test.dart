import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:prayercount/models/daily_log.dart';
import 'package:prayercount/models/chant_session.dart';

void main() {
  late Directory tempDir;
  late Box<DailyLog> dailyBox;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(DailyLogAdapter());
    }
    dailyBox = await Hive.openBox<DailyLog>('daily_logs');
  });

  tearDown(() async {
    await dailyBox.close();
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  int calculateStreak(Box<DailyLog> box) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = DateFormat('yyyy-MM-dd').format(today);

    final todayLog = box.get(todayKey);
    final int currentTodayCount = todayLog?.count ?? 0;

    DateTime checkDate = (currentTodayCount > 0)
        ? today
        : DateTime(today.year, today.month, today.day - 1);

    int currentStreak = 0;

    while (true) {
      final key = DateFormat('yyyy-MM-dd').format(checkDate);
      final log = box.get(key);

      if (log != null && log.count > 0) {
        currentStreak++;
        checkDate = DateTime(checkDate.year, checkDate.month, checkDate.day - 1);
      } else {
        break;
      }
    }

    return currentStreak;
  }

  test('User chanted for 2 days; opening on day 3 before chanting displays streak 2', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final day1 = DateTime(today.year, today.month, today.day - 2);
    final day2 = DateTime(today.year, today.month, today.day - 1);

    final day1Key = DateFormat('yyyy-MM-dd').format(day1);
    final day2Key = DateFormat('yyyy-MM-dd').format(day2);

    await dailyBox.put(day1Key, DailyLog(dateKey: day1Key, count: 108));
    await dailyBox.put(day2Key, DailyLog(dateKey: day2Key, count: 108));

    // Day 3 morning: no chant yet today
    final streak = calculateStreak(dailyBox);
    expect(streak, equals(2));
  });

  test('User counts on day 3 after 2 consecutive days -> streak increases to 3', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final day1 = DateTime(today.year, today.month, today.day - 2);
    final day2 = DateTime(today.year, today.month, today.day - 1);

    final day1Key = DateFormat('yyyy-MM-dd').format(day1);
    final day2Key = DateFormat('yyyy-MM-dd').format(day2);
    final day3Key = DateFormat('yyyy-MM-dd').format(today);

    await dailyBox.put(day1Key, DailyLog(dateKey: day1Key, count: 108));
    await dailyBox.put(day2Key, DailyLog(dateKey: day2Key, count: 108));

    // First chant on day 3
    await dailyBox.put(day3Key, DailyLog(dateKey: day3Key, count: 1));

    final streak = calculateStreak(dailyBox);
    expect(streak, equals(3));
  });

  test('User missed yesterday -> streak is 0 on current day before chanting', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final day1 = DateTime(today.year, today.month, today.day - 2);
    // Yesterday (day - 1) is NOT recorded

    final day1Key = DateFormat('yyyy-MM-dd').format(day1);
    await dailyBox.put(day1Key, DailyLog(dateKey: day1Key, count: 108));

    final streak = calculateStreak(dailyBox);
    expect(streak, equals(0));
  });

  test('User missed yesterday and chants today -> new streak of 1 starts', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final day1 = DateTime(today.year, today.month, today.day - 2);
    final day1Key = DateFormat('yyyy-MM-dd').format(day1);
    await dailyBox.put(day1Key, DailyLog(dateKey: day1Key, count: 108));

    final todayKey = DateFormat('yyyy-MM-dd').format(today);
    await dailyBox.put(todayKey, DailyLog(dateKey: todayKey, count: 1));

    final streak = calculateStreak(dailyBox);
    expect(streak, equals(1));
  });
}
