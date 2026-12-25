// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Old Chinese (`och`).
class AppLocalizationsOch extends AppLocalizations {
  AppLocalizationsOch([String locale = 'och']) : super(locale);

  @override
  String get appName => 'TouchFish';

  @override
  String get appSubtitle => '今世之即時通訊也';

  @override
  String get welcomeStart => '始用之';

  @override
  String get welcomeFeatureLightweightTitle => '輕簡';

  @override
  String get welcomeFeatureLightweightDesc => '高效而省資材之設也';

  @override
  String get welcomeFeatureMultiplatformTitle => '跨諸臺';

  @override
  String get welcomeFeatureMultiplatformDesc =>
      '通 Windows、macOS、Linux、Android 及 Web 諸平臺';

  @override
  String get welcomeFeatureLanTitle => '毋需公網';

  @override
  String get welcomeFeatureLanDesc => '不假 Internet，域內無礙';

  @override
  String get loginUsername => '名號';

  @override
  String get loginPassword => '密碼';

  @override
  String get loginLogin => '登入';

  @override
  String get loginRegister => '註冊';

  @override
  String get loginMsgLoginNotImpl => '登入之功尚未備也';

  @override
  String get loginMsgRegisterNotImpl => '註冊之功尚未備也';

  @override
  String get registerTitle => '註冊';

  @override
  String get registerCreateAccount => '創立新賬';

  @override
  String get registerAccountInfo => '設賬戶之資';

  @override
  String get registerEmailInfo => '輸入郵箱';

  @override
  String get registerVerifyInfo => '輸入驗證之碼';

  @override
  String get registerUsername => '名號';

  @override
  String get registerPassword => '密碼';

  @override
  String get registerConfirmPassword => '再輸密碼';

  @override
  String get registerEmail => '郵箱之';

  @override
  String get registerVerificationCode => '驗證碼（六數字）';

  @override
  String get registerNextStep => '次步';

  @override
  String get registerPreviousStep => '前步';

  @override
  String get registerComplete => '成註冊';

  @override
  String get registerHaveAccount => '已有賬？返登';

  @override
  String get registerSuccess => '註冊成矣！';

  @override
  String get registerSuccessMessage => '君之賬戶已成';

  @override
  String get registerBackToLogin => '返登入之頁';

  @override
  String get registerErrorUsernameRequired => '請輸入名號';

  @override
  String registerErrorUsernameMinLength(int count) {
    return '名號至少需 $count 字';
  }

  @override
  String get registerErrorUsernameReserved => '此名為系統所留，不可用';

  @override
  String get registerErrorPasswordRequired => '請輸入密碼';

  @override
  String get registerErrorConfirmPasswordRequired => '請再輸密碼';

  @override
  String get registerErrorPasswordMismatch => '兩次所輸密碼不一';

  @override
  String get registerErrorVerificationCodeRequired => '請輸入驗證碼';

  @override
  String get registerErrorVerificationCodeInvalid => '驗證碼須六位數字';

  @override
  String get loginErrorEmptyFields => '請輸入名號與密碼';

  @override
  String get loginErrorUserNotFound => '戶不存';

  @override
  String get loginErrorInvalidCredentials => '密碼有誤';

  @override
  String get loginErrorNetwork => '網絡有誤，請重試';

  @override
  String get loginErrorServer => '伺服器錯誤，請稍後重試';

  @override
  String get loginErrorSessionLimit => '登入裝置數量已達上限';

  @override
  String get sessionExpiredMessage => '登錄已過期，請重新登錄';

  @override
  String get sessionEndedTitle => '登錄已終';

  @override
  String get sessionEndedRevokedMessage => '此機之登錄已為他機所退，請復登。';

  @override
  String get sessionEndedReplacedMessage => '登錄之數已滿，此機之會話為新登錄所代，請復登。';

  @override
  String get sessionEndedTerminatedMessage => '此機之登錄已為有司所黜，請復登。';

  @override
  String get savedSessionRestoreConnectingTitle => '連中';

  @override
  String get savedSessionRestoreConnectingMessage => '方復已存之會話，驗登入之態，暫候。';

  @override
  String get savedSessionRestoreFailedTitle => '無法用已存會話';

  @override
  String get savedSessionRestoreFailedMessage => '服器不能用此會話，請察網絡之連與登入之憑。';

  @override
  String get insecureStorageBannerTitle => '登入之憑將以未加密之式存';

  @override
  String get insecureStorageBannerMessage => 'WebCrypto 不可於 HTTP，憑證將不以加密安存';

  @override
  String get insecureStorageBannerDismiss => '知之';

  @override
  String get httpsFallbackBannerTitle => '連已自動降為明文 HTTP';

  @override
  String get httpsFallbackBannerMessage => '已啟 HTTPS，然此服器未能立加密之連，今流量以明文傳';

  @override
  String get httpsFallbackBannerDismiss => '知之';

  @override
  String get sessionDevicesTitle => '設備管理';

  @override
  String get sessionDevicesUnsupported => '此服器不支 JWT 認證，不能管設備';

  @override
  String get sessionDevicesCountLabel => '已登錄';

  @override
  String get sessionDevicesUnlimited => '不限';

  @override
  String get sessionDevicesUnknownDevice => '未知之設備';

  @override
  String get sessionDevicesEmpty => '今無登錄之設備';

  @override
  String get sessionDevicesLoadFailed => '載設備之表敗矣';

  @override
  String get sessionDevicesCurrent => '當下之設備';

  @override
  String get sessionDevicesIpLabel => 'IP:';

  @override
  String get sessionDevicesIssuedAtLabel => '簽於';

  @override
  String get sessionDevicesExpiresAtLabel => '過於';

  @override
  String get sessionDevicesRemove => '移除設備';

  @override
  String get sessionDevicesRemoveConfirmTitle => '移除設備乎？';

  @override
  String get sessionDevicesRemoveConfirmMessage => '此設備之登錄將即時失效，欲復須重登。';

  @override
  String get sessionDevicesRemoveSuccess => '設備已移除';

  @override
  String get sessionDevicesRemoveFailed => '移除敗矣，請復試之';

  @override
  String get sessionDevicesRename => '易名';

  @override
  String get sessionDevicesRenameTitle => '易設備之名';

  @override
  String get sessionDevicesRenameLabel => '設備之名';

  @override
  String get sessionDevicesRenameHint => '如：吾之 iPhone';

  @override
  String get sessionDevicesRenameHelper => '空之則用默認之名';

  @override
  String get sessionDevicesRenameSuccess => '易名已成';

  @override
  String get sessionDevicesRenameFailed => '易名敗矣，請復試之';

  @override
  String get sessionDevicesLocation => '所在';

  @override
  String get sessionDevicesLastSeen => '近動';

  @override
  String get sessionDevicesTabDevices => '設備';

  @override
  String get sessionDevicesTabSessions => '會話';

  @override
  String get sessionDevicesSessionCount => '會話之數';

  @override
  String get sessionDevicesUnknownPlatform => '未知之台';

  @override
  String get sessionDevicesPlatformIos => 'iOS';

  @override
  String get sessionDevicesPlatformAndroid => 'Android';

  @override
  String get sessionDevicesPlatformWeb => '網頁';

  @override
  String get sessionDevicesPlatformWindows => 'Windows';

  @override
  String get sessionDevicesPlatformMacos => 'macOS';

  @override
  String get sessionDevicesPlatformLinux => 'Linux';

  @override
  String get sessionDevicesRevokeAllOthers => '登出餘會話';

  @override
  String get sessionDevicesRevokeAllOthersConfirmTitle => '登出餘會話乎？';

  @override
  String get sessionDevicesRevokeAllOthersConfirmMessage => '餘設備皆即出，惟此設備留登。';

  @override
  String get sessionDevicesRevokeAllOthersSuccess => '餘會話已出';

  @override
  String get sessionDevicesRevokeAllOthersFailed => '出餘會話敗矣，請復試之';

  @override
  String get sessionRestoreNetworkError => '網絡連接失敗，請檢查網絡後重試';

  @override
  String get registerErrorCaptchaRequired => '請輸入驗證碼';

  @override
  String get registerErrorCaptchaInvalid => '驗證碼誤，請復輸之';

  @override
  String get registerCaptchaLoad => '方載驗證碼…';

  @override
  String get registerCaptchaCode => '驗證碼';

  @override
  String get registerCaptchaRefresh => '更之';

  @override
  String get registerCaptchaVerify => '驗證';

  @override
  String get registerCaptchaVerifyHint => '請完人機之驗以繼行。';

  @override
  String get registerCaptchaVerified => '驗證已過';

  @override
  String get registerErrorFailed => '註冊未成，請重試';

  @override
  String get registerConfirmInfo => '確認註冊之資';

  @override
  String get registerActivateFailed => '激活未成，請查激活碼';

  @override
  String get registerResendCode => '再寄激活碼';

  @override
  String registerResendWait(int seconds) {
    return '$seconds 秒後可再寄';
  }

  @override
  String get registerResendRequested => '已請重寄驗證碼，請查收郵函。';

  @override
  String get registerResendFailed => '請寄驗證碼未成，請重試。';

  @override
  String get forumLoadFailed => '載論壇未成';

  @override
  String get forumPostLoadFailed => '載帖子未成';

  @override
  String get forumCommentFailed => '評論發送未成';

  @override
  String get forumPostFailed => '發帖未成';

  @override
  String get userProfileNotFound => '戶不存';

  @override
  String get retry => '重試';

  @override
  String get videoPlaybackErrorTitle => '視訊播放未成';

  @override
  String get videoPlaybackErrorDetails => '誤詳：';

  @override
  String get chatMeLabel => '吾';

  @override
  String chatUserFallback(String uid) {
    return '用戶 $uid';
  }

  @override
  String get settingsTitle => '設';

  @override
  String get settingsTooltip => '設置';

  @override
  String get settingsEmpty => '無設可置';

  @override
  String get settingsCategoryAppearance => '觀';

  @override
  String get settingsCategoryNotifications => '知';

  @override
  String get settingsCategoryDrafts => '稿';

  @override
  String get settingsSaveChatDraftsTitle => '存對話草稿';

  @override
  String get settingsSaveChatDraftsDesc => '自存各對話未發之文。關之則清當前服器與賬戶之對話草稿。';

  @override
  String get settingsSaveForumDraftsTitle => '存論壇草稿';

  @override
  String get settingsSaveForumDraftsDesc =>
      '自存建論壇、發帖、評論及附件之草稿。關之則清當前服器與賬戶之論壇草稿。';

  @override
  String get settingsCategoryAbout => '本';

  @override
  String get settingsCategorySecurity => '安';

  @override
  String get settingsSecurityMasterPasswordTitle => '主密';

  @override
  String get settingsSecurityMasterPasswordDesc => '以主密鎖定應用';

  @override
  String get settingsSecuritySetPassword => '設主密';

  @override
  String get settingsSecurityChangePassword => '易主密';

  @override
  String get settingsSecurityCurrentPassword => '現主密';

  @override
  String get settingsSecurityConfirmPassword => '復主密';

  @override
  String get settingsSecurityPasswordTooShort => '主密至少四字';

  @override
  String get settingsSecurityPasswordMismatch => '兩次所入主密不符';

  @override
  String get settingsSecurityPasswordSet => '主密已設';

  @override
  String get settingsSecurityPasswordChanged => '主密已易';

  @override
  String get settingsSecurityPasswordDisabled => '主密已闔';

  @override
  String get settingsSecurityPasswordIncorrect => '主密有誤';

  @override
  String get settingsSecurityDisablePassword => '闔主密';

  @override
  String get settingsSecurityDisablePasswordConfirm =>
      '果欲闔主密乎？闔之則並闔生物識別，應用不再鎖。';

  @override
  String get settingsSecurityBiometricTitle => '生物識別解鎖';

  @override
  String get settingsSecurityBiometricDesc => '於所支之器，以指紋或容貌解鎖應用';

  @override
  String get settingsSecurityBiometricUnavailable => '此器不支生物識別';

  @override
  String get settingsSecurityBiometricCancelled => '生物識別已止';

  @override
  String get settingsSecurityBiometricFailed => '啟生物識別未成';

  @override
  String get settingsSecurityLockNowTitle => '即時鎖定';

  @override
  String get settingsSecurityLockNowDesc => '即鎖應用，須以主密或生物識別方能啟';

  @override
  String get settingsShowOnLockScreenTitle => '顯於鎖屏之上';

  @override
  String get settingsShowOnLockScreenDesc =>
      '啟之則應用可顯於 Android 鎖屏之上，未解鎖亦可觀覽使用（部分系統或限輸字及安全操作）';

  @override
  String get settingsBuiltInKeyboardTitle => '用應用內建軟鍵盤';

  @override
  String get settingsBuiltInKeyboardDesc =>
      '用 TouchFish-Client 內建軟鍵盤輸文，惟 English 可用';

  @override
  String get settingsBuiltInKeyboardNever => '概不使用';

  @override
  String get settingsBuiltInKeyboardLock => '惟鎖屏時';

  @override
  String get settingsBuiltInKeyboardAlways => '恆用之';

  @override
  String get settingsLinkOpenModeTitle => '開鏈之式';

  @override
  String get settingsLinkOpenModeDesc => '擇 Android 開鏈之法：內建瀏覽器抑或外方瀏覽器';

  @override
  String get settingsLinkOpenModeInapp => '內建瀏覽器';

  @override
  String get settingsLinkOpenModeExternal => '外方瀏覽器';

  @override
  String get settingsBrowserSearchEngineTitle => '搜索之引';

  @override
  String get settingsBrowserSearchEngineDesc => '瀏覽器地址欄輸詞時所用之搜索引';

  @override
  String get settingsBrowserSearchEngineBing => 'Bing';

  @override
  String get settingsBrowserSearchEngineDuckduckgo => 'DuckDuckGo';

  @override
  String get settingsBrowserSearchEngineBaidu => '百度';

  @override
  String get browserNewTab => '新開頁籤';

  @override
  String get browserNoTabs => '所有分頁都閂咗';

  @override
  String get browserCloseTab => '闔頁籤';

  @override
  String get browserAddressHint => '輸網址或索詞';

  @override
  String get browserGo => '往之';

  @override
  String get browserBack => '退';

  @override
  String get browserForward => '進';

  @override
  String get browserRefresh => '刷新';

  @override
  String get browserStop => '止';

  @override
  String get browserOpenInExternal => '外方瀏覽器開之';

  @override
  String get browserOpenInNewTab => '新頁籤開之';

  @override
  String get browserCopyLink => '複鏈';

  @override
  String get browserCopied => '鏈已複';

  @override
  String get browserOpenFailed => '無應用可開此鏈';

  @override
  String get browserFindOnPage => '頁內尋';

  @override
  String get browserFindHint => '尋頁中文字';

  @override
  String get browserNoResults => '無果';

  @override
  String get browserShare => '分享';

  @override
  String get browserLoadingFailed => '載頁未成';

  @override
  String get browserErrorDetails => '錯誤詳情';

  @override
  String get browserRetry => '復試';

  @override
  String get browserTabLimitReached => '頁籤已滿，請先闔數籤';

  @override
  String get browserRememberDomainTitle => '外方瀏覽器開之？';

  @override
  String browserRememberDomainMessage(Object domain) {
    return '將 $domain 之鏈恆以外方瀏覽器開，並納入信域？';
  }

  @override
  String get browserOpenAnyway => '仍開之';

  @override
  String get browserDownloadTitle => '下載文件';

  @override
  String get browserDownloadMessage => '此鏈將下載文件。以外方瀏覽器開之以竟其功？';

  @override
  String get browserDownloadOpen => '瀏覽器中開';

  @override
  String get browserAddBookmark => '加書籤';

  @override
  String get browserRemoveBookmark => '去書籤';

  @override
  String get browserBookmarkAdded => '書籤已加';

  @override
  String get browserBookmarkRemoved => '書籤已去';

  @override
  String get browserBookmarks => '書籤';

  @override
  String get browserBookmarksEmpty => '尚無書籤';

  @override
  String get browserHistory => '史錄';

  @override
  String get browserHistoryEmpty => '尚無史錄';

  @override
  String get browserHistoryClear => '清史';

  @override
  String get browserExitBrowser => '退瀏覽器';

  @override
  String get browserClearDataTitle => '清除瀏覽數據';

  @override
  String get browserClearDataDesc => '選時段與清除之數據種類';

  @override
  String get browserClearDataRangeHour => '近半時辰';

  @override
  String get browserClearDataRangeDay => '近一日';

  @override
  String get browserClearDataRangeWeek => '近 7 日';

  @override
  String get browserClearDataRangeAll => '全時';

  @override
  String get browserClearDataTypeHistory => '瀏覽史錄';

  @override
  String get browserClearDataTypeCookies => 'Cookie 與站點數據';

  @override
  String get browserClearDataTypeCache => '緩存文件';

  @override
  String get browserClearDataCookiesWarning => '清 Cookie 會使部分站點登出';

  @override
  String get browserClearDataConfirm => '清除';

  @override
  String get browserClearDataDone => '瀏覽數據已清';

  @override
  String get browserHistorySearchHint => '搜史錄';

  @override
  String get browserBookmarksSearchHint => '搜書籤';

  @override
  String get browserNoSearchResults => '無所獲';

  @override
  String get browserDeleteEntry => '刪除';

  @override
  String get browserHistoryToday => '今日';

  @override
  String get browserHistoryYesterday => '昨日';

  @override
  String get browserNewTabRecent => '近訪';

  @override
  String get browserNewTabOpenBookmarks => '書籤';

  @override
  String get browserNewTabOpenHistory => '史錄';

  @override
  String get browserNewTabSearchPlaceholder => '搜或入址';

  @override
  String get settingsBrowserUserAgentTitle => '定製 User-Agent';

  @override
  String get settingsBrowserUserAgentDesc =>
      '空之則用預設。可填定製 User-Agent（如桌面 Chrome）';

  @override
  String get settingsBrowserUserAgentHint => '定製 User-Agent 字串';

  @override
  String get settingsBrowserUserAgentDefault => '預設（自動）';

  @override
  String get settingsBrowserMixedContentTitle => '混雜內容';

  @override
  String get settingsBrowserMixedContentDesc => '許安全頁於內建瀏覽器載不安全 http 資源';

  @override
  String get settingsBrowserMixedContentBlock => '阻止（預設）';

  @override
  String get settingsBrowserMixedContentAllow => '允許';

  @override
  String get settingsBrowserSearchEnginePrivacy => '隱私政策';

  @override
  String get settingsLaunchBrowserTitle => '啟內建瀏覽器';

  @override
  String get settingsLaunchBrowserDesc => '開內建瀏覽器頁，以便測試';

  @override
  String get browserImageMenuDownload => '下載圖片';

  @override
  String get browserDownloading => '圖片下載中…';

  @override
  String get browserDownloadFailed => '圖片下載未成';

  @override
  String get browserRendererGoneTitle => '頁面崩潰';

  @override
  String get browserRendererGoneMessage => '網頁渲染進程已崩。可重載頁面或閉此標籤。';

  @override
  String get browserCancelAlwaysExternalTitle => '止其外開？';

  @override
  String browserCancelAlwaysExternalMessage(Object domain) {
    return '$domain 之鏈素以外瀏覽器開啟，止之乎？';
  }

  @override
  String browserAlwaysExternalEnabled(Object domain) {
    return '已令 $domain 之鏈恒以外瀏覽器開啟';
  }

  @override
  String browserAlwaysExternalDisabled(Object domain) {
    return '已復 $domain 外開之制';
  }

  @override
  String get lockTitle => 'TouchFish 已鎖';

  @override
  String get lockSubtitle => '入主密以啟應用';

  @override
  String get lockPasswordLabel => '主密';

  @override
  String get lockPasswordRequired => '請入主密';

  @override
  String get lockUnlock => '啟';

  @override
  String get lockBiometricAction => '以生物識別啟';

  @override
  String get lockErrorInvalidPassword => '主密有誤';

  @override
  String get lockErrorBiometricUnavailable => '此器不支生物識別';

  @override
  String get lockErrorBiometricCancelled => '生物識別已止';

  @override
  String get lockErrorBiometricNotEnabled => '未啟生物識別解鎖';

