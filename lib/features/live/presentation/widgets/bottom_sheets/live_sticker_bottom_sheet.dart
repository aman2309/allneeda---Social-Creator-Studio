import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';

class LiveSticker {
  final String id;
  final String url;
  final String name;

  const LiveSticker({required this.id, required this.url, required this.name});
}

class LiveStickerBottomSheet extends StatelessWidget {
  const LiveStickerBottomSheet({super.key, required this.onStickerSelected});

  final Function(LiveSticker sticker) onStickerSelected;

  static const List<LiveSticker> _stickers = [
    LiveSticker(
      id: '1',
      url: 'https://cdn-icons-png.flaticon.com/512/2584/2584606.png',
      name: 'Love',
    ),
    LiveSticker(
      id: '2',
      url: 'https://cdn-icons-png.flaticon.com/512/2584/2584644.png',
      name: 'Wow',
    ),
    LiveSticker(
      id: '3',
      url: 'https://cdn-icons-png.flaticon.com/512/2584/2584602.png',
      name: 'Haha',
    ),
    LiveSticker(
      id: '4',
      url: 'https://cdn-icons-png.flaticon.com/512/2584/2584610.png',
      name: 'Sad',
    ),
    LiveSticker(
      id: '5',
      url: 'https://cdn-icons-png.flaticon.com/512/2584/2584594.png',
      name: 'Angry',
    ),
    LiveSticker(
      id: '6',
      url: 'https://cdn-icons-png.flaticon.com/512/2584/2584614.png',
      name: 'Like',
    ),
    LiveSticker(
      id: '7',
      url: 'https://cdn-icons-png.flaticon.com/512/1042/1042666.png',
      name: 'Cool',
    ),
    LiveSticker(
      id: '8',
      url: 'https://cdn-icons-png.flaticon.com/512/1042/1042639.png',
      name: 'Star',
    ),
    LiveSticker(
      id: '9',
      url: 'https://cdn-icons-png.flaticon.com/512/1042/1042643.png',
      name: 'Fire',
    ),
    LiveSticker(
      id: '10',
      url: 'https://cdn-icons-png.flaticon.com/512/1042/1042650.png',
      name: 'Party',
    ),
    LiveSticker(
      id: '11',
      url: 'https://cdn-icons-png.flaticon.com/512/1042/1042663.png',
      name: 'Clap',
    ),
    LiveSticker(
      id: '12',
      url: 'https://cdn-icons-png.flaticon.com/512/1042/1042621.png',
      name: 'Gift',
    ),
  ];

  static Future<void> show(
    BuildContext context, {
    required Function(LiveSticker sticker) onStickerSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => LiveStickerBottomSheet(
        onStickerSelected: onStickerSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Container(
            margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Sticker',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close,
                    color: Colors.white.withValues(alpha: 0.7),
                    size: 22.w,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 16.w,
                mainAxisSpacing: 16.h,
                childAspectRatio: 1,
              ),
              itemCount: _stickers.length,
              itemBuilder: (context, index) {
                final sticker = _stickers[index];
                return GestureDetector(
                  onTap: () {
                    onStickerSelected(sticker);
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    padding: EdgeInsets.all(8.w),
                    child: AppCachedNetworkImage(
                      imageUrl: sticker.url,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
