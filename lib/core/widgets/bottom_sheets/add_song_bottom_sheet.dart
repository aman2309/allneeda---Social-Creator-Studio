import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mr_amani_customer_app/core/services/audius_service.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/shimmer_list_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Song data model
class Song {
  const Song({
    required this.title,
    required this.albumArtPath,
    required this.albumArtOverlayPath,
    this.albumArtUrl,
    this.trackId,
    this.artistName,
    this.duration,
    this.permalink,
    this.streamUrl,
  });

  final String title;
  final String albumArtPath; // For backward compatibility with asset paths
  final String albumArtOverlayPath; // For backward compatibility
  final String? albumArtUrl; // Network image URL from API
  final String? trackId;
  final String? artistName;
  final int? duration; // Duration in seconds
  final String? permalink;
  final String? streamUrl; // Audio stream URL for playback
}

/// Bottom sheet for adding songs
class AddSongBottomSheet extends StatefulWidget {
  const AddSongBottomSheet({super.key, this.parentContext});

  final BuildContext? parentContext;

  static Future<Song?> show(BuildContext context) async {
    // Show the song selection bottom sheet
    final bottomSheetResult = await showModalBottomSheet<Song>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      builder: (bottomSheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: AddSongBottomSheet(parentContext: context),
      ),
    );

    // Return the selected song directly without waveform selection
    return bottomSheetResult;
  }

  @override
  State<AddSongBottomSheet> createState() => _AddSongBottomSheetState();
}

class _AddSongBottomSheetState extends State<AddSongBottomSheet> {
  final AudiusService _audiusService = AudiusService.instance;

  // ✅ CACHE
  static List<Song> _cachedSongs = [];
  static bool _hasLoadedOnce = false;

  List<Song> _songs = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Search functionality
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounceTimer;
  bool _isSearching = false;
  String _currentSearchQuery = '';

  // Audio player for preview
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingTrackId;
  bool _isPlaying = false;
  bool _isLoadingAudio = false;

  // @override
  // void initState() {
  //   super.initState();
  //   _loadTrendingTracks();
  //   _searchController.addListener(_onSearchChanged);
  //   _audioPlayer.playerStateStream.listen((state) {
  //     if (mounted) {
  //       setState(() {
  //         _isPlaying = state.playing;
  //         _isLoadingAudio =
  //             state.processingState == ProcessingState.loading ||
  //             state.processingState == ProcessingState.buffering;
  //       });
  //     }
  //   });
  // }

