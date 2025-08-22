import 'package:flutter/material.dart';

class AppConstants {
  // App Colors
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03A9F4);
  static const Color accentColor = Color(0xFF00BCD4);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color surfaceColor = Colors.white;
  static const Color errorColor = Color(0xFFF44336);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color textPrimaryColor = Color(0xFF212121);
  static const Color textSecondaryColor = Color(0xFF757575);

  // Pricing Tier Colors
  static const List<Color> tierColors = [
    Color(0xFF4CAF50), // Green - Tier 1
    Color(0xFFFF9800), // Orange - Tier 2
    Color(0xFFFF5722), // Deep Orange - Tier 3
    Color(0xFF9C27B0), // Purple - Tier 4
    Color(0xFFF44336), // Red - Tier 5
  ];

  // Text Styles
  static const TextStyle headingStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
    // fontFamily: 'Poppins',
  );

  static const TextStyle subheadingStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimaryColor,
    // fontFamily: 'Poppins',
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: textPrimaryColor,
    // fontFamily: 'Poppins',
  );

  static const TextStyle captionStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textSecondaryColor,
    // fontFamily: 'Poppins',
  );

  static const TextStyle buttonStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    // fontFamily: 'Poppins',
  );

  // Dimensions
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;

  // Animation Durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration animationDurationFast = Duration(milliseconds: 150);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);

  // Default Values
  static const double defaultMeterReading = 0.0;
  static const String defaultCurrency = 'SYP';
  static const int defaultBillingPeriodDays = 60; // 2 months

  // Validation
  static const double maxMeterReading = 999999.0;
  static const double minMeterReading = 0.0;

  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String monthYearFormat = 'MMM yyyy';

  // Error Messages
  static const String errorInvalidReading =
      'Please enter a valid meter reading';
  static const String errorInvalidDate = 'Please select a valid date';
  static const String errorNetworkConnection = 'Network connection error';
  static const String errorDatabaseOperation = 'Database operation failed';
  static const String errorOCRProcessing = 'Failed to process image';

  // Success Messages
  static const String successReadingAdded = 'Meter reading added successfully';
  static const String successReadingUpdated =
      'Meter reading updated successfully';
  static const String successReadingDeleted =
      'Meter reading deleted successfully';
  static const String successPhotoProcessed = 'Photo processed successfully';

  // App Information
  static const String appName = 'ElecMon';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Electricity Consumption Monitor';
}
