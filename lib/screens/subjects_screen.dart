import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';
import '../widgets/study_components.dart';

class SubjectsScreen extends StatelessWidget {
  final List<SubjectItem> subjects;
  final ValueChanged<SubjectItem> onSelectSubject;
  final VoidCallback onAddSubject;
  final ValueChanged<SubjectItem> onDeleteSubject;

  const SubjectsScreen({
    super.key,
    required this.subjects,
    required this.onSelectSubject,
    required this.onAddSubject,
    required this.onDeleteSubject,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 112),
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Subjects',
                            style: StudyTypography.displayMdMobile(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${subjects.length} ${subjects.length == 1 ? 'subject' : 'subjects'}',
                            overflow: TextOverflow.ellipsis,
                            style: StudyTypography.bodySm(
                              color: StudyColors.onSurfaceVariant,
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: StudySpacing.gutterSm),
                    Material(
                      color: StudyColors.primary,
                      borderRadius: BorderRadius.circular(StudyRadius.md),
                      child: InkWell(
                        onTap: onAddSubject,
                        borderRadius: BorderRadius.circular(StudyRadius.md),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(StudyRadius.md),
                            boxShadow: StudyShadows.sm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.add,
                                size: 18,
                                color: StudyColors.onPrimary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Add Subject',
                                style: StudyTypography.labelLg(
                                  color: StudyColors.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Subjects List
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  StudySpacing.gutterMd,
                  StudySpacing.gutterSm,
                  StudySpacing.gutterMd,
                  0,
                ),
                child: Column(
                  children: subjects.isEmpty
                      ? [
                          StudyCard(
                            child: Column(
                              children: [
                                Text(
                                  'No subjects yet',
                                  style: StudyTypography.titleSm(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Add a subject to start organizing your schoolwork.',
                                  textAlign: TextAlign.center,
                                  style: StudyTypography.bodySm(
                                    color: StudyColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ]
                      : subjects.map((subject) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: StudySpacing.gutterSm,
                            ),
                            child: StudyCard(
                              onTap: () => onSelectSubject(subject),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: subject.badgeBgColor,
                                          borderRadius: BorderRadius.circular(
                                            StudyRadius.regular,
                                          ),
                                        ),
                                        child: Text(
                                          subject.code,
                                          style: StudyTypography.monoSm(
                                            color: subject.badgeTextColor,
                                          ),
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            subject.statusText,
                                            style: StudyTypography.labelMd(
                                              color: subject.statusColor,
                                              tabular: true,
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Delete ${subject.name}',
                                            onPressed: () =>
                                                onDeleteSubject(subject),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 20,
                                            ),
                                            color: StudyColors.error,
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: StudySpacing.gutterSm),
                                  Text(
                                    subject.name,
                                    style: StudyTypography.titleMd(),
                                  ),
                                  Text(
                                    subject.instructor,
                                    style: StudyTypography.bodySm(
                                      color: StudyColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
