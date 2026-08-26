import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/pages/allneeda_studio_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/auth_welcome_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/change_password_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/change_password_new_password_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/change_password_otp_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/change_password_reset_method_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/change_password_success_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/login_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/otp_verification_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/register_page.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/signup_dob_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/explore_product_detail_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/social_main_navigation_page.dart';
import 'package:mr_amani_customer_app/features/privacy_policy/presentation/pages/privacy_policy_page.dart';
import 'package:mr_amani_customer_app/features/privacy_policy/presentation/pages/terms_conditions_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/notification_settings_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/notifications/notifications_page.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/quick_vote/quick_vote_screen.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/pages/interest_selection_page.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/pages/permissions_request_page.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/pages/splash_page.dart';
import 'package:mr_amani_customer_app/features/account_center/presentation/pages/account_center_page.dart';
import 'package:mr_amani_customer_app/features/account_center/presentation/pages/account_center_choose_interests_page.dart';

import 'package:mr_amani_customer_app/features/user_profile/presentation/pages/add_address_page.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/pages/profile_detail_page.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/pages/profile_edit_page.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/pages/saved_addresses_page.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/pages/service_privacy_policy_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/promotions/offers_coupons_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/about_app_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/choose_app_theme_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/language_selection_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_audio_record_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_detail_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_notification_settings_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_profile_edit_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_settings_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_contact_info_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_create_group_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_group_info_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_group_management_pages.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_report_details_page.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_forward_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/explore/social_explore_page.dart';
import 'package:mr_amani_customer_app/features/live/presentation/pages/social_live_streams_page.dart';
import 'package:mr_amani_customer_app/features/live/presentation/pages/social_live_viewing_page.dart';
import 'package:mr_amani_customer_app/features/live/data/datasources/live_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/guest_invite_accept_result.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_summary_data.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/moderator_control.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/explore/social_search_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/marketing/allneeda_marketing_hub_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/notfication/social_notifications_page.dart';
import 'package:mr_amani_customer_app/features/notifications/domain/entities/system_notification.dart';
import 'package:mr_amani_customer_app/features/notifications/presentation/pages/system_notification_detail_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_analytics_insights_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_cart_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_emotion_result_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_emotions_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_follow_buddies_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_invite_send_to_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_location_select_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_downloads_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/other/social_offline_media_viewer_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_delete_account_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_delete_account_warning_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_delete_account_verify_email_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_delete_account_verify_code_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_delete_account_confirm_page.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/business/create_business_challenge.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/local/create_local_challenge.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/opinion/create_opinion.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/rating/create_rating_challenge.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/vs_challenge/create_challenge.dart';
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
import 'package:mr_amani_customer_app/features/live/presentation/pages/live_summary_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_text_post_compose_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_text_post_style_select_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_remake_style_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_remix_page.dart';
import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';
import 'package:mr_amani_customer_app/features/referral_program/controller/referral_controller.dart';
import 'package:mr_amani_customer_app/features/referral_program/controller/referral_earning_history_controller.dart';
import 'package:mr_amani_customer_app/features/referral_program/models/referral_model.dart';
import 'package:mr_amani_customer_app/features/referral_program/pages/earning_history_page.dart';
import 'package:mr_amani_customer_app/features/referral_program/pages/referral_faq_page.dart';
import 'package:mr_amani_customer_app/features/referral_program/pages/referral_how_it_works_page.dart';
import 'package:mr_amani_customer_app/features/referral_program/pages/referral_leaderboard_page.dart';
import 'package:mr_amani_customer_app/features/referral_program/pages/referral_page.dart';
import 'package:mr_amani_customer_app/features/referral_program/pages/referral_rewards_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_qr_code_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_scan_qr_page.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_posts_scroll_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_single_post_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_view_votes_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_create_profile_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_personal_profile_complete_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_personal_profile_setup_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_professional_profile_category_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_professional_profile_customise_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_professional_profile_invite_friends_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_professional_profile_notifications_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_professional_profile_setting_up_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_professional_profile_setup_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_profile_edit_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_insight_analytics_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/social_contact_us_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/social_help_feedback_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_camera_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_choose_method_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_facial_age_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_id_capture_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_id_preview_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_id_select_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_id_selfie_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_change_dob_success_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_profile_settings_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/user_profile_page.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/pages/social_connections_page.dart';
import 'package:mr_amani_customer_app/features/live/presentation/pages/live_music_room_page.dart';
import 'package:mr_amani_customer_app/features/live/presentation/pages/social_live_rooms_search_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/social_music_room_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/rooms/social_new_room_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_account_settings_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_change_phone_number_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_deactivate_account_confirm_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_deactivate_account_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_deactivate_account_verify_identity_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_deactivate_account_verify_code_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_email_address_page.dart';
import 'package:mr_amani_customer_app/features/profile_settings/presentation/pages/social_security_notifications_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/story/story_view_page.dart'
    show StoryViewPage, UserStoryGroup;