  @override
  String get lockErrorUnknown => '解鎖未成，請再試';

  @override
  String get settingsLanguageTitle => '語言';

  @override
  String get settingsLanguageDesc => '應用之語';

  @override
  String get settingsLanguageSystem => '從系';

  @override
  String get settingsLanguageZh => '簡體中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageCc => '文言（華夏）';

  @override
  String get settingsThemeTitle => '主題';

  @override
  String get settingsThemeDesc => '應用之外觀主題';

  @override
  String get settingsThemeSystem => '從系';

  @override
  String get settingsThemeLight => '淺色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsThemeColorTitle => '主題之色';

  @override
  String get settingsThemeColorDesc => '應用內所用主色';

  @override
  String get settingsColorDefault => '常規';

  @override
  String get settingsColorRed => '赤';

  @override
  String get settingsColorGreen => '青';

  @override
  String get settingsColorPurple => '紫';

  @override
  String get settingsColorOrange => '橙';

  @override
  String get settingsColorCustom => '自定';

  @override
  String get settingsCardOpacityTitle => '卡明度';

  @override
  String get settingsCardOpacityDesc => '調卡片背之明度';

  @override
  String get settingsWindowOpacityTitle => '窗明度';

  @override
  String get settingsWindowOpacityDesc => '調窗之明度（惟桌面臺）';

  @override
  String get settingsBackgroundImageTitle => '背之圖';

  @override
  String get settingsBackgroundImageDesc => '擇應用之背景圖';

  @override
  String get settingsBackgroundImageSelect => '擇背景圖';

  @override
  String get settingsBackgroundImageClear => '清背景圖';

  @override
  String get settingsBackgroundImageGenColor => '自背景取主題色';

  @override
  String get settingsBackgroundImageGenColorDesc => '自背景圖提主色為應用主題色';

  @override
  String get settingsBackgroundImageSelectSuccess => '已擇背景圖';

  @override
  String get settingsBackgroundImageClearSuccess => '已清背景圖';

  @override
  String get settingsBackgroundImageGenColorSuccess => '已自背景圖提取主題色';

  @override
  String get settingsBackgroundImageGenColorError => '呢張圖取唔到色，試下換一張';

  @override
  String get settingsBackgroundBlurTitle => '糊之強度';

  @override
  String get settingsBackgroundScaleTitle => '外擴之比例';

  @override
  String get settingsBackgroundDimTitle => '遮罩之濃淡';

  @override
  String get settingsCustomThemeTitle => '自定主題之色';

  @override
  String get settingsCustomThemeDesc => '自定應用之諸般主題色';

  @override
  String get settingsCustomThemeSeedColor => '種色';

  @override
  String get settingsCustomThemePrimary => '主色';

  @override
  String get settingsCustomThemeSecondary => '次色';

  @override
  String get settingsCustomThemeTertiary => '三色';

  @override
  String get settingsCustomThemeSurface => '表色';

  @override
  String get settingsCustomThemeBackground => '底色';

  @override
  String get settingsCustomThemeError => '錯色';

  @override
  String get settingsCustomThemeReset => '復自定色';

  @override
  String get settingsCustomThemeResetConfirm => '確欲復所有自定色乎？';

  @override
  String get settingsFontFamilyTitle => '字';

  @override
  String get settingsFontFamilyDesc => '應用所用字體';

  @override
  String get settingsFontHarmonyOS => 'HarmonyOS Sans SC（常規，薦）';

  @override
  String get settingsFontSystem => '系之常規';

  @override
  String get settingsFontCustomOption => '自定';

  @override
  String get settingsCustomFontTitle => '自定字體';

  @override
  String get settingsCustomFontDesc => '書欲用之系字體名';

  @override
  String get settingsCustomFontHint => '如：Microsoft YaHei';

  @override
  String get settingsSendModeTitle => '發送之式';

  @override
  String get settingsSendModeDesc => '發送所藉之捷鍵';

  @override
  String get settingsSendModeEnter => '擊 Enter 以發';

  @override
  String get settingsSendModeCtrlEnter => '擊 Ctrl+Enter 以發';

  @override
  String get settingsEnableMarkdownTitle => '染帶格式之文本';

  @override
  String get settingsEnableMarkdownDesc => '將可染之 Markdown/LaTeX 文予以渲染';

  @override
  String get settingsChatVoiceButtonTitle => '輸入欄語音按鈕';

  @override
  String get settingsChatVoiceButtonDesc => '於輸入欄顯示麥克風按鈕（特殊功能頁恆可入語音模式）';

  @override
  String get settingsMessageDisplayStyleTitle => '消息顯示樣式';

  @override
  String get settingsMessageDisplayStyleDesc => '擇消息列表之顯示風格';

  @override
  String get settingsMessageDisplayStyleBubble => '氣泡模式';

  @override
  String get settingsMessageDisplayStyleCompact => '緊湊模式（TF 風格）';

  @override
  String get settingsMessageDisplayStyleColumn => '列式模式（TF 風格+）';

  @override
  String get settingsCloseToTrayTitle => '闔窗退隱於託盤';

  @override
  String get settingsCloseToTrayDesc => '闔窗後仍於後臺運行，不離應用（惟桌面平臺）';

  @override
  String get trayShowApp => '啟 TouchFish';

  @override
  String get trayHideWindow => '隱窗';

  @override
  String get trayQuit => '退';

  @override
  String get trayLock => '鎖';

  @override
  String get trayTooltip => 'TouchFish 客戶端';

  @override
  String get titleBarMinimize => '縮';

  @override
  String get titleBarMaximize => '擴';

  @override
  String get titleBarRestore => '復';

  @override
  String get titleBarClose => '闔';

  @override
  String get imageZoomIn => '放大';

  @override
  String get imageZoomOut => '縮小';

  @override
  String get imageRotateLeft => '左旋';

  @override
  String get imageRotateRight => '右旋';

  @override
  String get imageExif => '覽 EXIF';

  @override
  String get imageViewOriginal => '覽原圖';

  @override
  String get imageViewThumbnail => '覽縮略圖';

  @override
  String get imageThumbnailHint => '當前正在檢視壓縮後的圖片，點擊下方 HD 檢視原圖';

  @override
  String get imageFileInfo => '檔案資訊';

  @override
  String get imageQualityThumbnail => '縮略圖';

  @override
  String get imageQualityOriginal => '原圖';

  @override
  String get imageInfoFileName => '檔案名稱';

  @override
  String get imageInfoFileSize => '檔案大小';

  @override
  String get imageInfoResolution => '解析度';

  @override
  String get imageInfoFileType => '檔案類型';

  @override
  String get imageInfoQuality => '當前畫質';

  @override
  String get imageInfoFileHash => '檔案雜湊';

  @override
  String get imageInfoMessageId => '訊息 ID';

  @override
  String get imageInfoCopied => '已複製到剪貼簿';

  @override
  String get chatSelectPlaceholder => '擇一對話以啟談';

  @override
  String get forumSelectPlaceholder => '擇一論壇以觀之';

  @override
  String get forumSelectPostPlaceholder => '擇一帖以閱之';

  @override
  String get forumPostFullScreen => '全屏覽之';

  @override
  String get forumPostRestoreSplitView => '復分欄';

  @override
  String get forumSplitDragHandle => '拖動以調分欄';

  @override
  String get settingsSystemNotificationsTitle => '系統通知';

  @override
  String get settingsSystemNotificationsDesc => '藉作業系統通知以達消息之知';

  @override
  String get settingsNotificationLevelTitle => '通知分級';

  @override
  String get settingsNotificationLevelDesc => '擇橫幅通知之顯式，通知列表不受其影響';

  @override
  String get settingsNotificationLevelMinimal => '一級：僅彙總';

  @override
  String get settingsNotificationLevelPerSender => '二級：按聯絡人（默）';

  @override
  String get settingsNotificationLevelFull => '三級：悉數展示';

  @override
  String notificationLevelSummary(int contacts, int messages) {
    return '$contacts 位聯絡人發來 $messages 條消息';
  }

  @override
  String get notificationReplyAction => '復';

  @override
  String get notificationReplyInputHint => '輸回復';

  @override
  String get notificationSummaryTitle => 'TouchFish 消息';

  @override
  String get notificationSummarySubtitle => '新聊天消息';

  @override
  String get notificationChannelName => 'TouchFish 通知';

  @override
  String get notificationChannelDesc => '來自 TouchFish 之消息與動態';

  @override
  String get notificationOpenAction => '啟通知';

  @override
  String get settingsInAppNotificationsTitle => '應用內通知';

  @override
  String get settingsInAppNotificationsDesc => '於應用內行消息通知';

  @override
  String get settingsNotificationSoundTitle => '通知之聲';

  @override
  String get settingsNotificationSoundDesc => '應用內通知時發聲';

  @override
  String get settingsChatNotificationsTitle => '對話通知';

  @override
  String get settingsChatNotificationsDesc => '配置私與群之通知';

  @override
  String get settingsPrivateChatTitle => '私聊通知';

  @override
  String get settingsGroupChatTitle => '群組通知';

  @override
  String get settingsAboutAppTitle => '關於此件';

  @override
  String get serverTitle => '服器';

  @override
  String get serverAdd => '添服器';

  @override
  String get serverEdit => '纂服器';

  @override
  String get serverDelete => '刪服器';

  @override
  String get serverSelect => '擇服器';

  @override
  String get serverUrlLabel => '服器之址';

  @override
  String get serverUrlHint => '如：touchfish.xin';

  @override
  String get serverCannotDeleteLast => '末個服器不可刪';

  @override
  String get serverInvalidUrl => '服器之址無效';

  @override
  String get serverAddServer => '添';

  @override
  String get serverCancel => '罷';

  @override
  String get serverDisplayName => '顯示之名';

  @override
  String get serverDisplayNameHint => '如：吾之服器';

  @override
  String get serverAddress => '服器之址';

  @override
  String get serverAddressHint => '如：touchfish.xin';

  @override
  String get serverApiPort => 'API服務端口';

  @override
  String get serverApiPortHint => '如：8080';

  @override
  String get serverTcpPort => 'TCP服務端口';

  @override
  String get serverTcpPortHint => '如：9090';

  @override
  String get serverErrorInvalidAddress => '地址無效';

  @override
  String get serverErrorInvalidPort => '端口須為 0 至 65535 間之整數';

  @override
  String get serverErrorDuplicatePort => '端口不可複';

  @override
  String get serverUseHttps => 'HTTPS';

  @override
  String get serverUseHttpsOn => '試以加密連接（若未成則退 HTTP）';

  @override
  String get serverUseHttpsOff => '以明文連接';

  @override
  String get serverSave => '存';

  @override
  String get serverTryWss => 'WSS';

  @override
  String get serverTryWssOn => '試密WebSocket（若未成則退 WS）';

  @override
  String get serverTryWssOff => '以明WebSocket';

  @override
  String get serverAutoDetectTcpPort => '自探 TCP 端口';

  @override
  String get serverAutoDetectTcpPortDesc => '自服器取 TCP 端口';

  @override
  String get navChat => '閒談';

  @override
  String get navAnnouncement => '告示';

  @override
  String get navForum => '論壇';

  @override
  String get navAccount => '賬戶';

  @override
  String get navAdmin => '司事';

  @override
  String get adminTitle => '司事府';

  @override
  String get adminDescription => '司 TouchFish 之服器';

  @override
  String get adminAccessDenied => '君今無管理之權。';

  @override
  String get adminRootOnly => '惟 root 之賬戶可治服器之配置。';

  @override
  String get adminDefaultAssets => '默認圖像';

  @override
  String get adminDefaultAssetsDescription => '上傳服器所用之 logo 與默認頭像圖。';

  @override
  String get adminDefaultAssetsLoadFailed => '載默認圖像未成';

  @override
  String get adminDefaultAssetChangeAction => '上傳 PNG';

  @override
  String get adminDefaultAssetPngHint => '服器惟受 PNG 之文件。';

  @override
  String get adminDefaultAssetPreviewUnavailable => '預覽不可用';

  @override
  String get adminDefaultAssetLogo => '服器 Logo';

  @override
  String get adminDefaultAssetLogoDescription => '用於應用之標題區與服器品牌之展示。';

  @override
  String get adminDefaultAssetForum => '默認論壇圖';

  @override
  String get adminDefaultAssetForumDescription => '論壇無自定圖時用之。';

  @override
  String get adminDefaultAssetUser => '默認用戶頭像';

  @override
  String get adminDefaultAssetUserDescription => '用戶未上傳頭像時用之。';

  @override
  String get adminDefaultAssetGroup => '默認群組頭像';

  @override
  String get adminDefaultAssetGroupDescription => '群組無自定頭像時用之。';

  @override
  String adminDefaultAssetUploadSuccess(String assetName) {
    return '已更 $assetName。';
  }

  @override
  String adminDefaultAssetUploadFailed(String assetName) {
    return '更 $assetName 未成。';
  }

  @override
  String get adminServerSettings => '服器設置';

  @override
  String get adminServerSettingsDescription => '更服器之名、註冊驗圖，及諸限額之要者。';

  @override
  String get adminServerSettingsLoadFailed => '載服器設置未成';

  @override
  String get adminServerSettingsSaveSuccess => '服器設置已更';

  @override
  String get adminServerSettingsSaveFailed => '更新服器設置未成';

  @override
  String get adminServerSettingsInvalidInput => '請檢服器設置之表而後重試。';

  @override
  String get adminServerSettingsCaptchaDescription => '註冊時須輸圖形之驗證碼。';

  @override
  String get adminServerReadOnlyDescription => '此諸值皆服器所返，今頁但可觀之。';

  @override
  String get adminServerFieldServerName => '服器名';

  @override
  String get adminServerFieldCaptcha => '註冊驗圖';

  @override
  String get adminServerFieldFileLastTime => '文件留存之時（小時）';

  @override
  String get adminServerFileLastTimeDescription => '其值須大於等於零。';

  @override
  String get adminServerFieldGroupsLimit => '群數之限';

  @override
  String get adminServerFieldSingleGroupMaxPeople => '單群至多人數';

  @override
  String get adminServerFieldDefaultJoinTargets => '默認好友及羣組';

  @override
  String get adminServerFieldDefaultJoinTargetsDescription =>
      '新用戶會自動與 U 目標成為好友並加入 G 目標。多值可用空格、逗號或換行分隔，例如：U1 U2 G1。';

  @override
  String get adminServerFieldMaxFileSize => '文件至大之量';

  @override
  String get adminServerFieldMaxMessageLength => '消息至大長度';

  @override
  String get adminServerFieldMaxMessageLengthDescription =>
      '每條消息最多可輸之字數（至少為 1）。';

  @override
  String get adminServerSectionGeneral => '常規';

  @override
  String get adminServerSectionMessages => '消息';

  @override
  String get adminServerSectionFiles => '文件';

  @override
  String get adminServerSectionGroups => '羣組';

  @override
  String get adminServerSectionStickers => '貼圖';

  @override
  String get adminServerSectionFeatures => '功能開關';

  @override
  String get adminFeaturePrivateChat => '私聊';

  @override
  String get adminFeaturePrivateChatDescription => '許用戶傳一對一之信。';

  @override
  String get adminFeatureGroupChat => '羣聊';

  @override
  String get adminFeatureGroupChatDescription => '許於羣中傳信、乞入羣或邀人入羣。';

  @override
  String get adminFeatureGroupCreate => '立羣';

  @override
  String get adminFeatureGroupCreateDescription => '許用戶新立羣聊。';

  @override
  String get adminFeatureFriendRequest => '好友之請';

  @override
  String get adminFeatureFriendRequestDescription => '許發好友之請與加友。';

  @override
  String get adminFeatureReadReceipt => '已讀之報';

  @override
  String get adminFeatureReadReceiptDescription => '向私談之對方報已讀，且許客問已讀之狀。';

  @override
  String get adminFeatureForum => '論壇';

  @override
  String get adminFeatureForumDescription => '開論壇之能。';

  @override
  String get adminFeatureSticker => '貼圖';

  @override
  String get adminFeatureStickerDescription => '開貼圖包與貼圖擇器。';

  @override
  String get adminFeatureAnnouncement => '告示';

  @override
  String get adminFeatureAnnouncementDescription => '開伺服之告示。';

  @override
  String get adminFeaturePresence => '在線之狀';

  @override
  String get adminFeaturePresenceDescription => '許好友互見在線之狀，並受上下線之事。';

  @override
  String get adminFeatureGroupJoin => '入羣與邀';

  @override
  String get adminFeatureGroupJoinDescription => '許乞入羣與邀人；關之則新人不得入故羣。';

  @override
  String get adminFeatureGroupManage => '羣治';

  @override
  String get adminFeatureGroupManageDescription => '許改羣設、增減管理、置頂、精華、逐人、轉讓與散羣。';

  @override
  String get adminFeatureEditMessage => '改信';

  @override
  String get adminFeatureEditMessageDescription => '許發者改己已發之信。';

  @override
  String get adminFeatureRecallMessage => '撤信';

  @override
  String get adminFeatureRecallMessageDescription => '許發者撤信，且許他人觀撤前之原文。';

  @override
  String get adminFeatureFriendBlock => '屏蔽';

  @override
  String get adminFeatureFriendBlockDescription => '許屏蔽、解屏蔽與觀黑名單。';

  @override
  String get adminFeatureForumCreate => '立版';

  @override
  String get adminFeatureForumCreateDescription => '許用戶新立論壇之版。';

  @override
  String get adminFeatureForumPost => '發帖';

  @override
  String get adminFeatureForumPostDescription => '許於論壇發帖；關之則論壇唯讀。';

  @override
  String get adminFeatureForumComment => '帖評';

  @override
  String get adminFeatureForumCommentDescription => '許評論壇之帖。';

  @override
  String get adminFeatureForumModerate => '論壇治';

  @override
  String get adminFeatureForumModerateDescription => '許刪帖與評、置頂、審新版與治版中之人。';

  @override
  String get adminFeatureStickerCreate => '治貼囊';

  @override
  String get adminFeatureStickerCreateDescription => '許新立、改名、刪與序貼囊及貼。';

  @override
  String get adminFeatureStickerUpload => '傳貼圖';

  @override
  String get adminFeatureStickerUploadDescription => '許向本服傳貼圖；存於他處則可關。';

  @override
  String get adminFeatureTicketReport => '舉報之單';

  @override
  String get adminFeatureTicketReportDescription => '許用戶投舉報之單。';

  @override
  String get adminFeatureTicketConsult => '諮詢之單';

  @override
  String get adminFeatureTicketConsultDescription => '許用戶投諮詢之單。';

  @override
  String get adminFeatureTicketAppeal => '申訴之單';

  @override
  String get adminFeatureTicketAppealDescription => '許用戶投申訴之單；行罰時宜開。';

  @override
  String get adminFeatureFilesUpload => '傳文';

  @override
  String get adminFeatureFilesUploadDescription => '許於談中傳文與附。';

  @override
  String get adminFeatureFilesAvatar => '傳頭像';

  @override
  String get adminFeatureFilesAvatarDescription => '許傳用戶、羣、版之頭像與站之標。';

  @override
  String get adminFeatureSearchMessage => '索信';

  @override
  String get adminFeatureSearchMessageDescription => '許索談之記。';

  @override
  String get adminFeatureSearchUser => '索人';

  @override
  String get adminFeatureSearchUserDescription => '許以名索用戶。';

  @override
  String get adminFeatureSearchGroup => '索羣';

  @override
  String get adminFeatureSearchGroupDescription => '許索公開之羣。';

  @override
  String get adminServerFieldMaxStickerPacks => '每用戶貼圖包之限';

  @override
  String get adminServerFieldMaxStickersPerPack => '每貼圖包貼圖之限';

  @override
  String get adminServerFieldMaxStickerSize => '貼圖至大之量（字節，-1 不限）';

  @override
  String get adminServerFieldDailyStickerPackLimit => '每日建貼圖包之限';

  @override
  String get adminServerFieldApiPort => 'API 端口';

  @override
  String get adminServerFieldTcpPort => 'TCP 端口';

  @override
  String get adminServerFieldEmailActivation => '郵箱啟用';

