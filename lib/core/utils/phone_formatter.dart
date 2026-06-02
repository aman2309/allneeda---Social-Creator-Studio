/// Utility functions for formatting phone numbers
class PhoneFormatter {
  PhoneFormatter._();

  /// Formats a phone number with country code for Twilio SMS
  /// 
  /// Example:
  /// - countryCode: "+91"
  /// - phoneNumber: "8266833070"
  /// Returns: "+918266833070"
  static String formatForTwilio(String countryCode, String phoneNumber) {
    // Remove any spaces, dashes, or other characters from country code
    final cleanCountryCode = countryCode.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Ensure country code starts with +
    final formattedCountryCode = cleanCountryCode.startsWith('+')
        ? cleanCountryCode
        : '+$cleanCountryCode';
    
    // Remove all non-digit characters from phone number
    final cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    // Combine country code and phone number
    return '$formattedCountryCode$cleanPhoneNumber';
  }

  /// Formats phone number for display (e.g., "+91 8266833070")
  static String formatForDisplay(String countryCode, String phoneNumber) {
    final cleanCountryCode = countryCode.replaceAll(RegExp(r'[^\d+]'), '');
    final formattedCountryCode = cleanCountryCode.startsWith('+')
        ? cleanCountryCode
        : '+$cleanCountryCode';
    final cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    return '$formattedCountryCode $cleanPhoneNumber';
  }
}
