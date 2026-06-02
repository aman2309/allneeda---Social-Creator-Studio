// API endpoint definitions

class ApiEndpoints {
  ApiEndpoints._();

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String userLogin = '/api/v2/authentication/userLogin';
  static const String verifyOTP = '/api/v2/authentication/verify_otp';
  static const String sendOTP = '/api/users/sendOTP';
  static const String resendOtp = '/api/v2/authentication/resendOtp';

  // Deactivate account endpoints
  static const String sendOtpForDeactivate =
      '/api/v2/authentication/sendOtpForDeactivate';
  static const String verifyOTPForDeactivate =
      '/api/v2/authentication/verifyOTPForDeactivate';
  static const String deactivateVerify =
      '/api/v2/authentication/deactivateVerify';

  // User endpoints
  static const String userProfile = '/user/profile';
  static const String updateProfile = '/user/profile';
  static const String createUser = '/api/v2/user/create';
  static const String getUserProfileByAuth = '/api/v2/user/getbyAuthProfile';
  static String getUserProfileById(String userId) =>
      '/api/v2/user/getById/$userId';
  static const String updateUserProfile = '/api/v2/user/updateProfile';
  static String updateUserProfileLegacy(int userId) =>
      '/api/v2/user/update/$userId';
  static String deleteUser(String userId) => '/api/v2/user/delete/$userId';
  static const String updateLocation = '/api/v2/user/updateLocation';
  static const String getAllUsersOtherThanFriends =
      '/api/v2/user/getAllUsersOtherThanFriends';
  static String blockUser(String userId) => '/api/v2/user/blockUser/$userId';
  static String unblockUser(String userId) =>
      '/api/v2/user/unblockUser/$userId';
  static const String getBlockedUsers = '/api/v2/user/getBlockedUsers';
  static const String changePassword = '/api/v2/user/changePassword';
  static String getPeopleYouMayKnow(String userId) =>
      '/api/v2/user/getPeopleYouMayKnow/$userId';
  static const String getAllHobbies = '/api/v2/Hobby/getAll';

  // Home Services endpoints
  static const String homeServices = '/home-services';
  static String homeServiceById(String id) => '/home-services/$id';

  // Food endpoints
  static const String foodItems = '/food/items';
  static String foodItemById(String id) => '/food/items/$id';
  static const String foodOrders = '/food/orders';
  static const String getAllRestaurantItemCategories =
      '/api/v2/Restaurant_item_Category/getAll';
  static String getRestaurantItemCategoryById(int categoryId) =>
      '/api/v2/Restaurant_Item_CAtegory/getById/$categoryId';
  static String getRestaurantItemsByCategory(int categoryId) =>
      '/api/v2/Restaurant_Items/getByRestaurantItemCategory/$categoryId';
  static const String searchRestaurantItems = '/api/v2/Restaurant_items/getAll';
  static const String getAllRestaurantItems = '/api/v2/Restaurant_items/getAll';
  static const String cateringTypes = '/api/v2/Catering_Type/getAll';
  static const String cateringEventsByAuth = '/api/v2/Catering_Event/getByAuth';
  static const String createCateringEvent = '/api/v2/Catering_Event/create';
  static String getCateringEventById(int eventId) =>
      '/api/v2/Catering_Event/getById/$eventId';
  static const String getGroceryCategories =
      '/api/v2/Grocery_Categories/getAll';
  static String getGroceryItemsByCategory(int categoryId) =>
      '/api/v2/Grocery_Items/getByCategory/$categoryId';

  // Cart endpoints
  static const String createCart = '/api/v2/Cart/create';
  static const String getCart = '/api/v2/Cart/getByAuth';
  static String updateCart(int cartId) => '/api/v2/Cart/update/$cartId';
  static String deleteCart(int cartId) => '/api/v2/Cart/delete/$cartId';

