import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_detail_page.dart';

class AllneedaMarketingHubPage extends StatefulWidget {
  const AllneedaMarketingHubPage({super.key});

  @override
  State<AllneedaMarketingHubPage> createState() =>
      _AllneedaMarketingHubPageState();
}

class _AllneedaMarketingHubPageState extends State<AllneedaMarketingHubPage> {
  int currentIndex = 0;
  bool showMore = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0F0F0F),

      /// 🔥 BOTTOM NAV
      bottomNavigationBar: _bottomNav(),

      body: SafeArea(
        child: Column(
          children: [
            /// 🔥 HEADER
            _header(),

            /// 🔥 MORE DROPDOWN
            _moreDropdown(),

            /// 🔥 BODY (TAB BASED)
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  /// =========================================================
  /// 🔥 HEADER
  /// =========================================================
  Widget _header() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Marketing Hub",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Allneeda for Business",
                style: TextStyle(color: Colors.white54, fontSize: 12.sp),
              ),
            ],
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Monthly Budget",
                    style: TextStyle(color: Colors.white54, fontSize: 11.sp),
                  ),
                  Text(
                    "\$200 left",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(width: 10.w),
              GestureDetector(
                onTap: () {
                  showMenu(
                    context: context,
                    position: const RelativeRect.fromLTRB(1000, 80, 20, 0),
                    color: const Color(0xFF1E1E1E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Colors.white24),
                    ),
                    items: [
                      _menuItem("Profile", Icons.person, () {
                        // _openPage(context, const ProfilePage());
                      }),
                      _menuItem("Studio", Icons.work, () {
                        _openPage(context, const StudioPage());
                      }),
                      _menuItem("Log out", Icons.logout, () {
                        // logout logic
                      }),
                    ],
                  );
                },
                child: CircleAvatar(
                  radius: 16,
                  backgroundImage: NetworkImage(
                    "https://i.pravatar.cc/150?img=5",
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// =========================================================
  /// 🔥 MORE DROPDOWN
  /// =========================================================
  Widget _moreDropdown() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() => showMore = !showMore);
            },
            child: Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  const Icon(Icons.more_horiz, color: Colors.white),
                  SizedBox(width: 10.w),
                  const Text("More", style: TextStyle(color: Colors.white)),
                  const Spacer(),
                  Icon(
                    showMore
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),

          /// 🔥 DROPDOWN PANEL
          if (showMore)
            Container(
              margin: EdgeInsets.only(top: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFF2E2E2E),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                children: [
                  _moreItem("Boost", Icons.flash_on, () {
                    _openPage(context, const BoostPage());
                  }),
                  _divider(),
                  _moreItem("Ads Manager", Icons.send, () {
                    _openPage(context, const AdsManagerPage());
                  }),
                  _divider(),
                  _moreItem("Creators", Icons.people, () {
                    _openPage(context, const CreatorsPage());
                  }),
                  _divider(),
                  _moreItem("Sponsor", Icons.attach_money, () {
                    _openPage(context, const SponsorPage());
                  }),
                  _divider(),
                  _moreItem("Promotions", Icons.local_offer, () {
                    _openPage(context, const PromotionsPage());
                  }),
                  _divider(),
                  _moreItem("Billing", Icons.credit_card, () {
                    _openPage(context, const BillingPage());
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _divider() {
    return Divider(color: Colors.white12, height: 1);
  }

  Widget _moreItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }

  /// =========================================================
  /// 🔥 BODY (TABS)
  /// =========================================================
  Widget _body() {
    switch (currentIndex) {
      case 0:
        return _dashboard();
      case 1:
        return _inbox();
      case 2:
        return _analytics();
      case 3:
        return _ai();
      case 4:
        return _account();
      default:
        return _dashboard();
    }
  }

  PopupMenuItem _menuItem(String title, IconData icon, VoidCallback onTap) {
    return PopupMenuItem(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  /// =========================================================
  /// 🔥 DASHBOARD (FULL FIGMA MATCH)
  /// =========================================================
  Widget _dashboard() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          /// 🔥 ACTION BUTTONS (UPDATED)
          Row(
            children: [
              Expanded(
                child: _actionCard(
                  title: "Boost a Post",
                  icon: Icons.flash_on,
                  colors: const [Color(0xFF2E6BFF), Color(0xFF2E6BFF)],
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _actionCard(
                  title: "Create an Ad",
                  icon: Icons.send,
                  colors: const [Color(0xFFB721FF), Color(0xFF8E2DE2)],
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          Row(
            children: [
              Expanded(
                child: _actionCard(
                  title: "Find Creators",
                  icon: Icons.person_add_alt_1,
                  colors: const [Color(0xFFFF0066), Color(0xFFFF4D4D)],
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _actionCard(
                  title: "Sponsor Live",
                  icon: Icons.calendar_today,
                  colors: const [Color(0xFFFF6A00), Color(0xFFFF3D00)],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          /// 🔥 GREEN INFO (FIXED EXACT)
          _greenInfoCard(),

          SizedBox(height: 16.h),

          /// 🔥 SPENDING (ENHANCED)
          _spendingCard(),

          SizedBox(height: 16.h),

          /// 🔥 CAMPAIGNS (UNCHANGED FOR NOW)
          /// 🔥 CAMPAIGNS (FULL FIXED)
          _activeCampaignsCard(),

          SizedBox(height: 16.h),

          /// 🔥 CUSTOMER ACTIONS
          _customerActionsCard(),

          SizedBox(height: 16.h),

          /// 🔥 CREATOR COLLAB
          _creatorCollabCard(),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  /// =========================================================
  /// 🔥 OTHER SCREENS
  /// =========================================================
  Widget _inbox() {
    final chats = [
      _chat(
        "Paityn Rosser",
        "Heyy Man, It’s been a while",
        "Yesterday",
        2,
        "https://i.pravatar.cc/150?img=1",
      ),
      _chat(
        "Zain Lipshutz",
        "Heyy Man, It’s been a while",
        "11:45 AM",
        0,
        "https://i.pravatar.cc/150?img=2",
      ),
      _chat(
        "Lydia Korsgaard",
        "Heyy Man, It’s been a while",
        "Yesterday",
        0,
        "https://i.pravatar.cc/150?img=3",
      ),
      _chat(
        "Roger Mango",
        "Heyy Man, It’s been a while",
        "Yesterday",
        2,
        "https://i.pravatar.cc/150?img=4",
      ),
      _chat(
        "Cheyenne Workman",
        "Heyy Man, It’s been a while",
        "Yesterday",
        0,
        "https://i.pravatar.cc/150?img=5",
      ),
      _chat(
        "Gretchen Botosh",
        "Heyy Man, It’s been a while",
        "Yesterday",
        0,
        "https://i.pravatar.cc/150?img=6",
      ),
    ];

    return Column(
      children: [
        /// TITLE
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Inbox",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        /// SEARCH BAR
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            height: 46.h,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Search",
                    style: TextStyle(color: Colors.white54, fontSize: 13.sp),
                  ),
                ),
                const Icon(Icons.search, color: Colors.white54),
              ],
            ),
          ),
        ),

        SizedBox(height: 10.h),

        /// LIST
        Expanded(
          child: ListView.builder(
            itemCount: chats.length,
            itemBuilder: (_, i) => _chatTile(chats[i]),
          ),
        ),
      ],
    );
  }

  Widget _chatTile(Map data) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SocialChatDetailPage(
              contactName: data["name"],
              avatarAsset: data["image"],
            ),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Column(
          children: [
            Row(
              children: [
                /// AVATAR
                CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(data["image"]),
                ),

                SizedBox(width: 12.w),

                /// TEXT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data["name"],
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        data["msg"],
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),

                /// RIGHT SIDE
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      data["time"],
                      style: TextStyle(color: Colors.white54, fontSize: 11.sp),
                    ),
                    SizedBox(height: 6.h),

                    if (data["count"] > 0)
                      Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "${data["count"]}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 12.h),

            /// GRADIENT DIVIDER
            Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.pink, Colors.transparent],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map _chat(String name, String msg, String time, int count, String image) {
    return {
      "name": name,
      "msg": msg,
      "time": time,
      "count": count,
      "image": image,
    };
  }

  Widget _analytics() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TITLE
          Text(
            "Analytics & ROI",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 4.h),

          Text(
            "Track your marketing performance",
            style: TextStyle(color: Colors.white54, fontSize: 12.sp),
          ),

          SizedBox(height: 14.h),

          /// FILTERS
          Row(
            children: [
              _filterChip("Last 7 Days", true),
              SizedBox(width: 8.w),
              _filterChip("Last 30 Days", false),
              SizedBox(width: 8.w),
              _filterChip("This Month", false),
            ],
          ),

          SizedBox(height: 16.h),

          /// STATS GRID
          Row(
            children: [
              Expanded(child: _statCardBlue()),
              SizedBox(width: 10.w),
              Expanded(child: _statCardPurple()),
            ],
          ),

          SizedBox(height: 10.h),

          Row(
            children: [
              Expanded(child: _statCardPink()),
              SizedBox(width: 10.w),
              Expanded(child: _statCardYellow()),
            ],
          ),

          SizedBox(height: 16.h),

          /// TOP PERFORMER
          _topPerformer(),

          SizedBox(height: 16.h),

          /// COST PER RESULT
          _costCard(),

          SizedBox(height: 16.h),

          /// CAMPAIGN PERFORMANCE
          _campaignPerformance(),

          SizedBox(height: 16.h),

          /// AUDIENCE
          _audienceCard(),

          SizedBox(height: 16.h),

          /// SUGGESTIONS
          _suggestionCard(),

          SizedBox(height: 30.h),
        ],
      ),
    );
  }

  Widget _filterChip(String text, bool active) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFFF4D6D) : const Color(0xFF3A3A3A),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : Colors.white70,
          fontSize: 12.sp,
        ),
      ),
    );
  }

  Widget _statCardBlue() {
    return _statBase(
      bg: const Color(0xFFD6E4FF),
      border: Colors.blue,
      icon: Icons.attach_money,
      iconColor: Colors.blue,
      value: "\$87",
      title: "Total Spent",
      growth: "↗ 12% vs last week",
    );
  }

  Widget _statCardPurple() {
    return _statBase(
      bg: const Color(0xFFE9D8FD),
      border: Colors.purple,
      icon: Icons.remove_red_eye,
      iconColor: Colors.purple,
      value: "11.6K",
      title: "Total Reach",
      growth: "↗ 28% vs last week",
    );
  }

  Widget _statCardPink() {
    return _statBase(
      bg: const Color(0xFFFFE4EC),
      border: Colors.pink,
      icon: Icons.chat_bubble_outline,
      iconColor: Colors.pink,
      value: "42",
      title: "Messages",
      growth: "↗ 18% vs last week",
    );
  }

  Widget _statCardYellow() {
    return _statBase(
      bg: const Color(0xFFFFF4CC),
      border: Colors.orange,
      icon: Icons.calendar_today,
      iconColor: Colors.orange,
      value: "12",
      title: "Bookings",
      growth: "↗ 25% vs last week",
    );
  }

  Widget _statBase({
    required Color bg,
    required Color border,
    required IconData icon,
    required Color iconColor,
    required String value,
    required String title,
    required String growth,
  }) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          SizedBox(height: 10.h),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4.h),
          Text(title, style: TextStyle(fontSize: 12.sp)),
          SizedBox(height: 6.h),
          Text(
            growth,
            style: const TextStyle(color: Colors.green, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _topPerformer() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFDFF5E6),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.green),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.workspace_premium, color: Colors.white),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Top Performer",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Weekend Haircut Special",
                    style: TextStyle(fontSize: 12.sp),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 12.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _tp("Reach", "3,420"),
              _tp("Messages", "28"),
              _tp("Cost/Msg", "\$1.21"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _costCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Cost Per Result",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 14.h),

          _costRow("Per Message", "\$2.07"),
          _costRow("Per Booking", "\$7.25"),
          _costRow("Per 1,000 Reach", "\$7.50"),
        ],
      ),
    );
  }

  Widget _costRow(String l, String v) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: TextStyle(color: Colors.white70)),
          Text(
            v,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _campaignPerformance() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Campaign Performance",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 14.h),

          _cpCard(true),
          SizedBox(height: 10.h),
          _cpCard(false),
        ],
      ),
    );
  }

  Widget _cpCard(bool best) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Weekend Haircut Special",
                style: TextStyle(color: Colors.white),
              ),
              if (best)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCFF3DD),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "Best",
                    style: TextStyle(color: Colors.green),
                  ),
                ),
            ],
          ),

          const Text("Boost • Active", style: TextStyle(color: Colors.white54)),

          SizedBox(height: 10.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _tp("Reach", "3,420"),
              _tp("Messages", "28"),
              _tp("Spent", "\$34"),
              _tp("ROI", "3.2x"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _audienceCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Best Performing Audience",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 14.h),

          _audItem("3-5 mile radius", "Best", true),
          _audItem("Ages 25-34", "Good", false),
          _audItem("Weekend timing", "Good", false),
        ],
      ),
    );
  }

  Widget _audItem(String t, String tag, bool active) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFD6E4FF) : const Color(0xFF3A3A3A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            t,
            style: TextStyle(color: active ? Colors.black : Colors.white),
          ),
          Text(
            tag,
            style: TextStyle(color: active ? Colors.blue : Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _suggestionCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFD6E4FF),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up, color: Colors.blue),
              SizedBox(width: 8.w),
              Text(
                "Next Step Suggestions",
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          const Text("• Boost this post again"),
          const Text("• Try Sponsored Room on weekend"),
          const Text("• Increase radius to 5 miles"),

          SizedBox(height: 14.h),

          Container(
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E6BFF), Color(0xFF1A4DFF)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                "Apply Suggestions",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ai() => _center("AI Screen");
  Widget _account() => _center("Account Screen");

  Widget _center(String text) {
    return Center(
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }

  /// =========================================================
  /// 🔥 COMPONENTS
  /// =========================================================
  Widget _actionCard({
    required String title,
    required IconData icon,
    required List<Color> colors,
  }) {
    return Container(
      height: 95.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 22.sp),
          SizedBox(height: 8.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _greenInfoCard() {
    return Container(
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: const Color(0xFFDFF5E6),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.trending_up, color: Colors.green, size: 20.sp),
          SizedBox(width: 10.w),

          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(color: Colors.black87, fontSize: 13.sp),
                children: const [
                  TextSpan(text: "Your Boost campaign generated "),
                  TextSpan(
                    text: "28 messages",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: " at \$1.20 per message. "),
                  TextSpan(text: "Try sponsoring a Room this weekend."),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _spendingCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2B2B),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Spending",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "View All",
                style: TextStyle(color: Colors.blue, fontSize: 12.sp),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          /// VALUES
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "This Week",
                    style: TextStyle(color: Colors.white54, fontSize: 12.sp),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "\$87",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "This Month",
                    style: TextStyle(color: Colors.white54, fontSize: 12.sp),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "\$342",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 16.h),

          /// PROGRESS TEXT
          Text(
            "Monthly Cap: \$200 remaining",
            style: TextStyle(color: Colors.white54, fontSize: 11.sp),
          ),

          SizedBox(height: 8.h),

          /// PROGRESS BAR
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.6,
              minHeight: 6.h,
              backgroundColor: Colors.white24,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _activeCampaignsCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Active Campaigns",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "2 running",
                style: TextStyle(color: Colors.blue, fontSize: 12.sp),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          _campaignCard(
            title: "Weekend Haircut Special",
            subtitle: "Boost • 2 days left",
            reach: "3,420",
            middle: "Messages",
            middleValue: "28",
            spent: "\$34",
          ),

          SizedBox(height: 10.h),

          _campaignCard(
            title: "New Location Promo",
            subtitle: "Feed Ad • 5 days left",
            reach: "8,150",
            middle: "Bookings",
            middleValue: "12",
            spent: "\$53",
          ),
        ],
      ),
    );
  }

  Widget _campaignCard({
    required String title,
    required String subtitle,
    required String reach,
    required String middle,
    required String middleValue,
    required String spent,
  }) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFF5A5A5A),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TITLE + BADGE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFCFF3DD),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  "Active",
                  style: TextStyle(
                    color: Colors.green.shade800,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 4.h),

          Text(
            subtitle,
            style: TextStyle(color: Colors.white70, fontSize: 11.sp),
          ),

          SizedBox(height: 12.h),

          /// STATS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stat("Reach", reach),
              _stat(middle, middleValue),
              _stat("Spent", spent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white70, fontSize: 11.sp),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _customerActionsCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Customer Actions",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 14.h),

          _actionItem(
            icon: Icons.chat_bubble_outline,
            bg: const Color(0xFFE6F0FF),
            iconColor: Colors.blue,
            title: "Messages",
            value: "42",
            growth: "+18%",
          ),

          _actionItem(
            icon: Icons.calendar_today,
            bg: const Color(0xFFF3E8FF),
            iconColor: Colors.purple,
            title: "Bookings",
            value: "12",
            growth: "+25%",
          ),

          _actionItem(
            icon: Icons.person_add_alt,
            bg: const Color(0xFFFFE4EC),
            iconColor: Colors.pink,
            title: "New Followers",
            value: "156",
            growth: "+34%",
          ),
        ],
      ),
    );
  }

  Widget _actionItem({
    required IconData icon,
    required Color bg,
    required Color iconColor,
    required String title,
    required String value,
    required String growth,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Row(
        children: [
          /// ICON
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: iconColor, size: 18.sp),
          ),

          SizedBox(width: 12.w),

          /// TEXT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: Colors.white, fontSize: 13.sp),
                ),
                Text(
                  "From marketing",
                  style: TextStyle(color: Colors.white54, fontSize: 11.sp),
                ),
              ],
            ),
          ),

          /// VALUE
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                growth,
                style: TextStyle(color: Colors.green, fontSize: 11.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _creatorCollabCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Creator Collaborations",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "View All",
                style: TextStyle(color: Colors.blue, fontSize: 12.sp),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          _collabItem(
            title: "2 New Offers",
            subtitle: "Awaiting creator response",
          ),

          SizedBox(height: 10.h),

          _collabItem(
            title: "1 In Progress",
            subtitle: "Content delivery expected Wed",
          ),
        ],
      ),
    );
  }

  Widget _collabItem({required String title, required String subtitle}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFD9F2E6), // SAME COLOR BOTH
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.black,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            style: TextStyle(color: Colors.black54, fontSize: 11.sp),
          ),
        ],
      ),
    );
  }

  /// =========================================================
  /// 🔥 BOTTOM NAV
  /// =========================================================
  Widget _bottomNav() {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      backgroundColor: Colors.black,
      selectedItemColor: Colors.pink,
      unselectedItemColor: Colors.grey,
      onTap: (i) => setState(() => currentIndex = i),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Dashboard"),
        BottomNavigationBarItem(icon: Icon(Icons.mail), label: "Inbox"),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: "Analytics",
        ),
        BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: "AI"),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Account"),
      ],
    );
  }
}

