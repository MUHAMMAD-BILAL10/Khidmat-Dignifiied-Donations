import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Admin screen — list all Zakat eligibility applications, with Approve /
/// Reject actions. Approving flips `zakatEligible=true` on the user doc.
class AdminZakatApplicationsScreen extends StatefulWidget {
  const AdminZakatApplicationsScreen({super.key});

  @override
  State<AdminZakatApplicationsScreen> createState() =>
      _AdminZakatApplicationsScreenState();
}

class _AdminZakatApplicationsScreenState
    extends State<AdminZakatApplicationsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _filter = 'pending'; // pending, approved, rejected, all
  bool _loading = true;
  List<Map<String, dynamic>> _apps = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      Query query = _firestore.collection('zakat_applications');
      if (_filter != 'all') {
        query = query.where('status', isEqualTo: _filter);
      }
      final snap = await query.get();
      _apps = snap.docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        data['_id'] = d.id;
        return data;
      }).toList();
      // Sort newest first client-side.
      _apps.sort((a, b) {
        final aT = a['submittedAt'];
        final bT = b['submittedAt'];
        if (aT is Timestamp && bT is Timestamp) {
          return bT.compareTo(aT);
        }
        return 0;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading applications: $e')),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _decide(Map<String, dynamic> app, bool approve) async {
    final userId = app['userId'] as String?;
    final docId = app['_id'] as String;
    if (userId == null) return;

    try {
      final batch = _firestore.batch();
      batch.update(_firestore.collection('zakat_applications').doc(docId), {
        'status': approve ? 'approved' : 'rejected',
        'reviewedAt': FieldValue.serverTimestamp(),
      });
      batch.update(_firestore.collection('users').doc(userId), {
        'zakatEligible': approve,
        'zakatApplicationStatus': approve ? 'approved' : 'rejected',
      });
      await batch.commit();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(approve ? 'Approved' : 'Rejected'),
            backgroundColor: approve ? Colors.green : Colors.orange,
          ),
        );
      }
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        title: const Text('Zakat Applications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: colors.cardBackground,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in const ['pending', 'approved', 'rejected', 'all'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f[0].toUpperCase() + f.substring(1)),
                        selected: _filter == f,
                        onSelected: (sel) {
                          if (sel) {
                            setState(() => _filter = f);
                            _load();
                          }
                        },
                        selectedColor: Colors.red.shade700,
                        labelStyle: TextStyle(
                          color: _filter == f ? Colors.white : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _apps.isEmpty
                    ? Center(
                        child: Text(
                          'No $_filter applications.',
                          style: TextStyle(color: colors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _apps.length,
                        itemBuilder: (_, i) => _buildCard(colors, _apps[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(AppColors colors, Map<String, dynamic> app) {
    final status = app['status'] as String? ?? 'pending';
    final statusColor = status == 'approved'
        ? Colors.green
        : status == 'rejected'
            ? Colors.red
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    app['displayName'] ?? 'Unknown',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              app['email'] ?? '',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
            const SizedBox(height: 10),
            _row('CNIC', app['cnic'] ?? '—', colors),
            _row('Monthly income (PKR)',
                (app['monthlyIncome'] ?? 0).toString(), colors),
            _row('Dependents',
                (app['dependents'] ?? 0).toString(), colors),
            const SizedBox(height: 8),
            Text(
              'Reason',
              style: TextStyle(
                fontSize: 12,
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              app['reason'] ?? '',
              style: TextStyle(fontSize: 13, color: colors.textPrimary),
            ),
            if (status == 'pending') ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _decide(app, false),
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _decide(app, true),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, AppColors colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: colors.textPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
