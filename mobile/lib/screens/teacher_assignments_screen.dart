import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/api_client.dart';
import 'teacher_assignment_detail_screen.dart';

class TeacherAssignmentsScreen extends StatefulWidget {
  const TeacherAssignmentsScreen({
    super.key,
    required this.apiClient,
    required this.user,
  });

  final ApiClient apiClient;
  final AppUser user;

  @override
  State<TeacherAssignmentsScreen> createState() =>
      _TeacherAssignmentsScreenState();
}

class _TeacherAssignmentsScreenState extends State<TeacherAssignmentsScreen> {
  late Future<List<TeacherAssignmentSummary>> _assignmentsFuture;

  @override
  void initState() {
    super.initState();
    _assignmentsFuture = _loadAssignments();
  }

  Future<List<TeacherAssignmentSummary>> _loadAssignments() {
    return widget.apiClient.getTeacherAssignments(widget.user.id);
  }

  void _reload() {
    setState(() {
      _assignmentsFuture = _loadAssignments();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned Subjects'),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<List<TeacherAssignmentSummary>>(
        future: _assignmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _TeacherErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }

          final assignments = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Open an assignment to view the student roster, record ordinary grades, or update the year-end final grade.',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (assignments.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No class-subject assignments were found.'),
                  ),
                )
              else
                ...assignments.map(
                  (assignment) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) =>
                                  TeacherAssignmentDetailScreen(
                                    apiClient: widget.apiClient,
                                    user: widget.user,
                                    assignment: assignment,
                                  ),
                            ),
                          );
                          _reload();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          assignment.subjectName,
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(assignment.schoolClassDisplayName),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios, size: 18),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  Chip(label: Text(assignment.schoolYear)),
                                  Chip(
                                    label: Text(
                                      '${assignment.studentCount} students',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TeacherErrorView extends StatelessWidget {
  const _TeacherErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}