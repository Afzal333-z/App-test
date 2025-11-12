import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_request_model.dart';
import '../../constants/app_constants.dart';
import '../../utils/app_utils.dart';
import 'assign_servicemen_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final TextEditingController _searchController = TextEditingController();
  RequestStatus? _selectedStatus;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  List<ServiceRequest> _getFilteredRequests(ServiceProvider serviceProvider) {
    List<ServiceRequest> filtered;

    // Apply status filter
    if (_selectedStatus != null) {
      filtered = serviceProvider.filterByStatus(_selectedStatus);
    } else {
      filtered = serviceProvider.requests;
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final lowerQuery = _searchQuery.toLowerCase();
      filtered = filtered.where((r) {
        return r.customerName.toLowerCase().contains(lowerQuery) ||
            r.customerPhone.contains(lowerQuery) ||
            r.address.toLowerCase().contains(lowerQuery) ||
            r.description.toLowerCase().contains(lowerQuery) ||
            AppUtils.getApplianceName(r.applianceType)
                .toLowerCase()
                .contains(lowerQuery);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final serviceProvider = Provider.of<ServiceProvider>(context);
    final allRequests = _getFilteredRequests(serviceProvider);
    final pendingRequests = serviceProvider.pendingRequests;
    final responsivePadding = AppUtils.getResponsivePadding(context);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text(AppConstants.adminDashboardTitle),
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
                color: AppConstants.warningColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppConstants.borderRadiusLarge),
                  bottomRight: Radius.circular(AppConstants.borderRadiusLarge),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${authProvider.currentUser!.name}!',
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
                          'Total Requests',
                          serviceProvider.requests.length.toString(),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppConstants.textWhiteColor.withOpacity(0.3),
                        ),
                        _buildStatItem(
                          'Pending',
                          pendingRequests.length.toString(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Search and Filter
            Padding(
              padding: EdgeInsets.all(responsivePadding),
              child: Column(
                children: [
                  // Search field
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: AppConstants.searchHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                        borderSide: const BorderSide(color: AppConstants.dividerColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                        borderSide: const BorderSide(color: AppConstants.dividerColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                        borderSide: const BorderSide(color: AppConstants.primaryColor),
                      ),
                      filled: true,
                      fillColor: AppConstants.cardColor,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                  const SizedBox(height: AppConstants.paddingMedium),

                  // Status filter dropdown
                  Container(
                    decoration: BoxDecoration(
                      color: AppConstants.cardColor,
                      borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                      border: Border.all(color: AppConstants.dividerColor),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingMedium,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<RequestStatus?>(
                        isExpanded: true,
                        value: _selectedStatus,
                        hint: const Text('Filter by Status'),
                        icon: const Icon(Icons.filter_list),
                        items: [
                          const DropdownMenuItem<RequestStatus?>(
                            value: null,
                            child: Text('All Statuses'),
                          ),
                          ...RequestStatus.values.map((status) {
                            return DropdownMenuItem<RequestStatus?>(
                              value: status,
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: AppUtils.getStatusColor(status),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: AppConstants.paddingSmall),
                                  Text(AppUtils.getStatusName(status)),
                                ],
                              ),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Results count
            Padding(
              padding: EdgeInsets.symmetric(horizontal: responsivePadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${allRequests.length} request(s) found',
                    style: const TextStyle(
                      color: AppConstants.textSecondaryColor,
                      fontSize: 14,
                    ),
                  ),
                  if (_searchQuery.isNotEmpty || _selectedStatus != null)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                          _searchQuery = '';
                          _selectedStatus = null;
                        });
                      },
                      icon: const Icon(Icons.clear_all, size: 18),
                      label: const Text('Clear Filters'),
                    ),
                ],
              ),
            ),

            // Request List
            Expanded(
              child: allRequests.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      itemCount: allRequests.length,
                      padding: EdgeInsets.all(responsivePadding),
                      itemBuilder: (context, index) {
                        final request = allRequests[index];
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
                  color: AppConstants.warningColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _searchQuery.isNotEmpty || _selectedStatus != null
                      ? Icons.search_off
                      : Icons.inbox,
                  size: AppConstants.iconSizeXLarge * 2,
                  color: AppConstants.warningColor.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              Text(
                _searchQuery.isNotEmpty || _selectedStatus != null
                    ? 'No matching requests found'
                    : AppConstants.noRequestsMessage,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.paddingSmall),
              Text(
                _searchQuery.isNotEmpty || _selectedStatus != null
                    ? 'Try adjusting your filters'
                    : AppConstants.noRequestsDescription,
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

            // Details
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

            // Description
            if (request.description.isNotEmpty) ...[
              const SizedBox(height: AppConstants.paddingSmall),
              AppUtils.buildInfoRow(
                AppConstants.descriptionLabel,
                request.description,
              ),
            ],

            // Assigned serviceman info
            if (request.assignedServicemenName != null) ...[
              const SizedBox(height: AppConstants.paddingSmall),
              AppUtils.buildInfoRow(
                AppConstants.servicemanLabel,
                request.assignedServicemenName!,
                bold: true,
              ),
            ],

            // Action button (only for pending requests)
            if (request.status == RequestStatus.pending) ...[
              const SizedBox(height: AppConstants.paddingMedium),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssignServicemenScreen(request: request),
                      ),
                    );
                  },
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
                  icon: const Icon(Icons.person_add),
                  label: const Text(
                    AppConstants.assignButton,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
