import 'package:flutter/services.dart';

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/api_client.dart';

class TeacherAssignmentDetailScreen extends StatefulWidget {
  const TeacherAssignmentDetailScreen({
    super.key,
    required this.apiClient,
    required this.user,
    required this.assignment,
  });

  final ApiClient apiClient;
  final AppUser user;
  final TeacherAssignmentSummary assignment;

  @override
  State<TeacherAssignmentDetailScreen> createState() =>
      _TeacherAssignmentDetailScreenState();
}

class _TeacherAssignmentDetailScreenState
    extends State<TeacherAssignmentDetailScreen> {
  TeacherAssignmentDetail? _detail;
  DateTime? _lastUpdated;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showLoader = true, bool isRefresh = false}) async {
    if (showLoader || _detail == null) {
      setState(() {
        _isLoading = true;
        if (!isRefresh) {
          _error = null;
        }
      });
    } else {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final detail = await widget.apiClient.getTeacherAssignmentDetail(
        teacherId: widget.user.id,
        classSubjectId: widget.assignment.classSubjectId,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _detail = detail;
        _error = null;
        _isLoading = false;
        _lastUpdated = DateTime.now();
      });
      if (isRefresh) {
        await HapticFeedback.selectionClick();
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        if (_detail == null) {
          _error = error.toString();
        }
        _isLoading = false;
      });
      if (_detail != null || isRefresh) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _refresh() {
    return _load(showLoader: false, isRefresh: true);
  }

  Future<void> _openGradeDialog(TeacherStudent student) async {
    final result = await _showGradeDialog(student);
    if (result == null) {
      return;
    }

    await _runMutation(() async {
      final detail = await widget.apiClient.createGrade(
        actorUserId: widget.user.id,
        studentId: student.studentId,
        classSubjectId: widget.assignment.classSubjectId,
        value: result.value,
        title: result.title,
        comment: result.comment,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _detail = detail;
        _lastUpdated = DateTime.now();
      });
      await HapticFeedback.mediumImpact();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Grade saved for ${student.studentName}.')),
      );
    });
  }

  Future<void> _openFinalGradeDialog(TeacherStudent student) async {
    final result = await _showFinalGradeDialog(student);
    if (result == null) {
      return;
    }

    await _runMutation(() async {
      final detail = await widget.apiClient.upsertFinalGrade(
        actorUserId: widget.user.id,
        studentId: student.studentId,
        classSubjectId: widget.assignment.classSubjectId,
        value: result.value,
        comment: result.comment,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _detail = detail;
        _lastUpdated = DateTime.now();
      });
      await HapticFeedback.mediumImpact();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Final grade updated for ${student.studentName}.')),
      );
    });
  }

  Future<void> _runMutation(Future<void> Function() action) async {
    setState(() {
      _isSaving = true;
    });
    try {
      await action();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<_GradeDialogResult?> _showGradeDialog(TeacherStudent student) async {
    final titleController = TextEditingController();
    final commentController = TextEditingController();
    int selectedValue = 5;

    final result = await showDialog<_GradeDialogResult>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Add grade for ${student.studentName}'),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: selectedValue,
                      items: List.generate(
                        5,
                        (index) => DropdownMenuItem<int>(
                          value: index + 1,
                          child: Text('${index + 1}'),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedValue = value;
                          });
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Grade value'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Comment',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) {
                      return;
                    }
                    Navigator.of(dialogContext).pop(
                      _GradeDialogResult(
                        value: selectedValue,
                        title: title,
                        comment: commentController.text.trim(),
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    commentController.dispose();
    return result;
  }

  Future<_FinalGradeDialogResult?> _showFinalGradeDialog(
    TeacherStudent student,
  ) async {
    final commentController = TextEditingController(
      text: student.finalGradeComment ?? '',
    );
    int selectedValue = student.finalGrade ?? 5;

    final result = await showDialog<_FinalGradeDialogResult>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Set final grade for ${student.studentName}'),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: selectedValue,
                      items: List.generate(
                        5,
                        (index) => DropdownMenuItem<int>(
                          value: index + 1,
                          child: Text('${index + 1}'),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedValue = value;
                          });
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Final grade value',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Comment',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(
                      _FinalGradeDialogResult(
                        value: selectedValue,
                        comment: commentController.text.trim(),
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    commentController.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.assignment.subjectName),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading && _detail == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _detail == null) {
      return Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final detail = _detail!;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          if (_isSaving || _isLoading) const LinearProgressIndicator(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.subjectName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      Chip(label: Text(detail.schoolClassDisplayName)),
                      Chip(label: Text(detail.schoolYear)),
                      Chip(label: Text('${detail.students.length} students')),
                    ],
                  ),
                  if (_lastUpdated != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Last updated: ${_formatTeacherTime(_lastUpdated!)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(detail.description),
                  const SizedBox(height: 10),
                  Text(
                    detail.requiredBook.isEmpty
                        ? 'Required book: not specified'
                        : 'Required book: ${detail.requiredBook}',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    detail.lessonsDescription.isEmpty
                        ? 'Lessons: not specified'
                        : detail.lessonsDescription,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...detail.students.map(
            (student) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  title: Text(
                    student.studentName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      Chip(
                        label: Text(
                          student.averageGrade == null
                              ? 'Average: -'
                              : 'Average: ${student.averageGrade!.toStringAsFixed(1)}',
                        ),
                      ),
                      Chip(
                        label: Text(
                          student.finalGrade == null
                              ? 'Final: not set'
                              : 'Final: ${student.finalGrade}',
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Row(
                      children: [
                        FilledButton.tonalIcon(
                          onPressed:
                              _isSaving ? null : () => _openGradeDialog(student),
                          icon: const Icon(Icons.add_task_outlined),
                          label: const Text('Add grade'),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed:
                              _isSaving ? null : () => _openFinalGradeDialog(student),
                          icon: const Icon(Icons.school_outlined),
                          label: const Text('Set final grade'),
                        ),
                      ],
                    ),
                    if ((student.finalGradeComment ?? '').isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Final note: ${student.finalGradeComment!}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (student.grades.isEmpty)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('No grades recorded yet.'),
                      )
                    else
                      ...student.grades.map(
                        (grade) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          color: const Color(0xFFF9F5ED),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF155E63),
                              foregroundColor: Colors.white,
                              child: Text('${grade.value}'),
                            ),
                            title: Text(grade.title),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(_formatTeacherDate(grade.createdAt)),
                                if ((grade.comment ?? '').isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(grade.comment!),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeDialogResult {
  const _GradeDialogResult({
    required this.value,
    required this.title,
    required this.comment,
  });

  final int value;
  final String title;
  final String comment;
}

class _FinalGradeDialogResult {
  const _FinalGradeDialogResult({required this.value, required this.comment});

  final int value;
  final String comment;
}

String _formatTeacherDate(DateTime value) {
  String two(int number) => number.toString().padLeft(2, '0');
  return '${value.year}.${two(value.month)}.${two(value.day)} ${two(value.hour)}:${two(value.minute)}';
}

String _formatTeacherTime(DateTime value) {
  String two(int number) => number.toString().padLeft(2, '0');
  return '${two(value.hour)}:${two(value.minute)}';
}