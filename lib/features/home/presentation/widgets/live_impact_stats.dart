import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Three real, server-counted numbers from Firestore. Replaces the
/// fake-data community-pulse ticker.
class LiveImpactStats extends StatefulWidget {
  const LiveImpactStats({super.key});

  @override
  State<LiveImpactStats> createState() => _LiveImpactStatsState();
}

class _LiveImpactStatsState extends State<LiveImpactStats> {
  late Future<_Stats> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Stats> _load() async {
    final db = FirebaseFirestore.instance;
    // Single-field counts via aggregation — one read each, no composite
    // index needed. count() is supported in cloud_firestore ^4 / ^5.
    final results = await Future.wait([
      db.collection('requests').where('status', isEqualTo: 'open').count().get(),
      db.collection('requests').where('status', isEqualTo: 'completed').count().get(),
      db.collection('users').where('role', isEqualTo: 'donor').count().get(),
    ]);
    return _Stats(
      open: results[0].count ?? 0,
      completed: results[1].count ?? 0,
      donors: results[2].count ?? 0,
    );
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FutureBuilder<_Stats>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 70,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          if (snap.hasError || snap.data == null) {
            return SizedBox(
              height: 70,
              child: Center(
                child: TextButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Retry'),
                ),
              ),
            );
          }
          final s = snap.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.insights_rounded,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Community impact',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _refresh,
                    child: Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _StatCell(
                      value: s.open,
                      label: 'Open requests',
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: colors.divider,
                  ),
                  Expanded(
                    child: _StatCell(
                      value: s.completed,
                      label: 'Completed',
                      color: Colors.green,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: colors.divider,
                  ),
                  Expanded(
                    child: _StatCell(
                      value: s.donors,
                      label: 'Donors',
                      color: const Color(0xFFB8860B),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final int value;
  final String label;
  final Color color;

  const _StatCell({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _Stats {
  final int open;
  final int completed;
  final int donors;

  _Stats({required this.open, required this.completed, required this.donors});
}
