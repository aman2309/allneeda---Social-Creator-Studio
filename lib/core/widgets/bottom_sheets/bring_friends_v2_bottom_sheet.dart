import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';


import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/friend_requests/data/models/friend_model.dart';
import 'package:mr_amani_customer_app/features/friend_requests/domain/usecases/get_all_friends.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

import 'bring_friends_bottom_sheet.dart';
class BringFriendsV2BottomSheet extends StatefulWidget {

  const BringFriendsV2BottomSheet({super.key});

  static Future show(BuildContext context){

    return showModalBottomSheet(

      context: context,

      backgroundColor: Colors.transparent,

      isScrollControlled: true,

      builder: (_){

        return const BringFriendsV2BottomSheet();

      },

    );

  }

  @override
  State<BringFriendsV2BottomSheet> createState()=>_BringFriendsV2BottomSheetState();

}

class _BringFriendsV2BottomSheetState
    extends State<BringFriendsV2BottomSheet>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  final TextEditingController _searchController =
  TextEditingController();

  final GetAllFriends _getAllFriends = sl<GetAllFriends>();

  final Set<int> _selectedUserIds = <int>{};

  List<Friend> _friends = [];

  List<Friend> _filteredFriends = [];

  bool _isLoading = true;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 3,
      vsync: this,
    );

    _loadFriends();

    _searchController.addListener(_filterFriends);
  }
  Future<void> _loadFriends() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _getAllFriends();

    if (!mounted) return;

    result.fold(
          (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = failure.message ?? "Failed to load friends";
        });
      },
          (friends) {
        setState(() {
          _friends = friends;
          _filteredFriends = friends;
          _isLoading = false;
        });
      },
    );
  }

  void _filterFriends() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        _filteredFriends = _friends;
      } else {
        _filteredFriends = _friends.where((e) {
          return e.fullName.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  void dispose(){

    _tabController.dispose();
    _searchController.removeListener(_filterFriends);
    _searchController.dispose();

    super.dispose();

  }

  Widget _buildCheckBox(bool value){

    return AnimatedContainer(

      duration: const Duration(milliseconds: 200),

      width: 22.w,

      height: 22.w,

      decoration: BoxDecoration(

        color:value
            ?const Color(0xffFF2F7B)
            :Colors.transparent,

        borderRadius: BorderRadius.circular(4.r),

        border: Border.all(

          color:value
              ?const Color(0xffFF2F7B)
              :const Color(0xff3A3A3A),

        ),

      ),

      child:value

          ?Icon(

        Icons.check,

        color: Colors.white,

        size:15.w,

      )

          :null,

    );

  }
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * .88,
      decoration: BoxDecoration(
        color: const Color(0xff161616),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(34.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [

            SizedBox(height: 12.h),

            Container(
              width: 58.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),

            SizedBox(height: 22.h),



            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: SizedBox(
                height: 54.h,
                child: TabBar(
                  controller: _tabController,

                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.label,

                  dividerColor: Colors.white10,

                  labelColor: Colors.white,

                  unselectedLabelColor: Colors.white54,

                  labelStyle: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),

                  unselectedLabelStyle: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                  ),

                  tabs: const [

                    Tab(
                      text: "Invite guests",
                    ),

                    Tab(
                      text: "Requests",
                    ),

                    Tab(
                      text: "Moderators",
                    ),

                  ],
                ),
              ),
            ),

            Divider(
              color: Colors.white10,
              height: 1,
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [

                  _buildInviteTab(),

                  _buildRequestTab(),

                  _buildModeratorTab(),

                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildInviteTab(){

    if(_isLoading){

      return const Center(

        child:ThemedLoader(useLightColor:true),

      );

    }

    if(_errorMessage!=null){

      return Center(

        child:Text(

          _errorMessage!,

        ),

      );

    }

    return Column(

      children:[

        Padding(
          padding: EdgeInsets.fromLTRB(
            18.w,
            18.h,
            18.w,
            14.h,
          ),

          child:Row(

            children:[

              Expanded(

                child:Text(
                  "Select all",
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),

              ),

              GestureDetector(

                onTap:(){

                  setState((){

                    if(_selectedUserIds.length==_filteredFriends.length){

                      _selectedUserIds.clear();

                    }else{

                      _selectedUserIds.clear();

                      for(final f in _filteredFriends){

                        _selectedUserIds.add(f.userId);

                      }

                    }

                  });

                },

                child:_buildCheckBox(

                  _filteredFriends.isNotEmpty&&
                      _selectedUserIds.length==
                          _filteredFriends.length,

                ),

              ),

            ],

          ),

        ),


        Expanded(
          child: Column(
            children: [

              Expanded(
                child: ListView.builder(
                  itemCount: _filteredFriends.length,
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 16.h,
                  ),
                  itemBuilder: (context, index) {

                    final friend = _filteredFriends[index];

                    final selected =
                    _selectedUserIds.contains(friend.userId);

                    return GestureDetector(

                      onTap: () {

                        setState(() {

                          if (selected) {
                            _selectedUserIds.remove(friend.userId);
                          } else {
                            _selectedUserIds.add(friend.userId);
                          }

                        });

                      },

                      child: Padding(

                        padding: EdgeInsets.only(bottom: 18.h),

                        child: Row(

                          children: [

                            ClipRRect(

                              borderRadius:
                              BorderRadius.circular(100.r),

                              child: friend.userImage != null &&
                                  friend.userImage!.isNotEmpty

                                  ? Image.network(

                                friend.userImage!,

                                width: 58.w,

                                height: 58.w,

                                fit: BoxFit.cover,

                                errorBuilder:
                                    (_, __, ___) =>
                                    _avatarPlaceholder(),
                              )

                                  : _avatarPlaceholder(),

                            ),

                            SizedBox(width: 14.w),

                            Expanded(

                              child: Column(

                                crossAxisAlignment:
                                CrossAxisAlignment.start,

                                children: [

                                  Text(

                                    friend.fullName,

                                    style:
                                    GoogleFonts.poppins(

                                      color: Colors.white,

                                      fontWeight:
                                      FontWeight.w600,

                                      fontSize: 16.sp,

                                    ),

                                  ),

                                  SizedBox(height: 5.h),

                                  Text(

                                    friend.phoneNo,

                                    style:
                                    GoogleFonts.poppins(

                                      color: Colors.white54,

                                      fontSize: 13.sp,

                                    ),

                                  ),

                                ],

                              ),

                            ),

                            SizedBox(width: 10.w),

                            _buildCheckBox(selected),

                          ],

                        ),

                      ),

                    );

                  },

                ),

              ),

              _buildInviteButton(),

            ],

          ),

        ),
      ],

    );

  }

  Widget _buildInviteButton() {

    return SafeArea(

      top: false,

      child: Padding(

        padding: EdgeInsets.fromLTRB(

          20.w,

          8.h,

          20.w,

          16.h,

        ),

        child: GestureDetector(

          onTap: () {

            final selectedFriends = _friends

                .where(

                  (friend) =>

                  _selectedUserIds.contains(

                      friend.userId),

            )

                .map(

              FriendItem.fromFriend,

            )

                .toList();

            Navigator.pop(

              context,

              selectedFriends,

            );

          },

          child: Container(

            height: 52.h,

            decoration: BoxDecoration(

              borderRadius:
              BorderRadius.circular(30.r),

              gradient: const LinearGradient(

                begin: Alignment.centerLeft,

                end: Alignment.centerRight,

                colors: [

                  Color(0xff27A7FF),

                  Color(0xffB13BFF),

                  Color(0xffFF2F7B),

                ],

              ),

            ),

            child: Center(

              child: Text(

                "Send invite for LIVE",

                style: GoogleFonts.sora(

                  color: Colors.white,

                  fontWeight: FontWeight.w600,

                  fontSize: 16.sp,

                ),

              ),

            ),

          ),

        ),

      ),

    );

  }

  Widget _avatarPlaceholder() {
    return Container(
      width: 58.w,
      height: 58.w,
      decoration: const BoxDecoration(
        color: Color(0xff2A2A2A),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        color: Colors.white70,
        size: 28.w,
      ),
    );
  }
  Widget _buildRequestTab() {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              color: Colors.white38,
              size: 70.w,
            ),
            SizedBox(height: 20.h),
            Text(
              "No guest request yet.",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "No viewers yet. Invite friends to watch your LIVE.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white54,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 20.h,
      ),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];

        return Padding(
          padding: EdgeInsets.only(bottom: 26.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              ClipRRect(
                borderRadius: BorderRadius.circular(100.r),
                child: Image.network(
                  request.image,
                  width: 62.w,
                  height: 62.w,
                  fit: BoxFit.cover,
                ),
              ),

              SizedBox(width: 16.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      request.name,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 3.h),

                    Text(
                      request.time,
                      style: GoogleFonts.poppins(
                        color: Colors.white54,
                        fontSize: 14.sp,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    Row(
                      children: [

                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                requests.removeAt(index);
                              });
                            },
                            child: Container(
                              height: 42.h,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius:
                                BorderRadius.circular(24.r),
                                border: Border.all(
                                  color: Colors.white24,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  "Decline",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                requests.removeAt(index);
                              });
                            },
                            child: Container(
                              height: 42.h,
                              decoration: BoxDecoration(
                                color: const Color(0xffFF2D7A),
                                borderRadius:
                                BorderRadius.circular(24.r),
                              ),
                              child: Center(
                                child: Text(
                                  "Accept",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      ],
                    ),

                  ],
                ),
              ),

            ],
          ),
        );
      },
    );
  }

  Widget _buildModeratorTab() {
    final filtered = moderators.where((e){

      final query = _searchController.text.toLowerCase();

      if(query.isEmpty) return true;

      return e.name.toLowerCase().contains(query);

    }).toList();

    return Column(
      children: [
        Padding(

          padding:EdgeInsets.fromLTRB(

            18.w,

            18.h,

            18.w,

            16.h,

          ),

          child:Container(

            height:52.h,

            decoration:BoxDecoration(

              color:const Color(0xff1D1D1D),

              borderRadius:BorderRadius.circular(16.r),

              border:Border.all(

                color:Colors.white10,

              ),

            ),

            child:TextField(

              controller:_searchController,

              style:GoogleFonts.poppins(

                color:Colors.white,

              ),

              decoration:InputDecoration(

                border:InputBorder.none,

                prefixIcon:const Icon(

                  Icons.search,

                  color:Colors.white54,

                ),

                hintText:"Search account",

                hintStyle:GoogleFonts.poppins(

                  color:Colors.white38,

                ),

              ),

            ),

          ),

        ),

        Padding(

          padding:EdgeInsets.symmetric(

            horizontal:18.w,

          ),

          child:Align(

            alignment:Alignment.centerLeft,

            child:Text(

              "Moderators",

              style:GoogleFonts.poppins(

                color:Colors.white70,

                fontSize:15.sp,

              ),

            ),

          ),

        ),

        SizedBox(height:16.h),

        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(
              20.w,
              20.h,
              20.w,
              30.h,
            ),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => Divider(
              color: Colors.white10,
              height: 24.h,
            ),
            itemBuilder: (context, index) {
              final moderator = filtered[index];

              return Row(
                children: [

                  CircleAvatar(
                    radius: 28.r,
                    backgroundImage: NetworkImage(
                      moderator.image,
                    ),
                  ),

                  SizedBox(width: 14.w),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        Text(
                          moderator.name,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16.sp,
                          ),
                        ),

                        SizedBox(height: 4.h),

                        Text(
                          moderator.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white54,
                            fontSize: 12.sp,
                          ),
                        ),

                      ],
                    ),
                  ),

                  GestureDetector(
                    onTap: () {

                      setState(() {

                        moderator.invited =
                        !moderator.invited;

                      });

                    },
                    child: AnimatedContainer(
                      duration:
                      const Duration(milliseconds: 250),
                      width: 98.w,
                      height: 40.h,
                      decoration: BoxDecoration(
                        borderRadius:
                        BorderRadius.circular(20.r),
                        color: moderator.invited
                            ? const Color(0xffFF2F7B)
                            : const Color(0xff2A2A2A),
                      ),
                      child: Center(
                        child: Text(
                          moderator.invited
                              ? "Invited"
                              : "Invite",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight:
                            FontWeight.w600,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 10.w),

                  PopupMenuButton<String>(
                    color: const Color(0xff2A2A2A),

                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                    ),

                    onSelected: (value) {

                      if(value=="controls"){

                        _showModeratorControls();

                        return;

                      }
                      if (value == "remove") {
                        // Navigator.pop(context);
                        _showRemoveModeratorDialog(index);
                      }
                    },

                    itemBuilder: (_) => [

                      PopupMenuItem(
                        value: "remove",
                        child: Row(
                          children: const [

                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),

                            SizedBox(width: 10),

                            Text(
                              "Remove Moderator",style: TextStyle(color: Colors.white),
                            ),

                          ],
                        ),
                      ),
                      PopupMenuItem(

                        value:"controls",

                        child:Row(

                          children:[

                            Icon(

                              Icons.settings,

                              color:Colors.white,

                              size:18.w,

                            ),

                            SizedBox(width:10.w),

                            Text(

                              "Controls",

                              style:GoogleFonts.poppins(

                                color:Colors.white,

                              ),

                            ),

                          ],

                        ),

                      ),


                    ],
                  ),

                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _showModeratorControls() {

    final permissions = [
      {
        "title": "Can remove viewers",
        "value": true,
      },
      {
        "title": "Can add another moderator",
        "value": true,
      },
      {
        "title": "Can invite guests",
        "value": false,
      },
      {
        "title": "Can accept guest requests",
        "value": false,
      },
      {
        "title": "Can add effects",
        "value": false,
      },
      {
        "title": "Can share the LIVE",
        "value": false,
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xff111111),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28.r),
        ),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {

            return SafeArea(
              child: SizedBox(
                height: .78.sh,
                child: Column(

                  children: [

                    SizedBox(height: 12.h),

                    Container(
                      width: 58.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    Text(
                      "Moderator controls",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 22.sp,
                      ),
                    ),

                    SizedBox(height: 26.h),

                    Expanded(

                      child: ListView.builder(

                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                        ),

                        itemCount: permissions.length,

                        itemBuilder: (_, index) {

                          final item = permissions[index];

                          return Container(

                            margin: EdgeInsets.only(bottom: 14.h),

                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 18.h,
                            ),

                            decoration: BoxDecoration(
                              color: const Color(0xff1A1A1A),
                              borderRadius:
                              BorderRadius.circular(18.r),
                            ),

                            child: Row(

                              children: [

                                Expanded(

                                  child: Text(

                                    item["title"] as String,

                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15.sp,
                                    ),

                                  ),

                                ),

                                Switch(

                                  value: item["value"] as bool,

                                  activeColor: Colors.green,

                                  onChanged: (value) {

                                    setSheetState(() {

                                      item["value"] = value;

                                    });

                                  },

                                ),

                              ],

                            ),

                          );

                        },

                      ),

                    ),

                  ],

                ),

              ),

            );

          },

        );

      },

    );

  }

  void _showRemoveModeratorDialog(int index) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            padding: EdgeInsets.all(22.w),
            decoration: BoxDecoration(
              color: const Color(0xff161616),
              borderRadius: BorderRadius.circular(26.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  width: 70.w,
                  height: 70.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xffFF4D4F),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.remove,
                    color: const Color(0xffFF4D4F),
                    size: 38.w,
                  ),
                ),

                SizedBox(height: 24.h),

                Text(
                  "Remove moderator?",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 10.h),

                Text(
                  "This moderator will lose his LIVE controls.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 14.sp,
                  ),
                ),

                SizedBox(height: 30.h),

                Row(
                  children: [

                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          height: 52.h,
                          decoration: BoxDecoration(
                            color: const Color(0xff222222),
                            borderRadius:
                            BorderRadius.circular(18.r),
                          ),
                          child: Center(
                            child: Text(
                              "Cancel",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 14.w),

                    Expanded(
                      child: GestureDetector(
                        onTap: () {

                          setState(() {
                            moderators.removeAt(index);
                          });

                          Navigator.pop(context);

                        },
                        child: Container(
                          height: 52.h,
                          decoration: BoxDecoration(
                            color: const Color(0xffFF493D),
                            borderRadius:
                            BorderRadius.circular(18.r),
                          ),
                          child: Center(
                            child: Text(
                              "Remove",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  ],
                ),

              ],
            ),
          ),
        );
      },
    );
  }
}


