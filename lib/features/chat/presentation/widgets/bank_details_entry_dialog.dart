import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/pakistan_banks.dart';
import '../../../../core/utils/haptic_utils.dart';

/// Dialog for recipient to enter their bank details
class BankDetailsEntryDialog extends StatefulWidget {
  final Function(
    String bankName,
    String accountTitle,
    String accountNumber,
    String? iban,
  )
  onSubmit;

  const BankDetailsEntryDialog({super.key, required this.onSubmit});

  @override
  State<BankDetailsEntryDialog> createState() => _BankDetailsEntryDialogState();
}

class _BankDetailsEntryDialogState extends State<BankDetailsEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _accountTitleController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ibanController = TextEditingController();

  String? _selectedBank;
  bool _showConfirmation = false;

  @override
  void dispose() {
    _accountTitleController.dispose();
    _accountNumberController.dispose();
    _ibanController.dispose();
    super.dispose();
  }

  void _validateAndShowConfirmation() {
    if (_formKey.currentState!.validate()) {
      HapticUtils.lightImpact();
      setState(() => _showConfirmation = true);
    }
  }

  void _submitDetails() {
    HapticUtils.success();
    widget.onSubmit(
      _selectedBank!,
      _accountTitleController.text.trim(),
      _accountNumberController.text.trim(),
      _ibanController.text.trim().isEmpty ? null : _ibanController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_showConfirmation) {
      return _buildConfirmationView(isDark);
    }

    return _buildEntryForm(isDark);
  }

  Widget _buildEntryForm(bool isDark) {
    return AlertDialog(
      backgroundColor: isDark ? AppTheme.cardBackgroundDark : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.account_balance,
              color: AppTheme.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Your Bank Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter your bank details so the donor can transfer money to you.',
                style: TextStyle(
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Bank dropdown
              DropdownButtonFormField<String>(
                value: _selectedBank,
                decoration: InputDecoration(
                  labelText: 'Select Bank *',
                  prefixIcon: const Icon(Icons.account_balance),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade50,
                ),
                items: PakistanBanks.all.map((bank) {
                  return DropdownMenuItem(
                    value: bank,
                    child: Text(
                      bank,
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedBank = value);
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a bank';
                  }
                  return null;
                },
                isExpanded: true,
                menuMaxHeight: 300,
              ),
              const SizedBox(height: 16),

              // Account title
              TextFormField(
                controller: _accountTitleController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Account Title *',
                  hintText: 'e.g. Muhammad Ali Khan',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade50,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter account title';
                  }
                  if (value.trim().length < 3) {
                    return 'Account title is too short';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Account number
              TextFormField(
                controller: _accountNumberController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Account Number *',
                  hintText: 'e.g. 1234567890123',
                  prefixIcon: const Icon(Icons.numbers),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade50,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter account number';
                  }
                  if (!PakistanBanks.isValidAccountNumber(value)) {
                    return 'Invalid account number format';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // IBAN (optional)
              TextFormField(
                controller: _ibanController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'IBAN (Optional)',
                  hintText: 'e.g. PK36MEZN0099012345678901',
                  prefixIcon: const Icon(Icons.credit_card),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade50,
                  helperText: 'IBAN makes transfers faster and safer',
                ),
                validator: (value) {
                  if (value != null && value.trim().isNotEmpty) {
                    if (!PakistanBanks.isValidIban(value)) {
                      return 'Invalid IBAN format (should be PK + 22 characters)';
                    }
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _validateAndShowConfirmation,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Continue'),
        ),
      ],
    );
  }

  Widget _buildConfirmationView(bool isDark) {
    return AlertDialog(
      backgroundColor: isDark ? AppTheme.cardBackgroundDark : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.warningColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              color: AppTheme.warningColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Confirm Details',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Please verify your bank details are correct. This information will be shared with the donor.',
            style: TextStyle(
              color: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          _buildConfirmRow('Bank', _selectedBank!, isDark),
          _buildConfirmRow(
            'Account Title',
            _accountTitleController.text.trim(),
            isDark,
          ),
          _buildConfirmRow(
            'Account Number',
            _accountNumberController.text.trim(),
            isDark,
          ),
          if (_ibanController.text.trim().isNotEmpty)
            _buildConfirmRow(
              'IBAN',
              PakistanBanks.formatIban(_ibanController.text.trim()),
              isDark,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() => _showConfirmation = false),
          child: const Text('Edit'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            _submitDetails();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.send),
          label: const Text('Send to Donor'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.successColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: isDark ? AppTheme.textMutedDark : AppTheme.textMuted,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
