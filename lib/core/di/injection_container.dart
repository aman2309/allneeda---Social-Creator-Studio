import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/providers/people_you_may_know_provider.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/delete_user.dart';
import 'package:mr_amani_customer_app/features/live/data/datasources/live_gift_remote_datasource.dart';
import 'package:mr_amani_customer_app/features/live/data/repositories/live_gift_repository_impl.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_gift_repository.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/live_goal_provider.dart';
import 'package:mr_amani_customer_app/features/referral_program/controller/referral_controller.dart';
import 'package:mr_amani_customer_app/features/referral_program/controller/referral_earning_history_controller.dart';
import 'package:mr_amani_customer_app/features/referral_program/repository/referral_repository.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/data/datasources/stripe_payment_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/data/datasources/stripe_payment_remote_data_source_impl.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/data/repositories/stripe_payment_repository_impl.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/domain/repositories/stripe_payment_repository.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/domain/usecases/confirm_stripe_payment_intent.dart';
import 'package:mr_amani_customer_app/features/stripe_payment_social/domain/usecases/create_stripe_payment_intent.dart';
import 'package:mr_amani_customer_app/features/support/data/services/report_notification_service.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_pin_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/repository/wallet_repository.dart';
import 'package:mr_amani_customer_app/update_pin_status.dart';