import 'package:mr_amani_customer_app/features/support/presentation/pages/camera_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/contact_support_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/faq_detail_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/faq_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/feedback_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/help_support_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/report_issue_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/social_feedback_page.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart'
    show SelectedImage, SelectedVideo;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart'
    show EffectItem;
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/story_model.dart';
import 'package:mr_amani_customer_app/features/user_addresses/domain/entities/user_address.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_pin_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/models/linked_account_model.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/add_bank_account_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/add_bank_card_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/bank_accounts_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/bank_cards_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/coin_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/create_pin_otp_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/create_pin_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/create_pin_setup_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/payment_connection_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/payment_methods_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/pin_setup_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/settings_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/update_pin_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/wallet_page.dart';
import 'package:mr_amani_customer_app/features/wallet/pages/wallet_transactions_page.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/confirm_add_money_response.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/models/confirm_withdraw_response.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/pages/add_money_page.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/pages/add_money_success_page.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/pages/withdraw_money_page.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/pages/withdraw_pin_page.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/pages/withdraw_review_page.dart';
import 'package:mr_amani_customer_app/features/wallet/payments/pages/withdraw_success_page.dart';
import 'package:mr_amani_customer_app/social_connect.dart';
import 'package:provider/provider.dart';

import '../../features/live/data/models/social_media_live_model.dart';
import '../di/injection_container.dart' as di;
import '../error/exceptions.dart';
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

  /// Resolves a shared live ID and opens its active viewer.
  static Future<void> openSharedLive(String liveId) async {
    final normalizedLiveId = liveId.trim();
    if (!DeepLinkService.shouldOpenLive(normalizedLiveId)) return;

    router.go(AppRoutes.socialNavigation);
    try {
      final liveStream = await di
          .sl<SocialMediaLiveRemoteDataSource>()
          .getSocialMediaLive(normalizedLiveId);
      if (!liveStream.status) {
        router.go(AppRoutes.socialLiveStreams);
        return;
      }

      router.push(
        AppRoutes.socialLiveViewing,
        extra: <String, dynamic>{
          'liveStream': liveStream,
          'isFollowed': liveStream.isFollowedByMe ?? false,
          'onHostOffline': () {
            if (router.canPop()) {
              router.pop();
            } else {
              router.go(AppRoutes.socialLiveStreams);
            }
          },
        },
      );
    } on ServerException catch (error) {
      debugPrint('[DEEP_LINK][LIVE_OPEN_ERROR] $error');
      if (error.statusCode == 403) {
        AppSnackbar.showWarning(
          error.message.isEmpty ? 'This live is private' : error.message,
        );
      }
      router.go(AppRoutes.socialLiveStreams);
    } catch (error) {
      debugPrint('[DEEP_LINK][LIVE_OPEN_ERROR] $error');
      router.go(AppRoutes.socialLiveStreams);
    }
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
        path: '/live/:id',
        redirect: (context, state) {
          final id = state.pathParameters['id'];
          if (id != null && id.isNotEmpty) {
            return '${AppRoutes.splash}?deepLinkLiveId=${Uri.encodeQueryComponent(id)}';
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
          final deepLinkLiveId = state.uri.queryParameters['deepLinkLiveId'];
          return SplashPage(
            initialDeepLinkPostId: deepLinkPostId,
            initialDeepLinkLiveId: deepLinkLiveId,
          );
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
          final initialDate = state.extra is DateTime
              ? state.extra as DateTime
              : null;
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
        path: AppRoutes.socialNavigation,
        name: 'socialNavigation',
        builder: (context, state) {
          final initialIndex =
              int.tryParse(state.uri.queryParameters['index'] ?? '') ?? 0;
          final shouldRefresh = state.uri.queryParameters['refresh'] == 'true';
          final dashboardTabIndex = int.tryParse(
            state.uri.queryParameters['tab'] ?? '',
          );
          final inboxInitialTab = int.tryParse(
            state.uri.queryParameters['inboxTab'] ?? '',
          );
          final inboxRefreshToken =
              state.uri.queryParameters['notificationTap'];
          final extra = state.extra;
          final openPostId = extra is Map<String, dynamic>
              ? extra['openPostId'] as int?
              : null;
          final resumePlaybackToken = state.uri.queryParameters['t'];
          return SocialMainNavigationPage(
            initialIndex: initialIndex,
            shouldRefresh: shouldRefresh,
            dashboardInitialTabIndex: dashboardTabIndex,
            inboxInitialTab: inboxInitialTab ?? 0,
            inboxRefreshToken: inboxRefreshToken,
            openPostId: openPostId,
            resumePlaybackToken: resumePlaybackToken,
          );
        },
        // This route sits alone on the root Navigator stack, so
        // NavigatorState.canPop() is false and go_router's popRoute() exits
        // the app directly without ever consulting Navigator.maybePop()
        // (the thing PopScope hooks into). onExit is the only interception
        // point go_router offers in that case: returning false here blocks
        // the exit so we can send the user back to the Home tab instead.
        onExit: (context) async {
          if (SocialMainNavigationPage.isLiveTabActive) {
            SocialMainNavigationPage.exitLiveTab?.call();
            return false;
          }
          return true;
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
            createPostExtras: createPostExtras.isEmpty
                ? null
                : createPostExtras,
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
            returnToStyleSelect: extra['returnToStyleSelect'] as bool? ?? false,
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
            initialSelectedStyleIndex: extra['selectedStyleIndex'] as int? ?? 0,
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
            initialTextOverlays: mapExtra?['textOverlays'] is List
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
        path: AppRoutes.socialCreateQuickVoteChallenge,
        name: 'socialCreateQuickVoteChallenge',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String? title = extra?['title'] as String?;
          final ChallengeType challengeType =
              extra?['challengeType'] as ChallengeType;

          print("Router Title => $title");
          print("Router ChallengeType => ${challengeType.name}");

          return QuickVoteScreen(
            title: title,
            challengeType: challengeType,
            draft: extra?['draft'] as ReelDraftModel?,
            isEdit: extra?['isEdit'] ?? false,
            reelDraftPostId: extra?['reelDraftPostId'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.socialCreateVsChallenge,
        name: 'socialCreateVsChallenge',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String? title = extra?['title'] as String?;
          final ChallengeType challengeType =
              extra?['challengeType'] as ChallengeType;

          print("Router Title => $title");
          print("Router ChallengeType => ${challengeType.name}");

          return socialCreateVsChallenge(
            title: title,
            challengeType: challengeType,
            draft: extra?['draft'] as ReelDraftModel?,
            isEdit: extra?['isEdit'] ?? false,
            reelDraftPostId: extra?['reelDraftPostId'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.createRatingChallenge,
        name: 'createRatingChallenge',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String? title = extra?['title'] as String?;
          final ChallengeType challengeType =
              extra?['challengeType'] as ChallengeType;

          print("Router Title => $title");
          print("Router ChallengeType => ${challengeType.name}");

          return CreateRatingChallenge(
            title: title,
            challengeType: challengeType,
            draft: extra?['draft'] as ReelDraftModel?,
            isEdit: extra?['isEdit'] ?? false,
            reelDraftPostId: extra?['reelDraftPostId'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.createOpinion,
        name: 'createOpinion',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String? title = extra?['title'] as String?;
          final ChallengeType challengeType =
              extra?['challengeType'] as ChallengeType;

          print("Router Title => $title");
          print("Router ChallengeType => ${challengeType.name}");

          return CreateOpinion(
            title: title,
            challengeType: challengeType,
            draft: extra?['draft'] as ReelDraftModel?,
            isEdit: extra?['isEdit'] ?? false,
            reelDraftPostId: extra?['reelDraftPostId'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.createLocal,
        name: 'createLocal',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String? title = extra?['title'] as String?;
          final ChallengeType challengeType =
              extra?['challengeType'] as ChallengeType;

          print("Router Title => $title");
          print("Router ChallengeType => ${challengeType.name}");

          return CreateLocalChallenge(
            title: title,
            challengeType: challengeType,
            draft: extra?['draft'] as ReelDraftModel?,
            isEdit: extra?['isEdit'] ?? false,
            reelDraftPostId: extra?['reelDraftPostId'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.createBusiness,
        name: 'createBusiness',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String? title = extra?['title'] as String?;
          final ChallengeType challengeType =
              extra?['challengeType'] as ChallengeType;

          print("Router Title => $title");
          print("Router ChallengeType => ${challengeType.name}");

          return CreateBusinessChallenge(
            title: title,
            challengeType: challengeType,
            draft: extra?['draft'] as ReelDraftModel?,
            isEdit: extra?['isEdit'] ?? false,
            reelDraftPostId: extra?['reelDraftPostId'],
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
        path: AppRoutes.socialRemakeStyle,
        name: 'socialRemakeStyle',
        builder: (context, state) {
          return SocialRemakeStylePage(
            remakeContext: state.extra as Map<String, dynamic>?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.socialRemix,
        name: 'socialRemix',
        builder: (context, state) {
          return SocialRemixPage(
            remakeContext: state.extra as Map<String, dynamic>?,
          );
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

          final posts = postsList.whereType<Reel>().cast<Reel>().toList();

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
          final options =
              (args?['options'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              <String>[];
          final totalVotes = args?['totalVotes'] as int? ?? 0;
          final voteSummaryRaw = args?['voteSummary'];
          Map<String, int>? voteSummary;
          if (voteSummaryRaw is Map) {
            voteSummary = voteSummaryRaw.map(
              (k, v) => MapEntry(
                k.toString(),
                (v is int) ? v : int.tryParse(v.toString()) ?? 0,
              ),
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
          final extra = state.extra;
          SocialChatDetailArgs? args;
          if (extra is SocialChatDetailArgs) {
            args = extra;
          } else if (extra is Map) {
            int? parseId(dynamic value) {
              if (value is int) return value;
              if (value is num) return value.toInt();
              return int.tryParse(value?.toString() ?? '');
            }

            final map = Map<Object?, Object?>.from(extra);
            args = SocialChatDetailArgs(
              contactName:
                  map['contactName']?.toString() ??
                  map['userName']?.toString() ??
                  map['senderName']?.toString() ??
                  'Chat',
              conversationId: parseId(
                map['conversationId'] ??
                    map['Conversation_id'] ??
                    map['conversation_id'],
              ),
              otherUserId: parseId(
                map['otherUserId'] ??
                    map['userId'] ??
                    map['senderId'] ??
                    map['sender_id'],
              ),
              avatarAsset:
                  map['avatarAsset']?.toString() ??
                  map['userAvatar']?.toString() ??
                  map['senderAvatar']?.toString(),
              isOnline:
                  map['isOnline'] == true ||
                  map['isOnline']?.toString().toLowerCase() == 'true',
              showSearchBar:
                  map['showSearchBar'] == true ||
                  map['showSearchBar']?.toString().toLowerCase() == 'true',
            );
          }
          return SocialChatDetailPage(
            contactName: args?.contactName ?? 'John Smith',
            conversationId: args?.conversationId,
            otherUserId: args?.otherUserId,
            avatarAsset: args?.avatarAsset,
            isOnline: args?.isOnline ?? true,
            showSearchBar: args?.showSearchBar ?? false,
            isGroup: args?.isGroup ?? false,
            participants: args?.participants ?? const [],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.socialCreateGroup,
        name: 'socialCreateGroup',
        builder: (context, state) {
          final extra = state.extra;
          return SocialCreateGroupPage(
            initialParticipant: extra is ChatParticipant ? extra : null,
            addMembersArgs: extra is SocialAddGroupMembersArgs ? extra : null,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.socialGroupInfo,
        name: 'socialGroupInfo',
        builder: (context, state) {
          final args = state.extra as SocialGroupInfoArgs;
          return SocialGroupInfoPage(args: args);
        },
      ),
      GoRoute(
        path: AppRoutes.socialEditGroupInfo,
        name: 'socialEditGroupInfo',
        builder: (context, state) => SocialEditGroupInfoPage(
          args: state.extra as SocialGroupManagementArgs,
        ),
      ),
      GoRoute(
        path: AppRoutes.socialManageGroup,
        name: 'socialManageGroup',
        builder: (context, state) => SocialManageGroupPage(
          args: state.extra as SocialGroupManagementArgs,
        ),
      ),
      GoRoute(
        path: AppRoutes.socialGroupPermissions,
        name: 'socialGroupPermissions',
        builder: (context, state) => SocialGroupPermissionsPage(
          args: state.extra as SocialGroupManagementArgs,
        ),
      ),
      GoRoute(
        path: AppRoutes.socialGroupMembers,
        name: 'socialGroupMembers',
        builder: (context, state) => SocialGroupMembersPage(
          args: state.extra as SocialGroupManagementArgs,
        ),
      ),
      GoRoute(
        path: AppRoutes.socialGroupMessageSearch,
        name: 'socialGroupMessageSearch',
        builder: (context, state) {
          final args = state.extra as SocialGroupManagementArgs;
          return SocialGroupMessageSearchPage(
            conversationId: args.conversationId,
            groupName: args.groupName,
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
            conversationId: args?.conversationId,
            otherUserId: args?.otherUserId,
            avatarAsset: args?.avatarAsset,
            phoneNumber: args?.phoneNumber,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.socialMessages,
        name: 'socialMessages',
        redirect: (context, state) => '${AppRoutes.socialNavigation}?index=1',
      ),
      GoRoute(
        path: AppRoutes.socialChatSettings,
        name: 'socialChatSettings',
        builder: (context, state) => const SocialChatSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.socialChatNotificationSettings,
        name: 'socialChatNotificationSettings',
        builder: (context, state) => const SocialChatNotificationSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.socialReportDetails,
        name: 'socialReportDetails',
        builder: (context, state) => const SocialReportDetailsPage(),
      ),
      GoRoute(
        path: AppRoutes.socialForward,
        name: 'socialForward',
        builder: (context, state) {
          final message = state.extra as String? ?? '';
          return SocialForwardPage(messageToForward: message);
        },
      ),
      GoRoute(
        path: AppRoutes.socialAccountSettings,
        name: 'socialAccountSettings',
        builder: (context, state) => const SocialAccountSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.accountCenter,
        name: 'accountCenter',
        builder: (context, state) => const AccountCenterPage(),
      ),
      GoRoute(
        // Reuses the standard LoginPage (phone-only, Account Center API).
        path: AppRoutes.accountCenterLinkExisting,
        name: 'accountCenterLinkExisting',
        builder: (context, state) => const LoginPage(accountCenterMode: true),
      ),
      GoRoute(
        // Reuses the standard RegisterPage (Account Center createAccount API).
        path: AppRoutes.accountCenterCreatePersonal,
        name: 'accountCenterCreatePersonal',
        builder: (context, state) =>
            const RegisterPage(accountCenterMode: true),
      ),
      GoRoute(
        path: AppRoutes.accountCenterChooseInterests,
        name: 'accountCenterChooseInterests',
        builder: (context, state) => const AccountCenterChooseInterestsPage(),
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
        path: AppRoutes.socialDeactivateAccountVerifyIdentity,
        name: 'socialDeactivateAccountVerifyIdentity',
        builder: (context, state) =>
            const SocialDeactivateAccountVerifyIdentityPage(),
      ),
      GoRoute(
        path: AppRoutes.socialDeactivateAccountVerifyCode,
        name: 'socialDeactivateAccountVerifyCode',
        builder: (context, state) {
          final extra = state.extra;
          final map = extra is Map ? extra : const {};
          return SocialDeactivateAccountVerifyCodePage(
            identityType: map['type'] as String? ?? 'phone',
            target: map['target'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.socialDeleteAccount,
        name: 'socialDeleteAccount',
        builder: (context, state) => const DeleteAccountPage(),
      ),
      GoRoute(
        path: AppRoutes.socialDeleteAccountWarning,
        name: 'socialDeleteAccountWarning',
        builder: (context, state) => SocialDeleteAccountWarningPage(
          reasonKey: state.extra as String? ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.socialDeleteAccountVerifyEmail,
        name: 'socialDeleteAccountVerifyEmail',
        builder: (context, state) => SocialDeleteAccountVerifyEmailPage(
          reasonKey: state.extra as String? ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.socialDeleteAccountVerifyCode,
        name: 'socialDeleteAccountVerifyCode',
        builder: (context, state) {
          final extra = state.extra;
          final map = extra is Map ? extra : const {};
          return SocialDeleteAccountVerifyCodePage(
            reasonKey: map['reasonKey'] as String? ?? '',
            maskedEmail: map['maskedEmail'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.socialDeleteAccountConfirm,
        name: 'socialDeleteAccountConfirm',
        builder: (context, state) => const SocialDeleteAccountConfirmPage(),
      ),
      GoRoute(
        path: AppRoutes.socialDeactivateAccountConfirm,
        name: 'socialDeactivateAccountConfirm',
        builder: (context, state) => const SocialDeactivateAccountConfirmPage(),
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
        path: AppRoutes.socialLiveViewing,
        name: 'socialLiveViewing',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return SocialLiveViewingPage(
            liveStream: args['liveStream'] as SocialMediaLiveModel,
            isFollowed: args['isFollowed'] as bool? ?? false,
            onFollowTap: args['onFollowTap'] as VoidCallback?,
            onHostOffline: args['onHostOffline'] as VoidCallback,
            invitedCohostCredentials:
                args['invitedCohostCredentials'] as GuestInviteAcceptResult?,
            moderatorControls: args['moderatorControls'] as ModeratorControl?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.socialLiveSummary,
        name: 'socialLiveSummary',
        builder: (context, state) {
          final data = state.extra as LiveSessionSummaryData;
          return LiveSummaryPage(data: data);
        },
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
        path: AppRoutes.socialQrCode,
        name: 'socialQrCode',
        builder: (context, state) {
          return const SocialQrCodePage();
        },
      ),
      GoRoute(
        path: AppRoutes.socialScanQrNew,
        name: 'socialScanQrNew',
        builder: (context, state) => const SocialScanQrPageNew(),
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
        builder: (context, state) =>
            const SocialChangeDobIdCapturePage(mode: IdCaptureMode.front),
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
        builder: (context, state) =>
            const SocialChangeDobIdCapturePage(mode: IdCaptureMode.back),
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
        path: AppRoutes.socialConnections,
        name: 'socialConnections',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? const {};
          return SocialConnectionsPage(
            userMongoId: args['userMongoId']?.toString() ?? '',
            followersCount: args['followersCount'] as int? ?? 0,
            followingCount: args['followingCount'] as int? ?? 0,
            initialTab: args['initialTab'] as int? ?? 0,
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
        path: AppRoutes.walletPage,
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: const WalletPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletPinController>(),
            child: const SettingsPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.paymentMethodPage,
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: const PaymentMethodsPage(),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.bankAccounts,
        name: 'bankAccounts',
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: const BankAccountsPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.addBankAccount,
        name: 'addBankAccount',
        builder: (context, state) {
          final LinkedAccountModel? account = state.extra is LinkedAccountModel
              ? state.extra as LinkedAccountModel
              : null;

          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: AddBankAccountPage(account: account),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.bankCards,
        name: 'bankCards',
        builder: (context, state) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: const BankCardsPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.addBankCard,
        name: 'addBankCard',
        builder: (context, state) {
          final LinkedAccountModel? account = state.extra is LinkedAccountModel
              ? state.extra as LinkedAccountModel
              : null;

          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: AddBankCardPage(account: account),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.paymentConnection,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final method = extra?['method'] as String? ?? 'paypal';

          final email = extra?['email'] as String?;

          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: PaymentConnectionPage(method: method, email: email),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.pinSetupOnboard,
        name: 'pinSetupOnboard',
        builder: (context, state) {
          return const PinSetupOnboardPage();
        },
      ),

      GoRoute(
        path: AppRoutes.createPinEnterPhoneEmail,
        name: 'createPinEnterPhoneEmail',
        builder: (context, state) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletPinController>(),
            child: CreatePinEnterPhoneEmailPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.updatePin,
        name: 'updatePin',
        builder: (context, state) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletPinController>(),
            child: UpdatePinPage(),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.createPinOtp,
        name: 'createPinOtp',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'];

          final phoneNumber = state.uri.queryParameters['phoneNumber'];
          final controller = state.extra as WalletPinController;

          return CreatePinOtpPage(
            email: email,
            phoneNumber: phoneNumber,
            controller: controller,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.createPinSetup,
        name: 'createPinSetup',
        builder: (context, state) {
          final controller = state.extra is WalletPinController
              ? state.extra as WalletPinController
              : null;

          if (controller == null) {
            return const Scaffold(
              backgroundColor: Colors.black,
              body: Center(
                child: Text(
                  'Verification session expired. Please start again.',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ChangeNotifierProvider.value(
            value: controller,
            child: const CreatePinSetupPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.referralProgram,
        name: 'referralProgram',
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<ReferralController>(),
            child: const ReferralPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.referralRewards,
        name: 'referralRewards',
        builder: (context, state) {
          final rewards = state.extra as ReferralRewardsModel?;

          return ReferralRewardsPage(rewards: rewards);
        },
      ),
      GoRoute(
        path: AppRoutes.referralEarningHistory,
        name: 'referralEarningHistory',
        builder: (context, state) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<ReferralEarningHistoryController>(),
            child: const EarningHistoryPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.referralLeaderboard,
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<ReferralController>(),
            child: const ReferralLeaderboardPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.referralFaq,
        name: 'referralFaq',
        builder: (_, __) {
          final controller = di.sl<ReferralController>();

          return ReferralFaqPage(controller: controller);
        },
      ),

      GoRoute(
        path: AppRoutes.referralHowItWorks,
        name: 'referralHowItWorks',
        builder: (context, state) {
          return const ReferralHowItWorksPage();
        },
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
        path: AppRoutes.socialInsightAnalytics,
        name: 'socialInsightAnalytics',
        builder: (context, state) => const SocialInsightAnalyticsPage(),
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
        path: AppRoutes.walletTransactions,
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: const WalletTransactionsPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.walletCoins,

        builder: (_, __) {
          final coins = __.extra as int? ?? 0;

          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: CoinPage(coins: coins),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.virtualCoinRecharge,
        name: 'virtualCoinRecharge',

        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: VirtualCoinRechargePage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.virtualCoinRechargeSuccess,
        name: 'virtualCoinRechargeSuccess',
        builder: (context, state) => const VirtualCoinRechargeSuccessPage(),
      ),

      GoRoute(
        path: AppRoutes.helpSupport,
        name: 'helpSupport',
        builder: (context, state) => const HelpSupportPage(),
      ),
      GoRoute(
        path: AppRoutes.referralContactSupport,
        name: 'referralContactSupport',
        builder: (context, state) => const ContactSupportPage(),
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
        path: AppRoutes.chatSupport,
        name: 'chatSupport',
        redirect: (context, state) => AppRoutes.helpSupport,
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
          final creatorMongoId = extra?['creatorMongoId'] as String?;
          return ReportIssuePage(
            realPostId: realPostId,
            creatorMongoId: creatorMongoId,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.addMoney,
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: const AddMoneyPage(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.addMoneySuccess,
        builder: (_, state) {
          return AddMoneySuccessPage(
            response: state.extra as ConfirmAddMoneyResponse,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.withdraw,
        builder: (_, __) {
          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: const WithdrawPage(),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.withdrawPin,
        builder: (_, state) {
          final args = state.extra as WithdrawPinArgs;

          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: WithdrawPinPage(args: args),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.withdrawReview,
        builder: (_, state) {
          final response = state.extra as ConfirmWithdrawResponse;

          return ChangeNotifierProvider(
            create: (_) => di.sl<WalletController>(),
            child: WithdrawReviewPage(response: response),
          );
        },
      ),

      // GoRoute(
      //   path: AppRoutes.withdrawSuccess,
      //   builder: (context, state) {
      //     final extra = state.extra;
      //     return WithdrawSuccessPage(
      //       response: state.extra as ConfirmWithdrawResponse,
      //     );
      //   },
      // ),
      GoRoute(
        path: AppRoutes.withdrawSuccess,
        builder: (context, state) {
          final extra = state.extra;

          if (extra is! ConfirmWithdrawResponse) {
            return const Scaffold(
              backgroundColor: Colors.black,
              body: Center(
                child: Text(
                  "Withdrawal details unavailable",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            );
          }

          return WithdrawSuccessPage(response: extra);
        },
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
        path: AppRoutes.aboutApp,
        name: 'aboutApp',
        builder: (context, state) => const AboutAppPage(),
      ),
      GoRoute(
        path: AppRoutes.socialNotifications,
        name: 'socialNotifications',
        builder: (context, state) => const SocialNotificationPage(),
      ),
      GoRoute(
        path: AppRoutes.systemNotificationDetail,
        name: 'systemNotificationDetail',
        builder: (context, state) {
          final notification =
              state.extra as SystemNotification;
          return SystemNotificationDetailPage(notification: notification);
        },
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
          final emailOtp = state.uri.queryParameters['emailOtp'];
          final accountCenterFlow =
              state.uri.queryParameters['accountCenterFlow'];
          return OtpVerificationPage(
            phoneNumber: phoneNumber,
            email: email,
            otp: otp,
            emailOtp: emailOtp,
            accountCenterFlow: accountCenterFlow,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const DashboardPage(),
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