  // Order endpoints
  static const String getOrdersByAuth = '/api/v2/Order_Now/getByAuth';
  static const String getCompletedOrders = '/api/v2/Order_History/Completed';
  static const String createOrder = '/api/v2/Order_Now/create';
  static const String processPayment = '/api/v2/Order_Now/processPayment';
  static String getOrderById(int orderId) =>
      '/api/v2/Order_Now/getById/$orderId';

  // Payment Methods endpoints
  static const String getPaymentMethodsByAuth =
      '/api/v2/payment_method/getByAuth';

  // Stripe Payment endpoints
  static const String createStripePaymentIntent =
      '/api/v2/stripe/create-payment-intent';
  static const String confirmStripePaymentIntent =
      '/api/v2/stripe/confirm-payment-intent';

  // Shopping endpoints
  static const String shoppingItems = '/shopping/items';
  static String shoppingItemById(String id) => '/shopping/items/$id';
  static const String shoppingCart = '/shopping/cart';
  static const String shoppingOrders = '/shopping/orders';
  static const String getAllItemCategories = '/api/v2/item_Category/getAll';
  static const String getAllItems = '/api/v2/Item/getAll';
  static const String getAllTodayDealsItems =
      '/api/v2/Item/getAllTodayDealsItems';
  static const String getAllHotDealsItems = '/api/v2/Item/getAllHotDealsItems';

  // IT Services endpoints
  static const String itServices = '/it-services';
  static String itServiceById(String id) => '/it-services/$id';

  // Privacy Policy endpoints
  static const String privacyPolicies = '/api/v2/Privacy_Policy/getAll';

  // FAQ endpoints
  static const String faqs = '/api/v2/FAQ/getAll';

  // Contact Us endpoints
  static const String contactUs = '/api/v2/ContactUs/getAll';

  // About App endpoints
  static const String aboutApps = '/api/v2/Help_Support_AboutApp/getAll';

  // Report Issue endpoints
  static const String reportIssue = '/api/ReportAnIssue/create';

  // File upload endpoints
  static const String uploadFile = '/api/v2/upload/loadfile';

  // User QR Code endpoints
  static String getUserQrCodeImage(int userId) =>
      '/api/v2/user/qrcode/$userId/image';

  // Social / Reel endpoints
  static const String createReel = '/api/v2/Reel/create';
  static const String createReShareReel = '/api/v2/Reel/createReShareReel';
  static const String getAllReels = '/api/v2/Reel/getAll';
    static const String getAllExploreReels = '/api/v2/Reel/getAllExploreReels';
  static const String getReelsByAuth = '/api/v2/Reel/getByAuth';
  static const String getLocalReelsByAuth = '/api/v2/Reel/getLocalByAuth';
  static const String getGlobalReelsByAuth = '/api/v2/Reel/getGlobalByAuth';
    static const String searchHomeData = '/api/v2/Reel/searchHomeData';
  static const String getSavedReelsByAuth = '/api/v2/Reel/getSavedReelsByAuth';
  static String getReelById(int realPostId) =>
      '/api/v2/Reel/getById/$realPostId';
  static String updateReel(String id) => '/api/v2/Reel/update/$id';
  static String deleteReel(String id) => '/api/v2/Reel/delete/$id';
  static String markNotInterestedPost(int realPostId) =>
      '/api/v2/Reel/markNotInterestedPost/$realPostId';
  static String saveOrUnsaveUserPost(int realPostId) =>
      '/api/v2/Reel/unSavedAndSavedUserPost/$realPostId';
  static const String createReelLike = '/api/v2/Reel_Like/create';
  static String deleteReelLike(int realPostId) =>
      '/api/v2/Reel_Like/delete/$realPostId';
  static const String createReelShare = '/api/v2/Reel_share/create';
  static const String createReelReport = '/api/v2/Reel_Reports/create';
  static const String createReelWhyPost = '/api/v2/Reel_WhyPost/create';
  static String createPostToPromote(int reelId) =>
      '/api/v2/Reel/createPostToPromote/$reelId';
  static const String createReelVote = '/api/v2/Reel_Vote/create';
  static String giveReelDiamondCountLike(int realPostId) =>
      '/api/v2/Reel/giveReelDiamondCountLike/$realPostId';
  static String giveReelRoseCountLike(int realPostId) =>
      '/api/v2/Reel/giveReelRoseCountLike/$realPostId';
  static String giveVirtualCoinToReel(int reelId) =>
      '/api/v2/Reel/giveVirtualCoinToReel/$reelId';

