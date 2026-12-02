import 'package:flutter/material.dart';
import '../models/study_models.dart';
import 'digitly_app_bar.dart';
import 'focus_plan_page.dart';

class TasksSchedulePage extends StatefulWidget {
  final String simulatedCourseName;
  final bool isCourseAtRisk;

  const TasksSchedulePage({
    super.key,
    required this.simulatedCourseName,
    required this.isCourseAtRisk,
  });

  @override
  State<TasksSchedulePage> createState() => _TasksSchedulePageState();
}

class _TasksSchedulePageState extends State<TasksSchedulePage> {
  String _selectedDay = 'Mon';
  final Map<String, List<ScheduleBlock>> _weeklyBlocks = {
    for (final day in kWeekDays) day: [],
  };

  String _selectedCategory = 'Sleep';
  final TextEditingController _blockTitleController = TextEditingController();
  int _startMinutes = 0; // 00:00
  int _endMinutes = 360; // 06:00

  final TextEditingController _taskTitleController = TextEditingController();
  final TextEditingController _taskCourseController = TextEditingController();
  String _selectedTaskType = 'Test / Midterm';
  String _selectedPriority = 'Medium';
  DateTime? _selectedDueDate;
  TimeOfDay? _selectedDueTime;

  final List<StudyTask> _tasks = [];

  late final List<int> _timeOptions = [
    ...List.generate(48, (i) => i * 30),
    1439,
  ];

  @override
  void initState() {
    super.initState();
    _taskCourseController.text = widget.simulatedCourseName;
  }

  @override
  void dispose() {
    _blockTitleController.dispose();
    _taskTitleController.dispose();
    _taskCourseController.dispose();
    super.dispose();
  }

