import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:app/widgets/suspend_reason_dialog.dart';

class UserManagementTab extends StatefulWidget {
  const UserManagementTab({super.key});

  @override
  State<UserManagementTab> createState() => _UserManagementTabState();
}

class _UserManagementTabState extends State<UserManagementTab> {
  String _searchQuery = "";
  String _roleFilter = "All";
  String _statusFilter = "All";
  bool _collusionFilter = false;
  int _currentPage = 0;
  final int _itemsPerPage = 10;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search and Filter Bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by Name or Email',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = "";
                              _currentPage = 0;
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (value) => setState(() {
                  _searchQuery = value.toLowerCase();
                  _currentPage = 0;
                }),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _roleFilter,
                      decoration: const InputDecoration(
                        labelText: 'Role',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'All', child: Text('All Roles')),
                        DropdownMenuItem(value: 'client', child: Text('Host')),
                        DropdownMenuItem(value: 'contractor', child: Text('Helper')),
                      ],
                      onChanged: (value) => setState(() {
                        _roleFilter = value!;
                        _currentPage = 0;
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _statusFilter,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'All', child: Text('All Status')),
                        DropdownMenuItem(value: 'active', child: Text('Active')),
                        DropdownMenuItem(value: 'pending', child: Text('Pending')),
                        DropdownMenuItem(value: 'suspended', child: Text('Suspended')),
                      ],
                      onChanged: (value) => setState(() {
                        _statusFilter = value!;
                        _currentPage = 0;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                title: const Text('Only show users flagged for collusion', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                value: _collusionFilter,
                activeColor: Colors.red,
                checkColor: Colors.white,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  setState(() {
                    _collusionFilter = value ?? false;
                    _currentPage = 0;
                  });
                },
              ),
            ],
          ),
        ),
        
        // Results List
        Expanded(
          child: (_searchQuery.isEmpty && _roleFilter == 'All' && _statusFilter == 'All' && !_collusionFilter)
              ? const Center(child: Text('Enter a search query or select a filter to view users.', style: TextStyle(color: Colors.grey, fontSize: 16)))
              : StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              
              var docs = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final email = (data['email'] ?? '').toString().toLowerCase();
                final name = (data['name'] ?? '').toString().toLowerCase();
                final role = data['role'] ?? '';
                final status = (data['status'] ?? 'active').toString().toLowerCase();

                // Search query match
                bool matchesSearch = email.contains(_searchQuery) || name.contains(_searchQuery);
                
                // Role match
                bool matchesRole = _roleFilter == 'All' || role == _roleFilter;
                
                // Status match
                bool matchesStatus = _statusFilter == 'All' || status == _statusFilter;

                // Collusion match
                bool matchesCollusion = !_collusionFilter || data['flaggedForCollusion'] == true;

                return matchesSearch && matchesRole && matchesStatus && matchesCollusion;
              }).toList();

              if (docs.isEmpty) {
                return const Center(child: Text("No users found matching filters."));
              }

              final totalPages = (docs.length / _itemsPerPage).ceil();
              final pagedDocs = docs.skip(_currentPage * _itemsPerPage).take(_itemsPerPage).toList();

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: pagedDocs.length,
                      padding: const EdgeInsets.only(bottom: 16),
                      itemBuilder: (context, index) {
                        final data = pagedDocs[index].data() as Map<String, dynamic>;
                        final name = data['name'] ?? 'No Name';
                        final email = data['email'] ?? 'No email';
                        final roleRaw = data['role'] ?? 'unknown';
                        final roleDisplay = roleRaw == 'client' ? 'Host' : (roleRaw == 'contractor' ? 'Helper' : 'Unknown');
                        final status = (data['status'] ?? 'active').toString().toLowerCase();
                        final docId = pagedDocs[index].id;

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          elevation: 2,
                          child: InkWell(
                            onTap: () => _showAdminOptions(context, data, docId),
                            child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              name,
                                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          if (data['flaggedForCollusion'] == true) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.red[50],
                                                border: Border.all(color: Colors.red[300]!),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'FLAGGED FOR COLLUSION',
                                                style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: status == 'active' ? Colors.green[100] : (status == 'pending' ? Colors.orange[100] : Colors.red[100]),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        status[0].toUpperCase() + status.substring(1),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: status == 'active' ? Colors.green[800] : (status == 'pending' ? Colors.orange[800] : Colors.red[800]),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(email, style: TextStyle(color: Colors.grey[700])),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Role: $roleDisplay', style: const TextStyle(fontWeight: FontWeight.w500)),
                                    ElevatedButton(
                                      onPressed: () => _showAdminOptions(context, data, docId),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF2D3142),
                                        foregroundColor: Colors.white,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      child: const Text('Manage'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: _currentPage > 0 ? () => setState(() => _currentPage--) : null,
                        ),
                        Text('Page ${_currentPage + 1} of $totalPages'),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: _currentPage < totalPages - 1 ? () => setState(() => _currentPage++) : null,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _showAdminOptions(BuildContext context, Map<String, dynamic> userData, String userId) {
    final status = (userData['status'] ?? 'active').toString().toLowerCase();
    final name = userData['name'] ?? 'User';
    final isSuspended = status == 'suspended';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Manage $name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('View Full Profile'),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile view coming soon')));
                  },
                ),
                if (userData['profileImageUrl'] != null && userData['profileImageUrl'].toString().isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.hide_image, color: Colors.orange),
                    title: const Text('Delete Profile Picture', style: TextStyle(color: Colors.orange)),
                    onTap: () async {
                      Navigator.pop(bottomSheetContext);
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete Profile Picture'),
                          content: const Text('Are you sure you want to delete this user\'s profile picture?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await FirebaseFirestore.instance.collection('users').doc(userId).update({'profileImageUrl': FieldValue.delete()});
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile picture deleted')));
                      }
                    },
                  ),
                if (userData['portfolioUrls'] != null && (userData['portfolioUrls'] as List).isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.delete_sweep, color: Colors.orange),
                    title: const Text('Delete All Portfolio Images', style: TextStyle(color: Colors.orange)),
                    onTap: () async {
                      Navigator.pop(bottomSheetContext);
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete Portfolios'),
                          content: const Text('Are you sure you want to delete ALL portfolio images for this user?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await FirebaseFirestore.instance.collection('users').doc(userId).update({'portfolioUrls': []});
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Portfolios deleted')));
                      }
                    },
                  ),
                if (!isSuspended)
                  ListTile(
                    leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                    title: const Text('Issue Warning / Temporary Lockout', style: TextStyle(color: Colors.orange)),
                    onTap: () async {
                      Navigator.pop(bottomSheetContext);
                      final result = await showDialog<String>(
                        context: context,
                        builder: (ctx) {
                          String warnMsg = '';
                          return AlertDialog(
                            title: const Text('Issue Warning'),
                            content: TextField(
                              decoration: const InputDecoration(labelText: 'Warning Message', hintText: 'Enter reason for warning/lockout'),
                              onChanged: (v) => warnMsg = v,
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, null), child: const Text('Cancel')),
                              TextButton(onPressed: () => Navigator.pop(ctx, warnMsg), child: const Text('Issue Warning', style: TextStyle(color: Colors.orange))),
                            ],
                          );
                        },
                      );
                      if (result != null && result.isNotEmpty) {
                        await FirebaseFirestore.instance.collection('users').doc(userId).update({'isAvailable': false});
                        await FirebaseFirestore.instance.collection('users').doc(userId).collection('notifications').add({
                          'title': 'Account Warning & Temporary Lockout',
                          'message': result,
                          'type': 'warning',
                          'createdAt': FieldValue.serverTimestamp(),
                          'read': false,
                        });
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Warning issued and availability disabled.')));
                      }
                    },
                  ),
                ListTile(
                  leading: Icon(isSuspended ? Icons.restore : Icons.block, color: isSuspended ? Colors.green : Colors.red),
                  title: Text(isSuspended ? 'Restore Account' : 'Suspend Account', style: TextStyle(color: isSuspended ? Colors.green : Colors.red)),
                  onTap: () async {
                    Navigator.pop(bottomSheetContext);
                    if (!isSuspended) {
                      final result = await showDialog<Map<String, String>>(
                        context: context,
                        builder: (ctx) => SuspendReasonDialog(targetName: name),
                      );
                      if (result == null) return; // Cancelled
                      await _updateUserStatus(userId, 'suspended', reason: result['reason'], remediation: result['remediation']);
                    } else {
                      await _updateUserStatus(userId, 'active');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _updateUserStatus(String userId, String newStatus, {String? reason, String? remediation}) async {
    try {
      final isSuspended = newStatus == 'suspended';
      final callable = FirebaseFunctions.instance.httpsCallable('suspendUser');
      await callable.call({
        'userId': userId,
        'isSuspended': isSuspended,
      });
      
      // Update the Firestore document to reflect the change immediately in the admin view
      final updates = <String, dynamic>{
        'status': newStatus,
      };
      if (isSuspended) {
        updates['isAvailable'] = false; // Turn off availability when suspended
        if (reason != null) {
          updates['suspensionReason'] = reason;
          if (remediation != null) {
            updates['suspensionRemediation'] = remediation;
          }
        }
      }
      
      await FirebaseFirestore.instance.collection('users').doc(userId).update(updates);
      
      if (isSuspended) {
        await FirebaseFirestore.instance.collection('users').doc(userId).collection('notifications').add({
          'title': 'Account Suspended',
          'message': 'Your account has been suspended. Tap for details.',
          'type': 'suspension',
          'reason': reason,
          'remediation': remediation,
          'read': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        // Create a report for this manual intervention
        await FirebaseFirestore.instance.collection('reports').add({
          'targetUid': userId,
          'targetType': 'user',
          'reporterUid': 'admin',
          'reporterEmail': 'Admin Actions',
          'reason': 'Manual Intervention',
          'details': 'Description: ${reason ?? 'None'}\nRemediation: ${remediation ?? 'None'}',
          'status': 'suspended',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User status updated to $newStatus')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update status: $e')));
      }
    }
  }
}
