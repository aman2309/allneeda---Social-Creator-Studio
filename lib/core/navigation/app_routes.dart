/// App route paths - centralized route definitions
class AppRoutes {
  AppRoutes._();

  // Core routes
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String interestSelection = '/interest-selection';
  static const String permissionsRequest = '/permissions';
  static const String auth = '/auth';
  static const String login = '/login';
  static const String register = '/register';
  static const String signupDob = '/signup-dob';
  static const String otpVerification = '/otp-verification';
  static const String dashboard = '/dashboard';
  static const String servicesDashboard = '/services-dashboard';
  static const String mainNavigation = '/main';
  static const String socialNavigation = '/social';
  static const String socialMessages = '/social/messages';
  static const String socialMessageDetail = '/social/messages/detail';
  static const String socialCreateGroup = '/social/messages/create-group';
  static const String socialGroupInfo = '/social/messages/group-info';
  static const String socialEditGroupInfo = '/social/messages/group-info/edit';
  static const String socialManageGroup = '/social/messages/group-info/manage';
  static const String socialGroupPermissions =
      '/social/messages/group-info/permissions';
  static const String socialGroupMembers =
      '/social/messages/group-info/members';
  static const String socialGroupMessageSearch =
      '/social/messages/group-info/search';
  static const String socialChatSettings = '/social/messages/settings';
  static const String socialChatProfileEdit =
      '/social/messages/settings/profile-edit';
  static const String socialAccountSettings =
      '/social/messages/settings/account';

  // Account Center (switching/adding linked personal/creator/partner accounts)
  static const String accountCenter = '/account-center';
  static const String accountCenterLinkExisting =
      '/account-center/link-existing';
  static const String accountCenterCreatePersonal =
      '/account-center/create-personal';
  static const String accountCenterChooseInterests =
      '/account-center/choose-interests';
  static const String socialSecurityNotifications =
      '/social/messages/settings/account/security-notifications';
  static const String socialDeactivateAccount =
      '/social/messages/settings/account/deactivate';
  static const String socialDeactivateAccountVerifyIdentity =
      '/social/messages/settings/account/deactivate/verify-identity';
  static const String socialDeactivateAccountVerifyCode =
      '/social/messages/settings/account/deactivate/verify-code';
  static const String socialDeleteAccount =
      '/social/messages/settings/account/delete';
  static const String socialDeleteAccountWarning =
      '/social/messages/settings/account/delete/warning';
  static const String socialDeleteAccountVerifyEmail =
      '/social/messages/settings/account/delete/verify-email';
  static const String socialDeleteAccountVerifyCode =
      '/social/messages/settings/account/delete/verify-code';
  static const String socialDeleteAccountConfirm =
      '/social/messages/settings/account/delete/confirm';
  static const String socialDeactivateAccountConfirm =
      '/social/messages/settings/account/deactivate/confirm';
  static const String socialChangePhoneNumber =
      '/social/messages/settings/account/change-phone-number';
  static const String socialEmailAddress =
      '/social/messages/settings/account/email-address';
  static const String socialProfilePhotoPrivacy =
      '/social/messages/settings/privacy/profile-photo';
  static const String socialChatNotificationSettings =
      '/social/messages/settings/notifications';
  static const String socialReportDetails = '/social/report-details';
  static const String socialForward = '/social/messages/forward';
  static const String socialContactInfo = '/social/contact-info';
  static const String socialBecomeCreator = '/social/become-creator';
  static const String socialNewRoom = '/social/new-room';
  static const String liveMusicRoom = '/social/live-music-room';
  static const String socialMusicRoom = '/social/music-room';
  static const String socialLiveRoomsSearch = '/social/live-rooms-search';
  static const String socialLiveStreams = '/social/live-streams';
  static const String socialLiveViewing = '/social/live-viewing';
  static const String socialLiveSummary = '/social/live-summary';

  static const String socialSearch = '/social/search';
  static const String socialFollowBuddies = '/social/follow-buddies';
  static const String socialProfileSettings = '/social/profile-settings';
  static const String socialConnectPage = '/social-connect-page';
  static const String socialQrCode = '/social/qr-code';
  static const String socialScanQrNew = '/social/scan-qr-new';