  @override
  String get adminServerFieldVerifyEmail => '驗證郵箱';

  @override
  String get adminServerUnlimitedHint => '輸 -1 以示無限。';

  @override
  String get adminServerSectionAdvanced => '高級配置';

  @override
  String get adminServerSectionLimits => '限與存儲';

  @override
  String get adminServerLimitsDescription => '名/用戶名/密碼之長、內容之長、存儲之額與限速。';

  @override
  String get adminServerSectionEmailService => '郵箱驗證服務';

  @override
  String get adminServerEmailDescription => '開啟後，新用戶註冊須填郵箱，並以驗證碼啟用帳號。';

  @override
  String get adminServerEmailEnableDescription => '註冊時向用戶郵箱發驗證碼。';

  @override
  String get adminServerFieldSmtpHost => 'SMTP 服器址';

  @override
  String get adminServerSmtpHostDescription => '留空則按郵箱域名自動測。';

  @override
  String get adminServerFieldSmtpPort => 'SMTP 端口';

  @override
  String get adminServerFieldSmtpUseSsl => '用 SSL 直連';

  @override
  String get adminServerSmtpUseSslDescription =>
      '開則 SSL 直連（默 465），閉則 STARTTLS（默 587）。';

  @override
  String get adminServerFieldEmailPassword => '郵箱密碼或授權碼';

  @override
  String get adminServerSectionReverseProxy => '反向代理';

  @override
  String get adminServerReverseProxyDescription =>
      '服器居 Nginx 等反向代理之後時啟之，以正識客戶端 IP 與 HTTPS。';

  @override
  String get adminServerFieldReverseProxy => '啟反向代理';

  @override
  String get adminServerFieldProxyCount => '信代理之層數';

  @override
  String get adminServerSectionAuth => '認證與憑符';

  @override
  String get adminServerAuthDescription => '定客戶端登入認證之方式。';

  @override
  String get adminServerFieldJwtExpires => 'JWT 之有效期（秒）';

  @override
  String get adminServerJwtExpiresDescription => '默 604800（七日），至少 60。';

  @override
  String get adminServerFieldJwtMaxPerUser => '每用戶最多 Token 數';

  @override
  String get adminServerJwtMaxPerUserDescription => '0 或 -1 為不限。';

  @override
  String get adminServerEmailPasswordRequired => '啟郵箱驗證須填驗證郵箱與郵箱密碼。';

  @override
  String get adminServerFieldCaptchaProvider => '驗證碼之供';

  @override
  String get adminServerCaptchaProviderDescription =>
      'image 為內建圖形驗證碼；turnstile / hcaptcha / recaptcha 乃第三方之服務。';

  @override
  String get adminServerFieldCaptchaSiteKey => '驗證碼 Site Key';

  @override
  String get adminServerFieldCaptchaSecret => '驗證碼 Secret';

  @override
  String get adminServerCaptchaSecretHint => '留空則存舊鑰。';

  @override
  String get adminServerCaptchaSaveSuccess => '驗證碼之設已更';

  @override
  String get adminServerCaptchaSaveFailed => '驗證碼之設更而未成';

  @override
  String get adminServerFieldRateLimits => '限速（JSON）';

  @override
  String get adminServerRateLimitsDescription =>
      '按端點之請求頻率（JSON），各端點對應 requests 與 range。留空則盡除諸限。';

  @override
  String get adminServerRateLimitsInvalid => '限速須為合法之 JSON';

  @override
  String get adminServerRateLimitsSaveSuccess => '限速已更';

  @override
  String get adminServerRateLimitsSaveFailed => '限速更而未成';

  @override
  String get adminServerFieldMinGroupNameLength => '群名最短';

  @override
  String get adminServerFieldMaxGroupNameLength => '群名最長';

  @override
  String get adminServerFieldMinUsernameLength => '用戶名最短';

  @override
  String get adminServerFieldMinPasswordLength => '密碼最短';

  @override
  String get adminServerFieldMaxSignLength => '簽名最長';

  @override
  String get adminServerFieldMaxIntroductionLength => '簡介最長';

  @override
  String get adminServerFieldMaxPostContentLength => '帖文最長';

  @override
  String get adminServerFieldMaxAvatarSize => '頭像最大';

  @override
  String get adminServerFieldUserStorageQuota => '用戶存儲之額';

  @override
  String get adminServerFieldMaxUserStorageQuota => '單用戶單傳之上限';

  @override
  String get adminServerFieldMaxStickerStorageQuota => '表情存儲之額';

  @override
  String get adminServerFieldJwtRefreshExpires => 'JWT 刷新之期（秒）';

  @override
  String get adminServerFieldFileDownloadMode => '檔案下載之法';

  @override
  String get adminServerFileDownloadModeDescription => 'redirect 或 proxy。';

  @override
  String get adminServerFieldMediaFeatures => '啟媒體之能';

  @override
  String get adminServerMediaFeaturesDescription => '許縮略圖等媒體之處理。';

  @override
  String get adminServerSearchHint => '檢索設置';

  @override
  String get adminServerSearchNoResults => '未得相應之設置';

  @override
  String get adminServerUnlimited => '無限';

  @override
  String get adminServerUnsavedChanges => '有未存之更改';

  @override
  String get adminServerUndoChanges => '復其改易';

  @override
  String get adminServerDiscardChanges => '棄改';

  @override
  String get adminServerDiscardAndRefresh => '棄改而重載';

  @override
  String get adminServerDiscardConfirmTitle => '欲棄未存之改乎？';

  @override
  String get adminServerDiscardConfirmMessage => '今所改易將盡失。';

  @override
  String get adminServerSectionRateLimits => '限流之則';

  @override
  String get adminServerSectionServerInfo => '伺服之訊';

  @override
  String get adminPendingForums => '待審論壇';

  @override
  String get adminPendingForumsDescription => '審核新建之論壇，決其去留。';

  @override
  String get adminPendingForumsEmpty => '今無待審之論壇。';

  @override
  String get adminPendingForumsLoadFailed => '載待審論壇未成';

  @override
  String adminPendingForumQueueId(int queueId) {
    return '隊 #$queueId';
  }

  @override
  String adminPendingForumCreator(String uid) {
    return '創者 UID：$uid';
  }

  @override
  String get adminPendingForumEditBadge => '修訂';

  @override
  String get adminPendingForumNoIntroduction => '暫無論壇之介。';

  @override
  String get adminApproveForumAction => '准論壇';

  @override
  String get adminApproveForumConfirmTitle => '准論壇之審';

  @override
  String adminApproveForumConfirmMessage(String forumName) {
    return '確將「$forumName」審准，發於論壇之列乎？';
  }

  @override
  String adminApproveForumSuccess(String forumName) {
    return '已准「$forumName」之審。';
  }

  @override
  String get adminApproveForumFailed => '論壇審准未成。';

  @override
  String get adminRejectForumAction => '駁論壇';

  @override
  String get adminRejectForumConfirmTitle => '駁論壇之審';

  @override
  String adminRejectForumConfirmMessage(String forumName) {
    return '確駁「$forumName」之創壇之請乎？';
  }

  @override
  String adminRejectForumSuccess(String forumName) {
    return '已駁「$forumName」之創建之請。';
  }

  @override
  String get adminRejectForumFailed => '論壇審駁未成。';

  @override
  String get account => '賬戶';

  @override
  String get accountUnauthorized => '未登入';

  @override
  String get accountLogin => '登入';

  @override
  String get accountCreateAccount => '創立賬戶';

  @override
  String get accountCreateAccountDescription => '註冊新賬';

  @override
  String get accountLoginDescription => '登入君之賬戶';

  @override
  String get accountNotifications => '通知';

  @override
  String get accountSettings => '設置';

  @override
  String get accountEditProfile => '纂資料';

  @override
  String get accountProfile => '個人資料';

  @override
  String get accountAbout => '關於';

  @override
  String get accountDebugOptions => '調試之項';

  @override
  String get accountLogout => '退出登入';

  @override
  String get accountLogoutConfirm => '確欲退出登入乎？';

  @override
  String get accountDescriptionNone => '暫無簽名';

  @override
  String get accountSignature => '個性簽名';

  @override
  String get accountEditSignature => '纂簽名';

  @override
  String get accountCreateSignature => '創簽名';

  @override
  String get accountUpdateSignature => '更簽名';

  @override
  String get accountSignaturePlaceholder => '輸入君之個性簽名…';

  @override
  String get accountAppSettings => '應用設置';

  @override
  String get accountSessionDevices => '設備管理';

  @override
  String get accountLockNow => '即時鎖定';

  @override
  String get accountUpdateYourProfile => '纂個人資料';

  @override
  String get accountFriends => '好友';

  @override
  String get accountFriendsEmpty => '尚無好友';

  @override
  String accountFriendsOnlineCount(int count) {
    return '$count 人在線';
  }

  @override
  String get accountBlocked => '已拉黑';

  @override
  String get accountBlockedEmpty => '未拉黑任何人';

  @override
  String accountBlockedCount(int count) {
    return '$count 人';
  }

  @override
  String get accountBlockedHint => '開之可解拉黑';

  @override
  String get profileEditTitle => '纂資料';

  @override
  String get profileEditAvatar => '頭像';

  @override
  String get profileEditBasicInfo => '基本之資';

  @override
  String get profileEditUsername => '名號';

  @override
  String get profileEditEmail => '郵箱';

  @override
  String get accountPublicEmailTitle => '公開郵箱';

  @override
  String get accountPublicEmailDesc => '閉之則他人不見君之郵箱（預設公開）';

  @override
  String get accountReadStatusTitle => '顯示已讀狀態';

  @override
  String get accountReadStatusDesc => '閉之則他人不見君之已讀（預設顯示）';

  @override
  String get accountOnlineStatusTitle => '顯示在線狀態';

  @override
  String get accountOnlineStatusDesc => '閉之則友人不見君之在線（預設顯示）';

  @override
  String get chatReadReceiptRead => '已讀';

  @override
  String chatLoadGapMessages(int count) {
    return '中間尚有 $count 條訊息，點此載入';
  }

  @override
  String get chatUnreadDivider => '以下為新訊息';

  @override
  String get chatJumpToUnread => '跳至未讀';

  @override
  String get messageActionShowReaders => '觀已讀';

  @override
  String get messageActionEdit => '編輯';

  @override
  String get chatMessageEdited => '已編輯';

  @override
  String get chatEditTitle => '編輯訊息';

  @override
  String get chatEditSave => '儲存';

  @override
  String get chatEditFailed => '編輯失敗';

  @override
  String chatReadersTitle(int count) {
    return '已讀 $count 人';
  }

  @override
  String get chatReadersEmpty => '尚無人讀';

  @override
  String get chatReadersHidden => '該員未公開已讀';

  @override
  String chatReadersNoList(int count) {
    return '已讀 $count 人，伺服器未回名單';
  }

  @override
  String get chatSendStatusPending => '傳送中…';

  @override
  String chatSendStatusFailed(int count) {
    return '$count 條傳送失敗';
  }

  @override
  String chatReadReceiptCount(int count) {
    return '$count 人已讀';
  }

  @override
  String get profileEditBio => '個性簽名';

  @override
  String get profileEditBioPlaceholder => '略介自己…';

  @override
  String get profileEditIntroduction => '個人之介';

  @override
  String get profileEditIntroductionPlaceholder => '書一段關於己身之介…';

  @override
  String get profileEditSaveChanges => '存更';

  @override
  String get profileEditChangeAvatar => '更頭像';

  @override
  String get profileEditRemoveAvatar => '去頭像';

  @override
  String get profileEditUpdated => '資料已更';

  @override
  String get profileEditSaveFailed => '部分修改存未成';

  @override
  String get profileEditUsernameCannotChange => '名號不可更';

  @override
  String get chatTabMessages => '聊天';

  @override
  String get chatTabContacts => '聯繫人';

  @override
  String get chatInvites => '邀請';

  @override
  String get chatNoInvites => '無邀請';

  @override
  String get chatInviteAccept => '接受';

  @override
  String get chatInviteReject => '拒絕';

  @override
  String get notificationTitle => '通知';

  @override
  String get notificationEmpty => '暫無通知';

  @override
  String get notificationClearAll => '清除全部';

  @override
  String get notificationTabAnnouncements => '告示';

  @override
  String get notificationTabNotifications => '通知';

  @override
  String get chatPinned => '置頂會話';

  @override
  String get chatDirectMessage => '私聊';

  @override
  String get chatGroupMessage => '群組';

  @override
  String get chatOnline => '在線';

  @override
  String get chatOffline => '離線';

  @override
  String get chatAway => '暫離';

  @override
  String get chatYesterday => '昨日';

  @override
  String get chatDetailLoading => '載中…';

  @override
  String get chatDetailUnknownUser => '未知之戶';

  @override
  String get chatDetailOther => '對方';

  @override
  String get chatDetailGroupChat => '群聊';

  @override
  String chatTypingSingle(String name) {
    return '$name 方輸入中...';
  }

  @override
  String chatTypingDouble(String name1, String name2) {
    return '$name1 與 $name2 方輸入中...';
  }

  @override
  String chatTypingMultiple(String name, int count) {
    return '$name 與餘 $count 人方輸入中...';
  }

  @override
  String chatPlaceholderUploading(int progress) {
    return '正上載 $progress%';
  }

  @override
  String get chatDetailNoMessages => '暫無消息\n發送一則以啟聊';

  @override
  String get chatMessagesLoadFailed => '消息載入失敗';

  @override
  String get forumPostCopySource => '來自 TouchFish 論壇';

  @override
  String get forumPostShareFailed => '分享失敗';

  @override
  String get chatBackToBottom => '返至底部';

  @override
  String get chatJumpMessageTooFar => '跨度過大，未能至此消息';

  @override
  String get essenceJumpToMessage => '跳至此訊息';

  @override
  String get chatInputCollapse => '收';

  @override
  String get chatInputExpand => '展';

  @override
  String get chatInputAttachment => '附件';

  @override
  String get chatInputTakePhoto => '攝像';

  @override
  String get chatInputTakeVideo => '攝影';

  @override
  String get chatInputUploadFile => '傳文件';

  @override
  String get chatInputRecordAudio => '錄音';

  @override
  String get chatInputPlaceholder => '輸入消息…';

  @override
  String get chatInputFeatureArea => '功之域';

  @override
  String get chatListExpand => '展';

  @override
  String get chatListCollapse => '收';

  @override
  String get networkStatusTitle => '網絡之態';

  @override
  String get networkStatusConnected => '已接互聯網';

  @override
  String get networkStatusConnectedDesc => '君已接互聯網，可連公網之 TouchFish 服器';

  @override
  String get networkStatusDisconnected => '已斷互聯網';

  @override
  String get networkStatusDisconnectedDesc => '君已斷互聯網，僅能連內網服器';

  @override
  String get networkStatusCheckingConnection => '方查網絡連接…';

  @override
  String get connectionBannerConnecting => '方連';

  @override
  String get connectionBannerDisconnected => '已斷';

  @override
  String get connectionBannerConnected => '已連';

  @override
  String get connectionBannerTapToRetry => '點以重試';

  @override
  String get messageActions => '消息之操';

  @override
  String get messageActionReply => '回覆';

  @override
  String get messageActionForward => '轉發';

  @override
  String get messageActionDelete => '刪除';

  @override
  String get messageActionRecall => '撤回';

  @override
  String get messageActionCopy => '複製';

  @override
  String get messageCopiedAsFile => '案已複至剪貼板';

  @override
  String get messageCopyFileFallback => '案未可取，已複其文';

  @override
  String get messageActionSaveAsFile => '存為檔案';

  @override
  String get messageActionMergeForward => '合併轉發';

  @override
  String get messageActionSelectMultiple => '多選';

  @override
  String get messageActionViewOriginal => '視原文';

  @override
  String get messageRecalledOriginalTitle => '已撤回消息之原文';

  @override
  String get messageRecalledOriginalSender => '發者';

  @override
  String get messageRecalledOriginalContent => '內容';

  @override
  String get messageRecalledOriginalFailed => '載原文未成';

  @override
  String get messageRecalledOriginalNone => '無可用之原文';

  @override
  String get selectionExit => '退出多選';

