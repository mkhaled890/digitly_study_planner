import 'package:flutter/material.dart';
import '../models/study_models.dart';
import 'digitly_app_bar.dart';

class FocusPlanPage extends StatefulWidget {
  final List<StudyTask> tasks;
  final DailyRoutine routine;

  const FocusPlanPage({
    super.key,
    required this.tasks,
    required this.routine,
  });

  @override
  State<FocusPlanPage> createState() => _FocusPlanPageState();
}

class _FocusPlanPageState extends State<FocusPlanPage> {
  late List<StudyTask> _sortedTasks;

  @override
  void initState() {
    super.initState();
    _sortedTasks = List<StudyTask>.from(widget.tasks)
      ..sort((a, b) => b.urgencyScore.compareTo(a.urgencyScore));
  }

  @override
  Widget build(BuildContext context) {
    final remainingTasks =
    _sortedTasks.where((t) => !t.isCompleted).toList();
    final StudyTask? currentFocus =
    remainingTasks.isNotEmpty ? remainingTasks.first : null;

    final sessions = widget.routine.buildHourlySessions(_sortedTasks);
    final StudySession? firstSession =
    sessions.isNotEmpty ? sessions.first : null;

    final Map<String, List<StudySession>> sessionsByDate = {};
    for (final s in sessions) {
      sessionsByDate.putIfAbsent(s.formattedDateHeader, () => []).add(s);
    }

    final int completedCount =
        _sortedTasks.where((t) => t.isCompleted).length;
    final double completionPercent = _sortedTasks.isEmpty
        ? 100.0
        : (completedCount / _sortedTasks.length) * 100.0;

    return Scaffold(
      appBar: DigitlyAppBar(
        activeIndex: 2,
        tasks: _sortedTasks,
        routine: widget.routine,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatColumn(
                      label: 'Weekly Free',
                      value:
                      '${widget.routine.weeklyFreeHours.toStringAsFixed(1)}h',
                      color: const Color(0xFF00F5A0),
                    ),
                    _StatColumn(
                      label: 'Study Slots',
                      value: '${sessions.length}',
                      color: const Color(0xFFA855F7),
                    ),
                    _StatColumn(
                      label: 'Done',
                      value: '${completionPercent.toStringAsFixed(0)}%',
                      color: Colors.amberAccent,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (currentFocus != null)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFA855F7).withValues(alpha: 0.32),
                      blurRadius: 20,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side:
                    const BorderSide(color: Color(0xFFA855F7), width: 1.8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFA855F7)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'FOCUS ON THIS ONE NOW',
                                style: TextStyle(
                                  color: Color(0xFFA855F7),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Text(
                              currentFocus.formattedDeadline,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${currentFocus.courseName} — ${currentFocus.title}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          firstSession != null
                              ? 'Next Slot: ${firstSession.formattedDateHeader} (${firstSession.timeRangeLabel})'
                              : 'Add your daily sleep/class/work blocks on Tasks to assign exact hours.',
                          style: const TextStyle(
                            color: Color(0xFF00F5A0),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                currentFocus.isCompleted = true;
                              });
                            },
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text(
                              'Mark Finished & Advance Queue',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00F5A0),
                              foregroundColor: const Color(0xFF090A0F),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00F5A0).withValues(alpha: 0.28),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side:
                    const BorderSide(color: Color(0xFF00F5A0), width: 1.5),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.celebration_rounded,
                            color: Color(0xFF00F5A0), size: 42),
                        SizedBox(height: 8),
                        Text(
                          'All Scheduled Tasks Completed!',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Hourly Study Timetable (Before Deadlines)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (sessionsByDate.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No free study windows detected before your deadlines. Go to Tasks and configure your daily schedule blocks.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
              )
            else
              ...sessionsByDate.entries.map((entry) {
                final dateLabel = entry.key;
                final daySessions = entry.value;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              dateLabel,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFA855F7),
                              ),
                            ),
                            Text(
                              '${daySessions.fold(0.0, (s, x) => s + x.durationHours).toStringAsFixed(1)}h total',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.white60),
                            ),
                          ],
                        ),
                        const Divider(height: 16, color: Color(0xFF262A3E)),
                        ...daySessions.map((s) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00F5A0)
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    s.timeRangeLabel,
                                    style: const TextStyle(
                                      color: Color(0xFF00F5A0),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${s.task.courseName}: ${s.task.title}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13),
                                      ),
                                      Text(
                                        '${s.task.type} • Due ${s.task.formattedDeadline}',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.white60),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 12),
            const Text(
              'Deliverables Checklist',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...List.generate(_sortedTasks.length, (index) {
              final task = _sortedTasks[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  value: task.isCompleted,
                  activeColor: const Color(0xFF00F5A0),
                  onChanged: (val) {
                    setState(() {
                      task.isCompleted = val ?? false;
                    });
                  },
                  title: Text(
                    '#${index + 1}  ${task.courseName} — ${task.title}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: task.isCompleted ? Colors.white38 : Colors.white,
                    ),
                  ),
                  subtitle: Text(
                    '${task.type} • Due ${task.formattedDeadline} • ${task.priority} Priority',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}