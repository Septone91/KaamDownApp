import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:intl/intl.dart';
import 'package:app/screens/jobs/job_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAllAsRead(BuildContext context, String uid, FirebaseFirestore db) async {
    final batch = db.batch();
    final snapshot = await db.collection('users').doc(uid).collection('notifications').where('read', isEqualTo: false).get();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All marked as read.')));
    }
  }

  Future<void> _clearAll(BuildContext context, String uid, FirebaseFirestore db) async {
    final batch = db.batch();
    final snapshot = await db.collection('users').doc(uid).collection('notifications').get();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All notifications cleared.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String uid = authProvider.user?.uid ?? '';
    final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (uid.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'mark_read') {
                  _markAllAsRead(context, uid, db);
                } else if (value == 'clear') {
                  _clearAll(context, uid, db);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'mark_read',
                  child: Text('Mark All as Read'),
                ),
                const PopupMenuItem(
                  value: 'clear',
                  child: Text('Clear All'),
                ),
              ],
            ),
        ],
      ),
      body: uid.isEmpty
          ? const Center(child: Text('Please log in to see notifications.'))
          : StreamBuilder<QuerySnapshot>(
              stream: db
                  .collection('users')
                  .doc(uid)
                  .collection('notifications')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No notifications yet.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  );
                }

                final docs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['dismissed'] != true;
                }).toList();

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No notifications yet.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final bool isRead = data['read'] == true;
                    final String title = data['title'] ?? 'Notification';
                    final String message = data['message'] ?? '';
                    final Timestamp? createdAt = data['createdAt'] as Timestamp?;
                      final String? type = data['type'] as String?;

                      Widget buildTypeLabel(String? type) {
                        if (type == null) return const SizedBox.shrink();
                        
                        Color color;
                        String label;
                        IconData icon;

                        switch (type) {
                          case 'job_accepted':
                            color = Colors.green;
                            label = 'Job Accepted (Helper)';
                            icon = Icons.check_circle;
                            break;
                          case 'new_application':
                            color = Colors.blue;
                            label = 'New Application (Host)';
                            icon = Icons.person_add;
                            break;
                          case 'private_job_invite':
                            color = Colors.amber.shade700;
                            label = 'Private Invite (Helper)';
                            icon = Icons.star;
                            break;
                          case 'suspension':
                            color = Colors.red;
                            label = 'Account Suspended';
                            icon = Icons.block;
                            break;
                          default:
                            return const SizedBox.shrink();
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color.withOpacity(0.5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 14, color: color),
                              const SizedBox(width: 4),
                              Text(
                                label,
                                style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        );
                      }

                      return Dismissible(
                        key: Key(doc.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) async {
                          await doc.reference.update({'dismissed': true});
                        },
                        child: ListTile(
                          tileColor: type == 'suspension' ? Colors.red.withOpacity(0.1) : (isRead ? null : Colors.blue.shade50),
                        leading: Icon(
                          isRead ? Icons.notifications_none : Icons.notifications_active,
                          color: isRead ? Colors.grey : Colors.blue,
                        ),
                        title: Text(
                          title,
                          style: TextStyle(
                            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            buildTypeLabel(type),
                            Text(message),
                            if (createdAt != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  DateFormat('MMM d, h:mm a').format(createdAt.toDate()),
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ),
                          ],
                        ),
                      onTap: () async {
                        if (!isRead) {
                          await doc.reference.update({'read': true});
                        }

                        if (type == 'suspension') {
                          final reason = data['reason'] ?? 'Violation of terms';
                          final remediation = data['remediation'] ?? 'Please contact support.';
                          if (context.mounted) {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Account Suspended', style: TextStyle(color: Colors.red)),
                                content: SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Reason:', style: TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(reason),
                                      const SizedBox(height: 16),
                                      const Text('Remediation Steps:', style: TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(remediation),
                                    ],
                                  ),
                                ),
                                actions: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      ElevatedButton(
                                        onPressed: () async {
                                          Navigator.pop(ctx);
                                          await db.collection('users').doc(uid).update({'status': 'pending'});
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account status moved to Pending for review.')));
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                        child: const Text('Issue has been fixed', style: TextStyle(color: Colors.white, fontSize: 16)),
                                      ),
                                      const SizedBox(height: 8),
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }
                          return;
                        }

                        String? targetMode;
                        if (type == 'new_application') {
                          targetMode = 'client';
                        } else if (type == 'job_accepted' || type == 'private_job_invite') {
                          targetMode = 'contractor';
                        }

                        if (targetMode != null && authProvider.activeMode != targetMode && context.mounted) {
                          final modeName = targetMode == 'client' ? 'Host' : 'Helper';
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('Switch to $modeName Mode?'),
                              content: Text('This notification is for your $modeName profile. Do you want to switch modes to view it?'),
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
                            if (targetMode == 'contractor' && !authProvider.helperProfileCompleted && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please set up your Helper profile first.')));
                                return;
                            }
                            await authProvider.switchMode(targetMode);
                          } else {
                            return;
                          }
                        }

                        if (data['jobId'] != null && context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => JobDetailScreen(jobId: data['jobId']),
                            ),
                          );
                        }
                      },
                    ),
                  );
                  },
                );
              },
            ),
    );
  }
}
