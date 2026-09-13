import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/legal_agreements_screen.dart';
import 'package:app/widgets/onboarding_progress_bar.dart';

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

  String get _displayRole {
    if (widget.role.isEmpty) return 'Kaam Down';
    return widget.role == 'client' ? 'Host' : 'Helper';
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
        title: const Text('Account Already Exists'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'An account with this email address is already registered. Would you like to login instead?',
            ),
            if (rawError.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Error Details:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text(rawError, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(), // Close message
            child: const Text('OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Close message
              setState(() {
                _isLogin = true; // Switch to login screen
              });
            },
            child: const Text('Login'),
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
          title: Text(_isLogin ? 'Logging In...' : 'Registering...'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Welcome Back' : 'Create Account')),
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
                      ? (widget.role.isEmpty ? 'Log in to your account' : 'Log in to your $_displayRole account')
                      : 'Sign up as a $_displayRole',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter your email' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (value) => value!.length < 6
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _submit,
                  child: Text(_isLogin ? 'Log In' : 'Sign Up'),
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
                OutlinedButton.icon(
                  onPressed: () {
                    // Implement Google Sign In
                  },
                  icon: const Icon(Icons.g_mobiledata, size: 32),
                  label: const Text('Continue with Google'),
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
                  label: const Text('Continue with Facebook'),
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
                        ? 'Don\'t have an account? Sign Up'
                        : 'Already have an account? Log In',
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
