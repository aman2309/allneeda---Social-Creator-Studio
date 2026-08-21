import 'package:mr_amani_customer_app/features/social_profile/domain/entities/social_profile.dart';

/// Holds data collected across the professional profile setup wizard until create API runs.
class ProfessionalProfileWizardState {
  ProfessionalProfileWizardState._();
  static final ProfessionalProfileWizardState instance =
      ProfessionalProfileWizardState._();

  String? pageName;
  int? categoryId;
  String? profileImageUrl;
  String? pageCoverImageUrl;
  List<ProfileInfoEntry> profileInfo = [];
  List<int> inviteFriendsIds = [];

  /// Device contact IDs selected on the invite step (platform user IDs are not available from the address book).
  List<String> inviteDeviceContactIds = [];

  void reset() {
    pageName = null;
    categoryId = null;
    profileImageUrl = null;
    pageCoverImageUrl = null;
    profileInfo = [];
    inviteFriendsIds = [];
    inviteDeviceContactIds = [];
  }
}