  // Gift Cards / Virtual Coins
  static const String getAllGiftCardsVirtualCoin =
      '/api/v2/GiftCardsVirtualCoin/getAll';
  static const String getAllGiftCardsRechargeCoin =
      '/api/v2/GiftCardsRechargeCoin/getAll';

  // Social / Story endpoints
  static const String createStory = '/api/v2/Story/create';
  static const String getStoriesByAuth = '/api/v2/Story/getByAuth';
  static const String getAllStories = '/api/v2/Story/getAll';
  static String deleteStory(String id) => '/api/v2/Story/delete/$id';

  // Social / Reel Comment endpoints
  static const String getAllReelComments = '/api/v2/Reel_Comment/getAll';
  static String getReelCommentsByReelId(int reelId) =>
      '/api/v2/Reel_Comment/getByReelId/$reelId';
  static String getReelCommentById(String id) =>
      '/api/v2/Reel_Comment/getById/$id';
  static String getRepliesByCommentId(int commentId) =>
      '/api/v2/Reel_Comment/getByCommentId/$commentId';
  static const String createReelComment = '/api/v2/Reel_Comment/create';
  static String likeReelComment(int realPostCommentId) =>
      '/api/v2/Reel_Comment/giveLikeOnComment/$realPostCommentId';
  static String dislikeReelComment(int realPostCommentId) =>
      '/api/v2/Reel_Comment/giveDisLikeOnComment/$realPostCommentId';

  // Social / Room Categories endpoints
  static const String getAllRoomCategories = '/api/v2/Room_Categories/getAll';
  static String getAllRoomSubCategories(int roomCategoriesId) =>
      '/api/v2/Room_Categories/getAllRoomSubCategories?Room_Categories_id=$roomCategoriesId';

  // Social / Rooms endpoints
  static String getRoomsByCategoryId(int categoryId) =>
      '/api/v2/Rooms/getByRoomCategoryId/$categoryId';
  static const String getRoomsByAuth = '/api/v2/Rooms/getByAuth';
  static const String getAllRooms = '/api/v2/Rooms/getAll';
  static const String createRoom = '/api/v2/Rooms/create';

  // Social / Room Join endpoints
  static const String createRoomJoin = '/api/v2/Room_Join/create';

  // Influencer endpoints
  static const String createInfluencer = '/api/v2/Influencer/create';

  // Social Profile endpoints
  static const String createProfile = '/api/v2/ProfilePage/create';
  static const String getAllProfilePages = '/api/v2/ProfilePage/getAll';

  // Friend Request endpoints
  static const String getFriendRequestsByAuth =
      '/api/v2/friendRequest/getByAuth';
  static const String sendFriendRequest =
      '/api/v2/friendRequest/sendFriendRequest';
  static String acceptFriendRequest(String id) =>
      '/api/v2/friendRequest/accept/$id';
  static String rejectFriendRequest(String id) =>
      '/api/v2/friendRequest/reject/$id';
  static const String getAllFriends = '/api/v2/user/getAllFriends';
  // static String removeFriend(String userId) =>
  //     '/api/v2/friendRequest/remove/$userId';
  static String removeFriend(String userId) =>
      '/api/v2/friendRequest/delete/$userId';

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
  static const String getNotificationsByAuth = '/api/v2/Notification/getByAuth';
  static String deleteNotification(int notificationId) =>
      '/api/v2/Notification/delete/$notificationId';
  static String updateNotification(int notificationId) =>
      '/api/v2/Notification/update/$notificationId';

