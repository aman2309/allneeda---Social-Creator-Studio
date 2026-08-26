import 'package:flutter/material.dart';

/// Maps an interest name (as returned by the API) to a representative icon.
/// Falls back to a generic tag icon for any name not in the catalog, since
/// the interest list itself is server-driven and may change over time.
class InterestIcons {
  InterestIcons._();

  static const IconData _fallback = Icons.local_offer_outlined;

  static const Map<String, IconData> _byName = {
    'comedy': Icons.theater_comedy,
    'music': Icons.music_note,
    'food': Icons.ramen_dining,
    'animals': Icons.pets,
    'sports': Icons.sports_basketball,
    'fitness & health': Icons.favorite_border,
    'fitness and health': Icons.favorite_border,
    'travel': Icons.flight,
    'beauty & style': Icons.spa,
    'beauty and style': Icons.spa,
    'nature': Icons.park,
    'gaming': Icons.sports_esports,
    'family': Icons.home,
    'motivation & advice': Icons.self_improvement,
    'motivation and advice': Icons.self_improvement,
  };

  static IconData iconFor(String name) {
    return _byName[name.trim().toLowerCase()] ?? _fallback;
  }
}
