import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../widgets/chat_profile_image.dart';

class ChatDetailPage extends StatelessWidget {
  final String name;
  final String image;

  const ChatDetailPage({super.key, required this.name, required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),

      /// HEADER
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: const Icon(Icons.arrow_back),
        title: Row(
          children: [
            ChatProfileImage(
              source: image,
              displayName: name,
              width: 40.w,
              height: 40.w,
              borderRadius: BorderRadius.circular(40.r),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 14)),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      "ONLINE",
                      style: TextStyle(fontSize: 10, color: Colors.white54),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          /// CHAT AREA
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                /// SENT
                _bubble(text: "Hello", isMe: true),

                /// BIG MESSAGE
                _bubble(
                  text:
                      "Brand Name & Logo\nCampaign Title & Type\nBudget\nDuration\nDeliverables\nGuidelines\nPayment Terms",
                  isMe: true,
                  large: true,
                ),

                SizedBox(height: 10.h),

                Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "14 Jan, 2026",
                      style: TextStyle(color: Colors.white, fontSize: 11.sp),
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

                /// RECEIVED
                _bubble(text: "Lorem Ipsum is simply dummy", isMe: false),
              ],
            ),
          ),

          /// INPUT BAR
          Container(
            padding: EdgeInsets.all(10.w),
            color: Colors.black,
            child: Row(
              children: [
                const Icon(Icons.add, color: Colors.white54),
                SizedBox(width: 10.w),

                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    height: 44.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Type here...",
                        style: TextStyle(color: Colors.white54),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 10.w),
                Icon(Icons.send, color: Colors.pink),
                SizedBox(width: 10.w),
                Icon(Icons.camera_alt, color: Colors.white54),
                SizedBox(width: 10.w),
                Icon(Icons.mic, color: Colors.white54),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble({
    required String text,
    required bool isMe,
    bool large = false,
  }) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(12.w),
        constraints: BoxConstraints(maxWidth: 260.w),
        decoration: BoxDecoration(
          gradient: isMe
              ? const LinearGradient(
                  colors: [Color(0xFFFF5F6D), Color(0xFFFF9966)],
                )
              : null,
          color: isMe ? null : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isMe ? Colors.white : Colors.black,
            fontSize: large ? 12.sp : 13.sp,
          ),
        ),
      ),
    );
  }
}
