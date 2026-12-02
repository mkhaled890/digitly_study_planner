import 'package:flutter/material.dart';
import '../models/study_models.dart';
import 'grade_simulator_page.dart';
import 'tasks_schedule_page.dart';
import 'focus_plan_page.dart';

class DigitlyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int activeIndex; // 0 = Grades, 1 = Tasks, 2 = Focus
  final String courseName;
  final bool isCourseAtRisk;
  final List<StudyTask>? tasks;
  final DailyRoutine? routine;

  const DigitlyAppBar({
    super.key,
    required this.activeIndex,
    this.courseName = '',
    this.isCourseAtRisk = false,
    this.tasks,
    this.routine,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _navigateToPage(BuildContext context, int index) {
    if (index == activeIndex) return;

    if (index == 0) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const GradeSimulatorPage()),
            (route) => false,
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TasksSchedulePage(
            simulatedCourseName: courseName,
            isCourseAtRisk: isCourseAtRisk,
          ),
        ),
      );
    } else if (index == 2) {
      final safeTasks = tasks ?? [];
      if (safeTasks.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Add at least one task on the Tasks page first.'),
          ),
        );
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FocusPlanPage(
            tasks: safeTasks,
            routine: routine ?? DailyRoutine.empty(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const pageLabels = ['Grades', 'Tasks', 'Focus'];

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 14,
      title: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFA855F7).withValues(alpha: 0.45),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/digitly_logo.png',
                width: 28,
                height: 28,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.school_rounded,
                  size: 24,
                  color: Color(0xFFA855F7),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Digitly',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFF161926),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF282D42)),
            ),
            child: Row(
              children: List.generate(pageLabels.length, (index) {
                final isSelected = index == activeIndex;
                return GestureDetector(
                  onTap: () => _navigateToPage(context, index),
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFA855F7)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isSelected
                          ? [
                        BoxShadow(
                          color: const Color(0xFFA855F7)
                              .withValues(alpha: 0.55),
                          blurRadius: 10,
                          spreadRadius: 0.5,
                        ),
                      ]
                          : null,
                    ),
                    child: Text(
                      pageLabels[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.white60,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}