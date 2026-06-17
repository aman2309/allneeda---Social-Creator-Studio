  import 'package:flutter/material.dart';
  import 'package:go_router/go_router.dart';
  import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
  import 'package:mr_amani_customer_app/core/presentation/models/promotion.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/auth_welcome_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/change_password_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/change_password_new_password_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/change_password_otp_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/change_password_reset_method_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/change_password_success_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/login_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/otp_verification_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/register_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/auth/signup_dob_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/all_categories_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_cuisine_menu_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_event_details_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_restaurant_view_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_services_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_store_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_truck_bookings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_truck_flow_pages.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_truck_success_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/food_truck_what_happens_next_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/government_id_selection_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/grocery_essentials_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/grocery_store_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/id_card_photo_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/id_card_review_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/id_card_selfie_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/product_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/food/search_food_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/home/explore_product_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/home/jobs_coming_soon_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/home/main_navigation_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/home/pro_biz_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/home/restaurant_profile_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/home/services_dashboard_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/home/social_main_navigation_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/legal/privacy_policy_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/legal/terms_conditions_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/messaging/call_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/messaging/message_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/messaging/messages_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/notifications/notification_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/notifications/notifications_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/onboarding/interest_selection_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/onboarding/onboarding_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/onboarding/permissions_request_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/onboarding/splash_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/orders/open_cart_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/orders/order_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/orders/order_refund_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/orders/orders_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/orders/track_order_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/orders/your_cart_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/payments/add_card_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/payments/ecommerce_add_card_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/payments/ecommerce_payment_selection_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/payments/ecommerce_payment_success_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/payments/ecommerce_track_order_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/payments/payment_methods_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/payments/product_payment_success_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/profile/add_address_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/profile/favorites_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/profile/profile_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/profile/profile_edit_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/profile/profile_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/profile/saved_addresses_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/profile/service_privacy_policy_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/promotions/offers_coupons_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/promotions/promotion_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/settings/about_app_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/settings/choose_app_theme_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/settings/invite_refer_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/settings/invite_send_to_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/settings/language_selection_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/shopping/mobiles_accessories_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/shopping/schedule_meeting_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/shopping/shop_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/shopping/shopping_deals_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/shopping/shopping_search_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_archive_chat_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_audio_call_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_audio_record_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_call_args.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_backup_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_blocked_contacts_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_group_privacy_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_last_seen_online_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_lock_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_lock_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_notification_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_privacy_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_profile_edit_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_chat_wallpaper_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_choose_wallpaper_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_contact_info_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_messages_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_transfer_chats_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/chat/social_video_call_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/explore/social_explore_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/explore/social_live_streams_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/explore/social_search_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/marketing/allneeda_marketing_hub_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/notfication/social_notifications_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_analytics_insights_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_cart_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_emotion_result_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_emotions_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_follow_buddies_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_invite_refer_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_invite_send_to_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_location_select_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_downloads_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_offline_media_viewer_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_delete_account_page.dart';
  import 'package:mr_amani_customer_app/features/offline_media/data/models/offline_media_item.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_map_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_moods_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_scan_qr_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_sound_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/become_influencer_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/social_add_card_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/social_earnings_details_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/social_earnings_summary_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/social_payment_selection_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/social_payment_success_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/social_transaction_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/virtual_coin_recharge_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/payments/virtual_coin_recharge_success_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_ar_effect_post_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_create_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_create_post_page.dart';
  import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_post_preview_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_post_preview_select_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_text_post_compose_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_text_post_style_select_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_remix_page.dart';
  import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_posts_scroll_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_single_post_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_view_votes_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_create_profile_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_personal_profile_complete_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_personal_profile_setup_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_professional_profile_category_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_professional_profile_customise_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_professional_profile_invite_friends_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_professional_profile_notifications_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_professional_profile_setting_up_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_professional_profile_setup_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_profile_edit_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_profile_photo_privacy_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/studio/allneeda_studio_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/studio/studio_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/studio/studio_currency_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_contact_us_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_help_feedback_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_camera_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_choose_method_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_facial_age_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_id_capture_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_id_preview_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_id_select_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_id_selfie_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_change_dob_success_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/social_profile_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/profile/user_profile_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/live_music_room_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/social_live_rooms_search_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/social_music_room_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/social_new_room_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_account_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_app_lock_settings_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_change_phone_number_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_deactivate_account_confirm_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_deactivate_account_reason_page.dart'
      show DeactivateConfirmExtra;
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_deactivate_account_otp_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_deactivate_account_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_deactivate_account_reason_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_email_address_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/settings/social_security_notifications_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/social/story/story_view_page.dart'
      show StoryViewPage, UserStoryGroup;
  import 'package:mr_amani_customer_app/core/presentation/pages/support/camera_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/chat_support_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/contact_support_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/faq_detail_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/faq_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/feedback_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/help_support_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/report_issue_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/services_contact_page.dart';
  import 'package:mr_amani_customer_app/core/presentation/pages/support/social_feedback_page.dart';
  import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart'
      show SelectedImage, SelectedVideo;
  import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart'
      show EffectItem;
  import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
  import 'package:mr_amani_customer_app/features/social_reels/data/models/story_model.dart';
  import 'package:mr_amani_customer_app/features/user_addresses/domain/entities/user_address.dart';
