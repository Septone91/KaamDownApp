import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:app/widgets/suspend_reason_dialog.dart';
import 'package:app/screens/jobs/job_detail_screen.dart';
import 'package:app/screens/dashboard/helper_detail_screen.dart';

class ReportDetailsScreen extends StatefulWidget {
  final String reportId;
  final Map<String, dynamic> reportData;

  const ReportDetailsScreen({super.key, required this.reportId, required this.reportData});

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  bool _isLoading = false;

  Future<void> _updateReportStatus(String newStatus) async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('reports').doc(widget.reportId).update({
        'status': newStatus,
      });
      if (mounted) {
        setState(() {
          widget.reportData['status'] = newStatus;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Report marked as $newStatus')));
        if (newStatus == 'resolved') {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update report: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _suspendTarget() async {
    final targetType = widget.reportData['targetType'] ?? 'user';
    final targetId = widget.reportData['targetUid'] ?? widget.reportData['targetJobId'] ?? widget.reportData['targetId'];

    if (targetId == null || targetId.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No target ID found in this report.')));
      return;
    }

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => SuspendReasonDialog(
        targetName: targetType == 'job' ? 'Job' : 'User',
      ),
    );
    
    if (result == null) return; // Cancelled
    final reason = result['reason']!;
    final remediation = result['remediation']!;

    setState(() => _isLoading = true);
    try {
      if (targetType == 'user') {
        final callable = FirebaseFunctions.instance.httpsCallable('suspendUser');
        await callable.call({
          'userId': targetId,
          'isSuspended': true,
        });
        await FirebaseFirestore.instance.collection('users').doc(targetId).update({
          'status': 'suspended',
          'suspensionReason': reason,
          'suspensionRemediation': remediation,
        });
        
        await FirebaseFirestore.instance.collection('users').doc(targetId).collection('notifications').add({
          'title': 'Account Suspended',
          'message': 'Your account has been suspended. Tap for details.',
          'type': 'suspension',
          'reason': reason,
          'remediation': remediation,
          'read': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        String collectionName = targetType == 'job' ? 'jobs' : 'users';
        await FirebaseFirestore.instance.collection(collectionName).doc(targetId).update({
          'status': 'suspended',
          'suspensionReason': reason,
          'suspensionRemediation': remediation,
        });
      }
      
      // Update report status to suspended
      await FirebaseFirestore.instance.collection('reports').doc(widget.reportId).update({
        'status': 'suspended',
      });
      if (mounted) {
        setState(() {
          widget.reportData['status'] = 'suspended';
        });
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${targetType == 'job' ? 'Job' : 'User'} has been suspended.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to suspend: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.reportData;
    final reason = data['reason'] ?? 'No reason provided';
    final details = data['details'] ?? 'No extra details provided.';
    final reporter = data['reporterEmail'] ?? 'Unknown Reporter';
    final targetType = data['targetType'] ?? 'user';
    final targetId = data['targetUid'] ?? data['targetJobId'] ?? data['targetId'] ?? 'Unknown ID';
    final status = data['status'] ?? 'pending';

    String dateReported = 'Unknown date';
    if (data['createdAt'] != null) {
      final timestamp = data['createdAt'] as Timestamp;
      dateReported = DateFormat.yMMMd().add_jm().format(timestamp.toDate());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Details'),
        backgroundColor: const Color(0xFF2D3142),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Report Information'),
                  _buildDetailRow('Status', status.toString().toUpperCase(), 
                    valueColor: status == 'pending' ? Colors.red : Colors.green),
                  _buildDetailRow('Date', dateReported),
                  _buildDetailRow('Reporter', reporter),
                  const SizedBox(height: 16),
                  
                  _buildSectionHeader('Target Information'),
                  _buildDetailRow('Target Type', targetType.toString().toUpperCase()),
                  _buildClickableTargetRow(context, targetType, targetId),
                  const SizedBox(height: 16),

                  _buildSectionHeader('Reason & Details'),
                  Text(reason, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(details, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  const SizedBox(height: 32),

                  _buildSectionHeader('Administrative Actions'),
                  const SizedBox(height: 8),
                  
                  // Action buttons
                  if (status == 'pending') ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _updateReportStatus('resolved'),
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Mark as Resolved'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _suspendTarget,
                      icon: const Icon(Icons.block),
                      label: Text(targetType == 'job' ? 'Suspend Job Posting' : 'Suspend Account'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Suspending a job or account will immediately hide it from public views. Restoring it must be done through the Jobs or Users tabs.',
                    style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: valueColor ?? Colors.black87, fontWeight: valueColor != null ? FontWeight.bold : FontWeight.normal),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClickableTargetRow(BuildContext context, String targetType, String targetId) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 100,
            child: Text(
              'Target ID',
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () async {
                if (targetType == 'job') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => JobDetailScreen(jobId: targetId),
                    ),
                  );
                } else if (targetType == 'user') {
                  try {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Loading user profile...')),
                    );
                    final userDoc = await FirebaseFirestore.instance.collection('users').doc(targetId).get();
                    if (!userDoc.exists) throw Exception('User not found');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HelperDetailScreen(
                            helperId: targetId,
                            helperData: userDoc.data() as Map<String, dynamic>,
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error loading user: $e')),
                      );
                    }
                  }
                }
              },
              child: Text(
                targetId,
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
