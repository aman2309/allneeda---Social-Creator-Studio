import 'package:geocoding/geocoding.dart';

/// Formats location text as city, state/region, and country (no street address).
class LocationAddressFormatter {
  LocationAddressFormatter._();

  /// Builds display address from a geocoding [Placemark].
  static String formatPlacemark(Placemark placemark) {
    final city = _firstNonEmpty([
      placemark.locality,
      placemark.subAdministrativeArea,
      placemark.subLocality,
    ]);
    final state = placemark.administrativeArea?.trim();
    final country = placemark.country?.trim();

    final parts = <String>[
      if (city != null) city,
      if (state != null && state.isNotEmpty) state,
      if (country != null && country.isNotEmpty) country,
    ];
    return parts.join(', ');
  }

  /// Shortens a full address string to city, state, and country for display.
  static String formatForDisplay(String address) {
    final trimmed = address.trim();
    if (trimmed.isEmpty) return trimmed;

    final parts = trimmed
        .split(',')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    if (parts.length <= 3) return trimmed;

    return parts.sublist(parts.length - 3).join(', ');
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}
