import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_och.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('och'),
    Locale('zh'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'TouchFish'**
  String get appName;

  /// Application subtitle on welcome screen
  ///
  /// In en, this message translates to:
  /// **'Modern instant messaging'**
  String get appSubtitle;

  /// Button to start using the app
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get welcomeStart;

  /// No description provided for @welcomeFeatureLightweightTitle.
  ///
  /// In en, this message translates to:
  /// **'Lightweight'**
  String get welcomeFeatureLightweightTitle;

  /// No description provided for @welcomeFeatureLightweightDesc.
  ///
  /// In en, this message translates to:
  /// **'Efficient and resource-friendly design'**
  String get welcomeFeatureLightweightDesc;

  /// No description provided for @welcomeFeatureMultiplatformTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-platform'**
  String get welcomeFeatureMultiplatformTitle;

  /// No description provided for @welcomeFeatureMultiplatformDesc.
  ///
  /// In en, this message translates to:
  /// **'Support Windows, macOS, Linux, Android and Web'**
  String get welcomeFeatureMultiplatformDesc;

  /// No description provided for @welcomeFeatureLanTitle.
  ///
  /// In en, this message translates to:
  /// **'No Internet'**
  String get welcomeFeatureLanTitle;

  /// No description provided for @welcomeFeatureLanDesc.
  ///
  /// In en, this message translates to:
  /// **'No Internet connection needed, works seamlessly on LAN'**
  String get welcomeFeatureLanDesc;

  /// No description provided for @loginUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get loginUsername;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginLogin;

  /// No description provided for @loginRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get loginRegister;

  /// No description provided for @loginMsgLoginNotImpl.
  ///
  /// In en, this message translates to:
  /// **'Login function not implemented yet'**
  String get loginMsgLoginNotImpl;

  /// No description provided for @loginMsgRegisterNotImpl.
  ///
  /// In en, this message translates to:
  /// **'Register function not implemented yet'**
  String get loginMsgRegisterNotImpl;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerTitle;

  /// No description provided for @registerCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get registerCreateAccount;

  /// No description provided for @registerAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Set up your account'**
  String get registerAccountInfo;

  /// No description provided for @registerEmailInfo.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get registerEmailInfo;

  /// No description provided for @registerVerifyInfo.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get registerVerifyInfo;

  /// No description provided for @registerUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get registerUsername;

  /// No description provided for @registerPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get registerPassword;

  /// No description provided for @registerConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get registerConfirmPassword;

  /// No description provided for @registerEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get registerEmail;

  /// No description provided for @registerVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification Code (6 digits)'**
  String get registerVerificationCode;

  /// No description provided for @registerNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get registerNextStep;

  /// No description provided for @registerPreviousStep.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get registerPreviousStep;

  /// No description provided for @registerComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get registerComplete;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Back to login'**
  String get registerHaveAccount;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration Successful!'**
  String get registerSuccess;

  /// No description provided for @registerSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account has been created successfully'**
  String get registerSuccessMessage;

  /// No description provided for @registerBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get registerBackToLogin;

  /// No description provided for @registerErrorUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter username'**
  String get registerErrorUsernameRequired;

  /// No description provided for @registerErrorUsernameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least {count} characters'**
  String registerErrorUsernameMinLength(int count);

  /// No description provided for @registerErrorUsernameReserved.
  ///
  /// In en, this message translates to:
  /// **'This username is reserved'**
  String get registerErrorUsernameReserved;

  /// No description provided for @registerErrorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter password'**
  String get registerErrorPasswordRequired;

  /// No description provided for @registerErrorConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter password again'**
  String get registerErrorConfirmPasswordRequired;

  /// No description provided for @registerErrorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get registerErrorPasswordMismatch;

  /// No description provided for @registerErrorVerificationCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter verification code'**
  String get registerErrorVerificationCodeRequired;

  /// No description provided for @registerErrorVerificationCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Verification code must be 6 digits'**
  String get registerErrorVerificationCodeInvalid;

  /// No description provided for @loginErrorEmptyFields.
  ///
  /// In en, this message translates to:
  /// **'Please enter username and password'**
  String get loginErrorEmptyFields;

  /// No description provided for @loginErrorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get loginErrorUserNotFound;

  /// No description provided for @loginErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get loginErrorInvalidCredentials;

  /// No description provided for @loginErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error, please try again'**
  String get loginErrorNetwork;

  /// No description provided for @loginErrorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error, please try again later'**
  String get loginErrorServer;

  /// No description provided for @loginErrorSessionLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many logged-in devices'**
  String get loginErrorSessionLimit;

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Login session expired, please sign in again'**
  String get sessionExpiredMessage;

  /// No description provided for @sessionEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get sessionEndedTitle;

  /// No description provided for @sessionEndedRevokedMessage.
  ///
  /// In en, this message translates to:
  /// **'This device was signed out from another device. Please sign in again.'**
  String get sessionEndedRevokedMessage;

  /// No description provided for @sessionEndedReplacedMessage.
  ///
  /// In en, this message translates to:
  /// **'The logged-in device limit was reached, so this session was replaced by a newer sign-in. Please sign in again.'**
  String get sessionEndedReplacedMessage;

  /// No description provided for @sessionEndedTerminatedMessage.
  ///
  /// In en, this message translates to:
  /// **'This device was signed out by an administrator. Please sign in again.'**
  String get sessionEndedTerminatedMessage;

  /// No description provided for @savedSessionRestoreConnectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get savedSessionRestoreConnectingTitle;

  /// No description provided for @savedSessionRestoreConnectingMessage.
  ///
  /// In en, this message translates to:
  /// **'Restoring your saved session and verifying your login. Please wait.'**
  String get savedSessionRestoreConnectingMessage;

  /// No description provided for @savedSessionRestoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to use saved session'**
  String get savedSessionRestoreFailedTitle;

  /// No description provided for @savedSessionRestoreFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'This session can\'t be used on the server. Check your network connection or login credentials.'**
  String get savedSessionRestoreFailedMessage;

  /// No description provided for @insecureStorageBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Credentials are Unencrypted'**
  String get insecureStorageBannerTitle;

  /// No description provided for @insecureStorageBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'WebCrypto is not available in HTTP, credentials won\'t be securely stored'**
  String get insecureStorageBannerMessage;

  /// No description provided for @insecureStorageBannerDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get insecureStorageBannerDismiss;

  /// No description provided for @httpsFallbackBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Fell Back to Unencrypted HTTP'**
  String get httpsFallbackBannerTitle;

  /// No description provided for @httpsFallbackBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'HTTPS was enabled, but this server could not open an encrypted connection. Your traffic is now sent over plain HTTP.'**
  String get httpsFallbackBannerMessage;

  /// No description provided for @httpsFallbackBannerDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get httpsFallbackBannerDismiss;

  /// No description provided for @sessionDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Devices'**
  String get sessionDevicesTitle;

  /// No description provided for @sessionDevicesUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server doesn\'t support JWT authentication. Device management is unavailable.'**
  String get sessionDevicesUnsupported;

  /// No description provided for @sessionDevicesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get sessionDevicesCountLabel;

  /// No description provided for @sessionDevicesUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get sessionDevicesUnlimited;

  /// No description provided for @sessionDevicesUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get sessionDevicesUnknownDevice;

  /// No description provided for @sessionDevicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No logged-in devices'**
  String get sessionDevicesEmpty;

  /// No description provided for @sessionDevicesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load devices'**
  String get sessionDevicesLoadFailed;

  /// No description provided for @sessionDevicesCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current device'**
  String get sessionDevicesCurrent;

  /// No description provided for @sessionDevicesIpLabel.
  ///
  /// In en, this message translates to:
  /// **'IP:'**
  String get sessionDevicesIpLabel;

  /// No description provided for @sessionDevicesIssuedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Issued at'**
  String get sessionDevicesIssuedAtLabel;

  /// No description provided for @sessionDevicesExpiresAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires at'**
  String get sessionDevicesExpiresAtLabel;

  /// No description provided for @sessionDevicesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove device'**
  String get sessionDevicesRemove;

  /// No description provided for @sessionDevicesRemoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove device?'**
  String get sessionDevicesRemoveConfirmTitle;

  /// No description provided for @sessionDevicesRemoveConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This device will be signed out immediately. Sign in again to restore access.'**
  String get sessionDevicesRemoveConfirmMessage;

  /// No description provided for @sessionDevicesRemoveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Device removed'**
  String get sessionDevicesRemoveSuccess;

  /// No description provided for @sessionDevicesRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove device, please try again'**
  String get sessionDevicesRemoveFailed;

  /// No description provided for @sessionDevicesRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get sessionDevicesRename;

  /// No description provided for @sessionDevicesRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename device'**
  String get sessionDevicesRenameTitle;

  /// No description provided for @sessionDevicesRenameLabel.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get sessionDevicesRenameLabel;

  /// No description provided for @sessionDevicesRenameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My iPhone'**
  String get sessionDevicesRenameHint;

  /// No description provided for @sessionDevicesRenameHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the default device name'**
  String get sessionDevicesRenameHelper;

  /// No description provided for @sessionDevicesRenameSuccess.
  ///
  /// In en, this message translates to:
  /// **'Device renamed'**
  String get sessionDevicesRenameSuccess;

  /// No description provided for @sessionDevicesRenameFailed.
  ///
  /// In en, this message translates to:
  /// **'Rename failed, please try again'**
  String get sessionDevicesRenameFailed;

  /// No description provided for @sessionDevicesLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get sessionDevicesLocation;

  /// No description provided for @sessionDevicesLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last active'**
  String get sessionDevicesLastSeen;

  /// No description provided for @sessionDevicesTabDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get sessionDevicesTabDevices;

  /// No description provided for @sessionDevicesTabSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionDevicesTabSessions;

  /// No description provided for @sessionDevicesSessionCount.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionDevicesSessionCount;

  /// No description provided for @sessionDevicesUnknownPlatform.
  ///
  /// In en, this message translates to:
  /// **'Unknown platform'**
  String get sessionDevicesUnknownPlatform;

  /// No description provided for @sessionDevicesPlatformIos.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get sessionDevicesPlatformIos;

  /// No description provided for @sessionDevicesPlatformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get sessionDevicesPlatformAndroid;

  /// No description provided for @sessionDevicesPlatformWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get sessionDevicesPlatformWeb;

  /// No description provided for @sessionDevicesPlatformWindows.
  ///
  /// In en, this message translates to:
  /// **'Windows'**
  String get sessionDevicesPlatformWindows;

  /// No description provided for @sessionDevicesPlatformMacos.
  ///
  /// In en, this message translates to:
  /// **'macOS'**
  String get sessionDevicesPlatformMacos;

  /// No description provided for @sessionDevicesPlatformLinux.
  ///
  /// In en, this message translates to:
  /// **'Linux'**
  String get sessionDevicesPlatformLinux;

  /// No description provided for @sessionDevicesRevokeAllOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out all other sessions'**
  String get sessionDevicesRevokeAllOthers;

  /// No description provided for @sessionDevicesRevokeAllOthersConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out all other sessions?'**
  String get sessionDevicesRevokeAllOthersConfirmTitle;

  /// No description provided for @sessionDevicesRevokeAllOthersConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'All other devices will be signed out immediately. You will stay signed in on this device.'**
  String get sessionDevicesRevokeAllOthersConfirmMessage;

  /// No description provided for @sessionDevicesRevokeAllOthersSuccess.
  ///
  /// In en, this message translates to:
  /// **'All other sessions signed out'**
  String get sessionDevicesRevokeAllOthersSuccess;

  /// No description provided for @sessionDevicesRevokeAllOthersFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to sign out other sessions, please try again'**
  String get sessionDevicesRevokeAllOthersFailed;

  /// No description provided for @sessionRestoreNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network connection failed. Please check your network and try again.'**
  String get sessionRestoreNetworkError;

  /// No description provided for @registerErrorCaptchaRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the captcha'**
  String get registerErrorCaptchaRequired;

  /// No description provided for @registerErrorCaptchaInvalid.
  ///
  /// In en, this message translates to:
  /// **'Captcha is incorrect, please try again'**
  String get registerErrorCaptchaInvalid;

  /// No description provided for @registerCaptchaLoad.
  ///
  /// In en, this message translates to:
  /// **'Loading captcha...'**
  String get registerCaptchaLoad;

  /// No description provided for @registerCaptchaCode.
  ///
  /// In en, this message translates to:
  /// **'Captcha'**
  String get registerCaptchaCode;

  /// No description provided for @registerCaptchaRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get registerCaptchaRefresh;

  /// No description provided for @registerCaptchaVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get registerCaptchaVerify;

  /// No description provided for @registerCaptchaVerifyHint.
  ///
  /// In en, this message translates to:
  /// **'Complete the captcha to continue.'**
  String get registerCaptchaVerifyHint;

  /// No description provided for @registerCaptchaVerified.
  ///
  /// In en, this message translates to:
  /// **'Captcha verified'**
  String get registerCaptchaVerified;

  /// No description provided for @registerErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed, please try again'**
  String get registerErrorFailed;

  /// No description provided for @registerConfirmInfo.
  ///
  /// In en, this message translates to:
  /// **'Confirm your registration details'**
  String get registerConfirmInfo;

  /// No description provided for @registerActivateFailed.
  ///
  /// In en, this message translates to:
  /// **'Activation failed, please check the code'**
  String get registerActivateFailed;

  /// No description provided for @registerResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend activation code'**
  String get registerResendCode;

  /// No description provided for @registerResendWait.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String registerResendWait(int seconds);

  /// No description provided for @registerResendRequested.
  ///
  /// In en, this message translates to:
  /// **'New code requested. Check your email.'**
  String get registerResendRequested;

  /// No description provided for @registerResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not request a new code. Please try again.'**
  String get registerResendFailed;

  /// No description provided for @forumLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load forums'**
  String get forumLoadFailed;

  /// No description provided for @forumPostLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load posts'**
  String get forumPostLoadFailed;

  /// No description provided for @forumCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to post comment'**
  String get forumCommentFailed;

  /// No description provided for @forumPostFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to publish post'**
  String get forumPostFailed;

  /// No description provided for @userProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userProfileNotFound;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @videoPlaybackErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Video Playback Error'**
  String get videoPlaybackErrorTitle;

  /// No description provided for @videoPlaybackErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'Error Details:'**
  String get videoPlaybackErrorDetails;

  /// No description provided for @chatMeLabel.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get chatMeLabel;

  /// No description provided for @chatUserFallback.
  ///
  /// In en, this message translates to:
  /// **'User {uid}'**
  String chatUserFallback(String uid);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @settingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No settings'**
  String get settingsEmpty;

  /// No description provided for @settingsCategoryAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsCategoryAppearance;

  /// No description provided for @settingsCategoryNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsCategoryNotifications;

  /// No description provided for @settingsCategoryDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get settingsCategoryDrafts;

  /// No description provided for @settingsSaveChatDraftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Chat Drafts'**
  String get settingsSaveChatDraftsTitle;

  /// No description provided for @settingsSaveChatDraftsDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically save unsent text in each chat. Turning this off clears chat drafts for the current server and account.'**
  String get settingsSaveChatDraftsDesc;

  /// No description provided for @settingsSaveForumDraftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Forum Drafts'**
  String get settingsSaveForumDraftsTitle;

  /// No description provided for @settingsSaveForumDraftsDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically save forum creation, post, comment, and attachment drafts. Turning this off clears forum drafts for the current server and account.'**
  String get settingsSaveForumDraftsDesc;

  /// No description provided for @settingsCategoryAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsCategoryAbout;

  /// No description provided for @settingsCategorySecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsCategorySecurity;

  /// No description provided for @settingsSecurityMasterPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Master Password'**
  String get settingsSecurityMasterPasswordTitle;

  /// No description provided for @settingsSecurityMasterPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock the app with a master password.'**
  String get settingsSecurityMasterPasswordDesc;

  /// No description provided for @settingsSecuritySetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set Master Password'**
  String get settingsSecuritySetPassword;

  /// No description provided for @settingsSecurityChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Master Password'**
  String get settingsSecurityChangePassword;

  /// No description provided for @settingsSecurityCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Master Password'**
  String get settingsSecurityCurrentPassword;

  /// No description provided for @settingsSecurityConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Master Password'**
  String get settingsSecurityConfirmPassword;

  /// No description provided for @settingsSecurityPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Master password must be at least 4 characters'**
  String get settingsSecurityPasswordTooShort;

  /// No description provided for @settingsSecurityPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords do not match'**
  String get settingsSecurityPasswordMismatch;

  /// No description provided for @settingsSecurityPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'Master password set'**
  String get settingsSecurityPasswordSet;

  /// No description provided for @settingsSecurityPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Master password changed'**
  String get settingsSecurityPasswordChanged;

  /// No description provided for @settingsSecurityPasswordDisabled.
  ///
  /// In en, this message translates to:
  /// **'Master password disabled'**
  String get settingsSecurityPasswordDisabled;

  /// No description provided for @settingsSecurityPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect master password'**
  String get settingsSecurityPasswordIncorrect;

  /// No description provided for @settingsSecurityDisablePassword.
  ///
  /// In en, this message translates to:
  /// **'Disable Master Password'**
  String get settingsSecurityDisablePassword;

  /// No description provided for @settingsSecurityDisablePasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Disable the master password? This also disables biometric unlock and the app will no longer be locked.'**
  String get settingsSecurityDisablePasswordConfirm;

  /// No description provided for @settingsSecurityBiometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric Unlock'**
  String get settingsSecurityBiometricTitle;

  /// No description provided for @settingsSecurityBiometricDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock the app with fingerprint or face on supported devices'**
  String get settingsSecurityBiometricDesc;

  /// No description provided for @settingsSecurityBiometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are unavailable on this device'**
  String get settingsSecurityBiometricUnavailable;

  /// No description provided for @settingsSecurityBiometricCancelled.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication was cancelled'**
  String get settingsSecurityBiometricCancelled;

  /// No description provided for @settingsSecurityBiometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to enable biometric unlock'**
  String get settingsSecurityBiometricFailed;

  /// No description provided for @settingsSecurityLockNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock Now'**
  String get settingsSecurityLockNowTitle;

  /// No description provided for @settingsSecurityLockNowDesc.
  ///
  /// In en, this message translates to:
  /// **'Lock the app immediately; a master password or biometrics is required to unlock'**
  String get settingsSecurityLockNowDesc;

  /// No description provided for @settingsShowOnLockScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Above Lock Screen'**
  String get settingsShowOnLockScreenTitle;

  /// No description provided for @settingsShowOnLockScreenDesc.
  ///
  /// In en, this message translates to:
  /// **'When enabled the app can appear above the Android lock screen, letting you view and use content without unlocking (some systems may restrict typing or secure actions)'**
  String get settingsShowOnLockScreenDesc;

  /// No description provided for @settingsBuiltInKeyboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Built-in Soft Keyboard'**
  String get settingsBuiltInKeyboardTitle;

  /// No description provided for @settingsBuiltInKeyboardDesc.
  ///
  /// In en, this message translates to:
  /// **'Use the built-in soft keyboard provided by TouchFish-Client to type. English input only'**
  String get settingsBuiltInKeyboardDesc;

  /// No description provided for @settingsBuiltInKeyboardNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get settingsBuiltInKeyboardNever;

  /// No description provided for @settingsBuiltInKeyboardLock.
  ///
  /// In en, this message translates to:
  /// **'Only when locked'**
  String get settingsBuiltInKeyboardLock;

  /// No description provided for @settingsBuiltInKeyboardAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get settingsBuiltInKeyboardAlways;

  /// No description provided for @settingsLinkOpenModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Links In'**
  String get settingsLinkOpenModeTitle;

  /// No description provided for @settingsLinkOpenModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose how links are opened on Android: in the built-in browser or in an external browser'**
  String get settingsLinkOpenModeDesc;

  /// No description provided for @settingsLinkOpenModeInapp.
  ///
  /// In en, this message translates to:
  /// **'Built-in browser'**
  String get settingsLinkOpenModeInapp;

  /// No description provided for @settingsLinkOpenModeExternal.
  ///
  /// In en, this message translates to:
  /// **'External browser'**
  String get settingsLinkOpenModeExternal;

  /// No description provided for @settingsBrowserSearchEngineTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Engine'**
  String get settingsBrowserSearchEngineTitle;

  /// No description provided for @settingsBrowserSearchEngineDesc.
  ///
  /// In en, this message translates to:
  /// **'Search engine used when typing a search term in the browser address bar'**
  String get settingsBrowserSearchEngineDesc;

  /// No description provided for @settingsBrowserSearchEngineBing.
  ///
  /// In en, this message translates to:
  /// **'Bing'**
  String get settingsBrowserSearchEngineBing;

  /// No description provided for @settingsBrowserSearchEngineDuckduckgo.
  ///
  /// In en, this message translates to:
  /// **'DuckDuckGo'**
  String get settingsBrowserSearchEngineDuckduckgo;

  /// No description provided for @settingsBrowserSearchEngineBaidu.
  ///
  /// In en, this message translates to:
  /// **'Baidu'**
  String get settingsBrowserSearchEngineBaidu;

  /// No description provided for @browserNewTab.
  ///
  /// In en, this message translates to:
  /// **'New Tab'**
  String get browserNewTab;

  /// No description provided for @browserNoTabs.
  ///
  /// In en, this message translates to:
  /// **'All tabs are closed'**
  String get browserNoTabs;

  /// No description provided for @browserCloseTab.
  ///
  /// In en, this message translates to:
  /// **'Close Tab'**
  String get browserCloseTab;

  /// No description provided for @browserAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Type a URL or search the web'**
  String get browserAddressHint;

  /// No description provided for @browserGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get browserGo;

  /// No description provided for @browserBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get browserBack;

  /// No description provided for @browserForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get browserForward;

  /// No description provided for @browserRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get browserRefresh;

  /// No description provided for @browserStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get browserStop;

  /// No description provided for @browserOpenInExternal.
  ///
  /// In en, this message translates to:
  /// **'Open in external browser'**
  String get browserOpenInExternal;

  /// No description provided for @browserOpenInNewTab.
  ///
  /// In en, this message translates to:
  /// **'Open in new tab'**
  String get browserOpenInNewTab;

  /// No description provided for @browserCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get browserCopyLink;

  /// No description provided for @browserCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get browserCopied;

  /// No description provided for @browserOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'No app found to open this link'**
  String get browserOpenFailed;

  /// No description provided for @browserFindOnPage.
  ///
  /// In en, this message translates to:
  /// **'Find on page'**
  String get browserFindOnPage;

  /// No description provided for @browserFindHint.
  ///
  /// In en, this message translates to:
  /// **'Find on page'**
  String get browserFindHint;

  /// No description provided for @browserNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get browserNoResults;

  /// No description provided for @browserShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get browserShare;

  /// No description provided for @browserLoadingFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load page'**
  String get browserLoadingFailed;

  /// No description provided for @browserErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'Error details'**
  String get browserErrorDetails;

  /// No description provided for @browserRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get browserRetry;

  /// No description provided for @browserTabLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Too many tabs open. Close a tab first'**
  String get browserTabLimitReached;

  /// No description provided for @browserRememberDomainTitle.
  ///
  /// In en, this message translates to:
  /// **'Open in external browser?'**
  String get browserRememberDomainTitle;

  /// No description provided for @browserRememberDomainMessage.
  ///
  /// In en, this message translates to:
  /// **'Always open {domain} links in the external browser and add it to the trusted domains?'**
  String browserRememberDomainMessage(Object domain);

  /// No description provided for @browserOpenAnyway.
  ///
  /// In en, this message translates to:
  /// **'Open anyway'**
  String get browserOpenAnyway;

  /// No description provided for @browserDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get browserDownloadTitle;

  /// No description provided for @browserDownloadMessage.
  ///
  /// In en, this message translates to:
  /// **'This link downloads a file. Open it in the external browser to download?'**
  String get browserDownloadMessage;

  /// No description provided for @browserDownloadOpen.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get browserDownloadOpen;

  /// No description provided for @browserAddBookmark.
  ///
  /// In en, this message translates to:
  /// **'Add bookmark'**
  String get browserAddBookmark;

  /// No description provided for @browserRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get browserRemoveBookmark;

  /// No description provided for @browserBookmarkAdded.
  ///
  /// In en, this message translates to:
  /// **'Bookmark added'**
  String get browserBookmarkAdded;

  /// No description provided for @browserBookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get browserBookmarkRemoved;

  /// No description provided for @browserBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get browserBookmarks;

  /// No description provided for @browserBookmarksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet'**
  String get browserBookmarksEmpty;

  /// No description provided for @browserHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get browserHistory;

  /// No description provided for @browserHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get browserHistoryEmpty;

  /// No description provided for @browserHistoryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get browserHistoryClear;

  /// No description provided for @browserExitBrowser.
  ///
  /// In en, this message translates to:
  /// **'Exit browser'**
  String get browserExitBrowser;

  /// No description provided for @browserClearDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear browsing data'**
  String get browserClearDataTitle;

  /// No description provided for @browserClearDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose a time range and the data types to clear'**
  String get browserClearDataDesc;

  /// No description provided for @browserClearDataRangeHour.
  ///
  /// In en, this message translates to:
  /// **'Last hour'**
  String get browserClearDataRangeHour;

  /// No description provided for @browserClearDataRangeDay.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get browserClearDataRangeDay;

  /// No description provided for @browserClearDataRangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get browserClearDataRangeWeek;

  /// No description provided for @browserClearDataRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get browserClearDataRangeAll;

  /// No description provided for @browserClearDataTypeHistory.
  ///
  /// In en, this message translates to:
  /// **'Browsing history'**
  String get browserClearDataTypeHistory;

  /// No description provided for @browserClearDataTypeCookies.
  ///
  /// In en, this message translates to:
  /// **'Cookies and site data'**
  String get browserClearDataTypeCookies;

  /// No description provided for @browserClearDataTypeCache.
  ///
  /// In en, this message translates to:
  /// **'Cached files'**
  String get browserClearDataTypeCache;

  /// No description provided for @browserClearDataCookiesWarning.
  ///
  /// In en, this message translates to:
  /// **'Clearing cookies will sign you out of some websites'**
  String get browserClearDataCookiesWarning;

  /// No description provided for @browserClearDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get browserClearDataConfirm;

  /// No description provided for @browserClearDataDone.
  ///
  /// In en, this message translates to:
  /// **'Browsing data cleared'**
  String get browserClearDataDone;

  /// No description provided for @browserHistorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search history'**
  String get browserHistorySearchHint;

  /// No description provided for @browserBookmarksSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search bookmarks'**
  String get browserBookmarksSearchHint;

  /// No description provided for @browserNoSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get browserNoSearchResults;

  /// No description provided for @browserDeleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get browserDeleteEntry;

  /// No description provided for @browserHistoryToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get browserHistoryToday;

  /// No description provided for @browserHistoryYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get browserHistoryYesterday;

  /// No description provided for @browserNewTabRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get browserNewTabRecent;

  /// No description provided for @browserNewTabOpenBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get browserNewTabOpenBookmarks;

  /// No description provided for @browserNewTabOpenHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get browserNewTabOpenHistory;

  /// No description provided for @browserNewTabSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search or enter address'**
  String get browserNewTabSearchPlaceholder;

  /// No description provided for @settingsBrowserUserAgentTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom User-Agent'**
  String get settingsBrowserUserAgentTitle;

  /// No description provided for @settingsBrowserUserAgentDesc.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for default. Enter a custom User-Agent (e.g. a desktop Chrome one)'**
  String get settingsBrowserUserAgentDesc;

  /// No description provided for @settingsBrowserUserAgentHint.
  ///
  /// In en, this message translates to:
  /// **'Custom User-Agent string'**
  String get settingsBrowserUserAgentHint;

  /// No description provided for @settingsBrowserUserAgentDefault.
  ///
  /// In en, this message translates to:
  /// **'Default (automatic)'**
  String get settingsBrowserUserAgentDefault;

  /// No description provided for @settingsBrowserMixedContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Mixed Content'**
  String get settingsBrowserMixedContentTitle;

  /// No description provided for @settingsBrowserMixedContentDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow secure pages to load insecure (http) resources inside the built-in browser'**
  String get settingsBrowserMixedContentDesc;

  /// No description provided for @settingsBrowserMixedContentBlock.
  ///
  /// In en, this message translates to:
  /// **'Block (default)'**
  String get settingsBrowserMixedContentBlock;

  /// No description provided for @settingsBrowserMixedContentAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get settingsBrowserMixedContentAllow;

  /// No description provided for @settingsBrowserSearchEnginePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsBrowserSearchEnginePrivacy;

  /// No description provided for @settingsLaunchBrowserTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Built-in Browser'**
  String get settingsLaunchBrowserTitle;

  /// No description provided for @settingsLaunchBrowserDesc.
  ///
  /// In en, this message translates to:
  /// **'Open the built-in browser page for testing'**
  String get settingsLaunchBrowserDesc;

  /// No description provided for @browserImageMenuDownload.
  ///
  /// In en, this message translates to:
  /// **'Download image'**
  String get browserImageMenuDownload;

  /// No description provided for @browserDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading image…'**
  String get browserDownloading;

  /// No description provided for @browserDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to download image'**
  String get browserDownloadFailed;

  /// No description provided for @browserRendererGoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Page crashed'**
  String get browserRendererGoneTitle;

  /// No description provided for @browserRendererGoneMessage.
  ///
  /// In en, this message translates to:
  /// **'The page\'s render process has crashed. Reload the page or close this tab.'**
  String get browserRendererGoneMessage;

  /// No description provided for @browserCancelAlwaysExternalTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop opening externally?'**
  String get browserCancelAlwaysExternalTitle;

  /// No description provided for @browserCancelAlwaysExternalMessage.
  ///
  /// In en, this message translates to:
  /// **'{domain} links are currently always opened in the external browser. Stop opening this domain in the external browser?'**
  String browserCancelAlwaysExternalMessage(Object domain);

  /// No description provided for @browserAlwaysExternalEnabled.
  ///
  /// In en, this message translates to:
  /// **'{domain} will always open in the external browser'**
  String browserAlwaysExternalEnabled(Object domain);

  /// No description provided for @browserAlwaysExternalDisabled.
  ///
  /// In en, this message translates to:
  /// **'{domain} links will no longer be forced to open in the external browser'**
  String browserAlwaysExternalDisabled(Object domain);

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'TouchFish is locked'**
  String get lockTitle;

  /// No description provided for @lockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your master password to unlock'**
  String get lockSubtitle;

  /// No description provided for @lockPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Master Password'**
  String get lockPasswordLabel;

  /// No description provided for @lockPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your master password'**
  String get lockPasswordRequired;

  /// No description provided for @lockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// No description provided for @lockBiometricAction.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get lockBiometricAction;

  /// No description provided for @lockErrorInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect master password'**
  String get lockErrorInvalidPassword;

  /// No description provided for @lockErrorBiometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are unavailable on this device'**
  String get lockErrorBiometricUnavailable;

  /// No description provided for @lockErrorBiometricCancelled.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication was cancelled'**
  String get lockErrorBiometricCancelled;

  /// No description provided for @lockErrorBiometricNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock is not enabled'**
  String get lockErrorBiometricNotEnabled;

  /// No description provided for @lockErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unlock failed, please try again'**
  String get lockErrorUnknown;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'Language of the application'**
  String get settingsLanguageDesc;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageZh.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get settingsLanguageZh;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsLanguageCc.
  ///
  /// In en, this message translates to:
  /// **'文言（華夏）'**
  String get settingsLanguageCc;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeDesc.
  ///
  /// In en, this message translates to:
  /// **'Appearance theme of the application'**
  String get settingsThemeDesc;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme Color'**
  String get settingsThemeColorTitle;

  /// No description provided for @settingsThemeColorDesc.
  ///
  /// In en, this message translates to:
  /// **'Primary color used in the application'**
  String get settingsThemeColorDesc;

  /// No description provided for @settingsColorDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get settingsColorDefault;

  /// No description provided for @settingsColorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get settingsColorRed;

  /// No description provided for @settingsColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get settingsColorGreen;

  /// No description provided for @settingsColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get settingsColorPurple;

  /// No description provided for @settingsColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get settingsColorOrange;

  /// No description provided for @settingsColorCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get settingsColorCustom;

  /// No description provided for @settingsCardOpacityTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Opacity'**
  String get settingsCardOpacityTitle;

  /// No description provided for @settingsCardOpacityDesc.
  ///
  /// In en, this message translates to:
  /// **'Adjust the opacity of card backgrounds'**
  String get settingsCardOpacityDesc;

  /// No description provided for @settingsWindowOpacityTitle.
  ///
  /// In en, this message translates to:
  /// **'Window Transparency'**
  String get settingsWindowOpacityTitle;

  /// No description provided for @settingsWindowOpacityDesc.
  ///
  /// In en, this message translates to:
  /// **'Adjust the transparency of the application window (desktop only)'**
  String get settingsWindowOpacityDesc;

  /// No description provided for @settingsBackgroundImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Background Image'**
  String get settingsBackgroundImageTitle;

  /// No description provided for @settingsBackgroundImageDesc.
  ///
  /// In en, this message translates to:
  /// **'Select the application background image'**
  String get settingsBackgroundImageDesc;

  /// No description provided for @settingsBackgroundImageSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Background Image'**
  String get settingsBackgroundImageSelect;

  /// No description provided for @settingsBackgroundImageClear.
  ///
  /// In en, this message translates to:
  /// **'Clear Background Image'**
  String get settingsBackgroundImageClear;

  /// No description provided for @settingsBackgroundImageGenColor.
  ///
  /// In en, this message translates to:
  /// **'Generate Theme from Background'**
  String get settingsBackgroundImageGenColor;

  /// No description provided for @settingsBackgroundImageGenColorDesc.
  ///
  /// In en, this message translates to:
  /// **'Extract dominant color from background as theme color'**
  String get settingsBackgroundImageGenColorDesc;

  /// No description provided for @settingsBackgroundImageSelectSuccess.
  ///
  /// In en, this message translates to:
  /// **'Background image selected'**
  String get settingsBackgroundImageSelectSuccess;

  /// No description provided for @settingsBackgroundImageClearSuccess.
  ///
  /// In en, this message translates to:
  /// **'Background image cleared'**
  String get settingsBackgroundImageClearSuccess;

  /// No description provided for @settingsBackgroundImageGenColorSuccess.
  ///
  /// In en, this message translates to:
  /// **'Theme colors extracted from background'**
  String get settingsBackgroundImageGenColorSuccess;

  /// No description provided for @settingsBackgroundImageGenColorError.
  ///
  /// In en, this message translates to:
  /// **'Failed to extract colors from this image. Try another picture.'**
  String get settingsBackgroundImageGenColorError;

  /// No description provided for @settingsBackgroundBlurTitle.
  ///
  /// In en, this message translates to:
  /// **'Image blur'**
  String get settingsBackgroundBlurTitle;

  /// No description provided for @settingsBackgroundScaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edge scale'**
  String get settingsBackgroundScaleTitle;

  /// No description provided for @settingsBackgroundDimTitle.
  ///
  /// In en, this message translates to:
  /// **'Overlay dimming'**
  String get settingsBackgroundDimTitle;

  /// No description provided for @settingsCustomThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Theme Colors'**
  String get settingsCustomThemeTitle;

  /// No description provided for @settingsCustomThemeDesc.
  ///
  /// In en, this message translates to:
  /// **'Customize various theme colors of the application'**
  String get settingsCustomThemeDesc;

  /// No description provided for @settingsCustomThemeSeedColor.
  ///
  /// In en, this message translates to:
  /// **'Seed Color'**
  String get settingsCustomThemeSeedColor;

  /// No description provided for @settingsCustomThemePrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary Color'**
  String get settingsCustomThemePrimary;

  /// No description provided for @settingsCustomThemeSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary Color'**
  String get settingsCustomThemeSecondary;

  /// No description provided for @settingsCustomThemeTertiary.
  ///
  /// In en, this message translates to:
  /// **'Tertiary Color'**
  String get settingsCustomThemeTertiary;

  /// No description provided for @settingsCustomThemeSurface.
  ///
  /// In en, this message translates to:
  /// **'Surface Color'**
  String get settingsCustomThemeSurface;

  /// No description provided for @settingsCustomThemeBackground.
  ///
  /// In en, this message translates to:
  /// **'Background Color'**
  String get settingsCustomThemeBackground;

  /// No description provided for @settingsCustomThemeError.
  ///
  /// In en, this message translates to:
  /// **'Error Color'**
  String get settingsCustomThemeError;

  /// No description provided for @settingsCustomThemeReset.
  ///
  /// In en, this message translates to:
  /// **'Reset Custom Colors'**
  String get settingsCustomThemeReset;

  /// No description provided for @settingsCustomThemeResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset all custom colors?'**
  String get settingsCustomThemeResetConfirm;

  /// No description provided for @settingsFontFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get settingsFontFamilyTitle;

  /// No description provided for @settingsFontFamilyDesc.
  ///
  /// In en, this message translates to:
  /// **'Application font family'**
  String get settingsFontFamilyDesc;

  /// No description provided for @settingsFontHarmonyOS.
  ///
  /// In en, this message translates to:
  /// **'HarmonyOS Sans SC (Default, Recommended)'**
  String get settingsFontHarmonyOS;

  /// No description provided for @settingsFontSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsFontSystem;

  /// No description provided for @settingsFontCustomOption.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get settingsFontCustomOption;

  /// No description provided for @settingsCustomFontTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom font'**
  String get settingsCustomFontTitle;

  /// No description provided for @settingsCustomFontDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter the name of the system font to use'**
  String get settingsCustomFontDesc;

  /// No description provided for @settingsCustomFontHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Segoe UI'**
  String get settingsCustomFontHint;

  /// No description provided for @settingsSendModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Mode'**
  String get settingsSendModeTitle;

  /// No description provided for @settingsSendModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcut for sending messages'**
  String get settingsSendModeDesc;

  /// No description provided for @settingsSendModeEnter.
  ///
  /// In en, this message translates to:
  /// **'Press Enter to send'**
  String get settingsSendModeEnter;

  /// No description provided for @settingsSendModeCtrlEnter.
  ///
  /// In en, this message translates to:
  /// **'Press Ctrl+Enter to send'**
  String get settingsSendModeCtrlEnter;

  /// No description provided for @settingsEnableMarkdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Render formatted text'**
  String get settingsEnableMarkdownTitle;

  /// No description provided for @settingsEnableMarkdownDesc.
  ///
  /// In en, this message translates to:
  /// **'Render Markdown and LaTeX formatted text'**
  String get settingsEnableMarkdownDesc;

  /// No description provided for @settingsChatVoiceButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice button in input bar'**
  String get settingsChatVoiceButtonTitle;

  /// No description provided for @settingsChatVoiceButtonDesc.
  ///
  /// In en, this message translates to:
  /// **'Show the microphone button in the message input bar (voice mode is always available from the special tab)'**
  String get settingsChatVoiceButtonDesc;

  /// No description provided for @settingsMessageDisplayStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Message Display Style'**
  String get settingsMessageDisplayStyleTitle;

  /// No description provided for @settingsMessageDisplayStyleDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose the message list display style'**
  String get settingsMessageDisplayStyleDesc;

  /// No description provided for @settingsMessageDisplayStyleBubble.
  ///
  /// In en, this message translates to:
  /// **'Bubble'**
  String get settingsMessageDisplayStyleBubble;

  /// No description provided for @settingsMessageDisplayStyleCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact(TF-style)'**
  String get settingsMessageDisplayStyleCompact;

  /// No description provided for @settingsMessageDisplayStyleColumn.
  ///
  /// In en, this message translates to:
  /// **'Column (TF-style+)'**
  String get settingsMessageDisplayStyleColumn;

  /// No description provided for @settingsCloseToTrayTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimize to Tray on Close'**
  String get settingsCloseToTrayTitle;

  /// No description provided for @settingsCloseToTrayDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep running in the background when the window is closed instead of quitting (desktop only)'**
  String get settingsCloseToTrayDesc;

  /// No description provided for @trayShowApp.
  ///
  /// In en, this message translates to:
  /// **'Open TouchFish'**
  String get trayShowApp;

  /// No description provided for @trayHideWindow.
  ///
  /// In en, this message translates to:
  /// **'Hide Window'**
  String get trayHideWindow;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;

  /// No description provided for @trayLock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get trayLock;

  /// No description provided for @trayTooltip.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Client'**
  String get trayTooltip;

  /// No description provided for @titleBarMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get titleBarMinimize;

  /// No description provided for @titleBarMaximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get titleBarMaximize;

  /// No description provided for @titleBarRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get titleBarRestore;

  /// No description provided for @titleBarClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get titleBarClose;

  /// No description provided for @imageZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get imageZoomIn;

  /// No description provided for @imageZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get imageZoomOut;

  /// No description provided for @imageRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get imageRotateLeft;

  /// No description provided for @imageRotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get imageRotateRight;

  /// No description provided for @imageExif.
  ///
  /// In en, this message translates to:
  /// **'View EXIF info'**
  String get imageExif;

  /// No description provided for @imageViewOriginal.
  ///
  /// In en, this message translates to:
  /// **'View original'**
  String get imageViewOriginal;

  /// No description provided for @imageViewThumbnail.
  ///
  /// In en, this message translates to:
  /// **'View thumbnail'**
  String get imageViewThumbnail;

  /// No description provided for @imageThumbnailHint.
  ///
  /// In en, this message translates to:
  /// **'You are viewing a compressed image. Tap HD below to view the original.'**
  String get imageThumbnailHint;

  /// No description provided for @imageFileInfo.
  ///
  /// In en, this message translates to:
  /// **'File info'**
  String get imageFileInfo;

  /// No description provided for @imageQualityThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail'**
  String get imageQualityThumbnail;

  /// No description provided for @imageQualityOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get imageQualityOriginal;

  /// No description provided for @imageInfoFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get imageInfoFileName;

  /// No description provided for @imageInfoFileSize.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get imageInfoFileSize;

  /// No description provided for @imageInfoResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get imageInfoResolution;

  /// No description provided for @imageInfoFileType.
  ///
  /// In en, this message translates to:
  /// **'File type'**
  String get imageInfoFileType;

  /// No description provided for @imageInfoQuality.
  ///
  /// In en, this message translates to:
  /// **'Display quality'**
  String get imageInfoQuality;

  /// No description provided for @imageInfoFileHash.
  ///
  /// In en, this message translates to:
  /// **'File hash'**
  String get imageInfoFileHash;

  /// No description provided for @imageInfoMessageId.
  ///
  /// In en, this message translates to:
  /// **'Message ID'**
  String get imageInfoMessageId;

  /// No description provided for @imageInfoCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get imageInfoCopied;

  /// No description provided for @chatSelectPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select a chat to start talking'**
  String get chatSelectPlaceholder;

  /// No description provided for @forumSelectPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select a forum to view it'**
  String get forumSelectPlaceholder;

  /// No description provided for @forumSelectPostPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select a post to read it'**
  String get forumSelectPostPlaceholder;

  /// No description provided for @forumPostFullScreen.
  ///
  /// In en, this message translates to:
  /// **'View full screen'**
  String get forumPostFullScreen;

  /// No description provided for @forumPostRestoreSplitView.
  ///
  /// In en, this message translates to:
  /// **'Restore split view'**
  String get forumPostRestoreSplitView;

  /// No description provided for @forumSplitDragHandle.
  ///
  /// In en, this message translates to:
  /// **'Drag to resize panels'**
  String get forumSplitDragHandle;

  /// No description provided for @settingsSystemNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'System Notifications'**
  String get settingsSystemNotificationsTitle;

  /// No description provided for @settingsSystemNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Use system notifications for messages'**
  String get settingsSystemNotificationsDesc;

  /// No description provided for @settingsNotificationLevelTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Level'**
  String get settingsNotificationLevelTitle;

  /// No description provided for @settingsNotificationLevelDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose how banner notifications are displayed. Notification list is unaffected'**
  String get settingsNotificationLevelDesc;

  /// No description provided for @settingsNotificationLevelMinimal.
  ///
  /// In en, this message translates to:
  /// **'Level 1: Summary only'**
  String get settingsNotificationLevelMinimal;

  /// No description provided for @settingsNotificationLevelPerSender.
  ///
  /// In en, this message translates to:
  /// **'Level 2: Per sender (default)'**
  String get settingsNotificationLevelPerSender;

  /// No description provided for @settingsNotificationLevelFull.
  ///
  /// In en, this message translates to:
  /// **'Level 3: Show all'**
  String get settingsNotificationLevelFull;

  /// No description provided for @notificationLevelSummary.
  ///
  /// In en, this message translates to:
  /// **'{contacts} contacts sent {messages} messages'**
  String notificationLevelSummary(int contacts, int messages);

  /// No description provided for @notificationReplyAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get notificationReplyAction;

  /// No description provided for @notificationReplyInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type your reply'**
  String get notificationReplyInputHint;

  /// No description provided for @notificationSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Messages'**
  String get notificationSummaryTitle;

  /// No description provided for @notificationSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'New chat messages'**
  String get notificationSummarySubtitle;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'TouchFish notifications'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Messages and activity from TouchFish'**
  String get notificationChannelDesc;

  /// No description provided for @notificationOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open notification'**
  String get notificationOpenAction;

  /// No description provided for @settingsInAppNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'In-App Notifications'**
  String get settingsInAppNotificationsTitle;

  /// No description provided for @settingsInAppNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Show notifications within the application'**
  String get settingsInAppNotificationsDesc;

  /// No description provided for @settingsNotificationSoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Sound'**
  String get settingsNotificationSoundTitle;

  /// No description provided for @settingsNotificationSoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Play sound for in-app notifications'**
  String get settingsNotificationSoundDesc;

  /// No description provided for @settingsChatNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat Notifications'**
  String get settingsChatNotificationsTitle;

  /// No description provided for @settingsChatNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Configure notification settings for private and group chats'**
  String get settingsChatNotificationsDesc;

  /// No description provided for @settingsPrivateChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Private Chat Notifications'**
  String get settingsPrivateChatTitle;

  /// No description provided for @settingsGroupChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Chat Notifications'**
  String get settingsGroupChatTitle;

  /// No description provided for @settingsAboutAppTitle.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get settingsAboutAppTitle;

  /// No description provided for @serverTitle.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverTitle;

  /// No description provided for @serverAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Server'**
  String get serverAdd;

  /// No description provided for @serverEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Server'**
  String get serverEdit;

  /// No description provided for @serverDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Server'**
  String get serverDelete;

  /// No description provided for @serverSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Server'**
  String get serverSelect;

  /// No description provided for @serverUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrlLabel;

  /// No description provided for @serverUrlHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., touchfish.xin'**
  String get serverUrlHint;

  /// No description provided for @serverCannotDeleteLast.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the last server'**
  String get serverCannotDeleteLast;

  /// No description provided for @serverInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Invalid server URL'**
  String get serverInvalidUrl;

  /// No description provided for @serverAddServer.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get serverAddServer;

  /// No description provided for @serverCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get serverCancel;

  /// No description provided for @serverDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get serverDisplayName;

  /// No description provided for @serverDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., TOUCHFISH Server'**
  String get serverDisplayNameHint;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server Address'**
  String get serverAddress;

  /// No description provided for @serverAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., touchfish.xin'**
  String get serverAddressHint;

  /// No description provided for @serverApiPort.
  ///
  /// In en, this message translates to:
  /// **'API Port'**
  String get serverApiPort;

  /// No description provided for @serverApiPortHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 8080'**
  String get serverApiPortHint;

  /// No description provided for @serverTcpPort.
  ///
  /// In en, this message translates to:
  /// **'TCP Port'**
  String get serverTcpPort;

  /// No description provided for @serverTcpPortHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 9090'**
  String get serverTcpPortHint;

  /// No description provided for @serverErrorInvalidAddress.
  ///
  /// In en, this message translates to:
  /// **'Invalid address'**
  String get serverErrorInvalidAddress;

  /// No description provided for @serverErrorInvalidPort.
  ///
  /// In en, this message translates to:
  /// **'Port must be an integer between 0 and 65535'**
  String get serverErrorInvalidPort;

  /// No description provided for @serverErrorDuplicatePort.
  ///
  /// In en, this message translates to:
  /// **'Ports cannot be the same'**
  String get serverErrorDuplicatePort;

  /// No description provided for @serverUseHttps.
  ///
  /// In en, this message translates to:
  /// **'HTTPS'**
  String get serverUseHttps;

  /// No description provided for @serverUseHttpsOn.
  ///
  /// In en, this message translates to:
  /// **'Try encrypted connection (falls back to HTTP)'**
  String get serverUseHttpsOn;

  /// No description provided for @serverUseHttpsOff.
  ///
  /// In en, this message translates to:
  /// **'Use unencrypted connection'**
  String get serverUseHttpsOff;

  /// No description provided for @serverSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get serverSave;

  /// No description provided for @serverTryWss.
  ///
  /// In en, this message translates to:
  /// **'WSS'**
  String get serverTryWss;

  /// No description provided for @serverTryWssOn.
  ///
  /// In en, this message translates to:
  /// **'Try secure WebSocket (falls back to WS)'**
  String get serverTryWssOn;

  /// No description provided for @serverTryWssOff.
  ///
  /// In en, this message translates to:
  /// **'Use unencrypted WebSocket'**
  String get serverTryWssOff;

  /// No description provided for @serverAutoDetectTcpPort.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect TCP Port'**
  String get serverAutoDetectTcpPort;

  /// No description provided for @serverAutoDetectTcpPortDesc.
  ///
  /// In en, this message translates to:
  /// **'Fetch the TCP port from the server automatically'**
  String get serverAutoDetectTcpPortDesc;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announce'**
  String get navAnnouncement;

  /// No description provided for @navForum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get navForum;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get adminTitle;

  /// No description provided for @adminDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage TouchFish server'**
  String get adminDescription;

  /// No description provided for @adminAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have administrator access.'**
  String get adminAccessDenied;

  /// No description provided for @adminRootOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the root account can manage server settings.'**
  String get adminRootOnly;

  /// No description provided for @adminDefaultAssets.
  ///
  /// In en, this message translates to:
  /// **'Default Images'**
  String get adminDefaultAssets;

  /// No description provided for @adminDefaultAssetsDescription.
  ///
  /// In en, this message translates to:
  /// **'Upload the logo and default avatars used by the server.'**
  String get adminDefaultAssetsDescription;

  /// No description provided for @adminDefaultAssetsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load default images'**
  String get adminDefaultAssetsLoadFailed;

  /// No description provided for @adminDefaultAssetChangeAction.
  ///
  /// In en, this message translates to:
  /// **'Upload PNG'**
  String get adminDefaultAssetChangeAction;

  /// No description provided for @adminDefaultAssetPngHint.
  ///
  /// In en, this message translates to:
  /// **'Only PNG files are accepted by the server.'**
  String get adminDefaultAssetPngHint;

  /// No description provided for @adminDefaultAssetPreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable'**
  String get adminDefaultAssetPreviewUnavailable;

  /// No description provided for @adminDefaultAssetLogo.
  ///
  /// In en, this message translates to:
  /// **'Server Logo'**
  String get adminDefaultAssetLogo;

  /// No description provided for @adminDefaultAssetLogoDescription.
  ///
  /// In en, this message translates to:
  /// **'Shown in the app header and server branding surfaces.'**
  String get adminDefaultAssetLogoDescription;

  /// No description provided for @adminDefaultAssetForum.
  ///
  /// In en, this message translates to:
  /// **'Default Forum Image'**
  String get adminDefaultAssetForum;

  /// No description provided for @adminDefaultAssetForumDescription.
  ///
  /// In en, this message translates to:
  /// **'Used when a forum has no custom image.'**
  String get adminDefaultAssetForumDescription;

  /// No description provided for @adminDefaultAssetUser.
  ///
  /// In en, this message translates to:
  /// **'Default User Avatar'**
  String get adminDefaultAssetUser;

  /// No description provided for @adminDefaultAssetUserDescription.
  ///
  /// In en, this message translates to:
  /// **'Used when a user has not uploaded an avatar.'**
  String get adminDefaultAssetUserDescription;

  /// No description provided for @adminDefaultAssetGroup.
  ///
  /// In en, this message translates to:
  /// **'Default Group Avatar'**
  String get adminDefaultAssetGroup;

  /// No description provided for @adminDefaultAssetGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Used when a group has no custom avatar.'**
  String get adminDefaultAssetGroupDescription;

  /// No description provided for @adminDefaultAssetUploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Updated {assetName}.'**
  String adminDefaultAssetUploadSuccess(String assetName);

  /// No description provided for @adminDefaultAssetUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update {assetName}.'**
  String adminDefaultAssetUploadFailed(String assetName);

  /// No description provided for @adminServerSettings.
  ///
  /// In en, this message translates to:
  /// **'Server Settings'**
  String get adminServerSettings;

  /// No description provided for @adminServerSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Update the server name, registration captcha, and key limits.'**
  String get adminServerSettingsDescription;

  /// No description provided for @adminServerSettingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load server settings'**
  String get adminServerSettingsLoadFailed;

  /// No description provided for @adminServerSettingsSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Server settings updated'**
  String get adminServerSettingsSaveSuccess;

  /// No description provided for @adminServerSettingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update server settings'**
  String get adminServerSettingsSaveFailed;

  /// No description provided for @adminServerSettingsInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Please check the server settings form and try again.'**
  String get adminServerSettingsInvalidInput;

  /// No description provided for @adminServerSettingsCaptchaDescription.
  ///
  /// In en, this message translates to:
  /// **'Require a captcha image during registration.'**
  String get adminServerSettingsCaptchaDescription;

  /// No description provided for @adminServerReadOnlyDescription.
  ///
  /// In en, this message translates to:
  /// **'These values are returned by the server and cannot be edited here.'**
  String get adminServerReadOnlyDescription;

  /// No description provided for @adminServerFieldServerName.
  ///
  /// In en, this message translates to:
  /// **'Server Name'**
  String get adminServerFieldServerName;

  /// No description provided for @adminServerFieldCaptcha.
  ///
  /// In en, this message translates to:
  /// **'Registration Captcha'**
  String get adminServerFieldCaptcha;

  /// No description provided for @adminServerFieldFileLastTime.
  ///
  /// In en, this message translates to:
  /// **'File Retention Time (hours)'**
  String get adminServerFieldFileLastTime;

  /// No description provided for @adminServerFileLastTimeDescription.
  ///
  /// In en, this message translates to:
  /// **'Must be 0 or greater.'**
  String get adminServerFileLastTimeDescription;

  /// No description provided for @adminServerFieldGroupsLimit.
  ///
  /// In en, this message translates to:
  /// **'Group Limit'**
  String get adminServerFieldGroupsLimit;

  /// No description provided for @adminServerFieldSingleGroupMaxPeople.
  ///
  /// In en, this message translates to:
  /// **'Single Group Max Members'**
  String get adminServerFieldSingleGroupMaxPeople;

  /// No description provided for @adminServerFieldDefaultJoinTargets.
  ///
  /// In en, this message translates to:
  /// **'Default Friends and Groups'**
  String get adminServerFieldDefaultJoinTargets;

  /// No description provided for @adminServerFieldDefaultJoinTargetsDescription.
  ///
  /// In en, this message translates to:
  /// **'New users automatically become friends with U targets and join G targets. Separate multiple values with spaces, commas, or new lines, for example: U1 U2 G1.'**
  String get adminServerFieldDefaultJoinTargetsDescription;

  /// No description provided for @adminServerFieldMaxFileSize.
  ///
  /// In en, this message translates to:
  /// **'Max File Size'**
  String get adminServerFieldMaxFileSize;

  /// No description provided for @adminServerFieldMaxMessageLength.
  ///
  /// In en, this message translates to:
  /// **'Max Message Length'**
  String get adminServerFieldMaxMessageLength;

  /// No description provided for @adminServerFieldMaxMessageLengthDescription.
  ///
  /// In en, this message translates to:
  /// **'Maximum characters per message (minimum 1).'**
  String get adminServerFieldMaxMessageLengthDescription;

  /// No description provided for @adminServerSectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get adminServerSectionGeneral;

  /// No description provided for @adminServerSectionMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get adminServerSectionMessages;

  /// No description provided for @adminServerSectionFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get adminServerSectionFiles;

  /// No description provided for @adminServerSectionGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get adminServerSectionGroups;

  /// No description provided for @adminServerSectionStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get adminServerSectionStickers;

  /// No description provided for @adminServerSectionFeatures.
  ///
  /// In en, this message translates to:
  /// **'Feature Toggles'**
  String get adminServerSectionFeatures;

  /// No description provided for @adminFeaturePrivateChat.
  ///
  /// In en, this message translates to:
  /// **'Private chat'**
  String get adminFeaturePrivateChat;

  /// No description provided for @adminFeaturePrivateChatDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow users to send one-to-one messages.'**
  String get adminFeaturePrivateChatDescription;

  /// No description provided for @adminFeatureGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get adminFeatureGroupChat;

  /// No description provided for @adminFeatureGroupChatDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow sending messages in groups, and joining or inviting to groups.'**
  String get adminFeatureGroupChatDescription;

  /// No description provided for @adminFeatureGroupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create groups'**
  String get adminFeatureGroupCreate;

  /// No description provided for @adminFeatureGroupCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow users to create new groups.'**
  String get adminFeatureGroupCreateDescription;

  /// No description provided for @adminFeatureFriendRequest.
  ///
  /// In en, this message translates to:
  /// **'Friend requests'**
  String get adminFeatureFriendRequest;

  /// No description provided for @adminFeatureFriendRequestDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow sending friend requests and adding friends.'**
  String get adminFeatureFriendRequestDescription;

  /// No description provided for @adminFeatureReadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Read receipts'**
  String get adminFeatureReadReceipt;

  /// No description provided for @adminFeatureReadReceiptDescription.
  ///
  /// In en, this message translates to:
  /// **'Send private-chat read receipts and let clients query read status.'**
  String get adminFeatureReadReceiptDescription;

  /// No description provided for @adminFeatureForum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get adminFeatureForum;

  /// No description provided for @adminFeatureForumDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable the forum feature.'**
  String get adminFeatureForumDescription;

  /// No description provided for @adminFeatureSticker.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get adminFeatureSticker;

  /// No description provided for @adminFeatureStickerDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable sticker packs and the sticker picker.'**
  String get adminFeatureStickerDescription;

  /// No description provided for @adminFeatureAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get adminFeatureAnnouncement;

  /// No description provided for @adminFeatureAnnouncementDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable server announcements.'**
  String get adminFeatureAnnouncementDescription;

  /// No description provided for @adminFeaturePresence.
  ///
  /// In en, this message translates to:
  /// **'Online presence'**
  String get adminFeaturePresence;

  /// No description provided for @adminFeaturePresenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Let friends see each other\'s online status and receive online / offline events.'**
  String get adminFeaturePresenceDescription;

  /// No description provided for @adminFeatureGroupJoin.
  ///
  /// In en, this message translates to:
  /// **'Join groups'**
  String get adminFeatureGroupJoin;

  /// No description provided for @adminFeatureGroupJoinDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow applying to groups and inviting others. Turn off to keep existing groups read-only for newcomers.'**
  String get adminFeatureGroupJoinDescription;

  /// No description provided for @adminFeatureGroupManage.
  ///
  /// In en, this message translates to:
  /// **'Group management'**
  String get adminFeatureGroupManage;

  /// No description provided for @adminFeatureGroupManageDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow changing group settings, admins, pinned messages, essentials, kicking members, transferring and deleting groups.'**
  String get adminFeatureGroupManageDescription;

  /// No description provided for @adminFeatureEditMessage.
  ///
  /// In en, this message translates to:
  /// **'Edit messages'**
  String get adminFeatureEditMessage;

  /// No description provided for @adminFeatureEditMessageDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow senders to edit their own messages after sending.'**
  String get adminFeatureEditMessageDescription;

  /// No description provided for @adminFeatureRecallMessage.
  ///
  /// In en, this message translates to:
  /// **'Recall messages'**
  String get adminFeatureRecallMessage;

  /// No description provided for @adminFeatureRecallMessageDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow senders to recall messages, and others to view the original.'**
  String get adminFeatureRecallMessageDescription;

  /// No description provided for @adminFeatureFriendBlock.
  ///
  /// In en, this message translates to:
  /// **'Block users'**
  String get adminFeatureFriendBlock;

  /// No description provided for @adminFeatureFriendBlockDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow blocking and unblocking users, and viewing the block list.'**
  String get adminFeatureFriendBlockDescription;

  /// No description provided for @adminFeatureForumCreate.
  ///
  /// In en, this message translates to:
  /// **'Create forums'**
  String get adminFeatureForumCreate;

  /// No description provided for @adminFeatureForumCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow users to create new forum sections.'**
  String get adminFeatureForumCreateDescription;

  /// No description provided for @adminFeatureForumPost.
  ///
  /// In en, this message translates to:
  /// **'Publish posts'**
  String get adminFeatureForumPost;

  /// No description provided for @adminFeatureForumPostDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow publishing posts in forums. Turn off to keep forums read-only.'**
  String get adminFeatureForumPostDescription;

  /// No description provided for @adminFeatureForumComment.
  ///
  /// In en, this message translates to:
  /// **'Comment on posts'**
  String get adminFeatureForumComment;

  /// No description provided for @adminFeatureForumCommentDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow commenting on forum posts.'**
  String get adminFeatureForumCommentDescription;

  /// No description provided for @adminFeatureForumModerate.
  ///
  /// In en, this message translates to:
  /// **'Forum moderation'**
  String get adminFeatureForumModerate;

  /// No description provided for @adminFeatureForumModerateDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow removing posts/comments, pinning, reviewing new forums and managing forum members.'**
  String get adminFeatureForumModerateDescription;

  /// No description provided for @adminFeatureStickerCreate.
  ///
  /// In en, this message translates to:
  /// **'Manage sticker packs'**
  String get adminFeatureStickerCreate;

  /// No description provided for @adminFeatureStickerCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow creating, renaming, deleting and reordering sticker packs and stickers.'**
  String get adminFeatureStickerCreateDescription;

  /// No description provided for @adminFeatureStickerUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload sticker images'**
  String get adminFeatureStickerUpload;

  /// No description provided for @adminFeatureStickerUploadDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow uploading sticker images to the server. Turn off when storage is provided elsewhere.'**
  String get adminFeatureStickerUploadDescription;

  /// No description provided for @adminFeatureTicketReport.
  ///
  /// In en, this message translates to:
  /// **'Report tickets'**
  String get adminFeatureTicketReport;

  /// No description provided for @adminFeatureTicketReportDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow users to file report tickets.'**
  String get adminFeatureTicketReportDescription;

  /// No description provided for @adminFeatureTicketConsult.
  ///
  /// In en, this message translates to:
  /// **'Consult tickets'**
  String get adminFeatureTicketConsult;

  /// No description provided for @adminFeatureTicketConsultDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow users to file consultation tickets.'**
  String get adminFeatureTicketConsultDescription;

  /// No description provided for @adminFeatureTicketAppeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal tickets'**
  String get adminFeatureTicketAppeal;

  /// No description provided for @adminFeatureTicketAppealDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow users to file appeal tickets. Keep this on if punishments can be issued.'**
  String get adminFeatureTicketAppealDescription;

  /// No description provided for @adminFeatureFilesUpload.
  ///
  /// In en, this message translates to:
  /// **'File uploads'**
  String get adminFeatureFilesUpload;

  /// No description provided for @adminFeatureFilesUploadDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow uploading files and attachments in chats.'**
  String get adminFeatureFilesUploadDescription;

  /// No description provided for @adminFeatureFilesAvatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar uploads'**
  String get adminFeatureFilesAvatar;

  /// No description provided for @adminFeatureFilesAvatarDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow uploading user, group, forum avatars and the site logo.'**
  String get adminFeatureFilesAvatarDescription;

  /// No description provided for @adminFeatureSearchMessage.
  ///
  /// In en, this message translates to:
  /// **'Message search'**
  String get adminFeatureSearchMessage;

  /// No description provided for @adminFeatureSearchMessageDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow searching message history.'**
  String get adminFeatureSearchMessageDescription;

  /// No description provided for @adminFeatureSearchUser.
  ///
  /// In en, this message translates to:
  /// **'User search'**
  String get adminFeatureSearchUser;

  /// No description provided for @adminFeatureSearchUserDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow searching users by name.'**
  String get adminFeatureSearchUserDescription;

  /// No description provided for @adminFeatureSearchGroup.
  ///
  /// In en, this message translates to:
  /// **'Group search'**
  String get adminFeatureSearchGroup;

  /// No description provided for @adminFeatureSearchGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow searching public groups.'**
  String get adminFeatureSearchGroupDescription;

  /// No description provided for @adminServerFieldMaxStickerPacks.
  ///
  /// In en, this message translates to:
  /// **'Sticker packs per user'**
  String get adminServerFieldMaxStickerPacks;

  /// No description provided for @adminServerFieldMaxStickersPerPack.
  ///
  /// In en, this message translates to:
  /// **'Stickers per pack'**
  String get adminServerFieldMaxStickersPerPack;

  /// No description provided for @adminServerFieldMaxStickerSize.
  ///
  /// In en, this message translates to:
  /// **'Max sticker size (bytes, -1 unlimited)'**
  String get adminServerFieldMaxStickerSize;

  /// No description provided for @adminServerFieldDailyStickerPackLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily pack creation limit'**
  String get adminServerFieldDailyStickerPackLimit;

  /// No description provided for @adminServerFieldApiPort.
  ///
  /// In en, this message translates to:
  /// **'API Port'**
  String get adminServerFieldApiPort;

  /// No description provided for @adminServerFieldTcpPort.
  ///
  /// In en, this message translates to:
  /// **'TCP Port'**
  String get adminServerFieldTcpPort;

  /// No description provided for @adminServerFieldEmailActivation.
  ///
  /// In en, this message translates to:
  /// **'Email Activation'**
  String get adminServerFieldEmailActivation;

  /// No description provided for @adminServerFieldVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verification Email'**
  String get adminServerFieldVerifyEmail;

  /// No description provided for @adminServerUnlimitedHint.
  ///
  /// In en, this message translates to:
  /// **'Use -1 for unlimited.'**
  String get adminServerUnlimitedHint;

  /// No description provided for @adminServerSectionAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced Configuration'**
  String get adminServerSectionAdvanced;

  /// No description provided for @adminServerSectionLimits.
  ///
  /// In en, this message translates to:
  /// **'Limits & Storage'**
  String get adminServerSectionLimits;

  /// No description provided for @adminServerLimitsDescription.
  ///
  /// In en, this message translates to:
  /// **'Name/username/password length limits, content lengths, storage quotas, and rate limits.'**
  String get adminServerLimitsDescription;

  /// No description provided for @adminServerSectionEmailService.
  ///
  /// In en, this message translates to:
  /// **'Email Verification Service'**
  String get adminServerSectionEmailService;

  /// No description provided for @adminServerEmailDescription.
  ///
  /// In en, this message translates to:
  /// **'When enabled, new users must provide an email and activate their account with a verification code.'**
  String get adminServerEmailDescription;

  /// No description provided for @adminServerEmailEnableDescription.
  ///
  /// In en, this message translates to:
  /// **'Send a verification code to the user\'s email during registration.'**
  String get adminServerEmailEnableDescription;

  /// No description provided for @adminServerFieldSmtpHost.
  ///
  /// In en, this message translates to:
  /// **'SMTP Server Address'**
  String get adminServerFieldSmtpHost;

  /// No description provided for @adminServerSmtpHostDescription.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to auto-detect from the email domain.'**
  String get adminServerSmtpHostDescription;

  /// No description provided for @adminServerFieldSmtpPort.
  ///
  /// In en, this message translates to:
  /// **'SMTP Port'**
  String get adminServerFieldSmtpPort;

  /// No description provided for @adminServerFieldSmtpUseSsl.
  ///
  /// In en, this message translates to:
  /// **'Use Direct SSL'**
  String get adminServerFieldSmtpUseSsl;

  /// No description provided for @adminServerSmtpUseSslDescription.
  ///
  /// In en, this message translates to:
  /// **'On = direct SSL (default 465), off = STARTTLS (default 587).'**
  String get adminServerSmtpUseSslDescription;

  /// No description provided for @adminServerFieldEmailPassword.
  ///
  /// In en, this message translates to:
  /// **'Email Password or App Password'**
  String get adminServerFieldEmailPassword;

  /// No description provided for @adminServerSectionReverseProxy.
  ///
  /// In en, this message translates to:
  /// **'Reverse Proxy'**
  String get adminServerSectionReverseProxy;

  /// No description provided for @adminServerReverseProxyDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable when the server runs behind a reverse proxy (e.g. Nginx) so client IPs and HTTPS are detected correctly.'**
  String get adminServerReverseProxyDescription;

  /// No description provided for @adminServerFieldReverseProxy.
  ///
  /// In en, this message translates to:
  /// **'Enable Reverse Proxy'**
  String get adminServerFieldReverseProxy;

  /// No description provided for @adminServerFieldProxyCount.
  ///
  /// In en, this message translates to:
  /// **'Trusted Proxy Count'**
  String get adminServerFieldProxyCount;

  /// No description provided for @adminServerSectionAuth.
  ///
  /// In en, this message translates to:
  /// **'Authentication & Tokens'**
  String get adminServerSectionAuth;

  /// No description provided for @adminServerAuthDescription.
  ///
  /// In en, this message translates to:
  /// **'Controls how clients authenticate.'**
  String get adminServerAuthDescription;

  /// No description provided for @adminServerFieldJwtExpires.
  ///
  /// In en, this message translates to:
  /// **'JWT Expiry (seconds)'**
  String get adminServerFieldJwtExpires;

  /// No description provided for @adminServerJwtExpiresDescription.
  ///
  /// In en, this message translates to:
  /// **'Default 604800 (7 days), minimum 60.'**
  String get adminServerJwtExpiresDescription;

  /// No description provided for @adminServerFieldJwtMaxPerUser.
  ///
  /// In en, this message translates to:
  /// **'Max Tokens per User'**
  String get adminServerFieldJwtMaxPerUser;

  /// No description provided for @adminServerJwtMaxPerUserDescription.
  ///
  /// In en, this message translates to:
  /// **'0 or -1 means unlimited.'**
  String get adminServerJwtMaxPerUserDescription;

  /// No description provided for @adminServerEmailPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enabling email verification requires a verification email and an email password.'**
  String get adminServerEmailPasswordRequired;

  /// No description provided for @adminServerFieldCaptchaProvider.
  ///
  /// In en, this message translates to:
  /// **'Captcha Provider'**
  String get adminServerFieldCaptchaProvider;

  /// No description provided for @adminServerCaptchaProviderDescription.
  ///
  /// In en, this message translates to:
  /// **'image uses the built-in image captcha; turnstile / hcaptcha / recaptcha use a third-party service.'**
  String get adminServerCaptchaProviderDescription;

  /// No description provided for @adminServerFieldCaptchaSiteKey.
  ///
  /// In en, this message translates to:
  /// **'Captcha Site Key'**
  String get adminServerFieldCaptchaSiteKey;

  /// No description provided for @adminServerFieldCaptchaSecret.
  ///
  /// In en, this message translates to:
  /// **'Captcha Secret'**
  String get adminServerFieldCaptchaSecret;

  /// No description provided for @adminServerCaptchaSecretHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the current secret.'**
  String get adminServerCaptchaSecretHint;

  /// No description provided for @adminServerCaptchaSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Captcha settings updated'**
  String get adminServerCaptchaSaveSuccess;

  /// No description provided for @adminServerCaptchaSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update captcha settings'**
  String get adminServerCaptchaSaveFailed;

  /// No description provided for @adminServerFieldRateLimits.
  ///
  /// In en, this message translates to:
  /// **'Rate Limits (JSON)'**
  String get adminServerFieldRateLimits;

  /// No description provided for @adminServerRateLimitsDescription.
  ///
  /// In en, this message translates to:
  /// **'Per-endpoint request limits in JSON, mapping each endpoint to requests and range. Leave empty to clear all limits.'**
  String get adminServerRateLimitsDescription;

  /// No description provided for @adminServerRateLimitsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Rate limits must be valid JSON'**
  String get adminServerRateLimitsInvalid;

  /// No description provided for @adminServerRateLimitsSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Rate limits updated'**
  String get adminServerRateLimitsSaveSuccess;

  /// No description provided for @adminServerRateLimitsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update rate limits'**
  String get adminServerRateLimitsSaveFailed;

  /// No description provided for @adminServerFieldMinGroupNameLength.
  ///
  /// In en, this message translates to:
  /// **'Min Group Name Length'**
  String get adminServerFieldMinGroupNameLength;

  /// No description provided for @adminServerFieldMaxGroupNameLength.
  ///
  /// In en, this message translates to:
  /// **'Max Group Name Length'**
  String get adminServerFieldMaxGroupNameLength;

  /// No description provided for @adminServerFieldMinUsernameLength.
  ///
  /// In en, this message translates to:
  /// **'Min Username Length'**
  String get adminServerFieldMinUsernameLength;

  /// No description provided for @adminServerFieldMinPasswordLength.
  ///
  /// In en, this message translates to:
  /// **'Min Password Length'**
  String get adminServerFieldMinPasswordLength;

  /// No description provided for @adminServerFieldMaxSignLength.
  ///
  /// In en, this message translates to:
  /// **'Max Signature Length'**
  String get adminServerFieldMaxSignLength;

  /// No description provided for @adminServerFieldMaxIntroductionLength.
  ///
  /// In en, this message translates to:
  /// **'Max Introduction Length'**
  String get adminServerFieldMaxIntroductionLength;

  /// No description provided for @adminServerFieldMaxPostContentLength.
  ///
  /// In en, this message translates to:
  /// **'Max Post Content Length'**
  String get adminServerFieldMaxPostContentLength;

  /// No description provided for @adminServerFieldMaxAvatarSize.
  ///
  /// In en, this message translates to:
  /// **'Max Avatar Size'**
  String get adminServerFieldMaxAvatarSize;

  /// No description provided for @adminServerFieldUserStorageQuota.
  ///
  /// In en, this message translates to:
  /// **'User Storage Quota'**
  String get adminServerFieldUserStorageQuota;

  /// No description provided for @adminServerFieldMaxUserStorageQuota.
  ///
  /// In en, this message translates to:
  /// **'Max Single-User Upload Size'**
  String get adminServerFieldMaxUserStorageQuota;

  /// No description provided for @adminServerFieldMaxStickerStorageQuota.
  ///
  /// In en, this message translates to:
  /// **'Max Sticker Storage Quota'**
  String get adminServerFieldMaxStickerStorageQuota;

  /// No description provided for @adminServerFieldJwtRefreshExpires.
  ///
  /// In en, this message translates to:
  /// **'JWT Refresh Expiry (seconds)'**
  String get adminServerFieldJwtRefreshExpires;

  /// No description provided for @adminServerFieldFileDownloadMode.
  ///
  /// In en, this message translates to:
  /// **'File Download Mode'**
  String get adminServerFieldFileDownloadMode;

  /// No description provided for @adminServerFileDownloadModeDescription.
  ///
  /// In en, this message translates to:
  /// **'redirect or proxy.'**
  String get adminServerFileDownloadModeDescription;

  /// No description provided for @adminServerFieldMediaFeatures.
  ///
  /// In en, this message translates to:
  /// **'Enable Media Features'**
  String get adminServerFieldMediaFeatures;

  /// No description provided for @adminServerMediaFeaturesDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow media processing such as thumbnails.'**
  String get adminServerMediaFeaturesDescription;

  /// No description provided for @adminServerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get adminServerSearchHint;

  /// No description provided for @adminServerSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching settings found'**
  String get adminServerSearchNoResults;

  /// No description provided for @adminServerUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get adminServerUnlimited;

  /// No description provided for @adminServerUnsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes'**
  String get adminServerUnsavedChanges;

  /// No description provided for @adminServerUndoChanges.
  ///
  /// In en, this message translates to:
  /// **'Undo changes'**
  String get adminServerUndoChanges;

  /// No description provided for @adminServerDiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get adminServerDiscardChanges;

  /// No description provided for @adminServerDiscardAndRefresh.
  ///
  /// In en, this message translates to:
  /// **'Discard & refresh'**
  String get adminServerDiscardAndRefresh;

  /// No description provided for @adminServerDiscardConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get adminServerDiscardConfirmTitle;

  /// No description provided for @adminServerDiscardConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current edits will be lost.'**
  String get adminServerDiscardConfirmMessage;

  /// No description provided for @adminServerSectionRateLimits.
  ///
  /// In en, this message translates to:
  /// **'Rate Limits'**
  String get adminServerSectionRateLimits;

  /// No description provided for @adminServerSectionServerInfo.
  ///
  /// In en, this message translates to:
  /// **'Server Info'**
  String get adminServerSectionServerInfo;

  /// No description provided for @adminPendingForums.
  ///
  /// In en, this message translates to:
  /// **'Pending Forums'**
  String get adminPendingForums;

  /// No description provided for @adminPendingForumsDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and approve newly created forums.'**
  String get adminPendingForumsDescription;

  /// No description provided for @adminPendingForumsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No forums are waiting for review.'**
  String get adminPendingForumsEmpty;

  /// No description provided for @adminPendingForumsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load pending forums'**
  String get adminPendingForumsLoadFailed;

  /// No description provided for @adminPendingForumQueueId.
  ///
  /// In en, this message translates to:
  /// **'Queue #{queueId}'**
  String adminPendingForumQueueId(int queueId);

  /// No description provided for @adminPendingForumCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator UID: {uid}'**
  String adminPendingForumCreator(String uid);

  /// No description provided for @adminPendingForumEditBadge.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get adminPendingForumEditBadge;

  /// No description provided for @adminPendingForumNoIntroduction.
  ///
  /// In en, this message translates to:
  /// **'No introduction provided.'**
  String get adminPendingForumNoIntroduction;

  /// No description provided for @adminApproveForumAction.
  ///
  /// In en, this message translates to:
  /// **'Approve Forum'**
  String get adminApproveForumAction;

  /// No description provided for @adminApproveForumConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve forum'**
  String get adminApproveForumConfirmTitle;

  /// No description provided for @adminApproveForumConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Approve \"{forumName}\" and publish it to the forum list?'**
  String adminApproveForumConfirmMessage(String forumName);

  /// No description provided for @adminApproveForumSuccess.
  ///
  /// In en, this message translates to:
  /// **'Approved \"{forumName}\".'**
  String adminApproveForumSuccess(String forumName);

  /// No description provided for @adminApproveForumFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to approve forum.'**
  String get adminApproveForumFailed;

  /// No description provided for @adminRejectForumAction.
  ///
  /// In en, this message translates to:
  /// **'Reject Forum'**
  String get adminRejectForumAction;

  /// No description provided for @adminRejectForumConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject forum'**
  String get adminRejectForumConfirmTitle;

  /// No description provided for @adminRejectForumConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Reject \"{forumName}\" and remove it from the review queue?'**
  String adminRejectForumConfirmMessage(String forumName);

  /// No description provided for @adminRejectForumSuccess.
  ///
  /// In en, this message translates to:
  /// **'Rejected \"{forumName}\".'**
  String adminRejectForumSuccess(String forumName);

  /// No description provided for @adminRejectForumFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to reject forum.'**
  String get adminRejectForumFailed;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Not Logged In'**
  String get accountUnauthorized;

  /// No description provided for @accountLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get accountLogin;

  /// No description provided for @accountCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get accountCreateAccount;

  /// No description provided for @accountCreateAccountDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign up for a new account'**
  String get accountCreateAccountDescription;

  /// No description provided for @accountLoginDescription.
  ///
  /// In en, this message translates to:
  /// **'Log in to your account'**
  String get accountLoginDescription;

  /// No description provided for @accountNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get accountNotifications;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get accountSettings;

  /// No description provided for @accountEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get accountEditProfile;

  /// No description provided for @accountProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get accountProfile;

  /// No description provided for @accountAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get accountAbout;

  /// No description provided for @accountDebugOptions.
  ///
  /// In en, this message translates to:
  /// **'Debug Options'**
  String get accountDebugOptions;

  /// No description provided for @accountLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get accountLogout;

  /// No description provided for @accountLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get accountLogoutConfirm;

  /// No description provided for @accountDescriptionNone.
  ///
  /// In en, this message translates to:
  /// **'No signature'**
  String get accountDescriptionNone;

  /// No description provided for @accountSignature.
  ///
  /// In en, this message translates to:
  /// **'Personal Signature'**
  String get accountSignature;

  /// No description provided for @accountEditSignature.
  ///
  /// In en, this message translates to:
  /// **'Edit Signature'**
  String get accountEditSignature;

  /// No description provided for @accountCreateSignature.
  ///
  /// In en, this message translates to:
  /// **'Create Signature'**
  String get accountCreateSignature;

  /// No description provided for @accountUpdateSignature.
  ///
  /// In en, this message translates to:
  /// **'Update Signature'**
  String get accountUpdateSignature;

  /// No description provided for @accountSignaturePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your personal signature...'**
  String get accountSignaturePlaceholder;

  /// No description provided for @accountAppSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get accountAppSettings;

  /// No description provided for @accountSessionDevices.
  ///
  /// In en, this message translates to:
  /// **'Session Devices'**
  String get accountSessionDevices;

  /// No description provided for @accountLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock Now'**
  String get accountLockNow;

  /// No description provided for @accountUpdateYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Your Profile'**
  String get accountUpdateYourProfile;

  /// No description provided for @accountFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get accountFriends;

  /// No description provided for @accountFriendsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No friends yet'**
  String get accountFriendsEmpty;

  /// No description provided for @accountFriendsOnlineCount.
  ///
  /// In en, this message translates to:
  /// **'{count} online'**
  String accountFriendsOnlineCount(int count);

  /// No description provided for @accountBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get accountBlocked;

  /// No description provided for @accountBlockedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody is blocked'**
  String get accountBlockedEmpty;

  /// No description provided for @accountBlockedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} blocked'**
  String accountBlockedCount(int count);

  /// No description provided for @accountBlockedHint.
  ///
  /// In en, this message translates to:
  /// **'Open the list to unblock'**
  String get accountBlockedHint;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditTitle;

  /// No description provided for @profileEditAvatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get profileEditAvatar;

  /// No description provided for @profileEditBasicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get profileEditBasicInfo;

  /// No description provided for @profileEditUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profileEditUsername;

  /// No description provided for @profileEditEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEditEmail;

  /// No description provided for @accountPublicEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Public Email'**
  String get accountPublicEmailTitle;

  /// No description provided for @accountPublicEmailDesc.
  ///
  /// In en, this message translates to:
  /// **'Others cannot see your email when disabled (public by default)'**
  String get accountPublicEmailDesc;

  /// No description provided for @accountReadStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Read Status'**
  String get accountReadStatusTitle;

  /// No description provided for @accountReadStatusDesc.
  ///
  /// In en, this message translates to:
  /// **'Others can see when you have read their messages (shown by default)'**
  String get accountReadStatusDesc;

  /// No description provided for @accountOnlineStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Online Status'**
  String get accountOnlineStatusTitle;

  /// No description provided for @accountOnlineStatusDesc.
  ///
  /// In en, this message translates to:
  /// **'Friends can see when you are online (shown by default)'**
  String get accountOnlineStatusDesc;

  /// No description provided for @chatReadReceiptRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get chatReadReceiptRead;

  /// No description provided for @chatLoadGapMessages.
  ///
  /// In en, this message translates to:
  /// **'{count} messages in between are not loaded — tap to load'**
  String chatLoadGapMessages(int count);

  /// No description provided for @chatUnreadDivider.
  ///
  /// In en, this message translates to:
  /// **'New messages below'**
  String get chatUnreadDivider;

  /// No description provided for @chatJumpToUnread.
  ///
  /// In en, this message translates to:
  /// **'Jump to unread'**
  String get chatJumpToUnread;

  /// No description provided for @messageActionShowReaders.
  ///
  /// In en, this message translates to:
  /// **'Read by'**
  String get messageActionShowReaders;

  /// No description provided for @messageActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get messageActionEdit;

  /// No description provided for @chatMessageEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get chatMessageEdited;

  /// No description provided for @chatEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get chatEditTitle;

  /// No description provided for @chatEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get chatEditSave;

  /// No description provided for @chatEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to edit the message'**
  String get chatEditFailed;

  /// No description provided for @chatReadersTitle.
  ///
  /// In en, this message translates to:
  /// **'Read by {count}'**
  String chatReadersTitle(int count);

  /// No description provided for @chatReadersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody has read it yet'**
  String get chatReadersEmpty;

  /// No description provided for @chatReadersHidden.
  ///
  /// In en, this message translates to:
  /// **'This member keeps read status private'**
  String get chatReadersHidden;

  /// No description provided for @chatReadersNoList.
  ///
  /// In en, this message translates to:
  /// **'Read by {count}, but the server returned no list'**
  String chatReadersNoList(int count);

  /// No description provided for @chatSendStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get chatSendStatusPending;

  /// No description provided for @chatSendStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed to send'**
  String chatSendStatusFailed(int count);

  /// No description provided for @chatReadReceiptCount.
  ///
  /// In en, this message translates to:
  /// **'{count} read'**
  String chatReadReceiptCount(int count);

  /// No description provided for @profileEditBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get profileEditBio;

  /// No description provided for @profileEditBioPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself...'**
  String get profileEditBioPlaceholder;

  /// No description provided for @profileEditIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get profileEditIntroduction;

  /// No description provided for @profileEditIntroductionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write something about yourself...'**
  String get profileEditIntroductionPlaceholder;

  /// No description provided for @profileEditSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get profileEditSaveChanges;

  /// No description provided for @profileEditChangeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change Avatar'**
  String get profileEditChangeAvatar;

  /// No description provided for @profileEditRemoveAvatar.
  ///
  /// In en, this message translates to:
  /// **'Remove Avatar'**
  String get profileEditRemoveAvatar;

  /// No description provided for @profileEditUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileEditUpdated;

  /// No description provided for @profileEditSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save some changes'**
  String get profileEditSaveFailed;

  /// No description provided for @profileEditUsernameCannotChange.
  ///
  /// In en, this message translates to:
  /// **'Username cannot be changed'**
  String get profileEditUsernameCannotChange;

  /// No description provided for @chatTabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get chatTabMessages;

  /// No description provided for @chatTabContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get chatTabContacts;

  /// No description provided for @chatInvites.
  ///
  /// In en, this message translates to:
  /// **'Invites'**
  String get chatInvites;

  /// No description provided for @chatNoInvites.
  ///
  /// In en, this message translates to:
  /// **'No invites'**
  String get chatNoInvites;

  /// No description provided for @chatInviteAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get chatInviteAccept;

  /// No description provided for @chatInviteReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get chatInviteReject;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationTitle;

  /// No description provided for @notificationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationEmpty;

  /// No description provided for @notificationClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get notificationClearAll;

  /// No description provided for @notificationTabAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get notificationTabAnnouncements;

  /// No description provided for @notificationTabNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationTabNotifications;

  /// No description provided for @chatPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get chatPinned;

  /// No description provided for @chatDirectMessage.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get chatDirectMessage;

  /// No description provided for @chatGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get chatGroupMessage;

  /// No description provided for @chatOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get chatOnline;

  /// No description provided for @chatOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get chatOffline;

  /// No description provided for @chatAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get chatAway;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @chatDetailLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get chatDetailLoading;

  /// No description provided for @chatDetailUnknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown User'**
  String get chatDetailUnknownUser;

  /// No description provided for @chatDetailOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get chatDetailOther;

  /// No description provided for @chatDetailGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Group Chat'**
  String get chatDetailGroupChat;

  /// No description provided for @chatTypingSingle.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing...'**
  String chatTypingSingle(String name);

  /// No description provided for @chatTypingDouble.
  ///
  /// In en, this message translates to:
  /// **'{name1} and {name2} are typing...'**
  String chatTypingDouble(String name1, String name2);

  /// No description provided for @chatTypingMultiple.
  ///
  /// In en, this message translates to:
  /// **'{name} and {count} others are typing...'**
  String chatTypingMultiple(String name, int count);

  /// No description provided for @chatPlaceholderUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {progress}%'**
  String chatPlaceholderUploading(int progress);

  /// No description provided for @chatDetailNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet\nSend a message to start chatting'**
  String get chatDetailNoMessages;

  /// No description provided for @chatMessagesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load messages'**
  String get chatMessagesLoadFailed;

  /// No description provided for @forumPostCopySource.
  ///
  /// In en, this message translates to:
  /// **'From TouchFish Forum'**
  String get forumPostCopySource;

  /// No description provided for @forumPostShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to share'**
  String get forumPostShareFailed;

  /// No description provided for @chatBackToBottom.
  ///
  /// In en, this message translates to:
  /// **'Back to bottom'**
  String get chatBackToBottom;

  /// No description provided for @chatJumpMessageTooFar.
  ///
  /// In en, this message translates to:
  /// **'That message is too far back to locate'**
  String get chatJumpMessageTooFar;

  /// No description provided for @essenceJumpToMessage.
  ///
  /// In en, this message translates to:
  /// **'Jump to message'**
  String get essenceJumpToMessage;

  /// No description provided for @chatInputCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get chatInputCollapse;

  /// No description provided for @chatInputExpand.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get chatInputExpand;

  /// No description provided for @chatInputAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get chatInputAttachment;

  /// No description provided for @chatInputTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get chatInputTakePhoto;

  /// No description provided for @chatInputTakeVideo.
  ///
  /// In en, this message translates to:
  /// **'Record Video'**
  String get chatInputTakeVideo;

  /// No description provided for @chatInputUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload File'**
  String get chatInputUploadFile;

  /// No description provided for @chatInputRecordAudio.
  ///
  /// In en, this message translates to:
  /// **'Record Audio'**
  String get chatInputRecordAudio;

  /// No description provided for @chatInputPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get chatInputPlaceholder;

  /// No description provided for @chatInputFeatureArea.
  ///
  /// In en, this message translates to:
  /// **'Feature Area'**
  String get chatInputFeatureArea;

  /// No description provided for @chatListExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get chatListExpand;

  /// No description provided for @chatListCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get chatListCollapse;

  /// No description provided for @networkStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Network Status'**
  String get networkStatusTitle;

  /// No description provided for @networkStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to Internet'**
  String get networkStatusConnected;

  /// No description provided for @networkStatusConnectedDesc.
  ///
  /// In en, this message translates to:
  /// **'You are connected to the internet and can connect to TouchFish servers on the public network'**
  String get networkStatusConnectedDesc;

  /// No description provided for @networkStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected from Internet'**
  String get networkStatusDisconnected;

  /// No description provided for @networkStatusDisconnectedDesc.
  ///
  /// In en, this message translates to:
  /// **'You are disconnected from the internet and can only connect to local network servers'**
  String get networkStatusDisconnectedDesc;

  /// No description provided for @networkStatusCheckingConnection.
  ///
  /// In en, this message translates to:
  /// **'Checking network connection...'**
  String get networkStatusCheckingConnection;

  /// No description provided for @connectionBannerConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get connectionBannerConnecting;

  /// No description provided for @connectionBannerDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get connectionBannerDisconnected;

  /// No description provided for @connectionBannerConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectionBannerConnected;

  /// No description provided for @connectionBannerTapToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get connectionBannerTapToRetry;

  /// No description provided for @messageActions.
  ///
  /// In en, this message translates to:
  /// **'Message Actions'**
  String get messageActions;

  /// No description provided for @messageActionReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get messageActionReply;

  /// No description provided for @messageActionForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get messageActionForward;

  /// No description provided for @messageActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get messageActionDelete;

  /// No description provided for @messageActionRecall.
  ///
  /// In en, this message translates to:
  /// **'Recall'**
  String get messageActionRecall;

  /// No description provided for @messageActionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get messageActionCopy;

  /// No description provided for @messageCopiedAsFile.
  ///
  /// In en, this message translates to:
  /// **'File copied to clipboard'**
  String get messageCopiedAsFile;

  /// No description provided for @messageCopyFileFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch the file; copied its text instead'**
  String get messageCopyFileFallback;

  /// No description provided for @messageActionSaveAsFile.
  ///
  /// In en, this message translates to:
  /// **'Save as file'**
  String get messageActionSaveAsFile;

  /// No description provided for @messageActionMergeForward.
  ///
  /// In en, this message translates to:
  /// **'Merge forward'**
  String get messageActionMergeForward;

  /// No description provided for @messageActionSelectMultiple.
  ///
  /// In en, this message translates to:
  /// **'Select multiple'**
  String get messageActionSelectMultiple;

  /// No description provided for @messageActionViewOriginal.
  ///
  /// In en, this message translates to:
  /// **'View Original'**
  String get messageActionViewOriginal;

  /// No description provided for @messageRecalledOriginalTitle.
  ///
  /// In en, this message translates to:
  /// **'Original Recalled Message'**
  String get messageRecalledOriginalTitle;

  /// No description provided for @messageRecalledOriginalSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get messageRecalledOriginalSender;

  /// No description provided for @messageRecalledOriginalContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get messageRecalledOriginalContent;

  /// No description provided for @messageRecalledOriginalFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the original message'**
  String get messageRecalledOriginalFailed;

  /// No description provided for @messageRecalledOriginalNone.
  ///
  /// In en, this message translates to:
  /// **'No original content available'**
  String get messageRecalledOriginalNone;

  /// No description provided for @selectionExit.
  ///
  /// In en, this message translates to:
  /// **'Exit selection'**
  String get selectionExit;

  /// No description provided for @selectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String selectionCount(num count);

  /// No description provided for @selectionSelectMessages.
  ///
  /// In en, this message translates to:
  /// **'Select messages'**
  String get selectionSelectMessages;

  /// No description provided for @selectionRedirectToCurrentChat.
  ///
  /// In en, this message translates to:
  /// **'Forward to this chat'**
  String get selectionRedirectToCurrentChat;

  /// No description provided for @selectionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get selectionCopy;

  /// No description provided for @selectionMergeForward.
  ///
  /// In en, this message translates to:
  /// **'Merge forward'**
  String get selectionMergeForward;

  /// No description provided for @selectionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get selectionCancel;

  /// No description provided for @copySelectedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages to copy'**
  String get copySelectedEmpty;

  /// No description provided for @voiceHoldToRecord.
  ///
  /// In en, this message translates to:
  /// **'Hold to record voice'**
  String get voiceHoldToRecord;

  /// No description provided for @voiceHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Long press to record'**
  String get voiceHoldHint;

  /// No description provided for @voiceReleaseToCancel.
  ///
  /// In en, this message translates to:
  /// **'Release to cancel'**
  String get voiceReleaseToCancel;

  /// No description provided for @voiceRecordingHint.
  ///
  /// In en, this message translates to:
  /// **'Recording • swipe up to cancel'**
  String get voiceRecordingHint;

  /// No description provided for @voiceUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading voice message...'**
  String get voiceUploading;

  /// No description provided for @voiceSending.
  ///
  /// In en, this message translates to:
  /// **'Sending audio...'**
  String get voiceSending;

  /// No description provided for @voiceLeaveVoiceMode.
  ///
  /// In en, this message translates to:
  /// **'Leave voice mode'**
  String get voiceLeaveVoiceMode;

  /// No description provided for @voiceRecordVoice.
  ///
  /// In en, this message translates to:
  /// **'Record voice'**
  String get voiceRecordVoice;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get voiceStop;

  /// No description provided for @voicePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied'**
  String get voicePermissionDenied;

  /// No description provided for @voiceRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to record voice message'**
  String get voiceRecordFailed;

  /// No description provided for @mergedForwardTitle.
  ///
  /// In en, this message translates to:
  /// **'Merged forward · {title}'**
  String mergedForwardTitle(String title);

  /// No description provided for @mergedForwardGroup.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get mergedForwardGroup;

  /// No description provided for @mergedForwardPrivate.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get mergedForwardPrivate;

  /// No description provided for @mergedForwardMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and 1 more message} other{and {count} more messages}}'**
  String mergedForwardMore(num count);

  /// No description provided for @redirectCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Redirected history from {room}'**
  String redirectCardLabel(String room);

  /// No description provided for @redirectMessagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String redirectMessagesCount(num count);

  /// No description provided for @redirectFromRoom.
  ///
  /// In en, this message translates to:
  /// **'From {room}'**
  String redirectFromRoom(String room);

  /// No description provided for @redirectHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Redirected history · {room}'**
  String redirectHistoryTitle(String room);

  /// No description provided for @redirectNoContent.
  ///
  /// In en, this message translates to:
  /// **'No content'**
  String get redirectNoContent;

  /// No description provided for @redirectUnknownSender.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get redirectUnknownSender;

  /// No description provided for @mergeForwardConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge forward?'**
  String get mergeForwardConfirmTitle;

  /// No description provided for @mergeForwardConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Forward {count} messages to {target}?'**
  String mergeForwardConfirmBody(int count, String target);

  /// No description provided for @mergeForwardTextOnly.
  ///
  /// In en, this message translates to:
  /// **'Only text messages can be merged and forwarded'**
  String get mergeForwardTextOnly;

  /// No description provided for @mergeForwardTooMany.
  ///
  /// In en, this message translates to:
  /// **'Up to 100 messages can be forwarded at once'**
  String get mergeForwardTooMany;

  /// No description provided for @mergeForwardFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not merge forward messages'**
  String get mergeForwardFailed;

  /// No description provided for @mergeForwardSuccess.
  ///
  /// In en, this message translates to:
  /// **'Merged forward sent'**
  String get mergeForwardSuccess;

  /// No description provided for @messageActionPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get messageActionPin;

  /// No description provided for @messageActionUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get messageActionUnpin;

  /// No description provided for @pinnedMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedMessageLabel;

  /// No description provided for @pinnedMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pinned Messages'**
  String get pinnedMessagesTitle;

  /// No description provided for @noPinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'No pinned messages'**
  String get noPinnedMessages;

  /// No description provided for @viewAllPinned.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAllPinned;

  /// No description provided for @pinnedMessageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pinned message} other{{count} pinned messages}}'**
  String pinnedMessageCount(num count);

  /// No description provided for @essenceLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 essence} other{{count} essences}}'**
  String essenceLabel(num count);

  /// No description provided for @essenceName.
  ///
  /// In en, this message translates to:
  /// **'Essence'**
  String get essenceName;

  /// No description provided for @essenceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to essence'**
  String get essenceAdd;

  /// No description provided for @essenceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from essence'**
  String get essenceRemove;

  /// No description provided for @messageRecallConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Recall message?'**
  String get messageRecallConfirmTitle;

  /// No description provided for @messageRecallConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the message content for everyone. This action cannot be undone.'**
  String get messageRecallConfirmBody;

  /// No description provided for @messageRecallFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not recall the message'**
  String get messageRecallFailed;

  /// No description provided for @messageRecalled.
  ///
  /// In en, this message translates to:
  /// **'Message recalled'**
  String get messageRecalled;

  /// No description provided for @messageQuoteRecalled.
  ///
  /// In en, this message translates to:
  /// **'Recalled message'**
  String get messageQuoteRecalled;

  /// No description provided for @messageQuoteMissing.
  ///
  /// In en, this message translates to:
  /// **'Original message unavailable'**
  String get messageQuoteMissing;

  /// No description provided for @messageQuoteMergedForward.
  ///
  /// In en, this message translates to:
  /// **'Merged forward'**
  String get messageQuoteMergedForward;

  /// No description provided for @messageReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String messageReplyingTo(String name);

  /// No description provided for @messageReplyDismiss.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get messageReplyDismiss;

  /// No description provided for @messageSwipeMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get messageSwipeMore;

  /// No description provided for @messageSwipeReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get messageSwipeReply;

  /// No description provided for @messageSwipeForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get messageSwipeForward;

  /// No description provided for @chatListPinRoom.
  ///
  /// In en, this message translates to:
  /// **'Pin Chat'**
  String get chatListPinRoom;

  /// No description provided for @chatListUnpinRoom.
  ///
  /// In en, this message translates to:
  /// **'Unpin Chat'**
  String get chatListUnpinRoom;

  /// No description provided for @chatListClearLocalData.
  ///
  /// In en, this message translates to:
  /// **'Clear Local Chat Data'**
  String get chatListClearLocalData;

  /// No description provided for @chatListClearLocalDataHint.
  ///
  /// In en, this message translates to:
  /// **'This will delete all cached messages for this chat. Server messages won\'t be affected. Continue?'**
  String get chatListClearLocalDataHint;

  /// No description provided for @chatListClearLocalDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get chatListClearLocalDataConfirm;

  /// No description provided for @chatListClearLocalDataCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get chatListClearLocalDataCancel;

  /// No description provided for @chatListClearLocalDataSuccess.
  ///
  /// In en, this message translates to:
  /// **'Local chat data cleared'**
  String get chatListClearLocalDataSuccess;

  /// No description provided for @chatRoomSettings.
  ///
  /// In en, this message translates to:
  /// **'Chat Settings'**
  String get chatRoomSettings;

  /// No description provided for @chatRoomMembers.
  ///
  /// In en, this message translates to:
  /// **'Chat Members'**
  String get chatRoomMembers;

  /// No description provided for @chatRoomEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Chat'**
  String get chatRoomEdit;

  /// No description provided for @chatRoomEditName.
  ///
  /// In en, this message translates to:
  /// **'Edit Name'**
  String get chatRoomEditName;

  /// No description provided for @chatRoomPin.
  ///
  /// In en, this message translates to:
  /// **'Pin Chat'**
  String get chatRoomPin;

  /// No description provided for @chatRoomPinDescription.
  ///
  /// In en, this message translates to:
  /// **'Pin this chat to the top of the list'**
  String get chatRoomPinDescription;

  /// No description provided for @chatRoomPinned.
  ///
  /// In en, this message translates to:
  /// **'Chat pinned'**
  String get chatRoomPinned;

  /// No description provided for @chatRoomUnpinned.
  ///
  /// In en, this message translates to:
  /// **'Chat unpinned'**
  String get chatRoomUnpinned;

  /// No description provided for @chatRoomName.
  ///
  /// In en, this message translates to:
  /// **'Chat Name'**
  String get chatRoomName;

  /// No description provided for @chatRoomContactName.
  ///
  /// In en, this message translates to:
  /// **'Contact Remark Name'**
  String get chatRoomContactName;

  /// No description provided for @chatRoomNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Only editable if you have permission'**
  String get chatRoomNameHelp;

  /// No description provided for @chatRoomAlias.
  ///
  /// In en, this message translates to:
  /// **'Chat Alias'**
  String get chatRoomAlias;

  /// No description provided for @chatRoomAliasHelp.
  ///
  /// In en, this message translates to:
  /// **'Custom name visible only to you'**
  String get chatRoomAliasHelp;

  /// No description provided for @chatRoomDescription.
  ///
  /// In en, this message translates to:
  /// **'Chat Description'**
  String get chatRoomDescription;

  /// No description provided for @chatRoomDescriptionHelp.
  ///
  /// In en, this message translates to:
  /// **'Custom description visible only to you'**
  String get chatRoomDescriptionHelp;

  /// No description provided for @chatRoomNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description yet'**
  String get chatRoomNoDescription;

  /// No description provided for @chatRoomNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Chat name updated'**
  String get chatRoomNameUpdated;

  /// No description provided for @chatRoomUpdated.
  ///
  /// In en, this message translates to:
  /// **'Chat information updated'**
  String get chatRoomUpdated;

  /// No description provided for @chatNotifyLevel.
  ///
  /// In en, this message translates to:
  /// **'Notification Level'**
  String get chatNotifyLevel;

  /// No description provided for @chatNotifyLevelAll.
  ///
  /// In en, this message translates to:
  /// **'All Messages'**
  String get chatNotifyLevelAll;

  /// No description provided for @chatNotifyLevelAllDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications for all messages'**
  String get chatNotifyLevelAllDescription;

  /// No description provided for @chatNotifyLevelMention.
  ///
  /// In en, this message translates to:
  /// **'Mentions Only'**
  String get chatNotifyLevelMention;

  /// No description provided for @chatNotifyLevelMentionDescription.
  ///
  /// In en, this message translates to:
  /// **'Only receive notifications when mentioned'**
  String get chatNotifyLevelMentionDescription;

  /// No description provided for @chatNotifyLevelNone.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get chatNotifyLevelNone;

  /// No description provided for @chatNotifyLevelNoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Do not receive any notifications'**
  String get chatNotifyLevelNoneDescription;

  /// No description provided for @chatSearchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search Messages'**
  String get chatSearchMessages;

  /// No description provided for @chatSearchMessagesDescription.
  ///
  /// In en, this message translates to:
  /// **'Search for messages in this chat'**
  String get chatSearchMessagesDescription;

  /// No description provided for @chatSearchMessagesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search message content...'**
  String get chatSearchMessagesPlaceholder;

  /// No description provided for @chatSearchMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Enter keywords to search messages'**
  String get chatSearchMessagesHint;

  /// No description provided for @chatSearchMessagesNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching messages found'**
  String get chatSearchMessagesNoResults;

  /// No description provided for @chatLeaveRoom.
  ///
  /// In en, this message translates to:
  /// **'Leave Chat'**
  String get chatLeaveRoom;

  /// No description provided for @chatLeaveRoomDescription.
  ///
  /// In en, this message translates to:
  /// **'Leave this chat room'**
  String get chatLeaveRoomDescription;

  /// No description provided for @chatLeaveRoomConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave this chat?'**
  String get chatLeaveRoomConfirm;

  /// No description provided for @chatRoomLeft.
  ///
  /// In en, this message translates to:
  /// **'Left chat room'**
  String get chatRoomLeft;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @mediaPickImage.
  ///
  /// In en, this message translates to:
  /// **'Pick Image'**
  String get mediaPickImage;

  /// No description provided for @mediaPickVideo.
  ///
  /// In en, this message translates to:
  /// **'Pick Video'**
  String get mediaPickVideo;

  /// No description provided for @mediaPickAudio.
  ///
  /// In en, this message translates to:
  /// **'Pick Audio'**
  String get mediaPickAudio;

  /// No description provided for @mediaPickFile.
  ///
  /// In en, this message translates to:
  /// **'Pick File'**
  String get mediaPickFile;

  /// No description provided for @mediaImageMessage.
  ///
  /// In en, this message translates to:
  /// **'[Image]'**
  String get mediaImageMessage;

  /// No description provided for @mediaVideoMessage.
  ///
  /// In en, this message translates to:
  /// **'[Video]'**
  String get mediaVideoMessage;

  /// No description provided for @mediaAudioMessage.
  ///
  /// In en, this message translates to:
  /// **'[Audio]'**
  String get mediaAudioMessage;

  /// No description provided for @mediaFileMessage.
  ///
  /// In en, this message translates to:
  /// **'[File]'**
  String get mediaFileMessage;

  /// No description provided for @mediaUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get mediaUnknown;

  /// No description provided for @mediaPlayAudio.
  ///
  /// In en, this message translates to:
  /// **'Play Audio'**
  String get mediaPlayAudio;

  /// No description provided for @mediaPauseAudio.
  ///
  /// In en, this message translates to:
  /// **'Pause Audio'**
  String get mediaPauseAudio;

  /// No description provided for @filePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get filePreview;

  /// No description provided for @filePreviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable'**
  String get filePreviewFailed;

  /// No description provided for @mediaTapToLoad.
  ///
  /// In en, this message translates to:
  /// **'Tap to load'**
  String get mediaTapToLoad;

  /// No description provided for @fileDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get fileDownload;

  /// No description provided for @fileDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get fileDownloading;

  /// No description provided for @fileDownloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Download started'**
  String get fileDownloadStarted;

  /// No description provided for @fileDownloadSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String fileDownloadSaved(String path);

  /// No description provided for @fileDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get fileDownloadFailed;

  /// No description provided for @fileExpiredOrDeleted.
  ///
  /// In en, this message translates to:
  /// **'This attachment has expired or been removed'**
  String get fileExpiredOrDeleted;

  /// No description provided for @fileAdoptToMyFiles.
  ///
  /// In en, this message translates to:
  /// **'Save to my files'**
  String get fileAdoptToMyFiles;

  /// No description provided for @fileAdoptSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved to my files'**
  String get fileAdoptSuccess;

  /// No description provided for @fileAdoptFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save; the file may have been removed'**
  String get fileAdoptFailed;

  /// No description provided for @fileAdoptQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage to save this file'**
  String get fileAdoptQuotaExceeded;

  /// No description provided for @taskSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer tasks'**
  String get taskSheetTitle;

  /// No description provided for @taskNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get taskNoTasks;

  /// No description provided for @taskTotalCount.
  ///
  /// In en, this message translates to:
  /// **'({count} tasks in total)'**
  String taskTotalCount(int count);

  /// No description provided for @taskClearFinished.
  ///
  /// In en, this message translates to:
  /// **'Clear finished'**
  String get taskClearFinished;

  /// No description provided for @taskClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get taskClearAll;

  /// No description provided for @taskStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get taskStatusPreparing;

  /// No description provided for @taskStatusUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get taskStatusUploading;

  /// No description provided for @taskStatusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get taskStatusDownloading;

  /// No description provided for @taskStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskStatusCompleted;

  /// No description provided for @taskStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get taskStatusFailed;

  /// No description provided for @taskFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Transfer failed. Check your connection and try again.'**
  String get taskFailedHint;

  /// No description provided for @taskMoreCount.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String taskMoreCount(int count);

  /// No description provided for @taskOverlayCollapse.
  ///
  /// In en, this message translates to:
  /// **'Hide transfer bar'**
  String get taskOverlayCollapse;

  /// No description provided for @taskOverlayExpand.
  ///
  /// In en, this message translates to:
  /// **'Open transfer details'**
  String get taskOverlayExpand;

  /// No description provided for @chatUploadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Uploading {percent}'**
  String chatUploadingProgress(String percent);

  /// Progress message when checking if file can be instantly uploaded
  ///
  /// In en, this message translates to:
  /// **'Checking instant upload...'**
  String get chatInstantUploadProgress;

  /// No description provided for @forumAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get forumAttachments;

  /// No description provided for @forumAttachmentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get forumAttachmentRemove;

  /// No description provided for @forumAttachmentFailed.
  ///
  /// In en, this message translates to:
  /// **'Attachment upload failed'**
  String get forumAttachmentFailed;

  /// No description provided for @settingsAutomaticPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic file previews'**
  String get settingsAutomaticPreviewTitle;

  /// No description provided for @settingsAutomaticPreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Preview supported files automatically up to this size'**
  String get settingsAutomaticPreviewDesc;

  /// No description provided for @settingsAutomaticPreviewDisabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsAutomaticPreviewDisabled;

  /// No description provided for @settingsAutomaticPreviewSize.
  ///
  /// In en, this message translates to:
  /// **'{size} MiB'**
  String settingsAutomaticPreviewSize(int size);

  /// No description provided for @userProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get userProfileTitle;

  /// No description provided for @userProfileUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get userProfileUsername;

  /// No description provided for @userProfileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get userProfileEmail;

  /// No description provided for @userProfileUid.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get userProfileUid;

  /// No description provided for @userProfileJoinedAt.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get userProfileJoinedAt;

  /// No description provided for @userProfilePermission.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get userProfilePermission;

  /// No description provided for @userProfilePermissionAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get userProfilePermissionAdmin;

  /// No description provided for @userProfilePermissionModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get userProfilePermissionModerator;

  /// No description provided for @userProfilePermissionUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userProfilePermissionUser;

  /// No description provided for @userProfilePersonalSign.
  ///
  /// In en, this message translates to:
  /// **'Personal Sign'**
  String get userProfilePersonalSign;

  /// No description provided for @userProfileIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get userProfileIntroduction;

  /// No description provided for @userProfileNoPersonalSign.
  ///
  /// In en, this message translates to:
  /// **'No personal sign'**
  String get userProfileNoPersonalSign;

  /// No description provided for @userProfileNoIntroduction.
  ///
  /// In en, this message translates to:
  /// **'No introduction'**
  String get userProfileNoIntroduction;

  /// No description provided for @userProfileCopyUid.
  ///
  /// In en, this message translates to:
  /// **'Copy User ID'**
  String get userProfileCopyUid;

  /// No description provided for @userProfileUidCopied.
  ///
  /// In en, this message translates to:
  /// **'User ID copied'**
  String get userProfileUidCopied;

  /// No description provided for @userProfileSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send Message'**
  String get userProfileSendMessage;

  /// No description provided for @userProfileLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading profile...'**
  String get userProfileLoading;

  /// No description provided for @userProfileAddFriend.
  ///
  /// In en, this message translates to:
  /// **'Add Friend'**
  String get userProfileAddFriend;

  /// No description provided for @friendRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friend Requests'**
  String get friendRequestsTitle;

  /// No description provided for @friendRequestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pending friend requests'**
  String get friendRequestEmpty;

  /// No description provided for @friendRequestBlocked.
  ///
  /// In en, this message translates to:
  /// **'This user has blocked you, so you cannot send a friend request'**
  String get friendRequestBlocked;

  /// No description provided for @friendRequestBlockedByMe.
  ///
  /// In en, this message translates to:
  /// **'You blocked this user — unblock first'**
  String get friendRequestBlockedByMe;

  /// No description provided for @friendBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get friendBlock;

  /// No description provided for @friendUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get friendUnblock;

  /// No description provided for @friendUnblockDone.
  ///
  /// In en, this message translates to:
  /// **'Unblocked'**
  String get friendUnblockDone;

  /// No description provided for @friendBlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Blocking removes the friendship and prevents this user from sending you friend requests. Block?'**
  String get friendBlockConfirm;

  /// No description provided for @userProfileUnknownEmail.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get userProfileUnknownEmail;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersionInfo.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({buildNumber})'**
  String aboutVersionInfo(String version, String buildNumber);

  /// No description provided for @aboutAppInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Application Information'**
  String get aboutAppInfoSection;

  /// No description provided for @aboutPackageName.
  ///
  /// In en, this message translates to:
  /// **'Package Name'**
  String get aboutPackageName;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutBuildNumber.
  ///
  /// In en, this message translates to:
  /// **'Build Number'**
  String get aboutBuildNumber;

  /// No description provided for @aboutLinksSection.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get aboutLinksSection;

  /// No description provided for @aboutDocumentation.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get aboutDocumentation;

  /// No description provided for @aboutClientDocumentation.
  ///
  /// In en, this message translates to:
  /// **'Client Documentation'**
  String get aboutClientDocumentation;

  /// No description provided for @aboutServerRepository.
  ///
  /// In en, this message translates to:
  /// **'Backend Server'**
  String get aboutServerRepository;

  /// No description provided for @aboutFontLicense.
  ///
  /// In en, this message translates to:
  /// **'Font License'**
  String get aboutFontLicense;

  /// No description provided for @aboutFontLicenseDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Font License'**
  String get aboutFontLicenseDialogTitle;

  /// No description provided for @aboutFontLicenseDescription.
  ///
  /// In en, this message translates to:
  /// **'This application uses HarmonyOS Sans SC font, provided by Huawei Device Co., Ltd. under the HarmonyOS Sans Fonts License Agreement. The use of this font is subject to its license agreement.'**
  String get aboutFontLicenseDescription;

  /// No description provided for @aboutFontLicenseFullText.
  ///
  /// In en, this message translates to:
  /// **'Full License Text'**
  String get aboutFontLicenseFullText;

  /// No description provided for @aboutFontLicenseClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get aboutFontLicenseClose;

  /// No description provided for @aboutOpenSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get aboutOpenSourceLicenses;

  /// No description provided for @aboutDeveloperSection.
  ///
  /// In en, this message translates to:
  /// **'Developer Information'**
  String get aboutDeveloperSection;

  /// No description provided for @aboutContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Author'**
  String get aboutContactUs;

  /// No description provided for @aboutSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get aboutSourceCode;

  /// No description provided for @aboutLicense.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get aboutLicense;

  /// No description provided for @aboutLicenseContent.
  ///
  /// In en, this message translates to:
  /// **'This project is licensed under the AGPLv3 License'**
  String get aboutLicenseContent;

  /// No description provided for @aboutLicenseDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Software License'**
  String get aboutLicenseDialogTitle;

  /// No description provided for @aboutLicenseDescription.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Client is Copyleft free software: you can use, study, share and improve it at any time. You can redistribute or modify it under the GNU Affero General Public License 3.0(AGPLv3) published by the Free Software Foundation.'**
  String get aboutLicenseDescription;

  /// No description provided for @aboutLicenseFullText.
  ///
  /// In en, this message translates to:
  /// **'Full License Text'**
  String get aboutLicenseFullText;

  /// No description provided for @aboutLicenseClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get aboutLicenseClose;

  /// No description provided for @aboutCopyright.
  ///
  /// In en, this message translates to:
  /// **'© {year} ILoveScratch2. All rights reserved.'**
  String aboutCopyright(String year);

  /// No description provided for @aboutMadeWith.
  ///
  /// In en, this message translates to:
  /// **'By ILoveScratch2 & TouchFish Dev Team'**
  String get aboutMadeWith;

  /// No description provided for @aboutCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get aboutCopiedToClipboard;

  /// No description provided for @copyFailedText.
  ///
  /// In en, this message translates to:
  /// **'Copy failed. Clipboard needs HTTPS or localhost.'**
  String get copyFailedText;

  /// No description provided for @aboutCopyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get aboutCopyToClipboard;

  /// No description provided for @aboutEasterEggFound.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You found an easter egg!'**
  String get aboutEasterEggFound;

  /// No description provided for @aboutEasterEggMessage0.
  ///
  /// In en, this message translates to:
  /// **'This is a Easter Egg!'**
  String get aboutEasterEggMessage0;

  /// No description provided for @aboutEasterEggMessage1.
  ///
  /// In en, this message translates to:
  /// **'TouchFish v5, redisigned and reproducted for you!'**
  String get aboutEasterEggMessage1;

  /// No description provided for @aboutEasterEggMessage2.
  ///
  /// In en, this message translates to:
  /// **'TouchFish is developed by XSFX!'**
  String get aboutEasterEggMessage2;

  /// No description provided for @aboutEasterEggMessage3.
  ///
  /// In en, this message translates to:
  /// **'TouchFish is not for touching fish!'**
  String get aboutEasterEggMessage3;

  /// No description provided for @aboutEasterEggMessage4.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Client is free/libre and open source!'**
  String get aboutEasterEggMessage4;

  /// No description provided for @aboutEasterEggMessage5.
  ///
  /// In en, this message translates to:
  /// **''**
  String get aboutEasterEggMessage5;

  /// No description provided for @aboutEasterEggMessage6.
  ///
  /// In en, this message translates to:
  /// **''**
  String get aboutEasterEggMessage6;

  /// No description provided for @aboutEasterEggMessage7.
  ///
  /// In en, this message translates to:
  /// **'TouchFish, LAUNCH!'**
  String get aboutEasterEggMessage7;

  /// No description provided for @aboutEasterEggMessage8.
  ///
  /// In en, this message translates to:
  /// **'Happy TouchFishing!'**
  String get aboutEasterEggMessage8;

  /// No description provided for @aboutEasterEggMessage9.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Client supports Windows, macOS, Linux and Android!'**
  String get aboutEasterEggMessage9;

  /// No description provided for @aboutEasterEggMessage10.
  ///
  /// In en, this message translates to:
  /// **'TouchFish is developed by: XSFX, 035966_L3, Piaoztsdy, JohnChiao75 and many other contributors!'**
  String get aboutEasterEggMessage10;

  /// No description provided for @aboutEasterEggMessage11.
  ///
  /// In en, this message translates to:
  /// **'Taiwan and its affiliated islands have been an inseparable sacred territory of China since ancient times. Adhering to the one-China principle is fundamental. Any external forces and reactionary elements will ultimately be condemned by history. The reunification of Taiwan is an irreversible and unstoppable historical process. Any attempt to split the country is a serious challenge to the fundamental interests of the Chinese nation and the common will of all Chinese people. We firmly safeguard national sovereignty and territorial integrity, adhere to the one-China principle, and oppose any form of \'Taiwan independence\' separatist plot.'**
  String get aboutEasterEggMessage11;

  /// No description provided for @aboutEasterEggMessage12.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Client is open source under AGPLv3 license, TouchFish server is open source under MIT license, welcome to Contribute!'**
  String get aboutEasterEggMessage12;

  /// No description provided for @aboutEasterEggMessage13.
  ///
  /// In en, this message translates to:
  /// **'TouchFish v5 has added new features such as forums, announcements, and multiple chat sessions!'**
  String get aboutEasterEggMessage13;

  /// No description provided for @aboutEasterEggMessage14.
  ///
  /// In en, this message translates to:
  /// **'The dragon steps on the clouds to send messages, and the steed gallops to bring TouchFish'**
  String get aboutEasterEggMessage14;

  /// No description provided for @aboutEasterEggMessage15.
  ///
  /// In en, this message translates to:
  /// **'TouchFish\'s official server address is touchfish.xin, welcome to visit!'**
  String get aboutEasterEggMessage15;

  /// No description provided for @aboutEasterEggMessage16.
  ///
  /// In en, this message translates to:
  /// **'TouchFish delivers messages to every corner!'**
  String get aboutEasterEggMessage16;

  /// No description provided for @aboutEasterEggMessage17.
  ///
  /// In en, this message translates to:
  /// **'It\'s time to touch fish!'**
  String get aboutEasterEggMessage17;

  /// No description provided for @aboutEasterEggMessage18.
  ///
  /// In en, this message translates to:
  /// **'TouchFish, touch the fish!'**
  String get aboutEasterEggMessage18;

  /// No description provided for @aboutEasterEggMessage19.
  ///
  /// In en, this message translates to:
  /// **'YOU ARE SO MAD AT TAPPING??'**
  String get aboutEasterEggMessage19;

  /// No description provided for @aboutEasterEggLevel.
  ///
  /// In en, this message translates to:
  /// **'Easter Egg Level'**
  String get aboutEasterEggLevel;

  /// No description provided for @aboutEasterEggProgress.
  ///
  /// In en, this message translates to:
  /// **'To Lv.{nextLevel}: {remaining} taps'**
  String aboutEasterEggProgress(int nextLevel, int remaining);

  /// No description provided for @aboutEasterEggCompleted.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You\'ve reached the highest level!'**
  String get aboutEasterEggCompleted;

  /// No description provided for @aboutEasterEggLevelName0.
  ///
  /// In en, this message translates to:
  /// **'You will never find this level in app!'**
  String get aboutEasterEggLevelName0;

  /// No description provided for @aboutEasterEggLevelName1.
  ///
  /// In en, this message translates to:
  /// **'TouchFish v1'**
  String get aboutEasterEggLevelName1;

  /// No description provided for @aboutEasterEggLevelName2.
  ///
  /// In en, this message translates to:
  /// **'TouchFish v3'**
  String get aboutEasterEggLevelName2;

  /// No description provided for @aboutEasterEggLevelName3.
  ///
  /// In en, this message translates to:
  /// **'TouchFish v4'**
  String get aboutEasterEggLevelName3;

  /// No description provided for @aboutEasterEggLevelName4.
  ///
  /// In en, this message translates to:
  /// **'TouchFish LTS'**
  String get aboutEasterEggLevelName4;

  /// No description provided for @aboutEasterEggLevelName5.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Plus'**
  String get aboutEasterEggLevelName5;

  /// No description provided for @aboutEasterEggLevelName6.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Pro'**
  String get aboutEasterEggLevelName6;

  /// No description provided for @aboutEasterEggLevelName7.
  ///
  /// In en, this message translates to:
  /// **'TouchFish More'**
  String get aboutEasterEggLevelName7;

  /// No description provided for @aboutEasterEggLevelName8.
  ///
  /// In en, this message translates to:
  /// **'TouchFish UI Remake'**
  String get aboutEasterEggLevelName8;

  /// No description provided for @aboutEasterEggLevelName9.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Astra'**
  String get aboutEasterEggLevelName9;

  /// No description provided for @aboutEasterEggLevelName10.
  ///
  /// In en, this message translates to:
  /// **'TouchFish v5'**
  String get aboutEasterEggLevelName10;

  /// No description provided for @aboutEasterEggLevelName11.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Client'**
  String get aboutEasterEggLevelName11;

  /// No description provided for @aboutEasterEggLevelName12.
  ///
  /// In en, this message translates to:
  /// **'TouchFish UI Remake 2'**
  String get aboutEasterEggLevelName12;

  /// No description provided for @aboutEasterEggLevelName13.
  ///
  /// In en, this message translates to:
  /// **'TouchFish CLI'**
  String get aboutEasterEggLevelName13;

  /// No description provided for @aboutEasterEggLevelName14.
  ///
  /// In en, this message translates to:
  /// **'Xi Shu Fan Xing'**
  String get aboutEasterEggLevelName14;

  /// No description provided for @aboutEasterEggLevelName15.
  ///
  /// In en, this message translates to:
  /// **'TouchFisher!'**
  String get aboutEasterEggLevelName15;

  /// No description provided for @aboutEasterEggReset.
  ///
  /// In en, this message translates to:
  /// **'Reset Progress'**
  String get aboutEasterEggReset;

  /// No description provided for @aboutEasterEggResetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Reset'**
  String get aboutEasterEggResetConfirmTitle;

  /// No description provided for @aboutEasterEggResetConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset all easter egg progress? This will reset your level and tap count.'**
  String get aboutEasterEggResetConfirmMessage;

  /// No description provided for @aboutEasterEggResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Progress reset'**
  String get aboutEasterEggResetSuccess;

  /// No description provided for @aboutEasterEggResetCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aboutEasterEggResetCancel;

  /// No description provided for @aboutEasterEggResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Reset'**
  String get aboutEasterEggResetConfirm;

  /// No description provided for @licensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get licensesTitle;

  /// No description provided for @licensesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search packages...'**
  String get licensesSearchHint;

  /// No description provided for @licensesPackageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} packages'**
  String licensesPackageCount(int count);

  /// No description provided for @licensesNoResults.
  ///
  /// In en, this message translates to:
  /// **'No packages found'**
  String get licensesNoResults;

  /// No description provided for @licensesVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get licensesVersion;

  /// No description provided for @licensesDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get licensesDescription;

  /// No description provided for @licensesLicenseType.
  ///
  /// In en, this message translates to:
  /// **'License Type'**
  String get licensesLicenseType;

  /// No description provided for @licensesLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get licensesLinks;

  /// No description provided for @licensesHomepage.
  ///
  /// In en, this message translates to:
  /// **'Homepage'**
  String get licensesHomepage;

  /// No description provided for @licensesRepository.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get licensesRepository;

  /// No description provided for @licensesLicenseText.
  ///
  /// In en, this message translates to:
  /// **'License Text'**
  String get licensesLicenseText;

  /// No description provided for @licensesLicenseCopied.
  ///
  /// In en, this message translates to:
  /// **'License text copied to clipboard'**
  String get licensesLicenseCopied;

  /// No description provided for @markdownCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get markdownCopyCode;

  /// No description provided for @markdownCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied to clipboard'**
  String get markdownCodeCopied;

  /// No description provided for @markdownSpoilerHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get markdownSpoilerHidden;

  /// No description provided for @settingsCorruptedResetNotice.
  ///
  /// In en, this message translates to:
  /// **'Local settings seem corrupted and have been reset.'**
  String get settingsCorruptedResetNotice;

  /// No description provided for @debugLogs.
  ///
  /// In en, this message translates to:
  /// **'Debug Logs'**
  String get debugLogs;

  /// No description provided for @debugLogsDescription.
  ///
  /// In en, this message translates to:
  /// **'View application logs'**
  String get debugLogsDescription;

  /// No description provided for @debugNotificationTester.
  ///
  /// In en, this message translates to:
  /// **'Notification Test'**
  String get debugNotificationTester;

  /// No description provided for @debugNotificationTesterDescription.
  ///
  /// In en, this message translates to:
  /// **'Trigger each in-app and system notification type'**
  String get debugNotificationTesterDescription;

  /// No description provided for @debugNotificationTypePrivateMessage.
  ///
  /// In en, this message translates to:
  /// **'Private Message'**
  String get debugNotificationTypePrivateMessage;

  /// No description provided for @debugNotificationTypeGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'Group Message'**
  String get debugNotificationTypeGroupMessage;

  /// No description provided for @debugNotificationTypeAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get debugNotificationTypeAnnouncement;

  /// No description provided for @debugNotificationTypeForum.
  ///
  /// In en, this message translates to:
  /// **'Forum Notification'**
  String get debugNotificationTypeForum;

  /// No description provided for @debugNotificationTypeInvite.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get debugNotificationTypeInvite;

  /// No description provided for @debugNotificationTypeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General Notification'**
  String get debugNotificationTypeGeneral;

  /// No description provided for @debugNotificationTestBody.
  ///
  /// In en, this message translates to:
  /// **'This test notification verifies rendering, queueing, and navigation.'**
  String get debugNotificationTestBody;

  /// No description provided for @debugNotificationTestInApp.
  ///
  /// In en, this message translates to:
  /// **'Trigger in-app notification'**
  String get debugNotificationTestInApp;

  /// No description provided for @debugNotificationTestSystem.
  ///
  /// In en, this message translates to:
  /// **'Trigger system notification'**
  String get debugNotificationTestSystem;

  /// No description provided for @debugNotificationSystemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'System notifications are not initialized or supported on this platform.'**
  String get debugNotificationSystemUnavailable;

  /// No description provided for @debugClearMessageDatabase.
  ///
  /// In en, this message translates to:
  /// **'Clear Message Database'**
  String get debugClearMessageDatabase;

  /// No description provided for @debugClearMessageDatabaseDescription.
  ///
  /// In en, this message translates to:
  /// **'Delete all locally cached messages from this client.'**
  String get debugClearMessageDatabaseDescription;

  /// No description provided for @debugClearMessageDatabaseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Message Database?'**
  String get debugClearMessageDatabaseConfirmTitle;

  /// No description provided for @debugClearMessageDatabaseConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'All locally cached messages will be deleted. Server messages are not affected.'**
  String get debugClearMessageDatabaseConfirmMessage;

  /// No description provided for @debugClearMessageDatabaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Message database cleared.'**
  String get debugClearMessageDatabaseSuccess;

  /// No description provided for @debugCustomInfoDialog.
  ///
  /// In en, this message translates to:
  /// **'Custom Info Dialog'**
  String get debugCustomInfoDialog;

  /// No description provided for @debugCustomInfoDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Preview the reusable info dialog with caller-defined actions'**
  String get debugCustomInfoDialogDescription;

  /// No description provided for @debugCustomErrorDialog.
  ///
  /// In en, this message translates to:
  /// **'Custom Error Dialog'**
  String get debugCustomErrorDialog;

  /// No description provided for @debugCustomErrorDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Preview the reusable error dialog with caller-defined actions'**
  String get debugCustomErrorDialogDescription;

  /// No description provided for @debugInfoDialogDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Server Profile Updated'**
  String get debugInfoDialogDemoTitle;

  /// No description provided for @debugInfoDialogDemoMessage.
  ///
  /// In en, this message translates to:
  /// **'A refreshed server profile is available. Choose what to do next.'**
  String get debugInfoDialogDemoMessage;

  /// No description provided for @debugErrorDialogDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Message Sync Failed'**
  String get debugErrorDialogDemoTitle;

  /// No description provided for @debugErrorDialogDemoMessage.
  ///
  /// In en, this message translates to:
  /// **'The current sync task did not finish successfully. You can retry now or open settings to inspect the connection.'**
  String get debugErrorDialogDemoMessage;

  /// No description provided for @debugDialogSelectedAction.
  ///
  /// In en, this message translates to:
  /// **'Selected action: {action}'**
  String debugDialogSelectedAction(String action);

  /// No description provided for @debugMarkdownTester.
  ///
  /// In en, this message translates to:
  /// **'Markdown Test'**
  String get debugMarkdownTester;

  /// No description provided for @debugMarkdownTesterDescription.
  ///
  /// In en, this message translates to:
  /// **'Type Markdown and preview the rendered result'**
  String get debugMarkdownTesterDescription;

  /// No description provided for @debugMarkdownTesterEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Markdown Input'**
  String get debugMarkdownTesterEditorTitle;

  /// No description provided for @debugMarkdownTesterHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Markdown here'**
  String get debugMarkdownTesterHint;

  /// No description provided for @debugMarkdownTesterPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Rendered Preview'**
  String get debugMarkdownTesterPreviewTitle;

  /// No description provided for @debugMarkdownTesterPreviewDescription.
  ///
  /// In en, this message translates to:
  /// **'The preview updates as you edit the Markdown source.'**
  String get debugMarkdownTesterPreviewDescription;

  /// No description provided for @debugMarkdownTesterEmptyPreview.
  ///
  /// In en, this message translates to:
  /// **'Rendered content will appear here.'**
  String get debugMarkdownTesterEmptyPreview;

  /// No description provided for @debugApiTester.
  ///
  /// In en, this message translates to:
  /// **'API Test'**
  String get debugApiTester;

  /// No description provided for @debugApiTesterDescription.
  ///
  /// In en, this message translates to:
  /// **'Send API requests to the server and inspect the responses'**
  String get debugApiTesterDescription;

  /// No description provided for @debugApiTesterEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get debugApiTesterEndpoint;

  /// No description provided for @debugApiTesterEndpointHint.
  ///
  /// In en, this message translates to:
  /// **'Example: /auth/login'**
  String get debugApiTesterEndpointHint;

  /// No description provided for @debugApiTesterMethod.
  ///
  /// In en, this message translates to:
  /// **'Request Method'**
  String get debugApiTesterMethod;

  /// No description provided for @debugApiTesterMethodGet.
  ///
  /// In en, this message translates to:
  /// **'GET'**
  String get debugApiTesterMethodGet;

  /// No description provided for @debugApiTesterMethodPost.
  ///
  /// In en, this message translates to:
  /// **'POST'**
  String get debugApiTesterMethodPost;

  /// No description provided for @debugApiTesterUseToken.
  ///
  /// In en, this message translates to:
  /// **'Attach JWT token'**
  String get debugApiTesterUseToken;

  /// No description provided for @debugApiTesterUseTokenDescription.
  ///
  /// In en, this message translates to:
  /// **'Attaches the current JWT in JWT sessions; turn off to test auth-free requests like login.'**
  String get debugApiTesterUseTokenDescription;

  /// No description provided for @debugApiTesterUseTokenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Only available in JWT sessions.'**
  String get debugApiTesterUseTokenUnavailable;

  /// No description provided for @debugApiTesterEncryptRequest.
  ///
  /// In en, this message translates to:
  /// **'Encrypt request body'**
  String get debugApiTesterEncryptRequest;

  /// No description provided for @debugApiTesterEncryptRequestDescription.
  ///
  /// In en, this message translates to:
  /// **'When enabled, POST requests use the TouchFish encrypted payload format.'**
  String get debugApiTesterEncryptRequestDescription;

  /// No description provided for @debugApiTesterEncryptRequestUnavailableForGet.
  ///
  /// In en, this message translates to:
  /// **'GET requests are sent without encryption.'**
  String get debugApiTesterEncryptRequestUnavailableForGet;

  /// No description provided for @debugApiTesterQueryParameters.
  ///
  /// In en, this message translates to:
  /// **'Query Parameters'**
  String get debugApiTesterQueryParameters;

  /// No description provided for @debugApiTesterQueryParametersHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a JSON object used as GET query parameters'**
  String get debugApiTesterQueryParametersHint;

  /// No description provided for @debugApiTesterRequestBody.
  ///
  /// In en, this message translates to:
  /// **'Request Body'**
  String get debugApiTesterRequestBody;

  /// No description provided for @debugApiTesterRequestBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a JSON object used as the POST request body'**
  String get debugApiTesterRequestBodyHint;

  /// No description provided for @debugApiTesterSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get debugApiTesterSendRequest;

  /// No description provided for @debugApiTesterResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get debugApiTesterResultTitle;

  /// No description provided for @debugApiTesterResultDescription.
  ///
  /// In en, this message translates to:
  /// **'Inspect the submitted parameters and the server response.'**
  String get debugApiTesterResultDescription;

  /// No description provided for @debugApiTesterAwaitingResult.
  ///
  /// In en, this message translates to:
  /// **'Send a request to view the submitted parameters and response.'**
  String get debugApiTesterAwaitingResult;

  /// No description provided for @debugApiTesterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get debugApiTesterStatus;

  /// No description provided for @debugApiTesterStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get debugApiTesterStatusUnavailable;

  /// No description provided for @debugApiTesterRequestUrl.
  ///
  /// In en, this message translates to:
  /// **'Request URL'**
  String get debugApiTesterRequestUrl;

  /// No description provided for @debugApiTesterRequestPayload.
  ///
  /// In en, this message translates to:
  /// **'Request Payload'**
  String get debugApiTesterRequestPayload;

  /// No description provided for @debugApiTesterEncodedBody.
  ///
  /// In en, this message translates to:
  /// **'Encoded Request Body'**
  String get debugApiTesterEncodedBody;

  /// No description provided for @debugApiTesterDecryptedResponse.
  ///
  /// In en, this message translates to:
  /// **'Decrypted Response'**
  String get debugApiTesterDecryptedResponse;

  /// No description provided for @debugApiTesterRawResponse.
  ///
  /// In en, this message translates to:
  /// **'Raw Response'**
  String get debugApiTesterRawResponse;

  /// No description provided for @debugApiTesterError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get debugApiTesterError;

  /// No description provided for @debugApiTesterInvalidEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Please enter an endpoint.'**
  String get debugApiTesterInvalidEndpoint;

  /// No description provided for @debugApiTesterInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'Request body must be a JSON object.'**
  String get debugApiTesterInvalidBody;

  /// No description provided for @forumTitle.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get forumTitle;

  /// No description provided for @forumNotFound.
  ///
  /// In en, this message translates to:
  /// **'Forum not found'**
  String get forumNotFound;

  /// No description provided for @forumDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get forumDescription;

  /// No description provided for @forumJoin.
  ///
  /// In en, this message translates to:
  /// **'Join Forum'**
  String get forumJoin;

  /// No description provided for @forumJoinSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully joined the forum'**
  String get forumJoinSuccess;

  /// No description provided for @forumLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave Forum'**
  String get forumLeave;

  /// No description provided for @forumLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave this forum? You will lose access to forum content.'**
  String get forumLeaveHint;

  /// No description provided for @forumEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Forum'**
  String get forumEdit;

  /// No description provided for @forumDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Forum'**
  String get forumDelete;

  /// No description provided for @forumDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to delete this forum? This will also delete all the posts under this forum.'**
  String get forumDeleteHint;

  /// No description provided for @forumPinnedPosts.
  ///
  /// In en, this message translates to:
  /// **'Pinned Posts'**
  String get forumPinnedPosts;

  /// No description provided for @forumNoPosts.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get forumNoPosts;

  /// No description provided for @forumPostDetail.
  ///
  /// In en, this message translates to:
  /// **'Post Detail'**
  String get forumPostDetail;

  /// No description provided for @forumPostNotFound.
  ///
  /// In en, this message translates to:
  /// **'Post not found'**
  String get forumPostNotFound;

  /// No description provided for @forumReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get forumReply;

  /// No description provided for @forumReplies.
  ///
  /// In en, this message translates to:
  /// **'{count} replies'**
  String forumReplies(int count);

  /// No description provided for @forumComments.
  ///
  /// In en, this message translates to:
  /// **'{count} comments'**
  String forumComments(int count);

  /// No description provided for @forumNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get forumNoComments;

  /// No description provided for @forumTimeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get forumTimeJustNow;

  /// No description provided for @forumTimeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String forumTimeMinutesAgo(int count);

  /// No description provided for @forumTimeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hr ago'**
  String forumTimeHoursAgo(int count);

  /// No description provided for @forumTimeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String forumTimeDaysAgo(int count);

  /// No description provided for @forumPostTruncated.
  ///
  /// In en, this message translates to:
  /// **'Content truncated'**
  String get forumPostTruncated;

  /// No description provided for @forumMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get forumMore;

  /// No description provided for @forumCopyContent.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get forumCopyContent;

  /// No description provided for @forumCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get forumCopied;

  /// No description provided for @forumCommentPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get forumCommentPlaceholder;

  /// No description provided for @forumCommentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Comment posted successfully'**
  String get forumCommentSuccess;

  /// No description provided for @forumShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get forumShare;

  /// No description provided for @forumPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get forumPublish;

  /// No description provided for @forumComposeDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this post?'**
  String get forumComposeDiscardTitle;

  /// No description provided for @forumComposeDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your text is kept as a draft, but nothing will be published.'**
  String get forumComposeDiscardBody;

  /// No description provided for @forumComposeKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get forumComposeKeepEditing;

  /// No description provided for @forumComposeDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get forumComposeDiscard;

  /// No description provided for @forumDraftRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'An unpublished draft was found'**
  String get forumDraftRestoreTitle;

  /// No description provided for @forumDraftRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'{preview}'**
  String forumDraftRestoreBody(String preview);

  /// No description provided for @forumDraftRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get forumDraftRestoreAction;

  /// No description provided for @forumDraftDiscardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get forumDraftDiscardAction;

  /// Suffix appended to the draft preview when the draft carries attachments
  ///
  /// In en, this message translates to:
  /// **' (+{count} attachments)'**
  String forumDraftAttachmentSuffix(int count);

  /// No description provided for @forumComposePost.
  ///
  /// In en, this message translates to:
  /// **'New Post'**
  String get forumComposePost;

  /// No description provided for @forumComposeReply.
  ///
  /// In en, this message translates to:
  /// **'Reply to Post'**
  String get forumComposeReply;

  /// No description provided for @forumPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get forumPostTitle;

  /// No description provided for @forumPostTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get forumPostTitleRequired;

  /// No description provided for @forumPostContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get forumPostContent;

  /// No description provided for @forumPostContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter content'**
  String get forumPostContentRequired;

  /// No description provided for @forumPostContentMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Supports Markdown formatting'**
  String get forumPostContentMarkdown;

  /// No description provided for @forumPostSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post published successfully'**
  String get forumPostSuccess;

  /// No description provided for @forumReplySuccess.
  ///
  /// In en, this message translates to:
  /// **'Reply posted successfully'**
  String get forumReplySuccess;

  /// No description provided for @forumMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String forumMembersCount(int count);

  /// No description provided for @forumInviteMember.
  ///
  /// In en, this message translates to:
  /// **'Invite Member'**
  String get forumInviteMember;

  /// No description provided for @forumRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove Member'**
  String get forumRemoveMember;

  /// No description provided for @forumRemoveMemberHint.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to remove this member?'**
  String get forumRemoveMemberHint;

  /// No description provided for @forumMemberRoleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit role of {name}'**
  String forumMemberRoleEdit(String name);

  /// No description provided for @forumMemberRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get forumMemberRole;

  /// No description provided for @forumMemberRoleHint.
  ///
  /// In en, this message translates to:
  /// **'0=Member, 50=Admin'**
  String get forumMemberRoleHint;

  /// No description provided for @forumRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get forumRoleOwner;

  /// No description provided for @forumRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get forumRoleAdmin;

  /// No description provided for @forumRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get forumRoleMember;

  /// No description provided for @forumTabJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get forumTabJoined;

  /// No description provided for @forumTabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get forumTabExplore;

  /// No description provided for @forumNoJoined.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t joined any forums yet'**
  String get forumNoJoined;

  /// No description provided for @forumLoginRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your forums'**
  String get forumLoginRequiredTitle;

  /// No description provided for @forumLoginRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Joining forums needs an account, so the joined list is empty for guests.'**
  String get forumLoginRequiredDescription;

  /// No description provided for @forumPostDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get forumPostDescription;

  /// No description provided for @forumComposeAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Attach image'**
  String get forumComposeAttachImage;

  /// No description provided for @forumComposeAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get forumComposeAttachFile;

  /// No description provided for @forumCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get forumCopyLink;

  /// No description provided for @forumCopyPost.
  ///
  /// In en, this message translates to:
  /// **'Copy Post'**
  String get forumCopyPost;

  /// No description provided for @forumPostCopied.
  ///
  /// In en, this message translates to:
  /// **'Post content copied'**
  String get forumPostCopied;

  /// No description provided for @forumCommentSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get forumCommentSend;

  /// No description provided for @forumExpandEditor.
  ///
  /// In en, this message translates to:
  /// **'Expand editor'**
  String get forumExpandEditor;

  /// No description provided for @forumMdBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get forumMdBold;

  /// No description provided for @forumMdItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get forumMdItalic;

  /// No description provided for @forumMdStrikethrough.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get forumMdStrikethrough;

  /// No description provided for @forumMdHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get forumMdHeading;

  /// No description provided for @forumMdList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get forumMdList;

  /// No description provided for @forumMdQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get forumMdQuote;

  /// No description provided for @forumMdCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get forumMdCode;

  /// No description provided for @forumMdLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get forumMdLink;

  /// No description provided for @forumCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Forum'**
  String get forumCreateTitle;

  /// No description provided for @forumCreateTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Forum name'**
  String get forumCreateTitleHint;

  /// No description provided for @forumCreateDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get forumCreateDescriptionHint;

  /// No description provided for @forumCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Forum submitted for review'**
  String get forumCreateSuccess;

  /// No description provided for @forumCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create forum'**
  String get forumCreateFailed;

  /// No description provided for @forumPinPost.
  ///
  /// In en, this message translates to:
  /// **'Pin Post'**
  String get forumPinPost;

  /// No description provided for @forumUnpinPost.
  ///
  /// In en, this message translates to:
  /// **'Unpin Post'**
  String get forumUnpinPost;

  /// No description provided for @forumDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Forum deleted successfully'**
  String get forumDeleteSuccess;

  /// No description provided for @forumDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete forum'**
  String get forumDeleteFailed;

  /// No description provided for @forumPostDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Post'**
  String get forumPostDelete;

  /// No description provided for @forumPostDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Delete this post? Its comments will also be deleted.'**
  String get forumPostDeleteHint;

  /// No description provided for @forumPostDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post deleted'**
  String get forumPostDeleteSuccess;

  /// No description provided for @forumPostDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete post'**
  String get forumPostDeleteFailed;

  /// No description provided for @forumCommentDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Comment'**
  String get forumCommentDelete;

  /// No description provided for @forumCommentDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get forumCommentDeleteHint;

  /// No description provided for @forumCommentDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Comment deleted'**
  String get forumCommentDeleteSuccess;

  /// No description provided for @forumCommentDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete comment'**
  String get forumCommentDeleteFailed;

  /// No description provided for @announcementTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcementTitle;

  /// No description provided for @announcementNoAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet'**
  String get announcementNoAnnouncements;

  /// No description provided for @announcementCreate.
  ///
  /// In en, this message translates to:
  /// **'New Announcement'**
  String get announcementCreate;

  /// No description provided for @announcementCreateHint.
  ///
  /// In en, this message translates to:
  /// **'Write announcement content...'**
  String get announcementCreateHint;

  /// No description provided for @announcementCreateEmpty.
  ///
  /// In en, this message translates to:
  /// **'Content cannot be empty'**
  String get announcementCreateEmpty;

  /// No description provided for @announcementCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Announcement created'**
  String get announcementCreateSuccess;

  /// No description provided for @announcementCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create announcement'**
  String get announcementCreateFailed;

  /// No description provided for @announcementEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Announcement'**
  String get announcementEdit;

  /// No description provided for @announcementEditHint.
  ///
  /// In en, this message translates to:
  /// **'Edit announcement content...'**
  String get announcementEditHint;

  /// No description provided for @announcementEditSuccess.
  ///
  /// In en, this message translates to:
  /// **'Announcement updated'**
  String get announcementEditSuccess;

  /// No description provided for @announcementEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update announcement'**
  String get announcementEditFailed;

  /// No description provided for @announcementEditEmpty.
  ///
  /// In en, this message translates to:
  /// **'Content cannot be empty'**
  String get announcementEditEmpty;

  /// No description provided for @announcementDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete announcement'**
  String get announcementDelete;

  /// No description provided for @announcementDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this announcement?'**
  String get announcementDeleteConfirm;

  /// No description provided for @announcementDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Announcement deleted'**
  String get announcementDeleteSuccess;

  /// No description provided for @announcementDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete announcement'**
  String get announcementDeleteFailed;

  /// No description provided for @announcementLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load announcements'**
  String get announcementLoadFailed;

  /// No description provided for @announcementSenderFallback.
  ///
  /// In en, this message translates to:
  /// **'User {uid}'**
  String announcementSenderFallback(String uid);

  /// No description provided for @adminAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get adminAnnouncements;

  /// No description provided for @adminAnnouncementsDescription.
  ///
  /// In en, this message translates to:
  /// **'Create and manage system announcements'**
  String get adminAnnouncementsDescription;

  /// No description provided for @adminAccountManagement.
  ///
  /// In en, this message translates to:
  /// **'Account Management'**
  String get adminAccountManagement;

  /// No description provided for @adminAccountManagementDescription.
  ///
  /// In en, this message translates to:
  /// **'View and manage user accounts'**
  String get adminAccountManagementDescription;

  /// No description provided for @adminAccountSearch.
  ///
  /// In en, this message translates to:
  /// **'Search username, email, or UID'**
  String get adminAccountSearch;

  /// No description provided for @adminAccountCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get adminAccountCreate;

  /// No description provided for @adminAccountCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a server account as an administrator'**
  String get adminAccountCreateDescription;

  /// No description provided for @adminAccountUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get adminAccountUsername;

  /// No description provided for @adminAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get adminAccountPassword;

  /// No description provided for @adminAccountConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get adminAccountConfirmPassword;

  /// No description provided for @adminAccountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get adminAccountEmail;

  /// No description provided for @adminAccountRole.
  ///
  /// In en, this message translates to:
  /// **'Account role'**
  String get adminAccountRole;

  /// No description provided for @adminAccountSign.
  ///
  /// In en, this message translates to:
  /// **'Profile signature (optional)'**
  String get adminAccountSign;

  /// No description provided for @adminAccountIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction (optional)'**
  String get adminAccountIntroduction;

  /// No description provided for @adminAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get adminAccountRequired;

  /// No description provided for @adminAccountPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get adminAccountPasswordMismatch;

  /// No description provided for @adminAccountCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get adminAccountCreateSuccess;

  /// No description provided for @adminAccountCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create account. Check whether the username exists and your permissions.'**
  String get adminAccountCreateFailed;

  /// No description provided for @adminAccountLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load users'**
  String get adminAccountLoadFailed;

  /// No description provided for @adminAccountEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get adminAccountEmpty;

  /// No description provided for @adminAccountNoSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No users match your search'**
  String get adminAccountNoSearchResults;

  /// No description provided for @adminAccountOffsetIndicator.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end} of {total} users'**
  String adminAccountOffsetIndicator(int start, int end, int total);

  /// No description provided for @adminAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String adminAccountCreated(String date);

  /// No description provided for @adminAccountChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Change Role'**
  String get adminAccountChangeRole;

  /// No description provided for @adminAccountViewDevices.
  ///
  /// In en, this message translates to:
  /// **'View Devices'**
  String get adminAccountViewDevices;

  /// No description provided for @adminAccountEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get adminAccountEdit;

  /// No description provided for @adminAccountEditDescription.
  ///
  /// In en, this message translates to:
  /// **'Leave a field empty to keep it unchanged.'**
  String get adminAccountEditDescription;

  /// No description provided for @adminAccountNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password (optional)'**
  String get adminAccountNewPassword;

  /// No description provided for @adminAccountEditSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account updated'**
  String get adminAccountEditSuccess;

  /// No description provided for @adminAccountEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update account'**
  String get adminAccountEditFailed;

  /// No description provided for @adminAccountChangeRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Change role of {name}'**
  String adminAccountChangeRoleTitle(String name);

  /// No description provided for @adminAccountCurrentRole.
  ///
  /// In en, this message translates to:
  /// **'Current role'**
  String get adminAccountCurrentRole;

  /// No description provided for @adminAccountRoleRoot.
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get adminAccountRoleRoot;

  /// No description provided for @adminAccountRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminAccountRoleAdmin;

  /// No description provided for @adminAccountRoleUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get adminAccountRoleUser;

  /// No description provided for @adminAccountRoleBanned.
  ///
  /// In en, this message translates to:
  /// **'Banned'**
  String get adminAccountRoleBanned;

  /// No description provided for @adminAccountRoleChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change role'**
  String get adminAccountRoleChangeFailed;

  /// No description provided for @adminAccountUnbanFirst.
  ///
  /// In en, this message translates to:
  /// **'This account is banned. Unban it before changing the role'**
  String get adminAccountUnbanFirst;

  /// No description provided for @adminAccountRoleChangeSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name}: role changed to {role}'**
  String adminAccountRoleChangeSuccess(String name, String role);

  /// No description provided for @adminAccountBanTitle.
  ///
  /// In en, this message translates to:
  /// **'Ban User'**
  String get adminAccountBanTitle;

  /// No description provided for @adminAccountBanAction.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get adminAccountBanAction;

  /// No description provided for @adminAccountBanConfirm.
  ///
  /// In en, this message translates to:
  /// **'Ban {name}? They will be unable to log in.'**
  String adminAccountBanConfirm(String name);

  /// No description provided for @adminAccountBanSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} has been banned'**
  String adminAccountBanSuccess(String name);

  /// No description provided for @adminAccountBanFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to ban user'**
  String get adminAccountBanFailed;

  /// No description provided for @adminAccountUnbanTitle.
  ///
  /// In en, this message translates to:
  /// **'Unban User'**
  String get adminAccountUnbanTitle;

  /// No description provided for @adminAccountUnbanAction.
  ///
  /// In en, this message translates to:
  /// **'Unban'**
  String get adminAccountUnbanAction;

  /// No description provided for @adminAccountUnbanConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unban {name}?'**
  String adminAccountUnbanConfirm(String name);

  /// No description provided for @adminAccountUnbanSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} has been unbanned'**
  String adminAccountUnbanSuccess(String name);

  /// No description provided for @adminAccountUnbanFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to unban user'**
  String get adminAccountUnbanFailed;

  /// No description provided for @adminAccountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete User'**
  String get adminAccountDeleteTitle;

  /// No description provided for @adminAccountDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get adminAccountDeleteAction;

  /// No description provided for @adminAccountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete {name}? This action cannot be undone.'**
  String adminAccountDeleteConfirm(String name);

  /// No description provided for @adminAccountDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'{name} has been deleted'**
  String adminAccountDeleteSuccess(String name);

  /// No description provided for @adminAccountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete user'**
  String get adminAccountDeleteFailed;

  /// No description provided for @adminAccountTotalUsers.
  ///
  /// In en, this message translates to:
  /// **'users'**
  String get adminAccountTotalUsers;

  /// No description provided for @storageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage Management'**
  String get storageTitle;

  /// No description provided for @storageUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload File'**
  String get storageUploadFile;

  /// No description provided for @storageRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get storageRefresh;

  /// No description provided for @storageNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get storageNotLoggedIn;

  /// No description provided for @storageNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files uploaded'**
  String get storageNoFiles;

  /// No description provided for @storageDeleteFile.
  ///
  /// In en, this message translates to:
  /// **'Delete File'**
  String get storageDeleteFile;

  /// No description provided for @storageDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{fileName}\"? This action cannot be undone.'**
  String storageDeleteConfirm(String fileName);

  /// No description provided for @storageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {fileName}'**
  String storageDeleted(String fileName);

  /// No description provided for @storageDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get storageDeleteFailed;

  /// No description provided for @storageDereference.
  ///
  /// In en, this message translates to:
  /// **'Release Reference'**
  String get storageDereference;

  /// No description provided for @storageDereferenceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Release your reference to \"{fileName}\"? The file is removed only after no references remain.'**
  String storageDereferenceConfirm(String fileName);

  /// No description provided for @storageDereferenced.
  ///
  /// In en, this message translates to:
  /// **'Reference released: {fileName}'**
  String storageDereferenced(String fileName);

  /// No description provided for @storageDereferenceFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to release reference'**
  String get storageDereferenceFailed;

  /// No description provided for @storageUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded: {fileName}'**
  String storageUploaded(String fileName);

  /// No description provided for @storageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get storageUploadFailed;

  /// No description provided for @storageUploadError.
  ///
  /// In en, this message translates to:
  /// **'Upload error'**
  String get storageUploadError;

  /// No description provided for @storageCouldNotReadFile.
  ///
  /// In en, this message translates to:
  /// **'Could not read file'**
  String get storageCouldNotReadFile;

  /// No description provided for @storageFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File too large, max {size} MB'**
  String storageFileTooLarge(int size);

  /// No description provided for @storageUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get storageUsed;

  /// No description provided for @storageUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get storageUnlimited;

  /// No description provided for @storageRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get storageRetry;

  /// No description provided for @adminFileManagement.
  ///
  /// In en, this message translates to:
  /// **'File Management'**
  String get adminFileManagement;

  /// No description provided for @adminFileManagementDescription.
  ///
  /// In en, this message translates to:
  /// **'View all uploaded files, filter by user, and force delete files.'**
  String get adminFileManagementDescription;

  /// No description provided for @adminFileFilterUid.
  ///
  /// In en, this message translates to:
  /// **'Filter by User ID...'**
  String get adminFileFilterUid;

  /// No description provided for @adminFileFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get adminFileFilter;

  /// No description provided for @adminFileFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get adminFileFilterClear;

  /// No description provided for @adminFileForceDelete.
  ///
  /// In en, this message translates to:
  /// **'Force Delete'**
  String get adminFileForceDelete;

  /// No description provided for @adminFileForceDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Force Delete File'**
  String get adminFileForceDeleteTitle;

  /// No description provided for @adminFileForceDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete \"{fileName}\" (owner: {owner})?\n\nThis removes the file from disk and database regardless of references.'**
  String adminFileForceDeleteConfirm(String fileName, String owner);

  /// No description provided for @adminFileForceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Force deleted: {fileName}'**
  String adminFileForceDeleted(String fileName);

  /// No description provided for @adminFileForceDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Force delete failed'**
  String get adminFileForceDeleteFailed;

  /// No description provided for @adminFileNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files on server'**
  String get adminFileNoFiles;

  /// No description provided for @adminFileNoFilesForUid.
  ///
  /// In en, this message translates to:
  /// **'No files found for UID {uid}'**
  String adminFileNoFilesForUid(String uid);

  /// No description provided for @adminFileSummaryFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get adminFileSummaryFiles;

  /// No description provided for @adminFileSummaryUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminFileSummaryUsers;

  /// No description provided for @adminFileSummaryTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get adminFileSummaryTotal;

  /// No description provided for @adminFileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load files'**
  String get adminFileLoadFailed;

  /// No description provided for @adminFileUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get adminFileUnknown;

  /// No description provided for @adminFileTileMeta.
  ///
  /// In en, this message translates to:
  /// **'Owner: {owner} (UID: {uid}) · {size} · Total refs: {refs} · Uploads: {uploads}'**
  String adminFileTileMeta(
    String owner,
    String uid,
    String size,
    int refs,
    int uploads,
  );

  /// No description provided for @adminFileUploadersTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploaders ({count})'**
  String adminFileUploadersTitle(int count);

  /// No description provided for @adminFileReferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'References ({count})'**
  String adminFileReferencesTitle(int count);

  /// No description provided for @adminFileNoUploaders.
  ///
  /// In en, this message translates to:
  /// **'No uploader records'**
  String get adminFileNoUploaders;

  /// No description provided for @adminFileNoReferences.
  ///
  /// In en, this message translates to:
  /// **'No reference records'**
  String get adminFileNoReferences;

  /// No description provided for @adminFileDetailsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load file details'**
  String get adminFileDetailsLoadFailed;

  /// No description provided for @adminFileUserDisplay.
  ///
  /// In en, this message translates to:
  /// **'{name} (UID: {uid})'**
  String adminFileUserDisplay(String name, String uid);

  /// No description provided for @adminFileUploaderMeta.
  ///
  /// In en, this message translates to:
  /// **'UID: {uid} · {time}'**
  String adminFileUploaderMeta(String uid, String time);

  /// No description provided for @adminFileReferenceMeta.
  ///
  /// In en, this message translates to:
  /// **'{user} · {time}'**
  String adminFileReferenceMeta(String user, String time);

  /// No description provided for @adminFileRefTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get adminFileRefTypeMessage;

  /// No description provided for @adminFileRefTypeForumPost.
  ///
  /// In en, this message translates to:
  /// **'Forum post'**
  String get adminFileRefTypeForumPost;

  /// No description provided for @adminFileRefTypeSticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get adminFileRefTypeSticker;

  /// No description provided for @adminFileRefTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get adminFileRefTypeUnknown;

  /// No description provided for @adminFileReferencesTruncated.
  ///
  /// In en, this message translates to:
  /// **'Showing the latest {shown} of {total} references'**
  String adminFileReferencesTruncated(int shown, int total);

  /// No description provided for @adminFileSummaryStats.
  ///
  /// In en, this message translates to:
  /// **'Files: {files} · Users: {users} · Total: {total}'**
  String adminFileSummaryStats(int files, int users, String total);

  /// No description provided for @chatFunctionTabFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get chatFunctionTabFiles;

  /// No description provided for @chatFunctionTabEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get chatFunctionTabEmoji;

  /// No description provided for @chatFunctionTabSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get chatFunctionTabSpecial;

  /// No description provided for @chatFunctionTabFilesHint.
  ///
  /// In en, this message translates to:
  /// **'Select files to send'**
  String get chatFunctionTabFilesHint;

  /// No description provided for @chatFunctionTabEmojiHint.
  ///
  /// In en, this message translates to:
  /// **'Emoji picker coming soon'**
  String get chatFunctionTabEmojiHint;

  /// No description provided for @chatFunctionTabSpecialHint.
  ///
  /// In en, this message translates to:
  /// **'Special messages coming soon'**
  String get chatFunctionTabSpecialHint;

  /// No description provided for @chatFunctionPickFile.
  ///
  /// In en, this message translates to:
  /// **'Pick File'**
  String get chatFunctionPickFile;

  /// No description provided for @chatInputPickServerFile.
  ///
  /// In en, this message translates to:
  /// **'Pick from Server'**
  String get chatInputPickServerFile;

  /// No description provided for @chatSyncHistory.
  ///
  /// In en, this message translates to:
  /// **'Syncing chat history...'**
  String get chatSyncHistory;

  /// No description provided for @chatSyncHistoryProgress.
  ///
  /// In en, this message translates to:
  /// **'Syncing history: {count} messages in round {round}'**
  String chatSyncHistoryProgress(int count, int round);

  /// No description provided for @chatSyncComplete.
  ///
  /// In en, this message translates to:
  /// **'Sync complete: {count} messages'**
  String chatSyncComplete(int count);

  /// No description provided for @serverFilePickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search files...'**
  String get serverFilePickerSearch;

  /// No description provided for @serverFilePickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No uploaded files yet'**
  String get serverFilePickerEmpty;

  /// No description provided for @serverFilePickerNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching files'**
  String get serverFilePickerNoMatch;

  /// No description provided for @serverFilePickerError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load files'**
  String get serverFilePickerError;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Send failed'**
  String get chatSendFailed;

  /// No description provided for @chatSendAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSendAction;

  /// No description provided for @chatCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get chatCreateGroup;

  /// No description provided for @chatAddFriend.
  ///
  /// In en, this message translates to:
  /// **'Add Friend'**
  String get chatAddFriend;

  /// No description provided for @chatAddFriendHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username or UID'**
  String get chatAddFriendHint;

  /// No description provided for @chatSendFailedBanned.
  ///
  /// In en, this message translates to:
  /// **'You have been banned and cannot send messages'**
  String get chatSendFailedBanned;

  /// No description provided for @chatSendFailedMuted.
  ///
  /// In en, this message translates to:
  /// **'You have been muted and cannot send messages'**
  String get chatSendFailedMuted;

  /// No description provided for @chatSendFailedReadonly.
  ///
  /// In en, this message translates to:
  /// **'Your account is read-only banned and cannot send messages'**
  String get chatSendFailedReadonly;

  /// No description provided for @chatSendFailedRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You are sending messages too fast'**
  String get chatSendFailedRateLimited;

  /// No description provided for @chatSendFailedNotFriends.
  ///
  /// In en, this message translates to:
  /// **'You are not friends with this user'**
  String get chatSendFailedNotFriends;

  /// No description provided for @chatSendFailedNotGroupMember.
  ///
  /// In en, this message translates to:
  /// **'You are not a member of this group'**
  String get chatSendFailedNotGroupMember;

  /// No description provided for @chatSendFailedTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message is too long'**
  String get chatSendFailedTooLong;

  /// No description provided for @groupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupNameLabel;

  /// No description provided for @groupIntroLabel.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get groupIntroLabel;

  /// No description provided for @groupEnterHintLabel.
  ///
  /// In en, this message translates to:
  /// **'Join Hint'**
  String get groupEnterHintLabel;

  /// No description provided for @groupEnterHintHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown at the top of the chat after members join'**
  String get groupEnterHintHelp;

  /// No description provided for @groupEnterHintUpdated.
  ///
  /// In en, this message translates to:
  /// **'Join hint updated'**
  String get groupEnterHintUpdated;

  /// No description provided for @groupManagement.
  ///
  /// In en, this message translates to:
  /// **'Group Management'**
  String get groupManagement;

  /// No description provided for @mentionEveryoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mention All'**
  String get mentionEveryoneLabel;

  /// No description provided for @groupRename.
  ///
  /// In en, this message translates to:
  /// **'Rename Group'**
  String get groupRename;

  /// No description provided for @groupRenameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the new group name'**
  String get groupRenameHint;

  /// No description provided for @groupRenameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Group name updated'**
  String get groupRenameUpdated;

  /// No description provided for @groupNicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'My Group Nickname'**
  String get groupNicknameLabel;

  /// No description provided for @groupNicknameEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Group Nickname'**
  String get groupNicknameEditTitle;

  /// No description provided for @groupNicknameEditOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}\'s Group Nickname'**
  String groupNicknameEditOtherTitle(String name);

  /// No description provided for @groupNicknameHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use your username'**
  String get groupNicknameHint;

  /// No description provided for @groupNicknameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Group nickname updated'**
  String get groupNicknameUpdated;

  /// No description provided for @groupNicknameEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Nickname'**
  String get groupNicknameEditAction;

  /// No description provided for @groupOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Group'**
  String get groupOpen;

  /// No description provided for @groupCreateNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Group name cannot be empty'**
  String get groupCreateNameEmpty;

  /// No description provided for @groupCreateNameLength.
  ///
  /// In en, this message translates to:
  /// **'Group name must be {minLen} to {maxLen} characters'**
  String groupCreateNameLength(int minLen, int maxLen);

  /// No description provided for @groupCreateFailedLimit.
  ///
  /// In en, this message translates to:
  /// **'Creation failed, check group count limit'**
  String get groupCreateFailedLimit;

  /// No description provided for @groupSettingsSection.
  ///
  /// In en, this message translates to:
  /// **'Group Settings'**
  String get groupSettingsSection;

  /// No description provided for @groupMembersSection.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get groupMembersSection;

  /// No description provided for @groupJoinRequestsSection.
  ///
  /// In en, this message translates to:
  /// **'Join Requests'**
  String get groupJoinRequestsSection;

  /// No description provided for @groupJoinPolicy.
  ///
  /// In en, this message translates to:
  /// **'Join policy'**
  String get groupJoinPolicy;

  /// No description provided for @groupJoinPolicyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open to everyone'**
  String get groupJoinPolicyOpen;

  /// No description provided for @groupJoinPolicyOpenDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone can join immediately without approval'**
  String get groupJoinPolicyOpenDesc;

  /// No description provided for @groupJoinPolicyApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval required'**
  String get groupJoinPolicyApproval;

  /// No description provided for @groupJoinPolicyApprovalDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone can request to join; owner or admins approve'**
  String get groupJoinPolicyApprovalDesc;

  /// No description provided for @groupJoinPolicyInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite only'**
  String get groupJoinPolicyInvite;

  /// No description provided for @groupJoinPolicyInviteDesc.
  ///
  /// In en, this message translates to:
  /// **'Any member can invite friends; invitees join immediately'**
  String get groupJoinPolicyInviteDesc;

  /// No description provided for @groupJoinPolicyAdminInvite.
  ///
  /// In en, this message translates to:
  /// **'Admin invite only'**
  String get groupJoinPolicyAdminInvite;

  /// No description provided for @groupJoinPolicyAdminInviteDesc.
  ///
  /// In en, this message translates to:
  /// **'Only the owner and admins can invite; invitees join immediately'**
  String get groupJoinPolicyAdminInviteDesc;

  /// No description provided for @groupSearchable.
  ///
  /// In en, this message translates to:
  /// **'Discoverable'**
  String get groupSearchable;

  /// No description provided for @groupSearchableDesc.
  ///
  /// In en, this message translates to:
  /// **'When off, the group is hidden from search. Existing invites and GID links still work'**
  String get groupSearchableDesc;

  /// No description provided for @groupAllowDirectJoin.
  ///
  /// In en, this message translates to:
  /// **'Allow direct join'**
  String get groupAllowDirectJoin;

  /// No description provided for @groupAllowDirectJoinDesc.
  ///
  /// In en, this message translates to:
  /// **'Non-members can request to join'**
  String get groupAllowDirectJoinDesc;

  /// No description provided for @groupRequireReview.
  ///
  /// In en, this message translates to:
  /// **'Require review'**
  String get groupRequireReview;

  /// No description provided for @groupRequireReviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Join requests require owner approval'**
  String get groupRequireReviewDesc;

  /// No description provided for @groupFeaturesSection.
  ///
  /// In en, this message translates to:
  /// **'Group Features'**
  String get groupFeaturesSection;

  /// No description provided for @groupEssenceFeature.
  ///
  /// In en, this message translates to:
  /// **'Essence Messages'**
  String get groupEssenceFeature;

  /// No description provided for @groupEssenceFeatureDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow admins to mark essence messages'**
  String get groupEssenceFeatureDesc;

  /// No description provided for @groupPublicMessagesFeature.
  ///
  /// In en, this message translates to:
  /// **'Public Message Preview'**
  String get groupPublicMessagesFeature;

  /// No description provided for @groupPublicMessagesFeatureDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow non-members to read group messages'**
  String get groupPublicMessagesFeatureDesc;

  /// No description provided for @groupTransferOwner.
  ///
  /// In en, this message translates to:
  /// **'Transfer Ownership'**
  String get groupTransferOwner;

  /// No description provided for @groupTransferOwnerConfirm.
  ///
  /// In en, this message translates to:
  /// **'After transfer, you will lose owner permissions. Continue?'**
  String get groupTransferOwnerConfirm;

  /// No description provided for @groupTransferOwnerConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm Transfer'**
  String get groupTransferOwnerConfirmAction;

  /// No description provided for @groupSelectNewOwner.
  ///
  /// In en, this message translates to:
  /// **'Select New Owner'**
  String get groupSelectNewOwner;

  /// No description provided for @groupLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave Group'**
  String get groupLeave;

  /// No description provided for @groupLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave this group?'**
  String get groupLeaveConfirm;

  /// No description provided for @groupLeaveOwnerHint.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership before leaving the group'**
  String get groupLeaveOwnerHint;

  /// No description provided for @groupDissolve.
  ///
  /// In en, this message translates to:
  /// **'Dissolve Group'**
  String get groupDissolve;

  /// No description provided for @groupDissolveConfirm.
  ///
  /// In en, this message translates to:
  /// **'This permanently dissolves the group and removes all members. This cannot be undone.'**
  String get groupDissolveConfirm;

  /// No description provided for @groupDissolveAction.
  ///
  /// In en, this message translates to:
  /// **'Dissolve'**
  String get groupDissolveAction;

  /// No description provided for @groupDissolveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Group dissolved'**
  String get groupDissolveSuccess;

  /// No description provided for @groupDissolveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to dissolve group'**
  String get groupDissolveFailed;

  /// No description provided for @groupInviteMember.
  ///
  /// In en, this message translates to:
  /// **'Invite Member'**
  String get groupInviteMember;

  /// No description provided for @groupInviteMemberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username or UID of friend'**
  String get groupInviteMemberHint;

  /// No description provided for @groupInvitePendingReview.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent, pending review'**
  String get groupInvitePendingReview;

  /// No description provided for @groupInviteJoined.
  ///
  /// In en, this message translates to:
  /// **'Invited to group'**
  String get groupInviteJoined;

  /// No description provided for @groupInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'Invitation failed. Make sure the user exists and is your friend'**
  String get groupInviteFailed;

  /// No description provided for @groupAvatarPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Only owner or admin can change group avatar'**
  String get groupAvatarPermissionDenied;

  /// No description provided for @groupAvatarUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Group avatar updated'**
  String get groupAvatarUpdateSuccess;

  /// No description provided for @groupAvatarUploadFailedSize.
  ///
  /// In en, this message translates to:
  /// **'Upload failed, check file size'**
  String get groupAvatarUploadFailedSize;

  /// No description provided for @groupJoinDirectRequest.
  ///
  /// In en, this message translates to:
  /// **'Direct join request'**
  String get groupJoinDirectRequest;

  /// No description provided for @groupJoinInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'Invited by {name}'**
  String groupJoinInvitedBy(String name);

  /// No description provided for @groupRemoveAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove Admin'**
  String get groupRemoveAdmin;

  /// No description provided for @groupSetAdmin.
  ///
  /// In en, this message translates to:
  /// **'Set as Admin'**
  String get groupSetAdmin;

  /// No description provided for @groupRemoveMemberAction.
  ///
  /// In en, this message translates to:
  /// **'Remove from Group'**
  String get groupRemoveMemberAction;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonMe.
  ///
  /// In en, this message translates to:
  /// **'(me)'**
  String get commonMe;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @draftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get draftsTitle;

  /// No description provided for @inboxAllClear.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention'**
  String get inboxAllClear;

  /// No description provided for @forumFilterWithAttachment.
  ///
  /// In en, this message translates to:
  /// **'With attachments'**
  String get forumFilterWithAttachment;

  /// No description provided for @forumFilterMine.
  ///
  /// In en, this message translates to:
  /// **'Posted by me'**
  String get forumFilterMine;

  /// No description provided for @forumFilterNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No posts match these filters'**
  String get forumFilterNoMatch;

  /// No description provided for @chatConnectionReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Connection lost, reconnecting…'**
  String get chatConnectionReconnecting;

  /// WebSocket reconnecting banner, shows the attempt count within the current rate-limit window
  ///
  /// In en, this message translates to:
  /// **'Reconnecting ({attempt}/{max})…'**
  String chatConnectionReconnectingAttempt(int attempt, int max);

  /// No description provided for @videoTapToPlay.
  ///
  /// In en, this message translates to:
  /// **'Tap to play'**
  String get videoTapToPlay;

  /// No description provided for @messageSendTimeout.
  ///
  /// In en, this message translates to:
  /// **'Send timed out, check your network'**
  String get messageSendTimeout;

  /// No description provided for @messageSendNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection lost, this message was not sent'**
  String get messageSendNetworkFailed;

  /// No description provided for @messageSendRejected.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept this message'**
  String get messageSendRejected;

  /// No description provided for @messageSendUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Attachment upload failed'**
  String get messageSendUploadFailed;

  /// No description provided for @failedMessagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message not sent} other{{count} messages not sent}}'**
  String failedMessagesCount(int count);

  /// No description provided for @failedMessagesRetryAll.
  ///
  /// In en, this message translates to:
  /// **'Retry all'**
  String get failedMessagesRetryAll;

  /// No description provided for @imageCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy image link'**
  String get imageCopyLink;

  /// No description provided for @imageLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get imageLinkCopied;

  /// No description provided for @imageSave.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get imageSave;

  /// No description provided for @imageOpenInNewTab.
  ///
  /// In en, this message translates to:
  /// **'Open in new tab'**
  String get imageOpenInNewTab;

  /// No description provided for @imageOpenedInNewTab.
  ///
  /// In en, this message translates to:
  /// **'Opened in a new tab'**
  String get imageOpenedInNewTab;

  /// No description provided for @imageSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String imageSaved(String path);

  /// No description provided for @imageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the image'**
  String get imageSaveFailed;

  /// No description provided for @imageShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get imageShare;

  /// No description provided for @imageShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the image'**
  String get imageShareFailed;

  /// No description provided for @settingsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchHint;

  /// No description provided for @settingsSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching settings'**
  String get settingsSearchEmpty;

  /// No description provided for @reviewReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional, sent to the author)'**
  String get reviewReasonHint;

  /// No description provided for @reviewReasonPresetIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete info'**
  String get reviewReasonPresetIncomplete;

  /// No description provided for @reviewReasonPresetOffTopic.
  ///
  /// In en, this message translates to:
  /// **'Off topic'**
  String get reviewReasonPresetOffTopic;

  /// No description provided for @reviewReasonPresetDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get reviewReasonPresetDuplicate;

  /// No description provided for @reviewReasonPresetInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Not suitable for public display'**
  String get reviewReasonPresetInappropriate;

  /// No description provided for @notificationMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationMarkAllRead;

  /// No description provided for @notificationMarkAllReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to mark as read, please retry'**
  String get notificationMarkAllReadFailed;

  /// No description provided for @notificationDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete notification'**
  String get notificationDelete;

  /// No description provided for @notificationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Notification deleted'**
  String get notificationDeleted;

  /// No description provided for @notificationDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed, please retry'**
  String get notificationDeleteFailed;

  /// No description provided for @notificationSwipeToDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notificationSwipeToDelete;

  /// No description provided for @loginErrorPendingActivation.
  ///
  /// In en, this message translates to:
  /// **'Account not activated yet, please verify your email'**
  String get loginErrorPendingActivation;

  /// No description provided for @loginErrorBanned.
  ///
  /// In en, this message translates to:
  /// **'This account has been banned'**
  String get loginErrorBanned;

  /// No description provided for @ticketReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get ticketReport;

  /// No description provided for @ticketReportDesc.
  ///
  /// In en, this message translates to:
  /// **'Report abusive content or users'**
  String get ticketReportDesc;

  /// No description provided for @ticketConsult.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get ticketConsult;

  /// No description provided for @ticketAppeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get ticketAppeal;

  /// No description provided for @ticketMyTickets.
  ///
  /// In en, this message translates to:
  /// **'My tickets'**
  String get ticketMyTickets;

  /// No description provided for @ticketOwnerNotice.
  ///
  /// In en, this message translates to:
  /// **'Note: tickets on this page are suggestions to the server owner. For bugs or feature requests for the TouchFish project, please use GitHub Issues or feedback.touchfish.us.ci'**
  String get ticketOwnerNotice;

  /// No description provided for @ticketFeedback.
  ///
  /// In en, this message translates to:
  /// **'Help & feedback'**
  String get ticketFeedback;

  /// No description provided for @ticketComposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get ticketComposeTitle;

  /// No description provided for @ticketComposeContent.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get ticketComposeContent;

  /// No description provided for @ticketComposeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get ticketComposeSubmit;

  /// No description provided for @ticketSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Ticket submitted'**
  String get ticketSubmitted;

  /// No description provided for @ticketSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Submit failed, please retry'**
  String get ticketSubmitFailed;

  /// No description provided for @ticketTypeDisabled.
  ///
  /// In en, this message translates to:
  /// **'This ticket type is disabled'**
  String get ticketTypeDisabled;

  /// No description provided for @ticketEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get ticketEmpty;

  /// No description provided for @ticketStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ticketStatusOpen;

  /// No description provided for @ticketStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get ticketStatusProcessing;

  /// No description provided for @ticketStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get ticketStatusResolved;

  /// No description provided for @ticketStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get ticketStatusRejected;

  /// No description provided for @ticketReplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Resolution note'**
  String get ticketReplyLabel;

  /// No description provided for @ticketQueue.
  ///
  /// In en, this message translates to:
  /// **'Ticket queue'**
  String get ticketQueue;

  /// No description provided for @ticketHandleProcessing.
  ///
  /// In en, this message translates to:
  /// **'Start processing'**
  String get ticketHandleProcessing;

  /// No description provided for @ticketHandleResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get ticketHandleResolved;

  /// No description provided for @ticketHandleRejected.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get ticketHandleRejected;

  /// No description provided for @ticketHandled.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get ticketHandled;

  /// No description provided for @ticketTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get ticketTarget;

  /// No description provided for @ticketPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get ticketPriority;

  /// No description provided for @ticketPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get ticketPriorityLow;

  /// No description provided for @ticketPriorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get ticketPriorityNormal;

  /// No description provided for @ticketPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get ticketPriorityHigh;

  /// No description provided for @ticketPriorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get ticketPriorityUrgent;

  /// No description provided for @ticketAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get ticketAssignee;

  /// No description provided for @ticketUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get ticketUnassigned;

  /// No description provided for @ticketAssignToMe.
  ///
  /// In en, this message translates to:
  /// **'Assign to me'**
  String get ticketAssignToMe;

  /// No description provided for @ticketClearAssignee.
  ///
  /// In en, this message translates to:
  /// **'Clear assignee'**
  String get ticketClearAssignee;

  /// No description provided for @ticketThreadTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get ticketThreadTitle;

  /// No description provided for @ticketMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Add a message…'**
  String get ticketMessageHint;

  /// No description provided for @ticketSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get ticketSend;

  /// No description provided for @ticketMuted.
  ///
  /// In en, this message translates to:
  /// **'You are muted and cannot post right now'**
  String get ticketMuted;

  /// No description provided for @ticketBanned.
  ///
  /// In en, this message translates to:
  /// **'This account is banned from this action'**
  String get ticketBanned;

  /// No description provided for @ticketPendingActivation.
  ///
  /// In en, this message translates to:
  /// **'Account not activated — verify your email first'**
  String get ticketPendingActivation;

  /// No description provided for @ticketUnreadReplies.
  ///
  /// In en, this message translates to:
  /// **'{count} unread replies'**
  String ticketUnreadReplies(int count);

  /// No description provided for @ticketAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get ticketAttachments;

  /// No description provided for @ticketAddAttachment.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get ticketAddAttachment;

  /// No description provided for @ticketUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Attachment upload failed'**
  String get ticketUploadFailed;

  /// No description provided for @ticketChangeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get ticketChangeStatus;

  /// No description provided for @ticketThreadEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No replies yet'**
  String get ticketThreadEmptyTitle;

  /// No description provided for @ticketThreadEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Send a message to start the conversation'**
  String get ticketThreadEmptyDesc;

  /// No description provided for @ticketTargetPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get ticketTargetPost;

  /// No description provided for @ticketTargetComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get ticketTargetComment;

  /// No description provided for @ticketTargetUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get ticketTargetUser;

  /// No description provided for @ticketTargetForum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get ticketTargetForum;

  /// No description provided for @ticketReplies.
  ///
  /// In en, this message translates to:
  /// **'{count} replies'**
  String ticketReplies(int count);

  /// No description provided for @ticketAddFile.
  ///
  /// In en, this message translates to:
  /// **'Add file'**
  String get ticketAddFile;

  /// No description provided for @ticketMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get ticketMore;

  /// No description provided for @ticketAssignToOther.
  ///
  /// In en, this message translates to:
  /// **'Assign to…'**
  String get ticketAssignToOther;

  /// No description provided for @ticketStaffReply.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get ticketStaffReply;

  /// No description provided for @ticketContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a description or at least one attachment'**
  String get ticketContentRequired;

  /// No description provided for @ticketTypeName.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get ticketTypeName;

  /// No description provided for @ticketUnknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get ticketUnknownUser;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @ticketSortByPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get ticketSortByPriority;

  /// No description provided for @ticketSortByTime.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get ticketSortByTime;

  /// No description provided for @ticketFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get ticketFilter;

  /// No description provided for @ticketFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get ticketFilterReset;

  /// No description provided for @ticketFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get ticketFilterApply;

  /// No description provided for @ticketCreatorFilter.
  ///
  /// In en, this message translates to:
  /// **'Creator (username or UID)'**
  String get ticketCreatorFilter;

  /// No description provided for @ticketCreatorNotFound.
  ///
  /// In en, this message translates to:
  /// **'No such user'**
  String get ticketCreatorNotFound;

  /// No description provided for @ticketAllTickets.
  ///
  /// In en, this message translates to:
  /// **'All tickets'**
  String get ticketAllTickets;

  /// No description provided for @ticketAttachmentLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many attachments'**
  String get ticketAttachmentLimit;

  /// No description provided for @punishmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Punishments'**
  String get punishmentTitle;

  /// No description provided for @punishmentNoticeLocked.
  ///
  /// In en, this message translates to:
  /// **'This notice stays until the punishment expires'**
  String get punishmentNoticeLocked;

  /// No description provided for @punishmentCreate.
  ///
  /// In en, this message translates to:
  /// **'Add punishment'**
  String get punishmentCreate;

  /// No description provided for @punishmentKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get punishmentKindLabel;

  /// No description provided for @punishmentKindWarn.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get punishmentKindWarn;

  /// No description provided for @punishmentKindMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get punishmentKindMute;

  /// No description provided for @punishmentKindBan.
  ///
  /// In en, this message translates to:
  /// **'Ban (read-only)'**
  String get punishmentKindBan;

  /// No description provided for @punishmentKindBanFull.
  ///
  /// In en, this message translates to:
  /// **'Full ban'**
  String get punishmentKindBanFull;

  /// No description provided for @punishmentReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get punishmentReasonLabel;

  /// No description provided for @punishmentReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'A reason is required'**
  String get punishmentReasonRequired;

  /// No description provided for @punishmentDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get punishmentDurationLabel;

  /// No description provided for @punishmentDurationPermanent.
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get punishmentDurationPermanent;

  /// No description provided for @punishmentRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get punishmentRevoke;

  /// No description provided for @punishmentActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get punishmentActive;

  /// No description provided for @punishmentInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get punishmentInactive;

  /// No description provided for @punishmentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No punishment records'**
  String get punishmentEmpty;

  /// No description provided for @punishmentCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Punishment applied'**
  String get punishmentCreateSuccess;

  /// No description provided for @punishmentCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Operation failed'**
  String get punishmentCreateFailed;

  /// No description provided for @notificationFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationFilterAll;

  /// No description provided for @notificationFilterImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get notificationFilterImportant;

  /// No description provided for @notificationFilterTicket.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get notificationFilterTicket;

  /// No description provided for @notificationPriorityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No important notifications'**
  String get notificationPriorityEmpty;

  /// No description provided for @notificationPriorityEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Announcements and routine updates are under All or their own pages'**
  String get notificationPriorityEmptyHint;

  /// No description provided for @notificationPriorityMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more notification} other{{count} more notifications}}'**
  String notificationPriorityMore(int count);

  /// No description provided for @notificationSummary.
  ///
  /// In en, this message translates to:
  /// **'{total} notifications · {unread} unread'**
  String notificationSummary(int total, int unread);

  /// No description provided for @notificationEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Announcements, punishments, friend requests and other system notices appear here'**
  String get notificationEmptyDescription;

  /// No description provided for @notificationViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all notifications'**
  String get notificationViewAll;

  /// No description provided for @notificationNoMore.
  ///
  /// In en, this message translates to:
  /// **'No more notifications'**
  String get notificationNoMore;

  /// No description provided for @notificationCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get notificationCategoryOther;

  /// No description provided for @notificationLockedBadge.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get notificationLockedBadge;

  /// No description provided for @notificationUnreadBadge.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationUnreadBadge;

  /// No description provided for @notificationFilterSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get notificationFilterSystem;

  /// No description provided for @notificationFilterForum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get notificationFilterForum;

  /// No description provided for @notificationFilterFriend.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get notificationFilterFriend;

  /// No description provided for @notificationFilterGroup.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get notificationFilterGroup;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min ago} other{{count} min ago}}'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeHoursAgo(int count);

  /// No description provided for @timeYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get timeYesterday;

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String timeDaysAgo(int count);

  /// No description provided for @draftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No drafts'**
  String get draftsEmpty;

  /// No description provided for @draftsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Drafts are saved locally while you edit a post'**
  String get draftsEmptyHint;

  /// No description provided for @draftsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get draftsDelete;

  /// No description provided for @draftsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Delete this draft?'**
  String get draftsDeleteConfirm;

  /// No description provided for @draftsUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String draftsUpdatedAt(String time);

  /// No description provided for @draftsAttachmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attachment} other{{count} attachments}}'**
  String draftsAttachmentCount(int count);

  /// No description provided for @commonFailedOperation.
  ///
  /// In en, this message translates to:
  /// **'Operation failed, please retry'**
  String get commonFailedOperation;

  /// No description provided for @commonLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get commonLoadFailed;

  /// No description provided for @commonRetryLater.
  ///
  /// In en, this message translates to:
  /// **'Please try again later'**
  String get commonRetryLater;

  /// No description provided for @commonUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get commonUserNotFound;

  /// No description provided for @commonFileReadError.
  ///
  /// In en, this message translates to:
  /// **'Cannot read file'**
  String get commonFileReadError;

  /// No description provided for @chatLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get chatLoading;

  /// No description provided for @chatInputNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to chat server'**
  String get chatInputNotConnected;

  /// No description provided for @chatInviteAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept friend request'**
  String get chatInviteAcceptFailed;

  /// No description provided for @chatInviteRejectFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to reject friend request'**
  String get chatInviteRejectFailed;

  /// No description provided for @userProfileFriendRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Say hello...'**
  String get userProfileFriendRequestHint;

  /// No description provided for @userProfileFriendRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent to {username}'**
  String userProfileFriendRequestSent(String username);

  /// No description provided for @userProfileFriendRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send friend request'**
  String get userProfileFriendRequestFailed;

  /// No description provided for @settingsCategoryConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get settingsCategoryConnection;

  /// No description provided for @settingsCategoryStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get settingsCategoryStorage;

  /// No description provided for @settingsLocalStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Local storage'**
  String get settingsLocalStorageTitle;

  /// No description provided for @settingsCallRingtoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Call ringtone'**
  String get settingsCallRingtoneTitle;

  /// No description provided for @settingsCallRingtoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Play the ringtone for incoming calls. Turning it off keeps the call notification and vibration.'**
  String get settingsCallRingtoneDesc;

  /// No description provided for @settingsNotifyWithHaptic.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback on Notification'**
  String get settingsNotifyWithHaptic;

  /// No description provided for @settingsNotifyWithHapticDescription.
  ///
  /// In en, this message translates to:
  /// **'Trigger haptic feedback when a new in-app notification arrives'**
  String get settingsNotifyWithHapticDescription;

  /// No description provided for @settingsLockscreenReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Reply on Lock Screen'**
  String get settingsLockscreenReplyTitle;

  /// No description provided for @settingsLockscreenReplyDesc.
  ///
  /// In en, this message translates to:
  /// **'Reply to messages directly from the notification while the device is locked. Message content will be visible on the lock screen'**
  String get settingsLockscreenReplyDesc;

  /// No description provided for @settingsMediaProxy.
  ///
  /// In en, this message translates to:
  /// **'Media Proxy'**
  String get settingsMediaProxy;

  /// No description provided for @settingsMediaProxyDescription.
  ///
  /// In en, this message translates to:
  /// **'Runs a local HTTP proxy to cache and stream media files for smoother playback'**
  String get settingsMediaProxyDescription;

  /// No description provided for @settingsMediaProxyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported on this platform'**
  String get settingsMediaProxyUnsupported;

  /// No description provided for @settingsForceExplicitSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Force explicit sync on chat entry'**
  String get settingsForceExplicitSyncTitle;

  /// No description provided for @settingsForceExplicitSyncDesc.
  ///
  /// In en, this message translates to:
  /// **'Always fetch updates with the sync indicator when opening a chat (original behavior)'**
  String get settingsForceExplicitSyncDesc;

  /// No description provided for @settingsExplicitSyncCooldownTitle.
  ///
  /// In en, this message translates to:
  /// **'Explicit sync interval'**
  String get settingsExplicitSyncCooldownTitle;

  /// No description provided for @settingsExplicitSyncCooldownDesc.
  ///
  /// In en, this message translates to:
  /// **'Time since the last entry-triggered sync before opening a chat shows the sync indicator again'**
  String get settingsExplicitSyncCooldownDesc;

  /// No description provided for @settingsSeconds10.
  ///
  /// In en, this message translates to:
  /// **'10 seconds'**
  String get settingsSeconds10;

  /// No description provided for @settingsSeconds30.
  ///
  /// In en, this message translates to:
  /// **'30 seconds'**
  String get settingsSeconds30;

  /// No description provided for @settingsSeconds60.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get settingsSeconds60;

  /// No description provided for @settingsSeconds120.
  ///
  /// In en, this message translates to:
  /// **'2 minutes'**
  String get settingsSeconds120;

  /// No description provided for @settingsSeconds300.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get settingsSeconds300;

  /// No description provided for @settingsStorageUsed.
  ///
  /// In en, this message translates to:
  /// **'Storage used'**
  String get settingsStorageUsed;

  /// No description provided for @settingsStorageFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get settingsStorageFree;

  /// No description provided for @settingsStorageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Disk info is not available on this platform'**
  String get settingsStorageUnavailable;

  /// No description provided for @settingsChatStorage.
  ///
  /// In en, this message translates to:
  /// **'Chat Message Storage'**
  String get settingsChatStorage;

  /// No description provided for @settingsChatStorageDescription.
  ///
  /// In en, this message translates to:
  /// **'View and manage locally stored chat messages'**
  String get settingsChatStorageDescription;

  /// No description provided for @settingsCloudFiles.
  ///
  /// In en, this message translates to:
  /// **'Cloud Files'**
  String get settingsCloudFiles;

  /// No description provided for @settingsCloudFilesDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage files uploaded to the server'**
  String get settingsCloudFilesDescription;

  /// No description provided for @settingsAppCache.
  ///
  /// In en, this message translates to:
  /// **'App Cache'**
  String get settingsAppCache;

  /// No description provided for @settingsMediaCache.
  ///
  /// In en, this message translates to:
  /// **'Media Proxy Cache'**
  String get settingsMediaCache;

  /// No description provided for @settingsFlutterCache.
  ///
  /// In en, this message translates to:
  /// **'Flutter Cache'**
  String get settingsFlutterCache;

  /// No description provided for @settingsClearAllCache.
  ///
  /// In en, this message translates to:
  /// **'Clear all caches'**
  String get settingsClearAllCache;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClearCache;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get settingsCacheCleared;

  /// No description provided for @settingsEnableAnimationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Animations'**
  String get settingsEnableAnimationsTitle;

  /// No description provided for @settingsEnableAnimationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable page and interface animations'**
  String get settingsEnableAnimationsDesc;

  /// No description provided for @settingsLayoutModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Layout Mode'**
  String get settingsLayoutModeTitle;

  /// No description provided for @settingsLayoutModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose between wide or narrow layout'**
  String get settingsLayoutModeDesc;

  /// No description provided for @settingsLayoutModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsLayoutModeAuto;

  /// No description provided for @settingsLayoutModeForceWide.
  ///
  /// In en, this message translates to:
  /// **'Force Wide'**
  String get settingsLayoutModeForceWide;

  /// No description provided for @settingsLayoutModeForceNarrow.
  ///
  /// In en, this message translates to:
  /// **'Force Narrow'**
  String get settingsLayoutModeForceNarrow;

  /// No description provided for @settingsWideThresholdTitle.
  ///
  /// In en, this message translates to:
  /// **'Wide Screen Threshold'**
  String get settingsWideThresholdTitle;

  /// No description provided for @settingsWideThresholdDesc.
  ///
  /// In en, this message translates to:
  /// **'Switch to the wide layout when the window width reaches this value (only in Auto mode)'**
  String get settingsWideThresholdDesc;

  /// No description provided for @settingsSplitThresholdTitle.
  ///
  /// In en, this message translates to:
  /// **'Split View Threshold'**
  String get settingsSplitThresholdTitle;

  /// No description provided for @settingsSplitThresholdDesc.
  ///
  /// In en, this message translates to:
  /// **'Place the list and the detail side by side only once the window is this wide (only in Auto mode)'**
  String get settingsSplitThresholdDesc;

  /// No description provided for @settingsWideThresholdValue.
  ///
  /// In en, this message translates to:
  /// **'{px} px'**
  String settingsWideThresholdValue(Object px);

  /// No description provided for @settingsSinglePageStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Single-page style'**
  String get settingsSinglePageStyleTitle;

  /// No description provided for @settingsSinglePageStyleDesc.
  ///
  /// In en, this message translates to:
  /// **'Do not split the forum section: use the single-page list-to-detail navigation instead'**
  String get settingsSinglePageStyleDesc;

  /// No description provided for @settingsForumHideEmptyPaneTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide the forum pane when empty'**
  String get settingsForumHideEmptyPaneTitle;

  /// No description provided for @settingsForumHideEmptyPaneDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep the forum list and the forum detail full-width; split only while a post is open, and restore when it closes'**
  String get settingsForumHideEmptyPaneDesc;

  /// No description provided for @settingsCommandPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Command palette'**
  String get settingsCommandPaletteTitle;

  /// No description provided for @settingsCommandPaletteDesc.
  ///
  /// In en, this message translates to:
  /// **'Open the command palette with Ctrl/Cmd+K on desktop (on by default; nothing can summon it once off)'**
  String get settingsCommandPaletteDesc;

  /// No description provided for @settingsWeakNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak network mode'**
  String get settingsWeakNetworkTitle;

  /// No description provided for @settingsWeakNetworkDesc.
  ///
  /// In en, this message translates to:
  /// **'Use periodic synchronization when the connection is unstable'**
  String get settingsWeakNetworkDesc;

  /// No description provided for @settingsSyncModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync mode'**
  String get settingsSyncModeTitle;

  /// No description provided for @settingsSyncModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Full sync keeps every chat complete offline. Browsing mode syncs only the chats you open (offline completeness not guaranteed).'**
  String get settingsSyncModeDesc;

  /// No description provided for @settingsSyncModeFull.
  ///
  /// In en, this message translates to:
  /// **'Full sync'**
  String get settingsSyncModeFull;

  /// No description provided for @settingsSyncModeBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Browsing only'**
  String get settingsSyncModeBrowsing;

  /// No description provided for @settingsDataSavingTitle.
  ///
  /// In en, this message translates to:
  /// **'Data saving mode'**
  String get settingsDataSavingTitle;

  /// No description provided for @settingsDataSavingDesc.
  ///
  /// In en, this message translates to:
  /// **'Load media only after you tap it'**
  String get settingsDataSavingDesc;

  /// No description provided for @settingsThumbnailPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Use thumbnails in chats'**
  String get settingsThumbnailPreviewTitle;

  /// No description provided for @settingsThumbnailPreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Load server-generated thumbnails in chat bubbles; the original image loads only when opened (saves data)'**
  String get settingsThumbnailPreviewDesc;

  /// No description provided for @settingsAutoOriginalImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Load small images in full quality'**
  String get settingsAutoOriginalImageTitle;

  /// No description provided for @settingsAutoOriginalImageDesc.
  ///
  /// In en, this message translates to:
  /// **'Images up to the selected size skip the thumbnail and load the original directly'**
  String get settingsAutoOriginalImageDesc;

  /// No description provided for @settingsAutoOriginalOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsAutoOriginalOff;

  /// No description provided for @settingsAutoOriginalMb1.
  ///
  /// In en, this message translates to:
  /// **'1 MB'**
  String get settingsAutoOriginalMb1;

  /// No description provided for @settingsAutoOriginalMb2.
  ///
  /// In en, this message translates to:
  /// **'2 MB'**
  String get settingsAutoOriginalMb2;

  /// No description provided for @settingsAutoOriginalMb5.
  ///
  /// In en, this message translates to:
  /// **'5 MB'**
  String get settingsAutoOriginalMb5;

  /// No description provided for @settingsAutoOriginalMb10.
  ///
  /// In en, this message translates to:
  /// **'10 MB'**
  String get settingsAutoOriginalMb10;

  /// No description provided for @settingsImageCompressionTitle.
  ///
  /// In en, this message translates to:
  /// **'Compress images before sending'**
  String get settingsImageCompressionTitle;

  /// No description provided for @settingsImageCompressionDesc.
  ///
  /// In en, this message translates to:
  /// **'Re-encode images locally before upload (longest edge 1920, lossy) to save data and storage'**
  String get settingsImageCompressionDesc;

  /// No description provided for @settingsImageCompressionQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Compression quality'**
  String get settingsImageCompressionQualityTitle;

  /// No description provided for @settingsImageCompressionQualityDesc.
  ///
  /// In en, this message translates to:
  /// **'Lower values produce smaller files with more visible quality loss'**
  String get settingsImageCompressionQualityDesc;

  /// No description provided for @settingsIpOverrideTitle.
  ///
  /// In en, this message translates to:
  /// **'IP override mode'**
  String get settingsIpOverrideTitle;

  /// No description provided for @settingsIpOverrideDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect to configured IPs while keeping the original host for TLS'**
  String get settingsIpOverrideDesc;

  /// No description provided for @settingsIpOverrideOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsIpOverrideOff;

  /// No description provided for @settingsIpOverrideMixed.
  ///
  /// In en, this message translates to:
  /// **'Selected domains'**
  String get settingsIpOverrideMixed;

  /// No description provided for @settingsIpOverrideComplete.
  ///
  /// In en, this message translates to:
  /// **'All connections'**
  String get settingsIpOverrideComplete;

  /// No description provided for @settingsIpOverrideDomainsTitle.
  ///
  /// In en, this message translates to:
  /// **'Override domains'**
  String get settingsIpOverrideDomainsTitle;

  /// No description provided for @settingsIpOverrideDomainsDesc.
  ///
  /// In en, this message translates to:
  /// **'One domain per line'**
  String get settingsIpOverrideDomainsDesc;

  /// No description provided for @settingsIpOverrideEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Override IPs'**
  String get settingsIpOverrideEntriesTitle;

  /// No description provided for @settingsIpOverrideEntriesDesc.
  ///
  /// In en, this message translates to:
  /// **'One IP or IP:port per line'**
  String get settingsIpOverrideEntriesDesc;

  /// No description provided for @settingsIpOverrideNoEntry.
  ///
  /// In en, this message translates to:
  /// **'No override IP configured'**
  String get settingsIpOverrideNoEntry;

  /// No description provided for @settingsConnectionStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection status'**
  String get settingsConnectionStatusTitle;

  /// No description provided for @settingsConnectionStatusDesc.
  ///
  /// In en, this message translates to:
  /// **'View connection status and run a self-check'**
  String get settingsConnectionStatusDesc;

  /// No description provided for @settingsConnectivitySelfCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Connectivity self-check'**
  String get settingsConnectivitySelfCheckTitle;

  /// No description provided for @settingsConnectivitySelfCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'Test server and configured IP endpoints'**
  String get settingsConnectivitySelfCheckDesc;

  /// No description provided for @settingsConnectivityFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get settingsConnectivityFailed;

  /// No description provided for @chatSearchAllMessages.
  ///
  /// In en, this message translates to:
  /// **'Search all chats'**
  String get chatSearchAllMessages;

  /// No description provided for @chatExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export chat history'**
  String get chatExportTitle;

  /// No description provided for @chatExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get chatExportJson;

  /// No description provided for @chatExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get chatExportCsv;

  /// No description provided for @chatExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Chat history exported'**
  String get chatExportSuccess;

  /// No description provided for @chatExportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages to export'**
  String get chatExportEmpty;

  /// No description provided for @settingsResetStatsRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get settingsResetStatsRooms;

  /// No description provided for @settingsResetStatsMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get settingsResetStatsMessages;

  /// No description provided for @settingsResetStatsSize.
  ///
  /// In en, this message translates to:
  /// **'Database size'**
  String get settingsResetStatsSize;

  /// No description provided for @settingsDatabaseExport.
  ///
  /// In en, this message translates to:
  /// **'Export local database'**
  String get settingsDatabaseExport;

  /// No description provided for @settingsDatabaseImport.
  ///
  /// In en, this message translates to:
  /// **'Import local database'**
  String get settingsDatabaseImport;

  /// No description provided for @settingsDatabaseExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Local database exported'**
  String get settingsDatabaseExportSuccess;

  /// No description provided for @settingsDatabaseImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} messages'**
  String settingsDatabaseImportSuccess(int count);

  /// No description provided for @settingsLocalDatabase.
  ///
  /// In en, this message translates to:
  /// **'Local Database'**
  String get settingsLocalDatabase;

  /// No description provided for @settingsOpenDatabaseFolder.
  ///
  /// In en, this message translates to:
  /// **'Open database folder'**
  String get settingsOpenDatabaseFolder;

  /// No description provided for @settingsLocalDatabaseSize.
  ///
  /// In en, this message translates to:
  /// **'Local message database'**
  String get settingsLocalDatabaseSize;

  /// No description provided for @settingsResetLocalMessages.
  ///
  /// In en, this message translates to:
  /// **'Reset local messages'**
  String get settingsResetLocalMessages;

  /// No description provided for @settingsResetLocalMessagesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all locally cached messages from this client. Server messages are not affected.'**
  String get settingsResetLocalMessagesConfirm;

  /// No description provided for @settingsNoLocalMessages.
  ///
  /// In en, this message translates to:
  /// **'No locally stored messages'**
  String get settingsNoLocalMessages;

  /// No description provided for @settingsLocalMessageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} messages · {size}'**
  String settingsLocalMessageCount(int count, String size);

  /// No description provided for @maxCachedRooms.
  ///
  /// In en, this message translates to:
  /// **'Cached chat rooms'**
  String get maxCachedRooms;

  /// No description provided for @maxCachedRoomsDesc.
  ///
  /// In en, this message translates to:
  /// **'Maximum chat rooms kept in memory. When exceeded, the least recently used room is evicted'**
  String get maxCachedRoomsDesc;

  /// No description provided for @maxCachedRoomsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} rooms'**
  String maxCachedRoomsCount(Object count);

  /// No description provided for @settingsAutoLoadStickersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-load stickers'**
  String get settingsAutoLoadStickersTitle;

  /// No description provided for @settingsAutoLoadStickersDesc.
  ///
  /// In en, this message translates to:
  /// **'Download and cache sticker images automatically. When off, tap a sticker to load it.'**
  String get settingsAutoLoadStickersDesc;

  /// No description provided for @settingsChatStickerRecentTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Show recent tab in chat sticker panel'**
  String get settingsChatStickerRecentTabTitle;

  /// No description provided for @settingsChatStickerRecentTabDesc.
  ///
  /// In en, this message translates to:
  /// **'When off, the sticker panel in chat hides the recent tab and shows only sticker packs.'**
  String get settingsChatStickerRecentTabDesc;

  /// No description provided for @settingsClearStickerCache.
  ///
  /// In en, this message translates to:
  /// **'Clear sticker cache'**
  String get settingsClearStickerCache;

  /// No description provided for @settingsClearStickerCacheDescription.
  ///
  /// In en, this message translates to:
  /// **'Delete locally cached sticker images.'**
  String get settingsClearStickerCacheDescription;

  /// No description provided for @settingsClearLocalMessages.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClearLocalMessages;

  /// No description provided for @stickerMarketTitle.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get stickerMarketTitle;

  /// No description provided for @stickerSortByDate.
  ///
  /// In en, this message translates to:
  /// **'Sort by date'**
  String get stickerSortByDate;

  /// No description provided for @stickerSortByUsage.
  ///
  /// In en, this message translates to:
  /// **'Sort by popularity'**
  String get stickerSortByUsage;

  /// No description provided for @stickerMarketTab.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get stickerMarketTab;

  /// No description provided for @stickerOwnedTab.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get stickerOwnedTab;

  /// No description provided for @stickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search sticker packs'**
  String get stickerSearchHint;

  /// No description provided for @stickerRemovePack.
  ///
  /// In en, this message translates to:
  /// **'Remove pack'**
  String get stickerRemovePack;

  /// No description provided for @stickerAddPack.
  ///
  /// In en, this message translates to:
  /// **'Add pack'**
  String get stickerAddPack;

  /// No description provided for @stickerMyPacks.
  ///
  /// In en, this message translates to:
  /// **'My sticker packs'**
  String get stickerMyPacks;

  /// No description provided for @stickerCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} stickers'**
  String stickerCountLabel(int count);

  /// No description provided for @stickerCreatePack.
  ///
  /// In en, this message translates to:
  /// **'Create sticker pack'**
  String get stickerCreatePack;

  /// No description provided for @stickerPackName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get stickerPackName;

  /// No description provided for @stickerPackPrefix.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get stickerPackPrefix;

  /// No description provided for @stickerPackDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get stickerPackDescription;

  /// No description provided for @stickerPackCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get stickerPackCreate;

  /// No description provided for @stickerAddSticker.
  ///
  /// In en, this message translates to:
  /// **'Add sticker'**
  String get stickerAddSticker;

  /// No description provided for @stickerSlugLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get stickerSlugLabel;

  /// No description provided for @stickerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Sticker name'**
  String get stickerNameLabel;

  /// No description provided for @stickerTokenHelper.
  ///
  /// In en, this message translates to:
  /// **'Chinese characters, letters, digits, _ and - are supported'**
  String get stickerTokenHelper;

  /// No description provided for @stickerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get stickerAdd;

  /// No description provided for @stickerDeletePack.
  ///
  /// In en, this message translates to:
  /// **'Delete pack'**
  String get stickerDeletePack;

  /// No description provided for @stickerDeletePackConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this pack? All stickers in it will be removed.'**
  String get stickerDeletePackConfirm;

  /// No description provided for @stickerDeletePackFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete pack'**
  String get stickerDeletePackFailed;

  /// No description provided for @stickerDeleteStickerFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete sticker'**
  String get stickerDeleteStickerFailed;

  /// No description provided for @forumSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search forums'**
  String get forumSearchTitle;

  /// No description provided for @forumSearchPostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Search posts'**
  String get forumSearchPostsTitle;

  /// No description provided for @forumSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search forums or posts'**
  String get forumSearchHint;

  /// No description provided for @forumSearchCurrentForumHint.
  ///
  /// In en, this message translates to:
  /// **'Search posts in this forum'**
  String get forumSearchCurrentForumHint;

  /// No description provided for @forumSearchForumsHeader.
  ///
  /// In en, this message translates to:
  /// **'Forums'**
  String get forumSearchForumsHeader;

  /// No description provided for @forumSearchPostsHeader.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get forumSearchPostsHeader;

  /// No description provided for @stickerNoPacks.
  ///
  /// In en, this message translates to:
  /// **'No sticker packs'**
  String get stickerNoPacks;

  /// No description provided for @stickerRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get stickerRecent;

  /// No description provided for @stickerPacks.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get stickerPacks;

  /// No description provided for @stickerNoRecentStickers.
  ///
  /// In en, this message translates to:
  /// **'No recently used stickers'**
  String get stickerNoRecentStickers;

  /// No description provided for @stickerBrowseMarket.
  ///
  /// In en, this message translates to:
  /// **'Browse sticker market'**
  String get stickerBrowseMarket;

  /// No description provided for @stickerLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load, tap to retry'**
  String get stickerLoadError;

  /// No description provided for @commonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// No description provided for @groupSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Groups'**
  String get groupSearchTitle;

  /// No description provided for @groupSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Group'**
  String get groupSearchHint;

  /// No description provided for @groupSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search Groups'**
  String get groupSearchTooltip;

  /// No description provided for @groupSearchStartHint.
  ///
  /// In en, this message translates to:
  /// **'Start searching for groups'**
  String get groupSearchStartHint;

  /// No description provided for @groupSearchNotFound.
  ///
  /// In en, this message translates to:
  /// **'No groups found'**
  String get groupSearchNotFound;

  /// No description provided for @groupProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Profile'**
  String get groupProfileTitle;

  /// No description provided for @groupProfileIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Group Introduction'**
  String get groupProfileIntroduction;

  /// No description provided for @groupProfileEnterHint.
  ///
  /// In en, this message translates to:
  /// **'Join Hint'**
  String get groupProfileEnterHint;

  /// No description provided for @groupProfileGroupId.
  ///
  /// In en, this message translates to:
  /// **'Group ID'**
  String get groupProfileGroupId;

  /// No description provided for @groupProfileGroupIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Group ID copied'**
  String get groupProfileGroupIdCopied;

  /// No description provided for @groupProfileMembers.
  ///
  /// In en, this message translates to:
  /// **'Members: {count}'**
  String groupProfileMembers(int count);

  /// No description provided for @groupProfileRequireReview.
  ///
  /// In en, this message translates to:
  /// **'Admin approval required'**
  String get groupProfileRequireReview;

  /// No description provided for @groupProfileRequireReviewNo.
  ///
  /// In en, this message translates to:
  /// **'No admin approval required'**
  String get groupProfileRequireReviewNo;

  /// No description provided for @groupProfileJoin.
  ///
  /// In en, this message translates to:
  /// **'Join Group'**
  String get groupProfileJoin;

  /// No description provided for @groupProfileJoinSuccess.
  ///
  /// In en, this message translates to:
  /// **'Joined the group'**
  String get groupProfileJoinSuccess;

  /// No description provided for @groupProfileJoinPending.
  ///
  /// In en, this message translates to:
  /// **'Application submitted, pending admin approval'**
  String get groupProfileJoinPending;

  /// No description provided for @groupJoinMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Request Message'**
  String get groupJoinMessageTitle;

  /// No description provided for @groupJoinMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: tell admins why you want to join'**
  String get groupJoinMessageHint;

  /// No description provided for @groupInviteMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Message'**
  String get groupInviteMessageTitle;

  /// No description provided for @groupInviteMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: note for reviewers'**
  String get groupInviteMessageHint;

  /// No description provided for @groupProfileJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to join the group'**
  String get groupProfileJoinFailed;

  /// No description provided for @groupProfileAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'Already a member'**
  String get groupProfileAlreadyMember;

  /// No description provided for @groupProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group not found'**
  String get groupProfileNotFound;

  /// No description provided for @groupProfileCreator.
  ///
  /// In en, this message translates to:
  /// **'Group Creator'**
  String get groupProfileCreator;

  /// No description provided for @groupProfileInviteOnly.
  ///
  /// In en, this message translates to:
  /// **'Invite only'**
  String get groupProfileInviteOnly;

  /// No description provided for @groupProfilePreviewSection.
  ///
  /// In en, this message translates to:
  /// **'Message preview'**
  String get groupProfilePreviewSection;

  /// No description provided for @groupProfilePreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Only public messages are shown. Join the group to chat.'**
  String get groupProfilePreviewHint;

  /// No description provided for @groupProfilePreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages to preview yet'**
  String get groupProfilePreviewEmpty;

  /// No description provided for @groupProfilePreviewLoadOlder.
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get groupProfilePreviewLoadOlder;

  /// No description provided for @forwardSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forwardSearchTitle;

  /// No description provided for @forwardSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search users and groups'**
  String get forwardSearchHint;

  /// No description provided for @forwardSearchNotFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get forwardSearchNotFound;

  /// No description provided for @forwardConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Forward this message?'**
  String get forwardConfirmTitle;

  /// No description provided for @forwardConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Forward this message to {name}?'**
  String forwardConfirmContent(String name);

  /// No description provided for @forwardWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to go after forwarding?'**
  String get forwardWhereTitle;

  /// No description provided for @forwardGoToTarget.
  ///
  /// In en, this message translates to:
  /// **'Go to this chat'**
  String get forwardGoToTarget;

  /// No description provided for @forwardStay.
  ///
  /// In en, this message translates to:
  /// **'Stay in current chat'**
  String get forwardStay;

  /// No description provided for @forwardSending.
  ///
  /// In en, this message translates to:
  /// **'Forwarding...'**
  String get forwardSending;

  /// No description provided for @forwardSuccess.
  ///
  /// In en, this message translates to:
  /// **'Forwarded'**
  String get forwardSuccess;

  /// No description provided for @forwardFailed.
  ///
  /// In en, this message translates to:
  /// **'Forward failed'**
  String get forwardFailed;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Current version: {currentVersion}\nLatest version: {remoteVersion}\nUpdate now?'**
  String updateAvailableMessage(String currentVersion, String remoteVersion);

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update...'**
  String get updateDownloading;

  /// No description provided for @updateChangelogTitle.
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get updateChangelogTitle;

  /// No description provided for @updateChangelogViewFull.
  ///
  /// In en, this message translates to:
  /// **'View full changelog'**
  String get updateChangelogViewFull;

  /// No description provided for @updateDownloadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get updateDownloadedTitle;

  /// No description provided for @updateExtractHint.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded. Please extract the archive manually and replace the app to complete the update.'**
  String get updateExtractHint;

  /// No description provided for @updateDmgHint.
  ///
  /// In en, this message translates to:
  /// **'The disk image has been downloaded and mounted. Drag the app into the Applications folder to replace the old version, then reopen it.'**
  String get updateDmgHint;

  /// No description provided for @updateDownloadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get updateDownloadFailedTitle;

  /// No description provided for @updateDownloadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Update download failed. Please check your network and try again.'**
  String get updateDownloadFailedMessage;

  /// No description provided for @updateDownloadStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start update download'**
  String get updateDownloadStartTitle;

  /// No description provided for @updateApkSaveHint.
  ///
  /// In en, this message translates to:
  /// **'The APK will be saved to:\n{apkPath}'**
  String updateApkSaveHint(String apkPath);

  /// No description provided for @updateManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Get the update manually'**
  String get updateManualTitle;

  /// No description provided for @updateManualMessage.
  ///
  /// In en, this message translates to:
  /// **'On this platform the installation is managed by the package manager or the system, so the app will not overwrite its own files.\n\nPlease get the new version from:\n{pageUrl}'**
  String updateManualMessage(String pageUrl);

  /// No description provided for @updateOpenReleasePage.
  ///
  /// In en, this message translates to:
  /// **'Open release page'**
  String get updateOpenReleasePage;

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing update...'**
  String get updateInstalling;

  /// No description provided for @updateInstallFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Install failed'**
  String get updateInstallFailedTitle;

  /// No description provided for @updateInstallFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The update could not be installed. Please download and install it again from the release page.'**
  String get updateInstallFailedMessage;

  /// No description provided for @updateLinuxInstalledTitle.
  ///
  /// In en, this message translates to:
  /// **'Update installed'**
  String get updateLinuxInstalledTitle;

  /// No description provided for @updateLinuxInstalledMessage.
  ///
  /// In en, this message translates to:
  /// **'The new version has been installed to:\n{path}\nPlease restart the app to use it.'**
  String updateLinuxInstalledMessage(String path);

  /// No description provided for @updateSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Update settings'**
  String get updateSetupTitle;

  /// No description provided for @updateSetupHeadline.
  ///
  /// In en, this message translates to:
  /// **'Stay up to date'**
  String get updateSetupHeadline;

  /// No description provided for @updateSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Client can check whether a newer version exists when it starts. Only the version number is read; no device information is uploaded.'**
  String get updateSetupIntro;

  /// No description provided for @updateAutoCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check for updates automatically'**
  String get updateAutoCheckTitle;

  /// No description provided for @updateAutoCheckDescription.
  ///
  /// In en, this message translates to:
  /// **'Reads the latest version once per launch and only notifies you when there is something new.'**
  String get updateAutoCheckDescription;

  /// No description provided for @updateSetupCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get updateSetupCurrentVersion;

  /// No description provided for @updateSetupFootNote.
  ///
  /// In en, this message translates to:
  /// **'You can change this at any time in Settings → About, where you can also check for updates manually.'**
  String get updateSetupFootNote;

  /// No description provided for @updateSetupContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get updateSetupContinue;

  /// No description provided for @updateSetupSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get updateSetupSkip;

  /// No description provided for @aboutUpdateSection.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get aboutUpdateSection;

  /// No description provided for @aboutLatestVersion.
  ///
  /// In en, this message translates to:
  /// **'Latest version'**
  String get aboutLatestVersion;

  /// No description provided for @aboutUpdateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get aboutUpdateChecking;

  /// No description provided for @aboutUpdateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get aboutUpdateUnavailable;

  /// No description provided for @aboutUpdateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get aboutUpdateUpToDate;

  /// No description provided for @aboutUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get aboutUpdateAvailable;

  /// No description provided for @aboutUpdateLatestValue.
  ///
  /// In en, this message translates to:
  /// **'{version} · {status}'**
  String aboutUpdateLatestValue(String version, String status);

  /// No description provided for @aboutUpdateChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get aboutUpdateChangesTitle;

  /// No description provided for @aboutUpdateCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get aboutUpdateCheckNow;

  /// No description provided for @aboutUpdateCheckNowDescription.
  ///
  /// In en, this message translates to:
  /// **'Check right now instead of waiting for the next launch'**
  String get aboutUpdateCheckNowDescription;

  /// No description provided for @aboutUpdateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the update server'**
  String get aboutUpdateCheckFailed;

  /// No description provided for @debugForceUpdate.
  ///
  /// In en, this message translates to:
  /// **'Force update flow'**
  String get debugForceUpdate;

  /// No description provided for @debugForceUpdateDescription.
  ///
  /// In en, this message translates to:
  /// **'Runs the update prompt and download flow even when this build is already the latest'**
  String get debugForceUpdateDescription;

  /// No description provided for @domainTrustLinkWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Navigation'**
  String get domainTrustLinkWarningTitle;

  /// No description provided for @domainTrustLinkUntrustedMessage.
  ///
  /// In en, this message translates to:
  /// **'This link points to an untrusted domain. Only continue if you are sure the link is safe.'**
  String get domainTrustLinkUntrustedMessage;

  /// No description provided for @domainTrustLinkHttpWarning.
  ///
  /// In en, this message translates to:
  /// **'This link uses insecure HTTP (not HTTPS). Data may be intercepted or tampered with.'**
  String get domainTrustLinkHttpWarning;

  /// No description provided for @domainTrustOpenAnyway.
  ///
  /// In en, this message translates to:
  /// **'Open Anyway'**
  String get domainTrustOpenAnyway;

  /// No description provided for @domainTrustCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get domainTrustCopyLink;

  /// No description provided for @domainTrustAddToTrustedDomains.
  ///
  /// In en, this message translates to:
  /// **'Add this domain to trusted domains'**
  String get domainTrustAddToTrustedDomains;

  /// No description provided for @domainTrustImageBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Image from untrusted domain blocked'**
  String get domainTrustImageBlockedTitle;

  /// No description provided for @domainTrustImageBlockedDesc.
  ///
  /// In en, this message translates to:
  /// **'To protect your privacy, images from untrusted domains are not loaded.'**
  String get domainTrustImageBlockedDesc;

  /// No description provided for @domainTrustLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Load Image'**
  String get domainTrustLoadImage;

  /// No description provided for @domainTrustInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'About Domain Protection'**
  String get domainTrustInfoTitle;

  /// No description provided for @domainTrustInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Third-party sites may record or leak your visit data (such as your IP address) and engage in violations; they are not managed by TouchFish.\n\nEven if you do not actively visit a link, TouchFish Client\'s automatic loading may still generate network requests.\n\nTo protect your data, starting from version 0.0.2, TouchFish Client no longer loads external images or opens external links by default.\n\nIf you trust a site, you can configure it as a trusted domain under Settings - Connection to allow TouchFish Client to load it automatically.\n\nIf you do not need this protection, you can disable it under Settings - Connection.'**
  String get domainTrustInfoBody;

  /// No description provided for @settingsDomainTrustImageBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Image loading protection'**
  String get settingsDomainTrustImageBlockTitle;

  /// No description provided for @settingsDomainTrustImageBlockDesc.
  ///
  /// In en, this message translates to:
  /// **'Block images loaded from untrusted domains'**
  String get settingsDomainTrustImageBlockDesc;

  /// No description provided for @settingsDomainTrustLinkWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Link navigation protection'**
  String get settingsDomainTrustLinkWarningTitle;

  /// No description provided for @settingsDomainTrustLinkWarningDesc.
  ///
  /// In en, this message translates to:
  /// **'Warn before opening links from untrusted domains'**
  String get settingsDomainTrustLinkWarningDesc;

  /// No description provided for @settingsTrustedDomainsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted Domains'**
  String get settingsTrustedDomainsTitle;

  /// No description provided for @settingsTrustedDomainsDesc.
  ///
  /// In en, this message translates to:
  /// **'One domain per line, e.g. example.com or *.example.com. The current server is always trusted.'**
  String get settingsTrustedDomainsDesc;

  /// No description provided for @settingsTrustedDomainsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get settingsTrustedDomainsReset;

  /// No description provided for @settingsTrustedDomainsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'This clears your custom trusted domains and restores the built-in default list. Sites you already trusted will ask for confirmation again.'**
  String get settingsTrustedDomainsResetConfirm;

  /// No description provided for @settingsRsaKeysTitle.
  ///
  /// In en, this message translates to:
  /// **'RSA Key Management'**
  String get settingsRsaKeysTitle;

  /// No description provided for @settingsRsaKeysDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage saved server RSA public keys and view the current server key SHA'**
  String get settingsRsaKeysDesc;

  /// No description provided for @rsaKeyManagement.
  ///
  /// In en, this message translates to:
  /// **'RSA Key Management'**
  String get rsaKeyManagement;

  /// No description provided for @rsaKeyManagementDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage saved server RSA public keys and key SHAs. Saving the server key on first connection is recommended; the client verifies the key on every connection to protect against man-in-the-middle attacks.'**
  String get rsaKeyManagementDescription;

  /// No description provided for @rsaCurrentServerSection.
  ///
  /// In en, this message translates to:
  /// **'Current Server'**
  String get rsaCurrentServerSection;

  /// No description provided for @rsaSavedKeysSection.
  ///
  /// In en, this message translates to:
  /// **'Saved Keys'**
  String get rsaSavedKeysSection;

  /// No description provided for @rsaUnknownServer.
  ///
  /// In en, this message translates to:
  /// **'Unknown server'**
  String get rsaUnknownServer;

  /// No description provided for @rsaSavedKeySha.
  ///
  /// In en, this message translates to:
  /// **'Saved key SHA'**
  String get rsaSavedKeySha;

  /// No description provided for @rsaViewCurrentSha.
  ///
  /// In en, this message translates to:
  /// **'View Current Key SHA'**
  String get rsaViewCurrentSha;

  /// No description provided for @rsaSaveCurrentKey.
  ///
  /// In en, this message translates to:
  /// **'Save Current Key'**
  String get rsaSaveCurrentKey;

  /// No description provided for @rsaSaveCurrentKeySuccess.
  ///
  /// In en, this message translates to:
  /// **'Current server key saved. SHA: {sha}'**
  String rsaSaveCurrentKeySuccess(String sha);

  /// No description provided for @rsaFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch the server RSA key. Check your network connection.'**
  String get rsaFetchFailed;

  /// No description provided for @rsaNoSavedKeys.
  ///
  /// In en, this message translates to:
  /// **'No RSA keys saved yet'**
  String get rsaNoSavedKeys;

  /// No description provided for @rsaViewPublicKey.
  ///
  /// In en, this message translates to:
  /// **'View Public Key'**
  String get rsaViewPublicKey;

  /// No description provided for @rsaCopySha.
  ///
  /// In en, this message translates to:
  /// **'Copy SHA'**
  String get rsaCopySha;

  /// No description provided for @rsaCopyPublicKey.
  ///
  /// In en, this message translates to:
  /// **'Copy Public Key'**
  String get rsaCopyPublicKey;

  /// No description provided for @rsaDeleteKey.
  ///
  /// In en, this message translates to:
  /// **'Delete Key'**
  String get rsaDeleteKey;

  /// No description provided for @rsaDeleteKeyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the saved RSA key for server {authority}? The key will no longer be verified after deletion.'**
  String rsaDeleteKeyConfirm(String authority);

  /// No description provided for @rsaCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get rsaCopied;

  /// No description provided for @rsaPublicKey.
  ///
  /// In en, this message translates to:
  /// **'Public Key'**
  String get rsaPublicKey;

  /// No description provided for @rsaKeySha.
  ///
  /// In en, this message translates to:
  /// **'Key SHA'**
  String get rsaKeySha;

  /// No description provided for @rsaSaveKey.
  ///
  /// In en, this message translates to:
  /// **'Save Key'**
  String get rsaSaveKey;

  /// No description provided for @rsaDontSave.
  ///
  /// In en, this message translates to:
  /// **'Don\'t Save'**
  String get rsaDontSave;

  /// No description provided for @rsaDisconnectServer.
  ///
  /// In en, this message translates to:
  /// **'Disconnect from Server'**
  String get rsaDisconnectServer;

  /// No description provided for @rsaFirstConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'This appears to be your first connection to this server. Save the RSA encryption key?'**
  String get rsaFirstConnectTitle;

  /// No description provided for @rsaFirstConnectMessage.
  ///
  /// In en, this message translates to:
  /// **'Once saved, the client verifies the server key on every connection to protect against man-in-the-middle attacks.'**
  String get rsaFirstConnectMessage;

  /// No description provided for @rsaKeyChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Warning: Server RSA Encryption Key Changed'**
  String get rsaKeyChangedTitle;

  /// No description provided for @rsaNewKeySha.
  ///
  /// In en, this message translates to:
  /// **'New RSA key SHA'**
  String get rsaNewKeySha;

  /// No description provided for @rsaOldKeySha.
  ///
  /// In en, this message translates to:
  /// **'Old RSA key SHA'**
  String get rsaOldKeySha;

  /// No description provided for @rsaKeyChangedMessage.
  ///
  /// In en, this message translates to:
  /// **'Note: A MitM attacker could tamper with the RSA key to intercept communications between you and the server. Please confirm the key change with the server administrator!'**
  String get rsaKeyChangedMessage;

  /// No description provided for @rsaReplaceKey.
  ///
  /// In en, this message translates to:
  /// **'Replace with New Key'**
  String get rsaReplaceKey;

  /// No description provided for @rsaInvalidPem.
  ///
  /// In en, this message translates to:
  /// **'Invalid RSA public key (PEM format)'**
  String get rsaInvalidPem;

  /// No description provided for @rsaPemFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'RSA Public Key (PEM)'**
  String get rsaPemFieldLabel;

  /// No description provided for @rsaPemFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the server RSA public key (optional). Once bound, the client uses this key for encrypted communication and no longer fetches it from the server.'**
  String get rsaPemFieldHint;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the email registered to your account. We will send a verification code to reset your password.'**
  String get forgotPasswordHint;

  /// No description provided for @forgotPasswordEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Registered email'**
  String get forgotPasswordEmailLabel;

  /// No description provided for @forgotPasswordEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get forgotPasswordEmailRequired;

  /// No description provided for @forgotPasswordSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get forgotPasswordSendCode;

  /// No description provided for @forgotPasswordResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get forgotPasswordResend;

  /// No description provided for @forgotPasswordCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent. Check your email.'**
  String get forgotPasswordCodeSent;

  /// No description provided for @forgotPasswordCodeSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send verification code'**
  String get forgotPasswordCodeSendFailed;

  /// No description provided for @forgotPasswordCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get forgotPasswordCodeLabel;

  /// No description provided for @forgotPasswordCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the verification code'**
  String get forgotPasswordCodeRequired;

  /// No description provided for @forgotPasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get forgotPasswordSubmit;

  /// No description provided for @forgotPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully'**
  String get forgotPasswordSuccess;

  /// No description provided for @forgotPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Password reset failed. Check the code or email.'**
  String get forgotPasswordFailed;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordOldPwd.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePasswordOldPwd;

  /// No description provided for @changePasswordOldPwdRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password'**
  String get changePasswordOldPwdRequired;

  /// No description provided for @changePasswordNewPwd.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get changePasswordNewPwd;

  /// No description provided for @changePasswordNewPwdRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get changePasswordNewPwdRequired;

  /// No description provided for @changePasswordConfirmPwd.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get changePasswordConfirmPwd;

  /// No description provided for @changePasswordConfirmPwdRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm the new password'**
  String get changePasswordConfirmPwdRequired;

  /// No description provided for @changePasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get changePasswordMismatch;

  /// No description provided for @changePasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordSubmit;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get changePasswordSuccess;

  /// No description provided for @changePasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password. Check your current password.'**
  String get changePasswordFailed;

  /// No description provided for @groupIntroductionLabel.
  ///
  /// In en, this message translates to:
  /// **'Group Introduction'**
  String get groupIntroductionLabel;

  /// No description provided for @groupIntroductionHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on the group profile page'**
  String get groupIntroductionHelp;

  /// No description provided for @groupIntroductionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Group introduction updated'**
  String get groupIntroductionUpdated;

  /// No description provided for @forumRemoveMemberFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove member'**
  String get forumRemoveMemberFailed;

  /// No description provided for @forumMemberRoleFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update role'**
  String get forumMemberRoleFailed;

  /// Title for the local file cache entry in storage settings
  ///
  /// In en, this message translates to:
  /// **'File cache (offline ready)'**
  String get fileCacheTitle;

  /// No description provided for @fileCacheCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{size} · {count} files'**
  String fileCacheCountSummary(String size, int count);

  /// No description provided for @fileCacheSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'File cache settings'**
  String get fileCacheSettingsTitle;

  /// No description provided for @fileCacheLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Cache size limit'**
  String get fileCacheLimitTitle;

  /// No description provided for @fileCacheUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get fileCacheUnlimited;

  /// No description provided for @fileCacheDescription.
  ///
  /// In en, this message translates to:
  /// **'The file cache stores images, videos and other files so they can be viewed offline. You can set a size cap or turn the limit off.'**
  String get fileCacheDescription;

  /// No description provided for @fileCacheLimitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Set cache size limit'**
  String get fileCacheLimitDialogTitle;

  /// No description provided for @fileCacheLimitFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Cache size (MB)'**
  String get fileCacheLimitFieldLabel;

  /// No description provided for @fileCacheLimitFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 for no limit'**
  String get fileCacheLimitFieldHint;

  /// No description provided for @fileSaveToLocal.
  ///
  /// In en, this message translates to:
  /// **'Save to local'**
  String get fileSaveToLocal;

  /// No description provided for @fileSaveToLocalDescription.
  ///
  /// In en, this message translates to:
  /// **'Save into the downloads folder; not affected by cache cleanup'**
  String get fileSaveToLocalDescription;

  /// No description provided for @callCalling.
  ///
  /// In en, this message translates to:
  /// **'Calling…'**
  String get callCalling;

  /// No description provided for @callStartVideo.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get callStartVideo;

  /// No description provided for @callConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get callConnecting;

  /// No description provided for @callIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming video call'**
  String get callIncoming;

  /// No description provided for @callNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get callNotificationTitle;

  /// No description provided for @callNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is calling you'**
  String callNotificationBody(String name);

  /// No description provided for @callInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming video call'**
  String get callInviteTitle;

  /// No description provided for @callInviteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invites you to a video call'**
  String get callInviteSubtitle;

  /// No description provided for @callIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get callIgnore;

  /// No description provided for @callWaitingForPeer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the peer…'**
  String get callWaitingForPeer;

  /// No description provided for @callAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get callAccept;

  /// No description provided for @callDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get callDecline;

  /// No description provided for @callMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get callMute;

  /// No description provided for @callUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get callUnmute;

  /// No description provided for @callCameraOff.
  ///
  /// In en, this message translates to:
  /// **'Camera off'**
  String get callCameraOff;

  /// No description provided for @callCameraOn.
  ///
  /// In en, this message translates to:
  /// **'Camera on'**
  String get callCameraOn;

  /// No description provided for @callHangup.
  ///
  /// In en, this message translates to:
  /// **'Hang up'**
  String get callHangup;

  /// No description provided for @callClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get callClose;

  /// No description provided for @callNoActiveCall.
  ///
  /// In en, this message translates to:
  /// **'No active call'**
  String get callNoActiveCall;

  /// No description provided for @callEnded.
  ///
  /// In en, this message translates to:
  /// **'Call ended'**
  String get callEnded;

  /// No description provided for @callPeerOffline.
  ///
  /// In en, this message translates to:
  /// **'Peer is offline'**
  String get callPeerOffline;

  /// No description provided for @callPeerBusy.
  ///
  /// In en, this message translates to:
  /// **'Peer is in another call'**
  String get callPeerBusy;

  /// No description provided for @callPeerDeclined.
  ///
  /// In en, this message translates to:
  /// **'Peer declined the call'**
  String get callPeerDeclined;

  /// No description provided for @callNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No one answered'**
  String get callNoAnswer;

  /// No description provided for @callNotFriends.
  ///
  /// In en, this message translates to:
  /// **'You are not friends with this user'**
  String get callNotFriends;

  /// No description provided for @callServerLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests, please try later'**
  String get callServerLimited;

  /// No description provided for @callInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'Invalid call request'**
  String get callInvalidRequest;

  /// No description provided for @callConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get callConnectFailed;

  /// No description provided for @callMediaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera or microphone unavailable'**
  String get callMediaUnavailable;

  /// No description provided for @callCancelled.
  ///
  /// In en, this message translates to:
  /// **'Call cancelled'**
  String get callCancelled;

  /// No description provided for @callEndError.
  ///
  /// In en, this message translates to:
  /// **'Call failed'**
  String get callEndError;

  /// No description provided for @callSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get callSwitchCamera;

  /// No description provided for @callCameraListFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to read the camera list'**
  String get callCameraListFailed;

  /// No description provided for @callCameraSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch camera'**
  String get callCameraSwitchFailed;

  /// No description provided for @callCameraBusy.
  ///
  /// In en, this message translates to:
  /// **'That camera is unavailable (it may be in use by another app); the previous picture is kept'**
  String get callCameraBusy;

  /// No description provided for @callCameraNoChannel.
  ///
  /// In en, this message translates to:
  /// **'This call has no video channel (the camera was unavailable when it started). Hang up and call again.'**
  String get callCameraNoChannel;

  /// No description provided for @callNoAvailableCameras.
  ///
  /// In en, this message translates to:
  /// **'No camera available'**
  String get callNoAvailableCameras;

  /// No description provided for @callCameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera {index}'**
  String callCameraLabel(int index);

  /// No description provided for @settingsAllowMultiInstanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow multiple instances'**
  String get settingsAllowMultiInstanceTitle;

  /// No description provided for @settingsAllowMultiInstanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow running several app instances at once. The same account on the same server can still only be signed in by one instance. Takes effect after restart.'**
  String get settingsAllowMultiInstanceDesc;

  /// No description provided for @settingsCallFullScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Full-screen call page on desktop'**
  String get settingsCallFullScreenTitle;

  /// No description provided for @settingsCallFullScreenDesc.
  ///
  /// In en, this message translates to:
  /// **'Off: the call floats in a draggable, resizable panel inside the main window so you can keep chatting. On: use the full-window call page.'**
  String get settingsCallFullScreenDesc;

  /// No description provided for @loginErrorDuplicateInstance.
  ///
  /// In en, this message translates to:
  /// **'This account is already signed in on this server by another instance.'**
  String get loginErrorDuplicateInstance;

  /// No description provided for @sessionRestoreDuplicateMessage.
  ///
  /// In en, this message translates to:
  /// **'This account is already signed in on this server by another instance, so the saved session was not restored here.'**
  String get sessionRestoreDuplicateMessage;

  /// No description provided for @errorCodeAuthTokenExpired.
  ///
  /// In en, this message translates to:
  /// **'Login session has expired'**
  String get errorCodeAuthTokenExpired;

  /// No description provided for @errorCodeAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed'**
  String get errorCodeAuthFailed;

  /// No description provided for @errorCodeAuthTokenLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of active sessions reached'**
  String get errorCodeAuthTokenLimitReached;

  /// No description provided for @errorCodeAuthNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Authentication required'**
  String get errorCodeAuthNotAuthenticated;

  /// No description provided for @errorCodePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action'**
  String get errorCodePermissionDenied;

  /// No description provided for @errorCodeValidationInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'Request parameters are invalid'**
  String get errorCodeValidationInvalidRequest;

  /// No description provided for @errorCodeResourceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Requested resource was not found'**
  String get errorCodeResourceNotFound;

  /// No description provided for @errorCodeResourceUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User does not exist'**
  String get errorCodeResourceUserNotFound;

  /// No description provided for @errorCodeResourceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Resource is unavailable'**
  String get errorCodeResourceUnavailable;

  /// No description provided for @errorCodeAuthCannotRevokeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Cannot revoke the current session token'**
  String get errorCodeAuthCannotRevokeCurrent;

  /// No description provided for @errorCodePermissionNotFriends.
  ///
  /// In en, this message translates to:
  /// **'Users are not friends'**
  String get errorCodePermissionNotFriends;

  /// No description provided for @errorCodePermissionNotGroupMember.
  ///
  /// In en, this message translates to:
  /// **'User is not a member of this group'**
  String get errorCodePermissionNotGroupMember;

  /// No description provided for @errorCodeResourceGroupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group does not exist'**
  String get errorCodeResourceGroupNotFound;

  /// No description provided for @errorCodeResourceUserBanned.
  ///
  /// In en, this message translates to:
  /// **'User account is banned'**
  String get errorCodeResourceUserBanned;

  /// No description provided for @errorCodeValidationInvalidUid.
  ///
  /// In en, this message translates to:
  /// **'User ID is invalid'**
  String get errorCodeValidationInvalidUid;

  /// No description provided for @errorCodeValidationInvalidFilename.
  ///
  /// In en, this message translates to:
  /// **'Filename is invalid'**
  String get errorCodeValidationInvalidFilename;

  /// No description provided for @errorCodeValidationExtensionNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'File extension is not allowed'**
  String get errorCodeValidationExtensionNotAllowed;

  /// No description provided for @errorCodeValidationInvalidFileHash.
  ///
  /// In en, this message translates to:
  /// **'File hash is invalid'**
  String get errorCodeValidationInvalidFileHash;

  /// No description provided for @errorCodeValidationInvalidChunkParameters.
  ///
  /// In en, this message translates to:
  /// **'Chunk parameters are invalid'**
  String get errorCodeValidationInvalidChunkParameters;

  /// No description provided for @errorCodeValidationInvalidBase64.
  ///
  /// In en, this message translates to:
  /// **'Base64 data is invalid'**
  String get errorCodeValidationInvalidBase64;

  /// No description provided for @errorCodeValidationInvalidTarget.
  ///
  /// In en, this message translates to:
  /// **'Message target is invalid'**
  String get errorCodeValidationInvalidTarget;

  /// No description provided for @errorCodeValidationInvalidQuote.
  ///
  /// In en, this message translates to:
  /// **'Quoted message is invalid'**
  String get errorCodeValidationInvalidQuote;

  /// No description provided for @errorCodeValidationInvalidCallId.
  ///
  /// In en, this message translates to:
  /// **'Call ID is invalid'**
  String get errorCodeValidationInvalidCallId;

  /// No description provided for @errorCodeValidationMessageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message is too long'**
  String get errorCodeValidationMessageTooLong;

  /// No description provided for @errorCodeValidationRequestMessageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Request message is too long'**
  String get errorCodeValidationRequestMessageTooLong;

  /// No description provided for @errorCodeValidationMissingParameter.
  ///
  /// In en, this message translates to:
  /// **'A required parameter is missing'**
  String get errorCodeValidationMissingParameter;

  /// No description provided for @errorCodeFileNotOwned.
  ///
  /// In en, this message translates to:
  /// **'You do not own this file'**
  String get errorCodeFileNotOwned;

  /// No description provided for @errorCodeFileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'File is unavailable'**
  String get errorCodeFileUnavailable;

  /// No description provided for @errorCodeFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File exceeds the maximum size'**
  String get errorCodeFileTooLarge;

  /// No description provided for @errorCodeFileChunkTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Chunk exceeds the maximum size'**
  String get errorCodeFileChunkTooLarge;

  /// No description provided for @errorCodeFileStorageQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'Storage quota has been exceeded'**
  String get errorCodeFileStorageQuotaExceeded;

  /// No description provided for @errorCodeFileTooManyUploads.
  ///
  /// In en, this message translates to:
  /// **'Too many concurrent uploads'**
  String get errorCodeFileTooManyUploads;

  /// No description provided for @errorCodeFileDecodeFailed.
  ///
  /// In en, this message translates to:
  /// **'File data could not be decoded'**
  String get errorCodeFileDecodeFailed;

  /// No description provided for @errorCodeFileMissingFileId.
  ///
  /// In en, this message translates to:
  /// **'file_id is required'**
  String get errorCodeFileMissingFileId;

  /// No description provided for @errorCodeFileInvalidFileId.
  ///
  /// In en, this message translates to:
  /// **'File ID is invalid'**
  String get errorCodeFileInvalidFileId;

  /// No description provided for @errorCodeFileChunkTotalMismatch.
  ///
  /// In en, this message translates to:
  /// **'Chunk total does not match the upload'**
  String get errorCodeFileChunkTotalMismatch;

  /// No description provided for @errorCodeFileMissingChunk.
  ///
  /// In en, this message translates to:
  /// **'One or more file chunks are missing'**
  String get errorCodeFileMissingChunk;

  /// No description provided for @errorCodeFileWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'File could not be written'**
  String get errorCodeFileWriteFailed;

  /// No description provided for @errorCodeFileDirectoryCreationFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload directory could not be created'**
  String get errorCodeFileDirectoryCreationFailed;

  /// No description provided for @errorCodeFileChunkInfoFailed.
  ///
  /// In en, this message translates to:
  /// **'Chunk information could not be recorded'**
  String get errorCodeFileChunkInfoFailed;

  /// No description provided for @errorCodeFileChunkReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Chunk information could not be read'**
  String get errorCodeFileChunkReadFailed;

  /// No description provided for @errorCodeFileHashVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'File hash verification failed'**
  String get errorCodeFileHashVerificationFailed;

  /// No description provided for @errorCodeFileFinalizationFailed.
  ///
  /// In en, this message translates to:
  /// **'File upload finalization failed'**
  String get errorCodeFileFinalizationFailed;

  /// No description provided for @errorCodeFileReferenceFailed.
  ///
  /// In en, this message translates to:
  /// **'File reference could not be created'**
  String get errorCodeFileReferenceFailed;

  /// No description provided for @errorCodeFileUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'File upload failed'**
  String get errorCodeFileUploadFailed;

  /// No description provided for @errorCodeStickerUnsupportedType.
  ///
  /// In en, this message translates to:
  /// **'Sticker type is not supported'**
  String get errorCodeStickerUnsupportedType;

  /// No description provided for @errorCodeStickerTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Sticker exceeds the maximum size'**
  String get errorCodeStickerTooLarge;

  /// No description provided for @errorCodeStickerQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'Sticker storage quota has been exceeded'**
  String get errorCodeStickerQuotaExceeded;

  /// No description provided for @errorCodeMessageClientMidConflict.
  ///
  /// In en, this message translates to:
  /// **'Message client ID conflicts with existing content'**
  String get errorCodeMessageClientMidConflict;

  /// No description provided for @errorCodeMessageAlreadyRecalled.
  ///
  /// In en, this message translates to:
  /// **'Message has already been recalled'**
  String get errorCodeMessageAlreadyRecalled;

  /// No description provided for @errorCodeRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests'**
  String get errorCodeRateLimited;

  /// No description provided for @errorCodeConflict.
  ///
  /// In en, this message translates to:
  /// **'Resource conflict'**
  String get errorCodeConflict;

  /// No description provided for @errorCodeServerError.
  ///
  /// In en, this message translates to:
  /// **'Internal server error'**
  String get errorCodeServerError;

  /// No description provided for @timeAgoJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeAgoJustNow;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String timeAgoMinutes(int minutes);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String timeAgoHours(int hours);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String timeAgoDays(int days);

  /// No description provided for @timeAgoWeeks.
  ///
  /// In en, this message translates to:
  /// **'{weeks}w ago'**
  String timeAgoWeeks(int weeks);

  /// No description provided for @timeAgoMonths.
  ///
  /// In en, this message translates to:
  /// **'{months}mo ago'**
  String timeAgoMonths(int months);

  /// No description provided for @timeAgoYears.
  ///
  /// In en, this message translates to:
  /// **'{years}y ago'**
  String timeAgoYears(int years);

  /// No description provided for @suspiciousLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspicious Login Detected'**
  String get suspiciousLoginTitle;

  /// No description provided for @suspiciousLoginMessage.
  ///
  /// In en, this message translates to:
  /// **'Unusual login activity was detected on your account. If this wasn\'t you, please review your login devices immediately.'**
  String get suspiciousLoginMessage;

  /// No description provided for @suspiciousLoginDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get suspiciousLoginDevice;

  /// No description provided for @suspiciousLoginLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get suspiciousLoginLocation;

  /// No description provided for @suspiciousLoginTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get suspiciousLoginTime;

  /// No description provided for @suspiciousLoginDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get suspiciousLoginDismiss;

  /// No description provided for @suspiciousLoginReviewSessions.
  ///
  /// In en, this message translates to:
  /// **'Review Login Devices'**
  String get suspiciousLoginReviewSessions;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchTabUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get searchTabUsers;

  /// No description provided for @searchTabGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get searchTabGroups;

  /// No description provided for @searchTabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get searchTabMessages;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search users, groups or messages (U123 / G123 for exact lookup)'**
  String get searchHint;

  /// No description provided for @searchUsersTruncated.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {count} matches. Refine your keyword to narrow it down.'**
  String searchUsersTruncated(int count);

  /// No description provided for @searchStartHint.
  ///
  /// In en, this message translates to:
  /// **'Enter keywords to start searching'**
  String get searchStartHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchNoResults;

  /// No description provided for @searchInProgress.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searchInProgress;

  /// No description provided for @searchMinLengthHint.
  ///
  /// In en, this message translates to:
  /// **'Enter at least {count} characters'**
  String searchMinLengthHint(int count);

  /// No description provided for @searchGroupJoinDirect.
  ///
  /// In en, this message translates to:
  /// **'Open to join'**
  String get searchGroupJoinDirect;

  /// No description provided for @searchGroupNeedReview.
  ///
  /// In en, this message translates to:
  /// **'Approval required'**
  String get searchGroupNeedReview;

  /// No description provided for @searchGroupInviteOnly.
  ///
  /// In en, this message translates to:
  /// **'Invite only'**
  String get searchGroupInviteOnly;

  /// No description provided for @searchGroupMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String searchGroupMemberCount(int count);

  /// No description provided for @errorCodeValidationSearchKeywordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Search keyword is too short'**
  String get errorCodeValidationSearchKeywordTooShort;

  /// No description provided for @errorCodeFeatureDisabledPrivateChat.
  ///
  /// In en, this message translates to:
  /// **'Private chat is disabled on this server'**
  String get errorCodeFeatureDisabledPrivateChat;

  /// No description provided for @errorCodeFeatureDisabledGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Group chat is disabled on this server'**
  String get errorCodeFeatureDisabledGroupChat;

  /// No description provided for @errorCodeFeatureDisabledGroupCreate.
  ///
  /// In en, this message translates to:
  /// **'Creating groups is disabled on this server'**
  String get errorCodeFeatureDisabledGroupCreate;

  /// No description provided for @errorCodeFeatureDisabledFriendRequest.
  ///
  /// In en, this message translates to:
  /// **'Friend requests are disabled on this server'**
  String get errorCodeFeatureDisabledFriendRequest;

  /// No description provided for @errorCodeFeatureDisabledForum.
  ///
  /// In en, this message translates to:
  /// **'The forum is disabled on this server'**
  String get errorCodeFeatureDisabledForum;

  /// No description provided for @errorCodeFeatureDisabledSticker.
  ///
  /// In en, this message translates to:
  /// **'Stickers are disabled on this server'**
  String get errorCodeFeatureDisabledSticker;

  /// No description provided for @errorCodeFeatureDisabledAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcements are disabled on this server'**
  String get errorCodeFeatureDisabledAnnouncement;

  /// No description provided for @errorCodeFeatureDisabled.
  ///
  /// In en, this message translates to:
  /// **'This feature is disabled on this server'**
  String get errorCodeFeatureDisabled;

  /// Shown at the end of a paginated list when there are no more items
  ///
  /// In en, this message translates to:
  /// **'No more'**
  String get listNoMore;

  /// No description provided for @chatListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get chatListEmpty;

  /// No description provided for @contactListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet'**
  String get contactListEmpty;

  /// No description provided for @forumMembersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No members yet'**
  String get forumMembersEmpty;

  /// Tooltip on a failed message's status icon; tapping the icon resends it
  ///
  /// In en, this message translates to:
  /// **'Send failed, tap to retry'**
  String get messageRetrySend;

  /// Placeholder of the command palette search field
  ///
  /// In en, this message translates to:
  /// **'Search chats, pages and actions'**
  String get commandPaletteHint;

  /// No description provided for @commandPaletteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get commandPaletteEmpty;

  /// No description provided for @adminServerFieldAllowRegister.
  ///
  /// In en, this message translates to:
  /// **'Allow self-service registration'**
  String get adminServerFieldAllowRegister;

  /// No description provided for @adminServerFieldExternalAuthUrl.
  ///
  /// In en, this message translates to:
  /// **'External auth platform URL'**
  String get adminServerFieldExternalAuthUrl;

  /// No description provided for @adminServerFieldPlatformAuthEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable platform endpoints'**
  String get adminServerFieldPlatformAuthEnabled;

  /// No description provided for @adminServerFieldPlatformAuthIssuer.
  ///
  /// In en, this message translates to:
  /// **'Platform issuer'**
  String get adminServerFieldPlatformAuthIssuer;

  /// No description provided for @adminServerFieldPlatformAuthAllowIps.
  ///
  /// In en, this message translates to:
  /// **'Platform caller allowlist'**
  String get adminServerFieldPlatformAuthAllowIps;

  /// No description provided for @adminServerFieldPlatformAuthSharedToken.
  ///
  /// In en, this message translates to:
  /// **'Platform shared token'**
  String get adminServerFieldPlatformAuthSharedToken;

  /// No description provided for @adminServerExternalAuthUrlDescription.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Auth base URL, e.g. https://auth.example.com. Leave empty to disable external login.'**
  String get adminServerExternalAuthUrlDescription;

  /// No description provided for @adminServerPlatformAuthDescription.
  ///
  /// In en, this message translates to:
  /// **'When enabled, /auth/platform/* only accepts allowlisted addresses. Always set the shared token behind a reverse proxy.'**
  String get adminServerPlatformAuthDescription;

  /// No description provided for @adminServerAllowRegisterDescription.
  ///
  /// In en, this message translates to:
  /// **'When disabled, neither the external platform nor clients can register new accounts. Existing accounts are unaffected.'**
  String get adminServerAllowRegisterDescription;

  /// No description provided for @adminServerPlatformAuthTokenConfigured.
  ///
  /// In en, this message translates to:
  /// **'Configured. Leave blank to keep it unchanged.'**
  String get adminServerPlatformAuthTokenConfigured;

  /// No description provided for @adminServerPlatformAuthTokenEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not configured yet'**
  String get adminServerPlatformAuthTokenEmpty;

  /// No description provided for @adminServerPlatformAuthTokenClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the configured token'**
  String get adminServerPlatformAuthTokenClear;

  /// No description provided for @loginExternalAuth.
  ///
  /// In en, this message translates to:
  /// **'Sign in with TouchFish Auth'**
  String get loginExternalAuth;

  /// No description provided for @adminServerPlatformAuthIssuerDescription.
  ///
  /// In en, this message translates to:
  /// **'Only verifies the iss claim of platform tokens; must match the platform\'s AUTH_ISSUER exactly. The client login entry uses \"External auth platform URL\" above.'**
  String get adminServerPlatformAuthIssuerDescription;

  /// No description provided for @loginErrorExternalNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This platform account is not linked to a TouchFish account, and auto-creation is disabled on the server.'**
  String get loginErrorExternalNotLinked;

  /// No description provided for @loginErrorExternalTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'The token issued by the auth platform was rejected: check that the server trusts that platform (jwt_external_issuers).'**
  String get loginErrorExternalTokenInvalid;

  /// No description provided for @loginErrorTicketExchange.
  ///
  /// In en, this message translates to:
  /// **'Could not exchange the ticket for a login token. Please retry.'**
  String get loginErrorTicketExchange;

  /// No description provided for @loginOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get loginOr;

  /// No description provided for @permissionBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization must be disabled'**
  String get permissionBatteryTitle;

  /// No description provided for @permissionBatteryMessage.
  ///
  /// In en, this message translates to:
  /// **'To keep receiving messages reliably, TouchFish Client needs battery optimization disabled.'**
  String get permissionBatteryMessage;

  /// No description provided for @permissionBatteryDontAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get permissionBatteryDontAskAgain;

  /// No description provided for @permissionBatteryGranted.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization is off. Background messages can be received.'**
  String get permissionBatteryGranted;

  /// No description provided for @permissionBatteryStillOn.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization is still on. Some systems may delay or drop background messages. You can retry later under Settings - About.'**
  String get permissionBatteryStillOn;

  /// No description provided for @permissionGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionGuideTitle;

  /// No description provided for @permissionGuideIntro.
  ///
  /// In en, this message translates to:
  /// **'TouchFish Client asks for the permissions below only after you confirm. Each one states its purpose; enable only what you need and change it anytime under Settings - About.'**
  String get permissionGuideIntro;

  /// No description provided for @permissionGuideConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm and request'**
  String get permissionGuideConfirm;

  /// No description provided for @permissionGuideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get permissionGuideSkip;

  /// No description provided for @permissionStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission status'**
  String get permissionStatusTitle;

  /// No description provided for @permissionStatusDesc.
  ///
  /// In en, this message translates to:
  /// **'Review each permission on this device. Tap to request it or open system settings.'**
  String get permissionStatusDesc;

  /// No description provided for @permissionStatusGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get permissionStatusGranted;

  /// No description provided for @permissionStatusDenied.
  ///
  /// In en, this message translates to:
  /// **'Not granted'**
  String get permissionStatusDenied;

  /// No description provided for @permissionStatusPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied, enable in system settings'**
  String get permissionStatusPermanentlyDenied;

  /// No description provided for @permissionStatusRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted by system'**
  String get permissionStatusRestricted;

  /// No description provided for @permissionStatusNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'Not supported on this platform'**
  String get permissionStatusNotApplicable;

  /// No description provided for @permissionStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get permissionStatusUnknown;

  /// No description provided for @permissionStatusActionGrant.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get permissionStatusActionGrant;

  /// No description provided for @permissionStatusActionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get permissionStatusActionSettings;

  /// No description provided for @permissionNameNotification.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNameNotification;

  /// No description provided for @permissionReasonNotification.
  ///
  /// In en, this message translates to:
  /// **'New message alerts; in-app banners still work without it.'**
  String get permissionReasonNotification;

  /// No description provided for @permissionNameBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization'**
  String get permissionNameBattery;

  /// No description provided for @permissionReasonBattery.
  ///
  /// In en, this message translates to:
  /// **'Keeps the background connection alive for timely messages.'**
  String get permissionReasonBattery;

  /// No description provided for @permissionNameCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get permissionNameCamera;

  /// No description provided for @permissionReasonCamera.
  ///
  /// In en, this message translates to:
  /// **'Take avatars, send photos and scan QR codes.'**
  String get permissionReasonCamera;

  /// No description provided for @permissionNameMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get permissionNameMicrophone;

  /// No description provided for @permissionReasonMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Record voice messages and voice calls.'**
  String get permissionReasonMicrophone;

  /// No description provided for @permissionOnDemand.
  ///
  /// In en, this message translates to:
  /// **'Requested on use'**
  String get permissionOnDemand;

  /// No description provided for @permissionRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Permission request incomplete'**
  String get permissionRequestFailed;

  /// No description provided for @externalAuthChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to sign in'**
  String get externalAuthChannelTitle;

  /// No description provided for @externalAuthChannelInApp.
  ///
  /// In en, this message translates to:
  /// **'In-app browser'**
  String get externalAuthChannelInApp;

  /// No description provided for @externalAuthChannelInAppHint.
  ///
  /// In en, this message translates to:
  /// **'Finish signing in without leaving the app'**
  String get externalAuthChannelInAppHint;

  /// No description provided for @externalAuthChannelBrowser.
  ///
  /// In en, this message translates to:
  /// **'System browser'**
  String get externalAuthChannelBrowser;

  /// No description provided for @externalAuthChannelBrowserHint.
  ///
  /// In en, this message translates to:
  /// **'Reuses the account already signed in to your browser; Google and others block in-app sign-in'**
  String get externalAuthChannelBrowserHint;

  /// No description provided for @externalAuthChannelBrowserUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This authorization server cannot hand the result back automatically'**
  String get externalAuthChannelBrowserUnsupported;

  /// No description provided for @externalAuthManualChannel.
  ///
  /// In en, this message translates to:
  /// **'Enter ticket manually'**
  String get externalAuthManualChannel;

  /// No description provided for @externalAuthManualChannelHint.
  ///
  /// In en, this message translates to:
  /// **'Fallback when the automatic hand-back fails: copy the one-time ticket from the authorization page'**
  String get externalAuthManualChannelHint;

  /// No description provided for @externalAuthManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter ticket manually'**
  String get externalAuthManualTitle;

  /// No description provided for @externalAuthManualHint.
  ///
  /// In en, this message translates to:
  /// **'Copy the one-time ticket from the authorization page and paste it here to finish signing in.'**
  String get externalAuthManualHint;

  /// No description provided for @externalAuthManualHintWithOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap “Open authorization page” below to sign in; the page then shows a one-time ticket (authorization token). Copy it and paste it into the field below.'**
  String get externalAuthManualHintWithOpen;

  /// No description provided for @externalAuthManualFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'One-time ticket (authorization token)'**
  String get externalAuthManualFieldLabel;

  /// No description provided for @externalAuthManualPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get externalAuthManualPaste;

  /// No description provided for @externalAuthManualOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open authorization page'**
  String get externalAuthManualOpenPage;

  /// No description provided for @externalAuthManualOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the authorization page. Allow pop-ups for this site and try again.'**
  String get externalAuthManualOpenFailed;

  /// No description provided for @externalAuthManualClipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No usable ticket in the clipboard'**
  String get externalAuthManualClipboardEmpty;

  /// No description provided for @externalAuthManualConfirm.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get externalAuthManualConfirm;

  /// No description provided for @externalAuthAutoReturnFailed.
  ///
  /// In en, this message translates to:
  /// **'No automatic hand-back received. Use \"Enter ticket manually\" to continue.'**
  String get externalAuthAutoReturnFailed;

  /// No description provided for @externalAuthWaitingBrowser.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the browser to hand the ticket back…'**
  String get externalAuthWaitingBrowser;

  /// No description provided for @externalAuthCancelWait.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get externalAuthCancelWait;

  /// No description provided for @externalAuthWaitingInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Finish signing in on the new tab, then return here to continue'**
  String get externalAuthWaitingInBrowser;

  /// No description provided for @externalAuthOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the authorization page'**
  String get externalAuthOpenFailed;

  /// No description provided for @externalAuthBlockedScheme.
  ///
  /// In en, this message translates to:
  /// **'Blocked non-web navigation: {target}'**
  String externalAuthBlockedScheme(String target);

  /// No description provided for @labelColon.
  ///
  /// In en, this message translates to:
  /// **': '**
  String get labelColon;

  /// No description provided for @groupJoinRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Join request approved'**
  String get groupJoinRequestApproved;

  /// No description provided for @groupJoinRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Join request rejected'**
  String get groupJoinRequestRejected;

  /// No description provided for @groupJoinRequestAlreadyHandled.
  ///
  /// In en, this message translates to:
  /// **'This join request has already been handled by another admin'**
  String get groupJoinRequestAlreadyHandled;

  /// No description provided for @groupJoinRequestExpired.
  ///
  /// In en, this message translates to:
  /// **'This join request is no longer valid'**
  String get groupJoinRequestExpired;

  /// No description provided for @groupJoinRequestForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to handle this join request'**
  String get groupJoinRequestForbidden;

  /// No description provided for @groupJoinRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to process the join request. Please try again later'**
  String get groupJoinRequestFailed;

  /// No description provided for @forwardMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Forwarded message'**
  String get forwardMessageLabel;

  /// No description provided for @forwardedFrom.
  ///
  /// In en, this message translates to:
  /// **'Forwarded from {name}'**
  String forwardedFrom(String name);

  /// No description provided for @forwardCompositeMessage.
  ///
  /// In en, this message translates to:
  /// **'Merged forwarded message'**
  String get forwardCompositeMessage;

  /// No description provided for @forwardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Forwarded content unavailable'**
  String get forwardUnavailable;

  /// No description provided for @adminFeatureForward.
  ///
  /// In en, this message translates to:
  /// **'Forward messages'**
  String get adminFeatureForward;

  /// No description provided for @adminFeatureForwardDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow single-message and merged forwarding.'**
  String get adminFeatureForwardDescription;

  /// No description provided for @networkErrorUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the server address or network connection'**
  String get networkErrorUnreachable;

  /// No description provided for @networkErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Server connection timed out. Check your network and try again'**
  String get networkErrorTimeout;

  /// No description provided for @networkErrorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned unreadable data'**
  String get networkErrorInvalidResponse;

  /// No description provided for @fileDownloadServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the file server. Check the server address or network connection'**
  String get fileDownloadServerUnreachable;

  /// No description provided for @fileDownloadTimeout.
  ///
  /// In en, this message translates to:
  /// **'File download timed out. Check your network and try again'**
  String get fileDownloadTimeout;

  /// No description provided for @fileDownloadNotFound.
  ///
  /// In en, this message translates to:
  /// **'File does not exist or has been cleaned up'**
  String get fileDownloadNotFound;

  /// No description provided for @fileDownloadForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to download this file'**
  String get fileDownloadForbidden;

  /// No description provided for @fileDownloadHttpError.
  ///
  /// In en, this message translates to:
  /// **'Download failed (HTTP {status})'**
  String fileDownloadHttpError(int status);

  /// No description provided for @fileDownloadWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save file. Check disk space or write permissions'**
  String get fileDownloadWriteFailed;

  /// No description provided for @fileDownloadInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Invalid download URL'**
  String get fileDownloadInvalidUrl;

  /// No description provided for @messageUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This message type is not supported by the current version. Please try updating.'**
  String get messageUnsupported;

  /// No description provided for @messageUnsupportedViewRaw.
  ///
  /// In en, this message translates to:
  /// **'View raw message'**
  String get messageUnsupportedViewRaw;

  /// No description provided for @messageUnsupportedHideRaw.
  ///
  /// In en, this message translates to:
  /// **'Hide raw message'**
  String get messageUnsupportedHideRaw;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'och', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'och':
      return AppLocalizationsOch();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
