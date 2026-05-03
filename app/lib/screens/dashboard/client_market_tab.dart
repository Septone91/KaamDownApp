import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:app/screens/dashboard/helper_detail_screen.dart';
import 'package:app/screens/dashboard/notifications_screen.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:geolocator/geolocator.dart';

class ClientMarketTab extends StatefulWidget {
  const ClientMarketTab({super.key});

  @override
  State<ClientMarketTab> createState() => _ClientMarketTabState();
}

class _ClientMarketTabState extends State<ClientMarketTab> {
  Future<QuerySnapshot>? _helpersFuture;
  final List<String> _selectedFilters = [];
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
    setState(() {
      Query query = FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: 'default',
      ).collection(
        'available_contractors',
      );

      final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
      
      List<String> queryFilters = List.from(_selectedFilters);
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
        if (queryFilters.isEmpty && _selectedFilters.isEmpty) {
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

      _helpersFuture = query.get();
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
                          'Filter by Skills',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() => _selectedFilters.clear());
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
                        children: categoryProvider.categories.entries.map((
                          entry,
                        ) {
                          return ExpansionTile(
                            title: Text(
                              entry.key,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            initiallyExpanded: true,
                            children: entry.value.map((skill) {
                              return CheckboxListTile(
                                title: Text(skill),
                                value: _selectedFilters.contains(skill),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (val) {
                                  setModalState(() {
                                    if (val == true) {
                                      _selectedFilters.add(skill);
                                    } else {
                                      _selectedFilters.remove(skill);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          );
                        }).toList(),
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

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'default');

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
              const Text(
                'Available Helpers',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    children: [
                      StreamBuilder<QuerySnapshot>(
                        stream: db
                            .collection('users')
                            .doc(authProvider.user?.uid)
                            .collection('notifications')
                            .where('read', isEqualTo: false)
                            .snapshots(),
                        builder: (context, snapshot) {
                          int unreadCount = snapshot.hasData ? snapshot.data!.docs.length : 0;
                          return Badge(
                            isLabelVisible: unreadCount > 0,
                            label: Text('$unreadCount'),
                            child: IconButton(
                              icon: const Icon(Icons.notifications_outlined),
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                              },
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      Badge(
                        isLabelVisible: _selectedFilters.isNotEmpty || _maxDistance < 100,
                        label: Text('${_selectedFilters.length + (_maxDistance < 100 ? 1 : 0)}'),
                        child: TextButton.icon(
                          onPressed: _showFilterSheet,
                          icon: const Icon(Icons.filter_list),
                          label: const Text('Filter'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
                
                // Filter by distance
                List<DocumentSnapshot> filteredDocs = [];
                for (var doc in allDocs) {
                  final data = doc.data() as Map<String, dynamic>;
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

                if (filteredDocs.isEmpty) {
                  return ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.3,
                      ),
                      Center(
                        child: Text(
                          'No Helpers available within $_maxDistance miles.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final data = filteredDocs[index].data() as Map<String, dynamic>;
                    final name = data['name'] ?? 'Unknown Helper';
                    final city = data['city'] ?? '';
                    final state = data['state'] ?? '';
                    final location = '$city, $state'.trim();
                    final bio = data['bio'] ?? '';
                    final skills = List<String>.from(data['skills'] ?? []);
                    
                    final averageRating = (data['averageRating'] as num?)?.toDouble() ?? 0.0;
                    final reviewCount = (data['reviewCount'] as num?)?.toInt() ?? 0;

                    final lat = (data['latitude'] as num?)?.toDouble();
                    final lng = (data['longitude'] as num?)?.toDouble();
                    String distanceStr = '';
                    if (lat != null && lng != null && authProvider.latitude != null && authProvider.longitude != null) {
                      final distanceMeters = Geolocator.distanceBetween(
                        authProvider.latitude!,
                        authProvider.longitude!,
                        lat,
                        lng,
                      );
                      final distanceMiles = distanceMeters / 1609.34;
                      distanceStr = '${distanceMiles.toStringAsFixed(1)} miles away';
                    }

                    return Card(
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
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => HelperDetailScreen(
                                          helperId: filteredDocs[index].id,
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

                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: skills
                                  .map((s) => _buildMiniTag(context, s))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    );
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
