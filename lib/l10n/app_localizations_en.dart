// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TouchFish';

  @override
  String get appSubtitle => 'Modern instant messaging';

  @override
  String get welcomeStart => 'Get Started';

  @override
  String get welcomeFeatureLightweightTitle => 'Lightweight';

  @override
  String get welcomeFeatureLightweightDesc =>
      'Efficient and resource-friendly design';

  @override
  String get welcomeFeatureMultiplatformTitle => 'Multi-platform';

  @override
  String get welcomeFeatureMultiplatformDesc =>
      'Support Windows, macOS, Linux, Android and Web';

  @override
  String get welcomeFeatureLanTitle => 'No Internet';

  @override
  String get welcomeFeatureLanDesc =>
      'No Internet connection needed, works seamlessly on LAN';

  @override
  String get loginUsername => 'Username';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginLogin => 'Login';

  @override
  String get loginRegister => 'Register';

  @override
  String get loginMsgLoginNotImpl => 'Login function not implemented yet';

  @override
  String get loginMsgRegisterNotImpl => 'Register function not implemented yet';

  @override
  String get registerTitle => 'Register';

  @override
  String get registerCreateAccount => 'Create New Account';

  @override
  String get registerAccountInfo => 'Set up your account';

  @override
  String get registerEmailInfo => 'Enter your email';

  @override
  String get registerVerifyInfo => 'Enter verification code';

  @override
  String get registerUsername => 'Username';

  @override
  String get registerPassword => 'Password';

  @override
  String get registerConfirmPassword => 'Confirm Password';

  @override
  String get registerEmail => 'Email';

  @override
  String get registerVerificationCode => 'Verification Code (6 digits)';

  @override
  String get registerNextStep => 'Next';

  @override
  String get registerPreviousStep => 'Previous';

  @override
  String get registerComplete => 'Complete Registration';

  @override
  String get registerHaveAccount => 'Already have an account? Back to login';

  @override
  String get registerSuccess => 'Registration Successful!';

  @override
  String get registerSuccessMessage =>
      'Your account has been created successfully';

  @override
  String get registerBackToLogin => 'Back to Login';

  @override
  String get registerErrorUsernameRequired => 'Please enter username';

  @override
  String registerErrorUsernameMinLength(int count) {
    return 'Username must be at least $count characters';
  }

  @override
  String get registerErrorUsernameReserved => 'This username is reserved';

  @override
  String get registerErrorPasswordRequired => 'Please enter password';

  @override
  String get registerErrorConfirmPasswordRequired =>
      'Please enter password again';

  @override
  String get registerErrorPasswordMismatch => 'Passwords do not match';

  @override
  String get registerErrorVerificationCodeRequired =>
      'Please enter verification code';

  @override
  String get registerErrorVerificationCodeInvalid =>
      'Verification code must be 6 digits';

  @override
  String get loginErrorEmptyFields => 'Please enter username and password';

  @override
  String get loginErrorUserNotFound => 'User not found';

  @override
  String get loginErrorInvalidCredentials => 'Incorrect password';

  @override
  String get loginErrorNetwork => 'Network error, please try again';

  @override
  String get loginErrorServer => 'Server error, please try again later';

  @override
  String get loginErrorSessionLimit => 'Too many logged-in devices';

  @override
  String get sessionExpiredMessage =>
      'Login session expired, please sign in again';

  @override
  String get sessionEndedTitle => 'Signed out';

  @override
  String get sessionEndedRevokedMessage =>
      'This device was signed out from another device. Please sign in again.';

  @override
  String get sessionEndedReplacedMessage =>
      'The logged-in device limit was reached, so this session was replaced by a newer sign-in. Please sign in again.';

  @override
  String get sessionEndedTerminatedMessage =>
      'This device was signed out by an administrator. Please sign in again.';

  @override
  String get savedSessionRestoreConnectingTitle => 'Connecting';

  @override
  String get savedSessionRestoreConnectingMessage =>
      'Restoring your saved session and verifying your login. Please wait.';

  @override
  String get savedSessionRestoreFailedTitle => 'Unable to use saved session';

  @override
  String get savedSessionRestoreFailedMessage =>
      'This session can\'t be used on the server. Check your network connection or login credentials.';

  @override
  String get insecureStorageBannerTitle => 'Credentials are Unencrypted';

  @override
  String get insecureStorageBannerMessage =>
      'WebCrypto is not available in HTTP, credentials won\'t be securely stored';

  @override
  String get insecureStorageBannerDismiss => 'Dismiss';

  @override
  String get httpsFallbackBannerTitle =>
      'Connection Fell Back to Unencrypted HTTP';

  @override
  String get httpsFallbackBannerMessage =>
      'HTTPS was enabled, but this server could not open an encrypted connection. Your traffic is now sent over plain HTTP.';

  @override
  String get httpsFallbackBannerDismiss => 'Dismiss';

  @override
  String get sessionDevicesTitle => 'Session Devices';

  @override
  String get sessionDevicesUnsupported =>
      'This server doesn\'t support JWT authentication. Device management is unavailable.';

  @override
  String get sessionDevicesCountLabel => 'Logged in';

  @override
  String get sessionDevicesUnlimited => 'Unlimited';

  @override
  String get sessionDevicesUnknownDevice => 'Unknown device';

  @override
  String get sessionDevicesEmpty => 'No logged-in devices';

  @override
  String get sessionDevicesLoadFailed => 'Failed to load devices';

  @override
  String get sessionDevicesCurrent => 'Current device';

  @override
  String get sessionDevicesIpLabel => 'IP:';

  @override
  String get sessionDevicesIssuedAtLabel => 'Issued at';

  @override
  String get sessionDevicesExpiresAtLabel => 'Expires at';

  @override
  String get sessionDevicesRemove => 'Remove device';

  @override
  String get sessionDevicesRemoveConfirmTitle => 'Remove device?';

  @override
  String get sessionDevicesRemoveConfirmMessage =>
      'This device will be signed out immediately. Sign in again to restore access.';

  @override
  String get sessionDevicesRemoveSuccess => 'Device removed';

  @override
  String get sessionDevicesRemoveFailed =>
      'Failed to remove device, please try again';

  @override
  String get sessionDevicesRename => 'Rename';

  @override
  String get sessionDevicesRenameTitle => 'Rename device';

  @override
  String get sessionDevicesRenameLabel => 'Device name';

  @override
  String get sessionDevicesRenameHint => 'e.g. My iPhone';

  @override
  String get sessionDevicesRenameHelper =>
      'Leave empty to use the default device name';

  @override
  String get sessionDevicesRenameSuccess => 'Device renamed';

  @override
  String get sessionDevicesRenameFailed => 'Rename failed, please try again';

  @override
  String get sessionDevicesLocation => 'Location';

  @override
  String get sessionDevicesLastSeen => 'Last active';

  @override
  String get sessionDevicesTabDevices => 'Devices';

  @override
  String get sessionDevicesTabSessions => 'Sessions';

  @override
  String get sessionDevicesSessionCount => 'Sessions';

  @override
  String get sessionDevicesUnknownPlatform => 'Unknown platform';

  @override
  String get sessionDevicesPlatformIos => 'iOS';

  @override
  String get sessionDevicesPlatformAndroid => 'Android';

  @override
  String get sessionDevicesPlatformWeb => 'Web';

  @override
  String get sessionDevicesPlatformWindows => 'Windows';

  @override
  String get sessionDevicesPlatformMacos => 'macOS';

  @override
  String get sessionDevicesPlatformLinux => 'Linux';

  @override
  String get sessionDevicesRevokeAllOthers => 'Sign out all other sessions';

  @override
  String get sessionDevicesRevokeAllOthersConfirmTitle =>
      'Sign out all other sessions?';

  @override
  String get sessionDevicesRevokeAllOthersConfirmMessage =>
      'All other devices will be signed out immediately. You will stay signed in on this device.';

  @override
  String get sessionDevicesRevokeAllOthersSuccess =>
      'All other sessions signed out';

  @override
  String get sessionDevicesRevokeAllOthersFailed =>
      'Failed to sign out other sessions, please try again';

  @override
  String get sessionRestoreNetworkError =>
      'Network connection failed. Please check your network and try again.';

  @override
  String get registerErrorCaptchaRequired => 'Please enter the captcha';

  @override
  String get registerErrorCaptchaInvalid =>
      'Captcha is incorrect, please try again';

  @override
  String get registerCaptchaLoad => 'Loading captcha...';

  @override
  String get registerCaptchaCode => 'Captcha';

  @override
  String get registerCaptchaRefresh => 'Refresh';

  @override
  String get registerCaptchaVerify => 'Verify';

  @override
  String get registerCaptchaVerifyHint => 'Complete the captcha to continue.';

  @override
  String get registerCaptchaVerified => 'Captcha verified';

  @override
  String get registerErrorFailed => 'Registration failed, please try again';

  @override
  String get registerConfirmInfo => 'Confirm your registration details';

  @override
  String get registerActivateFailed =>
      'Activation failed, please check the code';

  @override
  String get registerResendCode => 'Resend activation code';

  @override
  String registerResendWait(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get registerResendRequested => 'New code requested. Check your email.';

  @override
  String get registerResendFailed =>
      'Could not request a new code. Please try again.';

  @override
  String get forumLoadFailed => 'Failed to load forums';

  @override
  String get forumPostLoadFailed => 'Failed to load posts';

  @override
  String get forumCommentFailed => 'Failed to post comment';

  @override
  String get forumPostFailed => 'Failed to publish post';

  @override
  String get userProfileNotFound => 'User not found';

  @override
  String get retry => 'Retry';

  @override
  String get videoPlaybackErrorTitle => 'Video Playback Error';

  @override
  String get videoPlaybackErrorDetails => 'Error Details:';

  @override
  String get chatMeLabel => 'Me';

  @override
  String chatUserFallback(String uid) {
    return 'User $uid';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get settingsEmpty => 'No settings';

  @override
  String get settingsCategoryAppearance => 'Appearance';

  @override
  String get settingsCategoryNotifications => 'Notifications';

  @override
  String get settingsCategoryDrafts => 'Drafts';

  @override
  String get settingsSaveChatDraftsTitle => 'Save Chat Drafts';

  @override
  String get settingsSaveChatDraftsDesc =>
      'Automatically save unsent text in each chat. Turning this off clears chat drafts for the current server and account.';

  @override
  String get settingsSaveForumDraftsTitle => 'Save Forum Drafts';

  @override
  String get settingsSaveForumDraftsDesc =>
      'Automatically save forum creation, post, comment, and attachment drafts. Turning this off clears forum drafts for the current server and account.';

  @override
  String get settingsCategoryAbout => 'About';

  @override
  String get settingsCategorySecurity => 'Security';

  @override
  String get settingsSecurityMasterPasswordTitle => 'Master Password';

  @override
  String get settingsSecurityMasterPasswordDesc =>
      'Unlock the app with a master password.';

  @override
  String get settingsSecuritySetPassword => 'Set Master Password';

  @override
  String get settingsSecurityChangePassword => 'Change Master Password';

  @override
  String get settingsSecurityCurrentPassword => 'Current Master Password';

  @override
  String get settingsSecurityConfirmPassword => 'Confirm Master Password';

  @override
  String get settingsSecurityPasswordTooShort =>
      'Master password must be at least 4 characters';

  @override
  String get settingsSecurityPasswordMismatch =>
      'The two passwords do not match';

  @override
  String get settingsSecurityPasswordSet => 'Master password set';

  @override
  String get settingsSecurityPasswordChanged => 'Master password changed';

  @override
  String get settingsSecurityPasswordDisabled => 'Master password disabled';

  @override
  String get settingsSecurityPasswordIncorrect => 'Incorrect master password';

  @override
  String get settingsSecurityDisablePassword => 'Disable Master Password';

  @override
  String get settingsSecurityDisablePasswordConfirm =>
      'Disable the master password? This also disables biometric unlock and the app will no longer be locked.';

  @override
  String get settingsSecurityBiometricTitle => 'Biometric Unlock';

  @override
  String get settingsSecurityBiometricDesc =>
      'Unlock the app with fingerprint or face on supported devices';

  @override
  String get settingsSecurityBiometricUnavailable =>
      'Biometrics are unavailable on this device';

  @override
  String get settingsSecurityBiometricCancelled =>
      'Biometric authentication was cancelled';

  @override
  String get settingsSecurityBiometricFailed =>
      'Failed to enable biometric unlock';

  @override
  String get settingsSecurityLockNowTitle => 'Lock Now';

  @override
  String get settingsSecurityLockNowDesc =>
      'Lock the app immediately; a master password or biometrics is required to unlock';

  @override
  String get settingsShowOnLockScreenTitle => 'Show Above Lock Screen';

  @override
  String get settingsShowOnLockScreenDesc =>
      'When enabled the app can appear above the Android lock screen, letting you view and use content without unlocking (some systems may restrict typing or secure actions)';

  @override
  String get settingsBuiltInKeyboardTitle => 'Use Built-in Soft Keyboard';

  @override
  String get settingsBuiltInKeyboardDesc =>
      'Use the built-in soft keyboard provided by TouchFish-Client to type. English input only';

  @override
  String get settingsBuiltInKeyboardNever => 'Never';

  @override
  String get settingsBuiltInKeyboardLock => 'Only when locked';

  @override
  String get settingsBuiltInKeyboardAlways => 'Always';

  @override
  String get settingsLinkOpenModeTitle => 'Open Links In';

  @override
  String get settingsLinkOpenModeDesc =>
      'Choose how links are opened on Android: in the built-in browser or in an external browser';

  @override
  String get settingsLinkOpenModeInapp => 'Built-in browser';

  @override
  String get settingsLinkOpenModeExternal => 'External browser';

  @override
  String get settingsBrowserSearchEngineTitle => 'Search Engine';

  @override
  String get settingsBrowserSearchEngineDesc =>
      'Search engine used when typing a search term in the browser address bar';

  @override
  String get settingsBrowserSearchEngineBing => 'Bing';

  @override
  String get settingsBrowserSearchEngineDuckduckgo => 'DuckDuckGo';

  @override
  String get settingsBrowserSearchEngineBaidu => 'Baidu';

  @override
  String get browserNewTab => 'New Tab';

  @override
  String get browserNoTabs => 'All tabs are closed';

  @override
  String get browserCloseTab => 'Close Tab';

  @override
  String get browserAddressHint => 'Type a URL or search the web';

  @override
  String get browserGo => 'Go';

  @override
  String get browserBack => 'Back';

  @override
  String get browserForward => 'Forward';

  @override
  String get browserRefresh => 'Refresh';

  @override
  String get browserStop => 'Stop';

  @override
  String get browserOpenInExternal => 'Open in external browser';

  @override
  String get browserOpenInNewTab => 'Open in new tab';

  @override
  String get browserCopyLink => 'Copy link';

  @override
  String get browserCopied => 'Link copied';

  @override
  String get browserOpenFailed => 'No app found to open this link';

  @override
  String get browserFindOnPage => 'Find on page';

  @override
  String get browserFindHint => 'Find on page';

  @override
  String get browserNoResults => 'No results';

  @override
  String get browserShare => 'Share';

  @override
  String get browserLoadingFailed => 'Failed to load page';

  @override
  String get browserErrorDetails => 'Error details';

  @override
  String get browserRetry => 'Retry';

  @override
  String get browserTabLimitReached => 'Too many tabs open. Close a tab first';

  @override
  String get browserRememberDomainTitle => 'Open in external browser?';

  @override
  String browserRememberDomainMessage(Object domain) {
    return 'Always open $domain links in the external browser and add it to the trusted domains?';
  }

  @override
  String get browserOpenAnyway => 'Open anyway';

  @override
  String get browserDownloadTitle => 'Download';

  @override
  String get browserDownloadMessage =>
      'This link downloads a file. Open it in the external browser to download?';

  @override
  String get browserDownloadOpen => 'Open in browser';

  @override
  String get browserAddBookmark => 'Add bookmark';

  @override
  String get browserRemoveBookmark => 'Remove bookmark';

  @override
  String get browserBookmarkAdded => 'Bookmark added';

  @override
  String get browserBookmarkRemoved => 'Bookmark removed';

  @override
  String get browserBookmarks => 'Bookmarks';

  @override
  String get browserBookmarksEmpty => 'No bookmarks yet';

  @override
  String get browserHistory => 'History';

  @override
  String get browserHistoryEmpty => 'No history yet';

  @override
  String get browserHistoryClear => 'Clear history';

  @override
  String get browserExitBrowser => 'Exit browser';

  @override
  String get browserClearDataTitle => 'Clear browsing data';

  @override
  String get browserClearDataDesc =>
      'Choose a time range and the data types to clear';

  @override
  String get browserClearDataRangeHour => 'Last hour';

  @override
  String get browserClearDataRangeDay => 'Last 24 hours';

  @override
  String get browserClearDataRangeWeek => 'Last 7 days';

  @override
  String get browserClearDataRangeAll => 'All time';

  @override
  String get browserClearDataTypeHistory => 'Browsing history';

  @override
  String get browserClearDataTypeCookies => 'Cookies and site data';

  @override
  String get browserClearDataTypeCache => 'Cached files';

  @override
  String get browserClearDataCookiesWarning =>
      'Clearing cookies will sign you out of some websites';

  @override
  String get browserClearDataConfirm => 'Clear';

  @override
  String get browserClearDataDone => 'Browsing data cleared';

  @override
  String get browserHistorySearchHint => 'Search history';

  @override
  String get browserBookmarksSearchHint => 'Search bookmarks';

  @override
  String get browserNoSearchResults => 'No results found';

  @override
  String get browserDeleteEntry => 'Delete';

  @override
  String get browserHistoryToday => 'Today';

  @override
  String get browserHistoryYesterday => 'Yesterday';

  @override
  String get browserNewTabRecent => 'Recent';

  @override
  String get browserNewTabOpenBookmarks => 'Bookmarks';

  @override
  String get browserNewTabOpenHistory => 'History';

  @override
  String get browserNewTabSearchPlaceholder => 'Search or enter address';

  @override
  String get settingsBrowserUserAgentTitle => 'Custom User-Agent';

  @override
  String get settingsBrowserUserAgentDesc =>
      'Leave empty for default. Enter a custom User-Agent (e.g. a desktop Chrome one)';

  @override
  String get settingsBrowserUserAgentHint => 'Custom User-Agent string';

  @override
  String get settingsBrowserUserAgentDefault => 'Default (automatic)';

  @override
  String get settingsBrowserMixedContentTitle => 'Mixed Content';

  @override
  String get settingsBrowserMixedContentDesc =>
      'Allow secure pages to load insecure (http) resources inside the built-in browser';

  @override
  String get settingsBrowserMixedContentBlock => 'Block (default)';

  @override
  String get settingsBrowserMixedContentAllow => 'Allow';

  @override
  String get settingsBrowserSearchEnginePrivacy => 'Privacy Policy';

  @override
  String get settingsLaunchBrowserTitle => 'Open Built-in Browser';

  @override
  String get settingsLaunchBrowserDesc =>
      'Open the built-in browser page for testing';

  @override
  String get browserImageMenuDownload => 'Download image';

  @override
  String get browserDownloading => 'Downloading image…';

  @override
  String get browserDownloadFailed => 'Failed to download image';

  @override
  String get browserRendererGoneTitle => 'Page crashed';

  @override
  String get browserRendererGoneMessage =>
      'The page\'s render process has crashed. Reload the page or close this tab.';

  @override
  String get browserCancelAlwaysExternalTitle => 'Stop opening externally?';

  @override
  String browserCancelAlwaysExternalMessage(Object domain) {
    return '$domain links are currently always opened in the external browser. Stop opening this domain in the external browser?';
  }

  @override
  String browserAlwaysExternalEnabled(Object domain) {
    return '$domain will always open in the external browser';
  }

  @override
  String browserAlwaysExternalDisabled(Object domain) {
    return '$domain links will no longer be forced to open in the external browser';
  }

  @override
  String get lockTitle => 'TouchFish is locked';

  @override
  String get lockSubtitle => 'Enter your master password to unlock';

  @override
  String get lockPasswordLabel => 'Master Password';

  @override
  String get lockPasswordRequired => 'Please enter your master password';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockBiometricAction => 'Unlock with biometrics';

  @override
  String get lockErrorInvalidPassword => 'Incorrect master password';

  @override
  String get lockErrorBiometricUnavailable =>
      'Biometrics are unavailable on this device';

  @override
  String get lockErrorBiometricCancelled =>
      'Biometric authentication was cancelled';

  @override
  String get lockErrorBiometricNotEnabled => 'Biometric unlock is not enabled';

  @override
  String get lockErrorUnknown => 'Unlock failed, please try again';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageDesc => 'Language of the application';

  @override
  String get settingsLanguageSystem => 'System Default';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageCc => '文言（華夏）';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeDesc => 'Appearance theme of the application';

  @override
  String get settingsThemeSystem => 'System Default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeColorTitle => 'Theme Color';

  @override
  String get settingsThemeColorDesc => 'Primary color used in the application';

  @override
  String get settingsColorDefault => 'Default';

  @override
  String get settingsColorRed => 'Red';

  @override
  String get settingsColorGreen => 'Green';

  @override
  String get settingsColorPurple => 'Purple';

  @override
  String get settingsColorOrange => 'Orange';

  @override
  String get settingsColorCustom => 'Custom';

  @override
  String get settingsCardOpacityTitle => 'Card Opacity';

  @override
  String get settingsCardOpacityDesc =>
      'Adjust the opacity of card backgrounds';

  @override
  String get settingsWindowOpacityTitle => 'Window Transparency';

  @override
  String get settingsWindowOpacityDesc =>
      'Adjust the transparency of the application window (desktop only)';

  @override
  String get settingsBackgroundImageTitle => 'Background Image';

  @override
  String get settingsBackgroundImageDesc =>
      'Select the application background image';

  @override
  String get settingsBackgroundImageSelect => 'Select Background Image';

  @override
  String get settingsBackgroundImageClear => 'Clear Background Image';

  @override
  String get settingsBackgroundImageGenColor =>
      'Generate Theme from Background';

  @override
  String get settingsBackgroundImageGenColorDesc =>
      'Extract dominant color from background as theme color';

  @override
  String get settingsBackgroundImageSelectSuccess =>
      'Background image selected';

  @override
  String get settingsBackgroundImageClearSuccess => 'Background image cleared';

  @override
  String get settingsBackgroundImageGenColorSuccess =>
      'Theme colors extracted from background';

  @override
  String get settingsBackgroundImageGenColorError =>
      'Failed to extract colors from this image. Try another picture.';

  @override
  String get settingsBackgroundBlurTitle => 'Image blur';

  @override
  String get settingsBackgroundScaleTitle => 'Edge scale';

  @override
  String get settingsBackgroundDimTitle => 'Overlay dimming';

  @override
  String get settingsCustomThemeTitle => 'Custom Theme Colors';

  @override
  String get settingsCustomThemeDesc =>
      'Customize various theme colors of the application';

  @override
  String get settingsCustomThemeSeedColor => 'Seed Color';

  @override
  String get settingsCustomThemePrimary => 'Primary Color';

  @override
  String get settingsCustomThemeSecondary => 'Secondary Color';

  @override
  String get settingsCustomThemeTertiary => 'Tertiary Color';

  @override
  String get settingsCustomThemeSurface => 'Surface Color';

  @override
  String get settingsCustomThemeBackground => 'Background Color';

  @override
  String get settingsCustomThemeError => 'Error Color';

  @override
  String get settingsCustomThemeReset => 'Reset Custom Colors';

  @override
  String get settingsCustomThemeResetConfirm =>
      'Are you sure you want to reset all custom colors?';

  @override
  String get settingsFontFamilyTitle => 'Font';

  @override
  String get settingsFontFamilyDesc => 'Application font family';

  @override
  String get settingsFontHarmonyOS =>
      'HarmonyOS Sans SC (Default, Recommended)';

  @override
  String get settingsFontSystem => 'System Default';

  @override
  String get settingsFontCustomOption => 'Custom';

  @override
  String get settingsCustomFontTitle => 'Custom font';

  @override
  String get settingsCustomFontDesc =>
      'Enter the name of the system font to use';

  @override
  String get settingsCustomFontHint => 'e.g. Segoe UI';

  @override
  String get settingsSendModeTitle => 'Send Mode';

  @override
  String get settingsSendModeDesc => 'Keyboard shortcut for sending messages';

  @override
  String get settingsSendModeEnter => 'Press Enter to send';

  @override
  String get settingsSendModeCtrlEnter => 'Press Ctrl+Enter to send';

  @override
  String get settingsEnableMarkdownTitle => 'Render formatted text';

  @override
  String get settingsEnableMarkdownDesc =>
      'Render Markdown and LaTeX formatted text';

  @override
  String get settingsChatVoiceButtonTitle => 'Voice button in input bar';

  @override
  String get settingsChatVoiceButtonDesc =>
      'Show the microphone button in the message input bar (voice mode is always available from the special tab)';

  @override
  String get settingsMessageDisplayStyleTitle => 'Message Display Style';

  @override
  String get settingsMessageDisplayStyleDesc =>
      'Choose the message list display style';

  @override
  String get settingsMessageDisplayStyleBubble => 'Bubble';

  @override
  String get settingsMessageDisplayStyleCompact => 'Compact(TF-style)';

  @override
  String get settingsMessageDisplayStyleColumn => 'Column (TF-style+)';

  @override
  String get settingsCloseToTrayTitle => 'Minimize to Tray on Close';

  @override
  String get settingsCloseToTrayDesc =>
      'Keep running in the background when the window is closed instead of quitting (desktop only)';

  @override
  String get trayShowApp => 'Open TouchFish';

  @override
  String get trayHideWindow => 'Hide Window';

  @override
  String get trayQuit => 'Quit';

  @override
  String get trayLock => 'Lock';

  @override
  String get trayTooltip => 'TouchFish Client';

  @override
  String get titleBarMinimize => 'Minimize';

  @override
  String get titleBarMaximize => 'Maximize';

  @override
  String get titleBarRestore => 'Restore';

  @override
  String get titleBarClose => 'Close';

  @override
  String get imageZoomIn => 'Zoom in';

  @override
  String get imageZoomOut => 'Zoom out';

  @override
  String get imageRotateLeft => 'Rotate left';

  @override
  String get imageRotateRight => 'Rotate right';

  @override
  String get imageExif => 'View EXIF info';

  @override
  String get imageViewOriginal => 'View original';

  @override
  String get imageViewThumbnail => 'View thumbnail';

  @override
  String get imageThumbnailHint =>
      'You are viewing a compressed image. Tap HD below to view the original.';

  @override
  String get imageFileInfo => 'File info';

  @override
  String get imageQualityThumbnail => 'Thumbnail';

  @override
  String get imageQualityOriginal => 'Original';

  @override
  String get imageInfoFileName => 'File name';

  @override
  String get imageInfoFileSize => 'File size';

  @override
  String get imageInfoResolution => 'Resolution';

  @override
  String get imageInfoFileType => 'File type';

  @override
  String get imageInfoQuality => 'Display quality';

  @override
  String get imageInfoFileHash => 'File hash';

  @override
  String get imageInfoMessageId => 'Message ID';

  @override
  String get imageInfoCopied => 'Copied to clipboard';

  @override
  String get chatSelectPlaceholder => 'Select a chat to start talking';

  @override
  String get forumSelectPlaceholder => 'Select a forum to view it';

  @override
  String get forumSelectPostPlaceholder => 'Select a post to read it';

  @override
  String get forumPostFullScreen => 'View full screen';

  @override
  String get forumPostRestoreSplitView => 'Restore split view';

  @override
  String get forumSplitDragHandle => 'Drag to resize panels';

  @override
  String get settingsSystemNotificationsTitle => 'System Notifications';

  @override
  String get settingsSystemNotificationsDesc =>
      'Use system notifications for messages';

  @override
  String get settingsNotificationLevelTitle => 'Notification Level';

  @override
  String get settingsNotificationLevelDesc =>
      'Choose how banner notifications are displayed. Notification list is unaffected';

  @override
  String get settingsNotificationLevelMinimal => 'Level 1: Summary only';

  @override
  String get settingsNotificationLevelPerSender =>
      'Level 2: Per sender (default)';

  @override
  String get settingsNotificationLevelFull => 'Level 3: Show all';

  @override
  String notificationLevelSummary(int contacts, int messages) {
    return '$contacts contacts sent $messages messages';
  }

  @override
  String get notificationReplyAction => 'Reply';

  @override
  String get notificationReplyInputHint => 'Type your reply';

  @override
  String get notificationSummaryTitle => 'TouchFish Messages';

  @override
  String get notificationSummarySubtitle => 'New chat messages';

  @override
  String get notificationChannelName => 'TouchFish notifications';

  @override
  String get notificationChannelDesc => 'Messages and activity from TouchFish';

  @override
  String get notificationOpenAction => 'Open notification';

  @override
  String get settingsInAppNotificationsTitle => 'In-App Notifications';

  @override
  String get settingsInAppNotificationsDesc =>
      'Show notifications within the application';

  @override
  String get settingsNotificationSoundTitle => 'Notification Sound';

  @override
  String get settingsNotificationSoundDesc =>
      'Play sound for in-app notifications';

  @override
  String get settingsChatNotificationsTitle => 'Chat Notifications';

  @override
  String get settingsChatNotificationsDesc =>
      'Configure notification settings for private and group chats';

  @override
  String get settingsPrivateChatTitle => 'Private Chat Notifications';

  @override
  String get settingsGroupChatTitle => 'Group Chat Notifications';

  @override
  String get settingsAboutAppTitle => 'About Application';

  @override
  String get serverTitle => 'Server';

  @override
  String get serverAdd => 'Add Server';

  @override
  String get serverEdit => 'Edit Server';

  @override
  String get serverDelete => 'Delete Server';

  @override
  String get serverSelect => 'Select Server';

  @override
  String get serverUrlLabel => 'Server URL';

  @override
  String get serverUrlHint => 'e.g., touchfish.xin';

  @override
  String get serverCannotDeleteLast => 'Cannot delete the last server';

  @override
  String get serverInvalidUrl => 'Invalid server URL';

  @override
  String get serverAddServer => 'Add';

  @override
  String get serverCancel => 'Cancel';

  @override
  String get serverDisplayName => 'Display Name';

  @override
  String get serverDisplayNameHint => 'e.g., TOUCHFISH Server';

  @override
  String get serverAddress => 'Server Address';

  @override
  String get serverAddressHint => 'e.g., touchfish.xin';

  @override
  String get serverApiPort => 'API Port';

  @override
  String get serverApiPortHint => 'e.g., 8080';

  @override
  String get serverTcpPort => 'TCP Port';

  @override
  String get serverTcpPortHint => 'e.g., 9090';

  @override
  String get serverErrorInvalidAddress => 'Invalid address';

  @override
  String get serverErrorInvalidPort =>
      'Port must be an integer between 0 and 65535';

  @override
  String get serverErrorDuplicatePort => 'Ports cannot be the same';

  @override
  String get serverUseHttps => 'HTTPS';

  @override
  String get serverUseHttpsOn =>
      'Try encrypted connection (falls back to HTTP)';

  @override
  String get serverUseHttpsOff => 'Use unencrypted connection';

  @override
  String get serverSave => 'Save';

  @override
  String get serverTryWss => 'WSS';

  @override
  String get serverTryWssOn => 'Try secure WebSocket (falls back to WS)';

  @override
  String get serverTryWssOff => 'Use unencrypted WebSocket';

  @override
  String get serverAutoDetectTcpPort => 'Auto-detect TCP Port';

  @override
  String get serverAutoDetectTcpPortDesc =>
      'Fetch the TCP port from the server automatically';

  @override
  String get navChat => 'Chat';

  @override
  String get navAnnouncement => 'Announce';

  @override
  String get navForum => 'Forum';

  @override
  String get navAccount => 'Account';

  @override
  String get navAdmin => 'Admin';

  @override
  String get adminTitle => 'Administrator';

  @override
  String get adminDescription => 'Manage TouchFish server';

  @override
  String get adminAccessDenied => 'You do not have administrator access.';

  @override
  String get adminRootOnly =>
      'Only the root account can manage server settings.';

  @override
  String get adminDefaultAssets => 'Default Images';

  @override
  String get adminDefaultAssetsDescription =>
      'Upload the logo and default avatars used by the server.';

  @override
  String get adminDefaultAssetsLoadFailed => 'Failed to load default images';

  @override
  String get adminDefaultAssetChangeAction => 'Upload PNG';

  @override
  String get adminDefaultAssetPngHint =>
      'Only PNG files are accepted by the server.';

  @override
  String get adminDefaultAssetPreviewUnavailable => 'Preview unavailable';

  @override
  String get adminDefaultAssetLogo => 'Server Logo';

  @override
  String get adminDefaultAssetLogoDescription =>
      'Shown in the app header and server branding surfaces.';

  @override
  String get adminDefaultAssetForum => 'Default Forum Image';

  @override
  String get adminDefaultAssetForumDescription =>
      'Used when a forum has no custom image.';

  @override
  String get adminDefaultAssetUser => 'Default User Avatar';

  @override
  String get adminDefaultAssetUserDescription =>
      'Used when a user has not uploaded an avatar.';

  @override
  String get adminDefaultAssetGroup => 'Default Group Avatar';

  @override
  String get adminDefaultAssetGroupDescription =>
      'Used when a group has no custom avatar.';

  @override
  String adminDefaultAssetUploadSuccess(String assetName) {
    return 'Updated $assetName.';
  }

  @override
  String adminDefaultAssetUploadFailed(String assetName) {
    return 'Failed to update $assetName.';
  }

  @override
  String get adminServerSettings => 'Server Settings';

  @override
  String get adminServerSettingsDescription =>
      'Update the server name, registration captcha, and key limits.';

  @override
  String get adminServerSettingsLoadFailed => 'Failed to load server settings';

  @override
  String get adminServerSettingsSaveSuccess => 'Server settings updated';

  @override
  String get adminServerSettingsSaveFailed =>
      'Failed to update server settings';

  @override
  String get adminServerSettingsInvalidInput =>
      'Please check the server settings form and try again.';

  @override
  String get adminServerSettingsCaptchaDescription =>
      'Require a captcha image during registration.';

  @override
  String get adminServerReadOnlyDescription =>
      'These values are returned by the server and cannot be edited here.';

  @override
  String get adminServerFieldServerName => 'Server Name';

  @override
  String get adminServerFieldCaptcha => 'Registration Captcha';

  @override
  String get adminServerFieldFileLastTime => 'File Retention Time (hours)';

  @override
  String get adminServerFileLastTimeDescription => 'Must be 0 or greater.';

  @override
  String get adminServerFieldGroupsLimit => 'Group Limit';

  @override
  String get adminServerFieldSingleGroupMaxPeople => 'Single Group Max Members';

  @override
  String get adminServerFieldDefaultJoinTargets => 'Default Friends and Groups';

  @override
  String get adminServerFieldDefaultJoinTargetsDescription =>
      'New users automatically become friends with U targets and join G targets. Separate multiple values with spaces, commas, or new lines, for example: U1 U2 G1.';

  @override
  String get adminServerFieldMaxFileSize => 'Max File Size';

  @override
  String get adminServerFieldMaxMessageLength => 'Max Message Length';

  @override
  String get adminServerFieldMaxMessageLengthDescription =>
      'Maximum characters per message (minimum 1).';

  @override
  String get adminServerSectionGeneral => 'General';

  @override
  String get adminServerSectionMessages => 'Messages';

  @override
  String get adminServerSectionFiles => 'Files';

  @override
  String get adminServerSectionGroups => 'Groups';

  @override
  String get adminServerSectionStickers => 'Stickers';

  @override
  String get adminServerSectionFeatures => 'Feature Toggles';

  @override
  String get adminFeaturePrivateChat => 'Private chat';

  @override
  String get adminFeaturePrivateChatDescription =>
      'Allow users to send one-to-one messages.';

  @override
  String get adminFeatureGroupChat => 'Group chat';

  @override
  String get adminFeatureGroupChatDescription =>
      'Allow sending messages in groups, and joining or inviting to groups.';

  @override
  String get adminFeatureGroupCreate => 'Create groups';

  @override
  String get adminFeatureGroupCreateDescription =>
      'Allow users to create new groups.';

  @override
  String get adminFeatureFriendRequest => 'Friend requests';

  @override
  String get adminFeatureFriendRequestDescription =>
      'Allow sending friend requests and adding friends.';

  @override
  String get adminFeatureReadReceipt => 'Read receipts';

  @override
  String get adminFeatureReadReceiptDescription =>
      'Send private-chat read receipts and let clients query read status.';

  @override
  String get adminFeatureForum => 'Forum';

  @override
  String get adminFeatureForumDescription => 'Enable the forum feature.';

  @override
  String get adminFeatureSticker => 'Stickers';

  @override
  String get adminFeatureStickerDescription =>
      'Enable sticker packs and the sticker picker.';

  @override
  String get adminFeatureAnnouncement => 'Announcements';

  @override
  String get adminFeatureAnnouncementDescription =>
      'Enable server announcements.';

  @override
  String get adminFeaturePresence => 'Online presence';

  @override
  String get adminFeaturePresenceDescription =>
      'Let friends see each other\'s online status and receive online / offline events.';

  @override
  String get adminFeatureGroupJoin => 'Join groups';

  @override
  String get adminFeatureGroupJoinDescription =>
      'Allow applying to groups and inviting others. Turn off to keep existing groups read-only for newcomers.';

  @override
  String get adminFeatureGroupManage => 'Group management';

  @override
  String get adminFeatureGroupManageDescription =>
      'Allow changing group settings, admins, pinned messages, essentials, kicking members, transferring and deleting groups.';

  @override
  String get adminFeatureEditMessage => 'Edit messages';

  @override
  String get adminFeatureEditMessageDescription =>
      'Allow senders to edit their own messages after sending.';

  @override
  String get adminFeatureRecallMessage => 'Recall messages';

  @override
  String get adminFeatureRecallMessageDescription =>
      'Allow senders to recall messages, and others to view the original.';

  @override
  String get adminFeatureFriendBlock => 'Block users';

  @override
  String get adminFeatureFriendBlockDescription =>
      'Allow blocking and unblocking users, and viewing the block list.';

  @override
  String get adminFeatureForumCreate => 'Create forums';

  @override
  String get adminFeatureForumCreateDescription =>
      'Allow users to create new forum sections.';

  @override
  String get adminFeatureForumPost => 'Publish posts';

  @override
  String get adminFeatureForumPostDescription =>
      'Allow publishing posts in forums. Turn off to keep forums read-only.';

  @override
  String get adminFeatureForumComment => 'Comment on posts';

  @override
  String get adminFeatureForumCommentDescription =>
      'Allow commenting on forum posts.';

  @override
  String get adminFeatureForumModerate => 'Forum moderation';

  @override
  String get adminFeatureForumModerateDescription =>
      'Allow removing posts/comments, pinning, reviewing new forums and managing forum members.';

  @override
  String get adminFeatureStickerCreate => 'Manage sticker packs';

  @override
  String get adminFeatureStickerCreateDescription =>
      'Allow creating, renaming, deleting and reordering sticker packs and stickers.';

  @override
  String get adminFeatureStickerUpload => 'Upload sticker images';

  @override
  String get adminFeatureStickerUploadDescription =>
      'Allow uploading sticker images to the server. Turn off when storage is provided elsewhere.';

  @override
  String get adminFeatureTicketReport => 'Report tickets';

  @override
  String get adminFeatureTicketReportDescription =>
      'Allow users to file report tickets.';

  @override
  String get adminFeatureTicketConsult => 'Consult tickets';

  @override
  String get adminFeatureTicketConsultDescription =>
      'Allow users to file consultation tickets.';

  @override
  String get adminFeatureTicketAppeal => 'Appeal tickets';

  @override
  String get adminFeatureTicketAppealDescription =>
      'Allow users to file appeal tickets. Keep this on if punishments can be issued.';

  @override
  String get adminFeatureFilesUpload => 'File uploads';

  @override
  String get adminFeatureFilesUploadDescription =>
      'Allow uploading files and attachments in chats.';

  @override
  String get adminFeatureFilesAvatar => 'Avatar uploads';

  @override
  String get adminFeatureFilesAvatarDescription =>
      'Allow uploading user, group, forum avatars and the site logo.';

  @override
  String get adminFeatureSearchMessage => 'Message search';

  @override
  String get adminFeatureSearchMessageDescription =>
      'Allow searching message history.';

  @override
  String get adminFeatureSearchUser => 'User search';

  @override
  String get adminFeatureSearchUserDescription =>
      'Allow searching users by name.';

  @override
  String get adminFeatureSearchGroup => 'Group search';

  @override
  String get adminFeatureSearchGroupDescription =>
      'Allow searching public groups.';

  @override
  String get adminServerFieldMaxStickerPacks => 'Sticker packs per user';

  @override
  String get adminServerFieldMaxStickersPerPack => 'Stickers per pack';

  @override
  String get adminServerFieldMaxStickerSize =>
      'Max sticker size (bytes, -1 unlimited)';

  @override
  String get adminServerFieldDailyStickerPackLimit =>
      'Daily pack creation limit';

  @override
  String get adminServerFieldApiPort => 'API Port';

  @override
  String get adminServerFieldTcpPort => 'TCP Port';

  @override
  String get adminServerFieldEmailActivation => 'Email Activation';

  @override
  String get adminServerFieldVerifyEmail => 'Verification Email';

  @override
  String get adminServerUnlimitedHint => 'Use -1 for unlimited.';

  @override
  String get adminServerSectionAdvanced => 'Advanced Configuration';

  @override
  String get adminServerSectionLimits => 'Limits & Storage';

  @override
  String get adminServerLimitsDescription =>
      'Name/username/password length limits, content lengths, storage quotas, and rate limits.';

  @override
  String get adminServerSectionEmailService => 'Email Verification Service';

  @override
  String get adminServerEmailDescription =>
      'When enabled, new users must provide an email and activate their account with a verification code.';

  @override
  String get adminServerEmailEnableDescription =>
      'Send a verification code to the user\'s email during registration.';

  @override
  String get adminServerFieldSmtpHost => 'SMTP Server Address';

  @override
  String get adminServerSmtpHostDescription =>
      'Leave empty to auto-detect from the email domain.';

  @override
  String get adminServerFieldSmtpPort => 'SMTP Port';

  @override
  String get adminServerFieldSmtpUseSsl => 'Use Direct SSL';

  @override
  String get adminServerSmtpUseSslDescription =>
      'On = direct SSL (default 465), off = STARTTLS (default 587).';

  @override
  String get adminServerFieldEmailPassword => 'Email Password or App Password';

  @override
  String get adminServerSectionReverseProxy => 'Reverse Proxy';

  @override
  String get adminServerReverseProxyDescription =>
      'Enable when the server runs behind a reverse proxy (e.g. Nginx) so client IPs and HTTPS are detected correctly.';

  @override
  String get adminServerFieldReverseProxy => 'Enable Reverse Proxy';

  @override
  String get adminServerFieldProxyCount => 'Trusted Proxy Count';

  @override
  String get adminServerSectionAuth => 'Authentication & Tokens';

  @override
  String get adminServerAuthDescription => 'Controls how clients authenticate.';

  @override
  String get adminServerFieldJwtExpires => 'JWT Expiry (seconds)';

  @override
  String get adminServerJwtExpiresDescription =>
      'Default 604800 (7 days), minimum 60.';

  @override
  String get adminServerFieldJwtMaxPerUser => 'Max Tokens per User';

  @override
  String get adminServerJwtMaxPerUserDescription => '0 or -1 means unlimited.';

  @override
  String get adminServerEmailPasswordRequired =>
      'Enabling email verification requires a verification email and an email password.';

  @override
  String get adminServerFieldCaptchaProvider => 'Captcha Provider';

  @override
  String get adminServerCaptchaProviderDescription =>
      'image uses the built-in image captcha; turnstile / hcaptcha / recaptcha use a third-party service.';

  @override
  String get adminServerFieldCaptchaSiteKey => 'Captcha Site Key';

  @override
  String get adminServerFieldCaptchaSecret => 'Captcha Secret';

  @override
  String get adminServerCaptchaSecretHint =>
      'Leave empty to keep the current secret.';

  @override
  String get adminServerCaptchaSaveSuccess => 'Captcha settings updated';

  @override
  String get adminServerCaptchaSaveFailed =>
      'Failed to update captcha settings';

  @override
  String get adminServerFieldRateLimits => 'Rate Limits (JSON)';

  @override
  String get adminServerRateLimitsDescription =>
      'Per-endpoint request limits in JSON, mapping each endpoint to requests and range. Leave empty to clear all limits.';

  @override
  String get adminServerRateLimitsInvalid => 'Rate limits must be valid JSON';

  @override
  String get adminServerRateLimitsSaveSuccess => 'Rate limits updated';

  @override
  String get adminServerRateLimitsSaveFailed => 'Failed to update rate limits';

  @override
  String get adminServerFieldMinGroupNameLength => 'Min Group Name Length';

  @override
  String get adminServerFieldMaxGroupNameLength => 'Max Group Name Length';

  @override
  String get adminServerFieldMinUsernameLength => 'Min Username Length';

  @override
  String get adminServerFieldMinPasswordLength => 'Min Password Length';

  @override
  String get adminServerFieldMaxSignLength => 'Max Signature Length';

  @override
  String get adminServerFieldMaxIntroductionLength => 'Max Introduction Length';

  @override
  String get adminServerFieldMaxPostContentLength => 'Max Post Content Length';

  @override
  String get adminServerFieldMaxAvatarSize => 'Max Avatar Size';

  @override
  String get adminServerFieldUserStorageQuota => 'User Storage Quota';

  @override
  String get adminServerFieldMaxUserStorageQuota =>
      'Max Single-User Upload Size';

  @override
  String get adminServerFieldMaxStickerStorageQuota =>
      'Max Sticker Storage Quota';

  @override
  String get adminServerFieldJwtRefreshExpires =>
      'JWT Refresh Expiry (seconds)';

  @override
  String get adminServerFieldFileDownloadMode => 'File Download Mode';

  @override
  String get adminServerFileDownloadModeDescription => 'redirect or proxy.';

  @override
  String get adminServerFieldMediaFeatures => 'Enable Media Features';

  @override
  String get adminServerMediaFeaturesDescription =>
      'Allow media processing such as thumbnails.';

  @override
  String get adminServerSearchHint => 'Search settings';

  @override
  String get adminServerSearchNoResults => 'No matching settings found';

  @override
  String get adminServerUnlimited => 'Unlimited';

  @override
  String get adminServerUnsavedChanges => 'You have unsaved changes';

  @override
  String get adminServerUndoChanges => 'Undo changes';

  @override
  String get adminServerDiscardChanges => 'Discard changes';

  @override
  String get adminServerDiscardAndRefresh => 'Discard & refresh';

  @override
  String get adminServerDiscardConfirmTitle => 'Discard unsaved changes?';

  @override
  String get adminServerDiscardConfirmMessage =>
      'Your current edits will be lost.';

  @override
  String get adminServerSectionRateLimits => 'Rate Limits';

  @override
  String get adminServerSectionServerInfo => 'Server Info';

  @override
  String get adminPendingForums => 'Pending Forums';

  @override
  String get adminPendingForumsDescription =>
      'Review and approve newly created forums.';

  @override
  String get adminPendingForumsEmpty => 'No forums are waiting for review.';

  @override
  String get adminPendingForumsLoadFailed => 'Failed to load pending forums';

  @override
  String adminPendingForumQueueId(int queueId) {
    return 'Queue #$queueId';
  }

  @override
  String adminPendingForumCreator(String uid) {
    return 'Creator UID: $uid';
  }

  @override
  String get adminPendingForumEditBadge => 'Edit';

  @override
  String get adminPendingForumNoIntroduction => 'No introduction provided.';

  @override
  String get adminApproveForumAction => 'Approve Forum';

  @override
  String get adminApproveForumConfirmTitle => 'Approve forum';

  @override
  String adminApproveForumConfirmMessage(String forumName) {
    return 'Approve \"$forumName\" and publish it to the forum list?';
  }

  @override
  String adminApproveForumSuccess(String forumName) {
    return 'Approved \"$forumName\".';
  }

  @override
  String get adminApproveForumFailed => 'Failed to approve forum.';

  @override
  String get adminRejectForumAction => 'Reject Forum';

  @override
  String get adminRejectForumConfirmTitle => 'Reject forum';

  @override
  String adminRejectForumConfirmMessage(String forumName) {
    return 'Reject \"$forumName\" and remove it from the review queue?';
  }

  @override
  String adminRejectForumSuccess(String forumName) {
    return 'Rejected \"$forumName\".';
  }

  @override
  String get adminRejectForumFailed => 'Failed to reject forum.';

  @override
  String get account => 'Account';

  @override
  String get accountUnauthorized => 'Not Logged In';

  @override
  String get accountLogin => 'Log in';

  @override
  String get accountCreateAccount => 'Create Account';

  @override
  String get accountCreateAccountDescription => 'Sign up for a new account';

  @override
  String get accountLoginDescription => 'Log in to your account';

  @override
  String get accountNotifications => 'Notifications';

  @override
  String get accountSettings => 'Settings';

  @override
  String get accountEditProfile => 'Edit Profile';

  @override
  String get accountProfile => 'Profile';

  @override
  String get accountAbout => 'About';

  @override
  String get accountDebugOptions => 'Debug Options';

  @override
  String get accountLogout => 'Logout';

  @override
  String get accountLogoutConfirm => 'Are you sure you want to logout?';

  @override
  String get accountDescriptionNone => 'No signature';

  @override
  String get accountSignature => 'Personal Signature';

  @override
  String get accountEditSignature => 'Edit Signature';

  @override
  String get accountCreateSignature => 'Create Signature';

  @override
  String get accountUpdateSignature => 'Update Signature';

  @override
  String get accountSignaturePlaceholder => 'Enter your personal signature...';

  @override
  String get accountAppSettings => 'App Settings';

  @override
  String get accountSessionDevices => 'Session Devices';

  @override
  String get accountLockNow => 'Lock Now';

  @override
  String get accountUpdateYourProfile => 'Update Your Profile';

  @override
  String get accountFriends => 'Friends';

  @override
  String get accountFriendsEmpty => 'No friends yet';

  @override
  String accountFriendsOnlineCount(int count) {
    return '$count online';
  }

  @override
  String get accountBlocked => 'Blocked';

  @override
  String get accountBlockedEmpty => 'Nobody is blocked';

  @override
  String accountBlockedCount(int count) {
    return '$count blocked';
  }

  @override
  String get accountBlockedHint => 'Open the list to unblock';

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get profileEditAvatar => 'Avatar';

  @override
  String get profileEditBasicInfo => 'Basic Information';

  @override
  String get profileEditUsername => 'Username';

  @override
  String get profileEditEmail => 'Email';

  @override
  String get accountPublicEmailTitle => 'Public Email';

  @override
  String get accountPublicEmailDesc =>
      'Others cannot see your email when disabled (public by default)';

  @override
  String get accountReadStatusTitle => 'Show Read Status';

  @override
  String get accountReadStatusDesc =>
      'Others can see when you have read their messages (shown by default)';

  @override
  String get accountOnlineStatusTitle => 'Show Online Status';

  @override
  String get accountOnlineStatusDesc =>
      'Friends can see when you are online (shown by default)';

  @override
  String get chatReadReceiptRead => 'Read';

  @override
  String chatLoadGapMessages(int count) {
    return '$count messages in between are not loaded — tap to load';
  }

  @override
  String get chatUnreadDivider => 'New messages below';

  @override
  String get chatJumpToUnread => 'Jump to unread';

  @override
  String get messageActionShowReaders => 'Read by';

  @override
  String get messageActionEdit => 'Edit';

  @override
  String get chatMessageEdited => 'edited';

  @override
  String get chatEditTitle => 'Edit message';

  @override
  String get chatEditSave => 'Save';

  @override
  String get chatEditFailed => 'Failed to edit the message';

  @override
  String chatReadersTitle(int count) {
    return 'Read by $count';
  }

  @override
  String get chatReadersEmpty => 'Nobody has read it yet';

  @override
  String get chatReadersHidden => 'This member keeps read status private';

  @override
  String chatReadersNoList(int count) {
    return 'Read by $count, but the server returned no list';
  }

  @override
  String get chatSendStatusPending => 'Sending…';

  @override
  String chatSendStatusFailed(int count) {
    return '$count failed to send';
  }

  @override
  String chatReadReceiptCount(int count) {
    return '$count read';
  }

  @override
  String get profileEditBio => 'Bio';

  @override
  String get profileEditBioPlaceholder => 'Tell us about yourself...';

  @override
  String get profileEditIntroduction => 'Introduction';

  @override
  String get profileEditIntroductionPlaceholder =>
      'Write something about yourself...';

  @override
  String get profileEditSaveChanges => 'Save Changes';

  @override
  String get profileEditChangeAvatar => 'Change Avatar';

  @override
  String get profileEditRemoveAvatar => 'Remove Avatar';

  @override
  String get profileEditUpdated => 'Profile updated';

  @override
  String get profileEditSaveFailed => 'Failed to save some changes';

  @override
  String get profileEditUsernameCannotChange => 'Username cannot be changed';

  @override
  String get chatTabMessages => 'Messages';

  @override
  String get chatTabContacts => 'Contacts';

  @override
  String get chatInvites => 'Invites';

  @override
  String get chatNoInvites => 'No invites';

  @override
  String get chatInviteAccept => 'Accept';

  @override
  String get chatInviteReject => 'Reject';

  @override
  String get notificationTitle => 'Notifications';

  @override
  String get notificationEmpty => 'No notifications';

  @override
  String get notificationClearAll => 'Clear All';

  @override
  String get notificationTabAnnouncements => 'Announcements';

  @override
  String get notificationTabNotifications => 'Notifications';

  @override
  String get chatPinned => 'Pinned';

  @override
  String get chatDirectMessage => 'Direct';

  @override
  String get chatGroupMessage => 'Group';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatAway => 'Away';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatDetailLoading => 'Loading...';

  @override
  String get chatDetailUnknownUser => 'Unknown User';

  @override
  String get chatDetailOther => 'Other';

  @override
  String get chatDetailGroupChat => 'Group Chat';

  @override
  String chatTypingSingle(String name) {
    return '$name is typing...';
  }

  @override
  String chatTypingDouble(String name1, String name2) {
    return '$name1 and $name2 are typing...';
  }

  @override
  String chatTypingMultiple(String name, int count) {
    return '$name and $count others are typing...';
  }

  @override
  String chatPlaceholderUploading(int progress) {
    return 'Uploading $progress%';
  }

  @override
  String get chatDetailNoMessages =>
      'No messages yet\nSend a message to start chatting';

  @override
  String get chatMessagesLoadFailed => 'Failed to load messages';

  @override
  String get forumPostCopySource => 'From TouchFish Forum';

  @override
  String get forumPostShareFailed => 'Failed to share';

  @override
  String get chatBackToBottom => 'Back to bottom';

  @override
  String get chatJumpMessageTooFar => 'That message is too far back to locate';

  @override
  String get essenceJumpToMessage => 'Jump to message';

  @override
  String get chatInputCollapse => 'Collapse';

  @override
  String get chatInputExpand => 'More';

  @override
  String get chatInputAttachment => 'Attachment';

  @override
  String get chatInputTakePhoto => 'Take Photo';

  @override
  String get chatInputTakeVideo => 'Record Video';

  @override
  String get chatInputUploadFile => 'Upload File';

  @override
  String get chatInputRecordAudio => 'Record Audio';

  @override
  String get chatInputPlaceholder => 'Type a message...';

  @override
  String get chatInputFeatureArea => 'Feature Area';

  @override
  String get chatListExpand => 'Expand';

  @override
  String get chatListCollapse => 'Collapse';

  @override
  String get networkStatusTitle => 'Network Status';

  @override
  String get networkStatusConnected => 'Connected to Internet';

  @override
  String get networkStatusConnectedDesc =>
      'You are connected to the internet and can connect to TouchFish servers on the public network';

  @override
  String get networkStatusDisconnected => 'Disconnected from Internet';

  @override
  String get networkStatusDisconnectedDesc =>
      'You are disconnected from the internet and can only connect to local network servers';

  @override
  String get networkStatusCheckingConnection =>
      'Checking network connection...';

  @override
  String get connectionBannerConnecting => 'Connecting';

  @override
  String get connectionBannerDisconnected => 'Disconnected';

  @override
  String get connectionBannerConnected => 'Connected';

  @override
  String get connectionBannerTapToRetry => 'Tap to retry';

  @override
  String get messageActions => 'Message Actions';

  @override
  String get messageActionReply => 'Reply';

  @override
  String get messageActionForward => 'Forward';

  @override
  String get messageActionDelete => 'Delete';

  @override
  String get messageActionRecall => 'Recall';

  @override
  String get messageActionCopy => 'Copy';

  @override
  String get messageCopiedAsFile => 'File copied to clipboard';

  @override
  String get messageCopyFileFallback =>
      'Could not fetch the file; copied its text instead';

  @override
  String get messageActionSaveAsFile => 'Save as file';

  @override
  String get messageActionMergeForward => 'Merge forward';

  @override
  String get messageActionSelectMultiple => 'Select multiple';

  @override
  String get messageActionViewOriginal => 'View Original';

  @override
  String get messageRecalledOriginalTitle => 'Original Recalled Message';

  @override
  String get messageRecalledOriginalSender => 'Sender';

  @override
  String get messageRecalledOriginalContent => 'Content';

  @override
  String get messageRecalledOriginalFailed =>
      'Failed to load the original message';

  @override
  String get messageRecalledOriginalNone => 'No original content available';

  @override
  String get selectionExit => 'Exit selection';

  @override
  String selectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get selectionSelectMessages => 'Select messages';

  @override
  String get selectionRedirectToCurrentChat => 'Forward to this chat';

  @override
  String get selectionCopy => 'Copy';

  @override
  String get selectionMergeForward => 'Merge forward';

  @override
  String get selectionCancel => 'Cancel';

  @override
  String get copySelectedEmpty => 'No messages to copy';

  @override
  String get voiceHoldToRecord => 'Hold to record voice';

  @override
  String get voiceHoldHint => 'Long press to record';

  @override
  String get voiceReleaseToCancel => 'Release to cancel';

  @override
  String get voiceRecordingHint => 'Recording • swipe up to cancel';

  @override
  String get voiceUploading => 'Uploading voice message...';

  @override
  String get voiceSending => 'Sending audio...';

  @override
  String get voiceLeaveVoiceMode => 'Leave voice mode';

  @override
  String get voiceRecordVoice => 'Record voice';

  @override
  String get voiceStop => 'Stop';

  @override
  String get voicePermissionDenied => 'Microphone permission denied';

  @override
  String get voiceRecordFailed => 'Failed to record voice message';

  @override
  String mergedForwardTitle(String title) {
    return 'Merged forward · $title';
  }

  @override
  String get mergedForwardGroup => 'Group chat';

  @override
  String get mergedForwardPrivate => 'Chat';

  @override
  String mergedForwardMore(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more messages',
      one: 'and 1 more message',
    );
    return '$_temp0';
  }

  @override
  String redirectCardLabel(String room) {
    return 'Redirected history from $room';
  }

  @override
  String redirectMessagesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String redirectFromRoom(String room) {
    return 'From $room';
  }

  @override
  String redirectHistoryTitle(String room) {
    return 'Redirected history · $room';
  }

  @override
  String get redirectNoContent => 'No content';

  @override
  String get redirectUnknownSender => 'Unknown';

  @override
  String get mergeForwardConfirmTitle => 'Merge forward?';

  @override
  String mergeForwardConfirmBody(int count, String target) {
    return 'Forward $count messages to $target?';
  }

  @override
  String get mergeForwardTextOnly =>
      'Only text messages can be merged and forwarded';

  @override
  String get mergeForwardTooMany =>
      'Up to 100 messages can be forwarded at once';

  @override
  String get mergeForwardFailed => 'Could not merge forward messages';

  @override
  String get mergeForwardSuccess => 'Merged forward sent';

  @override
  String get messageActionPin => 'Pin';

  @override
  String get messageActionUnpin => 'Unpin';

  @override
  String get pinnedMessageLabel => 'Pinned';

  @override
  String get pinnedMessagesTitle => 'Pinned Messages';

  @override
  String get noPinnedMessages => 'No pinned messages';

  @override
  String get viewAllPinned => 'View all';

  @override
  String pinnedMessageCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pinned messages',
      one: '1 pinned message',
    );
    return '$_temp0';
  }

  @override
  String essenceLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count essences',
      one: '1 essence',
    );
    return '$_temp0';
  }

  @override
  String get essenceName => 'Essence';

  @override
  String get essenceAdd => 'Add to essence';

  @override
  String get essenceRemove => 'Remove from essence';

  @override
  String get messageRecallConfirmTitle => 'Recall message?';

  @override
  String get messageRecallConfirmBody =>
      'This removes the message content for everyone. This action cannot be undone.';

  @override
  String get messageRecallFailed => 'Could not recall the message';

  @override
  String get messageRecalled => 'Message recalled';

  @override
  String get messageQuoteRecalled => 'Recalled message';

  @override
  String get messageQuoteMissing => 'Original message unavailable';

  @override
  String get messageQuoteMergedForward => 'Merged forward';

  @override
  String messageReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get messageReplyDismiss => 'Cancel reply';

  @override
  String get messageSwipeMore => 'More';

  @override
  String get messageSwipeReply => 'Reply';

  @override
  String get messageSwipeForward => 'Forward';

  @override
  String get chatListPinRoom => 'Pin Chat';

  @override
  String get chatListUnpinRoom => 'Unpin Chat';

  @override
  String get chatListClearLocalData => 'Clear Local Chat Data';

  @override
  String get chatListClearLocalDataHint =>
      'This will delete all cached messages for this chat. Server messages won\'t be affected. Continue?';

  @override
  String get chatListClearLocalDataConfirm => 'Clear';

  @override
  String get chatListClearLocalDataCancel => 'Cancel';

  @override
  String get chatListClearLocalDataSuccess => 'Local chat data cleared';

  @override
  String get chatRoomSettings => 'Chat Settings';

  @override
  String get chatRoomMembers => 'Chat Members';

  @override
  String get chatRoomEdit => 'Edit Chat';

  @override
  String get chatRoomEditName => 'Edit Name';

  @override
  String get chatRoomPin => 'Pin Chat';

  @override
  String get chatRoomPinDescription => 'Pin this chat to the top of the list';

  @override
  String get chatRoomPinned => 'Chat pinned';

  @override
  String get chatRoomUnpinned => 'Chat unpinned';

  @override
  String get chatRoomName => 'Chat Name';

  @override
  String get chatRoomContactName => 'Contact Remark Name';

  @override
  String get chatRoomNameHelp => 'Only editable if you have permission';

  @override
  String get chatRoomAlias => 'Chat Alias';

  @override
  String get chatRoomAliasHelp => 'Custom name visible only to you';

  @override
  String get chatRoomDescription => 'Chat Description';

  @override
  String get chatRoomDescriptionHelp =>
      'Custom description visible only to you';

  @override
  String get chatRoomNoDescription => 'No description yet';

  @override
  String get chatRoomNameUpdated => 'Chat name updated';

  @override
  String get chatRoomUpdated => 'Chat information updated';

  @override
  String get chatNotifyLevel => 'Notification Level';

  @override
  String get chatNotifyLevelAll => 'All Messages';

  @override
  String get chatNotifyLevelAllDescription =>
      'Receive notifications for all messages';

  @override
  String get chatNotifyLevelMention => 'Mentions Only';

  @override
  String get chatNotifyLevelMentionDescription =>
      'Only receive notifications when mentioned';

  @override
  String get chatNotifyLevelNone => 'Mute';

  @override
  String get chatNotifyLevelNoneDescription =>
      'Do not receive any notifications';

  @override
  String get chatSearchMessages => 'Search Messages';

  @override
  String get chatSearchMessagesDescription =>
      'Search for messages in this chat';

  @override
  String get chatSearchMessagesPlaceholder => 'Search message content...';

  @override
  String get chatSearchMessagesHint => 'Enter keywords to search messages';

  @override
  String get chatSearchMessagesNoResults => 'No matching messages found';

  @override
  String get chatLeaveRoom => 'Leave Chat';

  @override
  String get chatLeaveRoomDescription => 'Leave this chat room';

  @override
  String get chatLeaveRoomConfirm =>
      'Are you sure you want to leave this chat?';

  @override
  String get chatRoomLeft => 'Left chat room';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get clear => 'Clear';

  @override
  String get save => 'Save';

  @override
  String get leave => 'Leave';

  @override
  String get mediaPickImage => 'Pick Image';

  @override
  String get mediaPickVideo => 'Pick Video';

  @override
  String get mediaPickAudio => 'Pick Audio';

  @override
  String get mediaPickFile => 'Pick File';

  @override
  String get mediaImageMessage => '[Image]';

  @override
  String get mediaVideoMessage => '[Video]';

  @override
  String get mediaAudioMessage => '[Audio]';

  @override
  String get mediaFileMessage => '[File]';

  @override
  String get mediaUnknown => 'Unknown';

  @override
  String get mediaPlayAudio => 'Play Audio';

  @override
  String get mediaPauseAudio => 'Pause Audio';

  @override
  String get filePreview => 'Preview';

  @override
  String get filePreviewFailed => 'Preview unavailable';

  @override
  String get mediaTapToLoad => 'Tap to load';

  @override
  String get fileDownload => 'Download';

  @override
  String get fileDownloading => 'Downloading...';

  @override
  String get fileDownloadStarted => 'Download started';

  @override
  String fileDownloadSaved(String path) {
    return 'Saved to $path';
  }

  @override
  String get fileDownloadFailed => 'Download failed';

  @override
  String get fileExpiredOrDeleted =>
      'This attachment has expired or been removed';

  @override
  String get fileAdoptToMyFiles => 'Save to my files';

  @override
  String get fileAdoptSuccess => 'Saved to my files';

  @override
  String get fileAdoptFailed =>
      'Could not save; the file may have been removed';

  @override
  String get fileAdoptQuotaExceeded => 'Not enough storage to save this file';

  @override
  String get taskSheetTitle => 'Transfer tasks';

  @override
  String get taskNoTasks => 'No tasks yet';

  @override
  String taskTotalCount(int count) {
    return '($count tasks in total)';
  }

  @override
  String get taskClearFinished => 'Clear finished';

  @override
  String get taskClearAll => 'Clear all';

  @override
  String get taskStatusPreparing => 'Preparing';

  @override
  String get taskStatusUploading => 'Uploading';

  @override
  String get taskStatusDownloading => 'Downloading';

  @override
  String get taskStatusCompleted => 'Completed';

  @override
  String get taskStatusFailed => 'Failed';

  @override
  String get taskFailedHint =>
      'Transfer failed. Check your connection and try again.';

  @override
  String taskMoreCount(int count) {
    return '+$count more';
  }

  @override
  String get taskOverlayCollapse => 'Hide transfer bar';

  @override
  String get taskOverlayExpand => 'Open transfer details';

  @override
  String chatUploadingProgress(String percent) {
    return 'Uploading $percent';
  }

  @override
  String get chatInstantUploadProgress => 'Checking instant upload...';

  @override
  String get forumAttachments => 'Attachments';

  @override
  String get forumAttachmentRemove => 'Remove attachment';

  @override
  String get forumAttachmentFailed => 'Attachment upload failed';

  @override
  String get settingsAutomaticPreviewTitle => 'Automatic file previews';

  @override
  String get settingsAutomaticPreviewDesc =>
      'Preview supported files automatically up to this size';

  @override
  String get settingsAutomaticPreviewDisabled => 'Off';

  @override
  String settingsAutomaticPreviewSize(int size) {
    return '$size MiB';
  }

  @override
  String get userProfileTitle => 'User Profile';

  @override
  String get userProfileUsername => 'Username';

  @override
  String get userProfileEmail => 'Email';

  @override
  String get userProfileUid => 'User ID';

  @override
  String get userProfileJoinedAt => 'Joined';

  @override
  String get userProfilePermission => 'Permission';

  @override
  String get userProfilePermissionAdmin => 'Admin';

  @override
  String get userProfilePermissionModerator => 'Moderator';

  @override
  String get userProfilePermissionUser => 'User';

  @override
  String get userProfilePersonalSign => 'Personal Sign';

  @override
  String get userProfileIntroduction => 'Introduction';

  @override
  String get userProfileNoPersonalSign => 'No personal sign';

  @override
  String get userProfileNoIntroduction => 'No introduction';

  @override
  String get userProfileCopyUid => 'Copy User ID';

  @override
  String get userProfileUidCopied => 'User ID copied';

  @override
  String get userProfileSendMessage => 'Send Message';

  @override
  String get userProfileLoading => 'Loading profile...';

  @override
  String get userProfileAddFriend => 'Add Friend';

  @override
  String get friendRequestsTitle => 'Friend Requests';

  @override
  String get friendRequestEmpty => 'No pending friend requests';

  @override
  String get friendRequestBlocked =>
      'This user has blocked you, so you cannot send a friend request';

  @override
  String get friendRequestBlockedByMe =>
      'You blocked this user — unblock first';

  @override
  String get friendBlock => 'Block';

  @override
  String get friendUnblock => 'Unblock';

  @override
  String get friendUnblockDone => 'Unblocked';

  @override
  String get friendBlockConfirm =>
      'Blocking removes the friendship and prevents this user from sending you friend requests. Block?';

  @override
  String get userProfileUnknownEmail => 'Unknown';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersionInfo(String version, String buildNumber) {
    return 'Version $version ($buildNumber)';
  }

  @override
  String get aboutAppInfoSection => 'Application Information';

  @override
  String get aboutPackageName => 'Package Name';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutBuildNumber => 'Build Number';

  @override
  String get aboutLinksSection => 'Links';

  @override
  String get aboutDocumentation => 'Documentation';

  @override
  String get aboutClientDocumentation => 'Client Documentation';

  @override
  String get aboutServerRepository => 'Backend Server';

  @override
  String get aboutFontLicense => 'Font License';

  @override
  String get aboutFontLicenseDialogTitle => 'Font License';

  @override
  String get aboutFontLicenseDescription =>
      'This application uses HarmonyOS Sans SC font, provided by Huawei Device Co., Ltd. under the HarmonyOS Sans Fonts License Agreement. The use of this font is subject to its license agreement.';

  @override
  String get aboutFontLicenseFullText => 'Full License Text';

  @override
  String get aboutFontLicenseClose => 'Close';

  @override
  String get aboutOpenSourceLicenses => 'Open Source Licenses';

  @override
  String get aboutDeveloperSection => 'Developer Information';

  @override
  String get aboutContactUs => 'Contact Author';

  @override
  String get aboutSourceCode => 'Source Code';

  @override
  String get aboutLicense => 'License';

  @override
  String get aboutLicenseContent =>
      'This project is licensed under the AGPLv3 License';

  @override
  String get aboutLicenseDialogTitle => 'Software License';

  @override
  String get aboutLicenseDescription =>
      'TouchFish Client is Copyleft free software: you can use, study, share and improve it at any time. You can redistribute or modify it under the GNU Affero General Public License 3.0(AGPLv3) published by the Free Software Foundation.';

  @override
  String get aboutLicenseFullText => 'Full License Text';

  @override
  String get aboutLicenseClose => 'Close';

  @override
  String aboutCopyright(String year) {
    return '© $year ILoveScratch2. All rights reserved.';
  }

  @override
  String get aboutMadeWith => 'By ILoveScratch2 & TouchFish Dev Team';

  @override
  String get aboutCopiedToClipboard => 'Copied to clipboard';

  @override
  String get copyFailedText =>
      'Copy failed. Clipboard needs HTTPS or localhost.';

  @override
  String get aboutCopyToClipboard => 'Copy to clipboard';

  @override
  String get aboutEasterEggFound => 'Congratulations! You found an easter egg!';

  @override
  String get aboutEasterEggMessage0 => 'This is a Easter Egg!';

  @override
  String get aboutEasterEggMessage1 =>
      'TouchFish v5, redisigned and reproducted for you!';

  @override
  String get aboutEasterEggMessage2 => 'TouchFish is developed by XSFX!';

  @override
  String get aboutEasterEggMessage3 => 'TouchFish is not for touching fish!';

  @override
  String get aboutEasterEggMessage4 =>
      'TouchFish Client is free/libre and open source!';

  @override
  String get aboutEasterEggMessage5 => '';

  @override
  String get aboutEasterEggMessage6 => '';

  @override
  String get aboutEasterEggMessage7 => 'TouchFish, LAUNCH!';

  @override
  String get aboutEasterEggMessage8 => 'Happy TouchFishing!';

  @override
  String get aboutEasterEggMessage9 =>
      'TouchFish Client supports Windows, macOS, Linux and Android!';

  @override
  String get aboutEasterEggMessage10 =>
      'TouchFish is developed by: XSFX, 035966_L3, Piaoztsdy, JohnChiao75 and many other contributors!';

  @override
  String get aboutEasterEggMessage11 =>
      'Taiwan and its affiliated islands have been an inseparable sacred territory of China since ancient times. Adhering to the one-China principle is fundamental. Any external forces and reactionary elements will ultimately be condemned by history. The reunification of Taiwan is an irreversible and unstoppable historical process. Any attempt to split the country is a serious challenge to the fundamental interests of the Chinese nation and the common will of all Chinese people. We firmly safeguard national sovereignty and territorial integrity, adhere to the one-China principle, and oppose any form of \'Taiwan independence\' separatist plot.';

  @override
  String get aboutEasterEggMessage12 =>
      'TouchFish Client is open source under AGPLv3 license, TouchFish server is open source under MIT license, welcome to Contribute!';

  @override
  String get aboutEasterEggMessage13 =>
      'TouchFish v5 has added new features such as forums, announcements, and multiple chat sessions!';

  @override
  String get aboutEasterEggMessage14 =>
      'The dragon steps on the clouds to send messages, and the steed gallops to bring TouchFish';

  @override
  String get aboutEasterEggMessage15 =>
      'TouchFish\'s official server address is touchfish.xin, welcome to visit!';

  @override
  String get aboutEasterEggMessage16 =>
      'TouchFish delivers messages to every corner!';

  @override
  String get aboutEasterEggMessage17 => 'It\'s time to touch fish!';

  @override
  String get aboutEasterEggMessage18 => 'TouchFish, touch the fish!';

  @override
  String get aboutEasterEggMessage19 => 'YOU ARE SO MAD AT TAPPING??';

  @override
  String get aboutEasterEggLevel => 'Easter Egg Level';

  @override
  String aboutEasterEggProgress(int nextLevel, int remaining) {
    return 'To Lv.$nextLevel: $remaining taps';
  }

  @override
  String get aboutEasterEggCompleted =>
      'Congratulations! You\'ve reached the highest level!';

  @override
  String get aboutEasterEggLevelName0 =>
      'You will never find this level in app!';

  @override
  String get aboutEasterEggLevelName1 => 'TouchFish v1';

  @override
  String get aboutEasterEggLevelName2 => 'TouchFish v3';

  @override
  String get aboutEasterEggLevelName3 => 'TouchFish v4';

  @override
  String get aboutEasterEggLevelName4 => 'TouchFish LTS';

  @override
  String get aboutEasterEggLevelName5 => 'TouchFish Plus';

  @override
  String get aboutEasterEggLevelName6 => 'TouchFish Pro';

  @override
  String get aboutEasterEggLevelName7 => 'TouchFish More';

  @override
  String get aboutEasterEggLevelName8 => 'TouchFish UI Remake';

  @override
  String get aboutEasterEggLevelName9 => 'TouchFish Astra';

  @override
  String get aboutEasterEggLevelName10 => 'TouchFish v5';

  @override
  String get aboutEasterEggLevelName11 => 'TouchFish Client';

  @override
  String get aboutEasterEggLevelName12 => 'TouchFish UI Remake 2';

  @override
  String get aboutEasterEggLevelName13 => 'TouchFish CLI';

  @override
  String get aboutEasterEggLevelName14 => 'Xi Shu Fan Xing';

  @override
  String get aboutEasterEggLevelName15 => 'TouchFisher!';

  @override
  String get aboutEasterEggReset => 'Reset Progress';

  @override
  String get aboutEasterEggResetConfirmTitle => 'Confirm Reset';

  @override
  String get aboutEasterEggResetConfirmMessage =>
      'Are you sure you want to reset all easter egg progress? This will reset your level and tap count.';

  @override
  String get aboutEasterEggResetSuccess => 'Progress reset';

  @override
  String get aboutEasterEggResetCancel => 'Cancel';

  @override
  String get aboutEasterEggResetConfirm => 'Confirm Reset';

  @override
  String get licensesTitle => 'Open Source Licenses';

  @override
  String get licensesSearchHint => 'Search packages...';

  @override
  String licensesPackageCount(int count) {
    return '$count packages';
  }

  @override
  String get licensesNoResults => 'No packages found';

  @override
  String get licensesVersion => 'Version';

  @override
  String get licensesDescription => 'Description';

  @override
  String get licensesLicenseType => 'License Type';

  @override
  String get licensesLinks => 'Links';

  @override
  String get licensesHomepage => 'Homepage';

  @override
  String get licensesRepository => 'Repository';

  @override
  String get licensesLicenseText => 'License Text';

  @override
  String get licensesLicenseCopied => 'License text copied to clipboard';

  @override
  String get markdownCopyCode => 'Copy code';

  @override
  String get markdownCodeCopied => 'Code copied to clipboard';

  @override
  String get markdownSpoilerHidden => 'Hidden';

  @override
  String get settingsCorruptedResetNotice =>
      'Local settings seem corrupted and have been reset.';

  @override
  String get debugLogs => 'Debug Logs';

  @override
  String get debugLogsDescription => 'View application logs';

  @override
  String get debugNotificationTester => 'Notification Test';

  @override
  String get debugNotificationTesterDescription =>
      'Trigger each in-app and system notification type';

  @override
  String get debugNotificationTypePrivateMessage => 'Private Message';

  @override
  String get debugNotificationTypeGroupMessage => 'Group Message';

  @override
  String get debugNotificationTypeAnnouncement => 'Announcement';

  @override
  String get debugNotificationTypeForum => 'Forum Notification';

  @override
  String get debugNotificationTypeInvite => 'Invitation';

  @override
  String get debugNotificationTypeGeneral => 'General Notification';

  @override
  String get debugNotificationTestBody =>
      'This test notification verifies rendering, queueing, and navigation.';

  @override
  String get debugNotificationTestInApp => 'Trigger in-app notification';

  @override
  String get debugNotificationTestSystem => 'Trigger system notification';

  @override
  String get debugNotificationSystemUnavailable =>
      'System notifications are not initialized or supported on this platform.';

  @override
  String get debugClearMessageDatabase => 'Clear Message Database';

  @override
  String get debugClearMessageDatabaseDescription =>
      'Delete all locally cached messages from this client.';

  @override
  String get debugClearMessageDatabaseConfirmTitle => 'Clear Message Database?';

  @override
  String get debugClearMessageDatabaseConfirmMessage =>
      'All locally cached messages will be deleted. Server messages are not affected.';

  @override
  String get debugClearMessageDatabaseSuccess => 'Message database cleared.';

  @override
  String get debugCustomInfoDialog => 'Custom Info Dialog';

  @override
  String get debugCustomInfoDialogDescription =>
      'Preview the reusable info dialog with caller-defined actions';

  @override
  String get debugCustomErrorDialog => 'Custom Error Dialog';

  @override
  String get debugCustomErrorDialogDescription =>
      'Preview the reusable error dialog with caller-defined actions';

  @override
  String get debugInfoDialogDemoTitle => 'Server Profile Updated';

  @override
  String get debugInfoDialogDemoMessage =>
      'A refreshed server profile is available. Choose what to do next.';

  @override
  String get debugErrorDialogDemoTitle => 'Message Sync Failed';

  @override
  String get debugErrorDialogDemoMessage =>
      'The current sync task did not finish successfully. You can retry now or open settings to inspect the connection.';

  @override
  String debugDialogSelectedAction(String action) {
    return 'Selected action: $action';
  }

  @override
  String get debugMarkdownTester => 'Markdown Test';

  @override
  String get debugMarkdownTesterDescription =>
      'Type Markdown and preview the rendered result';

  @override
  String get debugMarkdownTesterEditorTitle => 'Markdown Input';

  @override
  String get debugMarkdownTesterHint => 'Enter Markdown here';

  @override
  String get debugMarkdownTesterPreviewTitle => 'Rendered Preview';

  @override
  String get debugMarkdownTesterPreviewDescription =>
      'The preview updates as you edit the Markdown source.';

  @override
  String get debugMarkdownTesterEmptyPreview =>
      'Rendered content will appear here.';

  @override
  String get debugApiTester => 'API Test';

  @override
  String get debugApiTesterDescription =>
      'Send API requests to the server and inspect the responses';

  @override
  String get debugApiTesterEndpoint => 'Endpoint';

  @override
  String get debugApiTesterEndpointHint => 'Example: /auth/login';

  @override
  String get debugApiTesterMethod => 'Request Method';

  @override
  String get debugApiTesterMethodGet => 'GET';

  @override
  String get debugApiTesterMethodPost => 'POST';

  @override
  String get debugApiTesterUseToken => 'Attach JWT token';

  @override
  String get debugApiTesterUseTokenDescription =>
      'Attaches the current JWT in JWT sessions; turn off to test auth-free requests like login.';

  @override
  String get debugApiTesterUseTokenUnavailable =>
      'Only available in JWT sessions.';

  @override
  String get debugApiTesterEncryptRequest => 'Encrypt request body';

  @override
  String get debugApiTesterEncryptRequestDescription =>
      'When enabled, POST requests use the TouchFish encrypted payload format.';

  @override
  String get debugApiTesterEncryptRequestUnavailableForGet =>
      'GET requests are sent without encryption.';

  @override
  String get debugApiTesterQueryParameters => 'Query Parameters';

  @override
  String get debugApiTesterQueryParametersHint =>
      'Enter a JSON object used as GET query parameters';

  @override
  String get debugApiTesterRequestBody => 'Request Body';

  @override
  String get debugApiTesterRequestBodyHint =>
      'Enter a JSON object used as the POST request body';

  @override
  String get debugApiTesterSendRequest => 'Send Request';

  @override
  String get debugApiTesterResultTitle => 'Result';

  @override
  String get debugApiTesterResultDescription =>
      'Inspect the submitted parameters and the server response.';

  @override
  String get debugApiTesterAwaitingResult =>
      'Send a request to view the submitted parameters and response.';

  @override
  String get debugApiTesterStatus => 'Status';

  @override
  String get debugApiTesterStatusUnavailable => 'Unavailable';

  @override
  String get debugApiTesterRequestUrl => 'Request URL';

  @override
  String get debugApiTesterRequestPayload => 'Request Payload';

  @override
  String get debugApiTesterEncodedBody => 'Encoded Request Body';

  @override
  String get debugApiTesterDecryptedResponse => 'Decrypted Response';

  @override
  String get debugApiTesterRawResponse => 'Raw Response';

  @override
  String get debugApiTesterError => 'Error';

  @override
  String get debugApiTesterInvalidEndpoint => 'Please enter an endpoint.';

  @override
  String get debugApiTesterInvalidBody => 'Request body must be a JSON object.';

  @override
  String get forumTitle => 'Forum';

  @override
  String get forumNotFound => 'Forum not found';

  @override
  String get forumDescription => 'Description';

  @override
  String get forumJoin => 'Join Forum';

  @override
  String get forumJoinSuccess => 'Successfully joined the forum';

  @override
  String get forumLeave => 'Leave Forum';

  @override
  String get forumLeaveHint =>
      'Are you sure you want to leave this forum? You will lose access to forum content.';

  @override
  String get forumEdit => 'Edit Forum';

  @override
  String get forumDelete => 'Delete Forum';

  @override
  String get forumDeleteHint =>
      'Are you sure to delete this forum? This will also delete all the posts under this forum.';

  @override
  String get forumPinnedPosts => 'Pinned Posts';

  @override
  String get forumNoPosts => 'No posts yet';

  @override
  String get forumPostDetail => 'Post Detail';

  @override
  String get forumPostNotFound => 'Post not found';

  @override
  String get forumReply => 'Reply';

  @override
  String forumReplies(int count) {
    return '$count replies';
  }

  @override
  String forumComments(int count) {
    return '$count comments';
  }

  @override
  String get forumNoComments => 'No comments yet';

  @override
  String get forumTimeJustNow => 'Just now';

  @override
  String forumTimeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String forumTimeHoursAgo(int count) {
    return '$count hr ago';
  }

  @override
  String forumTimeDaysAgo(int count) {
    return '$count d ago';
  }

  @override
  String get forumPostTruncated => 'Content truncated';

  @override
  String get forumMore => 'More';

  @override
  String get forumCopyContent => 'Copy text';

  @override
  String get forumCopied => 'Copied';

  @override
  String get forumCommentPlaceholder => 'Write a comment...';

  @override
  String get forumCommentSuccess => 'Comment posted successfully';

  @override
  String get forumShare => 'Share';

  @override
  String get forumPublish => 'Publish';

  @override
  String get forumComposeDiscardTitle => 'Discard this post?';

  @override
  String get forumComposeDiscardBody =>
      'Your text is kept as a draft, but nothing will be published.';

  @override
  String get forumComposeKeepEditing => 'Keep editing';

  @override
  String get forumComposeDiscard => 'Discard';

  @override
  String get forumDraftRestoreTitle => 'An unpublished draft was found';

  @override
  String forumDraftRestoreBody(String preview) {
    return '$preview';
  }

  @override
  String get forumDraftRestoreAction => 'Restore';

  @override
  String get forumDraftDiscardAction => 'Discard draft';

  @override
  String forumDraftAttachmentSuffix(int count) {
    return ' (+$count attachments)';
  }

  @override
  String get forumComposePost => 'New Post';

  @override
  String get forumComposeReply => 'Reply to Post';

  @override
  String get forumPostTitle => 'Title';

  @override
  String get forumPostTitleRequired => 'Please enter a title';

  @override
  String get forumPostContent => 'Content';

  @override
  String get forumPostContentRequired => 'Please enter content';

  @override
  String get forumPostContentMarkdown => 'Supports Markdown formatting';

  @override
  String get forumPostSuccess => 'Post published successfully';

  @override
  String get forumReplySuccess => 'Reply posted successfully';

  @override
  String forumMembersCount(int count) {
    return '$count members';
  }

  @override
  String get forumInviteMember => 'Invite Member';

  @override
  String get forumRemoveMember => 'Remove Member';

  @override
  String get forumRemoveMemberHint => 'Are you sure to remove this member?';

  @override
  String forumMemberRoleEdit(String name) {
    return 'Edit role of $name';
  }

  @override
  String get forumMemberRole => 'Role';

  @override
  String get forumMemberRoleHint => '0=Member, 50=Admin';

  @override
  String get forumRoleOwner => 'Owner';

  @override
  String get forumRoleAdmin => 'Admin';

  @override
  String get forumRoleMember => 'Member';

  @override
  String get forumTabJoined => 'Joined';

  @override
  String get forumTabExplore => 'Explore';

  @override
  String get forumNoJoined => 'You haven\'t joined any forums yet';

  @override
  String get forumLoginRequiredTitle => 'Sign in to see your forums';

  @override
  String get forumLoginRequiredDescription =>
      'Joining forums needs an account, so the joined list is empty for guests.';

  @override
  String get forumPostDescription => 'Description (optional)';

  @override
  String get forumComposeAttachImage => 'Attach image';

  @override
  String get forumComposeAttachFile => 'Attach file';

  @override
  String get forumCopyLink => 'Copy Link';

  @override
  String get forumCopyPost => 'Copy Post';

  @override
  String get forumPostCopied => 'Post content copied';

  @override
  String get forumCommentSend => 'Send';

  @override
  String get forumExpandEditor => 'Expand editor';

  @override
  String get forumMdBold => 'Bold';

  @override
  String get forumMdItalic => 'Italic';

  @override
  String get forumMdStrikethrough => 'Strikethrough';

  @override
  String get forumMdHeading => 'Heading';

  @override
  String get forumMdList => 'List';

  @override
  String get forumMdQuote => 'Quote';

  @override
  String get forumMdCode => 'Code';

  @override
  String get forumMdLink => 'Link';

  @override
  String get forumCreateTitle => 'Create Forum';

  @override
  String get forumCreateTitleHint => 'Forum name';

  @override
  String get forumCreateDescriptionHint => 'Description (optional)';

  @override
  String get forumCreateSuccess => 'Forum submitted for review';

  @override
  String get forumCreateFailed => 'Failed to create forum';

  @override
  String get forumPinPost => 'Pin Post';

  @override
  String get forumUnpinPost => 'Unpin Post';

  @override
  String get forumDeleteSuccess => 'Forum deleted successfully';

  @override
  String get forumDeleteFailed => 'Failed to delete forum';

  @override
  String get forumPostDelete => 'Delete Post';

  @override
  String get forumPostDeleteHint =>
      'Delete this post? Its comments will also be deleted.';

  @override
  String get forumPostDeleteSuccess => 'Post deleted';

  @override
  String get forumPostDeleteFailed => 'Failed to delete post';

  @override
  String get forumCommentDelete => 'Delete Comment';

  @override
  String get forumCommentDeleteHint => 'Delete this comment?';

  @override
  String get forumCommentDeleteSuccess => 'Comment deleted';

  @override
  String get forumCommentDeleteFailed => 'Failed to delete comment';

  @override
  String get announcementTitle => 'Announcements';

  @override
  String get announcementNoAnnouncements => 'No announcements yet';

  @override
  String get announcementCreate => 'New Announcement';

  @override
  String get announcementCreateHint => 'Write announcement content...';

  @override
  String get announcementCreateEmpty => 'Content cannot be empty';

  @override
  String get announcementCreateSuccess => 'Announcement created';

  @override
  String get announcementCreateFailed => 'Failed to create announcement';

  @override
  String get announcementEdit => 'Edit Announcement';

  @override
  String get announcementEditHint => 'Edit announcement content...';

  @override
  String get announcementEditSuccess => 'Announcement updated';

  @override
  String get announcementEditFailed => 'Failed to update announcement';

  @override
  String get announcementEditEmpty => 'Content cannot be empty';

  @override
  String get announcementDelete => 'Delete announcement';

  @override
  String get announcementDeleteConfirm => 'Delete this announcement?';

  @override
  String get announcementDeleteSuccess => 'Announcement deleted';

  @override
  String get announcementDeleteFailed => 'Failed to delete announcement';

  @override
  String get announcementLoadFailed => 'Failed to load announcements';

  @override
  String announcementSenderFallback(String uid) {
    return 'User $uid';
  }

  @override
  String get adminAnnouncements => 'Announcements';

  @override
  String get adminAnnouncementsDescription =>
      'Create and manage system announcements';

  @override
  String get adminAccountManagement => 'Account Management';

  @override
  String get adminAccountManagementDescription =>
      'View and manage user accounts';

  @override
  String get adminAccountSearch => 'Search username, email, or UID';

  @override
  String get adminAccountCreate => 'Create account';

  @override
  String get adminAccountCreateDescription =>
      'Create a server account as an administrator';

  @override
  String get adminAccountUsername => 'Username';

  @override
  String get adminAccountPassword => 'Password';

  @override
  String get adminAccountConfirmPassword => 'Confirm password';

  @override
  String get adminAccountEmail => 'Email (optional)';

  @override
  String get adminAccountRole => 'Account role';

  @override
  String get adminAccountSign => 'Profile signature (optional)';

  @override
  String get adminAccountIntroduction => 'Introduction (optional)';

  @override
  String get adminAccountRequired => 'This field is required';

  @override
  String get adminAccountPasswordMismatch => 'Passwords do not match';

  @override
  String get adminAccountCreateSuccess => 'Account created';

  @override
  String get adminAccountCreateFailed =>
      'Could not create account. Check whether the username exists and your permissions.';

  @override
  String get adminAccountLoadFailed => 'Failed to load users';

  @override
  String get adminAccountEmpty => 'No users found';

  @override
  String get adminAccountNoSearchResults => 'No users match your search';

  @override
  String adminAccountOffsetIndicator(int start, int end, int total) {
    return '$start–$end of $total users';
  }

  @override
  String adminAccountCreated(String date) {
    return 'Created: $date';
  }

  @override
  String get adminAccountChangeRole => 'Change Role';

  @override
  String get adminAccountViewDevices => 'View Devices';

  @override
  String get adminAccountEdit => 'Edit Account';

  @override
  String get adminAccountEditDescription =>
      'Leave a field empty to keep it unchanged.';

  @override
  String get adminAccountNewPassword => 'New Password (optional)';

  @override
  String get adminAccountEditSuccess => 'Account updated';

  @override
  String get adminAccountEditFailed => 'Failed to update account';

  @override
  String adminAccountChangeRoleTitle(String name) {
    return 'Change role of $name';
  }

  @override
  String get adminAccountCurrentRole => 'Current role';

  @override
  String get adminAccountRoleRoot => 'Root';

  @override
  String get adminAccountRoleAdmin => 'Admin';

  @override
  String get adminAccountRoleUser => 'User';

  @override
  String get adminAccountRoleBanned => 'Banned';

  @override
  String get adminAccountRoleChangeFailed => 'Failed to change role';

  @override
  String get adminAccountUnbanFirst =>
      'This account is banned. Unban it before changing the role';

  @override
  String adminAccountRoleChangeSuccess(String name, String role) {
    return '$name: role changed to $role';
  }

  @override
  String get adminAccountBanTitle => 'Ban User';

  @override
  String get adminAccountBanAction => 'Ban';

  @override
  String adminAccountBanConfirm(String name) {
    return 'Ban $name? They will be unable to log in.';
  }

  @override
  String adminAccountBanSuccess(String name) {
    return '$name has been banned';
  }

  @override
  String get adminAccountBanFailed => 'Failed to ban user';

  @override
  String get adminAccountUnbanTitle => 'Unban User';

  @override
  String get adminAccountUnbanAction => 'Unban';

  @override
  String adminAccountUnbanConfirm(String name) {
    return 'Unban $name?';
  }

  @override
  String adminAccountUnbanSuccess(String name) {
    return '$name has been unbanned';
  }

  @override
  String get adminAccountUnbanFailed => 'Failed to unban user';

  @override
  String get adminAccountDeleteTitle => 'Delete User';

  @override
  String get adminAccountDeleteAction => 'Delete';

  @override
  String adminAccountDeleteConfirm(String name) {
    return 'Permanently delete $name? This action cannot be undone.';
  }

  @override
  String adminAccountDeleteSuccess(String name) {
    return '$name has been deleted';
  }

  @override
  String get adminAccountDeleteFailed => 'Failed to delete user';

  @override
  String get adminAccountTotalUsers => 'users';

  @override
  String get storageTitle => 'Storage Management';

  @override
  String get storageUploadFile => 'Upload File';

  @override
  String get storageRefresh => 'Refresh';

  @override
  String get storageNotLoggedIn => 'Not logged in';

  @override
  String get storageNoFiles => 'No files uploaded';

  @override
  String get storageDeleteFile => 'Delete File';

  @override
  String storageDeleteConfirm(String fileName) {
    return 'Delete \"$fileName\"? This action cannot be undone.';
  }

  @override
  String storageDeleted(String fileName) {
    return 'Deleted: $fileName';
  }

  @override
  String get storageDeleteFailed => 'Delete failed';

  @override
  String get storageDereference => 'Release Reference';

  @override
  String storageDereferenceConfirm(String fileName) {
    return 'Release your reference to \"$fileName\"? The file is removed only after no references remain.';
  }

  @override
  String storageDereferenced(String fileName) {
    return 'Reference released: $fileName';
  }

  @override
  String get storageDereferenceFailed => 'Failed to release reference';

  @override
  String storageUploaded(String fileName) {
    return 'Uploaded: $fileName';
  }

  @override
  String get storageUploadFailed => 'Upload failed';

  @override
  String get storageUploadError => 'Upload error';

  @override
  String get storageCouldNotReadFile => 'Could not read file';

  @override
  String storageFileTooLarge(int size) {
    return 'File too large, max $size MB';
  }

  @override
  String get storageUsed => 'Used';

  @override
  String get storageUnlimited => 'Unlimited';

  @override
  String get storageRetry => 'Retry';

  @override
  String get adminFileManagement => 'File Management';

  @override
  String get adminFileManagementDescription =>
      'View all uploaded files, filter by user, and force delete files.';

  @override
  String get adminFileFilterUid => 'Filter by User ID...';

  @override
  String get adminFileFilter => 'Filter';

  @override
  String get adminFileFilterClear => 'Clear';

  @override
  String get adminFileForceDelete => 'Force Delete';

  @override
  String get adminFileForceDeleteTitle => 'Force Delete File';

  @override
  String adminFileForceDeleteConfirm(String fileName, String owner) {
    return 'Permanently delete \"$fileName\" (owner: $owner)?\n\nThis removes the file from disk and database regardless of references.';
  }

  @override
  String adminFileForceDeleted(String fileName) {
    return 'Force deleted: $fileName';
  }

  @override
  String get adminFileForceDeleteFailed => 'Force delete failed';

  @override
  String get adminFileNoFiles => 'No files on server';

  @override
  String adminFileNoFilesForUid(String uid) {
    return 'No files found for UID $uid';
  }

  @override
  String get adminFileSummaryFiles => 'Files';

  @override
  String get adminFileSummaryUsers => 'Users';

  @override
  String get adminFileSummaryTotal => 'Total';

  @override
  String get adminFileLoadFailed => 'Failed to load files';

  @override
  String get adminFileUnknown => 'Unknown';

  @override
  String adminFileTileMeta(
    String owner,
    String uid,
    String size,
    int refs,
    int uploads,
  ) {
    return 'Owner: $owner (UID: $uid) · $size · Total refs: $refs · Uploads: $uploads';
  }

  @override
  String adminFileUploadersTitle(int count) {
    return 'Uploaders ($count)';
  }

  @override
  String adminFileReferencesTitle(int count) {
    return 'References ($count)';
  }

  @override
  String get adminFileNoUploaders => 'No uploader records';

  @override
  String get adminFileNoReferences => 'No reference records';

  @override
  String get adminFileDetailsLoadFailed => 'Failed to load file details';

  @override
  String adminFileUserDisplay(String name, String uid) {
    return '$name (UID: $uid)';
  }

  @override
  String adminFileUploaderMeta(String uid, String time) {
    return 'UID: $uid · $time';
  }

  @override
  String adminFileReferenceMeta(String user, String time) {
    return '$user · $time';
  }

  @override
  String get adminFileRefTypeMessage => 'Message';

  @override
  String get adminFileRefTypeForumPost => 'Forum post';

  @override
  String get adminFileRefTypeSticker => 'Sticker';

  @override
  String get adminFileRefTypeUnknown => 'Other';

  @override
  String adminFileReferencesTruncated(int shown, int total) {
    return 'Showing the latest $shown of $total references';
  }

  @override
  String adminFileSummaryStats(int files, int users, String total) {
    return 'Files: $files · Users: $users · Total: $total';
  }

  @override
  String get chatFunctionTabFiles => 'Files';

  @override
  String get chatFunctionTabEmoji => 'Emoji';

  @override
  String get chatFunctionTabSpecial => 'Special';

  @override
  String get chatFunctionTabFilesHint => 'Select files to send';

  @override
  String get chatFunctionTabEmojiHint => 'Emoji picker coming soon';

  @override
  String get chatFunctionTabSpecialHint => 'Special messages coming soon';

  @override
  String get chatFunctionPickFile => 'Pick File';

  @override
  String get chatInputPickServerFile => 'Pick from Server';

  @override
  String get chatSyncHistory => 'Syncing chat history...';

  @override
  String chatSyncHistoryProgress(int count, int round) {
    return 'Syncing history: $count messages in round $round';
  }

  @override
  String chatSyncComplete(int count) {
    return 'Sync complete: $count messages';
  }

  @override
  String get serverFilePickerSearch => 'Search files...';

  @override
  String get serverFilePickerEmpty => 'No uploaded files yet';

  @override
  String get serverFilePickerNoMatch => 'No matching files';

  @override
  String get serverFilePickerError => 'Failed to load files';

  @override
  String get chatSendFailed => 'Send failed';

  @override
  String get chatSendAction => 'Send';

  @override
  String get chatCreateGroup => 'Create Group';

  @override
  String get chatAddFriend => 'Add Friend';

  @override
  String get chatAddFriendHint => 'Enter username or UID';

  @override
  String get chatSendFailedBanned =>
      'You have been banned and cannot send messages';

  @override
  String get chatSendFailedMuted =>
      'You have been muted and cannot send messages';

  @override
  String get chatSendFailedReadonly =>
      'Your account is read-only banned and cannot send messages';

  @override
  String get chatSendFailedRateLimited => 'You are sending messages too fast';

  @override
  String get chatSendFailedNotFriends => 'You are not friends with this user';

  @override
  String get chatSendFailedNotGroupMember =>
      'You are not a member of this group';

  @override
  String get chatSendFailedTooLong => 'Message is too long';

  @override
  String get groupNameLabel => 'Group Name';

  @override
  String get groupIntroLabel => 'Introduction';

  @override
  String get groupEnterHintLabel => 'Join Hint';

  @override
  String get groupEnterHintHelp =>
      'Shown at the top of the chat after members join';

  @override
  String get groupEnterHintUpdated => 'Join hint updated';

  @override
  String get groupManagement => 'Group Management';

  @override
  String get mentionEveryoneLabel => 'Mention All';

  @override
  String get groupRename => 'Rename Group';

  @override
  String get groupRenameHint => 'Enter the new group name';

  @override
  String get groupRenameUpdated => 'Group name updated';

  @override
  String get groupNicknameLabel => 'My Group Nickname';

  @override
  String get groupNicknameEditTitle => 'Edit Group Nickname';

  @override
  String groupNicknameEditOtherTitle(String name) {
    return 'Edit $name\'s Group Nickname';
  }

  @override
  String get groupNicknameHint => 'Leave empty to use your username';

  @override
  String get groupNicknameUpdated => 'Group nickname updated';

  @override
  String get groupNicknameEditAction => 'Edit Nickname';

  @override
  String get groupOpen => 'Open Group';

  @override
  String get groupCreateNameEmpty => 'Group name cannot be empty';

  @override
  String groupCreateNameLength(int minLen, int maxLen) {
    return 'Group name must be $minLen to $maxLen characters';
  }

  @override
  String get groupCreateFailedLimit =>
      'Creation failed, check group count limit';

  @override
  String get groupSettingsSection => 'Group Settings';

  @override
  String get groupMembersSection => 'Members';

  @override
  String get groupJoinRequestsSection => 'Join Requests';

  @override
  String get groupJoinPolicy => 'Join policy';

  @override
  String get groupJoinPolicyOpen => 'Open to everyone';

  @override
  String get groupJoinPolicyOpenDesc =>
      'Anyone can join immediately without approval';

  @override
  String get groupJoinPolicyApproval => 'Approval required';

  @override
  String get groupJoinPolicyApprovalDesc =>
      'Anyone can request to join; owner or admins approve';

  @override
  String get groupJoinPolicyInvite => 'Invite only';

  @override
  String get groupJoinPolicyInviteDesc =>
      'Any member can invite friends; invitees join immediately';

  @override
  String get groupJoinPolicyAdminInvite => 'Admin invite only';

  @override
  String get groupJoinPolicyAdminInviteDesc =>
      'Only the owner and admins can invite; invitees join immediately';

  @override
  String get groupSearchable => 'Discoverable';

  @override
  String get groupSearchableDesc =>
      'When off, the group is hidden from search. Existing invites and GID links still work';

  @override
  String get groupAllowDirectJoin => 'Allow direct join';

  @override
  String get groupAllowDirectJoinDesc => 'Non-members can request to join';

  @override
  String get groupRequireReview => 'Require review';

  @override
  String get groupRequireReviewDesc => 'Join requests require owner approval';

  @override
  String get groupFeaturesSection => 'Group Features';

  @override
  String get groupEssenceFeature => 'Essence Messages';

  @override
  String get groupEssenceFeatureDesc => 'Allow admins to mark essence messages';

  @override
  String get groupPublicMessagesFeature => 'Public Message Preview';

  @override
  String get groupPublicMessagesFeatureDesc =>
      'Allow non-members to read group messages';

  @override
  String get groupTransferOwner => 'Transfer Ownership';

  @override
  String get groupTransferOwnerConfirm =>
      'After transfer, you will lose owner permissions. Continue?';

  @override
  String get groupTransferOwnerConfirmAction => 'Confirm Transfer';

  @override
  String get groupSelectNewOwner => 'Select New Owner';

  @override
  String get groupLeave => 'Leave Group';

  @override
  String get groupLeaveConfirm => 'Are you sure you want to leave this group?';

  @override
  String get groupLeaveOwnerHint =>
      'Transfer ownership before leaving the group';

  @override
  String get groupDissolve => 'Dissolve Group';

  @override
  String get groupDissolveConfirm =>
      'This permanently dissolves the group and removes all members. This cannot be undone.';

  @override
  String get groupDissolveAction => 'Dissolve';

  @override
  String get groupDissolveSuccess => 'Group dissolved';

  @override
  String get groupDissolveFailed => 'Failed to dissolve group';

  @override
  String get groupInviteMember => 'Invite Member';

  @override
  String get groupInviteMemberHint => 'Enter username or UID of friend';

  @override
  String get groupInvitePendingReview => 'Invitation sent, pending review';

  @override
  String get groupInviteJoined => 'Invited to group';

  @override
  String get groupInviteFailed =>
      'Invitation failed. Make sure the user exists and is your friend';

  @override
  String get groupAvatarPermissionDenied =>
      'Only owner or admin can change group avatar';

  @override
  String get groupAvatarUpdateSuccess => 'Group avatar updated';

  @override
  String get groupAvatarUploadFailedSize => 'Upload failed, check file size';

  @override
  String get groupJoinDirectRequest => 'Direct join request';

  @override
  String groupJoinInvitedBy(String name) {
    return 'Invited by $name';
  }

  @override
  String get groupRemoveAdmin => 'Remove Admin';

  @override
  String get groupSetAdmin => 'Set as Admin';

  @override
  String get groupRemoveMemberAction => 'Remove from Group';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonMe => '(me)';

  @override
  String get commonOk => 'OK';

  @override
  String get draftsTitle => 'Drafts';

  @override
  String get inboxAllClear => 'Nothing needs your attention';

  @override
  String get forumFilterWithAttachment => 'With attachments';

  @override
  String get forumFilterMine => 'Posted by me';

  @override
  String get forumFilterNoMatch => 'No posts match these filters';

  @override
  String get chatConnectionReconnecting => 'Connection lost, reconnecting…';

  @override
  String chatConnectionReconnectingAttempt(int attempt, int max) {
    return 'Reconnecting ($attempt/$max)…';
  }

  @override
  String get videoTapToPlay => 'Tap to play';

  @override
  String get messageSendTimeout => 'Send timed out, check your network';

  @override
  String get messageSendNetworkFailed =>
      'Connection lost, this message was not sent';

  @override
  String get messageSendRejected => 'The server did not accept this message';

  @override
  String get messageSendUploadFailed => 'Attachment upload failed';

  @override
  String failedMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages not sent',
      one: '1 message not sent',
    );
    return '$_temp0';
  }

  @override
  String get failedMessagesRetryAll => 'Retry all';

  @override
  String get imageCopyLink => 'Copy image link';

  @override
  String get imageLinkCopied => 'Link copied';

  @override
  String get imageSave => 'Save to device';

  @override
  String get imageOpenInNewTab => 'Open in new tab';

  @override
  String get imageOpenedInNewTab => 'Opened in a new tab';

  @override
  String imageSaved(String path) {
    return 'Saved to $path';
  }

  @override
  String get imageSaveFailed => 'Could not save the image';

  @override
  String get imageShare => 'Share';

  @override
  String get imageShareFailed => 'Could not share the image';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get settingsSearchEmpty => 'No matching settings';

  @override
  String get reviewReasonHint => 'Reason (optional, sent to the author)';

  @override
  String get reviewReasonPresetIncomplete => 'Incomplete info';

  @override
  String get reviewReasonPresetOffTopic => 'Off topic';

  @override
  String get reviewReasonPresetDuplicate => 'Duplicate';

  @override
  String get reviewReasonPresetInappropriate =>
      'Not suitable for public display';

  @override
  String get notificationMarkAllRead => 'Mark all read';

  @override
  String get notificationMarkAllReadFailed =>
      'Failed to mark as read, please retry';

  @override
  String get notificationDelete => 'Delete notification';

  @override
  String get notificationDeleted => 'Notification deleted';

  @override
  String get notificationDeleteFailed => 'Delete failed, please retry';

  @override
  String get notificationSwipeToDelete => 'Delete';

  @override
  String get loginErrorPendingActivation =>
      'Account not activated yet, please verify your email';

  @override
  String get loginErrorBanned => 'This account has been banned';

  @override
  String get ticketReport => 'Report';

  @override
  String get ticketReportDesc => 'Report abusive content or users';

  @override
  String get ticketConsult => 'Feedback';

  @override
  String get ticketAppeal => 'Appeal';

  @override
  String get ticketMyTickets => 'My tickets';

  @override
  String get ticketOwnerNotice =>
      'Note: tickets on this page are suggestions to the server owner. For bugs or feature requests for the TouchFish project, please use GitHub Issues or feedback.touchfish.us.ci';

  @override
  String get ticketFeedback => 'Help & feedback';

  @override
  String get ticketComposeTitle => 'Title';

  @override
  String get ticketComposeContent => 'Details';

  @override
  String get ticketComposeSubmit => 'Submit';

  @override
  String get ticketSubmitted => 'Ticket submitted';

  @override
  String get ticketSubmitFailed => 'Submit failed, please retry';

  @override
  String get ticketTypeDisabled => 'This ticket type is disabled';

  @override
  String get ticketEmpty => 'No tickets yet';

  @override
  String get ticketStatusOpen => 'Open';

  @override
  String get ticketStatusProcessing => 'Processing';

  @override
  String get ticketStatusResolved => 'Resolved';

  @override
  String get ticketStatusRejected => 'Rejected';

  @override
  String get ticketReplyLabel => 'Resolution note';

  @override
  String get ticketQueue => 'Ticket queue';

  @override
  String get ticketHandleProcessing => 'Start processing';

  @override
  String get ticketHandleResolved => 'Mark resolved';

  @override
  String get ticketHandleRejected => 'Reject';

  @override
  String get ticketHandled => 'Updated';

  @override
  String get ticketTarget => 'Target';

  @override
  String get ticketPriority => 'Priority';

  @override
  String get ticketPriorityLow => 'Low';

  @override
  String get ticketPriorityNormal => 'Normal';

  @override
  String get ticketPriorityHigh => 'High';

  @override
  String get ticketPriorityUrgent => 'Urgent';

  @override
  String get ticketAssignee => 'Assignee';

  @override
  String get ticketUnassigned => 'Unassigned';

  @override
  String get ticketAssignToMe => 'Assign to me';

  @override
  String get ticketClearAssignee => 'Clear assignee';

  @override
  String get ticketThreadTitle => 'Conversation';

  @override
  String get ticketMessageHint => 'Add a message…';

  @override
  String get ticketSend => 'Send';

  @override
  String get ticketMuted => 'You are muted and cannot post right now';

  @override
  String get ticketBanned => 'This account is banned from this action';

  @override
  String get ticketPendingActivation =>
      'Account not activated — verify your email first';

  @override
  String ticketUnreadReplies(int count) {
    return '$count unread replies';
  }

  @override
  String get ticketAttachments => 'Attachments';

  @override
  String get ticketAddAttachment => 'Add image';

  @override
  String get ticketUploadFailed => 'Attachment upload failed';

  @override
  String get ticketChangeStatus => 'Change status';

  @override
  String get ticketThreadEmptyTitle => 'No replies yet';

  @override
  String get ticketThreadEmptyDesc =>
      'Send a message to start the conversation';

  @override
  String get ticketTargetPost => 'Post';

  @override
  String get ticketTargetComment => 'Comment';

  @override
  String get ticketTargetUser => 'User';

  @override
  String get ticketTargetForum => 'Forum';

  @override
  String ticketReplies(int count) {
    return '$count replies';
  }

  @override
  String get ticketAddFile => 'Add file';

  @override
  String get ticketMore => 'More';

  @override
  String get ticketAssignToOther => 'Assign to…';

  @override
  String get ticketStaffReply => 'Staff';

  @override
  String get ticketContentRequired =>
      'Add a description or at least one attachment';

  @override
  String get ticketTypeName => 'Type';

  @override
  String get ticketUnknownUser => 'Unknown user';

  @override
  String get refresh => 'Refresh';

  @override
  String get ticketSortByPriority => 'Priority';

  @override
  String get ticketSortByTime => 'Recent';

  @override
  String get ticketFilter => 'Filter';

  @override
  String get ticketFilterReset => 'Reset';

  @override
  String get ticketFilterApply => 'Apply';

  @override
  String get ticketCreatorFilter => 'Creator (username or UID)';

  @override
  String get ticketCreatorNotFound => 'No such user';

  @override
  String get ticketAllTickets => 'All tickets';

  @override
  String get ticketAttachmentLimit => 'Too many attachments';

  @override
  String get punishmentTitle => 'Punishments';

  @override
  String get punishmentNoticeLocked =>
      'This notice stays until the punishment expires';

  @override
  String get punishmentCreate => 'Add punishment';

  @override
  String get punishmentKindLabel => 'Type';

  @override
  String get punishmentKindWarn => 'Warning';

  @override
  String get punishmentKindMute => 'Mute';

  @override
  String get punishmentKindBan => 'Ban (read-only)';

  @override
  String get punishmentKindBanFull => 'Full ban';

  @override
  String get punishmentReasonLabel => 'Reason (required)';

  @override
  String get punishmentReasonRequired => 'A reason is required';

  @override
  String get punishmentDurationLabel => 'Duration';

  @override
  String get punishmentDurationPermanent => 'Permanent';

  @override
  String get punishmentRevoke => 'Revoke';

  @override
  String get punishmentActive => 'Active';

  @override
  String get punishmentInactive => 'Inactive';

  @override
  String get punishmentEmpty => 'No punishment records';

  @override
  String get punishmentCreateSuccess => 'Punishment applied';

  @override
  String get punishmentCreateFailed => 'Operation failed';

  @override
  String get notificationFilterAll => 'All';

  @override
  String get notificationFilterImportant => 'Important';

  @override
  String get notificationFilterTicket => 'Tickets';

  @override
  String get notificationPriorityEmpty => 'No important notifications';

  @override
  String get notificationPriorityEmptyHint =>
      'Announcements and routine updates are under All or their own pages';

  @override
  String notificationPriorityMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more notifications',
      one: '1 more notification',
    );
    return '$_temp0';
  }

  @override
  String notificationSummary(int total, int unread) {
    return '$total notifications · $unread unread';
  }

  @override
  String get notificationEmptyDescription =>
      'Announcements, punishments, friend requests and other system notices appear here';

  @override
  String get notificationViewAll => 'View all notifications';

  @override
  String get notificationNoMore => 'No more notifications';

  @override
  String get notificationCategoryOther => 'Other';

  @override
  String get notificationLockedBadge => 'Locked';

  @override
  String get notificationUnreadBadge => 'Unread';

  @override
  String get notificationFilterSystem => 'System';

  @override
  String get notificationFilterForum => 'Forum';

  @override
  String get notificationFilterFriend => 'Friends';

  @override
  String get notificationFilterGroup => 'Groups';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'yesterday';

  @override
  String timeDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get draftsEmpty => 'No drafts';

  @override
  String get draftsEmptyHint =>
      'Drafts are saved locally while you edit a post';

  @override
  String get draftsDelete => 'Delete draft';

  @override
  String get draftsDeleteConfirm => 'This cannot be undone. Delete this draft?';

  @override
  String draftsUpdatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String draftsAttachmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attachments',
      one: '1 attachment',
    );
    return '$_temp0';
  }

  @override
  String get commonFailedOperation => 'Operation failed, please retry';

  @override
  String get commonLoadFailed => 'Failed to load';

  @override
  String get commonRetryLater => 'Please try again later';

  @override
  String get commonUserNotFound => 'User not found';

  @override
  String get commonFileReadError => 'Cannot read file';

  @override
  String get chatLoading => 'Loading...';

  @override
  String get chatInputNotConnected => 'Not connected to chat server';

  @override
  String get chatInviteAcceptFailed => 'Failed to accept friend request';

  @override
  String get chatInviteRejectFailed => 'Failed to reject friend request';

  @override
  String get userProfileFriendRequestHint => 'Say hello...';

  @override
  String userProfileFriendRequestSent(String username) {
    return 'Friend request sent to $username';
  }

  @override
  String get userProfileFriendRequestFailed => 'Failed to send friend request';

  @override
  String get settingsCategoryConnection => 'Connection';

  @override
  String get settingsCategoryStorage => 'Storage';

  @override
  String get settingsLocalStorageTitle => 'Local storage';

  @override
  String get settingsCallRingtoneTitle => 'Call ringtone';

  @override
  String get settingsCallRingtoneDesc =>
      'Play the ringtone for incoming calls. Turning it off keeps the call notification and vibration.';

  @override
  String get settingsNotifyWithHaptic => 'Haptic Feedback on Notification';

  @override
  String get settingsNotifyWithHapticDescription =>
      'Trigger haptic feedback when a new in-app notification arrives';

  @override
  String get settingsLockscreenReplyTitle => 'Quick Reply on Lock Screen';

  @override
  String get settingsLockscreenReplyDesc =>
      'Reply to messages directly from the notification while the device is locked. Message content will be visible on the lock screen';

  @override
  String get settingsMediaProxy => 'Media Proxy';

  @override
  String get settingsMediaProxyDescription =>
      'Runs a local HTTP proxy to cache and stream media files for smoother playback';

  @override
  String get settingsMediaProxyUnsupported => 'Not supported on this platform';

  @override
  String get settingsForceExplicitSyncTitle =>
      'Force explicit sync on chat entry';

  @override
  String get settingsForceExplicitSyncDesc =>
      'Always fetch updates with the sync indicator when opening a chat (original behavior)';

  @override
  String get settingsExplicitSyncCooldownTitle => 'Explicit sync interval';

  @override
  String get settingsExplicitSyncCooldownDesc =>
      'Time since the last entry-triggered sync before opening a chat shows the sync indicator again';

  @override
  String get settingsSeconds10 => '10 seconds';

  @override
  String get settingsSeconds30 => '30 seconds';

  @override
  String get settingsSeconds60 => '1 minute';

  @override
  String get settingsSeconds120 => '2 minutes';

  @override
  String get settingsSeconds300 => '5 minutes';

  @override
  String get settingsStorageUsed => 'Storage used';

  @override
  String get settingsStorageFree => 'Free';

  @override
  String get settingsStorageUnavailable =>
      'Disk info is not available on this platform';

  @override
  String get settingsChatStorage => 'Chat Message Storage';

  @override
  String get settingsChatStorageDescription =>
      'View and manage locally stored chat messages';

  @override
  String get settingsCloudFiles => 'Cloud Files';

  @override
  String get settingsCloudFilesDescription =>
      'Manage files uploaded to the server';

  @override
  String get settingsAppCache => 'App Cache';

  @override
  String get settingsMediaCache => 'Media Proxy Cache';

  @override
  String get settingsFlutterCache => 'Flutter Cache';

  @override
  String get settingsClearAllCache => 'Clear all caches';

  @override
  String get settingsClearCache => 'Clear';

  @override
  String get settingsCacheCleared => 'Cache cleared';

  @override
  String get settingsEnableAnimationsTitle => 'Animations';

  @override
  String get settingsEnableAnimationsDesc =>
      'Enable page and interface animations';

  @override
  String get settingsLayoutModeTitle => 'Layout Mode';

  @override
  String get settingsLayoutModeDesc => 'Choose between wide or narrow layout';

  @override
  String get settingsLayoutModeAuto => 'Auto';

  @override
  String get settingsLayoutModeForceWide => 'Force Wide';

  @override
  String get settingsLayoutModeForceNarrow => 'Force Narrow';

  @override
  String get settingsWideThresholdTitle => 'Wide Screen Threshold';

  @override
  String get settingsWideThresholdDesc =>
      'Switch to the wide layout when the window width reaches this value (only in Auto mode)';

  @override
  String get settingsSplitThresholdTitle => 'Split View Threshold';

  @override
  String get settingsSplitThresholdDesc =>
      'Place the list and the detail side by side only once the window is this wide (only in Auto mode)';

  @override
  String settingsWideThresholdValue(Object px) {
    return '$px px';
  }

  @override
  String get settingsSinglePageStyleTitle => 'Single-page style';

  @override
  String get settingsSinglePageStyleDesc =>
      'Do not split the forum section: use the single-page list-to-detail navigation instead';

  @override
  String get settingsForumHideEmptyPaneTitle =>
      'Hide the forum pane when empty';

  @override
  String get settingsForumHideEmptyPaneDesc =>
      'Keep the forum list and the forum detail full-width; split only while a post is open, and restore when it closes';

  @override
  String get settingsCommandPaletteTitle => 'Command palette';

  @override
  String get settingsCommandPaletteDesc =>
      'Open the command palette with Ctrl/Cmd+K on desktop (on by default; nothing can summon it once off)';

  @override
  String get settingsWeakNetworkTitle => 'Weak network mode';

  @override
  String get settingsWeakNetworkDesc =>
      'Use periodic synchronization when the connection is unstable';

  @override
  String get settingsSyncModeTitle => 'Sync mode';

  @override
  String get settingsSyncModeDesc =>
      'Full sync keeps every chat complete offline. Browsing mode syncs only the chats you open (offline completeness not guaranteed).';

  @override
  String get settingsSyncModeFull => 'Full sync';

  @override
  String get settingsSyncModeBrowsing => 'Browsing only';

  @override
  String get settingsDataSavingTitle => 'Data saving mode';

  @override
  String get settingsDataSavingDesc => 'Load media only after you tap it';

  @override
  String get settingsThumbnailPreviewTitle => 'Use thumbnails in chats';

  @override
  String get settingsThumbnailPreviewDesc =>
      'Load server-generated thumbnails in chat bubbles; the original image loads only when opened (saves data)';

  @override
  String get settingsAutoOriginalImageTitle =>
      'Load small images in full quality';

  @override
  String get settingsAutoOriginalImageDesc =>
      'Images up to the selected size skip the thumbnail and load the original directly';

  @override
  String get settingsAutoOriginalOff => 'Off';

  @override
  String get settingsAutoOriginalMb1 => '1 MB';

  @override
  String get settingsAutoOriginalMb2 => '2 MB';

  @override
  String get settingsAutoOriginalMb5 => '5 MB';

  @override
  String get settingsAutoOriginalMb10 => '10 MB';

  @override
  String get settingsImageCompressionTitle => 'Compress images before sending';

  @override
  String get settingsImageCompressionDesc =>
      'Re-encode images locally before upload (longest edge 1920, lossy) to save data and storage';

  @override
  String get settingsImageCompressionQualityTitle => 'Compression quality';

  @override
  String get settingsImageCompressionQualityDesc =>
      'Lower values produce smaller files with more visible quality loss';

  @override
  String get settingsIpOverrideTitle => 'IP override mode';

  @override
  String get settingsIpOverrideDesc =>
      'Connect to configured IPs while keeping the original host for TLS';

  @override
  String get settingsIpOverrideOff => 'Off';

  @override
  String get settingsIpOverrideMixed => 'Selected domains';

  @override
  String get settingsIpOverrideComplete => 'All connections';

  @override
  String get settingsIpOverrideDomainsTitle => 'Override domains';

  @override
  String get settingsIpOverrideDomainsDesc => 'One domain per line';

  @override
  String get settingsIpOverrideEntriesTitle => 'Override IPs';

  @override
  String get settingsIpOverrideEntriesDesc => 'One IP or IP:port per line';

  @override
  String get settingsIpOverrideNoEntry => 'No override IP configured';

  @override
  String get settingsConnectionStatusTitle => 'Connection status';

  @override
  String get settingsConnectionStatusDesc =>
      'View connection status and run a self-check';

  @override
  String get settingsConnectivitySelfCheckTitle => 'Connectivity self-check';

  @override
  String get settingsConnectivitySelfCheckDesc =>
      'Test server and configured IP endpoints';

  @override
  String get settingsConnectivityFailed => 'Connection failed';

  @override
  String get chatSearchAllMessages => 'Search all chats';

  @override
  String get chatExportTitle => 'Export chat history';

  @override
  String get chatExportJson => 'Export JSON';

  @override
  String get chatExportCsv => 'Export CSV';

  @override
  String get chatExportSuccess => 'Chat history exported';

  @override
  String get chatExportEmpty => 'No messages to export';

  @override
  String get settingsResetStatsRooms => 'Rooms';

  @override
  String get settingsResetStatsMessages => 'Messages';

  @override
  String get settingsResetStatsSize => 'Database size';

  @override
  String get settingsDatabaseExport => 'Export local database';

  @override
  String get settingsDatabaseImport => 'Import local database';

  @override
  String get settingsDatabaseExportSuccess => 'Local database exported';

  @override
  String settingsDatabaseImportSuccess(int count) {
    return 'Imported $count messages';
  }

  @override
  String get settingsLocalDatabase => 'Local Database';

  @override
  String get settingsOpenDatabaseFolder => 'Open database folder';

  @override
  String get settingsLocalDatabaseSize => 'Local message database';

  @override
  String get settingsResetLocalMessages => 'Reset local messages';

  @override
  String get settingsResetLocalMessagesConfirm =>
      'Delete all locally cached messages from this client. Server messages are not affected.';

  @override
  String get settingsNoLocalMessages => 'No locally stored messages';

  @override
  String settingsLocalMessageCount(int count, String size) {
    return '$count messages · $size';
  }

  @override
  String get maxCachedRooms => 'Cached chat rooms';

  @override
  String get maxCachedRoomsDesc =>
      'Maximum chat rooms kept in memory. When exceeded, the least recently used room is evicted';

  @override
  String maxCachedRoomsCount(Object count) {
    return '$count rooms';
  }

  @override
  String get settingsAutoLoadStickersTitle => 'Auto-load stickers';

  @override
  String get settingsAutoLoadStickersDesc =>
      'Download and cache sticker images automatically. When off, tap a sticker to load it.';

  @override
  String get settingsChatStickerRecentTabTitle =>
      'Show recent tab in chat sticker panel';

  @override
  String get settingsChatStickerRecentTabDesc =>
      'When off, the sticker panel in chat hides the recent tab and shows only sticker packs.';

  @override
  String get settingsClearStickerCache => 'Clear sticker cache';

  @override
  String get settingsClearStickerCacheDescription =>
      'Delete locally cached sticker images.';

  @override
  String get settingsClearLocalMessages => 'Clear';

  @override
  String get stickerMarketTitle => 'Stickers';

  @override
  String get stickerSortByDate => 'Sort by date';

  @override
  String get stickerSortByUsage => 'Sort by popularity';

  @override
  String get stickerMarketTab => 'Market';

  @override
  String get stickerOwnedTab => 'Owned';

  @override
  String get stickerSearchHint => 'Search sticker packs';

  @override
  String get stickerRemovePack => 'Remove pack';

  @override
  String get stickerAddPack => 'Add pack';

  @override
  String get stickerMyPacks => 'My sticker packs';

  @override
  String stickerCountLabel(int count) {
    return '$count stickers';
  }

  @override
  String get stickerCreatePack => 'Create sticker pack';

  @override
  String get stickerPackName => 'Name';

  @override
  String get stickerPackPrefix => 'Prefix';

  @override
  String get stickerPackDescription => 'Description';

  @override
  String get stickerPackCreate => 'Create';

  @override
  String get stickerAddSticker => 'Add sticker';

  @override
  String get stickerSlugLabel => 'Code';

  @override
  String get stickerNameLabel => 'Sticker name';

  @override
  String get stickerTokenHelper =>
      'Chinese characters, letters, digits, _ and - are supported';

  @override
  String get stickerAdd => 'Add';

  @override
  String get stickerDeletePack => 'Delete pack';

  @override
  String get stickerDeletePackConfirm =>
      'Delete this pack? All stickers in it will be removed.';

  @override
  String get stickerDeletePackFailed => 'Failed to delete pack';

  @override
  String get stickerDeleteStickerFailed => 'Failed to delete sticker';

  @override
  String get forumSearchTitle => 'Search forums';

  @override
  String get forumSearchPostsTitle => 'Search posts';

  @override
  String get forumSearchHint => 'Search forums or posts';

  @override
  String get forumSearchCurrentForumHint => 'Search posts in this forum';

  @override
  String get forumSearchForumsHeader => 'Forums';

  @override
  String get forumSearchPostsHeader => 'Posts';

  @override
  String get stickerNoPacks => 'No sticker packs';

  @override
  String get stickerRecent => 'Recent';

  @override
  String get stickerPacks => 'Packs';

  @override
  String get stickerNoRecentStickers => 'No recently used stickers';

  @override
  String get stickerBrowseMarket => 'Browse sticker market';

  @override
  String get stickerLoadError => 'Failed to load, tap to retry';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get groupSearchTitle => 'Search Groups';

  @override
  String get groupSearchHint => 'Search Group';

  @override
  String get groupSearchTooltip => 'Search Groups';

  @override
  String get groupSearchStartHint => 'Start searching for groups';

  @override
  String get groupSearchNotFound => 'No groups found';

  @override
  String get groupProfileTitle => 'Group Profile';

  @override
  String get groupProfileIntroduction => 'Group Introduction';

  @override
  String get groupProfileEnterHint => 'Join Hint';

  @override
  String get groupProfileGroupId => 'Group ID';

  @override
  String get groupProfileGroupIdCopied => 'Group ID copied';

  @override
  String groupProfileMembers(int count) {
    return 'Members: $count';
  }

  @override
  String get groupProfileRequireReview => 'Admin approval required';

  @override
  String get groupProfileRequireReviewNo => 'No admin approval required';

  @override
  String get groupProfileJoin => 'Join Group';

  @override
  String get groupProfileJoinSuccess => 'Joined the group';

  @override
  String get groupProfileJoinPending =>
      'Application submitted, pending admin approval';

  @override
  String get groupJoinMessageTitle => 'Join Request Message';

  @override
  String get groupJoinMessageHint =>
      'Optional: tell admins why you want to join';

  @override
  String get groupInviteMessageTitle => 'Invitation Message';

  @override
  String get groupInviteMessageHint => 'Optional: note for reviewers';

  @override
  String get groupProfileJoinFailed => 'Failed to join the group';

  @override
  String get groupProfileAlreadyMember => 'Already a member';

  @override
  String get groupProfileNotFound => 'Group not found';

  @override
  String get groupProfileCreator => 'Group Creator';

  @override
  String get groupProfileInviteOnly => 'Invite only';

  @override
  String get groupProfilePreviewSection => 'Message preview';

  @override
  String get groupProfilePreviewHint =>
      'Only public messages are shown. Join the group to chat.';

  @override
  String get groupProfilePreviewEmpty => 'No messages to preview yet';

  @override
  String get groupProfilePreviewLoadOlder => 'Load earlier messages';

  @override
  String get forwardSearchTitle => 'Forward';

  @override
  String get forwardSearchHint => 'Search users and groups';

  @override
  String get forwardSearchNotFound => 'No results found';

  @override
  String get forwardConfirmTitle => 'Forward this message?';

  @override
  String forwardConfirmContent(String name) {
    return 'Forward this message to $name?';
  }

  @override
  String get forwardWhereTitle => 'Where to go after forwarding?';

  @override
  String get forwardGoToTarget => 'Go to this chat';

  @override
  String get forwardStay => 'Stay in current chat';

  @override
  String get forwardSending => 'Forwarding...';

  @override
  String get forwardSuccess => 'Forwarded';

  @override
  String get forwardFailed => 'Forward failed';

  @override
  String get updateAvailableTitle => 'New version available';

  @override
  String updateAvailableMessage(String currentVersion, String remoteVersion) {
    return 'Current version: $currentVersion\nLatest version: $remoteVersion\nUpdate now?';
  }

  @override
  String get updateNow => 'Update now';

  @override
  String get updateLater => 'Later';

  @override
  String get updateDownloading => 'Downloading update...';

  @override
  String get updateChangelogTitle => 'Changelog';

  @override
  String get updateChangelogViewFull => 'View full changelog';

  @override
  String get updateDownloadedTitle => 'Download complete';

  @override
  String get updateExtractHint =>
      'Update downloaded. Please extract the archive manually and replace the app to complete the update.';

  @override
  String get updateDmgHint =>
      'The disk image has been downloaded and mounted. Drag the app into the Applications folder to replace the old version, then reopen it.';

  @override
  String get updateDownloadFailedTitle => 'Download failed';

  @override
  String get updateDownloadFailedMessage =>
      'Update download failed. Please check your network and try again.';

  @override
  String get updateDownloadStartTitle => 'Start update download';

  @override
  String updateApkSaveHint(String apkPath) {
    return 'The APK will be saved to:\n$apkPath';
  }

  @override
  String get updateManualTitle => 'Get the update manually';

  @override
  String updateManualMessage(String pageUrl) {
    return 'On this platform the installation is managed by the package manager or the system, so the app will not overwrite its own files.\n\nPlease get the new version from:\n$pageUrl';
  }

  @override
  String get updateOpenReleasePage => 'Open release page';

  @override
  String get updateInstalling => 'Installing update...';

  @override
  String get updateInstallFailedTitle => 'Install failed';

  @override
  String get updateInstallFailedMessage =>
      'The update could not be installed. Please download and install it again from the release page.';

  @override
  String get updateLinuxInstalledTitle => 'Update installed';

  @override
  String updateLinuxInstalledMessage(String path) {
    return 'The new version has been installed to:\n$path\nPlease restart the app to use it.';
  }

  @override
  String get updateSetupTitle => 'Update settings';

  @override
  String get updateSetupHeadline => 'Stay up to date';

  @override
  String get updateSetupIntro =>
      'TouchFish Client can check whether a newer version exists when it starts. Only the version number is read; no device information is uploaded.';

  @override
  String get updateAutoCheckTitle => 'Check for updates automatically';

  @override
  String get updateAutoCheckDescription =>
      'Reads the latest version once per launch and only notifies you when there is something new.';

  @override
  String get updateSetupCurrentVersion => 'Current version';

  @override
  String get updateSetupFootNote =>
      'You can change this at any time in Settings → About, where you can also check for updates manually.';

  @override
  String get updateSetupContinue => 'Continue';

  @override
  String get updateSetupSkip => 'Skip';

  @override
  String get aboutUpdateSection => 'Updates';

  @override
  String get aboutLatestVersion => 'Latest version';

  @override
  String get aboutUpdateChecking => 'Checking...';

  @override
  String get aboutUpdateUnavailable => 'Unavailable';

  @override
  String get aboutUpdateUpToDate => 'Up to date';

  @override
  String get aboutUpdateAvailable => 'New version available';

  @override
  String aboutUpdateLatestValue(String version, String status) {
    return '$version · $status';
  }

  @override
  String get aboutUpdateChangesTitle => 'What\'s new';

  @override
  String get aboutUpdateCheckNow => 'Check for updates';

  @override
  String get aboutUpdateCheckNowDescription =>
      'Check right now instead of waiting for the next launch';

  @override
  String get aboutUpdateCheckFailed => 'Could not reach the update server';

  @override
  String get debugForceUpdate => 'Force update flow';

  @override
  String get debugForceUpdateDescription =>
      'Runs the update prompt and download flow even when this build is already the latest';

  @override
  String get domainTrustLinkWarningTitle => 'Confirm Navigation';

  @override
  String get domainTrustLinkUntrustedMessage =>
      'This link points to an untrusted domain. Only continue if you are sure the link is safe.';

  @override
  String get domainTrustLinkHttpWarning =>
      'This link uses insecure HTTP (not HTTPS). Data may be intercepted or tampered with.';

  @override
  String get domainTrustOpenAnyway => 'Open Anyway';

  @override
  String get domainTrustCopyLink => 'Copy Link';

  @override
  String get domainTrustAddToTrustedDomains =>
      'Add this domain to trusted domains';

  @override
  String get domainTrustImageBlockedTitle =>
      'Image from untrusted domain blocked';

  @override
  String get domainTrustImageBlockedDesc =>
      'To protect your privacy, images from untrusted domains are not loaded.';

  @override
  String get domainTrustLoadImage => 'Load Image';

  @override
  String get domainTrustInfoTitle => 'About Domain Protection';

  @override
  String get domainTrustInfoBody =>
      'Third-party sites may record or leak your visit data (such as your IP address) and engage in violations; they are not managed by TouchFish.\n\nEven if you do not actively visit a link, TouchFish Client\'s automatic loading may still generate network requests.\n\nTo protect your data, starting from version 0.0.2, TouchFish Client no longer loads external images or opens external links by default.\n\nIf you trust a site, you can configure it as a trusted domain under Settings - Connection to allow TouchFish Client to load it automatically.\n\nIf you do not need this protection, you can disable it under Settings - Connection.';

  @override
  String get settingsDomainTrustImageBlockTitle => 'Image loading protection';

  @override
  String get settingsDomainTrustImageBlockDesc =>
      'Block images loaded from untrusted domains';

  @override
  String get settingsDomainTrustLinkWarningTitle =>
      'Link navigation protection';

  @override
  String get settingsDomainTrustLinkWarningDesc =>
      'Warn before opening links from untrusted domains';

  @override
  String get settingsTrustedDomainsTitle => 'Trusted Domains';

  @override
  String get settingsTrustedDomainsDesc =>
      'One domain per line, e.g. example.com or *.example.com. The current server is always trusted.';

  @override
  String get settingsTrustedDomainsReset => 'Reset to Default';

  @override
  String get settingsTrustedDomainsResetConfirm =>
      'This clears your custom trusted domains and restores the built-in default list. Sites you already trusted will ask for confirmation again.';

  @override
  String get settingsRsaKeysTitle => 'RSA Key Management';

  @override
  String get settingsRsaKeysDesc =>
      'Manage saved server RSA public keys and view the current server key SHA';

  @override
  String get rsaKeyManagement => 'RSA Key Management';

  @override
  String get rsaKeyManagementDescription =>
      'Manage saved server RSA public keys and key SHAs. Saving the server key on first connection is recommended; the client verifies the key on every connection to protect against man-in-the-middle attacks.';

  @override
  String get rsaCurrentServerSection => 'Current Server';

  @override
  String get rsaSavedKeysSection => 'Saved Keys';

  @override
  String get rsaUnknownServer => 'Unknown server';

  @override
  String get rsaSavedKeySha => 'Saved key SHA';

  @override
  String get rsaViewCurrentSha => 'View Current Key SHA';

  @override
  String get rsaSaveCurrentKey => 'Save Current Key';

  @override
  String rsaSaveCurrentKeySuccess(String sha) {
    return 'Current server key saved. SHA: $sha';
  }

  @override
  String get rsaFetchFailed =>
      'Failed to fetch the server RSA key. Check your network connection.';

  @override
  String get rsaNoSavedKeys => 'No RSA keys saved yet';

  @override
  String get rsaViewPublicKey => 'View Public Key';

  @override
  String get rsaCopySha => 'Copy SHA';

  @override
  String get rsaCopyPublicKey => 'Copy Public Key';

  @override
  String get rsaDeleteKey => 'Delete Key';

  @override
  String rsaDeleteKeyConfirm(String authority) {
    return 'Delete the saved RSA key for server $authority? The key will no longer be verified after deletion.';
  }

  @override
  String get rsaCopied => 'Copied';

  @override
  String get rsaPublicKey => 'Public Key';

  @override
  String get rsaKeySha => 'Key SHA';

  @override
  String get rsaSaveKey => 'Save Key';

  @override
  String get rsaDontSave => 'Don\'t Save';

  @override
  String get rsaDisconnectServer => 'Disconnect from Server';

  @override
  String get rsaFirstConnectTitle =>
      'This appears to be your first connection to this server. Save the RSA encryption key?';

  @override
  String get rsaFirstConnectMessage =>
      'Once saved, the client verifies the server key on every connection to protect against man-in-the-middle attacks.';

  @override
  String get rsaKeyChangedTitle => 'Warning: Server RSA Encryption Key Changed';

  @override
  String get rsaNewKeySha => 'New RSA key SHA';

  @override
  String get rsaOldKeySha => 'Old RSA key SHA';

  @override
  String get rsaKeyChangedMessage =>
      'Note: A MitM attacker could tamper with the RSA key to intercept communications between you and the server. Please confirm the key change with the server administrator!';

  @override
  String get rsaReplaceKey => 'Replace with New Key';

  @override
  String get rsaInvalidPem => 'Invalid RSA public key (PEM format)';

  @override
  String get rsaPemFieldLabel => 'RSA Public Key (PEM)';

  @override
  String get rsaPemFieldHint =>
      'Paste the server RSA public key (optional). Once bound, the client uses this key for encrypted communication and no longer fetches it from the server.';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get forgotPasswordHint =>
      'Enter the email registered to your account. We will send a verification code to reset your password.';

  @override
  String get forgotPasswordEmailLabel => 'Registered email';

  @override
  String get forgotPasswordEmailRequired => 'Please enter your email';

  @override
  String get forgotPasswordSendCode => 'Send Code';

  @override
  String get forgotPasswordResend => 'Resend';

  @override
  String get forgotPasswordCodeSent =>
      'Verification code sent. Check your email.';

  @override
  String get forgotPasswordCodeSendFailed => 'Failed to send verification code';

  @override
  String get forgotPasswordCodeLabel => 'Verification code';

  @override
  String get forgotPasswordCodeRequired => 'Please enter the verification code';

  @override
  String get forgotPasswordSubmit => 'Reset Password';

  @override
  String get forgotPasswordSuccess => 'Password reset successfully';

  @override
  String get forgotPasswordFailed =>
      'Password reset failed. Check the code or email.';

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get changePasswordOldPwd => 'Current password';

  @override
  String get changePasswordOldPwdRequired =>
      'Please enter your current password';

  @override
  String get changePasswordNewPwd => 'New password';

  @override
  String get changePasswordNewPwdRequired => 'Please enter a new password';

  @override
  String get changePasswordConfirmPwd => 'Confirm new password';

  @override
  String get changePasswordConfirmPwdRequired =>
      'Please confirm the new password';

  @override
  String get changePasswordMismatch => 'Passwords do not match';

  @override
  String get changePasswordSubmit => 'Change Password';

  @override
  String get changePasswordSuccess => 'Password changed';

  @override
  String get changePasswordFailed =>
      'Failed to change password. Check your current password.';

  @override
  String get groupIntroductionLabel => 'Group Introduction';

  @override
  String get groupIntroductionHelp => 'Shown on the group profile page';

  @override
  String get groupIntroductionUpdated => 'Group introduction updated';

  @override
  String get forumRemoveMemberFailed => 'Failed to remove member';

  @override
  String get forumMemberRoleFailed => 'Failed to update role';

  @override
  String get fileCacheTitle => 'File cache (offline ready)';

  @override
  String fileCacheCountSummary(String size, int count) {
    return '$size · $count files';
  }

  @override
  String get fileCacheSettingsTitle => 'File cache settings';

  @override
  String get fileCacheLimitTitle => 'Cache size limit';

  @override
  String get fileCacheUnlimited => 'Unlimited';

  @override
  String get fileCacheDescription =>
      'The file cache stores images, videos and other files so they can be viewed offline. You can set a size cap or turn the limit off.';

  @override
  String get fileCacheLimitDialogTitle => 'Set cache size limit';

  @override
  String get fileCacheLimitFieldLabel => 'Cache size (MB)';

  @override
  String get fileCacheLimitFieldHint => 'Enter 0 for no limit';

  @override
  String get fileSaveToLocal => 'Save to local';

  @override
  String get fileSaveToLocalDescription =>
      'Save into the downloads folder; not affected by cache cleanup';

  @override
  String get callCalling => 'Calling…';

  @override
  String get callStartVideo => 'Video call';

  @override
  String get callConnecting => 'Connecting…';

  @override
  String get callIncoming => 'Incoming video call';

  @override
  String get callNotificationTitle => 'Incoming call';

  @override
  String callNotificationBody(String name) {
    return '$name is calling you';
  }

  @override
  String get callInviteTitle => 'Incoming video call';

  @override
  String get callInviteSubtitle => 'Invites you to a video call';

  @override
  String get callIgnore => 'Ignore';

  @override
  String get callWaitingForPeer => 'Waiting for the peer…';

  @override
  String get callAccept => 'Accept';

  @override
  String get callDecline => 'Decline';

  @override
  String get callMute => 'Mute';

  @override
  String get callUnmute => 'Unmute';

  @override
  String get callCameraOff => 'Camera off';

  @override
  String get callCameraOn => 'Camera on';

  @override
  String get callHangup => 'Hang up';

  @override
  String get callClose => 'Close';

  @override
  String get callNoActiveCall => 'No active call';

  @override
  String get callEnded => 'Call ended';

  @override
  String get callPeerOffline => 'Peer is offline';

  @override
  String get callPeerBusy => 'Peer is in another call';

  @override
  String get callPeerDeclined => 'Peer declined the call';

  @override
  String get callNoAnswer => 'No one answered';

  @override
  String get callNotFriends => 'You are not friends with this user';

  @override
  String get callServerLimited => 'Too many requests, please try later';

  @override
  String get callInvalidRequest => 'Invalid call request';

  @override
  String get callConnectFailed => 'Connection failed';

  @override
  String get callMediaUnavailable => 'Camera or microphone unavailable';

  @override
  String get callCancelled => 'Call cancelled';

  @override
  String get callEndError => 'Call failed';

  @override
  String get callSwitchCamera => 'Switch camera';

  @override
  String get callCameraListFailed => 'Unable to read the camera list';

  @override
  String get callCameraSwitchFailed => 'Could not switch camera';

  @override
  String get callCameraBusy =>
      'That camera is unavailable (it may be in use by another app); the previous picture is kept';

  @override
  String get callCameraNoChannel =>
      'This call has no video channel (the camera was unavailable when it started). Hang up and call again.';

  @override
  String get callNoAvailableCameras => 'No camera available';

  @override
  String callCameraLabel(int index) {
    return 'Camera $index';
  }

  @override
  String get settingsAllowMultiInstanceTitle => 'Allow multiple instances';

  @override
  String get settingsAllowMultiInstanceDesc =>
      'Allow running several app instances at once. The same account on the same server can still only be signed in by one instance. Takes effect after restart.';

  @override
  String get settingsCallFullScreenTitle => 'Full-screen call page on desktop';

  @override
  String get settingsCallFullScreenDesc =>
      'Off: the call floats in a draggable, resizable panel inside the main window so you can keep chatting. On: use the full-window call page.';

  @override
  String get loginErrorDuplicateInstance =>
      'This account is already signed in on this server by another instance.';

  @override
  String get sessionRestoreDuplicateMessage =>
      'This account is already signed in on this server by another instance, so the saved session was not restored here.';

  @override
  String get errorCodeAuthTokenExpired => 'Login session has expired';

  @override
  String get errorCodeAuthFailed => 'Authentication failed';

  @override
  String get errorCodeAuthTokenLimitReached =>
      'Maximum number of active sessions reached';

  @override
  String get errorCodeAuthNotAuthenticated => 'Authentication required';

  @override
  String get errorCodePermissionDenied =>
      'You do not have permission to perform this action';

  @override
  String get errorCodeValidationInvalidRequest =>
      'Request parameters are invalid';

  @override
  String get errorCodeResourceNotFound => 'Requested resource was not found';

  @override
  String get errorCodeResourceUserNotFound => 'User does not exist';

  @override
  String get errorCodeResourceUnavailable => 'Resource is unavailable';

  @override
  String get errorCodeAuthCannotRevokeCurrent =>
      'Cannot revoke the current session token';

  @override
  String get errorCodePermissionNotFriends => 'Users are not friends';

  @override
  String get errorCodePermissionNotGroupMember =>
      'User is not a member of this group';

  @override
  String get errorCodeResourceGroupNotFound => 'Group does not exist';

  @override
  String get errorCodeResourceUserBanned => 'User account is banned';

  @override
  String get errorCodeValidationInvalidUid => 'User ID is invalid';

  @override
  String get errorCodeValidationInvalidFilename => 'Filename is invalid';

  @override
  String get errorCodeValidationExtensionNotAllowed =>
      'File extension is not allowed';

  @override
  String get errorCodeValidationInvalidFileHash => 'File hash is invalid';

  @override
  String get errorCodeValidationInvalidChunkParameters =>
      'Chunk parameters are invalid';

  @override
  String get errorCodeValidationInvalidBase64 => 'Base64 data is invalid';

  @override
  String get errorCodeValidationInvalidTarget => 'Message target is invalid';

  @override
  String get errorCodeValidationInvalidQuote => 'Quoted message is invalid';

  @override
  String get errorCodeValidationInvalidCallId => 'Call ID is invalid';

  @override
  String get errorCodeValidationMessageTooLong => 'Message is too long';

  @override
  String get errorCodeValidationRequestMessageTooLong =>
      'Request message is too long';

  @override
  String get errorCodeValidationMissingParameter =>
      'A required parameter is missing';

  @override
  String get errorCodeFileNotOwned => 'You do not own this file';

  @override
  String get errorCodeFileUnavailable => 'File is unavailable';

  @override
  String get errorCodeFileTooLarge => 'File exceeds the maximum size';

  @override
  String get errorCodeFileChunkTooLarge => 'Chunk exceeds the maximum size';

  @override
  String get errorCodeFileStorageQuotaExceeded =>
      'Storage quota has been exceeded';

  @override
  String get errorCodeFileTooManyUploads => 'Too many concurrent uploads';

  @override
  String get errorCodeFileDecodeFailed => 'File data could not be decoded';

  @override
  String get errorCodeFileMissingFileId => 'file_id is required';

  @override
  String get errorCodeFileInvalidFileId => 'File ID is invalid';

  @override
  String get errorCodeFileChunkTotalMismatch =>
      'Chunk total does not match the upload';

  @override
  String get errorCodeFileMissingChunk => 'One or more file chunks are missing';

  @override
  String get errorCodeFileWriteFailed => 'File could not be written';

  @override
  String get errorCodeFileDirectoryCreationFailed =>
      'Upload directory could not be created';

  @override
  String get errorCodeFileChunkInfoFailed =>
      'Chunk information could not be recorded';

  @override
  String get errorCodeFileChunkReadFailed =>
      'Chunk information could not be read';

  @override
  String get errorCodeFileHashVerificationFailed =>
      'File hash verification failed';

  @override
  String get errorCodeFileFinalizationFailed =>
      'File upload finalization failed';

  @override
  String get errorCodeFileReferenceFailed =>
      'File reference could not be created';

  @override
  String get errorCodeFileUploadFailed => 'File upload failed';

  @override
  String get errorCodeStickerUnsupportedType => 'Sticker type is not supported';

  @override
  String get errorCodeStickerTooLarge => 'Sticker exceeds the maximum size';

  @override
  String get errorCodeStickerQuotaExceeded =>
      'Sticker storage quota has been exceeded';

  @override
  String get errorCodeMessageClientMidConflict =>
      'Message client ID conflicts with existing content';

  @override
  String get errorCodeMessageAlreadyRecalled =>
      'Message has already been recalled';

  @override
  String get errorCodeRateLimited => 'Too many requests';

  @override
  String get errorCodeConflict => 'Resource conflict';

  @override
  String get errorCodeServerError => 'Internal server error';

  @override
  String get timeAgoJustNow => 'Just now';

  @override
  String timeAgoMinutes(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String timeAgoHours(int hours) {
    return '${hours}h ago';
  }

  @override
  String timeAgoDays(int days) {
    return '${days}d ago';
  }

  @override
  String timeAgoWeeks(int weeks) {
    return '${weeks}w ago';
  }

  @override
  String timeAgoMonths(int months) {
    return '${months}mo ago';
  }

  @override
  String timeAgoYears(int years) {
    return '${years}y ago';
  }

  @override
  String get suspiciousLoginTitle => 'Suspicious Login Detected';

  @override
  String get suspiciousLoginMessage =>
      'Unusual login activity was detected on your account. If this wasn\'t you, please review your login devices immediately.';

  @override
  String get suspiciousLoginDevice => 'Device';

  @override
  String get suspiciousLoginLocation => 'Location';

  @override
  String get suspiciousLoginTime => 'Time';

  @override
  String get suspiciousLoginDismiss => 'Dismiss';

  @override
  String get suspiciousLoginReviewSessions => 'Review Login Devices';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchTabUsers => 'Users';

  @override
  String get searchTabGroups => 'Groups';

  @override
  String get searchTabMessages => 'Messages';

  @override
  String get searchHint =>
      'Search users, groups or messages (U123 / G123 for exact lookup)';

  @override
  String searchUsersTruncated(int count) {
    return 'Showing the first $count matches. Refine your keyword to narrow it down.';
  }

  @override
  String get searchStartHint => 'Enter keywords to start searching';

  @override
  String get searchNoResults => 'No results found';

  @override
  String get searchInProgress => 'Searching…';

  @override
  String searchMinLengthHint(int count) {
    return 'Enter at least $count characters';
  }

  @override
  String get searchGroupJoinDirect => 'Open to join';

  @override
  String get searchGroupNeedReview => 'Approval required';

  @override
  String get searchGroupInviteOnly => 'Invite only';

  @override
  String searchGroupMemberCount(int count) {
    return '$count members';
  }

  @override
  String get errorCodeValidationSearchKeywordTooShort =>
      'Search keyword is too short';

  @override
  String get errorCodeFeatureDisabledPrivateChat =>
      'Private chat is disabled on this server';

  @override
  String get errorCodeFeatureDisabledGroupChat =>
      'Group chat is disabled on this server';

  @override
  String get errorCodeFeatureDisabledGroupCreate =>
      'Creating groups is disabled on this server';

  @override
  String get errorCodeFeatureDisabledFriendRequest =>
      'Friend requests are disabled on this server';

  @override
  String get errorCodeFeatureDisabledForum =>
      'The forum is disabled on this server';

  @override
  String get errorCodeFeatureDisabledSticker =>
      'Stickers are disabled on this server';

  @override
  String get errorCodeFeatureDisabledAnnouncement =>
      'Announcements are disabled on this server';

  @override
  String get errorCodeFeatureDisabled =>
      'This feature is disabled on this server';

  @override
  String get listNoMore => 'No more';

  @override
  String get chatListEmpty => 'No chats yet';

  @override
  String get contactListEmpty => 'No contacts yet';

  @override
  String get forumMembersEmpty => 'No members yet';

  @override
  String get messageRetrySend => 'Send failed, tap to retry';

  @override
  String get commandPaletteHint => 'Search chats, pages and actions';

  @override
  String get commandPaletteEmpty => 'No matching results';

  @override
  String get adminServerFieldAllowRegister => 'Allow self-service registration';

  @override
  String get adminServerFieldExternalAuthUrl => 'External auth platform URL';

  @override
  String get adminServerFieldPlatformAuthEnabled => 'Enable platform endpoints';

  @override
  String get adminServerFieldPlatformAuthIssuer => 'Platform issuer';

  @override
  String get adminServerFieldPlatformAuthAllowIps =>
      'Platform caller allowlist';

  @override
  String get adminServerFieldPlatformAuthSharedToken => 'Platform shared token';

  @override
  String get adminServerExternalAuthUrlDescription =>
      'TouchFish Auth base URL, e.g. https://auth.example.com. Leave empty to disable external login.';

  @override
  String get adminServerPlatformAuthDescription =>
      'When enabled, /auth/platform/* only accepts allowlisted addresses. Always set the shared token behind a reverse proxy.';

  @override
  String get adminServerAllowRegisterDescription =>
      'When disabled, neither the external platform nor clients can register new accounts. Existing accounts are unaffected.';

  @override
  String get adminServerPlatformAuthTokenConfigured =>
      'Configured. Leave blank to keep it unchanged.';

  @override
  String get adminServerPlatformAuthTokenEmpty => 'Not configured yet';

  @override
  String get adminServerPlatformAuthTokenClear => 'Clear the configured token';

  @override
  String get loginExternalAuth => 'Sign in with TouchFish Auth';

  @override
  String get adminServerPlatformAuthIssuerDescription =>
      'Only verifies the iss claim of platform tokens; must match the platform\'s AUTH_ISSUER exactly. The client login entry uses \"External auth platform URL\" above.';

  @override
  String get loginErrorExternalNotLinked =>
      'This platform account is not linked to a TouchFish account, and auto-creation is disabled on the server.';

  @override
  String get loginErrorExternalTokenInvalid =>
      'The token issued by the auth platform was rejected: check that the server trusts that platform (jwt_external_issuers).';

  @override
  String get loginErrorTicketExchange =>
      'Could not exchange the ticket for a login token. Please retry.';

  @override
  String get loginOr => 'or';

  @override
  String get permissionBatteryTitle => 'Battery optimization must be disabled';

  @override
  String get permissionBatteryMessage =>
      'To keep receiving messages reliably, TouchFish Client needs battery optimization disabled.';

  @override
  String get permissionBatteryDontAskAgain => 'Don\'t ask again';

  @override
  String get permissionBatteryGranted =>
      'Battery optimization is off. Background messages can be received.';

  @override
  String get permissionBatteryStillOn =>
      'Battery optimization is still on. Some systems may delay or drop background messages. You can retry later under Settings - About.';

  @override
  String get permissionGuideTitle => 'Permissions';

  @override
  String get permissionGuideIntro =>
      'TouchFish Client asks for the permissions below only after you confirm. Each one states its purpose; enable only what you need and change it anytime under Settings - About.';

  @override
  String get permissionGuideConfirm => 'Confirm and request';

  @override
  String get permissionGuideSkip => 'Skip';

  @override
  String get permissionStatusTitle => 'Permission status';

  @override
  String get permissionStatusDesc =>
      'Review each permission on this device. Tap to request it or open system settings.';

  @override
  String get permissionStatusGranted => 'Granted';

  @override
  String get permissionStatusDenied => 'Not granted';

  @override
  String get permissionStatusPermanentlyDenied =>
      'Denied, enable in system settings';

  @override
  String get permissionStatusRestricted => 'Restricted by system';

  @override
  String get permissionStatusNotApplicable => 'Not supported on this platform';

  @override
  String get permissionStatusUnknown => 'Unknown';

  @override
  String get permissionStatusActionGrant => 'Request';

  @override
  String get permissionStatusActionSettings => 'Settings';

  @override
  String get permissionNameNotification => 'Notifications';

  @override
  String get permissionReasonNotification =>
      'New message alerts; in-app banners still work without it.';

  @override
  String get permissionNameBattery => 'Battery optimization';

  @override
  String get permissionReasonBattery =>
      'Keeps the background connection alive for timely messages.';

  @override
  String get permissionNameCamera => 'Camera';

  @override
  String get permissionReasonCamera =>
      'Take avatars, send photos and scan QR codes.';

  @override
  String get permissionNameMicrophone => 'Microphone';

  @override
  String get permissionReasonMicrophone =>
      'Record voice messages and voice calls.';

  @override
  String get permissionOnDemand => 'Requested on use';

  @override
  String get permissionRequestFailed => 'Permission request incomplete';

  @override
  String get externalAuthChannelTitle => 'Choose how to sign in';

  @override
  String get externalAuthChannelInApp => 'In-app browser';

  @override
  String get externalAuthChannelInAppHint =>
      'Finish signing in without leaving the app';

  @override
  String get externalAuthChannelBrowser => 'System browser';

  @override
  String get externalAuthChannelBrowserHint =>
      'Reuses the account already signed in to your browser; Google and others block in-app sign-in';

  @override
  String get externalAuthChannelBrowserUnsupported =>
      'This authorization server cannot hand the result back automatically';

  @override
  String get externalAuthManualChannel => 'Enter ticket manually';

  @override
  String get externalAuthManualChannelHint =>
      'Fallback when the automatic hand-back fails: copy the one-time ticket from the authorization page';

  @override
  String get externalAuthManualTitle => 'Enter ticket manually';

  @override
  String get externalAuthManualHint =>
      'Copy the one-time ticket from the authorization page and paste it here to finish signing in.';

  @override
  String get externalAuthManualHintWithOpen =>
      'Tap “Open authorization page” below to sign in; the page then shows a one-time ticket (authorization token). Copy it and paste it into the field below.';

  @override
  String get externalAuthManualFieldLabel =>
      'One-time ticket (authorization token)';

  @override
  String get externalAuthManualPaste => 'Paste from clipboard';

  @override
  String get externalAuthManualOpenPage => 'Open authorization page';

  @override
  String get externalAuthManualOpenFailed =>
      'Could not open the authorization page. Allow pop-ups for this site and try again.';

  @override
  String get externalAuthManualClipboardEmpty =>
      'No usable ticket in the clipboard';

  @override
  String get externalAuthManualConfirm => 'Continue';

  @override
  String get externalAuthAutoReturnFailed =>
      'No automatic hand-back received. Use \"Enter ticket manually\" to continue.';

  @override
  String get externalAuthWaitingBrowser =>
      'Waiting for the browser to hand the ticket back…';

  @override
  String get externalAuthCancelWait => 'Cancel';

  @override
  String get externalAuthWaitingInBrowser =>
      'Finish signing in on the new tab, then return here to continue';

  @override
  String get externalAuthOpenFailed => 'Could not open the authorization page';

  @override
  String externalAuthBlockedScheme(String target) {
    return 'Blocked non-web navigation: $target';
  }

  @override
  String get labelColon => ': ';

  @override
  String get groupJoinRequestApproved => 'Join request approved';

  @override
  String get groupJoinRequestRejected => 'Join request rejected';

  @override
  String get groupJoinRequestAlreadyHandled =>
      'This join request has already been handled by another admin';

  @override
  String get groupJoinRequestExpired => 'This join request is no longer valid';

  @override
  String get groupJoinRequestForbidden =>
      'You do not have permission to handle this join request';

  @override
  String get groupJoinRequestFailed =>
      'Failed to process the join request. Please try again later';

  @override
  String get forwardMessageLabel => 'Forwarded message';

  @override
  String forwardedFrom(String name) {
    return 'Forwarded from $name';
  }

  @override
  String get forwardCompositeMessage => 'Merged forwarded message';

  @override
  String get forwardUnavailable => 'Forwarded content unavailable';

  @override
  String get adminFeatureForward => 'Forward messages';

  @override
  String get adminFeatureForwardDescription =>
      'Allow single-message and merged forwarding.';

  @override
  String get networkErrorUnreachable =>
      'Cannot reach the server. Check the server address or network connection';

  @override
  String get networkErrorTimeout =>
      'Server connection timed out. Check your network and try again';

  @override
  String get networkErrorInvalidResponse =>
      'The server returned unreadable data';

  @override
  String get fileDownloadServerUnreachable =>
      'Cannot reach the file server. Check the server address or network connection';

  @override
  String get fileDownloadTimeout =>
      'File download timed out. Check your network and try again';

  @override
  String get fileDownloadNotFound =>
      'File does not exist or has been cleaned up';

  @override
  String get fileDownloadForbidden =>
      'You do not have permission to download this file';

  @override
  String fileDownloadHttpError(int status) {
    return 'Download failed (HTTP $status)';
  }

  @override
  String get fileDownloadWriteFailed =>
      'Failed to save file. Check disk space or write permissions';

  @override
  String get fileDownloadInvalidUrl => 'Invalid download URL';

  @override
  String get messageUnsupported =>
      'This message type is not supported by the current version. Please try updating.';

  @override
  String get messageUnsupportedViewRaw => 'View raw message';

  @override
  String get messageUnsupportedHideRaw => 'Hide raw message';
}
