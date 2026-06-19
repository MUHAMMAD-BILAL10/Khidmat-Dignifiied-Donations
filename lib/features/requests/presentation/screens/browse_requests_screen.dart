import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';

import '../../../chat/presentation/screens/chat_screen.dart';
import '../../domain/entities/request_entity.dart';
import '../providers/request_provider.dart';

/// Browse Requests Screen for Donors
/// Shows all open requests that donors can help with
class BrowseRequestsScreen extends StatefulWidget {
  final bool filterZakatOnly;

  const BrowseRequestsScreen({super.key, this.filterZakatOnly = false});

  @override
  State<BrowseRequestsScreen> createState() => _BrowseRequestsScreenState();
}

class _BrowseRequestsScreenState extends State<BrowseRequestsScreen> {
  bool _zakatFilterActive = false;

  @override
  void initState() {
    super.initState();
    _zakatFilterActive = widget.filterZakatOnly;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RequestProvider>().fetchOpenRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.of(context).browseRequests,
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colors.textPrimary,
      ),
      body: Consumer<RequestProvider>(
        builder: (context, provider, child) {
          if (provider.state == RequestState.loading) {
            return const ShimmerList(itemCount: 4);
          }

          if (provider.state == RequestState.error) {
            return _buildErrorView(provider);
          }

          final filtered = _zakatFilterActive
              ? provider.openRequests
                  .where((r) => r.isZakatEligible)
                  .toList()
              : provider.openRequests;

          return Column(
            children: [
              _buildFilterBar(provider),
              Expanded(
                child: filtered.isEmpty
                    ? _buildEmptyView()
                    : _buildRequestList(filtered),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildErrorView(RequestProvider provider) {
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
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ??
                  AppStrings.of(context).somethingWentWrong,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.fetchOpenRequests(),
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
                Icons.inbox_rounded,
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
              AppStrings.of(context).noOpenRequestsDesc,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () =>
                  context.read<RequestProvider>().fetchOpenRequests(),
              icon: const Icon(Icons.refresh),
              label: Text(AppStrings.of(context).refresh),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar(RequestProvider provider) {
    final colors = AppTheme.of(context);
    final strings = AppStrings.of(context);
    final zakatCount =
        provider.openRequests.where((r) => r.isZakatEligible).length;

    return Container(
      color: colors.scaffoldBackground,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          FilterChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars_rounded,
                    size: 14, color: Color(0xFFB8860B)),
                const SizedBox(width: 4),
                Text(strings.zakatEligibleFilter),
                if (zakatCount > 0) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: _zakatFilterActive
                          ? Colors.white.withValues(alpha: 0.3)
                          : const Color(0xFFB8860B).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$zakatCount',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _zakatFilterActive
                            ? Colors.white
                            : const Color(0xFFB8860B),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            selected: _zakatFilterActive,
            onSelected: (val) => setState(() => _zakatFilterActive = val),
            selectedColor: const Color(0xFFB8860B),
            checkmarkColor: Colors.white,
            labelStyle: TextStyle(
              color: _zakatFilterActive
                  ? Colors.white
                  : const Color(0xFFB8860B),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            backgroundColor: const Color(0xFFFFD700).withValues(alpha: 0.1),
            side: BorderSide(
              color: const Color(0xFFFFD700).withValues(alpha: 0.4),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestList(List<RequestEntity> requests) {
    return RefreshIndicator(
      onRefresh: () => context.read<RequestProvider>().fetchOpenRequests(),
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
    final urgencyColor = _getUrgencyColor(request.urgencyLevel);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: request.urgencyLevel == UrgencyLevel.critical
              ? urgencyColor.withValues(alpha: 0.5)
              : Colors.transparent,
          width: 1.5,
        ),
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
          // Header with Urgency Color
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: urgencyColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                // Urgency Icon & Label
                Icon(
                  _getUrgencyIcon(request.urgencyLevel),
                  color: urgencyColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _getUrgencyTitle(context, request.urgencyLevel),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: urgencyColor,
                  ),
                ),
                const Spacer(),
                // Zakat badge
                if (request.isZakatEligible) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          size: 12,
                          color: Color(0xFFB8860B),
                        ),
                        SizedBox(width: 3),
                        Text(
                          'Zakat',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFB8860B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                // Category Chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _getCategoryColor(
                        request.category,
                      ).withValues(alpha: 0.3),
                    ),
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
                // Anonymous ID
                Text(
                  '${AppStrings.of(context).requestNum}${request.id.substring(0, 8).toUpperCase()}',
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
                const SizedBox(height: 4),
                // Title
                Text(
                  request.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                // Description preview
                Text(
                  request.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
                // Blood donation info
                if (request.category == RequestCategory.blood &&
                    request.bloodTypeRequired != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bloodtype_rounded,
                          size: 18,
                          color: Colors.red.shade700,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${AppStrings.of(context).bloodTypeLabel} ${request.bloodTypeRequired}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                        if (request.bloodUnitsRequired != null) ...[
                          const SizedBox(width: 12),
                          const SizedBox(width: 12),
                          Text(
                            '• ${request.bloodUnitsRequired} ${AppStrings.of(context).unitsAbbr}',
                            style: TextStyle(color: Colors.red.shade600),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                // Footer with action
                Row(
                  children: [
                    // Time ago
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _getTimeAgo(context, request.createdAt),
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                    const Spacer(),
                    // Help button (for money requests, donation happens in chat)
                    ElevatedButton(
                      onPressed: () => _showHelpDialog(request),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(AppStrings.of(context).helpBtn),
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

  void _showHelpDialog(RequestEntity request) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(AppStrings.of(context).offerHelpTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.of(context).offerHelpDesc,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade600,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.of(context).offerHelpNote,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () => _handleMatch(dialogContext, request),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(AppStrings.of(context).confirm),
          ),
        ],
      ),
    );
  }

  Future<void> _handleMatch(
    BuildContext dialogContext,
    RequestEntity request,
  ) async {
    Navigator.pop(dialogContext); // Close dialog

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      ),
    );

    try {
      final authProvider = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();
      final requestProvider = context.read<RequestProvider>();
      final donorId = authProvider.user?.id ?? '';

      // 1. Update request status to matched
      await requestProvider.updateRequestStatus(
        request.id,
        RequestStatus.matched,
        donorId: donorId,
      );

      // 2. Create chat between donor and recipient
      final chat = await chatProvider.createChat(
        requestId: request.id,
        donorId: donorId,
        recipientId: request.recipientId,
      );

      // Close loading
      if (mounted) Navigator.pop(context);

      if (chat != null && mounted) {
        // 3. Navigate to chat screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ChatScreen(chat: chat)),
        );
      }
    } catch (e) {
      // Close loading
      if (mounted) Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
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

  String _getTimeAgo(BuildContext context, DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}${AppStrings.of(context).daysAgo}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}${AppStrings.of(context).hoursAgo}';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}${AppStrings.of(context).minutesAgo}';
    } else {
      return AppStrings.of(context).justNow;
    }
  }

  Color _getUrgencyColor(UrgencyLevel level) {
    switch (level) {
      case UrgencyLevel.critical:
        return Colors.red;
      case UrgencyLevel.urgent:
        return Colors.orange;
      case UrgencyLevel.normal:
        return Colors.blue;
    }
  }

  IconData _getUrgencyIcon(UrgencyLevel level) {
    switch (level) {
      case UrgencyLevel.critical:
        return Icons.warning_rounded;
      case UrgencyLevel.urgent:
        return Icons.priority_high_rounded;
      case UrgencyLevel.normal:
        return Icons.info_outline_rounded;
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

  String _getUrgencyTitle(BuildContext context, UrgencyLevel level) {
    switch (level) {
      case UrgencyLevel.normal:
        return AppStrings.of(context).urgencyNormal;
      case UrgencyLevel.urgent:
        return AppStrings.of(context).urgencyUrgent;
      case UrgencyLevel.critical:
        return AppStrings.of(context).urgencyCritical;
    }
  }
}
