/// Centralised asset-path constants.
///
/// Every value here must correspond to a file that exists on disk.
/// Grouped by feature so consumers can discover assets quickly.
class AppAssets {
  AppAssets._();

  // ──────────────────────────────────────────────────────────────────────
  // Social Bottom Navigation Icons (socialNavIcons)
  // ON = active tab, OFF = inactive tab.
  // Colors are baked into these assets — never tint them in code.
  // ──────────────────────────────────────────────────────────────────────
  static const String socialNavHomeOn = 'assets/icons/home_on.svg';
  static const String socialNavHomeOff = 'assets/icons/home_off.svg';
  static const String socialNavInboxOn = 'assets/icons/inbox_on.svg';
  static const String socialNavInboxOff = 'assets/icons/inbox_off.svg';
  static const String socialNavServicesOn = 'assets/icons/service_on.svg';
  static const String socialNavServicesOff = 'assets/icons/service_off.svg';

  /// Fallback person icon for the Profile tab when the user has no photo.
  static const String socialNavProfile = 'assets/icons/social/profile.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Inbox / Messages
  // ──────────────────────────────────────────────────────────────────────
  static const String inboxAddContact =
      'assets/icons/social/ri_user_add_line.svg';
  static const String inboxAddUser = 'assets/images/mdi_users-add-outline.png';
  static const String inboxSearch = 'assets/images/search.png';
  static const String inboxCreateGroup = 'assets/icons/social/tabler_users.svg';
  static const String inboxQrCode = 'assets/icons/social/qr_code.svg';
  static const String inboxClose = 'assets/icons/social/cross.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Notifications (system)
  // ──────────────────────────────────────────────────────────────────────
  static const String notifBell = 'assets/icons/social/notification_bell.svg';
  static const String notifAccount = 'assets/icons/notifications_account.svg';
  static const String notifBackArrow =
      'assets/icons/notifications_back_arrow.svg';
  static const String notifDelivery = 'assets/icons/notifications_delivery.svg';
  static const String notifOffer = 'assets/icons/notifications_offer.svg';
  static const String notifOrder = 'assets/icons/notifications_order.svg';
  static const String notifPaymentError =
      'assets/icons/notifications_payment_error.svg';
  static const String notifSettings = 'assets/icons/notifications_settings.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Chat Detail (message actions)
  // ──────────────────────────────────────────────────────────────────────
  static const String chatReply = 'assets/icons/social/chat_reply.webp';
  static const String chatForward = 'assets/icons/social/chat_forward.webp';
  static const String chatCopy = 'assets/icons/social/chat_copy.webp';
  static const String chatDelete = 'assets/icons/social/chat_delete.webp';

  // ──────────────────────────────────────────────────────────────────────
  // Chat Settings
  // ──────────────────────────────────────────────────────────────────────
  static const String chatSettingsAccount =
      'assets/icons/social/chat_settings_account.svg';
  static const String chatSettingsPrivacy =
      'assets/icons/social/chat_settings_privacy.svg';
  static const String chatSettingsChats =
      'assets/icons/social/chat_settings_chats.svg';
  static const String chatSettingsNotifications =
      'assets/icons/social/chat_settings_notifications.svg';
  static const String chatSettingsHelp =
      'assets/icons/social/chat_settings_help.svg';
  static const String chatSettingsInvite =
      'assets/icons/social/chat_settings_invite.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Chat Backup & Wallpaper
  // ──────────────────────────────────────────────────────────────────────
  static const String chatBackupArrow =
      'assets/icons/social/chat_backup_arrow.svg';
  static const String chatBackupCheck =
      'assets/icons/social/chat_backup_check.svg';
  static const String chatBackupClose =
      'assets/icons/social/chat_backup_close.svg';
  static const String chatWallpaperBrightnessHigh =
      'assets/icons/social/chat_wallpaper_brightness_high.svg';
  static const String chatWallpaperBrightnessLow =
      'assets/icons/social/chat_wallpaper_brightness_low.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Contact Info & Group Management
  // ──────────────────────────────────────────────────────────────────────
  static const String contactBackArrow =
      'assets/icons/social/contact_back_arrow.svg';
  static const String contactSearch = 'assets/icons/social/contact_search.svg';
  static const String contactMailUnread =
      'assets/icons/social/contact_mail_unread.svg';
  static const String contactArchive =
      'assets/icons/social/contact_archive.svg';
  static const String contactLock = 'assets/icons/social/contact_lock.svg';
  static const String contactClock = 'assets/icons/social/contact_clock.svg';
  static const String contactBellNotification =
      'assets/icons/social/contact_bell_notification.svg';
  static const String contactCreateGroup =
      'assets/icons/social/contact_create_group.svg';
  static const String contactArrow = 'assets/icons/social/contact_arrow.svg';
  static const String contactCheckTick =
      'assets/icons/social/contact_check_tick.svg';
  static const String contactCross = 'assets/icons/social/contact_cross.svg';
  static const String contactWarning =
      'assets/icons/social/contact_warning.svg';
  static const String contactCallClose =
      'assets/icons/social/social_call_close.svg';
  static const String groupPermissionsEdit =
      'assets/icons/social/group_permissions_edit.svg';
  static const String groupPermissionsMessage =
      'assets/icons/social/group_permissions_message.svg';
  static const String groupPermissionsUserAdd =
      'assets/icons/social/group_permissions_user_add.svg';
  static const String groupPermissionsLink =
      'assets/icons/social/group_permissions_link.svg';
  static const String groupPermissionsUserCog =
      'assets/icons/social/group_permissions_user_cog.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Chat Account Settings
  // ──────────────────────────────────────────────────────────────────────
  static const String chatAccountEmail =
      'assets/icons/social/chat_account_email.svg';
  static const String chatAccountPhone =
      'assets/icons/social/chat_account_phone.svg';
  static const String chatAccountSecurity =
      'assets/icons/social/chat_account_security.svg';
  static const String chatSecurityShield =
      'assets/icons/social/email_shield.webp';
  static const String chatDeactivateShield =
      'assets/icons/social/deactivate_shield.webp';
  static const String chatDeactivateWarning =
      'assets/icons/social/deactivate_warning_ellipse.svg';
  static const String chatSecurityShieldAlt =
      'assets/icons/social/security_notifications_shield.webp';