class _tp extends StatelessWidget {
  final String t, v;
  const _tp(this.t, this.v);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(t, style: const TextStyle(color: Colors.black54)),
        Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class BoostPage extends StatelessWidget {
  const BoostPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: const Text("Boost")),
      body: const Center(
        child: Text("Boost Screen", style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

class AdsManagerPage extends StatelessWidget {
  const AdsManagerPage({super.key});
  @override
  Widget build(BuildContext context) => _page("Ads Manager");
}

class CreatorsPage extends StatelessWidget {
  const CreatorsPage({super.key});
  @override
  Widget build(BuildContext context) => _page("Creators");
}

class SponsorPage extends StatelessWidget {
  const SponsorPage({super.key});
  @override
  Widget build(BuildContext context) => _page("Sponsor");
}

class PromotionsPage extends StatelessWidget {
  const PromotionsPage({super.key});
  @override
  Widget build(BuildContext context) => _page("Promotions");
}

class BillingPage extends StatelessWidget {
  const BillingPage({super.key});
  @override
  Widget build(BuildContext context) => _page("Billing");
}

// class ProfilePage extends StatelessWidget {
//   const ProfilePage({super.key});
//   @override
//   Widget build(BuildContext context) => _page("Profile");
// }

class StudioPage extends StatelessWidget {
  const StudioPage({super.key});
  @override
  Widget build(BuildContext context) => _page("Studio");
}

/// COMMON PAGE UI
Widget _page(String title) {
  return Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(backgroundColor: Colors.black, title: Text(title)),
    body: Center(
      child: Text("$title Screen", style: const TextStyle(color: Colors.white)),
    ),
  );
}