  static const String socialChangeDob = '/social/change-dob';
  static const String socialChangeDobChooseMethod =
      '/social/change-dob/choose-method';
  static const String socialChangeDobFacialAge =
      '/social/change-dob/facial-age';
  static const String socialChangeDobCamera = '/social/change-dob/camera';
  static const String socialChangeDobSuccess = '/social/change-dob/success';
  // ID and Selfies flow
  static const String socialChangeDobIdSelect = '/social/change-dob/id-select';
  static const String socialChangeDobIdFrontCapture =
      '/social/change-dob/id-front-capture';
  static const String socialChangeDobIdFrontPreview =
      '/social/change-dob/id-front-preview';
  static const String socialChangeDobIdBackCapture =
      '/social/change-dob/id-back-capture';
  static const String socialChangeDobIdBackPreview =
      '/social/change-dob/id-back-preview';
  static const String socialChangeDobIdSelfie = '/social/change-dob/id-selfie';
  static const String socialHelpFeedback = '/social/help-feedback';
  static const String socialContactUs = '/social/contact-us';
  static const String socialProfileEdit = '/social/profile-edit';
  static const String socialUserProfile = '/social/user-profile';
  static const String socialConnections = '/social/connections';
  static const String socialCreateProfile = '/social/create-profile';
  static const String socialCreate = '/social/create';
  static const String socialCreatePost = '/social/create-post';
  static const String socialCreateQuickVoteChallenge =
      '/social/create-quick-vote-challenge';
  static const String socialCreateVsChallenge = '/social/create-challenge';
  static const String createRatingChallenge = '/social/create-rating-challenge';
  static const String createOpinion = '/social/create-opinion';
  static const String createLocal = '/social/create-local';
  static const String createBusiness = '/social/create-business';
  static const String socialPostPreviewSelect = '/social/post-preview-select';
  static const String socialTextPostCompose = '/social/text-post-compose';
  static const String socialTextPostStyleSelect =
      '/social/text-post-style-select';
  static const String socialStoryView = '/social/story-view';
  static const String socialRemakeStyle = '/social/remake/style';
  static const String socialRemix = '/social/remix';
  static const String socialEmotions = '/social/emotions';
  static const String socialEmotionResult = '/social/emotions/result';
  static const String socialMoods = '/social/moods';
  static const String socialLocationSelect = '/social/location-select';
  static const String socialPostPreview = '/social/post-preview';
  static const String socialSinglePost = '/social/post';
  static const String socialPostsScroll = '/social/posts-scroll';
  static const String socialViewVotes = '/social/view-votes';
  static const String socialAudioRecord = '/social/create/audio-record';
  static const String socialArEffectPost = '/social/ar-effect-post';
  static const String socialPersonalProfileSetup =
      '/social/personal-profile-setup';
  static const String socialPersonalProfileComplete =
      '/social/personal-profile-complete';
  static const String socialPersonalProfileLoader =
      '/social/personal-profile-loader';
  static const String socialProfessionalProfileSetup =
      '/social/professional-profile-setup';
  static const String socialProfessionalProfileCategory =
      '/social/professional-profile-category';
  static const String socialProfessionalProfileComplete =
      '/social/professional-profile-complete';
  static const String socialProfessionalProfileCustomise =
      '/social/professional-profile-customise';
  static const String socialProfessionalProfileInviteFriends =
      '/social/professional-profile-invite-friends';
  static const String socialProfessionalProfileNotifications =
      '/social/professional-profile-notifications';
  static const String socialEarningsSummary = '/social/earnings-summary';
  static const String walletPage = '/walletPage';
  static const String settings = "/settings";
  static const String paymentMethodPage = "/paymentMethodPage";
  static const String bankAccounts = '/bank-accounts';
  static const String addBankAccount = '/add-bank-account';

  static const String bankCards = '/bank-cards';

  static const String addBankCard = '/add-bank-card';
  static const String paymentConnection = '/payment-connection';
  static const String addMoneySuccess = '/addMoneySuccess';
  static const String pinSetupOnboard = '/pin-setup-onboard';
  static const String createPinEnterPhoneEmail =
      '/create-pin-enter-phone-email';

