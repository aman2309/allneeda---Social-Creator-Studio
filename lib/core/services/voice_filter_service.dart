import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// Built-in voice effect presets for recorded audio.
enum VoiceFilterType {
  original,
  robot,
  cat,
  dog,
  echo,
}

class VoiceFilterOption {
  const VoiceFilterOption({
    required this.type,
    required this.label,
    required this.icon,
    required this.gradientColors,
  });

  final VoiceFilterType type;
  final String label;
  final IconData icon;
  final List<Color> gradientColors;
}

/// Applies FFmpeg audio filters to voice recordings.
class VoiceFilterService {
  VoiceFilterService._();

  static const List<VoiceFilterOption> options = [
    VoiceFilterOption(
      type: VoiceFilterType.original,
      label: 'Normal',
      icon: Icons.mic_rounded,
      gradientColors: [Color(0xFFFF467E), Color(0xFFFF9557)],
    ),
    VoiceFilterOption(
      type: VoiceFilterType.robot,
      label: 'Robot',
      icon: Icons.smart_toy_rounded,
      gradientColors: [Color(0xFF5C6BC0), Color(0xFF42A5F5)],
    ),
    VoiceFilterOption(
      type: VoiceFilterType.cat,
      label: 'Cat',
      icon: Icons.cruelty_free_rounded,
      gradientColors: [Color(0xFFFF8A65), Color(0xFFFFB74D)],
    ),
    VoiceFilterOption(
      type: VoiceFilterType.dog,
      label: 'Dog',
      icon: Icons.pets_rounded,
      gradientColors: [Color(0xFF8D6E63), Color(0xFFA1887F)],
    ),
    VoiceFilterOption(
      type: VoiceFilterType.echo,
      label: 'Echo',
      icon: Icons.graphic_eq_rounded,
      gradientColors: [Color(0xFF7E57C2), Color(0xFFAB47BC)],
    ),
  ];

  static int indexOf(VoiceFilterType type) {
    return options.indexWhere((o) => o.type == type);
  }

  static VoiceFilterOption optionFor(VoiceFilterType type) {
    return options[indexOf(type)];
  }

  static String? _audioFilterChain(VoiceFilterType type) {
    switch (type) {
      case VoiceFilterType.original:
        return null;
      case VoiceFilterType.robot:
        return 'asetrate=35000,aresample=44100,atempo=1.1,'
            'flanger=delay=10:depth=2:regen=0.6:width=71:speed=0.4,'
            'acompressor=threshold=-18dB:ratio=4:attack=5:release=40';
      case VoiceFilterType.cat:
        return 'asetrate=65000,aresample=44100,highpass=f=250';
      case VoiceFilterType.dog:
        return 'asetrate=30000,aresample=44100,lowpass=f=700,'
            'equalizer=f=200:width_type=o:width=2:g=6';
      case VoiceFilterType.echo:
        return 'aecho=0.8:0.9:1000:0.35,aecho=0.8:0.88:2000:0.25';
    }
  }

  /// Returns [sourcePath] for [VoiceFilterType.original], otherwise a new temp file.
  static Future<String?> applyFilter({
    required String sourcePath,
    required VoiceFilterType filter,
  }) async {
    if (filter == VoiceFilterType.original) {
      return sourcePath;
    }

    final chain = _audioFilterChain(filter);
    if (chain == null) return sourcePath;

    final dir = await getTemporaryDirectory();
    final outputPath =
        '${dir.path}/audio_${filter.name}_${DateTime.now().millisecondsSinceEpoch}.m4a';

    final cmd =
        '-y -i "$sourcePath" -af "$chain" -c:a aac -b:a 128000 "$outputPath"';
    final session = await FFmpegKit.execute(cmd);
    final code = await session.getReturnCode();

    if (ReturnCode.isSuccess(code) && await File(outputPath).exists()) {
      return outputPath;
    }
    return null;
  }
}
