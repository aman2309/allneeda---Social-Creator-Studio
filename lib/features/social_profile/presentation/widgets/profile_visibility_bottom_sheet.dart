import 'package:flutter/material.dart';

import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/privacy_options_bottom_sheet.dart';

/// Visibility option for profile field privacy
enum ProfileFieldVisibility { everyone, friends, onlyYou }

/// Convert to API policy string: Everyone, Friends, Only Me
String profileVisibilityToPolicy(ProfileFieldVisibility v) {
  switch (v) {
    case ProfileFieldVisibility.everyone:
      return 'Everyone';
    case ProfileFieldVisibility.friends:
      return 'Friends';
    case ProfileFieldVisibility.onlyYou:
      return 'Only Me';
  }
}

/// Parse API policy string to ProfileFieldVisibility
ProfileFieldVisibility policyToProfileVisibility(String? policy) {
  switch (policy) {
    case 'Everyone':
      return ProfileFieldVisibility.everyone;
    case 'Friends':
      return ProfileFieldVisibility.friends;
    case 'Only Me':
      return ProfileFieldVisibility.onlyYou;
    default:
      return ProfileFieldVisibility.everyone;
  }
}

/// Shows the shared [PrivacyOptionsBottomSheet] (the same design already
/// used by LIVE's privacy picker) for picking who can see a profile field.
Future<ProfileFieldVisibility?> showProfileVisibilityBottomSheet(
  BuildContext context, {
  required ProfileFieldVisibility initialVisibility,
}) {
  return PrivacyOptionsBottomSheet.show<ProfileFieldVisibility>(
    context,
    title: 'Privacy options',
    current: initialVisibility,
    options: const [
      PrivacyOptionItem(
        icon: Icons.public_outlined,
        label: 'Everyone',
        value: ProfileFieldVisibility.everyone,
      ),
      PrivacyOptionItem(
        icon: Icons.group_outlined,
        label: 'Friends',
        value: ProfileFieldVisibility.friends,
      ),
      PrivacyOptionItem(
        icon: Icons.lock_outline,
        label: 'Only you',
        value: ProfileFieldVisibility.onlyYou,
      ),
    ],
  );
}
