import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/request_entity.dart';
import '../providers/request_provider.dart';
import 'create_request_screen.dart';

/// My Requests Screen for Recipients
/// Shows all requests created by the user
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.user?.id ?? '';
      context.read<RequestProvider>().fetchUserRequests(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.of(context).myRequests,
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colors.textPrimary,
      ),
      body: Consumer<RequestProvider>(
        builder: (context, provider, child) {
          if (provider.state == RequestState.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            );
          }

          if (provider.state == RequestState.error) {
            return _buildErrorView(provider);
          }

          if (provider.userRequests.isEmpty) {
            return _buildEmptyView();
          }

          return _buildRequestsList(provider.userRequests);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                final authProvider = context.read<AuthProvider>();
                final user = authProvider.user;
                return CreateRequestScreen(
                  recipientId: user?.id ?? '',
                  lastAidReceivedDate: user?.lastAidReceivedDate,
                );
              },
            ),
          ).then((_) {
            // Refresh list when returning
            final authProvider = context.read<AuthProvider>();
            final userId = authProvider.user?.id ?? '';
            context.read<RequestProvider>().fetchUserRequests(userId);
          });
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildErrorView(RequestProvider provider) {
    final colors = AppTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.of(context).errorLoadingRequests,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ??
                  AppStrings.of(context).somethingWentWrong,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                final authProvider = context.read<AuthProvider>();
                final userId = authProvider.user?.id ?? '';
                provider.fetchUserRequests(userId);
              },
              icon: const Icon(Icons.refresh),
              label: Text(AppStrings.of(context).tryAgain),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.assignment_outlined,
                size: 64,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.of(context).noRequestsYet,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.of(context).noUserRequestsDesc,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestsList(List<RequestEntity> requests) {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.user?.id ?? '';

    return RefreshIndicator(
      onRefresh: () =>
          context.read<RequestProvider>().fetchUserRequests(userId),
      color: AppTheme.primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          return _buildRequestCard(request);
        },
      ),
    );
  }

  Widget _buildRequestCard(RequestEntity request) {
    final colors = AppTheme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _getStatusColor(request.status).withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getStatusIcon(request.status),
                  color: _getStatusColor(request.status),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _getStatusTitle(context, request.status),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(request.status),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(
                      request.category,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getCategoryIcon(request.category),
                        size: 14,
                        color: _getCategoryColor(request.category),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getCategoryTitle(context, request.category),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _getCategoryColor(request.category),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  request.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                // Stats row
                Row(
                  children: [
                    _buildStatChip(
                      icon: Icons.calendar_today_rounded,
                      label: _formatDate(context, request.createdAt),
                    ),
                    const SizedBox(width: 12),
                    if (request.proofImageUrls.isNotEmpty)
                      _buildStatChip(
                        icon: Icons.image_outlined,
                        label:
                            '${request.proofImageUrls.length} ${AppStrings.of(context).photos}',
                        color: Colors.blue,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    Color? color,
  }) {
    final chipColor = color ?? AppTheme.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: chipColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: chipColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.open:
        return Colors.blue;
      case RequestStatus.matched:
        return Colors.orange;
      case RequestStatus.completed:
        return Colors.green;
      case RequestStatus.expired:
        return Colors.grey;
      case RequestStatus.underReview:
      case RequestStatus.flaggedForFraud:
        return Colors.deepOrange;
      case RequestStatus.rejected:
        return Colors.redAccent;
    }
  }

  IconData _getStatusIcon(RequestStatus status) {
    switch (status) {
      case RequestStatus.open:
        return Icons.hourglass_empty_rounded;
      case RequestStatus.matched:
        return Icons.handshake_rounded;
      case RequestStatus.completed:
        return Icons.check_circle_rounded;
      case RequestStatus.expired:
        return Icons.timer_off_rounded;
      case RequestStatus.underReview:
      case RequestStatus.flaggedForFraud:
        return Icons.flag_rounded;
      case RequestStatus.rejected:
        return Icons.block_rounded;
    }
  }

  Color _getCategoryColor(RequestCategory category) {
    switch (category) {
      case RequestCategory.money:
        return Colors.green;
      case RequestCategory.groceries:
        return Colors.orange;
      case RequestCategory.clothes:
        return Colors.purple;
      case RequestCategory.household:
        return Colors.blue;
      case RequestCategory.blood:
        return Colors.red;
      case RequestCategory.wedding:
        return Colors.pink;
      case RequestCategory.funeral:
        return Colors.blueGrey;
    }
  }

  IconData _getCategoryIcon(RequestCategory category) {
    switch (category) {
      case RequestCategory.money:
        return Icons.attach_money_rounded;
      case RequestCategory.groceries:
        return Icons.shopping_basket_rounded;
      case RequestCategory.clothes:
        return Icons.checkroom_rounded;
      case RequestCategory.household:
        return Icons.home_rounded;
      case RequestCategory.blood:
        return Icons.bloodtype_rounded;
      case RequestCategory.wedding:
        return Icons.favorite_rounded;
      case RequestCategory.funeral:
        return Icons.church_rounded;
    }
  }

  String _formatDate(BuildContext context, DateTime dateTime) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat('MMM d, yyyy', locale).format(dateTime);
  }

  String _getStatusTitle(BuildContext context, RequestStatus status) {
    switch (status) {
      case RequestStatus.open:
        return AppStrings.of(context).statusOpen;
      case RequestStatus.matched:
        return AppStrings.of(context).statusMatched;
      case RequestStatus.completed:
        return AppStrings.of(context).statusCompleted;
      case RequestStatus.expired:
        return AppStrings.of(context).statusExpired;
      case RequestStatus.underReview:
        return 'Under Review';
      case RequestStatus.flaggedForFraud:
        return 'Flagged';
      case RequestStatus.rejected:
        return 'Rejected';
    }
  }

  String _getCategoryTitle(BuildContext context, RequestCategory category) {
    switch (category) {
      case RequestCategory.money:
        return AppStrings.of(context).catMoney;
      case RequestCategory.groceries:
        return AppStrings.of(context).catGroceries;
      case RequestCategory.clothes:
        return AppStrings.of(context).catClothes;
      case RequestCategory.household:
        return AppStrings.of(context).catHousehold;
      case RequestCategory.blood:
        return AppStrings.of(context).catBlood;
      case RequestCategory.wedding:
        return 'Wedding';
      case RequestCategory.funeral:
        return 'Funeral';
    }
  }
}
