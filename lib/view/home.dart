import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:async';
import '../service/reminder_service.dart';

class DailyRoutineScreen extends StatefulWidget {
  @override
  _DailyRoutineScreenState createState() => _DailyRoutineScreenState();
}

class _DailyRoutineScreenState extends State<DailyRoutineScreen> {
  String? _selectedDay;
  TimeOfDay? _selectedTime;
  String? _selectedActivity;

  final List<String> _daysOfWeek = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday'
  ];

  // ENHANCED: Track reminders with full details
  List<Map<String, dynamic>> _trackedReminders = [];
  bool _isLoadingReminders = false;
  Timer? _countdownTimer;

  final List<Map<String, dynamic>> _activities = [
    {'name': 'Wake up', 'icon': Icons.wb_sunny, 'color': Color(0xFFFFE082)},
    {'name': 'Go to gym', 'icon': Icons.fitness_center, 'color': Color(0xFFFFAB91)},
    {'name': 'Breakfast', 'icon': Icons.restaurant, 'color': Color(0xFFA5D6A7)},
    {'name': 'Meetings', 'icon': Icons.business, 'color': Color(0xFF90CAF9)},
    {'name': 'Lunch', 'icon': Icons.lunch_dining, 'color': Color(0xFFCE93D8)},
    {'name': 'Quick nap', 'icon': Icons.bed, 'color': Color(0xFFBCAAA4)},
    {'name': 'Go to library', 'icon': Icons.library_books, 'color': Color(0xFFF48FB1)},
    {'name': 'Dinner', 'icon': Icons.dinner_dining, 'color': Color(0xFFDCE775)},
    {'name': 'Go to sleep', 'icon': Icons.nightlight_round, 'color': Color(0xFF9FA8DA)},
  ];

  @override
  void initState() {
    super.initState();
    _loadActiveReminders();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        // Refresh countdown every second
      });
    });
  }

  Future<void> _loadActiveReminders() async {
    setState(() {
      _isLoadingReminders = true;
    });

    try {
      final reminders = await ReminderService.getPendingNotifications();
      setState(() {
        _isLoadingReminders = false;
      });
      print("📋 Loaded ${reminders.length} active reminders");
    } catch (e) {
      print("❌ Error loading reminders: $e");
      setState(() {
        _isLoadingReminders = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'Daily Routine Reminders',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: Color(0xFFF3E5F5),
        foregroundColor: Color(0xFF4A148C),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3E5F5).withOpacity(0.3),
              Color(0xFFE1F5FE).withOpacity(0.3),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),
              SizedBox(height: 24),
              _buildDropdownSection(),
              SizedBox(height: 32),
              _buildSetReminderButton(),
              SizedBox(height: 32),
              _buildActiveReminders(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE8F5E8), Color(0xFFF0F8FF)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF000000).withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Color(0xFF4CAF50).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.schedule,
              color: Color(0xFF2E7D32),
              size: 24,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plan Your Perfect Day',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Set reminders for your daily activities',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF388E3C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schedule Your Reminder',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2E2E2E),
          ),
        ),
        SizedBox(height: 20),

        _buildDropdownCard(
          title: 'Choose Day',
          icon: Icons.calendar_today,
          iconColor: Color(0xFF5C6BC0),
          child: DropdownButtonFormField<String>(
            value: _selectedDay,
            hint: Text('Select day of the week'),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            items: _daysOfWeek.map((day) => DropdownMenuItem<String>(
              value: day,
              child: Text(day, style: TextStyle(fontSize: 16)),
            )).toList(),
            onChanged: (value) {
              setState(() {
                _selectedDay = value;
              });
            },
          ),
        ),

        SizedBox(height: 16),

        _buildDropdownCard(
          title: 'Choose Time',
          icon: Icons.access_time,
          iconColor: Color(0xFF42A5F5),
          child: InkWell(
            onTap: () => _selectTime(context),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _selectedTime == null
                    ? 'Tap to select time'
                    : _selectedTime!.format(context),
                style: TextStyle(
                  fontSize: 16,
                  color: _selectedTime == null
                      ? Colors.grey[600]
                      : Colors.black87,
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: 16),

        _buildDropdownCard(
          title: 'Choose Activity',
          icon: Icons.task_alt,
          iconColor: Color(0xFF66BB6A),
          child: DropdownButtonFormField<String>(
            value: _selectedActivity,
            hint: Text('Select your activity'),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            items: _activities.map<DropdownMenuItem<String>>((activity) => DropdownMenuItem<String>(
              value: activity['name'] as String,
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: (activity['color'] as Color).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      activity['icon'] as IconData,
                      size: 20,
                      color: activity['color'] as Color,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(activity['name'] as String, style: TextStyle(fontSize: 16)),
                ],
              ),
            )).toList(),
            onChanged: (value) {
              setState(() {
                _selectedActivity = value;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF000000).withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2E2E2E),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF6A1B9A),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Widget _buildSetReminderButton() {
    final bool isFormComplete = _selectedDay != null &&
        _selectedTime != null &&
        _selectedActivity != null;

    return Container(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isFormComplete ? _setReminder : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isFormComplete
              ? Color(0xFF6A1B9A)
              : Colors.grey[300],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: isFormComplete ? 8 : 0,
          shadowColor: Color(0xFF6A1B9A).withOpacity(0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notification_add,
              size: 24,
            ),
            SizedBox(width: 12),
            Text(
              'Set Daily Reminder',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ENHANCED: Active reminders with time display and countdown
  Widget _buildActiveReminders() {
    // Clean up old completed reminders
    _trackedReminders.removeWhere((reminder) {
      final scheduledTime = reminder['scheduledDateTime'] as DateTime;
      final isOld = DateTime.now().difference(scheduledTime).inHours > 2;
      return reminder['isCompleted'] == true && isOld;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.schedule,
              color: Color(0xFF6A1B9A),
              size: 24,
            ),
            SizedBox(width: 8),
            Text(
              'Active Reminders (${_trackedReminders.length})',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2E2E2E),
              ),
            ),
            Spacer(),
            IconButton(
              icon: Icon(Icons.refresh, color: Color(0xFF6A1B9A)),
              onPressed: _loadActiveReminders,
            ),
          ],
        ),
        SizedBox(height: 16),

        if (_trackedReminders.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF000000).withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 48,
                  color: Colors.grey[400],
                ),
                SizedBox(height: 16),
                Text(
                  'No Active Reminders',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Set your first daily reminder above',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _trackedReminders.length,
            itemBuilder: (context, index) {
              final reminder = _trackedReminders[index];
              return _buildReminderCard(reminder, index);
            },
          ),
      ],
    );
  }

  // ENHANCED: Reminder card with time and status
  Widget _buildReminderCard(Map<String, dynamic> reminder, int index) {
    final scheduledTime = reminder['scheduledDateTime'] as DateTime;
    final now = DateTime.now();
    final difference = scheduledTime.difference(now);

    bool isOverdue = difference.isNegative;
    bool isCompleted = reminder['isCompleted'] ?? false;

    // Auto-mark as completed if overdue
    if (isOverdue && !isCompleted) {
      Future.delayed(Duration.zero, () {
        setState(() {
          _trackedReminders[index]['isCompleted'] = true;
        });
      });
    }

    // Calculate time display
    String timeText;
    Color statusColor;
    IconData statusIcon;

    if (isCompleted) {
      timeText = 'Completed ✓';
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    } else if (isOverdue) {
      final overdue = now.difference(scheduledTime);
      timeText = 'Overdue by ${overdue.inMinutes}m';
      statusColor = Colors.red;
      statusIcon = Icons.warning;
    } else {
      // Live countdown
      if (difference.inDays > 0) {
        timeText = 'In ${difference.inDays}d ${difference.inHours % 24}h';
      } else if (difference.inHours > 0) {
        timeText = 'In ${difference.inHours}h ${difference.inMinutes % 60}m';
      } else if (difference.inMinutes > 0) {
        timeText = 'In ${difference.inMinutes}m';
      } else {
        timeText = 'In ${difference.inSeconds}s';
      }
      statusColor = Color(0xFF6A1B9A);
      statusIcon = Icons.timer;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusColor.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                statusIcon,
                color: statusColor,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder['title'] ?? 'No Title',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${reminder['day']} at ${reminder['time']}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      timeText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!isCompleted)
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red[400]),
                onPressed: () async {
                  await ReminderService.cancelReminder(reminder['notificationId']);
                  setState(() {
                    _trackedReminders.removeAt(index);
                  });
                  _showSnackBar('Reminder cancelled');
                },
              ),
          ],
        ),
      ),
    );
  }

  // ENHANCED: Set reminder with smart scheduling and messages
  Future<void> _setReminder() async {
    if (_selectedDay == null || _selectedTime == null || _selectedActivity == null) {
      return;
    }

    final now = DateTime.now();
    final selectedWeekday = _daysOfWeek.indexOf(_selectedDay!) + 1;

    DateTime targetDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    bool scheduledForNextWeek = false;
    String reasonMessage = '';

    if (selectedWeekday == now.weekday) {
      // Same day selected
      final timeDiff = targetDateTime.difference(now).inMinutes;

      if (timeDiff < 1) {
        // ENHANCED: Smart message for too close time
        scheduledForNextWeek = true;
        targetDateTime = targetDateTime.add(Duration(days: 7));

        if (timeDiff <= 0) {
          reasonMessage = '⏰ Selected time has passed, scheduling for next $_selectedDay';
        } else {
          reasonMessage = '⏰ Time is less than 1 minute away, scheduling for next $_selectedDay';
        }

        print(reasonMessage);
      } else {
        print("✅ Selected time is today and in future!");
      }
    } else {
      // Different day - find next occurrence
      while (targetDateTime.weekday != selectedWeekday) {
        targetDateTime = targetDateTime.add(Duration(days: 1));
      }
    }

    // Calculate duration
    final duration = targetDateTime.difference(now);
    int totalMinutes = duration.inMinutes;

    if (totalMinutes <= 0) {
      totalMinutes = 1;
    }

    // Create duration text
    String durationText;
    if (totalMinutes == 1) {
      durationText = '1 minute';
    } else if (totalMinutes < 60) {
      durationText = '$totalMinutes minutes';
    } else if (totalMinutes < 1440) {
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;
      durationText = minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    } else {
      final days = totalMinutes ~/ 1440;
      final hours = (totalMinutes % 1440) ~/ 60;
      durationText = '${days}d ${hours}h';
    }

    // Schedule the reminder
    final result = await ReminderService.scheduleReminder(
      title: '⏰ $_selectedActivity',
      description: 'Daily routine: $_selectedActivity',
      value: totalMinutes,
      unit: 'minutes',
    );

    if (result['success']) {
      // Track the reminder
      final reminderData = {
        'notificationId': result['notificationId'],
        'title': _selectedActivity,
        'day': _selectedDay,
        'time': '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
        'scheduledDateTime': targetDateTime,
        'isCompleted': false,
        'createdAt': DateTime.now(),
      };

      setState(() {
        _trackedReminders.add(reminderData);
      });

      // Smart message based on scheduling
      String message;
      if (scheduledForNextWeek && reasonMessage.isNotEmpty) {
        message = '$reasonMessage\n✅ Reminder set for next $_selectedDay in $durationText';
      } else {
        String whenText = totalMinutes < 1440 ? 'in $durationText' : 'in $durationText';
        message = '✅ Reminder set! Will remind $whenText\n⏰ $_selectedActivity';
      }

      _showSnackBar(message);

      // Clear form
      setState(() {
        _selectedDay = null;
        _selectedTime = null;
        _selectedActivity = null;
      });
    } else {
      _showSnackBar(result['message'], isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(fontSize: 14),
        ),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: Duration(seconds: isError ? 4 : 6),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: EdgeInsets.all(16),
      ),
    );
  }
}
