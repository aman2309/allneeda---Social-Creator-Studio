import 'package:equatable/equatable.dart';

import 'referral_contact.dart';
import 'referral_share.dart';

class ReferralScreenCard extends Equatable {
  const ReferralScreenCard({
    required this.imageKey,
    required this.title,
    required this.description,
    required this.buttonText,
  });

  final String imageKey;
  final String title;
  final String description;
  final String buttonText;

  @override
  List<Object?> get props => [imageKey, title, description, buttonText];
}

class ReferralScreenConfig extends Equatable {
  const ReferralScreenConfig({
    required this.key,
    required this.title,
    required this.card,
  });

  final String key;
  final String title;
  final ReferralScreenCard card;

  @override
  List<Object?> get props => [key, title, card];
}

class ReferralSendToSheetConfig extends Equatable {
  const ReferralSendToSheetConfig({
    required this.title,
    required this.shareLinkButtonText,
    required this.searchPlaceholder,
    required this.frequentlyContactedTitle,
    required this.allContactsTitle,
    required this.sendButtonText,
    required this.frequentlyContacted,
    required this.allContacts,
  });

  final String title;
  final String shareLinkButtonText;
  final String searchPlaceholder;
  final String frequentlyContactedTitle;
  final String allContactsTitle;
  final String sendButtonText;
  final List<ReferralContact> frequentlyContacted;
  final List<ReferralContact> allContacts;

  @override
  List<Object?> get props => [
        title,
        shareLinkButtonText,
        searchPlaceholder,
        frequentlyContactedTitle,
        allContactsTitle,
        sendButtonText,
        frequentlyContacted,
        allContacts,
      ];
}

class ReferralShareSheetAction extends Equatable {
  const ReferralShareSheetAction({
    required this.key,
    required this.label,
    required this.type,
    required this.enabled,
  });

  final String key;
  final String label;
  final String type;
  final bool enabled;

  @override
  List<Object?> get props => [key, label, type, enabled];
}

class ReferralShareSheetConfig extends Equatable {
  const ReferralShareSheetConfig({
    required this.title,
    required this.subtitle,
    required this.actions,
  });

  final String title;
  final String subtitle;
  final List<ReferralShareSheetAction> actions;

  @override
  List<Object?> get props => [title, subtitle, actions];
}

class ReferralScreenData extends Equatable {
  const ReferralScreenData({
    required this.screen,
    required this.sendToSheet,
    required this.shareSheet,
    required this.share,
  });

  final ReferralScreenConfig screen;
  final ReferralSendToSheetConfig sendToSheet;
  final ReferralShareSheetConfig shareSheet;
  final ReferralShareInfo share;

  @override
  List<Object?> get props => [screen, sendToSheet, shareSheet, share];
}
