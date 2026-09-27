import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:app/screens/jobs/job_detail_screen.dart';
import 'package:app/screens/dashboard/notifications_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/services/tour_service.dart';
import 'package:app/l10n/app_localizations.dart';

class ContractorMarketTab extends StatefulWidget {
  const ContractorMarketTab({super.key});

  @override
  State<ContractorMarketTab> createState() => _ContractorMarketTabState();
}

class _ContractorMarketTabState extends State<ContractorMarketTab> {
  Future<List<QueryDocumentSnapshot>>? _jobsFuture;
  Future<QuerySnapshot>? _activeJobsFuture;
  double _maxDistance = 100.0; // Default Any distance

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to properly access Provider during layout initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchJobs();
    });
  }

  void _fetchJobs() {
    if (!mounted) return;
    setState(() {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _activeJobsFuture = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)')
          .collection('jobs')
          .where('assignedContractorId', isEqualTo: authProvider.user?.uid ?? '')
          .where('status', isEqualTo: 'active')
          .get();

      final categoryProvider = Provider.of<CategoryProvider>(
        context,
        listen: false,
      );

      Set<String> parentCategories = {};
      if (authProvider.skills.isNotEmpty) {
        for (var skill in authProvider.skills) {
          for (var entry in categoryProvider.categories.entries) {
            if (entry.value.contains(skill)) {
              parentCategories.add(entry.key);
            }
          }
        }
      }

      if (parentCategories.isEmpty) {
        parentCategories.add('General');
      }

      final queryCategories = parentCategories.take(10).toList();

      final db = FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: '(default)',
      );

      final publicQuery = db
          .collection('jobs')
          .where('status', isEqualTo: 'open')
          .where('category', whereIn: queryCategories);

      final privateQuery = db
          .collection('jobs')
          .where('status', isEqualTo: 'open')
          .where('isPrivate', isEqualTo: true)
          .where('invitedContractorId', isEqualTo: authProvider.user?.uid);

      _jobsFuture = Future.wait([publicQuery.limit(30).get(), privateQuery.limit(30).get()]).then((
        results,
      ) {
        final publicDocs = results[0].docs;
        final privateDocs = results[1].docs;

        final List<QueryDocumentSnapshot> validDocs = [];

        // Add private ones first
        for (var doc in privateDocs) {
          final data = doc.data() as Map<String, dynamic>;
          final appliedList = data['appliedContractorIds'] as List<dynamic>?;

          // Filter out jobs the contractor has already applied to
          if (appliedList != null &&
              appliedList.contains(authProvider.user!.uid)) {
            continue;
          }

          validDocs.add(doc);
        }

        // Add public ones
        for (var doc in publicDocs) {
          final data = doc.data() as Map<String, dynamic>;

          // Never show private jobs in the public market
          if (data['isPrivate'] == true) {
            continue;
          }

          // Filter by preferred gender
          final preferredGender = data['preferredGender'] as String?;
          final helperGender = authProvider.gender;
          if (preferredGender != null && preferredGender != 'Either') {
            // Only apply this rule if we actually know the helper's gender
            if (helperGender != null && helperGender != preferredGender) {
              continue;
            }
          }

          // Filter by preferred languages
          final preferredLanguages = (data['preferredLanguages'] as List<dynamic>?)?.cast<String>();
          final helperLanguages = authProvider.languages;
          if (preferredLanguages != null && preferredLanguages.isNotEmpty) {
            // If the host requested specific languages, the helper must speak AT LEAST ONE of them
            final hasMatch = preferredLanguages.any((lang) => helperLanguages.contains(lang));
            if (!hasMatch) {
              continue;
            }
          }

          // Filter out jobs the contractor has already applied to
          final appliedList = data['appliedContractorIds'] as List<dynamic>?;
          if (appliedList != null &&
              appliedList.contains(authProvider.user!.uid)) {
            continue;
          }

          // Avoid duplicates
          if (!validDocs.any((d) => d.id == doc.id)) {
            validDocs.add(doc);
          }
        }

        // Distance Filtering
        final List<QueryDocumentSnapshot> distanceFilteredDocs = [];
        for (var doc in validDocs) {
          final data = doc.data() as Map<String, dynamic>;
          final lat = (data['latitude'] as num?)?.toDouble();
          final lng = (data['longitude'] as num?)?.toDouble();

          if (authProvider.latitude != null && authProvider.longitude != null) {
            if (lat != null && lng != null) {
              final distanceMeters = Geolocator.distanceBetween(
                authProvider.latitude!,
                authProvider.longitude!,
                lat,
                lng,
              );
              final distanceMiles = distanceMeters / 1609.34;
              if (_maxDistance >= 100 || distanceMiles <= _maxDistance) {
                distanceFilteredDocs.add(doc);
              }
            } else {
              if (_maxDistance >= 100) {
                distanceFilteredDocs.add(
                  doc,
                ); // Fallback for old data only if Any distance
              }
            }
          } else {
            distanceFilteredDocs.add(doc); // User has no location, show all
          }
        }

        return distanceFilteredDocs;
      });
    });
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Jobs',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Max Distance: ${_maxDistance >= 100 ? "Any" : "${_maxDistance.toInt()} miles"}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _maxDistance,
                    min: 5,
                    max: 100,
                    divisions: 19,
                    label: _maxDistance >= 100
                        ? 'Any distance'
                        : '${_maxDistance.toInt()} miles',
                    onChanged: (val) {
                      setModalState(() => _maxDistance = val);
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _fetchJobs();
                    },
                    child: const Text('Apply Filters'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String? status) {
    if (status == 'active') return Colors.blue;
    if (status == 'completed') return Colors.green;
    return Colors.orange; // open
  }

  void _handleAvailabilityToggle(bool val, AuthProvider authProvider) {
    if (val && authProvider.status == 'suspended') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your account is suspended. You cannot turn on availability until the issue is resolved.')),
      );
      return;
    }

    if (!val) {
      authProvider.toggleAvailability(false);
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: const Color(0xFFF2F6EC),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Enter Pay Rate?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Set your pay details to attract clients and show your experience level. How would you like to set your rate?',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Set Flat Pay Rate Button
                InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    _showPayInputDialog(authProvider, 'rate');
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).primaryColor, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.payments_outlined, color: Theme.of(context).primaryColor, size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Set Flat Pay Rate',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'e.g., \$15/hour',
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: Colors.grey.shade600),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Set Pay Range Button
                InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    _showPayInputDialog(authProvider, 'range');
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).primaryColor, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.price_change_outlined, color: Theme.of(context).primaryColor, size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Set Pay Range',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'e.g., \$15 - \$25/hour',
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: Colors.grey.shade600),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Decide Later Button
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    authProvider.toggleAvailability(true);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    'No Thanks',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPayInputDialog(AuthProvider authProvider, String type) {
    final rateController = TextEditingController();
    final minController = TextEditingController();
    final maxController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(type == 'rate' ? 'Enter Pay Rate' : 'Enter Pay Range'),
          content: type == 'rate' 
            ? TextField(
                controller: rateController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixText: '\$ ',
                  hintText: 'Set your hourly rate',
                ),
              )
            : Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixText: '\$ ',
                        hintText: 'Min.',
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text('-', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: maxController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixText: '\$ ',
                        hintText: 'Max.',
                      ),
                    ),
                  ),
                ],
              ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (type == 'rate') {
                  final rawVal = rateController.text.trim();
                  if (rawVal.isNotEmpty) {
                    final d = double.tryParse(rawVal);
                    final value = d != null ? (d % 1 == 0 ? d.toInt().toString() : d.toStringAsFixed(2)) : rawVal;
                    authProvider.toggleAvailability(true, payType: 'rate', payRate: '\$$value/hr');
                  } else {
                    authProvider.toggleAvailability(true);
                  }
                } else {
                  final rawMin = minController.text.trim();
                  final rawMax = maxController.text.trim();
                  if (rawMin.isNotEmpty && rawMax.isNotEmpty) {
                    final dMin = double.tryParse(rawMin);
                    final dMax = double.tryParse(rawMax);
                    final minVal = dMin != null ? (dMin % 1 == 0 ? dMin.toInt().toString() : dMin.toStringAsFixed(2)) : rawMin;
                    final maxVal = dMax != null ? (dMax % 1 == 0 ? dMax.toInt().toString() : dMax.toStringAsFixed(2)) : rawMax;
                    authProvider.toggleAvailability(true, payType: 'range', payRange: '\$$minVal - \$$maxVal/hr');
                  } else {
                    authProvider.toggleAvailability(true);
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActiveJobBanner(BuildContext context, String docId, Map<String, dynamic> data) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => JobDetailScreen(jobId: docId)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade800,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Active Project', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    data['title'] ?? 'Untitled Job',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.shade600,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('View', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final db = FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: '(default)',
    );

    return Scaffold(
      backgroundColor:
          Colors.transparent, // Keeps the underlying tab background
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchJobs,
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Showcase(
                  key: TourKeys.helperMarketSection,
                  title: AppLocalizations.of(context)!.helperTour1Title,
                  description: AppLocalizations.of(context)!.helperTour1Body,
                  child: const Text(
                    'Available Jobs',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      children: [

                        Badge(
                          isLabelVisible: _maxDistance < 100,
                          label: const Text('1'),
                          child: TextButton.icon(
                            onPressed: _showFilterSheet,
                            icon: const Icon(Icons.filter_list),
                            label: const Text('Filter'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Available Now'),
                        Showcase(
                          key: TourKeys.helperAvailableToggle,
                          title: AppLocalizations.of(context)!.helperTour3Title,
                          description: AppLocalizations.of(context)!.helperTour3Body,
                          disposeOnTap: true,
                          onTargetClick: () {
                             _handleAvailabilityToggle(!authProvider.isAvailable, authProvider);
                          },
                          child: Switch(
                            value: authProvider.isAvailable,
                            onChanged: (val) {
                              _handleAvailabilityToggle(val, authProvider);
                            },
                            activeColor: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          FutureBuilder<QuerySnapshot>(
            future: _activeJobsFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const SizedBox.shrink();
              return Column(
                children: snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return _buildActiveJobBanner(context, doc.id, data);
                }).toList(),
              );
            },
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _fetchJobs();
              },
              child: FutureBuilder<List<QueryDocumentSnapshot>>(
                future: _jobsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final docs = snapshot.data ?? [];
                  bool isMock = false;
                  if (docs.isEmpty) {
                    final userId = Provider.of<AuthProvider>(context, listen: false).user?.uid;
                    if (userId != null && !TourService.hasSeenHelperMarketTourSync(userId)) {
                      isMock = true;
                    }
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(
                      left: 16.0,
                      right: 16.0,
                      top: 8.0,
                      bottom: 80.0,
                    ), // Padding for FAB
                    itemCount: isMock ? 1 : docs.length,
                    itemBuilder: (context, index) {
                      final data = isMock
                          ? {
                              'title': 'Mock Yard Work Job',
                              'category': 'Yard Work',
                              'city': 'New York',
                              'state': 'NY',
                              'budgetType': 'Quote',
                              'isPrivate': false,
                              'createdAt': Timestamp.now(),
                            }
                          : docs[index].data() as Map<String, dynamic>;
                      final docId = isMock ? 'mock_job_id' : docs[index].id;

                      final lat = (data['latitude'] as num?)?.toDouble();
                      final lng = (data['longitude'] as num?)?.toDouble();
                      String distanceStr = '';
                      if (isMock) {
                        distanceStr = '3.0 miles away';
                      } else if (lat != null &&
                          lng != null &&
                          authProvider.latitude != null &&
                          authProvider.longitude != null) {
                        final distanceMeters = Geolocator.distanceBetween(
                          authProvider.latitude!,
                          authProvider.longitude!,
                          lat,
                          lng,
                        );
                        final distanceMiles = distanceMeters / 1609.34;
                        distanceStr =
                            '${distanceMiles.toStringAsFixed(1)} miles away';
                      }

                      Widget card = InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          if (isMock) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This is a mock job for the tutorial!')));
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  JobDetailScreen(jobId: docId),
                            ),
                          ).then((_) {
                            _fetchJobs();
                          });
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          color: data['isPrivate'] == true
                              ? Colors.amber.shade50
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: data['isPrivate'] == true
                                ? BorderSide(
                                    color: Colors.amber.shade300,
                                    width: 1.5,
                                  )
                                : BorderSide.none,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    if (data['isPrivate'] == true) ...[
                                      Icon(
                                        Icons.star,
                                        color: Colors.amber.shade600,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Expanded(
                                      child: Text(
                                        data['title'] ?? 'Untitled Job',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(
                                          data['status'],
                                        ).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        (data['status'] as String? ?? 'open')
                                            .toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: _getStatusColor(
                                            data['status'],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  data['category'] ?? 'General',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "${data['city'] ?? ''}, ${data['state'] ?? ''} - Budget: ${data['budgetAmount'] != null ? '\$' + (data['budgetAmount'] % 1 == 0 ? data['budgetAmount'].toInt().toString() : data['budgetAmount'].toStringAsFixed(2)) : data['budgetType'] ?? 'Quote'}",
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (distanceStr.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        distanceStr,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                        
                        if (index == 0) {
                          card = Showcase(
                            key: TourKeys.helperJobCard,
                            title: AppLocalizations.of(context)!.helperTour2Title,
                            description: AppLocalizations.of(context)!.helperTour2Body,
                            child: card,
                          );
                        }

                        return card;
                      },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
