import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:app/screens/dashboard/helper_detail_screen.dart';
import 'package:app/screens/dashboard/notifications_screen.dart';
import 'package:app/screens/jobs/job_detail_screen.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/services/tour_service.dart';
import 'package:app/l10n/app_localizations.dart';

class ClientMarketTab extends StatefulWidget {
  const ClientMarketTab({super.key});

  @override
  State<ClientMarketTab> createState() => _ClientMarketTabState();
}

class _ClientMarketTabState extends State<ClientMarketTab> {
  Future<QuerySnapshot>? _helpersFuture;
  Future<QuerySnapshot>? _activeJobsFuture;
  final List<String> _selectedSkills = [];
  final List<String> _selectedGenders = [];
  final List<String> _selectedLanguages = [];
  final TextEditingController _searchController = TextEditingController();
  double _maxDistance = 50.0; // Default 50 miles

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _fetchHelpers();
  }

  Future<void> _fetchHelpers() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _activeJobsFuture = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)')
          .collection('jobs')
          .where('clientId', isEqualTo: authProvider.user?.uid ?? '')
          .where('status', isEqualTo: 'active')
          .get();

      Query query = FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: '(default)',
      ).collection(
        'available_contractors',
      );

      final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
      
      List<String> queryFilters = List.from(_selectedSkills);
      String searchText = _searchController.text.trim().toLowerCase();
      
      bool hasSearchButNoMatch = false;

      if (searchText.isNotEmpty) {
        for (var entry in categoryProvider.categories.entries) {
          bool categoryMatches = entry.key.toLowerCase().contains(searchText);
          for (var skill in entry.value) {
            if (categoryMatches || skill.toLowerCase().contains(searchText)) {
              if (!queryFilters.contains(skill)) {
                queryFilters.add(skill);
              }
            }
          }
        }
        
        // If there is search text but it matched nothing in categories/skills
        if (queryFilters.isEmpty && _selectedSkills.isEmpty) {
          hasSearchButNoMatch = true;
        }
      }

      if (hasSearchButNoMatch) {
         queryFilters = ['__NO_MATCH_FOUND__'];
      }

      if (queryFilters.isNotEmpty) {
        final limitedFilters = queryFilters.take(10).toList();
        query = query.where('skills', arrayContainsAny: limitedFilters);
      }

      _helpersFuture = query.limit(30).get();
    });
  }

  void _showFilterSheet() {
    final categoryProvider = Provider.of<CategoryProvider>(
      context,
      listen: false,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return FractionallySizedBox(
              heightFactor: 0.8,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Market Filters',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedSkills.clear();
                              _selectedGenders.clear();
                              _selectedLanguages.clear();
                            });
                          },
                          child: const Text('Clear All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Max Distance: ${_maxDistance >= 100 ? "Any" : "${_maxDistance.toInt()} miles"}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Slider(
                          value: _maxDistance,
                          min: 5,
                          max: 100,
                          divisions: 19,
                          label: _maxDistance >= 100 ? 'Any distance' : '${_maxDistance.toInt()} miles',
                          onChanged: (val) {
                            setModalState(() => _maxDistance = val);
                          },
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.only(top: 8),
                        children: [
                          _ElevatedExpansionCard(
                            title: 'Skills',
                            icon: Icons.handyman,
                            children: categoryProvider.categories.entries.map((entry) {
                              return ExpansionTile(
                                title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                children: entry.value.map((skill) {
                                  return CheckboxListTile(
                                    title: Text(skill),
                                    value: _selectedSkills.contains(skill),
                                    controlAffinity: ListTileControlAffinity.leading,
                                    activeColor: Theme.of(context).primaryColor,
                                    onChanged: (val) {
                                      setModalState(() {
                                        if (val == true) _selectedSkills.add(skill);
                                        else _selectedSkills.remove(skill);
                                      });
                                    },
                                  );
                                }).toList(),
                              );
                            }).toList(),
                          ),
                          _ElevatedExpansionCard(
                            title: 'Gender',
                            icon: Icons.people_alt,
                            children: ['Male', 'Female'].map((gender) {
                              return CheckboxListTile(
                                title: Text(gender),
                                value: _selectedGenders.contains(gender),
                                controlAffinity: ListTileControlAffinity.leading,
                                activeColor: Theme.of(context).primaryColor,
                                onChanged: (val) {
                                  setModalState(() {
                                    if (val == true) _selectedGenders.add(gender);
                                    else _selectedGenders.remove(gender);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          _ElevatedExpansionCard(
                            title: 'Language',
                            icon: Icons.language,
                            children: ['English', 'Bangla', 'Hindi', 'Urdu'].map((lang) {
                              return CheckboxListTile(
                                title: Text(lang),
                                value: _selectedLanguages.contains(lang),
                                controlAffinity: ListTileControlAffinity.leading,
                                activeColor: Theme.of(context).primaryColor,
                                onChanged: (val) {
                                  setModalState(() {
                                    if (val == true) _selectedLanguages.add(lang);
                                    else _selectedLanguages.remove(lang);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _fetchHelpers(); // Fresh query!
                      },
                      child: const Text('Apply Filters'),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMiniTag(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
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
    final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            onSubmitted: (_) => _fetchHelpers(),
            decoration: InputDecoration(
              hintText: 'Search for skills (e.g. plumbing, yard work)',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _fetchHelpers();
                },
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Showcase(
                key: TourKeys.hostMarketSection,
                title: AppLocalizations.of(context)!.hostTour1Title,
                description: AppLocalizations.of(context)!.hostTour1Body,
                child: const Text(
                  'Available Helpers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    children: [

                      Showcase(
                        key: TourKeys.hostFilter,
                        title: AppLocalizations.of(context)!.hostTour2Title,
                        description: AppLocalizations.of(context)!.hostTour2Body,
                        child: Badge(
                          isLabelVisible: _selectedSkills.isNotEmpty || _selectedGenders.isNotEmpty || _selectedLanguages.isNotEmpty || _maxDistance < 100,
                          label: Text('${_selectedSkills.length + _selectedGenders.length + _selectedLanguages.length + (_maxDistance < 100 ? 1 : 0)}'),
                          child: TextButton.icon(
                            onPressed: _showFilterSheet,
                            icon: const Icon(Icons.filter_list),
                            label: const Text('Filter'),
                          ),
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
            onRefresh: _fetchHelpers,
            child: FutureBuilder<QuerySnapshot>(
              future: _helpersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ListView(
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(child: Text('Error loading helpers.')),
                      ),
                    ],
                  );
                }

                final allDocs = snapshot.data?.docs ?? [];
                
                // Filter by distance and local filters
                List<DocumentSnapshot> filteredDocs = [];
                for (var doc in allDocs) {
                  final data = doc.data() as Map<String, dynamic>;
                  
                  if (_selectedGenders.isNotEmpty) {
                    final gender = data['gender'] as String?;
                    if (gender == null || !_selectedGenders.contains(gender)) {
                      continue;
                    }
                  }

                  if (_selectedLanguages.isNotEmpty) {
                    final langs = List<String>.from(data['languages'] ?? []);
                    bool hasLang = _selectedLanguages.any((l) => langs.contains(l));
                    if (!hasLang) {
                      continue;
                    }
                  }

                  final lat = (data['latitude'] as num?)?.toDouble();
                  final lng = (data['longitude'] as num?)?.toDouble();
                  
                  if (lat != null && lng != null && authProvider.latitude != null && authProvider.longitude != null) {
                    final distanceMeters = Geolocator.distanceBetween(
                      authProvider.latitude!,
                      authProvider.longitude!,
                      lat,
                      lng,
                    );
                    final distanceMiles = distanceMeters / 1609.34;
                    if (distanceMiles <= _maxDistance || _maxDistance >= 100) {
                      filteredDocs.add(doc);
                    }
                  } else {
                    // If no coordinates, only include if max distance is selected (Any distance)
                    // Also include if the current user has no coordinates (fallback)
                    if (_maxDistance >= 100 || (authProvider.latitude == null || authProvider.longitude == null)) {
                      filteredDocs.add(doc);
                    }
                  }
                }

                bool isMock = false;
                if (filteredDocs.isEmpty) {
                  final userId = Provider.of<AuthProvider>(context, listen: false).user?.uid;
                  if (userId != null && !TourService.hasSeenHostMarketTourSync(userId)) {
                    isMock = true;
                  }
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: isMock ? 1 : filteredDocs.length,
                  itemBuilder: (context, index) {
                    final data = isMock 
                        ? {
                            'name': 'Alex (Mock Helper)',
                            'city': 'New York',
                            'state': 'NY',
                            'bio': 'This is a mock helper so you can see how cards look in the Market!',
                            'skills': ['Plumbing', 'Yard Work'],
                            'averageRating': 4.9,
                            'reviewCount': 24,
                            'payType': 'rate',
                            'payRate': '\$25/hr',
                          }
                        : filteredDocs[index].data() as Map<String, dynamic>;
                    
                    final docId = isMock ? 'mock_id' : filteredDocs[index].id;
                    final name = data['name'] ?? 'Unknown Helper';
                    final city = data['city'] ?? '';
                    final state = data['state'] ?? '';
                    final location = '$city, $state'.trim();
                    final bio = data['bio'] ?? '';
                    final skills = List<String>.from(data['skills'] ?? []);
                    
                    final averageRating = (data['averageRating'] as num?)?.toDouble() ?? (data['contractorRating'] as num?)?.toDouble() ?? 0.0;
                    final reviewCount = (data['reviewCount'] as num?)?.toInt() ?? (data['contractorReviewCount'] as num?)?.toInt() ?? 0;

                    final lat = (data['latitude'] as num?)?.toDouble();
                    final lng = (data['longitude'] as num?)?.toDouble();
                    String distanceStr = '';
                    if (isMock) {
                      distanceStr = '2.5 miles away';
                    } else if (lat != null && lng != null && authProvider.latitude != null && authProvider.longitude != null) {
                      final distanceMeters = Geolocator.distanceBetween(
                        authProvider.latitude!,
                        authProvider.longitude!,
                        lat,
                        lng,
                      );
                      final distanceMiles = distanceMeters / 1609.34;
                      distanceStr = '${distanceMiles.toStringAsFixed(1)} miles away';
                    }

                    Widget card = Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.grey.shade200,
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(Icons.star, size: 14, color: Colors.amber),
                                          const SizedBox(width: 4),
                                          Text(
                                            reviewCount > 0 
                                                ? '${averageRating.toStringAsFixed(1)} ($reviewCount)' 
                                                : 'New',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              location,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey.shade600,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (distanceStr.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on, size: 14, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Text(
                                              distanceStr,
                                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                  ElevatedButton(
                                    onPressed: () {
                                      if (isMock) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This is a mock helper for the tutorial!')));
                                        return;
                                      }
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => HelperDetailScreen(
                                            helperId: docId,
                                            helperData: data,
                                          ),
                                        ),
                                      );
                                    },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: const Text('View'),
                                ),
                              ],
                            ),

                            if (data['payType'] != null && (data['payRate'] != null || data['payRange'] != null)) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green.shade200),
                                ),
                                child: Text(
                                  data['payType'] == 'rate' 
                                      ? 'Pay Rate: ${data["payRate"]?.replaceAll(RegExp(r'\.0(?!\d)'), '')}' 
                                      : 'Pay Range: ${data["payRange"]?.replaceAll(RegExp(r'\.0(?!\d)'), '')}',
                                  style: TextStyle(
                                    color: Colors.green.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );

                    if (index == 0) {
                        card = Showcase(
                          key: TourKeys.hostHelperCard,
                          title: AppLocalizations.of(context)!.hostTour3Title,
                          description: AppLocalizations.of(context)!.hostTour3Body,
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
    );
  }
}

class _ElevatedExpansionCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _ElevatedExpansionCard({required this.title, required this.icon, required this.children});

  @override
  State<_ElevatedExpansionCard> createState() => _ElevatedExpansionCardState();
}

class _ElevatedExpansionCardState extends State<_ElevatedExpansionCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            onExpansionChanged: (expanded) => setState(() => _isExpanded = expanded),
            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, color: Theme.of(context).primaryColor, size: 28),
            ),
            title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            trailing: AnimatedRotation(
              turns: _isExpanded ? 0.125 : 0, // 45 degrees rotation for '+' icon
              duration: const Duration(milliseconds: 200),
              child: Icon(Icons.add, size: 32, color: Theme.of(context).primaryColor),
            ),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Column(children: widget.children),
              )
            ],
          ),
        ),
      ),
    );
  }
}
