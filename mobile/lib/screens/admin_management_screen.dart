import 'package:flutter/services.dart';

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/api_client.dart';

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({
    super.key,
    required this.apiClient,
    required this.user,
  });

  final ApiClient apiClient;
  final AppUser user;

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _userEmailController = TextEditingController();
  final TextEditingController _userPasswordController = TextEditingController();
  final TextEditingController _classStartYearController = TextEditingController(
    text: '2009',
  );
  final TextEditingController _classCodeController = TextEditingController();
  final TextEditingController _subjectNameController = TextEditingController();
  final TextEditingController _subjectDescriptionController =
      TextEditingController();
  final TextEditingController _subjectBookController = TextEditingController();
  final TextEditingController _subjectLessonsController =
      TextEditingController();
  final TextEditingController _assignmentSchoolYearController =
      TextEditingController(text: '2025/2026');

  AdminDashboard? _dashboard;
  UserRole _selectedUserRole = UserRole.student;
  int? _selectedUserClassId;
  int? _selectedAssignmentClassId;
  int? _selectedAssignmentSubjectId;
  int? _selectedAssignmentTeacherId;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _userEmailController.dispose();
    _userPasswordController.dispose();
    _classStartYearController.dispose();
    _classCodeController.dispose();
    _subjectNameController.dispose();
    _subjectDescriptionController.dispose();
    _subjectBookController.dispose();
    _subjectLessonsController.dispose();
    _assignmentSchoolYearController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboard({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final dashboard = await widget.apiClient.getAdminDashboard(widget.user.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _dashboard = dashboard;
        _error = null;
        _isLoading = false;
        _selectedUserClassId = _resolveSelection(
          _selectedUserClassId,
          dashboard.classes.map((item) => item.id).toList(),
        );
        _selectedAssignmentClassId = _resolveSelection(
          _selectedAssignmentClassId,
          dashboard.classes.map((item) => item.id).toList(),
        );
        _selectedAssignmentSubjectId = _resolveSelection(
          _selectedAssignmentSubjectId,
          dashboard.subjects.map((item) => item.id).toList(),
        );
        _selectedAssignmentTeacherId = _resolveSelection(
          _selectedAssignmentTeacherId,
          dashboard.teachers.map((item) => item.id).toList(),
        );
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  int? _resolveSelection(int? currentValue, List<int> ids) {
    if (ids.isEmpty) {
      return null;
    }
    if (currentValue != null && ids.contains(currentValue)) {
      return currentValue;
    }
    return ids.first;
  }

  Future<void> _runMutation(
    Future<void> Function() action,
    String successMessage,
  ) async {
    setState(() {
      _isSaving = true;
    });
    try {
      await action();
      await _loadDashboard(showLoader: false);
      if (!mounted) {
        return;
      }
      await HapticFeedback.mediumImpact();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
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

  Future<void> _createUser() async {
    final name = _userNameController.text.trim();
    final email = _userEmailController.text.trim();
    final password = _userPasswordController.text;
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name, email, and password are required.')),
      );
      return;
    }
    if (_selectedUserRole == UserRole.student && _selectedUserClassId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create a school class before adding student accounts.'),
        ),
      );
      return;
    }

    await _runMutation(() async {
      await widget.apiClient.createManagedUser(
        actorUserId: widget.user.id,
        name: name,
        email: email,
        password: password,
        role: _selectedUserRole,
        schoolClassId: _selectedUserRole == UserRole.student
            ? _selectedUserClassId
            : null,
      );
      _userNameController.clear();
      _userEmailController.clear();
      _userPasswordController.clear();
    }, 'Account created.');
  }

  Future<void> _createClass() async {
    final startYear = int.tryParse(_classStartYearController.text.trim());
    final classCode = _classCodeController.text.trim();
    if (startYear == null || classCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Start year and class code are required.')),
      );
      return;
    }

    await _runMutation(() async {
      await widget.apiClient.createSchoolClass(
        actorUserId: widget.user.id,
        startYear: startYear,
        classCode: classCode,
      );
      _classCodeController.clear();
    }, 'School class created.');
  }

  Future<void> _createSubject() async {
    final name = _subjectNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subject name is required.')),
      );
      return;
    }

    await _runMutation(() async {
      await widget.apiClient.createSubject(
        actorUserId: widget.user.id,
        name: name,
        description: _subjectDescriptionController.text.trim(),
        requiredBook: _subjectBookController.text.trim(),
        lessonsDescription: _subjectLessonsController.text.trim(),
      );
      _subjectNameController.clear();
      _subjectDescriptionController.clear();
      _subjectBookController.clear();
      _subjectLessonsController.clear();
    }, 'Subject created.');
  }

  Future<void> _createAssignment() async {
    if (_selectedAssignmentClassId == null ||
        _selectedAssignmentSubjectId == null ||
        _selectedAssignmentTeacherId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Class, subject, and teacher selections are required.'),
        ),
      );
      return;
    }

    final schoolYear = _assignmentSchoolYearController.text.trim();
    if (schoolYear.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('School year is required.')),
      );
      return;
    }

    await _runMutation(() async {
      await widget.apiClient.createClassSubject(
        actorUserId: widget.user.id,
        schoolClassId: _selectedAssignmentClassId!,
        subjectId: _selectedAssignmentSubjectId!,
        teacherId: _selectedAssignmentTeacherId!,
        schoolYear: schoolYear,
      );
    }, 'Class-subject assignment created.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('School Management'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadDashboard,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _dashboard == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _dashboard == null) {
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
                  onPressed: _loadDashboard,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final dashboard = _dashboard!;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (_isLoading || _isSaving) const LinearProgressIndicator(),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _MetricCard(label: 'Users', value: dashboard.overview.totalUsers),
            _MetricCard(label: 'Students', value: dashboard.overview.students),
            _MetricCard(label: 'Teachers', value: dashboard.overview.teachers),
            _MetricCard(label: 'Classes', value: dashboard.overview.classes),
            _MetricCard(label: 'Subjects', value: dashboard.overview.subjects),
            _MetricCard(
              label: 'Assignments',
              value: dashboard.overview.classSubjects,
            ),
            _MetricCard(label: 'Grades', value: dashboard.overview.grades),
            _MetricCard(
              label: 'Final grades',
              value: dashboard.overview.finalGrades,
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Accounts',
          subtitle:
              'Create student and teacher accounts. Student accounts can be attached to a class immediately.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _formFieldBox(
                    child: TextField(
                      controller: _userNameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                  ),
                  _formFieldBox(
                    child: TextField(
                      controller: _userEmailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                  ),
                  _formFieldBox(
                    child: TextField(
                      controller: _userPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                  ),
                  _formFieldBox(
                    child: DropdownButtonFormField<UserRole>(
                      initialValue: _selectedUserRole,
                      items: const [UserRole.student, UserRole.teacher]
                          .map(
                            (role) => DropdownMenuItem<UserRole>(
                              value: role,
                              child: Text(role.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedUserRole = value;
                          });
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Role'),
                    ),
                  ),
                  if (_selectedUserRole == UserRole.student)
                    _formFieldBox(
                      child: DropdownButtonFormField<int>(
                        initialValue: _selectedUserClassId,
                        items: dashboard.classes
                            .map(
                              (schoolClass) => DropdownMenuItem<int>(
                                value: schoolClass.id,
                                child: Text(schoolClass.displayName),
                              ),
                            )
                            .toList(),
                        onChanged: dashboard.classes.isEmpty
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedUserClassId = value;
                                });
                              },
                        decoration: const InputDecoration(
                          labelText: 'School class',
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSaving ? null : _createUser,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Create account'),
              ),
              const SizedBox(height: 24),
              Text(
                'Students',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...dashboard.students.map(_buildUserTile),
              const SizedBox(height: 20),
              Text(
                'Teachers',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...dashboard.teachers.map(_buildUserTile),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'School Classes',
          subtitle: 'Create the classes that students belong to.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _formFieldBox(
                    width: 200,
                    child: TextField(
                      controller: _classStartYearController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Start year'),
                    ),
                  ),
                  _formFieldBox(
                    width: 200,
                    child: TextField(
                      controller: _classCodeController,
                      decoration: const InputDecoration(labelText: 'Class code'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSaving ? null : _createClass,
                icon: const Icon(Icons.add_home_work_outlined),
                label: const Text('Create class'),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: dashboard.classes
                    .map(
                      (schoolClass) => Chip(
                        label: Text(
                          '${schoolClass.displayName} • ${schoolClass.studentCount} students',
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Subjects',
          subtitle: 'Create subjects with the supporting details shown to students.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _formFieldBox(
                    child: TextField(
                      controller: _subjectNameController,
                      decoration: const InputDecoration(labelText: 'Subject name'),
                    ),
                  ),
                  _formFieldBox(
                    child: TextField(
                      controller: _subjectBookController,
                      decoration: const InputDecoration(
                        labelText: 'Required book',
                      ),
                    ),
                  ),
                  _formFieldBox(
                    width: 320,
                    child: TextField(
                      controller: _subjectDescriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                  ),
                  _formFieldBox(
                    width: 320,
                    child: TextField(
                      controller: _subjectLessonsController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Lessons description',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSaving ? null : _createSubject,
                icon: const Icon(Icons.library_add_outlined),
                label: const Text('Create subject'),
              ),
              const SizedBox(height: 24),
              ...dashboard.subjects.map(
                (subject) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(subject.name),
                  subtitle: Text(
                    subject.requiredBook.isEmpty
                        ? subject.description
                        : '${subject.requiredBook} • ${subject.description}',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Class-Subject Assignments',
          subtitle:
              'Assign a subject to a class for a school year and choose the responsible teacher.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _formFieldBox(
                    child: DropdownButtonFormField<int>(
                      initialValue: _selectedAssignmentClassId,
                      items: dashboard.classes
                          .map(
                            (schoolClass) => DropdownMenuItem<int>(
                              value: schoolClass.id,
                              child: Text(schoolClass.displayName),
                            ),
                          )
                          .toList(),
                      onChanged: dashboard.classes.isEmpty
                          ? null
                          : (value) {
                              setState(() {
                                _selectedAssignmentClassId = value;
                              });
                            },
                      decoration: const InputDecoration(labelText: 'Class'),
                    ),
                  ),
                  _formFieldBox(
                    child: DropdownButtonFormField<int>(
                      initialValue: _selectedAssignmentSubjectId,
                      items: dashboard.subjects
                          .map(
                            (subject) => DropdownMenuItem<int>(
                              value: subject.id,
                              child: Text(subject.name),
                            ),
                          )
                          .toList(),
                      onChanged: dashboard.subjects.isEmpty
                          ? null
                          : (value) {
                              setState(() {
                                _selectedAssignmentSubjectId = value;
                              });
                            },
                      decoration: const InputDecoration(labelText: 'Subject'),
                    ),
                  ),
                  _formFieldBox(
                    child: DropdownButtonFormField<int>(
                      initialValue: _selectedAssignmentTeacherId,
                      items: dashboard.teachers
                          .map(
                            (teacher) => DropdownMenuItem<int>(
                              value: teacher.id,
                              child: Text(teacher.name),
                            ),
                          )
                          .toList(),
                      onChanged: dashboard.teachers.isEmpty
                          ? null
                          : (value) {
                              setState(() {
                                _selectedAssignmentTeacherId = value;
                              });
                            },
                      decoration: const InputDecoration(labelText: 'Teacher'),
                    ),
                  ),
                  _formFieldBox(
                    width: 200,
                    child: TextField(
                      controller: _assignmentSchoolYearController,
                      decoration: const InputDecoration(
                        labelText: 'School year',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSaving ? null : _createAssignment,
                icon: const Icon(Icons.link_outlined),
                label: const Text('Create assignment'),
              ),
              const SizedBox(height: 24),
              ...dashboard.classSubjects.map(
                (assignment) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.assignment_turned_in_outlined),
                  title: Text(
                    '${assignment.schoolClassDisplayName} • ${assignment.subjectName}',
                  ),
                  subtitle: Text(
                    '${assignment.schoolYear} • ${assignment.teacherName}',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserTile(AppUser user) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        user.role == UserRole.student
            ? Icons.school_outlined
            : Icons.menu_book_outlined,
      ),
      title: Text(user.name),
      subtitle: Text(
        user.schoolClassDisplayName == null
            ? user.email
            : '${user.email} • ${user.schoolClassDisplayName}',
      ),
      trailing: Text(user.enabled ? 'Enabled' : 'Disabled'),
    );
  }

  Widget _formFieldBox({required Widget child, double width = 260}) {
    return SizedBox(width: width, child: child);
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(subtitle),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}