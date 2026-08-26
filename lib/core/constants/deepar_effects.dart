/// DeepAR effect configurations and mappings
class DeepAREffects {
  DeepAREffects._();

  /// Base path for DeepAR effect assets
  static const String assetsEffectsPath = 'assets/deepar_effects/';

  /// Effect mappings from EffectItem IDs to DeepAR effect files
  /// Maps the effect IDs used in EffectsBottomSheet to actual .deepar files
  static const Map<String, String> effectMapping = {
    // Keep a small, varied sample set for the in-camera DeepAR experience.
    'hearts': '${assetsEffectsPath}8bitHearts.deepar',
    'fire': '${assetsEffectsPath}Fire_Effect.deepar',
    'flower': '${assetsEffectsPath}flower_face.deepar',
    'neon_horns': '${assetsEffectsPath}Neon_Devil_Horns.deepar',
    'pingpong': '${assetsEffectsPath}Ping_Pong.deepar',
    'none': '', // No effect - clears any active effect
  };

  /// Display names for effects
  static const Map<String, String> effectNames = {
    'emotions': 'Emotion Meter',
    'challenge': 'Emotions',
    'vote': 'Quick Vote',
    'hearts': '8-Bit Hearts',
    'fire': 'Fire Effect',
    'flower': 'Flower Face',
    'neon_horns': 'Neon Horns',
    'pingpong': 'Ping Pong',
    'none': 'None',
  };

  /// Check if an effect ID is supported by DeepAR
  static bool isSupported(String effectId) {
    return effectMapping.containsKey(effectId);
  }

  /// IDs that map to navigation/special flows, not in-camera DeepAR SDK effects.
  static const Set<String> nonSdkEffectIds = {'none'};

  /// True when this filter should use the DeepAR camera (not Try-AR / emotions).
  static bool isSdkEffect(String effectId) {
    return effectMapping.containsKey(effectId) &&
        !nonSdkEffectIds.contains(effectId);
  }

  /// Get effect path by ID
  static String? getEffectPath(String effectId) {
    return effectMapping[effectId];
  }

  /// Get effect display name by ID
  static String getEffectName(String effectId) {
    return effectNames[effectId] ?? 'Unknown Effect';
  }

  /// Get all available effect IDs
  static List<String> getAllEffectIds() {
    return effectMapping.keys.where((key) => key != 'none').toList();
  }

  /// Get effects by category
  static List<String> getMaskEffects() {
    return ['neon_horns'];
  }

  static List<String> getBeautyEffects() {
    return ['flower'];
  }

  static List<String> getBackgroundEffects() {
    return ['fire'];
  }

  static List<String> getEmotionEffects() {
    return const [];
  }

  static List<String> getFunEffects() {
    return ['hearts', 'pingpong'];
  }
}
