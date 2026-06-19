import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Recipient-facing application: "I want to be marked Zakat-eligible".
/// Writes a doc to `zakat_applications/{userId}` with status=pending and
/// flips the user's `zakatApplicationStatus` to 'pending'. Admin reviews
/// from the admin portal and on approval flips `zakatEligible=true`.
class ZakatApplicationScreen extends StatefulWidget {
  const ZakatApplicationScreen({super.key});

  @override
  State<ZakatApplicationScreen> createState() => _ZakatApplicationScreenState();
}

class _ZakatApplicationScreenState extends State<ZakatApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _incomeCtrl = TextEditingController();
  final _dependentsCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  bool _attest = false;
  bool _submitting = false;

  @override
  void dispose() {
    _incomeCtrl.dispose();
    _dependentsCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_attest) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm the declaration to submit.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final user = context.read<AuthProvider>().user;
      if (user == null) {
        throw Exception('Not signed in.');
      }

      final firestore = FirebaseFirestore.instance;
      final now = FieldValue.serverTimestamp();

      // One application per user — write at deterministic doc id.
      await firestore.collection('zakat_applications').doc(user.id).set({
        'userId': user.id,
        'displayName': user.displayName,
        'email': user.email,
        'cnic': user.cnic,
        'monthlyIncome': int.tryParse(_incomeCtrl.text.trim()) ?? 0,
        'dependents': int.tryParse(_dependentsCtrl.text.trim()) ?? 0,
        'reason': _reasonCtrl.text.trim(),
        'status': 'pending',
        'submittedAt': now,
        'reviewedAt': null,
      });

      // Reflect on the user doc so the home screen can show the badge.
      await firestore.collection('users').doc(user.id).update({
        'zakatApplicationStatus': 'pending',
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Application submitted. Awaiting admin review.'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Submit failed: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final user = context.watch<AuthProvider>().user;
    final status = user?.zakatApplicationStatus;

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Zakat Eligibility'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colors.textPrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (status != null) _statusPill(status, colors),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.stars_rounded,
                          color: Color(0xFFB8860B), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Apply once. An admin reviews your application and if approved, your future requests will be marked Zakat-eligible automatically.',
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _incomeCtrl,
                  keyboardType: TextInputType.number,
                  enabled: status != 'approved',
                  decoration: const InputDecoration(
                    labelText: 'Monthly household income (PKR)',
                    hintText: 'e.g. 25000',
                    prefixIcon: Icon(Icons.payments_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dependentsCtrl,
                  keyboardType: TextInputType.number,
                  enabled: status != 'approved',
                  decoration: const InputDecoration(
                    labelText: 'Number of dependents',
                    hintText: 'e.g. 4',
                    prefixIcon: Icon(Icons.family_restroom_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reasonCtrl,
                  enabled: status != 'approved',
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Why do you need Zakat support?',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Please provide at least 10 characters'
                      : null,
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  value: _attest,
                  onChanged: status == 'approved'
                      ? null
                      : (v) => setState(() => _attest = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    "I declare that the information above is true and that I'm a legitimate candidate for Zakat support under Islamic guidelines.",
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: (_submitting || status == 'approved')
                        ? null
                        : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB8860B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            status == 'pending'
                                ? 'Resubmit application'
                                : status == 'rejected'
                                    ? 'Submit again'
                                    : 'Submit application',
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusPill(String status, AppColors colors) {
    final (color, label, icon) = switch (status) {
      'approved' => (
        Colors.green,
        'Approved — your future requests will be marked Zakat-eligible.',
        Icons.verified_rounded,
      ),
      'pending' => (
        Colors.orange,
        'Pending — admin is reviewing your application.',
        Icons.hourglass_top_rounded,
      ),
      'rejected' => (
        Colors.red,
        'Rejected — you can edit and resubmit below.',
        Icons.cancel_rounded,
      ),
      _ => (Colors.grey, '', Icons.info_outline),
    };
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: colors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
