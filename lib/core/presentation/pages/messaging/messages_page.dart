import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

/// Messages page showing list of conversations with category filters
class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  int _selectedCategoryIndex = 0;

  final List<String> _categories = [
    '🍔 Food Orders',
    '🛒 Grocery Orders',
    '💻 IT Services',
    '🚚 Food Truck For Event',
    '🧑 Home Services',
    '🛍️ Shopping',
  ];

  @override
  Widget build(BuildContext context) {
    final conversations = _getDummyConversations();

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const ServicesAppBar(locationName: 'New York'),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 16.h),
              child: Center(
                child: Text(
                  'Messages',
                  style: AppTypography.h2.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF303030),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 16.h)),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedCategoryIndex == index;
                  return Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: _buildCategoryTab(
                      _categories[index],
                      isSelected,
                      () {
                        setState(() {
                          _selectedCategoryIndex = index;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 30.h)),
          if (conversations.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.message_outlined,
                      size: 80.w,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No messages yet',
                      style: AppTypography.h3.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Start a conversation with service providers',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 14.sp,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      _buildConversationItem(context, conversations[index]),
                  childCount: conversations.length,
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: 80.h)),
        ],
      ),
    );
  }

  Widget _buildCategoryTab(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0077B6) : Colors.white,
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0077B6)
                : const Color(0xFF888888),
            width: isSelected ? 2.w : 0.939.w,
          ),
          borderRadius: BorderRadius.circular(73.r),
        ),
        child: Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: isSelected ? 14.sp : 13.146.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF888888),
          ),
        ),
      ),
    );
  }

  Widget _buildConversationItem(
    BuildContext context,
    Map<String, dynamic> conversation,
  ) {
    return InkWell(
      onTap: () {
        context.push(
          '${AppRoutes.messageDetail}'
          '?contactName=${Uri.encodeComponent(conversation['name'] as String)}'
          '&contactAvatar=${Uri.encodeComponent(conversation['avatar'] as String)}'
          '&isOnline=${conversation['isOnline']}',
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: const Color(0xFFF9F9F9),
          borderRadius: BorderRadius.circular(5.r),
          border: Border(
            bottom: BorderSide(color: const Color(0xFFB4B4B4), width: 1.h),
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 61.w,
              height: 61.w,
              decoration: BoxDecoration(
                color: conversation['color'] as Color,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  conversation['icon'] as IconData,
                  color: Colors.white,
                  size: 30.w,
                ),
              ),
            ),
            SizedBox(width: 8.w),

            // Message content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation['name'] as String,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4A4A4A),
                      height: 1.22,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    conversation['lastMessage'] as String,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF989898),
                      height: 1.22,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Time and unread indicator
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  conversation['time'] as String,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 9.137.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF585858),
                    height: 1.22,
                  ),
                ),
                if (conversation['unreadCount'] != null &&
                    conversation['unreadCount'] > 0) ...[
                  SizedBox(height: 8.h),
                  Container(
                    width: 20.w,
                    height: 20.w,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFCF2027), Color(0xFF691014)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${conversation['unreadCount']}',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.22,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getDummyConversations() {
    return [
      {
        'name': 'Burger House 🍔',
        'avatar': '',
        'icon': Icons.restaurant,
        'color': Colors.orange,
        'lastMessage': 'Your order has been picked up by the rider.',
        'time': '2 mins ago',
        'isOnline': true,
        'isRead': false,
        'unreadCount': 1,
      },
      {
        'name': 'Tandoor Express',
        'avatar': '',
        'icon': Icons.restaurant,
        'color': const Color(0xFFD2691E),
        'lastMessage': 'Your order has been picked up by the rider.',
        'time': '2 days ago',
        'isOnline': false,
        'isRead': true,
        'unreadCount': 0,
      },
    ];
  }
}
