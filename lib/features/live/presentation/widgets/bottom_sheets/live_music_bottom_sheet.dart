import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/services/audius_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';

/// Host-facing background music picker for a live broadcast. Backed by
/// [LiveStreamingRepository], which is the single source of truth for
/// what's currently mixing, paused, or at what volume — this widget only
/// tracks which [Song] the currently-playing URL corresponds to, purely
/// for display (title/artist/art) since the repository only stores a URL.
class LiveMusicBottomSheet extends StatefulWidget {
  const LiveMusicBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const LiveMusicBottomSheet(),
    );
  }

  @override
  State<LiveMusicBottomSheet> createState() => _LiveMusicBottomSheetState();
}

class _LiveMusicBottomSheetState extends State<LiveMusicBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final LiveStreamingRepository _rtcService = sl<LiveStreamingRepository>();
  final AudiusService _audiusService = AudiusService.instance;

  List<Song> _songs = [];
  bool _isLoading = false;
  bool _hasError = false;
  Timer? _searchDebounce;

  /// Metadata for whatever track the repository reports as current, so the
  /// "now playing" bar can show a title/artist/art instead of a bare URL.
  Song? _currentSong;

  /// Guards a single tile against overlapping start/stop taps while the
  /// previous action is still in flight.
  bool _actionInFlight = false;

  @override
  void initState() {
    super.initState();
    _loadTrending();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> _loadTrending() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final songs = await _audiusService.getTrendingTracks();
      if (!mounted) return;
      setState(() {
        _songs = songs;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.isEmpty) {
      _loadTrending();
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (mounted) setState(() => _isLoading = true);
      try {
        final songs = await _audiusService.searchTracks(query: value);
        if (!mounted) return;
        setState(() {
          _songs = songs;
          _isLoading = false;
          _hasError = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    });
  }

  Future<void> _play(Song song) async {
    if (_actionInFlight || song.streamUrl == null) return;
    _actionInFlight = true;
    _currentSong = song;
    final success = await _rtcService.startBackgroundMusic(song.streamUrl!);
    _actionInFlight = false;
    if (!success && mounted) {
      _currentSong = null;
      _showMessage('Could not play this track. Please try another.');
    }
  }

  Future<void> _pause() async {
    if (_actionInFlight) return;
    _actionInFlight = true;
    final success = await _rtcService.pauseBackgroundMusic();
    _actionInFlight = false;
    if (!success && mounted) _showMessage('Could not pause music.');
  }

  Future<void> _resume() async {
    if (_actionInFlight) return;
    _actionInFlight = true;
    final success = await _rtcService.resumeBackgroundMusic();
    _actionInFlight = false;
    if (!success && mounted) _showMessage('Could not resume music.');
  }

  Future<void> _stop() async {
    if (_actionInFlight) return;
    _actionInFlight = true;
    await _rtcService.stopBackgroundMusic();
    _actionInFlight = false;
    if (mounted) setState(() => _currentSong = null);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Column(
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 64.w,
            height: 5.h,
            decoration: BoxDecoration(
              color: Colors.grey.shade700,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          SizedBox(height: 22.h),
          Text(
            "Background Music",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: 18.h),
          Divider(color: Colors.white.withValues(alpha: .12), height: 1),
          Padding(
            padding: EdgeInsets.all(20.w),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search music",
                hintStyle: GoogleFonts.poppins(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: const Color(0xff1B1B1B),
                contentPadding: EdgeInsets.zero,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.r),
                  borderSide: BorderSide(
                    color: Colors.white.withValues(alpha: .12),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.r),
                  borderSide: BorderSide(
                    color: Colors.white.withValues(alpha: .20),
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: _buildBody()),
          _buildNowPlayingBar(),
          _buildVolumeControl(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF467E)),
      );
    }
    if (_hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off, color: Colors.white38, size: 32.w),
            SizedBox(height: 8.h),
            Text(
              "Couldn't load music",
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: _loadTrending,
              child: Text(
                'Retry',
                style: GoogleFonts.poppins(color: const Color(0xFFFF467E)),
              ),
            ),
          ],
        ),
      );
    }
    if (_songs.isEmpty) {
      return Center(
        child: Text(
          "No music found",
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      itemCount: _songs.length,
      itemBuilder: (context, index) => _musicTile(_songs[index]),
    );
  }

  Widget _buildNowPlayingBar() {
    return ListenableBuilder(
      listenable: _rtcService,
      builder: (context, _) {
        if (_rtcService.currentMusicPath == null)
          return const SizedBox.shrink();
        final song = _currentSong;
        return Container(
          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: const Color(0xFFFF467E).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: const Color(0xFFFF467E).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _rtcService.isMusicPlaying
                    ? Icons.graphic_eq
                    : Icons.pause_circle_outline,
                color: const Color(0xFFFF467E),
                size: 20.w,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      song?.title ?? 'Background track',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.sp,
                      ),
                    ),
                    Text(
                      _rtcService.isMusicPlaying ? 'Now playing' : 'Paused',
                      style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  _rtcService.isMusicPlaying
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill,
                  color: Colors.white,
                  size: 26.w,
                ),
                onPressed: _rtcService.isMusicPlaying ? _pause : _resume,
              ),
              IconButton(
                icon: Icon(
                  Icons.stop_circle,
                  color: Colors.white70,
                  size: 26.w,
                ),
                onPressed: _stop,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _musicTile(Song song) {
    return ListenableBuilder(
      listenable: _rtcService,
      builder: (context, _) {
        final isCurrent =
            _rtcService.currentMusicPath != null &&
            _rtcService.currentMusicPath == song.streamUrl;
        final isPlayingThis = isCurrent && _rtcService.isMusicPlaying;
        final isPausedThis = isCurrent && _rtcService.isMusicPaused;

        return ListTile(
          contentPadding: EdgeInsets.symmetric(vertical: 4.h),
          selected: isCurrent,
          selectedTileColor: Colors.white.withValues(alpha: 0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
          leading: Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: Colors.grey.shade900,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: song.albumArtUrl != null && song.albumArtUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: AppCachedNetworkImage(
                      imageUrl: song.albumArtUrl!,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Icon(Icons.music_note, color: Color(0xFFFF467E)),
          ),
          title: Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
          ),
          subtitle: Text(
            song.artistName ?? "Unknown Artist",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12.sp),
          ),
          trailing: IconButton(
            icon: Icon(
              isPlayingThis
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_fill,
              color: const Color(0xFFFF467E),
              size: 32.w,
            ),
            onPressed: () {
              if (isPlayingThis) {
                _pause();
              } else if (isPausedThis) {
                _resume();
              } else {
                _play(song);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildVolumeControl() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20.w,
        10.h,
        20.w,
        MediaQuery.of(context).padding.bottom + 10.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B1B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Music Volume",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
              const Icon(Icons.volume_up, color: Colors.white54, size: 16),
            ],
          ),
          ListenableBuilder(
            listenable: _rtcService,
            builder: (context, _) {
              return Slider(
                value: _rtcService.musicVolume.toDouble(),
                min: 0,
                max: 100,
                activeColor: const Color(0xFFFF467E),
                inactiveColor: Colors.white10,
                onChanged: (value) {
                  _rtcService.adjustMusicVolume(value.toInt());
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
