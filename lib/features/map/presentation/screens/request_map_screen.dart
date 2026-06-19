import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../requests/domain/entities/request_entity.dart';
import '../../../requests/presentation/providers/request_provider.dart';

class RequestMapScreen extends StatefulWidget {
  const RequestMapScreen({super.key});

  @override
  State<RequestMapScreen> createState() => _RequestMapScreenState();
}

class _RequestMapScreenState extends State<RequestMapScreen> {
  final MapController _mapController = MapController();
  Position? _userPosition;
  double? _radiusKm; // null = show all
  RequestEntity? _selected;
  bool _loadingLocation = false;

  static const _pakistanCenter = LatLng(30.3753, 69.3451);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RequestProvider>().fetchOpenRequests();
      _tryGetUserLocation();
    });
  }

  Future<void> _tryGetUserLocation() async {
    setState(() => _loadingLocation = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        );
        if (mounted) {
          setState(() => _userPosition = pos);
          _mapController.move(
              LatLng(pos.latitude, pos.longitude), 11);
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingLocation = false);
  }

  List<RequestEntity> get _filteredRequests {
    final all = context
        .read<RequestProvider>()
        .openRequests
        .where((r) => r.latitude != null && r.longitude != null)
        .toList();

    if (_radiusKm == null || _userPosition == null) return all;

    return all.where((r) {
      final dist = _haversine(
        _userPosition!.latitude,
        _userPosition!.longitude,
        r.latitude!,
        r.longitude!,
      );
      return dist <= _radiusKm!;
    }).toList();
  }

  double _haversine(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    return R * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRad(double deg) => deg * pi / 180;

  /// Mirrors BrowseRequestsScreen: confirm with the donor, then update the
  /// request to matched, create a chat, and jump into it.
  void _offerHelp(RequestEntity request) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Offer help?'),
        content: Text(
          'Start a private, anonymous chat with the recipient of "${request.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _handleMatch(dialogContext, request),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleMatch(
    BuildContext dialogContext,
    RequestEntity request,
  ) async {
    Navigator.pop(dialogContext);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      ),
    );

    try {
      final authProvider = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();
      final requestProvider = context.read<RequestProvider>();
      final donorId = authProvider.user?.id ?? '';

      await requestProvider.updateRequestStatus(
        request.id,
        RequestStatus.matched,
        donorId: donorId,
      );

      final chat = await chatProvider.createChat(
        requestId: request.id,
        donorId: donorId,
        recipientId: request.recipientId,
      );

      if (mounted) Navigator.pop(context); // close loader

      if (chat != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ChatScreen(chat: chat)),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // close loader
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Color _categoryColor(RequestCategory cat) {
    switch (cat) {
      case RequestCategory.money:
        return Colors.green.shade600;
      case RequestCategory.groceries:
        return Colors.orange.shade600;
      case RequestCategory.clothes:
        return Colors.blue.shade600;
      case RequestCategory.household:
        return Colors.purple.shade600;
      case RequestCategory.blood:
        return Colors.red.shade600;
      case RequestCategory.wedding:
        return Colors.pink.shade600;
      case RequestCategory.funeral:
        return Colors.blueGrey.shade600;
    }
  }

  IconData _categoryIcon(RequestCategory cat) {
    switch (cat) {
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.map_rounded, size: 20),
            SizedBox(width: 8),
            Text('Requests Near You',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          if (_loadingLocation)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2)),
            ),
        ],
      ),
      body: Stack(
        children: [
          Consumer<RequestProvider>(
            builder: (_, provider, __) {
              final requests = _filteredRequests;
              return FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _userPosition != null
                      ? LatLng(_userPosition!.latitude, _userPosition!.longitude)
                      : _pakistanCenter,
                  initialZoom: _userPosition != null ? 11 : 5,
                  onTap: (_, __) => setState(() => _selected = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.khidmat.app',
                  ),
                  // User location marker
                  if (_userPosition != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(
                              _userPosition!.latitude, _userPosition!.longitude),
                          width: 20,
                          height: 20,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue.shade600,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 2.5),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.blue.withValues(alpha: 0.4),
                                    blurRadius: 8)
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  // Request markers
                  MarkerLayer(
                    markers: requests
                        .map((r) => Marker(
                              point: LatLng(r.latitude!, r.longitude!),
                              width: 44,
                              height: 44,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selected = r),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  decoration: BoxDecoration(
                                    color: _categoryColor(r.category),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _selected?.id == r.id
                                          ? Colors.white
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _categoryColor(r.category)
                                            .withValues(alpha: 0.45),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _categoryIcon(r.category),
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              );
            },
          ),

          // Radius filter chips
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _RadiusChip(
                    label: 'All',
                    selected: _radiusKm == null,
                    onTap: () => setState(() => _radiusKm = null),
                  ),
                  const SizedBox(width: 6),
                  for (final km in [5.0, 10.0, 25.0])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _RadiusChip(
                        label: '${km.toInt()} km',
                        selected: _radiusKm == km,
                        onTap: () => setState(() => _radiusKm == km
                            ? _radiusKm = null
                            : _radiusKm = km),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Selected request bottom sheet
          if (_selected != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _RequestPreviewCard(
                request: _selected!,
                categoryColor: _categoryColor(_selected!.category),
                categoryIcon: _categoryIcon(_selected!.category),
                isDark: isDark,
                onClose: () => setState(() => _selected = null),
                onView: () => _offerHelp(_selected!),
              ),
            ),

          // FAB to center on user
          if (_userPosition != null)
            Positioned(
              bottom: _selected != null ? 180 : 20,
              right: 16,
              child: FloatingActionButton.small(
                onPressed: () => _mapController.move(
                    LatLng(_userPosition!.latitude, _userPosition!.longitude),
                    13),
                backgroundColor: AppTheme.primaryColor,
                child: const Icon(Icons.my_location_rounded,
                    color: Colors.white, size: 20),
              ),
            ),

          // Empty state overlay
          Consumer<RequestProvider>(
            builder: (_, provider, __) {
              final geoRequests = provider.openRequests
                  .where((r) => r.latitude != null)
                  .length;
              if (geoRequests == 0 && provider.state == RequestState.success) {
                return Center(
                  child: Container(
                    margin: const EdgeInsets.all(32),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.cardBackgroundDark
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 12)
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_off_rounded,
                            size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        const Text('No geo-tagged requests yet',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 15)),
                        const SizedBox(height: 6),
                        Text(
                          'Recipients can add their location\nwhen creating a request',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}

// ─── Supporting Widgets ───────────────────────────────────────────────────────

class _RadiusChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadiusChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.12), blurRadius: 6)
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _RequestPreviewCard extends StatelessWidget {
  final RequestEntity request;
  final Color categoryColor;
  final IconData categoryIcon;
  final bool isDark;
  final VoidCallback onClose;
  final VoidCallback onView;

  const _RequestPreviewCard({
    required this.request,
    required this.categoryColor,
    required this.categoryIcon,
    required this.isDark,
    required this.onClose,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, -2))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(categoryIcon, color: categoryColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      request.category.displayName,
                      style: TextStyle(
                          color: categoryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: onClose,
                color: Colors.grey,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            request.description,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _UrgencyBadge(level: request.urgencyLevel),
              const SizedBox(width: 8),
              Text(
                '${request.daysUntilExpiry}d left',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: onView,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  minimumSize: Size.zero,
                ),
                child: const Text('Help', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UrgencyBadge extends StatelessWidget {
  final UrgencyLevel level;
  const _UrgencyBadge({required this.level});

  Color get _color {
    switch (level) {
      case UrgencyLevel.critical:
        return Colors.red;
      case UrgencyLevel.urgent:
        return Colors.orange;
      case UrgencyLevel.normal:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        level.displayName,
        style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w600, color: _color),
      ),
    );
  }
}
