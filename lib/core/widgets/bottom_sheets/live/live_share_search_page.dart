import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/social_media_live/presentation/providers/social_media_live_provider.dart';

import 'package:provider/provider.dart';
class LiveShareSearchPage extends StatefulWidget {
  const LiveShareSearchPage({
    super.key,
    required this.friends,
    required this.shareText,
    required this.liveId,
    this.selectedFriend,
  });

  final List<Friend> friends;
  final String shareText;
  final String liveId;
  final Friend? selectedFriend;

  @override
  State<LiveShareSearchPage> createState() =>
      _LiveShareSearchPageState();
}
class _LiveShareSearchPageState
    extends State<LiveShareSearchPage> {



  late List<Friend> filteredFriends;

  final TextEditingController controller =
  TextEditingController();

  final List<Friend> selectedFriends = [];


  @override
  void initState() {
    super.initState();

    filteredFriends = widget.friends;

    /// Keep previously selected friend
    if (widget.selectedFriend != null) {
      selectedFriends.add(widget.selectedFriend!);
    }

    controller.addListener(searchFriend);
  }
  @override
  void dispose(){

    controller.removeListener(searchFriend);

    controller.dispose();

    super.dispose();

  }
  void searchFriend(){

    final value=controller.text.trim();

    if(value.isEmpty){

      setState(() {

        filteredFriends=widget.friends;

      });

      return;

    }

    setState(() {

      filteredFriends=widget.friends.where((e){

        return e.fullName
            .toLowerCase()
            .contains(value.toLowerCase());

      }).toList();

    });

  }


  Future<void> sendLive() async {
    if (selectedFriends.isEmpty) return;

    final provider =
    context.read<SocialMediaLiveProvider>();

    final success =
    await provider.inviteLiveGuests(
      liveId: widget.liveId,
      userIds: selectedFriends
          .map((e) => e.id.toString())
          .toList(),
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            selectedFriends.length == 1
                ? "Invitation sent successfully"
                : "Invitations sent successfully",
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            provider.error ?? "Something went wrong",
          ),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Align(
        alignment: Alignment.bottomCenter,
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(34.r),
            topRight: Radius.circular(34.r),
          ),

          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX:18,
              sigmaY:18,
            ),

            child: Container(
              height: MediaQuery.of(context).size.height*.90,
              color: const Color(0xff111111),

              child: SafeArea(
                top:false,
                child: Column(
                  children:[

                    buildHandle(),

                    buildHeader(),

                    Divider(

                      height:1,

                      color: Colors.white10,

                    ),

                    buildSearch(),

                    Expanded(
                      child: buildFriendList(),
                    ),

                      buildButton(),

                  ],

                ),

              ),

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

        width:72,

        decoration: BoxDecoration(

          color: Colors.white24,

          borderRadius: BorderRadius.circular(50),

        ),

      ),

    );

  }
  Widget buildHeader(){

    return SizedBox(

      height:80.h,

      child: Padding(

        padding: EdgeInsets.symmetric(

          horizontal:22.w,

        ),

        child: Row(

          children:[

            Text(

              "Send to",

              style: GoogleFonts.inter(

                color: Colors.white,

                fontSize:22.sp,

                fontWeight: FontWeight.w700,

              ),

            ),

            Spacer(),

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

          ],

        ),

      ),

    );

  }
  Widget buildSearch() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 18.h),
      child: Container(
        height: 52.h,
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFF353535),
            width: 1,
          ),
        ),
        child: TextField(
          controller: controller,
          cursorColor: Colors.white,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
          ),
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            isDense: true,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,

            contentPadding: EdgeInsets.only(top: 10),

            hintText: "Search",
            hintStyle: GoogleFonts.inter(
              color: const Color(0xFF8B8B8B),
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
            ),

            prefixIconConstraints: BoxConstraints(
              minWidth: 52.w,
              maxWidth: 52.w,
            ),

            prefixIcon: Padding(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 8.w,
                top: 12
              ),
              child: Image.asset(
                "assets/icons/dashboard/dashboard_search_icon.png",height: 25,width: 25,
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget buildFriendList(){
    return ListView.builder(
      padding: EdgeInsets.only(
        left:18.w,
        right:18.w,
        bottom:20.h,
      ),
      itemCount: filteredFriends.length,
      itemBuilder:(_,index){
        final friend=filteredFriends[index];
        return friendTile(friend);
      },

    );

  }
  Widget friendTile(Friend friend){
    final bool isSelected =
    selectedFriends.any((e) => e.id == friend.id);
    return InkWell(
      // onTap:(){
      //   setState(() {
      //     selected=friend;
      //   });
      // },
      onTap: () {
        setState(() {
          if (selectedFriends.any((e) => e.id == friend.id)) {
            selectedFriends.removeWhere((e) => e.id == friend.id);
          } else {
            selectedFriends.add(friend);
          }
        });
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical:14.h,
        ),

        child: Row(
          children:[

            CircleAvatar(
              radius: 22.r,
              backgroundColor: Colors.grey,
              child: ClipOval(
                child: (friend.userImage != null && friend.userImage!.trim().isNotEmpty)
                    ? Image.network(
                  friend.userImage ??'',
                  width: 46.r,
                  height: 46.r,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 28.sp,
                  ),
                )
                    : Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 28.sp,
                ),
              ),
            ),
            SizedBox(width:16.w),
            Expanded(
              child: Text(
                friend.fullName,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize:16.sp,
                ),
              ),

            ),

            buildRadio(isSelected),

          ],

        ),

      ),

    );

  }
  Widget buildRadio(bool selectedItem){

    return Container(

      width:28,

      height:28,

      padding: const EdgeInsets.all(3),

      decoration: BoxDecoration(

        shape: BoxShape.circle,

        gradient: selectedItem

            ? const LinearGradient(

          colors:[

            Color(0xff23C7FF),

            Color(0xff8E4DFF),

            Color(0xffFF2F92),

          ],

        )

            : null,

        border: !selectedItem

            ? Border.all(

          color: Colors.white12,

        )

            : null,

      ),

      child: Container(

        decoration: const BoxDecoration(

          shape: BoxShape.circle,

          color: Colors.white,

        ),

      ),

    );

  }
  Widget buildButton() {
    // final bool enabled = selectedFriends.isNotEmpty;

    final provider =
    context.watch<SocialMediaLiveProvider>();

    final bool enabled =
        selectedFriends.isNotEmpty &&
            !provider.isInviting;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
        child: SizedBox(
          width: double.infinity,
          height: 50.h,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              gradient: enabled
                  ? const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xff23C7FF),
                  Color(0xff7B5CFF),
                  Color(0xffFF3E9D),
                ],
              )
                  : LinearGradient(
                colors: [
                  Colors.grey.shade700,
                  Colors.grey.shade700,
                ],
              ),
            ),
            child: ElevatedButton(
              // onPressed: enabled ? sendLive : null,
              onPressed: provider.isInviting
                  ? null
                  : enabled
                  ? sendLive
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
              child: provider.isInviting
                  ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Text(
                "Send",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18.sp,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}