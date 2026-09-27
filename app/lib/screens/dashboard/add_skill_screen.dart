import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';

class AddSkillScreen extends StatefulWidget {
  const AddSkillScreen({super.key});

  @override
  State<AddSkillScreen> createState() => _AddSkillScreenState();
}

class _AddSkillScreenState extends State<AddSkillScreen> {
  final List<String> _selectedSkills = [];
  final Map<String, ExpansionTileController> _controllers = {};
  bool _isLoading = false;

  ExpansionTileController _getController(String category) {
    _controllers.putIfAbsent(category, () => ExpansionTileController());
    return _controllers[category]!;
  }

  @override
  void initState() {
    super.initState();
    // Pre-populate with existing skills so we can add to them or toggle them
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _selectedSkills.addAll(authProvider.skills);
  }

  void _saveSkills() async {
    if (_selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one skill.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.updateHelperSkills(skills: _selectedSkills);

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Skills updated successfully.')),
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

  IconData _getCategoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('clean')) return Icons.cleaning_services;
    if (lower.contains('handy') || lower.contains('repair')) return Icons.handyman;
    if (lower.contains('move') || lower.contains('pack')) return Icons.local_shipping;
    if (lower.contains('yard') || lower.contains('garden')) return Icons.yard;
    if (lower.contains('tech') || lower.contains('computer')) return Icons.computer;
    if (lower.contains('assemble') || lower.contains('furniture')) return Icons.chair;
    if (lower.contains('paint')) return Icons.format_paint;
    return Icons.category;
  }

  Color _getCategoryColor(String category) {
    final colors = [
      Colors.blue.shade50,
      Colors.green.shade50,
      Colors.orange.shade50,
      Colors.purple.shade50,
      Colors.teal.shade50,
      Colors.pink.shade50,
    ];
    final index = category.hashCode.abs() % colors.length;
    return colors[index];
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text('Add Skills', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: categoryProvider.isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Fetching available categories...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Select all the skills you offer. This is how Hosts will find you!',
                    style: TextStyle(fontSize: 16, height: 1.4, color: Colors.black87),
                  ),
                  const SizedBox(height: 32),
                  ...categoryProvider.categories.entries.map((category) {
                    final color = _getCategoryColor(category.key);
                    final icon = _getCategoryIcon(category.key);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          controller: _getController(category.key),
                          onExpansionChanged: (isExpanded) {
                            if (isExpanded) {
                              for (final otherCat in _controllers.keys) {
                                if (otherCat != category.key && _controllers[otherCat]?.isExpanded == true) {
                                  _controllers[otherCat]?.collapse();
                                }
                              }
                            }
                          },
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: Colors.black87),
                          ),
                          title: Text(
                            category.key,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          children: category.value.map((skill) {
                            return CheckboxListTile(
                              title: Text(skill),
                              value: _selectedSkills.contains(skill),
                              activeColor: Theme.of(context).primaryColor,
                              onChanged: (bool? checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selectedSkills.add(skill);
                                  } else {
                                    _selectedSkills.remove(skill);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 48),
                ],
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: ElevatedButton(
            onPressed: _isLoading || categoryProvider.isLoading ? null : _saveSkills,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Save Skills', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}
