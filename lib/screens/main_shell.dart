import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../services/firebase_services.dart';
import '../theme/app_theme.dart';
import '../widgets/study_components.dart';
import 'add_edit_schoolwork_screen.dart';
import 'home_dashboard_screen.dart';
import 'profile_screen.dart';
import 'subjects_screen.dart';

class MainShell extends StatefulWidget {
  final String uid;
  final String userName;
  final String email;
  final Future<void> Function() onSignOut;
  final Future<void> Function(String email) onResetPassword;
  final Future<void> Function(String displayName) onUpdateProfile;

  const MainShell({
    super.key,
    required this.uid,
    required this.userName,
    required this.email,
    required this.onSignOut,
    required this.onResetPassword,
    required this.onUpdateProfile,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentTab = 0;
  String? _subjectFilterId;
  final _dataService = StudyDataService();
  List<SubjectItem> _subjects = [];
  List<SchoolworkItem> _tasks = [];
  Object? _loadError;
  bool _isLoading = true;
  late String _userName;

  @override
  void initState() {
    super.initState();
    _userName = widget.userName;
    _loadStudyData();
  }

  Future<void> _updateProfile(String displayName) async {
    await widget.onUpdateProfile(displayName);
    if (!mounted) return;
    setState(() => _userName = displayName);
  }

  Future<void> _loadStudyData() async {
    try {
      final result = await _dataService.load(widget.uid);
      if (!mounted) return;
      setState(() {
        _subjects = result.subjects;
        _tasks = result.schoolwork;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not save your changes: $error')),
    );
  }

  Future<void> _toggleTaskComplete(String taskId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final current = _tasks[idx];
    final isCompleted = current.status == SchoolworkStatus.completed;
    final updated = current.copyWith(
      status: isCompleted
          ? SchoolworkStatus.pending
          : SchoolworkStatus.completed,
    );
    try {
      await _dataService.saveSchoolwork(widget.uid, updated);
      if (!mounted) return;
      setState(() => _tasks[idx] = updated);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _deleteSchoolwork(SchoolworkItem task) async {
    await _dataService.deleteSchoolwork(widget.uid, task.id);
    if (!mounted) return;
    setState(() => _tasks.removeWhere((item) => item.id == task.id));
  }

  Future<void> _confirmDeleteSubject(SubjectItem subject) async {
    final linkedWorkCount = _tasks
        .where((task) => task.subjectId == subject.id)
        .length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete subject?'),
        content: Text(
          linkedWorkCount == 0
              ? '${subject.name} will be permanently deleted.'
              : '${subject.name} and ${linkedWorkCount == 1 ? 'its 1 schoolwork item' : 'its $linkedWorkCount schoolwork items'} will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _dataService.deleteSubject(widget.uid, subject.id);
      if (!mounted) return;
      setState(() {
        _subjects.removeWhere((item) => item.id == subject.id);
        _tasks.removeWhere((task) => task.subjectId == subject.id);
        if (_subjectFilterId == subject.id) _subjectFilterId = null;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Subject could not be deleted: $error')),
        );
      }
    }
  }

  Future<void> _openAddEditSchoolwork({SchoolworkItem? task}) async {
    if (_subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a subject before creating schoolwork.'),
        ),
      );
      setState(() => _currentTab = 1);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AddEditSchoolworkScreen(
          subjects: _subjects,
          initialTask: task,
          onSave: (saved) async {
            await _dataService.saveSchoolwork(widget.uid, saved);
            if (!mounted) return;
            setState(() {
              final existingIdx = _tasks.indexWhere((t) => t.id == saved.id);
              if (existingIdx >= 0) {
                _tasks[existingIdx] = saved;
              } else {
                _tasks.insert(0, saved);
              }
            });
          },
          onDelete: _deleteSchoolwork,
        ),
      ),
    );
  }

  Future<void> _openAddSubjectDialog() async {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final instructorController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: StudyColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StudyRadius.lg),
        ),
        title: Text('Add Subject', style: StudyTypography.headlineMd()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StudyInputField(
              label: 'Subject Code',
              controller: codeController,
              hintText: 'e.g., PHYS 101',
            ),
            const SizedBox(height: StudySpacing.gutterSm),
            StudyInputField(
              label: 'Subject Name',
              controller: nameController,
              hintText: 'e.g., Classical Mechanics',
            ),
            const SizedBox(height: StudySpacing.gutterSm),
            StudyInputField(
              label: 'Instructor',
              controller: instructorController,
              hintText: 'e.g., Dr. Alan Grant',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: StudyTypography.labelLg(
                color: StudyColors.onSurfaceVariant,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: StudyColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(StudyRadius.md),
              ),
            ),
            onPressed: () async {
              final code = codeController.text.trim();
              final name = nameController.text.trim();
              if (code.isNotEmpty && name.isNotEmpty) {
                final subject = SubjectItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  code: code.toUpperCase(),
                  name: name,
                  instructor: instructorController.text.trim().isEmpty
                      ? 'TBA'
                      : instructorController.text.trim(),
                  statusText: 'All done',
                  statusColor: StudyColors.success,
                  badgeBgColor: StudyColors.primaryContainer,
                  badgeTextColor: StudyColors.onPrimaryContainer,
                );
                try {
                  await _dataService.saveSubject(widget.uid, subject);
                  if (!mounted) return;
                  setState(() => _subjects.add(subject));
                  if (ctx.mounted) Navigator.of(ctx).pop();
                } catch (error) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text('Could not save subject: $error')),
                    );
                  }
                }
                return;
              }
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(
                  content: Text('Enter both a subject code and name.'),
                ),
              );
            },
            child: Text(
              'Save',
              style: StudyTypography.labelLg(color: StudyColors.onPrimary),
            ),
          ),
        ],
      ),
    );
    codeController.dispose();
    nameController.dispose();
    instructorController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load your study data: $_loadError'),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: StudyColors.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: _currentTab,
                children: [
                  HomeDashboardScreen(
                    tasks: _tasks,
                    subjects: _subjects,
                    userName: widget.userName,
                    initialSubjectFilterId: _subjectFilterId,
                    onClearSubjectFilter: () =>
                        setState(() => _subjectFilterId = null),
                    onToggleTaskComplete: _toggleTaskComplete,
                    onEditTask: (task) => _openAddEditSchoolwork(task: task),
                  ),
                  SubjectsScreen(
                    subjects: _subjects,
                    onSelectSubject: (subject) {
                      setState(() {
                        _subjectFilterId = subject.id;
                        _currentTab = 0;
                      });
                    },
                    onAddSubject: _openAddSubjectDialog,
                    onDeleteSubject: _confirmDeleteSubject,
                  ),
                  _CalendarTabView(
                    tasks: _tasks,
                    subjects: _subjects,
                    onEditTask: (task) => _openAddEditSchoolwork(task: task),
                  ),
                  ProfileScreen(
                    userName: _userName,
                    email: widget.email,
                    onSignOut: widget.onSignOut,
                    onResetPassword: widget.onResetPassword,
                    onUpdateProfile: _updateProfile,
                  ),
                ],
              ),
            ),

            // Floating Action Button (Home tab)
            if (_currentTab == 0)
              Positioned(
                bottom: 96,
                right: 16,
                child: Material(
                  color: StudyColors.primary,
                  shape: const CircleBorder(),
                  elevation: 0,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _openAddEditSchoolwork(),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: StudyShadows.md,
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 24,
                        color: StudyColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),

            // Floating Bottom Navigation Bar
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: StudyFloatingNavBar(
                    currentIndex: _currentTab,
                    onTap: (index) => setState(() => _currentTab = index),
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

class _CalendarTabView extends StatelessWidget {
  final List<SchoolworkItem> tasks;
  final List<SubjectItem> subjects;
  final ValueChanged<SchoolworkItem> onEditTask;

  const _CalendarTabView({
    required this.tasks,
    required this.subjects,
    required this.onEditTask,
  });

  SubjectItem _subjectFor(String id) {
    return subjects.firstWhere((s) => s.id == id, orElse: () => subjects.first);
  }

  @override
  Widget build(BuildContext context) {
    final sorted = List<SchoolworkItem>.from(tasks)
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 112),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              StudySpacing.gutterMd,
              StudySpacing.gutterLg,
              StudySpacing.gutterMd,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Calendar', style: StudyTypography.displayMdMobile()),
                const SizedBox(height: 2),
                Text(
                  'December 2026 • Upcoming Deadlines',
                  style: StudyTypography.bodySm(
                    color: StudyColors.onSurfaceVariant,
                    tabular: true,
                  ),
                ),
                const SizedBox(height: StudySpacing.gutterMd),
                ...sorted.map((task) {
                  final subject = _subjectFor(task.subjectId);
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: StudySpacing.gutterSm,
                    ),
                    child: StudyCard(
                      onTap: () => onEditTask(task),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: StudyColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(
                                StudyRadius.md,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'DEC',
                                  style: StudyTypography.labelSm(
                                    color: StudyColors.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  '${task.dueDate.day}',
                                  style: StudyTypography.titleMd(
                                    color: StudyColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: StudySpacing.gutterMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  subject.code,
                                  style: StudyTypography.monoSm(
                                    color: subject.badgeTextColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  task.title,
                                  style: StudyTypography.titleSm(),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  task.dueDisplay,
                                  style: StudyTypography.bodySm(tabular: true),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: StudyColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
