import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/blood_bank_provider.dart';
import '../../domain/entities/blood_donor_entity.dart';

class RegisterDonorScreen extends StatefulWidget {
  const RegisterDonorScreen({super.key});

  @override
  State<RegisterDonorScreen> createState() => _RegisterDonorScreenState();
}

class _RegisterDonorScreenState extends State<RegisterDonorScreen> {
  final _phoneController = TextEditingController();
  String? _selectedBloodType;
  String? _selectedCity;
  bool _sharePhone = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill blood type from user profile if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user?.bloodType != null) {
        setState(() => _selectedBloodType = user!.bloodType);
      }
      if (user?.phone != null) {
        _phoneController.text = user!.phone!;
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedBloodType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your blood type')),
      );
      return;
    }
    if (_selectedCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your city')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;

    final success = await context.read<BloodBankProvider>().registerAsDonor(
          userId: userId,
          bloodType: _selectedBloodType!,
          city: _selectedCity!,
          contactPhone: _sharePhone && _phoneController.text.trim().isNotEmpty
              ? _phoneController.text.trim()
              : null,
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You are now registered as a blood donor!'),
          backgroundColor: Color(0xFFE53935),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              context.read<BloodBankProvider>().errorMessage ?? 'Registration failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
        title: const Text('Register as Blood Donor'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroCard(),
            const SizedBox(height: 28),
            _buildSectionTitle('Blood Type *'),
            const SizedBox(height: 12),
            _buildBloodTypeGrid(),
            const SizedBox(height: 24),
            _buildSectionTitle('Your City *'),
            const SizedBox(height: 12),
            _buildCityDropdown(isDark),
            const SizedBox(height: 24),
            _buildSectionTitle('Contact Phone (Optional)'),
            const SizedBox(height: 12),
            _buildPhoneSection(isDark),
            const SizedBox(height: 24),
            _buildDisclaimerCard(),
            const SizedBox(height: 32),
            _buildSubmitButton(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child:
                const Icon(Icons.bloodtype_rounded, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Save Lives',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'One donation can save up to 3 lives. Register to be found by those in need.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildBloodTypeGrid() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: kBloodTypes.map((type) {
        final selected = _selectedBloodType == type;
        return GestureDetector(
          onTap: () => setState(() => _selectedBloodType = type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 68,
            height: 52,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFE53935) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? const Color(0xFFE53935)
                    : Colors.grey.withValues(alpha: 0.3),
                width: selected ? 2 : 1,
              ),
            ),
            child: Center(
              child: Text(
                type,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : Colors.grey.shade600,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCityDropdown(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.cardBackgroundDark
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.3),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: _selectedCity,
          hint: const Text('Select city'),
          items: kPakistaniCities
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (v) => setState(() => _selectedCity = v),
        ),
      ),
    );
  }

  Widget _buildPhoneSection(bool isDark) {
    return Column(
      children: [
        Row(
          children: [
            Switch(
              value: _sharePhone,
              activeColor: const Color(0xFFE53935),
              onChanged: (v) => setState(() => _sharePhone = v),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Share my phone number so people can contact me directly',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
        if (_sharePhone) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: '03XX-XXXXXXX',
              prefixIcon: const Icon(Icons.phone_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE53935).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE53935).withValues(alpha: 0.2),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Color(0xFFE53935), size: 18),
              SizedBox(width: 8),
              Text(
                'Medical Guidelines',
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: Color(0xFFE53935)),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '• Minimum age: 18 years\n'
            '• Weight: at least 50 kg\n'
            '• Interval between donations: 90 days\n'
            '• You should be in good health on the day of donation',
            style: TextStyle(fontSize: 12, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE53935),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isSubmitting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Text(
                'Register as Donor',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }
}
