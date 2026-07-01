import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/live/live_share_search_page.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class LiveShareBottomSheet extends StatefulWidget {
  const LiveShareBottomSheet({
    super.key,
    required this.shareText,
    this.liveId,
    this.title,
  });

  final String shareText;
  final String? liveId;
  final String? title;

  static Future<void> show(
      BuildContext context,{
        required String shareText,
        String? liveId,
        String? title,
      }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => LiveShareBottomSheet(
        shareText: shareText,
        liveId: liveId,
        title: title,
      ),
    );
  }

  @override
  State<LiveShareBottomSheet> createState() =>
      _LiveShareBottomSheetState();
}
class _LiveShareBottomSheetState
    extends State<LiveShareBottomSheet> {

  final GetAllFriends _getAllFriends =
  sl<GetAllFriends>();

  final TextEditingController searchController =
  TextEditingController();

  List<Friend> friends = [];

  List<Friend> filteredFriends = [];

  bool loading = true;
  @override
  void initState() {
    super.initState();

    loadFriends();
  }
  Future<void> loadFriends() async {

    setState(() {
      loading = true;
    });

    final result = await _getAllFriends();

    if(!mounted) return;

    result.fold(

          (l){

        setState(() {

          loading=false;

        });

      },

          (r){

        setState(() {

          loading=false;

          friends=r;

          filteredFriends=r;

        });

      },

    );

  }
  void searchFriend(String value){

    if(value.trim().isEmpty){

      setState(() {

        filteredFriends=friends;

      });

      return;

    }

    final text=value.toLowerCase();

    setState(() {

      filteredFriends=friends.where((e){

        return e.fullName
            .toLowerCase()
            .contains(text);

      }).toList();

    });

  }
  Future<void> shareOutside() async {

    try{

      await Share.share(

        widget.shareText,

        subject: widget.title,

      );

    }catch(e){}

  }
  Future<void> copyLink() async{

    await Clipboard.setData(

      ClipboardData(

        text: widget.shareText,

      ),

    );

    if(!mounted) return;

    AppSnackbar.showSuccess(

      "Copied",

      context: context,

    );

  }
  @override
  Widget build(BuildContext context){

    return ClipRRect(

      borderRadius: BorderRadius.only(

        topLeft: Radius.circular(34.r),

        topRight: Radius.circular(34.r),

      ),

      child: BackdropFilter(

        filter: ImageFilter.blur(

          sigmaX: 18,

          sigmaY: 18,

        ),

        child: Container(

          height: 380.h,

          decoration: BoxDecoration(

            color: const Color(0xff111111),

            borderRadius: BorderRadius.only(

              topLeft: Radius.circular(34.r),

              topRight: Radius.circular(34.r),

            ),

          ),

          child: SafeArea(

            top:false,

            child: Column(

              children:[

                buildHandle(),

                buildHeader(),

                buildFriendList(),

                Divider(

                  height:1,

                  color: Colors.white12,

                ),

                buildApps(),

              ],

            ),

          ),

        ),

      ),

    );

  }
  Widget buildHandle(){

    return Padding(

      padding: EdgeInsets.only(top:10.h),

      child: Container(

        height:5,

        width:70,

        decoration: BoxDecoration(

          color: Colors.white24,

          borderRadius: BorderRadius.circular(20),

        ),

      ),

    );

  }
  Widget buildHeader(){

    return SizedBox(

      height:74.h,

      child: Row(

        children:[

          SizedBox(width:20.w),

          GestureDetector(

            onTap:(){

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder:(_)=>LiveShareSearchPage(

                    friends:friends,

                    shareText:widget.shareText,
                    liveId: widget.liveId ??'',
                  ),

                ),

              );

            },

            child: Icon(

              Icons.search,

              size:32,

              color: Colors.white,

            ),

          ),

          Expanded(

            child: Center(

              child: Text(

                "Send to",

                style: GoogleFonts.inter(

                  fontSize:20.sp,

                  fontWeight: FontWeight.w700,

                  color: Colors.white,

                ),

              ),

            ),

          ),

          InkWell(

            onTap:(){
              Navigator.pop(context);
            },

            child: Icon(

              Icons.close,

              size:30,

              color: Colors.white,

            ),

          ),

          SizedBox(width:18.w),

        ],

      ),

    );
  }
  Widget buildFriendList() {
    if (loading) {
      return SizedBox(
        height: 128.h,
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    final int friendCount =
    filteredFriends.length > 10 ? 10 : filteredFriends.length;

    return SizedBox(
      height: 128.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        scrollDirection: Axis.horizontal,

        // +1 for Invite Friend
        itemCount: friendCount + 1,

        separatorBuilder: (_, __) => SizedBox(width: 22.w),

        itemBuilder: (_, index) {
          /// LAST ITEM = Invite Friend
          if (index == friendCount) {
            return _inviteFriendItem();
          }

          final friend = filteredFriends[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LiveShareSearchPage(
                    friends: friends,
                    shareText: widget.shareText,
                    selectedFriend: friend,
                    liveId: widget.liveId ??'',
                  ),
                ),
              );
            },
            child: SizedBox(
              width: 72.w,
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 30.r,
                        backgroundColor: Colors.grey.shade800,
                        backgroundImage:
                        NetworkImage(friend.userImage ?? ""),
                      ),

                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: Container(
                          width: 16.w,
                          height: 16.w,
                          decoration: BoxDecoration(
                            color: const Color(0xff2DD85F),
                            border: Border.all(
                              color: Colors.black,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 10.h),

                  Text(
                    friend.fullName,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  Widget buildApps() {
    return Padding(
      padding: EdgeInsets.only(top: 24.h),
      child: SizedBox(
        height: 109.h,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          scrollDirection: Axis.horizontal,
          children: [


            ShareItem(
              imagePath: "assets/icons/social/WhatsApp_icon.png",
              color: Colors.green,
              title: "WhatsApp",
              onTap: _openWhatsApp,
            ),

            ShareItem(
              icon: Icons.link,
              color: const Color(0xff247BFF),
              title: "Copy link",
              onTap: copyLink,
            ),

            ShareItem(
              icon: Icons.sms,
              color: Colors.black,
              border: true,
              title: "SMS",
              onTap: shareOutside,
            ),

            ShareItem(
              icon: Icons.facebook,
              color: const Color(0xff1877F2),
              title: "Facebook",
              onTap: shareOutside,
            ),

            ShareItem(
              icon: Icons.camera_alt,
              gradient: const LinearGradient(
                colors: [
                  Color(0xff833AB4),
                  Color(0xffFD1D1D),
                  Color(0xffFCAF45),
                ],
              ),
              title: "Instagram",
              onTap: shareOutside,
            ),

            ShareItem(
              icon: Icons.telegram,
              color: const Color(0xff2CA5E0),
              title: "Telegram",
              onTap: shareOutside,
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _openWhatsApp() async {

    final Uri uri = Uri.parse(
      "https://wa.me/?text=${Uri.encodeComponent(widget.shareText)}",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
  Widget _socialItem(
      IconData? icon,
      String label,
      VoidCallback onTap, {
        required Color bgColor,
        String? svgPath,
        String? imagePath, // ✅ NEW
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 49.w,
        margin: EdgeInsets.only(right: 12.w),
        child: Column(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: imagePath != null
                    ? Image.asset(
                  imagePath,
                  width: 38.w,
                  height: 38.w,
                  fit: BoxFit.contain,
                )
                    : svgPath != null
                    ? SvgPicture.asset(
                  svgPath,
                  width: 36.w,
                  height: 36.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                )
                    : Icon(icon, color: Colors.white,size: 38,),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white, fontSize: 9.sp),
            ),
          ],
        ),
      ),
    );
  }
  Widget _inviteFriendItem() {
    return GestureDetector(
      onTap: _inviteFriends,
      child: SizedBox(
        width: 78.w,
        child: Column(
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white24,
                ),
              ),
              child: Icon(
                Icons.person_add_alt_1,
                color: Colors.white,
                size: 28.sp,
              ),
            ),

            SizedBox(height: 10.h),

            Text(
              "Invite\nfriends",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _inviteFriends() async {
    try {
      await Share.share(
        widget.shareText,
        subject: "Join Allneeda",
      );
    } catch (_) {}
  }

}
class ShareItem extends StatelessWidget {
  final IconData? icon;
  final String title;
  final VoidCallback onTap;

  final Color? color;
  final LinearGradient? gradient;
  final bool border;

  /// NEW
  final String? imagePath;
  final BoxFit imageFit;
  final double imageSize;

  const ShareItem({
    super.key,
    this.icon,
    required this.title,
    required this.onTap,
    this.color,
    this.gradient,
    this.border = false,

    /// NEW
    this.imagePath,
    this.imageFit = BoxFit.contain,
    this.imageSize = 34,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: gradient == null ? color : null,
                gradient: gradient,
                border: border
                    ? Border.all(
                  color: Colors.white24,
                )
                    : null,
              ),
              child: Center(
                child: imagePath != null
                    ? Image.asset(
                  imagePath!,
                  width: imageSize,
                  height: imageSize,
                  fit: imageFit,
                )
                    : Icon(
                  icon,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 80,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}