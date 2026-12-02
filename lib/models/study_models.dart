import 'package:flutter/material.dart';

const List<double> kOutOfOptions = [10, 20, 25, 50, 100];

const List<String> kTaskTypes = [
  'Test / Midterm',
  'Homework',
  'Project',
  'Final Exam',
];

const List<String> kPriorityLevels = ['Low', 'Medium', 'High'];

const List<String> kWeekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const List<String> kBlockCategories = [
  'Sleep',
  'University',
  'Work',
  'Meals & Commute',
  'Personal / Other',
];

// Model 1: Single dynamic row in the Course Grade Simulator
class AssessmentItem {
  double outOf;
  bool isGraded;
  final TextEditingController nameController;
  final TextEditingController scoreController;
  final TextEditingController weightController;

  AssessmentItem({
    this.outOf = 100,
    this.isGraded = true,
    String initialName = '',
    String initialScore = '',
    String initialWeight = '',
  })  : nameController = TextEditingController(text: initialName),
        scoreController = TextEditingController(text: initialScore),
        weightController = TextEditingController(text: initialWeight);

  void dispose() {
    nameController.dispose();
    scoreController.dispose();
    weightController.dispose();
  }
}

// Model 2: Single upcoming test, homework, or project with exact Date & Time
class StudyTask {
  String title;
  String courseName;
  String type;
  String priority; // 'Low', 'Medium', 'High'
  DateTime dueDateTime;
  bool isCompleted;

  StudyTask({
    required this.title,
    required this.courseName,
    required this.dueDateTime,
    this.type = 'Test / Midterm',
    this.priority = 'Medium',
    this.isCompleted = false,
  });

  int get daysUntilDeadline {
    final diffHours = dueDateTime.difference(DateTime.now()).inHours;
    if (diffHours <= 0) return 1;
    return (diffHours / 24.0).ceil();
  }

  String get formattedDeadline {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final weekday = kWeekDays[dueDateTime.weekday - 1];
    final month = months[dueDateTime.month - 1];
    final day = dueDateTime.day;
    final h = dueDateTime.hour.toString().padLeft(2, '0');
    final m = dueDateTime.minute.toString().padLeft(2, '0');
    return '$weekday, $month $day • $h:$m';
  }

  double get priorityWeight {
    switch (priority) {
      case 'High':
        return 2.0;
      case 'Medium':
        return 1.5;
      default:
        return 1.0;
    }
  }

  double get typeWeight {
    switch (type) {
      case 'Final Exam':
        return 2.0;
      case 'Test / Midterm':
        return 1.6;
      case 'Project':
        return 1.4;
      default:
        return 1.0;
    }
  }

  double get urgencyScore {
    final safeDays = daysUntilDeadline < 1 ? 1 : daysUntilDeadline;
    return (priorityWeight * typeWeight) / safeDays;
  }
}

// Model 3: A single time block within a 00:00 - 23:59 day (minutes from midnight)
class ScheduleBlock {
  final String title;
  final String category;
  final int startMinutes;
  final int endMinutes;

  ScheduleBlock({
    required this.title,
    required this.category,
    required this.startMinutes,
    required this.endMinutes,
  });

  double get durationHours => (endMinutes - startMinutes) / 60.0;