  static const String createPinOtp = '/create-pin/otp';
  static const String updatePin = '/update/pin';

  static const String createPinSetup = '/create-pin/setup';

  static const String pinConfirm = '/create-pin/confirm';
  static const String referralProgram = '/social/referral-program';
  static const String referralRewards = '/referral-rewards';
  static const String referralEarningHistory = '/referral-earning-history';
  static const String referralLeaderboard = '/referral-program/leaderboard';
  static const String referralFaq = '/referral-faq';
  static const String referralHowItWorks = '/referral-how-it-works';
  static const String socialEarningsDetails = '/social/earnings-details';
  static const String socialTransactionDetail = '/social/transaction-detail';
  static const String socialAnalyticsInsights = '/social/analytics-insights';
  static const String socialInsightAnalytics = '/social/insight-analytics';
  static const String socialSoundDetail = '/social/sound/detail';
  static const String socialScanQr = '/social/scan-qr';
  static const String socialInviteSendTo = '/social/invite-refer/send-to';
  static const String socialExplore = '/social/explore';
  static const String exploreDetail = '/explore/detail';
  static const String exploreProductDetail = '/explore/product-detail';
  static const String restaurantProfile = '/restaurant-profile';
  static const String socialCart = '/social/cart';
  static const String socialPaymentSelection = '/social/payment-selection';
  static const String socialPaymentSuccess = '/social/payment-success';
  static const String socialAddCard = '/social/add-card';
  static const walletCoins = "/walletCoins";
  static const walletTransactions = "/walletTransactions";
  static const String virtualCoinRecharge = '/social/virtual-coin-recharge';
  static const String virtualCoinRechargeSuccess =
      '/social/virtual-coin-recharge-success';
  static const String home = '/';
  static const String messages = '/messages';
  static const String messageDetail = '/message-detail';
  static const String call = '/call';
  static const String proBiz = '/pro-biz';
  static const String orders = '/orders';
  static const String trackOrder = '/orders/track';
  static const String orderRefund = '/orders/refund';
  static const String orderDetail = '/orders/detail';
  static const String yourCart = '/orders/your-cart';
  static const String profile = '/profile';
  static const String promotionDetail = '/promotion-detail';
  static const String shoppingDeals = '/shopping-deals';
  static const String shoppingSearch = '/shopping-search';
  static const String mobilesAccessories = '/mobiles-accessories';
  static const String shop = '/shop';
  static const String scheduleMeeting = '/schedule-meeting';
  static const String favorites = '/favorites';
  static const String helpSupport = '/help-support';
  static const String referralContactSupport = '/referral/contact-support';
  static const String foodServices = '/stripe_payment_social-services';
  static const String foodRestaurant = '/stripe_payment_social-restaurant';
  static const String productDetail = '/product-detail';
  static const String foodTruckOccasion =
      '/stripe_payment_social-services/occasion';
  static const String foodTruckWedding =
      '/stripe_payment_social-services/wedding';
  static const String foodTruckCuisine =
      '/stripe_payment_social-services/cuisine';
  static const String foodTruckFoods = '/stripe_payment_social-services/foods';
  static const String foodTruckMenuOptions =
      '/stripe_payment_social-services/menu-options';
  static const String foodTruckGuestCount =
      '/stripe_payment_social-services/guest-count';
  static const String foodTruckVendingGuestCount =
      '/stripe_payment_social-services/vending-guest-count';
  static const String foodTruckVendingDate =
      '/stripe_payment_social-services/vending-date';
  static const String foodTruckVendingLocation =
      '/stripe_payment_social-services/vending-location';
  static const String foodTruckVendingMinimumGuarantee =
      '/stripe_payment_social-services/vending-minimum-guarantee';
  static const String foodTruckEventDetails =
      '/stripe_payment_social-services/event-details';
  static const String foodTruckOccasionTypeSelection =
      '/stripe_payment_social-services/occasion-type-selection';
  static const String foodTruckDate = '/stripe_payment_social-services/date';
  static const String foodTruckLocation =
      '/stripe_payment_social-services/location';
  static const String foodTruckBudget =
      '/stripe_payment_social-services/budget';
  static const String foodTruckContact =
      '/stripe_payment_social-services/contact';
  static const String foodTruckAddOns =
      '/stripe_payment_social-services/add-ons';
  static const String foodTruckSummary =
      '/stripe_payment_social-services/summary';
  static const String foodTruckSuccess =
      '/stripe_payment_social-services/success';
  static const String foodTruckWhatHappensNext =
      '/stripe_payment_social-services/what-happens-next';
  static const String contactSupport = '/help-support/contact';
  static const String servicesContact = '/services/contact';
  static const String chatSupport = '/help-support/chat';
  static const String camera = '/camera';
  static const String reportIssue = '/help-support/report';
  static const String faq = '/help-support/faq';
  static const String faqDetail = '/help-support/faq/detail';
  static const String aboutApp = '/help-support/about';
  static const addMoney = "/addMoney";

