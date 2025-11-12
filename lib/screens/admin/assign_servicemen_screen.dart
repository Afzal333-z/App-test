import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_request_model.dart';
import '../../constants/app_constants.dart';
import '../../utils/app_utils.dart';

class AssignServicemenScreen extends StatefulWidget {
  final ServiceRequest request;

  const AssignServicemenScreen({
    super.key,
    required this.request,
  });

  @override
  State<AssignServicemenScreen> createState() => _AssignServicemenScreenState();
}

class _AssignServicemenScreenState extends State<AssignServicemenScreen> {
  String? _selectedServicemenId;
  bool _isAssigning = false;

  // Demo servicemen list - in production, fetch from backend
  final List<Map<String, String>> _servicemenList = [
    {'id': '3', 'name': 'Mike Serviceman', 'specialization': 'Electrical'},
    {'id': '4', 'name': 'John Technician', 'specialization': 'Refrigeration'},
    {'id': '5', 'name': 'David Electrician', 'specialization': 'HVAC'},
    {'id': '6', 'name': 'Sarah Mechanic', 'specialization': 'Appliance Repair'},
  ];

  Future<void> _assignServicemen() async {
    if (_selectedServicemenId == null) {
      AppUtils.showErrorSnackBar(
        context,
        'Please select a serviceman',
      );
      return;
    }

    setState(() => _isAssigning = true);

    try {
      final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
      final selectedServicemen = _servicemenList.firstWhere(
        (s) => s['id'] == _selectedServicemenId,
      );

      final success = await serviceProvider.assignServicemen(
        widget.request.id,
        selectedServicemen['id']!,
        selectedServicemen['name']!,
      );

      if (mounted) {
        if (success) {
          AppUtils.showSuccessSnackBar(
            context,
            AppConstants.requestAssignedSuccess,
          );
          Navigator.pop(context);
        } else {
          AppUtils.showErrorSnackBar(
            context,
            serviceProvider.errorMessage ?? AppConstants.errorOccurred,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showErrorSnackBar(
          context,
          AppConstants.errorOccurred,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAssigning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsivePadding = AppUtils.getResponsivePadding(context);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(AppConstants.assignServicemanTitle),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: AppConstants.textWhiteColor,
        elevation: AppConstants.elevationLow,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(responsivePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Request Details Card
            Card(
              elevation: AppConstants.elevationMedium,
              color: AppConstants.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppConstants.paddingSmall),
                          decoration: BoxDecoration(
                            color: AppConstants.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                          ),
                          child: Icon(
                            Icons.info_outline,
                            color: AppConstants.primaryColor,
                            size: AppConstants.iconSizeMedium,
                          ),
                        ),
                        const SizedBox(width: AppConstants.paddingSmall),
                        const Text(
                          'Request Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                    const Divider(color: AppConstants.dividerColor),
                    const SizedBox(height: AppConstants.paddingSmall),
                    AppUtils.buildInfoRow(
                      AppConstants.applianceTypeLabel,
                      AppUtils.getApplianceName(widget.request.applianceType),
                    ),
                    AppUtils.buildInfoRow(
                      AppConstants.customerLabel,
                      widget.request.customerName,
                    ),
                    AppUtils.buildInfoRow(
                      AppConstants.phoneNumberLabel,
                      widget.request.customerPhone,
                    ),
                    AppUtils.buildInfoRow(
                      AppConstants.addressLabel,
                      widget.request.address,
                    ),
                    if (widget.request.description.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.paddingSmall),
                      AppUtils.buildInfoRow(
                        AppConstants.descriptionLabel,
                        widget.request.description,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.paddingLarge),

            // Select Serviceman Header
            Row(
              children: [
                const Icon(
                  Icons.person_search,
                  color: AppConstants.primaryColor,
                  size: AppConstants.iconSizeLarge,
                ),
                const SizedBox(width: AppConstants.paddingSmall),
                const Text(
                  AppConstants.selectServicemanLabel,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Servicemen List
            ..._servicemenList.map((servicemen) {
              final isSelected = _selectedServicemenId == servicemen['id'];
              return Card(
                margin: const EdgeInsets.only(bottom: AppConstants.marginMedium),
                elevation: isSelected ? AppConstants.elevationHigh : AppConstants.elevationLow,
                color: isSelected
                    ? AppConstants.primaryColor.withOpacity(0.1)
                    : AppConstants.cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                  side: BorderSide(
                    color: isSelected
                        ? AppConstants.primaryColor
                        : AppConstants.dividerColor,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: () {
                    setState(() => _selectedServicemenId = servicemen['id']);
                  },
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppConstants.paddingMedium),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppConstants.primaryColor
                                : AppConstants.primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person,
                            color: isSelected
                                ? AppConstants.textWhiteColor
                                : AppConstants.primaryColor,
                            size: AppConstants.iconSizeLarge,
                          ),
                        ),
                        const SizedBox(width: AppConstants.paddingMedium),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                servicemen['name']!,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isSelected
                                      ? AppConstants.primaryColor
                                      : AppConstants.textPrimaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.build,
                                    size: 14,
                                    color: AppConstants.textSecondaryColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    servicemen['specialization']!,
                                    style: const TextStyle(
                                      color: AppConstants.textSecondaryColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.all(AppConstants.paddingSmall),
                            decoration: const BoxDecoration(
                              color: AppConstants.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: AppConstants.textWhiteColor,
                              size: AppConstants.iconSizeMedium,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: AppConstants.paddingLarge),

            // Assign Button
            ElevatedButton(
              onPressed: _isAssigning ? null : _assignServicemen,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.paddingMedium + 4,
                ),
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: AppConstants.textWhiteColor,
                disabledBackgroundColor: AppConstants.textDisabledColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                ),
                elevation: AppConstants.elevationMedium,
              ),
              child: _isAssigning
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: AppConstants.textWhiteColor,
                        strokeWidth: 2,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.person_add),
                        SizedBox(width: AppConstants.paddingSmall),
                        Text(
                          AppConstants.assignButton,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
