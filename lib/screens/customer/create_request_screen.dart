import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_request_model.dart';
import '../../constants/app_constants.dart';
import '../../utils/app_utils.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();
  ApplianceType? _selectedAppliance;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (_formKey.currentState!.validate() && _selectedAppliance != null) {
      setState(() => _isSubmitting = true);

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final serviceProvider =
          Provider.of<ServiceProvider>(context, listen: false);
      final user = authProvider.currentUser!;

      final success = await serviceProvider.createRequest(
        customerId: user.id,
        customerName: user.name,
        customerPhone: AppUtils.sanitizeInput(_phoneController.text.trim()),
        applianceType: _selectedAppliance!,
        address: AppUtils.sanitizeInput(_addressController.text.trim()),
        description: AppUtils.sanitizeInput(_descriptionController.text.trim()),
      );

      setState(() => _isSubmitting = false);

      if (mounted) {
        if (success) {
          AppUtils.showSuccessSnackBar(
            context,
            AppConstants.requestCreatedSuccess,
          );
          Navigator.pop(context);
        } else {
          AppUtils.showErrorSnackBar(
            context,
            AppConstants.errorOccurred,
          );
        }
      }
    } else if (_selectedAppliance == null) {
      AppUtils.showErrorSnackBar(
        context,
        'Please select an appliance type',
      );
    }
  }

  IconData _getApplianceIcon(ApplianceType type) {
    switch (type) {
      case ApplianceType.washingMachine:
        return Icons.local_laundry_service;
      case ApplianceType.refrigerator:
        return Icons.kitchen;
      case ApplianceType.airConditioner:
        return Icons.ac_unit;
      case ApplianceType.microwave:
        return Icons.microwave;
      case ApplianceType.dishwasher:
        return Icons.countertops;
      case ApplianceType.oven:
        return Icons.soup_kitchen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = AppUtils.getResponsivePadding(context);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(AppConstants.createRequestTitle),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: AppConstants.textWhiteColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppConstants.applianceTypeLabel,
                style: TextStyle(
                  fontSize: AppUtils.isTablet(context) ? 24 : 20,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimaryColor,
                ),
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              ...ApplianceType.values.map(
                (type) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppConstants.paddingSmall,
                  ),
                  child: _buildApplianceOption(
                    type,
                    AppUtils.getApplianceName(type),
                    _getApplianceIcon(type),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: AppConstants.phoneNumberLabel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusMedium,
                    ),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                  filled: true,
                  fillColor: AppConstants.cardColor,
                ),
                keyboardType: TextInputType.phone,
                enabled: !_isSubmitting,
                validator: AppUtils.validatePhone,
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: AppConstants.addressLabel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusMedium,
                    ),
                  ),
                  prefixIcon: const Icon(Icons.location_on),
                  filled: true,
                  fillColor: AppConstants.cardColor,
                ),
                maxLines: 3,
                enabled: !_isSubmitting,
                validator: AppUtils.validateAddress,
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: AppConstants.descriptionLabel,
                  hintText: 'Describe the issue with your appliance',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusMedium,
                    ),
                  ),
                  prefixIcon: const Icon(Icons.description),
                  filled: true,
                  fillColor: AppConstants.cardColor,
                ),
                maxLines: 4,
                enabled: !_isSubmitting,
                validator: AppUtils.validateDescription,
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.paddingMedium,
                  ),
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: AppConstants.textWhiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusMedium,
                    ),
                  ),
                  elevation: AppConstants.elevationMedium,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppConstants.textWhiteColor,
                          ),
                        ),
                      )
                    : const Text(
                        AppConstants.submitButton,
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApplianceOption(
    ApplianceType type,
    String label,
    IconData icon,
  ) {
    final isSelected = _selectedAppliance == type;
    return Card(
      elevation: isSelected
          ? AppConstants.elevationMedium
          : AppConstants.elevationLow,
      color: isSelected
          ? AppConstants.primaryColor.withOpacity(0.1)
          : AppConstants.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        side: isSelected
            ? BorderSide(
                color: AppConstants.primaryColor,
                width: 2,
              )
            : BorderSide.none,
      ),
      child: ListTile(
        enabled: !_isSubmitting,
        leading: Icon(
          icon,
          color: isSelected
              ? AppConstants.primaryColor
              : AppConstants.textSecondaryColor,
          size: AppConstants.iconSizeLarge,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected
                ? AppConstants.primaryColor
                : AppConstants.textPrimaryColor,
          ),
        ),
        trailing: isSelected
            ? const Icon(
                Icons.check_circle,
                color: AppConstants.primaryColor,
              )
            : null,
        onTap: _isSubmitting
            ? null
            : () {
                setState(() => _selectedAppliance = type);
              },
      ),
    );
  }
}
