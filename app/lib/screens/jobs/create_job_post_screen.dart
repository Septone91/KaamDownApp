import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:image_picker/image_picker.dart';

import 'package:app/services/job_draft_service.dart';
import 'package:app/utils/location_utils.dart';
import 'package:app/widgets/onboarding_progress_bar.dart';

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
  final PageController _pageController = PageController();
  final JobDraftService _draftService = JobDraftService();
  int _currentStep = 0;

  // Step 1
  String? _category;
  final List<String> _selectedSubcategories = [];

  // Step 2
  final List<String> _preferredLanguages = [];
  String? _preferredGender = 'Either'; // 'Male', 'Either', 'Female'

  // Step 3
  String _title = '';
  String _description = '';
  String _city = '';
  String _state = '';
  String _zip = '';
  String _timing = 'Flexible';
  String _budgetType = 'Fixed Price';
  String _budgetAmount = '';
  final List<String> _photoPaths = [];

  bool _isLoading = false;
  bool _isLoadingSkills = false;
  List<String>? _contractorSkills;

  final List<String> _timingOptions = ['ASAP', 'Within 1 Week', 'Within 1 Month', 'Flexible'];
  final List<String> _budgetOptions = ['Fixed Price', 'Hourly', 'Quote Needed'];
  final List<String> _languageOptions = ['English', 'Bangla', 'Hindi', 'Urdu', 'Other'];

  // Controllers for Step 3 to ensure text is maintained
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    if (widget.privateContractorId != null) {
      _fetchContractorSkills();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (widget.existingJobData != null) {
      final data = widget.existingJobData!;
      setState(() {
        _title = data['title'] ?? '';
        _category = data['category'];
        _description = data['description'] ?? '';
        _city = data['city'] ?? '';
        _state = data['state'] ?? '';
        _zip = data['zip'] ?? '';
        _timing = data['timingWindow'] ?? 'Flexible';
        _budgetType = data['budgetType'] ?? 'Fixed Price';
        _budgetAmount = data['budgetAmount'] != null ? data['budgetAmount'].toString() : '';
        if (data['photoUrls'] != null) _photoPaths.addAll(List<String>.from(data['photoUrls']));
        if (data['subcategories'] != null) _selectedSubcategories.addAll(List<String>.from(data['subcategories']));
        if (data['preferredLanguages'] != null) _preferredLanguages.addAll(List<String>.from(data['preferredLanguages']));
        _preferredGender = data['preferredGender'] ?? 'Either';

        _updateControllers();
      });
    } else {
      final draft = await _draftService.loadDraft();
      if (draft != null) {
        setState(() {
          _title = draft.title ?? '';
          _category = draft.category;
          _description = draft.description ?? '';
          _city = draft.city ?? '';
          _state = draft.state ?? '';
          _zip = draft.zip ?? '';
          _timing = draft.timingWindow ?? 'Flexible';
          _budgetType = draft.budgetType ?? 'Fixed Price';
          _budgetAmount = draft.budgetAmount ?? '';
          _photoPaths.addAll(draft.photoUrls);
          _selectedSubcategories.addAll(draft.subcategories);
          _preferredLanguages.addAll(draft.preferredLanguages);
          _preferredGender = draft.preferredGender ?? 'Either';

          _updateControllers();
        });
      }
    }
  }

  void _updateControllers() {
    _titleController.text = _title;
    _descController.text = _description;
    _cityController.text = _city;
    _stateController.text = _state;
    _zipController.text = _zip;
  }

  void _saveDraft() {
    // Only save as draft if we have at least started
    if (_title.isEmpty && _category == null) return;
    
    // Don't override existing jobs as local drafts
    if (widget.existingJobId != null) return;

    final draft = DraftJob(
      title: _title,
      category: _category,
      description: _description,
      city: _city,
      state: _state,
      zip: _zip,
      timingWindow: _timing,
      budgetType: _budgetType,
      budgetAmount: _budgetAmount,
      photoUrls: _photoPaths,
      subcategories: _selectedSubcategories,
      preferredLanguages: _preferredLanguages,
      preferredGender: _preferredGender,
    );
    _draftService.saveDraft(draft);
  }

  Future<void> _fetchContractorSkills() async {
    setState(() => _isLoadingSkills = true);
    try {
      final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');
      final doc = await db.collection('users').doc(widget.privateContractorId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          _contractorSkills = List<String>.from(data['skills'] ?? []);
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You can only upload up to 6 pictures.')));
      return;
    }
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        setState(() {
          _photoPaths.add(pickedFile.path);
          _saveDraft();
        });
      }
    } catch (e) {
      debugPrint("Error picking image: \$e");
    }
  }

  Future<void> _submitJob() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    double? lat;
    double? lng;
    try {
      final loc = await LocationUtils.validateAndGeocodeAddress(
        city: _city,
        state: _state,
        zip: _zip,
      );
      lat = loc.latitude;
      lng = loc.longitude;
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
      return;
    }

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');

      final userDoc = await db.collection('users').doc(authProvider.user!.uid).get();
      if (userDoc.exists && userDoc.data()?['status'] == 'suspended') {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your account is suspended. You cannot post jobs.')));
        }
        return;
      }

      final jobData = {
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
        'preferredLanguages': _preferredLanguages,
        'preferredGender': _preferredGender,
      };

      if (widget.existingJobId != null) {
        await db.collection('jobs').doc(widget.existingJobId).update(jobData);
      } else {
        jobData['clientId'] = authProvider.user!.uid;
        jobData['clientName'] = authProvider.name ?? 'Valued Client';
        jobData['status'] = 'open';
        jobData['isPrivate'] = widget.privateContractorId != null;
        jobData['createdAt'] = FieldValue.serverTimestamp();

        if (widget.privateContractorId != null) {
          jobData['invitedContractorId'] = widget.privateContractorId;
          if (widget.privateContractorName != null) jobData['invitedContractorName'] = widget.privateContractorName;
          jobData['expiresAt'] = Timestamp.fromDate(DateTime.now().add(const Duration(days: 7)));
        }

        final newJobRef = await db.collection('jobs').add(jobData);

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

      await _draftService.clearDraft(); // clear draft upon success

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

  void _nextStep() {
    FocusScope.of(context).unfocus();
    _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _prevStep() {
    FocusScope.of(context).unfocus();
    _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(widget.existingJobId != null ? 'Edit Job Post' : 'Create Job Post'),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                // Save draft one last time before popping
                _saveDraft();
                Navigator.pop(context);
              },
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: OnboardingProgressBar(
                  currentStep: _currentStep + 1,
                  totalSteps: 3,
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(), // Disable swipe
                  onPageChanged: (idx) => setState(() => _currentStep = idx),
                  children: [
                    _buildStep1(),
                    _buildStep2(),
                    _buildStep3(),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_isLoading || _isLoadingSkills)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildStep1() {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    List<String> categories = categoryProvider.categories.keys.toList();

    if (widget.privateContractorId != null && _contractorSkills != null) {
      categories = categories.where((cat) {
        final subCats = categoryProvider.categories[cat] ?? [];
        return subCats.any((subCat) => _contractorSkills!.contains(subCat));
      }).toList();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('What do you need help with?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          if (_category == null) ...[
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, 
                crossAxisSpacing: 16, 
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              itemCount: categories.length,
              itemBuilder: (ctx, idx) {
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() { 
                      _category = categories[idx]; 
                      _selectedSubcategories.clear(); 
                      _saveDraft(); 
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1), 
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          categories[idx], 
                          textAlign: TextAlign.center, 
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).primaryColor),
                        ),
                      ),
                    ),
                  ),
                );
              }
            )
          ] else ...[
            // Selected Category Rectangle
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() { _category = null; _selectedSubcategories.clear(); _saveDraft(); }),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor, 
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_category!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                    const Icon(Icons.arrow_back, color: Colors.white),
                  ]
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Specific skills needed:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            ...categoryProvider.categories[_category]!.where((subCat) {
              if (widget.privateContractorId != null && _contractorSkills != null) {
                return _contractorSkills!.contains(subCat);
              }
              return true;
            }).map((sub) => CheckboxListTile(
              title: Text(sub),
              value: _selectedSubcategories.contains(sub),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              onChanged: (val) {
                setState(() {
                  if (val == true) _selectedSubcategories.add(sub);
                  else _selectedSubcategories.remove(sub);
                  _saveDraft();
                });
              }
            )),
          ],
          const SizedBox(height: 48),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            onPressed: (_category != null && _selectedSubcategories.isNotEmpty) ? _nextStep : null,
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Helper Preferences', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          const Text('Language Preference', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._languageOptions.map((l) => CheckboxListTile(
            title: Text(l),
            value: _preferredLanguages.contains(l),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) {
              setState(() {
                if (val == true) _preferredLanguages.add(l);
                else _preferredLanguages.remove(l);
                _saveDraft();
              });
            }
          )),
          const SizedBox(height: 32),
          const Text('Gender Preference', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildGenderBox('Male', Icons.male, Colors.lightBlue.shade100, Colors.blue),
              _buildGenderBox('Either', Icons.people_alt, Colors.grey.shade200, Colors.grey.shade700),
              _buildGenderBox('Female', Icons.female, Colors.pink.shade100, Colors.pink),
            ],
          ),
          const SizedBox(height: 48),
          Row(
            children: [
              TextButton(
                onPressed: _prevStep,
                child: const Text('Back', style: TextStyle(fontSize: 16)),
              ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(minimumSize: const Size(120, 50)),
                onPressed: _nextStep,
                child: const Text('Continue'),
              ),
            ]
          )
        ],
      ),
    );
  }

  Widget _buildGenderBox(String gender, IconData icon, Color bgColor, Color iconColor) {
    bool isSelected = _preferredGender == gender;
    return GestureDetector(
      onTap: () {
        setState(() {
          _preferredGender = gender;
          _saveDraft();
        });
      },
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? iconColor : Colors.transparent, width: 3),
          boxShadow: isSelected ? [BoxShadow(color: iconColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 36),
            const SizedBox(height: 4),
            Text(gender, style: TextStyle(color: iconColor, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Job Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Job Title'),
              validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
              onChanged: (val) { _title = val; _saveDraft(); },
              onSaved: (val) => _title = val!.trim(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Job Description'),
              maxLines: 4,
              validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
              onChanged: (val) { _description = val; _saveDraft(); },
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
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                    onChanged: (val) { _city = val; _saveDraft(); },
                    onSaved: (val) => _city = val!.trim(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _stateController,
                    decoration: const InputDecoration(labelText: 'State'),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                    onChanged: (val) { _state = val; _saveDraft(); },
                    onSaved: (val) => _state = val!.trim(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _zipController,
                    decoration: const InputDecoration(labelText: 'ZIP'),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Required';
                      if (val.trim().length != 5 || int.tryParse(val.trim()) == null) return 'Must be 5 digits';
                      return null;
                    },
                    onChanged: (val) { _zip = val; _saveDraft(); },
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
              onChanged: (val) { setState(() { _timing = val!; _saveDraft(); }); },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Budget Type'),
              value: _budgetType,
              items: _budgetOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
              onChanged: (val) { setState(() { _budgetType = val!; _saveDraft(); }); },
            ),
            if (_budgetType != 'Quote Needed') ...[
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _budgetAmount,
                decoration: const InputDecoration(labelText: 'Budget Amount (\$)'),
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                onChanged: (val) { _budgetAmount = val; _saveDraft(); },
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
                        onPressed: () => setState(() { _photoPaths.removeAt(index); _saveDraft(); }),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 48),
            Row(
              children: [
                TextButton(
                  onPressed: _prevStep,
                  child: const Text('Back', style: TextStyle(fontSize: 16)),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(140, 50)),
                  onPressed: _submitJob,
                  child: Text(widget.existingJobId != null ? 'Update Job' : 'Post Job', style: const TextStyle(fontSize: 16)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
