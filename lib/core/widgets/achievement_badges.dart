import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Achievement badge definitions
enum BadgeType {
  firstDonation,
  tenDonations,
  fiftyDonations,
  hundredDonations,
  helpingHand,
  communityHero,
  earlyAdopter,
  verifiedDonor,
  monthlyGiver,
  lifeSaver,
}

/// Badge data class
class Badge {
  final BadgeType type;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final LinearGradient gradient;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final int? progress;
  final int? target;

  const Badge({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.gradient,
    this.isUnlocked = false,
    this.unlockedAt,
    this.progress,
    this.target,
  });

  double get progressPercent {
    if (progress == null || target == null) return 0;
    return (progress! / target!).clamp(0.0, 1.0);
  }
}

/// Badge definitions
class BadgeDefinitions {
  static Badge firstDonation({bool unlocked = false, DateTime? at}) => Badge(
    type: BadgeType.firstDonation,
    name: 'First Steps',
    description: 'Made your first donation',
    icon: Icons.favorite_rounded,
    color: const Color(0xFFFF6B6B),
    gradient: const LinearGradient(
      colors: [Color(0xFFFF6B6B), Color(0xFFEE5A5A)],
    ),
    isUnlocked: unlocked,
    unlockedAt: at,
  );

  static Badge tenDonations({bool unlocked = false, int progress = 0}) => Badge(
    type: BadgeType.tenDonations,
    name: 'Generous Heart',
    description: 'Complete 10 donations',
    icon: Icons.volunteer_activism_rounded,
    color: AppTheme.primaryColor,
    gradient: AppTheme.primaryGradient,
    isUnlocked: unlocked,
    progress: progress,
    target: 10,
  );

  static Badge fiftyDonations({bool unlocked = false, int progress = 0}) =>
      Badge(
        type: BadgeType.fiftyDonations,
        name: 'Philanthropy Champion',
        description: 'Complete 50 donations',
        icon: Icons.emoji_events_rounded,
        color: AppTheme.secondaryColor,
        gradient: AppTheme.accentGradient,
        isUnlocked: unlocked,
        progress: progress,
        target: 50,
      );

  static Badge helpingHand({bool unlocked = false}) => Badge(
    type: BadgeType.helpingHand,
    name: 'Helping Hand',
    description: 'Helped 5 different families',
    icon: Icons.waving_hand_rounded,
    color: const Color(0xFF74B9FF),
    gradient: const LinearGradient(
      colors: [Color(0xFF74B9FF), Color(0xFF0984E3)],
    ),
    isUnlocked: unlocked,
  );

  static Badge communityHero({bool unlocked = false}) => Badge(
    type: BadgeType.communityHero,
    name: 'Community Hero',
    description: 'Donated in 5 different categories',
    icon: Icons.shield_rounded,
    color: const Color(0xFFA29BFE),
    gradient: const LinearGradient(
      colors: [Color(0xFFA29BFE), Color(0xFF6C5CE7)],
    ),
    isUnlocked: unlocked,
  );

  static Badge lifeSaver({bool unlocked = false}) => Badge(
    type: BadgeType.lifeSaver,
    name: 'Life Saver',
    description: 'Donated blood to help someone in need',
    icon: Icons.bloodtype_rounded,
    color: Colors.red,
    gradient: const LinearGradient(
      colors: [Color(0xFFFF6B6B), Color(0xFFD63031)],
    ),
    isUnlocked: unlocked,
  );

  static Badge earlyAdopter({bool unlocked = false}) => Badge(
    type: BadgeType.earlyAdopter,
    name: 'Early Adopter',
    description: 'Joined during the first month of launch',
    icon: Icons.star_rounded,
    color: const Color(0xFFFDCB6E),
    gradient: const LinearGradient(
      colors: [Color(0xFFFDCB6E), Color(0xFFF9A825)],
    ),
    isUnlocked: unlocked,
  );

  static Badge verifiedDonor({bool unlocked = false}) => Badge(
    type: BadgeType.verifiedDonor,
    name: 'Verified Donor',
    description: 'Completed phone verification',
    icon: Icons.verified_rounded,
    color: const Color(0xFF00CEC9),
    gradient: const LinearGradient(
      colors: [Color(0xFF00CEC9), Color(0xFF00B894)],
    ),
    isUnlocked: unlocked,
  );
}

/// Badge display widget
class BadgeWidget extends StatelessWidget {
  final Badge badge;
  final double size;
  final VoidCallback? onTap;

  const BadgeWidget({
    super.key,
    required this.badge,
    this.size = 80,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap ?? () => _showBadgeDetails(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Badge icon container
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: badge.isUnlocked ? badge.gradient : null,
              color: badge.isUnlocked
                  ? null
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.05)),
              borderRadius: BorderRadius.circular(size * 0.3),
              boxShadow: badge.isUnlocked
                  ? [
                      BoxShadow(
                        color: badge.color.withValues(alpha: 0.3),
                        blurRadius: 16,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  badge.icon,
                  size: size * 0.45,
                  color: badge.isUnlocked
                      ? Colors.white
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.3)
                            : Colors.black.withValues(alpha: 0.2)),
                ),
                // Lock overlay for locked badges
                if (!badge.isUnlocked)
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        size: size * 0.15,
                        color: isDark
                            ? AppTheme.textMutedDark
                            : AppTheme.textMuted,
                      ),
                    ),
                  ),
                // Progress indicator for badges with progress
                if (badge.progress != null &&
                    badge.target != null &&
                    !badge.isUnlocked)
                  Positioned(
                    bottom: 0,
                    left: 8,
                    right: 8,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: badge.progressPercent,
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(badge.color),
                        minHeight: 4,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Badge name
          Text(
            badge.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: badge.isUnlocked
                  ? (isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimary)
                  : (isDark ? AppTheme.textMutedDark : AppTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  void _showBadgeDetails(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark
            ? AppTheme.cardBackgroundDark
            : AppTheme.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: badge.isUnlocked ? badge.gradient : null,
                color: badge.isUnlocked
                    ? null
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.05)),
                borderRadius: BorderRadius.circular(30),
                boxShadow: badge.isUnlocked
                    ? [
                        BoxShadow(
                          color: badge.color.withValues(alpha: 0.4),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                badge.icon,
                size: 48,
                color: badge.isUnlocked
                    ? Colors.white
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.3)
                          : Colors.black.withValues(alpha: 0.2)),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              badge.name,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              badge.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondary,
              ),
            ),
            if (badge.progress != null && badge.target != null) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: badge.progressPercent,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(badge.color),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${badge.progress}/${badge.target}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: badge.color,
                ),
              ),
            ],
            if (badge.isUnlocked && badge.unlockedAt != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: AppTheme.successColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Unlocked ${_formatDate(badge.unlockedAt!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.successColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

/// Badges grid display
class BadgesGrid extends StatelessWidget {
  final List<Badge> badges;
  final double badgeSize;

  const BadgesGrid({super.key, required this.badges, this.badgeSize = 80});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.8,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: badges.length,
      itemBuilder: (context, index) {
        return BadgeWidget(badge: badges[index], size: badgeSize);
      },
    );
  }
}
