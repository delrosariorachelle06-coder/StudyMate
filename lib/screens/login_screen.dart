import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firebase_services.dart';
import '../theme/app_theme.dart';
import '../widgets/study_components.dart';

class LoginScreen extends StatefulWidget {
  final Future<void> Function(String email, String password) onSignIn;
  final Future<void> Function() onGoogleSignIn;
  final Future<void> Function(String email) onResetPassword;
  final VoidCallback onNavigateToRegister;

  const LoginScreen({
    super.key,
    required this.onSignIn,
    required this.onGoogleSignIn,
    required this.onResetPassword,
    required this.onNavigateToRegister,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isBusy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<bool> _runAuth(Future<void> Function() action) async {
    if (_isBusy) return false;
    setState(() => _isBusy = true);
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (error) {
      _showError(firebaseAuthErrorMessage(error));
      return false;
    } catch (error) {
      _showError(error.toString());
      return false;
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showError('Enter your email address and password.');
      return;
    }
    await _runAuth(() => widget.onSignIn(email, password));
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showError('Enter your email address first.');
      return;
    }
    final sent = await _runAuth(() => widget.onResetPassword(email));
    if (mounted && sent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StudyColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: StudySpacing.gutterMd,
              vertical: StudySpacing.gutterXl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Brand & Welcome
                  ClipRRect(
                    borderRadius: BorderRadius.circular(StudyRadius.lg),
                    child: Image.asset(
                      'assets/logo.jpg',
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: StudySpacing.gutterSm),
                  Text(
                    'Welcome back',
                    textAlign: TextAlign.center,
                    style: StudyTypography.displayMdMobile(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sign in to keep track of your subjects and deadlines.',
                    textAlign: TextAlign.center,
                    style: StudyTypography.bodyMd(
                      color: StudyColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: StudySpacing.gutterLg),

                  // Auth Card
                  StudyCard(
                    padding: const EdgeInsets.all(StudySpacing.gutterLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StudyInputField(
                          label: 'Email Address',
                          controller: _emailController,
                          hintText: 'Enter your email address',
                          prefixIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),
                        StudyInputField(
                          label: 'Password',
                          controller: _passwordController,
                          hintText: 'Enter your password',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscurePassword,
                          labelTrailing: GestureDetector(
                            onTap: _isBusy ? null : _resetPassword,
                            child: Text(
                              'Forgot password?',
                              style: StudyTypography.labelMd(
                                color: StudyColors.primary,
                              ),
                            ),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 18,
                              color: StudyColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),
                        StudyPrimaryButton(
                          label: _isBusy ? 'Signing in...' : 'Sign In',
                          onPressed: _signIn,
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),

                        // Divider
                        Row(
                          children: [
                            const Expanded(
                              child: Divider(
                                height: 1,
                                thickness: 1,
                                color: StudyColors.outlineVariant,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: StudySpacing.gutterSm,
                              ),
                              child: Text(
                                'OR',
                                style: StudyTypography.labelSm(
                                  color: StudyColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Divider(
                                height: 1,
                                thickness: 1,
                                color: StudyColors.outlineVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),

                        // Google Alternative
                        StudySecondaryButton(
                          label: 'Continue with Google',
                          icon: Icons.account_circle_outlined,
                          iconColor: StudyColors.primary,
                          onPressed: () {
                            _runAuth(widget.onGoogleSignIn);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: StudySpacing.gutterLg),

                  // Footer Link to Register
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'New to StudyMate? ',
                        style: StudyTypography.bodyMd(
                          color: StudyColors.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onNavigateToRegister,
                        child: Text(
                          'Create an account',
                          style: StudyTypography.labelLg(
                            color: StudyColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