import '../../core/presentation/pages/social/other/providers/other_users_provider.dart';
import '../../features/account_center/data/datasources/account_center_remote_data_source.dart';
import '../../features/account_center/data/datasources/account_center_remote_data_source_impl.dart';
import '../../features/account_center/data/repositories/account_center_repository_impl.dart';
import '../../features/account_center/domain/repositories/account_center_repository.dart';
import '../../features/account_center/domain/usecases/create_account.dart';
import '../../features/account_center/domain/usecases/get_account_center.dart';
import '../../features/account_center/domain/usecases/skip_interests.dart';
import '../../features/account_center/domain/usecases/switch_account.dart';
import '../../features/account_center/domain/usecases/update_interests.dart';
import '../../features/account_center/domain/usecases/verify_signup_otp.dart';
import '../../features/account_center/presentation/providers/account_center_provider.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source_impl.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/check_user_login.dart';
import '../../features/auth/domain/usecases/create_user.dart';
import '../../features/auth/domain/usecases/forgot_password_change_password.dart';
import '../../features/auth/domain/usecases/forgot_password_mobile_verify.dart';
import '../../features/auth/domain/usecases/forgot_password_otp_verify.dart';
import '../../features/auth/domain/usecases/login_with_email.dart';
import '../../features/auth/domain/usecases/resend_otp.dart';
import '../../features/auth/domain/usecases/send_otp.dart';
import '../../features/auth/domain/usecases/update_location.dart';
import '../../features/auth/domain/usecases/verify_otp.dart';
import '../../features/business_tag/data/datasources/business_tag_remote_data_source.dart';
import '../../features/business_tag/data/datasources/business_tag_remote_data_source_impl.dart';
import '../../features/business_tag/data/repositories/business_tag_repository_impl.dart';
import '../../features/business_tag/domain/repositories/business_tag_repository.dart';
import '../../features/business_tag/domain/usecases/get_all_business_tags.dart';
import '../../features/chat/data/datasources/chat_remote_data_source.dart';
import '../../features/chat/data/datasources/chat_remote_data_source_impl.dart';
import '../../features/chat/data/datasources/socket_data_source.dart';
import '../../features/chat/data/datasources/socket_data_source_impl.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/connect_chat.dart';
import '../../features/chat/domain/usecases/create_chat_conversation.dart';
import '../../features/chat/domain/usecases/get_chat_history.dart';
import '../../features/chat/domain/usecases/get_conversations.dart';
import '../../features/chat/domain/usecases/manage_chat_conversation.dart';
import '../../features/chat/domain/usecases/search_chat_messages.dart';
import '../../features/chat/domain/usecases/search_chat_users.dart';
import '../../features/chat/domain/usecases/send_message.dart';
import '../../features/chat/domain/usecases/send_typing_indicator.dart';
import '../../features/chat/presentation/providers/chat_provider.dart';
import '../../features/file_upload/data/datasources/file_upload_remote_data_source.dart';
import '../../features/file_upload/data/datasources/file_upload_remote_data_source_impl.dart';
import '../../features/file_upload/data/repositories/file_upload_repository_impl.dart';
import '../../features/file_upload/domain/repositories/file_upload_repository.dart';
import '../../features/file_upload/domain/usecases/upload_file.dart';
import '../../features/friend_requests/data/datasources/friend_request_remote_data_source.dart';
import '../../features/friend_requests/data/datasources/friend_request_remote_data_source_impl.dart';
import '../../features/friend_requests/data/repositories/friend_request_repository_impl.dart';
import '../../features/friend_requests/domain/repositories/friend_request_repository.dart';
import '../../features/friend_requests/domain/usecases/accept_friend_request.dart';
import '../../features/friend_requests/domain/usecases/follow_user.dart';
import '../../features/friend_requests/domain/usecases/get_all_friends.dart';
import '../../features/friend_requests/domain/usecases/get_friend_requests_by_auth.dart';
import '../../features/friend_requests/domain/usecases/reject_friend_request.dart';
import '../../features/friend_requests/domain/usecases/remove_friend.dart';
import '../../features/friend_requests/domain/usecases/send_friend_request.dart';
import '../../features/friend_requests/domain/usecases/unfollow_user.dart';
import '../../features/friend_requests/presentation/providers/friend_request_provider.dart';
import '../../features/hobby/data/datasources/hobby_remote_data_source.dart';
import '../../features/hobby/data/datasources/hobby_remote_data_source_impl.dart';
import '../../features/hobby/presentation/providers/hobby_provider.dart';
import '../../features/influencer/data/datasources/influencer_remote_data_source.dart';
import '../../features/influencer/data/datasources/influencer_remote_data_source_impl.dart';
import '../../features/influencer/data/repositories/influencer_repository_impl.dart';
import '../../features/influencer/domain/repositories/influencer_repository.dart';
import '../../features/influencer/domain/usecases/create_influencer.dart';
import '../../features/live/data/datasources/agora_live_service.dart';
import '../../features/live/data/datasources/live_remote_data_source.dart';
import '../../features/live/data/datasources/live_remote_data_source_impl.dart';
import '../../features/live/data/repositories/live_repository_impl.dart';
import '../../features/live/data/services/live_socket_service.dart';
import '../../features/live/domain/repositories/live_repository.dart';
import '../../features/live/domain/repositories/live_streaming_repository.dart';
import '../../features/live/domain/usecases/discard_live_recording_use_case.dart';
import '../../features/live/domain/usecases/publish_live_replay_use_case.dart';
import '../../features/live/domain/usecases/start_live_composite_recording_use_case.dart';
import '../../features/live/domain/usecases/stop_live_composite_recording_use_case.dart';
import '../../features/live/domain/usecases/update_live_composite_layout_use_case.dart';
import '../../features/live/presentation/providers/comment_manager.dart';
import '../../features/live/presentation/providers/social_media_live_provider.dart';
import '../../features/notifications/data/datasources/notification_remote_data_source.dart';
import '../../features/notifications/data/datasources/notification_remote_data_source_impl.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/domain/usecases/delete_notification.dart';
import '../../features/notifications/domain/usecases/get_notifications.dart';
import '../../features/notifications/domain/usecases/get_system_notifications.dart';
import '../../features/notifications/domain/usecases/mark_system_notification_read.dart';
import '../../features/notifications/domain/usecases/update_notification.dart';
import '../../features/notifications/presentation/providers/notification_provider.dart';
import '../../features/onboarding/data/datasources/interest_remote_data_source.dart';
import '../../features/onboarding/data/datasources/interest_remote_data_source_impl.dart';
import '../../features/onboarding/presentation/providers/interest_selection_provider.dart';
import '../../features/payment_methods/data/datasources/payment_method_remote_data_source.dart';
import '../../features/payment_methods/data/datasources/payment_method_remote_data_source_impl.dart';
import '../../features/payment_methods/data/repositories/payment_method_repository_impl.dart';
import '../../features/payment_methods/domain/repositories/payment_method_repository.dart';
import '../../features/payment_methods/domain/usecases/get_payment_methods_by_auth.dart';
import '../../features/payment_methods/presentation/providers/payment_methods_provider.dart';
import '../../features/privacy_policy/data/datasources/privacy_policy_remote_data_source.dart';
import '../../features/privacy_policy/data/datasources/privacy_policy_remote_data_source_impl.dart';
import '../../features/privacy_policy/data/repositories/privacy_policy_repository_impl.dart';
import '../../features/privacy_policy/domain/repositories/privacy_policy_repository.dart';
import '../../features/privacy_policy/domain/usecases/get_privacy_policies.dart';
import '../../features/privacy_policy/presentation/providers/privacy_policy_provider.dart';
import '../../features/profile_settings/data/datasources/profile_setting_remote_data_source.dart';
import '../../features/profile_settings/data/datasources/profile_setting_remote_data_source_impl.dart';
import '../../features/profile_settings/data/repositories/profile_setting_repository_impl.dart';
import '../../features/profile_settings/domain/repositories/profile_setting_repository.dart';
import '../../features/profile_settings/domain/usecases/create_profile_setting.dart';
import '../../features/profile_settings/domain/usecases/get_profile_setting_by_auth.dart';
import '../../features/profile_settings/domain/usecases/update_profile_setting.dart';
import '../../features/profile_settings/presentation/providers/locale_provider.dart';
import '../../features/profile_settings/presentation/providers/profile_settings_provider.dart';
import '../../features/reel_draft/data/datasources/reel_draft_remote_data_source.dart';
import '../../features/reel_draft/data/datasources/reel_draft_remote_data_source_impl.dart';
import '../../features/reel_draft/data/repositories/reel_draft_repository_impl.dart';
import '../../features/reel_draft/domain/repositories/reel_draft_repository.dart';
import '../../features/reel_draft/domain/usecases/create_reel_draft.dart';
import '../../features/reel_draft/domain/usecases/delete_reel_draft.dart';
import '../../features/reel_draft/domain/usecases/get_reel_drafts_by_auth.dart';
import '../../features/reel_draft/domain/usecases/update_reel_draft.dart';
import '../../features/search/data/search_api.dart';
import '../../features/search/data/search_repository.dart';
import '../../features/search/providers/search_provider.dart';
import '../../features/social_profile/data/datasources/social_profile_remote_data_source.dart';
import '../../features/social_profile/data/datasources/social_profile_remote_data_source_impl.dart';
import '../../features/social_profile/data/repositories/social_profile_repository_impl.dart';
import '../../features/social_profile/domain/repositories/social_profile_repository.dart';
import '../../features/social_profile/domain/usecases/create_social_profile.dart';
import '../../features/social_profile/domain/usecases/get_all_social_profile_pages.dart';
import '../../features/social_profile/presentation/providers/change_dob_id_flow_provider.dart';
import '../../features/social_reel_comments/data/datasources/social_reel_comment_remote_data_source.dart';
import '../../features/social_reel_comments/data/datasources/social_reel_comment_remote_data_source_impl.dart';
import '../../features/social_reel_comments/data/repositories/social_reel_comment_repository_impl.dart';
import '../../features/social_reel_comments/domain/repositories/social_reel_comment_repository.dart';
import '../../features/social_reel_comments/domain/usecases/create_reel_comment.dart';
import '../../features/social_reel_comments/domain/usecases/dislike_reel_comment.dart';
import '../../features/social_reel_comments/domain/usecases/get_all_reel_comments.dart';
import '../../features/social_reel_comments/domain/usecases/like_reel_comment.dart';
import '../../features/social_reel_comments/presentation/providers/social_reel_comment_provider.dart';
import '../../features/social_reels/data/datasources/social_reel_remote_data_source.dart';
import '../../features/social_reels/data/datasources/social_reel_remote_data_source_impl.dart';
import '../../features/social_reels/data/repositories/social_reel_repository_impl.dart';
import '../../features/social_reels/domain/repositories/social_reel_repository.dart';
import '../../features/social_reels/domain/usecases/create_reel.dart';
import '../../features/social_reels/domain/usecases/create_story.dart';
import '../../features/social_reels/domain/usecases/delete_reel.dart';
import '../../features/social_reels/domain/usecases/get_all_ar_objects.dart';
import '../../features/social_reels/domain/usecases/get_all_reels.dart';
import '../../features/social_reels/domain/usecases/get_ar_categories.dart';
import '../../features/social_reels/domain/usecases/get_ar_objects_by_category.dart';
import '../../features/social_reels/domain/usecases/get_reel_by_id.dart';
import '../../features/social_reels/domain/usecases/get_reels_by_auth.dart';
import '../../features/social_reels/domain/usecases/record_reel_view.dart';
import '../../features/social_reels/domain/usecases/update_reel.dart';
import '../../features/social_reels/presentation/providers/social_reel_provider.dart';
import '../../features/social_reels/presentation/providers/story_provider.dart';
import '../../features/social_rooms/data/datasources/room_category_remote_data_source.dart';
import '../../features/social_rooms/data/datasources/room_category_remote_data_source_impl.dart';
import '../../features/social_rooms/data/datasources/room_join_remote_data_source.dart';
import '../../features/social_rooms/data/datasources/room_join_remote_data_source_impl.dart';
import '../../features/social_rooms/data/datasources/room_remote_data_source.dart';
import '../../features/social_rooms/data/datasources/room_remote_data_source_impl.dart';
import '../../features/social_rooms/data/datasources/room_sub_category_remote_data_source.dart';
import '../../features/social_rooms/data/datasources/room_sub_category_remote_data_source_impl.dart';
import '../../features/social_rooms/data/repositories/room_category_repository_impl.dart';
import '../../features/social_rooms/data/repositories/room_join_repository_impl.dart';
import '../../features/social_rooms/data/repositories/room_repository_impl.dart';
import '../../features/social_rooms/data/repositories/room_sub_category_repository_impl.dart';
import '../../features/social_rooms/domain/repositories/room_category_repository.dart';
import '../../features/social_rooms/domain/repositories/room_join_repository.dart';
import '../../features/social_rooms/domain/repositories/room_repository.dart';
import '../../features/social_rooms/domain/repositories/room_sub_category_repository.dart';
import '../../features/social_rooms/domain/usecases/create_room.dart';
import '../../features/social_rooms/domain/usecases/create_room_join.dart';
import '../../features/social_rooms/domain/usecases/get_all_room_categories.dart';
import '../../features/social_rooms/domain/usecases/get_all_room_sub_categories.dart';
import '../../features/social_rooms/domain/usecases/get_all_rooms.dart';
import '../../features/social_rooms/domain/usecases/get_rooms_by_auth.dart';
import '../../features/social_rooms/domain/usecases/get_rooms_by_category_id.dart';
import '../../features/social_rooms/presentation/providers/room_category_provider.dart';
import '../../features/social_rooms/presentation/providers/room_provider.dart';
import '../../features/support/data/datasources/about_app_remote_data_source.dart';
import '../../features/support/data/datasources/about_app_remote_data_source_impl.dart';
import '../../features/support/data/datasources/contact_us_remote_data_source.dart';
import '../../features/support/data/datasources/contact_us_remote_data_source_impl.dart';
import '../../features/support/data/datasources/faq_remote_data_source.dart';
import '../../features/support/data/datasources/faq_remote_data_source_impl.dart';
import '../../features/support/data/datasources/help_feedback_remote_data_source.dart';
import '../../features/support/data/datasources/help_feedback_remote_data_source_impl.dart';
import '../../features/support/data/datasources/report_issue_remote_data_source.dart';
import '../../features/support/data/datasources/report_issue_remote_data_source_impl.dart';
import '../../features/support/data/repositories/about_app_repository_impl.dart';
import '../../features/support/data/repositories/contact_us_repository_impl.dart';
import '../../features/support/data/repositories/faq_repository_impl.dart';
import '../../features/support/data/repositories/help_feedback_repository_impl.dart';
import '../../features/support/data/repositories/report_issue_repository_impl.dart';
import '../../features/support/domain/repositories/about_app_repository.dart';
import '../../features/support/domain/repositories/contact_us_repository.dart';
import '../../features/support/domain/repositories/faq_repository.dart';
import '../../features/support/domain/repositories/help_feedback_repository.dart';
import '../../features/support/domain/repositories/report_issue_repository.dart';
import '../../features/support/domain/usecases/get_about_apps.dart';
import '../../features/support/domain/usecases/get_contact_us.dart';
import '../../features/support/domain/usecases/get_faqs.dart';
import '../../features/support/domain/usecases/report_issue.dart';
import '../../features/support/domain/usecases/submit_feedback.dart';
import '../../features/support/presentation/providers/feedback_provider.dart';
import '../../features/support/presentation/providers/support_provider.dart';
import '../../features/user_addresses/data/datasources/user_address_remote_data_source.dart';
import '../../features/user_addresses/data/datasources/user_address_remote_data_source_impl.dart';
import '../../features/user_addresses/data/repositories/user_address_repository_impl.dart';
import '../../features/user_addresses/domain/repositories/user_address_repository.dart';
import '../../features/user_addresses/domain/usecases/create_user_address.dart';
import '../../features/user_addresses/domain/usecases/delete_user_address.dart';
import '../../features/user_addresses/domain/usecases/get_user_addresses_by_auth.dart';
import '../../features/user_addresses/domain/usecases/update_user_address.dart';
import '../../features/user_addresses/presentation/providers/user_addresses_provider.dart';
import '../../features/user_profile/data/datasources/user_block_remote_data_source.dart';
import '../../features/user_profile/data/datasources/user_block_remote_data_source_impl.dart';
import '../../features/user_profile/data/datasources/user_password_remote_data_source.dart';
import '../../features/user_profile/data/datasources/user_password_remote_data_source_impl.dart';
import '../../features/user_profile/data/datasources/user_profile_remote_data_source.dart';
import '../../features/user_profile/data/datasources/user_profile_remote_data_source_impl.dart';
import '../../features/user_profile/data/repositories/user_profile_repository_impl.dart';
import '../../features/user_profile/domain/repositories/user_profile_repository.dart';
import '../../features/user_profile/domain/usecases/get_all_users_other_than_friends.dart';
import '../../features/user_profile/domain/usecases/get_user_profile_by_auth.dart';
import '../../features/user_profile/domain/usecases/get_user_profile_by_id.dart';
import '../../features/user_profile/domain/usecases/get_user_qr_code_image.dart';
import '../../features/user_profile/domain/usecases/update_user_profile.dart';
import '../../features/user_profile/presentation/providers/change_password_provider.dart';
import '../../features/user_profile/presentation/providers/profile_provider.dart';
import '../../features/user_profile/presentation/providers/user_block_provider.dart';
import '../network/api_client.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../network/socket_service.dart';

