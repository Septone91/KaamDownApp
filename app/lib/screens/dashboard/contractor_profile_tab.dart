import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app/screens/dashboard/user_reviews_screen.dart';
import 'package:app/screens/dashboard/privacy_security_screen.dart';
import 'package:app/screens/dashboard/help_support_screen.dart';
import 'package:app/screens/dashboard/edit_bio_screen.dart';
import 'package:app/screens/dashboard/edit_skills_menu_screen.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/providers/language_provider.dart';
import 'package:app/services/version_service.dart';
import 'package:app/widgets/version_history_modal.dart';

class ContractorProfileTab extends StatefulWidget {
  const ContractorProfileTab({super.key});

  @override
  State<ContractorProfileTab> createState() => _ContractorProfileTabState();
}

class _ContractorProfileTabState extends State<ContractorProfileTab> {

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
                  'This will remove your profile, available contractor listing, and received ratings. '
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

  Widget _buildSkillChip(BuildContext context, String label, AuthProvider authProvider) {
    return Chip(
      label: Text(label),
      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
      labelStyle: TextStyle(
        color: Theme.of(context).primaryColor,
        fontWeight: FontWeight.bold,
      ),
      side: BorderSide.none,
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, {VoidCallback? onAction, String? actionText}) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey.shade700),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        if (actionText != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionText)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userName = authProvider.name ?? 'Helper';
    final userInitials = _getInitials(authProvider.name);
    final userLocation = '${authProvider.city ?? ''}, ${authProvider.state ?? ''} ${authProvider.zip ?? ''}'.trim();
    final userEmail = authProvider.user?.email ?? '';
    final profileImageUrl = authProvider.profileImageUrl;

    final bio = authProvider.bio ?? 'Bio not provided.';
    final skills = authProvider.skills;
    final portfolioUrls = authProvider.portfolioUrls;

    final languageProvider = Provider.of<LanguageProvider>(context);
    final currentLangCode = languageProvider.currentLocale.languageCode;
    String langName = 'English';
    switch (currentLangCode) {
      case 'hi': langName = 'हिन्दी'; break;
      case 'bn': langName = 'বাংলা'; break;
      case 'ur': langName = 'اردو'; break;
      default: langName = 'English'; break;
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Showcase(
              key: TourKeys.helperProfileArea,
              title: AppLocalizations.of(context)!.helperTour8Title,
              description: AppLocalizations.of(context)!.helperTour8Body,
              targetPadding: EdgeInsets.zero,
              child: const SizedBox.shrink(),
            ),
            Center(
                child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: profileImageUrl != null ? FileImage(File(profileImageUrl)) : null,
                    child: profileImageUrl == null
                        ? Text(
                            userInitials,
                            style: TextStyle(
                              fontSize: 36,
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
            const SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: () => _editName(context, authProvider.name ?? ''),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.edit, size: 16, color: Colors.grey.shade400),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: GestureDetector(
                onTap: () => _editLocation(context, authProvider.city ?? '', authProvider.state ?? '', authProvider.zip ?? ''),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      userLocation,
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.edit, size: 14, color: Colors.grey.shade400),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email cannot be changed at this time.')));
                },
                child: Text(
                  userEmail,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: InkWell(
                onTap: () {
                  if (authProvider.user != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserReviewsScreen(
                          userId: authProvider.user!.uid,
                          userName: authProvider.name ?? 'Helper',
                          isForHost: false,
                        ),
                      ),
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        authProvider.contractorReviewCount > 0 
                            ? '${authProvider.contractorRating.toStringAsFixed(1)} (${authProvider.contractorReviewCount} reviews)'
                            : 'No reviews yet',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            _buildSectionHeader('Bio', Icons.info_outline, actionText: 'Edit', onAction: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EditBioScreen()),
              );
            }),
            const SizedBox(height: 8),
            Text(bio, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 32),
            _buildSectionHeader(
              'Skills', 
              Icons.build_circle_outlined,
              actionText: 'Edit',
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditSkillsMenuScreen()),
                );
              }
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (skills.isEmpty)
                  const Text('No skills listed yet.')
                else
                  ...skills.map((s) => _buildSkillChip(context, s, authProvider)).toList(),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('Portfolio', Icons.photo_library_outlined, actionText: 'Edit', onAction: () {}),
            const SizedBox(height: 16),
            if (portfolioUrls.isEmpty)
              const Text('No portfolio images added yet.')
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: portfolioUrls.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (ctx, i) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: FileImage(File(portfolioUrls[i])),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Showcase(
              key: TourKeys.helperSwitchHost,
              title: AppLocalizations.of(context)!.helperTour9Title,
              description: AppLocalizations.of(context)!.helperTour9Body,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Switch to Host Mode?'),
                              content: const Text('Are you sure you want to switch to Host mode to hire?'),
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
                             await authProvider.switchMode('client');
                          }
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Text(
                            'Host (Hire)',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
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
                          'Helper (Earn)',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.language, color: Colors.grey.shade700),
              ),
              title: Text(AppLocalizations.of(context)?.language ?? 'Language', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              subtitle: Text(langName, style: TextStyle(color: Colors.grey.shade600)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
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
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.security, color: Colors.grey.shade700),
              ),
              title: const Text('Privacy & Security', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()));
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.help_outline, color: Colors.grey.shade700),
              ),
              title: const Text('Help & Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()));
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.info_outline, color: Colors.grey.shade700),
              ),
              title: Text('Version v${VersionService.currentVersion} (Build ${VersionService.currentBuild})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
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
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_forever, color: Colors.red),
              ),
              title: const Text('Delete Account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showDeleteAccountDialog(context),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