  @override
  void initState() {
    super.initState();

    // ✅ Agar pehle load ho chuka hai to shimmer skip karo
    if (_hasLoadedOnce && _cachedSongs.isNotEmpty) {
      _songs = _cachedSongs;
      _isLoading = false;
    } else {
      _loadTrendingTracks(isFirstLoad: true);
    }

    _searchController.addListener(_onSearchChanged);

    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          _isLoadingAudio =
              state.processingState == ProcessingState.loading ||
              state.processingState == ProcessingState.buffering;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();

    // Cancel previous timer
    _searchDebounceTimer?.cancel();

    if (query.isEmpty) {
      // If search is empty, load trending tracks
      setState(() {
        _isSearching = false;
        _currentSearchQuery = '';
      });
      _loadTrendingTracks();
      return;
    }

    // Debounce search - wait 500ms after user stops typing
    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && query == _searchController.text.trim()) {
        _performSearch(query);
      }
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      _loadTrendingTracks();
      return;
    }

    setState(() {
      _isLoading = true;
      _isSearching = true;
      _currentSearchQuery = query;
      _errorMessage = null;
    });

    try {
      final tracks = await _audiusService.searchTracks(query: query, limit: 50);

      if (mounted) {
        setState(() {
          _songs = tracks;
          _isLoading = false;
          if (tracks.isEmpty) {
            _errorMessage = 'No tracks found for "$query"';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to search tracks. Please try again.';
        });
      }
    }
  }

  // Future<void> _loadTrendingTracks() async {
  //   setState(() {
  //     _isLoading = true;
  //     _errorMessage = null;
  //   });
  //
  //   try {
  //     final tracks = await _audiusService.getTrendingTracks(
  //       limit: 50,
  //       time: 'week',
  //     );
  //
  //     if (mounted) {
  //       setState(() {
  //         _songs = tracks;
  //         _isLoading = false;
  //         if (tracks.isEmpty) {
  //           _errorMessage = 'No tracks found';
  //         }
  //       });
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       setState(() {
  //         _isLoading = false;
  //         _errorMessage = 'Failed to load tracks. Please try again.';
  //       });
  //     }
  //   }
  // }

  Future<void> _loadTrendingTracks({bool isFirstLoad = false}) async {
    // ✅ First time → shimmer
    // ✅ Next time → normal loader (optional)
    setState(() {
      _isLoading = isFirstLoad;
      _errorMessage = null;
    });

    try {
      final tracks = await _audiusService.getTrendingTracks(
        limit: 50,
        time: 'week',
      );

      if (mounted) {
        setState(() {
          _songs = tracks;
          _cachedSongs = tracks; // ✅ cache save
          _hasLoadedOnce = true; // ✅ mark loaded
          _isLoading = false;

          if (tracks.isEmpty) {
            _errorMessage = 'No tracks found';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load tracks. Please try again.';
        });
      }
    }
  }

  Future<void> _togglePlayPause(Song song) async {
    if (song.streamUrl == null || song.streamUrl!.isEmpty) {
      return;
    }

    try {
      // If clicking on the same song, toggle play/pause
      if (_currentlyPlayingTrackId == song.trackId) {
        if (_isPlaying) {
          await _audioPlayer.pause();
        } else {
          await _audioPlayer.play();
        }
      } else {
        // Stop current playback and play new song
        await _audioPlayer.stop();
        setState(() {
          _currentlyPlayingTrackId = song.trackId;
          _isLoadingAudio = true;
        });

        await _audioPlayer.setUrl(song.streamUrl!);
        await _audioPlayer.play();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to play audio: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _currentlyPlayingTrackId = null;
        _isLoadingAudio = false;
      });
    }
  }

  void _stopPlayback() {
    _audioPlayer.stop();
    setState(() {
      _currentlyPlayingTrackId = null;
      _isPlaying = false;
    });
  }

  void _onAddClicked(Song song) {
    // Stop any playing audio
    _stopPlayback();
    // Ensure song has streamUrl for playback (API may not always return it)
    final songToReturn =
        (song.streamUrl == null || song.streamUrl!.isEmpty) &&
            song.trackId != null &&
            song.trackId!.isNotEmpty
        ? Song(
            title: song.title,
            albumArtPath: song.albumArtPath,
            albumArtOverlayPath: song.albumArtOverlayPath,
            albumArtUrl: song.albumArtUrl,
            trackId: song.trackId,
            artistName: song.artistName,
            duration: song.duration,
            permalink: song.permalink,
            streamUrl: _audiusService.getStreamUrl(song.trackId!),
          )
        : song;
    Navigator.of(context).pop(songToReturn);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _HeaderSection(
              onClose: () {
                _stopPlayback();
                Navigator.of(context).pop();
              },
            ),
            SizedBox(height: 18.h),
            // Search field
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: _SearchField(controller: _searchController),
            ),
            SizedBox(height: 15.h),
            // Suggestions/Search Results label
            if (_isSearching && _currentSearchQuery.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(left: 23.w),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Search Results for "${_currentSearchQuery}"',
                    style: GoogleFonts.roboto(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF696969),
                      height: 16 / 14,
                    ),
                  ),
                ),
              )
            else if (!_isSearching)
              Padding(
                padding: EdgeInsets.only(left: 23.w),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Suggestions',
                    style: GoogleFonts.roboto(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF696969),
                      height: 16 / 14,
                    ),
                  ),
                ),
              ),
            // Songs list - flexible to take remaining space
            Flexible(child: _buildSongsList()),
            SizedBox(height: 20.h),
            // Bottom indicator
            Container(
              width: 124.w,
              height: 6.h,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSongsList() {
    // if (_isLoading) {
    //   return SizedBox(
    //     height: 400.h,
    //     child: const ShimmerSongListLoader(itemCount: 8),
    //   );
    // }
    // ✅ Sirf first time shimmer
    if (_isLoading && !_hasLoadedOnce) {
      return SizedBox(
        height: 400.h,
        child: const ShimmerSongListLoader(itemCount: 8),
      );
    }

    // ✅ Second time normal loader (optional)
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return SizedBox(
        height: 200.h,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _errorMessage!,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: const Color(0xFF696969),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _loadTrendingTracks,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2A2A2A),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_songs.isEmpty) {
      return SizedBox(
        height: 200.h,
        child: Center(
          child: Text(
            'No tracks available',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: const Color(0xFF696969),
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: false,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      itemCount: _songs.length,
      itemBuilder: (context, index) {
        final song = _songs[index];
        final isCurrentlyPlaying = _currentlyPlayingTrackId == song.trackId;
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 15.h),
          child: _SongItem(
            song: song,
            onAdd: () => _onAddClicked(song),
            onPlayPause: () => _togglePlayPause(song),
            isPlaying: isCurrentlyPlaying && _isPlaying,
            isLoading: isCurrentlyPlaying && _isLoadingAudio,
          ),
        );
      },
      separatorBuilder: (context, index) =>
          Divider(color: const Color(0xFF696969), height: 1.h, thickness: 1),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF696969).withValues(alpha: 0.3),
            offset: Offset(0, 1.h),
            blurRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 23.w),
        child: Row(
          children: [
            Text(
              'Add Song',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 24 / 20,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onClose,
              child: SvgPicture.asset(
                'assets/icons/social/add_song_close.svg',
                width: 24.w,
                height: 24.h,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.close, color: Colors.white, size: 24.w),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: TextField(
        controller: controller,
        style: GoogleFonts.poppins(
          fontSize: 16.sp,
          fontWeight: FontWeight.w400,
          color: Colors.white,
          height: 24 / 16,
        ),
        decoration: InputDecoration(
          hintText: 'Search Song',
          hintStyle: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF696969),
            height: 24 / 16,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 23.w,
            vertical: 13.h,
          ),
          border: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          suffixIcon: Padding(
            padding: EdgeInsets.only(right: 14.w),
            child: SvgPicture.asset(
              'assets/icons/social/add_song_search.svg',
              width: 24.w,
              height: 24.h,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.search, color: Colors.white, size: 24.w),
            ),
          ),
        ),
      ),
    );
  }
}