  // User Addresses endpoints
  static const String getUserAddressesByAuth = '/api/v2/User_Address/getByAuth';
  static const String createUserAddress = '/api/v2/User_Address/create';
  static String updateUserAddress(int addressId) =>
      '/api/v2/User_Address/update/$addressId';
  static String deleteUserAddress(int addressId) =>
      '/api/v2/User_Address/delete/$addressId';

  // ID Verification endpoints
  static const String addIdVerification = '/api/users/addIdVerification';

  // Dashboard Services endpoints
  static const String services = '/api/v2/services/getAll';

  // Agora endpoints
  static const String generateAgoraToken = '/api/v2/Agora/generateAccessToken';
  static const String generateBroadcastToken =
      '/api/v2/Agora/generateBroadcastToken';
  static const String startMediaPush = '/api/v2/Agora/startMediaPush';
  static const String stopMediaPush = '/api/v2/Agora/stopMediaPush';

  // Social Media Live endpoints
  static const String createSocialMediaLive = '/api/v2/SocialMedia_Live/create';
  static const String getAllSocialMediaLives =
      '/api/v2/SocialMedia_Live/getAll';
  static String getSocialMediaLiveById(int liveId) =>
      '/api/v2/SocialMedia_Live/getById/$liveId';
  static String deleteSocialMediaLive(int liveId) =>
      '/api/v2/SocialMedia_Live/delete/$liveId';

  /// liveId: MongoDB ObjectId (24 hex chars) - API expects Mongo _id in path
  static String addUserToSocialMediaLive(String liveMongoId) =>
      '/api/v2/SocialMedia_Live/addUser/$liveMongoId';

  /// Remove viewer from live - mongoId is SocialMedia_Live _id, body: { "userId": "mongo_id" }
  static String removeUserFromSocialMediaLive(String liveMongoId) =>
      '/api/v2/SocialMedia_Live/removeUser/$liveMongoId';

  /// Accept live invitation - mongoId is SocialMedia_Live _id
  static String acceptSocialMediaLiveUser(String mongoId) =>
      '/api/v2/SocialMedia_Live/acceptUser/$mongoId';

  /// Reject live invitation - mongoId is SocialMedia_Live _id
  static String rejectSocialMediaLiveUser(String mongoId) =>
      '/api/v2/SocialMedia_Live/rejectUser/$mongoId';

  /// Get live by MongoDB ObjectId (for getById with Mongo _id)
  static String getSocialMediaLiveByMongoId(String mongoId) =>
      '/api/v2/SocialMedia_Live/getById/$mongoId';

  /// Give virtual coin to live stream (for live audience sending gifts)
  static String giveVirtualCoinToSocialMediaLive(int socialMediaLiveId) =>
      '/api/v2/SocialMedia_Live/giveVirtualCoin/$socialMediaLiveId';

  // Twilio SMS endpoints
  static const String sendTwilioSMS = '/api/v2/twilio/send-sms';

  // Reel Draft endpoints
  static const String createReelDraft = '/api/v2/ReelDraft/create';
  static const String getReelDraftsByAuth = '/api/v2/ReelDraft/getByAuth';
  static String deleteReelDraft(int reelDraftPostId) =>
      '/api/v2/ReelDraft/delete/$reelDraftPostId';
  static String updateReelDraft(int reelDraftPostId) =>
      '/api/v2/ReelDraft/update/$reelDraftPostId';

  // Payout endpoints
  static const String createPayout = '/api/v2/PayoutApi/create';

  // Slider endpoints (onboarding)
  static const String getAllSliders = '/api/v2/SliderApi/getAll';

  // AR endpoints
  static const String getArCategories = '/api/v2/ArCategorys/getAll';
  static String getArObjectsByCategory(int categoryId) =>
      '/api/v2/Ar/getAll?page=1&limit=10&ar_Categorys_id=$categoryId';
  static const String getAllArObjects = '/api/v2/Ar/getAll';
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
//   static const String foodItems = '/food/items';
//   static String foodItemById(String id) => '/food/items/$id';
//   static const String foodOrders = '/food/orders';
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
