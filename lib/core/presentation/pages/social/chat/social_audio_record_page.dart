import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:just_audio/just_audio.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/services/voice_filter_service.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

// /// Audio recording page for social media content creation
// class SocialAudioRecordPage extends StatefulWidget {
//   const SocialAudioRecordPage({super.key});
//
//   @override
//   State<SocialAudioRecordPage> createState() => _SocialAudioRecordPageState();
// }
//
// class _SocialAudioRecordPageState extends State<SocialAudioRecordPage> {
//   final TextEditingController _titleController = TextEditingController();
//   final AudioRecorder _audioRecorder = AudioRecorder();
//   final AudioPlayer _audioPlayer = AudioPlayer();
//   bool _isRecording = false;
//   String? _recordedFilePath;
//   Duration _recordingDuration = Duration.zero;
//   Color _backgroundColor = const Color(0xFFFF8383);
//   bool _showColorPalette = false;
//
//   /// Dynamic waveform: 14 bars, normalized 0–1 (dBFS -60→0 mapped to 0.05→1)
//   List<double> _amplitudeLevels = List.filled(14, 0.15);
//   StreamSubscription<Amplitude>? _amplitudeSubscription;
//
//   /// Playback state
//   bool _isPlaying = false;
//   Duration _playPosition = Duration.zero;
//   Duration _playDuration = Duration.zero;
//
//   /// Processing state when creating video from audio (FFmpeg)
//   bool _isProcessing = false;
//
//   static const String _micIconPath =
//       'assets/icons/social/social_create_mic.svg';
//   static const String _sendIconPath =
//       'assets/icons/social/social_create_send.svg';
//   static const String _colorPaletteIconPath =
//       'assets/icons/social/social_create_color_palette.svg';
//
//   @override
//   void initState() {
//     super.initState();
//     _listenToPlayback();
//   }
//
//   @override
//   void dispose() {
//     _amplitudeSubscription?.cancel();
//     _titleController.dispose();
//     _audioRecorder.dispose();
//     _audioPlayer.dispose();
//     super.dispose();
//   }
//
//   Future<void> _toggleRecording() async {
//     if (_isRecording) {
//       await _stopRecording();
//     } else {
//       await _startRecording();
//     }
//   }
//
//   Future<void> _startRecording() async {
//     try {
//       if (await _audioRecorder.hasPermission()) {
//         final dir = await getTemporaryDirectory();
//         final path =
//             '${dir.path}/audio_post_${DateTime.now().millisecondsSinceEpoch}.m4a';
//         await _audioRecorder.start(
//           const RecordConfig(
//             encoder: AudioEncoder.aacLc,
//             sampleRate: 44100,
//             bitRate: 128000,
//           ),
//           path: path,
//         );
//         if (mounted) {
//           setState(() {
//             _isRecording = true;
//             _recordedFilePath = path;
//             _recordingDuration = Duration.zero;
//             _amplitudeLevels = List.filled(14, 0.15);
//           });
//           _updateRecordingDuration();
//           _startAmplitudeStream();
//         }
//       } else {
//         AppSnackbar.showError('Microphone permission is required to record.');
//       }
//     } catch (e) {
//       debugPrint('Error starting recording: $e');
//       if (mounted) AppSnackbar.showError('Failed to start recording.');
//     }
//   }
//
//   static const int _maxRecordingSeconds = 60;
//
//   void _startAmplitudeStream() {
//     _amplitudeSubscription?.cancel();
//     _amplitudeSubscription = _audioRecorder
//         .onAmplitudeChanged(const Duration(milliseconds: 80))
//         .listen((Amplitude amp) {
//           if (!mounted || !_isRecording) return;
//           // dBFS -60 to 0 → 0.05 to 1.0
//           final normalized = ((amp.current + 60) / 60).clamp(0.05, 1.0);
//           setState(() {
//             for (int i = 0; i < 13; i++) {
//               _amplitudeLevels[i] = _amplitudeLevels[i + 1];
//             }
//             _amplitudeLevels[13] = normalized;
//           });
//         });
//   }
//
//   void _updateRecordingDuration() {
//     if (!_isRecording) return;
//     Future.delayed(const Duration(seconds: 1), () {
//       if (_isRecording && mounted) {
//         final nextDuration = _recordingDuration + const Duration(seconds: 1);
//         if (nextDuration.inSeconds >= _maxRecordingSeconds) {
//           _stopRecording();
//           return;
//         }
//         setState(() => _recordingDuration = nextDuration);
//         _updateRecordingDuration();
//       }
//     });
//   }
//
//   Future<void> _stopRecording() async {
//     try {
//       _amplitudeSubscription?.cancel();
//       _amplitudeSubscription = null;
//       final path = await _audioRecorder.stop();
//       if (mounted) {
//         setState(() {
//           _isRecording = false;
//           _recordedFilePath = path ?? _recordedFilePath;
//         });
//       }
//     } catch (e) {
//       debugPrint('Error stopping recording: $e');
//       if (mounted) setState(() => _isRecording = false);
//     }
//   }
//
//   Future<void> _seekTo(Duration position) async {
//     try {
//       await _audioPlayer.seek(position);
//     } catch (e) {
//       debugPrint('Seek error: $e');
//     }
//   }
//
//   void _clearRecording() {
//     setState(() {
//       _recordedFilePath = null;
//       _recordingDuration = Duration.zero;
//       _playPosition = Duration.zero;
//       _playDuration = Duration.zero;
//       _amplitudeLevels = List.filled(14, 0.15);
//     });
//     _audioPlayer.stop();
//   }
//
//   Future<void> _togglePlayback() async {
//     if (_recordedFilePath == null) return;
//     try {
//       if (_isPlaying) {
//         await _audioPlayer.pause();
//       } else {
//         if (_audioPlayer.processingState == ProcessingState.idle ||
//             _audioPlayer.processingState == ProcessingState.completed) {
//           await _audioPlayer.setFilePath(_recordedFilePath!);
//         }
//         await _audioPlayer.play();
//       }
//       if (mounted) setState(() => _isPlaying = !_isPlaying);
//     } catch (e) {
//       debugPrint('Playback error: $e');
//       if (mounted) AppSnackbar.showError('Failed to play recording.');
//     }
//   }
//
//   void _listenToPlayback() {
//     _audioPlayer.positionStream.listen((position) {
//       if (mounted) {
//         setState(() {
//           _playPosition = position;
//           if (_isPlaying) {
//             for (int i = 0; i < 14; i++) {
//               _amplitudeLevels[i] =
//                   (0.3 +
//                           0.5 *
//                               (0.5 +
//                                   0.5 *
//                                       math.sin(
//                                         2 *
//                                                 math.pi *
//                                                 position.inMilliseconds /
//                                                 600 +
//                                             i * 0.5,
//                                       )))
//                       .clamp(0.1, 1.0);
//             }
//           }
//         });
//       }
//     });
//     _audioPlayer.durationStream.listen((duration) {
//       if (mounted && duration != null) setState(() => _playDuration = duration);
//     });
//     _audioPlayer.playerStateStream.listen((state) {
//       if (mounted && state.processingState == ProcessingState.completed) {
//         setState(() {
//           _isPlaying = false;
//           _playPosition = Duration.zero;
//         });
//       }
//     });
//   }
//
//   Future<void> _navigateToCreatePost() async {
//     if (_recordedFilePath == null || !await File(_recordedFilePath!).exists()) {
//       AppSnackbar.showError('Please record audio first.');
//       return;
//     }
//     if (_isProcessing) return;
//     setState(() => _isProcessing = true);
//     try {
//       final videoPath = await _createVideoFromAudio(_recordedFilePath!);
//       if (!mounted) return;
//       if (videoPath == null) {
//         setState(() => _isProcessing = false);
//         AppSnackbar.showError('Failed to prepare audio for post.');
//         return;
//       }
//       final audioBgHex =
//           '#${_backgroundColor.red.toRadixString(16).padLeft(2, '0')}${_backgroundColor.green.toRadixString(16).padLeft(2, '0')}${_backgroundColor.blue.toRadixString(16).padLeft(2, '0')}';
//       setState(() => _isProcessing = false);
//       if (!mounted) return;
//       context.pushNamed(
//         'socialCreatePost',
//         extra: <String, dynamic>{
//           'images': <SelectedImage>[],
//           'videos': [
//             SelectedVideo(
//               id: DateTime.now().millisecondsSinceEpoch.toString(),
//               path: videoPath,
//             ),
//           ],
//           'caption': _titleController.text.trim(),
//           'audioPath': _recordedFilePath!,
//           'audioBg': audioBgHex,
//         },
//       );
//     } catch (e) {
//       debugPrint('Error creating video from audio: $e');
//       if (mounted) {
//         setState(() => _isProcessing = false);
//         AppSnackbar.showError('Failed to prepare audio for post.');
//       }
//     }
//   }
//
//   Future<String?> _createVideoFromAudio(String audioPath) async {
//     try {
//       final dir = await getTemporaryDirectory();
//       final imagePath =
//           '${dir.path}/audio_thumb_${DateTime.now().millisecondsSinceEpoch}.png';
//       final videoPath =
//           '${dir.path}/audio_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
//       final color = _backgroundColor;
//       final image = img.Image(width: 720, height: 1280);
//       img.fill(
//         image,
//         color: img.ColorRgba8(color.red, color.green, color.blue, 255),
//       );
//       await File(imagePath).writeAsBytes(img.encodePng(image));
//       final cmd =
//           '-y -loop 1 -i "$imagePath" -i "$audioPath" -c:v libx264 -tune stillimage -c:a aac -shortest -pix_fmt yuv420p "$videoPath"';
//       final session = await FFmpegKit.execute(cmd);
//       final code = await session.getReturnCode();
//       try {
//         await File(imagePath).delete();
//       } catch (_) {}
//       if (ReturnCode.isSuccess(code)) return videoPath;
//       return null;
//     } catch (e) {
//       debugPrint('FFmpeg error: $e');
//       return null;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final localizations = AppLocalizations.of(context)!;
//
//     // Same as post creation screen: only 60s and Text modes
//     final modeLabels = [
//       localizations.translate('socialCreateMode60s') ?? '60s',
//       localizations.translate('socialCreateModeText') ?? 'Text',
//     ];
//     const selectedModeIndex = 0; // 60s is selected (audio mode)
//
//     return Scaffold(
//       backgroundColor: _backgroundColor,
//       body: Container(
//         color: _backgroundColor,
//         child: Stack(
//           children: [
//             SafeArea(
//               child: Stack(
//                 children: [
//                   // Color palette button - top right (at 299px from left, 50px from top)
//                   Positioned(
//                     left: 299.w,
//                     top: 20.h,
//                     child: GestureDetector(
//                       onTap: () {
//                         setState(() {
//                           _showColorPalette = !_showColorPalette;
//                         });
//                       },
//                       child: Container(
//                         width: 51.w,
//                         height: 51.h,
//                         decoration: BoxDecoration(
//                           color: Colors.black.withOpacity(0.23),
//                           borderRadius: BorderRadius.circular(14.r),
//                         ),
//                         child: Center(
//                           child: SvgPicture.asset(
//                             _colorPaletteIconPath,
//                             width: 28.w,
//                             height: 28.h,
//                             colorFilter: const ColorFilter.mode(
//                               Colors.white,
//                               BlendMode.srcIn,
//                             ),
//                             errorBuilder: (context, error, stackTrace) => Icon(
//                               Icons.palette_outlined,
//                               color: Colors.white,
//                               size: 28.w,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   if (_showColorPalette)
//                     // Color palette - horizontal scrollable row (at 71px from top)
//                     Positioned(
//                       left: 0,
//                       right: 0,
//                       top: 71.h,
//                       child: _ColorPaletteRow(
//                         selectedColor: _backgroundColor,
//                         onColorSelected: (color) {
//                           setState(() {
//                             _backgroundColor = color;
//                           });
//                         },
//                       ),
//                     ),
//                   // Dismiss button (X) - top right (at 80% from left, 51px from top)
//                   Positioned(
//                     left: 20.w,
//                     top: 20.h,
//                     child: GestureDetector(
//                       onTap: () => context.pop(),
//                       child: Container(
//                         width: 50.w,
//                         height: 50.w,
//                         decoration: BoxDecoration(
//                           color: Colors.black.withOpacity(0.23),
//                           borderRadius: BorderRadius.circular(25.r),
//                         ),
//                         child: Center(
//                           child: Icon(
//                             Icons.close,
//                             color: Colors.white,
//                             size: 24.w,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   // Waveform + controls: when recording show waveform + record btn;
//                   // when has recording show waveform + play/pause/seekbar (no record btn)
//                   Positioned(
//                     left: 20.w,
//                     right: 20.w,
//                     top: 260.h,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.stretch,
//                       children: [
//                         _DynamicWaveformRow(
//                           amplitudeLevels: _amplitudeLevels,
//                           isRecording: _isRecording,
//                           isPlaying: _isPlaying,
//                           playPosition: _playPosition,
//                           playDuration: _playDuration,
//                           hasRecording: _recordedFilePath != null,
//                           onPlayPauseTap: _togglePlayback,
//                           onSeek: _seekTo,
//                           onReRecord: _recordedFilePath != null ? _clearRecording : null,
//                         ),
//                         SizedBox(height: 24.h),
//                         if (_recordedFilePath == null || _isRecording)
//                           _RecordVoiceButton(
//                             isRecording: _isRecording,
//                             duration: _recordingDuration,
//                             onTap: _toggleRecording,
//                           ),
//                       ],
//                     ),
//                   ),
//                   // Mode selector tabs
//                   Positioned(
//                     left: 11.w,
//                     bottom: 100.h,
//                     right: 11.w,
//                     child: _ModeSelector(
//                       labels: modeLabels,
//                       selectedIndex: selectedModeIndex,
//                       onModeTap: (index) {
//                         if (index == 0) return; // Already on 60s/Audio
//                         if (index == 1) {
//                           // Text mode - go to create page
//                           context.push(AppRoutes.socialCreate);
//                         }
//                       },
//                     ),
//                   ),
//                   // Add title and post input
//                   Positioned(
//                     left: 20.w,
//                     right: 20.w,
//                     bottom: 40.h,
//                     child: _AddTitleInput(
//                       controller: _titleController,
//                       hasRecordedAudio: _recordedFilePath != null,
//                       isProcessing: _isProcessing,
//                       onPostTap: _navigateToCreatePost,
//                     ),
//                   ),
//                   // Home indicator
//                   Positioned(
//                     left: 0,
//                     right: 0,
//                     bottom: 3.h,
//                     child: const _HomeIndicator(),
//                   ),
//                 ],
//               ),
//             ),
//             if (_isProcessing)
//               Positioned.fill(
//                 child: Container(
//                   color: Colors.black.withOpacity(0.6),
//                   child: Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         const ThemedLoader(useLightColor: true),
//                         SizedBox(height: 16.h),
//                         Text(
//                           localizations.translate('processing') ?? 'Processing...',
//                           style: GoogleFonts.poppins(
//                             fontSize: 14.sp,
//                             color: Colors.white,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// /// Dynamic waveform row: bars during recording, play button + seekbar when stopped
// class _DynamicWaveformRow extends StatefulWidget {
//   const _DynamicWaveformRow({
//     required this.amplitudeLevels,
//     required this.isRecording,
//     required this.isPlaying,
//     required this.playPosition,
//     required this.playDuration,
//     required this.hasRecording,
//     this.onPlayPauseTap,
//     this.onSeek,
//     this.onReRecord,
//   });
//
//   final List<double> amplitudeLevels;
//   final bool isRecording;
//   final bool isPlaying;
//   final Duration playPosition;
//   final Duration playDuration;
//   final bool hasRecording;
//   final VoidCallback? onPlayPauseTap;
//   final void Function(Duration)? onSeek;
//   final VoidCallback? onReRecord;
//
//   @override
//   State<_DynamicWaveformRow> createState() => _DynamicWaveformRowState();
// }
//
// class _DynamicWaveformRowState extends State<_DynamicWaveformRow> {
//
//   String _formatDuration(Duration d) {
//     final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
//     final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
//     return '$m:$s';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Waveform container
//         Container(
//           width: 350.w,
//           height: 69.h,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(14.r),
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(14.r),
//             child: Stack(
//               children: [
//                 Center(
//                   child: Padding(
//                     padding: EdgeInsets.symmetric(vertical: 17.h),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: List.generate(14, (index) {
//                         final level = index < widget.amplitudeLevels.length
//                             ? widget.amplitudeLevels[index]
//                             : 0.15;
//                         final barHeight = (level * 35).clamp(4.0, 35.0);
//                         return Padding(
//                           padding: EdgeInsets.only(right: index < 13 ? 4.w : 0),
//                           child: Align(
//                             alignment: Alignment.bottomCenter,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 80),
//                               width: 20.w,
//                               height: barHeight.h,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(4.r),
//                               ),
//                             ),
//                           ),
//                         );
//                       }),
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   left: 0,
//                   top: 0,
//                   child: Container(
//                     width: 54.w,
//                     height: 69.h,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFD9D9D9).withOpacity(0.68),
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   right: 0,
//                   top: 0,
//                   child: Container(
//                     width: 54.w,
//                     height: 69.h,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFD9D9D9).withOpacity(0.68),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         // Play button + seekbar when we have recording and not recording
//         if (widget.hasRecording && !widget.isRecording) ...[
//           SizedBox(height: 12.h),
//           Row(
//             children: [
//               GestureDetector(
//                 onTap: widget.onPlayPauseTap,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.5),
//                     borderRadius: BorderRadius.circular(14.r),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         widget.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
//                         color: Colors.white,
//                         size: 28.w,
//                       ),
//                       SizedBox(width: 8.w),
//                       Text(
//                         widget.isPlaying ? 'Pause' : 'Play',
//                         style: GoogleFonts.poppins(
//                           fontSize: 13.sp,
//                           fontWeight: FontWeight.w500,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               if (widget.onReRecord != null) ...[
//                 SizedBox(width: 8.w),
//                 GestureDetector(
//                   onTap: widget.onReRecord,
//                   child: Container(
//                     padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
//                     decoration: BoxDecoration(
//                       color: Colors.black.withOpacity(0.5),
//                       borderRadius: BorderRadius.circular(14.r),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(Icons.refresh, color: Colors.white, size: 20.w),
//                         SizedBox(width: 6.w),
//                         Text(
//                           'Re-record',
//                           style: GoogleFonts.poppins(
//                             fontSize: 12.sp,
//                             fontWeight: FontWeight.w500,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//           if (widget.playDuration > Duration.zero) ...[
//             SizedBox(height: 12.h),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       _formatDuration(widget.playPosition),
//                       style: GoogleFonts.poppins(
//                         fontSize: 11.sp,
//                         color: Colors.white.withOpacity(0.9),
//                       ),
//                     ),
//                     Text(
//                       _formatDuration(widget.playDuration),
//                       style: GoogleFonts.poppins(
//                         fontSize: 11.sp,
//                         color: Colors.white.withOpacity(0.9),
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 4.h),
//                 SizedBox(
//                   width: 350.w,
//                   child: SliderTheme(
//                     data: SliderTheme.of(context).copyWith(
//                       activeTrackColor: Colors.white,
//                       inactiveTrackColor: Colors.white.withOpacity(0.5),
//                       thumbColor: Colors.white,
//                       overlayColor: Colors.white.withOpacity(0.2),
//                       trackHeight: 4.h,
//                     ),
//                     child: Slider(
//                       value: (widget.playDuration.inMilliseconds > 0
//                               ? widget.playPosition.inMilliseconds /
//                                   widget.playDuration.inMilliseconds
//                               : 0.0)
//                           .clamp(0.0, 1.0),
//                       onChanged: widget.onSeek != null
//                           ? (value) {
//                               final ms = (value *
//                                       widget.playDuration.inMilliseconds)
//                                   .round();
//                               widget.onSeek!(Duration(milliseconds: ms));
//                             }
//                           : null,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ],
//       ],
//     );
//   }
// }
//
// /// Tap to record voice button
// class _RecordVoiceButton extends StatelessWidget {
//   const _RecordVoiceButton({
//     required this.isRecording,
//     required this.duration,
//     required this.onTap,
//   });
//
//   final bool isRecording;
//   final Duration duration;
//   final VoidCallback onTap;
//
//   String _formatDuration(Duration d) {
//     final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
//     final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
//     return '$m:$s';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 10.h),
//           decoration: BoxDecoration(
//             color: isRecording ? Colors.red : Colors.black,
//             borderRadius: BorderRadius.circular(14.r),
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               SvgPicture.asset(
//                 _SocialAudioRecordPageState._micIconPath,
//                 width: 24.w,
//                 height: 24.h,
//                 colorFilter: const ColorFilter.mode(
//                   Colors.white,
//                   BlendMode.srcIn,
//                 ),
//                 errorBuilder: (context, error, stackTrace) =>
//                     Icon(Icons.mic_rounded, color: Colors.white, size: 24.w),
//               ),
//               SizedBox(width: 5.w),
//               Text(
//                 isRecording ? _formatDuration(duration) : 'Tap to record voice',
//                 style: GoogleFonts.poppins(
//                   fontSize: 13.sp,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white,
//                   letterSpacing: 0.2,
//                   height: 1.4,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// /// Mode selector tabs
// class _ModeSelector extends StatelessWidget {
//   const _ModeSelector({
//     required this.labels,
//     required this.selectedIndex,
//     required this.onModeTap,
//   });
//
//   final List<String> labels;
//   final int selectedIndex;
//   final ValueChanged<int> onModeTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 46.h,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         physics: const BouncingScrollPhysics(),
//         padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
//         itemBuilder: (context, index) {
//           final isSelected = index == selectedIndex;
//           final label = labels[index];
//           final backgroundColor = isSelected
//               ? AppColors.cameraModeSelected
//               : AppColors.cameraModeUnselected;
//
//           return GestureDetector(
//             onTap: () => onModeTap(index),
//             child: Container(
//               padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
//               decoration: BoxDecoration(
//                 color: backgroundColor,
//                 borderRadius: BorderRadius.circular(100.r),
//               ),
//               child: Center(
//                 child: Text(
//                   label,
//                   style: GoogleFonts.poppins(
//                     fontSize: 13.sp,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.white,
//                     letterSpacing: 0.2,
//                     height: 1.4,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//         separatorBuilder: (_, __) => SizedBox(width: 10.w),
//         itemCount: labels.length,
//       ),
//     );
//   }
// }
//
// /// Add title and post input field
// class _AddTitleInput extends StatelessWidget {
//   const _AddTitleInput({
//     required this.controller,
//     this.hasRecordedAudio = false,
//     this.isProcessing = false,
//     this.onPostTap,
//   });
//
//   final TextEditingController controller;
//   final bool hasRecordedAudio;
//   final bool isProcessing;
//   final VoidCallback? onPostTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 52.h,
//       decoration: BoxDecoration(
//         color: const Color(0xFF2A2A2A),
//         borderRadius: BorderRadius.circular(100.r),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Padding(
//               padding: EdgeInsets.only(left: 23.w),
//               child: TextField(
//                 controller: controller,
//                 readOnly: false,
//                 onTap: hasRecordedAudio
//                     ? null
//                     : () => context.go('${AppRoutes.socialNavigation}?index=0'),
//                 style: GoogleFonts.poppins(
//                   fontSize: 15.sp,
//                   fontWeight: FontWeight.w400,
//                   color: const Color(0xFF696969),
//                   height: 1.5,
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Add title and post...',
//                   hintStyle: GoogleFonts.poppins(
//                     fontSize: 15.sp,
//                     fontWeight: FontWeight.w400,
//                     color: const Color(0xFF696969),
//                     height: 1.5,
//                   ),
//                   border: InputBorder.none,
//                   errorBorder: InputBorder.none,
//                   focusedBorder: InputBorder.none,
//                   enabledBorder: InputBorder.none,
//                   disabledBorder: InputBorder.none,
//                 ),
//               ),
//             ),
//           ),
//           GestureDetector(
//             onTap: isProcessing
//                 ? null
//                 : (hasRecordedAudio
//                     ? onPostTap
//                     : () => context.go('${AppRoutes.socialNavigation}?index=0')),
//             child: Container(
//               width: 41.w,
//               height: 41.h,
//               margin: EdgeInsets.only(right: 5.w),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
//                 ),
//                 borderRadius: BorderRadius.circular(100.r),
//               ),
//               child: Center(
//                 child: isProcessing
//                     ? SizedBox(
//                         width: 20.w,
//                         height: 20.w,
//                         child: const ThemedLoader(useLightColor: true, strokeWidth: 2),
//                       )
//                     : SvgPicture.asset(
//                         _SocialAudioRecordPageState._sendIconPath,
//                         width: 24.w,
//                         height: 24.h,
//                         colorFilter: const ColorFilter.mode(
//                           Colors.white,
//                           BlendMode.srcIn,
//                         ),
//                         errorBuilder: (context, error, stackTrace) => Icon(
//                             Icons.send_rounded,
//                             color: Colors.white,
//                             size: 24.w),
//                       ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// /// Color palette row - horizontal scrollable color swatches
// class _ColorPaletteRow extends StatelessWidget {
//   const _ColorPaletteRow({
//     required this.selectedColor,
//     required this.onColorSelected,
//   });
//
//   final Color selectedColor;
//   final ValueChanged<Color> onColorSelected;
//
//   // Color palette based on Figma design (14 colors)
//   static const List<Color> _colors = [
//     Color(0xFFFF7F7F), // Coral/light red
//     Color(0xFFFF69B4), // Pink
//     Color(0xFF00FF00), // Green
//     Color(0xFFFFFF00), // Yellow
//     Color(0xFF0000FF), // Blue
//     Color(0xFF9CAF88), // Sage green
//     Color(0xFFFF0000), // Red
//     Color(0xFF000000), // Black
//     Color(0xFFFF00FF), // Magenta
//     Color(0xFFFF8383), // Light red/pink
//     Color(0xFF8B00FF), // Purple
//     Color(0xFFFFA500), // Orange
//     Color(0xFF00CED1), // Turquoise
//     Color(0xFF808080), // Gray
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 40.h,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         physics: const BouncingScrollPhysics(),
//         padding: EdgeInsets.symmetric(horizontal: 20.w),
//         itemCount: _colors.length,
//         separatorBuilder: (_, __) => SizedBox(width: 3.w),
//         itemBuilder: (context, index) {
//           final color = _colors[index];
//           final isSelected = selectedColor.value == color.value;
//
//           return GestureDetector(
//             onTap: () => onColorSelected(color),
//             child: Container(
//               width: 40.w,
//               height: 40.h,
//               decoration: BoxDecoration(
//                 color: color,
//                 shape: BoxShape.circle,
//                 border: isSelected
//                     ? Border.all(color: Colors.white, width: 2.w)
//                     : null,
//               ),
//               child: isSelected
//                   ? Center(
//                       child: Icon(Icons.check, color: Colors.white, size: 24.w),
//                     )
//                   : null,
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
//
// /// Home indicator
// class _HomeIndicator extends StatelessWidget {
//   const _HomeIndicator();
//
//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: Alignment.bottomCenter,
//       child: Container(
//         width: 124.w,
//         height: 6.h,
//         decoration: BoxDecoration(
//           color: const Color(0xFF2A2A2A),
//           borderRadius: BorderRadius.circular(100.r),
//         ),
//       ),
//     );
//   }
// }

/// Audio recording page for social media content creation
class SocialAudioRecordPage extends StatefulWidget {
  const SocialAudioRecordPage({super.key});

  @override
  State<SocialAudioRecordPage> createState() => _SocialAudioRecordPageState();
}

class _SocialAudioRecordPageState extends State<SocialAudioRecordPage> {
  final TextEditingController _titleController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  String? _recordedFilePath;
  String? _originalRecordedPath;
  String? _filteredTempPath;
  VoiceFilterType _selectedVoiceFilter = VoiceFilterType.original;
  bool _isApplyingVoiceFilter = false;
  late final PageController _filterPageController;
  Timer? _filterApplyDebounce;
  Duration _recordingDuration = Duration.zero;
  Color _backgroundColor = const Color(0xFFFF8383);
  bool _showColorPalette = false;

  /// Dynamic waveform: 14 bars, normalized 0–1 (dBFS -60→0 mapped to 0.05→1)
  List<double> _amplitudeLevels = List.filled(14, 0.15);
  StreamSubscription<Amplitude>? _amplitudeSubscription;

  /// Playback state
  bool _isPlaying = false;
  Duration _playPosition = Duration.zero;
  Duration _playDuration = Duration.zero;

  /// Processing state when creating video from audio (FFmpeg)
  bool _isProcessing = false;

  static const String _micIconPath =
      'assets/icons/social/social_create_mic.svg';
  static const String _sendIconPath =
      'assets/icons/social/social_create_send.svg';
  static const String _colorPaletteIconPath =
      'assets/icons/social/social_create_color_palette.svg';

  static const Color _kNextButtonRed = Color(0xFFD32F2F);
  static const Color _kNextButtonContrast = Color(0xFFE0E0E0);

  /// Red/coral backgrounds need a non-red Next button for visibility.
  bool get _needsContrastingNextButton {
    final r = _backgroundColor.red;
    final g = _backgroundColor.green;
    final b = _backgroundColor.blue;
    return r > 180 && r > g + 40 && r > b + 40;
  }

  Color get _nextButtonBackgroundColor =>
      _needsContrastingNextButton ? _kNextButtonContrast : _kNextButtonRed;

  Color get _nextButtonTextColor =>
      _needsContrastingNextButton ? Colors.black87 : Colors.white;

  VoiceFilterOption get _activeVoiceFilter =>
      VoiceFilterService.optionFor(_selectedVoiceFilter);

  @override
  void initState() {
    super.initState();
    _filterPageController = PageController(
      viewportFraction: 0.22,
      initialPage: VoiceFilterService.indexOf(_selectedVoiceFilter),
    );
    _listenToPlayback();
  }

  @override
  void dispose() {
    _filterApplyDebounce?.cancel();
    _filterPageController.dispose();
    _amplitudeSubscription?.cancel();
    _titleController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _deleteFilteredTempFile();
    super.dispose();
  }

  void _onFilterPageChanged(int index) {
    final filter = VoiceFilterService.options[index].type;
    if (filter == _selectedVoiceFilter) return;

    setState(() => _selectedVoiceFilter = filter);

    _filterApplyDebounce?.cancel();
    _filterApplyDebounce = Timer(const Duration(milliseconds: 280), () {
      if (mounted) _selectVoiceFilter(filter);
    });
  }

  Future<void> _deleteFilteredTempFile() async {
    final path = _filteredTempPath;
    if (path == null || path == _originalRecordedPath) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {}
    _filteredTempPath = null;
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final path =
            '${dir.path}/audio_post_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            sampleRate: 44100,
            bitRate: 128000,
          ),
          path: path,
        );
        if (mounted) {
          setState(() {
            _isRecording = true;
            _recordedFilePath = path;
            _recordingDuration = Duration.zero;
            _amplitudeLevels = List.filled(14, 0.15);
          });
          _updateRecordingDuration();
          _startAmplitudeStream();
        }
      } else {
        AppSnackbar.showError('Microphone permission is required to record.');
      }
    } catch (e) {
      debugPrint('Error starting recording: $e');
      if (mounted) AppSnackbar.showError('Failed to start recording.');
    }
  }

  static const int _maxRecordingSeconds = 60;

  void _startAmplitudeStream() {
    _amplitudeSubscription?.cancel();
    _amplitudeSubscription = _audioRecorder
        .onAmplitudeChanged(const Duration(milliseconds: 80))
        .listen((Amplitude amp) {
          if (!mounted || !_isRecording) return;
          // dBFS -60 to 0 → 0.05 to 1.0
          final normalized = ((amp.current + 60) / 60).clamp(0.05, 1.0);
          setState(() {
            for (int i = 0; i < 13; i++) {
              _amplitudeLevels[i] = _amplitudeLevels[i + 1];
            }
            _amplitudeLevels[13] = normalized;
          });
        });
  }

  void _updateRecordingDuration() {
    if (!_isRecording) return;
    Future.delayed(const Duration(seconds: 1), () {
      if (_isRecording && mounted) {
        final nextDuration = _recordingDuration + const Duration(seconds: 1);
        if (nextDuration.inSeconds >= _maxRecordingSeconds) {
          _stopRecording();
          return;
        }
        setState(() => _recordingDuration = nextDuration);
        _updateRecordingDuration();
      }
    });
  }

  Future<void> _stopRecording() async {
    try {
      _amplitudeSubscription?.cancel();
      _amplitudeSubscription = null;
      final filterUsedForRecording = _selectedVoiceFilter;
      final path = await _audioRecorder.stop();
      if (mounted) {
        final savedPath = path ?? _recordedFilePath;
        setState(() {
          _isRecording = false;
          _recordedFilePath = savedPath;
          _originalRecordedPath = savedPath;
        });
        await _deleteFilteredTempFile();
        if (filterUsedForRecording != VoiceFilterType.original) {
          await _selectVoiceFilter(filterUsedForRecording);
        }
      }
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      if (mounted) setState(() => _isRecording = false);
    }
  }

  Future<void> _seekTo(Duration position) async {
    try {
      await _audioPlayer.seek(position);
    } catch (e) {
      debugPrint('Seek error: $e');
    }
  }

  void _clearRecording() {
    _deleteFilteredTempFile();
    setState(() {
      _recordedFilePath = null;
      _originalRecordedPath = null;
      _selectedVoiceFilter = VoiceFilterType.original;
      _recordingDuration = Duration.zero;
      _playPosition = Duration.zero;
      _playDuration = Duration.zero;
      _amplitudeLevels = List.filled(14, 0.15);
    });
    _audioPlayer.stop();
    if (_filterPageController.hasClients) {
      _filterPageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _selectVoiceFilter(VoiceFilterType filter) async {
    if (_isApplyingVoiceFilter || _isProcessing) return;

    if (_originalRecordedPath == null) {
      setState(() => _selectedVoiceFilter = filter);
      return;
    }

    setState(() {
      _isApplyingVoiceFilter = true;
      _selectedVoiceFilter = filter;
    });

    await _audioPlayer.stop();

    final resultPath = await VoiceFilterService.applyFilter(
      sourcePath: _originalRecordedPath!,
      filter: filter,
    );

    if (!mounted) return;

    if (resultPath == null && filter != VoiceFilterType.original) {
      setState(() {
        _isApplyingVoiceFilter = false;
        _selectedVoiceFilter = VoiceFilterType.original;
        _recordedFilePath = _originalRecordedPath;
      });
      AppSnackbar.showError('Could not apply voice filter. Try again.');
      return;
    }

    await _deleteFilteredTempFile();
    if (resultPath != null && resultPath != _originalRecordedPath) {
      _filteredTempPath = resultPath;
    }

    setState(() {
      _recordedFilePath = resultPath ?? _originalRecordedPath;
      _isApplyingVoiceFilter = false;
      _isPlaying = false;
      _playPosition = Duration.zero;
      _playDuration = Duration.zero;
    });
  }

  Future<void> _togglePlayback() async {
    if (_recordedFilePath == null) return;
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        if (_audioPlayer.processingState == ProcessingState.idle ||
            _audioPlayer.processingState == ProcessingState.completed) {
          await _audioPlayer.setFilePath(_recordedFilePath!);
        }
        await _audioPlayer.play();
      }
      if (mounted) setState(() => _isPlaying = !_isPlaying);
    } catch (e) {
      debugPrint('Playback error: $e');
      if (mounted) AppSnackbar.showError('Failed to play recording.');
    }
  }

  void _listenToPlayback() {
    _audioPlayer.positionStream.listen((position) {
      if (mounted) {
        setState(() {
          _playPosition = position;
          if (_isPlaying) {
            for (int i = 0; i < 14; i++) {
              _amplitudeLevels[i] =
                  (0.3 +
                          0.5 *
                              (0.5 +
                                  0.5 *
                                      math.sin(
                                        2 *
                                                math.pi *
                                                position.inMilliseconds /
                                                600 +
                                            i * 0.5,
                                      )))
                      .clamp(0.1, 1.0);
            }
          }
        });
      }
    });
    _audioPlayer.durationStream.listen((duration) {
      if (mounted && duration != null) setState(() => _playDuration = duration);
    });
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted && state.processingState == ProcessingState.completed) {
        setState(() {
          _isPlaying = false;
          _playPosition = Duration.zero;
        });
      }
    });
  }

  Future<void> _navigateToCreatePost() async {
    if (_recordedFilePath == null || !await File(_recordedFilePath!).exists()) {
      AppSnackbar.showError('Please record audio first.');
      return;
    }
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final videoPath = await _createVideoFromAudio(_recordedFilePath!);
      if (!mounted) return;
      if (videoPath == null) {
        setState(() => _isProcessing = false);
        AppSnackbar.showError('Failed to prepare audio for post.');
        return;
      }
      final audioBgHex =
          '#${_backgroundColor.red.toRadixString(16).padLeft(2, '0')}${_backgroundColor.green.toRadixString(16).padLeft(2, '0')}${_backgroundColor.blue.toRadixString(16).padLeft(2, '0')}';
      setState(() => _isProcessing = false);
      if (!mounted) return;
      context.pushNamed(
        'socialCreatePost',
        extra: <String, dynamic>{
          'images': <SelectedImage>[],
          'videos': [
            SelectedVideo(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              path: videoPath,
            ),
          ],
          'caption': _titleController.text.trim(),
          'audioPath': _recordedFilePath!,
          'audioBg': audioBgHex,
        },
      );
    } catch (e) {
      debugPrint('Error creating video from audio: $e');
      if (mounted) {
        setState(() => _isProcessing = false);
        AppSnackbar.showError('Failed to prepare audio for post.');
      }
    }
  }

  Future<String?> _createVideoFromAudio(String audioPath) async {
    try {
      final dir = await getTemporaryDirectory();
      final imagePath =
          '${dir.path}/audio_thumb_${DateTime.now().millisecondsSinceEpoch}.png';
      final videoPath =
          '${dir.path}/audio_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final color = _backgroundColor;
      final image = img.Image(width: 720, height: 1280);
      img.fill(
        image,
        color: img.ColorRgba8(color.red, color.green, color.blue, 255),
      );
      await File(imagePath).writeAsBytes(img.encodePng(image));
      final cmd =
          '-y -loop 1 -i "$imagePath" -i "$audioPath" -c:v libx264 -tune stillimage -c:a aac -shortest -pix_fmt yuv420p "$videoPath"';
      final session = await FFmpegKit.execute(cmd);
      final code = await session.getReturnCode();
      try {
        await File(imagePath).delete();
      } catch (_) {}
      if (ReturnCode.isSuccess(code)) return videoPath;
      return null;
    } catch (e) {
      debugPrint('FFmpeg error: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    // Same as post creation screen: only 60s and Text modes
    final modeLabels = [
      localizations.translate('socialCreateMode60s') ?? '60s',
      localizations.translate('socialCreateModeText') ?? 'Text',
    ];
    const selectedModeIndex = 0; // 60s is selected (audio mode)

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Container(
        color: _backgroundColor,
        child: Stack(
          children: [
            SafeArea(
              child: Stack(
                children: [
                  // Color palette button - top right (at 299px from left, 50px from top)
                  Positioned(
                    left: 299.w,
                    top: 20.h,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _showColorPalette = !_showColorPalette;
                        });
                      },
                      child: Container(
                        width: 51.w,
                        height: 51.h,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.23),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            _colorPaletteIconPath,
                            width: 28.w,
                            height: 28.h,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.palette_outlined,
                              color: Colors.white,
                              size: 28.w,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_showColorPalette)
                    // Color palette - horizontal scrollable row (at 71px from top)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 71.h,
                      child: _ColorPaletteRow(
                        selectedColor: _backgroundColor,
                        onColorSelected: (color) {
                          setState(() {
                            _backgroundColor = color;
                          });
                        },
                      ),
                    ),
                  // Dismiss button (X) - top right (at 80% from left, 51px from top)
                  Positioned(
                    left: 20.w,
                    top: 20.h,
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 50.w,
                        height: 50.w,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.23),
                          borderRadius: BorderRadius.circular(25.r),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Waveform + controls: when recording show waveform + record btn;
                  // when has recording show waveform + play/pause/seekbar (no record btn)
                  Positioned(
                    left: 15.w,
                    right: 15.w,
                    top: 260.h,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DynamicWaveformRow(
                          amplitudeLevels: _amplitudeLevels,
                          isRecording: _isRecording,
                          isPlaying: _isPlaying,
                          playPosition: _playPosition,
                          playDuration: _playDuration,
                          hasRecording: _recordedFilePath != null,
                          onPlayPauseTap: _togglePlayback,
                          onSeek: _seekTo,
                          onReRecord: _recordedFilePath != null
                              ? _clearRecording
                              : null,
                        ),
                        // SizedBox(height: 24.h),
                        // if (_recordedFilePath == null || _isRecording)
                        //   _RecordVoiceButton(
                        //     isRecording: _isRecording,
                        //     duration: _recordingDuration,
                        //     onTap: _toggleRecording,
                        //   ),
                      ],
                    ),
                  ),
                  if (_isRecording)
                    Positioned(
                      bottom: 210.h,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.pinkAccent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "${60 - _recordingDuration.inSeconds}s",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  if (_isRecording)
                    Positioned(
                      right: 30.w,
                      bottom: 130.h,
                      child: Row(
                        children: [
                          _BlinkDot(), // 👈 blinking red dot
                          SizedBox(width: 6.w),
                          Text(
                            _formatDuration(_recordingDuration),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Positioned(
                    bottom: 72.h,
                    left: 0,
                    right: 0,
                    height: 130.h,
                    child: _isRecording
                        ? Center(child: _buildMainMicButton())
                        : Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 8.h,
                                height: 72.h,
                                child: PageView.builder(
                                  controller: _filterPageController,
                                  onPageChanged: _onFilterPageChanged,
                                  itemCount: VoiceFilterService.options.length,
                                  itemBuilder: (context, index) {
                                    final option =
                                        VoiceFilterService.options[index];
                                    final isCenter =
                                        _selectedVoiceFilter == option.type;
                                    return Center(
                                      child: AnimatedScale(
                                        scale: isCenter ? 1.0 : 0.82,
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        child: _buildFilterThumb(
                                          option: option,
                                          isCenter: isCenter,
                                          isLoading:
                                              _isApplyingVoiceFilter &&
                                              isCenter,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              _buildMainMicButton(),
                            ],
                          ),
                  ),
                  Positioned(
                    left: 20.w,
                    top: 190.h,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20.r,
                          backgroundImage: NetworkImage(
                            "https://i.pravatar.cc/150?img=3", // dynamic later
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          "Your Name",
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  //PLAYBACK UI (BOTTOM - FIGMA STYLE)
                  // if (_recordedFilePath != null && !_isRecording)
                  //   Positioned(
                  //     bottom: 200.h,
                  //     left: 0,
                  //     right: 0,
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         GestureDetector(
                  //           onTap: _togglePlayback,
                  //           child: Container(
                  //             width: 80.w,
                  //             height: 80.w,
                  //             decoration: BoxDecoration(
                  //               shape: BoxShape.circle,
                  //               gradient: const LinearGradient(
                  //                 colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                  //               ),
                  //             ),
                  //             child: Icon(
                  //               _isPlaying ? Icons.pause : Icons.play_arrow,
                  //               color: Colors.white,
                  //               size: 40,
                  //             ),
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // Mode selector tabs
                  // Positioned(
                  //   left: 11.w,
                  //   bottom: 100.h,
                  //   right: 11.w,
                  //   child: _ModeSelector(
                  //     labels: modeLabels,
                  //     selectedIndex: selectedModeIndex,
                  //     onModeTap: (index) {
                  //       if (index == 0) return; // Already on 60s/Audio
                  //       if (index == 1) {
                  //         // Text mode - go to create page
                  //         context.push(AppRoutes.socialCreate);
                  //       }
                  //     },
                  //   ),
                  // ),
                  // // Add title and post input
                  // Positioned(
                  //   left: 20.w,
                  //   right: 20.w,
                  //   bottom: 40.h,
                  //   child: _AddTitleInput(
                  //     controller: _titleController,
                  //     hasRecordedAudio: _recordedFilePath != null,
                  //     isProcessing: _isProcessing,
                  //     onPostTap: _navigateToCreatePost,
                  //   ),
                  // ),
                  // Home indicator
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 3.h,
                    child: const _HomeIndicator(),
                  ),
                ],
              ),
            ),
            if (_isProcessing)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.6),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ThemedLoader(useLightColor: true),
                        SizedBox(height: 16.h),
                        Text(
                          localizations.translate('processing') ??
                              'Processing...',
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (_recordedFilePath != null && !_isRecording)
              Positioned(
                bottom: 40.h,
                left: 20.w,
                right: 20.w,
                child: Row(
                  children: [
                    // Expanded(
                    //   child: Container(
                    //     height: 40.h,
                    //     decoration: BoxDecoration(
                    //       color: Colors.white,
                    //       borderRadius: BorderRadius.circular(30),
                    //     ),
                    //     child: Center(
                    //       child: Text("Your Story",style: TextStyle(color: Colors.black),),
                    //     ),
                    //   ),
                    // ),
                    // SizedBox(width: 10.w),
                    Expanded(
                      child: GestureDetector(
                        onTap: _navigateToCreatePost, // 🔥 MOVED HERE
                        child: Container(
                          height: 40.h,
                          decoration: BoxDecoration(
                            color: _nextButtonBackgroundColor,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Center(
                            child: Text(
                              "Next",
                              style: TextStyle(color: _nextButtonTextColor),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterThumb({
    required VoiceFilterOption option,
    required bool isCenter,
    required bool isLoading,
  }) {
    return Container(
      width: 56.w,
      height: 56.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: option.gradientColors,
        ),
        border: isCenter
            ? Border.all(color: Colors.white, width: 3)
            : Border.all(color: Colors.white38, width: 1),
        boxShadow: isCenter
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: isLoading
          ? Center(
              child: SizedBox(
                width: 22.w,
                height: 22.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            )
          : Icon(option.icon, color: Colors.white, size: 26.w),
    );
  }

  Widget _buildMainMicButton() {
    final option = _activeVoiceFilter;
    return GestureDetector(
      onTap: _toggleRecording,
      child: Container(
        width: 90.w,
        height: 90.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: option.gradientColors,
          ),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: _isRecording
              ? Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                )
              : Icon(option.icon, color: Colors.white, size: 34.w),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

/// Dynamic waveform row: bars during recording, play button + seekbar when stopped
class _DynamicWaveformRow extends StatefulWidget {
  const _DynamicWaveformRow({
    required this.amplitudeLevels,
    required this.isRecording,
    required this.isPlaying,
    required this.playPosition,
    required this.playDuration,
    required this.hasRecording,
    this.onPlayPauseTap,
    this.onSeek,
    this.onReRecord,
  });

  final List<double> amplitudeLevels;
  final bool isRecording;
  final bool isPlaying;
  final Duration playPosition;
  final Duration playDuration;
  final bool hasRecording;
  final VoidCallback? onPlayPauseTap;
  final void Function(Duration)? onSeek;
  final VoidCallback? onReRecord;

  @override
  State<_DynamicWaveformRow> createState() => _DynamicWaveformRowState();
}

class _DynamicWaveformRowState extends State<_DynamicWaveformRow> {
  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Waveform container
        // Container(
        //   // width: 350.w,
        //   // height: 69.h,
        //   // decoration: BoxDecoration(
        //   //   color: Colors.white.withOpacity(0.1),
        //   //   borderRadius: BorderRadius.circular(14.r),
        //   // ),
        //   width: double.infinity,
        //   height: 140.h,
        //   decoration: BoxDecoration(
        //     color: Colors.white.withOpacity(0.12),
        //     borderRadius: BorderRadius.circular(24.r),
        //     border: Border.all(
        //       color: Colors.white.withOpacity(0.2),
        //     ),
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.black.withOpacity(0.15),
        //         blurRadius: 20,
        //         offset: Offset(0, 10),
        //       )
        //     ],
        //   ),
        //   child: ClipRRect(
        //     borderRadius: BorderRadius.circular(14.r),
        //     child: Stack(
        //       children: [
        //         Center(
        //           child: Padding(
        //             padding: EdgeInsets.symmetric(vertical: 17.h),
        //             child: Row(
        //               mainAxisSize: MainAxisSize.min,
        //               children: List.generate(14, (index) {
        //                 final level = index < widget.amplitudeLevels.length
        //                     ? widget.amplitudeLevels[index]
        //                     : 0.15;
        //                 // final barHeight = (level * 35).clamp(4.0, 35.0);
        //                 final barHeight = (level * 60).clamp(6.0, 60.0);
        //                 return Padding(
        //                   padding: EdgeInsets.only(right: index < 13 ? 4.w : 0),
        //                   child: Align(
        //                     alignment: Alignment.bottomCenter,
        //                     child: AnimatedContainer(
        //                       duration: const Duration(milliseconds: 80),
        //                       width: 20.w,
        //                       height: barHeight.h,
        //                       decoration: BoxDecoration(
        //                         color: Colors.white,
        //                         borderRadius: BorderRadius.circular(4.r),
        //                       ),
        //                     ),
        //                   ),
        //                 );
        //               }),
        //             ),
        //           ),
        //         ),
        //         Positioned(
        //           left: 0,
        //           top: 0,
        //           child: Container(
        //             width: 54.w,
        //             height: 69.h,
        //             decoration: BoxDecoration(
        //               color: const Color(0xFFD9D9D9).withOpacity(0.68),
        //             ),
        //           ),
        //         ),
        //         Positioned(
        //           right: 0,
        //           top: 0,
        //           child: Container(
        //             width: 54.w,
        //             height: 69.h,
        //             decoration: BoxDecoration(
        //               color: const Color(0xFFD9D9D9).withOpacity(0.68),
        //             ),
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
        ///second design
        // Container(
        //   width: double.infinity,
        //   height: 140.h,
        //   decoration: BoxDecoration(
        //     color: Colors.white.withOpacity(0.12),
        //     borderRadius: BorderRadius.circular(24.r),
        //     border: Border.all(
        //       color: Colors.white.withOpacity(0.2),
        //     ),
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.black.withOpacity(0.15),
        //         blurRadius: 20,
        //         offset: const Offset(0, 10),
        //       ),
        //       // subtle inner glow (figma feel)
        //       BoxShadow(
        //         color: Colors.white.withOpacity(0.05),
        //         blurRadius: 10,
        //         offset: const Offset(0, -2),
        //       ),
        //     ],
        //   ),
        //   child: ClipRRect(
        //     borderRadius: BorderRadius.circular(24.r), // ✅ FIXED
        //     child: Center(
        //       child: SizedBox(
        //         height: 70.h,
        //         child: Row(
        //           mainAxisAlignment: MainAxisAlignment.center,
        //           children: List.generate(40, (index) {
        //             final level = index < widget.amplitudeLevels.length
        //                 ? widget.amplitudeLevels[index % widget.amplitudeLevels.length]
        //                 : 0.2;
        //
        //             final height = (level * 50).clamp(8.0, 50.0);
        //
        //             return Padding(
        //               padding: EdgeInsets.symmetric(horizontal: 2.w),
        //               child: AnimatedContainer(
        //                 duration: const Duration(milliseconds: 80),
        //                 width: 3.w, // ✅ thin lines
        //                 height: height.h,
        //                 decoration: BoxDecoration(
        //                   color: Colors.white.withOpacity(0.9),
        //                   borderRadius: BorderRadius.circular(20.r), // ✅ rounded
        //                 ),
        //               ),
        //             );
        //           }),
        //         ),
        //       ),
        //     ),
        //   ),
        // )
        Container(
          width: double.infinity,
          height: 180.h,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: Center(
              child: SizedBox(
                height: 70.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(36, (i) {
                    /// 🔥 center-based symmetric wave
                    final mid = 18;
                    final distance = (i - mid).abs();

                    final base = widget
                        .amplitudeLevels[i % widget.amplitudeLevels.length];

                    final factor = (1 - (distance / mid)).clamp(0.2, 1.0);

                    final height = (base * factor * 60).clamp(6.0, 60.0);

                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 80),
                        width: 5.w,
                        height: height.h,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        // Play button + seekbar when we have recording and not recording
        // if (widget.hasRecording && !widget.isRecording) ...[
        //   SizedBox(height: 12.h),
        //   Row(
        //     children: [
        //       GestureDetector(
        //         onTap: widget.onPlayPauseTap,
        //         child: Container(
        //           padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        //           decoration: BoxDecoration(
        //             color: Colors.black.withOpacity(0.5),
        //             borderRadius: BorderRadius.circular(14.r),
        //           ),
        //           child: Row(
        //             mainAxisSize: MainAxisSize.min,
        //             children: [
        //               Icon(
        //                 widget.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
        //                 color: Colors.white,
        //                 size: 28.w,
        //               ),
        //               SizedBox(width: 8.w),
        //               Text(
        //                 widget.isPlaying ? 'Pause' : 'Play',
        //                 style: GoogleFonts.poppins(
        //                   fontSize: 13.sp,
        //                   fontWeight: FontWeight.w500,
        //                   color: Colors.white,
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       ),
        //       if (widget.onReRecord != null) ...[
        //         SizedBox(width: 8.w),
        //         GestureDetector(
        //           onTap: widget.onReRecord,
        //           child: Container(
        //             padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        //             decoration: BoxDecoration(
        //               color: Colors.black.withOpacity(0.5),
        //               borderRadius: BorderRadius.circular(14.r),
        //             ),
        //             child: Row(
        //               mainAxisSize: MainAxisSize.min,
        //               children: [
        //                 Icon(Icons.refresh, color: Colors.white, size: 20.w),
        //                 SizedBox(width: 6.w),
        //                 Text(
        //                   'Re-record',
        //                   style: GoogleFonts.poppins(
        //                     fontSize: 12.sp,
        //                     fontWeight: FontWeight.w500,
        //                     color: Colors.white,
        //                   ),
        //                 ),
        //               ],
        //             ),
        //           ),
        //         ),
        //       ],
        //     ],
        //   ),
        //   if (widget.playDuration > Duration.zero) ...[
        //     SizedBox(height: 12.h),
        //     Column(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Row(
        //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //           children: [
        //             Text(
        //               _formatDuration(widget.playPosition),
        //               style: GoogleFonts.poppins(
        //                 fontSize: 11.sp,
        //                 color: Colors.white.withOpacity(0.9),
        //               ),
        //             ),
        //             Text(
        //               _formatDuration(widget.playDuration),
        //               style: GoogleFonts.poppins(
        //                 fontSize: 11.sp,
        //                 color: Colors.white.withOpacity(0.9),
        //               ),
        //             ),
        //           ],
        //         ),
        //         SizedBox(height: 4.h),
        //         SizedBox(
        //           width: 350.w,
        //           child: SliderTheme(
        //             data: SliderTheme.of(context).copyWith(
        //               activeTrackColor: Colors.white,
        //               inactiveTrackColor: Colors.white.withOpacity(0.5),
        //               thumbColor: Colors.white,
        //               overlayColor: Colors.white.withOpacity(0.2),
        //               trackHeight: 4.h,
        //             ),
        //             child: Slider(
        //               value: (widget.playDuration.inMilliseconds > 0
        //                   ? widget.playPosition.inMilliseconds /
        //                   widget.playDuration.inMilliseconds
        //                   : 0.0)
        //                   .clamp(0.0, 1.0),
        //               onChanged: widget.onSeek != null
        //                   ? (value) {
        //                 final ms = (value *
        //                     widget.playDuration.inMilliseconds)
        //                     .round();
        //                 widget.onSeek!(Duration(milliseconds: ms));
        //               }
        //                   : null,
        //             ),
        //           ),
        //         ),
        //       ],
        //     ),
        //   ],
        // ],
      ],
    );
  }
}

class _BlinkDot extends StatefulWidget {
  @override
  State<_BlinkDot> createState() => _BlinkDotState();
}

class _BlinkDotState extends State<_BlinkDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 8.w,
        height: 8.w,
        decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
      ),
    );
  }
}

/// Tap to record voice button
class _RecordVoiceButton extends StatelessWidget {
  const _RecordVoiceButton({
    required this.isRecording,
    required this.duration,
    required this.onTap,
  });

  final bool isRecording;
  final Duration duration;
  final VoidCallback onTap;

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isRecording ? Colors.red : Colors.black,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                _SocialAudioRecordPageState._micIconPath,
                width: 24.w,
                height: 24.h,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.mic_rounded, color: Colors.white, size: 24.w),
              ),
              SizedBox(width: 5.w),
              Text(
                isRecording ? _formatDuration(duration) : 'Tap to record voice',
                style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mode selector tabs
class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.labels,
    required this.selectedIndex,
    required this.onModeTap,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onModeTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          final label = labels[index];
          final backgroundColor = isSelected
              ? AppColors.cameraModeSelected
              : AppColors.cameraModeUnselected;

          return GestureDetector(
            onTap: () => onModeTap(index),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Center(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemCount: labels.length,
      ),
    );
  }
}

/// Add title and post input field
class _AddTitleInput extends StatelessWidget {
  const _AddTitleInput({
    required this.controller,
    this.hasRecordedAudio = false,
    this.isProcessing = false,
    this.onPostTap,
  });

  final TextEditingController controller;
  final bool hasRecordedAudio;
  final bool isProcessing;
  final VoidCallback? onPostTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 23.w),
              child: TextField(
                controller: controller,
                readOnly: false,
                onTap: hasRecordedAudio
                    ? null
                    : () => context.go('${AppRoutes.socialNavigation}?index=0'),
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF696969),
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: 'Add title and post...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF696969),
                    height: 1.5,
                  ),
                  border: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: isProcessing
                ? null
                : (hasRecordedAudio
                      ? onPostTap
                      : () => context.go(
                          '${AppRoutes.socialNavigation}?index=0',
                        )),
            child: Container(
              width: 41.w,
              height: 41.h,
              margin: EdgeInsets.only(right: 5.w),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                ),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Center(
                child: isProcessing
                    ? SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: const ThemedLoader(
                          useLightColor: true,
                          strokeWidth: 2,
                        ),
                      )
                    : SvgPicture.asset(
                        _SocialAudioRecordPageState._sendIconPath,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 24.w,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Color palette row - horizontal scrollable color swatches
class _ColorPaletteRow extends StatelessWidget {
  const _ColorPaletteRow({
    required this.selectedColor,
    required this.onColorSelected,
  });

  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;

  // Color palette based on Figma design (14 colors)
  static const List<Color> _colors = [
    Color(0xFFFF7F7F), // Coral/light red
    Color(0xFFFF69B4), // Pink
    Color(0xFF00FF00), // Green
    Color(0xFFFFFF00), // Yellow
    Color(0xFF0000FF), // Blue
    Color(0xFF9CAF88), // Sage green
    Color(0xFFFF0000), // Red
    Color(0xFF000000), // Black
    Color(0xFFFF00FF), // Magenta
    Color(0xFFFF8383), // Light red/pink
    Color(0xFF8B00FF), // Purple
    Color(0xFFFFA500), // Orange
    Color(0xFF00CED1), // Turquoise
    Color(0xFF808080), // Gray
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: _colors.length,
        separatorBuilder: (_, __) => SizedBox(width: 3.w),
        itemBuilder: (context, index) {
          final color = _colors[index];
          final isSelected = selectedColor.value == color.value;

          return GestureDetector(
            onTap: () => onColorSelected(color),
            child: Container(
              width: 40.w,
              height: 40.h,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: Colors.white, width: 2.w)
                    : null,
              ),
              child: isSelected
                  ? Center(
                      child: Icon(Icons.check, color: Colors.white, size: 24.w),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// Home indicator
class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: 124.w,
        height: 6.h,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(100.r),
        ),
      ),
    );
  }
}
