import 'package:flutter/foundation.dart';

class AppFlavorConfig {
  // Use String.fromEnvironment and check for "true" explicitly
  // This is more reliable than bool.fromEnvironment
  // Note: Dart defines are case-sensitive, so we check both "true" and "True"
  static const String _flavorPro = String.fromEnvironment(
    'FLAVOR_PRO',
    defaultValue: 'false',
  );

  static bool get isPro {
    final value = _flavorPro.toLowerCase().trim();
    // Debug: Print the value to verify it's being read correctly
    // Remove this in production if needed
    debugPrint(
      '🔍 AppFlavorConfig: FLAVOR_PRO value = "$_flavorPro" (normalized: "$value")',
    );
    return value == 'true';
  }

  static bool get isRegular => !isPro;

  static bool get hasBarcodeScanner {
    final result = isPro;
    debugPrint('🔍 AppFlavorConfig: hasBarcodeScanner = $result');
    return result;
  }
}