import 'package:mr_amani_customer_app/social_connect.dart';

  import '../services/deep_link_service.dart';
  import '../utils/app_snackbar.dart';
  import 'app_routes.dart';
  import 'route_observer.dart';

  /// Centralized app router
  class AppRouter {
    AppRouter._();

    /// Opens a shared post on top of home. Back returns to feed.
    static void openSharedPost(int postId) {
      if (!DeepLinkService.shouldOpenPost(postId)) return;
    router.go(AppRoutes.socialNavigation);
    Future.delayed(const Duration(milliseconds: 350), () {
      router.push('${AppRoutes.socialSinglePost}?postId=$postId');
    });
    }

    static final GoRouter router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: AppRoutes.splash,
      // initialLocation: AppRoutes.governmentIdSelection,
      // initialLocation: AppRoutes.mainNavigation,
      // initialLocation: AppRoutes.login,
      // initialLocation: AppRoutes.splash,
      // initialLocation: AppRoutes.shoppingDeals,
      // initialLocation: AppRoutes.productDetail,
      // initialLocation: AppRoutes.socialNavigation,
      observers: [appRouteObserver],
      routes: [
        // Deep link routes - redirect to splash so auth is checked first
        GoRoute(
          path: '/post/:id',
          redirect: (context, state) {
            final id = state.pathParameters['id'];
            if (id != null && id.isNotEmpty) {
              return '${AppRoutes.splash}?deepLinkPostId=$id';
            }
            return null;
          },
        ),
        GoRoute(
          path: '/api/post/:id',
          redirect: (context, state) {
            final id = state.pathParameters['id'];
            if (id != null && id.isNotEmpty) {
              return '${AppRoutes.splash}?deepLinkPostId=$id';
            }
            return null;
          },
        ),
        GoRoute(
          path: AppRoutes.splash,
          name: 'splash',
          builder: (context, state) {
            final deepLinkPostIdStr = state.uri.queryParameters['deepLinkPostId'];
            final deepLinkPostId = deepLinkPostIdStr != null
                ? int.tryParse(deepLinkPostIdStr)
                : null;
            return SplashPage(initialDeepLinkPostId: deepLinkPostId);
          },
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          name: 'onboarding',
          builder: (context, state) => const OnboardingPage(),
        ),
        GoRoute(
          path: AppRoutes.interestSelection,
          name: 'interestSelection',
          builder: (context, state) => const InterestSelectionPage(),
        ),
        GoRoute(
          path: AppRoutes.permissionsRequest,
          name: 'permissionsRequest',
          builder: (context, state) => const PermissionsRequestPage(),
        ),
        GoRoute(
          path: AppRoutes.auth,
          name: 'auth',
          builder: (context, state) => const AuthWelcomePage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          name: 'login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.register,
          name: 'register',
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: AppRoutes.signupDob,
          name: 'signupDob',
          builder: (context, state) {
            final initialDate = state.extra is DateTime ? state.extra as DateTime : null;
            return SignupDobPage(initialDate: initialDate);
          },
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          name: 'dashboard',
          builder: (context, state) {
            final tabIndex = int.tryParse(state.uri.queryParameters['tab'] ?? '');
            return DashboardPage(initialTabIndex: tabIndex);
          },
        ),
        GoRoute(
          path: AppRoutes.socialMap,
          name: 'socialMap',
          builder: (context, state) => const SocialMapPage(),
        ),
        GoRoute(
          path: AppRoutes.socialDownloads,
          name: 'socialDownloads',
          builder: (context, state) => const SocialDownloadsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialOfflineMediaViewer,
          name: 'socialOfflineMediaViewer',
          builder: (context, state) {
            final item = state.extra as OfflineMediaItem?;
            if (item == null) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Back'),
                  ),
                ),
              );
            }
            return SocialOfflineMediaViewerPage(item: item);
          },
        ),
        GoRoute(
          path: AppRoutes.allneedaStudio,
          name: 'allneedaStudio',
          builder: (context, state) => const AllneedaStudioPage(),
        ),
        GoRoute(
          path: AppRoutes.allneedaMarketingHub,
          name: 'allneedaMarketingHub',
          builder: (context, state) => const AllneedaMarketingHubPage(),
        ),
        GoRoute(
          path: AppRoutes.studioSettings,
          name: 'studioSettings',
          builder: (context, state) => const StudioSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.studioCurrency,
          name: 'studioCurrency',
          builder: (context, state) => const StudioCurrencyPage(),
        ),
        GoRoute(
          path: AppRoutes.servicesDashboard,
          name: 'servicesDashboard',
          builder: (context, state) => const ServicesDashboardPage(),
        ),
        GoRoute(
          path: AppRoutes.groceryEssentials,
          name: 'groceryEssentials',
          builder: (context, state) => const GroceryEssentialsPage(),
        ),
        GoRoute(
          path: AppRoutes.groceryStoreDetail,
          name: 'groceryStoreDetail',
          builder: (context, state) {
            final storeName = state.uri.queryParameters['storeName'];
            return GroceryStoreDetailPage(storeName: storeName);
          },
        ),
        GoRoute(
          path: AppRoutes.jobsComingSoon,
          name: 'jobsComingSoon',
          builder: (context, state) => const JobsComingSoonPage(),
        ),
        GoRoute(
          path: AppRoutes.searchFood,
          name: 'searchFood',
          builder: (context, state) => const SearchFoodPage(),
        ),
        GoRoute(
          path: AppRoutes.foodCuisineMenu,
          name: 'foodCuisineMenu',
          builder: (context, state) {
            final cuisineName = state.extra as String? ?? 'Indian';
            return FoodCuisineMenuPage(cuisineName: cuisineName);
          },
        ),
        GoRoute(
          path: AppRoutes.allCategories,
          name: 'allCategories',
          builder: (context, state) => const AllCategoriesPage(),
        ),
        GoRoute(
          path: AppRoutes.foodRestaurant,
          name: 'foodRestaurant',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>? ?? {};
            return FoodRestaurantViewPage(
              restaurantName:
                  args['restaurantName'] as String? ??
                  'Spice Villa (Indian Cuisine)',
              rating: args['rating'] as double? ?? 4.6,
              deliveryLocation: args['deliveryLocation'] as String? ?? 'JP Nagar',
              description:
                  args['description'] as String? ??
                  'Maecenas sed diam eget risus varius blandit sit amet non magna. Integer posuere erat',
              tags: args['tags'] as String? ?? 'Wedding, Birthday, Housewarming',
              minOrder: args['minOrder'] as String? ?? '₹2000',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.foodServices,
          name: 'foodServices',
          builder: (context, state) {
            final initialCategory = state.uri.queryParameters['category'];
            return FoodServicesPage(initialCategory: initialCategory);
          },
        ),
        GoRoute(
          path: AppRoutes.governmentIdSelection,
          name: 'governmentIdSelection',
          builder: (context, state) => const GovernmentIdSelectionPage(),
        ),
        GoRoute(
          path: AppRoutes.idCardPhoto,
          name: 'idCardPhoto',
          builder: (context, state) {
            final side = state.uri.queryParameters['side'];
            return IdCardPhotoPage(side: side);
          },
        ),
        GoRoute(
          path: AppRoutes.idCardReview,
          name: 'idCardReview',
          builder: (context, state) {
            final imagePath = state.uri.queryParameters['imagePath'];
            final side = state.uri.queryParameters['side'];
            return IdCardReviewPage(imagePath: imagePath, side: side);
          },
        ),
        GoRoute(
          path: AppRoutes.idCardSelfie,
          name: 'idCardSelfie',
          builder: (context, state) => const IdCardSelfiePage(),
        ),
        GoRoute(
          path: AppRoutes.foodStoreDetail,
          name: 'foodStoreDetail',
          builder: (context, state) {
            final args = state.extra as FoodStoreDetailArgs?;
            return FoodStoreDetailPage(args: args);
          },
        ),
        GoRoute(
          path: AppRoutes.foodEventDetails,
          name: 'foodEventDetails',
          builder: (context, state) => const FoodEventDetailsPage(),
        ),
        GoRoute(
          path: AppRoutes.foodTruckOccasion,
          name: 'foodTruckOccasion',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckOccasionPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckWedding,
          name: 'foodTruckWedding',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckWeddingPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckCuisine,
          name: 'foodTruckCuisine',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckCuisinePage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckFoods,
          name: 'foodTruckFoods',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckFoodsPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckGuestCount,
          name: 'foodTruckGuestCount',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckGuestCountPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckVendingGuestCount,
          name: 'foodTruckVendingGuestCount',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckVendingGuestCountPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckVendingDate,
          name: 'foodTruckVendingDate',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckVendingDatePage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckVendingLocation,
          name: 'foodTruckVendingLocation',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckVendingLocationPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckVendingMinimumGuarantee,
          name: 'foodTruckVendingMinimumGuarantee',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckVendingMinimumGuaranteePage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckEventDetails,
          name: 'foodTruckEventDetails',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckEventDetailsPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckOccasionTypeSelection,
          name: 'foodTruckOccasionTypeSelection',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckOccasionTypeSelectionPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckMenuOptions,
          name: 'foodTruckMenuOptions',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckMenuOptionsPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckDate,
          name: 'foodTruckDate',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckDatePage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckLocation,
          name: 'foodTruckLocation',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckLocationPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckBudget,
          name: 'foodTruckBudget',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckBudgetPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckContact,
          name: 'foodTruckContact',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckContactPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckAddOns,
          name: 'foodTruckAddOns',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckAddOnsPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckSuccess,
          name: 'foodTruckSuccess',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckSuccessPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckSummary,
          name: 'foodTruckSummary',
          builder: (context, state) {
            final data =
                state.extra as FoodTruckWizardData? ??
                const FoodTruckWizardData();
            return FoodTruckSummaryPage(data: data);
          },
        ),
        GoRoute(
          path: AppRoutes.foodTruckWhatHappensNext,
          name: 'foodTruckWhatHappensNext',
          builder: (context, state) => const FoodTruckWhatHappensNextPage(),
        ),
        GoRoute(
          path: AppRoutes.mainNavigation,
          name: 'mainNavigation',
          builder: (context, state) {
            final initialIndex =
                int.tryParse(state.uri.queryParameters['index'] ?? '') ?? 0;
            return MainNavigationPage(initialIndex: initialIndex);
          },
        ),
        GoRoute(
          path: AppRoutes.socialNavigation,
          name: 'socialNavigation',
          builder: (context, state) {
            final initialIndex =
                int.tryParse(state.uri.queryParameters['index'] ?? '') ?? 0;
            final shouldRefresh = state.uri.queryParameters['refresh'] == 'true';
            final dashboardTabIndex =
                int.tryParse(state.uri.queryParameters['tab'] ?? '');
            final extra = state.extra;
            final openPostId = extra is Map<String, dynamic>
                ? extra['openPostId'] as int?
                : null;
            final resumePlaybackToken = state.uri.queryParameters['t'];
            return SocialMainNavigationPage(
              initialIndex: initialIndex,
              shouldRefresh: shouldRefresh,
              dashboardInitialTabIndex: dashboardTabIndex,
              openPostId: openPostId,
              resumePlaybackToken: resumePlaybackToken,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialCreate,
          name: 'socialCreate',
          builder: (context, state) =>
              SocialCreatePage(extra: state.extra as Map<String, dynamic>?),
        ),
        GoRoute(
          path: AppRoutes.socialPostPreviewSelect,
          name: 'socialPostPreviewSelect',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            final selectedImages =
                (extra['images'] as List<SelectedImage>?) ?? [];
            final selectedVideos =
                (extra['videos'] as List<SelectedVideo>?) ?? [];
            final createPostExtras = <String, dynamic>{};
            for (final key in extra.keys) {
              if (key != 'images' && key != 'videos') {
                createPostExtras[key] = extra[key];
              }
            }
            return SocialPostPreviewSelectPage(
              selectedImages: selectedImages,
              selectedVideos: selectedVideos,
              createPostExtras:
                  createPostExtras.isEmpty ? null : createPostExtras,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialTextPostCompose,
          name: 'socialTextPostCompose',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return SocialTextPostComposePage(
              initialTextPostContent: extra['textPostContent'] as String?,
              initialBgColor: extra['bgColor'] as int?,
              selectedStyleIndex: extra['selectedStyleIndex'] as int? ?? 0,
              returnToStyleSelect:
                  extra['returnToStyleSelect'] as bool? ?? false,
              openColorOptionsOnStart:
                  extra['openColorOptions'] as bool? ?? false,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialTextPostStyleSelect,
          name: 'socialTextPostStyleSelect',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return SocialTextPostStyleSelectPage(
              textPostContent: extra['textPostContent'] as String? ?? '[]',
              initialBgColor: extra['bgColor'] as int?,
              initialSelectedStyleIndex:
                  extra['selectedStyleIndex'] as int? ?? 0,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialCreatePost,
          name: 'socialCreatePost',
          builder: (context, state) {
            final extra = state.extra;

            // 1. Initialize empty lists
            List<SelectedImage> selectedImages = [];
            List<SelectedVideo> selectedVideos =
                []; // Changed from single variable to List
            EffectItem? selectedEffect;
            ReelModel? postToEdit;
            int? reelDraftPostId;

            if (extra is List<SelectedImage>) {
              selectedImages = extra;
            } else if (extra is Map<String, dynamic>) {
              // Extract postToEdit if present (edit mode)
              if (extra['postToEdit'] is ReelModel) {
                postToEdit = extra['postToEdit'] as ReelModel;
              }
              if (extra['reelDraftPostId'] is int) {
                reelDraftPostId = extra['reelDraftPostId'] as int;
              }

              // Extract Images (if not in edit mode)
              selectedImages = (extra['images'] as List<SelectedImage>?) ?? [];

              // 2. Extract Videos (Handle both List and Single legacy cases)
              if (extra['videos'] is List) {
                // Case A: New format (List of videos)
                selectedVideos = List<SelectedVideo>.from(extra['videos']);
              } else if (extra['video'] is SelectedVideo) {
                // Case B: Legacy format (Single video) - wrap in list
                selectedVideos = [extra['video'] as SelectedVideo];
              }

              selectedEffect = extra['effect'] as EffectItem?;
            }

            final mapExtra = extra as Map<String, dynamic>?;
            return SocialCreatePostPage(
              selectedImages: selectedImages,
              selectedVideos: selectedVideos,
              initialEffect: selectedEffect,
              postToEdit: postToEdit,
              reelDraftPostId: reelDraftPostId,
              initialTextOverlays:
                  mapExtra?['textOverlays'] is List
                      ? List<SocialTextOverlayItem>.from(
                          mapExtra?['textOverlays'] as List,
                        )
                      : const <SocialTextOverlayItem>[],
              initialTextOverlaysPerIndex:
                  mapExtra?['textOverlaysPerIndex'] is Map
                      ? Map<int, SocialTextOverlayItem>.from(
                          (mapExtra!['textOverlaysPerIndex'] as Map).map(
                            (key, value) => MapEntry(
                              key is int ? key : int.parse(key.toString()),
                              value as SocialTextOverlayItem,
                            ),
                          ),
                        )
                      : null,
              postMode:
                  mapExtra?['postMode'] as SocialPostMode? ??
                  SocialPostMode.normal,
              voteState: mapExtra?['voteState'] as VoteState?,
              initialCaption: mapExtra?['caption'] as String?,
              initialHashtag: mapExtra?['hashtag'] as String?,
              emotionTag: mapExtra?['emotionTag'] as String?,
              emotionVisibility: mapExtra?['emotionVisibility'] as String?,
              initialSong: mapExtra?['selectedSong'] as Song?,
              audioPath: mapExtra?['audioPath'] as String?,
              audioBg: mapExtra?['audioBg'] as String?,
              initialLocation: mapExtra?['location'] as String?,
              isTextPost: mapExtra?['isTextPost'] as bool? ?? false,
              textPostContent: mapExtra?['textPostContent'] as String?,
              textPostTemplateIndex:
                  mapExtra?['textPostTemplateIndex'] as int? ?? 0,
              textPostBgColor: mapExtra?['textPostBgColor'] as int?,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialStoryView,
          name: 'socialStoryView',
          builder: (context, state) {
            final extra = state.extra;
            if (extra is Map<String, dynamic>) {
              final stories = extra['stories'] as List<StoryModel>? ?? [];
              final initialIndex = extra['initialIndex'] as int? ?? 0;
              final creatorName = extra['creatorName'] as String?;
              final creatorImage = extra['creatorImage'] as String?;
              final allUserStories =
                  extra['allUserStories'] as List<UserStoryGroup>?;
              final initialUserIndex = extra['initialUserIndex'] as int? ?? 0;
              return StoryViewPage(
                stories: stories,
                initialIndex: initialIndex,
                creatorName: creatorName,
                creatorImage: creatorImage,
                allUserStories: allUserStories,
                initialUserIndex: initialUserIndex,
              );
            }
            return const StoryViewPage(stories: []);
          },
        ),
        GoRoute(
          path: AppRoutes.socialRemix,
          name: 'socialRemix',
          builder: (context, state) {
            return const SocialRemixPage();
          },
        ),
        GoRoute(
          path: AppRoutes.socialEmotions,
          name: 'socialEmotions',
          builder: (context, state) => const SocialEmotionsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialEmotionResult,
          name: 'socialEmotionResult',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final emotionData = extra?['emotionData'] as EmotionData?;
            final capturedImagePath = extra?['capturedImagePath'] as String?;
            return SocialEmotionResultPage(
              emotionData: emotionData,
              capturedImagePath: capturedImagePath,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialMoods,
          name: 'socialMoods',
          builder: (context, state) => const SocialMoodsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialLocationSelect,
          name: 'socialLocationSelect',
          builder: (context, state) {
            return const SocialLocationSelectPage();
          },
        ),
        GoRoute(
          path: AppRoutes.socialPostPreview,
          name: 'socialPostPreview',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>? ?? {};
            return SocialPostPreviewPage(
              imagePath: args['imagePath'] as String?,
              caption: args['caption'] as String?,
              musicTitle: args['musicTitle'] as String?,
              musicThumbnailPath: args['musicThumbnailPath'] as String?,
              location: args['location'] as String?,
              hasVoteEffect: args['hasVoteEffect'] as bool? ?? false,
              arEffectImagePath: args['arEffectImagePath'] as String?,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialSinglePost,
          name: 'socialSinglePost',
          builder: (context, state) {
            final postIdStr = state.uri.queryParameters['postId'];
            final postId = postIdStr != null ? int.tryParse(postIdStr) : null;
            final openComments =
                state.uri.queryParameters['openComments'] == 'true';

            if (postId == null) {
              // If no postId provided, show error or navigate back
              return Scaffold(
                appBar: AppBar(title: const Text('Error')),
                body: const Center(child: Text('Post ID not provided')),
              );
            }
            return SocialSinglePostPage(
              postId: postId,
              openCommentsOnLoad: openComments,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialPostsScroll,
          name: 'socialPostsScroll',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>?;
            final postsRaw = args?['posts'];
            final initialIndex = args?['initialIndex'] as int? ?? 0;

            List<dynamic>? postsList;
            if (postsRaw is List) {
              postsList = postsRaw;
            }

            if (postsList == null || postsList.isEmpty) {
              return Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => GoRouter.of(context).pop(),
                  ),
                ),
                body: const Center(child: Text('No posts')),
              );
            }

            final posts = postsList
                .where((e) => e is Reel)
                .cast<Reel>()
                .toList();

            if (posts.isEmpty) {
              return Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => GoRouter.of(context).pop(),
                  ),
                ),
                body: const Center(child: Text('No posts')),
              );
            }

            return SocialPostsScrollPage(
              posts: posts,
              initialIndex: initialIndex.clamp(0, posts.length - 1),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialViewVotes,
          name: 'socialViewVotes',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>?;
            final question = args?['question'] as String? ?? '';
            final options = (args?['options'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                <String>[];
            final totalVotes = args?['totalVotes'] as int? ?? 0;
            final voteSummaryRaw = args?['voteSummary'];
            Map<String, int>? voteSummary;
            if (voteSummaryRaw is Map) {
              voteSummary = voteSummaryRaw.map(
                (k, v) => MapEntry(k.toString(), (v is int) ? v : int.tryParse(v.toString()) ?? 0),
              );
            }
            final myVote = args?['myVote'] as String?;

            return SocialViewVotesPage(
              question: question,
              options: options,
              totalVotes: totalVotes,
              voteSummary: voteSummary,
              myVote: myVote,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialAudioRecord,
          name: 'socialAudioRecord',
          builder: (context, state) => const SocialAudioRecordPage(),
        ),
        GoRoute(
          path: AppRoutes.socialArEffectPost,
          name: 'socialArEffectPost',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>?;
            final selectedEffect = args?['selectedEffect'] as EffectItem?;
            final imagePath = args?['imagePath'] as String?;
            final videoPath = args?['videoPath'] as String?;
            final postMode =
                args?['postMode'] as SocialPostMode? ?? SocialPostMode.normal;
            final voteState = args?['voteState'] as VoteState?;
            final selectedSong = args?['selectedSong'] as Song?;

            return SocialArEffectPostPage(
              selectedEffect: selectedEffect,
              imagePath: imagePath,
              videoPath: videoPath,
              postMode: postMode,
              voteState: voteState,
              selectedSong: selectedSong,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialMessageDetail,
          name: 'socialMessageDetail',
          builder: (context, state) {
            final args = state.extra as SocialChatDetailArgs?;
            return SocialChatDetailPage(
              contactName: args?.contactName ?? 'John Smith',
              otherUserId: args?.otherUserId,
              avatarAsset: args?.avatarAsset,
              isOnline: args?.isOnline ?? true,
              showSearchBar: args?.showSearchBar ?? false,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialContactInfo,
          name: 'socialContactInfo',
          builder: (context, state) {
            final args = state.extra as SocialContactInfoArgs?;
            return SocialContactInfoPage(
              contactName: args?.contactName ?? 'John Smith',
              avatarAsset: args?.avatarAsset,
              phoneNumber: args?.phoneNumber,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialAudioCall,
          name: 'socialAudioCall',
          builder: (context, state) {
            final args =
                state.extra as SocialCallPageArgs? ??
                const SocialCallPageArgs(contactName: 'John Smith');
            return SocialAudioCallPage(args: args);
          },
        ),
        GoRoute(
          path: AppRoutes.socialVideoCall,
          name: 'socialVideoCall',
          builder: (context, state) {
            final args =
                state.extra as SocialCallPageArgs? ??
                const SocialCallPageArgs(contactName: 'John Smith');
            return SocialVideoCallPage(args: args);
          },
        ),
        GoRoute(
          path: AppRoutes.socialMessages,
          name: 'socialMessages',
          builder: (context, state) => const SocialMessagesPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatSettings,
          name: 'socialChatSettings',
          builder: (context, state) => const SocialChatSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatPrivacySettings,
          name: 'socialChatPrivacySettings',
          builder: (context, state) => const SocialChatPrivacySettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatBlockedContacts,
          name: 'socialChatBlockedContacts',
          builder: (context, state) => const SocialChatBlockedContactsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatGroupPrivacySettings,
          name: 'socialChatGroupPrivacySettings',
          builder: (context, state) => const SocialChatGroupPrivacySettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatLastSeenOnlineSettings,
          name: 'socialChatLastSeenOnlineSettings',
          builder: (context, state) =>
              const SocialChatLastSeenOnlineSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialProfilePhotoPrivacy,
          name: 'socialProfilePhotoPrivacy',
          builder: (context, state) => const SocialProfilePhotoPrivacyPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatNotificationSettings,
          name: 'socialChatNotificationSettings',
          builder: (context, state) => const SocialChatNotificationSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialAccountSettings,
          name: 'socialAccountSettings',
          builder: (context, state) => const SocialAccountSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialSecurityNotifications,
          name: 'socialSecurityNotifications',
          builder: (context, state) => const SocialSecurityNotificationsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialDeactivateAccount,
          name: 'socialDeactivateAccount',
          builder: (context, state) => const SocialDeactivateAccountPage(),
        ),
        GoRoute(
          path: AppRoutes.socialDeleteAccount,
          name: 'socialDeleteAccount',
          builder: (context, state) => const DeleteAccountPage(),
        ),
        GoRoute(
          path: AppRoutes.socialDeactivateAccountOtp,
          name: 'socialDeactivateAccountOtp',
          builder: (context, state) {
            final extra = state.extra;
            if (extra is Map<String, dynamic>) {
              return SocialDeactivateAccountOtpPage(
                phoneNumber: extra['phoneNumber'] as String? ?? '',
                countryCode: extra['countryCode'] as String? ?? '+1',
                debugOtp: extra['debugOtp'] as String?,
              );
            }
            return SocialDeactivateAccountOtpPage(
              phoneNumber: extra is String ? extra : '',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialDeactivateAccountReason,
          name: 'socialDeactivateAccountReason',
          builder: (context, state) {
            final phoneNumber = state.extra as String? ?? '';
            return SocialDeactivateAccountReasonPage(phoneNumber: phoneNumber);
          },
        ),
        GoRoute(
          path: AppRoutes.socialDeactivateAccountConfirm,
          name: 'socialDeactivateAccountConfirm',
          builder: (context, state) {
            final extra = state.extra;
            if (extra is DeactivateConfirmExtra) {
              return SocialDeactivateAccountConfirmPage(
                phoneNumber: extra.phoneNumber,
                deactivateExtra: extra,
              );
            }
            return SocialDeactivateAccountConfirmPage(
              phoneNumber: extra is String ? extra : '',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialChangePhoneNumber,
          name: 'socialChangePhoneNumber',
          builder: (context, state) => const SocialChangePhoneNumberPage(),
        ),
        GoRoute(
          path: AppRoutes.socialEmailAddress,
          name: 'socialEmailAddress',
          builder: (context, state) => const SocialEmailAddressPage(),
        ),
        GoRoute(
          path: AppRoutes.socialTransferChats,
          name: 'socialTransferChats',
          builder: (context, state) {
            final title = state.extra as String?;
            return SocialTransferChatsPage(
              title: title ?? 'Transfer chats to iPhone',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialArchiveChatSettings,
          name: 'socialArchiveChatSettings',
          builder: (context, state) => const SocialArchiveChatSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatBackup,
          name: 'socialChatBackup',
          builder: (context, state) => const SocialChatBackupPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatWallpaper,
          name: 'socialChatWallpaper',
          builder: (context, state) => const SocialChatWallpaperPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChooseWallpaper,
          name: 'socialChooseWallpaper',
          builder: (context, state) => const SocialChooseWallpaperPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatLockSettings,
          name: 'socialChatLockSettings',
          builder: (context, state) => const SocialChatLockSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatLock,
          name: 'socialChatLock',
          builder: (context, state) => const SocialChatLockPage(),
        ),
        GoRoute(
          path: AppRoutes.socialAppLockSettings,
          name: 'socialAppLockSettings',
          builder: (context, state) => const SocialAppLockSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChatProfileEdit,
          name: 'socialChatProfileEdit',
          builder: (context, state) => const SocialChatProfileEditPage(),
        ),
        GoRoute(
          path: AppRoutes.socialBecomeCreator,
          name: 'socialBecomeCreator',
          builder: (context, state) => const BecomeInfluencerPage(),
        ),
        GoRoute(
          path: AppRoutes.socialNewRoom,
          name: 'socialNewRoom',
          builder: (context, state) => const SocialNewRoomPage(),
        ),
        GoRoute(
          path: AppRoutes.liveMusicRoom,
          name: 'liveMusicRoom',
          builder: (context, state) => const LiveMusicRoomPage(),
        ),
        GoRoute(
          path: AppRoutes.socialMusicRoom,
          name: 'socialMusicRoom',
          builder: (context, state) {
            final categoryTitle =
                state.uri.queryParameters['categoryTitle'] != null
                ? Uri.decodeComponent(state.uri.queryParameters['categoryTitle']!)
                : null;
            final categoryId = int.tryParse(
              state.uri.queryParameters['categoryId'] ?? '',
            );
            final roomsCount = int.tryParse(
              state.uri.queryParameters['roomsCount'] ?? '',
            );
            final isPrivateRoom =
                state.uri.queryParameters['isPrivateRoom'] == 'true';
            return SocialMusicRoomPage(
              categoryTitle: categoryTitle,
              categoryId: categoryId,
              roomsCount: roomsCount,
              isPrivateRoom: isPrivateRoom,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialLiveRoomsSearch,
          name: 'socialLiveRoomsSearch',
          builder: (context, state) {
            final query = state.uri.queryParameters['query'];
            return SocialLiveRoomsSearchPage(initialQuery: query);
          },
        ),
        GoRoute(
          path: AppRoutes.socialLiveStreams,
          name: 'socialLiveStreams',
          builder: (context, state) => const SocialLiveStreamsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialSearch,
          name: 'socialSearch',
          builder: (context, state) => const SocialSearchPage(),
        ),
        GoRoute(
          path: AppRoutes.socialFollowBuddies,
          name: 'socialFollowBuddies',
          builder: (context, state) => const SocialFollowBuddiesPage(),
        ),
        GoRoute(
          path: AppRoutes.socialProfileSettings,
          name: 'socialProfileSettings',
          builder: (context, state) => const SocialProfileSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialConnectPage,
          name: 'socialConnectPage',
          builder: (context, state) => const SocialConnectPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDob,
          name: 'socialChangeDob',
          builder: (context, state) => const SocialChangeDobPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobChooseMethod,
          name: 'socialChangeDobChooseMethod',
          builder: (context, state) => const SocialChangeDobChooseMethodPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobFacialAge,
          name: 'socialChangeDobFacialAge',
          builder: (context, state) => const SocialChangeDobFacialAgePage(),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobCamera,
          name: 'socialChangeDobCamera',
          builder: (context, state) => const SocialChangeDobCameraPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobSuccess,
          name: 'socialChangeDobSuccess',
          builder: (context, state) => const SocialChangeDobSuccessPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobIdSelect,
          name: 'socialChangeDobIdSelect',
          builder: (context, state) => const SocialChangeDobIdSelectPage(),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobIdFrontCapture,
          name: 'socialChangeDobIdFrontCapture',
          builder: (context, state) => const SocialChangeDobIdCapturePage(
            mode: IdCaptureMode.front,
          ),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobIdFrontPreview,
          name: 'socialChangeDobIdFrontPreview',
          builder: (context, state) {
            final imagePath = state.extra as String? ?? '';
            return SocialChangeDobIdPreviewPage(
              mode: IdPreviewMode.front,
              imagePath: imagePath,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobIdBackCapture,
          name: 'socialChangeDobIdBackCapture',
          builder: (context, state) => const SocialChangeDobIdCapturePage(
            mode: IdCaptureMode.back,
          ),
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobIdBackPreview,
          name: 'socialChangeDobIdBackPreview',
          builder: (context, state) {
            final imagePath = state.extra as String? ?? '';
            return SocialChangeDobIdPreviewPage(
              mode: IdPreviewMode.back,
              imagePath: imagePath,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialChangeDobIdSelfie,
          name: 'socialChangeDobIdSelfie',
          builder: (context, state) => const SocialChangeDobIdSelfiePage(),
        ),
        GoRoute(
          path: AppRoutes.socialHelpFeedback,
          name: 'socialHelpFeedback',
          builder: (context, state) => const SocialHelpFeedbackPage(),
        ),
        GoRoute(
          path: AppRoutes.socialContactUs,
          name: 'socialContactUs',
          builder: (context, state) => const SocialContactUsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialProfileEdit,
          name: 'socialProfileEdit',
          builder: (context, state) => const SocialProfileEditPage(),
        ),
        GoRoute(
          path: AppRoutes.socialUserProfile,
          name: 'socialUserProfile',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>?;
            return UserProfilePage(
              userId: args?['userId'] ?? args?['creatorId'] ?? '',
              userName: args?['userName'] ?? '',
              userAvatar: args?['userAvatar'] ?? '',
              userBio: args?['userBio'],
              userPersona: args?['userPersona'],
              isInfluencer: args?['isInfluencer'] ?? false,
              totalEarn: args?['totalEarn'],
              isFollowed: args?['isFollowed'] ?? false,
              isOwnProfile: args?['isOwnProfile'] ?? false,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialCreateProfile,
          name: 'socialCreateProfile',
          builder: (context, state) => const SocialCreateProfilePage(),
        ),
        GoRoute(
          path: AppRoutes.socialPersonalProfileSetup,
          name: 'socialPersonalProfileSetup',
          builder: (context, state) => const SocialPersonalProfileSetupPage(),
        ),
        GoRoute(
          path: AppRoutes.socialPersonalProfileComplete,
          name: 'socialPersonalProfileComplete',
          builder: (context, state) => const SocialPersonalProfileCompletePage(),
        ),
        GoRoute(
          path: AppRoutes.socialProfessionalProfileSetup,
          name: 'socialProfessionalProfileSetup',
          builder: (context, state) => const SocialProfessionalProfileSetupPage(),
        ),
        GoRoute(
          path: AppRoutes.socialProfessionalProfileCategory,
          name: 'socialProfessionalProfileCategory',
          builder: (context, state) {
            final pageName = state.extra as String?;
            return SocialProfessionalProfileCategoryPage(pageName: pageName);
          },
        ),
        GoRoute(
          path: AppRoutes.socialProfessionalProfileComplete,
          name: 'socialProfessionalProfileComplete',
          builder: (context, state) {
            final pageName = state.uri.queryParameters['pageName'];
            return SocialProfessionalProfileSettingUpPage(pageName: pageName);
          },
        ),
        GoRoute(
          path: AppRoutes.socialProfessionalProfileCustomise,
          name: 'socialProfessionalProfileCustomise',
          builder: (context, state) {
            final pageName = state.uri.queryParameters['pageName'];
            return SocialProfessionalProfileCustomisePage(pageName: pageName);
          },
        ),
        GoRoute(
          path: AppRoutes.socialProfessionalProfileInviteFriends,
          name: 'socialProfessionalProfileInviteFriends',
          builder: (context, state) =>
              const SocialProfessionalProfileInviteFriendsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialProfessionalProfileNotifications,
          name: 'socialProfessionalProfileNotifications',
          builder: (context, state) =>
              const SocialProfessionalProfileNotificationsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialEarningsSummary,
          name: 'socialEarningsSummary',
          builder: (context, state) => const SocialEarningsSummaryPage(),
        ),
        GoRoute(
          path: AppRoutes.socialEarningsDetails,
          name: 'socialEarningsDetails',
          builder: (context, state) => const SocialEarningsDetailsPage(),
        ),
        GoRoute(
          path: AppRoutes.socialTransactionDetail,
          name: 'socialTransactionDetail',
          builder: (context, state) {
            final params = state.uri.queryParameters;
            return SocialTransactionDetailPage(
              transactionId: params['transactionId'] ?? '1234567890',
              brand: params['brand'] ?? 'Nike',
              brandHandle: params['brandHandle'] ?? '@nikeofficial',
              amount: params['amount'] ?? '\$50.00',
              date: params['date'] ?? 'October 16, 2025',
              time: params['time'] ?? '10:42 AM',
              confirmationNumber: params['confirmationNumber'] ?? 'ABC22XYZ456',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialAnalyticsInsights,
          name: 'socialAnalyticsInsights',
          builder: (context, state) {
            final params = state.uri.queryParameters;
            return SocialAnalyticsInsightsPage(
              postImagePath: params['postImagePath'] ?? '',
              totalRevenue: params['totalRevenue'] ?? '\$50.00',
              accountReached: params['accountReached'] ?? '2704',
              accountReachedChange: params['accountReachedChange'] ?? '+33%',
              likes: params['likes'] ?? '230',
              shares: params['shares'] ?? '230',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialSoundDetail,
          name: 'socialSoundDetail',
          builder: (context, state) {
            final params = state.uri.queryParameters;
            return SocialSoundDetailPage(
              soundTitle: params['soundTitle'],
              creatorHandle: params['creatorHandle'],
              postCount: params['postCount'] != null
                  ? int.tryParse(params['postCount']!)
                  : null,
              thumbnailPath: params['thumbnailPath'],
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialScanQr,
          name: 'socialScanQr',
          builder: (context, state) => const SocialScanQrPage(),
        ),
        // GoRoute(
        //   path: AppRoutes.socialInviteRefer,
        //   name: 'socialInviteRefer',
        //   builder: (context, state) => const SocialInviteReferPage(),
        // ),
        GoRoute(
          path: AppRoutes.socialInviteRefer,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;

            return SocialInviteReferPage(
              shareText: extra?['shareText'] ?? '',
              realPostId: extra?['realPostId'],
              thumbnailUrl: extra?['thumbnailUrl'],
              title: extra?['title'],
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialInviteSendTo,
          name: 'socialInviteSendTo',
          builder: (context, state) => const SocialInviteSendToPage(),
        ),
        GoRoute(
          path: AppRoutes.socialExplore,
          name: 'socialExplore',
          builder: (context, state) => const SocialExplorePage(),
        ),
        GoRoute(
          path: AppRoutes.exploreProductDetail,
          name: 'exploreProductDetail',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>? ?? {};
            return ExploreProductDetailPage(
              productImage: args['productImage'] as String?,
              productName: args['productName'] as String? ?? 'pepperoni pizza',
              productDescription:
                  args['productDescription'] as String? ??
                  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
              price: args['price'] as String? ?? '\$ 15.99',
              priceNote:
                  args['priceNote'] as String? ?? 'Including taxes and duties',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.restaurantProfile,
          name: 'restaurantProfile',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>? ?? {};
            return RestaurantProfilePage(
              restaurantName:
                  args['restaurantName'] as String? ?? 'Wok & Roll Chinese',
              rating: args['rating'] as double? ?? 4.8,
              distance: args['distance'] as String? ?? '1.8km',
              deliveryTime: args['deliveryTime'] as String? ?? '18 min',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.socialCart,
          name: 'socialCart',
          builder: (context, state) => const SocialCartPage(),
        ),
        GoRoute(
          path: AppRoutes.socialPaymentSelection,
          name: 'socialPaymentSelection',
          builder: (context, state) {
            final totalAmount =
                state.uri.queryParameters['totalAmount'] ?? '₹ 78,998';
            return SocialPaymentSelectionPage(totalAmount: totalAmount);
          },
        ),
        GoRoute(
          path: AppRoutes.socialPaymentSuccess,
          name: 'socialPaymentSuccess',
          builder: (context, state) => const SocialPaymentSuccessPage(),
        ),
        GoRoute(
          path: AppRoutes.socialAddCard,
          name: 'socialAddCard',
          builder: (context, state) => const SocialAddCardPage(),
        ),
        GoRoute(
          path: AppRoutes.virtualCoinRecharge,
          name: 'virtualCoinRecharge',
          builder: (context, state) => const VirtualCoinRechargePage(),
        ),
        GoRoute(
          path: AppRoutes.virtualCoinRechargeSuccess,
          name: 'virtualCoinRechargeSuccess',
          builder: (context, state) =>
              const VirtualCoinRechargeSuccessPage(),
        ),
        GoRoute(
          path: AppRoutes.proBiz,
          name: 'proBiz',
          builder: (context, state) => const ProBizPage(),
        ),
        GoRoute(
          path: AppRoutes.orders,
          name: 'orders',
          builder: (context, state) => const OrdersPage(),
        ),
        GoRoute(
          path: AppRoutes.trackOrder,
          name: 'trackOrder',
          builder: (context, state) {
            final orderIdStr = state.uri.queryParameters['orderId'];
            final orderId = orderIdStr != null ? int.tryParse(orderIdStr) : null;
            return TrackOrderPage(orderId: orderId);
          },
        ),
        GoRoute(
          path: AppRoutes.orderRefund,
          name: 'orderRefund',
          builder: (context, state) => const OrderRefundPage(),
        ),
        GoRoute(
          path: AppRoutes.orderDetail,
          name: 'orderDetail',
          builder: (context, state) => const OrderDetailPage(),
        ),
        GoRoute(
          path: AppRoutes.yourCart,
          name: 'yourCart',
          builder: (context, state) {
            final isGrocery = state.uri.queryParameters['isGrocery'] == 'true';
            final isProduct = state.uri.queryParameters['isProduct'] == 'true';
            return YourCartPage(isGrocery: isGrocery, isProduct: isProduct);
          },
        ),
        GoRoute(
          path: AppRoutes.openCart,
          name: 'open-cart',
          builder: (context, state) => const OpenCartPage(),
        ),
        GoRoute(
          path: AppRoutes.profile,
          name: 'profile',
          builder: (context, state) => const ProfilePage(),
        ),
        GoRoute(
          path: AppRoutes.helpSupport,
          name: 'helpSupport',
          builder: (context, state) => const HelpSupportPage(),
        ),
        GoRoute(
          path: AppRoutes.faq,
          name: 'faq',
          builder: (context, state) => const FaqPage(),
        ),
        GoRoute(
          path: AppRoutes.faqDetail,
          name: 'faqDetail',
          builder: (context, state) {
            final data = state.extra as FaqDetailPageData?;
            final l10n = AppLocalizations.of(context)!;
            return FaqDetailPage(
              data:
                  data ??
                  FaqDetailPageData(
                    title: l10n.faqDetailTitle,
                    items: [
                      FaqDetailItem(
                        question: l10n.faqQuestion1,
                        answer: l10n.faqAnswer1,
                      ),
                    ],
                  ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.contactSupport,
          name: 'contactSupport',
          builder: (context, state) => const ContactSupportPage(),
        ),
        GoRoute(
          path: AppRoutes.servicesContact,
          name: 'servicesContact',
          builder: (context, state) => const ServicesContactPage(),
        ),
        GoRoute(
          path: AppRoutes.chatSupport,
          name: 'chatSupport',
          builder: (context, state) => const ChatSupportPage(),
        ),
        GoRoute(
          path: AppRoutes.camera,
          name: 'camera',
          builder: (context, state) => const CameraPage(),
        ),
        GoRoute(
          path: AppRoutes.reportIssue,
          name: 'reportIssue',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final realPostId = extra?['realPostId'] as int?;
            return ReportIssuePage(realPostId: realPostId);
          },
        ),
        GoRoute(
          path: AppRoutes.paymentMethods,
          name: 'paymentMethods',
          builder: (context, state) => const PaymentMethodsPage(),
        ),
        GoRoute(
          path: AppRoutes.addCard,
          name: 'addCard',
          builder: (context, state) => const AddCardPage(),
        ),
        GoRoute(
          path: AppRoutes.ecommercePaymentSelection,
          name: 'ecommercePaymentSelection',
          builder: (context, state) {
            final totalAmount =
                state.uri.queryParameters['totalAmount'] ?? '₹ 640';
            final isGrocery = state.uri.queryParameters['isGrocery'] == 'true';
            final isProduct = state.uri.queryParameters['isProduct'] == 'true';
            final orderIdParam = state.uri.queryParameters['orderId'];
            final orderId = orderIdParam != null
                ? int.tryParse(orderIdParam)
                : null;
            return EcommercePaymentSelectionPage(
              totalAmount: totalAmount,
              isGrocery: isGrocery,
              isProduct: isProduct,
              orderId: orderId,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.ecommerceAddCard,
          name: 'ecommerceAddCard',
          builder: (context, state) => const EcommerceAddCardPage(),
        ),
        GoRoute(
          path: AppRoutes.ecommercePaymentSuccess,
          name: 'ecommercePaymentSuccess',
          builder: (context, state) {
            final isProduct = state.uri.queryParameters['isProduct'] == 'true';
            final isGrocery = state.uri.queryParameters['isGrocery'] == 'true';
            return EcommercePaymentSuccessPage(
              isProduct: isProduct,
              isGrocery: isGrocery,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.productPaymentSuccess,
          name: 'productPaymentSuccess',
          builder: (context, state) => const ProductPaymentSuccessPage(),
        ),
        GoRoute(
          path: AppRoutes.ecommerceTrackOrder,
          name: 'ecommerceTrackOrder',
          builder: (context, state) => const EcommerceTrackOrderPage(),
        ),
        GoRoute(
          path: AppRoutes.foodTruckBookings,
          name: 'foodTruckBookings',
          builder: (context, state) => const FoodTruckBookingsPage(),
        ),
        GoRoute(
          path: AppRoutes.savedAddresses,
          name: 'savedAddresses',
          builder: (context, state) => const SavedAddressesPage(),
        ),
        GoRoute(
          path: AppRoutes.addAddress,
          name: 'addAddress',
          builder: (context, state) {
            final address = state.extra as UserAddress?;
            return AddAddressPage(address: address);
          },
        ),
        GoRoute(
          path: AppRoutes.offersCoupons,
          name: 'offersCoupons',
          builder: (context, state) => const OffersCouponsPage(),
        ),
        GoRoute(
          path: AppRoutes.inviteRefer,
          name: 'inviteRefer',
          builder: (context, state) => const InviteReferPage(),
        ),
        GoRoute(
          path: AppRoutes.inviteSendTo,
          name: 'inviteSendTo',
          builder: (context, state) => const InviteSendToPage(),
        ),
        GoRoute(
          path: AppRoutes.aboutApp,
          name: 'aboutApp',
          builder: (context, state) => const AboutAppPage(),
        ),
        GoRoute(
          path: AppRoutes.favorites,
          name: 'favorites',
          builder: (context, state) => const FavoritesPage(),
        ),
        GoRoute(
          path: AppRoutes.socialNotifications,
          name: 'socialNotifications',
          builder: (context, state) => const SocialNotificationPage(),
        ),
        GoRoute(
          path: AppRoutes.profileDetail,
          name: 'profileDetail',
          builder: (context, state) {
            final profile = state.extra as ProfileDetailViewData?;
            return ProfileDetailPage(profile: profile);
          },
        ),
        GoRoute(
          path: AppRoutes.profileEdit,
          name: 'profileEdit',
          builder: (context, state) {
            final profile = state.extra as ProfileDetailViewData?;
            return ProfileEditPage(profile: profile);
          },
        ),
        GoRoute(
          path: AppRoutes.promotionDetail,
          name: 'promotionDetail',
          builder: (context, state) {
            final promotion = state.extra as Promotion?;
            return PromotionDetailPage(promotion: promotion);
          },
        ),
        GoRoute(
          path: AppRoutes.shoppingDeals,
          name: 'shoppingDeals',
          builder: (context, state) => const ShoppingDealsPage(),
        ),
        GoRoute(
          path: AppRoutes.shoppingSearch,
          name: 'shoppingSearch',
          builder: (context, state) => const ShoppingSearchPage(),
        ),
        GoRoute(
          path: AppRoutes.mobilesAccessories,
          name: 'mobilesAccessories',
          builder: (context, state) => const MobilesAccessoriesPage(),
        ),
        GoRoute(
          path: AppRoutes.shop,
          name: 'shop',
          builder: (context, state) => const ShopPage(),
        ),
        GoRoute(
          path: AppRoutes.scheduleMeeting,
          name: 'scheduleMeeting',
          builder: (context, state) => const ScheduleMeetingPage(),
        ),
        GoRoute(
          path: AppRoutes.productDetail,
          name: 'productDetail',
          builder: (context, state) => const ProductDetailPage(),
        ),
        GoRoute(
          path: AppRoutes.languageSelection,
          name: 'languageSelection',
          builder: (context, state) => const LanguageSelectionPage(),
        ),
        GoRoute(
          path: AppRoutes.chooseTheme,
          name: 'chooseTheme',
          builder: (context, state) => const ChooseAppThemePage(),
        ),
        GoRoute(
          path: AppRoutes.termsConditions,
          name: 'termsConditions',
          builder: (context, state) => const TermsConditionsPage(),
        ),
        GoRoute(
          path: AppRoutes.privacyPolicy,
          name: 'privacyPolicy',
          builder: (context, state) => const PrivacyPolicyPage(),
        ),
        GoRoute(
          path: AppRoutes.servicePrivacyPolicy,
          name: 'servicePrivacyPolicy',
          builder: (context, state) => const ServicePrivacyPolicyPage(),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          name: 'notifications',
          builder: (context, state) => const NotificationsPage(),
        ),
        GoRoute(
          path: AppRoutes.notificationSettings,
          name: 'notificationSettings',
          builder: (context, state) => const NotificationSettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.feedback,
          name: 'feedback',
          builder: (context, state) => const FeedbackPage(),
        ),
        GoRoute(
          path: AppRoutes.socialFeedback,
          name: 'socialFeedback',
          builder: (context, state) => const SocialFeedbackPage(),
        ),
        GoRoute(
          path: AppRoutes.changePassword,
          name: 'changePassword',
          builder: (context, state) => const ChangePasswordPage(),
        ),
        GoRoute(
          path: AppRoutes.changePasswordResetMethod,
          name: 'changePasswordResetMethod',
          builder: (context, state) => const ChangePasswordResetMethodPage(),
        ),
        GoRoute(
          path: AppRoutes.changePasswordOtp,
          name: 'changePasswordOtp',
          builder: (context, state) {
            final email = state.uri.queryParameters['email'] ?? '';
            final otp = state.uri.queryParameters['otp'];
            return ChangePasswordOtpPage(email: email, otp: otp);
          },
        ),
        GoRoute(
          path: AppRoutes.changePasswordNewPassword,
          name: 'changePasswordNewPassword',
          builder: (context, state) {
            final email = state.uri.queryParameters['email'] ?? '';
            return ChangePasswordNewPasswordPage(email: email);
          },
        ),
        GoRoute(
          path: AppRoutes.changePasswordSuccess,
          name: 'changePasswordSuccess',
          builder: (context, state) => const ChangePasswordSuccessPage(),
        ),
        GoRoute(
          path: AppRoutes.otpVerification,
          name: 'otpVerification',
          builder: (context, state) {
            final phoneNumber = state.uri.queryParameters['phoneNumber'];
            final email = state.uri.queryParameters['email'];
            final otp = state.uri.queryParameters['otp'];
            return OtpVerificationPage(phoneNumber: phoneNumber,email: email, otp: otp);
          },
        ),
        GoRoute(
          path: AppRoutes.home,
          name: 'home',
          builder: (context, state) => const DashboardPage(),
        ),
        GoRoute(
          path: AppRoutes.messages,
          name: 'messages',
          builder: (context, state) => const MessagesPage(),
        ),
        GoRoute(
          path: AppRoutes.messageDetail,
          name: 'messageDetail',
          builder: (context, state) {
            final contactName =
                state.uri.queryParameters['contactName'] ?? 'Burger House 🍔';
            final contactAvatar = state.uri.queryParameters['contactAvatar'];
            final isOnline = state.uri.queryParameters['isOnline'] == 'true';
            return MessageDetailPage(
              contactName: contactName,
              contactAvatar: contactAvatar ?? '',
              isOnline: isOnline,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.call,
          name: 'call',
          builder: (context, state) {
            final contactName =
                state.uri.queryParameters['contactName'] ?? 'Mahesh Pattar';
            final phoneNumber =
                state.uri.queryParameters['phoneNumber'] ?? '+1 1234567890';
            final contactAvatar = state.uri.queryParameters['contactAvatar'];
            return CallPage(
              contactName: contactName,
              phoneNumber: phoneNumber,
              contactAvatar: contactAvatar,
            );
          },
        ),
        // TODO: Add feature routes
        // ...homeServicesRoutes,
        // ...foodRoutes,
        // ...shoppingRoutes,
        // ...itServicesRoutes,
      ],
      errorBuilder: (context, state) =>
          Scaffold(body: Center(child: Text('Error: ${state.error}'))),
    );
  }
