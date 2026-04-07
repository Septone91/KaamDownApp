import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';

class ContractorProfileTab extends StatefulWidget {
  const ContractorProfileTab({super.key});

  @override
  State<ContractorProfileTab> createState() => _ContractorProfileTabState();
}

class _ContractorProfileTabState extends State<ContractorProfileTab> {
  bool _isEditingSkills = false;

  String _getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return '??';
    List<String> names = name.trim().split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[names.length - 1][0]}'.toUpperCase();
    }
    return names[0][0].toUpperCase();
  }

  void _addSkill(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
    
    final existingSkills = authProvider.skills;
    final allCategories = categoryProvider.categories.keys.toList();
    final availableCategories = allCategories.where((c) => !existingSkills.contains(c)).toList();

    if (availableCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You have added all available skills.')));
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Add Skill', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: availableCategories.length,
                  itemBuilder: (ctx, i) {
                    return ListTile(
                      title: Text(availableCategories[i]),
                      onTap: () {
                        final newSkills = List<String>.from(existingSkills)..add(availableCategories[i]);
                        authProvider.updateHelperProfileDetails(
                          bio: authProvider.bio ?? '',
                          skills: newSkills,
                          portfolioUrls: authProvider.portfolioUrls,
                        );
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSkillChip(BuildContext context, String label, AuthProvider authProvider) {
    if (_isEditingSkills) {
      return InputChip(
        label: Text(label),
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
        labelStyle: TextStyle(
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
        ),
        side: BorderSide.none,
        deleteIcon: const Icon(Icons.cancel, size: 18),
        onDeleted: () {
          final newSkills = List<String>.from(authProvider.skills)..remove(label);
          authProvider.updateHelperProfileDetails(
            bio: authProvider.bio ?? '',
            skills: newSkills,
            portfolioUrls: authProvider.portfolioUrls,
          );
        },
      );
    }
    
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

    final bio = authProvider.bio ?? 'Bio not provided.';
    final skills = authProvider.skills;
    final portfolioUrls = authProvider.portfolioUrls;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey.shade200,
                    child: Text(
                      userInitials,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                userName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                userLocation,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                userEmail,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('Bio', Icons.info_outline, actionText: 'Edit', onAction: () {}),
            const SizedBox(height: 8),
            Text(bio, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 32),
            _buildSectionHeader(
              'Skills', 
              Icons.build_circle_outlined,
              actionText: _isEditingSkills ? 'Done' : 'Edit',
              onAction: () {
                setState(() {
                  _isEditingSkills = !_isEditingSkills;
                });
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
                ActionChip(
                  label: const Text('+ Add Skill'),
                  onPressed: () => _addSkill(context),
                  backgroundColor: Colors.grey.shade200,
                ),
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
          ],
        ),
      ),
    );
  }
}
