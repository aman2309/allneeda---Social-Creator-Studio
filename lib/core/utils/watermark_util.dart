import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';

/// Watermark utility class for adding logos to downloaded media
// class WatermarkUtil {
//   /// Add watermark to an image file
//   // static Future<File?> addWatermarkToImage(File imageFile) async {
//   //   try {
//   //     // Read the image file
//   //     final Uint8List imageBytes = await imageFile.readAsBytes();
//   //     img.Image? image = img.decodeImage(imageBytes);
//   //
//   //     if (image == null) {
//   //       print('Failed to decode image for watermarking');
//   //       return null;
//   //     }
//   //
//   //     // Try to load the watermark/logo from assets, fallback to text watermark if not found
//   //     img.Image? logo;
//   //     try {
//   //       final ByteData logoData = await rootBundle.load(
//   //         'assets/images/allneeda_logo_transparent.webp',
//   //       );
//   //       final Uint8List logoBytes = logoData.buffer.asUint8List();
//   //       logo = img.decodeImage(logoBytes);
//   //     } catch (e) {
//   //       print('Watermark logo asset not found, using text watermark: $e');
//   //       // Create a text-based watermark as fallback
//   //       logo = await _createTextWatermark(image.width, image.height);
//   //     }
//   //
//   //     if (logo == null) {
//   //       print('Failed to create watermark');
//   //       return null;
//   //     }
//   //
//   //     // Resize logo to fixed size 220x220 pixels (increased from 128 for better visibility)
//   //     logo = img.copyResize(logo, width: 300, height: 300);
//   //
//   //     // Add some transparency to the logo (reduce alpha)
//   //     logo = img.colorOffset(logo, alpha: -100);
//   //
//   //     // Position: bottom right with some margin
//   //     final int margin = (image.width * 0.05).round(); // 5% margin
//   //     final int x = image.width - logo.width - margin;
//   //     final int y = image.height - logo.height - margin;
//   //
//   //     // Composite the logo onto the image
//   //     img.compositeImage(image, logo, dstX: x, dstY: y);
//   //
//   //     // Save the watermarked image
//   //     final Uint8List watermarkedBytes = img.encodePng(image);
//   //     final String watermarkedPath = imageFile.path
//   //         .replaceAll('.jpg', '_watermarked.jpg')
//   //         .replaceAll('.jpeg', '_watermarked.jpeg')
//   //         .replaceAll('.png', '_watermarked.png');
//   //
//   //     final File watermarkedFile = File(watermarkedPath);
//   //     await watermarkedFile.writeAsBytes(watermarkedBytes);
//   //
//   //     print('Watermark added to image: ${watermarkedFile.path}');
//   //     return watermarkedFile;
//   //   } catch (e) {
//   //     print('Error adding watermark to image: $e');
//   //     return null;
//   //   }
//   // }
//
//   static Future<File?> addWatermarkToImage(
//       File imageFile, {
//         String? userName,
//         String? displayName,
//       }) async {
//     try {
//       final Uint8List imageBytes = await imageFile.readAsBytes();
//       img.Image? image = img.decodeImage(imageBytes);
//
//       if (image == null) return null;
//
//       // =========================
//       // 🔥 LOGO LOAD
//       // =========================
//       img.Image? logo;
//       try {
//         final ByteData logoData = await rootBundle.load(
//           'assets/images/allneeda_logo_transparent.webp',
//         );
//         logo = img.decodeImage(logoData.buffer.asUint8List());
//       } catch (_) {}
//
//       final int margin = (image.width * 0.04).toInt();
//
//       int logoX = 0;
//       int logoY = 0;
//
//       if (logo != null) {
//         // resize logo
//         logo = img.copyResize(logo, width: 140);
//
//         // position bottom-right
//         logoX = image.width - logo.width - margin;
//         logoY = image.height - logo.height - margin - 40;
//
//         // add slight transparency
//         logo = img.colorOffset(logo, alpha: -60);
//
//         img.compositeImage(image, logo, dstX: logoX, dstY: logoY);
//       }
//
//       // =========================
//       // 🔥 TEXT BELOW LOGO
//       // =========================
//       final String username =
//       (userName != null && userName.isNotEmpty) ? '@$userName' : '';
//
//       if (username.isNotEmpty) {
//         img.drawString(
//           image,
//           username,
//           font: img.arial14,
//           x: logoX,
//           y: logoY + (logo?.height ?? 0) + 5,
//           color: img.ColorRgb8(255, 255, 255),
//         );
//       }
//
//       // =========================
//       // SAVE
//       // =========================
//       final String newPath = imageFile.path
//           .replaceAll('.jpg', '_final.jpg')
//           .replaceAll('.jpeg', '_final.jpeg')
//           .replaceAll('.png', '_final.png');
//
//       final File newFile = File(newPath);
//       await newFile.writeAsBytes(img.encodeJpg(image));
//
//       return newFile;
//     } catch (e) {
//       print('Error adding watermark: $e');
//       return null;
//     }
//   }
//   /// Create a text-based watermark as fallback
//   static Future<img.Image?> _createTextWatermark(
//     int imageWidth,
//     int imageHeight,
//   ) async {
//     try {
//       // Create a canvas for the text watermark
//       final int canvasWidth = (imageWidth * 0.3).round(); // 30% of image width
//       final int canvasHeight = (imageHeight * 0.1)
//           .round(); // 10% of image height
//
//       final img.Image canvas = img.Image(
//         width: canvasWidth,
//         height: canvasHeight,
//       );
//
//       // Fill with semi-transparent background
//       img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 128));
//
//       // Draw text "Mr Amani" on the canvas
//       final img.BitmapFont font = img.arial24; // Use built-in font
//       img.drawString(
//         canvas,
//         'Mr Amani',
//         font: font,
//         x: canvasWidth ~/ 2 - 50,
//         y: canvasHeight ~/ 2 - 12,
//         color: img.ColorRgba8(255, 255, 255, 200),
//       );
//
//       return canvas;
//     } catch (e) {
//       print('Error creating text watermark: $e');
//       return null;
//     }
//   }
//
//   /// Add watermark to a video file using FFmpeg
//   /// Handles videos with or without audio (many reels/stories have no audio)
//   static Future<File?> addWatermarkToVideo(File videoFile) async {
//     File? tempLogoFile;
//     try {
//       // Create output path - use forward slashes for FFmpeg compatibility
//       final String videoPath = videoFile.path.replaceAll(r'\', '/');
//       final String outputPath = videoPath
//           .replaceAll('.mp4', '_watermarked.mp4')
//           .replaceAll('.mov', '_watermarked.mov')
//           .replaceAll('.avi', '_watermarked.avi');
//
//       // Load logo asset and save to temporary file for FFmpeg
//       ByteData? logoData;
//       try {
//         logoData = await rootBundle.load(
//           'assets/images/allneeda_logo_transparent.webp',
//         );
//       } catch (e) {
//         print('Watermark logo asset not found, skipping video watermark: $e');
//         return videoFile;
//       }
//
//       // Create temporary file for the logo
//       final tempDir = await Directory.systemTemp.createTemp('watermark_');
//       tempLogoFile = File('${tempDir.path}/allneeda_logo_transparent.png');
//       await tempLogoFile.writeAsBytes(logoData.buffer.asUint8List());
//       final logoPath = tempLogoFile.path.replaceAll(r'\', '/');
//
//       print('Created temporary logo file: $logoPath');
//
//       // FFmpeg filter: overlay logo bottom-right (output labeled [v] for -map)
//       const String filterComplex =
//           '[1:v]scale=220:220,colorchannelmixer=aa=0.8[logo];'
//           '[0:v][logo]overlay=W-w-20:H-h-20:format=auto[v]';
//
//       // Use libx264 (software) - hardware encoder (h264_mediacodec) fails on many
//       // Android devices with "does not support color format 19" / yuv420p
//       List<String> buildArgs({bool withAudio = true}) => [
//         '-y',
//         '-i',
//         videoPath,
//         '-i',
//         logoPath,
//         '-filter_complex',
//         filterComplex,
//         '-map',
//         '[v]',
//         if (withAudio) ...['-map', '0:a?', '-c:a', 'copy'],
//         if (!withAudio) '-an',
//         '-c:v',
//         'libx264',
//         '-preset',
//         'ultrafast',
//         '-pix_fmt',
//         'yuv420p',
//         outputPath,
//       ];
//
//       print('Running FFmpeg watermark (with audio)');
//
//       var session = await FFmpegKit.executeWithArguments(buildArgs(withAudio: true));
//       var returnCode = await session.getReturnCode();
//
//       // If failed (e.g. 0:a? not supported on this FFmpeg), retry without audio
//       if (!ReturnCode.isSuccess(returnCode)) {
//         print(
//           'FFmpeg watermark with audio failed, retrying without audio: $returnCode',
//         );
//         session = await FFmpegKit.executeWithArguments(buildArgs(withAudio: false));
//         returnCode = await session.getReturnCode();
//       }
//
//       if (ReturnCode.isSuccess(returnCode)) {
//         final File watermarkedFile = File(outputPath);
//         if (await watermarkedFile.exists()) {
//           print('Watermark added to video: ${watermarkedFile.path}');
//           return watermarkedFile;
//         } else {
//           print('FFmpeg completed but output file not found');
//           return null;
//         }
//       } else {
//         final logs = await session.getLogs();
//         print('FFmpeg failed to add watermark. Return code: $returnCode');
//         for (final log in logs) {
//           print('FFmpeg log: ${log.getMessage()}');
//         }
//         return null;
//       }
//     } catch (e) {
//       print('Error adding watermark to video: $e');
//       return null;
//     } finally {
//       // Clean up temporary logo file
//       if (tempLogoFile != null && await tempLogoFile.exists()) {
//         try {
//           await tempLogoFile.delete();
//           print('Cleaned up temporary logo file');
//         } catch (e) {
//           print('Failed to clean up temporary logo file: $e');
//         }
//       }
//     }
//   }
//
//   /// Add watermark to a video file using FFmpeg (bottom-left position)
//   static Future<File?> addWatermarkToVideoBottomLeft(File videoFile) async {
//     File? tempLogoFile;
//     try {
//       // Create output path
//       final String outputPath = videoFile.path
//           .replaceAll('.mp4', '_watermarked.mp4')
//           .replaceAll('.mov', '_watermarked.mov')
//           .replaceAll('.avi', '_watermarked.avi');
//
//       // Load logo asset and save to temporary file for FFmpeg
//       ByteData? logoData;
//       try {
//         logoData = await rootBundle.load(
//           'assets/images/allneeda_logo_transparent.webp',
//         );
//       } catch (e) {
//         print('Watermark logo asset not found, skipping video watermark: $e');
//         // For videos, if no logo asset, we can't easily add text watermark
//         // Just return the original file
//         return videoFile;
//       }
//
//       // Create temporary file for the logo
//       final tempDir = await Directory.systemTemp.createTemp('watermark_');
//       tempLogoFile = File('${tempDir.path}/allneeda_logo_transparent.png');
//       await tempLogoFile.writeAsBytes(logoData.buffer.asUint8List());
//       final logoPath = tempLogoFile.path;
//
//       print('Created temporary logo file: $logoPath');
//
//       // FFmpeg command to add watermark to video (bottom-left position)
//       // Scale logo to fixed 220x220 pixels (increased from 128 for better visibility), position bottom left with margin, add transparency
//       // overlay=20:H-h-20 means: x=20 (left margin), y=H-h-20 (bottom margin)
//       final String ffmpegCommand =
//           '-i "${videoFile.path}" -i "$logoPath" '
//           '-filter_complex "[1:v]scale=220:220,colorchannelmixer=aa=0.8[logo];'
//           '[0:v][logo]overlay=20:H-h-20:format=auto" '
//           '-c:a copy -preset ultrafast "$outputPath"';
//
//       print(
//         'Running FFmpeg command for watermark (bottom-left): $ffmpegCommand',
//       );
//
//       final session = await FFmpegKit.execute(ffmpegCommand);
//       final returnCode = await session.getReturnCode();
//
//       if (ReturnCode.isSuccess(returnCode)) {
//         final File watermarkedFile = File(outputPath);
//         if (await watermarkedFile.exists()) {
//           print(
//             'Watermark added to video (bottom-left): ${watermarkedFile.path}',
//           );
//           return watermarkedFile;
//         } else {
//           print('FFmpeg completed but output file not found');
//           return null;
//         }
//       } else {
//         final logs = await session.getLogs();
//         print('FFmpeg failed to add watermark. Return code: $returnCode');
//         for (final log in logs) {
//           print('FFmpeg log: ${log.getMessage()}');
//         }
//         return null;
//       }
//     } catch (e) {
//       print('Error adding watermark to video: $e');
//       return null;
//     } finally {
//       // Clean up temporary logo file
//       if (tempLogoFile != null && await tempLogoFile.exists()) {
//         try {
//           await tempLogoFile.delete();
//           print('Cleaned up temporary logo file');
//         } catch (e) {
//           print('Failed to clean up temporary logo file: $e');
//         }
//       }
//     }
//   }
//
//   /// Append a bubble-animated logo at the end of a video (1.5 second segment)
//   /// Handles videos with or without audio (many reels/stories have no audio)
//   static Future<File?> appendBubbleLogoToVideo(File videoFile) async {
//     File? tempLogoFile;
//     try {
//       final String videoPath = videoFile.path.replaceAll(r'\', '/');
//       final String finalOutputPath = videoPath
//           .replaceAll('.mp4', '_with_logo.mp4')
//           .replaceAll('.mov', '_with_logo.mov')
//           .replaceAll('.avi', '_with_logo.avi');
//
//       ByteData? logoData;
//       try {
//         logoData = await rootBundle.load(
//           'assets/images/allneeda_logo_transparent.webp',
//         );
//       } catch (e) {
//         print('Logo asset not found for bubble segment: $e');
//         return videoFile;
//       }
//
//       final tempDir = await Directory.systemTemp.createTemp('bubble_logo_');
//       tempLogoFile = File('${tempDir.path}/logo.png');
//       await tempLogoFile.writeAsBytes(logoData.buffer.asUint8List());
//
//       final tempOutputPath = '${tempDir.path}/out_with_logo.mp4';
//       final logoPath = tempLogoFile.path.replaceAll(r'\', '/');
//
//       // Probe video for audio stream and duration (try multiple sources)
//       bool hasAudio = false;
//       double durationSec = 0;
//       try {
//         final session = await FFprobeKit.getMediaInformation(videoPath);
//         final info = await session.getMediaInformation();
//         if (info != null) {
//           hasAudio = info.getStreams().any((s) => s.getType() == 'audio');
//           // Try getDuration first, then format property
//           final durStr = info.getDuration();
//           if (durStr != null && durStr.isNotEmpty) {
//             durationSec = _parseDurationToSeconds(durStr);
//           }
//           if (durationSec <= 0) {
//             final fmtDur = info.getNumberFormatProperty('duration');
//             if (fmtDur != null && fmtDur > 0) durationSec = fmtDur.toDouble();
//           }
//           if (durationSec <= 0) {
//             final fmtDurStr = info.getStringFormatProperty('duration');
//             if (fmtDurStr != null && fmtDurStr.isNotEmpty) {
//               durationSec = _parseDurationToSeconds(fmtDurStr);
//             }
//           }
//         }
//       } catch (e) {
//         print('FFprobe failed, assuming no audio: $e');
//       }
//
//       // Fallback: try FFprobe command for duration when getMediaInformation didn't return it
//       if (durationSec <= 0) {
//         try {
//           final cmdSession = await FFprobeKit.getMediaInformationFromCommand(
//             '-v error -show_entries format=duration -of json -i "$videoPath"',
//           );
//           final cmdInfo = await cmdSession.getMediaInformation();
//           if (cmdInfo != null) {
//             final durStr = cmdInfo.getDuration();
//             if (durStr != null && durStr.isNotEmpty) {
//               durationSec = _parseDurationToSeconds(durStr);
//             }
//             if (durationSec <= 0) {
//               final fmtDur = cmdInfo.getNumberFormatProperty('duration');
//               if (fmtDur != null && fmtDur > 0) {
//                 durationSec = fmtDur.toDouble();
//               }
//             }
//           }
//         } catch (e) {
//           print('FFprobe duration fallback failed: $e');
//         }
//       }
//
//       // If we still can't get duration, skip bubble (user still gets watermark)
//       if (durationSec <= 0) {
//         print('Cannot get video duration for bubble append, returning watermarked video');
//         return videoFile;
//       }
//
//       // Use executeWithArguments to avoid space-splitting issues with paths/filters
//       List<String> buildBubbleArgs() {
//         const filterHasAudio =
//             '[0:v]split[main][ref];'
//             '[ref]trim=duration=2.5,setpts=PTS-STARTPTS,format=yuv420p,geq=r=0:g=0:b=0[bg];'
//             // Pop-in animation: scale from 88 to 880 (4x larger) over 1s for visible effect; fade in
//             '[1:v]scale=w=\'88+792*min(1,t/1.0)\':h=\'88+792*min(1,t/1.0)\':eval=frame,format=rgba,fade=t=in:st=0:d=1.0:alpha=1,colorchannelmixer=aa=0.9[logo];'
//             '[bg][logo]overlay=(W-w)/2:(H-h)/2:format=auto[logov];'
//             '[main]format=yuv420p[mainf];';
//         if (hasAudio) {
//           return [
//             '-y', '-i', videoPath,
//             '-loop', '1', '-t', '2.5', '-r', '30', '-i', logoPath,
//             '-f', 'lavfi', '-t', '2.5', '-i', 'anullsrc=cl=stereo:r=44100',
//             '-filter_complex',
//             filterHasAudio +
//                 '[mainf][0:a][logov][2:a]concat=n=2:v=1:a=1[v][a]',
//             '-map', '[v]', '-map', '[a]',
//             '-c:v', 'libx264', '-c:a', 'aac', '-preset', 'ultrafast',
//             tempOutputPath,
//           ];
//         } else {
//           return [
//             '-y', '-i', videoPath,
//             '-loop', '1', '-t', '2.5', '-r', '30', '-i', logoPath,
//             '-f', 'lavfi', '-t', '$durationSec', '-i', 'anullsrc=cl=stereo:r=44100',
//             '-f', 'lavfi', '-t', '2.5', '-i', 'anullsrc=cl=stereo:r=44100',
//             '-filter_complex',
//             filterHasAudio +
//                 '[2:a]atrim=duration=$durationSec,asetpts=PTS-STARTPTS[maina];'
//                 '[mainf][maina][logov][3:a]concat=n=2:v=1:a=1[v][a]',
//             '-map', '[v]', '-map', '[a]',
//             '-c:v', 'libx264', '-c:a', 'aac', '-preset', 'ultrafast',
//             tempOutputPath,
//           ];
//         }
//       }
//
//       print('Running FFmpeg for bubble logo append (hasAudio: $hasAudio)');
//
//       final session = await FFmpegKit.executeWithArguments(buildBubbleArgs());
//       final returnCode = await session.getReturnCode();
//
//       if (ReturnCode.isSuccess(returnCode)) {
//         final File tempResultFile = File(tempOutputPath);
//         if (await tempResultFile.exists()) {
//           final File finalFile = File(finalOutputPath);
//           await tempResultFile.copy(finalFile.path);
//           await tempResultFile.delete();
//           print('Bubble logo appended to video: ${finalFile.path}');
//           return finalFile;
//         }
//         print('FFmpeg succeeded but output file not found');
//       } else {
//         final logs = await session.getLogs();
//         print('FFmpeg bubble logo failed. Return code: $returnCode');
//         for (final log in logs) {
//           print('FFmpeg log: ${log.getMessage()}');
//         }
//       }
//       return videoFile;
//     } catch (e) {
//       print('Error appending bubble logo: $e');
//       return videoFile;
//     } finally {
//       if (tempLogoFile != null && await tempLogoFile.exists()) {
//         try {
//           await tempLogoFile.delete();
//         } catch (e) {
//           print('Failed to clean up temp logo: $e');
//         }
//       }
//     }
//   }
//
//   /// Parse duration string (e.g. "0:01:30.5" or "90.5") to seconds
//   static double _parseDurationToSeconds(String s) {
//     final parsed = double.tryParse(s);
//     if (parsed != null) return parsed;
//     // Try HH:MM:SS.ms format
//     final parts = s.split(':');
//     if (parts.length == 3) {
//       final h = double.tryParse(parts[0]) ?? 0;
//       final m = double.tryParse(parts[1]) ?? 0;
//       final sec = double.tryParse(parts[2]) ?? 0;
//       return h * 3600 + m * 60 + sec;
//     }
//     return 0;
//   }
//
//   /// Apply watermark to media file (image or video)
//   /// For videos: adds watermark + bubble animated logo at the end
//   // static Future<File?> applyWatermark(File mediaFile, bool isVideo) async {
//   //   if (isVideo) {
//   //     final result = await addWatermarkToVideo(mediaFile);
//   //     // If watermarking fails or logo not found, result will be the original file
//   //     if (result == mediaFile) {
//   //       print(
//   //         'Video watermarking skipped (logo not available), returning null',
//   //       );
//   //       return null;
//   //     }
//   //     if (result == null) return null;
//   //     // Append bubble animated logo at the end of exported video
//   //     final withBubble = await appendBubbleLogoToVideo(result);
//   //     if (withBubble != null &&
//   //         withBubble != result &&
//   //         withBubble.path != result.path) {
//   //       try {
//   //         await result.delete();
//   //       } catch (_) {}
//   //       return withBubble;
//   //     }
//   //     return result;
//   //   } else {
//   //     return await addWatermarkToImage(mediaFile);
//   //   }
//   // }
//
//   static Future<File?> applyWatermark(
//       File mediaFile,
//       bool isVideo, {
//         String? userName,
//         String? displayName,
//       }) async {
//     if (isVideo) {
//       final result = await addWatermarkToVideo(mediaFile);
//
//       if (result == mediaFile) {
//         return null;
//       }
//       if (result == null) return null;
//
//       final withBubble = await appendBubbleLogoToVideo(result);
//
//       if (withBubble != null &&
//           withBubble != result &&
//           withBubble.path != result.path) {
//         try {
//           await result.delete();
//         } catch (_) {}
//         return withBubble;
//       }
//
//       return result;
//     } else {
//       return await addWatermarkToImage(
//         mediaFile,
//         userName: userName,
//         displayName: displayName,
//       );
//     }
//   }
// }

