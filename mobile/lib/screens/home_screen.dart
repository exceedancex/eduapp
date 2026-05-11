import 'package:flutter/services.dart';

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/api_client.dart';
import 'admin_management_screen.dart';
import 'student_dashboard_screen.dart';
import 'super_admin_screen.dart';
import 'teacher_assignments_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.user,
    required this.apiClient,
    required this.onLogout,
    required this.largeTextEnabled,
    required this.highContrastEnabled,
    required this.onLargeTextChanged,
    required this.onHighContrastChanged,
  });

  final AppUser user;
  final ApiClient apiClient;
  final VoidCallback onLogout;
  final bool largeTextEnabled;
  final bool highContrastEnabled;
  final ValueChanged<bool> onLargeTextChanged;
  final ValueChanged<bool> onHighContrastChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('School Portal'),
        actions: [
          TextButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Signed in as ${user.role.label}'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            Chip(
                              label: Text(user.email),
                              avatar: const Icon(Icons.mail_outline, size: 18),
                            ),
                            Chip(
                              label: Text(user.role.label),
                              avatar: const Icon(
                                Icons.badge_outlined,
                                size: 18,
                              ),
                            ),
                            if (user.schoolClassDisplayName != null)
                              Chip(
                                label: Text(user.schoolClassDisplayName!),
                                avatar: const Icon(
                                  Icons.groups_outlined,
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: _buildActions(context),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Accessibility',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Use the quick settings below to make the main screens easier to read and demonstrate mobile feedback.',
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Large text mode'),
                          subtitle: Text(
                            largeTextEnabled
                                ? 'Large text mode: On'
                                : 'Large text mode: Off',
                          ),
                          value: largeTextEnabled,
                          onChanged: (value) {
                            HapticFeedback.selectionClick();
                            onLargeTextChanged(value);
                          },
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('High contrast mode'),
                          subtitle: Text(
                            highContrastEnabled
                                ? 'High contrast mode: On'
                                : 'High contrast mode: Off',
                          ),
                          value: highContrastEnabled,
                          onChanged: (value) {
                            HapticFeedback.selectionClick();
                            onHighContrastChanged(value);
                          },
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Mobile haptic feedback triggered',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.vibration_outlined),
                          label: const Text('Test mobile haptic feedback'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(_roleHint(user.role), style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActions(BuildContext context) {
    switch (user.role) {
      case UserRole.student:
        return [
          _ActionCard(
            title: 'My Class And Grades',
            description:
                'Open current-year subjects, grade history, and final marks.',
            icon: Icons.auto_stories_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => StudentDashboardScreen(
                    apiClient: apiClient,
                    user: user,
                  ),
                ),
              );
            },
          ),
        ];
      case UserRole.teacher:
        return [
          _ActionCard(
            title: 'Assigned Subjects',
            description:
                'Open your class-subject assignments and record grades.',
            icon: Icons.assignment_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => TeacherAssignmentsScreen(
                    apiClient: apiClient,
                    user: user,
                  ),
                ),
              );
            },
          ),
        ];
      case UserRole.admin:
        return [
          _ActionCard(
            title: 'School Management',
            description:
                'Create users, classes, subjects, and class-subject assignments.',
            icon: Icons.dashboard_customize_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => AdminManagementScreen(
                    apiClient: apiClient,
                    user: user,
                  ),
                ),
              );
            },
          ),
        ];
      case UserRole.superAdmin:
        return [
          _ActionCard(
            title: 'Privileged Accounts',
            description:
                'Review and create admin and super-admin accounts.',
            icon: Icons.shield_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => SuperAdminScreen(
                    apiClient: apiClient,
                    user: user,
                  ),
                ),
              );
            },
          ),
        ];
    }
  }

  String _roleHint(UserRole role) {
    switch (role) {
      case UserRole.student:
        return 'Student mode shows the current class, subject details, all recorded grades, and the year-end result when available.';
      case UserRole.teacher:
        return 'Teacher mode is centered on assigned class-subjects, student rosters, ordinary grades, and final grades.';
      case UserRole.admin:
        return 'Admin mode manages student and teacher accounts, classes, subjects, and yearly class-subject assignments.';
      case UserRole.superAdmin:
        return 'Super-admin mode manages the privileged users who administer the school portal itself.';
    }
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Card(
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 30),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(description),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