  // ──────────────────────────────────────────────────────────────────────
  // Audio / Voice Recording
  // ──────────────────────────────────────────────────────────────────────
  static const String audioMic = 'assets/icons/social/social_create_mic.svg';
  static const String audioSend = 'assets/icons/social/social_create_send.svg';
  static const String audioRecordingButton =
      'assets/icons/social/live_audio_recording_button.svg';
  static const String audioPlayButton =
      'assets/icons/social/live_audio_play_button.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Feed Actions
  // ──────────────────────────────────────────────────────────────────────
  static const String feedComment = 'assets/icons/social/feed/comment.svg';
  static const String feedLike = 'assets/icons/social/feed/like.svg';
  static const String feedMenu = 'assets/icons/social/feed/menu.svg';
  static const String feedReshare = 'assets/icons/social/feed/reshare.svg';
  static const String feedSaved = 'assets/icons/social/feed/saved.svg';
  static const String feedShare = 'assets/icons/social/feed/share.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Home Feed
  // ──────────────────────────────────────────────────────────────────────
  static const String homeFeedComment =
      'assets/icons/social/home_feed/ic_comment.webp';
  static const String homeFeedDislike =
      'assets/icons/social/home_feed/ic_dislike.webp';
  static const String homeFeedFav = 'assets/icons/social/home_feed/ic_fav.webp';
  static const String homeFeedFavFill =
      'assets/icons/social/home_feed/ic_fav_fill.webp';
  static const String homeFeedHeart =
      'assets/icons/social/home_feed/ic_heart.webp';
  static const String homeFeedHeartFill =
      'assets/icons/social/home_feed/ic_heart_fill.webp';
  static const String homeFeedRemake =
      'assets/icons/social/home_feed/ic_remake.webp';
  static const String homeFeedRepost =
      'assets/icons/social/home_feed/ic_repost.webp';
  static const String homeFeedShare =
      'assets/icons/social/home_feed/ic_share.webp';
  static const String homeFeedMoreOptions =
      'assets/icons/social/home_feed/ic_threedot.webp';

  // ──────────────────────────────────────────────────────────────────────
  // Social Create / Camera
  // ──────────────────────────────────────────────────────────────────────
  static const String createCameraSwitch =
      'assets/icons/social/social_create_camera_switch.svg';
  static const String createFlash =
      'assets/icons/social/social_create_flash.svg';
  static const String createText = 'assets/icons/social/social_create_text.svg';
  static const String createMusic =
      'assets/icons/social/social_create_music.svg';
  static const String createMusicNote =
      'assets/icons/social/social_create_music_note.svg';
  static const String createClose =
      'assets/icons/social/social_create_close.svg';
  static const String createRecordButton =
      'assets/icons/social/social_create_record_button.svg';
  static const String createStopButton =
      'assets/icons/social/social_create_stop_button.svg';
  static const String createCameraBold =
      'assets/icons/social/solar_camera_bold.webp';

  // ──────────────────────────────────────────────────────────────────────
  // Social Create Wallpapers
  // ──────────────────────────────────────────────────────────────────────
  static const String wallpaperRoad =
      'assets/images/social/chat_wallpaper_road.webp';
  static const String wallpaperMountains =
      'assets/images/social/chat_wallpaper_mountains.webp';
  static const String wallpaperFlowers =
      'assets/images/social/chat_wallpaper_flowers.webp';
  static const String wallpaperSpace =
      'assets/images/social/chat_wallpaper_space.webp';
  static const String wallpaperWaves =
      'assets/images/social/chat_wallpaper_waves.webp';

  // ──────────────────────────────────────────────────────────────────────
  // Social Effects & Overlays
  // ──────────────────────────────────────────────────────────────────────
  static const String effectVoteFilter =
      'assets/images/social/effect_vote_filter.webp';
  static const String effectPuppy = 'assets/images/social/effect_puppy.webp';
  static const String figmaFlip = 'assets/images/social/figma_flip.svg';
  static const String figmaEnhance = 'assets/images/social/figma_enhance.svg';
  static const String figmaEffects = 'assets/images/social/figma_effects.svg';

  // ──────────────────────────────────────────────────────────────────────
  // Social Templates
  // ──────────────────────────────────────────────────────────────────────
  static const String template2 = 'assets/images/social/template_2.webp';
  static const String template3 = 'assets/images/social/template_3.webp';
  static const String soundIcon = 'assets/icons/social/sound_icon.svg';
  //report
  static const String reportWarning = 'assets/icons/report.svg';
  static const String reportFlag = 'assets/icons/flag.svg';
  static const String reportHide = 'assets/icons/hide.svg';

  //Inbox
  static const String systemNotification =
      'assets/icons/system_notification.svg';
}
