import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:intl/intl.dart';

import '../models/chant_session.dart';
import '../models/daily_log.dart';

class CounterController extends GetxController with WidgetsBindingObserver {
  // ============================================================
  // REACTIVE STATE
  // ============================================================

  var count = 0.obs;
  var target = 18.obs;

    var isAudioEnabled = true.obs;
  var isVibrationEnabled = true.obs;
  var isWakeLockEnabled = false.obs;

  var streak = 0.obs;
  var todayCount = 0.obs;

  // ============================================================
  // HIVE
  // ============================================================

  late Box<ChantSession> sessionBox;
  late Box<DailyLog> dailyBox;
  late Box settingsBox;

  // ============================================================
  // SERVICES
  // ============================================================

  final AudioPlayer _audioPlayer = AudioPlayer();

  // Cache vibrator availability.
  // We don't want to call Vibration.hasVibrator()
  // on every single tap.
  bool _hasVibrator = false;

  // ============================================================
  // INITIALIZATION
  // ============================================================

  @override
  void onInit() {
    super.onInit();

    WidgetsBinding.instance.addObserver(this);
    _initHive();
    _initVibration();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      updateStreak();
    }
  }
  // onInit()   - > Registers the controller
  //    ->   The app is backgrounded and later returns For example, the user opens the app again
  //didChangeAppLifecycleState(resumed)   -->   Flutter notifies the registered observer
  //updateStreak()   -> Recalculates today's count and the streak

  // ============================================================
  // HIVE INITIALIZATION
  // ============================================================

  void _initHive() {
    sessionBox = Hive.box<ChantSession>('sessions');
    dailyBox = Hive.box<DailyLog>('daily_logs');
    settingsBox = Hive.box('settings');

    // Load saved settings
    target.value = settingsBox.get(
      'target',
      defaultValue: 18,
    );

    isAudioEnabled.value = settingsBox.get(
      'audio',
      defaultValue: true,
    );

    isVibrationEnabled.value = settingsBox.get(
      'vibration',
      defaultValue: true,
    );

    // Calculate the correct streak when app starts.
    //
    // This is okay because we only need to rebuild the streak
    // from the database when the controller starts.
    updateStreak();
  }

  // ============================================================
  // VIBRATION INITIALIZATION
  // ============================================================

  Future<void> _initVibration() async {
    _hasVibrator = await Vibration.hasVibrator();
  }

  // ============================================================
  // MAIN COUNTER
  // ============================================================

  void increment() {
    // 1. Increase current session count
    count.value++;

    // 2. Play sound/vibration
    _playFeedback();

    // 3. Update today's total
    _updateDailyLog();
  }

  // ============================================================
  // RESET CURRENT SESSION
  // ============================================================

  void resetCounter() {
    count.value = 0;
  }

  // ============================================================
  // TARGET
  // ============================================================

  void setTarget(int newTarget) {
    target.value = newTarget;

    settingsBox.put(
      'target',
      newTarget,
    );
  }

  // ============================================================
  // AUDIO
  // ============================================================

  void toggleAudio() {
    isAudioEnabled.value = !isAudioEnabled.value;

    settingsBox.put(
      'audio',
      isAudioEnabled.value,
    );
  }

  // ============================================================
  // VIBRATION
  // ============================================================

  void toggleVibration() {
    isVibrationEnabled.value =
    !isVibrationEnabled.value;

    settingsBox.put(
      'vibration',
      isVibrationEnabled.value,
    );
  }

  // ============================================================
  // WAKE LOCK
  // ============================================================

  void toggleWakeLock() {
    isWakeLockEnabled.value =
    !isWakeLockEnabled.value;

    if (isWakeLockEnabled.value) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }
  }

  // ============================================================
  // FEEDBACK
  // ============================================================

  // Future<void> _playFeedback() async {
  //   // -------------------------
  //   // VIBRATION
  //   // -------------------------
  //
  //   if (isVibrationEnabled.value && _hasVibrator) {
  //     Vibration.vibrate(
  //       duration: 40,
  //     );
  //   }
  //
  //   // -------------------------
  //   // AUDIO
  //   // -------------------------
  //
  //   if (isAudioEnabled.value) {
  //     await _audioPlayer.play(
  //       AssetSource('sounds/tick.mp3'),
  //     );
  //   }
  // }
  Future<void> _playFeedback() async {
    // Vibration
    if (isVibrationEnabled.value && _hasVibrator) {
      Vibration.vibrate(duration: 40);
    }

    // Audio
    if (isAudioEnabled.value) {
      await _audioPlayer.stop();

      if (count.value > 0 && count.value % target.value == 0) {
        await _audioPlayer.play(
          AssetSource('sounds/target-reached.mp3'),
        );
      } else {
        await _audioPlayer.play(
          AssetSource('sounds/tick.mp3'),
        );
      }
    }
  }

  // ============================================================
  // SAVE SESSION
  // ============================================================

  void saveSession(String name) {
    // Don't save empty sessions.
    if (count.value == 0) {
      return;
    }

    final session = ChantSession(
      name: name,
      count: count.value,
      date: DateTime.now(),
    );

    sessionBox.add(session);

    // Reset only the current session.
    //
    // IMPORTANT:
    // Today's total is NOT reset.
    resetCounter();
  }

  // ============================================================
  // UPDATE DAILY LOG
  // ============================================================

  void _updateDailyLog() {
    final todayKey =
    DateFormat('yyyy-MM-dd').format(
      DateTime.now(),
    );

    final existingLog = dailyBox.get(todayKey);

    // ------------------------------------------------------------
    // CASE 1:
    // Today's log already exists
    // ------------------------------------------------------------

    if (existingLog != null) {
      // Remember whether today was previously inactive.
      final wasZero = existingLog.count == 0;

      // Increase today's total.
      existingLog.count++;

      // Save updated Hive object.
      existingLog.save();

      // Update reactive UI immediately.
      todayCount.value = existingLog.count;

      // ----------------------------------------------------------
      // IMPORTANT OPTIMIZATION
      //
      // Only update the streak when today changes from:
      //
      //     0 chants → 1 chant
      //
      // Subsequent taps don't need to recalculate the streak.
      // ----------------------------------------------------------

      if (wasZero) {
        updateStreak();
      }

      return;
    }

    // ------------------------------------------------------------
    // CASE 2:
    // No log exists for today
    // ------------------------------------------------------------

    final newLog = DailyLog(
      dateKey: todayKey,
      count: 1,
    );

    dailyBox.put(
      todayKey,
      newLog,
    );

    // Update today's count in UI.
    todayCount.value = 1;

    // This is the first chant of the day,
    // so streak needs to be updated.
    updateStreak();
  }

  // ============================================================
  // REBUILD STREAK FROM DATABASE
  // ============================================================

  void updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = DateFormat('yyyy-MM-dd').format(today);

    final todayLog = dailyBox.get(todayKey);
    final int currentTodayCount = todayLog?.count ?? 0;

    todayCount.value = currentTodayCount;

    // ------------------------------------------------------------
    // Calculate streak:
    // - If user has chanted today, include today in the streak.
    // - If user has NOT chanted today yet, the day is still ongoing.
    //   Their streak from yesterday remains preserved!
    // - If yesterday was also inactive, then streak is broken (0).
    // ------------------------------------------------------------
    DateTime checkDate = (currentTodayCount > 0)
        ? today
        : DateTime(today.year, today.month, today.day - 1);

    int currentStreak = 0;

    while (true) {
      final key = DateFormat('yyyy-MM-dd').format(checkDate);
      final log = dailyBox.get(key);

      if (log != null && log.count > 0) {
        currentStreak++;
        checkDate = DateTime(checkDate.year, checkDate.month, checkDate.day - 1);
      } else {
        break;
      }
    }

    streak.value = currentStreak;
  }

  // ============================================================
  // CLEANUP
  // ============================================================

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _audioPlayer.dispose();

    // Make sure wake lock is disabled when
    // the controller is destroyed.
    WakelockPlus.disable();

    super.onClose();
  }
}