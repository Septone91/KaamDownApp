import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/widgets/onboarding_progress_bar.dart';

class RegistrationDetailsScreen extends StatefulWidget {
  final String? email;
  final String? password;
  final String? role;

  const RegistrationDetailsScreen({
    super.key,
    this.email,
    this.password,
    this.role,
  });

  @override
  State<RegistrationDetailsScreen> createState() =>
      _RegistrationDetailsScreenState();
}

class _RegistrationDetailsScreenState extends State<RegistrationDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();
  final _fbUrlController = TextEditingController();

  String? _selectedState;
  bool _isLoading = false;
  final _facebookController = TextEditingController();

  final List<String> _usStates = [
    'AL', 'AK', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'FL', 'GA',
    'HI', 'ID', 'IL', 'IN', 'IA', 'KS', 'KY', 'LA', 'ME', 'MD',
    'MA', 'MI', 'MN', 'MS', 'MO', 'MT', 'NE', 'NV', 'NH', 'NJ',
    'NM', 'NY', 'NC', 'ND', 'OH', 'OK', 'OR', 'PA', 'RI', 'SC',
    'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'WA', 'WV', 'WI', 'WY',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    _facebookController.dispose();
    super.dispose();
  }

  Future<void> _submit(bool isContractor) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      if (widget.email != null && widget.password != null && widget.role != null) {
        await authProvider.signUpAndCompleteProfile(
          email: widget.email!,
          password: widget.password!,
          role: widget.role!,
          name: _nameController.text.trim(),
          city: _cityController.text.trim(),
          state: _selectedState!,
          zip: _zipController.text.trim(),
          isFacebookVerified: true,
          facebookUrl: isContractor ? '' : _facebookController.text.trim(),
        );
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        await authProvider.updateProfileDetails(
          name: _nameController.text.trim(),
          city: _cityController.text.trim(),
          state: _selectedState!,
          zip: _zipController.text.trim(),
          isFacebookVerified: true,
          facebookUrl: isContractor ? '' : _facebookController.text.trim(),
        );
      }
      // Navigation is automatically handled by AuthWrapper in main.dart
      // when `profileCompleted` flips to true!
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isContractor = authProvider.activeMode == 'contractor';

    return Scaffold(
      appBar: AppBar(
        title: Text(isContractor ? 'User Profile' : 'Complete Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            if (widget.email != null) {
              Navigator.pop(context);
            } else {
              await Provider.of<AuthProvider>(context, listen: false).signOut();
              if (context.mounted) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OnboardingProgressBar(
                currentStep: 3,
                totalSteps: isContractor ? 6 : 3,
              ),
              const SizedBox(height: 24),
              const Text(
                'Almost done! We just need a few more details to set up your account.',
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 32),

              // Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                ],
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // City
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(labelText: 'City'),
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                ],
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // State and Zip Code Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'State'),
                      value: _selectedState,
                      items: _usStates.map((String state) {
                        return DropdownMenuItem(
                          value: state,
                          child: Text(state),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedState = val),
                      validator: (val) => val == null ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _zipController,
                      decoration: const InputDecoration(labelText: 'Zip Code'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (val.length != 5) return 'Invalid Zip';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Facebook Profile URL (Only for Host)
              if (!isContractor) ...[
                TextFormField(
                  controller: _facebookController,
                  decoration: const InputDecoration(
                    labelText: 'Facebook Profile URL',
                    hintText: 'https://facebook.com/...',
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Facebook Profile URL is required';
                    if (!val.toLowerCase().contains('facebook.com/')) return 'Please enter a valid Facebook URL';
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => _submit(isContractor),
                child: Text(isContractor ? 'Continue' : 'Complete Profile'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () async {
                  if (widget.email != null) {
                    Navigator.pop(context);
                  } else {
                    await Provider.of<AuthProvider>(context, listen: false).signOut();
                    if (context.mounted) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    }
                  }
                },
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
