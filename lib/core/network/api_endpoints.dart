// API endpoint definitions

import '../constants/app_constants.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/api/v2/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String userLogin = '/auth/api/v2/auth/userLogin';
  static const String verifyOTP = 'auth/api/v2/auth/verify_otp';
  static const String sendOTP = '/api/users/sendOTP';
  static const String resendOtp = '/auth/api/v2/auth/resendOtp';

  static const String deactivateAccountInfo =
      '/auth/api/v2/auth/deactivate/info';
  static const String deactivateVerify = '/auth/api/v2/auth/deactivateVerify';
  static const String sendOtpForDeactivate =
      '/auth/api/v2/auth/sendOtpForDeactivate';
  static const String verifyOTPForDeactivate =
      '/auth/api/v2/auth/verifyOTPForDeactivate';

  static const String deleteAccountInfo =
      '/auth/api/v2/auth/deleteAccount/info';
  static const String deleteAccountSendOtp =
      '/auth/api/v2/auth/deleteAccount/sendOtp';
  static const String deleteAccountVerifyOtp =
      '/auth/api/v2/auth/deleteAccount/verifyOtp';
  static const String deleteAccountConfirm =
      '/auth/api/v2/auth/deleteAccount/confirm';

  static const String userProfile = '/user/profile';
  static const String updateProfile = '/user/profile';
  static const String createUser = '/auth/api/v2/user/create';
  static const String getUserProfileByAuth =
      '/auth/api/v2/user/getbyAuthProfile';
  static String getUserProfileById(String userId) =>
      '/auth/api/v2/user/getById/$userId';
  static const String updateUserProfile = '/auth/api/v2/user/updateProfile';
  static String updateUserProfileLegacy(int userId) =>
      '/auth/api/v2/user/update/$userId';
  static String deleteUser(String userId) => '/auth/api/v2/user/delete/$userId';
  static const String updateLocation = '/auth/api/v2/user/updateLocation';

  // Chat service (absolute URLs intentionally bypass the main API base URL).
  static String get chatConversations =>
      '${AppConstants.chatApiBaseUrl}/conversations';
  static String chatConversation(int conversationId) =>
      '$chatConversations/$conversationId';
  static String get chatOneToOne => '$chatConversations/oneToOne';
  static String get chatGroups => '$chatConversations/group';
  static String chatConversationPin(int conversationId) =>
      '${chatConversation(conversationId)}/pin';
  static String chatConversationMute(int conversationId) =>
      '${chatConversation(conversationId)}/mute';
  static String chatConversationLeave(int conversationId) =>
      '${chatConversation(conversationId)}/leave';
  static String chatConversationSettings(int conversationId) =>
      '${chatConversation(conversationId)}/settings';
  static String chatConversationMembers(int conversationId) =>
      '${chatConversation(conversationId)}/members';
  static String chatConversationMemberRole(int conversationId, int userId) =>
      '${chatConversation(conversationId)}/members/$userId/role';
  static String chatConversationTransferOwnership(int conversationId) =>
      '${chatConversation(conversationId)}/transfer-ownership';
  static String chatConversationReport(int conversationId) =>
      '${chatConversation(conversationId)}/report';
  static String chatConversationArchive(int conversationId) =>
      '${chatConversation(conversationId)}/archive';
  static String chatConversationLock(int conversationId) =>
      '${chatConversation(conversationId)}/lock';
  static String get chatConversationsRead => '$chatConversations/read';
  static String get chatConversationsBulk => '$chatConversations/bulk';
  static String get chatMessages => '${AppConstants.chatApiBaseUrl}/messages';
  static String chatMessageHistory(int conversationId) =>
      '$chatMessages/$conversationId';
  static String chatMessageSearch(int conversationId) =>
      '$chatMessages/$conversationId/search';
  static String chatMessage(int messageId) => '$chatMessages/$messageId';
  static String chatMessageDeleteForEveryone(int messageId) =>
      '${chatMessage(messageId)}/everyone';
  static String chatMessageReactions(int messageId) =>
      '${chatMessage(messageId)}/reactions';
  // static String chatMessageReactions(int messageId) =>
  //     '${chatMessage(messageId)}/reactions';
  static String chatMarkRead(int conversationId) =>
      '$chatMessages/$conversationId/read';
  static String get chatUserSearch =>
      '${AppConstants.chatApiBaseUrl}/users/search';
  static String get chatNotificationDispatch =>
      '${AppConstants.chatApiBaseUrl}/notifications/dispatch';
  static String get systemNotifications =>
      '${AppConstants.chatApiBaseUrl}/notifications';
  static String markSystemNotificationRead(String notificationId) =>
      '${AppConstants.chatApiBaseUrl}/notifications/$notificationId/read';
  static const String getAllUsersOtherThanFriends =
      '/auth/api/v2/user/getAllUsersOtherThanFriends';
  static String blockUser(String userId) => '/social/api/v2/block/$userId';
  static String unblockUser(String userId) => '/social/api/v2/unblock/$userId';
  static String hideUser(String userId) => '/social/api/v2/hide/$userId';
  static String unhideUser(String userId) => '/social/api/v2/unhide/$userId';
  static const String getBlockedUsers = '/auth/api/v2/user/getBlockedUsers';
  static const String changePassword = '/auth/api/v2/user/changePassword';
  static const String forgotPasswordMobileVerify =
      '/api/v2/user/ChangePassword/mobileVerify';
  static const String forgotPasswordOtpVerify =
      '/api/v2/user/ChangePassword/otpVerify';
  static const String forgotPasswordChangePassword =
      '/api/v2/user/ChangePassword/changePassword';
  static String getPeopleYouMayKnow(String userId) =>
      '/auth/api/v2/user/getPeopleYouMayKnow/$userId';
  static const String getAllHobbies = '/user/api/v2/Hobby/getAll';

  // =========================================================
  // Account Center
  // =========================================================
  // Note: "Login to your existing account" has no dedicated endpoint here —
  // it reuses userLogin/verify_otp above, which auto-link (and switch into)
  // the target account when the current session's Bearer token is attached.
  static const String accountCenter = '/auth/api/v2/user/accountCenter';
  static const String switchAccount = '/auth/api/v2/auth/switchAccount';
  static const String createAccount = '/auth/api/v2/auth/createAccount';
  static const String verifySignupOtp = '/auth/api/v2/auth/verifySignupOtp';
  static const String updateUserInterests = '/auth/api/v2/user/interests';

  // Search Module
  static const String searchBase = '/social/api/v2/search';
  static const String searchSuggestions = '$searchBase/suggestions';
  static const String searchRecent = '$searchBase/recent';
  static String deleteRecentSearch(int id) => '$searchRecent/$id';

  // =========================================================
  // Referral
  // =========================================================
  static const String referralRewards = 'user/api/v2/referral/rewards';

  static const String referralMyCode = 'user/api/v2/referral/my-code';
  static const String referralEarningHistory =
      'user/api/v2/referral/earning-history';

  static const String referralLeaderboard = 'user/api/v2/referral/leaderboard';

  // Referral endpoints
  static const String referralScreen = 'user/api/v2/Referral/screen';
  static String referralCode(String code) => '/api/v2/Referral/code/$code';
  static const String referralApplyCode = '/api/v2/Referral/apply-code';
  static const String referralSendInvite = '/api/v2/Referral/send-invite';

  // Order endpoints
  static const String getOrdersByAuth = '/api/v2/Order_Now/getByAuth';
  static const String getCompletedOrders = '/api/v2/Order_History/Completed';
  static const String createOrder = '/api/v2/Order_Now/create';
  static const String processPayment = '/api/v2/Order_Now/processPayment';
  static String getOrderById(int orderId) =>
      '/api/v2/Order_Now/getById/$orderId';

  // Wallet
  static const String wallet = '/payment/api/v2/payment/wallet';
  static const String walletTransactions =
      "/payment/api/v2/payment/wallet/transactions";

  static const String walletCoins = "/payment/api/v2/payment/wallet/coins";

  static const String walletCoinTransactions =
      "/payment/api/v2/payment/wallet/coins/transactions";

  /// Add Money
  static const String walletPaymentMethods =
      "/payment/api/v2/payment/wallet/payment-methods";

  static const String initiateAddMoney =
      "/payment/api/v2/payment/wallet/add-money";

  static const String confirmAddMoney =
      "/payment/api/v2/payment/wallet/add-money/confirm";

  static const String rechargeCoins =
      "/payment/api/v2/payment/wallet/coins/recharge";

  /// Withdraw Money
  static const String withdrawAccounts =
      "/payment/api/v2/payment/wallet/withdraw/accounts";

  static const String initiateWithdraw =
      "/payment/api/v2/payment/wallet/withdraw";

  static const String confirmWithdraw =
      "/payment/api/v2/payment/wallet/withdraw/confirm";

  static const String walletPaymentMethodsSummary =
      "/payment/api/v2/payment/wallet/linked-accounts/summary";

  static const String linkedAccounts =
      "/payment/api/v2/payment/wallet/linked-accounts";

  static String linkedAccountById(int id) =>
      "/payment/api/v2/payment/wallet/linked-accounts/$id";

  static String linkedAccountSetDefault(int id) =>
      "/payment/api/v2/payment/wallet/linked-accounts/$id/default";

  // =========================================================
  // WALLET PAYMENT METHOD CONNECT / DISCONNECT
  // =========================================================

  static const String paypalMethod = "paypal";

  static const String applePayMethod = "apple_pay";

  static const String googlePayMethod = "google_pay";
  static String paymentMethodConnect(String method) =>
      "/payment/api/v2/payment/wallet/linked-accounts/$method/connect";

  // =========================================================
  // WALLET PIN
  // =========================================================

  static const String walletPinStatus =
      "/payment/api/v2/payment/wallet/pin/status";

  static const String walletPinOtpSend =
      "/payment/api/v2/payment/wallet/pin/otp/send";

  static const String walletPinOtpVerify =
      "/payment/api/v2/payment/wallet/pin/otp/verify";

  static const String walletPinCreate =
      "/payment/api/v2/payment/wallet/pin/create";
  static const String walletPinUpdate =
      "payment//api/v2/payment/wallet/pin/update";

  // Payment Methods endpoints
  static const String getPaymentMethodsByAuth =
      '/api/v2/payment_method/getByAuth';

  // Stripe Payment endpoints
  static const String createStripePaymentIntent =
      '/payment/api/v2/payment/stripe/create-payment-intent';
  static const String confirmStripePaymentIntent =
      '/payment/api/v2/payment/stripe/confirm-payment-intent';

  // Privacy Policy endpoints
  static const String privacyPolicies = '/user/api/v2/Privacy_Policy/getAll';

  // FAQ endpoints
  static const String faqs = 'social/api/v2/faq/getAll';

  // Referral FAQ
  static const String referralFaqScreen = 'user/api/v2/faq/screen';

  // Contact Us endpoints
  static const String contactUs = 'user/api/v2/ContactUs/getAll';

  // About App endpoints
  static const String aboutApps = '/api/v2/Help_Support_AboutApp/getAll';

  // Report Issue endpoints
  static const String reportIssue = '/api/ReportAnIssue/create';

  // File upload endpoints
  static const String uploadFile = 'auth/api/v2/upload/loadfile';

  // User QR Code endpoints
  // static String getUserQrCodeImage(int userId) =>
  //     '/api/v2/user/qrcode/$userId/image';
  static String getUserQrCodeImage(int userId) => 'auth/api/v2/user/qrcode/me';
  static const String scanUserQrCode = '/api/v2/user/scan';

  // Social / Reel endpoints
  static const String getAllBusinessTags = '/social/api/v2/BusinessTag/getAll';
  static const String createReel = '/social/api/v2/Reel/create';
  static const String createReShareReel =
      '/social/api/v2/Reel/createReShareReel';
  static const String getAllReels = '/social/api/v2/Reel/getAll';
  static const String getAllExploreReels =
      '/social/api/v2/Reel/getAllExploreReels';
  static const String getReelsByAuth = '/social/api/v2/Reel/getByAuth';

  static const String getLocalReelsByAuth =
      '/social/api/v2/Reel/getLocalByAuth';
  static const String getGlobalReelsByAuth =
      '/social/api/v2/Reel/getGlobalByAuth';
  static const String searchHomeData = '/social/api/v2/Reel/searchHomeData';
  static const String getSavedReelsByAuth =
      '/social/api/v2/Reel/getSavedReelsByAuth';
  static String reportReel(int realPostId) =>
      'social/api/v2/Reel/report/$realPostId';

  static String getReelById(int realPostId) =>
      '/social/api/v2/Reel/getById/$realPostId';

  static const String createReelView = '/social/api/v2/reelView/create';

  /// Same endpoint as [getReelById]; accepts numeric `Real_Post_id` or Mongo `_id`.
  static String getReelByIdentifier(String reelId) =>
      '/social/api/v2/Reel/getById/$reelId';

  static String updateReel(String id) => '/social/api/v2/Reel/update/$id';
  static String deleteReel(String id) => '/social/api/v2/Reel/delete/$id';
  static String markNotInterestedPost(int realPostId) =>
      '/social/api/v2/Reel/markNotInterestedPost/$realPostId';
  static String saveOrUnsaveUserPost(int realPostId) =>
      '/social/api/v2/Reel/unSavedAndSavedUserPost/$realPostId';
  static const String createReelLike = '/social/api/v2/reelLike/create';
  static String deleteReelLike(int realPostId) =>
      '/social/api/v2/reelLike/delete/$realPostId';
  static const String createReelShare = '/social/api/v2/reelShare/create';
  static const String createReelReport = '/social/api/v2/reelReports/create';
  static String getReelReportById(int reelReportsId) =>
      '/social/api/v2/reelReports/getById/$reelReportsId';
  static const String createReelWhyPost = '/social/api/v2/reelWhyPost/create';
  static String createPostToPromote(int reelId) =>
      '/social/api/v2/Reel/createPostToPromote/$reelId';
  static const String createReelVote = '/social/api/v2/reelVote/create';
  static String giveReelDiamondCountLike(int realPostId) =>
      '/social/api/v2/Reel/giveReelDiamondCountLike/$realPostId';
  static String giveReelRoseCountLike(int realPostId) =>
      '/social/api/v2/Reel/giveReelRoseCountLike/$realPostId';
  static String giveVirtualCoinToReel(int reelId) =>
      '/social/api/v2/Reel/giveVirtualCoinToReel/$reelId';

  /// Reel Analytics
  static String getReelAnalytics(int realPostId, int period) =>
      '/social/api/v2/reel/getAnalytics/$realPostId?period=$period';

  // Gift Cards / Virtual Coins
  static const String getAllGiftCardsVirtualCoin =
      'user/api/v2/GiftCardsVirtualCoin/getAll';
  static const String getAllGiftCardsRechargeCoin =
      'user/api/v2/GiftCardRechargeCoin/getAll';

  static const String createStory = '/social/api/v2/Story/create';
  static const String getStoriesByAuth = '/social/api/v2/Story/getByAuth';
  static const String getAllStories = '/social/api/v2/Story/getAll';
  static String deleteStory(String id) => '/social/api/v2/Story/delete/$id';

  static const String getAllReelComments = '/social/api/v2/reelComment/getAll';
  static String getReelCommentsByReelId(int reelId) =>
      '/social/api/v2/reelComment/getByReelId/$reelId';
  static String getReelCommentById(String id) =>
      '/social/api/v2/reelComment/getById/$id';
  static String getRepliesByCommentId(int commentId) =>
      '/social/api/v2/reelComment/getByCommentId/$commentId';
  static const String createReelComment = '/social/api/v2/reelComment/create';
  static String likeReelComment(int realPostCommentId) =>
      '/social/api/v2/reelComment/giveLikeOnComment/$realPostCommentId';
  static String dislikeReelComment(int realPostCommentId) =>
      '/social/api/v2/reelComment/giveDisLikeOnComment/$realPostCommentId';

  static const String getAllRoomCategories = '/api/v2/Room_Categories/getAll';
  static String getAllRoomSubCategories(int roomCategoriesId) =>
      '/api/v2/Room_Categories/getAllRoomSubCategories?Room_Categories_id=$roomCategoriesId';

  // Social / Rooms endpoints
  static String getRoomsByCategoryId(int categoryId) =>
      '/api/v2/Rooms/getByRoomCategoryId/$categoryId';
  static const String getRoomsByAuth = 'user/api/v2/Rooms/getByAuth';
  static const String getAllRooms = 'user/api/v2/Rooms/getAll';
  static const String createRoom = 'user/api/v2/Rooms/create';

  // Social / Room Join endpoints
  static const String createRoomJoin = '/api/v2/Room_Join/create';

  // Influencer endpoints
  static const String createInfluencer = '/api/v2/Influencer/create';

  // Social Profile endpoints
  // static const String createProfile = '/api/v2/ProfilePage/create';
  // static const String getAllProfilePages = '/api/v2/ProfilePage/getAll';
  static const String createProfile = '/social/api/v2/ProfilePage/create';
  static const String getAllProfilePages = '/social/api/v2/ProfilePage/getAll';

  static const String getFriendRequestsByAuth =
      '/social/api/v2/friendRequest/getByAuth';
  static const String sendFriendRequest =
      '/social/api/v2/friendRequest/sendFriendRequest';
  static String acceptFriendRequest(String id) =>
      '/social/api/v2/friendRequest/accept/$id';
  static String rejectFriendRequest(String id) =>
      '/social/api/v2/friendRequest/reject/$id';
  static const String getAllFriends = '/auth/api/v2/user/getAllFriends';
  // static String removeFriend(String userId) =>
  //     '/api/v2/friendRequest/remove/$userId';
  static String removeFriend(String userId) =>
      'social/api/v2/friendRequest/delete/$userId';

  static String followUser(String userId) => '/social/api/v2/follow/$userId';
  static String unfollowUser(String userId) =>
      '/social/api/v2/unfollow/$userId';
  static String followers(String userMongoId) =>
      '/social/api/v2/follow/$userMongoId/followers';
  static String following(String userMongoId) =>
      '/social/api/v2/follow/$userMongoId/following';
  static const String suggestedUsers = '/social/api/v2/follow/suggested';

  /// Get audience list by Live Mongo Id
  static String getLiveAudience(String liveMongoId) =>
      '/social/api/v2/SocialMedia_Live/audience/$liveMongoId';

  /// Remove user from live
  static String removeLiveAudience(String liveMongoId) =>
      '/social/api/v2/SocialMedia_Live/removeUser/$liveMongoId';

  /// Get Live Audience Count
  static String getLiveStats(String liveId) =>
      '/social/api/v2/SocialMedia_Live/stats/$liveId';

  // Favorites endpoints
  static const String createFavorite = '/api/v2/MyFavorites/create';
  static const String getFavoritesByAuth = '/api/v2/myFavorites/getByAuth';
  static String deleteFavorite(String favoriteId) =>
      '/api/v2/myFavorites/delete/$favoriteId';

  // Help Feedback endpoints
  static const String createHelpFeedback = '/api/v2/Help_Feedback/create';

  // Profile Settings endpoints
  static const String createProfileSetting = '/api/v2/Profile_setting/create';
  static const String getProfileSettingByAuth =
      '/api/v2/Profile_setting/getByAuth';
  static String updateProfileSetting(int userId) =>
      '/api/v2/Profile_setting/update/$userId';

  // Notification endpoints
  static const String getNotificationsByAuth =
      'user/api/v2/Notification/getByAuth';
  static String deleteNotification(int notificationId) =>
      '/user/api/v2/Notification/delete/$notificationId';
  static String updateNotification(int notificationId) =>
      '/user/api/v2/Notification/update/$notificationId';

  // Firebase Cloud Messaging token lifecycle (user-service via API gateway).
  static String get registerFirebaseToken => AppConstants.useServerApi
      ? 'user/api/v2/firebase/register-token'
      : '${AppConstants.localUserOrigin}/api/v2/firebase/register-token';
  static String get unregisterFirebaseToken => AppConstants.useServerApi
      ? 'user/api/v2/firebase/unregister-token'
      : '${AppConstants.localUserOrigin}/api/v2/firebase/unregister-token';

  // User Addresses endpoints
  static const String getUserAddressesByAuth = '/api/v2/User_Address/getByAuth';
  static const String createUserAddress = '/api/v2/User_Address/create';
  static String updateUserAddress(int addressId) =>
      '/api/v2/User_Address/update/$addressId';
  static String deleteUserAddress(int addressId) =>
      '/api/v2/User_Address/delete/$addressId';

  // ID Verification endpoints
  static const String addIdVerification = '/api/v2/user/addIdVerification';

  // Dashboard Services endpoints
  static const String services = '/api/v2/services/getAll';

  static const String generateAgoraToken =
      '/social/api/v2/Agora/generateAccessToken';
  static const String generateBroadcastToken =
      '/social/api/v2/Agora/generateBroadcastToken';
  static const String startMediaPush = '/social/api/v2/Agora/startMediaPush';
  static const String stopMediaPush = '/social/api/v2/Agora/stopMediaPush';

  // Social Media Live endpoints
  static const String createSocialMediaLive =
      '/social/api/v2/SocialMedia_Live/create';
  static const String createLiveLike =
      '/social/api/v2/SocialMedia_Live_Like/create';
  static const String createLiveComment =
      '/social/api/v2/SocialMedia_Live_Comment/create';
  static String liveAnnouncement(String liveId) =>
      '/social/api/v2/SocialMedia_Live/announcement/$liveId';
  static const String getAllSocialMediaLives =
      '/social/api/v2/SocialMedia_Live/getAll';
  static String getSocialMediaLiveById(int liveId) =>
      '/social/api/v2/SocialMedia_Live/getById/$liveId';
  static String getSocialMediaLiveSummary(dynamic liveId) =>
      '/social/api/v2/SocialMedia_Live/summary/$liveId';

  static String shareSocialMediaLive(String liveId) =>
      '/social/api/v2/SocialMedia_Live/share/$liveId';

  static String getHighlightedLives(String userId) =>
      '/social/api/v2/SocialMedia_Live/highlights/$userId';

  static const String getSavedLivesByAuth =
      '/social/api/v2/SocialMedia_Live/getSavedByAuth';

  static String saveSocialMediaLive(String liveId) =>
      '/social/api/v2/SocialMedia_Live/save/$liveId';

  static String highlightSocialMediaLive(String liveId) =>
      '/social/api/v2/SocialMedia_Live/highlight/$liveId';

  static String deleteSocialMediaLive(int liveId) =>
      '/social/api/v2/SocialMedia_Live/delete/$liveId';

  /// Delete live by MongoDB ObjectId
  static String deleteSocialMediaLiveByMongoId(String mongoId) =>
      '/social/api/v2/SocialMedia_Live/delete/$mongoId';

  static String getAllLiveComments(int liveId) =>
      '/social/api/v2/SocialMedia_Live_Comment/getAll?sortBy=created_at&SocialMedia_Live_id=$liveId';

  static String inviteLiveGuests(String liveId) =>
      '/social/api/v2/SocialMedia_Live/guests/invite/$liveId';

  static String acceptLiveGuestInvite(String liveId) =>
      '/social/api/v2/SocialMedia_Live/guests/invite/accept/$liveId';

  static String declineLiveGuestInvite(String liveId) =>
      '/social/api/v2/SocialMedia_Live/guests/invite/decline/$liveId';

  /// Host-only. Updates the guest-limit setting without re-sending invites.
  static String updateGuestLimit(String liveId) =>
      '/social/api/v2/SocialMedia_Live/$liveId/guest-limit';

  /// liveId: MongoDB ObjectId (24 hex chars) - API expects Mongo _id in path
  static String addUserToSocialMediaLive(String liveMongoId) =>
      '/social/api/v2/SocialMedia_Live/addUser/$liveMongoId';

  /// Remove viewer from live - mongoId is SocialMedia_Live _id, body: { "userId": "mongo_id" }
  static String removeUserFromSocialMediaLive(String liveMongoId) =>
      '/social/api/v2/SocialMedia_Live/removeUser/$liveMongoId';

  /// Accept live invitation - mongoId is SocialMedia_Live _id
  static String acceptSocialMediaLiveUser(String mongoId) =>
      '/social/api/v2/SocialMedia_Live/acceptUser/$mongoId';

  /// Reject live invitation - mongoId is SocialMedia_Live _id
  static String rejectSocialMediaLiveUser(String mongoId) =>
      '/social/api/v2/SocialMedia_Live/rejectUser/$mongoId';

  /// Get live by MongoDB ObjectId (for getById with Mongo _id)
  static String getSocialMediaLiveByMongoId(String mongoId) =>
      '/social/api/v2/SocialMedia_Live/getById/$mongoId';

  /// Download recording after host ends live (MongoDB _id). Call after DELETE.
  static String downloadSocialMediaLive(String mongoId) =>
      '/social/api/v2/SocialMedia_Live/download/$mongoId';

  /// Give virtual coin to live stream (for live audience sending gifts)
  static String giveVirtualCoinToSocialMediaLive(int socialMediaLiveId) =>
      '/social/api/v2/SocialMedia_Live/giveVirtualCoin/$socialMediaLiveId';

  static String sendLiveGift(String liveId) =>
      "/social/api/v2/LiveGift/send/$liveId";

  // ===============================
  // LIVE GUESTS
  // ===============================

  static String getInviteGuestList(String liveId) =>
      "/social/api/v2/SocialMedia_Live/guests/friends/$liveId";

  static String inviteGuests(String liveId) =>
      "/social/api/v2/SocialMedia_Live/guests/invite/$liveId";

  static String getGuestRequests(String liveId) =>
      "/social/api/v2/SocialMedia_Live/requests/$liveId";

  static String requestToJoinLive(String liveId) =>
      "/social/api/v2/SocialMedia_Live/guests/request/$liveId";

  static String getCoHostToken(String liveId) =>
      "/social/api/v2/SocialMedia_Live/cohost-token/$liveId";

  static String acceptGuestRequest(String liveId) =>
      "/social/api/v2/SocialMedia_Live/acceptUser/$liveId";

  static String rejectGuestRequest(String liveId) =>
      "/social/api/v2/SocialMedia_Live/rejectUser/$liveId";

  // ===============================
  // LIVE MODERATORS
  // ===============================

  static String getModerators(String liveId, {String? search}) {
    if (search != null && search.trim().isNotEmpty) {
      return "/social/api/v2/SocialMedia_Live/moderators/$liveId?search=$search";
    }

    return "/social/api/v2/SocialMedia_Live/moderators/$liveId";
  }

  static String inviteModerator(String liveId) =>
      "/social/api/v2/SocialMedia_Live/moderators/invite/$liveId";

  static String acceptModeratorInvite(String liveId) =>
      "/social/api/v2/SocialMedia_Live/moderators/accept/$liveId";

  static String declineModeratorInvite(String liveId) =>
      "/social/api/v2/SocialMedia_Live/moderators/decline/$liveId";

  static String removeModerator(String liveId) =>
      "/social/api/v2/SocialMedia_Live/moderators/$liveId";

  static String moderatorControls(String liveId, String userId) =>
      "/social/api/v2/SocialMedia_Live/moderators/controls/$liveId/$userId";

  static String moderatorControlsList(String liveId) =>
      "/social/api/v2/SocialMedia_Live/moderators/controls/list/$liveId";

  /// ===============================
  /// LIVE SETTINGS
  /// ===============================

  static String updateLiveCommentSettings(String liveId) =>
      "/social/api/v2/SocialMedia_Live/commentSettings/$liveId";

  //================ LIVE GIFT GOAL =================//

  static const String getAllLiveGifts = "social/api/v2/LiveGift/getAll";

  static String createLiveGoal(String liveId) =>
      "/social/api/v2/LiveGift/goal/$liveId";

  static String getLiveGoal(String liveId) =>
      "/social/api/v2/LiveGift/goal/$liveId";

  static String updateLiveGoal(String liveId) =>
      "/social/api/v2/LiveGift/goal/$liveId";

  static String deleteLiveGoal(String liveId) =>
      "social/api/v2/LiveGift/goal/$liveId";

  // Twilio SMS endpoints
  static const String sendTwilioSMS = 'auth/api/v2/twilio/send-sms';

  // Reel Draft endpoints
  static const String createReelDraft = '/social/api/v2/ReelDraft/create';
  static const String getReelDraftsByAuth =
      '/social/api/v2/ReelDraft/getByAuth';
  static String deleteReelDraft(int reelDraftPostId) =>
      '/social/api/v2/ReelDraft/delete/$reelDraftPostId';
  static String updateReelDraft(int reelDraftPostId) =>
      '/social/api/v2/ReelDraft/update/$reelDraftPostId';

  // Payout endpoints
  // static const String createPayout = '/api/v2/PayoutApi/create';

  static const String createPayout = 'user/api/v2/PayoutApi/create';

  // Slider endpoints (onboarding)
  static const String getAllSliders = '/api/v2/SliderApi/getAll';

  // AR endpoints
  static const String getArCategories = 'social/api/v2/arCategorys/getAll';
  static String getArObjectsByCategory(int categoryId) =>
      'social/api/v2/ar/getAll?page=1&limit=10&ar_Categorys_id=$categoryId';
  static const String getAllArObjects = 'social/api/v2/ar/getAll';

  // Cross-posting (X, YouTube, etc.) — full URLs follow [AppConstants.baseUrl]
  static String get crossPostingSocialBase =>
      '${AppConstants.normalizedBaseUrl}/api/cross-posting/api/social';
  static String get crossPostingConnections =>
      '$crossPostingSocialBase/connections';

  /// `DELETE .../social/connections/:connectionId` — remove a linked platform.
  static String crossPostingConnectionById(String connectionId) =>
      '$crossPostingConnections/$connectionId';
  static String get crossPostingConnectX => '$crossPostingSocialBase/connect/x';
  static String get crossPostingConnectYoutube =>
      '$crossPostingSocialBase/connect/youtube';
  static String get crossPostingConnectTiktok =>
      '$crossPostingSocialBase/connect/tiktok';
  static String get crossPostingPublish => '$crossPostingSocialBase/publish';

  /// Legacy main-API YouTube OAuth (v2 crossPosting).
  static String get crossPostingV2GenerateYoutubeAuthUrl =>
      '${AppConstants.normalizedBaseUrl}/api/api/v2/crossPosting/generateYoutubeAuthUrl';
  static String get crossPostingV2VerifyYoutubeToken =>
      '${AppConstants.normalizedBaseUrl}/api/api/v2/crossPosting/verifyYoutubeToken';

  /// X / Twitter OAuth (v2 crossPosting).
  static String get crossPostingV2GenerateTwitterAuthUrl =>
      '${AppConstants.normalizedBaseUrl}/api/api/v2/crossPosting/generateTwitterAuthUrl';
  static String get crossPostingV2VerifyTwitterToken =>
      '${AppConstants.normalizedBaseUrl}/api/api/v2/crossPosting/verifyTwitterToken';

  /// TikTok OAuth + publish (v2 crossPosting, bundle.social on backend).
  static String get crossPostingV2GenerateTiktokAuthUrl =>
      '${AppConstants.normalizedBaseUrl}/api/api/v2/crossPosting/generateTiktokAuthUrl';
  static String get crossPostingV2VerifyTiktokToken =>
      '${AppConstants.normalizedBaseUrl}/api/api/v2/crossPosting/verifyTiktokToken';
  static String get crossPostingV2PostToTiktok =>
      '${AppConstants.normalizedBaseUrl}/api/api/v2/crossPosting/postToTiktok';

  /// Default TikTok options for bundle.social publish / Reel `shareTo`.
  static Map<String, dynamic> defaultTiktokOptions() => {
    'type': 'VIDEO',
    'privacy': 'PUBLIC_TO_EVERYONE',
    'disableComments': false,
    'disableDuet': false,
    'disableStitch': false,
    'uploadToDraft': false,
    'autoAddMusic': false,
  };

  /// Parses `GET generateTiktokAuthUrl` / `generateYoutubeAuthUrl` (`authUrl`, `data.authUrl`).
  static String? parseTiktokOAuthAuthUrl(dynamic body) =>
      parseYoutubeOAuthAuthUrl(body);

  /// Parses `GET generateYoutubeAuthUrl` body (`data.authUrl`, `message.authUrl`).
  static String? parseYoutubeOAuthAuthUrl(dynamic body) {
    if (body == null || body is! Map) return null;
    final map = Map<String, dynamic>.from(body);
    for (final key in ['data', 'message']) {
      final nested = map[key];
      if (nested is Map) {
        final url = nested['authUrl']?.toString();
        if (url != null && url.isNotEmpty) return url;
      }
    }
    final direct = map['authUrl']?.toString();
    if (direct != null && direct.isNotEmpty) return direct;
    return null;
  }

  /// Parsed fields from `POST verifyYoutubeToken` (supports nested channel objects).
  static YoutubeVerifyResult? parseYoutubeVerifyResponse(dynamic body) {
    if (body == null || body is! Map) return null;

    String? externalUserId;
    String? accountName;
    String? accessToken;
    String? refreshToken;

    void absorbChannelMap(Map<dynamic, dynamic> channel) {
      externalUserId ??=
          channel['id']?.toString() ??
          channel['channelId']?.toString() ??
          channel['youtubeChannelId']?.toString();
      final snippet = channel['snippet'];
      if (snippet is Map) {
        accountName ??= snippet['title']?.toString();
      }
      accountName ??=
          channel['title']?.toString() ??
          channel['name']?.toString() ??
          channel['channelTitle']?.toString();
    }

    void walk(dynamic node, {String? parentKey}) {
      if (node is Map) {
        final map = Map<dynamic, dynamic>.from(node);
        final parent = parentKey?.toLowerCase();

        if (map['channel'] is Map) {
          absorbChannelMap(Map<dynamic, dynamic>.from(map['channel'] as Map));
        }
        if (parent == 'channel' || parent == 'snippet' || parent == 'items') {
          absorbChannelMap(map);
        }

        for (final entry in map.entries) {
          final key = entry.key.toString();
          final lower = key.toLowerCase();
          final value = entry.value;

          if (value is String && value.isNotEmpty) {
            switch (lower) {
              case 'externaluserid':
              case 'channelid':
              case 'youtubechannelid':
                externalUserId ??= value;
              case 'accountname':
              case 'channelname':
              case 'channeltitle':
                accountName ??= value;
              case 'accesstoken':
              case 'access_token':
                accessToken ??= value;
              case 'refreshtoken':
              case 'refresh_token':
                refreshToken ??= value;
              case 'id':
                if (parent == 'channel' ||
                    (value.startsWith('UC') && value.length >= 20)) {
                  externalUserId ??= value;
                }
              case 'title':
              case 'name':
                if (parent == 'channel' || parent == 'snippet') {
                  accountName ??= value;
                }
            }
          }

          if (value is Map || value is List) {
            walk(value, parentKey: key);
          }
        }
      } else if (node is List) {
        for (final item in node) {
          walk(item);
        }
      }
    }

    walk(body);

    if (externalUserId == null &&
        accountName == null &&
        accessToken == null &&
        refreshToken == null) {
      return null;
    }

    return YoutubeVerifyResult(
      externalUserId: externalUserId,
      accountName: accountName,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  /// Parsed fields from `POST verifyTwitterToken` (user id, username, tokens).
  static TwitterVerifyResult? parseTwitterVerifyResponse(dynamic body) {
    if (body == null || body is! Map) return null;

    String? externalUserId;
    String? accountName;
    String? accessToken;
    String? refreshToken;

    void absorbUserMap(Map<dynamic, dynamic> user) {
      externalUserId ??= user['id']?.toString();
      accountName ??=
          user['username']?.toString() ??
          user['name']?.toString() ??
          user['screen_name']?.toString();
    }

    void walk(dynamic node, {String? parentKey}) {
      if (node is Map) {
        final map = Map<dynamic, dynamic>.from(node);
        final parent = parentKey?.toLowerCase();

        if (parent == 'data' || parent == 'user') {
          absorbUserMap(map);
        }

        for (final entry in map.entries) {
          final key = entry.key.toString();
          final lower = key.toLowerCase();
          final value = entry.value;

          if (value is String && value.isNotEmpty) {
            switch (lower) {
              case 'externaluserid':
              case 'twitteruserid':
                externalUserId ??= value;
              case 'accountname':
              case 'username':
              case 'screen_name':
                accountName ??= value;
              case 'accesstoken':
              case 'access_token':
                accessToken ??= value;
              case 'refreshtoken':
              case 'refresh_token':
                refreshToken ??= value;
              case 'id':
                if (parent == 'data' || parent == 'user') {
                  externalUserId ??= value;
                }
              case 'name':
                if (parent == 'data' || parent == 'user') {
                  accountName ??= value;
                }
            }
          }

          if (value is Map || value is List) {
            walk(value, parentKey: key);
          }
        }
      } else if (node is List) {
        for (final item in node) {
          walk(item);
        }
      }
    }

    walk(body);

    if (externalUserId == null &&
        accountName == null &&
        accessToken == null &&
        refreshToken == null) {
      return null;
    }

    return TwitterVerifyResult(
      externalUserId: externalUserId,
      accountName: accountName,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  /// Parsed fields from `POST verifyTiktokToken`.
  static TiktokVerifyResult? parseTiktokVerifyResponse(dynamic body) {
    if (body == null || body is! Map) return null;

    String? openId;
    String? accessToken;
    String? refreshToken;
    String? scope;

    void absorbTokenMap(Map<dynamic, dynamic> map) {
      openId ??= map['open_id']?.toString() ?? map['openId']?.toString();
      accessToken ??=
          map['access_token']?.toString() ?? map['accessToken']?.toString();
      refreshToken ??=
          map['refresh_token']?.toString() ?? map['refreshToken']?.toString();
      scope ??= map['scope']?.toString();
    }

    final data = body['data'];
    if (data is Map) {
      absorbTokenMap(Map<dynamic, dynamic>.from(data));
    }

    void walk(dynamic node, {String? parentKey}) {
      if (node is Map) {
        final map = Map<dynamic, dynamic>.from(node);
        if (parentKey == 'data') {
          absorbTokenMap(map);
        }
        for (final entry in map.entries) {
          final key = entry.key.toString();
          final lower = key.toLowerCase();
          final value = entry.value;
          if (value is String && value.isNotEmpty) {
            switch (lower) {
              case 'open_id':
              case 'openid':
                openId ??= value;
              case 'access_token':
              case 'accesstoken':
                accessToken ??= value;
              case 'refresh_token':
              case 'refreshtoken':
                refreshToken ??= value;
              case 'scope':
                scope ??= value;
            }
          }
          if (value is Map || value is List) {
            walk(value, parentKey: key);
          }
        }
      } else if (node is List) {
        for (final item in node) {
          walk(item);
        }
      }
    }

    walk(body);

    if (openId == null && accessToken == null && refreshToken == null) {
      return null;
    }

    return TiktokVerifyResult(
      openId: openId,
      accessToken: accessToken,
      refreshToken: refreshToken,
      scope: scope,
    );
  }

  /// Normalizes connection platform ids (`twitter` → `x`).
  static String normalizeCrossPostingPlatformId(String? platform) {
    final p = platform?.toLowerCase().trim() ?? '';
    if (p == 'twitter') return 'x';
    return p;
  }

  /// Connection `_id` from `POST .../social/connections`.
  static String? parseSavedConnectionId(dynamic body) {
    if (body == null || body is! Map) return null;
    final map = Map<String, dynamic>.from(body);
    for (final key in ['data', 'message', 'connection']) {
      final nested = map[key];
      if (nested is Map) {
        final id = nested['_id']?.toString() ?? nested['id']?.toString();
        if (id != null && id.isNotEmpty) return id;
      }
    }
    final direct = map['_id']?.toString() ?? map['id']?.toString();
    if (direct != null && direct.isNotEmpty) return direct;
    return null;
  }

  static bool isApiSuccessResponse(dynamic body) {
    if (body is! Map) return false;
    return body['success'] == true;
  }

  /// GET connections: `{ data: { connections: [...] } }` or legacy `{ connections: [...] }`.
  static List<dynamic>? parseCrossPostingConnections(dynamic body) {
    if (body == null || body is! Map) return null;
    final map = Map<String, dynamic>.from(body);
    final nested = map['data'];
    if (nested is Map) {
      final list = nested['connections'];
      if (list is List) return list;
    }
    final list = map['connections'];
    if (list is List) return list;
    return null;
  }
}

class YoutubeVerifyResult {
  const YoutubeVerifyResult({
    this.externalUserId,
    this.accountName,
    this.accessToken,
    this.refreshToken,
  });

  final String? externalUserId;
  final String? accountName;
  final String? accessToken;
  final String? refreshToken;
}

class TwitterVerifyResult {
  const TwitterVerifyResult({
    this.externalUserId,
    this.accountName,
    this.accessToken,
    this.refreshToken,
  });

  final String? externalUserId;
  final String? accountName;
  final String? accessToken;
  final String? refreshToken;
}

class TiktokVerifyResult {
  const TiktokVerifyResult({
    this.openId,
    this.accessToken,
    this.refreshToken,
    this.scope,
  });

  final String? openId;
  final String? accessToken;
  final String? refreshToken;
  final String? scope;
}

/// API endpoint definitions
// class ApiEndpoints {
//   ApiEndpoints._();
//
//   // Auth endpoints
//   static const String login = '/auth/login';
//   static const String register = '/auth/register';
//   static const String logout = '/auth/api/v2/auth/logout';
//   static const String refreshToken = '/auth/refresh';
//   static const String userLogin = '/auth/api/v2/auth/userLogin';
//   static const String verifyOTP = 'auth/api/v2/auth/verify_otp';
//   static const String sendOTP = '/api/users/sendOTP';
//   static const String resendOtp = '/auth/api/v2/auth/resendOtp';
//
//   static const String sendOtpForDeactivate =
//       '/auth/api/v2/auth/sendOtpForDeactivate';
//   static const String verifyOTPForDeactivate =
//       '/auth/api/v2/auth/verifyOTPForDeactivate';
//   static const String deactivateVerify =
//       '/auth/api/v2/auth/deactivateVerify';
//
//   // User endpoints
//   static const String userProfile = '/user/profile';
//   static const String updateProfile = '/user/profile';
//   static const String createUser = '/auth/api/v2/user/create';
//   static const String getUserProfileByAuth = '/auth/api/v2/user/getbyAuthProfile';
//   static String getUserProfileById(String userId) =>
//       '/auth/api/v2/user/getById/$userId';
//   static const String updateUserProfile = '/auth/api/v2/user/updateProfile';
//   static String updateUserProfileLegacy(int userId) =>
//       '/auth/api/v2/user/update/$userId';
//   static String deleteUser(String userId) => '/auth/api/v2/user/delete/$userId';
//   static const String updateLocation = '/auth/api/v2/user/updateLocation';
//   static const String getAllUsersOtherThanFriends =
//       '/auth/api/v2/user/getAllUsersOtherThanFriends';
//   static String blockUser(String userId) => '/auth/api/v2/user/blockUser/$userId';
//   static String unblockUser(String userId) =>
//       '/auth/api/v2/user/unblockUser/$userId';
//   static const String getBlockedUsers = '/auth/api/v2/user/getBlockedUsers';
//   static const String changePassword = '/auth/api/v2/user/changePassword';
//   static String getPeopleYouMayKnow(String userId) =>
//       '/auth/api/v2/user/getPeopleYouMayKnow/$userId';
//   static const String getAllHobbies = '/user/auth/api/v2/Hobby/getAll';
//
//   // Home Services endpoints
//   static const String homeServices = '/home-services';
//   static String homeServiceById(String id) => '/home-services/$id';
//
//   // Food endpoints
//   static const String foodItems = '/stripe_payment_social/items';
//   static String foodItemById(String id) => '/stripe_payment_social/items/$id';
//   static const String foodOrders = '/stripe_payment_social/orders';
//   static const String getAllRestaurantItemCategories =
//       '/api/v2/Restaurant_item_Category/getAll';
//   static String getRestaurantItemCategoryById(int categoryId) =>
//       '/api/v2/Restaurant_Item_CAtegory/getById/$categoryId';
//   static String getRestaurantItemsByCategory(int categoryId) =>
//       '/api/v2/Restaurant_Items/getByRestaurantItemCategory/$categoryId';
//   static const String searchRestaurantItems = '/api/v2/Restaurant_items/getAll';
//   static const String getAllRestaurantItems = '/api/v2/Restaurant_items/getAll';
//   static const String cateringTypes = '/api/v2/Catering_Type/getAll';
//   static const String cateringEventsByAuth = '/api/v2/Catering_Event/getByAuth';
//   static const String createCateringEvent = '/api/v2/Catering_Event/create';
//   static String getCateringEventById(int eventId) =>
//       '/api/v2/Catering_Event/getById/$eventId';
//   static const String getGroceryCategories =
//       '/api/v2/Grocery_Categories/getAll';
//   static String getGroceryItemsByCategory(int categoryId) =>
//       '/api/v2/Grocery_Items/getByCategory/$categoryId';
//
//   // Cart endpoints
//   static const String createCart = '/api/v2/Cart/create';
//   static const String getCart = '/api/v2/Cart/getByAuth';
//   static String updateCart(int cartId) => '/api/v2/Cart/update/$cartId';
//   static String deleteCart(int cartId) => '/api/v2/Cart/delete/$cartId';
//
//   // Order endpoints
//   static const String getOrdersByAuth = '/api/v2/Order_Now/getByAuth';
//   static const String getCompletedOrders = '/api/v2/Order_History/Completed';
//   static const String createOrder = '/api/v2/Order_Now/create';
//   static const String processPayment = '/api/v2/Order_Now/processPayment';
//   static String getOrderById(int orderId) =>
//       '/api/v2/Order_Now/getById/$orderId';
//
//   // Payment Methods endpoints
//   static const String getPaymentMethodsByAuth =
//       '/api/v2/payment_method/getByAuth';
//
//   // Stripe Payment endpoints
//   static const String createStripePaymentIntent =
//       'user/api/v2/stripe/create-payment-intent';
//   static const String confirmStripePaymentIntent =
//       'user/api/v2/stripe/confirm-payment-intent';
//
//   // Shopping endpoints
//   static const String shoppingItems = '/shopping/items';
//   static String shoppingItemById(String id) => '/shopping/items/$id';
//   static const String shoppingCart = '/shopping/cart';
//   static const String shoppingOrders = '/shopping/orders';
//   static const String getAllItemCategories = '/api/v2/item_Category/getAll';
//   static const String getAllItems = '/api/v2/Item/getAll';
//   static const String getAllTodayDealsItems =
//       '/api/v2/Item/getAllTodayDealsItems';
//   static const String getAllHotDealsItems = '/api/v2/Item/getAllHotDealsItems';
//
//   // IT Services endpoints
//   static const String itServices = '/it-services';
//   static String itServiceById(String id) => '/it-services/$id';
//
//   // Privacy Policy endpoints
//   static const String privacyPolicies = '/user/api/v2/Privacy_Policy/getAll';
//
//   // FAQ endpoints
//   static const String faqs = '/api/v2/FAQ/getAll';
//
//   // Contact Us endpoints
//   static const String contactUs = '/api/v2/ContactUs/getAll';
//
//   // About App endpoints
//   static const String aboutApps = '/api/v2/Help_Support_AboutApp/getAll';
//
//   // Report Issue endpoints
//   static const String reportIssue = '/api/ReportAnIssue/create';
//
//   // File upload endpoints
//   static const String uploadFile = 'auth/api/v2/upload/loadfile';
//
//   // User QR Code endpoints
//   static String getUserQrCodeImage(int userId) =>
//       '/api/v2/user/qrcode/$userId/image';
//
//   // Social / Reel endpoints
//   static const String createReel = '/social/api/v2/Reel/create';
//   static const String createReShareReel = '/social/api/v2/Reel/createReShareReel';
//   static const String getAllReels = '/social/api/v2/Reel/getAll';
//   static const String getAllExploreReels = '/social/api/v2/Reel/getAllExploreReels';
//   static const String getReelsByAuth = '/social/api/v2/Reel/getByAuth';
//   static const String getLocalReelsByAuth = '/social/api/v2/Reel/getLocalByAuth';
//   static const String getGlobalReelsByAuth = '/social/api/v2/Reel/getGlobalByAuth';
//   static const String searchHomeData = '/social/api/v2/Reel/searchHomeData';
//   static const String getSavedReelsByAuth = '/social/api/v2/Reel/getSavedReelsByAuth';
//   static String getReelById(int realPostId) =>
//       '/social/api/v2/Reel/getById/$realPostId';
//   static String updateReel(String id) => '/social/api/v2/Reel/update/$id';
//   static String deleteReel(String id) => '/social/api/v2/Reel/delete/$id';
//   static String markNotInterestedPost(int realPostId) =>
//       '/social/api/v2/Reel/markNotInterestedPost/$realPostId';
//   static String saveOrUnsaveUserPost(int realPostId) =>
//       '/social/api/v2/Reel/unSavedAndSavedUserPost/$realPostId';
//   static const String createReelLike = '/social/api/v2/reelLike/create';
//   static String deleteReelLike(int realPostId) =>
//       '/social/api/v2/reelLike/delete/$realPostId';
//   static const String createReelShare = '/social/api/v2/reelShare/create';
//   static const String createReelReport = '/social/api/v2/reelReports/create';
//   static const String createReelWhyPost = '/social/api/v2/reelWhyPost/create';
//   static String createPostToPromote(int reelId) =>
//       '/social/api/v2/Reel/createPostToPromote/$reelId';
//   static const String createReelVote = '/social/api/v2/reelVote/create';
//   static String giveReelDiamondCountLike(int realPostId) =>
//       '/social/api/v2/Reel/giveReelDiamondCountLike/$realPostId';
//   static String giveReelRoseCountLike(int realPostId) =>
//       '/social/api/v2/Reel/giveReelRoseCountLike/$realPostId';
//   static String giveVirtualCoinToReel(int reelId) =>
//       '/social/api/v2/Reel/giveVirtualCoinToReel/$reelId';
//
//   // Gift Cards / Virtual Coins
//   static const String getAllGiftCardsVirtualCoin =
//       '/user/api/v2/GiftCardsVirtualCoin/getAll';
//   static const String getAllGiftCardsRechargeCoin =
//       '/user/api/v2/GiftCardsRechargeCoin/getAll';
//
//   // Social / Story endpoints
//   static const String createStory = '/social/api/v2/Story/create';
//   static const String getStoriesByAuth = '/social/api/v2/Story/getByAuth';
//   static const String getAllStories = '/social/api/v2/Story/getAll';
//   static String deleteStory(String id) => '/social/api/v2/Story/delete/$id';
//
//   // Social / Reel Comment endpoints
//   static const String getAllReelComments = '/social/api/v2/reelComment/getAll';
//   static String getReelCommentsByReelId(int reelId) =>
//       '/social/api/v2/reelComment/getByReelId/$reelId';
//   static String getReelCommentById(String id) =>
//       '/social/api/v2/reelComment/getById/$id';
//   static String getRepliesByCommentId(int commentId) =>
//       '/social/api/v2/reelComment/getByCommentId/$commentId';
//   static const String createReelComment = '/api/v2/reelComment/create';
//   static String likeReelComment(int realPostCommentId) =>
//       '/social/api/v2/reelComment/giveLikeOnComment/$realPostCommentId';
//   static String dislikeReelComment(int realPostCommentId) =>
//       '/social/api/v2/reelComment/giveDisLikeOnComment/$realPostCommentId';
//
//   // Social / Room Categories endpoints
//   static const String getAllRoomCategories = '/api/v2/Room_Categories/getAll';
//   static String getAllRoomSubCategories(int roomCategoriesId) =>
//       '/api/v2/Room_Categories/getAllRoomSubCategories?Room_Categories_id=$roomCategoriesId';
//
//   // Social / Rooms endpoints
//   static String getRoomsByCategoryId(int categoryId) =>
//       '/api/v2/Rooms/getByRoomCategoryId/$categoryId';
//   static const String getRoomsByAuth = '/api/v2/Rooms/getByAuth';
//   static const String getAllRooms = '/api/v2/Rooms/getAll';
//   static const String createRoom = '/api/v2/Rooms/create';
//
//   // Social / Room Join endpoints
//   static const String createRoomJoin = '/api/v2/Room_Join/create';
//
//   // Influencer endpoints
//   static const String createInfluencer = '/api/v2/Influencer/create';
//
//   // Social Profile endpoints
//   static const String createProfile = '/social/api/v2/ProfilePage/create';
//   static const String getAllProfilePages = '/social/api/v2/ProfilePage/getAll';
//
//   // Friend Request endpoints
//   static const String getFriendRequestsByAuth =
//       '/social/api/v2/friendRequest/getByAuth';
//   static const String sendFriendRequest =
//       '/social/api/v2/friendRequest/sendFriendRequest';
//   static String acceptFriendRequest(String id) =>
//       '/social/api/v2/friendRequest/accept/$id';
//   static String rejectFriendRequest(String id) =>
//       '/social/api/v2/friendRequest/reject/$id';
//   static const String getAllFriends = '/auth/api/v2/user/getAllFriends';
//   // static String removeFriend(String userId) =>
//   //     '/api/v2/friendRequest/remove/$userId';
//   static String removeFriend(String userId) =>
//       '/api/v2/friendRequest/delete/$userId';
//
//   // Favorites endpoints
//   static const String createFavorite = '/api/v2/MyFavorites/create';
//   static const String getFavoritesByAuth = '/api/v2/myFavorites/getByAuth';
//   static String deleteFavorite(String favoriteId) =>
//       '/api/v2/myFavorites/delete/$favoriteId';
//
//   // Help Feedback endpoints
//   static const String createHelpFeedback = '/api/v2/Help_Feedback/create';
//
//   // Profile Settings endpoints
//   static const String createProfileSetting = '/api/v2/Profile_setting/create';
//   static const String getProfileSettingByAuth =
//       '/api/v2/Profile_setting/getByAuth';
//   static String updateProfileSetting(int userId) =>
//       '/api/v2/Profile_setting/update/$userId';
//
//   // Notification endpoints
//   static const String getNotificationsByAuth = '/user/api/v2/Notification/getByAuth';
//   static String deleteNotification(int notificationId) =>
//       '/user/api/v2/Notification/delete/$notificationId';
//   static String updateNotification(int notificationId) =>
//       '/user/api/v2/Notification/update/$notificationId';
//
//   // User Addresses endpoints
//   static const String getUserAddressesByAuth = '/api/v2/User_Address/getByAuth';
//   static const String createUserAddress = '/api/v2/User_Address/create';
//   static String updateUserAddress(int addressId) =>
//       '/api/v2/User_Address/update/$addressId';
//   static String deleteUserAddress(int addressId) =>
//       '/api/v2/User_Address/delete/$addressId';
//
//   // ID Verification endpoints
//   static const String addIdVerification = 'auth/api/v2/user/addIdVerification';
//
//   // Dashboard Services endpoints
//   static const String services = '/api/v2/services/getAll';
//
//   // Agora endpoints
//   static const String generateAgoraToken = '/social/api/v2/Agora/generateAccessToken';
//   static const String generateBroadcastToken =
//       '/social/api/v2/Agora/generateBroadcastToken';
//   static const String startMediaPush = '/social/api/v2/Agora/startMediaPush';
//   static const String stopMediaPush = '/social/api/v2/Agora/stopMediaPush';
//
//   // Social Media Live endpoints
//   static const String createSocialMediaLive = '/social/api/v2/SocialMedia_Live/create';
//   static const String getAllSocialMediaLives =
//       '/social/api/v2/SocialMedia_Live/getAll';
//   static String getSocialMediaLiveById(int liveId) =>
//       '/social/api/v2/SocialMedia_Live/getById/$liveId';
//   static String deleteSocialMediaLive(int liveId) =>
//       '/social/api/v2/SocialMedia_Live/delete/$liveId';
//
//   /// liveId: MongoDB ObjectId (24 hex chars) - API expects Mongo _id in path
//   static String addUserToSocialMediaLive(String liveMongoId) =>
//       '/social/api/v2/SocialMedia_Live/addUser/$liveMongoId';
//
//   /// Remove viewer from live - mongoId is SocialMedia_Live _id, body: { "userId": "mongo_id" }
//   static String removeUserFromSocialMediaLive(String liveMongoId) =>
//       '/social/api/v2/SocialMedia_Live/removeUser/$liveMongoId';
//
//   /// Accept live invitation - mongoId is SocialMedia_Live _id
//   static String acceptSocialMediaLiveUser(String mongoId) =>
//       '/social/api/v2/SocialMedia_Live/acceptUser/$mongoId';
//
//   /// Reject live invitation - mongoId is SocialMedia_Live _id
//   static String rejectSocialMediaLiveUser(String mongoId) =>
//       '/social/api/v2/SocialMedia_Live/rejectUser/$mongoId';
//
//   /// Get live by MongoDB ObjectId (for getById with Mongo _id)
//   static String getSocialMediaLiveByMongoId(String mongoId) =>
//       '/social/api/v2/SocialMedia_Live/getById/$mongoId';
//
//   /// Give virtual coin to live stream (for live audience sending gifts)
//   static String giveVirtualCoinToSocialMediaLive(int socialMediaLiveId) =>
//       '/social/api/v2/SocialMedia_Live/giveVirtualCoin/$socialMediaLiveId';
//
//   // Twilio SMS endpoints
//   static const String sendTwilioSMS = 'auth/api/v2/twilio/send-sms';
//
//   // Reel Draft endpoints
//   static const String createReelDraft = '/social/api/v2/ReelDraft/create';
//   static const String getReelDraftsByAuth = '/social/api/v2/ReelDraft/getByAuth';
//   static String deleteReelDraft(int reelDraftPostId) =>
//       '/social/api/v2/ReelDraft/delete/$reelDraftPostId';
//   static String updateReelDraft(int reelDraftPostId) =>
//       '/social/api/v2/ReelDraft/update/$reelDraftPostId';
//
//   // Payout endpoints
//   static const String createPayout = 'user/api/v2/PayoutApi/create';
//
//   // Slider endpoints (onboarding)
//   static const String getAllSliders = '/api/v2/SliderApi/getAll';
//
//   // AR endpoints
//   static const String getArCategories = '/api/v2/ArCategorys/getAll';
//   static String getArObjectsByCategory(int categoryId) =>
//       '/api/v2/Ar/getAll?page=1&limit=10&ar_Categorys_id=$categoryId';
//   static const String getAllArObjects = '/api/v2/Ar/getAll';
// }
