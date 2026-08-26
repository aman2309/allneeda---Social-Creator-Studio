import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// Platform identifiers for the Select Platforms bottom sheet.
/// Allneeda = Agora live flow; antMedia = Ant Media flow (replaces Restream).
enum LivePlatform {
  allneeda,
  antMedia,
  facebook,
  instagram,
  tiktok,
  x,
  snapchat,
}

/// Result of the Select Platforms bottom sheet.
/// [selectedPlatforms] includes Allneeda (always) + Ant Media or other platforms.
class SelectPlatformsResult {
  const SelectPlatformsResult({
    required this.selectedPlatforms,
    this.telegramConnected = false,
  });

  final Set<LivePlatform> selectedPlatforms;
  final bool telegramConnected;

  /// Use Ant Media instead of Agora (replaces Restream)
  bool get useAntMedia => selectedPlatforms.contains(LivePlatform.antMedia);

  @Deprecated('Use useAntMedia instead - Restream replaced by Ant Media')
  bool get useRestream => useAntMedia;

  List<LivePlatform> get restreamPlatforms =>
      selectedPlatforms.where((p) => p != LivePlatform.allneeda).toList();
}

/// Bottom sheet for selecting platforms before going live.
/// Per Figma: https://www.figma.com/design/lvmX90hsofTniIFNR8sBfg/Social-Media-With-Changes?node-id=742-45962
/// Allneeda is default selected (Agora flow). Other platforms use Restream flow.
class SelectPlatformsBottomSheet extends StatefulWidget {
  const SelectPlatformsBottomSheet({super.key});

  static Future<SelectPlatformsResult?> show(BuildContext context) {
    return showModalBottomSheet<SelectPlatformsResult>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const SelectPlatformsBottomSheet(),
    );
  }

  @override
  State<SelectPlatformsBottomSheet> createState() =>
      _SelectPlatformsBottomSheetState();
}

class _SelectPlatformsBottomSheetState
    extends State<SelectPlatformsBottomSheet> {
  final Set<LivePlatform> _selected = {LivePlatform.allneeda};

  void _toggle(LivePlatform platform) {
    setState(() {
      if (platform == LivePlatform.allneeda) {
        // Allneeda is always selected (cannot deselect)
        return;
      }
      if (_selected.contains(platform)) {
        _selected.remove(platform);
      } else {
        _selected.add(platform);
      }
    });
  }

  void _onGoLive() {
    Navigator.of(
      context,
    ).pop(SelectPlatformsResult(selectedPlatforms: Set.from(_selected)));
  }

  void _onConnectTelegram() {
    // TODO: Implement Telegram connection
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Telegram connection coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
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
            // Drag handle
            Container(
              margin: EdgeInsets.only(top: 12.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF9B9B9B),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 16.h),

            // Header: title + close
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        'Select platforms',
                        style: GoogleFonts.poppins(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(Icons.close, color: Colors.white, size: 24.w),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Platform list
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PlatformTile(
                      platform: LivePlatform.allneeda,
                      label: 'Allneeda',
                      icon: _buildAllneedaLogo(),
                      isSelected: true,
                      onTap: () {}, // Always selected, no toggle
                    ),
                    _PlatformTile(
                      platform: LivePlatform.antMedia,
                      label: 'Ant Media',
                      icon: Icon(Icons.live_tv, color: Colors.blue, size: 24.w),
                      isSelected: _selected.contains(LivePlatform.antMedia),
                      onTap: () => _toggle(LivePlatform.antMedia),
                    ),
                    _PlatformTile(
                      platform: LivePlatform.facebook,
                      label: 'Facebook',
                      icon: Icon(
                        Icons.facebook,
                        color: const Color(0xFF1877F2),
                        size: 24.w,
                      ),
                      isSelected: _selected.contains(LivePlatform.facebook),
                      onTap: () => _toggle(LivePlatform.facebook),
                    ),
                    _PlatformTile(
                      platform: LivePlatform.instagram,
                      label: 'Instagram',
                      icon: Icon(
                        Icons.camera_alt,
                        color: const Color(0xFFE4405F),
                        size: 24.w,
                      ),
                      isSelected: _selected.contains(LivePlatform.instagram),
                      onTap: () => _toggle(LivePlatform.instagram),
                    ),
                    _PlatformTile(
                      platform: LivePlatform.tiktok,
                      label: 'TikTok',
                      icon: Icon(
                        Icons.music_note,
                        color: Colors.white,
                        size: 24.w,
                      ),
                      isSelected: _selected.contains(LivePlatform.tiktok),
                      onTap: () => _toggle(LivePlatform.tiktok),
                    ),
                    _PlatformTile(
                      platform: LivePlatform.x,
                      label: 'X',
                      icon: Icon(
                        Icons.alternate_email,
                        color: Colors.white,
                        size: 24.w,
                      ),
                      isSelected: _selected.contains(LivePlatform.x),
                      onTap: () => _toggle(LivePlatform.x),
                    ),
                    _PlatformTile(
                      platform: LivePlatform.snapchat,
                      label: 'Snapchat',
                      icon: Icon(
                        Icons.photo_camera,
                        color: const Color(0xFFFFFC00),
                        size: 24.w,
                      ),
                      isSelected: _selected.contains(LivePlatform.snapchat),
                      onTap: () => _toggle(LivePlatform.snapchat),
                    ),
                    SizedBox(height: 20.h),

                    // You may also connect
                    Text(
                      'You may also connect',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _TelegramTile(onConnect: _onConnectTelegram),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),

            // Go LIVE button
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
              child: SizedBox(
                width: double.infinity,
                height: 56.h,
                child: ElevatedButton(
                  onPressed: _onGoLive,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF575C),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                  ),
                  child: Text(
                    'Go LIVE',
                    style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllneedaLogo() {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Center(
        child: Text(
          'A',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _PlatformTile extends StatelessWidget {
  const _PlatformTile({
    required this.platform,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final LivePlatform platform;
  final String label;
  final Widget icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: platform == LivePlatform.allneeda ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        child: Row(
          children: [
            SizedBox(width: 40.w, height: 40.w, child: icon),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            if (platform == LivePlatform.allneeda)
              Icon(
                Icons.check_circle,
                color: const Color(0xFFFF467E),
                size: 24.w,
              )
            else
              GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF467E)
                          : Colors.white.withValues(alpha: 0.5),
                      width: 2,
                    ),
                    color: isSelected
                        ? const Color(0xFFFF467E)
                        : Colors.transparent,
                  ),
                  child: isSelected
                      ? Icon(Icons.check, color: Colors.white, size: 16.w)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TelegramTile extends StatelessWidget {
  const _TelegramTile({required this.onConnect});

  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: const Color(0xFF0088CC).withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.send, color: const Color(0xFF0088CC), size: 20.w),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Telegram',
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Connect Telegram for cross posting.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 36.h,
            child: ElevatedButton(
              onPressed: onConnect,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF575C),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18.r),
                ),
              ),
              child: Text(
                'Connect',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
