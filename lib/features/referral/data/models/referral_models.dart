import '../../domain/entities/referral_apply_result.dart';
import '../../domain/entities/referral_code_details.dart';
import '../../domain/entities/referral_contact.dart';
import '../../domain/entities/referral_screen.dart';
import '../../domain/entities/referral_send_invite_result.dart';
import '../../domain/entities/referral_share.dart';

class ReferralContactModel extends ReferralContact {
  const ReferralContactModel({
    required super.id,
    required super.userId,
    required super.name,
    required super.firstName,
    required super.lastName,
    required super.username,
    required super.phoneNo,
    required super.countryCode,
    required super.image,
    required super.isSelected,
  });

  factory ReferralContactModel.fromJson(Map<String, dynamic> json) {
    return ReferralContactModel(
      id: json['_id'] as String? ?? '',
      userId: json['user_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      username: json['username'] as String? ?? '',
      phoneNo: json['phoneNo'] as String? ?? '',
      countryCode: json['countryCode'] as String? ?? '',
      image: json['image'] as String? ?? '',
      isSelected: json['isSelected'] as bool? ?? false,
    );
  }
}

class ReferralShareInfoModel extends ReferralShareInfo {
  const ReferralShareInfoModel({
    required super.referralCode,
    required super.shareLink,
    required super.deepLink,
    required super.shareTitle,
    required super.shareMessage,
  });

  factory ReferralShareInfoModel.fromJson(Map<String, dynamic> json) {
    return ReferralShareInfoModel(
      referralCode: json['referralCode'] as String? ?? '',
      shareLink: json['shareLink'] as String? ?? '',
      deepLink: json['deepLink'] as String? ?? '',
      shareTitle: json['shareTitle'] as String? ?? '',
      shareMessage: json['shareMessage'] as String? ?? '',
    );
  }
}

class ReferralScreenCardModel extends ReferralScreenCard {
  const ReferralScreenCardModel({
    required super.imageKey,
    required super.title,
    required super.description,
    required super.buttonText,
  });

  factory ReferralScreenCardModel.fromJson(Map<String, dynamic> json) {
    return ReferralScreenCardModel(
      imageKey: json['imageKey'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      buttonText: json['buttonText'] as String? ?? '',
    );
  }
}

class ReferralScreenConfigModel extends ReferralScreenConfig {
  const ReferralScreenConfigModel({
    required super.key,
    required super.title,
    required super.card,
  });

