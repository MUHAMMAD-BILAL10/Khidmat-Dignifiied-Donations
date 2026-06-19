import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../theme/app_theme.dart';

/// Donor Dashboard Stats Widget
/// Displays donation history, impact metrics, and statistics
class DonorDashboardStats extends StatelessWidget {
  final int totalDonations;
  final int familiesHelped;
  final double totalAmount;
  final List<MonthlyDonation> monthlyData;

  const DonorDashboardStats({
    super.key,
    required this.totalDonations,
    required this.familiesHelped,
    required this.totalAmount,
    required this.monthlyData,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Impact Stats Row
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.favorite_rounded,
                value: totalDonations.toString(),
                label: 'Donations',
                color: const Color(0xFFFF6B6B),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.people_rounded,
                value: familiesHelped.toString(),
                label: 'Families Helped',
                color: const Color(0xFF74B9FF),
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Total Amount Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Contributed',
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rs ${_formatAmount(totalAmount)}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Monthly Chart
        if (monthlyData.isNotEmpty) ...[
          Text(
            'Donation History',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: DonationBarChart(data: monthlyData, isDark: isDark),
          ),
        ],
      ],
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

/// Individual stat card
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : color.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.15),
                  color.withValues(alpha: 0.25),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Monthly donation data
class MonthlyDonation {
  final String month;
  final double amount;
  final int count;

  const MonthlyDonation({
    required this.month,
    required this.amount,
    required this.count,
  });
}

/// Simple bar chart for donation history
class DonationBarChart extends StatelessWidget {
  final List<MonthlyDonation> data;
  final bool isDark;

  const DonationBarChart({super.key, required this.data, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final maxAmount = data.fold<double>(
      0,
      (max, item) => item.amount > max ? item.amount : max,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: data.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final barHeight = maxAmount > 0 ? (item.amount / maxAmount) * 120 : 0.0;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: index == 0 || index == data.length - 1 ? 2 : 4,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Amount label
                Text(
                  _formatAmount(item.amount),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),

                // Animated bar
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: barHeight),
                  duration: Duration(milliseconds: 600 + (index * 100)),
                  curve: Curves.easeOutCubic,
                  builder: (context, height, child) {
                    return Container(
                      height: math.max(height, 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            AppTheme.primaryColor,
                            AppTheme.primaryColor.withValues(alpha: 0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: height > 20
                            ? [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),

                // Month label
                Text(
                  item.month,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? AppTheme.textMutedDark : AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

/// Category breakdown pie chart alternative (donut style)
class CategoryBreakdown extends StatelessWidget {
  final Map<String, double> categories;
  final bool isDark;

  const CategoryBreakdown({
    super.key,
    required this.categories,
    required this.isDark,
  });

  static const List<Color> _colors = [
    Color(0xFF00B894),
    Color(0xFF74B9FF),
    Color(0xFFFDCB6E),
    Color(0xFFFF6B6B),
    Color(0xFFA29BFE),
  ];

  @override
  Widget build(BuildContext context) {
    final total = categories.values.fold<double>(0, (sum, v) => sum + v);
    final entries = categories.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'By Category',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...entries.asMap().entries.map((entry) {
          final index = entry.key;
          final category = entry.value;
          final percent = total > 0 ? (category.value / total) : 0.0;
          final color = _colors[index % _colors.length];

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category.key,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondary,
                    ),
                  ),
                ),
                Text(
                  '${(percent * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

/// Mock data generator for demo purposes
class DashboardMockData {
  static List<MonthlyDonation> getMockMonthlyData() {
    return const [
      MonthlyDonation(month: 'Aug', amount: 2500, count: 3),
      MonthlyDonation(month: 'Sep', amount: 4200, count: 5),
      MonthlyDonation(month: 'Oct', amount: 3100, count: 4),
      MonthlyDonation(month: 'Nov', amount: 5800, count: 7),
      MonthlyDonation(month: 'Dec', amount: 8200, count: 10),
      MonthlyDonation(month: 'Jan', amount: 6500, count: 8),
    ];
  }

  static Map<String, double> getMockCategoryBreakdown() {
    return const {
      'Food & Ration': 35.0,
      'Medical': 25.0,
      'Education': 20.0,
      'Blood Donation': 12.0,
      'Other': 8.0,
    };
  }
}
