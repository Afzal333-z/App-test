import 'package:flutter/material.dart';
import '../models/service_request_model.dart';
import '../constants/app_constants.dart';

/// Utility class for shared helper methods
class AppUtils {
  AppUtils._(); // Private constructor to prevent instantiation

  /// Get appliance name from enum
  static String getApplianceName(ApplianceType type) {
    switch (type) {
      case ApplianceType.washingMachine:
        return AppConstants.applianceWashingMachine;
      case ApplianceType.refrigerator:
        return AppConstants.applianceRefrigerator;
      case ApplianceType.airConditioner:
        return AppConstants.applianceAirConditioner;
      case ApplianceType.microwave:
        return AppConstants.applianceMicrowave;
      case ApplianceType.dishwasher:
        return AppConstants.applianceDishwasher;
      case ApplianceType.oven:
        return AppConstants.applianceOven;
    }
  }

  /// Get status display name from enum
  static String getStatusName(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return AppConstants.statusPending;
      case RequestStatus.assigned:
        return AppConstants.statusAssigned;
      case RequestStatus.inProgress:
        return AppConstants.statusInProgress;
      case RequestStatus.completed:
        return AppConstants.statusCompleted;
      case RequestStatus.cancelled:
        return AppConstants.statusCancelled;
    }
  }

  /// Get status color from enum
  static Color getStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return AppConstants.statusPendingColor;
      case RequestStatus.assigned:
        return AppConstants.statusAssignedColor;
      case RequestStatus.inProgress:
        return AppConstants.statusInProgressColor;
      case RequestStatus.completed:
        return AppConstants.statusCompletedColor;
      case RequestStatus.cancelled:
        return AppConstants.statusCancelledColor;
    }
  }

  /// Build an info row widget (used in request detail cards)
  static Widget buildInfoRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingSmall / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: AppConstants.textPrimaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Validate email address
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.emailEmptyError;
    }
    if (!AppConstants.emailRegex.hasMatch(value.trim())) {
      return AppConstants.emailInvalidError;
    }
    return null;
  }

  /// Validate phone number
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.phoneEmptyError;
    }
    // Remove spaces, dashes, and parentheses
    final cleanedPhone = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (!AppConstants.phoneRegex.hasMatch(cleanedPhone)) {
      return AppConstants.phoneInvalidError;
    }
    return null;
  }

  /// Validate address
  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.addressEmptyError;
    }
    if (value.trim().length < 10) {
      return AppConstants.addressTooShortError;
    }
    return null;
  }

  /// Validate description
  static String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.descriptionEmptyError;
    }
    if (value.trim().length < 10) {
      return AppConstants.descriptionTooShortError;
    }
    return null;
  }

  /// Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppConstants.passwordEmptyError;
    }
    return null;
  }

  /// Format date for display
  static String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Format date and time for display
  static String formatDateTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${date.day}/${date.month}/${date.year} $hour:${date.minute.toString().padLeft(2, '0')} $period';
  }

  /// Show error snackbar
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.errorColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppConstants.paddingMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
      ),
    );
  }

  /// Show success snackbar
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.successColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppConstants.paddingMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
      ),
    );
  }

  /// Show info snackbar
  static void showInfoSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.infoColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppConstants.paddingMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
      ),
    );
  }

  /// Show confirmation dialog
  static Future<bool> showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = AppConstants.confirmButton,
    String cancelText = AppConstants.cancelButton,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Get grid cross axis count based on screen width
  static int getGridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= AppConstants.tabletBreakpoint) {
      return AppConstants.gridCrossAxisCountTablet;
    }
    return AppConstants.gridCrossAxisCountPhone;
  }

  /// Get responsive padding based on screen width
  static double getResponsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= AppConstants.tabletBreakpoint) {
      return AppConstants.paddingLarge;
    }
    return AppConstants.paddingMedium;
  }

  /// Check if device is tablet
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= AppConstants.tabletBreakpoint;
  }

  /// Check if device is mobile
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < AppConstants.mobileBreakpoint;
  }

  /// Sanitize input to prevent XSS/injection
  static String sanitizeInput(String input) {
    // Remove potentially dangerous characters
    return input
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('/', '&#x2F;')
        .trim();
  }
}
