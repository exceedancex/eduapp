import 'package:flutter/material.dart';

import '../models/app_models.dart';

class SubjectDetailScreen extends StatelessWidget {
  const SubjectDetailScreen({
    super.key,
    required this.subject,
    required this.classDisplayName,
  });

  final StudentSubject subject;
  final String classDisplayName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(subject.subjectName)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.subjectName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      Chip(label: Text(classDisplayName)),
                      Chip(label: Text(subject.schoolYear)),
                      Chip(label: Text('Teacher: ${subject.teacherName}')),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _DetailRow(label: 'Description', value: subject.description),
                  const SizedBox(height: 12),
                  _DetailRow(
                    label: 'Required book',
                    value: subject.requiredBook.isEmpty
                        ? 'Not specified'
                        : subject.requiredBook,
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    label: 'Lesson structure',
                    value: subject.lessonsDescription,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: const Color(0xFFE9F5EF),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  Text(
                    subject.averageGrade == null
                        ? 'Average: -'
                        : 'Average: ${subject.averageGrade!.toStringAsFixed(1)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subject.finalGrade == null
                        ? 'Final grade not entered yet'
                        : 'Final grade: ${subject.finalGrade}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if ((subject.finalGradeComment ?? '').isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(subject.finalGradeComment!),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Grade History',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (subject.grades.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No grades have been entered for this subject yet.'),
              ),
            )
          else
            ...subject.grades.map(
              (grade) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF155E63),
                      foregroundColor: Colors.white,
                      child: Text('${grade.value}'),
                    ),
                    title: Text(grade.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Text(_formatDateTime(grade.createdAt)),
                        if ((grade.comment ?? '').isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(grade.comment!),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(value.isEmpty ? 'Not specified' : value),
      ],
    );
  }
}

String _formatDateTime(DateTime value) {
  String two(int number) => number.toString().padLeft(2, '0');
  return '${value.year}.${two(value.month)}.${two(value.day)} ${two(value.hour)}:${two(value.minute)}';
}