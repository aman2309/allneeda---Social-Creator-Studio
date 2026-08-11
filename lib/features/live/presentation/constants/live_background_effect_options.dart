import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_background_effect.dart';

/// A selectable preset in the "Presets" tab of the Background Effects screen.
class LiveBackgroundPresetOption {
  final String label;
  final LiveBackgroundEffectType type;
  final IconData icon;

  const LiveBackgroundPresetOption({
    required this.label,
    required this.type,
    required this.icon,
  });
}

/// A selectable solid color in the "Colors" tab of the Background Effects screen.
/// A null [swatch] represents "None" (restores the real camera background).
class LiveBackgroundColorOption {
  final String label;
  final Color? swatch;

  const LiveBackgroundColorOption({required this.label, this.swatch});
}

/// Adding a new preset later only requires appending an entry here.
const List<LiveBackgroundPresetOption> kLiveBackgroundPresetOptions = [
  LiveBackgroundPresetOption(
    label: 'None',
    type: LiveBackgroundEffectType.none,
    icon: Icons.remove,
  ),
  LiveBackgroundPresetOption(
    label: 'Blur',
    type: LiveBackgroundEffectType.blur,
    icon: Icons.blur_on,
  ),
  LiveBackgroundPresetOption(
    label: 'Strong Blur',
    type: LiveBackgroundEffectType.strongBlur,
    icon: Icons.water_drop,
  ),
];

/// Adding a new color later only requires appending an entry here.
const List<LiveBackgroundColorOption> kLiveBackgroundColorOptions = [
  LiveBackgroundColorOption(label: 'None'),
  LiveBackgroundColorOption(label: 'White', swatch: Color(0xFFFFFFFF)),
  LiveBackgroundColorOption(label: 'Yellow', swatch: Color(0xFFFFD60A)),
  LiveBackgroundColorOption(label: 'Black', swatch: Color(0xFF000000)),
  LiveBackgroundColorOption(label: 'Light Grey', swatch: Color(0xFFD9D9D9)),
  LiveBackgroundColorOption(label: 'Blue', swatch: Color(0xFF0A84FF)),
  LiveBackgroundColorOption(label: 'Green', swatch: Color(0xFF34C759)),
  LiveBackgroundColorOption(
    label: 'Pink',
    swatch: AppColors.socialPrimaryAction,
  ),
];
