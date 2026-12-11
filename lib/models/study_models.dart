import 'package:flutter/material.dart';

enum SchoolworkPriority { high, medium, low }

enum SchoolworkStatus { pending, inProgress, completed, overdue }

extension SchoolworkPriorityX on SchoolworkPriority {
  String get label {
    switch (this) {
      case SchoolworkPriority.high:
        return 'High';
      case SchoolworkPriority.medium:
        return 'Medium';
      case SchoolworkPriority.low:
        return 'Low';
    }
  }
}

extension SchoolworkStatusX on SchoolworkStatus {
  String get label {
    switch (this) {
      case SchoolworkStatus.pending:
        return 'Pending';
      case SchoolworkStatus.inProgress:
        return 'In Progress';
      case SchoolworkStatus.completed:
        return 'Completed';
      case SchoolworkStatus.overdue:
        return 'Overdue';
    }
  }
}

class SubjectItem {
  final String id;
  final String code;
  final String name;
  final String instructor;
  final String statusText;
  final Color statusColor;
  final Color badgeBgColor;
  final Color badgeTextColor;

  const SubjectItem({
    required this.id,
    required this.code,
    required this.name,
    required this.instructor,
    required this.statusText,
    required this.statusColor,
    required this.badgeBgColor,
    required this.badgeTextColor,
  });

  String get fullLabel => '$code • $name';
  String get dropdownLabel => '$code — $name';
}

class SchoolworkItem {
  final String id;
  final String title;
  final String subjectId;
  final String description;
  final DateTime dueDate;
  final TimeOfDay dueTime;
  final String dueDisplay;
  final SchoolworkPriority priority;
  final SchoolworkStatus status;
  final bool reminderEnabled;
  final String reminderOffset;

  const SchoolworkItem({
    required this.id,
    required this.title,
    required this.subjectId,
    required this.description,
    required this.dueDate,
    required this.dueTime,
    required this.dueDisplay,
    required this.priority,
    required this.status,
    this.reminderEnabled = true,
    this.reminderOffset = '1 day before',
  });

  SchoolworkItem copyWith({
    String? id,
    String? title,
    String? subjectId,
    String? description,
    DateTime? dueDate,
    TimeOfDay? dueTime,
    String? dueDisplay,
    SchoolworkPriority? priority,
    SchoolworkStatus? status,
    bool? reminderEnabled,
    String? reminderOffset,
  }) {
    return SchoolworkItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subjectId: subjectId ?? this.subjectId,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      dueDisplay: dueDisplay ?? this.dueDisplay,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderOffset: reminderOffset ?? this.reminderOffset,
    );
  }
}