  @override
  String selectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條已選',
    );
    return '$_temp0';
  }

  @override
  String get selectionSelectMessages => '擇訊息';

  @override
  String get selectionRedirectToCurrentChat => '轉發至此會話';

  @override
  String get selectionCopy => '複製';

  @override
  String get selectionMergeForward => '合併轉發';

  @override
  String get selectionCancel => '取消';

  @override
  String get copySelectedEmpty => '無可複製之訊息';

  @override
  String get voiceHoldToRecord => '長按以錄語音';

  @override
  String get voiceHoldHint => '長按錄音';

  @override
  String get voiceReleaseToCancel => '鬆手即止';

  @override
  String get voiceRecordingHint => '錄音中 • 上滑即止';

  @override
  String get voiceUploading => '語音上傳中⋯';

  @override
  String get voiceSending => '音訊傳送中⋯';

  @override
  String get voiceLeaveVoiceMode => '退出語音模式';

  @override
  String get voiceRecordVoice => '錄語音';

  @override
  String get voiceStop => '止';

  @override
  String get voicePermissionDenied => '麥克風權限不許';

  @override
  String get voiceRecordFailed => '錄音未成';

  @override
  String mergedForwardTitle(String title) {
    return '合併轉發 · $title';
  }

  @override
  String get mergedForwardGroup => '群聊';

  @override
  String get mergedForwardPrivate => '聊天';

  @override
  String mergedForwardMore(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '尚有 $count 條訊息',
    );
    return '$_temp0';
  }

  @override
  String redirectCardLabel(String room) {
    return '自 $room 之轉發記';
  }

  @override
  String redirectMessagesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條訊息',
    );
    return '$_temp0';
  }

  @override
  String redirectFromRoom(String room) {
    return '自 $room';
  }

  @override
  String redirectHistoryTitle(String room) {
    return '轉發記 · $room';
  }

  @override
  String get redirectNoContent => '無內容';

  @override
  String get redirectUnknownSender => '未知';

  @override
  String get mergeForwardConfirmTitle => '合併轉發？';

  @override
  String mergeForwardConfirmBody(int count, String target) {
    return '轉發 $count 條訊息至 $target？';
  }

  @override
  String get mergeForwardTextOnly => '僅文本訊息可合併轉發';

  @override
  String get mergeForwardTooMany => '一次至多轉發一百條訊息';

  @override
  String get mergeForwardFailed => '合併轉發失敗';

  @override
  String get mergeForwardSuccess => '合併轉發已發送';

  @override
  String get messageActionPin => '置頂';

  @override
  String get messageActionUnpin => '取消置頂';

  @override
  String get pinnedMessageLabel => '已置頂';

  @override
  String get pinnedMessagesTitle => '置頂訊息';

  @override
  String get noPinnedMessages => '暫無置頂訊息';

  @override
  String get viewAllPinned => '查看全部';

  @override
  String pinnedMessageCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條置頂訊息',
    );
    return '$_temp0';
  }

  @override
  String essenceLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條精華訊息',
    );
    return '$_temp0';
  }

  @override
  String get essenceName => '精華';

  @override
  String get essenceAdd => '取之為精華';

  @override
  String get essenceRemove => '去其糟粕';

  @override
  String get messageRecallConfirmTitle => '撤回消息乎？';

  @override
  String get messageRecallConfirmBody => '消息之文將為眾人所移，且不可復。';

  @override
  String get messageRecallFailed => '消息撤回未成';

  @override
  String get messageRecalled => '消息已撤回';

  @override
  String get messageQuoteRecalled => '已撤之消息';

  @override
  String get messageQuoteMissing => '原消息不可得';

  @override
  String get messageQuoteMergedForward => '合併轉發';

  @override
  String messageReplyingTo(String name) {
    return '回覆 $name';
  }

  @override
  String get messageReplyDismiss => '罷回覆';

  @override
  String get messageSwipeMore => '更多';

  @override
  String get messageSwipeReply => '回覆';

  @override
  String get messageSwipeForward => '轉發';

  @override
  String get chatListPinRoom => '置頂聊天';

  @override
  String get chatListUnpinRoom => '罷置頂';

  @override
  String get chatListClearLocalData => '清除本地聊天資料';

  @override
  String get chatListClearLocalDataHint => '此操作將刪除該聊天之所有快取消息。伺服器之消息不受影響。繼續乎？';

  @override
  String get chatListClearLocalDataConfirm => '清';

  @override
  String get chatListClearLocalDataCancel => '罷';

  @override
  String get chatListClearLocalDataSuccess => '本地聊天資料已清';

  @override
  String get chatRoomSettings => '聊天之設';

  @override
  String get chatRoomMembers => '聊天成員';

  @override
  String get chatRoomEdit => '纂聊天';

  @override
  String get chatRoomEditName => '纂名';

  @override
  String get chatRoomPin => '置頂聊天';

  @override
  String get chatRoomPinDescription => '置此聊天於列之頂';

  @override
  String get chatRoomPinned => '已置頂聊天';

  @override
  String get chatRoomUnpinned => '已取消置頂';

  @override
  String get chatRoomName => '聊天之名';

  @override
  String get chatRoomContactName => '聯繫人備註';

  @override
  String get chatRoomNameHelp => '唯有權者可改';

  @override
  String get chatRoomAlias => '聊天之別名';

  @override
  String get chatRoomAliasHelp => '惟君可見之自定名稱';

  @override
  String get chatRoomDescription => '聊天之述';

  @override
  String get chatRoomDescriptionHelp => '惟君可見之自定描述';

  @override
  String get chatRoomNoDescription => '暫無描述';

  @override
  String get chatRoomNameUpdated => '聊天之名已更';

  @override
  String get chatRoomUpdated => '聊天之資已更';

  @override
  String get chatNotifyLevel => '通知之級';

  @override
  String get chatNotifyLevelAll => '全數消息';

  @override
  String get chatNotifyLevelAllDescription => '收所有消息之通知';

  @override
  String get chatNotifyLevelMention => '唯提及';

  @override
  String get chatNotifyLevelMentionDescription => '唯有人提及君時收通知';

  @override
  String get chatNotifyLevelNone => '靜音';

  @override
  String get chatNotifyLevelNoneDescription => '不收任何通知';

  @override
  String get chatSearchMessages => '搜消息';

  @override
  String get chatSearchMessagesDescription => '於此聊中搜消息';

  @override
  String get chatSearchMessagesPlaceholder => '搜消息之內容…';

  @override
  String get chatSearchMessagesHint => '輸入關鍵詞以搜消息';

  @override
  String get chatSearchMessagesNoResults => '未得相關消息';

  @override
  String get chatLeaveRoom => '退聊';

  @override
  String get chatLeaveRoomDescription => '離此聊天之室';

  @override
  String get chatLeaveRoomConfirm => '確欲退出此聊天乎？';

  @override
  String get chatRoomLeft => '已退聊天之室';

  @override
  String get cancel => '罷';

  @override
  String get confirm => '確認';

  @override
  String get clear => '清';

  @override
  String get save => '存';

  @override
  String get leave => '退出';

  @override
  String get mediaPickImage => '擇圖';

  @override
  String get mediaPickVideo => '擇影';

  @override
  String get mediaPickAudio => '擇音';

  @override
  String get mediaPickFile => '擇文件';

  @override
  String get mediaImageMessage => '［圖］';

  @override
  String get mediaVideoMessage => '［影］';

  @override
  String get mediaAudioMessage => '［音］';

  @override
  String get mediaFileMessage => '［案］';

  @override
  String get mediaUnknown => '未知';

  @override
  String get mediaPlayAudio => '播音';

  @override
  String get mediaPauseAudio => '暫音';

  @override
  String get filePreview => '預觀';

  @override
  String get filePreviewFailed => '不可預觀文件';

  @override
  String get mediaTapToLoad => '點擊加載';

  @override
  String get fileDownload => '下載';

  @override
  String get fileDownloading => '方下載…';

  @override
  String get fileDownloadStarted => '下載已始';

  @override
  String fileDownloadSaved(String path) {
    return '已存至 $path';
  }

  @override
  String get fileDownloadFailed => '下載未成';

  @override
  String get fileExpiredOrDeleted => '附件已過期或已刪';

  @override
  String get fileAdoptToMyFiles => '存入吾之檔案';

  @override
  String get fileAdoptSuccess => '已存入吾之檔案';

  @override
  String get fileAdoptFailed => '存入不成，檔案或已被清除';

  @override
  String get fileAdoptQuotaExceeded => '儲位不足，無法存入';

  @override
  String get taskSheetTitle => '傳輸之事';

  @override
  String get taskNoTasks => '今無任務';

  @override
  String taskTotalCount(int count) {
    return '凡 $count 項';
  }

  @override
  String get taskClearFinished => '清除既成者';

  @override
  String get taskClearAll => '盡清諸務';

  @override
  String get taskStatusPreparing => '備之';

  @override
  String get taskStatusUploading => '上傳中';

  @override
  String get taskStatusDownloading => '下載中';

  @override
  String get taskStatusCompleted => '已成';

  @override
  String get taskStatusFailed => '敗矣';

  @override
  String get taskFailedHint => '傳輸失敗，檢查下網絡再試';

  @override
  String taskMoreCount(int count) {
    return '另有 $count 項';
  }

  @override
  String get taskOverlayCollapse => '收埋傳輸浮窗';

  @override
  String get taskOverlayExpand => '打開傳輸詳情';

  @override
  String chatUploadingProgress(String percent) {
    return '上傳中 $percent';
  }

  @override
  String get chatInstantUploadProgress => '秒傳查驗中……';

  @override
  String get forumAttachments => '附件';

  @override
  String get forumAttachmentRemove => '移除附件';

  @override
  String get forumAttachmentFailed => '附件上傳未成';

  @override
  String get settingsAutomaticPreviewTitle => '自動預觀文件';

  @override
  String get settingsAutomaticPreviewDesc => '自動預觀不逾所擇大小之可觀文件';

  @override
  String get settingsAutomaticPreviewDisabled => '關';

  @override
  String settingsAutomaticPreviewSize(int size) {
    return '$size MiB';
  }

  @override
  String get userProfileTitle => '用戶之資';

  @override
  String get userProfileUsername => '名號';

  @override
  String get userProfileEmail => '郵箱';

  @override
  String get userProfileUid => '用戶ID';

  @override
  String get userProfileJoinedAt => '入時';

  @override
  String get userProfilePermission => '權限';

  @override
  String get userProfilePermissionAdmin => '管員';

  @override
  String get userProfilePermissionModerator => '版主';

  @override
  String get userProfilePermissionUser => '用戶';

  @override
  String get userProfilePersonalSign => '個性簽名';

  @override
  String get userProfileIntroduction => '自我之介';

  @override
  String get userProfileNoPersonalSign => '暫無個性簽名';

  @override
  String get userProfileNoIntroduction => '暫無自我之介';

  @override
  String get userProfileCopyUid => '複用戶 ID';

  @override
  String get userProfileUidCopied => '用戶 ID 已複';

  @override
  String get userProfileSendMessage => '發送消息';

  @override
  String get userProfileLoading => '方載用戶之資…';

  @override
  String get userProfileAddFriend => '結好友';

  @override
  String get friendRequestsTitle => '好友申請';

  @override
  String get friendRequestEmpty => '暫無好友申請';

  @override
  String get friendRequestBlocked => '彼已拉黑爾，不得申';

  @override
  String get friendRequestBlockedByMe => '爾已拉黑彼，宜先解之';

  @override
  String get friendBlock => '拉黑';

  @override
  String get friendUnblock => '解除拉黑';

  @override
  String get friendUnblockDone => '已解拉黑';

  @override
  String get friendBlockConfirm => '拉黑後將解好友之誼，對方亦不得復申。確乎？';

  @override
  String get userProfileUnknownEmail => '未知';

  @override
  String get aboutTitle => '關於';

  @override
  String aboutVersionInfo(String version, String buildNumber) {
    return '版本 $version（$buildNumber）';
  }

  @override
  String get aboutAppInfoSection => '應用之資';

  @override
  String get aboutPackageName => '包名';

  @override
  String get aboutVersion => '版本';

  @override
  String get aboutBuildNumber => '建號';

  @override
  String get aboutLinksSection => '鏈接';

  @override
  String get aboutDocumentation => '文檔';

  @override
  String get aboutClientDocumentation => '客戶端文檔';

  @override
  String get aboutServerRepository => '後端服器';

  @override
  String get aboutFontLicense => '字體許可';

  @override
  String get aboutFontLicenseDialogTitle => '字之許可';

  @override
  String get aboutFontLicenseDescription =>
      '本應用用 HarmonyOS Sans SC 字體，由華為終端有限公司據 HarmonyOS Sans Fonts License Agreement 提供。此字體之用循其許可。';

  @override
  String get aboutFontLicenseFullText => '許可之全文';

  @override
  String get aboutFontLicenseClose => '關閉';

  @override
  String get aboutOpenSourceLicenses => '開源之許';

  @override
  String get aboutDeveloperSection => '開發者之資';

  @override
  String get aboutContactUs => '聯繫作者';

  @override
  String get aboutSourceCode => '源碼';

  @override
  String get aboutLicense => '許可證';

  @override
  String get aboutLicenseContent => '本項基於 AGPLv3 許可證開源';

  @override
  String get aboutLicenseDialogTitle => '軟件許可證';

  @override
  String get aboutLicenseDescription =>
      'TouchFish Client 為 Copyleft 之自由軟件：君可隨時用之、研之、共享之、改進之。君可據自由軟件基金會發佈之 GNU Affero 通用公共許可證 3.0（AGPLv3）重分發或修改。';

  @override
  String get aboutLicenseFullText => '許可之全文';

  @override
  String get aboutLicenseClose => '關閉';

  @override
  String aboutCopyright(String year) {
    return '© $year ILoveScratch2。保有諸權。';
  }

  @override
  String get aboutMadeWith => 'By ILoveScratch2 & TouchFish Dev Team';

  @override
  String get aboutCopiedToClipboard => '已複至剪貼板';

  @override
  String get copyFailedText => '複製未成，剪貼板需 HTTPS 或本地也。';

  @override
  String get aboutCopyToClipboard => '複至剪貼板';

  @override
  String get aboutEasterEggFound => '賀君得彩蛋！';

  @override
  String get aboutEasterEggMessage0 => '此乃彩蛋也！';

  @override
  String get aboutEasterEggMessage1 => 'TouchFish v5！重新設之，煥然一新！';

  @override
  String get aboutEasterEggMessage2 => 'TouchFish 之作者 XSFX 也！';

  @override
  String get aboutEasterEggMessage3 => 'TouchFish 非使君摸魚也！';

  @override
  String get aboutEasterEggMessage4 => 'TouchFish Client 乃自由且開源者！';

  @override
  String get aboutEasterEggMessage5 => '謝君對 TouchFish 之持！';

  @override
  String get aboutEasterEggMessage6 => '華夏安康！';

  @override
  String get aboutEasterEggMessage7 => 'TouchFish，啟！';

  @override
  String get aboutEasterEggMessage8 => '摸魚之樂！';

  @override
  String get aboutEasterEggMessage9 =>
      'TouchFish Client 通 Windows、macOS、Linux 及 Android！';

  @override
  String get aboutEasterEggMessage10 =>
      'TouchFish 由：細數繁星、035966_L3、Piaoztsdy、JohnChiao75 及諸多貢獻者共造！';

  @override
  String get aboutEasterEggMessage11 =>
      '臺灣及其附諸島自古來即為中國不可分之神聖領土，堅持一中原則不動搖乃最基本者。任外部勢力及反動分子終將為歷史所唾棄。臺灣回歸乃不可逆轉、不可停止之歷史進程。任何企圖分裂國家之行為，皆為對中華民族根本利益及全中國人民共同意志之嚴重挑釁。吾等堅決維護國家主權及領土完整，堅持一中原則，反對任形之「臺獨」分裂圖謀。';

  @override
  String get aboutEasterEggMessage12 =>
      'TouchFish Client 用 AGPLv3 許可證開源，TouchFish 服器用 MIT 許可證開源，歡迎 Contribute！';

  @override
  String get aboutEasterEggMessage13 => 'TouchFish v5 加入論壇、公告、多聊天會話等新功！';

  @override
  String get aboutEasterEggMessage14 => '龍踏祥雲傳訊去，駿馬奔馳 TouchFish 來';

  @override
  String get aboutEasterEggMessage15 =>
      'TouchFish 之官方服器地址為 touchfish.xin，歡迎往訪！';

  @override
  String get aboutEasterEggMessage16 => 'TouchFish 傳訊於諸方！';

  @override
  String get aboutEasterEggMessage17 => '是時候摸魚矣！';

  @override
  String get aboutEasterEggMessage18 => '摸魚至 TouchFish！';

  @override
  String get aboutEasterEggMessage19 => '君何其能點也？？';

  @override
  String get aboutEasterEggLevel => 'TouchFisher 之級';

  @override
  String aboutEasterEggProgress(int nextLevel, int remaining) {
    return '距 Lv.$nextLevel：$remaining';
  }

  @override
  String get aboutEasterEggCompleted => '賀通關！君已達最高之級！';

  @override
  String get aboutEasterEggLevelName0 => '實則此乃永不顯示之級，君知之乎？賀君！';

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
  String get aboutEasterEggReset => '清進度';

  @override
  String get aboutEasterEggResetConfirmTitle => '確清進度';

  @override
  String get aboutEasterEggResetConfirmMessage => '確欲清諸彩蛋之進度乎？此將復君之級與擊數。';

  @override
  String get aboutEasterEggResetSuccess => '進度已清';

  @override
  String get aboutEasterEggResetCancel => '罷';

  @override
  String get aboutEasterEggResetConfirm => '確清';

  @override
  String get licensesTitle => '開源之許';

  @override
  String get licensesSearchHint => '索包…';

  @override
  String licensesPackageCount(int count) {
    return '$count 包';
  }

  @override
  String get licensesNoResults => '未得包';

  @override
  String get licensesVersion => '版本';

  @override
  String get licensesDescription => '描述';

  @override
  String get licensesLicenseType => '許可之類';

  @override
  String get licensesLinks => '鏈接';

  @override
  String get licensesHomepage => '主頁';

  @override
  String get licensesRepository => '倉庫';

  @override
  String get licensesLicenseText => '許可之文';

  @override
  String get licensesLicenseCopied => '許可之文已複至剪貼板';

  @override
  String get markdownCopyCode => '複代碼';

  @override
  String get markdownCodeCopied => '代碼已複至剪貼板';

  @override
  String get markdownSpoilerHidden => '已藏';

  @override
  String get settingsCorruptedResetNotice => '本地設置似已損，已復';

  @override
  String get debugLogs => '調試日誌';

  @override
  String get debugLogsDescription => '覽應用之運行日誌';

  @override
  String get debugNotificationTester => '通知之試';

  @override
  String get debugNotificationTesterDescription => '觸發諸類應用內通知與系統通知';

  @override
  String get debugNotificationTypePrivateMessage => '私聊消息';

  @override
  String get debugNotificationTypeGroupMessage => '群聊消息';

  @override
  String get debugNotificationTypeAnnouncement => '公告通知';

  @override
  String get debugNotificationTypeForum => '論壇通知';

  @override
  String get debugNotificationTypeInvite => '邀請通知';

  @override
  String get debugNotificationTypeGeneral => '通用通知';

  @override
  String get debugNotificationTestBody => '此乃用以驗通知之顯、列與路由之試訊。';

  @override
  String get debugNotificationTestInApp => '觸發應用內通知';

  @override
  String get debugNotificationTestSystem => '觸發系統通知';

  @override
  String get debugNotificationSystemUnavailable => '系統通知未初始化，或今平台不支持。';

  @override
  String get debugClearMessageDatabase => '清空消息庫';

  @override
  String get debugClearMessageDatabaseDescription => '刪除此客戶端本地所緩之消息。';

  @override
  String get debugClearMessageDatabaseConfirmTitle => '清空消息庫？';

  @override
  String get debugClearMessageDatabaseConfirmMessage =>
      '本地所緩之消息皆將刪除，服器之消息不受影響。';

  @override
  String get debugClearMessageDatabaseSuccess => '消息庫已清空。';

  @override
  String get debugCustomInfoDialog => '自定訊息框';

  @override
  String get debugCustomInfoDialogDescription => '預觀可為調者自定鈕之複用訊息框';

  @override
  String get debugCustomErrorDialog => '自定誤框';

  @override
  String get debugCustomErrorDialogDescription => '預觀可為調者自定鈕之複用誤框';

  @override
  String get debugInfoDialogDemoTitle => '服器配置已更';

  @override
  String get debugInfoDialogDemoMessage => '察得新服器配置，請擇次步之操。';

  @override
  String get debugErrorDialogDemoTitle => '消息同步未成';

  @override
  String get debugErrorDialogDemoMessage => '今同步之務未成，君可即復試，或啟設置以察連接。';

  @override
  String debugDialogSelectedAction(String action) {
    return '已擇操：$action';
  }

  @override
  String get debugMarkdownTester => 'Markdown 試';

  @override
  String get debugMarkdownTesterDescription => '輸 Markdown 而即觀其所渲之果';

  @override
  String get debugMarkdownTesterEditorTitle => 'Markdown 之輸';

  @override
  String get debugMarkdownTesterHint => '於此輸 Markdown';

  @override
  String get debugMarkdownTesterPreviewTitle => '渲染之觀';

  @override
  String get debugMarkdownTesterPreviewDescription => '所觀將隨 Markdown 之文而即更。';

  @override
  String get debugMarkdownTesterEmptyPreview => '渲染之果將見於此。';

  @override
  String get debugApiTester => 'API 試';

  @override
  String get debugApiTesterDescription => '手動發 API 請求以測試與服器之互動';

  @override
  String get debugApiTesterEndpoint => '端點';

  @override
  String get debugApiTesterEndpointHint => '如：/auth/login';

  @override
  String get debugApiTesterMethod => '請求之法';

  @override
  String get debugApiTesterMethodGet => 'GET';

  @override
  String get debugApiTesterMethodPost => 'POST';

  @override
  String get debugApiTesterUseToken => '攜 JWT Token';

  @override
  String get debugApiTesterUseTokenDescription =>
      'JWT 會話中自攜 token；閉之可試登入等不需認證之請求。';

  @override
  String get debugApiTesterUseTokenUnavailable => '唯 JWT 會話可用。';

  @override
  String get debugApiTesterEncryptRequest => '密請求之體';

  @override
  String get debugApiTesterEncryptRequestDescription =>
      '啟之，POST 請求將以 TouchFish 之密荷格式發之。';

  @override
  String get debugApiTesterEncryptRequestUnavailableForGet => 'GET 請求不行加密。';

  @override
  String get debugApiTesterQueryParameters => '詢參';

  @override
  String get debugApiTesterQueryParametersHint => '請輸作 GET 詢參之 JSON 之象';

  @override
  String get debugApiTesterRequestBody => '請求之體';

  @override
  String get debugApiTesterRequestBodyHint => '請輸作 POST 請求體之 JSON 之象';

  @override
  String get debugApiTesterSendRequest => '發請求';

  @override
  String get debugApiTesterResultTitle => '返回之果';

  @override
  String get debugApiTesterResultDescription => '觀今次所提交之參與服器之返。';

  @override
  String get debugApiTesterAwaitingResult => '發請求後，此將示所提交之參與返回之值。';

  @override
  String get debugApiTesterStatus => '狀';

  @override
  String get debugApiTesterStatusUnavailable => '不可';

  @override
  String get debugApiTesterRequestUrl => '請求之址';

  @override
  String get debugApiTesterRequestPayload => '請求之荷';

  @override
  String get debugApiTesterEncodedBody => '已編碼之請求體';

  @override
  String get debugApiTesterDecryptedResponse => '解後之返值';

  @override
  String get debugApiTesterRawResponse => '原返值';

  @override
  String get debugApiTesterError => '誤訊';

  @override
  String get debugApiTesterInvalidEndpoint => '請輸端點。';

  @override
  String get debugApiTesterInvalidBody => '請求之體須為 JSON 之象。';

  @override
  String get forumTitle => '論壇';

  @override
  String get forumNotFound => '論壇未得';

  @override
  String get forumDescription => '簡介';

  @override
  String get forumJoin => '入論壇';

  @override
  String get forumJoinSuccess => '成入論壇';

  @override
  String get forumLeave => '出論壇';

  @override
  String get forumLeaveHint => '確欲退出此論壇乎？出後將不得覽論壇之內容。';

  @override
  String get forumEdit => '纂論壇';

  @override
  String get forumDelete => '刪論壇';

  @override
  String get forumDeleteHint => '確欲刪除此論壇乎？此將並刪其下所有帖子。';

  @override
  String get forumPinnedPosts => '置頂帖子';

  @override
  String get forumNoPosts => '暫無帖子';

  @override
  String get forumPostDetail => '帖子之詳';

  @override
  String get forumPostNotFound => '帖子未得';

  @override
  String get forumReply => '回覆';

  @override
  String forumReplies(int count) {
    return '$count 條回覆';
  }

  @override
  String forumComments(int count) {
    return '$count 條評論';
  }

  @override
  String get forumNoComments => '暫無評論';

  @override
  String get forumTimeJustNow => '啱先';

  @override
  String forumTimeMinutesAgo(int count) {
    return '$count 分鐘前';
  }

  @override
  String forumTimeHoursAgo(int count) {
    return '$count 個鐘前';
  }

  @override
  String forumTimeDaysAgo(int count) {
    return '$count 日前';
  }

  @override
  String get forumPostTruncated => '內容已截斷';

  @override
  String get forumMore => '更多';

  @override
  String get forumCopyContent => '複製內容';

  @override
  String get forumCopied => '已複製';

  @override
  String get forumCommentPlaceholder => '書君之評論…';

  @override
  String get forumCommentSuccess => '評論已發';

  @override
  String get forumShare => '享';

  @override
  String get forumPublish => '發';

  @override
  String get forumComposeDiscardTitle => '唔要呢次編輯？';

  @override
  String get forumComposeDiscardBody => '內容已經存落草稿，但唔會發佈。';

  @override
  String get forumComposeKeepEditing => '繼續編輯';

  @override
  String get forumComposeDiscard => '唔要';

  @override
  String get forumDraftRestoreTitle => '有未發佈嘅草稿';

  @override
  String forumDraftRestoreBody(String preview) {
    return '$preview';
  }

  @override
  String get forumDraftRestoreAction => '恢復草稿';

  @override
  String get forumDraftDiscardAction => '唔要草稿';

  @override
  String forumDraftAttachmentSuffix(int count) {
    return '（+$count 個附件）';
  }

  @override
  String get forumComposePost => '發帖';

  @override
  String get forumComposeReply => '回帖';

  @override
  String get forumPostTitle => '標題';

  @override
  String get forumPostTitleRequired => '請輸入標題';

  @override
  String get forumPostContent => '內容';

  @override
  String get forumPostContentRequired => '請輸入內容';

  @override
  String get forumPostContentMarkdown => '通 Markdown 之體';

  @override
  String get forumPostSuccess => '帖子已發';

  @override
  String get forumReplySuccess => '回覆已發';

  @override
  String forumMembersCount(int count) {
    return '$count 位成員';
  }

  @override
  String get forumInviteMember => '邀成員';

  @override
  String get forumRemoveMember => '除成員';

  @override
  String get forumRemoveMemberHint => '確欲除此成員乎？';

  @override
  String forumMemberRoleEdit(String name) {
    return '纂 $name 之職';
  }

  @override
  String get forumMemberRole => '角色';

  @override
  String get forumMemberRoleHint => '0=成員，50=管員';

  @override
  String get forumRoleOwner => '主';

  @override
  String get forumRoleAdmin => '管員';

  @override
  String get forumRoleMember => '成員';

  @override
  String get forumTabJoined => '吾所入者';

  @override
  String get forumTabExplore => '探索';

  @override
  String get forumNoJoined => '君尚未入任何論壇';

  @override
  String get forumLoginRequiredTitle => '登入先睇到你加入咗嘅論壇';

  @override
  String get forumLoginRequiredDescription => '要帳號先入到論壇，未登入呢度係空嘅。';

  @override
  String get forumPostDescription => '述（可闕）';

  @override
  String get forumComposeAttachImage => '添圖';

  @override
  String get forumComposeAttachFile => '添附件';

  @override
  String get forumCopyLink => '複鏈接';

  @override
  String get forumCopyPost => '複帖';

  @override
  String get forumPostCopied => '帖文已複';

  @override
  String get forumCommentSend => '發';

  @override
  String get forumExpandEditor => '展纂器';

  @override
  String get forumMdBold => '粗體';

  @override
  String get forumMdItalic => '斜體';

  @override
  String get forumMdStrikethrough => '刪線';

  @override
  String get forumMdHeading => '標題';

  @override
  String get forumMdList => '列';

  @override
  String get forumMdQuote => '引';

  @override
  String get forumMdCode => '代碼';

  @override
  String get forumMdLink => '鏈接';

  @override
  String get forumCreateTitle => '建論壇';

  @override
  String get forumCreateTitleHint => '論壇之名';

  @override
  String get forumCreateDescriptionHint => '述（非必填）';

  @override
  String get forumCreateSuccess => '論壇已呈，待審';

  @override
  String get forumCreateFailed => '建論壇未成';

  @override
  String get forumPinPost => '置頂';

  @override
  String get forumUnpinPost => '去置頂';

  @override
  String get forumDeleteSuccess => '論壇已毀';

  @override
  String get forumDeleteFailed => '毀論壇未成';

  @override
  String get forumPostDelete => '刪帖子';

  @override
  String get forumPostDeleteHint => '確欲刪此帖子乎？其評論亦將並刪。';

  @override
  String get forumPostDeleteSuccess => '帖子已刪';

  @override
  String get forumPostDeleteFailed => '刪帖子未成';

  @override
  String get forumCommentDelete => '刪評論';

  @override
  String get forumCommentDeleteHint => '確欲刪此評論乎？';

  @override
  String get forumCommentDeleteSuccess => '評論已刪';

  @override
  String get forumCommentDeleteFailed => '刪評論未成';

  @override
  String get announcementTitle => '告示';

  @override
  String get announcementNoAnnouncements => '暫無告示';

  @override
  String get announcementCreate => '貼告示';

  @override
  String get announcementCreateHint => '書告示之內容…';

  @override
  String get announcementCreateEmpty => '內容不可無';

  @override
  String get announcementCreateSuccess => '告示已發';

  @override
  String get announcementCreateFailed => '發告示未成';

  @override
  String get announcementEdit => '改告示';

  @override
  String get announcementEditHint => '改告示之內容…';

  @override
  String get announcementEditSuccess => '告示已更';

  @override
  String get announcementEditFailed => '改告示未成';

  @override
  String get announcementEditEmpty => '內容不可無';

  @override
  String get announcementDelete => '刪告示';

  @override
  String get announcementDeleteConfirm => '確欲除此告示乎？';

  @override
  String get announcementDeleteSuccess => '告示已刪';

  @override
  String get announcementDeleteFailed => '刪告示未成';

  @override
  String get announcementLoadFailed => '載告示未成';

  @override
  String announcementSenderFallback(String uid) {
    return '用戶 $uid';
  }

  @override
  String get adminAnnouncements => '司告示府';

  @override
  String get adminAnnouncementsDescription => '建而治系統之告示';

  @override
  String get adminAccountManagement => '賬戶管理';

  @override
  String get adminAccountManagementDescription => '查察並管理用戶賬戶';

  @override
  String get adminAccountSearch => '檢索用戶名、郵箱或 UID';

  @override
  String get adminAccountCreate => '創建賬戶';

  @override
  String get adminAccountCreateDescription => '由管理員直建服務器賬戶';

  @override
  String get adminAccountUsername => '用戶名';

  @override
  String get adminAccountPassword => '密碼';

  @override
  String get adminAccountConfirmPassword => '再輸密碼';

  @override
  String get adminAccountEmail => '郵箱（可選）';

  @override
  String get adminAccountRole => '賬戶角色';

  @override
  String get adminAccountSign => '個性簽名（可選）';

  @override
  String get adminAccountIntroduction => '個人介紹（可選）';

  @override
  String get adminAccountRequired => '此項不可空';

  @override
  String get adminAccountPasswordMismatch => '兩次密碼不合';

  @override
  String get adminAccountCreateSuccess => '賬戶已創建';

  @override
  String get adminAccountCreateFailed => '創建賬戶未成，請察用戶名或權限';

  @override
  String get adminAccountLoadFailed => '加載用戶列表未成';

  @override
  String get adminAccountEmpty => '暫無用戶';

  @override
  String get adminAccountNoSearchResults => '無相符之用戶';

  @override
  String adminAccountOffsetIndicator(int start, int end, int total) {
    return '第 $start–$end 位（共 $total 用戶）';
  }

  @override
  String adminAccountCreated(String date) {
    return '創建時間：$date';
  }

  @override
  String get adminAccountChangeRole => '更改角色';

  @override
  String get adminAccountViewDevices => '視設備';

  @override
  String get adminAccountEdit => '編輯帳號';

  @override
  String get adminAccountEditDescription => '留空之欄則存舊不改。';

  @override
  String get adminAccountNewPassword => '新密碼（可空）';

  @override
  String get adminAccountEditSuccess => '帳號已更';

  @override
  String get adminAccountEditFailed => '帳號更而未成';

  @override
  String adminAccountChangeRoleTitle(String name) {
    return '更改 $name 之角色';
  }

  @override
  String get adminAccountCurrentRole => '當前角色';

  @override
  String get adminAccountRoleRoot => 'Root';

  @override
  String get adminAccountRoleAdmin => '管理員';

  @override
  String get adminAccountRoleUser => '用戶';

  @override
  String get adminAccountRoleBanned => '已封禁';

  @override
  String get adminAccountRoleChangeFailed => '更改角色未成';

  @override
  String get adminAccountUnbanFirst => '呢個帳號被封緊，解封咗先改角色';

  @override
  String adminAccountRoleChangeSuccess(String name, String role) {
    return '$name 之角色已改爲 $role';
  }

  @override
  String get adminAccountBanTitle => '封禁用戶';

  @override
  String get adminAccountBanAction => '封禁';

  @override
  String adminAccountBanConfirm(String name) {
    return '確認封禁 $name？該用戶將無法登錄。';
  }

  @override
  String adminAccountBanSuccess(String name) {
    return '$name 已被封禁';
  }

  @override
  String get adminAccountBanFailed => '封禁用戶未成';

  @override
  String get adminAccountUnbanTitle => '解封用戶';

  @override
  String get adminAccountUnbanAction => '解封';

  @override
  String adminAccountUnbanConfirm(String name) {
    return '確認解封 $name？';
  }

  @override
  String adminAccountUnbanSuccess(String name) {
    return '$name 已解封';
  }

  @override
  String get adminAccountUnbanFailed => '解封用戶未成';

  @override
  String get adminAccountDeleteTitle => '刪除用戶';

  @override
  String get adminAccountDeleteAction => '刪除';

  @override
  String adminAccountDeleteConfirm(String name) {
    return '永久刪除 $name？此操作不可撤銷。';
  }

  @override
  String adminAccountDeleteSuccess(String name) {
    return '$name 已被刪除';
  }

  @override
  String get adminAccountDeleteFailed => '刪除用戶未成';

  @override
  String get adminAccountTotalUsers => '位用戶';

  @override
  String get storageTitle => '存儲管理';

  @override
  String get storageUploadFile => '上傳文件';

  @override
  String get storageRefresh => '刷新';

  @override
  String get storageNotLoggedIn => '未登錄';

  @override
  String get storageNoFiles => '暫無文件';

  @override
  String get storageDeleteFile => '刪除文件';

  @override
  String storageDeleteConfirm(String fileName) {
    return '確要刪除 \"$fileName\"？此操作不可撤銷。';
  }

  @override
  String storageDeleted(String fileName) {
    return '已刪除：$fileName';
  }

  @override
  String get storageDeleteFailed => '刪除未成';

  @override
  String get storageDereference => '釋引用';

  @override
  String storageDereferenceConfirm(String fileName) {
    return '確釋汝對「$fileName」之引用乎？必待無引用後乃除其檔。';
  }

  @override
  String storageDereferenced(String fileName) {
    return '已釋引用：$fileName';
  }

  @override
  String get storageDereferenceFailed => '釋引用未成';

  @override
  String storageUploaded(String fileName) {
    return '已上傳：$fileName';
  }

  @override
  String get storageUploadFailed => '上傳未成';

  @override
  String get storageUploadError => '上傳錯誤';

  @override
  String get storageCouldNotReadFile => '無法讀取文件';

  @override
  String storageFileTooLarge(int size) {
    return '檔案過大，最大支援 $size MB';
  }

  @override
  String get storageUsed => '已用';

  @override
  String get storageUnlimited => '無限制';

  @override
  String get storageRetry => '重試';

  @override
  String get adminFileManagement => '文件管理';

  @override
  String get adminFileManagementDescription => '查看所有上傳文件，按用戶篩選，強制刪除文件。';

  @override
  String get adminFileFilterUid => '按用戶 ID 篩選...';

  @override
  String get adminFileFilter => '篩選';

  @override
  String get adminFileFilterClear => '清除';

  @override
  String get adminFileForceDelete => '強制刪除';

  @override
  String get adminFileForceDeleteTitle => '強制刪除文件';

  @override
  String adminFileForceDeleteConfirm(String fileName, String owner) {
    return '永久刪除 \"$fileName\"（主人：$owner）？\n\n此操作將從磁盤和庫中移除該文件，忽略所有引用。';
  }

  @override
  String adminFileForceDeleted(String fileName) {
    return '已強制刪除：$fileName';
  }

  @override
  String get adminFileForceDeleteFailed => '強制刪除未成';

  @override
  String get adminFileNoFiles => '服務器上暫無文件';

  @override
  String adminFileNoFilesForUid(String uid) {
    return '未找到 UID $uid 的文件';
  }

  @override
  String get adminFileSummaryFiles => '文件';

  @override
  String get adminFileSummaryUsers => '用戶';

  @override
  String get adminFileSummaryTotal => '總計';

  @override
  String get adminFileLoadFailed => '載文件未成';

  @override
  String get adminFileUnknown => '未知';

  @override
  String adminFileTileMeta(
    String owner,
    String uid,
    String size,
    int refs,
    int uploads,
  ) {
    return '所有者：$owner（編號 $uid）· $size · 總引 $refs · 傳 $uploads';
  }

  @override
  String adminFileUploadersTitle(int count) {
    return '上傳者（$count）';
  }

  @override
  String adminFileReferencesTitle(int count) {
    return '引用（$count）';
  }

  @override
  String get adminFileNoUploaders => '暫無上傳者記錄';

  @override
  String get adminFileNoReferences => '暫無引用記錄';

  @override
  String get adminFileDetailsLoadFailed => '加載文件詳情未成';

  @override
  String adminFileUserDisplay(String name, String uid) {
    return '$name（編號 $uid）';
  }

  @override
  String adminFileUploaderMeta(String uid, String time) {
    return '編號 $uid · $time';
  }

  @override
  String adminFileReferenceMeta(String user, String time) {
    return '$user · $time';
  }

  @override
  String get adminFileRefTypeMessage => '訊息';

  @override
  String get adminFileRefTypeForumPost => '論壇帖子';

  @override
  String get adminFileRefTypeSticker => '表情';

  @override
  String get adminFileRefTypeUnknown => '其他';

  @override
  String adminFileReferencesTruncated(int shown, int total) {
    return '僅顯示最近 $shown 條，共 $total 條引用';
  }

  @override
  String adminFileSummaryStats(int files, int users, String total) {
    return '文件：$files · 用戶：$users · 總計：$total';
  }

  @override
  String get chatFunctionTabFiles => '文件';

  @override
  String get chatFunctionTabEmoji => '表情';

  @override
  String get chatFunctionTabSpecial => '特別消息';

  @override
  String get chatFunctionTabFilesHint => '擇將送之文件';

  @override
  String get chatFunctionTabEmojiHint => '表情擇器即將推出';

  @override
  String get chatFunctionTabSpecialHint => '特別消息即將推出';

  @override
  String get chatFunctionPickFile => '選擇文件';

  @override
  String get chatInputPickServerFile => '從服務器選擇';

  @override
  String get chatSyncHistory => '正在同步聊天記錄...';

  @override
  String chatSyncHistoryProgress(int count, int round) {
    return '正在同步歷史消息：第 $round 輪，共 $count 條';
  }

  @override
  String chatSyncComplete(int count) {
    return '同步完成：共 $count 條消息';
  }

  @override
  String get serverFilePickerSearch => '尋文件...';

  @override
  String get serverFilePickerEmpty => '尚無上傳過的文件';

  @override
  String get serverFilePickerNoMatch => '無匹配的文件';

  @override
  String get serverFilePickerError => '加載文件未成';

  @override
  String get chatSendFailed => '發送未成';

  @override
  String get chatSendAction => '傳送';

  @override
  String get chatCreateGroup => '創建羣組';

  @override
  String get chatAddFriend => '結交好友';

  @override
  String get chatAddFriendHint => '輸入用戶名或 UID';

  @override
  String get chatSendFailedBanned => '你已被封禁，無法發送訊息';

  @override
  String get chatSendFailedMuted => '你畀人禁言咗，暫時發唔到消息';

  @override
  String get chatSendFailedReadonly => '帳號係只讀封禁，發唔到消息';

  @override
  String get chatSendFailedRateLimited => '發送訊息過快，請稍後再試';

  @override
  String get chatSendFailedNotFriends => '你與該用戶不是好友';

  @override
  String get chatSendFailedNotGroupMember => '你不是該羣成員';

  @override
  String get chatSendFailedTooLong => '訊息過長';

  @override
  String get groupNameLabel => '羣組名稱';

  @override
  String get groupIntroLabel => '羣組簡介';

  @override
  String get groupEnterHintLabel => '入羣提示';

  @override
  String get groupEnterHintHelp => '成員入羣後顯示於聊天頂部';

  @override
  String get groupEnterHintUpdated => '入羣提示已更新';

  @override
  String get groupManagement => '羣組管理';

  @override
  String get mentionEveryoneLabel => '皆';

  @override
  String get groupRename => '更羣名';

  @override
  String get groupRenameHint => '書新羣名';

  @override
  String get groupRenameUpdated => '羣名已更';

  @override
  String get groupNicknameLabel => '吾之羣昵稱';

  @override
  String get groupNicknameEditTitle => '改羣昵稱';

  @override
  String groupNicknameEditOtherTitle(String name) {
    return '改 $name 之羣昵稱';
  }

  @override
  String get groupNicknameHint => '空則用本名';

  @override
  String get groupNicknameUpdated => '羣昵稱已更';

  @override
  String get groupNicknameEditAction => '改昵稱';

  @override
  String get groupOpen => '打開羣聊';

  @override
  String get groupCreateNameEmpty => '羣組名稱不可為空';

  @override
  String groupCreateNameLength(int minLen, int maxLen) {
    return '羣組名稱長度需在 $minLen 至 $maxLen 字元之間';
  }

  @override
  String get groupCreateFailedLimit => '創建未成，請檢查羣組數量限制';

  @override
  String get groupSettingsSection => '羣組設定';

  @override
  String get groupMembersSection => '成員';

  @override
  String get groupJoinRequestsSection => '入羣申請';

  @override
  String get groupJoinPolicy => '入羣方式';

  @override
  String get groupJoinPolicyOpen => '允許自由入羣';

  @override
  String get groupJoinPolicyOpenDesc => '邊個都可以直接入，唔使審核';

  @override
  String get groupJoinPolicyApproval => '允許審批入羣';

  @override
  String get groupJoinPolicyApprovalDesc => '邊個都可以申請，羣主或管理員審批後入羣';

  @override
  String get groupJoinPolicyInvite => '只准邀請';

  @override
  String get groupJoinPolicyInviteDesc => '每個成員都可以請朋友，請到就入得';

  @override
  String get groupJoinPolicyAdminInvite => '只准管理員邀請';

  @override
  String get groupJoinPolicyAdminInviteDesc => '只有羣主同管理員請得，請到就入得';

  @override
  String get groupSearchable => '准人搜到';

  @override
  String get groupSearchableDesc => '熄咗之後搜唔到，但已有邀請同羣號直達照用';

  @override
  String get groupAllowDirectJoin => '允許直接加入';

  @override
  String get groupAllowDirectJoinDesc => '非羣成員可以自行申請加入';

  @override
  String get groupRequireReview => '需要審核';

  @override
  String get groupRequireReviewDesc => '加入或邀請需羣主審核';

  @override
  String get groupFeaturesSection => '羣功能';

  @override
  String get groupEssenceFeature => '精華訊息';

  @override
  String get groupEssenceFeatureDesc => '允許管理員標記精華訊息';

  @override
  String get groupPublicMessagesFeature => '公開訊息預覽';

  @override
  String get groupPublicMessagesFeatureDesc => '允許非羣員唯讀覽羣訊息';

  @override
  String get groupTransferOwner => '轉讓羣主';

  @override
  String get groupTransferOwnerConfirm => '轉讓後你將失去羣主權限，確要繼續嗎？';

  @override
  String get groupTransferOwnerConfirmAction => '確認轉讓';

  @override
  String get groupSelectNewOwner => '選擇新羣主';

  @override
  String get groupLeave => '退出羣組';

  @override
  String get groupLeaveConfirm => '確要退出該羣組嗎？';

  @override
  String get groupLeaveOwnerHint => '羣主需先轉讓羣主後方可退出';

  @override
  String get groupDissolve => '解散羣聊';

  @override
  String get groupDissolveConfirm => '此將永解羣聊並逐諸成員，不可復也。';

  @override
  String get groupDissolveAction => '解散';

  @override
  String get groupDissolveSuccess => '羣聊已解';

  @override
  String get groupDissolveFailed => '解散羣聊未成';

  @override
  String get groupInviteMember => '邀請成員';

  @override
  String get groupInviteMemberHint => '輸入好友的用戶名或 UID';

  @override
  String get groupInvitePendingReview => '已發送邀請，等待審核';

  @override
  String get groupInviteJoined => '已邀請加入羣組';

  @override
  String get groupInviteFailed => '邀請未成，請確認對方存在且已是您的好友';

  @override
  String get groupAvatarPermissionDenied => '僅羣主或管員可修改羣頭像';

  @override
  String get groupAvatarUpdateSuccess => '羣頭像已更新';

  @override
  String get groupAvatarUploadFailedSize => '上傳未成，請檢查檔案大小';

  @override
  String get groupJoinDirectRequest => '直接申請加入';

  @override
  String groupJoinInvitedBy(String name) {
    return '由 $name 邀請';
  }

  @override
  String get groupRemoveAdmin => '取消管理員';

  @override
  String get groupSetAdmin => '設為管理員';

  @override
  String get groupRemoveMemberAction => '移出羣組';

  @override
  String get roleOwner => '羣主';

  @override
  String get roleAdmin => '管員';

  @override
  String get commonCancel => '取消';

  @override
  String get commonMe => '（我）';

  @override
  String get commonOk => '確定';

  @override
  String get draftsTitle => '草稿箱';

  @override
  String get inboxAllClear => '沒有待處理的通知';

  @override
  String get forumFilterWithAttachment => '有附件';

  @override
  String get forumFilterMine => '我發佈的';

  @override
  String get forumFilterNoMatch => '沒有符合篩選條件的帖子';

  @override
  String get chatConnectionReconnecting => '連線已中斷，正在重連…';

  @override
  String chatConnectionReconnectingAttempt(int attempt, int max) {
    return '正在重連（$attempt/$max）…';
  }

  @override
  String get videoTapToPlay => '點擊播放';

  @override
  String get messageSendTimeout => '發送逾時，請檢查網路後重試';

  @override
  String get messageSendNetworkFailed => '網路中斷，此訊未送出';

  @override
  String get messageSendRejected => '伺服器未接受此訊';

  @override
  String get messageSendUploadFailed => '附件上傳未成';

  @override
  String failedMessagesCount(int count) {
    return '$count 則未送出';
  }

  @override
  String get failedMessagesRetryAll => '全部重送';

  @override
  String get imageCopyLink => '複製圖片連結';

  @override
  String get imageLinkCopied => '連結已複製';

  @override
  String get imageSave => '存至本機';

  @override
  String get imageOpenInNewTab => '於新分頁開啟';

  @override
  String get imageOpenedInNewTab => '已於新分頁開啟';

  @override
  String imageSaved(String path) {
    return '已存至 $path';
  }

  @override
  String get imageSaveFailed => '儲存失敗';

  @override
  String get imageShare => '分享';

  @override
  String get imageShareFailed => '分享失敗';

  @override
  String get settingsSearchHint => '搜尋設定';

  @override
  String get settingsSearchEmpty => '無相符之設定';

  @override
  String get reviewReasonHint => '駁回之由（可不填，將告於呈者）';

  @override
  String get reviewReasonPresetIncomplete => '資料未備';

  @override
  String get reviewReasonPresetOffTopic => '題不相符';

  @override
  String get reviewReasonPresetDuplicate => '重複呈遞';

  @override
  String get reviewReasonPresetInappropriate => '不宜公示';

  @override
  String get notificationMarkAllRead => '悉已讀之';

  @override
  String get notificationMarkAllReadFailed => '標讀未成，請復試';

  @override
  String get notificationDelete => '刪通知';

  @override
  String get notificationDeleted => '通知已刪';

  @override
  String get notificationDeleteFailed => '刪除未成，請復試';

  @override
  String get notificationSwipeToDelete => '刪';

  @override
  String get loginErrorPendingActivation => '帳未啟，請先驗其郵';

  @override
  String get loginErrorBanned => '帳號已被封禁';

  @override
  String get ticketReport => '糾舉';

  @override
  String get ticketReportDesc => '糾舉違規之內容或人';

  @override
  String get ticketConsult => '建言';

  @override
  String get ticketAppeal => '申辯';

  @override
  String get ticketMyTickets => '吾之工單';

  @override
  String get ticketOwnerNotice =>
      '請注意，該頁工單用於向服主建議。如需向 TouchFish 項目組提出 Bug 或功能請求，請使用 GitHub Issues 或 feedback.touchfish.us.ci';

  @override
  String get ticketFeedback => '求助與建言';

  @override
  String get ticketComposeTitle => '題';

  @override
  String get ticketComposeContent => '詳述';

  @override
  String get ticketComposeSubmit => '呈';

  @override
  String get ticketSubmitted => '工單已呈';

  @override
  String get ticketSubmitFailed => '呈遞未成，請復試';

  @override
  String get ticketTypeDisabled => '此類工單未開';

  @override
  String get ticketEmpty => '尚無工單';

  @override
  String get ticketStatusOpen => '待理';

  @override
  String get ticketStatusProcessing => '理中';

  @override
  String get ticketStatusResolved => '已理';

  @override
  String get ticketStatusRejected => '未准';

  @override
  String get ticketReplyLabel => '批註';

  @override
  String get ticketQueue => '工單之列';

  @override
  String get ticketHandleProcessing => '始理之';

  @override
  String get ticketHandleResolved => '標為已理';

  @override
  String get ticketHandleRejected => '駁回';

  @override
  String get ticketHandled => '已更';

  @override
  String get ticketTarget => '所涉';

  @override
  String get ticketPriority => '緩急';

  @override
  String get ticketPriorityLow => '緩';

  @override
  String get ticketPriorityNormal => '平常';

  @override
  String get ticketPriorityHigh => '急';

  @override
  String get ticketPriorityUrgent => '火急';

  @override
  String get ticketAssignee => '主事';

  @override
  String get ticketUnassigned => '未派';

  @override
  String get ticketAssignToMe => '交予我';

  @override
  String get ticketClearAssignee => '撤派';

  @override
  String get ticketThreadTitle => '往來';

  @override
  String get ticketMessageHint => '再述…';

  @override
  String get ticketSend => '發';

  @override
  String get ticketMuted => '已禁言，暫不得言';

  @override
  String get ticketBanned => '此號已封，不得為之';

  @override
  String get ticketPendingActivation => '此號未啟，請先驗郵';

  @override
  String ticketUnreadReplies(int count) {
    return '$count 封未讀';
  }

  @override
  String get ticketAttachments => '附件';

  @override
  String get ticketAddAttachment => '添圖';

  @override
  String get ticketUploadFailed => '附件上傳未成';

  @override
  String get ticketChangeStatus => '改其狀';

  @override
  String get ticketThreadEmptyTitle => '尚無回覆';

  @override
  String get ticketThreadEmptyDesc => '發一言以啟對話';

  @override
  String get ticketTargetPost => '帖';

  @override
  String get ticketTargetComment => '評';

  @override
  String get ticketTargetUser => '人';

  @override
  String get ticketTargetForum => '版';

  @override
  String ticketReplies(int count) {
    return '$count 迴';
  }

  @override
  String get ticketAddFile => '添附';

  @override
  String get ticketMore => '更多';

  @override
  String get ticketAssignToOther => '指派予…';

  @override
  String get ticketStaffReply => '吏';

  @override
  String get ticketContentRequired => '請述其事，或附一物';

  @override
  String get ticketTypeName => '類';

  @override
  String get ticketUnknownUser => '不知誰';

  @override
  String get refresh => '翻新';

  @override
  String get ticketSortByPriority => '緩急';

  @override
  String get ticketSortByTime => '時';

  @override
  String get ticketFilter => '篩';

  @override
  String get ticketFilterReset => '復原';

  @override
  String get ticketFilterApply => '行';

  @override
  String get ticketCreatorFilter => '啟者（名或編號）';

  @override
  String get ticketCreatorNotFound => '無此人';

  @override
  String get ticketAllTickets => '諸單';

  @override
  String get ticketAttachmentLimit => '附件過多';

  @override
  String get punishmentTitle => '刑罰之錄';

  @override
  String get punishmentNoticeLocked => '處分未到期，此訊暫不可刪';

  @override
  String get punishmentCreate => '加罰';

  @override
  String get punishmentKindLabel => '類';

  @override
  String get punishmentKindWarn => '警';

  @override
  String get punishmentKindMute => '禁言';

  @override
  String get punishmentKindBan => '封禁（只讀）';

  @override
  String get punishmentKindBanFull => '完全封禁';

  @override
  String get punishmentReasonLabel => '其由（必填）';

  @override
  String get punishmentReasonRequired => '請書其由';

  @override
  String get punishmentDurationLabel => '期';

  @override
  String get punishmentDurationPermanent => '永';

  @override
  String get punishmentRevoke => '解罰';

  @override
  String get punishmentActive => '方行';

  @override
  String get punishmentInactive => '已廢';

  @override
  String get punishmentEmpty => '尚無刑錄';

  @override
  String get punishmentCreateSuccess => '罰已行';

  @override
  String get punishmentCreateFailed => '事未成';

  @override
  String get notificationFilterAll => '悉';

  @override
  String get notificationFilterImportant => '要';

  @override
  String get notificationFilterTicket => '工單';

  @override
  String get notificationPriorityEmpty => '今無要訊';

  @override
  String get notificationPriorityEmptyHint => '告示、常覆等訊可於「悉」或各頁觀之';

  @override
  String notificationPriorityMore(int count) {
    return '尚有 $count 條常訊';
  }

  @override
  String notificationSummary(int total, int unread) {
    return '共 $total 條 · 未讀 $unread 條';
  }

  @override
  String get notificationEmptyDescription => '公告、處分、好友申請等系統通知都會出現喺呢度';

  @override
  String get notificationViewAll => '查看全部通知';

  @override
  String get notificationNoMore => '冇更多通知喇';

  @override
  String get notificationCategoryOther => '其它';

  @override
  String get notificationLockedBadge => '未到期唔可刪';

  @override
  String get notificationUnreadBadge => '未讀';

  @override
  String get notificationFilterSystem => '系統';

  @override
  String get notificationFilterForum => '論壇';

  @override
  String get notificationFilterFriend => '友';

  @override
  String get notificationFilterGroup => '群';

  @override
  String get timeJustNow => '方今';

  @override
  String timeMinutesAgo(int count) {
    return '$count 分前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count 時前';
  }

  @override
  String get timeYesterday => '昨日';

  @override
  String timeDaysAgo(int count) {
    return '$count 日前';
  }

  @override
  String get draftsEmpty => '暫無草稿';

  @override
  String get draftsEmptyHint => '編輯帖子時會自動存到本機';

  @override
  String get draftsDelete => '刪除草稿';

  @override
  String get draftsDeleteConfirm => '刪除後無法復原，確定要刪除這則草稿嗎？';

  @override
  String draftsUpdatedAt(String time) {
    return '更新於 $time';
  }

  @override
  String draftsAttachmentCount(int count) {
    return '$count 個附件';
  }

  @override
  String get commonFailedOperation => '操作未成，請重試';

  @override
  String get commonLoadFailed => '載入失敗';

  @override
  String get commonRetryLater => '晏啲再試過';

  @override
  String get commonUserNotFound => '未找到該用戶';

  @override
  String get commonFileReadError => '無法讀取檔案';

  @override
  String get chatLoading => '加載中...';

  @override
  String get chatInputNotConnected => '未連接到聊天服務器';

  @override
  String get chatInviteAcceptFailed => '接受結友請求未成';

  @override
  String get chatInviteRejectFailed => '拒絕結友請求未成';

  @override
  String get userProfileFriendRequestHint => '致以問候...';

  @override
  String userProfileFriendRequestSent(String username) {
    return '已向 $username 送結友請求';
  }

  @override
  String get userProfileFriendRequestFailed => '送結友請求未成';

  @override
  String get settingsCategoryConnection => '接';

  @override
  String get settingsCategoryStorage => '儲';

  @override
  String get settingsLocalStorageTitle => '本地儲存';

  @override
  String get settingsCallRingtoneTitle => '來電鈴聲';

  @override
  String get settingsCallRingtoneDesc => '來電時鳴鈴。閉後仍有來電提示與震動。';

  @override
  String get settingsNotifyWithHaptic => '通知觸感反饋';

  @override
  String get settingsNotifyWithHapticDescription => '收到應用內新通知時觸發觸感反饋';

  @override
  String get settingsLockscreenReplyTitle => '鎖屏快捷回覆';

  @override
  String get settingsLockscreenReplyDesc => '鎖屏狀態下可直接透過通知回覆訊息，訊息內容將在鎖屏可見';

  @override
  String get settingsMediaProxy => '媒體代理';

  @override
  String get settingsMediaProxyDescription =>
      '於本機運行 HTTP 代理以緩存並流式播放媒體，提供更流暢之播放體驗';

  @override
  String get settingsMediaProxyUnsupported => '當前平台不支持此功能';

  @override
  String get settingsForceExplicitSyncTitle => '進入聊天時強制顯式同步';

  @override
  String get settingsForceExplicitSyncDesc => '打開聊天時始終顯示同步指示器並拉取更新（原行為）';

  @override
  String get settingsExplicitSyncCooldownTitle => '顯式同步間隔';

  @override
  String get settingsExplicitSyncCooldownDesc =>
      '距上次進入聊天觸發的同步超過該時間後，下次進入將再次顯示同步指示器';

  @override
  String get settingsSeconds10 => '10 秒';

  @override
  String get settingsSeconds30 => '30 秒';

  @override
  String get settingsSeconds60 => '1 分鐘';

  @override
  String get settingsSeconds120 => '2 分鐘';

  @override
  String get settingsSeconds300 => '5 分鐘';

  @override
  String get settingsStorageUsed => '已用空間';

  @override
  String get settingsStorageFree => '可用空間';

  @override
  String get settingsStorageUnavailable => '當前平台不支持查看磁盤信息';

  @override
  String get settingsChatStorage => '聊天消息存儲';

  @override
  String get settingsChatStorageDescription => '查察並管理本地緩存之聊天消息';

  @override
  String get settingsCloudFiles => '雲端文件';

  @override
  String get settingsCloudFilesDescription => '管理上傳至服務器之文件';

  @override
  String get settingsAppCache => '應用緩存';

  @override
  String get settingsMediaCache => '媒體代理緩存';

  @override
  String get settingsFlutterCache => 'Flutter 緩存';

  @override
  String get settingsClearAllCache => '清除全部緩存';

  @override
  String get settingsClearCache => '清除';

  @override
  String get settingsCacheCleared => '緩存已清除';

  @override
  String get settingsEnableAnimationsTitle => '界面動畫';

  @override
  String get settingsEnableAnimationsDesc => '啟用頁面與界面動畫';

  @override
  String get settingsLayoutModeTitle => '佈局模式';

  @override
  String get settingsLayoutModeDesc => '擇寬屏或窄屏之佈局';

  @override
  String get settingsLayoutModeAuto => '自動';

  @override
  String get settingsLayoutModeForceWide => '強寬屏';

  @override
  String get settingsLayoutModeForceNarrow => '強窄屏';

  @override
  String get settingsWideThresholdTitle => '寬屏切換之限';

  @override
  String get settingsWideThresholdDesc => '窗寬至此值則易寬屏佈局（惟自動模式生效）';

  @override
  String get settingsSplitThresholdTitle => '分欄之限';

  @override
  String get settingsSplitThresholdDesc => '窗寬至此值，列表與詳情方並列而陳（惟自動模式生效）';

  @override
  String settingsWideThresholdValue(Object px) {
    return '$px px';
  }

  @override
  String get settingsSinglePageStyleTitle => '單頁之風';

  @override
  String get settingsSinglePageStyleDesc => '論壇區不設寬屏分欄，復整屏列表以至詳情之單頁導覽';

  @override
  String get settingsForumHideEmptyPaneTitle => '論壇空欄則隱';

  @override
  String get settingsForumHideEmptyPaneDesc => '論壇列與論壇詳情獨占全屏，惟開帖時分欄，出帖即復';

  @override
  String get settingsCommandPaletteTitle => '命令之板';

  @override
  String get settingsCommandPaletteDesc => '桌面按 Ctrl/Cmd+K 以呼命令之板（預設開；閉之則不可呼）';

  @override
  String get settingsWeakNetworkTitle => '弱網模式';

  @override
  String get settingsWeakNetworkDesc => '網絡不穩定時使用定時同步';

  @override
  String get settingsSyncModeTitle => '同步之式';

  @override
  String get settingsSyncModeDesc => '全量同步者，離線存諸會話之記錄；僅閱之式惟同步所啟之會話（不保證離線皆全）。';

  @override
  String get settingsSyncModeFull => '全量同步';

  @override
  String get settingsSyncModeBrowsing => '僅閱';

  @override
  String get settingsDataSavingTitle => '省流量模式';

  @override
  String get settingsDataSavingDesc => '點擊後才加載媒體內容';

  @override
  String get settingsThumbnailPreviewTitle => '聊天圖片使用縮略圖';

  @override
  String get settingsThumbnailPreviewDesc => '氣泡中加載服務端縮略圖，點開後加載原圖（省流量）';

  @override
  String get settingsAutoOriginalImageTitle => '細圖直接睇原圖';

  @override
  String get settingsAutoOriginalImageDesc => '唔超過所選上限嘅圖直接載原圖，唔使先睇縮圖';

  @override
  String get settingsAutoOriginalOff => '熄咗';

  @override
  String get settingsAutoOriginalMb1 => '1 MB';

  @override
  String get settingsAutoOriginalMb2 => '2 MB';

  @override
  String get settingsAutoOriginalMb5 => '5 MB';

  @override
  String get settingsAutoOriginalMb10 => '10 MB';

  @override
  String get settingsImageCompressionTitle => '送圖前壓縮';

  @override
  String get settingsImageCompressionDesc => '上傳前於本機重編碼（長邊 1920，有損），以省流量與儲存';

  @override
  String get settingsImageCompressionQualityTitle => '壓縮品質';

  @override
  String get settingsImageCompressionQualityDesc => '數值愈低，檔案愈小，畫質之損愈顯';

  @override
  String get settingsIpOverrideTitle => 'IP 覆蓋模式';

  @override
  String get settingsIpOverrideDesc => '連接指定 IP，同時保留原域名用於 TLS';

  @override
  String get settingsIpOverrideOff => '關閉';

  @override
  String get settingsIpOverrideMixed => '指定域名';

  @override
  String get settingsIpOverrideComplete => '全部連接';

  @override
  String get settingsIpOverrideDomainsTitle => '覆蓋域名';

  @override
  String get settingsIpOverrideDomainsDesc => '每行一個域名';

  @override
  String get settingsIpOverrideEntriesTitle => '覆蓋 IP';

  @override
  String get settingsIpOverrideEntriesDesc => '每行一個 IP 或 IP:端口';

  @override
  String get settingsIpOverrideNoEntry => '尚未配置覆蓋 IP';

  @override
  String get settingsConnectionStatusTitle => '連接狀態';

  @override
  String get settingsConnectionStatusDesc => '查看連接狀態並運行自檢';

  @override
  String get settingsConnectivitySelfCheckTitle => '連通性自檢';

  @override
  String get settingsConnectivitySelfCheckDesc => '測試服務器和已配置之 IP 節點';

  @override
  String get settingsConnectivityFailed => '連接未成';

  @override
  String get chatSearchAllMessages => '搜索所有聊天';

  @override
  String get chatExportTitle => '導出聊天記錄';

  @override
  String get chatExportJson => '導出 JSON';

  @override
  String get chatExportCsv => '導出 CSV';

  @override
  String get chatExportSuccess => '聊天記錄已導出';

  @override
  String get chatExportEmpty => '暫無消息可導出';

  @override
  String get settingsResetStatsRooms => '房間數';

  @override
  String get settingsResetStatsMessages => '消息數';

  @override
  String get settingsResetStatsSize => '數據庫大小';

  @override
  String get settingsDatabaseExport => '導出本地數據庫';

  @override
  String get settingsDatabaseImport => '導入本地數據庫';

  @override
  String get settingsDatabaseExportSuccess => '本地數據庫已導出';

  @override
  String settingsDatabaseImportSuccess(int count) {
    return '已導入 $count 條消息';
  }

  @override
  String get settingsLocalDatabase => '本地數據庫';

  @override
  String get settingsOpenDatabaseFolder => '打開數據庫目錄';

  @override
  String get settingsLocalDatabaseSize => '本地消息數據庫';

  @override
  String get settingsResetLocalMessages => '重置本地消息';

  @override
  String get settingsResetLocalMessagesConfirm =>
      '將刪除此客戶端之所有本地緩存消息，服務器上之消息不受影響。';

  @override
  String get settingsNoLocalMessages => '暫無本地存儲之消息';

  @override
  String settingsLocalMessageCount(int count, String size) {
    return '$count 條消息 · $size';
  }

  @override
  String get maxCachedRooms => '緩存房間數';

  @override
  String get maxCachedRoomsDesc => '內存所存聊天房數之上限，逾則逐最久未用者';

  @override
  String maxCachedRoomsCount(Object count) {
    return '$count 個';
  }

  @override
  String get settingsAutoLoadStickersTitle => '自載貼圖與表情';

  @override
  String get settingsAutoLoadStickersDesc => '自下載並緩貼圖。關後需手點貼圖方載之。';

  @override
  String get settingsChatStickerRecentTabTitle => '聊天表情板顯示「最近所用」';

  @override
  String get settingsChatStickerRecentTabDesc => '既閉，則聊天表情板不復見「最近所用」一欄，惟餘表情包。';

  @override
  String get settingsClearStickerCache => '清貼圖緩';

  @override
  String get settingsClearStickerCacheDescription => '刪本地所緩之貼圖。';

  @override
  String get settingsClearLocalMessages => '清除';

  @override
  String get stickerMarketTitle => '貼圖';

  @override
  String get stickerSortByDate => '按時間排序';

  @override
  String get stickerSortByUsage => '按熱度排序';

  @override
  String get stickerMarketTab => '貼圖市場';

  @override
  String get stickerOwnedTab => '已收藏';

  @override
  String get stickerSearchHint => '搜索貼圖包';

  @override
  String get stickerRemovePack => '移除貼圖包';

  @override
  String get stickerAddPack => '添加貼圖包';

  @override
  String get stickerMyPacks => '我之貼圖包';

  @override
  String stickerCountLabel(int count) {
    return '$count 個表情';
  }

  @override
  String get stickerCreatePack => '創建貼圖包';

  @override
  String get stickerPackName => '名稱';

  @override
  String get stickerPackPrefix => '前綴';

  @override
  String get stickerPackDescription => '簡介';

  @override
  String get stickerPackCreate => '創建';

  @override
  String get stickerAddSticker => '添加貼圖';

  @override
  String get stickerSlugLabel => '代碼';

  @override
  String get stickerNameLabel => '貼圖名稱';

  @override
  String get stickerTokenHelper => '容中文、字母、數字、_ 與 -';

  @override
  String get stickerAdd => '添加';

  @override
  String get stickerDeletePack => '刪除貼圖包';

  @override
  String get stickerDeletePackConfirm => '刪咗呢個表情包？入面啲表情會一齊冇。';

  @override
  String get stickerDeletePackFailed => '刪表情包失敗';

  @override
  String get stickerDeleteStickerFailed => '刪表情失敗';

  @override
  String get forumSearchTitle => '搜索論壇';

  @override
  String get forumSearchPostsTitle => '搜索帖子';

  @override
  String get forumSearchHint => '搜索論壇或帖子';

  @override
  String get forumSearchCurrentForumHint => '搜索當前論壇帖子';

  @override
  String get forumSearchForumsHeader => '論壇';

  @override
  String get forumSearchPostsHeader => '帖子';

  @override
  String get stickerNoPacks => '暫無已藏貼圖包';

  @override
  String get stickerRecent => '最近所用';

  @override
  String get stickerPacks => '表情包';

  @override
  String get stickerNoRecentStickers => '未有近期所用之表情';

  @override
  String get stickerBrowseMarket => '瀏覽表情包市場';

  @override
  String get stickerLoadError => '載入失敗，點擊重試';

  @override
  String get commonUnknown => '未知';

  @override
  String get groupSearchTitle => '尋群';

  @override
  String get groupSearchHint => '尋群';

  @override
  String get groupSearchTooltip => '尋群';

  @override
  String get groupSearchStartHint => '請始尋群';

  @override
  String get groupSearchNotFound => '未尋得群';

  @override
  String get groupProfileTitle => '群聊之詳';

  @override
  String get groupProfileIntroduction => '群聊之介';

  @override
  String get groupProfileEnterHint => '入群之示';

  @override
  String get groupProfileGroupId => '群聊之號';

  @override
  String get groupProfileGroupIdCopied => '群聊之號已錄';

  @override
  String groupProfileMembers(int count) {
    return '群員之數：$count';
  }

  @override
  String get groupProfileRequireReview => '須群管審核乃入';

  @override
  String get groupProfileRequireReviewNo => '毋須群管審核即入';

  @override
  String get groupProfileJoin => '入群';

  @override
  String get groupProfileJoinSuccess => '已入群矣';

  @override
  String get groupProfileJoinPending => '申請已投，候群管審核';

  @override
  String get groupJoinMessageTitle => '入群申請留言';

  @override
  String get groupJoinMessageHint => '選填：向群管說明欲入之由';

  @override
  String get groupInviteMessageTitle => '邀請留言';

  @override
  String get groupInviteMessageHint => '選填：致審核者之說明';

  @override
  String get groupProfileJoinFailed => '入群未成';

  @override
  String get groupProfileAlreadyMember => '已在群中矣';

  @override
  String get groupProfileNotFound => '群不存';

  @override
  String get groupProfileCreator => '群主';

  @override
  String get groupProfileInviteOnly => '僅限邀';

  @override
  String get groupProfilePreviewSection => '訊息預覽';

  @override
  String get groupProfilePreviewHint => '僅示公開訊息，入群乃可與談。';

  @override
  String get groupProfilePreviewEmpty => '暫無可覽之訊息';

  @override
  String get groupProfilePreviewLoadOlder => '載更早之訊息';

  @override
  String get forwardSearchTitle => '轉發';

  @override
  String get forwardSearchHint => '請尋用戶與群聊';

  @override
  String get forwardSearchNotFound => '未尋得合意之項';

  @override
  String get forwardConfirmTitle => '確認轉發此訊息？';

  @override
  String forwardConfirmContent(String name) {
    return '將此訊息轉發予 $name？';
  }

  @override
  String get forwardWhereTitle => '轉發後欲往何處？';

  @override
  String get forwardGoToTarget => '至轉發之位';

  @override
  String get forwardStay => '留於原位';

  @override
  String get forwardSending => '轉發中...';

  @override
  String get forwardSuccess => '轉發已成';

  @override
  String get forwardFailed => '轉發未成';

  @override
  String get updateAvailableTitle => '發現新版本';

  @override
  String updateAvailableMessage(String currentVersion, String remoteVersion) {
    return '現行版本：$currentVersion\n新版本：$remoteVersion\n即時更新否？';
  }

  @override
  String get updateNow => '即時更新';

  @override
  String get updateLater => '稍後';

  @override
  String get updateDownloading => '正在下載更新...';

  @override
  String get updateChangelogTitle => '更新銘文';

  @override
  String get updateChangelogViewFull => '閱其全銘';

  @override
  String get updateDownloadedTitle => '下載已成';

  @override
  String get updateExtractHint => '更新包已下載。請自行解壓並更替應用程式以完成更新。';

  @override
  String get updateDmgHint => '更新包已下載並已掛載，請將應用程式拖到「應用程式」資料夾覆蓋舊版本，然後重新開啟。';

  @override
  String get updateDownloadFailedTitle => '下載未成';

  @override
  String get updateDownloadFailedMessage => '更新下載未成，請查網絡後再試。';

  @override
  String get updateDownloadStartTitle => '始下載更新';

  @override
  String updateApkSaveHint(String apkPath) {
    return 'APK 將存於：\n$apkPath';
  }

  @override
  String get updateManualTitle => '請手動取得更新';

  @override
  String updateManualMessage(String pageUrl) {
    return '此平台的安裝由套件管理員或系統負責，應用不會自行覆蓋安裝檔案。\n\n請至發佈頁取得新版本：\n$pageUrl';
  }

  @override
  String get updateOpenReleasePage => '開啟發佈頁';

  @override
  String get updateInstalling => '正在裝新...';

  @override
  String get updateInstallFailedTitle => '安裝未成';

  @override
  String get updateInstallFailedMessage => '更新安裝未成，請至發佈頁重下而裝之。';

  @override
  String get updateLinuxInstalledTitle => '更新已裝';

  @override
  String updateLinuxInstalledMessage(String path) {
    return '新者已置於：\n$path\n請重啟應用而用之。';
  }

  @override
  String get updateSetupTitle => '更新之設';

  @override
  String get updateSetupHeadline => '常新';

  @override
  String get updateSetupIntro => 'TouchFish 用戶端可於啟動時察有新版本否。所取者惟版本號，不傳他物。';

  @override
  String get updateAutoCheckTitle => '自察更新';

  @override
  String get updateAutoCheckDescription => '每啟一察，有新版本乃告。';

  @override
  String get updateSetupCurrentVersion => '今之版本';

  @override
  String get updateSetupFootNote => '後可於「設置 - 關於」改之，亦可於彼處手察。';

  @override
  String get updateSetupContinue => '續';

  @override
  String get updateSetupSkip => '略過';

  @override
  String get aboutUpdateSection => '更新';

  @override
  String get aboutLatestVersion => '最新之版本';

  @override
  String get aboutUpdateChecking => '察之…';

  @override
  String get aboutUpdateUnavailable => '暫不可得';

  @override
  String get aboutUpdateUpToDate => '已為最新';

  @override
  String get aboutUpdateAvailable => '有新版本';

  @override
  String aboutUpdateLatestValue(String version, String status) {
    return '$version（$status）';
  }

  @override
  String get aboutUpdateChangesTitle => '此版本所改';

  @override
  String get aboutUpdateCheckNow => '察更新';

  @override
  String get aboutUpdateCheckNowDescription => '不必待下次啟動，即察之';

  @override
  String get aboutUpdateCheckFailed => '不能連更新之伺服';

  @override
  String get debugForceUpdate => '強行更新之程';

  @override
  String get debugForceUpdateDescription => '雖已為最新，亦行更新之示與下載';

  @override
  String get domainTrustLinkWarningTitle => '連結跳轉確認';

  @override
  String get domainTrustLinkUntrustedMessage => '此連結來自不受信任的網域，請確認連結安全後再開啟。';

  @override
  String get domainTrustLinkHttpWarning =>
      '此連結使用不安全的 HTTP 協定（非 HTTPS），資料可能被竊聽或竄改。';

  @override
  String get domainTrustOpenAnyway => '仍然開啟';

  @override
  String get domainTrustCopyLink => '複製連結';

  @override
  String get domainTrustAddToTrustedDomains => '將此網域加入信任網域';

  @override
  String get domainTrustImageBlockedTitle => '已阻止來自不受信任網域的圖片';

  @override
  String get domainTrustImageBlockedDesc => '為保護私隱，未載入來自不受信任網域的圖片。';

  @override
  String get domainTrustLoadImage => '載入圖片';

  @override
  String get domainTrustInfoTitle => '網域保護說明';

  @override
  String get domainTrustInfoBody =>
      '第三方網站可能記錄/洩露您的訪問資料（如 IP 位址）並進行違規行為，它們不受 TouchFish 管理。\n\n即使您不主動訪問連結，TouchFish Client 的自動載入仍可能產生網絡請求。\n\n為了保護您的資料安全，從 0.0.2 版本開始，TouchFish Client 不再預設載入外部圖片並直接開啟外部連結。\n\n如果您信任該網站，可在 設定-連線 中設定該網站為受信任的網域，以允許 TouchFish Client 自動載入。\n\n如果您不需要該安全功能，可在 設定-連線 中關閉本安全防護功能。';

  @override
  String get settingsDomainTrustImageBlockTitle => '圖片載入保護';

  @override
  String get settingsDomainTrustImageBlockDesc => '阻止載入來自不受信任網域的圖片';

  @override
  String get settingsDomainTrustLinkWarningTitle => '連結跳轉保護';

  @override
  String get settingsDomainTrustLinkWarningDesc => '開啟不受信任網域的連結前進行警告';

  @override
  String get settingsTrustedDomainsTitle => '信任網域';

  @override
  String get settingsTrustedDomainsDesc =>
      '每行一個網域，如 example.com 或 *.example.com。目前伺服器網域始終受信任。';

  @override
  String get settingsTrustedDomainsReset => '恢復預設';

  @override
  String get settingsTrustedDomainsResetConfirm =>
      '將清空自訂信任網域並恢復為內建預設名單，先前已放行的網站需要重新確認。';

  @override
  String get settingsRsaKeysTitle => 'RSA 密鑰管理';

  @override
  String get settingsRsaKeysDesc => '管理已存之伺服器 RSA 公鑰，查閱當前伺服器之密鑰 SHA';

  @override
  String get rsaKeyManagement => 'RSA 密鑰管理';

  @override
  String get rsaKeyManagementDescription =>
      '管理已存之伺服器 RSA 公鑰與密鑰 SHA。初次連接時建議保存伺服器密鑰，後皆會查密鑰是否一致，以防中間人攻擊。';

  @override
  String get rsaCurrentServerSection => '當前伺服器';

  @override
  String get rsaSavedKeysSection => '已存密鑰';

  @override
  String get rsaUnknownServer => '未知伺服器';

  @override
  String get rsaSavedKeySha => '已保存密鑰 SHA';

  @override
  String get rsaViewCurrentSha => '查閱當前密鑰 SHA';

  @override
  String get rsaSaveCurrentKey => '存當前密鑰';

  @override
  String rsaSaveCurrentKeySuccess(String sha) {
    return '已存當前伺服器密鑰。SHA: $sha';
  }

  @override
  String get rsaFetchFailed => '取伺服器 RSA 密鑰未成，請查網路連接';

  @override
  String get rsaNoSavedKeys => '尚未保存任何 RSA 密鑰';

  @override
  String get rsaViewPublicKey => '查閱公鑰';

  @override
  String get rsaCopySha => '複製 SHA';

  @override
  String get rsaCopyPublicKey => '複製公鑰';

  @override
  String get rsaDeleteKey => '刪除密鑰';

  @override
  String rsaDeleteKeyConfirm(String authority) {
    return '確要刪除伺服器 $authority 之已保存 RSA 密鑰乎？刪除後將不再校驗該伺服器之密鑰。';
  }

  @override
  String get rsaCopied => '已複製';

  @override
  String get rsaPublicKey => '公鑰';

  @override
  String get rsaKeySha => '密鑰 SHA';

  @override
  String get rsaSaveKey => '保存密鑰';

  @override
  String get rsaDontSave => '不保存';

  @override
  String get rsaDisconnectServer => '斷開伺服器連接';

  @override
  String get rsaFirstConnectTitle => '此似為初次連接此伺服器，是否保存 RSA 加密密鑰？';

  @override
  String get rsaFirstConnectMessage => '保存後，客戶端將於每次連接時校驗伺服器密鑰是否一致，以防中間人攻擊。';

  @override
  String get rsaKeyChangedTitle => '警告：伺服器 RSA 加密密鑰已變更';

  @override
  String get rsaNewKeySha => '新 RSA 密鑰之 SHA';

  @override
  String get rsaOldKeySha => '舊 RSA 密鑰之 SHA';

  @override
  String get rsaKeyChangedMessage =>
      '請注意：MitM 攻擊者可能藉篡改 RSA 密鑰以竊取您與伺服器間之通信，請向伺服器管理員確認密鑰變更！';

  @override
  String get rsaReplaceKey => '以新密鑰替換舊者';

  @override
  String get rsaInvalidPem => '無效之 RSA 公鑰（PEM 格式）';

  @override
  String get rsaPemFieldLabel => 'RSA 公鑰 (PEM)';

  @override
  String get rsaPemFieldHint => '粘貼伺服器 RSA 公鑰（可選）。綁定後客戶端將使用此密鑰加密通信，不再從伺服器拉取。';

  @override
  String get loginForgotPassword => '忘記密碼？';

  @override
  String get forgotPasswordTitle => '忘記密碼';

  @override
  String get forgotPasswordHint => '請輸入註冊賬號所用之郵箱，我們將發送驗證碼以重置密碼。';

  @override
  String get forgotPasswordEmailLabel => '註冊郵箱';

  @override
  String get forgotPasswordEmailRequired => '請輸入郵箱';

  @override
  String get forgotPasswordSendCode => '發送驗證碼';

  @override
  String get forgotPasswordResend => '重新發送';

  @override
  String get forgotPasswordCodeSent => '驗證碼已發送，請查收郵件';

  @override
  String get forgotPasswordCodeSendFailed => '驗證碼發送失敗';

  @override
  String get forgotPasswordCodeLabel => '驗證碼';

  @override
  String get forgotPasswordCodeRequired => '請輸入驗證碼';

  @override
  String get forgotPasswordSubmit => '重置密碼';

  @override
  String get forgotPasswordSuccess => '密碼重置成功';

  @override
  String get forgotPasswordFailed => '密碼重置失敗，請檢查驗證碼或郵箱';

  @override
  String get changePasswordTitle => '修改密碼';

  @override
  String get changePasswordOldPwd => '當前密碼';

  @override
  String get changePasswordOldPwdRequired => '請輸入當前密碼';

  @override
  String get changePasswordNewPwd => '新密碼';

  @override
  String get changePasswordNewPwdRequired => '請輸入新密碼';

  @override
  String get changePasswordConfirmPwd => '確認新密碼';

  @override
  String get changePasswordConfirmPwdRequired => '請再次輸入新密碼';

  @override
  String get changePasswordMismatch => '兩次輸入之密碼不一致';

  @override
  String get changePasswordSubmit => '修改密碼';

  @override
  String get changePasswordSuccess => '密碼修改成功';

  @override
  String get changePasswordFailed => '密碼修改失敗，請檢查當前密碼';

  @override
  String get groupIntroductionLabel => '羣聊介紹';

  @override
  String get groupIntroductionHelp => '顯示於羣資料頁';

  @override
  String get groupIntroductionUpdated => '羣聊介紹已更新';

  @override
  String get forumRemoveMemberFailed => '移除成員失敗';

  @override
  String get forumMemberRoleFailed => '角色設置失敗';

  @override
  String get fileCacheTitle => '檔案緩存（可離線用）';

  @override
  String fileCacheCountSummary(String size, int count) {
    return '$size · $count 個檔案';
  }

  @override
  String get fileCacheSettingsTitle => '檔案緩存設置';

  @override
  String get fileCacheLimitTitle => '緩存大小限制';

  @override
  String get fileCacheUnlimited => '無限制';

  @override
  String get fileCacheDescription => '檔案緩存者，存圖、影諸檔以備離線觀覽；可設大小上限，亦可關其限。';

  @override
  String get fileCacheLimitDialogTitle => '設緩存大小上限';

  @override
  String get fileCacheLimitFieldLabel => '緩存大小 (MB)';

  @override
  String get fileCacheLimitFieldHint => '輸 0 即無限制';

  @override
  String get fileSaveToLocal => '存至本機';

  @override
  String get fileSaveToLocalDescription => '存至下載資料夾，不受緩存清理所限';

  @override
  String get callCalling => '方呼…';

  @override
  String get callStartVideo => '視訊通話';

  @override
  String get callConnecting => '方連…';

  @override
  String get callIncoming => '來電 · 視訊通話';

  @override
  String get callNotificationTitle => '來電';

  @override
  String callNotificationBody(String name) {
    return '$name 正呼你';
  }

  @override
  String get callInviteTitle => '視訊通話來電';

  @override
  String get callInviteSubtitle => '邀你視訊通話';

  @override
  String get callIgnore => '略過';

  @override
  String get callWaitingForPeer => '俟彼應…';

  @override
  String get callAccept => '接之';

  @override
  String get callDecline => '卻之';

  @override
  String get callMute => '噤聲';

  @override
  String get callUnmute => '復聲';

  @override
  String get callCameraOff => '閉鏡';

  @override
  String get callCameraOn => '開鏡';

  @override
  String get callHangup => '掛斷';

  @override
  String get callClose => '閉';

  @override
  String get callNoActiveCall => '今無通話';

  @override
  String get callEnded => '話終';

  @override
  String get callPeerOffline => '彼等離線';

  @override
  String get callPeerBusy => '彼方在話中';

  @override
  String get callPeerDeclined => '彼謝絕此話';

  @override
  String get callNoAnswer => '彼無回應';

  @override
  String get callNotFriends => '爾二人非友，不可通話';

  @override
  String get callServerLimited => '請求過頻，請稍後再試';

  @override
  String get callInvalidRequest => '通話之請不正';

  @override
  String get callConnectFailed => '連之不果，請查網絡';

  @override
  String get callMediaUnavailable => '鏡頭或麥克風不可用';

  @override
  String get callCancelled => '話已罷矣';

  @override
  String get callEndError => '通話有異';

  @override
  String get callSwitchCamera => '更鏡頭';

  @override
  String get callCameraListFailed => '取不到鏡頭列表';

  @override
  String get callCameraSwitchFailed => '換鏡頭失敗';

  @override
  String get callCameraBusy => '該鏡頭不可用（或為他程式所佔），已留原畫面';

  @override
  String get callCameraNoChannel => '此通話未立視訊之徑（起時鏡頭不可用），請掛斷再撥';

  @override
  String get callNoAvailableCameras => '冇鏡頭可用';

  @override
  String callCameraLabel(int index) {
    return '鏡頭 $index';
  }

  @override
  String get settingsAllowMultiInstanceTitle => '許其多開';

  @override
  String get settingsAllowMultiInstanceDesc =>
      '容並行多個客戶端之例。同一伺服器之同一賬號，仍祇許一例登入。重啟方為生效。';

  @override
  String get settingsCallFullScreenTitle => '桌面端用整頁通話介面';

  @override
  String get settingsCallFullScreenDesc =>
      '閉則通話浮於主視窗之內，可拖可縮，仍可續談；開則復占滿視窗之整頁通話頁。';

  @override
  String get loginErrorDuplicateInstance => '此賬號已於它例登入此伺服器。';

  @override
  String get sessionRestoreDuplicateMessage => '此賬號已為它例所據，故本例不復存其舊會話。';

  @override
  String get errorCodeAuthTokenExpired => '登入之會話已逾期';

  @override
  String get errorCodeAuthFailed => '驗證不成';

  @override
  String get errorCodeAuthTokenLimitReached => '活躍會話已至其數之限';

  @override
  String get errorCodeAuthNotAuthenticated => '須先驗證身份';

  @override
  String get errorCodePermissionDenied => '無權行此事';

  @override
  String get errorCodeValidationInvalidRequest => '所請之參數有誤';

  @override
  String get errorCodeResourceNotFound => '所求之物不存';

  @override
  String get errorCodeResourceUserNotFound => '此人不存';

  @override
  String get errorCodeResourceUnavailable => '此資源暫不可用';

  @override
  String get errorCodeAuthCannotRevokeCurrent => '不可撤銷當前會話之令牌';

  @override
  String get errorCodePermissionNotFriends => '二者非友';

  @override
  String get errorCodePermissionNotGroupMember => '此人非群組之員';

  @override
  String get errorCodeResourceGroupNotFound => '群組不存';

  @override
  String get errorCodeResourceUserBanned => '此賬號已禁';

  @override
  String get errorCodeValidationInvalidUid => '用戶之 ID 無效';

  @override
  String get errorCodeValidationInvalidFilename => '文件名無效';

  @override
  String get errorCodeValidationExtensionNotAllowed => '此文件副檔名不許';

  @override
  String get errorCodeValidationInvalidFileHash => '文件哈希無效';

  @override
  String get errorCodeValidationInvalidChunkParameters => '分塊參數有誤';

  @override
  String get errorCodeValidationInvalidBase64 => 'Base64 資料有誤';

  @override
  String get errorCodeValidationInvalidTarget => '消息所向有誤';

  @override
  String get errorCodeValidationInvalidQuote => '所引消息有誤';

  @override
  String get errorCodeValidationInvalidCallId => '通話 ID 有誤';

  @override
  String get errorCodeValidationMessageTooLong => '消息過長';

  @override
  String get errorCodeValidationRequestMessageTooLong => '申請留言過長';

  @override
  String get errorCodeValidationMissingParameter => '缺必要參數';

  @override
  String get errorCodeFileNotOwned => '此文件非汝所有';

  @override
  String get errorCodeFileUnavailable => '文件不可用';

  @override
  String get errorCodeFileTooLarge => '文件逾其大小之限';

  @override
  String get errorCodeFileChunkTooLarge => '分塊逾其大小之限';

  @override
  String get errorCodeFileStorageQuotaExceeded => '存儲空間逾配額';

  @override
  String get errorCodeFileTooManyUploads => '並行上傳過多';

  @override
  String get errorCodeFileDecodeFailed => '文件資料解碼不成';

  @override
  String get errorCodeFileMissingFileId => '缺 file_id';

  @override
  String get errorCodeFileInvalidFileId => '文件 ID 有誤';

  @override
  String get errorCodeFileChunkTotalMismatch => '分塊總數與上傳記錄不合';

  @override
  String get errorCodeFileMissingChunk => '缺一或多個文件分塊';

  @override
  String get errorCodeFileWriteFailed => '文件寫入不成';

  @override
  String get errorCodeFileDirectoryCreationFailed => '上傳目錄建立不成';

  @override
  String get errorCodeFileChunkInfoFailed => '分塊資料記錄不成';

  @override
  String get errorCodeFileChunkReadFailed => '分塊資料讀取不成';

  @override
  String get errorCodeFileHashVerificationFailed => '文件哈希校驗不成';

  @override
  String get errorCodeFileFinalizationFailed => '文件上傳收尾不成';

  @override
  String get errorCodeFileReferenceFailed => '文件引用建立不成';

  @override
  String get errorCodeFileUploadFailed => '文件上傳不成';

  @override
  String get errorCodeStickerUnsupportedType => '此貼圖類型不受';

  @override
  String get errorCodeStickerTooLarge => '貼圖逾大小之限';

  @override
  String get errorCodeStickerQuotaExceeded => '貼圖存儲逾配額';

  @override
  String get errorCodeMessageClientMidConflict => '消息客戶端 ID 相衝';

  @override
  String get errorCodeMessageAlreadyRecalled => '消息已撤回';

  @override
  String get errorCodeRateLimited => '所請過頻';

  @override
  String get errorCodeConflict => '資源相衝';

  @override
  String get errorCodeServerError => '伺服器內部有誤';

  @override
  String get timeAgoJustNow => '方纔';

  @override
  String timeAgoMinutes(int minutes) {
    return '$minutes 分前';
  }

  @override
  String timeAgoHours(int hours) {
    return '$hours 小時前';
  }

  @override
  String timeAgoDays(int days) {
    return '$days 日前';
  }

  @override
  String timeAgoWeeks(int weeks) {
    return '$weeks 週前';
  }

  @override
  String timeAgoMonths(int months) {
    return '$months 月前';
  }

  @override
  String timeAgoYears(int years) {
    return '$years 年前';
  }

  @override
  String get suspiciousLoginTitle => '察有可疑之登入';

  @override
  String get suspiciousLoginMessage => '察覺君之賬戶有異常之登入。若非君所為，請即察君之登入設備。';

  @override
  String get suspiciousLoginDevice => '設備';

  @override
  String get suspiciousLoginLocation => '位置';

  @override
  String get suspiciousLoginTime => '時間';

  @override
  String get suspiciousLoginDismiss => '略之';

  @override
  String get suspiciousLoginReviewSessions => '審視登入設備';

  @override
  String get searchTitle => '尋';

  @override
  String get searchTabUsers => '用戶';

  @override
  String get searchTabGroups => '群聊';

  @override
  String get searchTabMessages => '消息';

  @override
  String get searchHint => '搵用戶、羣聊或消息（可入 U123 / G123 精確搵）';

  @override
  String searchUsersTruncated(int count) {
    return '只顯示頭 $count 個，打準啲關鍵詞先收窄範圍';
  }

  @override
  String get searchStartHint => '輸入關鍵詞始尋';

  @override
  String get searchNoResults => '未尋得';

  @override
  String get searchInProgress => '搵緊…';

  @override
  String searchMinLengthHint(int count) {
    return '至少輸入 $count 字';
  }

  @override
  String get searchGroupJoinDirect => '可直接入';

  @override
  String get searchGroupNeedReview => '須審';

  @override
  String get searchGroupInviteOnly => '僅邀';

  @override
  String searchGroupMemberCount(int count) {
    return '$count 人';
  }

  @override
  String get errorCodeValidationSearchKeywordTooShort => '尋的關鍵詞過短';

  @override
  String get errorCodeFeatureDisabledPrivateChat => '本伺服已閉私聊';

  @override
  String get errorCodeFeatureDisabledGroupChat => '本伺服已閉羣聊';

  @override
  String get errorCodeFeatureDisabledGroupCreate => '本伺服已閉立羣';

  @override
  String get errorCodeFeatureDisabledFriendRequest => '本伺服已閉好友之請';

  @override
  String get errorCodeFeatureDisabledForum => '本伺服已閉論壇';

  @override
  String get errorCodeFeatureDisabledSticker => '本伺服已閉貼圖';

  @override
  String get errorCodeFeatureDisabledAnnouncement => '本伺服已閉告示';

  @override
  String get errorCodeFeatureDisabled => '本伺服已閉此能';

  @override
  String get listNoMore => '無復更多';

  @override
  String get chatListEmpty => '尚無會話';

  @override
  String get contactListEmpty => '尚無聯絡';

  @override
  String get forumMembersEmpty => '尚無成員';

  @override
  String get messageRetrySend => '送信失敗，點擊重發';

  @override
  String get commandPaletteHint => '尋會話、頁面與操作';

  @override
  String get commandPaletteEmpty => '無相符之果';

  @override
  String get adminServerFieldAllowRegister => '許自助註冊';

  @override
  String get adminServerFieldExternalAuthUrl => '外接登入平臺址';

  @override
  String get adminServerFieldPlatformAuthEnabled => '啟平臺專用端點';

  @override
  String get adminServerFieldPlatformAuthIssuer => '平臺簽發者';

  @override
  String get adminServerFieldPlatformAuthAllowIps => '平臺調用白名單';

  @override
  String get adminServerFieldPlatformAuthSharedToken => '平臺共享符';

  @override
  String get adminServerExternalAuthUrlDescription =>
      '填 TouchFish Auth 之址，如 https://auth.example.com；空則不啟外接登入';

  @override
  String get adminServerPlatformAuthDescription =>
      '既啟，/auth/platform/* 僅容白名單之址；經反向代理者務必並設共享符';

  @override
  String get adminServerAllowRegisterDescription => '既閉，外接平臺與客戶端皆不得註冊；已成之帳無損';

  @override
  String get adminServerPlatformAuthTokenConfigured => '已設，空則不改';

  @override
  String get adminServerPlatformAuthTokenEmpty => '尚未設';

  @override
  String get adminServerPlatformAuthTokenClear => '清除已設之符';

  @override
  String get loginExternalAuth => '以 TouchFish Auth 登入';

  @override
  String get adminServerPlatformAuthIssuerDescription =>
      '止校符中之簽發者，須與認證平臺之 AUTH_ISSUER 悉同';

  @override
  String get loginErrorExternalNotLinked => '帳未繫於 TouchFish 之帳，且服器未啟自建';

  @override
  String get loginErrorExternalTokenInvalid =>
      '發之符見拒：請核伺服器是否信此認證平臺（jwt_external_issuers）';

  @override
  String get loginErrorTicketExchange => '以暫符易登入之符未成，請重試';

  @override
  String get loginOr => '或';

  @override
  String get permissionBatteryTitle => '須罷電池省電';

  @override
  String get permissionBatteryMessage => '為使信音不絕，TouchFish Client 須罷電池省電。';

  @override
  String get permissionBatteryDontAskAgain => '不復示';

  @override
  String get permissionBatteryGranted => '省電既罷，後臺之信可通。';

  @override
  String get permissionBatteryStillOn => '省電未罷，恐有遲滯；可於「設置 - 本」再試。';

  @override
  String get permissionGuideTitle => '請權';

  @override
  String get permissionGuideIntro =>
      'TouchFish Client 必待君許，方請諸權。各註其用，可擇而取之，後於「設置 - 本」改之。';

  @override
  String get permissionGuideConfirm => '許而請之';

  @override
  String get permissionGuideSkip => '且緩';

  @override
  String get permissionStatusTitle => '權狀';

  @override
  String get permissionStatusDesc => '觀諸權之狀，點則請之，或赴系統之設。';

  @override
  String get permissionStatusGranted => '已許';

  @override
  String get permissionStatusDenied => '未許';

  @override
  String get permissionStatusPermanentlyDenied => '已拒，須於系統設中開之';

  @override
  String get permissionStatusRestricted => '為系統所限';

  @override
  String get permissionStatusNotApplicable => '此臺弗與';

  @override
  String get permissionStatusUnknown => '未詳';

  @override
  String get permissionStatusActionGrant => '請';

  @override
  String get permissionStatusActionSettings => '系統設';

  @override
  String get permissionNameNotification => '知會';

  @override
  String get permissionReasonNotification => '新信之告；未許則止見應用內之橫幅。';

  @override
  String get permissionNameBattery => '電池省電';

  @override
  String get permissionReasonBattery => '維後臺之連，信至即達。';

  @override
  String get permissionNameCamera => '鏡';

  @override
  String get permissionReasonCamera => '攝像、發圖、掃碼。';

  @override
  String get permissionNameMicrophone => '話筒';

  @override
  String get permissionReasonMicrophone => '錄語音、通語音。';

  @override
  String get permissionOnDemand => '用之乃請';

  @override
  String get permissionRequestFailed => '請權未畢';

  @override
  String get externalAuthChannelTitle => '擇登入之途';

  @override
  String get externalAuthChannelInApp => '應用內瀏覽器';

  @override
  String get externalAuthChannelInAppHint => '不出應用而畢其登';

  @override
  String get externalAuthChannelBrowser => '系統瀏覽器';

  @override
  String get externalAuthChannelBrowserHint => '復用瀏覽器已登之帳；Google 等阻應用內登入';

  @override
  String get externalAuthChannelBrowserUnsupported => '今授權服器未支持自動回傳';

  @override
  String get externalAuthManualChannel => '手動輸入票據';

  @override
  String get externalAuthManualChannelHint => '自動回傳失敗時嘅後備：將授權頁上嘅一次性票據複製返嚟';

  @override
  String get externalAuthManualTitle => '手動輸入票據';

  @override
  String get externalAuthManualHint => '喺授權頁面複製一次性票據，貼到呢度完成登入。';

  @override
  String get externalAuthManualHintWithOpen =>
      '先撳下面「開啟授權頁」完成登入，頁面會顯示一次性票據（授權 Token）；複製後貼到下面嘅輸入框就搞掂。';

  @override
  String get externalAuthManualFieldLabel => '一次性票據（授權 Token）';

  @override
  String get externalAuthManualPaste => '從剪貼簿貼上';

  @override
  String get externalAuthManualOpenPage => '開啟授權頁';

  @override
  String get externalAuthManualOpenFailed => '開唔到授權頁，請准許本站開彈窗後再試';

  @override
  String get externalAuthManualClipboardEmpty => '剪貼簿冇可用嘅票據';

  @override
  String get externalAuthManualConfirm => '繼續登入';

  @override
  String get externalAuthAutoReturnFailed => '未收到自動回傳，可以改用「手動輸入票據」繼續登入';

  @override
  String get externalAuthWaitingBrowser => '正在等待瀏覽器送回票據…';

  @override
  String get externalAuthCancelWait => '取消等待';

  @override
  String get externalAuthWaitingInBrowser => '請喺新分頁完成授權，然後返客戶端繼續';

  @override
  String get externalAuthOpenFailed => '開唔到授權頁';

  @override
  String externalAuthBlockedScheme(String target) {
    return '已攔截非 Web 協議跳轉：$target';
  }

  @override
  String get labelColon => '：';

  @override
  String get groupJoinRequestApproved => '已同意該入羣申請';

  @override
  String get groupJoinRequestRejected => '已拒絕該入羣申請';

  @override
  String get groupJoinRequestAlreadyHandled => '該入羣申請已被其他管理員處理';

  @override
  String get groupJoinRequestExpired => '該入羣申請已失效';

  @override
  String get groupJoinRequestForbidden => '你沒有權限處理該入羣申請';

  @override
  String get groupJoinRequestFailed => '處理入羣申請未成，請稍後再試';

  @override
  String get forwardMessageLabel => '轉發消息';

  @override
  String forwardedFrom(String name) {
    return '轉發自 $name';
  }

  @override
  String get forwardCompositeMessage => '合併轉發訊息';

  @override
  String get forwardUnavailable => '轉發內容不可用';

  @override
  String get adminFeatureForward => '轉發消息';

  @override
  String get adminFeatureForwardDescription => '許單條轉發與合併轉發訊息。';

  @override
  String get networkErrorUnreachable => '未能連伺服器，請檢查伺服器地址或網絡連接';

  @override
  String get networkErrorTimeout => '連接伺服器逾時，請檢查網絡後重試';

  @override
  String get networkErrorInvalidResponse => '伺服器返回了無法解析之數據';

  @override
  String get fileDownloadServerUnreachable => '未能連文件伺服器，請檢查伺服器地址或網絡連接';

  @override
  String get fileDownloadTimeout => '文件下載逾時，請檢查網絡後重試';

  @override
  String get fileDownloadNotFound => '文件不存在或已被清理';

  @override
  String get fileDownloadForbidden => '無權下載此文件';

  @override
  String fileDownloadHttpError(int status) {
    return '文件下載未成（HTTP $status）';
  }

  @override
  String get fileDownloadWriteFailed => '文件保存未成，請檢查磁盤空間或寫入權限';

  @override
  String get fileDownloadInvalidUrl => '下載地址無效';

  @override
  String get messageUnsupported => '當前版本不支援該類型訊息，請嘗試升級版本';

  @override
  String get messageUnsupportedViewRaw => '查看原始訊息體';

  @override
  String get messageUnsupportedHideRaw => '收起原始訊息體';
}