class _SongItem extends StatelessWidget {
  const _SongItem({
    required this.song,
    required this.onAdd,
    this.onPlayPause,
    this.isPlaying = false,
    this.isLoading = false,
  });

  final Song song;
  final VoidCallback onAdd;
  final VoidCallback? onPlayPause;
  final bool isPlaying;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onAdd,
      child: Row(
        children: [
          // Album art
          SizedBox(
            width: 54.w,
            height: 42.h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Main album art (circular, positioned on top)
                Positioned(
                  left: 7.w,
                  top: 3.h,
                  child: Container(
                    width: 39.w,
                    height: 39.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child:
                          song.albumArtUrl != null &&
                              song.albumArtUrl!.isNotEmpty
                          ? Image.network(
                              song.albumArtUrl!,
                              width: 39.w,
                              height: 39.h,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      width: 39.w,
                                      height: 39.h,
                                      color: Colors.grey[800],
                                      child: Center(
                                        child: ThemedLoader(
                                          value:
                                              loadingProgress
                                                      .expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                              : null,
                                          strokeWidth: 2,
                                          useLightColor: true,
                                        ),
                                      ),
                                    );
                                  },
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 39.w,
                                    height: 39.h,
                                    color: Colors.grey[800],
                                    child: Icon(
                                      Icons.music_note,
                                      color: Colors.white,
                                      size: 20.w,
                                    ),
                                  ),
                            )
                          : song.albumArtPath.isNotEmpty
                          ? Image.asset(
                              song.albumArtPath,
                              width: 39.w,
                              height: 39.h,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 39.w,
                                    height: 39.h,
                                    color: Colors.grey[800],
                                    child: Icon(
                                      Icons.music_note,
                                      color: Colors.white,
                                      size: 20.w,
                                    ),
                                  ),
                            )
                          : Container(
                              width: 39.w,
                              height: 39.h,
                              color: Colors.grey[800],
                              child: Icon(
                                Icons.music_note,
                                color: Colors.white,
                                size: 20.w,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          // Song title
          Expanded(
            child: Text(
              song.title,
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.4,
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 10.w),
          // Play/Pause button
          if (onPlayPause != null &&
              song.streamUrl != null &&
              song.streamUrl!.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPlayPause,
              child: Container(
                width: 36.w,
                height: 36.h,
                decoration: BoxDecoration(
                  color: isPlaying
                      ? const Color(0xFFFF467E)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isPlaying
                        ? const Color(0xFFFF467E)
                        : Colors.white.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          width: 16.w,
                          height: 16.h,
                          child: ThemedLoader(
                            color: isPlaying
                                ? Colors.white
                                : AppColors.dashboardPink,
                            size: 16.w,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          isPlaying ? Icons.pause : Icons.play_arrow,
                          color: isPlaying
                              ? Colors.white
                              : const Color(0xFFFF467E),
                          size: 20.w,
                        ),
                ),
              ),
            ),
          SizedBox(width: 10.w),
          // Add button
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAdd,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2623),
                borderRadius: BorderRadius.circular(100.r),
                border: Border.all(color: const Color(0xFF2A2623), width: 1.w),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/icons/social/add_song_add.svg',
                    width: 24.w,
                    height: 24.h,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.add, color: Colors.white, size: 24.w),
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    'Add',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      height: 1.4,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
