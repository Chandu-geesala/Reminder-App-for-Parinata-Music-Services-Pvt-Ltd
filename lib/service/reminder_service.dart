import 'dart:io' show Platform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class ReminderService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  static Future<bool> initialize() async {
    try {
      print("🔧 Initializing ReminderService...");

      if (!Platform.isAndroid) {
        print("❌ Not Android platform");
        return false;
      }

      // Request permissions first
      await _requestAllPermissions();

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);

      final initialized = await _notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          print("📱 Notification tapped: ${response.payload}");
        },
      );

      _isInitialized = initialized ?? false;
      print("✅ ReminderService initialized: $_isInitialized");

      // Create notification channels
      await _createNotificationChannels();

      return _isInitialized;
    } catch (e) {
      print("❌ Failed to initialize ReminderService: $e");
      return false;
    }
  }

  static Future<void> _requestAllPermissions() async {
    try {
      print("🔐 Requesting permissions...");

      // Request notification permission (Android 13+)
      final notificationStatus = await Permission.notification.request();
      print("📱 Notification permission: $notificationStatus");

      // Request schedule exact alarm permission (Android 12+)
      if (Platform.isAndroid) {
        final alarmStatus = await Permission.scheduleExactAlarm.request();
        print("⏰ Schedule exact alarm permission: $alarmStatus");
      }

      // Request ignore battery optimization
      final batteryStatus = await Permission.ignoreBatteryOptimizations.request();
      print("🔋 Battery optimization permission: $batteryStatus");

    } catch (e) {
      print("❌ Error requesting permissions: $e");
    }
  }

  static Future<void> _createNotificationChannels() async {
    // General reminders channel
    const reminderChannel = AndroidNotificationChannel(
      'reminder_channel',
      'General Reminders',
      description: 'General app reminders',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      showBadge: true,
    );

    // Daily routine channel
    const routineChannel = AndroidNotificationChannel(
      'weekly_reminder_channel',
      'Daily Routine Reminders',
      description: 'Daily activity reminders',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      showBadge: true,
    );

    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(reminderChannel);
    await androidPlugin?.createNotificationChannel(routineChannel);

    print("📢 Notification channels created");
  }

  // Enhanced schedule reminder
  static Future<Map<String, dynamic>> scheduleReminder({
    required String title,
    required String description,
    required int value,
    required String unit,
  }) async {
    try {
      print("⏰ Scheduling reminder: $title in $value $unit");

      if (!_isInitialized) {
        print("❌ Service not initialized, reinitializing...");
        await initialize();
        if (!_isInitialized) {
          return {
            'success': false,
            'message': 'Notification service failed to initialize',
          };
        }
      }

      // Calculate scheduled time
      final now = tz.TZDateTime.now(tz.local);
      late tz.TZDateTime scheduledDate;

      switch (unit.toLowerCase()) {
        case 'seconds':
          scheduledDate = now.add(Duration(seconds: value));
          break;
        case 'minutes':
          scheduledDate = now.add(Duration(minutes: value));
          break;
        case 'hours':
          scheduledDate = now.add(Duration(hours: value));
          break;
        case 'days':
          scheduledDate = now.add(Duration(days: value));
          break;
        default:
          return {
            'success': false,
            'message': 'Invalid time unit. Use seconds, minutes, hours, or days.',
          };
      }

      print("📅 Current time: $now");
      print("📅 Scheduled time: $scheduledDate");
      print("⏳ Time difference: ${scheduledDate.difference(now).inSeconds} seconds");

      // Enhanced Android notification details
      const androidDetails = AndroidNotificationDetails(
        'reminder_channel',
        'General Reminders',
        channelDescription: 'General app reminders',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        icon: '@mipmap/ic_launcher',
        autoCancel: true,
        ongoing: false,
        showWhen: true,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
      );

      final notificationDetails = NotificationDetails(android: androidDetails);
      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      print("🔧 About to schedule notification:");
      print("   ID: $notificationId");
      print("   Title: $title");
      print("   Body: $description");
      print("   Time: $scheduledDate");

      await _notificationsPlugin.zonedSchedule(
        notificationId,
        title,
        description,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      print("✅ Notification scheduled with ID: $notificationId");

      // Verify it was scheduled
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      final found = pending.any((n) => n.id == notificationId);
      print("🔍 Verification: Notification found in pending list: $found");
      print("📊 Total pending notifications: ${pending.length}");

      return {
        'success': true,
        'message': 'Reminder scheduled for $value $unit from now!',
        'scheduledTime': scheduledDate.toString(),
        'notificationId': notificationId,
        'timeFromNow': '$value $unit',
        'verified': found,
      };
    } catch (e) {
      print("❌ Error scheduling reminder: $e");
      return {
        'success': false,
        'message': 'Failed to schedule reminder: $e',
      };
    }
  }

  // WEEKLY NOTIFICATION FOR DAILY ROUTINES - FIXED VERSION
  static Future<Map<String, dynamic>> scheduleWeeklyNotification({
    required String day,
    required TimeOfDay timeOfDay,
    required String activity,
  }) async {
    try {
      // Format time without context - FIXED
      final timeString = '${timeOfDay.hour.toString().padLeft(2, '0')}:${timeOfDay.minute.toString().padLeft(2, '0')}';
      print("📅 Scheduling weekly reminder for $day at $timeString");

      if (!_isInitialized) {
        await initialize();
        if (!_isInitialized) {
          return {
            'success': false,
            'message': 'Notification service not initialized',
          };
        }
      }

      const Map<String, int> dayMap = {
        'Monday': DateTime.monday,
        'Tuesday': DateTime.tuesday,
        'Wednesday': DateTime.wednesday,
        'Thursday': DateTime.thursday,
        'Friday': DateTime.friday,
        'Saturday': DateTime.saturday,
        'Sunday': DateTime.sunday,
      };

      int weekday = dayMap[day]!;
      tz.TZDateTime scheduledDate = _nextInstanceOfWeekdayTime(weekday, timeOfDay);

      const androidDetails = AndroidNotificationDetails(
        'weekly_reminder_channel',
        'Daily Routine Reminders',
        channelDescription: 'Daily activity reminders',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        icon: '@mipmap/ic_launcher',
        category: AndroidNotificationCategory.reminder,
        fullScreenIntent: true,
        autoCancel: true,
        showWhen: true,
      );

      final notificationDetails = NotificationDetails(android: androidDetails);
      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await _notificationsPlugin.zonedSchedule(
        notificationId,
        '⏰ Daily Reminder: $activity',
        'Time for your daily activity: $activity',
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );

      print("✅ Weekly notification scheduled with ID: $notificationId");

      return {
        'success': true,
        'message': 'Daily reminder set successfully for every $day at $timeString!',
        'scheduledTime': scheduledDate.toString(),
        'notificationId': notificationId,
      };
    } catch (e) {
      print("❌ Error scheduling weekly reminder: $e");
      return {
        'success': false,
        'message': 'Failed to schedule reminder: $e',
      };
    }
  }

  // Helper method for weekly scheduling
  static tz.TZDateTime _nextInstanceOfWeekdayTime(int weekday, TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);

    while (scheduledDate.weekday != weekday || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  // Test immediate notification
  static Future<Map<String, dynamic>> testNotification() async {
    try {
      print("🧪 Testing immediate notification...");

      const androidDetails = AndroidNotificationDetails(
        'reminder_channel',
        'General Reminders',
        channelDescription: 'Test notification',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: true,
      );

      final notificationDetails = NotificationDetails(android: androidDetails);

      await _notificationsPlugin.show(
        999,
        'Test Notification',
        'If you see this, notifications are working! Time: ${DateTime.now().toString().substring(11, 19)}',
        notificationDetails,
      );

      print("✅ Test notification sent");

      return {
        'success': true,
        'message': 'Test notification sent successfully!',
      };
    } catch (e) {
      print("❌ Test notification failed: $e");
      return {
        'success': false,
        'message': 'Test notification failed: $e',
      };
    }
  }

  // Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      print("📋 Found ${pending.length} pending notifications:");
      for (var notification in pending) {
        print("   ID: ${notification.id}, Title: ${notification.title}");
      }
      return pending;
    } catch (e) {
      print("❌ Error getting pending notifications: $e");
      return [];
    }
  }

  // Cancel a specific reminder
  static Future<void> cancelReminder(int notificationId) async {
    await _notificationsPlugin.cancel(notificationId);
    print("🗑️ Cancelled notification $notificationId");
  }

  // Cancel all reminders
  static Future<void> cancelAllReminders() async {
    await _notificationsPlugin.cancelAll();
    print("🗑️ Cancelled all notifications");
  }

  // Check notification permissions
  static Future<Map<String, bool>> checkPermissions() async {
    final notificationPermission = await Permission.notification.isGranted;
    final alarmPermission = await Permission.scheduleExactAlarm.isGranted;
    final batteryPermission = await Permission.ignoreBatteryOptimizations.isGranted;

    return {
      'notification': notificationPermission,
      'alarm': alarmPermission,
      'battery': batteryPermission,
    };
  }
}