  factory ReferralScreenConfigModel.fromJson(Map<String, dynamic> json) {
    return ReferralScreenConfigModel(
      key: json['key'] as String? ?? '',
      title: json['title'] as String? ?? '',
      card: ReferralScreenCardModel.fromJson(
        json['card'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class ReferralSendToSheetConfigModel extends ReferralSendToSheetConfig {
  const ReferralSendToSheetConfigModel({
    required super.title,
    required super.shareLinkButtonText,
    required super.searchPlaceholder,
    required super.frequentlyContactedTitle,
    required super.allContactsTitle,
    required super.sendButtonText,
    required super.frequentlyContacted,
    required super.allContacts,
  });

  factory ReferralSendToSheetConfigModel.fromJson(Map<String, dynamic> json) {
    final contacts = json['contacts'] as Map<String, dynamic>? ?? {};
    return ReferralSendToSheetConfigModel(
      title: json['title'] as String? ?? '',
      shareLinkButtonText: json['shareLinkButtonText'] as String? ?? '',
      searchPlaceholder: json['searchPlaceholder'] as String? ?? '',
      frequentlyContactedTitle:
          json['frequentlyContactedTitle'] as String? ?? '',
      allContactsTitle: json['allContactsTitle'] as String? ?? '',
      sendButtonText: json['sendButtonText'] as String? ?? '',
      frequentlyContacted: (contacts['frequentlyContacted'] as List<dynamic>?)
              ?.map(
                (e) => ReferralContactModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      allContacts: (contacts['allContacts'] as List<dynamic>?)
              ?.map(
                (e) => ReferralContactModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }
}

class ReferralShareSheetActionModel extends ReferralShareSheetAction {
  const ReferralShareSheetActionModel({
    required super.key,
    required super.label,
    required super.type,
    required super.enabled,
  });

  factory ReferralShareSheetActionModel.fromJson(Map<String, dynamic> json) {
    return ReferralShareSheetActionModel(
      key: json['key'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: json['type'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? false,
    );
  }
}

class ReferralShareSheetConfigModel extends ReferralShareSheetConfig {
  const ReferralShareSheetConfigModel({
    required super.title,
    required super.subtitle,
    required super.actions,
  });

  factory ReferralShareSheetConfigModel.fromJson(Map<String, dynamic> json) {
    return ReferralShareSheetConfigModel(
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      actions: (json['actions'] as List<dynamic>?)
              ?.map(
                (e) => ReferralShareSheetActionModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }
}

class ReferralScreenDataModel extends ReferralScreenData {
  const ReferralScreenDataModel({
    required super.screen,
    required super.sendToSheet,
    required super.shareSheet,
    required super.share,
  });

  factory ReferralScreenDataModel.fromJson(Map<String, dynamic> json) {
    return ReferralScreenDataModel(
      screen: ReferralScreenConfigModel.fromJson(
        json['screen'] as Map<String, dynamic>? ?? {},
      ),
      sendToSheet: ReferralSendToSheetConfigModel.fromJson(
        json['sendToSheet'] as Map<String, dynamic>? ?? {},
      ),
      shareSheet: ReferralShareSheetConfigModel.fromJson(
        json['shareSheet'] as Map<String, dynamic>? ?? {},
      ),
      share: ReferralShareInfoModel.fromJson(
        json['share'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class ReferralReferrerModel extends ReferralReferrer {
  const ReferralReferrerModel({
    required super.id,
    required super.userId,
    required super.firstName,
    required super.lastName,
  });

  factory ReferralReferrerModel.fromJson(Map<String, dynamic> json) {
    return ReferralReferrerModel(
      id: json['_id'] as String? ?? '',
      userId: json['user_id'] as int? ?? 0,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
    );
  }
}

class ReferralCodeDetailsModel extends ReferralCodeDetails {
  const ReferralCodeDetailsModel({
    required super.referralCode,
    required super.referrer,
    required super.shareLink,
    required super.deepLink,
  });

  factory ReferralCodeDetailsModel.fromJson(Map<String, dynamic> json) {
    return ReferralCodeDetailsModel(
      referralCode: json['referralCode'] as String? ?? '',
      referrer: ReferralReferrerModel.fromJson(
        json['referrer'] as Map<String, dynamic>? ?? {},
      ),
      shareLink: json['shareLink'] as String? ?? '',
      deepLink: json['deepLink'] as String? ?? '',
    );
  }
}

class ReferralApplyResultModel extends ReferralApplyResult {
  const ReferralApplyResultModel({
    required super.referralId,
    required super.status,
    required super.referrerUserId,
    required super.referredUserId,
  });

  factory ReferralApplyResultModel.fromJson(Map<String, dynamic> json) {
    final referralFrom = json['Referral_from'] as Map<String, dynamic>? ?? {};
    final referralTo = json['Referral_To'] as Map<String, dynamic>? ?? {};
    return ReferralApplyResultModel(
      referralId: json['Referral_id'] as int? ?? 0,
      status: json['Status'] as bool? ?? false,
      referrerUserId: referralFrom['user_id'] as int? ?? 0,
      referredUserId: referralTo['user_id'] as int? ?? 0,
    );
  }
}

class ReferralSendInviteResultModel extends ReferralSendInviteResult {
  const ReferralSendInviteResultModel({
    required super.recipients,
    required super.message,
    required super.share,
  });

  factory ReferralSendInviteResultModel.fromJson(Map<String, dynamic> json) {
    return ReferralSendInviteResultModel(
      recipients: (json['recipients'] as List<dynamic>?)
              ?.map(
                (e) => ReferralContactModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      message: json['message'] as String? ?? '',
      share: ReferralShareInfoModel.fromJson(
        json['share'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}
