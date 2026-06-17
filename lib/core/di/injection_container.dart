import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/delete_user.dart';
import 'package:mr_amani_customer_app/update_pin_status.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source_impl.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/check_user_login.dart';
import '../../features/auth/domain/usecases/login_with_email.dart';
import '../../features/auth/domain/usecases/create_user.dart';
import '../../features/auth/domain/usecases/forgot_password_change_password.dart';
import '../../features/auth/domain/usecases/forgot_password_mobile_verify.dart';
import '../../features/auth/domain/usecases/forgot_password_otp_verify.dart';
import '../../features/auth/domain/usecases/resend_otp.dart';
import '../../features/auth/domain/usecases/send_otp.dart';
import '../../features/auth/domain/usecases/update_location.dart';
import '../../features/auth/domain/usecases/verify_otp.dart';
import '../../features/chat/data/datasources/socket_data_source.dart';
import '../../features/chat/data/datasources/socket_data_source_impl.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/check_user_online.dart';
import '../../features/chat/domain/usecases/get_chat_history.dart';
import '../../features/chat/domain/usecases/get_online_users.dart';
import '../../features/chat/domain/usecases/send_message.dart';
import '../../features/chat/domain/usecases/send_typing_indicator.dart';
import '../../features/chat/presentation/providers/chat_provider.dart';
import '../../features/favorites/data/datasources/favorite_remote_data_source.dart';
import '../../features/favorites/data/datasources/favorite_remote_data_source_impl.dart';
import '../../features/favorites/data/repositories/favorite_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorite_repository.dart';
import '../../features/favorites/domain/usecases/create_favorite.dart';
import '../../features/favorites/domain/usecases/delete_favorite.dart';
import '../../features/favorites/domain/usecases/get_favorites_by_auth.dart';
import '../../features/favorites/presentation/providers/favorites_provider.dart';
import '../../features/file_upload/data/datasources/file_upload_remote_data_source.dart';
import '../../features/file_upload/data/datasources/file_upload_remote_data_source_impl.dart';
import '../../features/file_upload/data/repositories/file_upload_repository_impl.dart';
import '../../features/file_upload/domain/repositories/file_upload_repository.dart';
import '../../features/file_upload/domain/usecases/upload_file.dart';
import '../../features/food/data/datasources/cart_remote_data_source.dart';
import '../../features/food/data/datasources/cart_remote_data_source_impl.dart';
import '../../features/food/data/datasources/order_remote_data_source.dart';
import '../../features/food/data/datasources/order_remote_data_source_impl.dart';
import '../../features/food/data/datasources/stripe_payment_remote_data_source.dart';
import '../../features/food/data/datasources/catering_event_remote_data_source.dart';
import '../../features/food/data/datasources/catering_event_remote_data_source_impl.dart';
import '../../features/food/data/datasources/catering_type_remote_data_source.dart';
import '../../features/food/data/datasources/catering_type_remote_data_source_impl.dart';
import '../../features/food/data/datasources/restaurant_item_category_remote_data_source.dart';
import '../../features/food/data/datasources/restaurant_item_category_remote_data_source_impl.dart';
import '../../features/food/data/datasources/restaurant_item_remote_data_source.dart';
import '../../features/food/data/datasources/restaurant_item_remote_data_source_impl.dart';
import '../../features/food/data/datasources/grocery_category_remote_data_source.dart';
import '../../features/food/data/datasources/grocery_category_remote_data_source_impl.dart';
import '../../features/food/data/datasources/grocery_item_remote_data_source.dart';
import '../../features/food/data/datasources/grocery_item_remote_data_source_impl.dart';
import '../../features/food/data/repositories/cart_repository_impl.dart';
import '../../features/food/data/repositories/catering_event_repository_impl.dart';
import '../../features/food/data/repositories/catering_type_repository_impl.dart';
import '../../features/food/data/repositories/order_repository_impl.dart';
import '../../features/food/data/repositories/restaurant_item_category_repository_impl.dart';
import '../../features/food/data/datasources/stripe_payment_remote_data_source_impl.dart';
import '../../features/food/data/repositories/stripe_payment_repository_impl.dart';
import '../../features/food/data/repositories/restaurant_item_repository_impl.dart';
import '../../features/food/data/repositories/grocery_category_repository_impl.dart';
import '../../features/food/data/repositories/grocery_item_repository_impl.dart';
import '../../features/food/domain/repositories/cart_repository.dart';
import '../../features/food/domain/repositories/catering_event_repository.dart';
import '../../features/food/domain/repositories/catering_type_repository.dart';
import '../../features/food/domain/repositories/order_repository.dart';
import '../../features/food/domain/repositories/restaurant_item_category_repository.dart';
import '../../features/food/domain/repositories/stripe_payment_repository.dart';
import '../../features/food/domain/repositories/restaurant_item_repository.dart';
import '../../features/food/domain/repositories/grocery_category_repository.dart';
import '../../features/food/domain/repositories/grocery_item_repository.dart';
import '../../features/food/domain/usecases/add_to_cart.dart';
import '../../features/food/domain/usecases/create_order.dart';
import '../../features/food/domain/usecases/delete_cart.dart';
import '../../features/food/domain/usecases/filter_restaurant_items.dart';
import '../../features/food/domain/usecases/get_cart_items.dart';
import '../../features/food/domain/usecases/get_completed_orders.dart';
import '../../features/food/domain/usecases/get_orders.dart';
import '../../features/food/domain/usecases/create_catering_event.dart';
import '../../features/food/domain/usecases/get_catering_types.dart';
import '../../features/food/domain/usecases/get_restaurant_item_categories.dart';
import '../../features/food/domain/usecases/get_restaurant_item_category_by_id.dart';
import '../../features/food/domain/usecases/get_restaurant_items_by_category.dart';
import '../../features/food/domain/usecases/process_payment.dart';
import '../../features/food/domain/usecases/search_restaurant_items.dart';
import '../../features/food/domain/usecases/update_cart.dart';
import '../../features/food/domain/usecases/create_stripe_payment_intent.dart';
import '../../features/food/domain/usecases/confirm_stripe_payment_intent.dart';
import '../../features/food/domain/usecases/get_grocery_categories.dart';
import '../../features/food/domain/usecases/get_grocery_items_by_category.dart';
import '../../features/food/presentation/providers/cart_provider.dart';
import '../../features/food/presentation/providers/catering_event_provider.dart';
import '../../features/food/presentation/providers/catering_type_provider.dart';
import '../../features/food/presentation/providers/order_provider.dart';
import '../../features/food/presentation/providers/track_order_provider.dart';
import '../../features/food/presentation/providers/restaurant_item_category_provider.dart';
import '../../features/food/presentation/providers/restaurant_item_provider.dart';
import '../../features/food/presentation/providers/grocery_category_provider.dart';
import '../../features/food/presentation/providers/grocery_item_provider.dart';
import '../../features/influencer/data/datasources/influencer_remote_data_source.dart';
import '../../features/influencer/data/datasources/influencer_remote_data_source_impl.dart';
import '../../features/influencer/data/repositories/influencer_repository_impl.dart';
import '../../features/influencer/domain/repositories/influencer_repository.dart';
import '../../features/influencer/domain/usecases/create_influencer.dart';
import '../../features/reel_draft/data/datasources/reel_draft_remote_data_source.dart';
import '../../features/reel_draft/data/datasources/reel_draft_remote_data_source_impl.dart';
import '../../features/reel_draft/data/repositories/reel_draft_repository_impl.dart';
import '../../features/reel_draft/domain/repositories/reel_draft_repository.dart';
import '../../features/reel_draft/domain/usecases/create_reel_draft.dart';
import '../../features/reel_draft/domain/usecases/get_reel_drafts_by_auth.dart';
import '../../features/reel_draft/domain/usecases/delete_reel_draft.dart';
import '../../features/reel_draft/domain/usecases/update_reel_draft.dart';
import '../../features/notifications/data/datasources/notification_remote_data_source.dart';
import '../../features/notifications/data/datasources/notification_remote_data_source_impl.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/domain/usecases/delete_notification.dart';
import '../../features/notifications/domain/usecases/get_notifications.dart';
import '../../features/notifications/domain/usecases/update_notification.dart';
import '../../features/notifications/presentation/providers/notification_provider.dart';
import '../../features/friend_requests/data/datasources/friend_request_remote_data_source.dart';
import '../../features/friend_requests/data/datasources/friend_request_remote_data_source_impl.dart';
import '../../features/friend_requests/data/repositories/friend_request_repository_impl.dart';
import '../../features/friend_requests/domain/repositories/friend_request_repository.dart';
import '../../features/friend_requests/domain/usecases/get_friend_requests_by_auth.dart';
import '../../features/friend_requests/domain/usecases/send_friend_request.dart';
import '../../features/friend_requests/domain/usecases/accept_friend_request.dart';
import '../../features/friend_requests/domain/usecases/reject_friend_request.dart';
import '../../features/friend_requests/domain/usecases/remove_friend.dart';
import '../../features/friend_requests/domain/usecases/get_all_friends.dart';
import '../../features/friend_requests/presentation/providers/friend_request_provider.dart';
import '../../features/payment_methods/data/datasources/payment_method_remote_data_source.dart';
import '../../features/payment_methods/data/datasources/payment_method_remote_data_source_impl.dart';
import '../../features/payment_methods/data/repositories/payment_method_repository_impl.dart';
import '../../features/payment_methods/domain/repositories/payment_method_repository.dart';
import '../../features/payment_methods/domain/usecases/get_payment_methods_by_auth.dart';
import '../../features/payment_methods/presentation/providers/payment_methods_provider.dart';
import '../../features/privacy_policy/data/datasources/about_app_remote_data_source.dart';
import '../../features/privacy_policy/data/datasources/about_app_remote_data_source_impl.dart';
import '../../features/privacy_policy/data/datasources/contact_us_remote_data_source.dart';
import '../../features/privacy_policy/data/datasources/contact_us_remote_data_source_impl.dart';
import '../../features/privacy_policy/data/datasources/faq_remote_data_source.dart';
import '../../features/privacy_policy/data/datasources/faq_remote_data_source_impl.dart';
import '../../features/privacy_policy/data/datasources/privacy_policy_remote_data_source.dart';
import '../../features/privacy_policy/data/datasources/privacy_policy_remote_data_source_impl.dart';
import '../../features/privacy_policy/data/datasources/report_issue_remote_data_source.dart';
import '../../features/privacy_policy/data/datasources/report_issue_remote_data_source_impl.dart';
import '../../features/privacy_policy/data/repositories/about_app_repository_impl.dart';
import '../../features/privacy_policy/data/repositories/contact_us_repository_impl.dart';
import '../../features/privacy_policy/data/repositories/faq_repository_impl.dart';
import '../../features/privacy_policy/data/repositories/privacy_policy_repository_impl.dart';
import '../../features/privacy_policy/data/repositories/report_issue_repository_impl.dart';
import '../../features/privacy_policy/domain/repositories/about_app_repository.dart';
import '../../features/privacy_policy/domain/repositories/contact_us_repository.dart';
import '../../features/privacy_policy/domain/repositories/faq_repository.dart';
import '../../features/privacy_policy/domain/repositories/privacy_policy_repository.dart';
import '../../features/privacy_policy/domain/repositories/report_issue_repository.dart';
import '../../features/privacy_policy/domain/usecases/get_about_apps.dart';
import '../../features/privacy_policy/domain/usecases/get_contact_us.dart';
import '../../features/privacy_policy/domain/usecases/get_faqs.dart';
import '../../features/privacy_policy/domain/usecases/get_privacy_policies.dart';
import '../../features/privacy_policy/domain/usecases/report_issue.dart';
import '../../features/privacy_policy/presentation/providers/help_provider.dart';
import '../../features/profile_settings/data/datasources/profile_setting_remote_data_source.dart';
import '../../features/profile_settings/data/datasources/profile_setting_remote_data_source_impl.dart';
import '../../features/profile_settings/data/repositories/profile_setting_repository_impl.dart';
import '../../features/profile_settings/domain/repositories/profile_setting_repository.dart';
import '../../features/profile_settings/domain/usecases/create_profile_setting.dart';
import '../../features/profile_settings/domain/usecases/get_profile_setting_by_auth.dart';
import '../../features/profile_settings/domain/usecases/update_profile_setting.dart';
import '../../features/profile_settings/presentation/providers/profile_settings_provider.dart';
import '../../features/social_profile/data/datasources/social_profile_remote_data_source.dart';
import '../../features/social_profile/data/datasources/social_profile_remote_data_source_impl.dart';
import '../../features/social_profile/data/repositories/social_profile_repository_impl.dart';
import '../../features/social_profile/domain/repositories/social_profile_repository.dart';
import '../../features/social_profile/domain/usecases/create_social_profile.dart';
import '../../features/social_profile/domain/usecases/get_all_social_profile_pages.dart';
import '../../features/social_reel_comments/data/datasources/social_reel_comment_remote_data_source.dart';
import '../../features/social_reel_comments/data/datasources/social_reel_comment_remote_data_source_impl.dart';
import '../../features/social_reel_comments/data/repositories/social_reel_comment_repository_impl.dart';
import '../../features/social_reel_comments/domain/repositories/social_reel_comment_repository.dart';
import '../../features/social_reel_comments/domain/usecases/create_reel_comment.dart';
import '../../features/social_reel_comments/domain/usecases/get_all_reel_comments.dart';
import '../../features/social_reel_comments/domain/usecases/like_reel_comment.dart';
import '../../features/social_reel_comments/domain/usecases/dislike_reel_comment.dart';
import '../../features/social_reel_comments/presentation/providers/social_reel_comment_provider.dart';
import '../../features/business_tag/data/datasources/business_tag_remote_data_source.dart';
import '../../features/business_tag/data/datasources/business_tag_remote_data_source_impl.dart';
import '../../features/business_tag/data/repositories/business_tag_repository_impl.dart';
import '../../features/business_tag/domain/repositories/business_tag_repository.dart';
import '../../features/business_tag/domain/usecases/get_all_business_tags.dart';
import '../../features/referral/data/datasources/referral_remote_data_source.dart';
import '../../features/referral/data/datasources/referral_remote_data_source_impl.dart';
import '../../features/referral/data/repositories/referral_repository_impl.dart';
import '../../features/referral/domain/repositories/referral_repository.dart';
import '../../features/referral/domain/usecases/apply_referral_code.dart';
import '../../features/referral/domain/usecases/get_referral_code.dart';
import '../../features/referral/domain/usecases/get_referral_screen.dart';
import '../../features/referral/domain/usecases/send_referral_invite.dart';
import '../../features/referral/presentation/providers/referral_provider.dart';
import '../../features/social_reels/data/datasources/social_reel_remote_data_source.dart';
import '../../features/social_reels/data/datasources/social_reel_remote_data_source_impl.dart';
import '../../features/social_reels/data/repositories/social_reel_repository_impl.dart';
import '../../features/social_reels/domain/repositories/social_reel_repository.dart';
import '../../features/social_reels/domain/usecases/create_reel.dart';
import '../../features/social_reels/domain/usecases/create_story.dart';
import '../../features/social_reels/domain/usecases/delete_reel.dart';
import '../../features/social_reels/domain/usecases/get_all_reels.dart';
import '../../features/social_reels/domain/usecases/get_ar_categories.dart';
import '../../features/social_reels/domain/usecases/get_ar_objects_by_category.dart';
import '../../features/social_reels/domain/usecases/get_all_ar_objects.dart';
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
import '../../features/support/data/datasources/help_feedback_remote_data_source.dart';
import '../../features/support/data/datasources/help_feedback_remote_data_source_impl.dart';
import '../../features/support/data/repositories/help_feedback_repository_impl.dart';
import '../../features/support/domain/repositories/help_feedback_repository.dart';
import '../../features/support/domain/usecases/submit_feedback.dart';
import '../../features/support/presentation/providers/feedback_provider.dart';
import '../../features/services/data/datasources/services_remote_data_source.dart';
import '../../features/services/data/datasources/services_remote_data_source_impl.dart';
import '../../features/services/data/repositories/services_repository_impl.dart';
import '../../features/services/domain/repositories/services_repository.dart';
import '../../features/services/domain/usecases/get_services.dart';
import '../../features/services/presentation/providers/services_provider.dart';
import '../../features/social_media_live/data/datasources/social_media_live_remote_data_source.dart';
import '../../features/social_media_live/data/datasources/social_media_live_remote_data_source_impl.dart';
import '../../features/social_media_live/presentation/providers/social_media_live_provider.dart';
import '../../features/user_addresses/data/datasources/user_address_remote_data_source.dart';
import '../../features/user_addresses/data/datasources/user_address_remote_data_source_impl.dart';
import '../../features/user_addresses/data/repositories/user_address_repository_impl.dart';
import '../../features/user_addresses/domain/repositories/user_address_repository.dart';
import '../../features/user_addresses/domain/usecases/create_user_address.dart';
import '../../features/user_addresses/domain/usecases/delete_user_address.dart';
import '../../features/user_addresses/domain/usecases/get_user_addresses_by_auth.dart';
import '../../features/user_addresses/domain/usecases/update_user_address.dart';
import '../../features/user_addresses/presentation/providers/user_addresses_provider.dart';
import '../../core/presentation/pages/social/other/providers/other_users_provider.dart';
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
import '../../features/user_profile/presentation/providers/user_block_provider.dart';
import '../../features/hobby/data/datasources/hobby_remote_data_source.dart';
import '../../features/hobby/data/datasources/hobby_remote_data_source_impl.dart';
import '../../features/hobby/presentation/providers/hobby_provider.dart';
import '../presentation/pages/social/other/providers/people_you_may_know_provider.dart';
import '../../features/shopping/data/datasources/item_category_remote_data_source.dart';
import '../../features/shopping/data/datasources/item_category_remote_data_source_impl.dart';
import '../../features/shopping/data/datasources/shopping_remote_data_source.dart';
import '../../features/shopping/data/datasources/shopping_remote_data_source_impl.dart';
import '../../features/shopping/data/repositories/item_category_repository_impl.dart';
import '../../features/shopping/data/repositories/shopping_repository_impl.dart';
import '../../features/shopping/domain/repositories/item_category_repository.dart';
import '../../features/shopping/domain/repositories/shopping_repository.dart';
import '../../features/shopping/domain/usecases/get_all_item_categories.dart';
import '../../features/shopping/domain/usecases/get_items_by_category_id.dart';
import '../../features/shopping/domain/usecases/get_shopping_items.dart';
import '../../features/shopping/domain/usecases/get_today_deals_items.dart';
import '../../features/shopping/domain/usecases/get_hot_deals_items.dart';
import '../../features/shopping/presentation/providers/item_category_provider.dart';
import '../../features/shopping/presentation/providers/shopping_provider.dart';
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

  // Favorites feature - Data sources
  sl.registerLazySingleton<FavoriteRemoteDataSource>(
    () => FavoriteRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Favorites feature - Repositories
  sl.registerLazySingleton<FavoriteRepository>(
    () => FavoriteRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Favorites feature - Use cases
  sl.registerLazySingleton(() => CreateFavorite(sl()));
  sl.registerLazySingleton(() => GetFavoritesByAuth(sl()));
  sl.registerLazySingleton(() => DeleteFavorite(sl()));

  // Favorites feature - Providers
  sl.registerFactory(
    () => FavoritesProvider(
      sl<GetFavoritesByAuth>(),
      sl<CreateFavorite>(),
      sl<DeleteFavorite>(),
    ),
  );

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
  sl.registerLazySingleton(
        () => CheckUserEmailLogin(sl()),
  );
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

  // FAQ feature - Data sources
  sl.registerLazySingleton<FaqRemoteDataSource>(
    () => FaqRemoteDataSourceImpl(sl<DioClient>()),
  );

  // FAQ feature - Repositories
  sl.registerLazySingleton<FaqRepository>(
    () => FaqRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // FAQ feature - Use cases
  sl.registerLazySingleton(() => GetFaqs(sl()));

  // Contact Us feature - Data sources
  sl.registerLazySingleton<ContactUsRemoteDataSource>(
    () => ContactUsRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Contact Us feature - Repositories
  sl.registerLazySingleton<ContactUsRepository>(
    () => ContactUsRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Contact Us feature - Use cases
  sl.registerLazySingleton(() => GetContactUs(sl()));

  // About App feature - Data sources
  sl.registerLazySingleton<AboutAppRemoteDataSource>(
    () => AboutAppRemoteDataSourceImpl(sl<DioClient>()),
  );

  // About App feature - Repositories
  sl.registerLazySingleton<AboutAppRepository>(
    () => AboutAppRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // About App feature - Use cases
  sl.registerLazySingleton(() => GetAboutApps(sl()));

  // Report Issue feature - Data sources
  sl.registerLazySingleton<ReportIssueRemoteDataSource>(
    () => ReportIssueRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Report Issue feature - Repositories
  sl.registerLazySingleton<ReportIssueRepository>(
    () => ReportIssueRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );


  // Report Issue feature - Use cases
  sl.registerLazySingleton(() => ReportIssue(sl()));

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

  // Referral feature - Data sources
  sl.registerLazySingleton<ReferralRemoteDataSource>(
    () => ReferralRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Referral feature - Repositories
  sl.registerLazySingleton<ReferralRepository>(
    () => ReferralRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Referral feature - Use cases
  sl.registerLazySingleton(() => GetReferralScreen(sl()));
  sl.registerLazySingleton(() => GetReferralCode(sl()));
  sl.registerLazySingleton(() => ApplyReferralCode(sl()));
  sl.registerLazySingleton(() => SendReferralInvite(sl()));

  // Referral feature - Providers
  sl.registerFactory(
    () => ReferralProvider(
      sl<GetReferralScreen>(),
      sl<GetReferralCode>(),
      sl<ApplyReferralCode>(),
      sl<SendReferralInvite>(),
    ),
  );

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

  // Chat feature - Socket Service (already registered above as singleton)

  // Chat feature - Data sources
  sl.registerLazySingleton<SocketDataSource>(
    () => SocketDataSourceImpl(sl<SocketService>()),
  );

  // Chat feature - Repositories
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(socketDataSource: sl(), networkInfo: sl()),
  );

  // Chat feature - Use cases
  sl.registerLazySingleton(() => SendMessage(sl()));
  sl.registerLazySingleton(() => GetChatHistory(sl()));
  sl.registerLazySingleton(() => GetOnlineUsers(sl()));
  sl.registerLazySingleton(() => CheckUserOnline(sl()));
  sl.registerLazySingleton(() => SendTypingIndicator(sl()));

  // Chat feature - Providers
  sl.registerFactory(
    () => ChatProvider(
      repository: sl(),
      sendMessage: sl(),
      getChatHistory: sl(),
      getOnlineUsers: sl(),
      checkUserOnline: sl(),
      sendTypingIndicator: sl(),
    ),
  );

  // Restaurant Item Category feature - Data sources
  sl.registerLazySingleton<RestaurantItemCategoryRemoteDataSource>(
    () => RestaurantItemCategoryRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Restaurant Item Category feature - Repositories
  sl.registerLazySingleton<RestaurantItemCategoryRepository>(
    () => RestaurantItemCategoryRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Restaurant Item Category feature - Use cases
  sl.registerLazySingleton(() => GetRestaurantItemCategories(sl()));
  sl.registerLazySingleton(() => GetRestaurantItemCategoryById(sl()));

  // Restaurant Item Category feature - Providers
  sl.registerFactory(
    () => RestaurantItemCategoryProvider(
      sl<GetRestaurantItemCategories>(),
      sl<GetRestaurantItemCategoryById>(),
    ),
  );

  // Grocery Category feature - Data sources
  sl.registerLazySingleton<GroceryCategoryRemoteDataSource>(
    () => GroceryCategoryRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Grocery Category feature - Repositories
  sl.registerLazySingleton<GroceryCategoryRepository>(
    () => GroceryCategoryRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Grocery Category feature - Use cases
  sl.registerLazySingleton(() => GetGroceryCategories(sl()));

  // Grocery Category feature - Providers
  sl.registerFactory(() => GroceryCategoryProvider(sl<GetGroceryCategories>()));

  // Grocery Item feature - Data sources
  sl.registerLazySingleton<GroceryItemRemoteDataSource>(
    () => GroceryItemRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Grocery Item feature - Repositories
  sl.registerLazySingleton<GroceryItemRepository>(
    () => GroceryItemRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Grocery Item feature - Use cases
  sl.registerLazySingleton(() => GetGroceryItemsByCategory(sl()));

  // Grocery Item feature - Providers
  sl.registerFactory(
    () => GroceryItemProvider(sl<GetGroceryItemsByCategory>()),
  );

  // Catering Type feature - Data sources
  sl.registerLazySingleton<CateringTypeRemoteDataSource>(
    () => CateringTypeRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Catering Type feature - Repositories
  sl.registerLazySingleton<CateringTypeRepository>(
    () => CateringTypeRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Catering Type feature - Use cases
  sl.registerLazySingleton(() => GetCateringTypes(sl()));

  // Catering Type feature - Providers
  sl.registerFactory(() => CateringTypeProvider(sl<GetCateringTypes>()));

  // Catering Event feature - Data sources
  sl.registerLazySingleton<CateringEventRemoteDataSource>(
    () => CateringEventRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Catering Event feature - Repositories
  sl.registerLazySingleton<CateringEventRepository>(
    () =>
        CateringEventRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Catering Event feature - Use cases
  sl.registerLazySingleton(() => CreateCateringEvent(sl()));

  // Catering Event feature - Providers
  sl.registerFactory(() => CateringEventProvider(sl<CreateCateringEvent>()));

  // Restaurant Item feature - Data sources
  sl.registerLazySingleton<RestaurantItemRemoteDataSource>(
    () => RestaurantItemRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Restaurant Item feature - Repositories
  sl.registerLazySingleton<RestaurantItemRepository>(
    () =>
        RestaurantItemRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Restaurant Item feature - Use cases
  sl.registerLazySingleton(() => GetRestaurantItemsByCategory(sl()));
  sl.registerLazySingleton(() => SearchRestaurantItems(sl()));
  sl.registerLazySingleton(() => FilterRestaurantItems(sl()));

  // Restaurant Item feature - Providers
  sl.registerFactory(
    () => RestaurantItemProvider(
      sl<GetRestaurantItemsByCategory>(),
      sl<SearchRestaurantItems>(),
      sl<FilterRestaurantItems>(),
    ),
  );

  // Cart feature - Data sources
  sl.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Cart feature - Repositories
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(sl(), sl()),
  );

  // Cart feature - Use cases
  sl.registerLazySingleton(() => AddToCart(sl()));
  sl.registerLazySingleton(() => GetCartItems(sl()));
  sl.registerLazySingleton(() => UpdateCart(sl()));
  sl.registerLazySingleton(() => DeleteCart(sl()));

  // Cart feature - Providers
  sl.registerFactory(
    () => CartProvider(sl<GetCartItems>(), sl<UpdateCart>(), sl<DeleteCart>()),
  );

  // Order feature - Data sources
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Order feature - Repositories
  sl.registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(sl()));

  // Order feature - Use cases
  sl.registerLazySingleton(() => GetOrders(sl()));
  sl.registerLazySingleton(() => GetCompletedOrders(sl()));
  sl.registerLazySingleton(() => CreateOrder(sl()));
  sl.registerLazySingleton(() => ProcessPayment(sl()));

  // Order feature - Providers
  sl.registerFactory(
    () => OrderProvider(sl<GetOrders>(), sl<GetCompletedOrders>()),
  );
  sl.registerFactory(() => TrackOrderProvider(sl<OrderRemoteDataSource>()));

  // Stripe Payment feature - Data sources
  sl.registerLazySingleton<StripePaymentRemoteDataSource>(
    () => StripePaymentRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Stripe Payment feature - Repositories
  sl.registerLazySingleton<StripePaymentRepository>(
    () => StripePaymentRepositoryImpl(sl()),
  );

  // Stripe Payment feature - Use cases
  sl.registerLazySingleton(() => CreateStripePaymentIntent(sl()));
  sl.registerLazySingleton(() => ConfirmStripePaymentIntent(sl()));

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

  // Notification feature - Providers
  sl.registerFactory(
    () => NotificationProvider(
      sl<GetNotifications>(),
      sl<DeleteNotification>(),
      sl<UpdateNotification>(),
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

  // Friend Request feature - Providers
  sl.registerFactory(
    () => FriendRequestProvider(
      sl<GetFriendRequestsByAuth>(),
      sl<SendFriendRequest>(),
      sl<AcceptFriendRequest>(),
      sl<RejectFriendRequest>(),
      sl<RemoveFriend>(),
      sl<GetAllFriends>(),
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

  // People You May Know - Providers
  sl.registerFactory(
    () => PeopleYouMayKnowProvider(sl<UserProfileRemoteDataSource>()),
  );

  // Dashboard Services feature - Data sources
  sl.registerLazySingleton<ServicesRemoteDataSource>(
    () => ServicesRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Dashboard Services feature - Repositories
  sl.registerLazySingleton<ServicesRepository>(
    () => ServicesRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Dashboard Services feature - Use cases
  sl.registerLazySingleton(() => GetServices(sl()));

  // Dashboard Services feature - Providers
  sl.registerFactory(() => ServicesProvider(sl<GetServices>()));

  // Shopping Item Category feature - Data sources
  sl.registerLazySingleton<ItemCategoryRemoteDataSource>(
    () => ItemCategoryRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Shopping Item Category feature - Repositories
  sl.registerLazySingleton<ItemCategoryRepository>(
    () => ItemCategoryRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Shopping Item Category feature - Use cases
  sl.registerLazySingleton(() => GetAllItemCategories(sl()));

  // Shopping Item Category feature - Providers
  sl.registerFactory(() => ItemCategoryProvider(sl<GetAllItemCategories>()));

  // Shopping feature - Data sources
  sl.registerLazySingleton<ShoppingRemoteDataSource>(
    () => ShoppingRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Shopping feature - Repositories
  sl.registerLazySingleton<ShoppingRepository>(
    () => ShoppingRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Shopping feature - Use cases
  sl.registerLazySingleton(() => GetShoppingItems(sl()));
  sl.registerLazySingleton(() => GetItemsByCategoryId(sl()));
  sl.registerLazySingleton(() => GetTodayDealsItems(sl()));
  sl.registerLazySingleton(() => GetHotDealsItems(sl()));

  // Shopping feature - Providers
  sl.registerFactory(
    () => ShoppingProvider(
      sl<GetShoppingItems>(),
      sl<GetItemsByCategoryId>(),
      sl<GetTodayDealsItems>(),
      sl<GetHotDealsItems>(),
    ),
  );

  // Social Media Live feature - Data sources
  sl.registerLazySingleton<SocialMediaLiveRemoteDataSource>(
    () => SocialMediaLiveRemoteDataSourceImpl(sl<DioClient>()),
  );

  // Social Media Live feature - Providers
  sl.registerFactory(
    () => SocialMediaLiveProvider(sl<SocialMediaLiveRemoteDataSource>()),
  );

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

  // Help feature - Providers (handles privacy policy, FAQs, about app, contact us, report issue, terms & conditions, etc.)
  sl.registerFactory(
    () => HelpProvider(
      sl<GetPrivacyPolicies>(),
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
