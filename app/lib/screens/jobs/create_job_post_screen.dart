import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:image_picker/image_picker.dart';

class CreateJobPostScreen extends StatefulWidget {
  const CreateJobPostScreen({super.key});

  @override
  State<CreateJobPostScreen> createState() => _CreateJobPostScreenState();
}

class _CreateJobPostScreenState extends State<CreateJobPostScreen> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String? _category;
  String _description = '';
  String _city = '';
  String _state = '';
  String _zip = '';
  String _timing = 'Flexible';
  String _budgetType = 'Fixed Price';
  String _budgetAmount = '';

  final List<String> _photoPaths = [];
  bool _isLoading = false;

  final List<String> _timingOptions = ['ASAP', 'Within 1 Week', 'Within 1 Month', 'Flexible'];
  final List<String> _budgetOptions = ['Fixed Price', 'Hourly', 'Quote Needed'];

  Future<void> _pickImage() async {
    if (_photoPaths.length >= 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can only upload up to 6 pictures.')),
      );
      return;
    }
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        setState(() {
          _photoPaths.add(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: \$e");
    }
  }

  Future<void> _submitJob() async {
    if (!_formKey.currentState!.validate()) return;

    if (_category == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a service category.')));
      return;
    }

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'default');
      await db.collection('jobs').add({
        'clientId': authProvider.user!.uid,
        'clientName': authProvider.name ?? 'Valued Client',
        'title': _title,
        'category': _category,
        'description': _description,
        'city': _city,
        'state': _state,
        'zip': _zip,
        'timingWindow': _timing,
        'budgetType': _budgetType,
        'budgetAmount': _budgetType == 'Quote Needed' ? null : double.tryParse(_budgetAmount),
        'photoUrls': _photoPaths, // Local paths mapping for MVP
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job posted successfully!')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = Provider.of<CategoryProvider>(context).categories.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Create Job Post')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Job Title'),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      onSaved: (val) => _title = val!.trim(),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Service Category'),
                      value: _category,
                      items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                      onChanged: (val) => setState(() => _category = val),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Job Description'),
                      maxLines: 4,
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      onSaved: (val) => _description = val!.trim(),
                    ),
                    const SizedBox(height: 24),
                    const Text('Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            decoration: const InputDecoration(labelText: 'City'),
                            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                            onSaved: (val) => _city = val!.trim(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(labelText: 'State'),
                            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                            onSaved: (val) => _state = val!.trim(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(labelText: 'ZIP'),
                            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                            onSaved: (val) => _zip = val!.trim(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Start Timing Window'),
                      value: _timing,
                      items: _timingOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
                      onChanged: (val) => setState(() => _timing = val!),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Budget Type'),
                      value: _budgetType,
                      items: _budgetOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
                      onChanged: (val) => setState(() => _budgetType = val!),
                    ),
                    if (_budgetType != 'Quote Needed') ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Budget Amount (\$)'),
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                        onSaved: (val) => _budgetAmount = val!.trim(),
                      ),
                    ],
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Photos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('${_photoPaths.length}/6', style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _photoPaths.length < 6 ? _photoPaths.length + 1 : 6,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemBuilder: (context, index) {
                        if (index == _photoPaths.length) {
                          return GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.add_a_photo, color: Colors.grey),
                            ),
                          );
                        }
                        return Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(image: FileImage(File(_photoPaths[index])), fit: BoxFit.cover),
                              ),
                            ),
                            Positioned(
                              top: -10,
                              right: -10,
                              child: IconButton(
                                icon: const Icon(Icons.cancel, color: Colors.redAccent),
                                onPressed: () => setState(() => _photoPaths.removeAt(index)),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 48),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      onPressed: _submitJob,
                      child: const Text('Post Job', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
