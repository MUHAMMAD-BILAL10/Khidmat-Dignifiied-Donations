import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptic_utils.dart';

/// Bank Details Card - shows recipient's bank details for donor to copy
class BankDetailsCard extends StatefulWidget {
  final bool isMe;
  final String bankName;
  final String accountTitle;
  final String accountNumber;
  final String? iban;

  const BankDetailsCard({
    super.key,
    this.isMe = false,
    required this.bankName,
    required this.accountTitle,
    required this.accountNumber,
    this.iban,
  });

  @override
  State<BankDetailsCard> createState() => _BankDetailsCardState();
}

class _BankDetailsCardState extends State<BankDetailsCard> {
  bool _copiedIban = false;
  bool _copiedAccount = false;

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
      setState(() {
        if (label.contains('IBAN')) _copiedIban = true;
        if (label.contains('Account')) _copiedAccount = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 280,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.successColor.withValues(alpha: 0.15),
            AppTheme.primaryColor.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.successColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.account_balance,
                  color: AppTheme.successColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isMe ? 'My Bank Details' : 'Bank Details Shared',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      widget.isMe
                          ? 'Sent to donor for transfer'
                          : 'Tap to copy for transfer',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.successColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bank details
          _buildDetailRow(
            'Bank',
            widget.bankName,
            Icons.account_balance,
            isDark,
          ),
          const SizedBox(height: 10),
          _buildDetailRow(
            'Account Title',
            widget.accountTitle,
            Icons.person,
            isDark,
          ),
          const SizedBox(height: 10),
          _buildDetailRow(
            'Account Number',
            widget.accountNumber,
            Icons.numbers,
            isDark,
            canCopy: !widget.isMe,
            isCopied: _copiedAccount,
            onCopy: () =>
                _copyToClipboard(widget.accountNumber, 'Account Number'),
          ),
          if (widget.iban != null && widget.iban!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildDetailRow(
              'IBAN',
              widget.iban!,
              Icons.credit_card,
              isDark,
              canCopy: !widget.isMe,
              isCopied: _copiedIban,
              isIban: true,
              onCopy: () =>
                  _copyToClipboard(widget.iban!.replaceAll(' ', ''), 'IBAN'),
            ),
          ],

          // Copy all button for donor
          if (!widget.isMe) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final details =
                      '''
Bank: ${widget.bankName}
Account Title: ${widget.accountTitle}
Account Number: ${widget.accountNumber}
${widget.iban != null ? 'IBAN: ${widget.iban}' : ''}''';
                  _copyToClipboard(details.trim(), 'All Details');
                },
                icon: const Icon(Icons.copy_all, size: 18),
                label: const Text('Copy All Details'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon,
    bool isDark, {
    bool canCopy = false,
    bool isCopied = false,
    bool isIban = false,
    VoidCallback? onCopy,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: isDark ? AppTheme.textMutedDark : AppTheme.textMuted,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? AppTheme.textMutedDark : AppTheme.textMuted,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: isIban ? 12 : 13,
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
          GestureDetector(
            onTap: onCopy,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isCopied
                    ? AppTheme.successColor.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                isCopied ? Icons.check : Icons.copy,
                size: 16,
                color: isCopied ? AppTheme.successColor : AppTheme.primaryColor,
              ),
            ),
          ),
      ],
    );
  }
}
