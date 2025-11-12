import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_request_model.dart';
import '../../constants/app_constants.dart';
import '../../utils/app_utils.dart';

class ServicemenDashboard extends StatefulWidget {
  const ServicemenDashboard({super.key});

  @override
  State<ServicemenDashboard> createState() => _ServicemenDashboardState();
}

class _ServicemenDashboardState extends State<ServicemenDashboard> {
  bool _isUpdating = false;

  Future<void> _handleRefresh() async {
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
    await serviceProvider.refresh();
  }

  Future<void> _handleLogout() async {
    final confirmed = await AppUtils.showConfirmationDialog(
      context: context,
      title: AppConstants.logoutConfirmTitle,
      message: AppConstants.logoutConfirmMessage,
    );

    if (confirmed && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();
    }
  }

  Future<void> _callCustomer(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          AppUtils.showErrorSnackBar(context, AppConstants.callFailedError);
        }
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showErrorSnackBar(context, AppConstants.callFailedError);
      }
    }
  }

  Future<void> _updateStatus(ServiceRequest request, RequestStatus newStatus) async {
    final confirmed = await AppUtils.showConfirmationDialog(
      context: context,
      title: AppConstants.updateStatusButton,
      message: 'Are you sure you want to update the status to ${AppUtils.getStatusName(newStatus)}?',
    );

    if (!confirmed || !mounted) return;

    setState(() => _isUpdating = true);

    try {
      final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
      final success = await serviceProvider.updateRequestStatus(
        request.id,
        newStatus,
      );

      if (mounted) {
        if (success) {
          AppUtils.showSuccessSnackBar(
            context,
            AppConstants.requestUpdatedSuccess,
          );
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
        setState(() => _isUpdating = false);
      }
    }
  }

  void _showStatusUpdateDialog(ServiceRequest request) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppConstants.cardColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppConstants.borderRadiusLarge),
            topRight: Radius.circular(AppConstants.borderRadiusLarge),
          ),
        ),
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    Icons.update,
                    color: AppConstants.primaryColor,
                    size: AppConstants.iconSizeMedium,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingSmall),
                const Text(
                  'Update Status',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            _buildStatusButton(
              request,
              RequestStatus.inProgress,
              Icons.work,
              'Start Working',
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            _buildStatusButton(
              request,
              RequestStatus.completed,
              Icons.check_circle,
              'Mark as Completed',
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            _buildStatusButton(
              request,
              RequestStatus.cancelled,
              Icons.cancel,
              'Cancel Request',
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppConstants.cancelButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton(
    ServiceRequest request,
    RequestStatus status,
    IconData icon,
    String label,
  ) {
    final color = AppUtils.getStatusColor(status);
    final isCurrentStatus = request.status == status;

    return ElevatedButton.icon(
      onPressed: isCurrentStatus
          ? null
          : () {
              Navigator.pop(context);
              _updateStatus(request, status);
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppConstants.textWhiteColor,
        disabledBackgroundColor: AppConstants.textDisabledColor,
        padding: const EdgeInsets.symmetric(
          vertical: AppConstants.paddingMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
      ),
      icon: Icon(icon),
      label: Text(
        isCurrentStatus ? '$label (Current)' : label,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final serviceProvider = Provider.of<ServiceProvider>(context);
    final user = authProvider.currentUser!;
    final assignedRequests = serviceProvider.getRequestsForServicemen(user.id);
    final responsivePadding = AppUtils.getResponsivePadding(context);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(AppConstants.servicemanDashboardTitle),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: AppConstants.textWhiteColor,
        elevation: AppConstants.elevationLow,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: AppConstants.logoutButton,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(responsivePadding),
              decoration: BoxDecoration(
                color: AppConstants.secondaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppConstants.borderRadiusLarge),
                  bottomRight: Radius.circular(AppConstants.borderRadiusLarge),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${user.name}!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textWhiteColor,
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingSmall),
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    decoration: BoxDecoration(
                      color: AppConstants.textWhiteColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          'Total Assigned',
                          assignedRequests.length.toString(),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppConstants.textWhiteColor.withOpacity(0.3),
                        ),
                        _buildStatItem(
                          'In Progress',
                          assignedRequests
                              .where((r) => r.status == RequestStatus.inProgress)
                              .length
                              .toString(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Request List
            Expanded(
              child: assignedRequests.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      itemCount: assignedRequests.length,
                      padding: EdgeInsets.all(responsivePadding),
                      itemBuilder: (context, index) {
                        final request = assignedRequests[index];
                        return _buildRequestCard(request);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppConstants.textWhiteColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: AppConstants.textWhiteColor.withOpacity(0.9),
            fontSize: 14,
          ),
        ),
      ],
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
                  color: AppConstants.secondaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.assignment,
                  size: AppConstants.iconSizeXLarge * 2,
                  color: AppConstants.secondaryColor.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              Text(
                AppConstants.noAssignedRequestsMessage,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.paddingSmall),
              Text(
                'New assignments will appear here',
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
            // Header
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

            // Customer Details Card
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: AppConstants.secondaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                border: Border.all(
                  color: AppConstants.secondaryColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  AppUtils.buildInfoRow(
                    AppConstants.customerLabel,
                    request.customerName,
                  ),
                  AppUtils.buildInfoRow(
                    AppConstants.phoneNumberLabel,
                    request.customerPhone,
                  ),
                  AppUtils.buildInfoRow(
                    AppConstants.addressLabel,
                    request.address,
                  ),
                  AppUtils.buildInfoRow(
                    AppConstants.dateLabel,
                    AppUtils.formatDateTime(request.createdAt),
                  ),
                ],
              ),
            ),

            // Description
            if (request.description.isNotEmpty) ...[
              const SizedBox(height: AppConstants.paddingMedium),
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: AppConstants.infoColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.description,
                          size: 16,
                          color: AppConstants.textSecondaryColor,
                        ),
                        SizedBox(width: 4),
                        Text(
                          AppConstants.descriptionLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppConstants.textSecondaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      request.description,
                      style: const TextStyle(
                        color: AppConstants.textPrimaryColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppConstants.paddingMedium),

            // Action Buttons
            if (_isUpdating)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppConstants.paddingMedium),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _callCustomer(request.customerPhone),
                      icon: const Icon(Icons.phone, size: 20),
                      label: const Text(AppConstants.callCustomerButton),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.secondaryColor,
                        foregroundColor: AppConstants.textWhiteColor,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppConstants.paddingMedium,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showStatusUpdateDialog(request),
                      icon: const Icon(Icons.update, size: 20),
                      label: const Text(AppConstants.updateStatusButton),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryColor,
                        foregroundColor: AppConstants.textWhiteColor,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppConstants.paddingMedium,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