class RequestUser {

  final String id;
  final String name;
  final String image;
  final String time;

  RequestUser({
    required this.id,
    required this.name,
    required this.image,
    required this.time,
  });
}

class ModeratorUser {

  final String id;
  final String name;
  final String image;
  final String subtitle;

  bool invited;

  ModeratorUser({
    required this.id,
    required this.name,
    required this.image,
    required this.subtitle,
    this.invited = false,
  });
}

final List<RequestUser> requests=[

  RequestUser(

    id:"1",

    name:"Liam",

    image:"https://i.pravatar.cc/150?img=11",

    time:"2 mins ago",

  ),

  RequestUser(

    id:"2",

    name:"Sophia",

    image:"https://i.pravatar.cc/150?img=12",

    time:"5 mins ago",

  ),

  RequestUser(

    id:"3",

    name:"James",

    image:"https://i.pravatar.cc/150?img=13",

    time:"10 mins ago",

  ),

  RequestUser(

    id:"4",

    name:"Marcus",

    image:"https://i.pravatar.cc/150?img=14",

    time:"30 mins ago",

  ),

];

final List<ModeratorUser> moderators=[

  ModeratorUser(

    id:"1",

    name:"Elizabeth",

    subtitle:"Lorem ipsum dolor sit amet",

    image:"https://i.pravatar.cc/150?img=20",

    invited:true,

  ),

  ModeratorUser(

    id:"2",

    name:"Nina",

    subtitle:"Lorem ipsum dolor sit amet",

    image:"https://i.pravatar.cc/150?img=21",

  ),

  ModeratorUser(

    id:"3",

    name:"Sophie",

    subtitle:"Lorem ipsum dolor sit amet",

    image:"https://i.pravatar.cc/150?img=22",

  ),

  ModeratorUser(

    id:"4",

    name:"Derek",

    subtitle:"Lorem ipsum dolor sit amet",

    image:"https://i.pravatar.cc/150?img=23",

  ),

];