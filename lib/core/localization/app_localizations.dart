import 'package:flutter/material.dart';

/// App localization delegate
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  String? translate(String key) {
    final languageCode = locale.languageCode;
    final translations = _translations[languageCode] ?? _translations['en'];
    return translations?[key];
  }

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en', ''), // English
    Locale('ar', ''), // Arabic
  ];

  // Translation maps
  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'appName': 'Mr. Amani',
      'welcome': 'Welcome',
      'errorGeneric': 'An error occurred. Please try again.',
      'errorNetwork': 'Network error. Please check your connection.',
      'buttonSave': 'Save',
      'buttonCancel': 'Cancel',
      'buttonSubmit': 'Submit',
      'commonNext': 'Next',
      'commonBack': 'Back',
      'commonYes': 'Yes',
      'commonNo': 'No',
      // Onboarding
      'onboardingSkip': 'Skip',
      'onboardingNext': 'Next',
      'onboardingScreen1Title': 'Social Platform for Connect',
      'onboardingScreen1Description':
          'A social platform to connect, share, and grow together.',
      'onboardingScreen2Title': 'Restaurant, Grocery, Shopping in one place',
      'onboardingScreen2Description':
          'Craving something tasty? Browse restaurants and get meals delivered to your doorstep.',
      'onboardingScreen3Title': 'Create short video reviews \n',
      'onboardingScreen3Description':
          'Record your thoughts and help others make better choices.',
      // Auth/Login
      'authWelcomeTitle': 'Let\'s Get Started!',
      'authWelcomeSubtitle': 'Start Your Journey with Us',
      'authSignUp': 'Sign up',
      'authLogIn': 'Log in',
      'authOrDivider': 'or',
      'authTermsText': 'By proceeding further you agree to our',
      'authTermsLink': 'Terms & conditions',
      'authTermsAnd': 'and',
      'authPrivacyLink': 'Privacy policy',
      // Login page
      'loginOrSignUp': 'Login or Sign up',
      'loginPhoneNumber': 'Phone Number',
      'loginEmail': 'Email',
      'loginEmailAddress': 'Email Address',
      'loginPassword': 'Password',
      'loginForgotPassword': 'Forgot Password?',
      'loginContinue': 'Continue',
      'loginDontHaveAccount': 'Don\'t have an account?',
      'loginSignUp': 'Sign Up here',
      // Register page
      'registerCreateAccount': 'Create Account',
      'registerWelcomeSubtitle': 'Welcome! Let\'s Get You Started.',
      'registerFirstName': 'First Name',
      'registerLastName': 'Last Name',
      'registerPhoneNumber': 'Phone Number',
      'registerDateOfBirth': 'Date of Birth',
      'registerProfilePhoto': 'Profile Photo',
      'registerEnterFirstName': 'Your First Name',
      'registerEnterLastName': 'Your Last Name',
      'registerEnterPhoneNumber': 'Enter Phone number',
      'registerDatePlaceholder': 'DD/MM/YYYY',
      'registerAgreeTerms': 'I agree with all',
      'registerTermsConditions': 'Terms & Conditions',
      'registerSignUp': 'Sign Up',
      'registerAlreadyHaveAccount': 'Already have an account?',
      'registerLogin': 'Login',
      // OTP verification page
      'otpVerifyYourNumber': 'Verify your Number',
      'otpEnterCodeDescription':
          'Enter 4 - digit verification code sent to your',
      'otpPhoneNumber': 'Phone number',
      'otpExpireIn': 'Expire in',
      'otpVerifyAndContinue': 'Verify & Continue',
      'otpResendCode': 'Resend Code',
      // Forgot Password OTP page
      'forgotPasswordOtpTitle': 'Verification Code',
      'forgotPasswordOtpDescription':
          'Please enter the verification code sent to your email',
      'forgotPasswordOtpResendCode': 'Resend Code in',
      'forgotPasswordOtpVerifyContinue': 'Continue',
      // New Password page
      'newPasswordTitle': 'Set New Password',
      'newPasswordDescription': 'Enter your new password here to continue with',
      'newPasswordSetLabel': 'Set a Password',
      'newPasswordPlaceholder': 'Enter New Password',
      'newPasswordConfirmLabel': 'Confirm Password',
      'newPasswordConfirmPlaceholder': 'Re-Enter New Password',
      'newPasswordExample': 'e.g. P@ssw0rd2024!',
      'newPasswordSaveButton': 'Save Password',
      // Password Success Dialog
      'passwordSuccessTitle': 'Password Updated\nSuccessfully',
      'passwordSuccessMessage':
          'Password changed successfully, you can login again with new password',
      'passwordSuccessButton': 'Back to Login',
      // Dashboard page
      'dashboardServices': 'Services',
      'dashboardTabForMe': 'For Me',
      'dashboardTabExplore': 'Explore',
      'dashboardTabTrending': 'Trending',
      'dashboardStoryAdd': 'Add Story',
      'dashboardStoryMe': 'Me',
      'dashboardCreatorAllneeda': 'Allneeda',
      'dashboardCreatorJenny': 'Jenny Wilson',
      'dashboardCreatorKiara': 'Kiara Wilson',
      'dashboardCreatorSubtitle': 'Lorem Ipsum is...',
      'dashboardOverlayAllneeda': 'ALLNEEDA',
      'dashboardOverlayJenny': 'JENNY',
      'dashboardOverlayKiara': 'KIARA',
      'dashboardCaptionOne':
          'Hi everyone, in this video I will sing a song #Song #music #love #beauty',
      'dashboardCaptionTwo': 'Today I discovered something really cool',
      'dashboardProductPremium': 'Premium Quality Ready to Wear',
      'dashboardChallengeNotification': 'Jenny tagged you challenge',
      'dashboardSongFavoriteGirl': 'Favorite Girl by Justin Bieber',
      'dashboardNavHome': 'Home',
      'dashboardNavMessenger': 'Inbox',
      'dashboardNavRoom': 'Services',
      'dashboardNavProfile': 'Profile',
      'dashboardNavCreate': 'Create',
      // Social first-time showcase intro
      'socialIntroScrollTitle': 'Scroll Feed',
      'socialIntroScrollDesc':
          'Swipe up to browse the next reels and posts in your feed.',
      'socialIntroCreateTitle': 'Create Post',
      'socialIntroCreateDesc':
          'Record videos, shoot photos, or go live. Share your moment in a tap.',
      'socialIntroServicesTitle': 'Services',
      'socialIntroServicesDesc':
          'Browse and book services — shopping, food, and more.',
      'socialIntroSkip': 'Skip',
      'socialIntroNext': 'Next',
      'socialIntroBack': 'Back',
      'socialIntroGetStarted': 'Get Started',
      // Social navigation
      'socialMessengerTitle': 'Messenger',
      'socialMessengerDescription':
          'Stay connected with your friends and customers.',
      'socialRoomsTitle': 'Rooms',
      'socialRoomsDescription':
          'Join live rooms to meet new people and share experiences.',
      'socialRoomsSubtitle': 'Discover conversations happening now.',
      'socialRoomsCreateTitle': 'Create a room',
      'socialRoomsCreateSubtitle':
          'Start a live conversation and invite people to join.',
      'socialRoomsCreateCta': 'Start room',
      'socialRoomsActiveSectionTitle': 'Active now',
      'socialRoomsDiscoverSectionTitle': 'Discover more',
      'socialRoomsCategoryMusic': 'Music',
      'socialRoomsCategoryBusiness': 'Business',
      'socialRoomsCategoryGaming': 'Gaming',
      'socialRoomsCategoryLifestyle': 'Lifestyle',
      'socialRoomsCategoryWellness': 'Wellness',
      'socialRoomsHostedBy': 'Hosted by {name}',
      'socialRoomsListenersCount': '{count} listening',
      'socialRoomsTagLive': 'LIVE',
      'socialRoomsTagTrending': 'TRENDING',
      'socialRoomsJoinNow': 'Join now',
      'socialRoomsSearchPlaceholder': 'Search Live Room',
      'socialRoomsSearchLocationsPlaceholder': 'Search Locations',
      'socialRoomsFilterAll': 'All',
      'socialRoomsFilterArt': 'Art',
      'socialRoomsFilterFitness': 'Fitness',
      'socialRoomsFilterDesign': 'Design',
      'socialRoomsFilterProfession': 'Profession',
      'socialRoomsCategoriesSectionTitle': 'Categories',
      'socialRoomsNearBySectionTitle': 'Near by',
      'socialRoomsCategoryBollywood': 'Bollywood',
      'socialRoomsCategoryArt': 'Art',
      'socialRoomsCategoryDance': 'Dance',
      'socialRoomsCategoryMusicLabel': 'Music',
      'socialRoomsCategoryHandmadeArt': 'Handmade art',
      'socialRoomsCategoryModernArt': 'Modern Art',
      'socialRoomsCategoryIndianArt': 'Indian Art',
      'socialRoomsCategoryVintageStyleArt': 'Vintage Style Art',
      'socialRoomsCategoryRajasthaniPrintArt': 'Rajasthani Print Art',
      'socialRoomsCategoryRoomsCount': '{count} Rooms',
      'socialRoomsViewMoreCategories': 'View more categories',
      'socialRoomsViewMoreLocations': 'View more Locations',
      'socialRoomsPrivateSectionTitle': 'Private Rooms',
      'socialRoomsPrivateMusicHour': 'Music Hour',
      'socialRoomsPrivateFitnessBoost': 'Fitness Boost',
      'socialRoomsTrendingSectionTitle': 'Trending Activity',
      'socialRoomsTrendingFitness':
          'Priya is doing fitness challenge join and remix',
      'socialRoomsTrendingGuitar': 'Riyaa is playing guitar join and remix',
      'socialRoomsTrendingArt': 'Rohan is doing Art Session',
      'socialRoomsTrendingCooking': 'Shweta cooking stripe_payment_social',
      'socialRoomsFirstTimeDialogTitle': 'Welcome to Rooms',
      'socialRoomsFirstTimeDialogMessage':
          'You currently have 8K followers. Once you reach 10K followers, your account will become eligible for monetization. Good luck @team-showtok.',
      'socialRoomsFirstTimeDialogButton': 'Got it',
      'socialNewRoomTitle': 'New Room',
      'socialNewRoomSubtitle':
          'Tell us a little about you. This will help us personalize your thinking.',
      'socialNewRoomCoverLabel': 'Cover image',
      'socialNewRoomNamePlaceholder': 'Name your room',
      'socialNewRoomCategoryPlaceholder': 'Category',
      'socialNewRoomSubCategoryPlaceholder': 'Sub category',
      'socialNewRoomPrivacyPlaceholder': 'Privacy',
      'socialNewRoomDescriptionPlaceholder': 'Description',
      'socialNewRoomCreateCta': 'Create Room',
      'socialNewRoomCancel': 'Cancel',
      'socialLiveRoomName': 'Riya Music Room',
      'socialLiveRoomTimeRemaining': 'End in 43:44 min',
      'socialLiveRoomNewRequests': '33 New Requests',
      'socialLiveRoomRemixBeat': 'Remix this beat in 30s',
      'socialLiveRoomAddComment': 'Add comment',
      'socialLiveRoomAddFriend': 'Add Friend',
      'socialLiveRoomJoined': 'Joined',
      'socialLiveRoomAccept': 'Accept',
      'socialCreateTitle': 'Create',
      'socialCreateDescription':
          'Share a new story or go live to reach your community.',
      'socialCreateTrackTitle': 'Fall in love with you...',
      'socialCreateEffects': 'Effects',
      'socialCreateUpload': 'Upload',
      'socialCreateMode60s': '60s',
      'socialCreateMode15s': '15s',
      'socialCreateModeText': 'Text',
      'socialTextPostSelectStyleTitle': 'Select a style',
      'socialTextPostYourStory': 'Your Story',
      'socialTextPostAddMusic': 'Add music',
      'socialTextPostPosting': 'Posting...',
      'socialTextPostPreviewPlaceholder': 'Preview',
      'socialCreateModePhoto': 'Photo',
      'socialCreateModeVideo': 'Video',
      'socialCreateModeLive': 'Live',
      'socialLiveEndTitle': 'End LIVE?',
      'socialLiveEndSubtitle': 'Share your LIVE for getting more viewers.',
      'socialLiveEndNow': 'End now',
      'socialLiveSavedMessage':
          'Your live session has been saved successfully. You can download it from here.',
      'socialLivePreparingDownload':
          'Preparing your download link. Please wait…',
      'socialLiveDownloadPrepareFailed':
          'Could not prepare your download link. Please try again later.',
      'socialLiveDismiss': 'Dismiss',
      'download': 'Download',
      'socialCreateModeAudio': 'Audio',
      'socialCreateModeTemplates': 'Templates',
      'socialCreateModeBusiness': 'Tag Business',
      'socialCreateTryAR': 'Try AR',
      'socialCreateTryVote': 'Try Vote',
      'socialCreateTryEmotions': 'Try Emotions',
      'socialCreateTryChallenge': 'Try Challenge',
      'socialProfileTitle': 'My Profile',
      'socialProfileDescription':
          'Review your activity, insights, and account settings.',
      'socialProfileName': 'Jenny Wilson',
      'socialProfileBio': 'I am a Developer 50%, Artist 30%, Runner 20%',
      'socialProfilePersona': 'Family Person',
      'socialProfileEdit': 'Edit',
      'socialProfileShare': 'Share & Earn',
      'socialProfileInfluencerCta': 'Become an influencer',
      'socialProfileTabPosts': 'My Post',
      'socialProfileSubTabAllVideos': 'All Videos',
      'socialProfileSubTabImages': 'Images',
      'socialProfileSubTabPrivateVideos': 'Private Videos',
      'socialProfileSubTabLiked': 'Liked',
      'socialProfileTabRooms': 'Room',
      'socialProfileTabEffects': 'Effects',
      'socialProfileTabSaved': 'Saved',
      'socialProfileTabDrafts': 'Draft',
      'socialProfileStatPosts': 'Post',
      'socialProfileStatFollowers': 'Followers',
      'socialProfileStatFollowings': 'Followings',
      'socialProfileStatLiked': 'Liked',
      'socialProfileMessage': 'Message',
      'socialProfileUnfollow': 'Unfollow',
      'socialProfileUnfollowConfirmTitle': 'Unfollow?',
      'socialProfileUnfollowConfirmMessage':
          'Are you sure you want to unfollow this user?',
      'cancel': 'Cancel',
      'socialProfileSettingsTitle': 'Settings & Activity',
      'socialProfileSettingsCreateNewProfile': 'Create new Profile or Page',
      'socialProfileSettingsCreateNewProfileSubtitle':
          'Switch between profiles with one login',
      'socialProfileSettingsPrivacyPolicy': 'Privacy & Policy',
      'privacyPolicyTitle': 'Privacy & Policy',
      'privacyPolicyReadMore': 'Read more',
      'privacyPolicyConnectSupport': 'Connect to support system',
      'privacyPolicyPlaceholderText':
          'Lorem ipsum is placeholder text commonly used in the graphic, print, and publishing industries for previewing layouts and visual mockups.',
      'socialProfileSettingsLanguage': 'Language',
      'socialProfileSettingsHelpFeedback': 'Help and feedback',
      'socialProfileSettingsReferFriend': 'Refer A Friend',
      'socialProfileSettingsLogout': 'Logout',
      'socialProfileBecomeInfluencer': 'Become an influencer',
      'socialProfileAllneedaStudio': 'Allneeda Studio',
      // Allneeda Studio
      'allneedaStudioTitle': 'Allneeda Studio',
      'allneedaStudioTabPosts': 'Posts',
      'allneedaStudioTabLive': 'LIVE',
      'allneedaStudioStartCreating': 'Start creating',
      'allneedaStudioSectionAnalytics': 'Analytics',
      'allneedaStudioAnalyticsMetricAnalytics': 'Analytics',
      'allneedaStudioAnalyticsMetricNetFollowers': 'Net followers',
      'allneedaStudioAnalyticsMetricLikes': 'Likes',
      'allneedaStudioSectionInspiration': 'Inspiration',
      'allneedaStudioInspirationTabTopics': 'Trending topics',
      'allneedaStudioInspirationTabPosts': 'Trending posts',
      'allneedaStudioInspirationTabCreators': 'Trending creators',
      'allneedaStudioInspirationCtaMore': 'Get more inspiration',
      'allneedaStudioInspirationTrendingTitle1':
          'Grammy Awards Winners Discussed',
      'allneedaStudioInspirationTrendingTitle2': 'Best Dressed at Met Gala',
      'allneedaStudioInspirationTrendingTitle3': 'Summer Fashion Trends 2025',
      'allneedaStudioInspirationTrendingTitle4': 'Sustainable Fashion Brands',
      'allneedaStudioInspirationTrendingTitle5': 'Street Style Inspiration',
      'allneedaStudioSectionMonetization': 'Monetization',
      'allneedaStudioMonetizationCardMarketplaceTitle': 'Creator Marketplace',
      'allneedaStudioMonetizationCardMarketplaceDescription':
          'Collaborate with brands on paid campaigns on t.',
      'allneedaStudioMonetizationCardRewardsTitle': 'Creator Rewards Program',
      'allneedaStudioMonetizationCardRewardsDescription':
          'Create videos that are 1 minute or longer to get...',
      'allneedaStudioMonetizationIconSubscription': 'Subscription',
      'allneedaStudioMonetizationIconWorkWithArtists': 'Work with Artists',
      'allneedaStudioMonetizationIconVideoGifts': 'Video Gifts',
      'allneedaStudioMonetizationIconShopSeller': 'Allneeda Shop for Seller',
      'allneedaStudioMonetizationIconShopCreator': 'Allneeda Shop for Creator',
      'allneedaStudioMonetizationCtaMoreWays': 'More ways to get paid',
      'allneedaStudioMonetizationLearnMore': 'Learn more',
      'allneedaStudioSectionCreatorAcademy': 'Creator Academy',
      'allneedaStudioCourseFilmTv': 'Film & TV Content',
      'allneedaStudioCourseSpotlight': 'Creator Spotlight',
      'allneedaStudioCourseMonetization': 'Monetization on Allneeda',
      'allneedaStudioLiveReadyTitle': 'Ready for LIVE?',
      'allneedaStudioLiveReadyBody': 'Lorem Ipsum is simply dummy text',
      'allneedaStudioLiveReadyBullet': 'Lorem Ipsum is simply dummy text',
      'allneedaStudioLiveSectionLiveAcademy': 'LIVE Academy',
      'allneedaStudioLiveSectionSuggestedCreators': 'Suggested creators',
      'allneedaStudioLiveBadgeLive': 'Live',
      'allneedaStudioLiveSuggestedDescription':
          'Lorem Ipsum is simply dummy text',
      'allneedaStudioStartLive': 'Start Live',
      'allneedaStudioSettingsTitle': 'Settings',
      'allneedaStudioSettingsAdTitle': 'Ad Settings',
      'allneedaStudioSettingsAdDescription':
          'With this settings on, you\'ll be able to allow advertisers to use your post in their ads. You can manage how advertisers can use your content under "..." > "Ad settings" on each of your posts.',
      'allneedaStudioSettingsCopyrightTitle': 'Video sound copyright check',
      'allneedaStudioSettingsCopyrightDescription':
          'Your posts will be checked for copyright infringement. This can help prevent your posts from being muted.',
      'allneedaStudioSettingsInspirationTitle': 'Creation Inspiration settings',
      'allneedaStudioSettingsInspirationDescription':
          'When this is turned on, your videos may appear in the Creation Inspiration section of Allneeda Studio.',
      'allneedaStudioSettingsAnnouncementsTitle': 'Announcement settings',
      'allneedaStudioSettingsAnnouncementsDescription':
          'With this settings on, you\'ll see key announcements and updates within Allneeda Studio.',
      'allneedaStudioSettingsMonetizationSection': 'Monetization',
      'allneedaStudioSettingsCurrencyTitle': 'Currency',
      'allneedaStudioSettingsCurrencyValueUsd': 'USD',
      'allneedaStudioSettingsDisplaySpotlightTitle':
          'Display in creator spotlight',
      'allneedaStudioSettingsDisplaySpotlightDescription':
          'Allow Allneeda to feature you and the monetization programs you\'ve joined in the "Monetization" > "Creator spotlight" section.',
      'allneedaStudioSettingsSubmit': 'Submit',
      'allneedaStudioCurrencyTitle': 'Currency',
      'allneedaStudioCurrencyDescription':
          'Choose the currency used to display your earnings and monetization insights in Allneeda Studio.',
      'allneedaStudioCurrencyUsd': 'US Dollar',
      'allneedaStudioCurrencyEur': 'Euro',
      'allneedaStudioCurrencyGbp': 'British Pound',
      'allneedaStudioCurrencyAud': 'Australian Dollar',
      'allneedaStudioCurrencyCad': 'Canadian Dollar',
      'allneedaStudioCurrencyInr': 'Indian Rupee',
      // Create Profile page
      'socialCreateProfileTitle': 'Create',
      'socialCreateProfileQuestion': 'Which option is best for you?',
      'socialCreateProfilePersonalTitle': 'Personal',
      'socialCreateProfilePersonalSubtitle':
          'Use another personal profile to explore Showtok.',
      'socialCreateProfileProfessionalTitle': 'Professional',
      'socialCreateProfileProfessionalSubtitle':
          'Build a public presence of promote your brand or business.',
      'socialCreateProfileNext': 'Next',
      // Personal Profile Setup page
      'socialPersonalProfileSetupTitle': 'Personal',
      'socialPersonalProfileSetupPageTitle':
          'Get started with personal profile',
      'socialPersonalProfileSetupDescription':
          'Get creative by adding a profile picture and name. You can edit this later.',
      'socialPersonalProfileSetupLearnMore': 'Learn more',
      'socialPersonalProfileSetupNameLabel': 'Name',
      'socialPersonalProfileSetupNameHint': 'profile name',
      'socialPersonalProfileSetupNameHelper':
          'This is your display name when you post, comment or do anything under this profile.',
      'socialPersonalProfileSetupSeeAllOptions': 'See all options',
      'socialPersonalProfileSetupNext': 'Next',
      // Profile selection dialog
      'socialProfileSelectionDialogTitle': 'Select an option to learn more',
      'socialProfileSelectionPersonalTitle': 'Create a personal profile',
      'socialProfileSelectionPersonalDescription':
          'Start fresh with a new friends list.',
      'socialProfileSelectionProfessionalTitle': 'Create a public page',
      'socialProfileSelectionProfessionalDescription':
          'Start fresh and build a public presence.',
      // Personal Profile Complete page
      'socialPersonalProfileCompleteTitle': 'Personal',
      'socialPersonalProfileCompletePageTitle': 'Important profile information',
      'socialPersonalProfileCompleteInfo1Title': 'Control your settings',
      'socialPersonalProfileCompleteInfo1Description':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      'socialPersonalProfileCompleteInfo2Title': 'Be mindful of your activity',
      'socialPersonalProfileCompleteInfo2Description':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      'socialPersonalProfileCompleteInfo3Title': 'Accessing your profile',
      'socialPersonalProfileCompleteInfo3Description':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      'socialPersonalProfileCompleteInfo4Title': 'Hide your info is used',
      'socialPersonalProfileCompleteInfo4Description':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      'socialPersonalProfileCompleteCreateProfile': 'Create Profile',
      // Personal Profile Loader page
      'socialPersonalProfileLoaderText': 'Setting up your profile...',
      // Professional Profile Setup page
      'socialProfessionalProfileSetupTitle': 'Professional',
      'socialProfessionalProfileSetupPageTitle': 'Get started with a page',
      'socialProfessionalProfileSetupDescription':
          'Use the name of your business, brand or organisations, or a name that helps explain your page.',
      'socialProfessionalProfileSetupLearnMore': 'Learn more',
      'socialProfessionalProfileSetupNameLabel': 'Name',
      'socialProfessionalProfileSetupNameHint': 'page name',
      'socialProfessionalProfileSetupSeeAllOptions': 'See all options',
      'socialProfessionalProfileSetupNext': 'Next',
      // Professional Profile Category page
      'socialProfessionalProfileCategoryTitle': 'Professional',
      'socialProfessionalProfileCategoryPageTitle':
          'What category best describes {pageName}?',
      'socialProfessionalProfileCategoryDescription':
          'Choose one category to show on your Page. You can add two extra categories to improve search results.',
      'socialProfessionalProfileCategorySearchHint': 'Search for categories',
      'socialProfessionalProfileCategoryPopular': 'Popular categories',
      'socialProfessionalProfileCategoryCreate': 'Create',
      // Professional Profile Complete page
      'socialProfessionalProfileCompleteTitle': 'Professional',
      'socialProfessionalProfileCompletePageTitle':
          'Finish setting up your page',
      'socialProfessionalProfileCompleteDescription':
          "Success! You've created {{name}}. Now add more details to help people connect with you.",
      'socialProfessionalProfileCompleteNext': 'Next',
      'socialProfessionalProfileCompleteContinue': 'Continue',
      // Professional Profile Customise page
      'socialProfessionalProfileCustomiseTitle': 'Professional',
      'socialProfessionalProfileCustomisePageTitle': 'Customise your page',
      'socialProfessionalProfileCustomiseDescription':
          'Your profile picture is one of the first things that people see. Try using your logo or a simple image that people can easily associate with you.',
      'socialProfessionalProfileCustomiseNext': 'Next',
      'socialProfessionalProfileInviteTitle': 'Professional',
      'socialProfessionalProfileInvitePageTitle': 'Invite friends',
      'socialProfessionalProfileInviteDescription':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      'socialProfessionalProfileInviteSearch': 'Search',
      'socialProfessionalProfileInviteNext': 'Next',
      'socialProfessionalProfileInviteContactsLoading': 'Loading contacts…',
      'socialProfessionalProfileInviteContactsDenied':
          'Contacts access is needed to show people from your address book.',
      'socialProfessionalProfileInviteContactsEmpty': 'No contacts found.',
      'socialProfessionalProfileInviteOpenSettings': 'Open settings',
      'socialProfessionalProfileInviteRetry': 'Try again',
      'socialProfessionalProfileInviteNoPhone': 'No phone or email',
      // Professional Profile Notifications page
      'socialProfessionalProfileNotificationsTitle': 'Professional',
      'socialProfessionalProfileNotificationsPageTitle':
          'Stay informed about your page',
      'socialProfessionalProfileNotificationsDescription':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      'socialProfessionalProfileNotificationsPageNotificationsTitle':
          'Page notifications on your profile',
      'socialProfessionalProfileNotificationsPageNotificationsDescription':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      'socialProfessionalProfileNotificationsMarketingEmailsTitle':
          'Marketing and promotional emails about your page',
      'socialProfessionalProfileNotificationsMarketingEmailsDescription':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s',
      'socialProfessionalProfileNotificationsCreate': 'Create',
      'socialChallengesTitle': 'Challenges and Earn SP',
      'socialChallengesShort': 'Challenges',
      'socialChallengesPeopleThink': 'People think you are good in',
      'socialChallengesViewEarnings': 'View Earnings',
      'socialChallengesCompleteMoreTasks': 'Complete More Task To Earn SP',
      'socialChallengesFitnessChallenge': 'Fitness Challenge from Riya',
      'socialChallengesMusicChallenge': 'Music Challenge form Priyansh',
      'socialChallengesCodingChallenge': 'Coding challenge from Sudhanshu',
      'socialBecomeCreatorTitle': 'Become an influencer',
      'socialBecomeCreatorStepIdentity': 'Identity Verification',
      'socialBecomeCreatorStepTax': 'Tax Information',
      'socialBecomeCreatorStepBank': 'Bank Account Details',
      'socialBecomeCreatorStepBusiness': 'Business Documents',
      'socialBecomeCreatorIdentitySubtitle':
          'Upload any of the following documents',
      'socialBecomeCreatorSelectPlaceholder': 'Select....',
      'socialBecomeCreatorUploadLabel': 'Upload',
      'socialBecomeCreatorNext': 'Next',
      'socialBecomeCreatorCancel': 'Cancel',
      'socialBecomeCreatorTaxBadge': '(Required for earning)',
      'socialBecomeCreatorDocTypePassport': 'Passport',
      'socialBecomeCreatorDocTypeDriversLicense': 'Driver\'s License',
      'socialBecomeCreatorDocTypeNationalId': 'National ID',
      'socialBecomeCreatorDocTypeTaxId': 'Tax ID',
      'socialBecomeCreatorDocTypeBusinessLicense': 'Business License',
      'socialBecomeCreatorDocTypeTin': 'Tax Identification Number (TIN)',
      'socialBecomeCreatorDocTypeSsn': 'Social Security Number (SSN)',
      'socialBecomeCreatorBankSectionTitle': 'Add Your Bank Account Details',
      'socialBecomeCreatorBankSectionSubtitle':
          'To receive payments, you’ll need to link your bank account.',
      'socialBecomeCreatorFieldBankName': 'Bank name',
      'socialBecomeCreatorFieldAccountNumber': 'Account number',
      'socialBecomeCreatorFieldAccountType':
          'Account type (e.g., savings, current...)',
      'socialBecomeCreatorFieldAccountHolder': 'Account holder’s name',
      'socialBecomeCreatorFieldRoutingNumber': 'Routing number',
      'socialBecomeCreatorBusinessDocRegistration':
          'Business registration certificate',
      'socialBecomeCreatorBusinessDocTax': 'Tax registration certificate',
      'socialBecomeCreatorBusinessDocAddress': 'Proof of business address',
      'socialFeatureComingSoon': 'Feature coming soon.',
      'socialChatOnline': 'ONLINE',
      'socialChatOffline': 'OFFLINE',
      'socialChatDeletedMessage': 'You deleted this message',
      'socialChatTypePlaceholder': 'Type here..',
      'socialChatYouLabel': 'You',
      'socialChatStatusLabel': 'Status',
      'socialChatAttachmentPhoto': 'Photo',
      'socialChatAttachmentVideo': 'Video',
      'socialInboxTitle': 'Inbox',
      'inboxFollowBack': 'Follow Back',
      'inboxAccept': 'Accept',
      'inboxDecline': 'Decline',
      'inboxReject': 'Reject',
      'inboxLiveEnded': 'This live session has ended',
      'inboxRemix': 'Remix',
      'inboxReEcho': 'Re-Echo',
      'inboxBecomeInfluencer': 'Become an influencer',
      'inboxFollowing': 'Following',
      'inboxHide': 'Hide',
      'inboxBlock': 'Block',
      'socialSearchPlaceholder': 'Search',
      'socialFilterAll': 'All',
      'socialFilterUnread': 'Unread',
      'socialFilterLocked': 'Locked chats',
      'socialFilterGroups': 'Groups',
      'socialFilterArchived': 'Archived',
      'socialCallStatusCalling': 'Calling...',
      'socialCallStatusOngoing': 'Ongoing call',
      'socialCallSpeaker': 'Speaker',
      'socialCallMute': 'Mute',
      'socialCallAddParticipant': 'Add',
      'socialCallSearch': 'Search',
      'socialCallFlip': 'Flip',
      'socialCallEnd': 'End',
      'socialCallVideo': 'Video',
      'socialContactInfoTitle': 'Contact info',
      'socialContactActionAudio': 'Audio',
      'socialContactActionVideo': 'Video',
      'socialContactActionSearch': 'Search',
      'socialContactToggleUnread': 'Unread',
      'socialContactToggleArchive': 'Archive',
      'socialContactToggleLockChat': 'Lock chat',
      'socialContactToggleSubtitle': 'Lorem Ipsum is simply dummy text.',
      'socialContactOptionDisappearing': 'Disappearing messages',
      'socialContactOptionMute': 'Mute notification',
      'socialContactOptionOff': 'Off',
      'socialContactOptionNo': 'No',
      'socialContactGroupsTitle': '{count} Groups in common',
      'socialContactCreateGroup': 'Create group with {name}',
      'socialContactGroupMembers': '{members}',
      'socialContactShare': 'Share contact',
      'socialContactAddFavourites': 'Add to Favourites',
      'socialContactExportChat': 'Export chat',
      'socialContactClearChat': 'Clear chat',
      'socialContactBlock': 'Block {name}',
      'socialContactReport': 'Report {name}',
      'socialDisappearTitle': 'Disappearing messages',
      'socialDisappearDescription':
          'All new messages in this chat will disappear after the selected duration',
      'socialDisappear24Hours': '24 Hours',
      'socialDisappear7Days': '7 Days',
      'socialDisappear90Days': '90 Days',
      'socialDisappearOff': 'Off',
      'socialMuteTitle': 'Mute notification',
      'socialMuteDescription': 'Choose how long to mute this chat.',
      'socialMute8Hours': '8 Hours',
      'socialMute1Week': '1 Week',
      'socialMute4Weeks': '4 Weeks',
      'socialMuteAlways': 'Always',
      'socialMuteRowLabelNo': 'No',
      'socialContactDisappearing': 'Disappearing messages',
      'socialContactMute': 'Mute notification',
      'socialContactBlockAction': 'Block',
      'socialContactReportAction': 'Report',
      'socialBlockTitle': 'Block {name}?',
      'socialBlockDescriptionOne':
          'The last 5 messages from this group will be forwarded to moneychat. No one in this group will be notified.',
      'socialBlockDescriptionTwo':
          'If you report and exit, your chat with this group will be deleted from this device only.',
      'socialBlockConfirm': 'Block',
      'socialReportTitle': 'Report {name}?',
      'socialReportDescriptionOne':
          'The last 5 messages from this group will be forwarded to moneychat. No one in this group will be notified.',
      'socialReportDescriptionTwo':
          'If you report and exit, your chat with this group will be deleted from this device only.',
      'socialReportConfirm': 'Report',
      'dashboardFollow': 'Follow',
      'dashboardFollowing': 'Following',
      'orderNowStoreName': 'Store Name',
      'ourPartnersTitle': 'Our Partners',
      'ourPartnersSubtitle': 'Choose your stripe_payment_social partner',
      'partnerDialogDoordash': 'Show DoorDash Restaurants (API)',
      'partnerDialogGrubhub': 'Show Grubhub Restaurants (API)',
      'partnerDialogUberEats': 'Show Uber Eats Restaurants (API)',
      'foodServicesTitle': 'Food Services',
      'foodServicesSubtitle':
          'Choose how you\'d like to order stripe_payment_social',
      'servicesOrderNow': 'Order Now',
      'servicesCatering': 'Catering',
      'servicesFoodTruck': 'Food Truck for Event',
      'foodItemsTitle': 'Food Items',
      'commonSeeAll': 'See all',
      'foodCategoryPizzas': 'Pizzas',
      'foodCategoryBurgers': 'Burgers',
      'foodCategoryAlcohol': 'Alcohol',
      'foodCategoryChinese': 'Chinese',
      'foodCategoryDrinks': 'Drinks',
      'foodCategoryDessert': 'Dessert',
      'foodCategoryTacos': 'Tacos',
      'foodCategoryTandoori': 'Tandoori',
      'foodCategorySalads': 'Salads',
      'foodCategorySouthIndian': 'South Indian',
      'foodCategoryNorthIndian': 'North Indian',
      'foodCategorySandwichesWraps': 'Sandwiches & Wraps',
      'foodCategoryMomos': 'Momos',
      'foodCategoryBiryani': 'Biryani',
      'foodCategoryJuices': 'Juices',
      'foodCategoryCakes': 'Cakes',
      'foodCategoryIceCream': 'Ice Cream',
      'foodCategoryTeaCoffee': 'Tea , Coffee',
      'allCategories': 'All Categories',
      'alcoholAgeVerificationTitle':
          'Confirm your age once to order from alcohol from appname',
      'alcoholAgeVerificationCheck1':
          'You must be of legal drinking age to order from alcohol from appname.',
      'alcoholAgeVerificationCheck2':
          'As per Govt. guidelines, you have to upload a Govt. ID to verify your age.',
      'alcoholAgeVerificationButton': 'SELECT A GOVT ID',
      'alcoholAgeVerificationDisclaimer':
          'You must be at least 21 years of age as per Govt guidelines',
      'foodStoreDetailTitle': 'All Pizzas',
      'foodStoreDetailClearFilter': 'Clear Filter',
      'foodStoreDetailMinutes': 'Mins',
      'foodStoreItemChickenTikka': 'Chicken Tikka Pizza',
      'foodStoreItemMexicanGreenWave': 'Mexican Green Wave',
      'foodStoreItemFarmhouse': 'Farmhouse Supreme Pizza',
      'foodStoreItemPepperoniBlast': 'Pepperoni Blast Pizza',
      'foodStoreItemCheesyMargherita': 'Cheesy Margherita Pizza',
      'foodStoreItemTandooriPaneer': 'Tandoori Paneer Pizza',
      'foodStoreDetailSearchHint': 'Search menu',
      'foodStoreFilterTitle': 'Filter your search',
      'foodStoreFilterOffers': 'Offers',
      'foodStoreFilterDelivery': 'Delivery',
      'foodStoreFilterPickUp': 'Pick Up',
      'foodStoreFilterOffer': 'Offer',
      'foodStoreFilterOnlinePayment': 'Online payment available',
      'foodStoreFilterDeliverTime': 'Deliver Time',
      'foodStoreFilterPricing': 'Pricing',
      'foodStoreFilterRating': 'Rating',
      'foodStoreFilterPriceLow': '\$',
      'foodStoreFilterPriceMid': '\$\$',
      'foodStoreFilterPriceHigh': '\$\$\$',
      'foodStoreFilterDeliveryFast': '10-15 min',
      'foodStoreFilterDeliveryMedium': '20 min',
      'foodStoreFilterDeliverySlow': '30 min',
      'foodStoreFilterApply': 'Apply',
      'foodStoreFilterClear': 'Clear Filter',
      'foodEventDetailsTitle': 'Tell us about your event',
      'foodEventDetailsSubtitle':
          'We’ll match you with the best catering options.',
      'foodEventDetailsEventTypeLabel': 'Event Type',
      'foodEventDetailsEventTypeHint': 'Select Event Type',
      'foodEventDetailsEventTypeHelp':
          'Eg. Birthday, Wedding, Corporate Event, House Party etc',
      'foodEventDetailsDateTimeLabel': 'Date & Time',
      'foodEventDetailsDateTimeHint': 'Select Event Date & Time',
      'foodEventDetailsDeliveryDateLabel': 'Delivery date',
      'foodEventDetailsDeliveryDateHint': 'Select Delivery Date',
      'foodEventDetailsDeliveryTimeLabel': 'Delivery time',
      'foodEventDetailsDeliveryTimeHint': 'Select Delivery Time',
      'foodEventDetailsGuestLabel': 'Number of Guests',
      'foodEventDetailsGuestHint': 'Enter Number of Guests',
      'foodEventDetailsGuestHelp': 'e.g., 10–20, 50–100',
      'foodEventDetailsCuisineLabel': 'Cuisine Preference',
      'foodEventDetailsCuisineHint': 'Multiselect Cuisine Preference',
      'foodEventDetailsBudgetLabel': 'Budget per Person',
      'foodEventDetailsBudgetHint': 'Enter like ₹100 – ₹1000+',
      'foodEventDetailsInstructionsLabel': 'Special Instructions',
      'foodEventDetailsInstructionsHint': 'Enter Special Instructions',
      'foodEventDetailsNote':
          'Note: Minimum order must be for 20 guests or ₹2000 total (customizable).',
      'foodEventDetailsContinue': 'Continue',
      'searchFoodPlaceholder': 'Search stripe_payment_social, grocery or etc',
      'filterRatings': 'Ratings',
      'filterUnderThirtyMin': 'Under 30 min',
      'filterPrice': 'Price',
      'filterLatest': 'Latest',
      'allStoresTitle': 'All Stores',
      'noStoresFound': 'No stores found',
      'foodStoreDescription':
          '\$0 delivery fee over \$40, By 11:11 AM Or faster delivery in 32 min.',
      'foodDeliveryTime': 'Fast delivery in 32 min',
      'cateringDeliverLabel': 'Catering Food  Deliver To',
      'cateringAddress': '2438 6th Ave, Ketchikan, Alaska 99901, USA',
      'cateringEventDetailsTitle': 'Event Details :',
      'cateringAddEventDetails': 'Add Event Details',
      'cateringCuisineIndian': '🍛 Indian',
      'cateringCuisineMexican': '🌮 Mexican',
      'cateringCuisineItalian': '🍝 Italian',
      'cateringCuisineAsian': '🍣 Asian',
      'cateringCuisineAmerican': '🍔 American',
      'cateringCuisineHealthy': '🥗 Healthy',
      'cateringCuisineDesserts': 'Desserts',
      'cateringMenusSectionTitle': 'Explore Bulk Catering Menus',
      'cateringMenuSpiceVillaTitle': 'Spice Villa (Indian Cuisine)',
      'cateringMenuSpiceVillaMeta': '⭐ 4.6 | Delivers to: JP Nagar',
      'cateringMenuSpiceVillaMinOrder': '₹2000 min order',
      'cateringMenuSpiceVillaTags': '🎉 Tags: Wedding, Birthday, Housewarming',
      'cateringMenuElRanchoTitle': 'El Rancho (Mexican Cuisine)',
      'cateringMenuElRanchoMeta': '⭐ 4.3 | Delivers to: Indiranagar',
      'cateringMenuElRanchoMinOrder': '₹2500 min order',
      'cateringMenuElRanchoTags':
          '🎉 Tags: House Party, Office Event, Birthday',
      'cateringMenuTrattoriaTitle': 'Trattoria Roma (Italian Cuisine)',
      'cateringMenuTrattoriaMeta': '⭐ 4.5 | Delivers to: Koramangala',
      'cateringMenuTrattoriaMinOrder': '₹2000 min order',
      'cateringMenuTrattoriaTags':
          '🎉 Tags: Anniversary, Birthday, Formal Events',
      'cateringMenuFreshFitTitle': 'Fresh & Fit (Healthy Cuisine)',
      'cateringMenuFreshFitMeta': '⭐ 4.1 | Delivers to: HR Layout',
      'cateringMenuFreshFitMinOrder': '₹2000 min order',
      'cateringMenuFreshFitTags':
          '🎉 Tags: Wellness Retreat, Birthday, Wellness',
      'cateringMenuYinYangTitle': 'Yin & Yang (Asian Cuisine)',
      'cateringMenuYinYangMeta': '⭐ 4.0 | Delivers to: Whitefield',
      'cateringMenuYinYangMinOrder': '₹2500 min order',
      'cateringMenuYinYangTags': '🎉 Tags: Corporate Lunch, Birthday',
      'cateringMenuBurgerBossTitle': 'Burger Boss (American Fast Food)',
      'cateringMenuBurgerBossMeta': '⭐ 4.1 | Delivers to: Malleshwaram',
      'cateringMenuBurgerBossMinOrder': '₹2300 min order',
      'cateringMenuBurgerBossTags': '🎉 Tags: Teen Birthday, House Party',
      'foodTruckDialogTitle': 'Food Truck for Event',
      'foodTruckDialogSubtitle':
          'How would you like to book the stripe_payment_social truck?',
      'foodTruckDialogHint': 'Choose the mode that suits your event',
      'foodTruckDialogCateringTitle': '🎉 Catering',
      'foodTruckDialogCateringSubtitle': 'One person pays for everyone',
      'foodTruckDialogVendingTitle': '🛍️ Vending',
      'foodTruckDialogVendingSubtitle': 'Eaters pay at the event',
      'foodTruckDialogContinue': 'Continue',
      'foodTruckOccasionTitle': 'What\'s the occasion?',
      'foodTruckOccasionOneTime': 'One Time Event',
      'foodTruckOccasionRecurring': 'Recurring Food Service',
      'foodTruckWeddingTitle': 'Wedding',
      'foodTruckWeddingQuestion': 'Is the event a wedding?',
      'foodTruckWeddingYes': 'Yes',
      'foodTruckWeddingNo': 'No',
      'foodTruckCuisineTitle': 'Cuisine Selection',
      'foodTruckCuisineSubtitle':
          'What type of menu options would you like to see?',
      'foodTruckCuisineSelectAll': 'Select All',
      'foodTruckCuisineAsian': 'Asian',
      'foodTruckCuisineBbq': 'BBQ',
      'foodTruckCuisineBeverages': 'Beverages',
      'foodTruckCuisineBreakfast': 'Breakfast',
      'foodTruckCuisineBurgers': 'Burgers',
      'foodTruckCuisineDessert': 'Dessert',
      'foodTruckCuisineHealthy': 'Healthy Food',
      'foodTruckCuisineMediterranean': 'Mediterranean',
      'foodTruckCuisinePizza': 'Pizza',
      'foodTruckCuisineSandwiches': 'Sandwiches',
      'foodTruckCuisineTacos': 'Tacos',
      'foodTruckCuisineOther': 'Other',
      'foodTruckFoodsTitle': 'Foods',
      'foodTruckFoodsSubtitle': 'What would you like to serve?',
      'foodTruckFoodsMealLabel': 'Select a meal:',
      'foodTruckFoodsMealLunch': 'Lunch',
      'foodTruckFoodsMealBreakfast': 'Breakfast',
      'foodTruckFoodsMealDessert': 'Dessert',
      'foodTruckFoodsMealDinner': 'Dinner',
      'foodTruckFoodsDishLabel': 'Select the types of dishes:',
      'foodTruckFoodsDishMain': 'Main',
      'foodTruckFoodsDishSide': 'Side',
      'foodTruckFoodsDishDrink': 'Drink',
      'foodTruckFoodsDishDessert': 'Dessert',
      'foodTruckGuestCountTitle': 'Guest Count',
      'foodTruckGuestCountSubtitle': 'How many guests will you have?',
      'foodTruckGuestCountHint': 'Enter Number',
      'foodTruckGuestCountLabel': 'Guest Count',
      'foodTruckMenuOptionsTitle': 'Foods',
      'foodTruckMenuOptionsSubtitle':
          'What type of menu options would you like to see?',
      'foodTruckMenuOptionsDescription':
          'Choose the types of stripe_payment_social trucks you\'re interested in. Some offer full menus with all options, while others specialize in desserts, drinks, or other treats (like ice cream trucks or coffee carts).',
      'foodTruckMenuOptionsCategoryFood': 'Food',
      'foodTruckMenuOptionsCategoryDessert': 'Dessert',
      'foodTruckMenuOptionsCategoryDrinks': 'Drinks',
      'foodTruckMenuOptionsFoodPizza': 'Pizza',
      'foodTruckMenuOptionsFoodBurgers': 'Burgers',
      'foodTruckMenuOptionsFoodSandwich': 'Sandwich',
      'foodTruckMenuOptionsFoodPasta': 'Pasta',
      'foodTruckMenuOptionsFoodBbq': 'BBQ',
      'foodTruckMenuOptionsFoodGrilled': 'Grilled',
      'foodTruckMenuOptionsFoodNoodles': 'Noodles',
      'foodTruckMenuOptionsFoodWraps': 'Wraps',
      'foodTruckMenuOptionsFoodTacos': 'Tacos',
      'foodTruckMenuOptionsDessertCakes': 'Cakes',
      'foodTruckMenuOptionsDessertPastries': 'Pastries',
      'foodTruckMenuOptionsDessertIceCream': 'Ice Cream',
      'foodTruckMenuOptionsDessertCheesecake': 'Cheesecake',
      'foodTruckMenuOptionsDessertPuddings': 'Puddings',
      'foodTruckMenuOptionsDessertDonuts': 'Donuts',
      'foodTruckMenuOptionsDessertWaffles': 'Waffles',
      'foodTruckMenuOptionsDessertTiramisu': 'Tiramisu',
      'foodTruckMenuOptionsDessertCookies': 'Cookies',
      'foodTruckMenuOptionsDrinkSoftDrink': 'Soft Drink',
      'foodTruckMenuOptionsDrinkCoffee': 'Coffee',
      'foodTruckMenuOptionsDrinkTea': 'Tea',
      'foodTruckMenuOptionsDrinkCocktail': 'Cocktail',
      'foodTruckMenuOptionsDrinkLassi': 'Lassi',
      'foodTruckMenuOptionsDrinkIcedTea': 'Iced Tea',
      'foodTruckMenuOptionsDrinkMocktails': 'Mocktails',
      'foodTruckDateTitle': 'Date',
      'foodTruckDateSubtitle': 'When\'s your event?',
      'foodTruckDateDescription':
          'Haven\'t locked in a date yet? That\'s ok, click Next to skip this step.',
      'foodTruckDateEventDateTimeLabel': 'Event Date & Time',
      'foodTruckDateEventDateTimeHint': 'Select Event Date & Time',
      'foodTruckDateStartDateLabel': 'Start Date',
      'foodTruckDateStartDateHint': 'Select Start Date',
      'foodTruckDateEndDateLabel': 'End Date',
      'foodTruckDateEndDateHint': 'Select End Date',
      'foodTruckDateStartTimeLabel': 'Start Time',
      'foodTruckDateStartTimeHint': 'Select Start Time',
      'foodTruckDateEndTimeLabel': 'End Time',
      'foodTruckDateEndTimeHint': 'Select End Time',
      'foodTruckDateSingleDay': 'Single Day?',
      'foodTruckDateMultipleDays': 'Multiple Days?',
      'foodTruckDateFrequencyQuestion':
          'How often would you like stripe_payment_social service at your location?',
      'foodTruckDateFrequencyHint': 'Daily/Weekly/Monthly/Yearly/Other',
      'foodTruckDateFrequencySheetTitle': 'Select Frequency',
      'foodTruckLocationTitle': 'Location',
      'foodTruckLocationSubtitle': 'Where is your event?',
      'foodTruckLocationAddressLabel': 'Address',
      'foodTruckLocationAddressHint': 'Event Address',
      'foodTruckLocationCityLabel': 'City*',
      'foodTruckLocationCityHint': 'Enter City',
      'foodTruckLocationStateLabel': 'State',
      'foodTruckLocationStateHint': 'Select State',
      'foodTruckLocationStateSheetTitle': 'Select State',
      'foodTruckLocationZipLabel': 'Zip*',
      'foodTruckLocationZipHint': 'Enter ZipCode',
      'foodTruckLocationCountryLabel': 'Country*',
      'foodTruckLocationCountryHint': 'Select Country',
      'foodTruckLocationCountrySheetTitle': 'Select Country',
      'foodTruckLocationNextLabel': 'Submit',
      'foodTruckBudgetTitle': 'Budget',
      'foodTruckBudgetSubtitle': 'What\'s your budget?',
      'foodTruckBudgetAmountLabel': 'Amount',
      'foodTruckBudgetAmountHint': 'Enter Amount',
      'foodTruckContactTitle': 'Contact',
      'foodTruckContactSubtitle': 'How can we reach you?',
      'foodTruckContactNameLabel': 'Your Name',
      'foodTruckContactNameHint': 'Enter Full Name',
      'foodTruckContactEmailLabel': 'Email Address',
      'foodTruckContactEmailHint': 'Enter Email',
      'foodTruckContactPhoneLabel': 'Phone Number',
      'foodTruckContactPhoneHint': 'Enter Phone Number',
      'foodTruckContactConsentText':
          'I agree to receive customer care SMS messages from Roaming Hunger at the number provided related to my event request, including booking calls and reminders. Msg frequency varies. Msg & data rates may apply. Reply STOP to opt-out.',
      'foodTruckContactSubmitLabel': 'Submit',
      'foodTruckAddOnsTitle': 'Add-ons',
      'foodTruckAddOnsSubtitle':
          'Customize your package with extra support for the big day.',
      'foodTruckAddOnsHourlyTitle': 'Hourly Staff Support',
      'foodTruckAddOnsHourlySubtitle':
          'Add team members to help with service and setup.',
      'foodTruckAddOnsCustomTitle': 'Custom Full-Service Package',
      'foodTruckAddOnsCustomSubtitle':
          'Work with our team to create a tailored experience.',
      'foodTruckAddOnsInvoicesTitle': 'Include detailed invoices',
      'foodTruckAddOnsInvoicesSubtitle':
          'Receive itemized invoices for accounting and records.',
      'foodTruckAddOnsConsultationTitle': '30 min planning call',
      'foodTruckAddOnsConsultationSubtitle':
          'Schedule a consultation with our specialists.',
      'foodTruckAddOnsContinue': 'Continue',
      'foodTruckSummaryTitle': 'Request submitted!',
      'foodTruckSummarySubtitle':
          'Our concierge team will reach out shortly to confirm the details.',
      'foodTruckSummaryAddOnLabel': 'Selected add-on',
      'foodTruckSummaryInvoicesLabel': 'Invoices',
      'foodTruckSummaryConsultationLabel': 'Consultation',
      'foodTruckSummaryPrimaryCta': 'Back to Food Services',
      'foodTruckSuccessTitle': 'Thanks for Your Request!',
      'foodTruckSuccessSubtitle':
          'We\'ve received your event details. Now let\'s get your truck rolling.',
      'foodTruckSuccessScheduleMeeting': 'Schedule Meeting',
      'foodTruckWhatHappensNextTitle': '📦 What Happens Next?',
      'foodTruckWhatHappensNextStep1Title': '📩 A Specialist Will Contact You',
      'foodTruckWhatHappensNextStep1Description':
          'Within Allotted time and date, our team will review your request and reach out to confirm details or suggest available trucks.',
      'foodTruckWhatHappensNextStep2Title': '🔍 Truck Matching Begins',
      'foodTruckWhatHappensNextStep2Description':
          'Based on your event type, location, and stripe_payment_social preferences, we\'ll match you with the most suitable stripe_payment_social trucks.',
      'foodTruckWhatHappensNextStep3Title':
          '📞 Final Coordination & Menu Lock-in',
      'foodTruckWhatHappensNextStep3Description':
          'You\'ll be able to chat with your selected truck to finalize the menu, setup needs, and timing.',
      'foodTruckWhatHappensNextStep4Title':
          '💳 Pay & Confirm (For Catering Only)',
      'foodTruckWhatHappensNextStep4Description':
          'If it\'s a catering request, you\'ll receive a secure payment link to confirm your booking.',
      'foodTruckWhatHappensNextNeedItFaster': '📞 Need it faster?',
      'foodTruckWhatHappensNextContactInfo':
          'Call or WhatsApp our team at +91 98765 43210 for urgent requests.',
      'foodTruckWhatHappensNextBackToHome': 'Back to Home',
      // Drawer
      'drawerLogoPlaceholder': 'Logo Here',
      'drawerOrderHistory': 'Order History',
      'drawerPaymentMethods': 'Payment Methods',
      'drawerFoodTruckBookings': 'My Food Truck Bookings',
      'drawerSavedAddresses': 'Saved Addresses',
      'drawerOffersCoupons': 'Offers & Coupons',
      'drawerFavorites': 'My Favorites',
      'drawerInviteRefer': 'Invite & Refer',
      'drawerHelpSupport': 'Help & Support',
      'drawerFaqs': 'FAQs',
      'drawerFeedback': 'Feedback',
      'drawerDownloadShowTok': 'Download ShowTok',
      'drawerLogout': 'Logout',
      'drawerVersionLabel': 'Version',
      // Orders
      'ordersTitle': 'Order History',
      'ordersFilterComingSoon': 'Filters coming soon',
      'ordersTabOngoing': 'Ongoing',
      'ordersTabCompleted': 'Completed',
      'ordersChipAll': 'All',
      'ordersChipFood': '🍔 Food Orders',
      'ordersChipGrocery': '🥦 Grocery Orders',
      'ordersChipShopping': 'Shopping Deals',
      'ordersChipItServices': '💻 IT Services',
      'ordersChipCatering': '🚚 Catering & Truck Services',
      'ordersChipHomeServices': '🧰 Home Services',
      'ordersSectionFoodDelivery': 'Food Delivery',
      'ordersSectionGroceryEssentials': 'Grocery Essentials',
      'ordersSectionShoppingDeals': 'Shopping Deals',
      'ordersFilterByCategory': 'Filter By Category',
      'ordersFilterByStatus': 'Filter By Status',
      'ordersFilterCategoryFood': 'Food Delivery',
      'ordersFilterCategoryGrocery': 'Grocery Essentials',
      'ordersFilterCategoryShopping': 'Shopping Deals',
      'ordersFilterCategoryItServices': 'IT Services',
      'ordersFilterCategoryHomeServices': 'Home Services',
      'ordersButtonTrackOrder': 'Track Order',
      'trackOrderTitle': 'Track Order',
      'trackOrderEstimatedTimeLabel': 'Estimated delivery time',
      'trackOrderStatusReceived': 'Your order has been received',
      'trackOrderStatusPreparing':
          'The restaurant is preparing your stripe_payment_social',
      'trackOrderStatusPickedUp': 'Your order has been picked up for delivery',
      'trackOrderStatusArriving': 'Order arriving soon!',
      'trackOrderOrderedAt': 'Ordered at {date}',
      'trackOrderPickupLocationLabel': 'Pickup Location',
      'trackOrderCourierRole': 'Courier',
      'trackOrderDetailsButton': 'Details',
      'orderDetailsOrderedOn': 'Ordered On: {date}',
      'orderDetailsItems': 'Items: {count} Items',
      'orderDetailsTotal': 'Total Amount: {amount}',
      'orderDetailsStatusPlaced': 'Order Placed',
      'orderDetailsStatusConfirmed': 'Order Confirmed',
      'orderDetailsStatusPacked': 'Order Need to be Packed',
      'orderDetailsStatusShipped': 'Order Shipped',
      'orderDetailsStatusOutForDelivery': 'Out for Delivery',
      'orderDetailsStatusDelivered': 'Delivered',
      'orderDetailsStatusInProgress': 'In Progress..',
      'orderDetailsDeliveryAddress': 'Delivery Address:',
      'orderDetailsContinueShopping': 'Continue Shopping',
      'orderRatingTitle': 'Rate Your Order',
      'orderRatingOrderLabel': 'Order {orderId}',
      'orderRatingQuestion': 'How was your order experience?',
      'orderRatingReviewLabel': 'Write a quick review',
      'orderRatingReviewOptional': '(optional)',
      'orderRatingPlaceholder': 'Write here',
      'orderRatingSubmit': 'Submit Rating',
      'refundTitle': 'Refund',
      'refundTypeLabel': 'Type of issue',
      'refundTypePlaceholder': 'Your issue here',
      'refundCommentLabel': 'Add your comment',
      'refundCommentPlaceholder': 'Description here',
      'refundScreenshotLabel': 'Attach screenshot (optional)',
      'refundUpload': 'Upload',
      'refundSubmit': 'Submit Claim',
      'refundUploadTitle': 'Upload From',
      'refundUploadCamera': 'Camera',
      'refundUploadFiles': 'Files',
      'refundSuccessMessage':
          'Your chargeback request has been submitted successfully.',
      'yourCartTitle': 'Your Cart',
      'yourCartTotal': 'Total Amount:',
      'yourCartCheckout': 'Checkout',
      'yourCartRecentlyOrdered': 'Recently Ordered',
      'yourCartAddToCart': 'Add To Cart',
      'orderNowDialogTitle': 'Order Now',
      'orderNowDialogSubtitle':
          'How would you like to get your stripe_payment_social?',
      'orderNowDialogPickup': 'Pickup',
      'orderNowDialogPickupDescription':
          'You\'ll pick it up from the restaurant',
      'orderNowDialogDelivery': 'Delivery',
      'orderNowDialogDeliveryDescription':
          'Get the order delivered to your Address',
      'pickupConfirmationTitle': 'Pickup Address',
      'pickupConfirmationInShopPickup': 'In-Shop Pickup',
      'pickupConfirmationInstructions':
          'Please make sure to reach the shop 15 minutes after placing your order.\n\nYour stripe_payment_social will be ready for pickup at the counter.',
      'pickupConfirmationTotal': 'Total:',
      'pickupConfirmationTax': 'Tax',
      'pickupConfirmationAmountToBePaid': 'Amount To be paid -',
      'pickupConfirmationConfirmOrder': 'Confirm Order',
      'ordersButtonHelp': 'Help',
      'ordersButtonViewDetails': 'View Details',
      'ordersButtonChatNow': 'Chat Now',
      'ordersButtonReorder': 'Re-Order',
      'ordersButtonRate': 'Rate',
      'ordersButtonRefund': 'Refund',
      'ordersStatusShipped': '✅ Shipped',
      'ordersStatusOutForDelivery': 'Out for Delivery',
      'ordersStatusDelivered': 'Delivered',
      'ordersStatusCompleted': 'Completed',
      'ordersStatusInProgress': 'In-Progress',
      // Favorites page
      'favoritesTitle': 'My Favorites',
      'favoritesTabFood': 'Food',
      'favoritesTabGrocery': 'Grocery',
      'favoritesTabMisc': 'Misc.',
      'favoritesAddButton': 'Add',
      'favoritesPriceLabel': 'Price',
      // Help page
      'helpSupportTitle': 'Help & Support',
      'helpSupportContact': 'Contact us',
      'helpSupportReport': 'Report',
      'helpSupportFaqs': 'FAQ\'s',
      'helpSupportFeedback': 'Feedback',
      'helpSupportAboutApp': 'About App',
      'helpAndFeedbackTitle': 'Help and feedback',
      'helpAndFeedbackFaqs': 'FAQs',
      'helpAndFeedbackSendFeedback': 'Send feedback',
      'helpAndFeedbackChatWithUs': 'Chat with us',
      'helpAndFeedbackContactUs': 'Contact us',
      'helpAndFeedbackFaqQuestion':
          'Q:Lorem ipsum dolor sit amet, consectetur adipiscing?',
      'noFaqsAvailable': 'No FAQs available',
      // Contact & support pages
      'contactSupportChatTitle': 'Chat',
      'contactSupportChatSubtitle': 'Get solutions beamed to your inbox',
      'contactSupportChatNumber': '+1 9551541562',
      'contactSupportCallTitle': 'Phone call',
      'contactSupportCallSubtitle': 'Call us 24 x 7, we will answer you!',
      'contactSupportCallNumber': '+1 9456415214',
      'contactSupportEmailTitle': 'Email',
      'contactSupportEmailSubtitle': 'Get solutions beamed to your inbox',
      'contactSupportEmailAddress': 'support@name.in',
      'chatSupportDateLabel': '19 Jul, 2025',
      'chatSupportSupportLabel': 'Support',
      'chatSupportUserLabel': 'User',
      'chatSupportMessageSupportIntro': 'Hi there, how can we help you today?',
      'chatSupportMessageUserOrderQuestion':
          'I have a question about my recent order.',
      'chatSupportMessageSupportOrderRequest':
          'Sure, I can help with that. Could you please provide your order number?',
      'chatSupportMessageUserOrderNumber': 'It\'s #123456789.',
      'chatSupportTimestamp': '11:44 AM',
      'chatSupportComposerPlaceholder': 'Type here...',
      'chatSupportCustomerCare': 'Customer care',
      'reportIssueTitle': 'Report an Issue?',
      'reportIssueTypeLabel': 'Type of Issue',
      'reportIssueTypeValue': 'Food Quality Issue',
      'reportIssueDescriptionLabel': 'Issue Description',
      'reportIssueDescriptionValue':
          'The stripe_payment_social is stale, undercooked, overcooked, or otherwise not fresh and up to standard.',
      'reportIssueAttachmentLabel': 'Attach Screenshot (Optional)',
      'reportIssueUploadButton': 'Upload',
      'reportIssueSubmitButton': 'Submit Issue',
      'reportIssueSuccessMessage':
          'Your issue has been submitted successfully.',
      'reportIssueTypeRequired': 'Please enter issue type',
      'reportIssueDescriptionRequired': 'Please enter issue description',
      'faqCategoriesTitle': 'FAQ\'s Categories',
      'faqCategoryOrders': 'Orders',
      'faqCategoryPayments': 'Payments',
      'faqCategoryDelivery': 'Delivery',
      'faqCategoryAccount': 'Account',
      'faqCategoryReceipts': 'Receipts',
      'faqCategoryOther': 'Other',
      'faqDetailTitle': 'FAQ\'s',
      'faqSearchPlaceholder': 'Search for help',
      'faqQuestion1': '1. How does this app work?',
      'faqAnswer1':
          'You can browse and order stripe_payment_social, groceries, or products — all from one single app. Choose your category, explore items, and get them delivered to your doorstep.',
      'faqQuestion2':
          '2. Can I place orders from different categories at the same time?',
      'faqAnswer2':
          'Yes! You can add items from stripe_payment_social, grocery, or shopping into your cart. Each order will be processed separately based on the category.',
      'faqQuestion3': '3. How do I track my order?',
      'faqAnswer3':
          'Go to the "Orders" tab in the bottom menu. You can see live tracking for stripe_payment_social and grocery orders, and shipment tracking for shopping deliveries.',
      'faqQuestion4':
          '4. Why are my stripe_payment_social and grocery items delivered separately?',
      'faqAnswer4':
          'Each service has different delivery partners and timelines, so they may arrive at different times even if ordered together.',
      'faqQuestion5': '5. What payment methods are accepted?',
      'faqAnswer5':
          'We accept UPI, credit/debit cards, net banking, and wallets. COD is available for groceries and shopping, but not for stripe_payment_social delivery.',
      'faqQuestion6': '6. How do I request a refund or cancel an order?',
      'faqAnswer6':
          'Go to "Orders", select the item, and tap "Help" or "Cancel". Refunds are processed based on the status and type of item.',
      'aboutAppTitle': 'About Us',
      'aboutAppIntroHeading':
          'Welcome to App – Where Every Stay Feels Like Home.',
      'aboutAppIntroBody':
          'We\'re redefining how the world travels. App is a trusted platform that connects travelers with unique stays, cozy homes, and unforgettable experiences in destinations across the country — and beyond.',
      'aboutAppBodySecond':
          'Whether you\'re planning a weekend getaway, a work-from-anywhere stay, or an extended holiday, we make it easy to find the perfect space. From beachfront villas to mountain cottages, city apartments to countryside homes — there\'s something for everyone.',
      'aboutAppBodyThird':
          'With verified hosts, secure bookings, and 24/7 customer support, App ensures every trip is smooth, safe, and memorable.',
      'aboutAppBodyConclusion': 'Discover. Book. Belong. Anywhere.',
      'aboutAppTagline': 'Stay Anywhere, Feel at Home',
      'aboutAppLogoLabel': 'Logo Here',
      'paymentMethodsTitle': 'Payment Method',
      'paymentMethodsSavedTitle': 'Saved Cards',
      'paymentMethodsAddCard': 'Add New Card',
      'paymentMethodsDefaultBadge': 'Default',
      'addCardTitle': 'Add New Card',
      'addCardSubtitle': 'Add Debit or Credit Card',
      'addCardNumberLabel': 'Card Number',
      'addCardExpiryLabel': 'Expiry Date',
      'addCardSecurityCodeLabel': 'Security Code',
      'addCardSaveCta': 'Save Card Details',
      'addCardSuccessTitle': 'Congratulations!',
      'addCardSuccessMessage': 'Your new card has been added.',
      'foodTruckBookingsTitle': 'My Truck Bookings',
      'foodTruckBookingId': 'Booking ID',
      'foodTruckTruckName': 'Truck Name',
      'foodTruckCuisineType': 'Cuisine Type',
      'foodTruckBookingType': 'Booking Type',
      'foodTruckEventDate': 'Event Date',
      'foodTruckTimeSlot': 'Time Slot',
      'foodTruckGuestCount': 'Guest Count',
      'foodTruckStatus': 'Status',
      'foodTruckEventType': 'Event Type',
      'foodTruckVenueAddress': 'Venue Address',
      'foodTruckSpecialNotes': 'Special Notes',
      'foodTruckAmountPaid': 'Amount Paid:',
      'foodTruckTrackDetails': 'Track Details',
      'foodTruckDownloadInvoice': 'Download Invoice',
      'foodTruckStatusInProgress': 'In Progress',
      'foodTruckBookingDetailsTitle': 'Truck Booking Details',
      'foodTruckAmountSummaryTitle': 'Amount & Payment Summary',
      'foodTruckCostPerGuest': 'Cost Per Guest',
      'foodTruckSubtotal': 'Subtotal',
      'foodTruckSetupFee': 'Truck Setup Fee (if any)',
      'foodTruckTaxes': 'Taxes & GST (5%)',
      'foodTruckTotalAmount': 'Total Amount',
      'foodTruckPaymentStatus': 'Payment Status',
      'foodTruckPaymentMode': 'Payment Mode',
      'foodTruckPaymentId': 'Payment ID',
      'foodTruckPaymentDate': 'Payment Date',
      'foodTruckDialogNext': 'Next',
      'foodTruckDialogBack': 'Back',
      'foodTruckDialogCancel': 'Cancel Booking',
      'savedAddressesTitle': 'My Addresses',
      'savedAddressesSavedLabel': 'Saved Address',
      'savedAddressesAddButton': 'Add New Address',
      'savedAddressesDefaultBadge': 'Default',
      'addAddressTitle': 'Add New Address',
      'addAddressNicknameLabel': 'Address Nickname',
      'addAddressNicknameHint': 'Choose one',
      'addAddressFullLabel': 'Full Address',
      'addAddressFullHint': 'Enter your full address',
      'addAddressMakeDefault': 'Make this as a default address',
      'addAddressConfirm': 'Add New Address',
      'addAddressSuccessTitle': 'Congratulations!',
      'addAddressSuccessMessage': 'Your new address has been added.',
      'offersCouponsTitle': 'Offers & Coupons',
      'offersSolidTitle': 'Solid Offers',
      'offersPromoTitle': 'Available Promo Codes',
      'offersCardCodePrefix': 'Use :',
      'offersCopyCodeButton': 'Copy Code',
      'offersCopySuccess': 'Promo code copied to clipboard.',
      'offersCardFruitsTitle': 'Save up to 40% on Fresh Fruits',
      'offersCardDetergentTitle': 'Buy 1 Get 1 Free on Detergents',
      'offersCardDeliveryTitle': 'Free Delivery for Orders ₹199+ Any Items',
      'offersPromoFirstCode': 'Code: FIRST50',
      'offersPromoFirstDescription': '₹50 off on first order',
      'offersPromoFirstMinOrder': 'Min. order: ₹299',
      'offersPromoFirstValidity': 'Valid till: 31 Jul',
      'offersPromoSecondCode': 'Code: MONSOON20',
      'offersPromoSecondDescription': 'Flat 20% off on all items (up to ₹100)',
      'offersPromoSecondMinOrder': 'Min. order: ₹499',
      'offersPromoSecondValidity': 'Valid till: 30 Aug',
      'inviteTitle': 'Invite & Refer',
      'inviteSubtitle':
          'Share your referral code and earn ₹150 when friends place their first order.',
      'inviteRewardsLabel': 'Total Rewards',
      'inviteReferralCodeLabel': 'Your Referral Code',
      'inviteCopyCode': 'Copy Code',
      'inviteCopySuccess': 'Referral code copied to clipboard.',
      'inviteShareCta': 'Invite Friends',
      'inviteFriendsJoined': 'Friends Joined',
      'inviteRewardsEarned': 'Rewards Earned',
      'inviteHowItWorks': 'How it works',
      'inviteStepOne': 'Share your code with friends and family.',
      'inviteStepTwo': 'They get ₹50 off on their first order of ₹299+.',
      'inviteStepThree': 'You earn ₹150 once their order is delivered.',
      'inviteDialogTitle': 'Share Referral Via',
      'inviteDialogWhatsapp': 'WhatsApp',
      'inviteDialogEmail': 'Email',
      'inviteDialogLink': 'Copy Link',
      'inviteDialogFacebook': 'Facebook',
      'inviteHeroTitle': 'Invite Friends & Get Referral Points',
      'inviteHeroSubtitle':
          'Invite your friends and earn with Easygo and get up to \$20',
      // Cart page
      'openCartTitle': 'Open Carts',
      'cartTitle': 'Your Cart',
      'cartViewCart': 'View Cart',
      'cartAddItem': 'Add Item',
      // Restaurant view page
      'restaurantViewTitle': 'Wok & Roll Chinese',
      'restaurantViewDescription':
          'Maecenas sed diam eget risus varius blandit sit amet non magna. Integer posuere erat.',
      'restaurantViewCuisines': 'Cuisines: Chinese, Asian, Thai',
      'restaurantViewDiscountLabel': '25% OFF',
      'restaurantViewPostsLabel': 'Posts',
      'restaurantViewDislikesLabel': 'Dislikes',
      'restaurantViewLikesLabel': 'Likes',
      'restaurantViewRestaurantPostsTab': 'Restaurant Posts',
      'restaurantViewCustomerPostsTab': 'Customer Posts',
      'restaurantViewDeliveryTime': '{minutes} min',
      'restaurantViewViewsLabel': '{views}K',
      // Notifications page
      'notificationsTitle': 'Notifications',
      'notificationsToday': 'Today',
      'notificationsYesterday': 'Yesterday',
      // Pro Biz page
      'proBizTitle': 'Pro Business Account',
      'proBizSubtitle': 'Welcome! Let\'s Create your pro account.',
      'proBizChooseCategory': 'Choose your business category',
      'proBizCategoryFood': 'Food & Beverages',
      'proBizCategoryGrocery': 'Join Grocery',
      'proBizCategoryShopping': 'Create Shopping Store',
      'proBizCategoryIt': 'IT Service Provider',
      'proBizCategoryHomeServices': 'Home Service Provider',
      'proBizCategoryJob': 'Job Provider',
      'proBizLocationNewYork': 'New York',
      'proBizComingSoon': 'Coming soon',
      'jobsComingSoonTitle': 'COMING SOON',
      'jobsComingSoonSubtitle':
          'We\'re crafting tailored job opportunities for you.',
      'groceryTitle': 'Grocery Essentials',
      'groceryCategoriesTitle': 'Grocery Categories',
      'grocerySearchPlaceholder':
          'Search stripe_payment_social, grocery or etc',
      'groceryFilterRatings': 'Ratings',
      'groceryFilterUnder30': 'Under 30 min',
      'groceryFilterPrice': 'Price',
      'groceryFilterLocal': 'Local',
      'groceryAllStoresTitle': 'All Stores',
      'groceryCategoryFruits': 'Fruits',
      'groceryCategoryHousehold': 'Household',
      'groceryCategoryBaby': 'Baby Needs',
      'groceryCategoryVegetables': 'Vegetables',
      'groceryCategoryDrinks': 'Drinks',
      'groceryCategorySnacks': 'Snacks',
      'groceryStoreDeliveryInfo':
          '\$0 delivery fee over \$40, by 11:11 AM or faster delivery in 32 min.',
      'searchTitle': 'Search',
      'searchInputPlaceholder': 'Burger',
      'searchRecentKeywordsTitle': 'Recent Keywords',
      'searchResultsTitle': 'Search Results',
      'searchRestaurantsTitle': 'Hotels / Restaurants',
      'searchFoodsTitle': 'Foods',
      'searchKeywordBurger': 'Burger',
      'searchKeywordRolls': 'Rolls',
      'searchKeywordPizza': 'Pizza',
      'searchKeywordBiryani': 'Biryani',
      'searchSizeLabel': 'Size:',
      'searchQuantityLabel': 'Quantity:',
      'searchRestaurantRoseBurger': 'Rose Burger Restaurant',
      'searchRestaurantAmericanSpicyBurger': 'American Spicy Burger Shop',
      'searchRestaurantCafenio': 'Cafenio Coffee & Burger',
      'searchFoodClassicChickenBurger': 'Classic Chicken Burger',
      'searchFoodPaneerSupremeBurger': 'Paneer Supreme Burger',
      'searchFoodChickenTikkaBurger': 'Chicken Tikka Burger',
      'searchFoodSpicyChickenZinger': 'Spicy Chicken Zinger Burger',
      'cartRecentlyOrdered': 'Recently Ordered',
      'cartTotalAmount': 'Total Amount:',
      'cartCheckout': 'Checkout',
      'cartAddToCart': 'Add To Cart',
      'merchantAppDialogMessage':
          'Your business is very important to us, please download our Merchant app.',
      'merchantAppDialogAppStoreLine1': 'Download on the',
      'merchantAppDialogAppStoreLine2': 'App Store',
      'merchantAppDialogPlayStoreLine1': 'Get it on',
      'merchantAppDialogPlayStoreLine2': 'Google Play',
      'passwordResetSuccessTitle':
          'Your password has been changed successfully',
      'passwordResetSuccessSubtitle':
          'Don\'t worry, we\'ll let you know if there\'s a problem with your account.',
      'passwordResetSuccessRedirectLabel':
          'Redirecting you to home in a few seconds…',
      'passwordResetSuccessCta': 'Continue',
    },
    'ar': {
      'appName': 'السيد أماني',
      'welcome': 'مرحبا',
      'errorGeneric': 'حدث خطأ. يرجى المحاولة مرة أخرى.',
      'errorNetwork': 'خطأ في الشبكة. يرجى التحقق من اتصالك.',
      'buttonSave': 'حفظ',
      'buttonCancel': 'إلغاء',
      'buttonSubmit': 'إرسال',
      'commonNext': 'التالي',
      'commonBack': 'رجوع',
      'commonYes': 'نعم',
      'commonNo': 'لا',
      // Onboarding
      'onboardingSkip': 'تخطي',
      'onboardingNext': 'التالي',
      'onboardingScreen1Title': 'منصة اجتماعية للتواصل',
      'onboardingScreen1Description':
          'منصة اجتماعية للتواصل والمشاركة والنمو معاً.',
      'onboardingScreen2Title': 'مطعم، بقالة، تسوق في مكان واحد',
      'onboardingScreen2Description':
          'تشتهي شيئاً لذيذاً؟ تصفح المطاعم واحصل على وجباتك مباشرة إلى باب منزلك.',
      'onboardingScreen3Title': 'إنشاء مراجعات فيديو قصيرة \n',
      'onboardingScreen3Description':
          'سجل أفكارك وساعد الآخرين على اتخاذ خيارات أفضل. ',
      // Auth/Login
      'authWelcomeTitle': 'هيا نبدأ!',
      'authWelcomeSubtitle': 'ابدأ رحلتك معنا',
      'authSignUp': 'التسجيل',
      'authLogIn': 'تسجيل الدخول',
      'authOrDivider': 'أو',
      'authTermsText': 'بالمتابعة، فإنك توافق على',
      'authTermsLink': 'الشروط والأحكام',
      'authTermsAnd': 'و',
      'authPrivacyLink': 'سياسة الخصوصية',
      // Login page
      'loginOrSignUp': 'تسجيل الدخول أو التسجيل',
      'loginPhoneNumber': 'رقم الهاتف',
      'loginEmail': 'البريد الإلكتروني',
      'loginEmailAddress': 'عنوان البريد الإلكتروني',
      'loginPassword': 'كلمة المرور',
      'loginForgotPassword': 'نسيت كلمة المرور؟',
      'loginContinue': 'متابعة',
      'loginDontHaveAccount': 'ليس لديك حساب؟',
      'loginSignUp': 'التسجيل',
      // Register page
      'registerCreateAccount': 'إنشاء حساب',
      'registerWelcomeSubtitle': 'مرحباً! دعنا نبدأ.',
      'registerFirstName': 'الاسم الأول',
      'registerLastName': 'اسم العائلة',
      'registerPhoneNumber': 'رقم الهاتف',
      'registerDateOfBirth': 'تاريخ الميلاد',
      'registerProfilePhoto': 'صورة الملف الشخصي',
      'registerEnterFirstName': 'أدخل الاسم الأول',
      'registerEnterLastName': 'أدخل اسم العائلة',
      'registerEnterPhoneNumber': 'أدخل رقم الهاتف',
      'registerDatePlaceholder': 'يوم/شهر/سنة',
      'registerAgreeTerms': 'أوافق على جميع',
      'registerTermsConditions': 'الشروط والأحكام',
      'registerSignUp': 'التسجيل',
      'registerAlreadyHaveAccount': 'لديك حساب بالفعل؟',
      'registerLogin': 'تسجيل الدخول',
      // OTP verification page
      'otpVerifyYourNumber': 'تحقق من رقمك',
      'otpEnterCodeDescription': 'أدخل رمز التحقق المكون من 4 أرقام المرسل إلى',
      'otpPhoneNumber': 'رقم الهاتف',
      'otpExpireIn': 'ينتهي في',
      'otpVerifyAndContinue': 'تحقق ومتابعة',
      'otpResendCode': 'إعادة إرسال الرمز',
      // Forgot Password OTP page
      'forgotPasswordOtpTitle': 'رمز التحقق',
      'forgotPasswordOtpDescription':
          'يرجى إدخال رمز التحقق المرسل إلى بريدك الإلكتروني',
      'forgotPasswordOtpResendCode': 'إعادة إرسال الرمز في',
      'forgotPasswordOtpVerifyContinue': 'متابعة',
      // New Password page
      'newPasswordTitle': 'تعيين كلمة مرور جديدة',
      'newPasswordDescription': 'أدخل كلمة مرورك الجديدة هنا للمتابعة مع',
      'newPasswordSetLabel': 'تعيين كلمة المرور',
      'newPasswordPlaceholder': 'أدخل كلمة المرور الجديدة',
      'newPasswordConfirmLabel': 'تأكيد كلمة المرور',
      'newPasswordConfirmPlaceholder': 'أعد إدخال كلمة المرور الجديدة',
      'newPasswordExample': 'مثال: P@ssw0rd2024!',
      'newPasswordSaveButton': 'حفظ كلمة المرور',
      // Password Success Dialog
      'passwordSuccessTitle': 'تم تحديث كلمة المرور\nبنجاح',
      'passwordSuccessMessage':
          'تم تغيير كلمة المرور بنجاح، يمكنك تسجيل الدخول مرة أخرى بكلمة المرور الجديدة',
      'passwordSuccessButton': 'العودة لتسجيل الدخول',
      // Dashboard page
      'dashboardServices': 'الخدمات',
      'dashboardTabForMe': 'مخصص لي',
      'dashboardTabExplore': 'استكشف',
      'dashboardTabTrending': 'رائج',
      'dashboardStoryAdd': 'أضف قصة',
      'dashboardStoryMe': 'أنا',
      'dashboardCreatorAllneeda': 'ألينيدا',
      'dashboardCreatorJenny': 'جيني ويلسون',
      'dashboardCreatorKiara': 'كيارا ويلسون',
      'dashboardCreatorSubtitle': 'لوريم إيبسوم...',
      'dashboardOverlayAllneeda': 'ALLNEEDA',
      'dashboardOverlayJenny': 'JENNY',
      'dashboardOverlayKiara': 'KIARA',
      'dashboardCaptionOne':
          'مرحباً جميعاً، في هذا الفيديو سأغني أغنية #Song #music #love #beauty',
      'dashboardCaptionTwo': 'اليوم اكتشفت شيئاً رائعاً',
      'dashboardProductPremium': 'جودة مميزة جاهزة للارتداء',
      'dashboardChallengeNotification': 'أشارت إليك جيني في التحدي',
      'dashboardSongFavoriteGirl': 'Favorite Girl من جاستن بيبر',
      'dashboardNavHome': 'الرئيسية',
      'dashboardNavMessenger': 'الرسائل',
      'dashboardNavRoom': 'الخدمات',
      'dashboardNavProfile': 'الملف الشخصي',
      'dashboardNavCreate': 'إنشاء',
      'socialIntroScrollTitle': 'تمرير الخلاصة',
      'socialIntroScrollDesc':
          'اسحب لأعلى لتصفح الريلز والمنشورات التالية في خلاصتك.',
      'socialIntroCreateTitle': 'إنشاء منشور',
      'socialIntroCreateDesc':
          'سجّل فيديوهات، التقط صوراً، أو ابدأ بثاً مباشراً. شارك لحظتك بضغطة.',
      'socialIntroServicesTitle': 'الخدمات',
      'socialIntroServicesDesc':
          'تصفح واحجز الخدمات — التسوق والطعام والمزيد.',
      'socialIntroSkip': 'تخطي',
      'socialIntroNext': 'التالي',
      'socialIntroBack': 'رجوع',
      'socialIntroGetStarted': 'ابدأ الآن',
      // Social navigation
      'socialMessengerTitle': 'الرسائل',
      'socialMessengerDescription': 'ابق على تواصل مع أصدقائك وعملائك.',
      'socialRoomsTitle': 'الغرف',
      'socialRoomsDescription':
          'انضم إلى الغرف المباشرة للتعارف ومشاركة التجارب.',
      'socialRoomsSubtitle': 'اكتشف المحادثات الجارية الآن.',
      'socialRoomsCreateTitle': 'أنشئ غرفة',
      'socialRoomsCreateSubtitle': 'ابدأ محادثة مباشرة وادعُ الأشخاص للانضمام.',
      'socialRoomsCreateCta': 'ابدأ غرفة',
      'socialRoomsActiveSectionTitle': 'نشطة الآن',
      'socialRoomsDiscoverSectionTitle': 'اكتشف المزيد',
      'socialRoomsCategoryMusic': 'موسيقى',
      'socialRoomsCategoryBusiness': 'أعمال',
      'socialRoomsCategoryGaming': 'ألعاب',
      'socialRoomsCategoryLifestyle': 'أسلوب حياة',
      'socialRoomsCategoryWellness': 'عافية',
      'socialRoomsHostedBy': 'يستضيفها {name}',
      'socialRoomsListenersCount': '{count} يستمعون',
      'socialRoomsTagLive': 'مباشر',
      'socialRoomsTagTrending': 'رائج',
      'socialRoomsJoinNow': 'انضم الآن',
      'socialRoomsSearchPlaceholder': 'ابحث عن غرفة مباشرة',
      'socialRoomsSearchLocationsPlaceholder': 'ابحث عن المواقع',
      'socialRoomsFilterAll': 'الكل',
      'socialRoomsFilterArt': 'فن',
      'socialRoomsFilterFitness': 'لياقة',
      'socialRoomsFilterDesign': 'تصميم',
      'socialRoomsFilterProfession': 'مهنة',
      'socialRoomsCategoriesSectionTitle': 'الفئات',
      'socialRoomsNearBySectionTitle': 'بالقرب من',
      'socialRoomsCategoryBollywood': 'بوليوود',
      'socialRoomsCategoryArt': 'فن',
      'socialRoomsCategoryDance': 'رقص',
      'socialRoomsCategoryMusicLabel': 'موسيقى',
      'socialRoomsCategoryHandmadeArt': 'فن يدوي',
      'socialRoomsCategoryModernArt': 'فن حديث',
      'socialRoomsCategoryIndianArt': 'فن هندي',
      'socialRoomsCategoryVintageStyleArt': 'فن بأسلوب قديم',
      'socialRoomsCategoryRajasthaniPrintArt': 'فن طباعة راجاستاني',
      'socialRoomsCategoryRoomsCount': '{count} غرف',
      'socialRoomsViewMoreCategories': 'عرض المزيد من الفئات',
      'socialRoomsViewMoreLocations': 'عرض المزيد من المواقع',
      'socialRoomsPrivateSectionTitle': 'غرف خاصة',
      'socialRoomsPrivateMusicHour': 'ساعة الموسيقى',
      'socialRoomsPrivateFitnessBoost': 'تعزيز اللياقة',
      'socialRoomsTrendingSectionTitle': 'نشاط شائع',
      'socialRoomsTrendingFitness': 'بريا تقوم بتحدي اللياقة، انضم وشارك',
      'socialRoomsTrendingGuitar': 'ريا تعزف الغيتار، انضم وشارك',
      'socialRoomsTrendingArt': 'روهان يقوم بجلسة فن',
      'socialRoomsTrendingCooking': 'شويتا تطهو الطعام',
      'socialRoomsFirstTimeDialogTitle': 'مرحباً بك في الغرف',
      'socialRoomsFirstTimeDialogMessage':
          'لديك حاليًا 8K متابع. بمجرد وصولك إلى 10K متابع، سيصبح حسابك مؤهلاً للربح. حظًا موفقًا @team-showtok.',
      'socialRoomsFirstTimeDialogButton': 'فهمت',
      'socialNewRoomTitle': 'غرفة جديدة',
      'socialNewRoomSubtitle':
          'أخبرنا قليلاً عن نفسك. سيساعدنا ذلك على تخصيص تجربتك.',
      'socialNewRoomCoverLabel': 'صورة الغلاف',
      'socialNewRoomNamePlaceholder': 'قم بتسمية غرفتك',
      'socialNewRoomCategoryPlaceholder': 'الفئة',
      'socialNewRoomSubCategoryPlaceholder': 'الفئة الفرعية',
      'socialNewRoomPrivacyPlaceholder': 'الخصوصية',
      'socialNewRoomDescriptionPlaceholder': 'الوصف',
      'socialNewRoomCreateCta': 'إنشاء غرفة',
      'socialNewRoomCancel': 'إلغاء',
      'socialLiveRoomName': 'غرفة ريا الموسيقية',
      'socialLiveRoomTimeRemaining': 'ينتهي خلال 43:44 دقيقة',
      'socialLiveRoomNewRequests': '33 طلب جديد',
      'socialLiveRoomRemixBeat': 'أعد مزج هذه الإيقاع في 30 ثانية',
      'socialLiveRoomAddComment': 'أضف تعليق',
      'socialLiveRoomAddFriend': 'إضافة صديق',
      'socialLiveRoomJoined': 'منضم',
      'socialLiveRoomAccept': 'قبول',
      'socialCreateTitle': 'إنشاء',
      'socialCreateDescription':
          'شارك قصة جديدة أو ابدأ بثًا مباشرًا للوصول إلى مجتمعك.',
      'socialCreateTrackTitle': 'أقع في حبك...',
      'socialCreateEffects': 'التأثيرات',
      'socialCreateUpload': 'رفع',
      'socialCreateMode60s': '60 ثانية',
      'socialCreateMode15s': '15 ثانية',
      'socialCreateModeText': 'نص',
      'socialTextPostSelectStyleTitle': 'اختر نمطاً',
      'socialTextPostYourStory': 'قصتك',
      'socialTextPostAddMusic': 'أضف موسيقى',
      'socialTextPostPosting': 'جاري النشر...',
      'socialTextPostPreviewPlaceholder': 'معاينة',
      'socialCreateModePhoto': 'صورة',
      'socialCreateModeVideo': 'فيديو',
      'socialCreateModeLive': 'مباشر',
      'socialLiveEndTitle': 'إنهاء البث المباشر؟',
      'socialLiveEndSubtitle': 'شارك بثك المباشر لجذب المزيد من المشاهدين.',
      'socialLiveEndNow': 'إنهاء الآن',
      'socialLiveSavedMessage':
          'تم حفظ جلسة البث المباشر بنجاح. يمكنك تنزيلها من هنا.',
      'socialLivePreparingDownload': 'جاري تجهيز رابط التنزيل. يرجى الانتظار…',
      'socialLiveDownloadPrepareFailed':
          'تعذر تجهيز رابط التنزيل. يرجى المحاولة لاحقاً.',
      'socialLiveDismiss': 'تجاهل',
      'download': 'تنزيل',
      'socialCreateModeAudio': 'صوتي',
      'socialCreateModeTemplates': 'القوالب',
      'socialCreateModeBusiness': 'وسم الأعمال',
      'socialCreateTryAR': 'جرب الواقع المعزز',
      'socialCreateTryVote': 'جرب التصويت',
      'socialCreateTryEmotions': 'جرب المشاعر',
      'socialCreateTryChallenge': 'جرب التحدي',
      'socialProfileTitle': 'ملفي الشخصي',
      'socialProfileDescription': 'راجع نشاطك ورؤاك وإعدادات حسابك.',
      'socialProfileName': 'جيني ويلسون',
      'socialProfileBio': 'أنا مطور بنسبة 50٪، فنان بنسبة 30٪، عداء بنسبة 20٪',
      'socialProfilePersona': 'محبة للعائلة',
      'socialProfileEdit': 'تعديل',
      'socialProfileShare': 'مشاركة',
      'socialProfileInfluencerCta': 'كن مؤثرًا',
      'socialProfileTabPosts': 'منشوراتي',
      'socialProfileSubTabAllVideos': 'جميع الفيديوهات',
      'socialProfileSubTabImages': 'الصور',
      'socialProfileSubTabPrivateVideos': 'فيديوهات خاصة',
      'socialProfileSubTabLiked': 'المفضلة',
      'socialProfileTabRooms': 'الغرف',
      'socialProfileTabEffects': 'التأثيرات',
      'socialProfileTabSaved': 'المحفوظات',
      'socialProfileTabDrafts': 'المسودات',
      'socialProfileStatPosts': 'منشور',
      'socialProfileStatFollowers': 'متابعون',
      'socialProfileStatFollowings': 'يتابع',
      'socialProfileStatLiked': 'إعجابات',
      'socialProfileMessage': 'رسالة',
      'socialProfileUnfollow': 'إلغاء المتابعة',
      'socialProfileUnfollowConfirmTitle': 'إلغاء المتابعة؟',
      'socialProfileUnfollowConfirmMessage':
          'هل أنت متأكد أنك تريد إلغاء متابعة هذا المستخدم؟',
      'cancel': 'إلغاء',
      'socialProfileBecomeInfluencer': 'كن مؤثرًا',
      'socialProfileAllneedaStudio': 'استوديو ألينيدا',
      'allneedaStudioTitle': 'استوديو ألينيدا',
      'allneedaStudioTabPosts': 'المنشورات',
      'allneedaStudioTabLive': 'مباشر',
      'allneedaStudioStartCreating': 'ابدأ التصوير',
      'allneedaStudioSectionAnalytics': 'التحليلات',
      'allneedaStudioAnalyticsMetricAnalytics': 'التحليلات',
      'allneedaStudioAnalyticsMetricNetFollowers': 'صافي المتابعين',
      'allneedaStudioAnalyticsMetricLikes': 'الإعجابات',
      'allneedaStudioSectionInspiration': 'الإلهام',
      'allneedaStudioInspirationTabTopics': 'المواضيع الرائجة',
      'allneedaStudioInspirationTabPosts': 'المنشورات الرائجة',
      'allneedaStudioInspirationTabCreators': 'المبدعون الرائجون',
      'allneedaStudioInspirationCtaMore': 'المزيد من الإلهام',
      'allneedaStudioInspirationTrendingTitle1':
          'مناقشة الفائزين بجوائز الجرامي',
      'allneedaStudioInspirationTrendingTitle2': 'أفضل إطلالات حفل الميت جالا',
      'allneedaStudioInspirationTrendingTitle3': 'اتجاهات أزياء الصيف 2025',
      'allneedaStudioInspirationTrendingTitle4': 'علامات الأزياء المستدامة',
      'allneedaStudioInspirationTrendingTitle5': 'إلهام أزياء الشارع',
      'allneedaStudioSectionMonetization': 'تحقيق الدخل',
      'allneedaStudioMonetizationCardMarketplaceTitle': 'سوق المبدعين',
      'allneedaStudioMonetizationCardMarketplaceDescription':
          'تعاون مع العلامات التجارية في حملات مدفوعة.',
      'allneedaStudioMonetizationCardRewardsTitle': 'برنامج مكافآت المبدعين',
      'allneedaStudioMonetizationCardRewardsDescription':
          'أنشئ مقاطع بطول دقيقة أو أكثر للحصول على المكافآت...',
      'allneedaStudioMonetizationIconSubscription': 'الاشتراكات',
      'allneedaStudioMonetizationIconWorkWithArtists': 'العمل مع الفنانين',
      'allneedaStudioMonetizationIconVideoGifts': 'هدايا الفيديو',
      'allneedaStudioMonetizationIconShopSeller': 'متجر ألينيدا للبائعين',
      'allneedaStudioMonetizationIconShopCreator': 'متجر ألينيدا للمبدعين',
      'allneedaStudioMonetizationCtaMoreWays': 'طرق أخرى لزيادة الدخل',
      'allneedaStudioMonetizationLearnMore': 'اعرف المزيد',
      'allneedaStudioSectionCreatorAcademy': 'أكاديمية المبدعين',
      'allneedaStudioCourseFilmTv': 'محتوى الأفلام والتلفاز',
      'allneedaStudioCourseSpotlight': 'أضواء على المبدعين',
      'allneedaStudioCourseMonetization': 'تحقيق الدخل على ألينيدا',
      'allneedaStudioLiveReadyTitle': 'جاهز للبث المباشر؟',
      'allneedaStudioLiveReadyBody':
          'لوريم إيبسوم هو نص شكلي يستخدم في الطباعة.',
      'allneedaStudioLiveReadyBullet':
          'لوريم إيبسوم هو نص شكلي يستخدم في الطباعة.',
      'allneedaStudioLiveSectionLiveAcademy': 'أكاديمية البث المباشر',
      'allneedaStudioLiveSectionSuggestedCreators': 'مبدعون مقترحون',
      'allneedaStudioLiveBadgeLive': 'مباشر',
      'allneedaStudioLiveSuggestedDescription':
          'لوريم إيبسوم هو نص شكلي يستخدم في الطباعة.',
      'allneedaStudioStartLive': 'ابدأ البث المباشر',
      'allneedaStudioSettingsTitle': 'الإعدادات',
      'allneedaStudioSettingsAdTitle': 'إعدادات الإعلانات',
      'allneedaStudioSettingsAdDescription':
          'عند تفعيل هذا الإعداد، يمكن للمعلنين استخدام منشوراتك في إعلاناتهم. يمكنك إدارة كيفية استخدام محتواك من خلال "..." > "إعدادات الإعلانات" في كل منشور.',
      'allneedaStudioSettingsCopyrightTitle': 'التحقق من حقوق صوت الفيديو',
      'allneedaStudioSettingsCopyrightDescription':
          'سيتم التحقق من منشوراتك بحثًا عن انتهاك حقوق النشر، ما يساعد على منع كتم صوت مقاطعك.',
      'allneedaStudioSettingsInspirationTitle': 'إعدادات إلهام الإنشاء',
      'allneedaStudioSettingsInspirationDescription':
          'عند تفعيل هذا الإعداد، قد تظهر مقاطعك في قسم إلهام الإنشاء في استوديو ألينيدا.',
      'allneedaStudioSettingsAnnouncementsTitle': 'إعدادات الإشعارات',
      'allneedaStudioSettingsAnnouncementsDescription':
          'عند تفعيل هذا الإعداد، ستظهر لك أهم الإعلانات والتحديثات داخل استوديو ألينيدا.',
      'allneedaStudioSettingsMonetizationSection': 'تحقيق الدخل',
      'allneedaStudioSettingsCurrencyTitle': 'العملة',
      'allneedaStudioSettingsCurrencyValueUsd': 'دولار أمريكي',
      'allneedaStudioSettingsDisplaySpotlightTitle':
          'الظهور في تسليط الضوء على المبدعين',
      'allneedaStudioSettingsDisplaySpotlightDescription':
          'اسمح لألينيدا بعرضك أنت والبرامج الربحية التي انضممت إليها في قسم "تحقيق الدخل" > "تسليط الضوء على المبدعين".',
      'allneedaStudioSettingsSubmit': 'إرسال',
      'allneedaStudioCurrencyTitle': 'العملة',
      'allneedaStudioCurrencyDescription':
          'اختر العملة المستخدمة لعرض أرباحك وتحليلات تحقيق الدخل في استوديو ألينيدا.',
      'allneedaStudioCurrencyUsd': 'دولار أمريكي',
      'allneedaStudioCurrencyEur': 'يورو',
      'allneedaStudioCurrencyGbp': 'جنيه إسترليني',
      'allneedaStudioCurrencyAud': 'دولار أسترالي',
      'allneedaStudioCurrencyCad': 'دولار كندي',
      'allneedaStudioCurrencyInr': 'روبية هندية',
      'socialBecomeCreatorTitle': 'كن مؤثرًا',
      'socialBecomeCreatorStepIdentity': 'التحقق من الهوية',
      'socialBecomeCreatorStepTax': 'المعلومات الضريبية',
      'socialBecomeCreatorStepBank': 'تفاصيل الحساب البنكي',
      'socialBecomeCreatorStepBusiness': 'المستندات التجارية',
      'socialBecomeCreatorIdentitySubtitle': 'قم برفع أي من المستندات التالية',
      'socialBecomeCreatorSelectPlaceholder': 'اختر....',
      'socialBecomeCreatorUploadLabel': 'رفع',
      'socialBecomeCreatorNext': 'التالي',
      'socialBecomeCreatorCancel': 'إلغاء',
      'socialBecomeCreatorTaxBadge': '(مطلوب من أجل تحقيق الدخل)',
      'socialBecomeCreatorDocTypePassport': 'جواز السفر',
      'socialBecomeCreatorDocTypeDriversLicense': 'رخصة القيادة',
      'socialBecomeCreatorDocTypeNationalId': 'الهوية الوطنية',
      'socialBecomeCreatorDocTypeTaxId': 'الرقم الضريبي',
      'socialBecomeCreatorDocTypeBusinessLicense': 'رخصة العمل',
      'socialBecomeCreatorDocTypeTin': 'الرقم الضريبي (TIN)',
      'socialBecomeCreatorDocTypeSsn': 'رقم الضمان الاجتماعي (SSN)',
      'socialBecomeCreatorBankSectionTitle': 'أضف تفاصيل حسابك البنكي',
      'socialBecomeCreatorBankSectionSubtitle':
          'للحصول على المدفوعات، يجب ربط حسابك البنكي.',
      'socialBecomeCreatorFieldBankName': 'اسم البنك',
      'socialBecomeCreatorFieldAccountNumber': 'رقم الحساب',
      'socialBecomeCreatorFieldAccountType':
          'نوع الحساب (مثل التوفير، الجاري...)',
      'socialBecomeCreatorFieldAccountHolder': 'اسم صاحب الحساب',
      'socialBecomeCreatorFieldRoutingNumber': 'رقم التوجيه',
      'socialBecomeCreatorBusinessDocRegistration': 'شهادة تسجيل الأعمال',
      'socialBecomeCreatorBusinessDocTax': 'شهادة التسجيل الضريبي',
      'socialBecomeCreatorBusinessDocAddress': 'إثبات عنوان العمل',
      'socialFeatureComingSoon': 'الميزة قادمة قريبًا.',
      'socialProfessionalProfileInviteContactsLoading':
          'جارٍ تحميل جهات الاتصال…',
      'socialProfessionalProfileInviteContactsDenied':
          'يلزم الوصول إلى جهات الاتصال لعرض الأشخاص من دفتر العناوين.',
      'socialProfessionalProfileInviteContactsEmpty': 'لا توجد جهات اتصال.',
      'socialProfessionalProfileInviteOpenSettings': 'فتح الإعدادات',
      'socialProfessionalProfileInviteRetry': 'حاول مرة أخرى',
      'socialProfessionalProfileInviteNoPhone': 'لا هاتف ولا بريد',
      'socialChatOnline': 'متصل',
      'socialChatOffline': 'غير متصل',
      'socialChatDeletedMessage': 'لقد حذفت هذه الرسالة',
      'socialChatTypePlaceholder': 'اكتب هنا..',
      'socialChatYouLabel': 'أنت',
      'socialChatStatusLabel': 'الحالة',
      'socialChatAttachmentPhoto': 'صورة',
      'socialChatAttachmentVideo': 'فيديو',
      'socialInboxTitle': 'البريد الوارد',
      'inboxFollowBack': 'متابعة',
      'inboxAccept': 'قبول',
      'inboxDecline': 'رفض',
      'inboxReject': 'رفض',
      'inboxLiveEnded': 'انتهت جلسة البث المباشر',
      'inboxRemix': 'ريمكس',
      'inboxReEcho': 'إعادة صدى',
      'inboxBecomeInfluencer': 'كن مؤثراً',
      'inboxFollowing': 'متابَع',
      'inboxHide': 'إخفاء',
      'inboxBlock': 'حظر',
      'socialSearchPlaceholder': 'بحث',
      'socialFilterAll': 'الكل',
      'socialFilterUnread': 'غير المقروءة',
      'socialFilterLocked': 'المحادثات المقفلة',
      'socialFilterGroups': 'المجموعات',
      'socialFilterArchived': 'المؤرشف',
      'socialDisappearTitle': 'الرسائل المختفية',
      'socialDisappearDescription':
          'ستختفي جميع الرسائل الجديدة في هذه المحادثة بعد المدة المحددة',
      'socialDisappear24Hours': '24 ساعة',
      'socialDisappear7Days': '7 أيام',
      'socialDisappear90Days': '90 يومًا',
      'socialDisappearOff': 'إيقاف',
      'socialMuteTitle': 'كتم الإشعارات',
      'socialMuteDescription': 'اختر مدة كتم إشعارات هذه المحادثة.',
      'socialMute8Hours': '8 ساعات',
      'socialMute1Week': 'أسبوع واحد',
      'socialMute4Weeks': '4 أسابيع',
      'socialMuteAlways': 'دائمًا',
      'socialMuteRowLabelNo': 'لا',
      'socialContactDisappearing': 'الرسائل المختفية',
      'socialContactMute': 'كتم الإشعارات',
      'socialContactBlockAction': 'حظر',
      'socialContactReportAction': 'إبلاغ',
      'socialBlockTitle': 'حظر {name}؟',
      'socialBlockDescriptionOne':
          'سيتم إعادة توجيه آخر 5 رسائل من هذه المجموعة إلى Moneychat. لن يتم إخطار أي شخص في هذه المجموعة.',
      'socialBlockDescriptionTwo':
          'إذا قمت بالإبلاغ والمغادرة، فسيتم حذف محادثتك مع هذه المجموعة من هذا الجهاز فقط.',
      'socialBlockConfirm': 'حظر',
      'socialReportTitle': 'الإبلاغ عن {name}؟',
      'socialReportDescriptionOne':
          'سيتم إعادة توجيه آخر 5 رسائل من هذه المجموعة إلى Moneychat. لن يتم إخطار أي شخص في هذه المجموعة.',
      'socialReportDescriptionTwo':
          'إذا قمت بالإبلاغ والمغادرة، فسيتم حذف محادثتك مع هذه المجموعة من هذا الجهاز فقط.',
      'socialReportConfirm': 'إبلاغ',
      'socialCallStatusCalling': 'جارٍ الاتصال...',
      'socialCallStatusOngoing': 'مكالمة قيد التقدم',
      'socialCallSpeaker': 'المكبر',
      'socialCallMute': 'كتم',
      'socialCallAddParticipant': 'إضافة',
      'socialCallSearch': 'بحث',
      'socialCallFlip': 'عكس',
      'socialCallEnd': 'إنهاء',
      'socialCallVideo': 'فيديو',
      'dashboardFollow': 'متابعة',
      'dashboardFollowing': 'متابع',
      'orderNowStoreName': 'اسم المتجر',
      'ourPartnersTitle': 'شركاؤنا',
      'ourPartnersSubtitle': 'اختر شريك الطعام الخاص بك',
      'partnerDialogDoordash': 'عرض مطاعم DoorDash (API)',
      'partnerDialogGrubhub': 'عرض مطاعم Grubhub (API)',
      'partnerDialogUberEats': 'عرض مطاعم Uber Eats (API)',
      'foodServicesTitle': 'خدمات الطعام',
      'foodServicesSubtitle': 'اختر الطريقة التي تود طلب الطعام بها',
      'servicesOrderNow': 'اطلب الآن',
      'servicesCatering': 'التموين',
      'servicesFoodTruck': 'شاحنة طعام للفعالية',
      'foodItemsTitle': 'عناصر الطعام',
      'commonSeeAll': 'عرض الكل',
      'foodCategoryPizzas': 'بيتزا',
      'foodCategoryBurgers': 'برغر',
      'foodCategoryAlcohol': 'مشروبات كحولية',
      'foodCategoryChinese': 'صيني',
      'foodCategoryDrinks': 'مشروبات',
      'foodCategoryDessert': 'حلويات',
      'foodCategoryTacos': 'تاكو',
      'foodCategoryTandoori': 'تندوري',
      'foodCategorySalads': 'سلطات',
      'foodCategorySouthIndian': 'جنوب هندي',
      'foodCategoryNorthIndian': 'شمال هندي',
      'foodCategorySandwichesWraps': 'ساندويتشات ولفائف',
      'foodCategoryMomos': 'مومو',
      'foodCategoryBiryani': 'برياني',
      'foodCategoryJuices': 'عصائر',
      'foodCategoryCakes': 'كيك',
      'foodCategoryIceCream': 'آيس كريم',
      'foodCategoryTeaCoffee': 'شاي، قهوة',
      'allCategories': 'جميع الفئات',
      'alcoholAgeVerificationTitle':
          'قم بتأكيد عمرك مرة واحدة لطلب المشروبات الكحولية من اسم التطبيق',
      'alcoholAgeVerificationCheck1':
          'يجب أن تكون في سن قانونية للشرب لطلب المشروبات الكحولية من اسم التطبيق.',
      'alcoholAgeVerificationCheck2':
          'وفقًا لإرشادات الحكومة، يجب عليك تحميل هوية حكومية للتحقق من عمرك.',
      'alcoholAgeVerificationButton': 'اختر هوية حكومية',
      'alcoholAgeVerificationDisclaimer':
          'يجب أن تكون على الأقل 21 عامًا وفقًا لإرشادات الحكومة',
      'foodStoreDetailTitle': 'كل البيتزا',
      'foodStoreDetailClearFilter': 'مسح التصفية',
      'foodStoreDetailMinutes': 'دقائق',
      'foodStoreItemChickenTikka': 'بيتزا دجاج تيكا',
      'foodStoreItemMexicanGreenWave': 'الموجة الخضراء المكسيكية',
      'foodStoreItemFarmhouse': 'بيتزا فارمهاوس سوبريم',
      'foodStoreItemPepperoniBlast': 'بيتزا بيبروني بلاست',
      'foodStoreItemCheesyMargherita': 'بيتزا مارجريتا بالجبن',
      'foodStoreItemTandooriPaneer': 'بيتزا تندوري بانير',
      'foodStoreDetailSearchHint': 'ابحث في القائمة',
      'foodStoreFilterTitle': 'تصفية بحثك',
      'foodStoreFilterOffers': 'العروض',
      'foodStoreFilterDelivery': 'توصيل',
      'foodStoreFilterPickUp': 'استلام',
      'foodStoreFilterOffer': 'عرض',
      'foodStoreFilterOnlinePayment': 'الدفع عبر الإنترنت متاح',
      'foodStoreFilterDeliverTime': 'وقت التسليم',
      'foodStoreFilterPricing': 'التسعير',
      'foodStoreFilterRating': 'التقييم',
      'foodStoreFilterPriceLow': '\$',
      'foodStoreFilterPriceMid': '\$\$',
      'foodStoreFilterPriceHigh': '\$\$\$',
      'foodStoreFilterDeliveryFast': '10-15 دقيقة',
      'foodStoreFilterDeliveryMedium': '20 دقيقة',
      'foodStoreFilterDeliverySlow': '30 دقيقة',
      'foodStoreFilterApply': 'تطبيق',
      'foodStoreFilterClear': 'مسح الفلتر',
      'foodEventDetailsTitle': 'أخبرنا عن فعاليتك',
      'foodEventDetailsSubtitle': 'سنطابقك مع أفضل خيارات التموين.',
      'foodEventDetailsEventTypeLabel': 'نوع الفعالية',
      'foodEventDetailsEventTypeHint': 'اختر نوع الفعالية',
      'foodEventDetailsEventTypeHelp':
          'مثال: عيد ميلاد، زفاف، فعالية شركة، حفلة منزلية، إلخ',
      'foodEventDetailsDateTimeLabel': 'التاريخ والوقت',
      'foodEventDetailsDateTimeHint': 'اختر تاريخ ووقت الفعالية',
      'foodEventDetailsDeliveryDateLabel': 'تاريخ التسليم',
      'foodEventDetailsDeliveryDateHint': 'اختر تاريخ التسليم',
      'foodEventDetailsDeliveryTimeLabel': 'وقت التسليم',
      'foodEventDetailsDeliveryTimeHint': 'اختر وقت التسليم',
      'foodEventDetailsGuestLabel': 'عدد الضيوف',
      'foodEventDetailsGuestHint': 'أدخل عدد الضيوف',
      'foodEventDetailsGuestHelp': 'مثال: 10–20، 50–100',
      'foodEventDetailsCuisineLabel': 'تفضيل المأكولات',
      'foodEventDetailsCuisineHint': 'اختيار متعدد لتفضيلات المأكولات',
      'foodEventDetailsBudgetLabel': 'الميزانية لكل شخص',
      'foodEventDetailsBudgetHint': 'أدخل مثل ₹100 – ₹1000+',
      'foodEventDetailsInstructionsLabel': 'تعليمات خاصة',
      'foodEventDetailsInstructionsHint': 'أدخل التعليمات الخاصة',
      'foodEventDetailsNote':
          'ملاحظة: يجب أن يكون الحد الأدنى للطلب 20 ضيفًا أو ₹2000 إجماليًا (قابل للتخصيص).',
      'foodEventDetailsContinue': 'متابعة',
      'searchFoodPlaceholder': 'ابحث عن طعام أو بقالة أو غير ذلك',
      'filterRatings': 'التقييمات',
      'filterUnderThirtyMin': 'أقل من 30 دقيقة',
      'filterPrice': 'السعر',
      'filterLatest': 'الأحدث',
      'allStoresTitle': 'جميع المتاجر',
      'noStoresFound': 'لا توجد متاجر',
      'foodStoreDescription':
          'توصيل مجاني للطلبات فوق 40 دولار، بحلول 11:11 صباحاً أو توصيل أسرع خلال 32 دقيقة.',
      'foodDeliveryTime': 'توصيل سريع خلال 32 دقيقة',
      'cateringDeliverLabel': 'طعام التموين يتم توصيله إلى',
      'cateringAddress': '2438 6th Ave, Ketchikan, Alaska 99901, USA',
      'cateringEventDetailsTitle': 'تفاصيل الحدث :',
      'cateringAddEventDetails': 'إضافة تفاصيل الحدث',
      'cateringCuisineIndian': '🍛 هندي',
      'cateringCuisineMexican': '🌮 مكسيكي',
      'cateringCuisineItalian': '🍝 إيطالي',
      'cateringCuisineAsian': '🍣 آسيوي',
      'cateringCuisineAmerican': '🍔 أمريكي',
      'cateringCuisineHealthy': '🥗 صحي',
      'cateringCuisineDesserts': 'حلويات',
      'cateringMenusSectionTitle': 'استكشف قوائم التموين بالجملة',
      'cateringMenuSpiceVillaTitle': 'Spice Villa (المطبخ الهندي)',
      'cateringMenuSpiceVillaMeta': '⭐ 4.6 | التوصيل إلى: جيه بي نغار',
      'cateringMenuSpiceVillaMinOrder': '₹2000 حد أدنى للطلب',
      'cateringMenuSpiceVillaTags': '🎉 الوسوم: زفاف، عيد ميلاد، حفل استقبال',
      'cateringMenuElRanchoTitle': 'El Rancho (المطبخ المكسيكي)',
      'cateringMenuElRanchoMeta': '⭐ 4.3 | التوصيل إلى: إنديراناغار',
      'cateringMenuElRanchoMinOrder': '₹2500 حد أدنى للطلب',
      'cateringMenuElRanchoTags':
          '🎉 الوسوم: حفل منزلي، فعالية مكتبية، عيد ميلاد',
      'cateringMenuTrattoriaTitle': 'Trattoria Roma (المطبخ الإيطالي)',
      'cateringMenuTrattoriaMeta': '⭐ 4.5 | التوصيل إلى: كورامانغالا',
      'cateringMenuTrattoriaMinOrder': '₹2000 حد أدنى للطلب',
      'cateringMenuTrattoriaTags':
          '🎉 الوسوم: ذكرى سنوية، عيد ميلاد، فعاليات رسمية',
      'cateringMenuFreshFitTitle': 'Fresh & Fit (مطبخ صحي)',
      'cateringMenuFreshFitMeta': '⭐ 4.1 | التوصيل إلى: إتش آر لاي أوت',
      'cateringMenuFreshFitMinOrder': '₹2000 حد أدنى للطلب',
      'cateringMenuFreshFitTags': '🎉 الوسوم: برنامج صحي، عيد ميلاد، عافية',
      'cateringMenuYinYangTitle': 'Yin & Yang (المطبخ الآسيوي)',
      'cateringMenuYinYangMeta': '⭐ 4.0 | التوصيل إلى: وايتفيلد',
      'cateringMenuYinYangMinOrder': '₹2500 حد أدنى للطلب',
      'cateringMenuYinYangTags': '🎉 الوسوم: غداء شركات، عيد ميلاد',
      'cateringMenuBurgerBossTitle': 'Burger Boss (الوجبات السريعة الأمريكية)',
      'cateringMenuBurgerBossMeta': '⭐ 4.1 | التوصيل إلى: مالشوارام',
      'cateringMenuBurgerBossMinOrder': '₹2300 حد أدنى للطلب',
      'cateringMenuBurgerBossTags': '🎉 الوسوم: عيد ميلاد للمراهقين، حفل منزلي',
      'foodTruckDialogTitle': 'شاحنة طعام للفعالية',
      'foodTruckDialogSubtitle': 'كيف تود حجز شاحنة الطعام؟',
      'foodTruckDialogHint': 'اختر الوضع الأنسب لفعاليتك',
      'foodTruckDialogCateringTitle': '🎉 تموين',
      'foodTruckDialogCateringSubtitle': 'شخص واحد يدفع للجميع',
      'foodTruckDialogVendingTitle': '🛍️ بيع مباشر',
      'foodTruckDialogVendingSubtitle': 'الضيوف يدفعون في الفعالية',
      'foodTruckDialogContinue': 'متابعة',
      'foodTruckOccasionTitle': 'ما هي المناسبة؟',
      'foodTruckOccasionOneTime': 'فعالية لمرة واحدة',
      'foodTruckOccasionRecurring': 'خدمة طعام متكررة',
      'foodTruckWeddingTitle': 'حفل زفاف',
      'foodTruckWeddingQuestion': 'هل المناسبة حفل زفاف؟',
      'foodTruckWeddingYes': 'نعم',
      'foodTruckWeddingNo': 'لا',
      'foodTruckCuisineTitle': 'اختيار المطبخ',
      'foodTruckCuisineSubtitle': 'ما أنواع قوائم الطعام التي ترغب برؤيتها؟',
      'foodTruckCuisineSelectAll': 'تحديد الكل',
      'foodTruckCuisineAsian': 'آسيوي',
      'foodTruckCuisineBbq': 'مشويات BBQ',
      'foodTruckCuisineBeverages': 'مشروبات',
      'foodTruckCuisineBreakfast': 'فطور',
      'foodTruckCuisineBurgers': 'برغر',
      'foodTruckCuisineDessert': 'حلويات',
      'foodTruckCuisineHealthy': 'طعام صحي',
      'foodTruckCuisineMediterranean': 'متوسطي',
      'foodTruckCuisinePizza': 'بيتزا',
      'foodTruckCuisineSandwiches': 'ساندوتشات',
      'foodTruckCuisineTacos': 'تاكوس',
      'foodTruckCuisineOther': 'أخرى',
      'foodTruckFoodsTitle': 'أطعمة',
      'foodTruckFoodsSubtitle': 'ماذا تود تقديمه؟',
      'foodTruckFoodsMealLabel': 'اختر وجبة:',
      'foodTruckFoodsMealLunch': 'غداء',
      'foodTruckFoodsMealBreakfast': 'فطور',
      'foodTruckFoodsMealDessert': 'حلويات',
      'foodTruckFoodsMealDinner': 'عشاء',
      'foodTruckFoodsDishLabel': 'اختر أنواع الأطباق:',
      'foodTruckFoodsDishMain': 'طبق رئيسي',
      'foodTruckFoodsDishSide': 'طبق جانبي',
      'foodTruckFoodsDishDrink': 'مشروب',
      'foodTruckFoodsDishDessert': 'تحلية',
      'foodTruckGuestCountTitle': 'عدد الضيوف',
      'foodTruckGuestCountSubtitle': 'كم عدد الضيوف لديك؟',
      'foodTruckGuestCountHint': 'أدخل الرقم',
      'foodTruckGuestCountLabel': 'عدد الضيوف',
      'foodTruckMenuOptionsTitle': 'أطعمة',
      'foodTruckMenuOptionsSubtitle':
          'ما نوع خيارات القائمة التي ترغب برؤيتها؟',
      'foodTruckMenuOptionsDescription':
          'اختر أنواع شاحنات الطعام التي تهتم بها. يقدم البعض قوائم كاملة بجميع الخيارات، بينما يتخصص البعض الآخر في الحلويات أو المشروبات أو غيرها من الأطعمة (مثل شاحنات الآيس كريم أو عربات القهوة).',
      'foodTruckMenuOptionsCategoryFood': 'طعام',
      'foodTruckMenuOptionsCategoryDessert': 'حلويات',
      'foodTruckMenuOptionsCategoryDrinks': 'مشروبات',
      'foodTruckMenuOptionsFoodPizza': 'بيتزا',
      'foodTruckMenuOptionsFoodBurgers': 'برجر',
      'foodTruckMenuOptionsFoodSandwich': 'ساندويتش',
      'foodTruckMenuOptionsFoodPasta': 'معكرونة',
      'foodTruckMenuOptionsFoodBbq': 'شواء',
      'foodTruckMenuOptionsFoodGrilled': 'مشوي',
      'foodTruckMenuOptionsFoodNoodles': 'نودلز',
      'foodTruckMenuOptionsFoodWraps': 'لفائف',
      'foodTruckMenuOptionsFoodTacos': 'تاكو',
      'foodTruckMenuOptionsDessertCakes': 'كعك',
      'foodTruckMenuOptionsDessertPastries': 'معجنات',
      'foodTruckMenuOptionsDessertIceCream': 'آيس كريم',
      'foodTruckMenuOptionsDessertCheesecake': 'تشيز كيك',
      'foodTruckMenuOptionsDessertPuddings': 'بودينغ',
      'foodTruckMenuOptionsDessertDonuts': 'دونات',
      'foodTruckMenuOptionsDessertWaffles': 'وافل',
      'foodTruckMenuOptionsDessertTiramisu': 'تيراميسو',
      'foodTruckMenuOptionsDessertCookies': 'بسكويت',
      'foodTruckMenuOptionsDrinkSoftDrink': 'مشروب غازي',
      'foodTruckMenuOptionsDrinkCoffee': 'قهوة',
      'foodTruckMenuOptionsDrinkTea': 'شاي',
      'foodTruckMenuOptionsDrinkCocktail': 'كوكتيل',
      'foodTruckMenuOptionsDrinkLassi': 'لاسي',
      'foodTruckMenuOptionsDrinkIcedTea': 'شاي مثلج',
      'foodTruckMenuOptionsDrinkMocktails': 'كوكتيلات غير كحولية',
      'foodTruckDateTitle': 'التاريخ',
      'foodTruckDateSubtitle': 'متى موعد فعاليتك؟',
      'foodTruckDateDescription':
          'لم تحدد تاريخًا بعد؟ لا بأس، اضغط على التالي لتخطي هذه الخطوة.',
      'foodTruckDateEventDateTimeLabel': 'تاريخ ووقت الفعالية',
      'foodTruckDateEventDateTimeHint': 'اختر تاريخ ووقت الفعالية',
      'foodTruckDateStartDateLabel': 'تاريخ البداية',
      'foodTruckDateStartDateHint': 'اختر تاريخ البداية',
      'foodTruckDateEndDateLabel': 'تاريخ النهاية',
      'foodTruckDateEndDateHint': 'اختر تاريخ النهاية',
      'foodTruckDateStartTimeLabel': 'وقت البداية',
      'foodTruckDateStartTimeHint': 'اختر وقت البداية',
      'foodTruckDateEndTimeLabel': 'وقت النهاية',
      'foodTruckDateEndTimeHint': 'اختر وقت النهاية',
      'foodTruckDateSingleDay': 'ليوم واحد؟',
      'foodTruckDateMultipleDays': 'أيام متعددة؟',
      'foodTruckDateFrequencyQuestion': 'كم مرة ترغب بخدمة الطعام في موقعك؟',
      'foodTruckDateFrequencyHint': 'يومي / أسبوعي / شهري / سنوي / غير ذلك',
      'foodTruckDateFrequencySheetTitle': 'اختر التكرار',
      'foodTruckLocationTitle': 'الموقع',
      'foodTruckLocationSubtitle': 'أين ستقام الفعالية؟',
      'foodTruckLocationAddressLabel': 'العنوان',
      'foodTruckLocationAddressHint': 'عنوان الفعالية',
      'foodTruckLocationCityLabel': 'المدينة*',
      'foodTruckLocationCityHint': 'أدخل المدينة',
      'foodTruckLocationStateLabel': 'الولاية',
      'foodTruckLocationStateHint': 'اختر الولاية',
      'foodTruckLocationStateSheetTitle': 'اختر الولاية',
      'foodTruckLocationZipLabel': 'الرمز البريدي*',
      'foodTruckLocationZipHint': 'أدخل الرمز البريدي',
      'foodTruckLocationCountryLabel': 'الدولة*',
      'foodTruckLocationCountryHint': 'اختر الدولة',
      'foodTruckLocationCountrySheetTitle': 'اختر الدولة',
      'foodTruckLocationNextLabel': 'إرسال',
      'foodTruckBudgetTitle': 'الميزانية',
      'foodTruckBudgetSubtitle': 'ما هي ميزانيتك؟',
      'foodTruckBudgetAmountLabel': 'المبلغ',
      'foodTruckBudgetAmountHint': 'أدخل المبلغ',
      'foodTruckContactTitle': 'التواصل',
      'foodTruckContactSubtitle': 'كيف يمكننا التواصل معك؟',
      'foodTruckContactNameLabel': 'اسمك',
      'foodTruckContactNameHint': 'أدخل الاسم الكامل',
      'foodTruckContactEmailLabel': 'البريد الإلكتروني',
      'foodTruckContactEmailHint': 'أدخل البريد الإلكتروني',
      'foodTruckContactPhoneLabel': 'رقم الهاتف',
      'foodTruckContactPhoneHint': 'أدخل رقم الهاتف',
      'foodTruckContactConsentText':
          'أوافق على تلقي رسائل دعم العملاء عبر الرسائل النصية من Roaming Hunger على الرقم المقدم والمتعلقة بطلب الفعالية، بما في ذلك مكالمات الحجز والتذكيرات. قد تختلف وتيرة الرسائل. قد تُطبق رسوم الرسائل والبيانات. أرسل STOP لإلغاء الاشتراك.',
      'foodTruckContactSubmitLabel': 'إرسال',
      'foodTruckAddOnsTitle': 'الإضافات',
      'foodTruckAddOnsSubtitle':
          'خصّص باقتك بخدمات إضافية لضمان نجاح الفعالية.',
      'foodTruckAddOnsHourlyTitle': 'دعم موظفين بالساعة',
      'foodTruckAddOnsHourlySubtitle':
          'أضف أعضاء فريق إضافيين للمساعدة في الخدمة والتجهيز.',
      'foodTruckAddOnsCustomTitle': 'حزمة متكاملة مخصّصة',
      'foodTruckAddOnsCustomSubtitle':
          'تعاون معنا لتصميم تجربة متكاملة تناسب الحدث.',
      'foodTruckAddOnsInvoicesTitle': 'تضمين فواتير مفصلة',
      'foodTruckAddOnsInvoicesSubtitle':
          'احصل على فواتير تفصيلية لحساباتك وسجلاتك.',
      'foodTruckAddOnsConsultationTitle': 'مكالمة تخطيط لمدة 30 دقيقة',
      'foodTruckAddOnsConsultationSubtitle':
          'حدّد استشارة مع خبرائنا قبل الفعالية.',
      'foodTruckAddOnsContinue': 'متابعة',
      'foodTruckSummaryTitle': 'تم إرسال الطلب!',
      'foodTruckSummarySubtitle':
          'سيتواصل معك فريق الخدمة قريباً لتأكيد التفاصيل.',
      'foodTruckSummaryAddOnLabel': 'الإضافة المختارة',
      'foodTruckSummaryInvoicesLabel': 'الفواتير',
      'foodTruckSummaryConsultationLabel': 'الاستشارة',
      'foodTruckSummaryPrimaryCta': 'العودة إلى خدمات الطعام',
      // Drawer
      'drawerLogoPlaceholder': 'ضع الشعار هنا',
      'drawerOrderHistory': 'سجل الطلبات',
      'drawerPaymentMethods': 'طرق الدفع',
      'drawerFoodTruckBookings': 'حجوزات شاحنة الطعام الخاصة بي',
      'drawerSavedAddresses': 'العناوين المحفوظة',
      'drawerOffersCoupons': 'العروض والقسائم',
      'drawerFavorites': 'مفضلتي',
      'drawerInviteRefer': 'دعوة وإحالة',
      'drawerHelpSupport': 'المساعدة والدعم',
      'drawerFaqs': 'الأسئلة الشائعة',
      'drawerFeedback': 'الملاحظات',
      'drawerDownloadShowTok': 'تحميل ShowTok',
      'drawerLogout': 'تسجيل الخروج',
      'drawerVersionLabel': 'الإصدار',
      // Orders
      'ordersTitle': 'سجل الطلبات',
      'ordersFilterComingSoon': 'عناصر التصفية قادمة قريباً',
      'ordersTabOngoing': 'قيد التنفيذ',
      'ordersTabCompleted': 'مكتملة',
      'ordersChipAll': 'الكل',
      'ordersChipFood': '🍔 طلبات الطعام',
      'ordersChipGrocery': '🥦 طلبات البقالة',
      'ordersChipShopping': 'صفقات التسوق',
      'ordersChipItServices': '💻 خدمات تقنية المعلومات',
      'ordersChipCatering': '🚚 خدمات التموين والشاحنات',
      'ordersChipHomeServices': '🧰 خدمات المنازل',
      'ordersSectionFoodDelivery': 'توصيل الطعام',
      'ordersSectionGroceryEssentials': 'مستلزمات البقالة',
      'ordersSectionShoppingDeals': 'صفقات التسوق',
      'ordersFilterByCategory': 'تصفية حسب الفئة',
      'ordersFilterByStatus': 'تصفية حسب الحالة',
      'ordersFilterCategoryFood': 'توصيل الطعام',
      'ordersFilterCategoryGrocery': 'مستلزمات البقالة',
      'ordersFilterCategoryShopping': 'صفقات التسوق',
      'ordersFilterCategoryItServices': 'خدمات تقنية المعلومات',
      'ordersFilterCategoryHomeServices': 'الخدمات المنزلية',
      'ordersButtonTrackOrder': 'تتبع الطلب',
      'trackOrderTitle': 'تتبع الطلب',
      'trackOrderEstimatedTimeLabel': 'الوقت المقدر للتسليم',
      'trackOrderStatusReceived': 'تم استلام طلبك',
      'trackOrderStatusPreparing': 'المطعم يحضر طلبك',
      'trackOrderStatusPickedUp': 'تم استلام طلبك للتوصيل',
      'trackOrderStatusArriving': 'سيصل الطلب قريباً!',
      'trackOrderOrderedAt': 'تم الطلب في {date}',
      'trackOrderPickupLocationLabel': 'موقع الاستلام',
      'trackOrderCourierRole': 'ساعي التوصيل',
      'trackOrderDetailsButton': 'التفاصيل',
      'orderDetailsOrderedOn': 'تم الطلب في {date}',
      'orderDetailsItems': 'العناصر: {count} عناصر',
      'orderDetailsTotal': 'إجمالي المبلغ: {amount}',
      'orderDetailsStatusPlaced': 'تم إرسال الطلب',
      'orderDetailsStatusConfirmed': 'تم تأكيد الطلب',
      'orderDetailsStatusPacked': 'الطلب بحاجة للتغليف',
      'orderDetailsStatusShipped': 'تم شحن الطلب',
      'orderDetailsStatusOutForDelivery': 'خارج للتوصيل',
      'orderDetailsStatusDelivered': 'تم التسليم',
      'orderDetailsStatusInProgress': 'قيد التقدم..',
      'orderDetailsDeliveryAddress': 'عنوان التوصيل:',
      'orderDetailsContinueShopping': 'تابع التسوق',
      'orderRatingTitle': 'قيّم طلبك',
      'orderRatingOrderLabel': 'الطلب {orderId}',
      'orderRatingQuestion': 'كيف كانت تجربة طلبك؟',
      'orderRatingReviewLabel': 'اكتب مراجعة سريعة',
      'orderRatingReviewOptional': '(اختياري)',
      'orderRatingPlaceholder': 'اكتب هنا',
      'orderRatingSubmit': 'إرسال التقييم',
      'refundTitle': 'استرداد',
      'refundTypeLabel': 'نوع المشكلة',
      'refundTypePlaceholder': 'اكتب مشكلتك هنا',
      'refundCommentLabel': 'أضف تعليقك',
      'refundCommentPlaceholder': 'الوصف هنا',
      'refundScreenshotLabel': 'أرفق لقطة شاشة (اختياري)',
      'refundUpload': 'تحميل',
      'refundSubmit': 'إرسال المطالبة',
      'refundUploadTitle': 'تحميل من',
      'refundUploadCamera': 'الكاميرا',
      'refundUploadFiles': 'الملفات',
      'refundSuccessMessage': 'تم إرسال طلب استرداد المبلغ بنجاح.',
      'yourCartTitle': 'سلة التسوق',
      'yourCartTotal': 'المبلغ الإجمالي:',
      'yourCartCheckout': 'الدفع',
      'yourCartRecentlyOrdered': 'تم طلبه مؤخراً',
      'yourCartAddToCart': 'أضف إلى السلة',
      'orderNowDialogTitle': 'اطلب الآن',
      'orderNowDialogSubtitle': 'كيف تريد الحصول على طعامك؟',
      'orderNowDialogPickup': 'استلام',
      'orderNowDialogPickupDescription': 'ستستلمه من المطعم',
      'orderNowDialogDelivery': 'توصيل',
      'orderNowDialogDeliveryDescription': 'احصل على الطلب مُسلم إلى عنوانك',
      'pickupConfirmationTitle': 'عنوان الاستلام',
      'pickupConfirmationInShopPickup': 'استلام من المتجر',
      'pickupConfirmationInstructions':
          'يرجى التأكد من الوصول إلى المتجر بعد 15 دقيقة من تقديم الطلب.\n\nسيكون طعامك جاهزًا للاستلام عند العداد.',
      'pickupConfirmationTotal': 'المجموع:',
      'pickupConfirmationTax': 'الضريبة',
      'pickupConfirmationAmountToBePaid': 'المبلغ المطلوب دفعه -',
      'pickupConfirmationConfirmOrder': 'تأكيد الطلب',
      'ordersButtonHelp': 'مساعدة',
      'ordersButtonViewDetails': 'عرض التفاصيل',
      'ordersButtonChatNow': 'دردشة الآن',
      'ordersButtonReorder': 'إعادة الطلب',
      'ordersButtonRate': 'تقييم',
      'ordersButtonRefund': 'استرداد',
      'ordersStatusShipped': '✅ تم الشحن',
      'ordersStatusOutForDelivery': 'قيد التوصيل',
      'ordersStatusDelivered': 'تم التسليم',
      'ordersStatusCompleted': 'مكتمل',
      'ordersStatusInProgress': 'قيد التنفيذ',
      // Favorites page
      'favoritesTitle': 'مفضلتي',
      'favoritesTabFood': 'طعام',
      'favoritesTabGrocery': 'بقالة',
      'favoritesTabMisc': 'متنوع',
      'favoritesAddButton': 'إضافة',
      'favoritesPriceLabel': 'السعر',
      // Help page
      'helpSupportTitle': 'المساعدة والدعم',
      'helpSupportContact': 'الاتصال بالدعم',
      'helpSupportReport': 'إبلاغ',
      'helpSupportFaqs': 'الأسئلة الشائعة',
      'helpSupportFeedback': 'التغذية الراجعة',
      'helpSupportAboutApp': 'حول التطبيق',
      'helpAndFeedbackTitle': 'المساعدة والملاحظات',
      'helpAndFeedbackFaqs': 'الأسئلة الشائعة',
      'helpAndFeedbackSendFeedback': 'إرسال ملاحظات',
      'helpAndFeedbackChatWithUs': 'تحدث معنا',
      'helpAndFeedbackContactUs': 'اتصل بنا',
      'noFaqsAvailable': 'لا توجد أسئلة شائعة متاحة',
      // Contact & support pages
      'contactSupportChatTitle': 'دردشة',
      'contactSupportChatSubtitle':
          'احصل على الحلول المرسلة إلى بريدك الإلكتروني',
      'contactSupportChatNumber': '+1 9551541562',
      'contactSupportCallTitle': 'مكالمة هاتفية',
      'contactSupportCallSubtitle': 'اتصل بنا على مدار الساعة، سنرد عليك!',
      'contactSupportCallNumber': '+1 9456415214',
      'contactSupportEmailTitle': 'البريد الإلكتروني',
      'contactSupportEmailSubtitle':
          'احصل على الحلول المرسلة إلى بريدك الإلكتروني',
      'contactSupportEmailAddress': 'support@name.in',
      'chatSupportDateLabel': '19 يوليو 2025',
      'chatSupportSupportLabel': 'الدعم',
      'chatSupportUserLabel': 'المستخدم',
      'chatSupportMessageSupportIntro': 'مرحباً، كيف يمكننا مساعدتك اليوم؟',
      'chatSupportMessageUserOrderQuestion': 'لدي سؤال حول طلبي الأخير.',
      'chatSupportMessageSupportOrderRequest':
          'بالتأكيد، يمكنني المساعدة. هل يمكنك تزويدي برقم الطلب؟',
      'chatSupportMessageUserOrderNumber': 'رقمه #123456789.',
      'chatSupportTimestamp': '11:44 ص',
      'chatSupportComposerPlaceholder': 'اكتب هنا...',
      'chatSupportCustomerCare': 'خدمة العملاء',
      'reportIssueTitle': 'هل تريد الإبلاغ عن مشكلة؟',
      'reportIssueTypeLabel': 'نوع المشكلة',
      'reportIssueTypeValue': 'مشكلة في جودة الطعام',
      'reportIssueDescriptionLabel': 'وصف المشكلة',
      'reportIssueDescriptionValue':
          'الطعام قديم أو غير مطهو جيداً أو ليس بالقدر الكافي من الجودة.',
      'reportIssueAttachmentLabel': 'إرفاق لقطة شاشة (اختياري)',
      'reportIssueUploadButton': 'رفع',
      'reportIssueSubmitButton': 'إرسال المشكلة',
      'reportIssueSuccessMessage': 'تم إرسال مشكلتك بنجاح.',
      'reportIssueTypeRequired': 'يرجى إدخال نوع المشكلة',
      'reportIssueDescriptionRequired': 'يرجى إدخال وصف المشكلة',
      'faqCategoriesTitle': 'فئات الأسئلة الشائعة',
      'faqCategoryOrders': 'الطلبات',
      'faqCategoryPayments': 'المدفوعات',
      'faqCategoryDelivery': 'التوصيل',
      'faqCategoryAccount': 'الحساب',
      'faqCategoryReceipts': 'الإيصالات',
      'faqCategoryOther': 'أخرى',
      'faqDetailTitle': 'الأسئلة الشائعة',
      'faqSearchPlaceholder': 'ابحث عن المساعدة',
      'faqQuestion1': '1. كيف يعمل هذا التطبيق؟',
      'faqAnswer1':
          'يمكنك تصفح وطلب الطعام أو البقالة أو المنتجات — كل ذلك من تطبيق واحد. اختر الفئة، استكشف العناصر، واحصل عليها عند باب منزلك.',
      'faqQuestion2': '2. هل يمكنني تقديم طلبات من فئات مختلفة في نفس الوقت؟',
      'faqAnswer2':
          'نعم! يمكنك إضافة عناصر من الطعام أو البقالة أو التسوق إلى سلة واحدة. تتم معالجة كل طلب بشكل منفصل حسب الفئة.',
      'faqQuestion3': '3. كيف أتتبع طلبي؟',
      'faqAnswer3':
          'انتقل إلى تبويب "الطلبات" في القائمة السفلية. سترى التتبع المباشر لطلبات الطعام والبقالة، وتتبع الشحنات لطلبات التسوق.',
      'faqQuestion4': '4. لماذا يتم توصيل الطعام والبقالة في أوقات مختلفة؟',
      'faqAnswer4':
          'لكل خدمة شركاء توصيل وجداول زمنية مختلفة، لذلك قد تصل في أوقات مختلفة حتى لو تم طلبها معاً.',
      'faqQuestion5': '5. ما طرق الدفع المتاحة؟',
      'faqAnswer5':
          'نقبل UPI وبطاقات الائتمان/الخصم والخدمات المصرفية عبر الإنترنت والمحافظ. الدفع عند الاستلام متاح للبقالة والتسوق، وليس لتوصيل الطعام.',
      'faqQuestion6': '6. كيف أطلب استرداداً أو إلغاء الطلب؟',
      'faqAnswer6':
          'اذهب إلى "الطلبات"، اختر العنصر، ثم اضغط "مساعدة" أو "إلغاء". تتم معالجة المبالغ المستردة بناءً على حالة ونوع العنصر.',
      'aboutAppTitle': 'من نحن',
      'aboutAppIntroHeading':
          'مرحباً بك في App – حيث كل إقامة تشعرك كأنك في منزلك.',
      'aboutAppIntroBody':
          'نعيد تعريف طريقة سفر العالم. App منصة موثوقة تربط المسافرين بإقامات فريدة ومنازل دافئة وتجارب لا تُنسى في وجهات حول البلاد وخارجها.',
      'aboutAppBodySecond':
          'سواء كنت تخطط لإجازة نهاية أسبوع، أو إقامة للعمل من أي مكان، أو عطلة طويلة، فإننا نسهل عليك العثور على المكان المناسب. من الفلل الشاطئية إلى الأكواخ الجبلية، والشقق الحضرية إلى المنازل الريفية — هناك شيء يناسب الجميع.',
      'aboutAppBodyThird':
          'مع مضيفين موثوقين وحجوزات آمنة ودعم عملاء على مدار الساعة، يضمن App أن تكون كل رحلة سلسة وآمنة ولا تُنسى.',
      'aboutAppBodyConclusion': 'اكتشف. احجز. انتمِ. في أي مكان.',
      'aboutAppTagline': 'أقم في أي مكان، واشعر كأنك في المنزل',
      'aboutAppLogoLabel': 'ضع الشعار هنا',
      'paymentMethodsTitle': 'طرق الدفع',
      'paymentMethodsSavedTitle': 'البطاقات المحفوظة',
      'paymentMethodsAddCard': 'إضافة بطاقة جديدة',
      'paymentMethodsDefaultBadge': 'افتراضي',
      'addCardTitle': 'إضافة بطاقة جديدة',
      'addCardSubtitle': 'أضف بطاقة خصم أو ائتمان',
      'addCardNumberLabel': 'رقم البطاقة',
      'addCardExpiryLabel': 'تاريخ الانتهاء',
      'addCardSecurityCodeLabel': 'الرمز الأمني',
      'addCardSaveCta': 'حفظ بيانات البطاقة',
      'addCardSuccessTitle': 'تهانينا!',
      'addCardSuccessMessage': 'تمت إضافة بطاقتك الجديدة.',
      'foodTruckBookingsTitle': 'حجوزات شاحنتي',
      'foodTruckBookingId': 'رقم الحجز',
      'foodTruckTruckName': 'اسم الشاحنة',
      'foodTruckCuisineType': 'نوع المطبخ',
      'foodTruckBookingType': 'نوع الحجز',
      'foodTruckEventDate': 'تاريخ الحدث',
      'foodTruckTimeSlot': 'الوقت',
      'foodTruckGuestCount': 'عدد الضيوف',
      'foodTruckStatus': 'الحالة',
      'foodTruckEventType': 'نوع الحدث',
      'foodTruckVenueAddress': 'عنوان المكان',
      'foodTruckSpecialNotes': 'ملاحظات خاصة',
      'foodTruckAmountPaid': 'المبلغ المدفوع:',
      'foodTruckTrackDetails': 'تتبع التفاصيل',
      'foodTruckDownloadInvoice': 'تحميل الفاتورة',
      'foodTruckStatusInProgress': 'قيد التنفيذ',
      'foodTruckBookingDetailsTitle': 'تفاصيل حجز الشاحنة',
      'foodTruckAmountSummaryTitle': 'ملخص المبلغ والدفع',
      'foodTruckCostPerGuest': 'التكلفة لكل ضيف',
      'foodTruckSubtotal': 'المجموع الفرعي',
      'foodTruckSetupFee': 'رسوم إعداد الشاحنة (إن وجدت)',
      'foodTruckTaxes': 'الضرائب و GST (5٪)',
      'foodTruckTotalAmount': 'المبلغ الإجمالي',
      'foodTruckPaymentStatus': 'حالة الدفع',
      'foodTruckPaymentMode': 'طريقة الدفع',
      'foodTruckPaymentId': 'رقم الدفع',
      'foodTruckPaymentDate': 'تاريخ الدفع',
      'foodTruckDialogNext': 'التالي',
      'foodTruckDialogBack': 'رجوع',
      'foodTruckDialogCancel': 'إلغاء الحجز',
      'savedAddressesTitle': 'عناويني',
      'savedAddressesSavedLabel': 'العناوين المحفوظة',
      'savedAddressesAddButton': 'إضافة عنوان جديد',
      'savedAddressesDefaultBadge': 'افتراضي',
      'addAddressTitle': 'إضافة عنوان جديد',
      'addAddressNicknameLabel': 'اسم العنوان',
      'addAddressNicknameHint': 'اختر واحداً',
      'addAddressFullLabel': 'العنوان الكامل',
      'addAddressFullHint': 'أدخل عنوانك الكامل',
      'addAddressMakeDefault': 'اجعل هذا عنواناً افتراضياً',
      'addAddressConfirm': 'إضافة عنوان جديد',
      'addAddressSuccessTitle': 'تهانينا!',
      'addAddressSuccessMessage': 'تمت إضافة عنوانك الجديد.',
      'offersCouponsTitle': 'العروض والقسائم',
      'offersSolidTitle': 'عروض مميزة',
      'offersPromoTitle': 'أكواد الخصم المتاحة',
      'offersCardCodePrefix': 'استخدم:',
      'offersCopyCodeButton': 'انسخ الرمز',
      'offersCopySuccess': 'تم نسخ رمز العرض.',
      'offersCardFruitsTitle': 'وفر حتى 40٪ على الفواكه الطازجة',
      'offersCardDetergentTitle': 'اشتر واحدة واحصل على أخرى مجاناً للمنظفات',
      'offersCardDeliveryTitle': 'توصيل مجاني للطلبات بقيمة ₹199+ لأي عناصر',
      'offersPromoFirstCode': 'الرمز: FIRST50',
      'offersPromoFirstDescription': 'خصم ₹50 على أول طلب',
      'offersPromoFirstMinOrder': 'الحد الأدنى للطلب: ₹299',
      'offersPromoFirstValidity': 'صالح حتى: 31 يوليو',
      'offersPromoSecondCode': 'الرمز: MONSOON20',
      'offersPromoSecondDescription': 'خصم 20٪ على جميع العناصر (حتى ₹100)',
      'offersPromoSecondMinOrder': 'الحد الأدنى للطلب: ₹499',
      'offersPromoSecondValidity': 'صالح حتى: 30 أغسطس',
      'inviteTitle': 'دعوة وإحالة',
      'inviteSubtitle':
          'شارك رمز الإحالة الخاص بك واربح ₹150 عندما يكمل الأصدقاء أول طلب لهم.',
      'inviteRewardsLabel': 'إجمالي المكافآت',
      'inviteReferralCodeLabel': 'رمز الإحالة الخاص بك',
      'inviteCopyCode': 'انسخ الرمز',
      'inviteCopySuccess': 'تم نسخ رمز الإحالة.',
      'inviteShareCta': 'دعوة الأصدقاء',
      'inviteFriendsJoined': 'الأصدقاء المنضمون',
      'inviteRewardsEarned': 'المكافآت المكتسبة',
      'inviteHowItWorks': 'كيف يعمل',
      'inviteStepOne': 'شارك الرمز مع الأصدقاء والعائلة.',
      'inviteStepTwo': 'يحصلون على خصم ₹50 على أول طلب بقيمة ₹299 أو أكثر.',
      'inviteStepThree': 'تكسب ₹150 عند تسليم طلبهم.',
      'inviteDialogTitle': 'شارك الإحالة عبر',
      'inviteDialogWhatsapp': 'واتساب',
      'inviteDialogEmail': 'بريد إلكتروني',
      'inviteDialogLink': 'نسخ الرابط',
      'inviteDialogFacebook': 'فيسبوك',
      'inviteHeroTitle': 'ادعُ أصدقاءك واحصل على نقاط الإحالة',
      'inviteHeroSubtitle': 'ادعُ أصدقاءك واربح مع Easygo حتى ‎\$20‏',
      // Cart page
      'openCartTitle': 'السلال المفتوحة',
      'cartTitle': 'سلة مشترياتك',
      'cartViewCart': 'عرض السلة',
      'cartAddItem': 'إضافة عنصر',
      // Restaurant view page
      'restaurantViewTitle': 'ووك آند رول تشاينيز',
      'restaurantViewDescription':
          'مايسيناس سيد ديام إيجيت ريسوس فاريوس بلانديت سيت أميت نون ماغنا. إنتيغر بوسوير إيرات.',
      'restaurantViewCuisines': 'أنواع المأكولات: صيني، آسيوي، تايلندي',
      'restaurantViewDiscountLabel': 'خصم 25%',
      'restaurantViewPostsLabel': 'المنشورات',
      'restaurantViewDislikesLabel': 'عدم الإعجاب',
      'restaurantViewLikesLabel': 'الإعجابات',
      'restaurantViewRestaurantPostsTab': 'منشورات المطعم',
      'restaurantViewCustomerPostsTab': 'منشورات العملاء',
      'restaurantViewDeliveryTime': '{minutes} دقيقة',
      'restaurantViewViewsLabel': '{views}K',
      // Notifications page
      'notificationsTitle': 'الإشعارات',
      'notificationsToday': 'اليوم',
      'notificationsYesterday': 'أمس',
      // Pro Biz page
      'proBizTitle': 'حساب الأعمال الاحترافي',
      'proBizSubtitle': 'مرحباً! دعنا ننشئ حسابك الاحترافي.',
      'proBizChooseCategory': 'اختر فئة عملك',
      'proBizCategoryFood': 'الأطعمة والمشروبات',
      'proBizCategoryGrocery': 'الانضمام إلى البقالة',
      'proBizCategoryShopping': 'إنشاء متجر تسوق',
      'proBizCategoryIt': 'مزود خدمات تقنية',
      'proBizCategoryHomeServices': 'مزود خدمات منزلية',
      'proBizCategoryJob': 'مزود وظائف',
      'proBizLocationNewYork': 'نيويورك',
      'passwordResetSuccessTitle': 'تم تغيير كلمة المرور بنجاح!',
      'passwordResetSuccessSubtitle':
          'لا تقلق، سنخبرك إذا ظهرت مشكلة في حسابك.',
      'passwordResetSuccessRedirectLabel':
          'سيتم إعادتك إلى الصفحة الرئيسية خلال لحظات…',
      'passwordResetSuccessCta': 'متابعة',
      'proBizComingSoon': 'قريباً',
      'jobsComingSoonTitle': 'قريباً',
      'jobsComingSoonSubtitle': 'نقوم بتحضير فرص عمل مميزة تناسبك.',
      'groceryTitle': 'مستلزمات البقالة',
      'groceryCategoriesTitle': 'فئات البقالة',
      'grocerySearchPlaceholder': 'ابحث عن الطعام أو البقالة أو غيرها',
      'groceryFilterRatings': 'التقييمات',
      'groceryFilterUnder30': 'أقل من 30 دقيقة',
      'groceryFilterPrice': 'السعر',
      'groceryFilterLocal': 'محلي',
      'groceryAllStoresTitle': 'جميع المتاجر',
      'groceryCategoryFruits': 'الفواكه',
      'groceryCategoryHousehold': 'المنزلية',
      'groceryCategoryBaby': 'احتياجات الطفل',
      'groceryCategoryVegetables': 'الخضروات',
      'groceryCategoryDrinks': 'المشروبات',
      'groceryCategorySnacks': 'الوجبات الخفيفة',
      'groceryStoreDeliveryInfo':
          'توصيل مجاني للطلبات فوق 40 دولاراً، بحلول 11:11 صباحاً أو أسرع خلال 32 دقيقة.',
      'searchTitle': 'البحث',
      'searchInputPlaceholder': 'برغر',
      'searchRecentKeywordsTitle': 'الكلمات الأخيرة',
      'searchResultsTitle': 'نتائج البحث',
      'searchRestaurantsTitle': 'الفنادق / المطاعم',
      'searchFoodsTitle': 'الأطعمة',
      'searchKeywordBurger': 'برغر',
      'searchKeywordRolls': 'لفات',
      'searchKeywordPizza': 'بيتزا',
      'searchKeywordBiryani': 'برياني',
      'searchSizeLabel': 'المقاس:',
      'searchQuantityLabel': 'الكمية:',
      'searchRestaurantRoseBurger': 'مطعم روز برغر',
      'searchRestaurantAmericanSpicyBurger': 'متجر أمريكان سبايسي برغر',
      'searchRestaurantCafenio': 'كافينيو كوفي آند برغر',
      'searchFoodClassicChickenBurger': 'برغر الدجاج الكلاسيكي',
      'searchFoodPaneerSupremeBurger': 'برغر بانير بريميوم',
      'searchFoodChickenTikkaBurger': 'برغر دجاج تيكا',
      'searchFoodSpicyChickenZinger': 'برغر الدجاج الزنجر الحار',
      'merchantAppDialogMessage':
          'عملك مهم جدًا لنا، يرجى تنزيل تطبيق التاجر الخاص بنا.',
      'merchantAppDialogAppStoreLine1': 'تنزيل على',
      'merchantAppDialogAppStoreLine2': 'App Store',
      'merchantAppDialogPlayStoreLine1': 'احصل عليه من',
      'merchantAppDialogPlayStoreLine2': 'Google Play',
    },
  };

  String _translate(String key) {
    return _translations[locale.languageCode]?[key] ??
        _translations['en']?[key] ??
        key;
  }

  // Common strings
  String get appName => _translate('appName');
  String get welcome => _translate('welcome');

  // Error messages
  String get errorGeneric => _translate('errorGeneric');
  String get errorNetwork => _translate('errorNetwork');

  // Button labels
  String get buttonSave => _translate('buttonSave');
  String get buttonCancel => _translate('buttonCancel');
  String get buttonSubmit => _translate('buttonSubmit');
  String get commonNext => _translate('commonNext');
  String get commonBack => _translate('commonBack');
  String get commonYes => _translate('commonYes');
  String get commonNo => _translate('commonNo');

  // Onboarding strings
  String get onboardingSkip => _translate('onboardingSkip');
  String get onboardingNext => _translate('onboardingNext');
  String get onboardingScreen1Title => _translate('onboardingScreen1Title');
  String get onboardingScreen1Description =>
      _translate('onboardingScreen1Description');
  String get onboardingScreen2Title => _translate('onboardingScreen2Title');
  String get onboardingScreen2Description =>
      _translate('onboardingScreen2Description');
  String get onboardingScreen3Title => _translate('onboardingScreen3Title');
  String get onboardingScreen3Description =>
      _translate('onboardingScreen3Description');

  // Auth/Login strings
  String get authWelcomeTitle => _translate('authWelcomeTitle');
  String get authWelcomeSubtitle => _translate('authWelcomeSubtitle');
  String get authSignUp => _translate('authSignUp');
  String get authLogIn => _translate('authLogIn');
  String get authOrDivider => _translate('authOrDivider');
  String get authTermsText => _translate('authTermsText');
  String get authTermsLink => _translate('authTermsLink');
  String get authTermsAnd => _translate('authTermsAnd');
  String get authPrivacyLink => _translate('authPrivacyLink');

  // Login page strings
  String get loginOrSignUp => _translate('loginOrSignUp');
  String get loginPhoneNumber => _translate('loginPhoneNumber');
  String get loginEmail => _translate('loginEmail');
  String get loginEmailAddress => _translate('loginEmailAddress');
  String get loginPassword => _translate('loginPassword');
  String get loginForgotPassword => _translate('loginForgotPassword');
  String get loginContinue => _translate('loginContinue');
  String get loginDontHaveAccount => _translate('loginDontHaveAccount');
  String get loginSignUp => _translate('loginSignUp');

  // Register page strings
  String get registerCreateAccount => _translate('registerCreateAccount');
  String get registerWelcomeSubtitle => _translate('registerWelcomeSubtitle');
  String get registerFirstName => _translate('registerFirstName');
  String get registerLastName => _translate('registerLastName');
  String get registerPhoneNumber => _translate('registerPhoneNumber');
  String get registerDateOfBirth => _translate('registerDateOfBirth');
  String get registerProfilePhoto => _translate('registerProfilePhoto');
  String get registerEnterFirstName => _translate('registerEnterFirstName');
  String get registerEnterLastName => _translate('registerEnterLastName');
  String get registerEnterPhoneNumber => _translate('registerEnterPhoneNumber');
  String get registerDatePlaceholder => _translate('registerDatePlaceholder');
  String get registerAgreeTerms => _translate('registerAgreeTerms');
  String get registerTermsConditions => _translate('registerTermsConditions');
  String get registerSignUp => _translate('registerSignUp');
  String get registerAlreadyHaveAccount =>
      _translate('registerAlreadyHaveAccount');
  String get registerLogin => _translate('registerLogin');

  // OTP verification page strings
  String get otpVerifyYourNumber => _translate('otpVerifyYourNumber');
  String get otpEnterCodeDescription => _translate('otpEnterCodeDescription');
  String get otpPhoneNumber => _translate('otpPhoneNumber');
  String get otpExpireIn => _translate('otpExpireIn');
  String get otpVerifyAndContinue => _translate('otpVerifyAndContinue');
  String get otpResendCode => _translate('otpResendCode');

  // Forgot Password OTP page strings
  String get forgotPasswordOtpTitle => _translate('forgotPasswordOtpTitle');
  String get forgotPasswordOtpDescription =>
      _translate('forgotPasswordOtpDescription');
  String get forgotPasswordOtpResendCode =>
      _translate('forgotPasswordOtpResendCode');
  String get forgotPasswordOtpVerifyContinue =>
      _translate('forgotPasswordOtpVerifyContinue');

  // New Password page strings
  String get newPasswordTitle => _translate('newPasswordTitle');
  String get newPasswordDescription => _translate('newPasswordDescription');
  String get newPasswordSetLabel => _translate('newPasswordSetLabel');
  String get newPasswordPlaceholder => _translate('newPasswordPlaceholder');
  String get newPasswordConfirmLabel => _translate('newPasswordConfirmLabel');
  String get newPasswordConfirmPlaceholder =>
      _translate('newPasswordConfirmPlaceholder');
  String get newPasswordExample => _translate('newPasswordExample');
  String get newPasswordSaveButton => _translate('newPasswordSaveButton');

  // Password Success Dialog strings
  String get passwordSuccessTitle => _translate('passwordSuccessTitle');
  String get passwordSuccessMessage => _translate('passwordSuccessMessage');
  String get passwordSuccessButton => _translate('passwordSuccessButton');

  // Password reset success page strings
  String get passwordResetSuccessTitle =>
      _translate('passwordResetSuccessTitle');
  String get passwordResetSuccessSubtitle =>
      _translate('passwordResetSuccessSubtitle');
  String get passwordResetSuccessRedirectLabel =>
      _translate('passwordResetSuccessRedirectLabel');
  String get passwordResetSuccessCta => _translate('passwordResetSuccessCta');

  // Social call strings
  String get socialCallStatusCalling => _translate('socialCallStatusCalling');
  String get socialCallStatusOngoing => _translate('socialCallStatusOngoing');
  String get socialCallSpeaker => _translate('socialCallSpeaker');
  String get socialCallMute => _translate('socialCallMute');
  String get socialCallAddParticipant => _translate('socialCallAddParticipant');
  String get socialCallSearch => _translate('socialCallSearch');
  String get socialCallFlip => _translate('socialCallFlip');
  String get socialCallEnd => _translate('socialCallEnd');
  String get socialCallVideo => _translate('socialCallVideo');
  String get socialChatOnline => _translate('socialChatOnline');
  String get socialDisappearTitle => _translate('socialDisappearTitle');
  String get socialDisappearDescription =>
      _translate('socialDisappearDescription');
  String get socialDisappear24Hours => _translate('socialDisappear24Hours');
  String get socialDisappear7Days => _translate('socialDisappear7Days');
  String get socialDisappear90Days => _translate('socialDisappear90Days');
  String get socialDisappearOff => _translate('socialDisappearOff');
  String get socialMuteTitle => _translate('socialMuteTitle');
  String get socialMuteDescription => _translate('socialMuteDescription');
  String get socialMute8Hours => _translate('socialMute8Hours');
  String get socialMute1Week => _translate('socialMute1Week');
  String get socialMute4Weeks => _translate('socialMute4Weeks');
  String get socialMuteAlways => _translate('socialMuteAlways');
  String get socialMuteRowLabelNo => _translate('socialMuteRowLabelNo');
  String get socialContactDisappearing =>
      _translate('socialContactDisappearing');
  String get socialContactMute => _translate('socialContactMute');
  String get socialContactBlockAction => _translate('socialContactBlockAction');
  String get socialContactReportAction =>
      _translate('socialContactReportAction');
  String socialBlockTitle(String name) =>
      _translate('socialBlockTitle').replaceAll('{name}', name);
  String get socialBlockDescriptionOne =>
      _translate('socialBlockDescriptionOne');
  String get socialBlockDescriptionTwo =>
      _translate('socialBlockDescriptionTwo');
  String get socialBlockConfirm => _translate('socialBlockConfirm');
  String socialReportTitle(String name) =>
      _translate('socialReportTitle').replaceAll('{name}', name);
  String get socialReportDescriptionOne =>
      _translate('socialReportDescriptionOne');
  String get socialReportDescriptionTwo =>
      _translate('socialReportDescriptionTwo');
  String get socialReportConfirm => _translate('socialReportConfirm');

  // Dashboard page strings
  String get dashboardServices => _translate('dashboardServices');
  String get dashboardFollow => _translate('dashboardFollow');
  String get dashboardFollowing => _translate('dashboardFollowing');
  String get orderNowStoreName => _translate('orderNowStoreName');
  String get ourPartnersTitle => _translate('ourPartnersTitle');
  String get ourPartnersSubtitle => _translate('ourPartnersSubtitle');
  String get partnerDialogDoordash => _translate('partnerDialogDoordash');
  String get partnerDialogGrubhub => _translate('partnerDialogGrubhub');
  String get partnerDialogUberEats => _translate('partnerDialogUberEats');
  String get foodServicesTitle => _translate('foodServicesTitle');
  String get foodServicesSubtitle => _translate('foodServicesSubtitle');
  String get servicesOrderNow => _translate('servicesOrderNow');
  String get orderNowDialogTitle => _translate('orderNowDialogTitle');
  String get orderNowDialogSubtitle => _translate('orderNowDialogSubtitle');
  String get orderNowDialogPickup => _translate('orderNowDialogPickup');
  String get orderNowDialogPickupDescription =>
      _translate('orderNowDialogPickupDescription');
  String get orderNowDialogDelivery => _translate('orderNowDialogDelivery');
  String get orderNowDialogDeliveryDescription =>
      _translate('orderNowDialogDeliveryDescription');
  String get pickupConfirmationTitle => _translate('pickupConfirmationTitle');
  String get pickupConfirmationInShopPickup =>
      _translate('pickupConfirmationInShopPickup');
  String get pickupConfirmationInstructions =>
      _translate('pickupConfirmationInstructions');
  String get pickupConfirmationTotal => _translate('pickupConfirmationTotal');
  String get pickupConfirmationTax => _translate('pickupConfirmationTax');
  String get pickupConfirmationAmountToBePaid =>
      _translate('pickupConfirmationAmountToBePaid');
  String get pickupConfirmationConfirmOrder =>
      _translate('pickupConfirmationConfirmOrder');
  String get servicesCatering => _translate('servicesCatering');
  String get servicesFoodTruck => _translate('servicesFoodTruck');
  String get foodItemsTitle => _translate('foodItemsTitle');
  String get commonSeeAll => _translate('commonSeeAll');
  String get foodCategoryPizzas => _translate('foodCategoryPizzas');
  String get foodCategoryBurgers => _translate('foodCategoryBurgers');
  String get foodCategoryAlcohol => _translate('foodCategoryAlcohol');
  String get foodCategoryChinese => _translate('foodCategoryChinese');
  String get foodCategoryDrinks => _translate('foodCategoryDrinks');
  String get foodCategoryDessert => _translate('foodCategoryDessert');
  String get foodCategoryTacos => _translate('foodCategoryTacos');
  String get foodCategoryTandoori => _translate('foodCategoryTandoori');
  String get foodCategorySalads => _translate('foodCategorySalads');
  String get foodCategorySouthIndian => _translate('foodCategorySouthIndian');
  String get foodCategoryNorthIndian => _translate('foodCategoryNorthIndian');
  String get foodCategorySandwichesWraps =>
      _translate('foodCategorySandwichesWraps');
  String get foodCategoryMomos => _translate('foodCategoryMomos');
  String get foodCategoryBiryani => _translate('foodCategoryBiryani');
  String get foodCategoryJuices => _translate('foodCategoryJuices');
  String get foodCategoryCakes => _translate('foodCategoryCakes');
  String get foodCategoryIceCream => _translate('foodCategoryIceCream');
  String get foodCategoryTeaCoffee => _translate('foodCategoryTeaCoffee');
  String get allCategories => _translate('allCategories');
  String get alcoholAgeVerificationTitle =>
      _translate('alcoholAgeVerificationTitle');
  String get alcoholAgeVerificationCheck1 =>
      _translate('alcoholAgeVerificationCheck1');
  String get alcoholAgeVerificationCheck2 =>
      _translate('alcoholAgeVerificationCheck2');
  String get alcoholAgeVerificationButton =>
      _translate('alcoholAgeVerificationButton');
  String get alcoholAgeVerificationDisclaimer =>
      _translate('alcoholAgeVerificationDisclaimer');
  String get foodStoreDetailTitle => _translate('foodStoreDetailTitle');
  String get foodStoreDetailClearFilter =>
      _translate('foodStoreDetailClearFilter');
  String get foodStoreDetailMinutes => _translate('foodStoreDetailMinutes');
  String get foodStoreItemChickenTikka =>
      _translate('foodStoreItemChickenTikka');
  String get foodStoreItemMexicanGreenWave =>
      _translate('foodStoreItemMexicanGreenWave');
  String get foodStoreItemFarmhouse => _translate('foodStoreItemFarmhouse');
  String get foodStoreItemPepperoniBlast =>
      _translate('foodStoreItemPepperoniBlast');
  String get foodStoreItemCheesyMargherita =>
      _translate('foodStoreItemCheesyMargherita');
  String get foodStoreItemTandooriPaneer =>
      _translate('foodStoreItemTandooriPaneer');
  String get foodStoreDetailSearchHint =>
      _translate('foodStoreDetailSearchHint');
  String get foodStoreFilterTitle => _translate('foodStoreFilterTitle');
  String get foodStoreFilterOffers => _translate('foodStoreFilterOffers');
  String get foodStoreFilterDelivery => _translate('foodStoreFilterDelivery');
  String get foodStoreFilterPickUp => _translate('foodStoreFilterPickUp');
  String get foodStoreFilterOffer => _translate('foodStoreFilterOffer');
  String get foodStoreFilterOnlinePayment =>
      _translate('foodStoreFilterOnlinePayment');
  String get foodStoreFilterDeliverTime =>
      _translate('foodStoreFilterDeliverTime');
  String get foodStoreFilterPricing => _translate('foodStoreFilterPricing');
  String get foodStoreFilterRating => _translate('foodStoreFilterRating');
  String get foodStoreFilterPriceLow => _translate('foodStoreFilterPriceLow');
  String get foodStoreFilterPriceMid => _translate('foodStoreFilterPriceMid');
  String get foodStoreFilterPriceHigh => _translate('foodStoreFilterPriceHigh');
  String get foodStoreFilterDeliveryFast =>
      _translate('foodStoreFilterDeliveryFast');
  String get foodStoreFilterDeliveryMedium =>
      _translate('foodStoreFilterDeliveryMedium');
  String get foodStoreFilterDeliverySlow =>
      _translate('foodStoreFilterDeliverySlow');
  String get foodStoreFilterApply => _translate('foodStoreFilterApply');
  String get foodStoreFilterClear => _translate('foodStoreFilterClear');
  String get foodEventDetailsTitle => _translate('foodEventDetailsTitle');
  String get foodEventDetailsSubtitle => _translate('foodEventDetailsSubtitle');
  String get foodEventDetailsEventTypeLabel =>
      _translate('foodEventDetailsEventTypeLabel');
  String get foodEventDetailsEventTypeHint =>
      _translate('foodEventDetailsEventTypeHint');
  String get foodEventDetailsEventTypeHelp =>
      _translate('foodEventDetailsEventTypeHelp');
  String get foodEventDetailsDateTimeLabel =>
      _translate('foodEventDetailsDateTimeLabel');
  String get foodEventDetailsDateTimeHint =>
      _translate('foodEventDetailsDateTimeHint');
  String get foodEventDetailsDeliveryDateLabel =>
      _translate('foodEventDetailsDeliveryDateLabel');
  String get foodEventDetailsDeliveryDateHint =>
      _translate('foodEventDetailsDeliveryDateHint');
  String get foodEventDetailsDeliveryTimeLabel =>
      _translate('foodEventDetailsDeliveryTimeLabel');
  String get foodEventDetailsDeliveryTimeHint =>
      _translate('foodEventDetailsDeliveryTimeHint');
  String get foodEventDetailsGuestLabel =>
      _translate('foodEventDetailsGuestLabel');
  String get foodEventDetailsGuestHint =>
      _translate('foodEventDetailsGuestHint');
  String get foodEventDetailsGuestHelp =>
      _translate('foodEventDetailsGuestHelp');
  String get foodEventDetailsCuisineLabel =>
      _translate('foodEventDetailsCuisineLabel');
  String get foodEventDetailsCuisineHint =>
      _translate('foodEventDetailsCuisineHint');
  String get foodEventDetailsBudgetLabel =>
      _translate('foodEventDetailsBudgetLabel');
  String get foodEventDetailsBudgetHint =>
      _translate('foodEventDetailsBudgetHint');
  String get foodEventDetailsInstructionsLabel =>
      _translate('foodEventDetailsInstructionsLabel');
  String get foodEventDetailsInstructionsHint =>
      _translate('foodEventDetailsInstructionsHint');
  String get foodEventDetailsNote => _translate('foodEventDetailsNote');
  String get foodEventDetailsContinue => _translate('foodEventDetailsContinue');
  String get searchFoodPlaceholder => _translate('searchFoodPlaceholder');
  String get filterRatings => _translate('filterRatings');
  String get filterUnderThirtyMin => _translate('filterUnderThirtyMin');
  String get filterPrice => _translate('filterPrice');
  String get filterLatest => _translate('filterLatest');
  String get allStoresTitle => _translate('allStoresTitle');
  String get noStoresFound => _translate('noStoresFound');
  String get foodStoreDescription => _translate('foodStoreDescription');
  String get foodDeliveryTime => _translate('foodDeliveryTime');
  String get cateringDeliverLabel => _translate('cateringDeliverLabel');
  String get cateringAddress => _translate('cateringAddress');
  String get cateringEventDetailsTitle =>
      _translate('cateringEventDetailsTitle');
  String get cateringAddEventDetails => _translate('cateringAddEventDetails');
  String get cateringCuisineIndian => _translate('cateringCuisineIndian');
  String get cateringCuisineMexican => _translate('cateringCuisineMexican');
  String get cateringCuisineItalian => _translate('cateringCuisineItalian');
  String get cateringCuisineAsian => _translate('cateringCuisineAsian');
  String get cateringCuisineAmerican => _translate('cateringCuisineAmerican');
  String get cateringCuisineHealthy => _translate('cateringCuisineHealthy');
  String get cateringCuisineDesserts => _translate('cateringCuisineDesserts');
  String get cateringMenusSectionTitle =>
      _translate('cateringMenusSectionTitle');
  String get cateringMenuSpiceVillaTitle =>
      _translate('cateringMenuSpiceVillaTitle');
  String get cateringMenuSpiceVillaMeta =>
      _translate('cateringMenuSpiceVillaMeta');
  String get cateringMenuSpiceVillaMinOrder =>
      _translate('cateringMenuSpiceVillaMinOrder');
  String get cateringMenuSpiceVillaTags =>
      _translate('cateringMenuSpiceVillaTags');
  String get cateringMenuElRanchoTitle =>
      _translate('cateringMenuElRanchoTitle');
  String get cateringMenuElRanchoMeta => _translate('cateringMenuElRanchoMeta');
  String get cateringMenuElRanchoMinOrder =>
      _translate('cateringMenuElRanchoMinOrder');
  String get cateringMenuElRanchoTags => _translate('cateringMenuElRanchoTags');
  String get cateringMenuTrattoriaTitle =>
      _translate('cateringMenuTrattoriaTitle');
  String get cateringMenuTrattoriaMeta =>
      _translate('cateringMenuTrattoriaMeta');
  String get cateringMenuTrattoriaMinOrder =>
      _translate('cateringMenuTrattoriaMinOrder');
  String get cateringMenuTrattoriaTags =>
      _translate('cateringMenuTrattoriaTags');
  String get cateringMenuFreshFitTitle =>
      _translate('cateringMenuFreshFitTitle');
  String get cateringMenuFreshFitMeta => _translate('cateringMenuFreshFitMeta');
  String get cateringMenuFreshFitMinOrder =>
      _translate('cateringMenuFreshFitMinOrder');
  String get cateringMenuFreshFitTags => _translate('cateringMenuFreshFitTags');
  String get cateringMenuYinYangTitle => _translate('cateringMenuYinYangTitle');
  String get cateringMenuYinYangMeta => _translate('cateringMenuYinYangMeta');
  String get cateringMenuYinYangMinOrder =>
      _translate('cateringMenuYinYangMinOrder');
  String get cateringMenuYinYangTags => _translate('cateringMenuYinYangTags');
  String get cateringMenuBurgerBossTitle =>
      _translate('cateringMenuBurgerBossTitle');
  String get cateringMenuBurgerBossMeta =>
      _translate('cateringMenuBurgerBossMeta');
  String get cateringMenuBurgerBossMinOrder =>
      _translate('cateringMenuBurgerBossMinOrder');
  String get cateringMenuBurgerBossTags =>
      _translate('cateringMenuBurgerBossTags');
  String get foodTruckDialogTitle => _translate('foodTruckDialogTitle');
  String get foodTruckDialogSubtitle => _translate('foodTruckDialogSubtitle');
  String get foodTruckDialogHint => _translate('foodTruckDialogHint');
  String get foodTruckDialogCateringTitle =>
      _translate('foodTruckDialogCateringTitle');
  String get foodTruckDialogCateringSubtitle =>
      _translate('foodTruckDialogCateringSubtitle');
  String get foodTruckDialogVendingTitle =>
      _translate('foodTruckDialogVendingTitle');
  String get foodTruckDialogVendingSubtitle =>
      _translate('foodTruckDialogVendingSubtitle');
  String get foodTruckDialogContinue => _translate('foodTruckDialogContinue');
  String get foodTruckOccasionTitle => _translate('foodTruckOccasionTitle');
  String get foodTruckOccasionOneTime => _translate('foodTruckOccasionOneTime');
  String get foodTruckOccasionRecurring =>
      _translate('foodTruckOccasionRecurring');
  String get foodTruckWeddingTitle => _translate('foodTruckWeddingTitle');
  String get foodTruckWeddingQuestion => _translate('foodTruckWeddingQuestion');
  String get foodTruckWeddingYes => _translate('foodTruckWeddingYes');
  String get foodTruckWeddingNo => _translate('foodTruckWeddingNo');
  String get foodTruckCuisineTitle => _translate('foodTruckCuisineTitle');
  String get foodTruckCuisineSubtitle => _translate('foodTruckCuisineSubtitle');
  String get foodTruckCuisineSelectAll =>
      _translate('foodTruckCuisineSelectAll');
  String get foodTruckCuisineAsian => _translate('foodTruckCuisineAsian');
  String get foodTruckCuisineBbq => _translate('foodTruckCuisineBbq');
  String get foodTruckCuisineBeverages =>
      _translate('foodTruckCuisineBeverages');
  String get foodTruckCuisineBreakfast =>
      _translate('foodTruckCuisineBreakfast');
  String get foodTruckCuisineBurgers => _translate('foodTruckCuisineBurgers');
  String get foodTruckCuisineDessert => _translate('foodTruckCuisineDessert');
  String get foodTruckCuisineHealthy => _translate('foodTruckCuisineHealthy');
  String get foodTruckCuisineMediterranean =>
      _translate('foodTruckCuisineMediterranean');
  String get foodTruckCuisinePizza => _translate('foodTruckCuisinePizza');
  String get foodTruckCuisineSandwiches =>
      _translate('foodTruckCuisineSandwiches');
  String get foodTruckCuisineTacos => _translate('foodTruckCuisineTacos');
  String get foodTruckCuisineOther => _translate('foodTruckCuisineOther');
  String get foodTruckFoodsTitle => _translate('foodTruckFoodsTitle');
  String get foodTruckFoodsSubtitle => _translate('foodTruckFoodsSubtitle');
  String get foodTruckFoodsMealLabel => _translate('foodTruckFoodsMealLabel');
  String get foodTruckFoodsMealLunch => _translate('foodTruckFoodsMealLunch');
  String get foodTruckFoodsMealBreakfast =>
      _translate('foodTruckFoodsMealBreakfast');
  String get foodTruckFoodsMealDessert =>
      _translate('foodTruckFoodsMealDessert');
  String get foodTruckFoodsMealDinner => _translate('foodTruckFoodsMealDinner');
  String get foodTruckFoodsDishLabel => _translate('foodTruckFoodsDishLabel');
  String get foodTruckFoodsDishMain => _translate('foodTruckFoodsDishMain');
  String get foodTruckFoodsDishSide => _translate('foodTruckFoodsDishSide');
  String get foodTruckFoodsDishDrink => _translate('foodTruckFoodsDishDrink');
  String get foodTruckFoodsDishDessert =>
      _translate('foodTruckFoodsDishDessert');
  String get foodTruckGuestCountTitle => _translate('foodTruckGuestCountTitle');
  String get foodTruckGuestCountSubtitle =>
      _translate('foodTruckGuestCountSubtitle');
  String get foodTruckGuestCountHint => _translate('foodTruckGuestCountHint');
  String get foodTruckGuestCountLabel => _translate('foodTruckGuestCountLabel');
  String get foodTruckMenuOptionsTitle =>
      _translate('foodTruckMenuOptionsTitle');
  String get foodTruckMenuOptionsSubtitle =>
      _translate('foodTruckMenuOptionsSubtitle');
  String get foodTruckMenuOptionsDescription =>
      _translate('foodTruckMenuOptionsDescription');
  String get foodTruckMenuOptionsCategoryFood =>
      _translate('foodTruckMenuOptionsCategoryFood');
  String get foodTruckMenuOptionsCategoryDessert =>
      _translate('foodTruckMenuOptionsCategoryDessert');
  String get foodTruckMenuOptionsCategoryDrinks =>
      _translate('foodTruckMenuOptionsCategoryDrinks');
  String get foodTruckMenuOptionsFoodPizza =>
      _translate('foodTruckMenuOptionsFoodPizza');
  String get foodTruckMenuOptionsFoodBurgers =>
      _translate('foodTruckMenuOptionsFoodBurgers');
  String get foodTruckMenuOptionsFoodSandwich =>
      _translate('foodTruckMenuOptionsFoodSandwich');
  String get foodTruckMenuOptionsFoodPasta =>
      _translate('foodTruckMenuOptionsFoodPasta');
  String get foodTruckMenuOptionsFoodBbq =>
      _translate('foodTruckMenuOptionsFoodBbq');
  String get foodTruckMenuOptionsFoodGrilled =>
      _translate('foodTruckMenuOptionsFoodGrilled');
  String get foodTruckMenuOptionsFoodNoodles =>
      _translate('foodTruckMenuOptionsFoodNoodles');
  String get foodTruckMenuOptionsFoodWraps =>
      _translate('foodTruckMenuOptionsFoodWraps');
  String get foodTruckMenuOptionsFoodTacos =>
      _translate('foodTruckMenuOptionsFoodTacos');
  String get foodTruckMenuOptionsDessertCakes =>
      _translate('foodTruckMenuOptionsDessertCakes');
  String get foodTruckMenuOptionsDessertPastries =>
      _translate('foodTruckMenuOptionsDessertPastries');
  String get foodTruckMenuOptionsDessertIceCream =>
      _translate('foodTruckMenuOptionsDessertIceCream');
  String get foodTruckMenuOptionsDessertCheesecake =>
      _translate('foodTruckMenuOptionsDessertCheesecake');
  String get foodTruckMenuOptionsDessertPuddings =>
      _translate('foodTruckMenuOptionsDessertPuddings');
  String get foodTruckMenuOptionsDessertDonuts =>
      _translate('foodTruckMenuOptionsDessertDonuts');
  String get foodTruckMenuOptionsDessertWaffles =>
      _translate('foodTruckMenuOptionsDessertWaffles');
  String get foodTruckMenuOptionsDessertTiramisu =>
      _translate('foodTruckMenuOptionsDessertTiramisu');
  String get foodTruckMenuOptionsDessertCookies =>
      _translate('foodTruckMenuOptionsDessertCookies');
  String get foodTruckMenuOptionsDrinkSoftDrink =>
      _translate('foodTruckMenuOptionsDrinkSoftDrink');
  String get foodTruckMenuOptionsDrinkCoffee =>
      _translate('foodTruckMenuOptionsDrinkCoffee');
  String get foodTruckMenuOptionsDrinkTea =>
      _translate('foodTruckMenuOptionsDrinkTea');
  String get foodTruckMenuOptionsDrinkCocktail =>
      _translate('foodTruckMenuOptionsDrinkCocktail');
  String get foodTruckMenuOptionsDrinkLassi =>
      _translate('foodTruckMenuOptionsDrinkLassi');
  String get foodTruckMenuOptionsDrinkIcedTea =>
      _translate('foodTruckMenuOptionsDrinkIcedTea');
  String get foodTruckMenuOptionsDrinkMocktails =>
      _translate('foodTruckMenuOptionsDrinkMocktails');
  String get foodTruckDateTitle => _translate('foodTruckDateTitle');
  String get foodTruckDateSubtitle => _translate('foodTruckDateSubtitle');
  String get foodTruckDateDescription => _translate('foodTruckDateDescription');
  String get foodTruckDateEventDateTimeLabel =>
      _translate('foodTruckDateEventDateTimeLabel');
  String get foodTruckDateEventDateTimeHint =>
      _translate('foodTruckDateEventDateTimeHint');
  String get foodTruckDateStartDateLabel =>
      _translate('foodTruckDateStartDateLabel');
  String get foodTruckDateStartDateHint =>
      _translate('foodTruckDateStartDateHint');
  String get foodTruckDateEndDateLabel =>
      _translate('foodTruckDateEndDateLabel');
  String get foodTruckDateEndDateHint => _translate('foodTruckDateEndDateHint');
  String get foodTruckDateStartTimeLabel =>
      _translate('foodTruckDateStartTimeLabel');
  String get foodTruckDateStartTimeHint =>
      _translate('foodTruckDateStartTimeHint');
  String get foodTruckDateEndTimeLabel =>
      _translate('foodTruckDateEndTimeLabel');
  String get foodTruckDateEndTimeHint => _translate('foodTruckDateEndTimeHint');
  String get foodTruckDateSingleDay => _translate('foodTruckDateSingleDay');
  String get foodTruckDateMultipleDays =>
      _translate('foodTruckDateMultipleDays');
  String get foodTruckDateFrequencyQuestion =>
      _translate('foodTruckDateFrequencyQuestion');
  String get foodTruckDateFrequencyHint =>
      _translate('foodTruckDateFrequencyHint');
  String get foodTruckDateFrequencySheetTitle =>
      _translate('foodTruckDateFrequencySheetTitle');
  String get foodTruckLocationTitle => _translate('foodTruckLocationTitle');
  String get foodTruckLocationSubtitle =>
      _translate('foodTruckLocationSubtitle');
  String get foodTruckLocationAddressLabel =>
      _translate('foodTruckLocationAddressLabel');
  String get foodTruckLocationAddressHint =>
      _translate('foodTruckLocationAddressHint');
  String get foodTruckLocationCityLabel =>
      _translate('foodTruckLocationCityLabel');
  String get foodTruckLocationCityHint =>
      _translate('foodTruckLocationCityHint');
  String get foodTruckLocationStateLabel =>
      _translate('foodTruckLocationStateLabel');
  String get foodTruckLocationStateHint =>
      _translate('foodTruckLocationStateHint');
  String get foodTruckLocationStateSheetTitle =>
      _translate('foodTruckLocationStateSheetTitle');
  String get foodTruckLocationZipLabel =>
      _translate('foodTruckLocationZipLabel');
  String get foodTruckLocationZipHint => _translate('foodTruckLocationZipHint');
  String get foodTruckLocationCountryLabel =>
      _translate('foodTruckLocationCountryLabel');
  String get foodTruckLocationCountryHint =>
      _translate('foodTruckLocationCountryHint');
  String get foodTruckLocationCountrySheetTitle =>
      _translate('foodTruckLocationCountrySheetTitle');
  String get foodTruckLocationNextLabel =>
      _translate('foodTruckLocationNextLabel');
  String get foodTruckBudgetTitle => _translate('foodTruckBudgetTitle');
  String get foodTruckBudgetSubtitle => _translate('foodTruckBudgetSubtitle');
  String get foodTruckBudgetAmountLabel =>
      _translate('foodTruckBudgetAmountLabel');
  String get foodTruckBudgetAmountHint =>
      _translate('foodTruckBudgetAmountHint');
  String get foodTruckContactTitle => _translate('foodTruckContactTitle');
  String get foodTruckContactSubtitle => _translate('foodTruckContactSubtitle');
  String get foodTruckContactNameLabel =>
      _translate('foodTruckContactNameLabel');
  String get foodTruckContactNameHint => _translate('foodTruckContactNameHint');
  String get foodTruckContactEmailLabel =>
      _translate('foodTruckContactEmailLabel');
  String get foodTruckContactEmailHint =>
      _translate('foodTruckContactEmailHint');
  String get foodTruckContactPhoneLabel =>
      _translate('foodTruckContactPhoneLabel');
  String get foodTruckContactPhoneHint =>
      _translate('foodTruckContactPhoneHint');
  String get foodTruckContactConsentText =>
      _translate('foodTruckContactConsentText');
  String get foodTruckContactSubmitLabel =>
      _translate('foodTruckContactSubmitLabel');
  String get foodTruckAddOnsTitle => _translate('foodTruckAddOnsTitle');
  String get foodTruckAddOnsSubtitle => _translate('foodTruckAddOnsSubtitle');
  String get foodTruckAddOnsHourlyTitle =>
      _translate('foodTruckAddOnsHourlyTitle');
  String get foodTruckAddOnsHourlySubtitle =>
      _translate('foodTruckAddOnsHourlySubtitle');
  String get foodTruckAddOnsCustomTitle =>
      _translate('foodTruckAddOnsCustomTitle');
  String get foodTruckAddOnsCustomSubtitle =>
      _translate('foodTruckAddOnsCustomSubtitle');
  String get foodTruckAddOnsInvoicesTitle =>
      _translate('foodTruckAddOnsInvoicesTitle');
  String get foodTruckAddOnsInvoicesSubtitle =>
      _translate('foodTruckAddOnsInvoicesSubtitle');
  String get foodTruckAddOnsConsultationTitle =>
      _translate('foodTruckAddOnsConsultationTitle');
  String get foodTruckAddOnsConsultationSubtitle =>
      _translate('foodTruckAddOnsConsultationSubtitle');
  String get foodTruckAddOnsContinue => _translate('foodTruckAddOnsContinue');
  String get foodTruckSummaryTitle => _translate('foodTruckSummaryTitle');
  String get foodTruckSummarySubtitle => _translate('foodTruckSummarySubtitle');
  String get foodTruckSummaryAddOnLabel =>
      _translate('foodTruckSummaryAddOnLabel');
  String get foodTruckSummaryInvoicesLabel =>
      _translate('foodTruckSummaryInvoicesLabel');
  String get foodTruckSummaryConsultationLabel =>
      _translate('foodTruckSummaryConsultationLabel');
  String get foodTruckSummaryPrimaryCta =>
      _translate('foodTruckSummaryPrimaryCta');
  String get foodTruckSuccessTitle => _translate('foodTruckSuccessTitle');
  String get foodTruckSuccessSubtitle => _translate('foodTruckSuccessSubtitle');
  String get foodTruckSuccessScheduleMeeting =>
      _translate('foodTruckSuccessScheduleMeeting');
  String get foodTruckWhatHappensNextTitle =>
      _translate('foodTruckWhatHappensNextTitle');
  String get foodTruckWhatHappensNextStep1Title =>
      _translate('foodTruckWhatHappensNextStep1Title');
  String get foodTruckWhatHappensNextStep1Description =>
      _translate('foodTruckWhatHappensNextStep1Description');
  String get foodTruckWhatHappensNextStep2Title =>
      _translate('foodTruckWhatHappensNextStep2Title');
  String get foodTruckWhatHappensNextStep2Description =>
      _translate('foodTruckWhatHappensNextStep2Description');
  String get foodTruckWhatHappensNextStep3Title =>
      _translate('foodTruckWhatHappensNextStep3Title');
  String get foodTruckWhatHappensNextStep3Description =>
      _translate('foodTruckWhatHappensNextStep3Description');
  String get foodTruckWhatHappensNextStep4Title =>
      _translate('foodTruckWhatHappensNextStep4Title');
  String get foodTruckWhatHappensNextStep4Description =>
      _translate('foodTruckWhatHappensNextStep4Description');
  String get foodTruckWhatHappensNextNeedItFaster =>
      _translate('foodTruckWhatHappensNextNeedItFaster');
  String get foodTruckWhatHappensNextContactInfo =>
      _translate('foodTruckWhatHappensNextContactInfo');
  String get foodTruckWhatHappensNextBackToHome =>
      _translate('foodTruckWhatHappensNextBackToHome');

  // Drawer strings
  String get drawerLogoPlaceholder => _translate('drawerLogoPlaceholder');
  String get drawerOrderHistory => _translate('drawerOrderHistory');
  String get drawerPaymentMethods => _translate('drawerPaymentMethods');
  String get drawerFoodTruckBookings => _translate('drawerFoodTruckBookings');
  String get drawerSavedAddresses => _translate('drawerSavedAddresses');
  String get drawerOffersCoupons => _translate('drawerOffersCoupons');
  String get drawerFavorites => _translate('drawerFavorites');
  String get drawerInviteRefer => _translate('drawerInviteRefer');
  String get drawerHelpSupport => _translate('drawerHelpSupport');
  String get drawerFaqs => _translate('drawerFaqs');
  String get drawerFeedback => _translate('drawerFeedback');
  String get drawerDownloadShowTok => _translate('drawerDownloadShowTok');
  String get drawerLogout => _translate('drawerLogout');
  String get drawerVersionLabel => _translate('drawerVersionLabel');

  // Favorites page strings
  String get favoritesTitle => _translate('favoritesTitle');
  String get favoritesTabFood => _translate('favoritesTabFood');
  String get favoritesTabGrocery => _translate('favoritesTabGrocery');
  String get favoritesTabMisc => _translate('favoritesTabMisc');
  String get favoritesAddButton => _translate('favoritesAddButton');
  String get favoritesPriceLabel => _translate('favoritesPriceLabel');

  // Help & Support page strings
  String get helpSupportTitle => _translate('helpSupportTitle');
  String get helpSupportContact => _translate('helpSupportContact');
  String get helpSupportReport => _translate('helpSupportReport');
  String get helpSupportFaqs => _translate('helpSupportFaqs');
  String get helpSupportFeedback => _translate('helpSupportFeedback');
  String get helpSupportAboutApp => _translate('helpSupportAboutApp');

  // Contact & support pages
  String get contactSupportChatTitle => _translate('contactSupportChatTitle');
  String get contactSupportChatSubtitle =>
      _translate('contactSupportChatSubtitle');
  String get contactSupportChatNumber => _translate('contactSupportChatNumber');
  String get contactSupportCallTitle => _translate('contactSupportCallTitle');
  String get contactSupportCallSubtitle =>
      _translate('contactSupportCallSubtitle');
  String get contactSupportCallNumber => _translate('contactSupportCallNumber');
  String get contactSupportEmailTitle => _translate('contactSupportEmailTitle');
  String get contactSupportEmailSubtitle =>
      _translate('contactSupportEmailSubtitle');
  String get contactSupportEmailAddress =>
      _translate('contactSupportEmailAddress');
  String get chatSupportDateLabel => _translate('chatSupportDateLabel');
  String get chatSupportSupportLabel => _translate('chatSupportSupportLabel');
  String get chatSupportUserLabel => _translate('chatSupportUserLabel');
  String get chatSupportMessageSupportIntro =>
      _translate('chatSupportMessageSupportIntro');
  String get chatSupportMessageUserOrderQuestion =>
      _translate('chatSupportMessageUserOrderQuestion');
  String get chatSupportMessageSupportOrderRequest =>
      _translate('chatSupportMessageSupportOrderRequest');
  String get chatSupportMessageUserOrderNumber =>
      _translate('chatSupportMessageUserOrderNumber');
  String get chatSupportTimestamp => _translate('chatSupportTimestamp');
  String get chatSupportComposerPlaceholder =>
      _translate('chatSupportComposerPlaceholder');
  String get chatSupportCustomerCare => _translate('chatSupportCustomerCare');
  String get reportIssueTitle => _translate('reportIssueTitle');
  String get reportIssueTypeLabel => _translate('reportIssueTypeLabel');
  String get reportIssueTypeValue => _translate('reportIssueTypeValue');
  String get reportIssueDescriptionLabel =>
      _translate('reportIssueDescriptionLabel');
  String get reportIssueDescriptionValue =>
      _translate('reportIssueDescriptionValue');
  String get reportIssueAttachmentLabel =>
      _translate('reportIssueAttachmentLabel');
  String get reportIssueUploadButton => _translate('reportIssueUploadButton');
  String get reportIssueSubmitButton => _translate('reportIssueSubmitButton');
  String get reportIssueSuccessMessage =>
      _translate('reportIssueSuccessMessage');
  String get reportIssueTypeRequired => _translate('reportIssueTypeRequired');
  String get reportIssueDescriptionRequired =>
      _translate('reportIssueDescriptionRequired');
  String get faqCategoriesTitle => _translate('faqCategoriesTitle');
  String get faqCategoryOrders => _translate('faqCategoryOrders');
  String get faqCategoryPayments => _translate('faqCategoryPayments');
  String get faqCategoryDelivery => _translate('faqCategoryDelivery');
  String get faqCategoryAccount => _translate('faqCategoryAccount');
  String get faqCategoryReceipts => _translate('faqCategoryReceipts');
  String get faqCategoryOther => _translate('faqCategoryOther');
  String get faqDetailTitle => _translate('faqDetailTitle');
  String get faqSearchPlaceholder => _translate('faqSearchPlaceholder');
  String get faqQuestion1 => _translate('faqQuestion1');
  String get faqAnswer1 => _translate('faqAnswer1');
  String get faqQuestion2 => _translate('faqQuestion2');
  String get faqAnswer2 => _translate('faqAnswer2');
  String get faqQuestion3 => _translate('faqQuestion3');
  String get faqAnswer3 => _translate('faqAnswer3');
  String get faqQuestion4 => _translate('faqQuestion4');
  String get faqAnswer4 => _translate('faqAnswer4');
  String get faqQuestion5 => _translate('faqQuestion5');
  String get faqAnswer5 => _translate('faqAnswer5');
  String get faqQuestion6 => _translate('faqQuestion6');
  String get faqAnswer6 => _translate('faqAnswer6');
  String get aboutAppTitle => _translate('aboutAppTitle');
  String get aboutAppIntroHeading => _translate('aboutAppIntroHeading');
  String get aboutAppIntroBody => _translate('aboutAppIntroBody');
  String get aboutAppBodySecond => _translate('aboutAppBodySecond');
  String get aboutAppBodyThird => _translate('aboutAppBodyThird');
  String get aboutAppBodyConclusion => _translate('aboutAppBodyConclusion');
  String get aboutAppTagline => _translate('aboutAppTagline');
  String get aboutAppLogoLabel => _translate('aboutAppLogoLabel');
  String get paymentMethodsTitle => _translate('paymentMethodsTitle');
  String get paymentMethodsSavedTitle => _translate('paymentMethodsSavedTitle');
  String get paymentMethodsAddCard => _translate('paymentMethodsAddCard');
  String get paymentMethodsDefaultBadge =>
      _translate('paymentMethodsDefaultBadge');
  String get addCardTitle => _translate('addCardTitle');
  String get addCardSubtitle => _translate('addCardSubtitle');
  String get addCardNumberLabel => _translate('addCardNumberLabel');
  String get addCardExpiryLabel => _translate('addCardExpiryLabel');
  String get addCardSecurityCodeLabel => _translate('addCardSecurityCodeLabel');
  String get addCardSaveCta => _translate('addCardSaveCta');
  String get addCardSuccessTitle => _translate('addCardSuccessTitle');
  String get addCardSuccessMessage => _translate('addCardSuccessMessage');
  String get foodTruckBookingsTitle => _translate('foodTruckBookingsTitle');
  String get foodTruckBookingId => _translate('foodTruckBookingId');
  String get foodTruckTruckName => _translate('foodTruckTruckName');
  String get foodTruckCuisineType => _translate('foodTruckCuisineType');
  String get foodTruckBookingType => _translate('foodTruckBookingType');
  String get foodTruckEventDate => _translate('foodTruckEventDate');
  String get foodTruckTimeSlot => _translate('foodTruckTimeSlot');
  String get foodTruckGuestCount => _translate('foodTruckGuestCount');
  String get foodTruckStatus => _translate('foodTruckStatus');
  String get foodTruckEventType => _translate('foodTruckEventType');
  String get foodTruckVenueAddress => _translate('foodTruckVenueAddress');
  String get foodTruckSpecialNotes => _translate('foodTruckSpecialNotes');
  String get foodTruckAmountPaid => _translate('foodTruckAmountPaid');
  String get foodTruckTrackDetails => _translate('foodTruckTrackDetails');
  String get foodTruckDownloadInvoice => _translate('foodTruckDownloadInvoice');
  String get foodTruckStatusInProgress =>
      _translate('foodTruckStatusInProgress');
  String get foodTruckBookingDetailsTitle =>
      _translate('foodTruckBookingDetailsTitle');
  String get foodTruckAmountSummaryTitle =>
      _translate('foodTruckAmountSummaryTitle');
  String get foodTruckCostPerGuest => _translate('foodTruckCostPerGuest');
  String get foodTruckSubtotal => _translate('foodTruckSubtotal');
  String get foodTruckSetupFee => _translate('foodTruckSetupFee');
  String get foodTruckTaxes => _translate('foodTruckTaxes');
  String get foodTruckTotalAmount => _translate('foodTruckTotalAmount');
  String get foodTruckPaymentStatus => _translate('foodTruckPaymentStatus');
  String get foodTruckPaymentMode => _translate('foodTruckPaymentMode');
  String get foodTruckPaymentId => _translate('foodTruckPaymentId');
  String get foodTruckPaymentDate => _translate('foodTruckPaymentDate');
  String get foodTruckDialogNext => _translate('foodTruckDialogNext');
  String get foodTruckDialogBack => _translate('foodTruckDialogBack');
  String get foodTruckDialogCancel => _translate('foodTruckDialogCancel');
  String get savedAddressesTitle => _translate('savedAddressesTitle');
  String get savedAddressesSavedLabel => _translate('savedAddressesSavedLabel');
  String get savedAddressesAddButton => _translate('savedAddressesAddButton');
  String get savedAddressesDefaultBadge =>
      _translate('savedAddressesDefaultBadge');
  String get addAddressTitle => _translate('addAddressTitle');
  String get addAddressNicknameLabel => _translate('addAddressNicknameLabel');
  String get addAddressNicknameHint => _translate('addAddressNicknameHint');
  String get addAddressFullLabel => _translate('addAddressFullLabel');
  String get addAddressFullHint => _translate('addAddressFullHint');
  String get addAddressMakeDefault => _translate('addAddressMakeDefault');
  String get addAddressConfirm => _translate('addAddressConfirm');
  String get addAddressSuccessTitle => _translate('addAddressSuccessTitle');
  String get addAddressSuccessMessage => _translate('addAddressSuccessMessage');
  String get offersCouponsTitle => _translate('offersCouponsTitle');
  String get offersSolidTitle => _translate('offersSolidTitle');
  String get offersPromoTitle => _translate('offersPromoTitle');
  String get offersCardCodePrefix => _translate('offersCardCodePrefix');
  String get offersCopyCodeButton => _translate('offersCopyCodeButton');
  String get offersCopySuccess => _translate('offersCopySuccess');
  String get offersCardFruitsTitle => _translate('offersCardFruitsTitle');
  String get offersCardDetergentTitle => _translate('offersCardDetergentTitle');
  String get offersCardDeliveryTitle => _translate('offersCardDeliveryTitle');
  String get offersPromoFirstCode => _translate('offersPromoFirstCode');
  String get offersPromoFirstDescription =>
      _translate('offersPromoFirstDescription');
  String get offersPromoFirstMinOrder => _translate('offersPromoFirstMinOrder');
  String get offersPromoFirstValidity => _translate('offersPromoFirstValidity');
  String get offersPromoSecondCode => _translate('offersPromoSecondCode');
  String get offersPromoSecondDescription =>
      _translate('offersPromoSecondDescription');
  String get offersPromoSecondMinOrder =>
      _translate('offersPromoSecondMinOrder');
  String get offersPromoSecondValidity =>
      _translate('offersPromoSecondValidity');
  String get inviteTitle => _translate('inviteTitle');
  String get inviteSubtitle => _translate('inviteSubtitle');
  String get inviteRewardsLabel => _translate('inviteRewardsLabel');
  String get inviteReferralCodeLabel => _translate('inviteReferralCodeLabel');
  String get inviteCopyCode => _translate('inviteCopyCode');
  String get inviteCopySuccess => _translate('inviteCopySuccess');
  String get inviteShareCta => _translate('inviteShareCta');
  String get inviteFriendsJoined => _translate('inviteFriendsJoined');
  String get inviteRewardsEarned => _translate('inviteRewardsEarned');
  String get inviteHowItWorks => _translate('inviteHowItWorks');
  String get inviteStepOne => _translate('inviteStepOne');
  String get inviteStepTwo => _translate('inviteStepTwo');
  String get inviteStepThree => _translate('inviteStepThree');
  String get inviteDialogTitle => _translate('inviteDialogTitle');
  String get inviteDialogWhatsapp => _translate('inviteDialogWhatsapp');
  String get inviteDialogEmail => _translate('inviteDialogEmail');
  String get inviteDialogLink => _translate('inviteDialogLink');
  String get inviteDialogFacebook => _translate('inviteDialogFacebook');
  String get inviteHeroTitle => _translate('inviteHeroTitle');
  String get inviteHeroSubtitle => _translate('inviteHeroSubtitle');

  // Cart page strings
  String get openCartTitle => _translate('openCartTitle');
  String get cartTitle => _translate('cartTitle');
  String get cartViewCart => _translate('cartViewCart');
  String get cartAddItem => _translate('cartAddItem');
  String get cartRecentlyOrdered => _translate('cartRecentlyOrdered');
  String get cartTotalAmount => _translate('cartTotalAmount');
  String get cartCheckout => _translate('cartCheckout');
  String get cartAddToCart => _translate('cartAddToCart');
  String get restaurantViewTitle => _translate('restaurantViewTitle');
  String get restaurantViewDescription =>
      _translate('restaurantViewDescription');
  String get restaurantViewCuisines => _translate('restaurantViewCuisines');
  String get restaurantViewDiscountLabel =>
      _translate('restaurantViewDiscountLabel');
  String get restaurantViewPostsLabel => _translate('restaurantViewPostsLabel');
  String get restaurantViewDislikesLabel =>
      _translate('restaurantViewDislikesLabel');
  String get restaurantViewLikesLabel => _translate('restaurantViewLikesLabel');
  String get restaurantViewRestaurantPostsTab =>
      _translate('restaurantViewRestaurantPostsTab');
  String get restaurantViewCustomerPostsTab =>
      _translate('restaurantViewCustomerPostsTab');
  String restaurantViewDeliveryTime(String minutes) {
    final template = _translate('restaurantViewDeliveryTime');
    return template.replaceFirst('{minutes}', minutes);
  }

  String restaurantViewViewsLabel(String views) {
    final template = _translate('restaurantViewViewsLabel');
    return template.replaceFirst('{views}', views);
  }

  // Notifications page strings
  String get notificationsTitle => _translate('notificationsTitle');
  String get notificationsToday => _translate('notificationsToday');
  String get notificationsYesterday => _translate('notificationsYesterday');

  // Pro Biz page strings
  String get proBizTitle => _translate('proBizTitle');
  String get proBizSubtitle => _translate('proBizSubtitle');
  String get proBizChooseCategory => _translate('proBizChooseCategory');
  String get proBizCategoryFood => _translate('proBizCategoryFood');
  String get proBizCategoryGrocery => _translate('proBizCategoryGrocery');
  String get proBizCategoryShopping => _translate('proBizCategoryShopping');
  String get proBizCategoryIt => _translate('proBizCategoryIt');
  String get proBizCategoryHomeServices =>
      _translate('proBizCategoryHomeServices');
  String get proBizCategoryJob => _translate('proBizCategoryJob');
  String get proBizLocationNewYork => _translate('proBizLocationNewYork');
  String get proBizComingSoon => _translate('proBizComingSoon');
  String get jobsComingSoonTitle => _translate('jobsComingSoonTitle');
  String get jobsComingSoonSubtitle => _translate('jobsComingSoonSubtitle');
  String get groceryTitle => _translate('groceryTitle');
  String get groceryCategoriesTitle => _translate('groceryCategoriesTitle');
  String get grocerySearchPlaceholder => _translate('grocerySearchPlaceholder');
  String get groceryFilterRatings => _translate('groceryFilterRatings');
  String get groceryFilterUnder30 => _translate('groceryFilterUnder30');
  String get groceryFilterPrice => _translate('groceryFilterPrice');
  String get groceryFilterLocal => _translate('groceryFilterLocal');
  String get groceryAllStoresTitle => _translate('groceryAllStoresTitle');
  String get groceryCategoryFruits => _translate('groceryCategoryFruits');
  String get groceryCategoryHousehold => _translate('groceryCategoryHousehold');
  String get groceryCategoryBaby => _translate('groceryCategoryBaby');
  String get groceryCategoryVegetables =>
      _translate('groceryCategoryVegetables');
  String get groceryCategoryDrinks => _translate('groceryCategoryDrinks');
  String get groceryCategorySnacks => _translate('groceryCategorySnacks');
  String get groceryStoreDeliveryInfo => _translate('groceryStoreDeliveryInfo');
  String get searchTitle => _translate('searchTitle');
  String get searchInputPlaceholder => _translate('searchInputPlaceholder');
  String get searchRecentKeywordsTitle =>
      _translate('searchRecentKeywordsTitle');
  String get searchResultsTitle => _translate('searchResultsTitle');
  String get searchRestaurantsTitle => _translate('searchRestaurantsTitle');
  String get searchFoodsTitle => _translate('searchFoodsTitle');
  String get searchSizeLabel => _translate('searchSizeLabel');
  String get searchQuantityLabel => _translate('searchQuantityLabel');
  String get searchKeywordBurger => _translate('searchKeywordBurger');
  String get searchKeywordRolls => _translate('searchKeywordRolls');
  String get searchKeywordPizza => _translate('searchKeywordPizza');
  String get searchKeywordBiryani => _translate('searchKeywordBiryani');
  String get searchRestaurantRoseBurger =>
      _translate('searchRestaurantRoseBurger');
  String get searchRestaurantAmericanSpicyBurger =>
      _translate('searchRestaurantAmericanSpicyBurger');
  String get searchRestaurantCafenio => _translate('searchRestaurantCafenio');
  String get searchFoodClassicChickenBurger =>
      _translate('searchFoodClassicChickenBurger');
  String get searchFoodPaneerSupremeBurger =>
      _translate('searchFoodPaneerSupremeBurger');
  String get searchFoodChickenTikkaBurger =>
      _translate('searchFoodChickenTikkaBurger');
  String get searchFoodSpicyChickenZinger =>
      _translate('searchFoodSpicyChickenZinger');
  String get merchantAppDialogMessage => _translate('merchantAppDialogMessage');
  String get merchantAppDialogAppStoreLine1 =>
      _translate('merchantAppDialogAppStoreLine1');
  String get merchantAppDialogAppStoreLine2 =>
      _translate('merchantAppDialogAppStoreLine2');
  String get merchantAppDialogPlayStoreLine1 =>
      _translate('merchantAppDialogPlayStoreLine1');
  String get merchantAppDialogPlayStoreLine2 =>
      _translate('merchantAppDialogPlayStoreLine2');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
