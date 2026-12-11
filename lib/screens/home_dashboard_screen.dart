import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';
import '../widgets/study_components.dart';

class HomeDashboardScreen extends StatefulWidget {
  final List<SchoolworkItem> tasks;
  final List<SubjectItem> subjects;
  final String userName;
  final String? initialSubjectFilterId;
  final VoidCallback onClearSubjectFilter;
  final ValueChanged<String> onToggleTaskComplete;
  final ValueChanged<SchoolworkItem> onEditTask;

  const HomeDashboardScreen({
    super.key,
    required this.tasks,
    required this.subjects,
    required this.userName,
    this.initialSubjectFilterId,
    required this.onClearSubjectFilter,
    required this.onToggleTaskComplete,
    required this.onEditTask,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  String _activeStatus = 'All';
  String _activePriority = 'All';

  static const _statusOptions = [
    'All',
    'Pending',
    'In Progress',
    'Completed',
    'Overdue',
  ];

  static const _priorityOptions = ['All', 'High', 'Medium', 'Low'];

  SubjectItem _subjectFor(String subjectId) {
    return widget.subjects.firstWhere(
      (s) => s.id == subjectId,
      orElse: () => widget.subjects.first,
    );
  }

  List<SchoolworkItem> get _filteredTasks {
    return widget.tasks.where((task) {
      final matchStatus =
          _activeStatus == 'All' || task.status.label == _activeStatus;
      final matchPriority =
          _activePriority == 'All' || task.priority.label == _activePriority;
      final matchSubject =
          widget.initialSubjectFilterId == null ||
          task.subjectId == widget.initialSubjectFilterId;
      return matchStatus && matchPriority && matchSubject;
    }).toList();
  }

  int get _dueSoonCount {
    return widget.tasks
        .where((t) => t.status != SchoolworkStatus.completed)
        .length
        .clamp(0, 99);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTasks;
    final dueSoonLabel =
        '$_dueSoonCount ${_dueSoonCount == 1 ? 'task' : 'tasks'} due soon';
    final today = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 144),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  StudySpacing.gutterMd,
                  StudySpacing.gutterLg,
                  StudySpacing.gutterMd,
                  StudySpacing.gutterSm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${weekdays[today.weekday - 1]}, ${months[today.month - 1]} ${today.day}',
                              style: StudyTypography.labelMd(
                                color: StudyColors.onSurfaceVariant,
                                tabular: true,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Hi ${widget.userName.split(' ').first}',
                              style: StudyTypography.displayMdMobile(),
                            ),
                          ],
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Material(
                              color: StudyColors.surface,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'You have $_dueSoonCount upcoming deadlines.',
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: StudyColors.outlineVariant,
                                    ),
                                    boxShadow: StudyShadows.sm,
                                  ),
                                  child: const Icon(
                                    Icons.notifications_outlined,
                                    size: 20,
                                    color: StudyColors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: -4,
                              right: -4,
                              child: Container(
                                constraints: const BoxConstraints(minWidth: 20),
                                height: 20,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: StudyColors.error,
                                  borderRadius: BorderRadius.circular(
                                    StudyRadius.full,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$_dueSoonCount',
                                  style: StudyTypography.labelSm(
                                    color: StudyColors.onError,
                                    tabular: true,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: StudySpacing.gutterSm),

                    // Summary Pill
                    Wrap(
                      spacing: StudySpacing.gutterSm,
                      runSpacing: StudySpacing.gutterXs,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(StudyRadius.full),
                          onTap: () {
                            setState(() {
                              _activeStatus = 'All';
                              _activePriority = 'All';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: StudyColors.warningContainer,
                              borderRadius: BorderRadius.circular(
                                StudyRadius.full,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.alarm,
                                  size: 16,
                                  color: StudyColors.onWarningContainer,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  dueSoonLabel,
                                  style: StudyTypography.labelMd(
                                    color: StudyColors.onWarningContainer,
                                    tabular: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (widget.initialSubjectFilterId != null)
                          InputChip(
                            label: Text(
                              _subjectFor(widget.initialSubjectFilterId!).code,
                              style: StudyTypography.labelMd(
                                color: StudyColors.onPrimaryContainer,
                              ),
                            ),
                            backgroundColor: StudyColors.primaryContainer,
                            deleteIconColor: StudyColors.onPrimaryContainer,
                            onDeleted: widget.onClearSubjectFilter,
                            shape: const StadiumBorder(),
                            side: BorderSide.none,
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Main Content
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: StudySpacing.gutterMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Status Views
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: _statusOptions.map((status) {
                          final isSelected = _activeStatus == status;
                          return Padding(
                            padding: const EdgeInsets.only(
                              right: StudySpacing.gutterSm,
                            ),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _activeStatus = status),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                curve: Curves.easeOut,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? StudyColors.primary
                                      : StudyColors.surface,
                                  borderRadius: BorderRadius.circular(
                                    StudyRadius.full,
                                  ),
                                  border: isSelected
                                      ? null
                                      : Border.all(
                                          color: StudyColors.outlineVariant,
                                        ),
                                ),
                                child: Text(
                                  status,
                                  style: StudyTypography.labelMd(
                                    color: isSelected
                                        ? StudyColors.onPrimary
                                        : StudyColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: StudySpacing.gutterSm),

                    // Priority Filters
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Text(
                            'Priority:',
                            style: StudyTypography.labelSm(
                              color: StudyColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: StudySpacing.gutterSm),
                          ..._priorityOptions.map((priority) {
                            final isSelected = _activePriority == priority;
                            return Padding(
                              padding: const EdgeInsets.only(
                                right: StudySpacing.gutterSm,
                              ),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _activePriority = priority),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 120),
                                  curve: Curves.easeOut,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? StudyColors.surfaceContainer
                                        : StudyColors.surface,
                                    borderRadius: BorderRadius.circular(
                                      StudyRadius.full,
                                    ),
                                    border: isSelected
                                        ? null
                                        : Border.all(
                                            color: StudyColors.outlineVariant,
                                          ),
                                  ),
                                  child: Text(
                                    priority,
                                    style: StudyTypography.labelSm(
                                      color: isSelected
                                          ? StudyColors.onSurface
                                          : StudyColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: StudySpacing.gutterMd),

                    // Schoolwork List
                    if (filtered.isEmpty)
                      StudyCard(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.task_alt,
                              size: 32,
                              color: StudyColors.onSurfaceVariant,
                            ),
                            const SizedBox(height: StudySpacing.gutterSm),
                            Text(
                              widget.tasks.isEmpty
                                  ? 'No schoolwork yet'
                                  : 'No matching schoolwork',
                              style: StudyTypography.titleSm(),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.tasks.isEmpty
                                  ? 'Add a subject, then create your first assignment.'
                                  : 'Try switching filters or add a new assignment.',
                              style: StudyTypography.bodySm(),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        children: filtered.map((task) {
                          final subject = _subjectFor(task.subjectId);
                          final isCompleted =
                              task.status == SchoolworkStatus.completed;
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: StudySpacing.gutterSm,
                            ),
                            child: Opacity(
                              opacity: isCompleted ? 0.8 : 1.0,
                              child: StudyCard(
                                onTap: () => widget.onEditTask(task),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: subject.badgeBgColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        StudyRadius.regular,
                                                      ),
                                                ),
                                                child: Text(
                                                  subject.fullLabel,
                                                  style: StudyTypography.monoSm(
                                                    color:
                                                        subject.badgeTextColor,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(
                                                height: StudySpacing.gutterXs,
                                              ),
                                              Text(
                                                task.title,
                                                style: StudyTypography.titleMd(
                                                  color: isCompleted
                                                      ? StudyColors
                                                            .onSurfaceVariant
                                                      : StudyColors.onSurface,
                                                  decoration: isCompleted
                                                      ? TextDecoration
                                                            .lineThrough
                                                      : null,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          width: StudySpacing.gutterSm,
                                        ),
                                        GestureDetector(
                                          onTap: () => widget
                                              .onToggleTaskComplete(task.id),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 120,
                                            ),
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isCompleted
                                                  ? StudyColors.success
                                                  : Colors.transparent,
                                              border: isCompleted
                                                  ? null
                                                  : Border.all(
                                                      color:
                                                          StudyColors.outline,
                                                      width: 2,
                                                    ),
                                            ),
                                            child: isCompleted
                                                ? const Icon(
                                                    Icons.check,
                                                    size: 16,
                                                    color:
                                                        StudyColors.onSuccess,
                                                  )
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: StudySpacing.gutterSm + 4,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.schedule,
                                                size: 16,
                                                color:
                                                    task.status ==
                                                        SchoolworkStatus.overdue
                                                    ? StudyColors.error
                                                    : StudyColors
                                                          .onSurfaceVariant,
                                              ),
                                              const SizedBox(width: 4),
                                              Flexible(
                                                child: Text(
                                                  task.dueDisplay,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: StudyTypography.labelMd(
                                                    color:
                                                        task.status ==
                                                            SchoolworkStatus
                                                                .overdue
                                                        ? StudyColors.error
                                                        : StudyColors
                                                              .onSurfaceVariant,
                                                    tabular: true,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          width: StudySpacing.gutterXs,
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _PriorityBadge(
                                              priority: task.priority,
                                            ),
                                            const SizedBox(
                                              width: StudySpacing.gutterXs,
                                            ),
                                            _StatusBadge(status: task.status),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final SchoolworkPriority priority;

  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (priority) {
      SchoolworkPriority.high => (
        StudyColors.errorContainer,
        StudyColors.onErrorContainer,
      ),
      SchoolworkPriority.medium => (
        StudyColors.warningContainer,
        StudyColors.onWarningContainer,
      ),
      SchoolworkPriority.low => (
        StudyColors.surfaceContainerLow,
        StudyColors.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(StudyRadius.full),
      ),
      child: Text(priority.label, style: StudyTypography.labelSm(color: fg)),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final SchoolworkStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      SchoolworkStatus.overdue => (
        StudyColors.errorContainer,
        StudyColors.onErrorContainer,
      ),
      SchoolworkStatus.inProgress => (
        StudyColors.infoContainer,
        StudyColors.onInfoContainer,
      ),
      SchoolworkStatus.pending => (
        StudyColors.warningContainer,
        StudyColors.onWarningContainer,
      ),
      SchoolworkStatus.completed => (
        StudyColors.successContainer,
        StudyColors.onSuccessContainer,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(StudyRadius.full),
      ),
      child: Text(status.label, style: StudyTypography.labelSm(color: fg)),
    );
  }
}
