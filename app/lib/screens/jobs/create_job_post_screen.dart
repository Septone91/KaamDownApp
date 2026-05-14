import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geocoding/geocoding.dart';

class CreateJobPostScreen extends StatefulWidget {
  final String? existingJobId;
  final Map<String, dynamic>? existingJobData;
  final String? privateContractorId;
  final String? privateContractorName;

  const CreateJobPostScreen({
    super.key, 
    this.existingJobId, 
    this.existingJobData,
    this.privateContractorId,
    this.privateContractorName,
  });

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
  final List<String> _selectedSubcategories = [];
  bool _isLoading = false;
  bool _isLoadingSkills = false;
  List<String>? _contractorSkills;

  final List<String> _timingOptions = ['ASAP', 'Within 1 Week', 'Within 1 Month', 'Flexible'];
  final List<String> _budgetOptions = ['Fixed Price', 'Hourly', 'Quote Needed'];

  @override
  void initState() {
    super.initState();
    if (widget.existingJobData != null) {
      final data = widget.existingJobData!;
      _title = data['title'] ?? '';
      _category = data['category'];
      _description = data['description'] ?? '';
      _city = data['city'] ?? '';
      _state = data['state'] ?? '';
      _zip = data['zip'] ?? '';
      _timing = data['timingWindow'] ?? 'Flexible';
      _budgetType = data['budgetType'] ?? 'Fixed Price';
      _budgetAmount = data['budgetAmount'] != null ? data['budgetAmount'].toString() : '';
      if (data['photoUrls'] != null) {
        _photoPaths.addAll(List<String>.from(data['photoUrls']));
      }
      if (data['subcategories'] != null) {
        _selectedSubcategories.addAll(List<String>.from(data['subcategories']));
      }
    }
    if (widget.privateContractorId != null) {
      _fetchContractorSkills();
    }
  }

  Future<void> _fetchContractorSkills() async {
    setState(() => _isLoadingSkills = true);
    try {
      final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'default');
      final doc = await db.collection('users').doc(widget.privateContractorId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final skills = List<String>.from(data['skills'] ?? []);
        setState(() {
          _contractorSkills = skills;
        });
      }
    } catch (e) {
      debugPrint("Error fetching contractor skills: $e");
    } finally {
      if (mounted) setState(() => _isLoadingSkills = false);
    }
  }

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

    if (_selectedSubcategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select at least one subcategory requirement to post.')));
      return;
    }

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    double? lat;
    double? lng;
    try {
      List<Location> locations = await locationFromAddress("$_city, $_state $_zip");
      if (locations.isNotEmpty) {
        lat = locations.first.latitude;
        lng = locations.first.longitude;
      } else {
        throw Exception('Could not find location for the provided address.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid address or could not verify location. Please check City, State, and Zip.')));
      }
      return;
    }

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'default');

      // Check if user is suspended
      final userDoc = await db.collection('users').doc(authProvider.user!.uid).get();
      if (userDoc.exists && userDoc.data()?['status'] == 'suspended') {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your account is suspended. You cannot post jobs.')));
        }
        return;
      }

      if (widget.existingJobId != null) {
        await db.collection('jobs').doc(widget.existingJobId).update({
          'title': _title,
          'category': _category,
          'description': _description,
          'city': _city,
          'state': _state,
          'zip': _zip,
          if (lat != null) 'latitude': lat,
          if (lng != null) 'longitude': lng,
          'timingWindow': _timing,
          'budgetType': _budgetType,
          'budgetAmount': _budgetType == 'Quote Needed' ? null : double.tryParse(_budgetAmount),
          'photoUrls': _photoPaths,
          'subcategories': _selectedSubcategories,
        });
      } else {
        final newJobRef = await db.collection('jobs').add({
          'clientId': authProvider.user!.uid,
          'clientName': authProvider.name ?? 'Valued Client',
          'title': _title,
          'category': _category,
          'description': _description,
          'city': _city,
          'state': _state,
          'zip': _zip,
          if (lat != null) 'latitude': lat,
          if (lng != null) 'longitude': lng,
          'timingWindow': _timing,
          'budgetType': _budgetType,
          'budgetAmount': _budgetType == 'Quote Needed' ? null : double.tryParse(_budgetAmount),
          'photoUrls': _photoPaths,
          'subcategories': _selectedSubcategories,
          'status': 'open',
          'isPrivate': widget.privateContractorId != null,
          if (widget.privateContractorId != null) 'invitedContractorId': widget.privateContractorId,
          if (widget.privateContractorId != null && widget.privateContractorName != null) 'invitedContractorName': widget.privateContractorName,
          if (widget.privateContractorId != null) 'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(days: 7))),
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (widget.privateContractorId != null) {
          await db.collection('users').doc(widget.privateContractorId).collection('notifications').add({
            'title': 'Private Job Invitation',
            'message': '${authProvider.name ?? "A client"} has invited you to a private job.',
            'type': 'private_job_invite',
            'jobId': newJobRef.id,
            'read': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.existingJobId != null ? 'Job updated successfully!' : 'Job posted successfully!')));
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
    final categoryProvider = Provider.of<CategoryProvider>(context);
    List<String> categories = categoryProvider.categories.keys.toList();

    if (widget.privateContractorId != null && _contractorSkills != null) {
      categories = categories.where((cat) {
        final subCats = categoryProvider.categories[cat] ?? [];
        return subCats.any((subCat) => _contractorSkills!.contains(subCat));
      }).toList();
    }

    if (_category != null && !categories.contains(_category)) {
      _category = null; // Prevent mismatched older categories breaking Dropdown
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.existingJobId != null ? 'Edit Job Post' : 'Create Job Post')),
      body: (_isLoading || _isLoadingSkills)
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.privateContractorId != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.lock, color: Theme.of(context).primaryColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Creating a Private Job Listing for ${widget.privateContractorName ?? "this helper"}.',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      initialValue: _title,
                      decoration: const InputDecoration(labelText: 'Job Title'),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      onSaved: (val) => _title = val!.trim(),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Service Category'),
                      value: _category,
                      items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                      onChanged: (val) {
                        setState(() {
                          _category = val;
                          _selectedSubcategories.clear();
                        });
                      },
                    ),
                    if (_category != null && categoryProvider.categories.containsKey(_category)) ...[
                      const SizedBox(height: 16),
                      const Text('Required Subcategories', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      ...categoryProvider.categories[_category]!.where((subCat) {
                        if (widget.privateContractorId != null && _contractorSkills != null) {
                          return _contractorSkills!.contains(subCat);
                        }
                        return true;
                      }).map((String subcategory) {
                        return CheckboxListTile(
                          title: Text(subcategory, style: const TextStyle(fontSize: 14)),
                          value: _selectedSubcategories.contains(subcategory),
                          onChanged: (bool? checked) {
                            setState(() {
                              if (checked == true) {
                                _selectedSubcategories.add(subcategory);
                              } else {
                                _selectedSubcategories.remove(subcategory);
                              }
                            });
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        );
                      }).toList(),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: _description,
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
                            initialValue: _city,
                            decoration: const InputDecoration(labelText: 'City'),
                            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                            onSaved: (val) => _city = val!.trim(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            initialValue: _state,
                            decoration: const InputDecoration(labelText: 'State'),
                            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                            onSaved: (val) => _state = val!.trim(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            initialValue: _zip,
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
                        initialValue: _budgetAmount,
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
                      child: Text(widget.existingJobId != null ? 'Update Job' : 'Post Job', style: const TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