class WatermarkUtil {
  // =========================
  // ✅ IMAGE WATERMARK (FINAL)
  // =========================
  static Future<File?> addWatermarkToImage(
    File imageFile, {
    String? userName,
    String? displayName,
  }) async {
    try {
      final Uint8List imageBytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);

      if (image == null) return null;

      img.Image? logo;
      try {
        final ByteData logoData = await rootBundle.load(
          'assets/images/allneeda_logo_transparent.webp',
        );
        logo = img.decodeImage(logoData.buffer.asUint8List());
      } catch (_) {}

      final int margin = (image.width * 0.04).toInt();

      int logoX = 0;
      int logoY = 0;

      if (logo != null) {
        logo = img.copyResize(logo, width: 140);

        logoX = image.width - logo.width - margin;
        logoY = image.height - logo.height - margin - 40;

        logo = img.colorOffset(logo, alpha: -60);

        img.compositeImage(image, logo, dstX: logoX, dstY: logoY);
      }

      final String username = (userName != null && userName.isNotEmpty)
          ? '@$userName'
          : '';

      if (username.isNotEmpty) {
        img.drawString(
          image,
          username,
          font: img.arial14,
          x: logoX,
          y: logoY + (logo?.height ?? 0) + 5,
          color: img.ColorRgb8(255, 255, 255),
        );
      }

      final String newPath = imageFile.path
          .replaceAll('.jpg', '_final.jpg')
          .replaceAll('.jpeg', '_final.jpeg')
          .replaceAll('.png', '_final.png');

      final File newFile = File(newPath);
      await newFile.writeAsBytes(img.encodeJpg(image));

      return newFile;
    } catch (e) {
      print('Image watermark error: $e');
      return null;
    }
  }

  // =========================
  // ✅ VIDEO WATERMARK (FINAL)
  // =========================
  static Future<File?> addWatermarkToVideo(
    File videoFile, {
    String? userName,
  }) async {
    File? tempLogoFile;

    try {
      final String videoPath = videoFile.path.replaceAll(r'\', '/');
      final String outputPath = videoPath.replaceAll(
        '.mp4',
        '_watermarked.mp4',
      );

      ByteData? logoData;
      try {
        logoData = await rootBundle.load(
          'assets/images/allneeda_logo_transparent.webp',
        );
      } catch (e) {
        print('Logo not found: $e');
        return videoFile;
      }

      final tempDir = await Directory.systemTemp.createTemp('watermark_');
      tempLogoFile = File('${tempDir.path}/logo.png');
      await tempLogoFile.writeAsBytes(logoData.buffer.asUint8List());

      final logoPath = tempLogoFile.path.replaceAll(r'\', '/');

      final String safeUser = (userName != null && userName.isNotEmpty)
          ? '@$userName'
          : '';

      final String filterComplex =
          '''
[1:v]scale=140:140,colorchannelmixer=aa=0.8[logo];
[0:v][logo]overlay=W-w-20:H-h-60[base];
[base]drawtext=text='$safeUser':x=W-w-20:y=H-h-10:fontsize=24:fontcolor=white[v]
''';

      final args = [
        '-y',
        '-i',
        videoPath,
        '-i',
        logoPath,
        '-filter_complex',
        filterComplex,
        '-map',
        '[v]',
        '-map',
        '0:a?',
        '-c:v',
        'libx264',
        '-c:a',
        'aac',
        '-b:a',
        '128k',
        '-preset',
        'ultrafast',
        outputPath,
      ];

      final session = await FFmpegKit.executeWithArguments(args);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        final file = File(outputPath);
        if (await file.exists()) return file;
      }

      return null;
    } catch (e) {
      print('Video watermark error: $e');
      return null;
    } finally {
      if (tempLogoFile != null && await tempLogoFile.exists()) {
        try {
          await tempLogoFile.delete();
        } catch (_) {}
      }
    }
  }

  // =========================
  // ✅ MAIN APPLY FUNCTION
  // =========================
  static Future<File?> applyWatermark(
    File mediaFile,
    bool isVideo, {
    String? userName,
    String? displayName,
  }) async {
    if (isVideo) {
      return await addWatermarkToVideo(mediaFile, userName: userName);
    } else {
      return await addWatermarkToImage(
        mediaFile,
        userName: userName,
        displayName: displayName,
      );
    }
  }
}
