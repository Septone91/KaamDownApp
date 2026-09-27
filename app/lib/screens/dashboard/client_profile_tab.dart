import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/screens/dashboard/user_reviews_screen.dart';
import 'package:app/screens/dashboard/privacy_security_screen.dart';
import 'package:app/screens/dashboard/help_support_screen.dart';
import 'package:app/screens/helper_skills_screen.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/providers/language_provider.dart';
import 'package:app/services/version_service.dart';
import 'package:app/widgets/version_history_modal.dart';

class ClientProfileTab extends StatefulWidget {
  const ClientProfileTab({super.key});

  @override
  State<ClientProfileTab> createState() => _ClientProfileTabState();
}

class _ClientProfileTabState extends State<ClientProfileTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return '??';
    List<String> names = name.trim().split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[names.length - 1][0]}'.toUpperCase();
    }
    return names[0][0].toUpperCase();
  }

  Future<void> _pickProfileImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        if (!mounted) return;
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.updateProfileImage(pickedFile.path);
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _editName(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                await authProvider.updateName(newName);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editLocation(BuildContext context, String currentCity, String currentState, String currentZip) {
    final cityController = TextEditingController(text: currentCity);
    final stateController = TextEditingController(text: currentState);
    final zipController = TextEditingController(text: currentZip);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Location'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: cityController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: stateController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'State (e.g. CA)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: zipController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'ZIP Code'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final city = cityController.text.trim();
              final state = stateController.text.trim();
              final zip = zipController.text.trim();
              if (city.isNotEmpty && state.isNotEmpty && zip.isNotEmpty) {
                if (zip.length != 5 || int.tryParse(zip) == null) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Zip Code must be a 5-digit number')),
                    );
                  }
                  return;
                }
                try {
                  final authProvider = Provider.of<AuthProvider>(context, listen: false);
                  await authProvider.updateLocation(city, state, zip);
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
                    );
                  }
                }
              } else {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final bool isFbUser = authProvider.isFacebookUser;
    final TextEditingController passwordController = TextEditingController();
    bool isDeleting = false;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Are you sure you want to permanently delete your account? '
                  'This will remove your profile, active jobs, and received ratings. '
                  'This action cannot be undone.',
                ),
                if (!isFbUser) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Enter your password to confirm',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Since you signed in with Facebook, you will be asked to authenticate with Facebook to confirm deletion.',
                    style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: isDeleting ? null : () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: isDeleting
                    ? null
                    : () async {
                        if (!isFbUser && passwordController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter your password')),
                          );
                          return;
                        }
                        setState(() => isDeleting = true);
                        try {
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          await authProvider.deleteAccount(password: isFbUser ? null : passwordController.text);
                          if (context.mounted) {
                            Navigator.pop(ctx);
                          }
                        } catch (e) {
                          setState(() => isDeleting = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}')),
                            );
                          }
                        }
                      },
                child: isDeleting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Delete', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final currentLangCode = languageProvider.currentLocale.languageCode;
    String langName = 'English';
    switch (currentLangCode) {
      case 'hi': langName = 'हिन्दी'; break;
      case 'bn': langName = 'বাংলা'; break;
      case 'ur': langName = 'اردو'; break;
      default: langName = 'English';
    }

    final userName = authProvider.name ?? 'Host';
    final userInitials = _getInitials(authProvider.name);
    final userLocation =
        '${authProvider.city ?? ''}, ${authProvider.state ?? ''} ${authProvider.zip ?? ''}'
            .trim();
    final userEmail = authProvider.user?.email ?? '';
    final profileImageUrl = authProvider.profileImageUrl;

    return SingleChildScrollView(
      controller: _scrollController,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Showcase(
              key: TourKeys.hostProfileArea,
              title: AppLocalizations.of(context)!.hostTour8Title,
              description: AppLocalizations.of(context)!.hostTour8Body,
              targetPadding: EdgeInsets.zero,
              child: const SizedBox.shrink(),
            ),
            Center(
                child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: profileImageUrl != null ? FileImage(File(profileImageUrl)) : null,
                    child: profileImageUrl == null
                        ? Text(
                            userInitials,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          )
                        : null,
                  ),
                  GestureDetector(
                    onTap: _pickProfileImage,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Text(
                        'EDIT',
                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSettingsItem(
              context,
              icon: Icons.person_outline,
              title: 'Name',
              value: userName,
              onTap: () => _editName(context, authProvider.name ?? ''),
            ),
            const SizedBox(height: 16),
            _buildSettingsItem(
              context,
              icon: Icons.location_on_outlined,
              title: 'Location',
              value: userLocation,
              onTap: () => _editLocation(context, authProvider.city ?? '', authProvider.state ?? '', authProvider.zip ?? ''),
            ),
            const SizedBox(height: 16),
            _buildSettingsItem(
              context,
              icon: Icons.email_outlined,
              title: 'Email',
              value: userEmail,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email cannot be changed at this time.')));
              },
            ),
            const SizedBox(height: 16),
            _buildSettingsItem(
              context,
              icon: Icons.language,
              title: AppLocalizations.of(context)?.language ?? 'Language',
              value: langName,
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  builder: (ctx) {
                    return SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            title: const Text('English'),
                            trailing: currentLangCode == 'en' ? const Icon(Icons.check, color: Colors.blue) : null,
                            onTap: () {
                              languageProvider.changeLanguage('en');
                              Navigator.pop(ctx);
                            },
                          ),
                          ListTile(
                            title: const Text('हिन्दी'),
                            trailing: currentLangCode == 'hi' ? const Icon(Icons.check, color: Colors.blue) : null,
                            onTap: () {
                              languageProvider.changeLanguage('hi');
                              Navigator.pop(ctx);
                            },
                          ),
                          ListTile(
                            title: const Text('বাংলা'),
                            trailing: currentLangCode == 'bn' ? const Icon(Icons.check, color: Colors.blue) : null,
                            onTap: () {
                              languageProvider.changeLanguage('bn');
                              Navigator.pop(ctx);
                            },
                          ),
                          ListTile(
                            title: const Text('اردو'),
                            trailing: currentLangCode == 'ur' ? const Icon(Icons.check, color: Colors.blue) : null,
                            onTap: () {
                              languageProvider.changeLanguage('ur');
                              Navigator.pop(ctx);
                            },
                          ),
                        ],
                      ),
                    );
                  }
                );
              },
            ),
            const SizedBox(height: 16),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.star, color: Colors.amber),
              ),
              title: Text(
                'Rating (Host)',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              subtitle: Text(
                authProvider.clientReviewCount > 0
                    ? '${authProvider.clientRating.toStringAsFixed(1)} (${authProvider.clientReviewCount} reviews)'
                    : 'No reviews yet',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                if (authProvider.user != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserReviewsScreen(
                        userId: authProvider.user!.uid,
                        userName: authProvider.name ?? 'User',
                        isForHost: true,
                      ),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Showcase(
              key: TourKeys.hostSwitchHelper,
              title: AppLocalizations.of(context)!.hostTour9Title,
              description: AppLocalizations.of(context)!.hostTour9Body,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Host (Hire)',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                          onTap: () async {
                            if (!authProvider.helperProfileCompleted) {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const HelperSkillsScreen()));
                            } else {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Switch to Helper Mode?'),
                                  content: const Text('Are you sure you want to switch to Helper mode to earn?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white),
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Switch'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await authProvider.switchMode('contractor');
                              }
                            }
                          },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Text(
                            'Helper (Earn)',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildActionItem(
              context,
              icon: Icons.security,
              title: 'Privacy & Security',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildActionItem(
              context,
              icon: Icons.help_outline,
              title: 'Help & Support',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
                );
              },
            ),
            _buildActionItem(
              context,
              icon: Icons.info_outline,
              title: 'Version v${VersionService.currentVersion} (Build ${VersionService.currentBuild})',
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const VersionHistoryModal(),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildActionItem(
              context,
              icon: Icons.delete_forever,
              title: 'Delete Account',
              iconColor: Colors.red,
              textColor: Colors.red,
              onTap: () => _showDeleteAccountDialog(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor),
      ),
      title: Text(
        title,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.black,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildActionItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor ?? Colors.grey.shade700),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor ?? Colors.black),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
