import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/haptic_utils.dart';
import '../../../../core/widgets/confetti_overlay.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../requests/domain/entities/request_entity.dart';
import '../../domain/entities/donation_entity.dart';
import '../providers/donation_provider.dart';

/// Bank Transfer Donation Screen
/// Shows bank details and allows donor to submit proof of transfer
class BankTransferDonationScreen extends StatefulWidget {
  final RequestEntity request;

  const BankTransferDonationScreen({super.key, required this.request});

  @override
  State<BankTransferDonationScreen> createState() =>
      _BankTransferDonationScreenState();
}

class _BankTransferDonationScreenState
    extends State<BankTransferDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();

  int _currentStep = 0;
  XFile? _proofImage;
  bool _hasCopiedIban = false;
  DonationType _selectedDonationType = DonationType.general;

  // Preset amounts
  final List<int> _presetAmounts = [500, 1000, 2000, 5000, 10000];

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _selectPresetAmount(int amount) {
    HapticUtils.lightImpact();
    setState(() {
      _amountController.text = amount.toString();
    });
  }

  Future<void> _copyToClipboard(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    HapticUtils.lightImpact();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label copied!'),
          backgroundColor: AppTheme.successColor,
          duration: const Duration(seconds: 2),
        ),
      );
    }
    if (label.contains('IBAN')) {
      setState(() => _hasCopiedIban = true);
    }
  }

  Future<void> _pickProofImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) {
      HapticUtils.lightImpact();
      setState(() => _proofImage = image);
    }
  }

  Future<void> _submitDonation() async {
    if (!_formKey.currentState!.validate()) return;
    if (_proofImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please upload proof of transfer'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final donationProvider = context.read<DonationProvider>();
    final authProvider = context.read<AuthProvider>();

    // Create donation record
    final donation = await donationProvider.createDonation(
      requestId: widget.request.id,
      donorId: authProvider.user!.id,
      recipientId: widget.request.recipientId,
      amount: double.parse(_amountController.text),
      donationType: _selectedDonationType,
    );

    if (donation == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              donationProvider.errorMessage ?? 'Failed to create donation',
            ),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
      return;
    }

    // Upload proof
    final success = await donationProvider.submitTransferProof(
      donationId: donation.id,
      transactionReference: _referenceController.text,
      imageFile: _proofImage!,
    );

    if (success && mounted) {
      HapticUtils.success();
      ConfettiHelper.celebrate();
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.cardBackgroundDark
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Thank You!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your donation is being verified. We\'ll notify you once confirmed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.infoColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Usually verified within 24 hours',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.infoColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          'Donate via Bank Transfer',
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colors.textPrimary,
      ),
      body: Consumer<DonationProvider>(
        builder: (context, provider, child) {
          return Form(
            key: _formKey,
            child: Stepper(
              currentStep: _currentStep,
              onStepContinue: () {
                if (_currentStep == 0 && _amountController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please enter an amount')),
                  );
                  return;
                }
                if (_currentStep == 1 && !_hasCopiedIban) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please copy the IBAN first')),
                  );
                  return;
                }
                if (_currentStep < 2) {
                  setState(() => _currentStep++);
                } else {
                  _submitDonation();
                }
              },
              onStepCancel: () {
                if (_currentStep > 0) {
                  setState(() => _currentStep--);
                } else {
                  Navigator.of(context).pop();
                }
              },
              controlsBuilder: (context, details) {
                return Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: provider.isLoading
                              ? null
                              : details.onStepContinue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: provider.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(_currentStep == 2 ? 'Submit' : 'Continue'),
                        ),
                      ),
                      if (_currentStep > 0) ...[
                        const SizedBox(width: 12),
                        TextButton(
                          onPressed: details.onStepCancel,
                          child: const Text('Back'),
                        ),
                      ],
                    ],
                  ),
                );
              },
              steps: [
                // Step 1: Amount
                Step(
                  title: Text(
                    'Amount',
                    style: TextStyle(color: colors.textPrimary),
                  ),
                  subtitle: _amountController.text.isNotEmpty
                      ? Text('Rs ${_amountController.text}')
                      : null,
                  isActive: _currentStep >= 0,
                  state: _currentStep > 0
                      ? StepState.complete
                      : StepState.indexed,
                  content: _buildAmountStep(isDark, colors),
                ),
                // Step 2: Bank Details
                Step(
                  title: Text(
                    'Bank Details',
                    style: TextStyle(color: colors.textPrimary),
                  ),
                  subtitle: _hasCopiedIban ? const Text('IBAN copied ✓') : null,
                  isActive: _currentStep >= 1,
                  state: _currentStep > 1
                      ? StepState.complete
                      : StepState.indexed,
                  content: _buildBankDetailsStep(isDark, colors),
                ),
                // Step 3: Upload Proof
                Step(
                  title: Text(
                    'Upload Proof',
                    style: TextStyle(color: colors.textPrimary),
                  ),
                  subtitle: _proofImage != null
                      ? const Text('Image selected ✓')
                      : null,
                  isActive: _currentStep >= 2,
                  state: _proofImage != null
                      ? StepState.complete
                      : StepState.indexed,
                  content: _buildUploadStep(isDark, colors),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAmountStep(bool isDark, dynamic colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How much would you like to donate?',
          style: TextStyle(
            fontSize: 16,
            color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 16),

        // Preset amounts
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _presetAmounts.map((amount) {
            final isSelected = _amountController.text == amount.toString();
            return GestureDetector(
              onTap: () => _selectPresetAmount(amount),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  color: isSelected
                      ? null
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.05)),
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected
                      ? null
                      : Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.black.withValues(alpha: 0.1),
                        ),
                ),
                child: Text(
                  'Rs $amount',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : (isDark
                              ? AppTheme.textPrimaryDark
                              : AppTheme.textPrimary),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // Donation type selector
        Text(
          AppStrings.of(context).donationTypeLabel,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: DonationType.values.map((type) {
            final isSelected = _selectedDonationType == type;
            final isZakat = type == DonationType.zakat;
            final color = isZakat
                ? const Color(0xFFB8860B)
                : AppTheme.primaryColor;

            return GestureDetector(
              onTap: () {
                HapticUtils.lightImpact();
                setState(() => _selectedDonationType = type);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.12)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.04)),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? color
                        : (isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.black.withValues(alpha: 0.1)),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isZakat)
                          Icon(Icons.stars_rounded, size: 14, color: color),
                        if (!isZakat)
                          Icon(Icons.volunteer_activism_rounded,
                              size: 14, color: color),
                        const SizedBox(width: 6),
                        Text(
                          type.displayName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: isSelected
                                ? color
                                : (isDark
                                      ? AppTheme.textPrimaryDark
                                      : AppTheme.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      type.description,
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark
                            ? AppTheme.textMutedDark
                            : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // Custom amount
        TextFormField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Custom Amount',
            prefixText: 'Rs ',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.03),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter an amount';
            }
            final amount = double.tryParse(value);
            if (amount == null || amount <= 0) {
              return 'Please enter a valid amount';
            }
            if (amount < 100) {
              return 'Minimum donation is Rs 100';
            }
            return null;
          },
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildBankDetailsStep(bool isDark, dynamic colors) {
    final account = BankAccountDetails.khidmatAccount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.infoColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.infoColor.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.infoColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Transfer Rs ${_amountController.text} to the account below',
                  style: TextStyle(color: AppTheme.infoColor),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Bank details card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.cardBackgroundDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildBankDetailRow(
                'Bank',
                account.bankName,
                Icons.account_balance,
                isDark,
              ),
              const Divider(height: 24),
              _buildBankDetailRow(
                'Account Title',
                account.accountTitle,
                Icons.person_outline,
                isDark,
                canCopy: true,
              ),
              const Divider(height: 24),
              _buildBankDetailRow(
                'Account Number',
                account.accountNumber,
                Icons.numbers,
                isDark,
                canCopy: true,
              ),
              const Divider(height: 24),
              _buildBankDetailRow(
                'IBAN',
                account.formattedIban,
                Icons.credit_card,
                isDark,
                canCopy: true,
                isIban: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_hasCopiedIban)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppTheme.successColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'IBAN copied! Transfer via your banking app.',
                  style: TextStyle(
                    color: AppTheme.successColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBankDetailRow(
    String label,
    String value,
    IconData icon,
    bool isDark, {
    bool canCopy = false,
    bool isIban = false,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isDark ? AppTheme.textMutedDark : AppTheme.textMuted,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppTheme.textMutedDark : AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: isIban ? 14 : 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: isIban ? 'monospace' : null,
                  color: isDark
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (canCopy)
          IconButton(
            onPressed: () => _copyToClipboard(value.replaceAll(' ', ''), label),
            icon: Icon(
              Icons.copy_rounded,
              size: 20,
              color: AppTheme.primaryColor,
            ),
            tooltip: 'Copy $label',
          ),
      ],
    );
  }

  Widget _buildUploadStep(bool isDark, dynamic colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload a screenshot of your transfer confirmation',
          style: TextStyle(
            fontSize: 16,
            color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 16),

        // Transaction reference
        TextFormField(
          controller: _referenceController,
          decoration: InputDecoration(
            labelText: 'Transaction Reference (optional)',
            hintText: 'e.g. TXN12345678',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.03),
          ),
        ),
        const SizedBox(height: 16),

        // Image picker
        GestureDetector(
          onTap: _pickProofImage,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _proofImage != null
                    ? AppTheme.successColor
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.1)),
                width: _proofImage != null ? 2 : 1,
              ),
            ),
            child: _proofImage != null
                ? Stack(
                    children: [
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 48,
                              color: AppTheme.successColor,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Image selected',
                              style: TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap to change',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.textMutedDark
                                    : AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_upload_outlined,
                        size: 48,
                        color: isDark
                            ? AppTheme.textMutedDark
                            : AppTheme.textMuted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to upload screenshot',
                        style: TextStyle(
                          color: isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'JPG, PNG up to 5MB',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppTheme.textMutedDark
                              : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
