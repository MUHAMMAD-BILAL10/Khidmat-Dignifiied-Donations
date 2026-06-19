import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/blood_bank_provider.dart';
import '../../domain/entities/blood_donor_entity.dart';
import '../../domain/entities/blood_bank_entity.dart';
import 'register_donor_screen.dart';

class BloodBankHubScreen extends StatefulWidget {
  const BloodBankHubScreen({super.key});

  @override
  State<BloodBankHubScreen> createState() => _BloodBankHubScreenState();
}

class _BloodBankHubScreenState extends State<BloodBankHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<BloodBankProvider>().initialize(userId);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppTheme.scaffoldBackgroundDark
          : AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.bloodtype_rounded, size: 22),
            SizedBox(width: 8),
            Text('Blood Bank', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.people_rounded, size: 18), text: 'Donors'),
            Tab(
                icon: Icon(Icons.local_hospital_rounded, size: 18),
                text: 'Blood Banks'),
          ],
        ),
      ),
      body: Column(
        children: [
          Consumer<BloodBankProvider>(
            builder: (_, provider, __) =>
                _buildDonorStatusBanner(provider, isDark),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                _DonorsTab(),
                _BloodBanksTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonorStatusBanner(BloodBankProvider provider, bool isDark) {
    if (provider.isRegisteredAsDonor) {
      final donor = provider.myDonorProfile!;
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardBackgroundDark : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE53935).withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE53935).withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            _BloodTypeBadge(bloodType: donor.bloodType, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    donor.displayName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  Text(
                    '${donor.city}  ·  ${donor.donationCount} donation${donor.donationCount != 1 ? 's' : ''}',
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  donor.isAvailable ? 'Available' : 'Unavailable',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: donor.isAvailable
                        ? const Color(0xFF4CAF50)
                        : Colors.grey,
                  ),
                ),
                Switch(
                  value: donor.isAvailable,
                  activeColor: const Color(0xFFE53935),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (_) async {
                    await provider.toggleMyAvailability();
                  },
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.volunteer_activism_rounded,
              color: Colors.white, size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Become a Donor',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                Text('Register to appear in the donor registry',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const RegisterDonorScreen()),
            ),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFE53935),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Register',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// ─── Donors Tab ──────────────────────────────────────────────────────────────

class _DonorsTab extends StatelessWidget {
  const _DonorsTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Consumer<BloodBankProvider>(
          builder: (_, provider, __) => _FiltersRow(
            selectedBloodType: provider.selectedBloodType,
            selectedCity: provider.selectedCity,
            onBloodTypeChanged: provider.setFilterBloodType,
            onCityChanged: provider.setFilterCity,
          ),
        ),
        Expanded(
          child: Consumer<BloodBankProvider>(
            builder: (_, provider, __) {
              if (provider.state == BloodBankState.loading &&
                  provider.donors.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (provider.donors.isEmpty) {
                return _EmptyState(
                  icon: Icons.people_outline,
                  message: provider.selectedBloodType != null
                      ? 'No ${provider.selectedBloodType} donors in ${provider.selectedCity ?? 'your area'} right now'
                      : 'No available donors found',
                  sub: 'Be the first to register!',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: provider.donors.length,
                itemBuilder: (_, i) =>
                    _DonorCard(donor: provider.donors[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Blood Banks Tab ──────────────────────────────────────────────────────────

class _BloodBanksTab extends StatelessWidget {
  const _BloodBanksTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Consumer<BloodBankProvider>(
          builder: (_, provider, __) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _CityDropdown(
              selectedCity: provider.selectedCity,
              onChanged: provider.setFilterCity,
            ),
          ),
        ),
        Expanded(
          child: Consumer<BloodBankProvider>(
            builder: (_, provider, __) {
              if (provider.state == BloodBankState.loading && provider.bloodBanks.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (provider.bloodBanks.isEmpty) {
                return _EmptyState(
                  icon: Icons.local_hospital_outlined,
                  message: provider.selectedCity != null 
                      ? 'No blood banks found in ${provider.selectedCity}'
                      : 'No blood banks available',
                  sub: 'Try selecting a different city',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                itemCount: provider.bloodBanks.length,
                itemBuilder: (_, i) =>
                    _BloodBankCard(bank: provider.bloodBanks[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Shared Filter Row ────────────────────────────────────────────────────────

class _FiltersRow extends StatelessWidget {
  final String? selectedBloodType;
  final String? selectedCity;
  final ValueChanged<String?> onBloodTypeChanged;
  final ValueChanged<String?> onCityChanged;

  const _FiltersRow({
    required this.selectedBloodType,
    required this.selectedCity,
    required this.onBloodTypeChanged,
    required this.onCityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Blood type filter chips
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            children: [
              _typeChip(context, null, 'All'),
              ...kBloodTypes.map((t) => _typeChip(context, t, t)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _CityDropdown(
              selectedCity: selectedCity, onChanged: onCityChanged),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _typeChip(BuildContext context, String? value, String label) {
    final selected = selectedBloodType == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: const Color(0xFFE53935),
        labelStyle: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
        onSelected: (_) => onBloodTypeChanged(selected ? null : value),
      ),
    );
  }
}

class _CityDropdown extends StatelessWidget {
  final String? selectedCity;
  final ValueChanged<String?> onChanged;

  const _CityDropdown({required this.selectedCity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: selectedCity,
          hint: const Text('All cities', style: TextStyle(fontSize: 13)),
          items: [
            const DropdownMenuItem<String>(
                value: null, child: Text('All cities')),
            ...kPakistaniCities.map((c) => DropdownMenuItem(
                value: c, child: Text(c, style: const TextStyle(fontSize: 13)))),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─── Donor Card ───────────────────────────────────────────────────────────────

class _DonorCard extends StatefulWidget {
  final BloodDonorEntity donor;

  const _DonorCard({required this.donor});

  @override
  State<_DonorCard> createState() => _DonorCardState();
}

class _DonorCardState extends State<_DonorCard> {
  bool _phoneRevealed = false;

  void _copyPhone(String phone) {
    Clipboard.setData(ClipboardData(text: phone));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Number copied: $phone'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final donor = widget.donor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _BloodTypeBadge(bloodType: donor.bloodType, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donor.displayName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 13, color: Colors.grey.shade500),
                        const SizedBox(width: 2),
                        Text(donor.city,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500)),
                        const SizedBox(width: 10),
                        Icon(Icons.favorite_rounded,
                            size: 13, color: Colors.grey.shade500),
                        const SizedBox(width: 2),
                        Text('${donor.donationCount} donation${donor.donationCount != 1 ? 's' : ''}',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500)),
                      ],
                    ),
                  ],
                ),
              ),
              _AvailabilityChip(canDonate: donor.canDonateNow),
            ],
          ),
          if (donor.contactPhone != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.phone_outlined,
                    size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 6),
                Expanded(
                  child: _phoneRevealed
                      ? Text(
                          donor.contactPhone!,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500),
                        )
                      : Text(
                          '•••• •••• ••••',
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade400),
                        ),
                ),
                TextButton.icon(
                  onPressed: () {
                    if (!_phoneRevealed) {
                      setState(() => _phoneRevealed = true);
                    } else {
                      _copyPhone(donor.contactPhone!);
                    }
                  },
                  icon: Icon(
                    _phoneRevealed ? Icons.copy_rounded : Icons.visibility_outlined,
                    size: 14,
                  ),
                  label: Text(
                    _phoneRevealed ? 'Copy' : 'Show',
                    style: const TextStyle(fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE53935),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                  ),
                ),
              ],
            ),
          ],
          if (donor.lastDonationDate != null) ...[
            const SizedBox(height: 6),
            Text(
              'Last donated ${donor.daysSinceLastDonation} day${donor.daysSinceLastDonation != 1 ? 's' : ''} ago',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Blood Bank Card ──────────────────────────────────────────────────────────

class _BloodBankCard extends StatefulWidget {
  final BloodBankEntity bank;

  const _BloodBankCard({required this.bank});

  @override
  State<_BloodBankCard> createState() => _BloodBankCardState();
}

class _BloodBankCardState extends State<_BloodBankCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bank = widget.bank;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardBackgroundDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.local_hospital_rounded,
                          color: Color(0xFFE53935), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  bank.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                ),
                              ),
                              if (bank.isVerified)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4CAF50)
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    '✓ Verified',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF4CAF50),
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 12, color: Colors.grey.shade500),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  bank.address,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _InfoChip(
                        icon: Icons.access_time_rounded,
                        label: bank.operatingHours),
                    const SizedBox(width: 8),
                    _ContactButton(phone: bank.phone),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Row(
                        children: [
                          Text(
                            '${bank.totalUnits} units',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE53935)),
                          ),
                          Icon(
                            _expanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            color: const Color(0xFFE53935),
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Blood Availability',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  _BloodAvailabilityGrid(bank: bank),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BloodAvailabilityGrid extends StatelessWidget {
  final BloodBankEntity bank;

  const _BloodAvailabilityGrid({required this.bank});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 1.3,
      children: kBloodTypes.map((type) {
        final units = bank.unitsFor(type);
        final hasStock = units > 0;
        return Container(
          decoration: BoxDecoration(
            color: hasStock
                ? const Color(0xFFE53935).withValues(alpha: 0.08)
                : Colors.grey.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: hasStock
                  ? const Color(0xFFE53935).withValues(alpha: 0.25)
                  : Colors.grey.withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                type,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: hasStock
                      ? const Color(0xFFE53935)
                      : Colors.grey.shade400,
                ),
              ),
              Text(
                '$units',
                style: TextStyle(
                  fontSize: 11,
                  color: hasStock ? Colors.black87 : Colors.grey.shade400,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─── Shared Small Widgets ─────────────────────────────────────────────────────

class _BloodTypeBadge extends StatelessWidget {
  final String bloodType;
  final double size;

  const _BloodTypeBadge({required this.bloodType, required this.size});

  Color get _color {
    switch (bloodType) {
      case 'O-':
        return const Color(0xFFB71C1C);
      case 'O+':
        return const Color(0xFFD32F2F);
      case 'A-':
        return const Color(0xFFE53935);
      case 'A+':
        return const Color(0xFFEF5350);
      case 'B-':
        return const Color(0xFF6A1B9A);
      case 'B+':
        return const Color(0xFF8E24AA);
      case 'AB-':
        return const Color(0xFF1565C0);
      case 'AB+':
        return const Color(0xFF1976D2);
      default:
        return const Color(0xFFE53935);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Center(
        child: Text(
          bloodType,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.28,
          ),
        ),
      ),
    );
  }
}

class _AvailabilityChip extends StatelessWidget {
  final bool canDonate;

  const _AvailabilityChip({required this.canDonate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: canDonate
            ? const Color(0xFF4CAF50).withValues(alpha: 0.1)
            : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        canDonate ? 'Available' : 'Resting',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: canDonate ? const Color(0xFF4CAF50) : Colors.grey,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.grey.shade500),
        const SizedBox(width: 3),
        Text(label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
      ],
    );
  }
}

class _ContactButton extends StatefulWidget {
  final String phone;

  const _ContactButton({required this.phone});

  @override
  State<_ContactButton> createState() => _ContactButtonState();
}

class _ContactButtonState extends State<_ContactButton> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!_revealed) {
          setState(() => _revealed = true);
        } else {
          Clipboard.setData(ClipboardData(text: widget.phone));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Copied: ${widget.phone}'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFE53935).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.phone_rounded, size: 12, color: Color(0xFFE53935)),
            const SizedBox(width: 3),
            Text(
              _revealed ? widget.phone : 'Call',
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFE53935),
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String sub;

  const _EmptyState(
      {required this.icon, required this.message, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 6),
            Text(sub,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
          ],
        ),
      ),
    );
  }
}