  static const String withdraw = "/withdraw";
  static const String withdrawReview = "/withdraw/review";
  static const String withdrawPin = "/withdraw/pin";
  static const String withdrawSuccess = "/withdraw/success";

  static const String paymentMethods = '/payment-methods';
  static const String addCard = '/payment-methods/add';
  static const String ecommercePaymentSelection =
      '/ecommerce/payment-selection';
  static const String ecommerceAddCard = '/ecommerce/add-card';
  static const String ecommercePaymentSuccess = '/ecommerce/payment-success';
  static const String productPaymentSuccess = '/product/payment-success';
  static const String ecommerceTrackOrder = '/ecommerce/track-order';
  static const String foodTruckBookings =
      '/stripe_payment_social-truck-bookings';
  static const String savedAddresses = '/saved-addresses';
  static const String addAddress = '/saved-addresses/add';
  static const String offersCoupons = '/offers-coupons';
  static const String inviteRefer = '/invite-refer';
  static const String inviteSendTo = '/invite-refer/send-to';
  static const String openCart = '/open-cart';
  static const String foodStoreDetail = '/stripe_payment_social-store-detail';
  static const String foodEventDetails = '/stripe_payment_social/event-details';
  static const String notifications = '/notifications';
  static const String socialNotifications = '/social/notifications';
  static const String systemNotificationDetail =
      '/social/notifications/system-detail';
  static const String groceryEssentials = '/grocery-essentials';
  static const String groceryStoreDetail = '/grocery-store-detail';
  static const String jobsComingSoon = '/jobs-coming-soon';
  static const String searchFood = '/search-stripe_payment_social';
  static const String foodCuisineMenu = '/stripe_payment_social-cuisine-menu';
  static const String allCategories = '/all-categories';
  static const String governmentIdSelection =
      '/stripe_payment_social-services/government-id-selection';
  static const String idCardPhoto =
      '/stripe_payment_social-services/id-card-photo';
  static const String idCardReview =
      '/stripe_payment_social-services/id-card-review';
  static const String idCardSelfie =
      '/stripe_payment_social-services/id-card-selfie';
  static const String languageSelection = '/language-selection';
  static const String chooseTheme = '/choose-theme';
  static const String termsConditions = '/terms-conditions';
  static const String changePasswordResetMethod =
      '/change-password/reset-method';
  static const String changePasswordOtp = '/change-password/otp';
  static const String changePasswordNewPassword =
      '/change-password/new-password';
  static const String changePasswordSuccess = '/change-password/reset-success';
  static const String privacyPolicy = '/privacy-policy';
  static const String notificationSettings = '/notification-settings';
  static const String feedback = '/feedback';
  static const String socialFeedback = '/social-feedback';
  static const String changePassword = '/change-password';
  static const String profileDetail = '/profile-detail';
  static const String profileEdit = '/profile-edit';
  static const String servicePrivacyPolicy = '/service-privacy-policy';
  static const String socialMap = '/social/map';
  static const String socialDownloads = '/social/downloads';
  static const String socialOfflineMediaViewer = '/social/offline-media';
  static const String allneedaStudio = '/social/allneeda-studio';
  static const String studioSettings = '/social/studio-settings';
  static const String studioCurrency = '/social/studio-currency';

  ///marketing hub
  static const String allneedaMarketingHub = '/social/allneeda-marketing-hub';
}