/// Dependency injection container
final GetIt sl = GetIt.instance;

/// Initialize dependency injection
Future<void> init() async {
  // External - Core services
  sl.registerLazySingleton(() => ApiClient.instance);
  sl.registerLazySingleton(() => DioClient(ApiClient.instance));
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(Connectivity()));
  sl.registerLazySingleton(() => SocketService.instance);
  sl.registerLazySingleton<LiveSocketService>(() => LiveSocketServiceImpl());

  // File Upload feature - Data sources
  sl.registerLazySingleton<FileUploadRemoteDataSource>(
    () => FileUploadRemoteDataSourceImpl(sl<DioClient>()),
  );

  // File Upload feature - Repositories
  sl.registerLazySingleton<FileUploadRepository>(
    () => FileUploadRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // File Upload feature - Use cases
  sl.registerLazySingleton(() => UploadFile(sl()));

  // Auth feature - Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Auth feature - Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Auth feature - Use cases
  sl.registerLazySingleton(() => CheckUserLogin(sl()));
  sl.registerLazySingleton(() => CheckUserEmailLogin(sl()));
  sl.registerLazySingleton(() => LoginWithEmail(sl()));
  sl.registerLazySingleton(() => SendOTP(sl()));
  sl.registerLazySingleton(() => ResendOTP(sl()));
  sl.registerLazySingleton(() => VerifyOTP(sl()));
  sl.registerLazySingleton(() => CreateUser(sl()));
  sl.registerLazySingleton(() => UpdateLocation(sl()));
  sl.registerLazySingleton(() => ForgotPasswordMobileVerify(sl()));
  sl.registerLazySingleton(() => ForgotPasswordOtpVerify(sl()));
  sl.registerLazySingleton(() => ForgotPasswordChangePassword(sl()));

  // Privacy Policy feature - Data sources
  sl.registerLazySingleton<PrivacyPolicyRemoteDataSource>(
    () => PrivacyPolicyRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Privacy Policy feature - Repositories
  sl.registerLazySingleton<PrivacyPolicyRepository>(
    () =>
        PrivacyPolicyRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Privacy Policy feature - Use cases
  sl.registerLazySingleton(() => GetPrivacyPolicies(sl()));

  // Support feature - FAQ data sources
  sl.registerLazySingleton<FaqRemoteDataSource>(
    () => FaqRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Support feature - FAQ repositories
  sl.registerLazySingleton<FaqRepository>(
    () => FaqRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Support feature - FAQ use cases
  sl.registerLazySingleton(() => GetFaqs(sl()));

  // Support feature - Contact Us data sources
  sl.registerLazySingleton<ContactUsRemoteDataSource>(
    () => ContactUsRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Support feature - Contact Us repositories
  sl.registerLazySingleton<ContactUsRepository>(
    () => ContactUsRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Support feature - Contact Us use cases
  sl.registerLazySingleton(() => GetContactUs(sl()));

  // Support feature - About App data sources
  sl.registerLazySingleton<AboutAppRemoteDataSource>(
    () => AboutAppRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Support feature - About App repositories
  sl.registerLazySingleton<AboutAppRepository>(
    () => AboutAppRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Support feature - About App use cases
  sl.registerLazySingleton(() => GetAboutApps(sl()));

  // Support feature - Report Issue data sources
  sl.registerLazySingleton<ReportIssueRemoteDataSource>(
    () => ReportIssueRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Support feature - Report Issue repositories
  sl.registerLazySingleton<ReportIssueRepository>(
    () => ReportIssueRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Support feature - Report Issue use cases
  sl.registerLazySingleton(() => ReportIssue(sl()));

  // Support feature - Report Notification Service
  sl.registerLazySingleton(() => ReportNotificationService(sl<DioClient>()));

  // Business Tag feature - Data sources
  sl.registerLazySingleton<BusinessTagRemoteDataSource>(
    () => BusinessTagRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Business Tag feature - Repositories
  sl.registerLazySingleton<BusinessTagRepository>(
    () => BusinessTagRepositoryImpl(remoteDataSource: sl()),
  );

  // Business Tag feature - Use cases
  sl.registerLazySingleton(() => GetAllBusinessTags(sl()));

  // Social Reels feature - Data sources
  sl.registerLazySingleton<SocialReelRemoteDataSource>(
    () => SocialReelRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Social Reels feature - Repositories
  sl.registerLazySingleton<SocialReelRepository>(
    () => SocialReelRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Social Reels feature - Use cases
  sl.registerLazySingleton(() => CreateReel(sl()));
  sl.registerLazySingleton(() => CreateStory(sl()));
  sl.registerLazySingleton(() => GetAllReels(sl()));
  sl.registerLazySingleton(() => GetReelsByAuth(sl()));
  sl.registerLazySingleton(() => GetReelById(sl()));
  sl.registerLazySingleton(() => RecordReelView(sl()));
  sl.registerLazySingleton(() => UpdateReel(sl()));
  sl.registerLazySingleton(() => DeleteReel(sl()));
  sl.registerLazySingleton(() => UpdatePinStatus(sl()));
  sl.registerLazySingleton(() => GetArCategories(sl()));
  sl.registerLazySingleton(() => GetArObjectsByCategory(sl()));
  sl.registerLazySingleton(() => GetAllArObjects(sl()));

  // Social Reels feature - Providers
  sl.registerFactory(
    () => SocialReelProvider(
      sl<GetAllReels>(),
      sl<GetReelsByAuth>(),
      sl<SocialReelRepository>(),
      sl<CreateReel>(),
      sl<GetReelById>(),
      sl<RecordReelView>(),
      sl<UpdatePinStatus>(), // 👈 ADD THIS
    ),
  );

  // Story feature - Providers
  sl.registerFactory(() => StoryProvider(sl<SocialReelRepository>()));

  // Social Reel Comments feature - Data sources
  sl.registerLazySingleton<SocialReelCommentRemoteDataSource>(
    () => SocialReelCommentRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Social Reel Comments feature - Repositories
  sl.registerLazySingleton<SocialReelCommentRepository>(
    () => SocialReelCommentRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Social Reel Comments feature - Use cases
  sl.registerLazySingleton(() => GetAllReelComments(sl()));
  sl.registerLazySingleton(() => CreateReelComment(sl()));
  sl.registerLazySingleton(() => LikeReelComment(sl()));
  sl.registerLazySingleton(() => DislikeReelComment(sl()));

  // Social Reel Comments feature - Providers
  sl.registerFactory(
    () => SocialReelCommentProvider(
      sl<GetAllReelComments>(),
      sl<CreateReelComment>(),
      sl<LikeReelComment>(),
      sl<DislikeReelComment>(),
      sl<SocialReelCommentRepository>(),
    ),
  );

  // Social Rooms feature - Data sources
  sl.registerLazySingleton<RoomCategoryRemoteDataSource>(
    () => RoomCategoryRemoteDataSourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<RoomSubCategoryRemoteDataSource>(
    () => RoomSubCategoryRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Social Rooms feature - Repositories
  sl.registerLazySingleton<RoomCategoryRepository>(
    () => RoomCategoryRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<RoomSubCategoryRepository>(
    () => RoomSubCategoryRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Social Rooms feature - Use cases
  sl.registerLazySingleton(() => GetAllRoomCategories(sl()));
  sl.registerLazySingleton(() => GetAllRoomSubCategories(sl()));

  // Social Rooms feature - Providers
  sl.registerFactory(
    () => RoomCategoryProvider(
      sl<GetAllRoomCategories>(),
      sl<GetAllRoomSubCategories>(),
    ),
  );

  // Social Rooms feature - Room Data sources
  sl.registerLazySingleton<RoomRemoteDataSource>(
    () => RoomRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Social Rooms feature - Room Repositories
  sl.registerLazySingleton<RoomRepository>(
    () => RoomRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Social Rooms feature - Room Use cases
  sl.registerLazySingleton(() => GetRoomsByCategoryId(sl()));
  sl.registerLazySingleton(() => GetRoomsByAuth(sl()));
  sl.registerLazySingleton(() => GetAllRooms(sl()));
  sl.registerLazySingleton(() => CreateRoom(sl()));

  // Social Rooms feature - Room Providers
  sl.registerFactory(
    () => RoomProvider(
      sl<GetRoomsByCategoryId>(),
      sl<GetAllRooms>(),
      sl<CreateRoom>(),
    ),
  );

  // Social Rooms feature - Room Join Data sources
  sl.registerLazySingleton<RoomJoinRemoteDataSource>(
    () => RoomJoinRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Social Rooms feature - Room Join Repositories
  sl.registerLazySingleton<RoomJoinRepository>(
    () => RoomJoinRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Social Rooms feature - Room Join Use cases
  sl.registerLazySingleton(() => CreateRoomJoin(sl()));

  // User Profile feature - Data sources
  sl.registerLazySingleton<UserProfileRemoteDataSource>(
    () => UserProfileRemoteDataSourceImpl(sl<DioClient>()),
  );

  sl.registerLazySingleton<DeleteUser>(
    () => DeleteUser(sl<UserProfileRemoteDataSource>()),
  );

  // User Profile feature - Repositories
  sl.registerLazySingleton<UserProfileRepository>(
    () => UserProfileRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // User Profile feature - Use cases
  sl.registerLazySingleton(() => GetUserProfileByAuth(sl()));
  sl.registerLazySingleton(() => GetUserProfileById(sl()));
  sl.registerLazySingleton(() => UpdateUserProfile(sl()));
  sl.registerLazySingleton(() => GetUserQrCodeImage(sl()));
  sl.registerLazySingleton(() => GetAllUsersOtherThanFriends(sl()));

  // User Profile feature - Providers
  sl.registerLazySingleton(
    () => ProfileProvider(
      sl<GetUserProfileByAuth>(),
      sl<UpdateUserProfile>(),
      sl<GetUserQrCodeImage>(),
      sl<DeleteUser>(),
      sl<GetAllSocialProfilePages>(),
    ),
  );

  // Influencer feature - Data sources
  sl.registerLazySingleton<InfluencerRemoteDataSource>(
    () => InfluencerRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Influencer feature - Repositories
  sl.registerLazySingleton<InfluencerRepository>(
    () => InfluencerRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Influencer feature - Use cases
  sl.registerLazySingleton(() => CreateInfluencer(sl()));

  // Reel Draft feature - Data sources
  sl.registerLazySingleton<ReelDraftRemoteDataSource>(
    () => ReelDraftRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Reel Draft feature - Repositories
  sl.registerLazySingleton<ReelDraftRepository>(
    () => ReelDraftRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Reel Draft feature - Use cases
  sl.registerLazySingleton(() => CreateReelDraft(sl()));
  sl.registerLazySingleton(() => GetReelDraftsByAuth(sl()));
  sl.registerLazySingleton(() => DeleteReelDraft(sl()));
  sl.registerLazySingleton(() => UpdateReelDraft(sl()));

  // Social Profile feature - Data sources
  sl.registerLazySingleton<SocialProfileRemoteDataSource>(
    () => SocialProfileRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Social Profile feature - Repositories
  sl.registerLazySingleton<SocialProfileRepository>(
    () =>
        SocialProfileRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Social Profile feature - Use cases
  sl.registerLazySingleton(() => CreateSocialProfile(sl()));
  sl.registerLazySingleton(() => GetAllSocialProfilePages(sl()));

  // Social Profile feature - Providers
  sl.registerLazySingleton(() => ChangeDobIdFlowProvider());

  // Chat feature - Socket Service (already registered above as singleton)

  // Chat feature - Data sources
  sl.registerLazySingleton<SocketDataSource>(
    () => SocketDataSourceImpl(sl<SocketService>()),
  );
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Chat feature - Repositories
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      socketDataSource: sl(),
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Chat feature - Use cases
  sl.registerLazySingleton(() => ConnectChat(sl()));
  sl.registerLazySingleton(() => CreateChatConversation(sl()));
  sl.registerLazySingleton(() => GetConversations(sl()));
  sl.registerLazySingleton(() => SendMessage(sl()));
  sl.registerLazySingleton(() => GetChatHistory(sl()));
  sl.registerLazySingleton(() => ManageChatConversation(sl()));
  sl.registerLazySingleton(() => SearchChatUsers(sl()));
  sl.registerLazySingleton(() => SearchChatMessages(sl()));
  sl.registerLazySingleton(() => SendTypingIndicator(sl()));

  // Chat feature - Providers
  sl.registerLazySingleton(
    () => ChatProvider(
      repository: sl(),
      connectChat: sl(),
      createChatConversation: sl(),
      getConversations: sl(),
      sendMessage: sl(),
      getChatHistory: sl(),
      manageChatConversation: sl(),
      searchChatUsers: sl(),
      searchChatMessages: sl(),
      sendTypingIndicator: sl(),
    ),
  );

  // Stripe Payment feature - Use cases
  // sl.registerLazySingleton(() => CreateStripePaymentIntent(sl()));
  // sl.registerLazySingleton(() => ConfirmStripePaymentIntent(sl()));

  // ================= Stripe Payment =================

  // Data Source
  sl.registerLazySingleton<StripePaymentRemoteDataSource>(
    () => StripePaymentRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Repository
  sl.registerLazySingleton<StripePaymentRepository>(
    () => StripePaymentRepositoryImpl(sl<StripePaymentRemoteDataSource>()),
  );

  // Use Cases
  sl.registerLazySingleton<CreateStripePaymentIntent>(
    () => CreateStripePaymentIntent(sl<StripePaymentRepository>()),
  );

  sl.registerLazySingleton<ConfirmStripePaymentIntent>(
    () => ConfirmStripePaymentIntent(sl<StripePaymentRepository>()),
  );
  // Payment Methods feature - Data sources
  sl.registerLazySingleton<PaymentMethodRemoteDataSource>(
    () => PaymentMethodRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Payment Methods feature - Repositories
  sl.registerLazySingleton<PaymentMethodRepository>(
    () => PaymentMethodRepositoryImpl(sl(), sl()),
  );

  // Payment Methods feature - Use cases
  sl.registerLazySingleton(() => GetPaymentMethodsByAuth(sl()));

  // Payment Methods feature - Providers
  sl.registerFactory(
    () => PaymentMethodsProvider(sl<GetPaymentMethodsByAuth>()),
  );

  // Profile Settings feature - Data sources
  sl.registerLazySingleton<ProfileSettingRemoteDataSource>(
    () => ProfileSettingRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Profile Settings feature - Repositories
  sl.registerLazySingleton<ProfileSettingRepository>(
    () => ProfileSettingRepositoryImpl(sl(), sl()),
  );

  // Profile Settings feature - Use cases
  sl.registerLazySingleton(() => GetProfileSettingByAuth(sl()));
  sl.registerLazySingleton(() => CreateProfileSetting(sl()));
  sl.registerLazySingleton(() => UpdateProfileSetting(sl()));

  // Profile Settings feature - Providers
  sl.registerFactory(
    () => ProfileSettingsProvider(
      sl<GetProfileSettingByAuth>(),
      sl<CreateProfileSetting>(),
      sl<UpdateProfileSetting>(),
    ),
  );
  sl.registerLazySingleton(() => LocaleProvider());

  // User Addresses feature - Data sources
  sl.registerLazySingleton<UserAddressRemoteDataSource>(
    () => UserAddressRemoteDataSourceImpl(sl<DioClient>()),
  );

  // User Addresses feature - Repositories
  sl.registerLazySingleton<UserAddressRepository>(
    () => UserAddressRepositoryImpl(sl(), sl()),
  );

  // User Addresses feature - Use cases
  sl.registerLazySingleton(() => GetUserAddressesByAuth(sl()));
  sl.registerLazySingleton(() => CreateUserAddress(sl()));
  sl.registerLazySingleton(() => UpdateUserAddress(sl()));
  sl.registerLazySingleton(() => DeleteUserAddress(sl()));

  // User Addresses feature - Providers
  sl.registerFactory(
    () => UserAddressesProvider(
      sl<GetUserAddressesByAuth>(),
      sl<CreateUserAddress>(),
      sl<UpdateUserAddress>(),
      sl<DeleteUserAddress>(),
    ),
  );

  // Support (Help Feedback) feature - Data sources
  sl.registerLazySingleton<HelpFeedbackRemoteDataSource>(
    () => HelpFeedbackRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Support (Help Feedback) feature - Repositories
  sl.registerLazySingleton<HelpFeedbackRepository>(
    () => HelpFeedbackRepositoryImpl(sl()),
  );

  // Support (Help Feedback) feature - Use cases
  sl.registerLazySingleton(() => SubmitFeedback(sl()));

  // Support (Help Feedback) feature - Providers
  sl.registerFactory(() => FeedbackProvider(sl<SubmitFeedback>()));

  // Notification feature - Data sources
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Notification feature - Repositories
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(sl()),
  );

  // Notification feature - Use cases
  sl.registerLazySingleton(() => GetNotifications(sl()));
  sl.registerLazySingleton(() => DeleteNotification(sl()));
  sl.registerLazySingleton(() => UpdateNotification(sl()));
  sl.registerLazySingleton(() => GetSystemNotifications(sl()));
  sl.registerLazySingleton(() => MarkSystemNotificationRead(sl()));

  // Notification feature - Providers
  sl.registerLazySingleton(
    () => NotificationProvider(
      sl<GetNotifications>(),
      sl<DeleteNotification>(),
      sl<UpdateNotification>(),
      sl<GetSystemNotifications>(),
      sl<MarkSystemNotificationRead>(),
    ),
  );

  // Friend Request feature - Data sources
  sl.registerLazySingleton<FriendRequestRemoteDataSource>(
    () => FriendRequestRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Friend Request feature - Repositories
  sl.registerLazySingleton<FriendRequestRepository>(
    () => FriendRequestRepositoryImpl(sl(), sl()),
  );

  // Friend Request feature - Use cases
  sl.registerLazySingleton(() => GetFriendRequestsByAuth(sl()));
  sl.registerLazySingleton(() => SendFriendRequest(sl()));
  sl.registerLazySingleton(() => AcceptFriendRequest(sl()));
  sl.registerLazySingleton(() => RejectFriendRequest(sl()));
  sl.registerLazySingleton(() => RemoveFriend(sl()));
  sl.registerLazySingleton(() => GetAllFriends(sl()));
  sl.registerLazySingleton(() => FollowUser(sl()));
  sl.registerLazySingleton(() => UnfollowUser(sl()));

  // Friend Request feature - Providers
  sl.registerFactory(
    () => FriendRequestProvider(
      sl<GetFriendRequestsByAuth>(),
      sl<AcceptFriendRequest>(),
      sl<RejectFriendRequest>(),
      sl<GetAllFriends>(),
      sl<FollowUser>(),
      sl<UnfollowUser>(),
    ),
  );

  // Other Users (Users who are not friends) - Providers
  sl.registerFactory(
    () => OtherUsersProvider(sl<GetAllUsersOtherThanFriends>()),
  );

  // User Block feature - Data sources
  sl.registerLazySingleton<UserBlockRemoteDataSource>(
    () => UserBlockRemoteDataSourceImpl(sl<DioClient>()),
  );

  // User Block feature - Providers
  sl.registerFactory(() => UserBlockProvider(sl<UserBlockRemoteDataSource>()));

  // User Password feature - Data sources
  sl.registerLazySingleton<UserPasswordRemoteDataSource>(
    () => UserPasswordRemoteDataSourceImpl(sl<DioClient>()),
  );

  // User Password feature - Providers
  sl.registerFactory(
    () => ChangePasswordProvider(sl<UserPasswordRemoteDataSource>()),
  );

  // Hobby feature - Data sources
  sl.registerLazySingleton<HobbyRemoteDataSource>(
    () => HobbyRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Hobby feature - Providers
  sl.registerLazySingleton(() => HobbyProvider(sl<HobbyRemoteDataSource>()));

  // Onboarding feature - Data sources
  sl.registerLazySingleton<InterestRemoteDataSource>(
    () => InterestRemoteDataSourceImpl(),
  );

  // Onboarding feature - Providers
  sl.registerFactory(
    () => InterestSelectionProvider(sl<InterestRemoteDataSource>()),
  );

  // Account Center feature - Data sources
  sl.registerLazySingleton<AccountCenterRemoteDataSource>(
    () => AccountCenterRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Account Center feature - Repositories
  sl.registerLazySingleton<AccountCenterRepository>(
    () =>
        AccountCenterRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Account Center feature - Use cases
  sl.registerLazySingleton(() => GetAccountCenter(sl()));
  sl.registerLazySingleton(() => SwitchAccount(sl()));
  sl.registerLazySingleton(() => CreateAccount(sl()));
  sl.registerLazySingleton(() => VerifySignupOtp(sl()));
  sl.registerLazySingleton(() => UpdateInterests(sl()));
  sl.registerLazySingleton(() => SkipInterests(sl()));

  // Account Center feature - Providers
  // Singleton (not a factory): state (e.g. the pending new-account result)
  // must survive across the Account Center -> Create Account -> Verify OTP
  // -> Choose Interests push chain, which go_router renders as separate
  // routes with no shared ancestor widget.
  sl.registerLazySingleton(
    () => AccountCenterProvider(
      sl<GetAccountCenter>(),
      sl<SwitchAccount>(),
      sl<CreateAccount>(),
      sl<VerifySignupOtp>(),
      sl<UpdateInterests>(),
      sl<SkipInterests>(),
    ),
  );

  // People You May Know - Providers
  sl.registerLazySingleton<PeopleYouMayKnowProvider>(
    () => PeopleYouMayKnowProvider(sl<UserProfileRemoteDataSource>()),
  );

  // Social Media Live feature - Data sources
  sl.registerLazySingleton<SocialMediaLiveRemoteDataSource>(
    () => SocialMediaLiveRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Social Media Live feature - Repositories
  sl.registerLazySingleton<SocialMediaLiveRepository>(
    () => SocialMediaLiveRepositoryImpl(sl()),
  );

  // Social Media Live feature - Use cases
  sl.registerLazySingleton(() => PublishLiveReplayUseCase(sl()));
  sl.registerLazySingleton(() => DiscardLiveRecordingUseCase(sl()));
  sl.registerLazySingleton(() => StartLiveCompositeRecordingUseCase(sl()));
  sl.registerLazySingleton(() => UpdateLiveCompositeLayoutUseCase());
  sl.registerLazySingleton(() => StopLiveCompositeRecordingUseCase(sl()));

  sl.registerFactory<SocialMediaLiveProvider>(
    () => SocialMediaLiveProvider(sl(), sl(), sl(), sl(), sl()),
  );

  // Live Comment feature
  sl.registerFactory(() => CommentManager(sl(), sl()));

  // Live Streaming service
  sl.registerLazySingleton<LiveStreamingRepository>(
    () => LiveStreamingService.instance,
  );

  /// ================= Live Goal =================

  // Remote Data Source
  sl.registerLazySingleton<LiveGiftRemoteDataSource>(
    () => LiveGiftRemoteDataSource.instance,
  );

  // Repository
  sl.registerLazySingleton<LiveGiftRepository>(
    () => LiveGiftRepositoryImpl(sl<LiveGiftRemoteDataSource>()),
  );

  // Provider
  sl.registerFactory<LiveGoalProvider>(
    () => LiveGoalProvider(sl<LiveGiftRepository>()),
  );

  sl.registerLazySingleton(() => WalletRepository(sl()));

  sl.registerFactory(() => WalletController(sl()));
  sl.registerFactory(() => WalletPinController(sl()));
  // Referral
  sl.registerLazySingleton<ReferralRepository>(() => ReferralRepository(sl()));

  sl.registerFactory<ReferralController>(
    () => ReferralController(sl<ReferralRepository>()),
  );

  sl.registerFactory<ReferralEarningHistoryController>(
    () => ReferralEarningHistoryController(sl<ReferralRepository>()),
  );

  // Search feature - API & Repository
  sl.registerLazySingleton(() => SearchApi(sl<DioClient>()));
  sl.registerLazySingleton(() => SearchRepository(sl(), sl()));

  // Search feature - Provider
  sl.registerFactory(() => SearchProvider(sl()));

  // TODO: Register other feature data sources here
  // Example:
  // sl.registerLazySingleton<FeatureRemoteDataSource>(
  //   () => FeatureRemoteDataSourceImpl(sl<DioClient>()),
  // );
  // sl.registerLazySingleton<FeatureLocalDataSource>(
  //   () => FeatureLocalDataSourceImpl(),
  // );

  // TODO: Register other feature repositories here
  // Example:
  // sl.registerLazySingleton<FeatureRepository>(
  //   () => FeatureRepositoryImpl(
  //     remoteDataSource: sl(),
  //     localDataSource: sl(),
  //     networkInfo: sl(),
  //   ),
  // );

  // TODO: Register other feature use cases here
  // Example:
  // sl.registerLazySingleton(() => GetFeatureData(sl()));

  // Privacy Policy feature - Providers
  sl.registerFactory(() => PrivacyPolicyProvider(sl<GetPrivacyPolicies>()));

  // Support feature - Providers (FAQs, about app, contact us, report issue)
  sl.registerFactory(
    () => SupportProvider(
      sl<GetFaqs>(),
      sl<GetContactUs>(),
      sl<GetAboutApps>(),
      sl<ReportIssue>(),
    ),
  );

  // TODO: Register other feature providers here
  // Example:
  // sl.registerFactory(() => FeatureProvider(sl()));
}
