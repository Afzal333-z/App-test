import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_request_model.dart';
import '../../constants/app_constants.dart';
import '../../utils/app_utils.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  Future<void> _handleRefresh() async {
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
    await serviceProvider.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final serviceProvider = Provider.of<ServiceProvider>(context);
    final user = authProvider.currentUser!;
    final requests = serviceProvider.getRequestsForCustomer(user.id);
    final responsivePadding = AppUtils.getResponsivePadding(context);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(AppConstants.myRequestsTitle),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: AppConstants.textWhiteColor,
        elevation: AppConstants.elevationLow,
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: requests.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                itemCount: requests.length,
                padding: EdgeInsets.all(responsivePadding),
                itemBuilder: (context, index) {
                  final request = requests[index];
                  return _buildRequestCard(request);
                },
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.list_alt,
                  size: AppConstants.iconSizeXLarge * 2,
                  color: AppConstants.primaryColor.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              Text(
                AppConstants.noRequestsMessage,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.paddingSmall),
              Text(
                'Create a service request to get started',
                style: const TextStyle(
                  color: AppConstants.textSecondaryColor,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCard(ServiceRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.marginMedium),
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
            // Header with appliance type and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppConstants.paddingSmall),
                        decoration: BoxDecoration(
                          color: AppConstants.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                        ),
                        child: Icon(
                          Icons.build,
                          color: AppConstants.primaryColor,
                          size: AppConstants.iconSizeMedium,
                        ),
                      ),
                      const SizedBox(width: AppConstants.paddingSmall),
                      Expanded(
                        child: Text(
                          AppUtils.getApplianceName(request.applianceType),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppConstants.paddingSmall),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingMedium,
                    vertical: AppConstants.paddingSmall,
                  ),
                  decoration: BoxDecoration(
                    color: AppUtils.getStatusColor(request.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                  ),
                  child: Text(
                    AppUtils.getStatusName(request.status),
                    style: TextStyle(
                      color: AppUtils.getStatusColor(request.status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Divider
            const Divider(color: AppConstants.dividerColor),
            const SizedBox(height: AppConstants.paddingSmall),

            // Request Details
            AppUtils.buildInfoRow(
              AppConstants.addressLabel,
              request.address,
            ),
            AppUtils.buildInfoRow(
              AppConstants.phoneNumberLabel,
              request.customerPhone,
            ),
            AppUtils.buildInfoRow(
              AppConstants.dateLabel,
              AppUtils.formatDateTime(request.createdAt),
            ),

            // Description
            if (request.description.isNotEmpty) ...[
              const SizedBox(height: AppConstants.paddingSmall),
              AppUtils.buildInfoRow(
                AppConstants.descriptionLabel,
                request.description,
              ),
            ],

            // Assigned Serviceman
            if (request.assignedServicemenName != null) ...[
              const SizedBox(height: AppConstants.paddingMedium),
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: AppConstants.statusAssignedColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                  border: Border.all(
                    color: AppConstants.statusAssignedColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.person,
                      color: AppConstants.statusAssignedColor,
                      size: AppConstants.iconSizeMedium,
                    ),
                    const SizedBox(width: AppConstants.paddingSmall),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Assigned Serviceman',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppConstants.textSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            request.assignedServicemenName!,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppConstants.statusAssignedColor,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
