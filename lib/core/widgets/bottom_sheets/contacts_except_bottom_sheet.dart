import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_typography.dart';

/// Bottom sheet for selecting contacts to exclude
class ContactsExceptBottomSheet extends StatefulWidget {
  const ContactsExceptBottomSheet({
    super.key,
    this.initialSelectedContacts = const [],
  });

  final List<String> initialSelectedContacts;

  static Future<List<String>?> show(
    BuildContext context, {
    List<String> initialSelectedContacts = const [],
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ContactsExceptBottomSheet(
        initialSelectedContacts: initialSelectedContacts,
      ),
    );
  }

  @override
  State<ContactsExceptBottomSheet> createState() =>
      _ContactsExceptBottomSheetState();
}

class _ContactsExceptBottomSheetState extends State<ContactsExceptBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedContactIds = {};
  List<_Contact> _filteredContacts = _mockContacts;

  @override
  void initState() {
    super.initState();
    _selectedContactIds.addAll(widget.initialSelectedContacts);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredContacts = _mockContacts;
      } else {
        _filteredContacts = _mockContacts
            .where(
              (contact) =>
                  contact.name.toLowerCase().contains(query) ||
                  contact.subtitle.toLowerCase().contains(query),
            )
            .toList();
      }
    });
  }

  void _toggleContact(String contactId) {
    setState(() {
      if (_selectedContactIds.contains(contactId)) {
        _selectedContactIds.remove(contactId);
      } else {
        _selectedContactIds.add(contactId);
      }
    });
  }

  void _onDone() {
    Navigator.of(context).pop(_selectedContactIds.toList());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.sh * 0.85,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 14.h, 13.w, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        'My contacts except...',
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 30.w,
                      height: 30.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF38383A),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, size: 14.w, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 15.h),

            // Search bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Container(
                height: 52.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: TextField(
                  controller: _searchController,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search name or number',
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      color: const Color(0xFF696969),
                    ),
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(left: 19.w, right: 12.w),
                      child: Icon(
                        Icons.search,
                        size: 24.w,
                        color: Colors.white,
                      ),
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minWidth: 24.w,
                      minHeight: 24.w,
                    ),
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 19.w,
                      vertical: 13.h,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 14.h),

            // Contact list
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                itemCount: _filteredContacts.length,
                separatorBuilder: (context, index) => Container(
                  height: 1.h,
                  margin: EdgeInsets.only(left: 60.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFF467E).withValues(alpha: 0.6),
                        const Color(0xFFFF9557).withValues(alpha: 0.6),
                      ],
                    ),
                  ),
                ),
                itemBuilder: (context, index) {
                  final contact = _filteredContacts[index];
                  final isSelected = _selectedContactIds.contains(contact.id);
                  return _ContactItem(
                    contact: contact,
                    isSelected: isSelected,
                    onTap: () => _toggleContact(contact.id),
                  );
                },
              ),
            ),

            // Done button
            SizedBox(
              width: double.infinity,
              height: 70.h,
              child: ElevatedButton(
                onPressed: _onDone,
                style:
                    ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ).copyWith(
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                    ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.dashboardPink,
                        AppColors.dashboardOrange,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: Text(
                      'Done',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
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
}

class _ContactItem extends StatelessWidget {
  const _ContactItem({
    required this.contact,
    required this.isSelected,
    required this.onTap,
  });

  final _Contact contact;
  final bool isSelected;
  final VoidCallback onTap;

  static const LinearGradient _gradient = LinearGradient(
    colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
  );

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 7.h),
        child: Row(
          children: [
            // Avatar
            ClipRRect(
              borderRadius: BorderRadius.circular(100.r),
              child: Image.asset(
                contact.avatarAsset,
                width: 60.w,
                height: 60.w,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 60.w,
                    height: 60.w,
                    color: const Color(0xFF2A2A2A),
                    child: Icon(Icons.person, size: 30.w, color: Colors.white),
                  );
                },
              ),
            ),
            SizedBox(width: 14.w),
            // Name and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    contact.subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF6A6C6B),
                    ),
                  ),
                ],
              ),
            ),
            // Timestamp and checkbox
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  contact.timestamp,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF6A6C6B),
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  width: 18.w,
                  height: 18.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(4.r),
                    border: Border.all(
                      color: const Color(0xFFFF467E),
                      width: 1.w,
                    ),
                    gradient: isSelected ? _gradient : null,
                    color: isSelected ? null : Colors.transparent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Contact {
  const _Contact({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.timestamp,
    required this.avatarAsset,
  });

  final String id;
  final String name;
  final String subtitle;
  final String timestamp;
  final String avatarAsset;
}

const _mockContacts = [
  _Contact(
    id: '1',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: '11:45 AM',
    avatarAsset: 'assets/images/profile/profile_abhishek_raj.webp',
  ),
  _Contact(
    id: '2',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_customer_care.webp',
  ),
  _Contact(
    id: '3',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_steak_house.webp',
  ),
  _Contact(
    id: '4',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_edit_avatar.webp',
  ),
  _Contact(
    id: '5',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_abhishek_raj.webp',
  ),
  _Contact(
    id: '6',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_customer_care.webp',
  ),
  _Contact(
    id: '7',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_steak_house.webp',
  ),
  _Contact(
    id: '8',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_edit_avatar.webp',
  ),
  _Contact(
    id: '9',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_abhishek_raj.webp',
  ),
  _Contact(
    id: '10',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_customer_care.webp',
  ),
  _Contact(
    id: '11',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_steak_house.webp',
  ),
  _Contact(
    id: '12',
    name: 'John Smith',
    subtitle: 'Heyy Man, It\'s been a while',
    timestamp: 'Yesterday',
    avatarAsset: 'assets/images/profile/profile_edit_avatar.webp',
  ),
];
