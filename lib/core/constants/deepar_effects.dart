/// DeepAR effect configurations and mappings
class DeepAREffects {
  DeepAREffects._();

  /// Base path for DeepAR effect assets
  static const String assetsEffectsPath = 'assets/deepar_effects/';

  /// Effect mappings from EffectItem IDs to DeepAR effect files
  /// Maps the effect IDs used in EffectsBottomSheet to actual .deepar files
  static const Map<String, String> effectMapping = {
    // Effects currently shown in UI
    'beauty': '${assetsEffectsPath}MakeupLook.deepar',
    'puppy': '${assetsEffectsPath}Elephant_Trunk.deepar',
    'rainy': '${assetsEffectsPath}burning_effect.deepar',
    'ar': '${assetsEffectsPath}viking_helmet.deepar',
    'emotions': '${assetsEffectsPath}Emotion_Meter.deepar',
    'challenge': '${assetsEffectsPath}Emotions_Exaggerator.deepar',

    // All additional effects available (add UI buttons to use these)
    'hearts': '${assetsEffectsPath}8bitHearts.deepar',
    'fire': '${assetsEffectsPath}Fire_Effect.deepar',
    'flower': '${assetsEffectsPath}flower_face.deepar',
    'galaxy': '${assetsEffectsPath}galaxy_background.deepar',
    'hope': '${assetsEffectsPath}Hope.deepar',
    'humanoid': '${assetsEffectsPath}Humanoid.deepar',
    'neon_horns': '${assetsEffectsPath}Neon_Devil_Horns.deepar',
    'pingpong': '${assetsEffectsPath}Ping_Pong.deepar',
    'snail': '${assetsEffectsPath}Snail.deepar',
    'splitview': '${assetsEffectsPath}Split_View_Look.deepar',
    'stallone': '${assetsEffectsPath}Stallone.deepar',
    'vendetta': '${assetsEffectsPath}Vendetta_Mask.deepar',

    'none': '', // No effect - clears any active effect
  };

  /// Display names for effects
  static const Map<String, String> effectNames = {
    // Currently in UI
    'beauty': 'Makeup Look',
    'puppy': 'Animal Face',
    'rainy': 'Fire Effect',
    'ar': 'Viking Helmet',
    'emotions': 'Emotion Meter',
    'challenge': 'Emotions',

    // Additional effects
    'hearts': '8-Bit Hearts',
    'fire': 'Fire Effect',
    'flower': 'Flower Face',
    'galaxy': 'Galaxy Background',
    'hope': 'Hope',
    'humanoid': 'Humanoid',
    'neon_horns': 'Neon Horns',
    'pingpong': 'Ping Pong',
    'snail': 'Snail',
    'splitview': 'Split View',
    'stallone': 'Stallone',
    'vendetta': 'Vendetta Mask',

    'none': 'None',
  };

  /// Check if an effect ID is supported by DeepAR
  static bool isSupported(String effectId) {
    return effectMapping.containsKey(effectId);
  }

  /// IDs that map to navigation/special flows, not in-camera DeepAR SDK effects.
  static const Set<String> nonSdkEffectIds = {'none', 'emotions', 'vote', 'ar'};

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
    return [
      'ar',
      'vendetta',
      'neon_horns',
      'puppy',
      'snail',
      'humanoid',
      'stallone',
    ];
  }

  static List<String> getBeautyEffects() {
    return ['beauty', 'flower'];
  }

  static List<String> getBackgroundEffects() {
    return ['rainy', 'fire', 'galaxy', 'splitview'];
  }

  static List<String> getEmotionEffects() {
    return ['emotions', 'challenge'];
  }

  static List<String> getFunEffects() {
    return ['hearts', 'hope', 'pingpong'];
  }
}
