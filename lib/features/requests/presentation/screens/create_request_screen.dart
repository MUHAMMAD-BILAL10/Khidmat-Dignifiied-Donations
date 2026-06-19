import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../core/localization/app_strings.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/request_entity.dart';
import '../providers/request_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/eligibility_dialog.dart';

/// Premium Create Request Screen with 4-step Stepper
/// Step 1: Select Category
/// Step 2: Details & Story
/// Step 3: Upload Proof (placeholder)
/// Step 3: Upload Proof (placeholder)
class CreateRequestScreen extends StatefulWidget {
  final String recipientId;
  final DateTime? lastAidReceivedDate;

  const CreateRequestScreen({
    super.key,
    required this.recipientId,
    this.lastAidReceivedDate,
  });

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Image picker
  final ImagePicker _imagePicker = ImagePicker();
  final List<XFile> _selectedImages = [];
  final Map<String, Uint8List> _imageBytes = {};

  // Location state (UI display only — actual values stored in provider)
  bool _isGettingLocation = false;
  String? _locationLabel;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();

    // Check eligibility on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialEligibility();
    });
  }

  Future<void> _checkInitialEligibility() async {
    final provider = context.read<RequestProvider>();
    final isEligible = await provider.checkEligibility(
      widget.recipientId,
      widget.lastAidReceivedDate,
    );

    if (!isEligible && mounted) {
      EligibilityDialog.show(
        context,
        nextEligibleDate: provider.nextEligibleDate!,
        daysRemaining: provider.daysUntilEligible,
      );
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onStepContinue() {
    if (_currentStep == 1 && !_formKey.currentState!.validate()) {
      return;
    }

    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else {
      _submitRequest();
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _submitRequest() async {
    final provider = context.read<RequestProvider>();
    final authProvider = context.read<AuthProvider>();

    provider.setTitle(_titleController.text);
    provider.setDescription(_descriptionController.text);
    // Zakat flag now comes from the user's admin-approved profile, not
    // from a per-request toggle.
    provider.setZakatEligible(authProvider.user?.zakatEligible ?? false);

    try {
      await provider.submitRequest(
        recipientId: widget.recipientId,
        lastAidDate: widget.lastAidReceivedDate,
      );

      if (provider.state == RequestState.success && mounted) {
        _showSuccessDialog();
      }
    } catch (e) {
      if (provider.nextEligibleDate != null && mounted) {
        EligibilityDialog.show(
          context,
          nextEligibleDate: provider.nextEligibleDate!,
          daysRemaining: provider.daysUntilEligible,
        );
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppStrings.of(context).requestSubmitted,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.of(context).requestSubmittedDesc,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    },
                    child: Text(AppStrings.of(context).done),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.of(context).createRequest,
          style: TextStyle(color: colors.textPrimary),
        ),
        foregroundColor: colors.textPrimary,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Theme(
          // Wrap Stepper in Theme to customize its controls color in dark mode
          data: Theme.of(context).copyWith(
            canvasColor: colors.scaffoldBackground,
            colorScheme: Theme.of(context).colorScheme.copyWith(
              onSurface: colors.textPrimary, // Text color for stepper steps
            ),
          ),
          child: Consumer<RequestProvider>(
            builder: (context, provider, child) {
              if (!provider.isEligible) {
                return _buildNotEligibleView(provider, colors);
              }

              return Stepper(
                currentStep: _currentStep,
                onStepContinue: _onStepContinue,
                onStepCancel: _onStepCancel,
                type: StepperType.vertical,
                physics: const BouncingScrollPhysics(),
                controlsBuilder: (context, details) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: provider.state == RequestState.loading
                                ? null
                                : details.onStepContinue,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: provider.state == RequestState.loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _currentStep == 2
                                        ? AppStrings.of(context).submitRequest
                                        : AppStrings.of(context).continueBtn,
                                  ),
                          ),
                        ),
                        if (_currentStep > 0) ...[
                          const SizedBox(width: 12),
                          TextButton(
                            onPressed: details.onStepCancel,
                            child: Text(AppStrings.of(context).back),
                          ),
                        ],
                      ],
                    ),
                  );
                },
                steps: [
                  _buildCategoryStep(provider),
                  _buildDetailsStep(provider),
                  _buildProofStep(provider),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNotEligibleView(RequestProvider provider, AppColors colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.access_time_rounded,
                size: 50,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.of(context).notEligible,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${AppStrings.of(context).eligibleIn} ${provider.daysUntilEligible} ${AppStrings.of(context).days}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: colors.textSecondary),
            ),
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.of(context).goBack),
            ),
          ],
        ),
      ),
    );
  }

  Step _buildCategoryStep(RequestProvider provider) {
    return Step(
      title: Text(AppStrings.of(context).stepCategory),
      subtitle: Text(AppStrings.of(context).stepCategoryDesc),
      isActive: _currentStep >= 0,
      state: _currentStep > 0 ? StepState.complete : StepState.indexed,
      content: Column(
        children: [
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.85,
            children: RequestCategory.values.map((category) {
              return CategoryCard(
                category: category,
                title: _getCategoryTitle(context, category),
                isSelected: provider.selectedCategory == category,
                onTap: () => provider.setCategory(category),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Step _buildDetailsStep(RequestProvider provider) {
    final colors = AppTheme.of(context);

    return Step(
      title: Text(AppStrings.of(context).stepDetails),
      subtitle: Text(AppStrings.of(context).stepDetailsDesc),
      isActive: _currentStep >= 1,
      state: _currentStep > 1 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: AppStrings.of(context).reqTitle,
                hintText: AppStrings.of(context).reqTitleHint,
                prefixIcon: const Icon(Icons.title_rounded),
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return AppStrings.of(context).reqTitleError;
                }
                if (value.trim().length < 10) {
                  return AppStrings.of(context).reqTitleShortError;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: AppStrings.of(context).reqDesc,
                hintText: AppStrings.of(context).reqDescHint,
                alignLabelWithHint: true,
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(bottom: 80),
                  child: Icon(Icons.edit_note_rounded),
                ),
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return AppStrings.of(context).reqDescError;
                }
                if (value.trim().length < 50) {
                  return AppStrings.of(context).reqDescShortError;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Urgency selector
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.isDark
                      ? Colors.grey.shade700
                      : Colors.grey.shade300,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.of(context).urgencyLevel,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Custom row of 3 chip-style buttons. Replaces SegmentedButton
                  // because it overflows on narrower phones with icon + label.
                  Row(
                    children: UrgencyLevel.values.map((level) {
                      final selected = provider.urgencyLevel == level;
                      final color = level == UrgencyLevel.critical
                          ? Colors.red
                          : level == UrgencyLevel.urgent
                              ? Colors.orange
                              : Colors.blue;
                      final icon = level == UrgencyLevel.critical
                          ? Icons.priority_high
                          : level == UrgencyLevel.urgent
                              ? Icons.warning_rounded
                              : Icons.schedule;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: level == UrgencyLevel.critical ? 0 : 8,
                          ),
                          child: GestureDetector(
                            onTap: () => provider.setUrgencyLevel(level),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? color.withValues(alpha: 0.15)
                                    : (colors.isDark
                                        ? Colors.grey.shade800
                                        : Colors.grey.shade100),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? color
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    icon,
                                    size: 18,
                                    color: selected
                                        ? color
                                        : colors.textSecondary,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _getUrgencyTitle(context, level),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? color
                                          : colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            // Zakat eligibility is no longer self-selected. It's derived from
            // the recipient's user profile, populated via the admin-approved
            // Zakat eligibility application (see ZakatApplicationScreen).
            // Blood donation specific fields
            if (provider.selectedCategory == RequestCategory.blood) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.isDark
                      ? Colors.red.shade900.withOpacity(0.3)
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.isDark
                        ? Colors.red.shade700
                        : Colors.red.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.bloodtype_rounded,
                          color: Colors.red.shade700,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.of(context).bloodDetails,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Blood Type Dropdown
                    DropdownButtonFormField<String>(
                      value: provider.bloodTypeRequired,
                      decoration: InputDecoration(
                        labelText: AppStrings.of(context).bloodTypeRequired,
                        prefixIcon: Icon(
                          Icons.water_drop_rounded,
                          color: Colors.red.shade400,
                        ),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        provider.setBloodTypeRequired(value);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a blood type';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Blood Units Selector
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.of(context).unitsRequired,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.red.shade700,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colors.isDark
                                  ? Colors.red.shade700
                                  : Colors.red.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: provider.bloodUnitsRequired > 1
                                    ? () => provider.setBloodUnitsRequired(
                                        provider.bloodUnitsRequired - 1,
                                      )
                                    : null,
                                icon: const Icon(Icons.remove),
                                color: Colors.red,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  '${provider.bloodUnitsRequired}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: provider.bloodUnitsRequired < 10
                                    ? () => provider.setBloodUnitsRequired(
                                        provider.bloodUnitsRequired + 1,
                                      )
                                    : null,
                                icon: const Icon(Icons.add),
                                color: Colors.red,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.of(context).bloodUnitInfo,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade400,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            _buildLocationPicker(provider),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLocation() async {
    final provider = context.read<RequestProvider>();

    if (provider.hasLocation) {
      provider.clearLocation();
      setState(() => _locationLabel = null);
      return;
    }

    setState(() => _isGettingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'Location permission denied. Enable in settings.'),
                backgroundColor: Colors.red),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      String label =
          '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      try {
        final placemarks = await placemarkFromCoordinates(
            position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final parts = [p.subLocality, p.locality]
              .where((s) => s != null && s.isNotEmpty)
              .toList();
          if (parts.isNotEmpty) label = parts.join(', ');
        }
      } catch (_) {}

      if (!mounted) return;
      provider.setLocation(position.latitude, position.longitude);
      setState(() => _locationLabel = label);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Could not get location: $e'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Widget _buildLocationPicker(RequestProvider provider) {
    final colors = AppTheme.of(context);
    final hasLocation = provider.hasLocation;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasLocation
            ? Colors.green.withValues(alpha: 0.06)
            : colors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasLocation
              ? Colors.green.withValues(alpha: 0.3)
              : (colors.isDark
                  ? Colors.grey.shade700
                  : Colors.grey.shade300),
        ),
      ),
      child: Row(
        children: [
          Icon(
            hasLocation ? Icons.location_on_rounded : Icons.location_off_rounded,
            color: hasLocation ? Colors.green : Colors.grey,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Location (Optional)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  hasLocation
                      ? (_locationLabel ?? 'Location added')
                      : 'Helps donors find you on the map',
                  style: TextStyle(
                    fontSize: 11,
                    color: hasLocation ? Colors.green : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (_isGettingLocation)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            TextButton(
              onPressed: _pickLocation,
              style: TextButton.styleFrom(
                foregroundColor:
                    hasLocation ? Colors.red : AppTheme.primaryColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
              child: Text(
                hasLocation ? 'Remove' : 'Add',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickImages() async {
    if (_selectedImages.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Maximum 3 images allowed'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (images.isNotEmpty) {
        final int remaining = 3 - _selectedImages.length;
        final List<XFile> toAdd = images.take(remaining).toList();

        for (final image in toAdd) {
          final bytes = await image.readAsBytes();
          _imageBytes[image.path] = bytes;
          _selectedImages.add(image);
        }

        setState(() {});

        if (images.length > remaining) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Only $remaining more image(s) were added (max 3)'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking images: $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.errorColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      final removed = _selectedImages.removeAt(index);
      _imageBytes.remove(removed.path);
    });
  }

  Step _buildProofStep(RequestProvider provider) {
    final colors = AppTheme.of(context);

    return Step(
      title: Text(AppStrings.of(context).stepProof),
      subtitle: Text(AppStrings.of(context).stepProofDesc),
      isActive: _currentStep >= 2,
      state: _currentStep > 2 ? StepState.complete : StepState.indexed,
      content: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colors.isDark
                    ? Colors.grey.shade700
                    : Colors.grey.shade300,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_upload_rounded,
                    size: 32,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.of(context).uploadProofTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.of(context).uploadProofSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
                const SizedBox(height: 16),

                // Selected images preview
                if (_selectedImages.isNotEmpty) ...[
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedImages.length,
                      itemBuilder: (context, index) {
                        final bytes = _imageBytes[_selectedImages[index].path];
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: bytes != null
                                    ? Image.memory(
                                        bytes,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 100,
                                        height: 100,
                                        color: Colors.grey.shade200,
                                        child: const Icon(Icons.image),
                                      ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${_selectedImages.length}/3 ${AppStrings.of(context).imagesSelected}',
                    style: TextStyle(fontSize: 12, color: colors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                ],

                // Add images button
                OutlinedButton.icon(
                  onPressed: _selectedImages.length < 3 ? _pickImages : null,
                  icon: const Icon(Icons.add_photo_alternate_rounded),
                  label: Text(
                    _selectedImages.isEmpty
                        ? AppStrings.of(context).chooseImages
                        : AppStrings.of(context).addMore,
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.isDark
                  ? Colors.blue.shade900.withOpacity(0.3)
                  : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: colors.isDark
                      ? Colors.blue.shade300
                      : Colors.blue.shade600,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.of(context).optionalStepInfo,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.isDark
                          ? Colors.blue.shade200
                          : Colors.blue.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryTitle(BuildContext context, RequestCategory category) {
    switch (category) {
      case RequestCategory.money:
        return AppStrings.of(context).catMoney;
      case RequestCategory.groceries:
        return AppStrings.of(context).catGroceries;
      case RequestCategory.clothes:
        return AppStrings.of(context).catClothes;
      case RequestCategory.household:
        return AppStrings.of(context).catHousehold;
      case RequestCategory.blood:
        return AppStrings.of(context).catBlood;
      case RequestCategory.wedding:
        return 'Wedding';
      case RequestCategory.funeral:
        return 'Funeral';
    }
  }

  String _getUrgencyTitle(BuildContext context, UrgencyLevel level) {
    switch (level) {
      case UrgencyLevel.normal:
        return AppStrings.of(context).urgencyNormal;
      case UrgencyLevel.urgent:
        return AppStrings.of(context).urgencyUrgent;
      case UrgencyLevel.critical:
        return AppStrings.of(context).urgencyCritical;
    }
  }
}
