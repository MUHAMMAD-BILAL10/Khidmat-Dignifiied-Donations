import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../requests/presentation/screens/browse_requests_screen.dart';
import '../../domain/entities/zakat_calculation_entity.dart';
import '../providers/zakat_provider.dart';

class ZakatCalculatorScreen extends StatefulWidget {
  const ZakatCalculatorScreen({super.key});

  @override
  State<ZakatCalculatorScreen> createState() => _ZakatCalculatorScreenState();
}

class _ZakatCalculatorScreenState extends State<ZakatCalculatorScreen> {
  // Asset controllers
  final _cashController = TextEditingController();
  final _goldController = TextEditingController();
  final _silverController = TextEditingController();
  final _businessController = TextEditingController();
  final _investmentsController = TextEditingController();
  final _receivablesController = TextEditingController();

  // Liability controller
  final _debtsController = TextEditingController();

  final _assetsFormKey = GlobalKey<FormState>();
  final _liabilitiesFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ZakatProvider>().reset();
    });
  }

  @override
  void dispose() {
    _cashController.dispose();
    _goldController.dispose();
    _silverController.dispose();
    _businessController.dispose();
    _investmentsController.dispose();
    _receivablesController.dispose();
    _debtsController.dispose();
    super.dispose();
  }

  double _parse(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(',', '')) ?? 0.0;

  void _onAssetsNext(ZakatProvider provider) {
    if (!_assetsFormKey.currentState!.validate()) return;
    provider.updateCashAndBank(_parse(_cashController));
    provider.updateGoldGrams(_parse(_goldController));
    provider.updateSilverGrams(_parse(_silverController));
    provider.updateBusinessInventory(_parse(_businessController));
    provider.updateInvestments(_parse(_investmentsController));
    provider.updateReceivables(_parse(_receivablesController));
    provider.goToStep(ZakatStep.liabilities);
  }

  void _onLiabilitiesNext(ZakatProvider provider) {
    if (!_liabilitiesFormKey.currentState!.validate()) return;
    provider.updateDebts(_parse(_debtsController));
    provider.calculate();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final strings = AppStrings.of(context);

    return Consumer<ZakatProvider>(
      builder: (context, provider, _) {
        return Scaffold(
            backgroundColor: colors.scaffoldBackground,
            appBar: AppBar(
              title: Text(
                strings.zakatCalculator,
                style: TextStyle(color: colors.textPrimary),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: colors.textPrimary,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: () {
                  if (provider.currentStep == ZakatStep.assets) {
                    Navigator.pop(context);
                  } else if (provider.currentStep == ZakatStep.liabilities) {
                    provider.goToStep(ZakatStep.assets);
                  } else {
                    provider.goToStep(ZakatStep.liabilities);
                  }
                },
              ),
            ),
            body: SafeArea(
              child: switch (provider.currentStep) {
                ZakatStep.assets => _buildAssetsStep(provider, colors, strings),
                ZakatStep.liabilities =>
                  _buildLiabilitiesStep(provider, colors, strings),
                ZakatStep.result => _buildResultStep(provider, colors, strings),
              },
            ),
          );
      },
    );
  }

  Widget _buildHeader(AppColors colors, AppStrings strings) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFD700).withValues(alpha: 0.15),
            const Color(0xFFFFA500).withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calculate_rounded,
              color: Color(0xFFB8860B),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.zakatCalculatorTagline,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${strings.nisabLabel}: Rs ${ZakatRates.nisabPKR.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFB8860B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${strings.ratesUpdated} ${ZakatRates.lastUpdated}',
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssetsStep(
    ZakatProvider provider,
    AppColors colors,
    AppStrings strings,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(colors, strings),
          const SizedBox(height: 24),
          _buildStepIndicator(0, colors, strings),
          const SizedBox(height: 20),
          Text(
            strings.zakatAssetsTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.zakatAssetsSubtitle,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
          const SizedBox(height: 20),
          Form(
            key: _assetsFormKey,
            child: Column(
              children: [
                _buildAssetField(
                  controller: _cashController,
                  label: strings.zakatCash,
                  hint: strings.zakatCashHint,
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: Colors.green,
                  colors: colors,
                  suffix: 'PKR',
                ),
                const SizedBox(height: 14),
                _buildAssetField(
                  controller: _goldController,
                  label: strings.zakatGold,
                  hint: strings.zakatGoldHint,
                  icon: Icons.stars_rounded,
                  iconColor: const Color(0xFFFFD700),
                  colors: colors,
                  suffix: 'g',
                  helperText:
                      '${strings.zakatCurrentRate}: Rs ${ZakatRates.goldPricePerGram.toStringAsFixed(0)}/g',
                ),
                const SizedBox(height: 14),
                _buildAssetField(
                  controller: _silverController,
                  label: strings.zakatSilver,
                  hint: strings.zakatSilverHint,
                  icon: Icons.circle_outlined,
                  iconColor: Colors.blueGrey,
                  colors: colors,
                  suffix: 'g',
                  helperText:
                      '${strings.zakatCurrentRate}: Rs ${ZakatRates.silverPricePerGram.toStringAsFixed(0)}/g',
                ),
                const SizedBox(height: 14),
                _buildAssetField(
                  controller: _businessController,
                  label: strings.zakatBusiness,
                  hint: strings.zakatBusinessHint,
                  icon: Icons.storefront_rounded,
                  iconColor: Colors.orange,
                  colors: colors,
                  suffix: 'PKR',
                ),
                const SizedBox(height: 14),
                _buildAssetField(
                  controller: _investmentsController,
                  label: strings.zakatInvestments,
                  hint: strings.zakatInvestmentsHint,
                  icon: Icons.trending_up_rounded,
                  iconColor: Colors.blue,
                  colors: colors,
                  suffix: 'PKR',
                ),
                const SizedBox(height: 14),
                _buildAssetField(
                  controller: _receivablesController,
                  label: strings.zakatReceivables,
                  hint: strings.zakatReceivablesHint,
                  icon: Icons.handshake_rounded,
                  iconColor: Colors.purple,
                  colors: colors,
                  suffix: 'PKR',
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _onAssetsNext(provider),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(strings.continueBtn, style: const TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLiabilitiesStep(
    ZakatProvider provider,
    AppColors colors,
    AppStrings strings,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(colors, strings),
          const SizedBox(height: 24),
          _buildStepIndicator(1, colors, strings),
          const SizedBox(height: 20),
          Text(
            strings.zakatLiabilitiesTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.zakatLiabilitiesSubtitle,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
          const SizedBox(height: 20),
          Form(
            key: _liabilitiesFormKey,
            child: _buildAssetField(
              controller: _debtsController,
              label: strings.zakatDebts,
              hint: strings.zakatDebtsHint,
              icon: Icons.money_off_rounded,
              iconColor: Colors.red,
              colors: colors,
              suffix: 'PKR',
              helperText: strings.zakatDebtsHelper,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _onLiabilitiesNext(provider),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                strings.zakatCalculateBtn,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultStep(
    ZakatProvider provider,
    AppColors colors,
    AppStrings strings,
  ) {
    final result = provider.result!;
    final isObligatory = result.isZakatObligatory;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Result hero card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: isObligatory
                  ? const LinearGradient(
                      colors: [Color(0xFF00B894), Color(0xFF00D9A5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : const LinearGradient(
                      colors: [Color(0xFF74B9FF), Color(0xFF0984E3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: (isObligatory
                          ? AppTheme.primaryColor
                          : Colors.blue)
                      .withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  isObligatory
                      ? Icons.volunteer_activism_rounded
                      : Icons.check_circle_outline_rounded,
                  size: 56,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                Text(
                  isObligatory
                      ? strings.zakatObligatoryTitle
                      : strings.zakatNotObligatoryTitle,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                if (isObligatory) ...[
                  Text(
                    strings.zakatAmountLabel,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Rs ${result.zakatDuePKR.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ] else ...[
                  Text(
                    strings.zakatNotObligatoryDesc,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Breakdown
          Text(
            strings.zakatBreakdown,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildBreakdownCard(colors, strings, result),

          const SizedBox(height: 24),

          if (isObligatory) ...[
            // Browse Zakat-eligible requests CTA
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryColor.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          strings.zakatEligibleCTA,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BrowseRequestsScreen(
                              filterZakatOnly: true,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.search_rounded),
                      label: Text(strings.browseZakatRequests),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Recalculate
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => provider.reset(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(strings.zakatRecalculate),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.isDark
                  ? Colors.grey.shade800
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              strings.zakatDisclaimer,
              style: TextStyle(
                fontSize: 11,
                color: colors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildBreakdownCard(
    AppColors colors,
    AppStrings strings,
    ZakatResultEntity result,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          _breakdownRow(
            strings.zakatTotalAssets,
            'Rs ${result.totalAssets.toStringAsFixed(0)}',
            colors,
            isPositive: true,
          ),
          const Divider(height: 20),
          _breakdownRow(
            strings.zakatTotalDebts,
            '- Rs ${(result.totalAssets - result.netZakatableWealth).toStringAsFixed(0)}',
            colors,
            isPositive: false,
          ),
          const Divider(height: 20),
          _breakdownRow(
            strings.zakatNetWealth,
            'Rs ${result.netZakatableWealth.toStringAsFixed(0)}',
            colors,
            isBold: true,
          ),
          const Divider(height: 20),
          _breakdownRow(
            strings.nisabLabel,
            'Rs ${result.nisabThreshold.toStringAsFixed(0)}',
            colors,
          ),
          if (result.isZakatObligatory) ...[
            const Divider(height: 20),
            _breakdownRow(
              strings.zakatRate,
              '2.5%',
              colors,
            ),
            const Divider(height: 20),
            _breakdownRow(
              strings.zakatDue,
              'Rs ${result.zakatDuePKR.toStringAsFixed(0)}',
              colors,
              isBold: true,
              highlightColor: AppTheme.primaryColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _breakdownRow(
    String label,
    String value,
    AppColors colors, {
    bool isBold = false,
    bool isPositive = false,
    Color? highlightColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: highlightColor ??
                (isBold ? colors.textPrimary : colors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildStepIndicator(int activeStep, AppColors colors, AppStrings strings) {
    final steps = [strings.zakatStepAssets, strings.zakatStepLiabilities];

    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          return Expanded(
            child: Container(
              height: 2,
              color: i ~/ 2 < activeStep
                  ? AppTheme.primaryColor
                  : colors.isDark
                      ? Colors.grey.shade700
                      : Colors.grey.shade300,
            ),
          );
        }
        final stepIndex = i ~/ 2;
        final isActive = stepIndex == activeStep;
        final isDone = stepIndex < activeStep;

        return Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDone || isActive
                    ? AppTheme.primaryColor
                    : colors.isDark
                        ? Colors.grey.shade700
                        : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: isDone
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : Text(
                        '${stepIndex + 1}',
                        style: TextStyle(
                          color: isActive ? Colors.white : colors.textMuted,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              steps[stepIndex],
              style: TextStyle(
                fontSize: 10,
                color: isActive ? AppTheme.primaryColor : colors.textMuted,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildAssetField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color iconColor,
    required AppColors colors,
    required String suffix,
    String? helperText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        prefixIcon: Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        suffixText: suffix,
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colors.isDark ? Colors.grey.shade700 : Colors.grey.shade300,
          ),
        ),
      ),
      validator: (v) {
        if (v != null && v.isNotEmpty) {
          final val = double.tryParse(v.replaceAll(',', ''));
          if (val == null || val < 0) return 'Enter a valid amount';
        }
        return null;
      },
    );
  }
}
