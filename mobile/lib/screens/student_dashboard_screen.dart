import 'package:flutter/services.dart';

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/api_client.dart';
import 'subject_detail_screen.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({
    super.key,
    required this.apiClient,
    required this.user,
  });

  final ApiClient apiClient;
  final AppUser user;

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  late Future<StudentDashboard> _dashboardFuture;
  DateTime? _lastUpdated;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  Future<StudentDashboard> _fetchDashboard() {
    return widget.apiClient.getStudentDashboard(widget.user.id);
  }

  Future<StudentDashboard> _loadDashboard() async {
    final dashboard = await _fetchDashboard();
    if (mounted) {
      setState(() {
        _lastUpdated = DateTime.now();
      });
    }
    return dashboard;
  }

  void _reload() {
    setState(() {
      _dashboardFuture = _loadDashboard();
    });
  }

  Future<void> _refreshDashboard() async {
    try {
      final dashboard = await _fetchDashboard();
      if (!mounted) {
        return;
      }
      await HapticFeedback.selectionClick();
      setState(() {
        _dashboardFuture = Future<StudentDashboard>.value(dashboard);
        _lastUpdated = DateTime.now();
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Class And Grades'),
        actions: [
          IconButton(
            onPressed: _refreshDashboard,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<StudentDashboard>(
        future: _dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _LoadErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }

          final dashboard = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refreshDashboard,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dashboard.user.name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            Chip(
                              avatar: const Icon(Icons.groups_outlined, size: 18),
                              label: Text(dashboard.schoolClassDisplayName),
                            ),
                            Chip(
                              avatar: const Icon(
                                Icons.calendar_month_outlined,
                                size: 18,
                              ),
                              label: Text(dashboard.schoolYear),
                            ),
                            Chip(
                              avatar: const Icon(Icons.menu_book_outlined, size: 18),
                              label: Text('${dashboard.subjects.length} subjects'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tap a subject to open the full subject details, grade history, and final result.',
                          style: theme.textTheme.bodyLarge,
                        ),
                        if (_lastUpdated != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            'Last updated: ${_formatDashboardTime(_lastUpdated!)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (dashboard.subjects.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No subjects are assigned to your class yet.'),
                    ),
                  )
                else
                  ...dashboard.subjects.map(
                    (subject) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) => SubjectDetailScreen(
                                  subject: subject,
                                  classDisplayName:
                                      dashboard.schoolClassDisplayName,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            subject.subjectName,
                                            style: theme.textTheme.titleLarge
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text('Teacher: ${subject.teacherName}'),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.arrow_forward_ios, size: 18),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    Chip(
                                      label: Text(
                                        subject.averageGrade == null
                                            ? 'Average: -'
                                            : 'Average: ${subject.averageGrade!.toStringAsFixed(1)}',
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        subject.finalGrade == null
                                            ? 'Final grade: not set'
                                            : 'Final grade: ${subject.finalGrade}',
                                      ),
                                    ),
                                    Chip(
                                      label: Text('${subject.grades.length} grades'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  subject.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LoadErrorView extends StatelessWidget {
  const _LoadErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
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
      ),
    );
  }
}

String _formatDashboardTime(DateTime value) {
  String two(int number) => number.toString().padLeft(2, '0');
  return '${two(value.hour)}:${two(value.minute)}';
}