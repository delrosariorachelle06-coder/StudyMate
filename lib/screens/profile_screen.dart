import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firebase_services.dart';
import '../theme/app_theme.dart';
import '../widgets/study_components.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String email;
  final Future<void> Function() onSignOut;
  final Future<void> Function(String email) onResetPassword;
  final Future<void> Function(String displayName) onUpdateProfile;

  const ProfileScreen({
    super.key,
    required this.userName,
    required this.email,
    required this.onSignOut,
    required this.onResetPassword,
    required this.onUpdateProfile,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _pushNotifications = true;
  bool _dailyDigest = true;
  late String _displayName;

  @override
  void initState() {
    super.initState();
    _displayName = widget.userName;
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userName != widget.userName) {
      _displayName = widget.userName;
    }
  }

  Future<void> _editProfile() async {
    var editedName = _displayName;
    final updatedName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: TextFormField(
          onChanged: (value) => editedName = value,
          autofocus: true,
          initialValue: _displayName,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Full name',
            hintText: 'Enter your name',
          ),
          onFieldSubmitted: (_) => Navigator.of(dialogContext).pop(editedName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(editedName),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    final trimmedName = updatedName?.trim();
    if (trimmedName == null || trimmedName.isEmpty) {
      if (updatedName != null && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Name cannot be empty.')));
      }
      return;
    }

    try {
      await widget.onUpdateProfile(trimmedName);
      if (!mounted) return;
      setState(() => _displayName = trimmedName);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated.')));
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(firebaseAuthErrorMessage(error))));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update profile: $error')),
      );
    }
  }

  Future<void> _signOut() async {
    try {
      await widget.onSignOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not sign out: $error')));
    }
  }

  Future<void> _resetPassword() async {
    try {
      await widget.onResetPassword(widget.email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent.')),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(firebaseAuthErrorMessage(error))));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send password reset email: $error')),
      );
    }
  }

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
                child: Text(
                  'Profile',
                  style: StudyTypography.displayMdMobile(),
                ),
              ),

              // Main Content
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  StudySpacing.gutterMd,
                  StudySpacing.gutterSm,
                  StudySpacing.gutterMd,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Student Identity Card
                    StudyCard(
                      onTap: _editProfile,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: StudyColors.primaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _initial(_displayName),
                                  style: StudyTypography.headlineMd(
                                    color: StudyColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: StudySpacing.gutterMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _displayName,
                                  style: StudyTypography.titleMd(),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.email,
                                  style: StudyTypography.bodySm(
                                    color: StudyColors.onSurfaceVariant,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(width: StudySpacing.gutterSm),
                                const Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: StudyColors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: StudySpacing.gutterMd),

                    // Cloud Sync Status
                    StudyCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: StudyColors.successContainer,
                                    borderRadius: BorderRadius.circular(
                                      StudyRadius.md,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.cloud_done_outlined,
                                    size: 20,
                                    color: StudyColors.onSuccessContainer,
                                  ),
                                ),
                                const SizedBox(width: StudySpacing.gutterSm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Cloud Sync Active',
                                        overflow: TextOverflow.ellipsis,
                                        style: StudyTypography.titleSm(),
                                      ),
                                      Text(
                                        'Your study data is stored in Firebase',
                                        overflow: TextOverflow.ellipsis,
                                        style: StudyTypography.bodySm(
                                          color: StudyColors.onSurfaceVariant,
                                          tabular: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: StudySpacing.gutterSm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: StudyColors.successContainer,
                              borderRadius: BorderRadius.circular(
                                StudyRadius.full,
                              ),
                            ),
                            child: Text(
                              'Synced',
                              style: StudyTypography.labelSm(
                                color: StudyColors.onSuccessContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: StudySpacing.gutterMd),

                    // Account & Security
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Account & Security',
                        style: StudyTypography.labelMd(
                          color: StudyColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: StudySpacing.gutterXs),
                    Container(
                      decoration: BoxDecoration(
                        color: StudyColors.surface,
                        borderRadius: BorderRadius.circular(StudyRadius.lg),
                        border: Border.all(color: StudyColors.outlineVariant),
                        boxShadow: StudyShadows.sm,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          InkWell(
                            onTap: _resetPassword,
                            child: Padding(
                              padding: const EdgeInsets.all(
                                StudySpacing.gutterMd,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.lock_outline,
                                          size: 20,
                                          color: StudyColors.onSurfaceVariant,
                                        ),
                                        const SizedBox(
                                          width: StudySpacing.gutterSm,
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Password & Security',
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    StudyTypography.titleSm(),
                                              ),
                                              Text(
                                                'Update password or 2-step verification',
                                                overflow: TextOverflow.ellipsis,
                                                style: StudyTypography.bodySm(
                                                  color: StudyColors
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    size: 20,
                                    color: StudyColors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: StudyColors.outlineVariant,
                          ),
                          InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Your email is linked to this account.',
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(
                                StudySpacing.gutterMd,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.mail_outline,
                                          size: 20,
                                          color: StudyColors.onSurfaceVariant,
                                        ),
                                        const SizedBox(
                                          width: StudySpacing.gutterSm,
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Connected Gmail',
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    StudyTypography.titleSm(),
                                              ),
                                              Text(
                                                widget.email,
                                                overflow: TextOverflow.ellipsis,
                                                style: StudyTypography.bodySm(
                                                  color: StudyColors
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    size: 20,
                                    color: StudyColors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: StudySpacing.gutterMd),

                    // Reminder Preferences
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Reminder Preferences',
                        style: StudyTypography.labelMd(
                          color: StudyColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: StudySpacing.gutterXs),
                    Container(
                      decoration: BoxDecoration(
                        color: StudyColors.surface,
                        borderRadius: BorderRadius.circular(StudyRadius.lg),
                        border: Border.all(color: StudyColors.outlineVariant),
                        boxShadow: StudyShadows.sm,
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(
                              StudySpacing.gutterMd,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Push Notifications',
                                        style: StudyTypography.titleSm(),
                                      ),
                                      Text(
                                        'Alerts for upcoming deadlines',
                                        style: StudyTypography.bodySm(
                                          color: StudyColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: _pushNotifications,
                                  activeTrackColor: StudyColors.primary,
                                  onChanged: (v) =>
                                      setState(() => _pushNotifications = v),
                                ),
                              ],
                            ),
                          ),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: StudyColors.outlineVariant,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(
                              StudySpacing.gutterMd,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Daily Morning Digest',
                                        style: StudyTypography.titleSm(),
                                      ),
                                      Text(
                                        'Summary sent at 8:00 AM',
                                        style: StudyTypography.bodySm(
                                          color: StudyColors.onSurfaceVariant,
                                          tabular: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: _dailyDigest,
                                  activeTrackColor: StudyColors.primary,
                                  onChanged: (v) =>
                                      setState(() => _dailyDigest = v),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: StudySpacing.gutterLg),

                    // Sign Out
                    StudySecondaryButton(
                      label: 'Sign Out',
                      textColor: StudyColors.error,
                      onPressed: _signOut,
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

  String _initial(String name) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return '?';
    return trimmedName
        .split(RegExp(r'\s+'))
        .first
        .substring(0, 1)
        .toUpperCase();
  }
}