  DailyRoutine _buildRoutine() => DailyRoutine(weeklyBlocks: _weeklyBlocks);

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  Future<void> _pickDueTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedDueTime ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) {
      setState(() => _selectedDueTime = picked);
    }
  }

  String _formatPickedDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final weekday = kWeekDays[date.weekday - 1];
    return '$weekday, ${months[date.month - 1]} ${date.day}';
  }

  String _formatPickedTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _addScheduleBlock() {
    if (_endMinutes <= _startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time.'),
        ),
      );
      return;
    }

    final customTitle = _blockTitleController.text.trim();
    final title = customTitle.isEmpty ? _selectedCategory : customTitle;

    setState(() {
      _weeklyBlocks[_selectedDay]!.add(
        ScheduleBlock(
          title: title,
          category: _selectedCategory,
          startMinutes: _startMinutes,
          endMinutes: _endMinutes,
        ),
      );
      _blockTitleController.clear();
      _startMinutes = _endMinutes < 1439 ? _endMinutes : 0;
      _endMinutes = (_startMinutes + 120) <= 1439 ? _startMinutes + 120 : 1439;
    });
  }

  void _openCopyDayDialog() {
    final source = _weeklyBlocks[_selectedDay]!;
    if (source.isEmpty) return;

    final Map<String, bool> targets = {
      for (final d in kWeekDays)
        if (d != _selectedDay) d: false,
    };

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF131622),
              title: Text('Copy $_selectedDay Schedule To...'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          setDialogState(() {
                            for (final d in targets.keys) {
                              targets[d] = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri']
                                  .contains(d);
                            }
                          });
                        },
                        child: const Text('Select Weekdays (Mon–Fri)'),
                      ),
                    ),
                    ...targets.keys.map((day) {
                      return CheckboxListTile(
                        dense: true,
                        activeColor: const Color(0xFFA855F7),
                        title: Text(day),
                        value: targets[day],
                        onChanged: (val) {
                          setDialogState(() => targets[day] = val ?? false);
                        },
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA855F7),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final chosen = targets.entries
                        .where((e) => e.value)
                        .map((e) => e.key)
                        .toList();

                    if (chosen.isNotEmpty) {
                      setState(() {
                        for (final day in chosen) {
                          _weeklyBlocks[day] = source
                              .map((b) => ScheduleBlock(
                            title: b.title,
                            category: b.category,
                            startMinutes: b.startMinutes,
                            endMinutes: b.endMinutes,
                          ))
                              .toList();
                        }
                      });
                    }
                    Navigator.pop(ctx);
                    if (chosen.isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Copied $_selectedDay to ${chosen.join(', ')}.'),
                        ),
                      );
                    }
                  },
                  child: const Text('Copy'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _removeBlock(int index) {
    setState(() {
      final sorted = _buildRoutine().sortedBlocksForDay(_selectedDay);
      final target = sorted[index];
      _weeklyBlocks[_selectedDay]!.remove(target);
    });
  }

  void _addTask() {
    final title = _taskTitleController.text.trim();
    final course = _taskCourseController.text.trim();
    if (title.isEmpty ||
        course.isEmpty ||
        _selectedDueDate == null ||
        _selectedDueTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please enter course, task title, due date, and due time.'),
        ),
      );
      return;
    }

    final dueDateTime = DateTime(
      _selectedDueDate!.year,
      _selectedDueDate!.month,
      _selectedDueDate!.day,
      _selectedDueTime!.hour,
      _selectedDueTime!.minute,
    );

    setState(() {
      _tasks.add(
        StudyTask(
          title: title,
          courseName: course,
          dueDateTime: dueDateTime,
          type: _selectedTaskType,
          priority: _selectedPriority,
        ),
      );
      _taskTitleController.clear();
      _taskCourseController.clear();
      _selectedDueDate = null;
      _selectedDueTime = null;
    });
  }

  void _removeTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  void _goToFocusPlan() {
    if (_tasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one test, homework, or project first.'),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => FocusPlanPage(
          tasks: _tasks,
          routine: _buildRoutine(),
        ),
      ),
    );
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Sleep':
        return const Color(0xFFA855F7);
      case 'University':
        return Colors.lightBlueAccent;
      case 'Work':
        return Colors.orangeAccent;
      case 'Meals & Commute':
        return Colors.amberAccent;
      default:
        return Colors.tealAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final routine = _buildRoutine();
    final dayBlocks = routine.sortedBlocksForDay(_selectedDay);
    final freeGaps = routine.freeGapsForDay(_selectedDay);
    final dayFreeHours = routine.freeHoursForDay(_selectedDay);

    return Scaffold(
      appBar: DigitlyAppBar(
        activeIndex: 1,
        courseName: widget.simulatedCourseName,
        isCourseAtRisk: widget.isCourseAtRisk,
        tasks: _tasks,
        routine: routine,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '24-Hour Day Planner (00:00–23:59)',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color:
                            const Color(0xFF00F5A0).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${dayFreeHours.toStringAsFixed(1)}h Free ($_selectedDay)',
                            style: const TextStyle(
                              color: Color(0xFF00F5A0),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: kWeekDays.map((day) {
                          final isSelected = day == _selectedDay;
                          final hasBlocks =
                              (_weeklyBlocks[day] ?? []).isNotEmpty;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(
                                hasBlocks ? '$day •' : day,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: const Color(0xFFA855F7),
                              onSelected: (_) {
                                setState(() => _selectedDay = day);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            decoration: const InputDecoration(
                              labelText: 'Activity Type',
                            ),
                            items: kBlockCategories
                                .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCategory = val);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _blockTitleController,
                            decoration: InputDecoration(
                              labelText: 'Title (Optional)',
                              hintText: 'e.g. $_selectedCategory',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _startMinutes,
                            decoration: const InputDecoration(
                              labelText: 'From',
                            ),
                            items: _timeOptions
                                .map((m) => DropdownMenuItem(
                              value: m,
                              child:
                              Text(ScheduleBlock.formatMinutes(m)),
                            ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _startMinutes = val);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _endMinutes,
                            decoration: const InputDecoration(
                              labelText: 'To',
                            ),
                            items: _timeOptions
                                .map((m) => DropdownMenuItem(
                              value: m,
                              child:
                              Text(ScheduleBlock.formatMinutes(m)),
                            ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _endMinutes = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _addScheduleBlock,
                            icon: const Icon(Icons.add_alarm, size: 18),
                            label: Text('Add to $_selectedDay'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFA855F7),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        if (dayBlocks.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _openCopyDayDialog,
                              child: const Text(
                                'Copy To...',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (dayBlocks.isNotEmpty) ...[
                      const Divider(height: 22, color: Color(0xFF262A3E)),
                      Text(
                        '$_selectedDay Timeline (${dayBlocks.length} blocks):',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      ...List.generate(dayBlocks.length, (i) {
                        final b = dayBlocks[i];
                        final color = _categoryColor(b.category);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${b.timeRangeLabel}  •  ${b.title} (${b.durationHours.toStringAsFixed(1)}h)',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.close,
                                    size: 16, color: Colors.redAccent),
                                onPressed: () => _removeBlock(i),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      const Text(
                        'Detected Free Study Gaps:',
                        style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF00F5A0),
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: freeGaps
                            .map((g) => Chip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: const Color(0xFF00F5A0)
                              .withValues(alpha: 0.14),
                          label: Text(
                            '${g.timeRangeLabel} (${g.durationHours.toStringAsFixed(1)}h)',
                            style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF00F5A0)),
                          ),
                        ))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add Test, Homework, or Project',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _taskCourseController,
                            decoration: const InputDecoration(
                              labelText: 'Course',
                              hintText: 'e.g. Web Dev',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _taskTitleController,
                            decoration: const InputDecoration(
                              labelText: 'Task Title',
                              hintText: 'e.g. Midterm',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTaskType,
                      decoration: const InputDecoration(
                        labelText: 'Type',
                      ),
                      items: kTaskTypes
                          .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedTaskType = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDueDate,
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text(
                              _selectedDueDate == null
                                  ? 'Select Due Date'
                                  : _formatPickedDate(_selectedDueDate!),
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: const BorderSide(color: Color(0xFF2A2F45)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDueTime,
                            icon: const Icon(Icons.access_time, size: 16),
                            label: Text(
                              _selectedDueTime == null
                                  ? 'Select Time'
                                  : _formatPickedTime(_selectedDueTime!),
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: const BorderSide(color: Color(0xFF2A2F45)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Priority Level:',
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                    RadioGroup<String>(
                      groupValue: _selectedPriority,
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedPriority = val);
                        }
                      },
                      child: Row(
                        children: kPriorityLevels.map((level) {
                          return Expanded(
                            child: RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              title: Text(level,
                                  style: const TextStyle(fontSize: 13)),
                              value: level,
                              activeColor: const Color(0xFFA855F7),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _addTask,
                        icon: const Icon(Icons.add_task),
                        label: const Text('Add to Study Queue'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA855F7),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Registered Deliverables (${_tasks.length})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No tasks added yet. Add your tests, homeworks, or projects above.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ),
            ...List.generate(_tasks.length, (index) {
              final task = _tasks[index];
              final priorityColor = task.priority == 'High'
                  ? Colors.redAccent
                  : (task.priority == 'Medium'
                  ? Colors.orangeAccent
                  : const Color(0xFF00F5A0));

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    '${task.courseName}: ${task.title}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${task.type} • ${task.formattedDeadline} • ${task.priority} Priority',
                    style: TextStyle(color: priorityColor, fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    onPressed: () => _removeTask(index),
                  ),
                ),
              );
            }),
            const SizedBox(height: 14),
            Container(
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F5A0).withValues(alpha: 0.35),
                    blurRadius: 16,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _goToFocusPlan,
                icon: const Icon(Icons.bolt_rounded),
                label: const Text(
                  'Generate Single-Focus Study Plan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00F5A0),
                  foregroundColor: const Color(0xFF090A0F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}