import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'admin_users_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_fraud_alerts_screen.dart';
import 'admin_zakat_applications_screen.dart';
import '../../../../core/widgets/logout_confirmation_dialog.dart';

/// Admin Dashboard with statistics and quick actions
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int _totalUsers = 0;
  int _totalDonors = 0;
  int _totalRecipients = 0;
  int _totalRequests = 0;
  int _openRequests = 0;
  int _completedRequests = 0;
  int _flaggedRequests = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      // Get users count
      final usersSnapshot = await _firestore.collection('users').get();
      final users = usersSnapshot.docs;
      _totalUsers = users.length;
      _totalDonors = users.where((doc) => doc.data()['role'] == 'donor').length;
      _totalRecipients = users
          .where((doc) => doc.data()['role'] == 'recipient')
          .length;

      // Get requests count
      final requestsSnapshot = await _firestore.collection('requests').get();
      final requests = requestsSnapshot.docs;
      _totalRequests = requests.length;
      _openRequests = requests
          .where((doc) => doc.data()['status'] == 'open')
          .length;
      _completedRequests = requests
          .where((doc) => doc.data()['status'] == 'completed')
          .length;
      _flaggedRequests = requests
          .where((doc) =>
              doc.data()['status'] == 'flaggedForFraud' ||
              doc.data()['status'] == 'underReview')
          .length;

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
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
        title: const Text('Admin Dashboard'),
        leading: IconButton(
          icon: const Icon(Icons.logout_rounded),
          onPressed: () {
            showLogoutConfirmationDialog(
              context,
              onConfirm: () async {
                await context.read<AuthProvider>().signOut();
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
            );
          },
          tooltip: 'Logout',
        ),
        actions: [
          IconButton(
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
            icon: Icon(
              colors.isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadStatistics();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome message
                    Text(
                      'Welcome, Admin',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Here\'s your platform overview',
                      style: TextStyle(
                        fontSize: 16,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Stats Overview
                    _buildSectionHeader(
                      colors,
                      Icons.analytics_rounded,
                      'Overview',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            colors,
                            'Total Users',
                            _totalUsers,
                            Colors.blue,
                            Icons.people_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            colors,
                            'Requests',
                            _totalRequests,
                            Colors.orange,
                            Icons.list_alt_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Users breakdown
                    _buildSectionHeader(
                      colors,
                      Icons.people_alt_rounded,
                      'Users',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            colors,
                            'Donors',
                            _totalDonors,
                            Colors.green,
                            Icons.volunteer_activism_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            colors,
                            'Recipients',
                            _totalRecipients,
                            Colors.purple,
                            Icons.person_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Requests breakdown
                    _buildSectionHeader(
                      colors,
                      Icons.assignment_rounded,
                      'Requests',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            colors,
                            'Open',
                            _openRequests,
                            Colors.amber,
                            Icons.hourglass_empty_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            colors,
                            'Completed',
                            _completedRequests,
                            Colors.teal,
                            Icons.check_circle_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            colors,
                            'Flagged',
                            _flaggedRequests,
                            Colors.red,
                            Icons.flag_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: SizedBox.shrink()),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Quick Actions
                    _buildSectionHeader(
                      colors,
                      Icons.flash_on_rounded,
                      'Quick Actions',
                    ),
                    const SizedBox(height: 12),
                    _buildActionCard(
                      colors,
                      'Manage Users',
                      'View, search, and manage all users',
                      Icons.people_rounded,
                      Colors.blue,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminUsersScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildActionCard(
                      colors,
                      'Manage Requests',
                      'View, filter, and manage all requests',
                      Icons.list_alt_rounded,
                      Colors.orange,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminRequestsScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildActionCard(
                      colors,
                      'Fraud Alerts'
                          '${_flaggedRequests > 0 ? '  ($_flaggedRequests)' : ''}',
                      'Review requests flagged by rule-based detection',
                      Icons.flag_rounded,
                      Colors.red,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminFraudAlertsScreen(),
                        ),
                      ).then((_) => _loadStatistics()),
                    ),
                    const SizedBox(height: 12),
                    _buildActionCard(
                      colors,
                      'Zakat Applications',
                      'Approve or reject Zakat eligibility requests',
                      Icons.stars_rounded,
                      const Color(0xFFB8860B),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminZakatApplicationsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionHeader(AppColors colors, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: Colors.red.shade700, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    AppColors colors,
    String label,
    int value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 14, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    AppColors colors,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: colors.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
