import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:study_mate/models/study_models.dart';
import 'package:study_mate/screens/add_edit_schoolwork_screen.dart';
import 'package:study_mate/screens/home_dashboard_screen.dart';
import 'package:study_mate/screens/login_screen.dart';
import 'package:study_mate/screens/profile_screen.dart';
import 'package:study_mate/screens/register_screen.dart';
import 'package:study_mate/screens/subjects_screen.dart';
import 'package:study_mate/theme/app_theme.dart';
import 'package:study_mate/widgets/startup_splash.dart';
import 'package:study_mate/widgets/study_components.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Startup splash shows the branded image and loading bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: StartupSplash()));

    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Loading StudyMate  0%'), findsOneWidget);

    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final progress = tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value;
    expect(progress, greaterThan(0));
    expect(progress, lessThan(1));
    expect(find.textContaining('Loading StudyMate'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .semanticsValue,
      matches(RegExp(r'^\d+%$')),
    );
  });

  testWidgets('Startup splash progress can be tapped and dragged', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: StartupSplash()));
    final barRect = tester.getRect(find.byType(LinearProgressIndicator));
    await tester.tapAt(Offset(barRect.right - 2, barRect.center.dy));
    await tester.pump(const Duration(milliseconds: 200));

    var progress = tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;
    expect(progress, greaterThan(0.9));

    await tester.drag(
      find.byType(LinearProgressIndicator),
      const Offset(-35, 0),
    );
    await tester.pump(const Duration(milliseconds: 200));
    progress = tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;
    expect(progress, lessThan(0.9));
    expect(progress, greaterThan(0.1));
  });

  testWidgets('Authentication screens render and navigate', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onSignIn: (email, password) async {},
          onGoogleSignIn: () async {},
          onResetPassword: (email) async {},
          onNavigateToRegister: () {},
        ),
      ),
    );
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: RegisterScreen(
          onRegister: ({
            required String firstName,
            required String lastName,
            required String email,
            required String password,
          }) async {},
          onGoogleSignIn: () async {},
          onNavigateToLogin: () {},
        ),
      ),
    );
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Enter your first name'), findsOneWidget);
    expect(find.text('Enter your last name'), findsOneWidget);
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('Empty Firebase data shows a clean first-use state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SubjectsScreen(
          subjects: const [],
          onSelectSubject: (_) {},
          onAddSubject: () {},
          onDeleteSubject: (_) {},
        ),
      ),
    );
    expect(find.text('0 subjects'), findsOneWidget);
    expect(find.text('No subjects yet'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeDashboardScreen(
            tasks: const [],
            subjects: const [],
            userName: 'New Student',
            onClearSubjectFilter: () {},
            onToggleTaskComplete: (_) {},
            onEditTask: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('0 tasks due soon'), findsOneWidget);
    expect(find.text('No schoolwork yet'), findsOneWidget);
  });

  testWidgets('Subject delete action reports the selected subject', (
    WidgetTester tester,
  ) async {
    final subject = SubjectItem(
      id: 'physics-101',
      code: 'PHYS 101',
      name: 'Physics',
      instructor: 'Dr. Grant',
      statusText: 'Active',
      statusColor: StudyColors.success,
      badgeBgColor: StudyColors.primaryContainer,
      badgeTextColor: StudyColors.onPrimaryContainer,
    );
    SubjectItem? deletedSubject;

    await tester.pumpWidget(
      MaterialApp(
        home: SubjectsScreen(
          subjects: [subject],
          onSelectSubject: (_) {},
          onAddSubject: () {},
          onDeleteSubject: (value) => deletedSubject = value,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Delete Physics'));
    expect(deletedSubject, same(subject));
  });

  testWidgets('Schoolwork can be deleted from its edit screen', (
    WidgetTester tester,
  ) async {
    final subject = SubjectItem(
      id: 'physics-101',
      code: 'PHYS 101',
      name: 'Physics',
      instructor: 'Dr. Grant',
      statusText: 'Active',
      statusColor: StudyColors.success,
      badgeBgColor: StudyColors.primaryContainer,
      badgeTextColor: StudyColors.onPrimaryContainer,
    );
    final task = SchoolworkItem(
      id: 'lab-report',
      title: 'Lab report',
      subjectId: 'physics-101',
      description: '',
      dueDate: DateTime(2026, 12, 10),
      dueTime: TimeOfDay(hour: 23, minute: 59),
      dueDisplay: 'Dec 10 • 11:59 PM',
      priority: SchoolworkPriority.high,
      status: SchoolworkStatus.pending,
    );
    SchoolworkItem? deletedTask;

    await tester.pumpWidget(
      MaterialApp(
        home: AddEditSchoolworkScreen(
          subjects: [subject],
          initialTask: task,
          onSave: (_) async {},
          onDelete: (value) async => deletedTask = value,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Delete schoolwork'));
    await tester.pumpAndSettle();
    expect(find.text('Delete schoolwork?'), findsOneWidget);

    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(deletedTask, same(task));
  });

  testWidgets('Profile information can be edited and saves the new name', (
    WidgetTester tester,
  ) async {
    String? savedName;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileScreen(
            userName: 'Rachelle Reyes',
            email: 'rachelle@example.com',
            onSignOut: () async {},
            onResetPassword: (_) async {},
            onUpdateProfile: (displayName) async {
              savedName = displayName;
            },
          ),
        ),
      ),
    );

    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(
      find.descendant(of: find.byType(CircleAvatar), matching: find.text('R')),
      findsOneWidget,
    );

    await tester.tap(find.byType(StudyCard).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Rachelle Rivera');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(savedName, 'Rachelle Rivera');
    expect(find.text('Rachelle Rivera'), findsOneWidget);
  });
}
