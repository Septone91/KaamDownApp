import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/legal_agreements_screen.dart';
import 'package:app/widgets/onboarding_progress_bar.dart';
import 'package:app/l10n/app_localizations.dart';

class AuthScreen extends StatefulWidget {
  final String role; // 'client' or 'contractor'
  final bool isLogin;

  const AuthScreen({super.key, required this.role, this.isLogin = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = false;
  bool _isLoading = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _displayRole(BuildContext context) {
    if (widget.role.isEmpty) return 'Kaam Down';
    return widget.role == 'client' 
      ? AppLocalizations.of(context)?.host ?? 'Host' 
      : AppLocalizations.of(context)?.helper ?? 'Helper';
  }

  @override
  void initState() {
    super.initState();
    _isLogin = widget.isLogin;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showEmailInUseDialog(String rawError) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)?.accountAlreadyExists ?? 'Account Already Exists'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(ctx)?.accountExistsLoginInstead ?? 'An account with this email address is already registered. Would you like to login instead?',
            ),
            if (rawError.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(AppLocalizations.of(ctx)?.errorDetails ?? 'Error Details:', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text(rawError, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(), // Close message
            child: Text(AppLocalizations.of(ctx)?.ok ?? 'OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Close message
              setState(() {
                _isLogin = true; // Switch to login screen
              });
            },
            child: Text(AppLocalizations.of(ctx)?.logInButton ?? 'Login'),
          ),
        ],
      ),
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      if (_isLogin) {
        setState(() => _isLoading = true);
        await authProvider.signInWithEmail(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        setState(() => _isLoading = true);
        final bool isRegistered = await authProvider.isEmailRegistered(_emailController.text);
        setState(() => _isLoading = false);

        if (!mounted) return;

        if (isRegistered) {
          _showEmailInUseDialog('Firestore: Email found in users collection.');
          return;
        }

        // New user registration -> MUST agree to terms first
        final agreed = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (agreementContext) => LegalAgreementsScreen(
              currentStep: 2,
              totalSteps: widget.role == 'contractor' ? 6 : 3,
              onAccepted: () {
                Navigator.pop(agreementContext, true);
              },
            ),
          ),
        );

        if (agreed == true && mounted) {
          setState(() => _isLoading = true);
          try {
            await authProvider.signUpWithEmail(
              _emailController.text,
              _passwordController.text,
              widget.role,
            );
            if (mounted) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          } catch (e) {
            setState(() => _isLoading = false);
            if (e.toString().contains('email-already-in-use')) {
              _showEmailInUseDialog(e.toString());
            } else {
              rethrow; // Pass down to the outer catch block
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_isLogin ? (AppLocalizations.of(context)?.loggingIn ?? 'Logging In...') : (AppLocalizations.of(context)?.registering ?? 'Registering...')),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? (AppLocalizations.of(context)?.welcomeBack ?? 'Welcome Back') : (AppLocalizations.of(context)?.createAccount ?? 'Create Account'))),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_isLogin)
                  OnboardingProgressBar(
                    currentStep: 1,
                    totalSteps: widget.role == 'contractor' ? 6 : 3,
                  ),
                if (!_isLogin) const SizedBox(height: 24),
                Text(
                  _isLogin
                      ? (widget.role.isEmpty 
                          ? (AppLocalizations.of(context)?.logInToYourAccount ?? 'Log in to your account')
                          : (AppLocalizations.of(context)?.logInToYourRole(_displayRole(context)) ?? 'Log in to your ${_displayRole(context)} account'))
                      : (AppLocalizations.of(context)?.signUpAsRole(_displayRole(context)) ?? 'Sign up as a ${_displayRole(context)}'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.email ?? 'Email',
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) =>
                      value!.isEmpty ? (AppLocalizations.of(context)?.pleaseEnterYourEmail ?? 'Please enter your email') : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)?.password ?? 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (value) => value!.length < 6
                      ? (AppLocalizations.of(context)?.passwordLengthError ?? 'Password must be at least 6 characters')
                      : null,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _submit,
                  child: Text(_isLogin ? (AppLocalizations.of(context)?.logInButton ?? 'Log In') : (AppLocalizations.of(context)?.signUpButton ?? 'Sign Up')),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                  ],
                ),
                const SizedBox(height: 24),
                Opacity(
                  opacity: 0.5,
                  child: OutlinedButton.icon(
                    onPressed: null, // Disabled for now
                    icon: const Icon(Icons.g_mobiledata, size: 32),
                    label: Text(AppLocalizations.of(context)?.continueWithGoogle ?? 'Continue with Google'),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    setState(() => _isLoading = true);
                    try {
                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      await authProvider.signInWithFacebook(widget.role);
                      if (mounted) {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      }
                    } catch (e) {
                      setState(() => _isLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
                      );
                    }
                  },
                  icon: const Icon(Icons.facebook, size: 28),
                  label: Text(AppLocalizations.of(context)?.continueWithFacebook ?? 'Continue with Facebook'),
                ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isLogin = !_isLogin;
                    });
                  },
                  child: Text(
                    _isLogin
                        ? (AppLocalizations.of(context)?.dontHaveAccount ?? 'Don\'t have an account? Sign Up')
                        : (AppLocalizations.of(context)?.alreadyHaveAccount ?? 'Already have an account? Log In'),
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
