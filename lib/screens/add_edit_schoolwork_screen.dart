import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';
import '../widgets/study_components.dart';

class AddEditSchoolworkScreen extends StatefulWidget {
  final List<SubjectItem> subjects;
  final SchoolworkItem? initialTask;
  final Future<void> Function(SchoolworkItem) onSave;
  final Future<void> Function(SchoolworkItem) onDelete;

  const AddEditSchoolworkScreen({
    super.key,
    required this.subjects,
    this.initialTask,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<AddEditSchoolworkScreen> createState() =>
      _AddEditSchoolworkScreenState();
}

class _AddEditSchoolworkScreenState extends State<AddEditSchoolworkScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late String _selectedSubjectId;
  late DateTime _dueDate;
  late TimeOfDay _dueTime;
  late SchoolworkPriority _priority;
  late SchoolworkStatus _status;
  late bool _reminderEnabled;
  late String _reminderOffset;

  static const _reminderOffsets = [
    '1 hour before',
    '1 day before',
    '3 days before',
  ];

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _selectedSubjectId = task?.subjectId ?? widget.subjects.first.id;
    final now = DateTime.now();
    _dueDate = task?.dueDate ?? DateTime(now.year, now.month, now.day);
    _dueTime = task?.dueTime ?? const TimeOfDay(hour: 23, minute: 59);
    _priority = task?.priority ?? SchoolworkPriority.high;
    _status = task?.status ?? SchoolworkStatus.inProgress;
    _reminderEnabled = task?.reminderEnabled ?? true;
    _reminderOffset = task?.reminderOffset ?? '1 day before';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDueDisplay(DateTime date, TimeOfDay time) {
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
    return '${months[date.month - 1]} ${date.day} • ${_formatTime(time)}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
    );
    if (picked != null) {
      setState(() => _dueTime = picked);
    }
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a schoolwork title.')),
      );
      return;
    }

    final item = SchoolworkItem(
      id:
          widget.initialTask?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      subjectId: _selectedSubjectId,
      description: _descriptionController.text.trim(),
      dueDate: _dueDate,
      dueTime: _dueTime,
      dueDisplay: _formatDueDisplay(_dueDate, _dueTime),
      priority: _priority,
      status: _status,
      reminderEnabled: _reminderEnabled,
      reminderOffset: _reminderOffset,
    );
    try {
      await widget.onSave(item);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Schoolwork could not be saved: $error')),
        );
      }
    }
  }

  Future<void> _handleDelete() async {
    final task = widget.initialTask;
    if (task == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete schoolwork?'),
        content: Text('“${task.title}” will be permanently deleted.'),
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
      await widget.onDelete(task);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Schoolwork could not be deleted: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTask != null;
    return Scaffold(
      backgroundColor: StudyColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                // Contextual Header
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    StudySpacing.gutterMd,
                    StudySpacing.gutterLg,
                    StudySpacing.gutterMd,
                    StudySpacing.gutterMd,
                  ),
                  decoration: const BoxDecoration(
                    color: StudyColors.surface,
                    border: Border(
                      bottom: BorderSide(color: StudyColors.outlineVariant),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Material(
                        color: StudyColors.surface,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: StudyColors.outlineVariant,
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              size: 20,
                              color: StudyColors.onSurface,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        isEditing ? 'Edit Schoolwork' : 'Add Schoolwork',
                        style: StudyTypography.headlineMd(),
                      ),
                      if (isEditing)
                        IconButton(
                          tooltip: 'Delete schoolwork',
                          onPressed: _handleDelete,
                          icon: const Icon(Icons.delete_outline),
                          color: StudyColors.error,
                        )
                      else
                        const SizedBox(width: 40),
                    ],
                  ),
                ),

                // Form Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      StudySpacing.gutterMd,
                      StudySpacing.gutterLg,
                      StudySpacing.gutterMd,
                      StudySpacing.section,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StudyInputField(
                          label: 'Title',
                          controller: _titleController,
                          hintText: 'Enter schoolwork title',
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),

                        // Subject Selector
                        Text(
                          'Subject',
                          style: StudyTypography.labelMd(
                            color: StudyColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSubjectId,
                          isExpanded: true,
                          style: StudyTypography.bodyMd(
                            color: StudyColors.onSurface,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: StudyColors.surface,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                StudyRadius.md,
                              ),
                              borderSide: const BorderSide(
                                color: StudyColors.outlineVariant,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                StudyRadius.md,
                              ),
                              borderSide: const BorderSide(
                                color: StudyColors.outlineVariant,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                StudyRadius.md,
                              ),
                              borderSide: const BorderSide(
                                color: StudyColors.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                          items: widget.subjects
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(
                                    s.dropdownLabel,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedSubjectId = value);
                            }
                          },
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),

                        // Description
                        StudyInputField(
                          label: 'Description',
                          controller: _descriptionController,
                          hintText: 'Enter a description (optional)',
                          maxLines: 3,
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),

                        // Due Date & Due Time Pickers
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Due Date',
                                    style: StudyTypography.labelMd(
                                      color: StudyColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: _pickDate,
                                    borderRadius: BorderRadius.circular(
                                      StudyRadius.md,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: StudyColors.surface,
                                        borderRadius: BorderRadius.circular(
                                          StudyRadius.md,
                                        ),
                                        border: Border.all(
                                          color: StudyColors.outlineVariant,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today_outlined,
                                            size: 18,
                                            color: StudyColors.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _formatDate(_dueDate),
                                              style: StudyTypography.bodySm(
                                                color: StudyColors.onSurface,
                                                tabular: true,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: StudySpacing.gutterSm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Due Time',
                                    style: StudyTypography.labelMd(
                                      color: StudyColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: _pickTime,
                                    borderRadius: BorderRadius.circular(
                                      StudyRadius.md,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: StudyColors.surface,
                                        borderRadius: BorderRadius.circular(
                                          StudyRadius.md,
                                        ),
                                        border: Border.all(
                                          color: StudyColors.outlineVariant,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.schedule,
                                            size: 18,
                                            color: StudyColors.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _formatTime(_dueTime),
                                              style: StudyTypography.bodySm(
                                                color: StudyColors.onSurface,
                                                tabular: true,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),

                        // Priority Selector
                        Text(
                          'Priority',
                          style: StudyTypography.labelMd(
                            color: StudyColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: SchoolworkPriority.values.map((p) {
                            final isSelected = _priority == p;
                            final (bg, fg, border) = isSelected
                                ? switch (p) {
                                    SchoolworkPriority.high => (
                                      StudyColors.errorContainer,
                                      StudyColors.onErrorContainer,
                                      StudyColors.error,
                                    ),
                                    SchoolworkPriority.medium => (
                                      StudyColors.warningContainer,
                                      StudyColors.onWarningContainer,
                                      StudyColors.warning,
                                    ),
                                    SchoolworkPriority.low => (
                                      StudyColors.primaryContainer,
                                      StudyColors.onPrimaryContainer,
                                      StudyColors.primary,
                                    ),
                                  }
                                : (
                                    StudyColors.surface,
                                    StudyColors.onSurfaceVariant,
                                    StudyColors.outlineVariant,
                                  );

                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: p != SchoolworkPriority.low
                                      ? StudySpacing.gutterSm
                                      : 0,
                                ),
                                child: GestureDetector(
                                  onTap: () => setState(() => _priority = p),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 120),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 9,
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(
                                        StudyRadius.md,
                                      ),
                                      border: Border.all(color: border),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      p.label,
                                      style: StudyTypography.labelMd(color: fg),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),

                        // Status Selector
                        Text(
                          'Status',
                          style: StudyTypography.labelMd(
                            color: StudyColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: StudySpacing.gutterSm,
                          crossAxisSpacing: StudySpacing.gutterSm,
                          childAspectRatio: 4.2,
                          children: SchoolworkStatus.values.map((s) {
                            final isSelected = _status == s;
                            final (bg, fg, border) = isSelected
                                ? switch (s) {
                                    SchoolworkStatus.pending => (
                                      StudyColors.warningContainer,
                                      StudyColors.onWarningContainer,
                                      StudyColors.warning,
                                    ),
                                    SchoolworkStatus.inProgress => (
                                      StudyColors.infoContainer,
                                      StudyColors.onInfoContainer,
                                      StudyColors.info,
                                    ),
                                    SchoolworkStatus.completed => (
                                      StudyColors.successContainer,
                                      StudyColors.onSuccessContainer,
                                      StudyColors.success,
                                    ),
                                    SchoolworkStatus.overdue => (
                                      StudyColors.errorContainer,
                                      StudyColors.onErrorContainer,
                                      StudyColors.error,
                                    ),
                                  }
                                : (
                                    StudyColors.surface,
                                    StudyColors.onSurfaceVariant,
                                    StudyColors.outlineVariant,
                                  );
                            return GestureDetector(
                              onTap: () => setState(() => _status = s),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(
                                    StudyRadius.md,
                                  ),
                                  border: Border.all(color: border),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  s.label,
                                  style: StudyTypography.labelMd(color: fg),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),

                        // Notification Reminder Options
                        StudyCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.notifications_active_outlined,
                                          size: 20,
                                          color: StudyColors.primary,
                                        ),
                                        const SizedBox(
                                          width: StudySpacing.gutterSm,
                                        ),
                                        Flexible(
                                          child: Text(
                                            'Deadline Reminder',
                                            overflow: TextOverflow.ellipsis,
                                            style: StudyTypography.titleSm(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch.adaptive(
                                    value: _reminderEnabled,
                                    activeTrackColor: StudyColors.primary,
                                    onChanged: (val) =>
                                        setState(() => _reminderEnabled = val),
                                  ),
                                ],
                              ),
                              const SizedBox(height: StudySpacing.gutterSm),
                              Wrap(
                                spacing: StudySpacing.gutterXs,
                                runSpacing: StudySpacing.gutterXs,
                                children: _reminderOffsets.map((offset) {
                                  final isSelected = _reminderOffset == offset;
                                  return GestureDetector(
                                    onTap: _reminderEnabled
                                        ? () => setState(
                                            () => _reminderOffset = offset,
                                          )
                                        : null,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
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
                                                color:
                                                    StudyColors.outlineVariant,
                                              ),
                                      ),
                                      child: Text(
                                        offset,
                                        style: StudyTypography.labelSm(
                                          color: isSelected
                                              ? StudyColors.onPrimary
                                              : StudyColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: StudySpacing.gutterLg),

                        // Submit Actions
                        Row(
                          children: [
                            Expanded(
                              child: StudySecondaryButton(
                                label: 'Cancel',
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                            const SizedBox(width: StudySpacing.gutterSm),
                            Expanded(
                              child: StudyPrimaryButton(
                                label: 'Save Schoolwork',
                                onPressed: _handleSave,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
