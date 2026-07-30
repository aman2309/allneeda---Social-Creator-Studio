import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

// extension CrossPostPlatformX on CrossPostPlatform {
//   String get apiValue {
//     switch (this) {
//       case CrossPostPlatform.facebook:
//         return "facebook";
//       case CrossPostPlatform.instagram:
//         return "instagram";
//       case CrossPostPlatform.twitter:
//         return "twitter";
//     }
//   }
// }
// enum CrossPostPlatform {
//   // facebook('Facebook', Icons.facebook),
//   // instagram('Instagram', Icons.camera_alt_outlined),
//   // twitter('Twitter / X', Icons.flutter_dash),
//   // linkedin('LinkedIn', Icons.work_outline);
//
//   facebook('Facebook', 'assets/images/share/facebook.webp','facebook','Share with your Facebook audience',),
//   instagram('Instagram', 'assets/images/share/instagram.webp','instagram','Post to your Instagram profile',),
//   twitter('Twitter / X', 'assets/images/share/x.webp','twitter','Share as a tweet on X',);
//
//   const CrossPostPlatform(
//       this.label,
//       this.assetPath,
//       this.apiValue,
//       this.subtitle,
//       );
//   final String label;
//   final String assetPath;
//   final String apiValue;
//   final String subtitle;
//
//   // final IconData icon;
// }
//
// class CrossPostingBottomSheet extends StatefulWidget {
//   const CrossPostingBottomSheet({super.key, this.initialSelected = const []});
//
//   final List<CrossPostPlatform> initialSelected;
//
//   static Future<List<CrossPostPlatform>?> show(
//     BuildContext context, {
//     List<CrossPostPlatform> initialSelected = const [],
//   }) {
//     return showModalBottomSheet<List<CrossPostPlatform>>(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(20.r),
//           topRight: Radius.circular(20.r),
//         ),
//       ),
//       builder: (_) => CrossPostingBottomSheet(initialSelected: initialSelected),
//     );
//   }
//
//   @override
//   State<CrossPostingBottomSheet> createState() =>
//       _CrossPostingBottomSheetState();
// }
//
// class _CrossPostingBottomSheetState extends State<CrossPostingBottomSheet> {
//   late Set<CrossPostPlatform> _selected;
//
//   @override
//   void initState() {
//     super.initState();
//     _selected = Set.from(widget.initialSelected);
//   }
//
//   bool get _allSelected =>
//       _selected.length == CrossPostPlatform.values.length;
//
//   void _toggleAll() {
//     setState(() {
//       if (_allSelected) {
//         _selected.clear();
//       } else {
//         _selected = Set.from(CrossPostPlatform.values);
//       }
//     });
//   }
//
//   void _toggle(CrossPostPlatform platform) {
//     setState(() {
//       if (_selected.contains(platform)) {
//         _selected.remove(platform);
//       } else {
//         _selected.add(platform);
//       }
//     });
//   }
//
//   void _done() => Navigator.pop(context, _selected.toList());
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFF111111),
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(20.r),
//           topRight: Radius.circular(20.r),
//         ),
//       ),
//       padding: EdgeInsets.only(
//         bottom: MediaQuery.of(context).padding.bottom + 16.h,
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           SizedBox(height: 12.h),
//           Container(
//             width: 40.w,
//             height: 4.h,
//             decoration: BoxDecoration(
//               color: Colors.white24,
//               borderRadius: BorderRadius.circular(2.r),
//             ),
//           ),
//           SizedBox(height: 16.h),
//           // Header
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Row(
//               children: [
//                 Text(
//                   'Cross-posting',
//                   style: GoogleFonts.poppins(
//                     fontSize: 20.sp,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const Spacer(),
//                 GestureDetector(
//                   onTap: _toggleAll,
//                   child: Container(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: 14.w,
//                       vertical: 6.h,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20.r),
//                     ),
//                     child: Text(
//                       _allSelected ? 'Deselect All' : 'Select All',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12.sp,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: 12.w),
//                 GestureDetector(
//                   onTap: _done,
//                   child: Container(
//                     width: 32.w,
//                     height: 32.w,
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.1),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(Icons.close, color: Colors.white, size: 18.w),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(height: 20.h),
//           // Platform list
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: const Color(0xFF353536),
//                 borderRadius: BorderRadius.circular(16.r),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: CrossPostPlatform.values.asMap().entries.map((entry) {
//                   final index = entry.key;
//                   final platform = entry.value;
//                   final isLast =
//                       index == CrossPostPlatform.values.length - 1;
//                   return Column(
//                     children: [
//                       _buildPlatformRow(platform),
//                       if (!isLast)
//                         Divider(
//                           color: Colors.white.withOpacity(0.08),
//                           height: 1,
//                           indent: 14.w,
//                           endIndent: 14.w,
//                         ),
//                     ],
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),
//           SizedBox(height: 24.h),
//           // Done button
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: GestureDetector(
//               onTap: _done,
//               child: Container(
//                 width: double.infinity,
//                 height: 48.h,
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
//                   ),
//                   borderRadius: BorderRadius.circular(14.r),
//                 ),
//                 child: Center(
//                   child: Text(
//                     'Done',
//                     style: GoogleFonts.poppins(
//                       fontSize: 16.sp,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPlatformRow(CrossPostPlatform platform) {
//     final isChecked = _selected.contains(platform);
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: () => _toggle(platform),
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
//         child: Row(
//           children: [
//             Container(
//               width: 36.w,
//               height: 36.w,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.08),
//                 borderRadius: BorderRadius.circular(10.r),
//               ),
//               // child: Icon(platform.icon, color: Colors.white70, size: 20.w),
//               child: Image.asset(
//                 platform.assetPath,
//                 height: 22.h,
//                 width: 22.w,
//                 fit: BoxFit.contain,
//               ),
//             ),
//             SizedBox(width: 12.w),
//             // Expanded(
//             //   child: Text(
//             //     platform.label,
//             //     style: GoogleFonts.poppins(
//             //       fontSize: 14.sp,
//             //       fontWeight: FontWeight.w400,
//             //       color: Colors.white,
//             //     ),
//             //   ),
//             // ),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     platform.label,
//                     style: GoogleFonts.poppins(
//                       fontSize: 14.sp,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.white,
//                     ),
//                   ),
//                   SizedBox(height: 2.h),
//
//                   /// ✅ SUBTITLE
//                   Text(
//                     platform.subtitle,
//                     style: GoogleFonts.poppins(
//                       fontSize: 11.sp,
//                       fontWeight: FontWeight.w400,
//                       color: Colors.white.withOpacity(0.6),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Container(
//               width: 22.w,
//               height: 22.w,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(5.r),
//                 border: Border.all(
//                   color: isChecked
//                       ? const Color(0xFFFF467E)
//                       : Colors.white.withOpacity(0.3),
//                   width: 1.5,
//                 ),
//                 color: isChecked ? const Color(0xFFFF467E) : Colors.transparent,
//               ),
//               child: isChecked
//                   ? Icon(Icons.check, color: Colors.white, size: 14.w)
//                   : null,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

///Cross-posting new
class CrossPostPlatform {
  final String id;
  final String name;
  final String? subtitle; // ✅ ADD THIS

  final String icon;
  bool isSelected;
  bool isConnected;
  bool isConnecting;
  Map<String, dynamic>? meta;

  CrossPostPlatform({
    required this.id,
    required this.name,
    this.subtitle, // ✅ ADD THIS

    required this.icon,
    this.isSelected = false,
    this.isConnected = false,
    this.isConnecting = false,
    this.meta, // ✅ ADD
  });

  CrossPostPlatform copy() {
    return CrossPostPlatform(
      id: id,
      name: name,
      subtitle: subtitle, // ✅ ADD THIS
      icon: icon,
      isSelected: isSelected,
      isConnected: isConnected,
      isConnecting: isConnecting,
      meta: meta, // ✅ ADD
    );
  }
}

/// cross posting new
class CrossPostTile extends StatelessWidget {
  final CrossPostPlatform platform;
  final VoidCallback onTap;
  final VoidCallback? onConnect;

  const CrossPostTile({
    super.key,
    required this.platform,
    required this.onTap,
    this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    // final bool showCheckbox =
    //     platform.id == 'allneeda' || platform.isConnected;
    final bool showCheckbox = platform.isConnected;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF151515),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(100.r),
              child: Image.asset(
                platform.icon,
                width: 46.w,
                height: 46.w,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 14.w),
            // Expanded(
            //   child: Text(
            //     platform.name,
            //     style: TextStyle(
            //       color: Colors.white,
            //       fontSize: 16.sp,
            //       fontWeight: FontWeight.w600,
            //     ),
            //   ),
            // ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // ✅ NO HEIGHT IMPACT
                children: [
                  Text(
                    platform.name,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (platform.subtitle != null)
                    Text(
                      platform.subtitle!,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.sp, // ✅ small text (same UI feel)
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
            if (!showCheckbox)
              Container(
                // decoration: BoxDecoration(
                //   color: const Color(0xFFE11D2E),
                //   borderRadius: BorderRadius.circular(22.r),
                // ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF51A2FF), // blue
                      Color(0xFFAD46FF), // purple
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: TextButton(
                  onPressed: platform.isConnecting ? null : onConnect,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: 15.w,
                      vertical: 4.h,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: platform.isConnecting
                      ? SizedBox(
                          width: 16.w,
                          height: 16.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Connect',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              )
            else
              GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6.r),
                    color: platform.isSelected
                        ? const Color(0xFFE91E63)
                        : Colors.transparent,
                    border: Border.all(
                      color: platform.isSelected
                          ? const Color(0xFFE91E63)
                          : Colors.white54,
                    ),
                  ),
                  child: platform.isSelected
                      ? Icon(Icons.check, size: 16.sp, color: Colors.white)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CrossPostingSection extends StatefulWidget {
  const CrossPostingSection({super.key});

  @override
  State<CrossPostingSection> createState() => _CrossPostingSectionState();
}

class _CrossPostingSectionState extends State<CrossPostingSection> {
  final List<CrossPostPlatform> _platforms = [
    // CrossPostPlatform(
    //   id: 'allneeda',
    //   name: 'Allneeda',
    //   icon: 'assets/images/share/allneeda.webp',
    //   isSelected: true,
    // ),
    CrossPostPlatform(
      id: 'facebook',
      name: 'Facebook',
      icon: 'assets/images/share/facebook.webp',
    ),
    CrossPostPlatform(
      id: 'instagram',
      name: 'Instagram',
      icon: 'assets/images/share/instagram.webp',
    ),
    CrossPostPlatform(
      id: 'tiktok',
      name: 'TikTok',
      icon: 'assets/images/share/tiktok.webp',
    ),
    CrossPostPlatform(id: 'x', name: 'X', icon: 'assets/images/share/x.webp'),
    // CrossPostPlatform(
    //   id: 'snapchat',
    //   name: 'Snapchat',
    //   icon: 'assets/images/share/snapchat.webp',
    // ),
    CrossPostPlatform(
      id: 'youtube',
      name: 'YouTube',
      icon: 'assets/images/share/snapchat.webp',
    ),
  ];

  // List<String> selectedPlatformIds = ['allneeda'];
  List<String> selectedPlatformIds = [];

  Future<void> _openCrossPostingSheet() async {
    final result = await showCrossPostingBottomSheet(
      context: context,
      platforms: _platforms,
    );

    if (result != null) {
      setState(() {
        selectedPlatformIds = result;

        for (final item in _platforms) {
          item.isSelected = selectedPlatformIds.contains(item.id);
        }
      });

      final selectedNames = _platforms
          .where((e) => e.isSelected)
          .map((e) => e.name)
          .toList();

      debugPrint('Selected IDs: $selectedPlatformIds');
      debugPrint('Selected Names: $selectedNames');

      /// API me ye bhej sakte ho:
      /// "shareTo": selectedPlatformIds
    }
  }

  Future<List<String>?> showCrossPostingBottomSheet({
    required BuildContext context,
    required List<CrossPostPlatform> platforms,
  }) async {
    final localPlatforms = platforms.map((e) => e.copy()).toList();

    return await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bool allSelected =
                localPlatforms.isNotEmpty &&
                localPlatforms.every((e) => e.isSelected);

            void toggleSelectAll() {
              final newValue = !allSelected;
              for (final item in localPlatforms) {
                item.isSelected = newValue;
              }
              setModalState(() {});
            }

            return SafeArea(
              top: false,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A0A),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.r),
                    topRight: Radius.circular(24.r),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: 18.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 12.h),

                      /// Header
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: Row(
                          children: [
                            Text(
                              'Cross-posting',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),

                            GestureDetector(
                              onTap: toggleSelectAll,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 9.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2B2B2B),
                                  borderRadius: BorderRadius.circular(22.r),
                                ),
                                child: Text(
                                  allSelected ? 'Unselect All' : 'Select All',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(width: 14.w),

                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 26.sp,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 18.h),

                      Divider(
                        color: Colors.white.withOpacity(0.16),
                        thickness: 1,
                        height: 1,
                      ),

                      SizedBox(height: 10.h),

                      /// Platform list
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ...localPlatforms.map(
                                (item) => CrossPostTile(
                                  platform: item,
                                  onTap: () {
                                    item.isSelected = !item.isSelected;
                                    setModalState(() {});
                                  },
                                ),
                              ),

                              SizedBox(height: 10.h),

                              /// You may also connect
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 22.w),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'You may also connect',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 14.h),

                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 0.w,
                                    vertical: 4.h,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 62.w,
                                        height: 62.w,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFF1D9BF0),
                                        ),
                                        child: Center(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              100.r,
                                            ),
                                            child: Image.asset(
                                              'assets/images/share/telegram.webp',
                                              width: 62.w,
                                              height: 62.w,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 16.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Telegram',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              'Connect Telegram for cross posting',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE11D2E),
                                          borderRadius: BorderRadius.circular(
                                            22.r,
                                          ),
                                        ),
                                        child: TextButton(
                                          onPressed: () {
                                            debugPrint(
                                              'Connect Telegram clicked',
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 22.w,
                                              vertical: 10.h,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          child: Text(
                                            'Connect',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(height: 20.h),

                              /// Done button
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      final selectedIds = localPlatforms
                                          .where((e) => e.isSelected)
                                          .map((e) => e.id)
                                          .toList();

                                      Navigator.pop(context, selectedIds);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFE91E63),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          14.r,
                                        ),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        vertical: 14.h,
                                      ),
                                    ),
                                    child: Text(
                                      'Done',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 8.h),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedNames = _platforms
        .where((e) => e.isSelected)
        .map((e) => e.name)
        .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _openCrossPostingSheet,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Cross-posting',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white54, size: 24.w),
              ],
            ),
          ),
        ),

        SizedBox(height: 8.h),

        if (selectedNames.isNotEmpty)
          Text(
            'Selected: $selectedNames',
            style: TextStyle(color: Colors.white70, fontSize: 12.sp),
          ),
      ],
    );
  }
}
