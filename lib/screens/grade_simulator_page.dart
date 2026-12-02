import 'package:flutter/material.dart';
import '../models/study_models.dart';
import 'digitly_app_bar.dart';
import 'tasks_schedule_page.dart';

class GradeSimulatorPage extends StatefulWidget {
  const GradeSimulatorPage({super.key});

  @override
  State<GradeSimulatorPage> createState() => _GradeSimulatorPageState();
}

class _GradeSimulatorPageState extends State<GradeSimulatorPage> {
  final TextEditingController _courseNameController = TextEditingController();
  final TextEditingController _passingGradeController = TextEditingController();

  final List<AssessmentItem> _assessments = [
    AssessmentItem(),
  ];

  @override
  void dispose() {
    _courseNameController.dispose();
    _passingGradeController.dispose();
    for (final item in _assessments) {
      item.dispose();
    }
    super.dispose();
  }

  void _addAssessment() {
    setState(() {
      _assessments.add(AssessmentItem());
    });
  }

  void _removeAssessment(int index) {
    setState(() {
      _assessments[index].dispose();
      _assessments.removeAt(index);
    });
  }

  Map<String, dynamic> _calculateGradeSummary() {
    final double? parsedPass =
    double.tryParse(_passingGradeController.text.trim());
    final double passingGrade = parsedPass ?? 60.0;

    double earnedWeighted = 0.0;
    double gradedWeightTotal = 0.0;
    double ungradedWeightTotal = 0.0;

    for (final item in _assessments) {
      final double weight =
          double.tryParse(item.weightController.text.trim()) ?? 0.0;
      if (weight <= 0) continue;

      if (item.isGraded) {
        final double score =
            double.tryParse(item.scoreController.text.trim()) ?? 0.0;
        final double ratio = (score / item.outOf).clamp(0.0, 1.5);
        earnedWeighted += ratio * weight;
        gradedWeightTotal += weight;
      } else {
        ungradedWeightTotal += weight;
      }
    }

    final double totalWeight = gradedWeightTotal + ungradedWeightTotal;
    final double remainingToPass = passingGrade - earnedWeighted;

    String statusText;
    Color statusColor;
    String detailText;

    if (totalWeight == 0) {
      statusText = 'WAITING FOR INPUT';
      statusColor = const Color(0xFFA855F7);
      detailText =
      'Enter assessment names, grades, and weights to calculate your total.';
    } else if (totalWeight > 100.01) {
      statusText = 'WEIGHT OVER 100%';
      statusColor = Colors.orangeAccent;
      detailText =
      'Total weights equal ${totalWeight.toStringAsFixed(0)}%. Adjust weights to 100%.';
    } else if (ungradedWeightTotal == 0) {
      if (earnedWeighted >= passingGrade) {
        statusText = 'PASSED';
        statusColor = const Color(0xFF00F5A0);
        detailText =
        'Final score ${earnedWeighted.toStringAsFixed(1)}% meets the ${passingGrade.toStringAsFixed(0)}% pass mark.';
      } else {
        statusText = 'FAILED';
        statusColor = Colors.redAccent;
        detailText =
        'Final score ${earnedWeighted.toStringAsFixed(1)}% is below ${passingGrade.toStringAsFixed(0)}%.';
      }
    } else {
      if (remainingToPass <= 0) {
        statusText = 'ALREADY PASSED';
        statusColor = const Color(0xFF00F5A0);
        detailText =
        'You already secured ${earnedWeighted.toStringAsFixed(1)}% before remaining exams!';
      } else {
        final double neededAvg = (remainingToPass / ungradedWeightTotal) * 100;
        if (neededAvg > 100) {
          statusText = 'AT RISK';
          statusColor = Colors.redAccent;
          detailText =
          'Need ${neededAvg.toStringAsFixed(1)}% on remaining ${ungradedWeightTotal.toStringAsFixed(0)}% (over 100% max).';
        } else {
          statusText = 'IN PROGRESS';
          statusColor = const Color(0xFFA855F7);
          detailText =
          'Need ${neededAvg.toStringAsFixed(1)}% average on remaining ${ungradedWeightTotal.toStringAsFixed(0)}% to pass.';
        }
      }
    }

    return {
      'earnedWeighted': earnedWeighted,
      'totalWeight': totalWeight,
      'statusText': statusText,
      'statusColor': statusColor,
      'detailText': detailText,
      'isAtRisk': statusText == 'FAILED' || statusText == 'AT RISK',
    };
  }

  void _goToTasksSchedule(Map<String, dynamic> summary) {
    final courseName = _courseNameController.text.trim();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => TasksSchedulePage(
          simulatedCourseName: courseName,
          isCourseAtRisk: summary['isAtRisk'] as bool,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _calculateGradeSummary();
    final Color statusColor = summary['statusColor'] as Color;
    final courseName = _courseNameController.text.trim();

    return Scaffold(
      appBar: DigitlyAppBar(
        activeIndex: 0,
        courseName: courseName,
        isCourseAtRisk: summary['isAtRisk'] as bool,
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
                    const Text(
                      'Course Grade Simulator',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _courseNameController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Course Name',
                              hintText: 'e.g. Mobile App',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _passingGradeController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Pass %',
                              hintText: '60',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Assessments & Weights',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFA855F7).withValues(alpha: 0.4),
                        blurRadius: 12,
                        spreadRadius: 0.5,
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _addAssessment,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Item'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA855F7),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(_assessments.length, (index) {
              final item = _assessments[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: item.nameController,
                              decoration: const InputDecoration(
                                labelText: 'Assessment Name',
                                hintText: 'e.g. Midterm, Quiz 1',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            children: [
                              Checkbox(
                                value: item.isGraded,
                                activeColor: const Color(0xFFA855F7),
                                onChanged: (val) {
                                  setState(() => item.isGraded = val ?? true);
                                },
                              ),
                              const Text('Graded',
                                  style: TextStyle(fontSize: 13)),
                            ],
                          ),
                          IconButton(
                            onPressed: _assessments.length > 1
                                ? () => _removeAssessment(index)
                                : null,
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: item.scoreController,
                              enabled: item.isGraded,
                              keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: item.isGraded ? 'Grade' : 'Pending',
                                hintText: '0',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<double>(
                              initialValue: item.outOf,
                              decoration: const InputDecoration(
                                labelText: 'Out Of',
                              ),
                              items: kOutOfOptions
                                  .map(
                                    (opt) => DropdownMenuItem(
                                  value: opt,
                                  child: Text('/ ${opt.toStringAsFixed(0)}'),
                                ),
                              )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => item.outOf = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: item.weightController,
                              keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Weight %',
                                hintText: '0',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),

            // Glowing Grade Result Card
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: 0.28),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: statusColor, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Weighted Total: ${(summary['earnedWeighted'] as double).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              summary['statusText'] as String,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        summary['detailText'] as String,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Glowing Primary CTA Button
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
                onPressed: () => _goToTasksSchedule(summary),
                icon: const Icon(Icons.calendar_month_rounded),
                label: const Text(
                  'Plan Exams & Study Schedule',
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