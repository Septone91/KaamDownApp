import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/widgets/onboarding_progress_bar.dart';
import 'package:app/screens/helper_portfolio_screen.dart';

class HelperBioScreen extends StatefulWidget {
  const HelperBioScreen({super.key});

  @override
  State<HelperBioScreen> createState() => _HelperBioScreenState();
}

class _HelperBioScreenState extends State<HelperBioScreen> {
  final _bioController = TextEditingController();
  final _fbUrlController = TextEditingController();
  final _otherLanguageController = TextEditingController();
  bool _isLoading = false;

  String? _selectedGender;
  final List<String> _languageOptions = ['English', 'Bangla', 'Hindi', 'Urdu', 'Other'];
  final List<String> _selectedLanguages = [];

  @override
  void dispose() {
    _bioController.dispose();
    _fbUrlController.dispose();
    _otherLanguageController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_bioController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a short bio.')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final hasFbUrl = authProvider.facebookUrl != null && authProvider.facebookUrl!.isNotEmpty;

    if (!hasFbUrl && (_fbUrlController.text.trim().isEmpty || !_fbUrlController.text.toLowerCase().contains('facebook.com'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a valid Facebook Profile URL.')),
      );
      return;
    }

    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your gender.')),
      );
      return;
    }

    if (_selectedLanguages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one language.')),
      );
      return;
    }

    List<String> finalLanguages = List.from(_selectedLanguages);
    if (finalLanguages.contains('Other')) {
      finalLanguages.remove('Other');
      final otherLang = _otherLanguageController.text.trim();
      if (otherLang.isNotEmpty) {
        finalLanguages.add(otherLang);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please specify the other language.')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      await authProvider.updateHelperBio(
        bio: _bioController.text.trim(),
        facebookUrl: hasFbUrl ? authProvider.facebookUrl! : _fbUrlController.text.trim(),

        gender: _selectedGender!,
        languages: finalLanguages,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HelperPortfolioScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('About You'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const OnboardingProgressBar(currentStep: 5, totalSteps: 6),
            const SizedBox(height: 24),
            const Text(
              'Tell us about yourself so Hosts know who they are hiring!',
              style: TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 32),
            const Text(
              'Bio',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _bioController,
              maxLines: 4,
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'I have 5 years of experience in...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Gender',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Male'),
                    value: 'Male',
                    groupValue: _selectedGender,
                    onChanged: (val) => setState(() => _selectedGender = val),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Female'),
                    value: 'Female',
                    groupValue: _selectedGender,
                    onChanged: (val) => setState(() => _selectedGender = val),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              'Languages Spoken',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._languageOptions.map((lang) {
              return CheckboxListTile(
                title: Text(lang),
                value: _selectedLanguages.contains(lang),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _selectedLanguages.add(lang);
                    } else {
                      _selectedLanguages.remove(lang);
                    }
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              );
            }).toList(),
            if (_selectedLanguages.contains('Other'))
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 32.0),
                child: TextField(
                  controller: _otherLanguageController,
                  decoration: const InputDecoration(
                    hintText: 'Please specify',
                  ),
                ),
              ),
            const SizedBox(height: 32),
            Consumer<AuthProvider>(
              builder: (context, auth, _) {
                final hasFbUrl = auth.facebookUrl != null && auth.facebookUrl!.isNotEmpty;
                if (hasFbUrl) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Social Profile',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'We require a Facebook profile link for verification and trust.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _fbUrlController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        hintText: 'https://facebook.com/yourprofile',
                        prefixIcon: Icon(Icons.facebook),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 48),
            ElevatedButton(onPressed: _submit, child: const Text('Continue')),
          ],
        ),
      ),
    );
  }
}
