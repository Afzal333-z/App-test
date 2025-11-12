import 'package:flutter/material.dart';

/// App-wide constants for colors, strings, dimensions, etc.
class AppConstants {
  AppConstants._(); // Private constructor to prevent instantiation

  // ============ COLORS ============
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color primaryDarkColor = Color(0xFF1976D2);
  static const Color secondaryColor = Color(0xFF4CAF50);
  static const Color errorColor = Color(0xFFF44336);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color infoColor = Color(0xFF2196F3);
  static const Color successColor = Color(0xFF4CAF50);

  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color cardColor = Colors.white;
  static const Color dividerColor = Color(0xFFE0E0E0);

  // Status Colors
  static const Color statusPendingColor = Color(0xFFFF9800);
  static const Color statusAssignedColor = Color(0xFF2196F3);
  static const Color statusInProgressColor = Color(0xFF9C27B0);
  static const Color statusCompletedColor = Color(0xFF4CAF50);
  static const Color statusCancelledColor = Color(0xFFF44336);

  // Text Colors
  static const Color textPrimaryColor = Color(0xFF212121);
  static const Color textSecondaryColor = Color(0xFF757575);
  static const Color textDisabledColor = Color(0xFFBDBDBD);
  static const Color textWhiteColor = Colors.white;

  // ============ DIMENSIONS ============
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  static const double marginSmall = 8.0;
  static const double marginMedium = 16.0;
  static const double marginLarge = 24.0;

  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 12.0;
  static const double borderRadiusXLarge = 16.0;

  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;

  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeXLarge = 48.0;

  // Grid Layout
  static const int gridCrossAxisCountPhone = 2;
  static const int gridCrossAxisCountTablet = 3;
  static const double gridChildAspectRatio = 1.2;
  static const double gridSpacing = 16.0;

  // ============ STRINGS ============

  // App
  static const String appName = 'B2C Service App';

  // Authentication
  static const String loginTitle = 'Login';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';
  static const String loginButton = 'Login';
  static const String emailEmptyError = 'Please enter your email';
  static const String emailInvalidError = 'Please enter a valid email address';
  static const String passwordEmptyError = 'Please enter your password';
  static const String invalidCredentialsError = 'Invalid email or password';

  // User Roles
  static const String roleCustomer = 'customer';
  static const String roleServiceman = 'serviceman';
  static const String roleAdmin = 'admin';

  // Dashboards
  static const String customerDashboardTitle = 'Customer Dashboard';
  static const String servicemanDashboardTitle = 'Serviceman Dashboard';
  static const String adminDashboardTitle = 'Admin Dashboard';

  // Service Request
  static const String createRequestTitle = 'Create Service Request';
  static const String myRequestsTitle = 'My Service Requests';
  static const String pendingRequestsTitle = 'Pending Service Requests';
  static const String assignedRequestsTitle = 'Assigned Requests';

  static const String applianceTypeLabel = 'Appliance Type';
  static const String phoneNumberLabel = 'Phone Number';
  static const String addressLabel = 'Address';
  static const String descriptionLabel = 'Description';
  static const String submitButton = 'Submit Request';

  static const String phoneEmptyError = 'Please enter your phone number';
  static const String phoneInvalidError = 'Please enter a valid 10-digit phone number';
  static const String addressEmptyError = 'Please enter your address';
  static const String addressTooShortError = 'Address must be at least 10 characters';
  static const String descriptionEmptyError = 'Please describe the issue';
  static const String descriptionTooShortError = 'Description must be at least 10 characters';

  // Request Status
  static const String statusPending = 'Pending';
  static const String statusAssigned = 'Assigned';
  static const String statusInProgress = 'In Progress';
  static const String statusCompleted = 'Completed';
  static const String statusCancelled = 'Cancelled';

  // Appliance Types
  static const String applianceWashingMachine = 'Washing Machine';
  static const String applianceRefrigerator = 'Refrigerator';
  static const String applianceAirConditioner = 'Air Conditioner';
  static const String applianceMicrowave = 'Microwave';
  static const String applianceDishwasher = 'Dishwasher';
  static const String applianceOven = 'Oven';

  // Actions
  static const String assignButton = 'Assign';
  static const String assignServicemanTitle = 'Assign Serviceman';
  static const String selectServicemanLabel = 'Select Serviceman';
  static const String callCustomerButton = 'Call Customer';
  static const String updateStatusButton = 'Update Status';
  static const String logoutButton = 'Logout';
  static const String refreshButton = 'Refresh';
  static const String filterButton = 'Filter';
  static const String searchHint = 'Search requests...';

  // Messages
  static const String noRequestsMessage = 'No requests yet';
  static const String noRequestsDescription = 'When customers create service requests, they will appear here.';
  static const String noPendingRequestsMessage = 'No pending requests';
  static const String noAssignedRequestsMessage = 'No assigned requests yet';
  static const String requestCreatedSuccess = 'Service request created successfully!';
  static const String requestAssignedSuccess = 'Request assigned successfully!';
  static const String requestUpdatedSuccess = 'Request updated successfully!';
  static const String callingCustomer = 'Calling customer...';
  static const String callFailedError = 'Could not launch phone call';
  static const String logoutConfirmTitle = 'Logout';
  static const String logoutConfirmMessage = 'Are you sure you want to logout?';
  static const String confirmButton = 'Confirm';
  static const String cancelButton = 'Cancel';
  static const String errorOccurred = 'An error occurred. Please try again.';
  static const String loadingMessage = 'Loading...';

  // Labels
  static const String customerLabel = 'Customer';
  static const String servicemanLabel = 'Serviceman';
  static const String dateLabel = 'Date';
  static const String statusLabel = 'Status';

  // Validation Patterns
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp phoneRegex = RegExp(
    r'^\d{10}$',
  );

  // ============ RESPONSIVE BREAKPOINTS ============
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // ============ ANIMATION DURATIONS ============
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
}
