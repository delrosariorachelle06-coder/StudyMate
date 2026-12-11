import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firebase_services.dart';
import '../theme/app_theme.dart';
import '../widgets/study_components.dart';

class RegisterScreen extends StatefulWidget {
  final Future<void> Function({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  })
  onRegister;
  final Future<void> Function() onGoogleSignIn;
  final VoidCallback onNavigateToLogin;

  const RegisterScreen({
    super.key,
    required this.onRegister,
    required this.onGoogleSignIn,
    required this.onNavigateToLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isBusy = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _runAuth(Future<void> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      _showError(firebaseAuthErrorMessage(error));
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _register() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (firstName.isEmpty || lastName.isEmpty || email.isEmpty) {
      _showError('Complete your name and email address.');
      return;
    }
    if (password.length < 6) {
      _showError('Choose a password with at least 6 characters.');
      return;
    }
    await _runAuth(
      () => widget.onRegister(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      ),
    );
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
                  // Brand & Header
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
                    'Create your account',
                    textAlign: TextAlign.center,
                    style: StudyTypography.displayMdMobile(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Start organizing your classes and assignment deadlines.',
                    textAlign: TextAlign.center,
                    style: StudyTypography.bodyMd(
                      color: StudyColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: StudySpacing.gutterLg),

                  // Register Card
                  StudyCard(
                    padding: const EdgeInsets.all(StudySpacing.gutterLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: StudyInputField(
                                label: 'First Name',
                                controller: _firstNameController,
                                hintText: 'Enter your first name',
                              ),
                            ),
                            const SizedBox(width: StudySpacing.gutterSm),
                            Expanded(
                              child: StudyInputField(
                                label: 'Last Name',
                                controller: _lastNameController,
                                hintText: 'Enter your last name',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: StudySpacing.gutterMd),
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
                          helperText: 'Use at least 6 characters.',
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
                          label: _isBusy
                              ? 'Creating account...'
                              : 'Create Account',
                          onPressed: _register,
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

                        StudySecondaryButton(
                          label: 'Sign up with Google',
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

                  // Footer Link to Login
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: StudyTypography.bodyMd(
                          color: StudyColors.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onNavigateToLogin,
                        child: Text(
                          'Sign in',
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
