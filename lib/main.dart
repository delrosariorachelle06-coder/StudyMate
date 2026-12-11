import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/register_screen.dart';
import 'theme/app_theme.dart';
import 'services/firebase_services.dart';
import 'widgets/startup_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const StudyMateApp());
}

enum AuthScreenMode { login, register }

class StudyMateApp extends StatefulWidget {
  const StudyMateApp({super.key});

  @override
  State<StudyMateApp> createState() => _StudyMateAppState();
}

class _StudyMateAppState extends State<StudyMateApp> {
  final _authService = FirebaseAuthService();
  AuthScreenMode _authMode = AuthScreenMode.login;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyMate',
      debugShowCheckedModeBanner: false,
      theme: buildStudyMateTheme(),
      home: StreamBuilder<User?>(
        stream: _authService.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _FirebaseErrorScreen(message: snapshot.error.toString());
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const StartupSplash();
          }
          final user = snapshot.data;
          if (user != null) {
            return MainShell(
              uid: user.uid,
              userName: user.displayName?.trim().isNotEmpty == true
                  ? user.displayName!
                  : user.email?.split('@').first ?? 'Student',
              email: user.email ?? '',
              onSignOut: _authService.signOut,
              onResetPassword: _authService.sendPasswordReset,
              onUpdateProfile: _authService.updateProfile,
            );
          }
          return _authMode == AuthScreenMode.login
              ? LoginScreen(
                  onSignIn: _authService.signIn,
                  onGoogleSignIn: _authService.signInWithGoogle,
                  onResetPassword: _authService.sendPasswordReset,
                  onNavigateToRegister: () =>
                      setState(() => _authMode = AuthScreenMode.register),
                )
              : RegisterScreen(
                  onRegister: _authService.register,
                  onGoogleSignIn: _authService.signInWithGoogle,
                  onNavigateToLogin: () =>
                      setState(() => _authMode = AuthScreenMode.login),
                );
        },
      ),
    );
  }
}

class _FirebaseErrorScreen extends StatelessWidget {
  const _FirebaseErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SelectableText('Firebase error: $message'),
        ),
      ),
    );
  }
}