  static String formatMinutes(int totalMins) {
    if (totalMins >= 1439) return '23:59';
    final h = (totalMins ~/ 60).toString().padLeft(2, '0');
    final m = (totalMins % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get timeRangeLabel =>
      '${formatMinutes(startMinutes)} – ${formatMinutes(endMinutes)}';
}

// Model 4: A concrete scheduled study slot on a specific calendar date
class StudySession {
  final DateTime date;
  final String day;
  final int startMinutes;
  final int endMinutes;
  final StudyTask task;

  StudySession({
    required this.date,
    required this.day,
    required this.startMinutes,
    required this.endMinutes,
    required this.task,
  });

  double get durationHours => (endMinutes - startMinutes) / 60.0;

  String get timeRangeLabel =>
      '${ScheduleBlock.formatMinutes(startMinutes)} – ${ScheduleBlock.formatMinutes(endMinutes)}';

  String get formattedDateHeader {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '$day, ${months[date.month - 1]} ${date.day}';
  }
}

// Model 5: Full 7-day routine holding 00:00 - 23:59 time blocks per day
class DailyRoutine {
  final Map<String, List<ScheduleBlock>> weeklyBlocks;

  DailyRoutine({required this.weeklyBlocks});

  factory DailyRoutine.empty() {
    return DailyRoutine(
      weeklyBlocks: {for (final day in kWeekDays) day: []},
    );
  }

  List<ScheduleBlock> sortedBlocksForDay(String day) {
    final list = List<ScheduleBlock>.from(weeklyBlocks[day] ?? []);
    list.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return list;
  }

  List<ScheduleBlock> freeGapsForDay(String day) {
    final sorted = sortedBlocksForDay(day);
    final List<ScheduleBlock> gaps = [];
    int cursor = 0;

    for (final block in sorted) {
      if (block.startMinutes > cursor) {
        gaps.add(
          ScheduleBlock(
            title: 'Free Study Window',
            category: 'Free',
            startMinutes: cursor,
            endMinutes: block.startMinutes,
          ),
        );
      }
      if (block.endMinutes > cursor) {
        cursor = block.endMinutes;
      }
    }

    if (cursor < 1439) {
      gaps.add(
        ScheduleBlock(
          title: 'Free Study Window',
          category: 'Free',
          startMinutes: cursor,
          endMinutes: 1439,
        ),
      );
    }
    return gaps;
  }

  double freeHoursForDay(String day) {
    final blocks = weeklyBlocks[day] ?? [];
    if (blocks.isEmpty) return 0.0;
    return freeGapsForDay(day).fold(0.0, (sum, g) => sum + g.durationHours);
  }

  double get weeklyFreeHours {
    return kWeekDays.fold(0.0, (sum, day) => sum + freeHoursForDay(day));
  }

  double get dailyFreeHours => weeklyFreeHours / 7.0;

  // Walks forward day-by-day from today up to the latest deadline and fills free slots BEFORE each task's dueDateTime
  List<StudySession> buildHourlySessions(List<StudyTask> tasks) {
    final remaining = tasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) => b.urgencyScore.compareTo(a.urgencyScore));

    if (remaining.isEmpty) return [];

    final double totalUrgency =
    remaining.fold(0.0, (sum, t) => sum + t.urgencyScore);
    if (totalUrgency <= 0) return [];

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    DateTime latestDue = todayStart;
    for (final t in remaining) {
      if (t.dueDateTime.isAfter(latestDue)) {
        latestDue = t.dueDateTime;
      }
    }

    final int horizonDays =
    (latestDue.difference(todayStart).inDays + 1).clamp(1, 30);

    // Count total free minutes across the horizon
    int totalAvailableMins = 0;
    for (int offset = 0; offset < horizonDays; offset++) {
      final date = todayStart.add(Duration(days: offset));
      final dayName = kWeekDays[date.weekday - 1];
      if ((weeklyBlocks[dayName] ?? []).isEmpty) continue;

      for (final gap in freeGapsForDay(dayName)) {
        int start = gap.startMinutes;
        if (offset == 0) {
          final nowMins = now.hour * 60 + now.minute;
          if (nowMins > start) start = nowMins;
        }
        if (gap.endMinutes > start) {
          totalAvailableMins += (gap.endMinutes - start);
        }
      }
    }

    if (totalAvailableMins <= 0) return [];

    final Map<StudyTask, int> minsLeftForTask = {
      for (final t in remaining)
        t: ((totalAvailableMins * (t.urgencyScore / totalUrgency)).round())
            .clamp(30, totalAvailableMins),
    };

    final List<StudySession> sessions = [];

    for (int offset = 0; offset < horizonDays; offset++) {
      final date = todayStart.add(Duration(days: offset));
      final dayName = kWeekDays[date.weekday - 1];
      if ((weeklyBlocks[dayName] ?? []).isEmpty) continue;

      for (final gap in freeGapsForDay(dayName)) {
        int cursor = gap.startMinutes;
        if (offset == 0) {
          final nowMins = now.hour * 60 + now.minute;
          if (nowMins > cursor) cursor = nowMins;
        }

        while (cursor < gap.endMinutes) {
          // Pick the highest-urgency task that still needs hours AND isn't past its deadline
          StudyTask? eligibleTask;
          for (final t in remaining) {
            final needed = minsLeftForTask[t] ?? 0;
            if (needed <= 0) continue;

            final dueMinsOnDate = DateTime(
              t.dueDateTime.year,
              t.dueDateTime.month,
              t.dueDateTime.day,
            );
            if (date.isAfter(dueMinsOnDate)) continue;
            if (date.isAtSameMomentAs(dueMinsOnDate)) {
              final deadlineMins =
                  t.dueDateTime.hour * 60 + t.dueDateTime.minute;
              if (cursor >= deadlineMins) continue;
            }

            eligibleTask = t;
            break;
          }

          if (eligibleTask == null) break;

          int maxEnd = gap.endMinutes;
          final dueDateOnly = DateTime(
            eligibleTask.dueDateTime.year,
            eligibleTask.dueDateTime.month,
            eligibleTask.dueDateTime.day,
          );
          if (date.isAtSameMomentAs(dueDateOnly)) {
            final deadlineMins = eligibleTask.dueDateTime.hour * 60 +
                eligibleTask.dueDateTime.minute;
            if (deadlineMins < maxEnd) maxEnd = deadlineMins;
          }

          final int availableSlice = maxEnd - cursor;
          if (availableSlice <= 0) break;

          final int needed = minsLeftForTask[eligibleTask] ?? 0;
          final int slice = needed < availableSlice ? needed : availableSlice;

          sessions.add(
            StudySession(
              date: date,
              day: dayName,
              startMinutes: cursor,
              endMinutes: cursor + slice,
              task: eligibleTask,
            ),
          );

          cursor += slice;
          minsLeftForTask[eligibleTask] = needed - slice;
        }
      }
    }

    return sessions;
  }
}