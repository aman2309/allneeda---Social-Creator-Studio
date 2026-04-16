import 'package:flutter/cupertino.dart';
import 'package:just_audio/just_audio.dart';

// class GlobalAudioController {
//   static final List<AudioPlayer> _players = [];
//
//   static void register(AudioPlayer player) {
//     if (!_players.contains(player)) {
//       _players.add(player);
//     }
//   }
//
//   static void unregister(AudioPlayer player) {
//     _players.remove(player);
//   }
//
//   static Future<void> stopAll() async {
//     for (final player in _players) {
//       try {
//         await player.stop();
//         await player.seek(Duration.zero);
//       } catch (_) {}
//     }
//   }
// }
class GlobalAudioController {
  static final List<AudioPlayer> _players = [];

  static void register(AudioPlayer player) {
    if (!_players.contains(player)) {
      _players.add(player);
    }
  }

  static void unregister(AudioPlayer player) {
    _players.remove(player);
  }

  // static Future<void> stopAll() async {
  //   try {
  //     // ✅ FIX: copy list to avoid concurrent modification
  //     final playersCopy = List<AudioPlayer>.from(_players);
  //
  //     for (final player in playersCopy) {
  //       try {
  //         await player.stop();
  //         await player.seek(Duration.zero);
  //       } catch (_) {}
  //     }
  //   } catch (e) {
  //     debugPrint("Global stopAll error: $e");
  //   }
  // }
  static Future<void> stopAll() async {
    try {
      final playersCopy = List<AudioPlayer>.from(_players);

      for (final player in playersCopy) {
        try {
          await player.stop();
          await player.dispose(); // 🔥 MOST IMPORTANT
        } catch (_) {}
      }

      // 🔥 CLEAR ALL
      _players.clear();
    } catch (e) {
      debugPrint("Global stopAll error: $e");
    }
  }
}