// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'TouchFish';

  @override
  String get appSubtitle => '现代化的即时通讯';

  @override
  String get welcomeStart => '开始使用';

  @override
  String get welcomeFeatureLightweightTitle => '轻量级';

  @override
  String get welcomeFeatureLightweightDesc => '高效且节省资源的设计';

  @override
  String get welcomeFeatureMultiplatformTitle => '多平台';

  @override
  String get welcomeFeatureMultiplatformDesc =>
      '支持 Windows、macOS、Linux、Android 和 Web';

  @override
  String get welcomeFeatureLanTitle => '无公网';

  @override
  String get welcomeFeatureLanDesc => '无需 Internet 连接,局域网内畅通无阻';

  @override
  String get loginUsername => '用户名';

  @override
  String get loginPassword => '密码';

  @override
  String get loginLogin => '登录';

  @override
  String get loginRegister => '注册';

  @override
  String get loginMsgLoginNotImpl => '暂时无登录功能实现';

  @override
  String get loginMsgRegisterNotImpl => '暂时无注册功能实现';

  @override
  String get registerTitle => '注册';

  @override
  String get registerCreateAccount => '创建新账户';

  @override
  String get registerAccountInfo => '设置账户信息';

  @override
  String get registerEmailInfo => '输入邮箱地址';

  @override
  String get registerVerifyInfo => '输入验证码';

  @override
  String get registerUsername => '用户名';

  @override
  String get registerPassword => '密码';

  @override
  String get registerConfirmPassword => '确认密码';

  @override
  String get registerEmail => 'Email';

  @override
  String get registerVerificationCode => '验证码（6位数字）';

  @override
  String get registerNextStep => '下一步';

  @override
  String get registerPreviousStep => '上一步';

  @override
  String get registerComplete => '完成注册';

  @override
  String get registerHaveAccount => '已有账户？返回登录';

  @override
  String get registerSuccess => '注册成功！';

  @override
  String get registerSuccessMessage => '您的账户已成功创建';

  @override
  String get registerBackToLogin => '返回登录页面';

  @override
  String get registerErrorUsernameRequired => '请输入用户名';

  @override
  String registerErrorUsernameMinLength(int count) {
    return '用户名至少需要 $count 个字符';
  }

  @override
  String get registerErrorUsernameReserved => '该用户名为系统保留，无法使用';

  @override
  String get registerErrorPasswordRequired => '请输入密码';

  @override
  String get registerErrorConfirmPasswordRequired => '请再次输入密码';

  @override
  String get registerErrorPasswordMismatch => '两次输入的密码不一致';

  @override
  String get registerErrorVerificationCodeRequired => '请输入验证码';

  @override
  String get registerErrorVerificationCodeInvalid => '验证码必须是6位数字';

  @override
  String get loginErrorEmptyFields => '请输入用户名和密码';

  @override
  String get loginErrorUserNotFound => '用户不存在';

  @override
  String get loginErrorInvalidCredentials => '密码错误';

  @override
  String get loginErrorNetwork => '网络错误，请重试';

  @override
  String get loginErrorServer => '服务器错误，请稍后重试';

  @override
  String get loginErrorSessionLimit => '登录设备数量已达上限';

  @override
  String get sessionExpiredMessage => '登录已过期，请重新登录';

  @override
  String get sessionEndedTitle => '登录已结束';

  @override
  String get sessionEndedRevokedMessage => '本设备的登录已在其他设备上退出，请重新登录。';

  @override
  String get sessionEndedReplacedMessage =>
      '登录设备数量已达上限，本设备的会话已被最新一次登录替换，请重新登录。';

  @override
  String get sessionEndedTerminatedMessage => '本设备的登录已被管理员强制下线，请重新登录。';

  @override
  String get savedSessionRestoreConnectingTitle => '正在连接';

  @override
  String get savedSessionRestoreConnectingMessage => '正在恢复已保存的会话并验证登录状态，请稍候。';

  @override
  String get savedSessionRestoreFailedTitle => '无法使用已保存会话';

  @override
  String get savedSessionRestoreFailedMessage => '无法在服务器使用该会话，请检查网络连接或登录凭据';

  @override
  String get insecureStorageBannerTitle => '登录凭据将以未加密方式保存';

  @override
  String get insecureStorageBannerMessage =>
      'WebCrypto 在 HTTP 下不可用，凭据将不会以加密方式安全存储';

  @override
  String get insecureStorageBannerDismiss => '知道了';

  @override
  String get httpsFallbackBannerTitle => '连接已自动降级为明文 HTTP';

  @override
  String get httpsFallbackBannerMessage => '已启用 HTTPS，但该服务器未能建立加密连接，当前流量以明文传输';

  @override
  String get httpsFallbackBannerDismiss => '知道了';

  @override
  String get sessionDevicesTitle => '设备管理';

  @override
  String get sessionDevicesUnsupported => '当前服务器不支持 JWT 认证，无法管理设备';

  @override
  String get sessionDevicesCountLabel => '已登录';

  @override
  String get sessionDevicesUnlimited => '不限';

  @override
  String get sessionDevicesUnknownDevice => '未知设备';

  @override
  String get sessionDevicesEmpty => '暂无已登录设备';

  @override
  String get sessionDevicesLoadFailed => '加载设备列表失败';

  @override
  String get sessionDevicesCurrent => '当前设备';

  @override
  String get sessionDevicesIpLabel => 'IP:';

  @override
  String get sessionDevicesIssuedAtLabel => '签发于';

  @override
  String get sessionDevicesExpiresAtLabel => '过期于';

  @override
  String get sessionDevicesRemove => '移除设备';

  @override
  String get sessionDevicesRemoveConfirmTitle => '移除设备？';

  @override
  String get sessionDevicesRemoveConfirmMessage => '该设备的登录状态将立即失效，如需恢复需重新登录。';

  @override
  String get sessionDevicesRemoveSuccess => '设备已移除';

  @override
  String get sessionDevicesRemoveFailed => '移除失败，请重试';

  @override
  String get sessionDevicesRename => '重命名';

  @override
  String get sessionDevicesRenameTitle => '重命名设备';

  @override
  String get sessionDevicesRenameLabel => '设备名称';

  @override
  String get sessionDevicesRenameHint => '例如：我的 iPhone';

  @override
  String get sessionDevicesRenameHelper => '留空则显示默认设备名称';

  @override
  String get sessionDevicesRenameSuccess => '重命名成功';

  @override
  String get sessionDevicesRenameFailed => '重命名失败，请重试';

  @override
  String get sessionDevicesLocation => '位置';

  @override
  String get sessionDevicesLastSeen => '最近活跃';

  @override
  String get sessionDevicesTabDevices => '设备';

  @override
  String get sessionDevicesTabSessions => '会话';

  @override
  String get sessionDevicesSessionCount => '会话数';

  @override
  String get sessionDevicesUnknownPlatform => '未知平台';

  @override
  String get sessionDevicesPlatformIos => 'iOS';

  @override
  String get sessionDevicesPlatformAndroid => 'Android';

  @override
  String get sessionDevicesPlatformWeb => '网页';

  @override
  String get sessionDevicesPlatformWindows => 'Windows';

  @override
  String get sessionDevicesPlatformMacos => 'macOS';

  @override
  String get sessionDevicesPlatformLinux => 'Linux';

  @override
  String get sessionDevicesRevokeAllOthers => '登出其他全部会话';

  @override
  String get sessionDevicesRevokeAllOthersConfirmTitle => '登出其他全部会话？';

  @override
  String get sessionDevicesRevokeAllOthersConfirmMessage =>
      '其他所有设备将立即退出登录，当前设备保持登录状态。';

  @override
  String get sessionDevicesRevokeAllOthersSuccess => '已登出其他全部会话';

  @override
  String get sessionDevicesRevokeAllOthersFailed => '登出其他会话失败，请重试';

  @override
  String get sessionRestoreNetworkError => '网络连接失败，请检查网络后重试';

  @override
  String get registerErrorCaptchaRequired => '请输入验证码';

  @override
  String get registerErrorCaptchaInvalid => '验证码错误，请重新输入';

  @override
  String get registerCaptchaLoad => '正在加载验证码...';

  @override
  String get registerCaptchaCode => '验证码';

  @override
  String get registerCaptchaRefresh => '刷新';

  @override
  String get registerCaptchaVerify => '验证';

  @override
  String get registerCaptchaVerifyHint => '请完成人机验证以继续。';

  @override
  String get registerCaptchaVerified => '验证已通过';

  @override
  String get registerErrorFailed => '注册失败，请重试';

  @override
  String get registerConfirmInfo => '确认注册信息';

  @override
  String get registerActivateFailed => '激活失败，请检查激活码';

  @override
  String get registerResendCode => '重新发送激活码';

  @override
  String registerResendWait(int seconds) {
    return '$seconds 秒后可重发';
  }

  @override
  String get registerResendRequested => '已请求发送新验证码，请查收邮件。';

  @override
  String get registerResendFailed => '申请新验证码失败，请重试。';

  @override
  String get forumLoadFailed => '加载论坛失败';

  @override
  String get forumPostLoadFailed => '加载帖子失败';

  @override
  String get forumCommentFailed => '评论发送失败';

  @override
  String get forumPostFailed => '发布帖子失败';

  @override
  String get userProfileNotFound => '用户不存在';

  @override
  String get retry => '重试';

  @override
  String get videoPlaybackErrorTitle => '视频播放失败';

  @override
  String get videoPlaybackErrorDetails => '错误详情：';

  @override
  String get chatMeLabel => '我';

  @override
  String chatUserFallback(String uid) {
    return '用户 $uid';
  }

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsTooltip => '设置';

  @override
  String get settingsEmpty => '设置暂无';

  @override
  String get settingsCategoryAppearance => '界面';

  @override
  String get settingsCategoryNotifications => '通知';

  @override
  String get settingsCategoryDrafts => '草稿';

  @override
  String get settingsSaveChatDraftsTitle => '保存聊天草稿';

  @override
  String get settingsSaveChatDraftsDesc =>
      '自动保存每个聊天会话中未发送的文字。关闭后会清除当前服务器和账户的聊天草稿。';

  @override
  String get settingsSaveForumDraftsTitle => '保存论坛草稿';

  @override
  String get settingsSaveForumDraftsDesc =>
      '自动保存论坛创建、发帖、评论和附件草稿。关闭后会清除当前服务器和账户的论坛草稿。';

  @override
  String get settingsCategoryAbout => '关于';

  @override
  String get settingsCategorySecurity => '安全';

  @override
  String get settingsSecurityMasterPasswordTitle => '主密码';

  @override
  String get settingsSecurityMasterPasswordDesc => '锁定应用需要输入主密码';

  @override
  String get settingsSecuritySetPassword => '设置主密码';

  @override
  String get settingsSecurityChangePassword => '修改主密码';

  @override
  String get settingsSecurityCurrentPassword => '当前主密码';

  @override
  String get settingsSecurityConfirmPassword => '确认主密码';

  @override
  String get settingsSecurityPasswordTooShort => '主密码至少需要 4 个字符';

  @override
  String get settingsSecurityPasswordMismatch => '两次输入的主密码不一致';

  @override
  String get settingsSecurityPasswordSet => '主密码已设置';

  @override
  String get settingsSecurityPasswordChanged => '主密码已修改';

  @override
  String get settingsSecurityPasswordDisabled => '主密码已关闭';

  @override
  String get settingsSecurityPasswordIncorrect => '主密码错误';

  @override
  String get settingsSecurityDisablePassword => '关闭主密码';

  @override
  String get settingsSecurityDisablePasswordConfirm =>
      '确定要关闭主密码吗？关闭后将同时关闭生物识别解锁，应用不再锁定。';

  @override
  String get settingsSecurityBiometricTitle => '生物识别解锁';

  @override
  String get settingsSecurityBiometricDesc => '在支持的设备上使用指纹或面容解锁应用';

  @override
  String get settingsSecurityBiometricUnavailable => '当前设备不支持生物识别';

  @override
  String get settingsSecurityBiometricCancelled => '生物识别验证已取消';

  @override
  String get settingsSecurityBiometricFailed => '启用生物识别失败';

  @override
  String get settingsSecurityLockNowTitle => '立即锁定';

  @override
  String get settingsSecurityLockNowDesc => '立即锁定应用，需要主密码或生物识别才能解锁';

  @override
  String get settingsShowOnLockScreenTitle => '显示在锁屏上层';

  @override
  String get settingsShowOnLockScreenDesc =>
      '开启后应用可显示在 Android 锁屏之上，即使未解锁也能查看和使用内容（系统可能限制输入字符或安全操作）';

  @override
  String get settingsBuiltInKeyboardTitle => '使用应用内置软键盘';

  @override
  String get settingsBuiltInKeyboardDesc =>
      '使用 TouchFish-Client 提供的内置软键盘输入文本，仅支持 English 输入';

  @override
  String get settingsBuiltInKeyboardNever => '完全不使用';

  @override
  String get settingsBuiltInKeyboardLock => '仅锁屏时';

  @override
  String get settingsBuiltInKeyboardAlways => '一直使用';

  @override
  String get settingsLinkOpenModeTitle => '打开链接方式';

  @override
  String get settingsLinkOpenModeDesc => '选择 Android 上链接的打开方式：内置浏览器或外部浏览器';

  @override
  String get settingsLinkOpenModeInapp => '内置浏览器';

  @override
  String get settingsLinkOpenModeExternal => '外部浏览器';

  @override
  String get settingsBrowserSearchEngineTitle => '搜索引擎';

  @override
  String get settingsBrowserSearchEngineDesc => '在浏览器地址栏输入搜索词时使用的搜索引擎';

  @override
  String get settingsBrowserSearchEngineBing => 'Bing';

  @override
  String get settingsBrowserSearchEngineDuckduckgo => 'DuckDuckGo';

  @override
  String get settingsBrowserSearchEngineBaidu => '百度';

  @override
  String get browserNewTab => '新建标签页';

  @override
  String get browserNoTabs => '标签页都关掉了';

  @override
  String get browserCloseTab => '关闭标签页';

  @override
  String get browserAddressHint => '输入网址或搜索内容';

  @override
  String get browserGo => '前往';

  @override
  String get browserBack => '后退';

  @override
  String get browserForward => '前进';

  @override
  String get browserRefresh => '刷新';

  @override
  String get browserStop => '停止';

  @override
  String get browserOpenInExternal => '在外部浏览器打开';

  @override
  String get browserOpenInNewTab => '在新标签页打开';

  @override
  String get browserCopyLink => '复制链接';

  @override
  String get browserCopied => '已复制链接';

  @override
  String get browserOpenFailed => '没有可打开此链接的应用';

  @override
  String get browserFindOnPage => '网页内查找';

  @override
  String get browserFindHint => '查找网页内容';

  @override
  String get browserNoResults => '无结果';

  @override
  String get browserShare => '分享';

  @override
  String get browserLoadingFailed => '页面加载失败';

  @override
  String get browserErrorDetails => '错误详情';

  @override
  String get browserRetry => '重试';

  @override
  String get browserTabLimitReached => '标签页数量已达上限，请先关闭部分标签页';

  @override
  String get browserRememberDomainTitle => '在外部浏览器打开？';

  @override
  String browserRememberDomainMessage(Object domain) {
    return '将 $domain 的链接始终用外部浏览器打开，并加入信任域？';
  }

  @override
  String get browserOpenAnyway => '仍要打开';

  @override
  String get browserDownloadTitle => '下载文件';

  @override
  String get browserDownloadMessage => '此链接会下载文件。是否在外部浏览器中打开以完成下载？';

  @override
  String get browserDownloadOpen => '在浏览器中打开';

  @override
  String get browserAddBookmark => '添加书签';

  @override
  String get browserRemoveBookmark => '移除书签';

  @override
  String get browserBookmarkAdded => '已添加书签';

  @override
  String get browserBookmarkRemoved => '已移除书签';

  @override
  String get browserBookmarks => '书签';

  @override
  String get browserBookmarksEmpty => '暂无书签';

  @override
  String get browserHistory => '历史记录';

  @override
  String get browserHistoryEmpty => '暂无历史记录';

  @override
  String get browserHistoryClear => '清空历史';

  @override
  String get browserExitBrowser => '退出浏览器';

  @override
  String get browserClearDataTitle => '清除浏览数据';

  @override
  String get browserClearDataDesc => '选择时间范围与要清除的数据类型';

  @override
  String get browserClearDataRangeHour => '最近 1 小时';

  @override
  String get browserClearDataRangeDay => '最近 24 小时';

  @override
  String get browserClearDataRangeWeek => '最近 7 天';

  @override
  String get browserClearDataRangeAll => '全部时间';

  @override
  String get browserClearDataTypeHistory => '浏览历史';

  @override
  String get browserClearDataTypeCookies => 'Cookie 与站点数据';

  @override
  String get browserClearDataTypeCache => '缓存文件';

  @override
  String get browserClearDataCookiesWarning => '清除 Cookie 会使部分网站退出登录';

  @override
  String get browserClearDataConfirm => '清除';

  @override
  String get browserClearDataDone => '已清除浏览数据';

  @override
  String get browserHistorySearchHint => '搜索历史';

  @override
  String get browserBookmarksSearchHint => '搜索书签';

  @override
  String get browserNoSearchResults => '未找到结果';

  @override
  String get browserDeleteEntry => '删除';

  @override
  String get browserHistoryToday => '今天';

  @override
  String get browserHistoryYesterday => '昨天';

  @override
  String get browserNewTabRecent => '最近访问';

  @override
  String get browserNewTabOpenBookmarks => '书签';

  @override
  String get browserNewTabOpenHistory => '历史记录';

  @override
  String get browserNewTabSearchPlaceholder => '搜索或输入网址';

  @override
  String get settingsBrowserUserAgentTitle => '自定义 User-Agent';

  @override
  String get settingsBrowserUserAgentDesc =>
      '留空使用默认值。可填入自定义 User-Agent（例如桌面版 Chrome）';

  @override
  String get settingsBrowserUserAgentHint => '自定义 User-Agent 字符串';

  @override
  String get settingsBrowserUserAgentDefault => '默认（自动）';

  @override
  String get settingsBrowserMixedContentTitle => '混合内容';

  @override
  String get settingsBrowserMixedContentDesc => '允许安全页面在内置浏览器中加载不安全的 http 资源';

  @override
  String get settingsBrowserMixedContentBlock => '阻止（默认）';

  @override
  String get settingsBrowserMixedContentAllow => '允许';

  @override
  String get settingsBrowserSearchEnginePrivacy => '隐私政策';

  @override
  String get settingsLaunchBrowserTitle => '启动应用内浏览器';

  @override
  String get settingsLaunchBrowserDesc => '打开内置浏览器页面，便于测试';

  @override
  String get browserImageMenuDownload => '下载图片';

  @override
  String get browserDownloading => '正在下载图片…';

  @override
  String get browserDownloadFailed => '图片下载失败';

  @override
  String get browserRendererGoneTitle => '页面崩溃';

  @override
  String get browserRendererGoneMessage => '网页渲染进程已崩溃。请重新加载页面或关闭该标签页。';

  @override
  String get browserCancelAlwaysExternalTitle => '取消始终外部打开？';

  @override
  String browserCancelAlwaysExternalMessage(Object domain) {
    return '$domain 的链接当前始终在外部浏览器打开，是否取消？';
  }

  @override
  String browserAlwaysExternalEnabled(Object domain) {
    return '已设置 $domain 的链接始终在外部浏览器打开';
  }

  @override
  String browserAlwaysExternalDisabled(Object domain) {
    return '已取消 $domain 的链接始终在外部浏览器打开';
  }

  @override
  String get lockTitle => 'TouchFish 已锁定';

  @override
  String get lockSubtitle => '输入主密码以解锁应用';

  @override
  String get lockPasswordLabel => '主密码';

  @override
  String get lockPasswordRequired => '请输入主密码';

  @override
  String get lockUnlock => '解锁';

  @override
  String get lockBiometricAction => '使用生物识别解锁';

  @override
  String get lockErrorInvalidPassword => '主密码错误';

  @override
  String get lockErrorBiometricUnavailable => '当前设备不支持生物识别';

  @override
  String get lockErrorBiometricCancelled => '生物识别验证已取消';

  @override
  String get lockErrorBiometricNotEnabled => '未启用生物识别解锁';

  @override
  String get lockErrorUnknown => '解锁失败，请重试';

  @override
  String get settingsLanguageTitle => '语言';

  @override
  String get settingsLanguageDesc => '应用的语言';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageCc => '文言（華夏）';

  @override
  String get settingsThemeTitle => '主题';

  @override
  String get settingsThemeDesc => '应用的外观主题';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsThemeColorTitle => '主题颜色';

  @override
  String get settingsThemeColorDesc => '应用内使用的主颜色';

  @override
  String get settingsColorDefault => '默认';

  @override
  String get settingsColorRed => '红色';

  @override
  String get settingsColorGreen => '绿色';

  @override
  String get settingsColorPurple => '紫色';

  @override
  String get settingsColorOrange => '橙色';

  @override
  String get settingsColorCustom => '自定义';

  @override
  String get settingsCardOpacityTitle => '卡片不透明度';

  @override
  String get settingsCardOpacityDesc => '调整卡片背景的不透明度';

  @override
  String get settingsWindowOpacityTitle => '窗口透明度';

  @override
  String get settingsWindowOpacityDesc => '调整应用窗口的透明度（仅桌面平台）';

  @override
  String get settingsBackgroundImageTitle => '背景图片';

  @override
  String get settingsBackgroundImageDesc => '选择应用的背景图片';

  @override
  String get settingsBackgroundImageSelect => '选择背景图片';

  @override
  String get settingsBackgroundImageClear => '清除背景图片';

  @override
  String get settingsBackgroundImageGenColor => '从背景生成主题色';

  @override
  String get settingsBackgroundImageGenColorDesc => '从背景图片提取主色调作为应用主题色';

  @override
  String get settingsBackgroundImageSelectSuccess => '已选择背景图片';

  @override
  String get settingsBackgroundImageClearSuccess => '已清除背景图片';

  @override
  String get settingsBackgroundImageGenColorSuccess => '已从背景图片提取主题色';

  @override
  String get settingsBackgroundImageGenColorError => '无法从这张图片中提取配色，换一张试试';

  @override
  String get settingsBackgroundBlurTitle => '模糊强度';

  @override
  String get settingsBackgroundScaleTitle => '外扩比例';

  @override
  String get settingsBackgroundDimTitle => '遮罩浓度';

  @override
  String get settingsCustomThemeTitle => '自定义主题颜色';

  @override
  String get settingsCustomThemeDesc => '自定义应用的各种主题颜色';

  @override
  String get settingsCustomThemeSeedColor => '种子颜色';

  @override
  String get settingsCustomThemePrimary => '主要颜色';

  @override
  String get settingsCustomThemeSecondary => '次要颜色';

  @override
  String get settingsCustomThemeTertiary => '第三颜色';

  @override
  String get settingsCustomThemeSurface => '表面颜色';

  @override
  String get settingsCustomThemeBackground => '背景颜色';

  @override
  String get settingsCustomThemeError => '错误颜色';

  @override
  String get settingsCustomThemeReset => '重置自定义颜色';

  @override
  String get settingsCustomThemeResetConfirm => '确定要重置所有自定义颜色吗？';

  @override
  String get settingsFontFamilyTitle => '字体';

  @override
  String get settingsFontFamilyDesc => '应用使用的字体';

  @override
  String get settingsFontHarmonyOS => 'HarmonyOS Sans SC (默认,推荐)';

  @override
  String get settingsFontSystem => '系统默认';

  @override
  String get settingsFontCustomOption => '自定义';

  @override
  String get settingsCustomFontTitle => '自定义字体';

  @override
  String get settingsCustomFontDesc => '输入要使用的系统字体名称';

  @override
  String get settingsCustomFontHint => '例如：Microsoft YaHei';

  @override
  String get settingsSendModeTitle => '发送模式';

  @override
  String get settingsSendModeDesc => '发送使用的快捷键';

  @override
  String get settingsSendModeEnter => '按 Enter 发送';

  @override
  String get settingsSendModeCtrlEnter => '按 Ctrl+Enter 发送';

  @override
  String get settingsEnableMarkdownTitle => '渲染带有格式的文本';

  @override
  String get settingsEnableMarkdownDesc => '将可渲染的Markdown/LaTeX文本进行渲染';

  @override
  String get settingsChatVoiceButtonTitle => '输入栏语音按钮';

  @override
  String get settingsChatVoiceButtonDesc => '在消息输入栏显示麦克风按钮（特殊功能页始终可进入语音模式）';

  @override
  String get settingsMessageDisplayStyleTitle => '消息显示样式';

  @override
  String get settingsMessageDisplayStyleDesc => '选择消息列表的显示风格';

  @override
  String get settingsMessageDisplayStyleBubble => '气泡模式';

  @override
  String get settingsMessageDisplayStyleCompact => '紧凑模式（TF 风格）';

  @override
  String get settingsMessageDisplayStyleColumn => '列式模式（TF 风格+）';

  @override
  String get settingsCloseToTrayTitle => '关闭时最小化到托盘';

  @override
  String get settingsCloseToTrayDesc => '关闭窗口时在后台继续运行，而不是退出应用（仅桌面平台）';

  @override
  String get trayShowApp => '打开 TouchFish';

  @override
  String get trayHideWindow => '隐藏窗口';

  @override
  String get trayQuit => '退出';

  @override
  String get trayLock => '锁定';

  @override
  String get trayTooltip => 'TouchFish 客户端';

  @override
  String get titleBarMinimize => '最小化';

  @override
  String get titleBarMaximize => '最大化';

  @override
  String get titleBarRestore => '还原';

  @override
  String get titleBarClose => '关闭';

  @override
  String get imageZoomIn => '放大';

  @override
  String get imageZoomOut => '缩小';

  @override
  String get imageRotateLeft => '向左旋转';

  @override
  String get imageRotateRight => '向右旋转';

  @override
  String get imageExif => '查看 EXIF 信息';

  @override
  String get imageViewOriginal => '查看原图';

  @override
  String get imageViewThumbnail => '查看缩略图';

  @override
  String get imageThumbnailHint => '当前正在查看压缩后的图片，点击下方 HD 查看原图';

  @override
  String get imageFileInfo => '文件信息';

  @override
  String get imageQualityThumbnail => '缩略图';

  @override
  String get imageQualityOriginal => '原图';

  @override
  String get imageInfoFileName => '文件名';

  @override
  String get imageInfoFileSize => '文件大小';

  @override
  String get imageInfoResolution => '分辨率';

  @override
  String get imageInfoFileType => '文件类型';

  @override
  String get imageInfoQuality => '当前画质';

  @override
  String get imageInfoFileHash => '文件哈希';

  @override
  String get imageInfoMessageId => '消息 ID';

  @override
  String get imageInfoCopied => '已复制到剪贴板';

  @override
  String get chatSelectPlaceholder => '选择一个聊天开始对话';

  @override
  String get forumSelectPlaceholder => '选择一个论坛查看';

  @override
  String get forumSelectPostPlaceholder => '选择一篇帖子查看';

  @override
  String get forumPostFullScreen => '整屏查看';

  @override
  String get forumPostRestoreSplitView => '恢复分栏';

  @override
  String get forumSplitDragHandle => '拖动调整分栏宽度';

  @override
  String get settingsSystemNotificationsTitle => '系统通知';

  @override
  String get settingsSystemNotificationsDesc => '使用操作系统通知进行消息通知';

  @override
  String get settingsNotificationLevelTitle => '通知分级';

  @override
  String get settingsNotificationLevelDesc => '选择横幅通知的显示方式，通知列表不受影响';

  @override
  String get settingsNotificationLevelMinimal => '一级：仅汇总';

  @override
  String get settingsNotificationLevelPerSender => '二级：按联系人（默认）';

  @override
  String get settingsNotificationLevelFull => '三级：全部展示';

  @override
  String notificationLevelSummary(int contacts, int messages) {
    return '$contacts 个联系人发来 $messages 条消息';
  }

  @override
  String get notificationReplyAction => '回复';

  @override
  String get notificationReplyInputHint => '输入回复';

  @override
  String get notificationSummaryTitle => 'TouchFish 消息';

  @override
  String get notificationSummarySubtitle => '新聊天消息';

  @override
  String get notificationChannelName => 'TouchFish 通知';

  @override
  String get notificationChannelDesc => '来自 TouchFish 的消息与动态';

  @override
  String get notificationOpenAction => '打开通知';

  @override
  String get settingsInAppNotificationsTitle => '应用内通知';

  @override
  String get settingsInAppNotificationsDesc => '在应用内进行消息通知';

  @override
  String get settingsNotificationSoundTitle => '通知声音';

  @override
  String get settingsNotificationSoundDesc => '应用内通知时播放声音';

  @override
  String get settingsChatNotificationsTitle => '对话通知';

  @override
  String get settingsChatNotificationsDesc => '配置私聊和群组的通知设置';

  @override
  String get settingsPrivateChatTitle => '私聊通知';

  @override
  String get settingsGroupChatTitle => '群组通知';

  @override
  String get settingsAboutAppTitle => '关于应用';

  @override
  String get serverTitle => '服务器';

  @override
  String get serverAdd => '添加服务器';

  @override
  String get serverEdit => '编辑服务器';

  @override
  String get serverDelete => '删除服务器';

  @override
  String get serverSelect => '选择服务器';

  @override
  String get serverUrlLabel => '服务器地址';

  @override
  String get serverUrlHint => '例如：touchfish.xin';

  @override
  String get serverCannotDeleteLast => '不能删除最后一个服务器';

  @override
  String get serverInvalidUrl => '无效的服务器地址';

  @override
  String get serverAddServer => '添加';

  @override
  String get serverCancel => '取消';

  @override
  String get serverDisplayName => '显示名称';

  @override
  String get serverDisplayNameHint => '例如：我的服务器';

  @override
  String get serverAddress => '服务器地址';

  @override
  String get serverAddressHint => '例如：touchfish.xin';

  @override
  String get serverApiPort => 'API服务端口';

  @override
  String get serverApiPortHint => '例如：8080';

  @override
  String get serverTcpPort => 'TCP服务端口';

  @override
  String get serverTcpPortHint => '例如：9090';

  @override
  String get serverErrorInvalidAddress => '地址无效';

  @override
  String get serverErrorInvalidPort => '端口需为0到65535间的整数';

  @override
  String get serverErrorDuplicatePort => '端口不能重复';

  @override
  String get serverUseHttps => 'HTTPS';

  @override
  String get serverUseHttpsOn => '尝试加密连接（失败时回退 HTTP）';

  @override
  String get serverUseHttpsOff => '使用非加密连接';

  @override
  String get serverSave => '保存';

  @override
  String get serverTryWss => 'WSS';

  @override
  String get serverTryWssOn => '尝试加密 WebSocket（失败时回退 WS）';

  @override
  String get serverTryWssOff => '使用非加密 WebSocket';

  @override
  String get serverAutoDetectTcpPort => '自动检测TCP端口';

  @override
  String get serverAutoDetectTcpPortDesc => '自动从服务器获取TCP端口';

  @override
  String get navChat => '聊天';

  @override
  String get navAnnouncement => '公告';

  @override
  String get navForum => '论坛';

  @override
  String get navAccount => '账户';

  @override
  String get navAdmin => '管理员';

  @override
  String get adminTitle => '管理员';

  @override
  String get adminDescription => '管理 TouchFish 服务器';

  @override
  String get adminAccessDenied => '您当前没有管理员权限。';

  @override
  String get adminRootOnly => '只有 root 账户可以管理服务器配置。';

  @override
  String get adminDefaultAssets => '默认图片';

  @override
  String get adminDefaultAssetsDescription => '上传服务器使用的 logo 和默认头像图片。';

  @override
  String get adminDefaultAssetsLoadFailed => '加载默认图片失败';

  @override
  String get adminDefaultAssetChangeAction => '上传 PNG';

  @override
  String get adminDefaultAssetPngHint => '服务端只接受 PNG 文件。';

  @override
  String get adminDefaultAssetPreviewUnavailable => '预览不可用';

  @override
  String get adminDefaultAssetLogo => '服务器 Logo';

  @override
  String get adminDefaultAssetLogoDescription => '用于应用标题区域和服务器品牌展示。';

  @override
  String get adminDefaultAssetForum => '默认论坛图片';

  @override
  String get adminDefaultAssetForumDescription => '论坛没有自定义图片时使用。';

  @override
  String get adminDefaultAssetUser => '默认用户头像';

  @override
  String get adminDefaultAssetUserDescription => '用户未上传头像时使用。';

  @override
  String get adminDefaultAssetGroup => '默认群组头像';

  @override
  String get adminDefaultAssetGroupDescription => '群组没有自定义头像时使用。';

  @override
  String adminDefaultAssetUploadSuccess(String assetName) {
    return '已更新 $assetName。';
  }

  @override
  String adminDefaultAssetUploadFailed(String assetName) {
    return '更新 $assetName 失败。';
  }

  @override
  String get adminServerSettings => '服务器设置';

  @override
  String get adminServerSettingsDescription => '更新服务器名称、注册验证码以及关键限制项。';

  @override
  String get adminServerSettingsLoadFailed => '加载服务器设置失败';

  @override
  String get adminServerSettingsSaveSuccess => '服务器设置已更新';

  @override
  String get adminServerSettingsSaveFailed => '更新服务器设置失败';

  @override
  String get adminServerSettingsInvalidInput => '请检查服务器设置表单后重试。';

  @override
  String get adminServerSettingsCaptchaDescription => '注册时要求输入图片验证码。';

  @override
  String get adminServerReadOnlyDescription => '这些值由服务端返回，当前页面仅供查看。';

  @override
  String get adminServerFieldServerName => '服务器名称';

  @override
  String get adminServerFieldCaptcha => '注册验证码';

  @override
  String get adminServerFieldFileLastTime => '文件保留时长（小时）';

  @override
  String get adminServerFileLastTimeDescription => '必须大于或等于 0。';

  @override
  String get adminServerFieldGroupsLimit => '群组数量限制';

  @override
  String get adminServerFieldSingleGroupMaxPeople => '单群最大人数';

  @override
  String get adminServerFieldDefaultJoinTargets => '默认好友和群组';

  @override
  String get adminServerFieldDefaultJoinTargetsDescription =>
      '新用户会自动与 U 目标成为好友并加入 G 目标。多个值可用空格、逗号或换行分隔，例如：U1 U2 G1。';

  @override
  String get adminServerFieldMaxFileSize => '最大文件大小';

  @override
  String get adminServerFieldMaxMessageLength => '最大消息长度';

  @override
  String get adminServerFieldMaxMessageLengthDescription =>
      '每条消息的最大字符数（最小值为 1）。';

  @override
  String get adminServerSectionGeneral => '常规';

  @override
  String get adminServerSectionMessages => '消息';

  @override
  String get adminServerSectionFiles => '文件';

  @override
  String get adminServerSectionGroups => '群组';

  @override
  String get adminServerSectionStickers => '贴图';

  @override
  String get adminServerSectionFeatures => '功能开关';

  @override
  String get adminFeaturePrivateChat => '私聊';

  @override
  String get adminFeaturePrivateChatDescription => '允许用户发送一对一消息。';

  @override
  String get adminFeatureGroupChat => '群聊';

  @override
  String get adminFeatureGroupChatDescription => '允许在群聊中发消息、申请入群或邀请他人入群。';

  @override
  String get adminFeatureGroupCreate => '创建群聊';

  @override
  String get adminFeatureGroupCreateDescription => '允许用户创建新的群聊。';

  @override
  String get adminFeatureFriendRequest => '好友申请';

  @override
  String get adminFeatureFriendRequestDescription => '允许发送好友申请与添加好友。';

  @override
  String get adminFeatureReadReceipt => '已读回执';

  @override
  String get adminFeatureReadReceiptDescription => '向私聊对方推送已读回执，并允许客户端查询已读状态。';

  @override
  String get adminFeatureForum => '论坛';

  @override
  String get adminFeatureForumDescription => '启用论坛功能。';

  @override
  String get adminFeatureSticker => '贴图';

  @override
  String get adminFeatureStickerDescription => '启用贴图包与贴图选择器。';

  @override
  String get adminFeatureAnnouncement => '公告';

  @override
  String get adminFeatureAnnouncementDescription => '启用服务器公告。';

  @override
  String get adminFeaturePresence => '在线状态';

  @override
  String get adminFeaturePresenceDescription => '允许好友互相看到在线状态，并接收上下线事件。';

  @override
  String get adminFeatureGroupJoin => '入群与邀请';

  @override
  String get adminFeatureGroupJoinDescription =>
      '允许申请入群与邀请他人入群；关闭后新成员无法加入已有群聊。';

  @override
  String get adminFeatureGroupManage => '群管理';

  @override
  String get adminFeatureGroupManageDescription =>
      '允许修改群设置、增减管理员、置顶、精华、移出成员、转让与解散群聊。';

  @override
  String get adminFeatureEditMessage => '编辑消息';

  @override
  String get adminFeatureEditMessageDescription => '允许发送者编辑自己已发出的消息。';

  @override
  String get adminFeatureRecallMessage => '撤回消息';

  @override
  String get adminFeatureRecallMessageDescription => '允许发送者撤回消息，并允许他人查看撤回前的原文。';

  @override
  String get adminFeatureFriendBlock => '拉黑用户';

  @override
  String get adminFeatureFriendBlockDescription => '允许拉黑、取消拉黑与查看黑名单。';

  @override
  String get adminFeatureForumCreate => '创建版块';

  @override
  String get adminFeatureForumCreateDescription => '允许用户创建新的论坛版块。';

  @override
  String get adminFeatureForumPost => '发帖';

  @override
  String get adminFeatureForumPostDescription => '允许在论坛发帖；关闭后论坛变为只读。';

  @override
  String get adminFeatureForumComment => '帖子评论';

  @override
  String get adminFeatureForumCommentDescription => '允许评论论坛帖子。';

  @override
  String get adminFeatureForumModerate => '论坛管理';

  @override
  String get adminFeatureForumModerateDescription =>
      '允许删除帖子与评论、置顶、审核新版块以及管理版块成员。';

  @override
  String get adminFeatureStickerCreate => '管理贴图包';

  @override
  String get adminFeatureStickerCreateDescription => '允许新建、改名、删除与排序贴图包及贴图。';

  @override
  String get adminFeatureStickerUpload => '上传贴图图片';

  @override
  String get adminFeatureStickerUploadDescription => '允许向本服上传贴图图片；存储放在别处时可关闭。';

  @override
  String get adminFeatureTicketReport => '举报工单';

  @override
  String get adminFeatureTicketReportDescription => '允许用户提交举报工单。';

  @override
  String get adminFeatureTicketConsult => '咨询工单';

  @override
  String get adminFeatureTicketConsultDescription => '允许用户提交咨询工单。';

  @override
  String get adminFeatureTicketAppeal => '申诉工单';

  @override
  String get adminFeatureTicketAppealDescription => '允许用户提交申诉工单；会执行处罚时请保持开启。';

  @override
  String get adminFeatureFilesUpload => '文件上传';

  @override
  String get adminFeatureFilesUploadDescription => '允许在聊天中上传文件与附件。';

  @override
  String get adminFeatureFilesAvatar => '头像上传';

  @override
  String get adminFeatureFilesAvatarDescription => '允许上传用户、群、版块头像与站点 Logo。';

  @override
  String get adminFeatureSearchMessage => '消息搜索';

  @override
  String get adminFeatureSearchMessageDescription => '允许搜索聊天记录。';

  @override
  String get adminFeatureSearchUser => '用户搜索';

  @override
  String get adminFeatureSearchUserDescription => '允许按名称搜索用户。';

  @override
  String get adminFeatureSearchGroup => '群组搜索';

  @override
  String get adminFeatureSearchGroupDescription => '允许搜索公开群组。';

  @override
  String get adminServerFieldMaxStickerPacks => '每用户贴图包上限';

  @override
  String get adminServerFieldMaxStickersPerPack => '每贴图包贴图上限';

  @override
  String get adminServerFieldMaxStickerSize => '贴图最大大小（字节，-1 不限）';

  @override
  String get adminServerFieldDailyStickerPackLimit => '每日创建贴图包上限';

  @override
  String get adminServerFieldApiPort => 'API 端口';

  @override
  String get adminServerFieldTcpPort => 'TCP 端口';

  @override
  String get adminServerFieldEmailActivation => '邮箱激活';

  @override
  String get adminServerFieldVerifyEmail => '验证邮箱';

  @override
  String get adminServerUnlimitedHint => '输入 -1 表示不限制。';

  @override
  String get adminServerSectionAdvanced => '高级配置';

  @override
  String get adminServerSectionLimits => '限制与存储';

  @override
  String get adminServerLimitsDescription => '名称/用户名/密码长度、内容长度、存储配额与速率限制。';

  @override
  String get adminServerSectionEmailService => '邮箱验证服务';

  @override
  String get adminServerEmailDescription => '开启后，新用户注册需要填写邮箱并通过验证码激活账号。';

  @override
  String get adminServerEmailEnableDescription => '注册时向用户邮箱发送验证码。';

  @override
  String get adminServerFieldSmtpHost => 'SMTP 服务器地址';

  @override
  String get adminServerSmtpHostDescription => '留空时按邮箱域名自动检测。';

  @override
  String get adminServerFieldSmtpPort => 'SMTP 端口';

  @override
  String get adminServerFieldSmtpUseSsl => '使用 SSL 直连';

  @override
  String get adminServerSmtpUseSslDescription =>
      '开启为 SSL 直连（默认 465），关闭为 STARTTLS（默认 587）。';

  @override
  String get adminServerFieldEmailPassword => '邮箱密码或授权码';

  @override
  String get adminServerSectionReverseProxy => '反向代理';

  @override
  String get adminServerReverseProxyDescription =>
      '服务器运行在 Nginx 等反向代理后方时开启，以正确识别客户端 IP 和 HTTPS。';

  @override
  String get adminServerFieldReverseProxy => '启用反向代理';

  @override
  String get adminServerFieldProxyCount => '信任的代理层数';

  @override
  String get adminServerSectionAuth => '认证与令牌';

  @override
  String get adminServerAuthDescription => '控制客户端登录认证方式。';

  @override
  String get adminServerFieldJwtExpires => 'JWT 有效期（秒）';

  @override
  String get adminServerJwtExpiresDescription => '默认 604800（7 天），最小 60。';

  @override
  String get adminServerFieldJwtMaxPerUser => '每用户最大 Token 数';

  @override
  String get adminServerJwtMaxPerUserDescription => '0 或 -1 表示不限制。';

  @override
  String get adminServerEmailPasswordRequired => '启用邮箱验证需要填写验证邮箱和邮箱密码。';

  @override
  String get adminServerFieldCaptchaProvider => '验证码供应商';

  @override
  String get adminServerCaptchaProviderDescription =>
      'image 使用内置图片验证码；turnstile / hcaptcha / recaptcha 使用第三方服务。';

  @override
  String get adminServerFieldCaptchaSiteKey => '验证码 Site Key';

  @override
  String get adminServerFieldCaptchaSecret => '验证码 Secret';

  @override
  String get adminServerCaptchaSecretHint => '留空表示保持当前密钥不变。';

  @override
  String get adminServerCaptchaSaveSuccess => '验证码设置已更新';

  @override
  String get adminServerCaptchaSaveFailed => '验证码设置更新失败';

  @override
  String get adminServerFieldRateLimits => '速率限制（JSON）';

  @override
  String get adminServerRateLimitsDescription =>
      '按端点的请求频率限制（JSON），将各端点映射到 requests 与 range。留空表示清空所有限制。';

  @override
  String get adminServerRateLimitsInvalid => '速率限制必须是合法 JSON';

  @override
  String get adminServerRateLimitsSaveSuccess => '速率限制已更新';

  @override
  String get adminServerRateLimitsSaveFailed => '速率限制更新失败';

  @override
  String get adminServerFieldMinGroupNameLength => '群名称最小长度';

  @override
  String get adminServerFieldMaxGroupNameLength => '群名称最大长度';

  @override
  String get adminServerFieldMinUsernameLength => '用户名最小长度';

  @override
  String get adminServerFieldMinPasswordLength => '密码最小长度';

  @override
  String get adminServerFieldMaxSignLength => '签名最大长度';

  @override
  String get adminServerFieldMaxIntroductionLength => '简介最大长度';

  @override
  String get adminServerFieldMaxPostContentLength => '帖子内容最大长度';

  @override
  String get adminServerFieldMaxAvatarSize => '头像最大大小';

  @override
  String get adminServerFieldUserStorageQuota => '用户存储配额';

  @override
  String get adminServerFieldMaxUserStorageQuota => '单用户单次上传上限';

  @override
  String get adminServerFieldMaxStickerStorageQuota => '表情存储配额';

  @override
  String get adminServerFieldJwtRefreshExpires => 'JWT 刷新有效期（秒）';

  @override
  String get adminServerFieldFileDownloadMode => '文件下载模式';

  @override
  String get adminServerFileDownloadModeDescription => 'redirect 或 proxy。';

  @override
  String get adminServerFieldMediaFeatures => '启用媒体功能';

  @override
  String get adminServerMediaFeaturesDescription => '允许缩略图等媒体处理。';

  @override
  String get adminServerSearchHint => '搜索设置项';

  @override
  String get adminServerSearchNoResults => '未找到匹配的设置项';

  @override
  String get adminServerUnlimited => '不限';

  @override
  String get adminServerUnsavedChanges => '有未保存的更改';

  @override
  String get adminServerUndoChanges => '撤销更改';

  @override
  String get adminServerDiscardChanges => '放弃更改';

  @override
  String get adminServerDiscardAndRefresh => '放弃并刷新';

  @override
  String get adminServerDiscardConfirmTitle => '放弃未保存的更改？';

  @override
  String get adminServerDiscardConfirmMessage => '当前编辑的内容将丢失。';

  @override
  String get adminServerSectionRateLimits => '限流';

  @override
  String get adminServerSectionServerInfo => '服务器信息';

  @override
  String get adminPendingForums => '待审论坛';

  @override
  String get adminPendingForumsDescription => '审核新创建的论坛并决定是否通过。';

  @override
  String get adminPendingForumsEmpty => '当前没有待审批的论坛。';

  @override
  String get adminPendingForumsLoadFailed => '加载待审论坛失败';

  @override
  String adminPendingForumQueueId(int queueId) {
    return '队列 #$queueId';
  }

  @override
  String adminPendingForumCreator(String uid) {
    return '创建者 UID：$uid';
  }

  @override
  String get adminPendingForumEditBadge => '编辑';

  @override
  String get adminPendingForumNoIntroduction => '暂无论坛简介。';

  @override
  String get adminApproveForumAction => '通过论坛';

  @override
  String get adminApproveForumConfirmTitle => '通过论坛审核';

  @override
  String adminApproveForumConfirmMessage(String forumName) {
    return '确认将“$forumName”通过审核并发布到论坛列表吗？';
  }

  @override
  String adminApproveForumSuccess(String forumName) {
    return '已通过“$forumName”的审核。';
  }

  @override
  String get adminApproveForumFailed => '论坛审核通过失败。';

  @override
  String get adminRejectForumAction => '拒绝论坛';

  @override
  String get adminRejectForumConfirmTitle => '拒绝论坛审核';

  @override
  String adminRejectForumConfirmMessage(String forumName) {
    return '确认拒绝“$forumName”的论坛创建申请吗？';
  }

  @override
  String adminRejectForumSuccess(String forumName) {
    return '已拒绝“$forumName”的创建申请。';
  }

  @override
  String get adminRejectForumFailed => '论坛审核拒绝失败。';

  @override
  String get account => '账户';

  @override
  String get accountUnauthorized => '未登录';

  @override
  String get accountLogin => '登录';

  @override
  String get accountCreateAccount => '创建账户';

  @override
  String get accountCreateAccountDescription => '注册一个新账户';

  @override
  String get accountLoginDescription => '登录到您的账户';

  @override
  String get accountNotifications => '通知';

  @override
  String get accountSettings => '设置';

  @override
  String get accountEditProfile => '编辑资料';

  @override
  String get accountProfile => '个人资料';

  @override
  String get accountAbout => '关于';

  @override
  String get accountDebugOptions => '调试选项';

  @override
  String get accountLogout => '退出登录';

  @override
  String get accountLogoutConfirm => '确定要退出登录吗？';

  @override
  String get accountDescriptionNone => '暂无签名';

  @override
  String get accountSignature => '个性签名';

  @override
  String get accountEditSignature => '编辑签名';

  @override
  String get accountCreateSignature => '创建签名';

  @override
  String get accountUpdateSignature => '更新签名';

  @override
  String get accountSignaturePlaceholder => '输入您的个性签名...';

  @override
  String get accountAppSettings => '应用设置';

  @override
  String get accountSessionDevices => '设备管理';

  @override
  String get accountLockNow => '立即锁定';

  @override
  String get accountUpdateYourProfile => '编辑个人资料';

  @override
  String get accountFriends => '好友';

  @override
  String get accountFriendsEmpty => '还没有好友';

  @override
  String accountFriendsOnlineCount(int count) {
    return '$count 人在线';
  }

  @override
  String get accountBlocked => '已拉黑';

  @override
  String get accountBlockedEmpty => '没有拉黑任何人';

  @override
  String accountBlockedCount(int count) {
    return '$count 人';
  }

  @override
  String get accountBlockedHint => '点开可解除拉黑';

  @override
  String get profileEditTitle => '编辑资料';

  @override
  String get profileEditAvatar => '头像';

  @override
  String get profileEditBasicInfo => '基本信息';

  @override
  String get profileEditUsername => '用户名';

  @override
  String get profileEditEmail => '邮箱';

  @override
  String get accountPublicEmailTitle => '公开邮箱';

  @override
  String get accountPublicEmailDesc => '关闭后其他人将看不到你的邮箱（默认公开）';

  @override
  String get accountReadStatusTitle => '展示已读状态';

  @override
  String get accountReadStatusDesc => '关闭后其他人将看不到你是否已读（默认展示）';

  @override
  String get accountOnlineStatusTitle => '展示在线状态';

  @override
  String get accountOnlineStatusDesc => '关闭后好友将看不到你是否在线（默认展示）';

  @override
  String get chatReadReceiptRead => '已读';

  @override
  String chatLoadGapMessages(int count) {
    return '中间还有 $count 条消息，点击加载';
  }

  @override
  String get chatUnreadDivider => '以下是新消息';

  @override
  String get chatJumpToUnread => '跳到未读';

  @override
  String get messageActionShowReaders => '查看已读';

  @override
  String get messageActionEdit => '编辑';

  @override
  String get chatMessageEdited => '已编辑';

  @override
  String get chatEditTitle => '编辑消息';

  @override
  String get chatEditSave => '保存';

  @override
  String get chatEditFailed => '编辑失败';

  @override
  String chatReadersTitle(int count) {
    return '已读 $count 人';
  }

  @override
  String get chatReadersEmpty => '还没有人读过';

  @override
  String get chatReadersHidden => '该成员未公开已读状态';

  @override
  String chatReadersNoList(int count) {
    return '已读 $count 人，服务器未返回名单';
  }

  @override
  String get chatSendStatusPending => '正在发送…';

  @override
  String chatSendStatusFailed(int count) {
    return '$count 条发送失败';
  }

  @override
  String chatReadReceiptCount(int count) {
    return '$count 人已读';
  }

  @override
  String get profileEditBio => '个性签名';

  @override
  String get profileEditBioPlaceholder => '介绍一下自己...';

  @override
  String get profileEditIntroduction => '个人简介';

  @override
  String get profileEditIntroductionPlaceholder => '写一段关于你自己的介绍...';

  @override
  String get profileEditSaveChanges => '保存更改';

  @override
  String get profileEditChangeAvatar => '更改头像';

  @override
  String get profileEditRemoveAvatar => '移除头像';

  @override
  String get profileEditUpdated => '资料已更新';

  @override
  String get profileEditSaveFailed => '部分修改保存失败';

  @override
  String get profileEditUsernameCannotChange => '用户名不可更改';

  @override
  String get chatTabMessages => '聊天';

  @override
  String get chatTabContacts => '联系人';

  @override
  String get chatInvites => '邀请';

  @override
  String get chatNoInvites => '没有邀请';

  @override
  String get chatInviteAccept => '接受';

  @override
  String get chatInviteReject => '拒绝';

  @override
  String get notificationTitle => '通知';

  @override
  String get notificationEmpty => '暂无通知';

  @override
  String get notificationClearAll => '清除全部';

  @override
  String get notificationTabAnnouncements => '公告';

  @override
  String get notificationTabNotifications => '通知';

  @override
  String get chatPinned => '置顶会话';

  @override
  String get chatDirectMessage => '私聊';

  @override
  String get chatGroupMessage => '群组';

  @override
  String get chatOnline => '在线';

  @override
  String get chatOffline => '离线';

  @override
  String get chatAway => '离开';

  @override
  String get chatYesterday => '昨天';

  @override
  String get chatDetailLoading => '加载中...';

  @override
  String get chatDetailUnknownUser => '未知用户';

  @override
  String get chatDetailOther => '对方';

  @override
  String get chatDetailGroupChat => '群聊';

  @override
  String chatTypingSingle(String name) {
    return '$name 正在输入...';
  }

  @override
  String chatTypingDouble(String name1, String name2) {
    return '$name1 和 $name2 正在输入...';
  }

  @override
  String chatTypingMultiple(String name, int count) {
    return '$name 和其他 $count 人正在输入...';
  }

  @override
  String chatPlaceholderUploading(int progress) {
    return '正在上传 $progress%';
  }

  @override
  String get chatDetailNoMessages => '暂无消息\n发送一条消息开始聊天吧';

  @override
  String get chatMessagesLoadFailed => '消息加载失败';

  @override
  String get forumPostCopySource => '来自 TouchFish 论坛';

  @override
  String get forumPostShareFailed => '分享失败';

  @override
  String get chatBackToBottom => '回到底部';

  @override
  String get chatJumpMessageTooFar => '跨度过大，未能定位到该消息';

  @override
  String get essenceJumpToMessage => '跳到该消息';

  @override
  String get chatInputCollapse => '收起';

  @override
  String get chatInputExpand => '更多';

  @override
  String get chatInputAttachment => '附件';

  @override
  String get chatInputTakePhoto => '拍摄照片';

  @override
  String get chatInputTakeVideo => '拍摄视频';

  @override
  String get chatInputUploadFile => '上传文件';

  @override
  String get chatInputRecordAudio => '录制语音';

  @override
  String get chatInputPlaceholder => '输入消息...';

  @override
  String get chatInputFeatureArea => '功能区域';

  @override
  String get chatListExpand => '展开';

  @override
  String get chatListCollapse => '折叠';

  @override
  String get networkStatusTitle => '网络状态';

  @override
  String get networkStatusConnected => '已连接到互联网';

  @override
  String get networkStatusConnectedDesc => '您已连接到互联网，可以连接公共网络上的 TouchFish 服务器';

  @override
  String get networkStatusDisconnected => '已断开互联网连接';

  @override
  String get networkStatusDisconnectedDesc => '您已断开互联网连接，仅能连接内网服务器';

  @override
  String get networkStatusCheckingConnection => '正在检查网络连接...';

  @override
  String get connectionBannerConnecting => '正在连接';

  @override
  String get connectionBannerDisconnected => '已断开';

  @override
  String get connectionBannerConnected => '已连接';

  @override
  String get connectionBannerTapToRetry => '点击重试';

  @override
  String get messageActions => '消息操作';

  @override
  String get messageActionReply => '回复';

  @override
  String get messageActionForward => '转发';

  @override
  String get messageActionDelete => '删除';

  @override
  String get messageActionRecall => '撤回';

  @override
  String get messageActionCopy => '复制';

  @override
  String get messageCopiedAsFile => '文件已复制到剪贴板';

  @override
  String get messageCopyFileFallback => '无法取得文件内容，已复制文字';

  @override
  String get messageActionSaveAsFile => '保存为文件';

  @override
  String get messageActionMergeForward => '合并转发';

  @override
  String get messageActionSelectMultiple => '多选';

  @override
  String get messageActionViewOriginal => '查看原文';

  @override
  String get messageRecalledOriginalTitle => '撤回消息原文';

  @override
  String get messageRecalledOriginalSender => '发送者';

  @override
  String get messageRecalledOriginalContent => '内容';

  @override
  String get messageRecalledOriginalFailed => '加载原文失败';

  @override
  String get messageRecalledOriginalNone => '没有可用的原文内容';

  @override
  String get selectionExit => '退出多选';

  @override
  String selectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条已选',
    );
    return '$_temp0';
  }

  @override
  String get selectionSelectMessages => '选择消息';

  @override
  String get selectionRedirectToCurrentChat => '转发到当前会话';

  @override
  String get selectionCopy => '复制';

  @override
  String get selectionMergeForward => '合并转发';

  @override
  String get selectionCancel => '取消';

  @override
  String get copySelectedEmpty => '没有可复制的消息';

  @override
  String get voiceHoldToRecord => '长按录制语音';

  @override
  String get voiceHoldHint => '长按录音';

  @override
  String get voiceReleaseToCancel => '松手取消';

  @override
  String get voiceRecordingHint => '录音中 • 上滑取消';

  @override
  String get voiceUploading => '正在上传语音...';

  @override
  String get voiceSending => '正在发送音频...';

  @override
  String get voiceLeaveVoiceMode => '退出语音模式';

  @override
  String get voiceRecordVoice => '录制语音';

  @override
  String get voiceStop => '停止';

  @override
  String get voicePermissionDenied => '麦克风权限被拒绝';

  @override
  String get voiceRecordFailed => '录音失败';

  @override
  String mergedForwardTitle(String title) {
    return '合并转发 · $title';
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
      other: '还有 $count 条消息',
    );
    return '$_temp0';
  }

  @override
  String redirectCardLabel(String room) {
    return '来自 $room 的转发记录';
  }

  @override
  String redirectMessagesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条消息',
    );
    return '$_temp0';
  }

  @override
  String redirectFromRoom(String room) {
    return '来自 $room';
  }

  @override
  String redirectHistoryTitle(String room) {
    return '转发记录 · $room';
  }

  @override
  String get redirectNoContent => '无内容';

  @override
  String get redirectUnknownSender => '未知';

  @override
  String get mergeForwardConfirmTitle => '合并转发？';

  @override
  String mergeForwardConfirmBody(int count, String target) {
    return '转发 $count 条消息到 $target？';
  }

  @override
  String get mergeForwardTextOnly => '仅文本消息可合并转发';

  @override
  String get mergeForwardTooMany => '一次最多转发 100 条消息';

  @override
  String get mergeForwardFailed => '合并转发失败';

  @override
  String get mergeForwardSuccess => '合并转发已发送';

  @override
  String get messageActionPin => '置顶';

  @override
  String get messageActionUnpin => '取消置顶';

  @override
  String get pinnedMessageLabel => '已置顶';

  @override
  String get pinnedMessagesTitle => '置顶消息';

  @override
  String get noPinnedMessages => '暂无置顶消息';

  @override
  String get viewAllPinned => '查看全部';

  @override
  String pinnedMessageCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条置顶消息',
    );
    return '$_temp0';
  }

  @override
  String essenceLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条精华消息',
    );
    return '$_temp0';
  }

  @override
  String get essenceName => '精华';

  @override
  String get essenceAdd => '设为精华';

  @override
  String get essenceRemove => '移除精华';

  @override
  String get messageRecallConfirmTitle => '撤回消息？';

  @override
  String get messageRecallConfirmBody => '消息内容将对所有人移除，且无法恢复。';

  @override
  String get messageRecallFailed => '消息撤回失败';

  @override
  String get messageRecalled => '消息已撤回';

  @override
  String get messageQuoteRecalled => '已撤回的消息';

  @override
  String get messageQuoteMissing => '原消息不可用';

  @override
  String get messageQuoteMergedForward => '合并转发';

  @override
  String messageReplyingTo(String name) {
    return '回复 $name';
  }

  @override
  String get messageReplyDismiss => '取消回复';

  @override
  String get messageSwipeMore => '更多';

  @override
  String get messageSwipeReply => '回复';

  @override
  String get messageSwipeForward => '转发';

  @override
  String get chatListPinRoom => '置顶聊天';

  @override
  String get chatListUnpinRoom => '取消置顶';

  @override
  String get chatListClearLocalData => '清除本地聊天数据';

  @override
  String get chatListClearLocalDataHint => '这将删除此聊天的所有缓存消息。服务器消息不受影响。继续吗？';

  @override
  String get chatListClearLocalDataConfirm => '清除';

  @override
  String get chatListClearLocalDataCancel => '取消';

  @override
  String get chatListClearLocalDataSuccess => '本地聊天数据已清除';

  @override
  String get chatRoomSettings => '聊天设置';

  @override
  String get chatRoomMembers => '聊天成员';

  @override
  String get chatRoomEdit => '编辑聊天';

  @override
  String get chatRoomEditName => '编辑名称';

  @override
  String get chatRoomPin => '置顶聊天';

  @override
  String get chatRoomPinDescription => '将此聊天固定在列表顶部';

  @override
  String get chatRoomPinned => '已置顶聊天';

  @override
  String get chatRoomUnpinned => '已取消置顶';

  @override
  String get chatRoomName => '聊天名称';

  @override
  String get chatRoomContactName => '联系人备注名';

  @override
  String get chatRoomNameHelp => '仅当您有权限时可修改';

  @override
  String get chatRoomAlias => '聊天别名';

  @override
  String get chatRoomAliasHelp => '仅您可见的自定义名称';

  @override
  String get chatRoomDescription => '聊天描述';

  @override
  String get chatRoomDescriptionHelp => '仅您可见的自定义描述';

  @override
  String get chatRoomNoDescription => '暂无描述';

  @override
  String get chatRoomNameUpdated => '聊天名称已更新';

  @override
  String get chatRoomUpdated => '聊天信息已更新';

  @override
  String get chatNotifyLevel => '通知级别';

  @override
  String get chatNotifyLevelAll => '全部消息';

  @override
  String get chatNotifyLevelAllDescription => '接收所有消息的通知';

  @override
  String get chatNotifyLevelMention => '仅提及';

  @override
  String get chatNotifyLevelMentionDescription => '仅当有人提及您时接收通知';

  @override
  String get chatNotifyLevelNone => '静音';

  @override
  String get chatNotifyLevelNoneDescription => '不接收任何通知';

  @override
  String get chatSearchMessages => '搜索消息';

  @override
  String get chatSearchMessagesDescription => '在此聊天中搜索消息';

  @override
  String get chatSearchMessagesPlaceholder => '搜索消息内容...';

  @override
  String get chatSearchMessagesHint => '输入关键词搜索消息';

  @override
  String get chatSearchMessagesNoResults => '未找到相关消息';

  @override
  String get chatLeaveRoom => '退出聊天';

  @override
  String get chatLeaveRoomDescription => '离开此聊天室';

  @override
  String get chatLeaveRoomConfirm => '确定要退出此聊天吗？';

  @override
  String get chatRoomLeft => '已退出聊天室';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确认';

  @override
  String get clear => '清除';

  @override
  String get save => '保存';

  @override
  String get leave => '退出';

  @override
  String get mediaPickImage => '选择图片';

  @override
  String get mediaPickVideo => '选择视频';

  @override
  String get mediaPickAudio => '选择音频';

  @override
  String get mediaPickFile => '选择文件';

  @override
  String get mediaImageMessage => '[图片]';

  @override
  String get mediaVideoMessage => '[视频]';

  @override
  String get mediaAudioMessage => '[音频]';

  @override
  String get mediaFileMessage => '[文件]';

  @override
  String get mediaUnknown => '未知';

  @override
  String get mediaPlayAudio => '播放音频';

  @override
  String get mediaPauseAudio => '暂停音频';

  @override
  String get filePreview => '预览';

  @override
  String get filePreviewFailed => '无法预览文件';

  @override
  String get mediaTapToLoad => '点击加载';

  @override
  String get fileDownload => '下载';

  @override
  String get fileDownloading => '正在下载...';

  @override
  String get fileDownloadStarted => '已开始下载';

  @override
  String fileDownloadSaved(String path) {
    return '已保存到 $path';
  }

  @override
  String get fileDownloadFailed => '下载失败';

  @override
  String get fileExpiredOrDeleted => '附件已过期或被删除';

  @override
  String get fileAdoptToMyFiles => '保存到我的文件';

  @override
  String get fileAdoptSuccess => '已保存到我的文件';

  @override
  String get fileAdoptFailed => '保存失败，文件可能已被清理';

  @override
  String get fileAdoptQuotaExceeded => '存储空间不足，无法保存';

  @override
  String get taskSheetTitle => '传输任务';

  @override
  String get taskNoTasks => '暂无任务';

  @override
  String taskTotalCount(int count) {
    return '共 $count 项';
  }

  @override
  String get taskClearFinished => '清除已完成';

  @override
  String get taskClearAll => '清空全部';

  @override
  String get taskStatusPreparing => '准备中';

  @override
  String get taskStatusUploading => '上传中';

  @override
  String get taskStatusDownloading => '下载中';

  @override
  String get taskStatusCompleted => '已完成';

  @override
  String get taskStatusFailed => '失败';

  @override
  String get taskFailedHint => '传输失败，请检查网络后重试';

  @override
  String taskMoreCount(int count) {
    return '另有 $count 项';
  }

  @override
  String get taskOverlayCollapse => '收起传输浮窗';

  @override
  String get taskOverlayExpand => '打开传输详情';

  @override
  String chatUploadingProgress(String percent) {
    return '上传中 $percent';
  }

  @override
  String get chatInstantUploadProgress => '秒传检查中...';

  @override
  String get forumAttachments => '附件';

  @override
  String get forumAttachmentRemove => '移除附件';

  @override
  String get forumAttachmentFailed => '附件上传失败';

  @override
  String get settingsAutomaticPreviewTitle => '自动预览文件';

  @override
  String get settingsAutomaticPreviewDesc => '自动预览不超过所选大小的受支持文件';

  @override
  String get settingsAutomaticPreviewDisabled => '关闭';

  @override
  String settingsAutomaticPreviewSize(int size) {
    return '$size MiB';
  }

  @override
  String get userProfileTitle => '用户资料';

  @override
  String get userProfileUsername => '用户名';

  @override
  String get userProfileEmail => '邮箱';

  @override
  String get userProfileUid => '用户ID';

  @override
  String get userProfileJoinedAt => '加入时间';

  @override
  String get userProfilePermission => '权限';

  @override
  String get userProfilePermissionAdmin => '管理员';

  @override
  String get userProfilePermissionModerator => '版主';

  @override
  String get userProfilePermissionUser => '用户';

  @override
  String get userProfilePersonalSign => '个性签名';

  @override
  String get userProfileIntroduction => '自我介绍';

  @override
  String get userProfileNoPersonalSign => '暂无个性签名';

  @override
  String get userProfileNoIntroduction => '暂无自我介绍';

  @override
  String get userProfileCopyUid => '复制用户ID';

  @override
  String get userProfileUidCopied => '用户ID已复制';

  @override
  String get userProfileSendMessage => '发送消息';

  @override
  String get userProfileLoading => '加载用户资料中...';

  @override
  String get userProfileAddFriend => '添加好友';

  @override
  String get friendRequestsTitle => '好友申请';

  @override
  String get friendRequestEmpty => '暂无好友申请';

  @override
  String get friendRequestBlocked => '对方已把你拉黑，无法发送好友申请';

  @override
  String get friendRequestBlockedByMe => '你已拉黑对方，先解除拉黑再申请';

  @override
  String get friendBlock => '拉黑';

  @override
  String get friendUnblock => '解除拉黑';

  @override
  String get friendUnblockDone => '已解除拉黑';

  @override
  String get friendBlockConfirm => '拉黑后将解除好友关系，且对方无法再向你发送好友申请。确定拉黑？';

  @override
  String get userProfileUnknownEmail => '未知';

  @override
  String get aboutTitle => '关于';

  @override
  String aboutVersionInfo(String version, String buildNumber) {
    return '版本 $version ($buildNumber)';
  }

  @override
  String get aboutAppInfoSection => '应用信息';

  @override
  String get aboutPackageName => '包名';

  @override
  String get aboutVersion => '版本';

  @override
  String get aboutBuildNumber => '构建号';

  @override
  String get aboutLinksSection => '链接';

  @override
  String get aboutDocumentation => '文档';

  @override
  String get aboutClientDocumentation => 'Client 文档';

  @override
  String get aboutServerRepository => '后端服务器';

  @override
  String get aboutFontLicense => '字体许可';

  @override
  String get aboutFontLicenseDialogTitle => '字体许可';

  @override
  String get aboutFontLicenseDescription =>
      '本应用使用 HarmonyOS Sans SC 字体，由华为终端有限公司根据 HarmonyOS Sans Fonts License Agreement 提供。该字体的使用遵循其许可证协议。';

  @override
  String get aboutFontLicenseFullText => '完整许可证文本';

  @override
  String get aboutFontLicenseClose => '关闭';

  @override
  String get aboutOpenSourceLicenses => '开源许可证';

  @override
  String get aboutDeveloperSection => '开发者信息';

  @override
  String get aboutContactUs => '联系作者';

  @override
  String get aboutSourceCode => '源代码';

  @override
  String get aboutLicense => '许可证';

  @override
  String get aboutLicenseContent => '本项目基于 AGPLv3 许可证开源';

  @override
  String get aboutLicenseDialogTitle => '软件许可证';

  @override
  String get aboutLicenseDescription =>
      'TouchFish Client 是 Copyleft 的自由软件：您可以随时使用、研究、共享和改进它。您可以根据自由软件基金会发布的 GNU Affero 通用公共许可证 3.0 (AGPLv3) 重新分发或修改。';

  @override
  String get aboutLicenseFullText => '完整许可证文本';

  @override
  String get aboutLicenseClose => '关闭';

  @override
  String aboutCopyright(String year) {
    return '© $year ILoveScratch2。保留所有权利。';
  }

  @override
  String get aboutMadeWith => 'By ILoveScratch2 & TouchFish Dev Team';

  @override
  String get aboutCopiedToClipboard => '已复制到剪贴板';

  @override
  String get copyFailedText => '复制失败，剪贴板需要 HTTPS 或 localhost。';

  @override
  String get aboutCopyToClipboard => '复制到剪贴板';

  @override
  String get aboutEasterEggFound => '恭喜你发现了彩蛋！';

  @override
  String get aboutEasterEggMessage0 => '这是一个彩蛋！';

  @override
  String get aboutEasterEggMessage1 => 'TouchFish v5！重新设计，焕然一新！';

  @override
  String get aboutEasterEggMessage2 => 'TouchFish 的作者是 XSFX！';

  @override
  String get aboutEasterEggMessage3 => 'TouchFish 不是让你摸鱼！';

  @override
  String get aboutEasterEggMessage4 => 'TouchFish Client 是自由且开源的！';

  @override
  String get aboutEasterEggMessage5 => '感谢你对 TouchFish 的支持！';

  @override
  String get aboutEasterEggMessage6 => '你好中国！';

  @override
  String get aboutEasterEggMessage7 => 'TouchFish，启动！';

  @override
  String get aboutEasterEggMessage8 => '摸鱼快乐！';

  @override
  String get aboutEasterEggMessage9 =>
      'TouchFish Client 支持Windows、macOS、Linux 以及 Android！';

  @override
  String get aboutEasterEggMessage10 =>
      'TouchFish 由：细数繁星、035966_L3、Piaoztsdy、JohnChiao75 和其他许多贡献者开发！';

  @override
  String get aboutEasterEggMessage11 =>
      '台湾及其附属岛屿自古以来就是中国不可分割的神圣领土，坚持一个中国原则不动摇是最基本的。任何外部势力以及反动分子最终只会被历史唾弃。台湾回归是不可逆转，不可停止的历史进程。任何企图分裂国家的行为都是对中华民族根本利益和全体中国人民共同意志的严重挑战。我们坚决维护国家主权和领土完整，坚持一个中国原则，反对任何形式的“台独”分裂图谋。';

  @override
  String get aboutEasterEggMessage12 =>
      'TouchFish Client 使用 AGPLv3 许可证开源，TouchFish 服务器使用 MIT 许可证开源，欢迎 Contribute！';

  @override
  String get aboutEasterEggMessage13 => 'TouchFish v5加入了论坛、公告、多聊天会话等新功能！';

  @override
  String get aboutEasterEggMessage14 => '龙踏祥云传讯去，骏马奔驰 TouchFish 来';

  @override
  String get aboutEasterEggMessage15 =>
      'TouchFish 的官方服务器地址是 touchfish.xin，欢迎访问！';

  @override
  String get aboutEasterEggMessage16 => 'TouchFish 将信息传递到每一个角落！';

  @override
  String get aboutEasterEggMessage17 => '是时候摸鱼了！';

  @override
  String get aboutEasterEggMessage18 => '摸鱼摸到 TouchFish！';

  @override
  String get aboutEasterEggMessage19 => '你这么能点吗？？';

  @override
  String get aboutEasterEggLevel => 'TouchFisher 等级';

  @override
  String aboutEasterEggProgress(int nextLevel, int remaining) {
    return '距离 Lv.$nextLevel: $remaining次';
  }

  @override
  String get aboutEasterEggCompleted => '恭喜通关！你已达到最高等级！';

  @override
  String get aboutEasterEggLevelName0 => '其实这是个永远不会显示的等级，你发现了吗？恭喜你！';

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
  String get aboutEasterEggReset => '清除进度';

  @override
  String get aboutEasterEggResetConfirmTitle => '确认清除进度';

  @override
  String get aboutEasterEggResetConfirmMessage => '确定要清除所有彩蛋进度吗？这将重置你的等级和点击次数。';

  @override
  String get aboutEasterEggResetSuccess => '进度已清除';

  @override
  String get aboutEasterEggResetCancel => '取消';

  @override
  String get aboutEasterEggResetConfirm => '确认清除';

  @override
  String get licensesTitle => '开源许可证';

  @override
  String get licensesSearchHint => '搜索包...';

  @override
  String licensesPackageCount(int count) {
    return '$count 个包';
  }

  @override
  String get licensesNoResults => '未找到包';

  @override
  String get licensesVersion => '版本';

  @override
  String get licensesDescription => '描述';

  @override
  String get licensesLicenseType => '许可证类型';

  @override
  String get licensesLinks => '链接';

  @override
  String get licensesHomepage => '主页';

  @override
  String get licensesRepository => '仓库';

  @override
  String get licensesLicenseText => '许可证文本';

  @override
  String get licensesLicenseCopied => '许可证文本已复制到剪贴板';

  @override
  String get markdownCopyCode => '复制代码';

  @override
  String get markdownCodeCopied => '代码已复制到剪贴板';

  @override
  String get markdownSpoilerHidden => '已隐藏';

  @override
  String get settingsCorruptedResetNotice => '本地设置似乎损坏，已重置';

  @override
  String get debugLogs => '调试日志';

  @override
  String get debugLogsDescription => '查看应用运行日志';

  @override
  String get debugNotificationTester => '通知测试';

  @override
  String get debugNotificationTesterDescription => '触发各种应用内通知和系统通知';

  @override
  String get debugNotificationTypePrivateMessage => '私聊消息';

  @override
  String get debugNotificationTypeGroupMessage => '群聊消息';

  @override
  String get debugNotificationTypeAnnouncement => '公告通知';

  @override
  String get debugNotificationTypeForum => '论坛通知';

  @override
  String get debugNotificationTypeInvite => '邀请通知';

  @override
  String get debugNotificationTypeGeneral => '通用通知';

  @override
  String get debugNotificationTestBody => '这是一条用于验证通知显示、队列和点击路由的测试通知。';

  @override
  String get debugNotificationTestInApp => '触发应用内通知';

  @override
  String get debugNotificationTestSystem => '触发系统通知';

  @override
  String get debugNotificationSystemUnavailable => '系统通知尚未初始化或当前平台不支持。';

  @override
  String get debugClearMessageDatabase => '清空消息数据库';

  @override
  String get debugClearMessageDatabaseDescription => '删除此客户端本地缓存的所有消息。';

  @override
  String get debugClearMessageDatabaseConfirmTitle => '清空消息数据库？';

  @override
  String get debugClearMessageDatabaseConfirmMessage =>
      '所有本地缓存的消息都会被删除，服务器上的消息不受影响。';

  @override
  String get debugClearMessageDatabaseSuccess => '消息数据库已清空。';

  @override
  String get debugCustomInfoDialog => '自定义信息框';

  @override
  String get debugCustomInfoDialogDescription => '预览支持调用方自定义按钮的可复用信息框';

  @override
  String get debugCustomErrorDialog => '自定义错误框';

  @override
  String get debugCustomErrorDialogDescription => '预览支持调用方自定义按钮的可复用错误框';

  @override
  String get debugInfoDialogDemoTitle => '服务器配置已更新';

  @override
  String get debugInfoDialogDemoMessage => '检测到新的服务器配置，请选择下一步操作。';

  @override
  String get debugErrorDialogDemoTitle => '消息同步失败';

  @override
  String get debugErrorDialogDemoMessage => '当前同步任务未成功完成，你可以立即重试，或打开设置检查连接状态。';

  @override
  String debugDialogSelectedAction(String action) {
    return '已选择操作：$action';
  }

  @override
  String get debugMarkdownTester => 'Markdown 测试';

  @override
  String get debugMarkdownTesterDescription => '输入 Markdown 并实时预览渲染结果';

  @override
  String get debugMarkdownTesterEditorTitle => 'Markdown 输入';

  @override
  String get debugMarkdownTesterHint => '在这里输入 Markdown';

  @override
  String get debugMarkdownTesterPreviewTitle => '渲染预览';

  @override
  String get debugMarkdownTesterPreviewDescription =>
      '预览会随着 Markdown 内容变更实时更新。';

  @override
  String get debugMarkdownTesterEmptyPreview => '渲染结果会显示在这里。';

  @override
  String get debugApiTester => 'API 测试';

  @override
  String get debugApiTesterDescription => '直接向服务器发送 API 请求，查看请求和响应的详细信息。';

  @override
  String get debugApiTesterEndpoint => '端点';

  @override
  String get debugApiTesterEndpointHint => '例如：/auth/login';

  @override
  String get debugApiTesterMethod => '请求方法';

  @override
  String get debugApiTesterMethodGet => 'GET';

  @override
  String get debugApiTesterMethodPost => 'POST';

  @override
  String get debugApiTesterUseToken => '携带 JWT Token';

  @override
  String get debugApiTesterUseTokenDescription =>
      'JWT 会话中自动携带 token；关闭后可用于测试登录等免认证请求。';

  @override
  String get debugApiTesterUseTokenUnavailable => '仅在 JWT 会话中可用。';

  @override
  String get debugApiTesterEncryptRequest => '加密请求体';

  @override
  String get debugApiTesterEncryptRequestDescription =>
      '开启后，POST 请求会使用 TouchFish 的加密载荷格式发送。';

  @override
  String get debugApiTesterEncryptRequestUnavailableForGet => 'GET 请求不会启用加密。';

  @override
  String get debugApiTesterQueryParameters => '查询参数';

  @override
  String get debugApiTesterQueryParametersHint => '请输入作为 GET 查询参数的 JSON 对象';

  @override
  String get debugApiTesterRequestBody => '请求体';

  @override
  String get debugApiTesterRequestBodyHint => '请输入作为 POST 请求体的 JSON 对象';

  @override
  String get debugApiTesterSendRequest => '发送请求';

  @override
  String get debugApiTesterResultTitle => '返回结果';

  @override
  String get debugApiTesterResultDescription => '查看本次提交的参数以及服务器返回。';

  @override
  String get debugApiTesterAwaitingResult => '发送请求后，这里会显示提交参数和返回值。';

  @override
  String get debugApiTesterStatus => '状态';

  @override
  String get debugApiTesterStatusUnavailable => '不可用';

  @override
  String get debugApiTesterRequestUrl => '请求地址';

  @override
  String get debugApiTesterRequestPayload => '请求载荷';

  @override
  String get debugApiTesterEncodedBody => '编码后的请求体';

  @override
  String get debugApiTesterDecryptedResponse => '解密后的返回值';

  @override
  String get debugApiTesterRawResponse => '原始返回值';

  @override
  String get debugApiTesterError => '错误信息';

  @override
  String get debugApiTesterInvalidEndpoint => '请输入端点。';

  @override
  String get debugApiTesterInvalidBody => '请求体必须是 JSON 对象。';

  @override
  String get forumTitle => '论坛';

  @override
  String get forumNotFound => '论坛未找到';

  @override
  String get forumDescription => '简介';

  @override
  String get forumJoin => '加入论坛';

  @override
  String get forumJoinSuccess => '成功加入论坛';

  @override
  String get forumLeave => '退出论坛';

  @override
  String get forumLeaveHint => '确定要退出此论坛吗？退出后将无法访问论坛内容。';

  @override
  String get forumEdit => '编辑论坛';

  @override
  String get forumDelete => '删除论坛';

  @override
  String get forumDeleteHint => '确定要删除此论坛吗？这将同时删除该论坛下的所有帖子。';

  @override
  String get forumPinnedPosts => '置顶帖子';

  @override
  String get forumNoPosts => '暂无帖子';

  @override
  String get forumPostDetail => '帖子详情';

  @override
  String get forumPostNotFound => '帖子未找到';

  @override
  String get forumReply => '回复';

  @override
  String forumReplies(int count) {
    return '$count 条回复';
  }

  @override
  String forumComments(int count) {
    return '$count 条评论';
  }

  @override
  String get forumNoComments => '暂无评论';

  @override
  String get forumTimeJustNow => '刚刚';

  @override
  String forumTimeMinutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String forumTimeHoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String forumTimeDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get forumPostTruncated => '内容已截断';

  @override
  String get forumMore => '更多';

  @override
  String get forumCopyContent => '复制内容';

  @override
  String get forumCopied => '已复制';

  @override
  String get forumCommentPlaceholder => '写下你的评论…';

  @override
  String get forumCommentSuccess => '评论发布成功';

  @override
  String get forumShare => '分享';

  @override
  String get forumPublish => '发布';

  @override
  String get forumComposeDiscardTitle => '放弃这次编辑？';

  @override
  String get forumComposeDiscardBody => '内容已作为草稿保存，但不会发布。';

  @override
  String get forumComposeKeepEditing => '继续编辑';

  @override
  String get forumComposeDiscard => '放弃';

  @override
  String get forumDraftRestoreTitle => '发现未发布的草稿';

  @override
  String forumDraftRestoreBody(String preview) {
    return '$preview';
  }

  @override
  String get forumDraftRestoreAction => '恢复草稿';

  @override
  String get forumDraftDiscardAction => '丢弃草稿';

  @override
  String forumDraftAttachmentSuffix(int count) {
    return '（+$count 个附件）';
  }

  @override
  String get forumComposePost => '发帖';

  @override
  String get forumComposeReply => '回复帖子';

  @override
  String get forumPostTitle => '标题';

  @override
  String get forumPostTitleRequired => '请输入标题';

  @override
  String get forumPostContent => '内容';

  @override
  String get forumPostContentRequired => '请输入内容';

  @override
  String get forumPostContentMarkdown => '支持 Markdown 格式';

  @override
  String get forumPostSuccess => '帖子发布成功';

  @override
  String get forumReplySuccess => '回复发布成功';

  @override
  String forumMembersCount(int count) {
    return '$count 位成员';
  }

  @override
  String get forumInviteMember => '邀请成员';

  @override
  String get forumRemoveMember => '移除成员';

  @override
  String get forumRemoveMemberHint => '确定要移除此成员吗？';

  @override
  String forumMemberRoleEdit(String name) {
    return '编辑 $name 的角色';
  }

  @override
  String get forumMemberRole => '角色';

  @override
  String get forumMemberRoleHint => '0=成员, 50=管理员';

  @override
  String get forumRoleOwner => '所有者';

  @override
  String get forumRoleAdmin => '管理员';

  @override
  String get forumRoleMember => '成员';

  @override
  String get forumTabJoined => '我加入的';

  @override
  String get forumTabExplore => '探索';

  @override
  String get forumNoJoined => '你还没有加入任何论坛';

  @override
  String get forumLoginRequiredTitle => '登录后查看已加入的论坛';

  @override
  String get forumLoginRequiredDescription => '加入论坛需要账号，未登录时这里是空的——不是没有论坛。';

  @override
  String get forumPostDescription => '描述（可选）';

  @override
  String get forumComposeAttachImage => '添加图片';

  @override
  String get forumComposeAttachFile => '添加附件';

  @override
  String get forumCopyLink => '复制链接';

  @override
  String get forumCopyPost => '复制帖子';

  @override
  String get forumPostCopied => '帖子内容已复制';

  @override
  String get forumCommentSend => '发送';

  @override
  String get forumExpandEditor => '展开编辑器';

  @override
  String get forumMdBold => '加粗';

  @override
  String get forumMdItalic => '斜体';

  @override
  String get forumMdStrikethrough => '删除线';

  @override
  String get forumMdHeading => '标题';

  @override
  String get forumMdList => '列表';

  @override
  String get forumMdQuote => '引用';

  @override
  String get forumMdCode => '代码';

  @override
  String get forumMdLink => '链接';

  @override
  String get forumCreateTitle => '创建论坛';

  @override
  String get forumCreateTitleHint => '论坛名称';

  @override
  String get forumCreateDescriptionHint => '简介（可选）';

  @override
  String get forumCreateSuccess => '论坛已提交审核';

  @override
  String get forumCreateFailed => '创建论坛失败';

  @override
  String get forumPinPost => '置顶帖子';

  @override
  String get forumUnpinPost => '取消置顶';

  @override
  String get forumDeleteSuccess => '论坛已删除';

  @override
  String get forumDeleteFailed => '删除论坛失败';

  @override
  String get forumPostDelete => '删除帖子';

  @override
  String get forumPostDeleteHint => '确定要删除此帖子吗？相关评论也会被删除。';

  @override
  String get forumPostDeleteSuccess => '帖子已删除';

  @override
  String get forumPostDeleteFailed => '删除帖子失败';

  @override
  String get forumCommentDelete => '删除评论';

  @override
  String get forumCommentDeleteHint => '确定要删除此评论吗？';

  @override
  String get forumCommentDeleteSuccess => '评论已删除';

  @override
  String get forumCommentDeleteFailed => '删除评论失败';

  @override
  String get announcementTitle => '公告';

  @override
  String get announcementNoAnnouncements => '暂无公告';

  @override
  String get announcementCreate => '新建公告';

  @override
  String get announcementCreateHint => '输入公告内容...';

  @override
  String get announcementCreateEmpty => '内容不能为空';

  @override
  String get announcementCreateSuccess => '公告已发布';

  @override
  String get announcementCreateFailed => '发布公告失败';

  @override
  String get announcementEdit => '编辑公告';

  @override
  String get announcementEditHint => '编辑公告内容...';

  @override
  String get announcementEditSuccess => '公告已更新';

  @override
  String get announcementEditFailed => '更新公告失败';

  @override
  String get announcementEditEmpty => '内容不能为空';

  @override
  String get announcementDelete => '删除公告';

  @override
  String get announcementDeleteConfirm => '确认删除此公告？';

  @override
  String get announcementDeleteSuccess => '公告已删除';

  @override
  String get announcementDeleteFailed => '删除公告失败';

  @override
  String get announcementLoadFailed => '加载公告失败';

  @override
  String announcementSenderFallback(String uid) {
    return '用户 $uid';
  }

  @override
  String get adminAnnouncements => '公告管理';

  @override
  String get adminAnnouncementsDescription => '创建和管理系统公告';

  @override
  String get adminAccountManagement => '账户管理';

  @override
  String get adminAccountManagementDescription => '查看和管理用户账户';

  @override
  String get adminAccountSearch => '搜索用户名、邮箱或 UID';

  @override
  String get adminAccountCreate => '创建账户';

  @override
  String get adminAccountCreateDescription => '由管理员直接创建服务器账户';

  @override
  String get adminAccountUsername => '用户名';

  @override
  String get adminAccountPassword => '密码';

  @override
  String get adminAccountConfirmPassword => '确认密码';

  @override
  String get adminAccountEmail => '邮箱（可选）';

  @override
  String get adminAccountRole => '账户角色';

  @override
  String get adminAccountSign => '个性签名（可选）';

  @override
  String get adminAccountIntroduction => '个人介绍（可选）';

  @override
  String get adminAccountRequired => '此项不能为空';

  @override
  String get adminAccountPasswordMismatch => '两次输入的密码不一致';

  @override
  String get adminAccountCreateSuccess => '账户已创建';

  @override
  String get adminAccountCreateFailed => '创建账户失败，请检查用户名是否已存在或当前账户权限';

  @override
  String get adminAccountLoadFailed => '加载用户列表失败';

  @override
  String get adminAccountEmpty => '暂无用户';

  @override
  String get adminAccountNoSearchResults => '没有匹配的用户';

  @override
  String adminAccountOffsetIndicator(int start, int end, int total) {
    return '第 $start–$end 位（共 $total 位用户）';
  }

  @override
  String adminAccountCreated(String date) {
    return '创建时间：$date';
  }

  @override
  String get adminAccountChangeRole => '更改角色';

  @override
  String get adminAccountViewDevices => '查看设备';

  @override
  String get adminAccountEdit => '编辑账号';

  @override
  String get adminAccountEditDescription => '留空的字段将保持不变。';

  @override
  String get adminAccountNewPassword => '新密码（可选）';

  @override
  String get adminAccountEditSuccess => '账号已更新';

  @override
  String get adminAccountEditFailed => '账号更新失败';

  @override
  String adminAccountChangeRoleTitle(String name) {
    return '更改 $name 的角色';
  }

  @override
  String get adminAccountCurrentRole => '当前角色';

  @override
  String get adminAccountRoleRoot => 'Root';

  @override
  String get adminAccountRoleAdmin => '管理员';

  @override
  String get adminAccountRoleUser => '用户';

  @override
  String get adminAccountRoleBanned => '已封禁';

  @override
  String get adminAccountRoleChangeFailed => '更改角色失败';

  @override
  String get adminAccountUnbanFirst => '该账号处于封禁状态，请先解封再修改角色';

  @override
  String adminAccountRoleChangeSuccess(String name, String role) {
    return '$name 的角色已更改为 $role';
  }

  @override
  String get adminAccountBanTitle => '封禁用户';

  @override
  String get adminAccountBanAction => '封禁';

  @override
  String adminAccountBanConfirm(String name) {
    return '确认封禁 $name？该用户将无法登录。';
  }

  @override
  String adminAccountBanSuccess(String name) {
    return '$name 已被封禁';
  }

  @override
  String get adminAccountBanFailed => '封禁用户失败';

  @override
  String get adminAccountUnbanTitle => '解封用户';

  @override
  String get adminAccountUnbanAction => '解封';

  @override
  String adminAccountUnbanConfirm(String name) {
    return '确认解封 $name？';
  }

  @override
  String adminAccountUnbanSuccess(String name) {
    return '$name 已解封';
  }

  @override
  String get adminAccountUnbanFailed => '解封用户失败';

  @override
  String get adminAccountDeleteTitle => '删除用户';

  @override
  String get adminAccountDeleteAction => '删除';

  @override
  String adminAccountDeleteConfirm(String name) {
    return '永久删除 $name？此操作不可撤销。';
  }

  @override
  String adminAccountDeleteSuccess(String name) {
    return '$name 已被删除';
  }

  @override
  String get adminAccountDeleteFailed => '删除用户失败';

  @override
  String get adminAccountTotalUsers => '位用户';

  @override
  String get storageTitle => '存储管理';

  @override
  String get storageUploadFile => '上传文件';

  @override
  String get storageRefresh => '刷新';

  @override
  String get storageNotLoggedIn => '未登录';

  @override
  String get storageNoFiles => '暂无文件';

  @override
  String get storageDeleteFile => '删除文件';

  @override
  String storageDeleteConfirm(String fileName) {
    return '确定删除 \"$fileName\"？此操作不可撤销。';
  }

  @override
  String storageDeleted(String fileName) {
    return '已删除：$fileName';
  }

  @override
  String get storageDeleteFailed => '删除失败';

  @override
  String get storageDereference => '释放引用';

  @override
  String storageDereferenceConfirm(String fileName) {
    return '确定释放你对“$fileName”的引用吗？仅当没有任何引用后文件才会被删除。';
  }

  @override
  String storageDereferenced(String fileName) {
    return '已释放引用：$fileName';
  }

  @override
  String get storageDereferenceFailed => '释放引用失败';

  @override
  String storageUploaded(String fileName) {
    return '已上传：$fileName';
  }

  @override
  String get storageUploadFailed => '上传失败';

  @override
  String get storageUploadError => '上传错误';

  @override
  String get storageCouldNotReadFile => '无法读取文件';

  @override
  String storageFileTooLarge(int size) {
    return '文件过大，最大支持 $size MB';
  }

  @override
  String get storageUsed => '已用';

  @override
  String get storageUnlimited => '无限制';

  @override
  String get storageRetry => '重试';

  @override
  String get adminFileManagement => '文件管理';

  @override
  String get adminFileManagementDescription => '查看所有上传文件，按用户筛选，强制删除文件。';

  @override
  String get adminFileFilterUid => '按用户ID筛选...';

  @override
  String get adminFileFilter => '筛选';

  @override
  String get adminFileFilterClear => '清除';

  @override
  String get adminFileForceDelete => '强制删除';

  @override
  String get adminFileForceDeleteTitle => '强制删除文件';

  @override
  String adminFileForceDeleteConfirm(String fileName, String owner) {
    return '永久删除 \"$fileName\"（所有者：$owner）？\n\n此操作将从磁盘和数据库中移除该文件，忽略所有引用。';
  }

  @override
  String adminFileForceDeleted(String fileName) {
    return '已强制删除：$fileName';
  }

  @override
  String get adminFileForceDeleteFailed => '强制删除失败';

  @override
  String get adminFileNoFiles => '服务器上暂无文件';

  @override
  String adminFileNoFilesForUid(String uid) {
    return '未找到 UID $uid 的文件';
  }

  @override
  String get adminFileSummaryFiles => '文件';

  @override
  String get adminFileSummaryUsers => '用户';

  @override
  String get adminFileSummaryTotal => '总计';

  @override
  String get adminFileLoadFailed => '加载文件失败';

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
    return '所有者：$owner（UID：$uid）· $size · 总引用 $refs · 上传者 $uploads';
  }

  @override
  String adminFileUploadersTitle(int count) {
    return '上传者（$count）';
  }

  @override
  String adminFileReferencesTitle(int count) {
    return '引用（$count）';
  }

  @override
  String get adminFileNoUploaders => '暂无上传者记录';

  @override
  String get adminFileNoReferences => '暂无引用记录';

  @override
  String get adminFileDetailsLoadFailed => '加载文件详情失败';

  @override
  String adminFileUserDisplay(String name, String uid) {
    return '$name（UID：$uid）';
  }

  @override
  String adminFileUploaderMeta(String uid, String time) {
    return 'UID：$uid · $time';
  }

  @override
  String adminFileReferenceMeta(String user, String time) {
    return '$user · $time';
  }

  @override
  String get adminFileRefTypeMessage => '消息';

  @override
  String get adminFileRefTypeForumPost => '论坛帖子';

  @override
  String get adminFileRefTypeSticker => '表情';

  @override
  String get adminFileRefTypeUnknown => '其他';

  @override
  String adminFileReferencesTruncated(int shown, int total) {
    return '仅显示最近 $shown 条，共 $total 条引用';
  }

  @override
  String adminFileSummaryStats(int files, int users, String total) {
    return '文件：$files · 用户：$users · 总计：$total';
  }

  @override
  String get chatFunctionTabFiles => '文件';

  @override
  String get chatFunctionTabEmoji => '表情';

  @override
  String get chatFunctionTabSpecial => '特别消息';

  @override
  String get chatFunctionTabFilesHint => '选择要发送的文件';

  @override
  String get chatFunctionTabEmojiHint => '表情选择器即将推出';

  @override
  String get chatFunctionTabSpecialHint => '特别消息即将推出';

  @override
  String get chatFunctionPickFile => '选择文件';

  @override
  String get chatInputPickServerFile => '从服务器选择';

  @override
  String get chatSyncHistory => '正在同步聊天记录...';

  @override
  String chatSyncHistoryProgress(int count, int round) {
    return '正在同步历史消息：第 $round 轮，共 $count 条';
  }

  @override
  String chatSyncComplete(int count) {
    return '同步完成：共 $count 条消息';
  }

  @override
  String get serverFilePickerSearch => '搜索文件...';

  @override
  String get serverFilePickerEmpty => '还没有上传过的文件';

  @override
  String get serverFilePickerNoMatch => '没有匹配的文件';

  @override
  String get serverFilePickerError => '加载文件失败';

  @override
  String get chatSendFailed => '发送失败';

  @override
  String get chatSendAction => '发送';

  @override
  String get chatCreateGroup => '创建群组';

  @override
  String get chatAddFriend => '添加好友';

  @override
  String get chatAddFriendHint => '输入用户名或 UID';

  @override
  String get chatSendFailedBanned => '你已被封禁，无法发送消息';

  @override
  String get chatSendFailedMuted => '你已被禁言，暂时无法发送消息';

  @override
  String get chatSendFailedReadonly => '账号处于只读封禁状态，无法发送消息';

  @override
  String get chatSendFailedRateLimited => '发送消息过快，请稍后再试';

  @override
  String get chatSendFailedNotFriends => '你与该用户不是好友';

  @override
  String get chatSendFailedNotGroupMember => '你不是该群成员';

  @override
  String get chatSendFailedTooLong => '消息过长';

  @override
  String get groupNameLabel => '群组名称';

  @override
  String get groupIntroLabel => '群组简介';

  @override
  String get groupEnterHintLabel => '入群提示';

  @override
  String get groupEnterHintHelp => '成员入群后显示在聊天顶部';

  @override
  String get groupEnterHintUpdated => '入群提示已更新';

  @override
  String get groupManagement => '群组管理';

  @override
  String get mentionEveryoneLabel => '所有人';

  @override
  String get groupRename => '修改群名';

  @override
  String get groupRenameHint => '输入新的群名称';

  @override
  String get groupRenameUpdated => '群名已更新';

  @override
  String get groupNicknameLabel => '我的群昵称';

  @override
  String get groupNicknameEditTitle => '修改群昵称';

  @override
  String groupNicknameEditOtherTitle(String name) {
    return '修改 $name 的群昵称';
  }

  @override
  String get groupNicknameHint => '留空则使用原用户名';

  @override
  String get groupNicknameUpdated => '群昵称已更新';

  @override
  String get groupNicknameEditAction => '修改昵称';

  @override
  String get groupOpen => '打开群聊';

  @override
  String get groupCreateNameEmpty => '群组名称不能为空';

  @override
  String groupCreateNameLength(int minLen, int maxLen) {
    return '群组名称长度需在 $minLen 到 $maxLen 个字符之间';
  }

  @override
  String get groupCreateFailedLimit => '创建失败，请检查群组数量限制';

  @override
  String get groupSettingsSection => '群组设置';

  @override
  String get groupMembersSection => '成员';

  @override
  String get groupJoinRequestsSection => '入群申请';

  @override
  String get groupJoinPolicy => '加入方式';

  @override
  String get groupJoinPolicyOpen => '允许自由加入';

  @override
  String get groupJoinPolicyOpenDesc => '任何人都能直接进群，无需审核';

  @override
  String get groupJoinPolicyApproval => '允许审批加入';

  @override
  String get groupJoinPolicyApprovalDesc => '任何人都能申请，群主或管理员审批后进群';

  @override
  String get groupJoinPolicyInvite => '仅允许邀请';

  @override
  String get groupJoinPolicyInviteDesc => '本群成员都可以邀请好友，邀请即入群';

  @override
  String get groupJoinPolicyAdminInvite => '仅允许管理员邀请';

  @override
  String get groupJoinPolicyAdminInviteDesc => '只有群主和管理员能邀请，邀请即入群';

  @override
  String get groupSearchable => '允许被搜索';

  @override
  String get groupSearchableDesc => '关闭后群不会出现在搜索结果里，已有邀请与群号直达仍然有效';

  @override
  String get groupAllowDirectJoin => '允许直接加入';

  @override
  String get groupAllowDirectJoinDesc => '非群成员可以自行申请加入';

  @override
  String get groupRequireReview => '需要审核';

  @override
  String get groupRequireReviewDesc => '加入或邀请需群主审核';

  @override
  String get groupFeaturesSection => '群功能';

  @override
  String get groupEssenceFeature => '精华消息';

  @override
  String get groupEssenceFeatureDesc => '允许管理员标记精华消息';

  @override
  String get groupPublicMessagesFeature => '公开消息预览';

  @override
  String get groupPublicMessagesFeatureDesc => '允许非群成员只读查看群消息';

  @override
  String get groupTransferOwner => '转让群主';

  @override
  String get groupTransferOwnerConfirm => '转让后你将失去群主权限，确定继续吗？';

  @override
  String get groupTransferOwnerConfirmAction => '确认转让';

  @override
  String get groupSelectNewOwner => '选择新群主';

  @override
  String get groupLeave => '退出群组';

  @override
  String get groupLeaveConfirm => '确定要退出该群组吗？';

  @override
  String get groupLeaveOwnerHint => '群主需要先转让群主后才能退出';

  @override
  String get groupDissolve => '解散群聊';

  @override
  String get groupDissolveConfirm => '这将永久解散群聊并移除所有成员，且无法撤销。';

  @override
  String get groupDissolveAction => '解散';

  @override
  String get groupDissolveSuccess => '群聊已解散';

  @override
  String get groupDissolveFailed => '解散群聊失败';

  @override
  String get groupInviteMember => '邀请成员';

  @override
  String get groupInviteMemberHint => '输入好友的用户名或 UID';

  @override
  String get groupInvitePendingReview => '已发送邀请，等待审核';

  @override
  String get groupInviteJoined => '已邀请加入群组';

  @override
  String get groupInviteFailed => '邀请失败，请确认对方存在且已是你的好友';

  @override
  String get groupAvatarPermissionDenied => '只有群主或管理员可以修改群头像';

  @override
  String get groupAvatarUpdateSuccess => '群头像已更新';

  @override
  String get groupAvatarUploadFailedSize => '上传失败，请检查文件大小';

  @override
  String get groupJoinDirectRequest => '直接申请加入';

  @override
  String groupJoinInvitedBy(String name) {
    return '由 $name 邀请';
  }

  @override
  String get groupRemoveAdmin => '取消管理员';

  @override
  String get groupSetAdmin => '设为管理员';

  @override
  String get groupRemoveMemberAction => '移出群组';

  @override
  String get roleOwner => '群主';

  @override
  String get roleAdmin => '管理员';

  @override
  String get commonCancel => '取消';

  @override
  String get commonMe => '（我）';

  @override
  String get commonOk => '确定';

  @override
  String get draftsTitle => '草稿箱';

  @override
  String get inboxAllClear => '没有待处理的通知';

  @override
  String get forumFilterWithAttachment => '有附件';

  @override
  String get forumFilterMine => '我发布的';

  @override
  String get forumFilterNoMatch => '没有符合筛选条件的帖子';

  @override
  String get chatConnectionReconnecting => '连接已断开，正在重连…';

  @override
  String chatConnectionReconnectingAttempt(int attempt, int max) {
    return '正在重连（$attempt/$max）…';
  }

  @override
  String get videoTapToPlay => '点击播放';

  @override
  String get messageSendTimeout => '发送超时，请检查网络后重试';

  @override
  String get messageSendNetworkFailed => '网络中断，这条没能发出去';

  @override
  String get messageSendRejected => '服务器未接受这条消息';

  @override
  String get messageSendUploadFailed => '附件上传失败';

  @override
  String failedMessagesCount(int count) {
    return '$count 条未发出';
  }

  @override
  String get failedMessagesRetryAll => '全部重发';

  @override
  String get imageCopyLink => '复制图片链接';

  @override
  String get imageLinkCopied => '链接已复制';

  @override
  String get imageSave => '保存到本地';

  @override
  String get imageOpenInNewTab => '在新标签页打开';

  @override
  String get imageOpenedInNewTab => '已在新标签页打开';

  @override
  String imageSaved(String path) {
    return '已保存到 $path';
  }

  @override
  String get imageSaveFailed => '保存失败';

  @override
  String get imageShare => '分享';

  @override
  String get imageShareFailed => '分享失败';

  @override
  String get settingsSearchHint => '搜索设置';

  @override
  String get settingsSearchEmpty => '没有匹配的设置项';

  @override
  String get reviewReasonHint => '驳回理由（选填，会通知提交者）';

  @override
  String get reviewReasonPresetIncomplete => '资料不完整';

  @override
  String get reviewReasonPresetOffTopic => '主题不符';

  @override
  String get reviewReasonPresetDuplicate => '重复提交';

  @override
  String get reviewReasonPresetInappropriate => '内容不适合公开展示';

  @override
  String get notificationMarkAllRead => '全部已读';

  @override
  String get notificationMarkAllReadFailed => '标记已读失败，请稍后重试';

  @override
  String get notificationDelete => '删除通知';

  @override
  String get notificationDeleted => '通知已删除';

  @override
  String get notificationDeleteFailed => '删除失败，请稍后重试';

  @override
  String get notificationSwipeToDelete => '删除';

  @override
  String get loginErrorPendingActivation => '账号尚未激活，请先完成邮箱验证';

  @override
  String get loginErrorBanned => '账号已被封禁，如有异议可在登录页查看帮助或联系管理员';

  @override
  String get ticketReport => '举报';

  @override
  String get ticketReportDesc => '举报违规内容或用户';

  @override
  String get ticketConsult => '意见建议';

  @override
  String get ticketAppeal => '处罚申诉';

  @override
  String get ticketMyTickets => '我的工单';

  @override
  String get ticketOwnerNotice =>
      '请注意，该页工单用于向服主建议。如需向 TouchFish 项目组提出 Bug 或功能请求，请使用 GitHub Issues 或 feedback.touchfish.us.ci';

  @override
  String get ticketFeedback => '帮助与反馈';

  @override
  String get ticketComposeTitle => '标题';

  @override
  String get ticketComposeContent => '详细描述';

  @override
  String get ticketComposeSubmit => '提交';

  @override
  String get ticketSubmitted => '工单已提交';

  @override
  String get ticketSubmitFailed => '提交失败，请稍后重试';

  @override
  String get ticketTypeDisabled => '该类工单暂未开放';

  @override
  String get ticketEmpty => '暂无工单';

  @override
  String get ticketStatusOpen => '待处理';

  @override
  String get ticketStatusProcessing => '处理中';

  @override
  String get ticketStatusResolved => '已处理';

  @override
  String get ticketStatusRejected => '未通过';

  @override
  String get ticketReplyLabel => '处理说明';

  @override
  String get ticketQueue => '工单队列';

  @override
  String get ticketHandleProcessing => '开始处理';

  @override
  String get ticketHandleResolved => '标记已处理';

  @override
  String get ticketHandleRejected => '驳回';

  @override
  String get ticketHandled => '已更新';

  @override
  String get ticketTarget => '相关对象';

  @override
  String get ticketPriority => '优先级';

  @override
  String get ticketPriorityLow => '低';

  @override
  String get ticketPriorityNormal => '普通';

  @override
  String get ticketPriorityHigh => '高';

  @override
  String get ticketPriorityUrgent => '紧急';

  @override
  String get ticketAssignee => '负责人';

  @override
  String get ticketUnassigned => '未指派';

  @override
  String get ticketAssignToMe => '指派给我';

  @override
  String get ticketClearAssignee => '取消指派';

  @override
  String get ticketThreadTitle => '对话记录';

  @override
  String get ticketMessageHint => '补充说明…';

  @override
  String get ticketSend => '发送';

  @override
  String get ticketMuted => '你已被禁言，暂时无法发言';

  @override
  String get ticketBanned => '账号已被封禁，无法进行该操作';

  @override
  String get ticketPendingActivation => '账号尚未激活，请先完成邮箱验证';

  @override
  String ticketUnreadReplies(int count) {
    return '$count 条未读回复';
  }

  @override
  String get ticketAttachments => '附件';

  @override
  String get ticketAddAttachment => '添加图片';

  @override
  String get ticketUploadFailed => '附件上传失败';

  @override
  String get ticketChangeStatus => '更改状态';

  @override
  String get ticketThreadEmptyTitle => '还没有回复';

  @override
  String get ticketThreadEmptyDesc => '发送一条消息，开始对话';

  @override
  String get ticketTargetPost => '帖子';

  @override
  String get ticketTargetComment => '评论';

  @override
  String get ticketTargetUser => '用户';

  @override
  String get ticketTargetForum => '版块';

  @override
  String ticketReplies(int count) {
    return '$count 条回复';
  }

  @override
  String get ticketAddFile => '添加附件';

  @override
  String get ticketMore => '更多';

  @override
  String get ticketAssignToOther => '指派给…';

  @override
  String get ticketStaffReply => '客服';

  @override
  String get ticketContentRequired => '请填写描述或至少添加一个附件';

  @override
  String get ticketTypeName => '类型';

  @override
  String get ticketUnknownUser => '未知用户';

  @override
  String get refresh => '刷新';

  @override
  String get ticketSortByPriority => '紧急度';

  @override
  String get ticketSortByTime => '时间';

  @override
  String get ticketFilter => '筛选';

  @override
  String get ticketFilterReset => '重置';

  @override
  String get ticketFilterApply => '应用';

  @override
  String get ticketCreatorFilter => '创建者（用户名或 UID）';

  @override
  String get ticketCreatorNotFound => '找不到该用户';

  @override
  String get ticketAllTickets => '全部工单';

  @override
  String get ticketAttachmentLimit => '附件数量超出上限';

  @override
  String get punishmentTitle => '处罚记录';

  @override
  String get punishmentNoticeLocked => '处罚未到期，该通知暂不可删除';

  @override
  String get punishmentCreate => '添加处罚';

  @override
  String get punishmentKindLabel => '类型';

  @override
  String get punishmentKindWarn => '警告';

  @override
  String get punishmentKindMute => '禁言';

  @override
  String get punishmentKindBan => '封禁（只读）';

  @override
  String get punishmentKindBanFull => '完全封禁';

  @override
  String get punishmentReasonLabel => '理由（必填）';

  @override
  String get punishmentReasonRequired => '请填写处罚理由';

  @override
  String get punishmentDurationLabel => '时长';

  @override
  String get punishmentDurationPermanent => '永久';

  @override
  String get punishmentRevoke => '解除处罚';

  @override
  String get punishmentActive => '生效中';

  @override
  String get punishmentInactive => '已失效';

  @override
  String get punishmentEmpty => '暂无处罚记录';

  @override
  String get punishmentCreateSuccess => '处罚已生效';

  @override
  String get punishmentCreateFailed => '操作失败';

  @override
  String get notificationFilterAll => '全部';

  @override
  String get notificationFilterImportant => '重点';

  @override
  String get notificationFilterTicket => '工单';

  @override
  String get notificationPriorityEmpty => '暂无重点通知';

  @override
  String get notificationPriorityEmptyHint => '公告、常规回复等通知可在「全部」或对应页面查看';

  @override
  String notificationPriorityMore(int count) {
    return '另有 $count 条普通通知';
  }

  @override
  String notificationSummary(int total, int unread) {
    return '共 $total 条 · 未读 $unread 条';
  }

  @override
  String get notificationEmptyDescription => '公告、处罚、好友申请等系统通知都会出现在这里';

  @override
  String get notificationViewAll => '查看全部通知';

  @override
  String get notificationNoMore => '没有更多通知了';

  @override
  String get notificationCategoryOther => '其它';

  @override
  String get notificationLockedBadge => '未到期不可删';

  @override
  String get notificationUnreadBadge => '未读';

  @override
  String get notificationFilterSystem => '系统';

  @override
  String get notificationFilterForum => '论坛';

  @override
  String get notificationFilterFriend => '好友';

  @override
  String get notificationFilterGroup => '群组';

  @override
  String get timeJustNow => '刚刚';

  @override
  String timeMinutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String get timeYesterday => '昨天';

  @override
  String timeDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get draftsEmpty => '暂无草稿';

  @override
  String get draftsEmptyHint => '编辑帖子时会自动保存到本机';

  @override
  String get draftsDelete => '删除草稿';

  @override
  String get draftsDeleteConfirm => '删除后无法恢复，确定要删除这条草稿吗？';

  @override
  String draftsUpdatedAt(String time) {
    return '更新于 $time';
  }

  @override
  String draftsAttachmentCount(int count) {
    return '$count 个附件';
  }

  @override
  String get commonFailedOperation => '操作失败，请重试';

  @override
  String get commonLoadFailed => '加载失败';

  @override
  String get commonRetryLater => '请稍后重试';

  @override
  String get commonUserNotFound => '未找到该用户';

  @override
  String get commonFileReadError => '无法读取文件';

  @override
  String get chatLoading => '加载中...';

  @override
  String get chatInputNotConnected => '未连接到聊天服务器';

  @override
  String get chatInviteAcceptFailed => '接受好友请求失败';

  @override
  String get chatInviteRejectFailed => '拒绝好友请求失败';

  @override
  String get userProfileFriendRequestHint => '打个招呼...';

  @override
  String userProfileFriendRequestSent(String username) {
    return '已向 $username 发送好友请求';
  }

  @override
  String get userProfileFriendRequestFailed => '发送好友请求失败';

  @override
  String get settingsCategoryConnection => '连接';

  @override
  String get settingsCategoryStorage => '存储';

  @override
  String get settingsLocalStorageTitle => '本地存储';

  @override
  String get settingsCallRingtoneTitle => '来电铃声';

  @override
  String get settingsCallRingtoneDesc => '来电时播放铃声。关闭后仍会显示来电通知与震动提示。';

  @override
  String get settingsNotifyWithHaptic => '通知触感反馈';

  @override
  String get settingsNotifyWithHapticDescription => '收到应用内新通知时触发触感反馈';

  @override
  String get settingsLockscreenReplyTitle => '锁屏快捷回复';

  @override
  String get settingsLockscreenReplyDesc => '锁屏状态下可直接通过通知回复消息，消息内容将在锁屏可见';

  @override
  String get settingsMediaProxy => '媒体代理';

  @override
  String get settingsMediaProxyDescription =>
      '在本机运行 HTTP 代理以缓存和流式播放媒体文件，提供更流畅的播放体验';

  @override
  String get settingsMediaProxyUnsupported => '当前平台不支持此功能';

  @override
  String get settingsForceExplicitSyncTitle => '进入聊天时强制显式同步';

  @override
  String get settingsForceExplicitSyncDesc => '打开聊天时始终显示同步指示器并拉取更新（原行为）';

  @override
  String get settingsExplicitSyncCooldownTitle => '显式同步间隔';

  @override
  String get settingsExplicitSyncCooldownDesc =>
      '距上次进入聊天触发的同步超过该时间后，下次进入将再次显示同步指示器';

  @override
  String get settingsSeconds10 => '10 秒';

  @override
  String get settingsSeconds30 => '30 秒';

  @override
  String get settingsSeconds60 => '1 分钟';

  @override
  String get settingsSeconds120 => '2 分钟';

  @override
  String get settingsSeconds300 => '5 分钟';

  @override
  String get settingsStorageUsed => '已用空间';

  @override
  String get settingsStorageFree => '可用空间';

  @override
  String get settingsStorageUnavailable => '当前平台不支持查看磁盘信息';

  @override
  String get settingsChatStorage => '聊天消息存储';

  @override
  String get settingsChatStorageDescription => '查看和管理本地缓存的聊天消息';

  @override
  String get settingsCloudFiles => '云端文件';

  @override
  String get settingsCloudFilesDescription => '管理上传到服务器的文件';

  @override
  String get settingsAppCache => '应用缓存';

  @override
  String get settingsMediaCache => '媒体代理缓存';

  @override
  String get settingsFlutterCache => 'Flutter 缓存';

  @override
  String get settingsClearAllCache => '清除全部缓存';

  @override
  String get settingsClearCache => '清除';

  @override
  String get settingsCacheCleared => '缓存已清除';

  @override
  String get settingsEnableAnimationsTitle => '界面动画';

  @override
  String get settingsEnableAnimationsDesc => '启用页面和界面动画';

  @override
  String get settingsLayoutModeTitle => '布局模式';

  @override
  String get settingsLayoutModeDesc => '选择宽屏或窄屏布局方式';

  @override
  String get settingsLayoutModeAuto => '自动';

  @override
  String get settingsLayoutModeForceWide => '强制宽屏';

  @override
  String get settingsLayoutModeForceNarrow => '强制窄屏';

  @override
  String get settingsWideThresholdTitle => '宽屏切换阈值';

  @override
  String get settingsWideThresholdDesc => '窗口宽度达到该值时切换为宽屏布局（仅自动模式生效）';

  @override
  String get settingsSplitThresholdTitle => '分栏阈值';

  @override
  String get settingsSplitThresholdDesc => '窗口宽度达到该值时，列表与详情才并排显示（仅自动模式生效）';

  @override
  String settingsWideThresholdValue(Object px) {
    return '$px px';
  }

  @override
  String get settingsSinglePageStyleTitle => '单页风格';

  @override
  String get settingsSinglePageStyleDesc => '论坛区不使用宽屏分栏，恢复整屏列表→详情的单页导航';

  @override
  String get settingsForumHideEmptyPaneTitle => '论坛展开栏为空时隐藏';

  @override
  String get settingsForumHideEmptyPaneDesc =>
      '论坛列表和论坛详情独占整屏，仅在打开帖子时分屏，退出帖子即恢复';

  @override
  String get settingsCommandPaletteTitle => '命令面板';

  @override
  String get settingsCommandPaletteDesc =>
      '桌面端用 Ctrl/Cmd+K 呼出命令面板（默认开启；关闭后无法呼出）';

  @override
  String get settingsWeakNetworkTitle => '弱网模式';

  @override
  String get settingsWeakNetworkDesc => '网络不稳定时使用定时同步';

  @override
  String get settingsSyncModeTitle => '同步模式';

  @override
  String get settingsSyncModeDesc =>
      '完整同步会离线保存全部聊天记录；仅浏览模式只同步你打开过的会话（不保证离线完整）。';

  @override
  String get settingsSyncModeFull => '完整同步';

  @override
  String get settingsSyncModeBrowsing => '仅浏览';

  @override
  String get settingsDataSavingTitle => '省流量模式';

  @override
  String get settingsDataSavingDesc => '点击后才加载媒体内容';

  @override
  String get settingsThumbnailPreviewTitle => '聊天图片使用缩略图';

  @override
  String get settingsThumbnailPreviewDesc => '气泡中加载服务端缩略图，点开后加载原图（省流量）';

  @override
  String get settingsAutoOriginalImageTitle => '小图直接看原图';

  @override
  String get settingsAutoOriginalImageDesc => '体积不超过所选上限的图片直接加载原图，不再先显示缩略图';

  @override
  String get settingsAutoOriginalOff => '关闭';

  @override
  String get settingsAutoOriginalMb1 => '1 MB';

  @override
  String get settingsAutoOriginalMb2 => '2 MB';

  @override
  String get settingsAutoOriginalMb5 => '5 MB';

  @override
  String get settingsAutoOriginalMb10 => '10 MB';

  @override
  String get settingsImageCompressionTitle => '发送前压缩图片';

  @override
  String get settingsImageCompressionDesc => '上传前在本地重新编码（最长边 1920、有损压缩），省流量与存储';

  @override
  String get settingsImageCompressionQualityTitle => '压缩质量';

  @override
  String get settingsImageCompressionQualityDesc => '数值越低文件越小，画质损失越明显';

  @override
  String get settingsIpOverrideTitle => 'IP 覆盖模式';

  @override
  String get settingsIpOverrideDesc => '连接指定 IP，同时保留原域名用于 TLS';

  @override
  String get settingsIpOverrideOff => '关闭';

  @override
  String get settingsIpOverrideMixed => '指定域名';

  @override
  String get settingsIpOverrideComplete => '全部连接';

  @override
  String get settingsIpOverrideDomainsTitle => '覆盖域名';

  @override
  String get settingsIpOverrideDomainsDesc => '每行一个域名';

  @override
  String get settingsIpOverrideEntriesTitle => '覆盖 IP';

  @override
  String get settingsIpOverrideEntriesDesc => '每行一个 IP 或 IP:端口';

  @override
  String get settingsIpOverrideNoEntry => '尚未配置覆盖 IP';

  @override
  String get settingsConnectionStatusTitle => '连接状态';

  @override
  String get settingsConnectionStatusDesc => '查看连接状态并运行自检';

  @override
  String get settingsConnectivitySelfCheckTitle => '连通性自检';

  @override
  String get settingsConnectivitySelfCheckDesc => '测试服务器和已配置的 IP 节点';

  @override
  String get settingsConnectivityFailed => '连接失败';

  @override
  String get chatSearchAllMessages => '搜索所有聊天';

  @override
  String get chatExportTitle => '导出聊天记录';

  @override
  String get chatExportJson => '导出 JSON';

  @override
  String get chatExportCsv => '导出 CSV';

  @override
  String get chatExportSuccess => '聊天记录已导出';

  @override
  String get chatExportEmpty => '暂无消息可导出';

  @override
  String get settingsResetStatsRooms => '房间数';

  @override
  String get settingsResetStatsMessages => '消息数';

  @override
  String get settingsResetStatsSize => '数据库大小';

  @override
  String get settingsDatabaseExport => '导出本地数据库';

  @override
  String get settingsDatabaseImport => '导入本地数据库';

  @override
  String get settingsDatabaseExportSuccess => '本地数据库已导出';

  @override
  String settingsDatabaseImportSuccess(int count) {
    return '已导入 $count 条消息';
  }

  @override
  String get settingsLocalDatabase => '本地数据库';

  @override
  String get settingsOpenDatabaseFolder => '打开数据库目录';

  @override
  String get settingsLocalDatabaseSize => '本地消息数据库';

  @override
  String get settingsResetLocalMessages => '重置本地消息';

  @override
  String get settingsResetLocalMessagesConfirm =>
      '将删除此客户端的所有本地缓存消息，服务器上的消息不受影响。';

  @override
  String get settingsNoLocalMessages => '暂无本地存储的消息';

  @override
  String settingsLocalMessageCount(int count, String size) {
    return '$count 条消息 · $size';
  }

  @override
  String get maxCachedRooms => '消息缓存房间数';

  @override
  String get maxCachedRoomsDesc => '内存中保留的最大聊天房间数，超出后驱逐最久未使用的记录';

  @override
  String maxCachedRoomsCount(Object count) {
    return '$count 个';
  }

  @override
  String get settingsAutoLoadStickersTitle => '自动加载贴图和表情';

  @override
  String get settingsAutoLoadStickersDesc => '自动下载并缓存贴图。关闭后需手动点击贴图才会加载。';

  @override
  String get settingsChatStickerRecentTabTitle => '聊天表情面板显示“最近使用”';

  @override
  String get settingsChatStickerRecentTabDesc =>
      '关闭后聊天中的表情面板不再显示“最近使用”栏，仅显示表情包列表。';

  @override
  String get settingsClearStickerCache => '清除贴图缓存';

  @override
  String get settingsClearStickerCacheDescription => '删除本地缓存的贴图文件。';

  @override
  String get settingsClearLocalMessages => '清除';

  @override
  String get stickerMarketTitle => '贴图';

  @override
  String get stickerSortByDate => '按时间排序';

  @override
  String get stickerSortByUsage => '按热度排序';

  @override
  String get stickerMarketTab => '贴图市场';

  @override
  String get stickerOwnedTab => '已收藏';

  @override
  String get stickerSearchHint => '搜索贴图包';

  @override
  String get stickerRemovePack => '移除贴图包';

  @override
  String get stickerAddPack => '添加贴图包';

  @override
  String get stickerMyPacks => '我的贴图包';

  @override
  String stickerCountLabel(int count) {
    return '$count 个表情';
  }

  @override
  String get stickerCreatePack => '创建贴图包';

  @override
  String get stickerPackName => '名称';

  @override
  String get stickerPackPrefix => '前缀';

  @override
  String get stickerPackDescription => '简介';

  @override
  String get stickerPackCreate => '创建';

  @override
  String get stickerAddSticker => '添加贴图';

  @override
  String get stickerSlugLabel => '代码';

  @override
  String get stickerNameLabel => '贴图名称';

  @override
  String get stickerTokenHelper => '支持中文、字母、数字、_ 和 -';

  @override
  String get stickerAdd => '添加';

  @override
  String get stickerDeletePack => '删除贴图包';

  @override
  String get stickerDeletePackConfirm => '删除这个表情包？其中的表情会一并移除。';

  @override
  String get stickerDeletePackFailed => '删除表情包失败';

  @override
  String get stickerDeleteStickerFailed => '删除表情失败';

  @override
  String get forumSearchTitle => '搜索论坛';

  @override
  String get forumSearchPostsTitle => '搜索帖子';

  @override
  String get forumSearchHint => '搜索论坛或帖子';

  @override
  String get forumSearchCurrentForumHint => '搜索当前论坛帖子';

  @override
  String get forumSearchForumsHeader => '论坛';

  @override
  String get forumSearchPostsHeader => '帖子';

  @override
  String get stickerNoPacks => '暂无已收藏贴图包';

  @override
  String get stickerRecent => '最近使用';

  @override
  String get stickerPacks => '表情包';

  @override
  String get stickerNoRecentStickers => '暂无最近使用的表情';

  @override
  String get stickerBrowseMarket => '浏览表情包市场';

  @override
  String get stickerLoadError => '加载失败，点击重试';

  @override
  String get commonUnknown => '未知';

  @override
  String get groupSearchTitle => '搜索群聊';

  @override
  String get groupSearchHint => '搜索群聊';

  @override
  String get groupSearchTooltip => '搜索群聊';

  @override
  String get groupSearchStartHint => '请开始搜索群聊';

  @override
  String get groupSearchNotFound => '未找到群聊';

  @override
  String get groupProfileTitle => '群聊详情';

  @override
  String get groupProfileIntroduction => '群聊介绍';

  @override
  String get groupProfileEnterHint => '入群提示';

  @override
  String get groupProfileGroupId => '群聊 ID';

  @override
  String get groupProfileGroupIdCopied => '群聊 ID 已复制';

  @override
  String groupProfileMembers(int count) {
    return '群成员数量：$count';
  }

  @override
  String get groupProfileRequireReview => '需要群管理员通过申请';

  @override
  String get groupProfileRequireReviewNo => '无需群管理员通过申请';

  @override
  String get groupProfileJoin => '加入群聊';

  @override
  String get groupProfileJoinSuccess => '已加入群聊';

  @override
  String get groupProfileJoinPending => '已提交入群申请，等待管理员审核';

  @override
  String get groupJoinMessageTitle => '入群申请留言';

  @override
  String get groupJoinMessageHint => '选填：向管理员说明你为什么想加入';

  @override
  String get groupInviteMessageTitle => '邀请留言';

  @override
  String get groupInviteMessageHint => '选填：给审核人的说明';

  @override
  String get groupProfileJoinFailed => '加入群聊失败';

  @override
  String get groupProfileAlreadyMember => '已在群中';

  @override
  String get groupProfileNotFound => '群聊未找到';

  @override
  String get groupProfileCreator => '群主';

  @override
  String get groupProfileInviteOnly => '仅限邀请';

  @override
  String get groupProfilePreviewSection => '消息预览';

  @override
  String get groupProfilePreviewHint => '仅展示公开消息，加入群聊后可参与聊天。';

  @override
  String get groupProfilePreviewEmpty => '暂无可预览的消息';

  @override
  String get groupProfilePreviewLoadOlder => '加载更早的消息';

  @override
  String get forwardSearchTitle => '转发';

  @override
  String get forwardSearchHint => '请搜索用户和群聊';

  @override
  String get forwardSearchNotFound => '未搜索到符合项';

  @override
  String get forwardConfirmTitle => '确认转发这条消息？';

  @override
  String forwardConfirmContent(String name) {
    return '将这条消息转发给 $name？';
  }

  @override
  String get forwardWhereTitle => '转发后到达哪里？';

  @override
  String get forwardGoToTarget => '到达转发位置的聊天框';

  @override
  String get forwardStay => '停留在原位置的聊天框';

  @override
  String get forwardSending => '正在转发...';

  @override
  String get forwardSuccess => '转发成功';

  @override
  String get forwardFailed => '转发失败';

  @override
  String get updateAvailableTitle => '发现新版本';

  @override
  String updateAvailableMessage(String currentVersion, String remoteVersion) {
    return '当前版本：$currentVersion\n最新版本：$remoteVersion\n是否立即更新？';
  }

  @override
  String get updateNow => '立即更新';

  @override
  String get updateLater => '稍后';

  @override
  String get updateDownloading => '正在下载更新...';

  @override
  String get updateChangelogTitle => '更新日志';

  @override
  String get updateChangelogViewFull => '查看完整更新日志';

  @override
  String get updateDownloadedTitle => '下载完成';

  @override
  String get updateExtractHint => '更新包已下载。请手动解压并替换应用后完成更新。';

  @override
  String get updateDmgHint => '更新包已下载并已挂载，请把应用拖到「应用程序」文件夹覆盖旧版本，然后重新打开。';

  @override
  String get updateDownloadFailedTitle => '下载失败';

  @override
  String get updateDownloadFailedMessage => '更新下载失败，请检查网络后重试。';

  @override
  String get updateDownloadStartTitle => '开始下载更新';

  @override
  String updateApkSaveHint(String apkPath) {
    return 'APK 将保存到以下位置：\n$apkPath';
  }

  @override
  String get updateManualTitle => '请手动获取更新';

  @override
  String updateManualMessage(String pageUrl) {
    return '当前平台的安装由包管理器或系统负责，应用不会自行覆盖安装文件。\n\n请到发布页获取新版本：\n$pageUrl';
  }

  @override
  String get updateOpenReleasePage => '打开发布页';

  @override
  String get updateInstalling => '正在安装更新...';

  @override
  String get updateInstallFailedTitle => '安装失败';

  @override
  String get updateInstallFailedMessage => '更新安装未能完成，请到发布页重新下载并安装。';

  @override
  String get updateLinuxInstalledTitle => '更新已安装';

  @override
  String updateLinuxInstalledMessage(String path) {
    return '新版本已安装到以下位置：\n$path\n请重新启动应用以使用新版本。';
  }

  @override
  String get updateSetupTitle => '更新设置';

  @override
  String get updateSetupHeadline => '保持最新';

  @override
  String get updateSetupIntro =>
      'TouchFish Client 可以在启动时检查是否有新版本。只会读取版本号，不会上传任何设备信息。';

  @override
  String get updateAutoCheckTitle => '自动检查更新';

  @override
  String get updateAutoCheckDescription => '每次启动读取一次最新版本号，只有确实有新版本时才提示。';

  @override
  String get updateSetupCurrentVersion => '当前版本';

  @override
  String get updateSetupFootNote => '之后可随时在「设置 - 关于」中调整，也可以在那里手动检查更新。';

  @override
  String get updateSetupContinue => '继续';

  @override
  String get updateSetupSkip => '跳过';

  @override
  String get aboutUpdateSection => '更新';

  @override
  String get aboutLatestVersion => '最新版本';

  @override
  String get aboutUpdateChecking => '检查中…';

  @override
  String get aboutUpdateUnavailable => '暂时无法获取';

  @override
  String get aboutUpdateUpToDate => '已是最新版本';

  @override
  String get aboutUpdateAvailable => '有新版本可用';

  @override
  String aboutUpdateLatestValue(String version, String status) {
    return '$version（$status）';
  }

  @override
  String get aboutUpdateChangesTitle => '本版本变动';

  @override
  String get aboutUpdateCheckNow => '检查更新';

  @override
  String get aboutUpdateCheckNowDescription => '不必等待下次启动，立即检查一次';

  @override
  String get aboutUpdateCheckFailed => '无法连接更新服务器';

  @override
  String get debugForceUpdate => '强制触发更新流程';

  @override
  String get debugForceUpdateDescription => '即使当前已是最新版本，也走一遍更新提示与下载流程';

  @override
  String get domainTrustLinkWarningTitle => '链接跳转确认';

  @override
  String get domainTrustLinkUntrustedMessage => '此链接来自未经受信任的域名，请确认链接安全后再打开。';

  @override
  String get domainTrustLinkHttpWarning =>
      '此链接使用不安全的 HTTP 协议（非 HTTPS），数据可能被窃听或篡改。';

  @override
  String get domainTrustOpenAnyway => '仍然打开';

  @override
  String get domainTrustCopyLink => '复制链接';

  @override
  String get domainTrustAddToTrustedDomains => '将该域加入信任域名';

  @override
  String get domainTrustImageBlockedTitle => '已阻止来自未经受信任域名的图片';

  @override
  String get domainTrustImageBlockedDesc => '为保护隐私，未加载来自未经受信任域名的图片。';

  @override
  String get domainTrustLoadImage => '加载图片';

  @override
  String get domainTrustInfoTitle => '域名保护说明';

  @override
  String get domainTrustInfoBody =>
      '第三方站点可能记录/泄露您的访问数据（如 IP 地址）并进行违规行为，它们不受 TouchFish 管理。\n\n即使您不主动访问链接，TouchFish Client 的自动加载仍然可能产生网络请求。\n\n为了保护您的数据安全，从 0.0.2 版本开始，TouchFish Client 不再默认加载外部图片并直接打开外部链接。\n\n如果您信任该站点，可在 设置-连接 中配置该站点为受信任的域，以允许 TouchFish Client 自动加载。\n\n如果您不需要该安全功能，可在 设置-连接 中关闭本安全防护功能。';

  @override
  String get settingsDomainTrustImageBlockTitle => '图片加载保护';

  @override
  String get settingsDomainTrustImageBlockDesc => '阻止加载来自未经受信任域名的图片';

  @override
  String get settingsDomainTrustLinkWarningTitle => '链接跳转保护';

  @override
  String get settingsDomainTrustLinkWarningDesc => '打开未经受信任域名的链接前进行警告';

  @override
  String get settingsTrustedDomainsTitle => '信任域名';

  @override
  String get settingsTrustedDomainsDesc =>
      '每行一个域名，如 example.com 或 *.example.com。当前服务器域名始终受信任。';

  @override
  String get settingsTrustedDomainsReset => '恢复默认';

  @override
  String get settingsTrustedDomainsResetConfirm =>
      '将清空自定义信任域名并恢复为内置默认名单，此前已放行的站点需要重新确认。';

  @override
  String get settingsRsaKeysTitle => 'RSA 密钥管理';

  @override
  String get settingsRsaKeysDesc => '管理已保存的服务器 RSA 公钥，查看当前服务器的密钥 SHA';

  @override
  String get rsaKeyManagement => 'RSA 密钥管理';

  @override
  String get rsaKeyManagementDescription =>
      '管理已保存的服务器 RSA 公钥与密钥 SHA。首次连接时建议保存服务器密钥，之后每次连接都会校验密钥是否一致，防止中间人攻击。';

  @override
  String get rsaCurrentServerSection => '当前服务器';

  @override
  String get rsaSavedKeysSection => '已保存的密钥';

  @override
  String get rsaUnknownServer => '未知服务器';

  @override
  String get rsaSavedKeySha => '已保存密钥 SHA';

  @override
  String get rsaViewCurrentSha => '查看当前密钥 SHA';

  @override
  String get rsaSaveCurrentKey => '保存当前密钥';

  @override
  String rsaSaveCurrentKeySuccess(String sha) {
    return '已保存当前服务器密钥。SHA: $sha';
  }

  @override
  String get rsaFetchFailed => '获取服务器 RSA 密钥失败，请检查网络连接';

  @override
  String get rsaNoSavedKeys => '尚未保存任何 RSA 密钥';

  @override
  String get rsaViewPublicKey => '查看公钥';

  @override
  String get rsaCopySha => '复制 SHA';

  @override
  String get rsaCopyPublicKey => '复制公钥';

  @override
  String get rsaDeleteKey => '删除密钥';

  @override
  String rsaDeleteKeyConfirm(String authority) {
    return '确定要删除服务器 $authority 的已保存 RSA 密钥吗？删除后将不再校验该服务器的密钥。';
  }

  @override
  String get rsaCopied => '已复制';

  @override
  String get rsaPublicKey => '公钥';

  @override
  String get rsaKeySha => '密钥 SHA';

  @override
  String get rsaSaveKey => '保存密钥';

  @override
  String get rsaDontSave => '不保存';

  @override
  String get rsaDisconnectServer => '断开服务器连接';

  @override
  String get rsaFirstConnectTitle => '这似乎是你初次连接到该服务器，是否保存 RSA 加密密钥？';

  @override
  String get rsaFirstConnectMessage => '保存后，客户端将在每次连接时校验服务器密钥是否一致，防止中间人攻击。';

  @override
  String get rsaKeyChangedTitle => '警告：服务器 RSA 加密密钥变更';

  @override
  String get rsaNewKeySha => '新的 RSA 密钥的 SHA';

  @override
  String get rsaOldKeySha => '旧的 RSA 密钥的 SHA';

  @override
  String get rsaKeyChangedMessage =>
      '请注意：MitM 攻击者可能通过篡改 RSA 密钥获取您与服务器间的通信，请向服务器管理员确认密钥变更！';

  @override
  String get rsaReplaceKey => '使用新密钥替换旧的';

  @override
  String get rsaInvalidPem => '无效的 RSA 公钥（PEM 格式）';

  @override
  String get rsaPemFieldLabel => 'RSA 公钥 (PEM)';

  @override
  String get rsaPemFieldHint => '粘贴服务器 RSA 公钥（可选）。绑定后客户端将使用该密钥加密通信，不再从服务器拉取。';

  @override
  String get loginForgotPassword => '忘记密码？';

  @override
  String get forgotPasswordTitle => '忘记密码';

  @override
  String get forgotPasswordHint => '输入注册账号时使用的邮箱，我们将发送验证码用于重置密码。';

  @override
  String get forgotPasswordEmailLabel => '注册邮箱';

  @override
  String get forgotPasswordEmailRequired => '请输入邮箱';

  @override
  String get forgotPasswordSendCode => '发送验证码';

  @override
  String get forgotPasswordResend => '重新发送';

  @override
  String get forgotPasswordCodeSent => '验证码已发送，请查收邮件';

  @override
  String get forgotPasswordCodeSendFailed => '验证码发送失败';

  @override
  String get forgotPasswordCodeLabel => '验证码';

  @override
  String get forgotPasswordCodeRequired => '请输入验证码';

  @override
  String get forgotPasswordSubmit => '重置密码';

  @override
  String get forgotPasswordSuccess => '密码重置成功';

  @override
  String get forgotPasswordFailed => '密码重置失败，请检查验证码或邮箱';

  @override
  String get changePasswordTitle => '修改密码';

  @override
  String get changePasswordOldPwd => '当前密码';

  @override
  String get changePasswordOldPwdRequired => '请输入当前密码';

  @override
  String get changePasswordNewPwd => '新密码';

  @override
  String get changePasswordNewPwdRequired => '请输入新密码';

  @override
  String get changePasswordConfirmPwd => '确认新密码';

  @override
  String get changePasswordConfirmPwdRequired => '请再次输入新密码';

  @override
  String get changePasswordMismatch => '两次输入的密码不一致';

  @override
  String get changePasswordSubmit => '修改密码';

  @override
  String get changePasswordSuccess => '密码修改成功';

  @override
  String get changePasswordFailed => '密码修改失败，请检查当前密码';

  @override
  String get groupIntroductionLabel => '群聊介绍';

  @override
  String get groupIntroductionHelp => '显示在群资料页面';

  @override
  String get groupIntroductionUpdated => '群聊介绍已更新';

  @override
  String get forumRemoveMemberFailed => '移除成员失败';

  @override
  String get forumMemberRoleFailed => '角色设置失败';

  @override
  String get fileCacheTitle => '文件缓存（离线可用）';

  @override
  String fileCacheCountSummary(String size, int count) {
    return '$size · $count 个文件';
  }

  @override
  String get fileCacheSettingsTitle => '文件缓存设置';

  @override
  String get fileCacheLimitTitle => '缓存大小限制';

  @override
  String get fileCacheUnlimited => '无限制';

  @override
  String get fileCacheDescription => '文件缓存用于离线查看图片、视频等文件，可设置大小上限，也可关闭限制。';

  @override
  String get fileCacheLimitDialogTitle => '设置缓存大小限制';

  @override
  String get fileCacheLimitFieldLabel => '缓存大小 (MB)';

  @override
  String get fileCacheLimitFieldHint => '输入 0 表示无限制';

  @override
  String get fileSaveToLocal => '保存到本地';

  @override
  String get fileSaveToLocalDescription => '保存到下载文件夹，不受缓存清理影响';

  @override
  String get callCalling => '正在呼叫…';

  @override
  String get callStartVideo => '视频通话';

  @override
  String get callConnecting => '正在连接…';

  @override
  String get callIncoming => '来电 · 视频通话';

  @override
  String get callNotificationTitle => '来电';

  @override
  String callNotificationBody(String name) {
    return '$name 正在呼叫你';
  }

  @override
  String get callInviteTitle => '视频通话来电';

  @override
  String get callInviteSubtitle => '邀请你进行视频通话';

  @override
  String get callIgnore => '忽略';

  @override
  String get callWaitingForPeer => '正在等待对方…';

  @override
  String get callAccept => '接听';

  @override
  String get callDecline => '拒绝';

  @override
  String get callMute => '静音';

  @override
  String get callUnmute => '取消静音';

  @override
  String get callCameraOff => '关闭摄像头';

  @override
  String get callCameraOn => '打开摄像头';

  @override
  String get callHangup => '挂断';

  @override
  String get callClose => '关闭';

  @override
  String get callNoActiveCall => '当前没有通话';

  @override
  String get callEnded => '通话已结束';

  @override
  String get callPeerOffline => '对方离线';

  @override
  String get callPeerBusy => '对方正在通话中';

  @override
  String get callPeerDeclined => '对方拒绝了通话';

  @override
  String get callNoAnswer => '对方无应答';

  @override
  String get callNotFriends => '你们还不是好友，无法通话';

  @override
  String get callServerLimited => '请求过于频繁，请稍后再试';

  @override
  String get callInvalidRequest => '通话请求不合法';

  @override
  String get callConnectFailed => '连接不上，请检查网络后重试';

  @override
  String get callMediaUnavailable => '摄像头或麦克风不可用';

  @override
  String get callCancelled => '通话已取消';

  @override
  String get callEndError => '通话出现异常';

  @override
  String get callSwitchCamera => '切换摄像头';

  @override
  String get callCameraListFailed => '无法获取摄像头列表';

  @override
  String get callCameraSwitchFailed => '切换摄像头失败';

  @override
  String get callCameraBusy => '该摄像头不可用（可能正被其它程序占用），已保留原来的画面';

  @override
  String get callCameraNoChannel => '本次通话没有建立视频通道（开始时摄像头不可用），请挂断后重新拨打';

  @override
  String get callNoAvailableCameras => '没有可用的摄像头';

  @override
  String callCameraLabel(int index) {
    return '摄像头 $index';
  }

  @override
  String get settingsAllowMultiInstanceTitle => '允许多开实例';

  @override
  String get settingsAllowMultiInstanceDesc =>
      '允许同时运行多个客户端实例。同一服务器的同一账号仍只允许一个实例登录。需重启应用后生效。';

  @override
  String get settingsCallFullScreenTitle => '桌面端用整页通话界面';

  @override
  String get settingsCallFullScreenDesc =>
      '关闭时通话在主窗口内的浮动面板里进行（可拖动、可缩放，聊天照用）；开启后回到占满窗口的整页通话页。';

  @override
  String get loginErrorDuplicateInstance => '该账号已在另一实例中登录此服务器。';

  @override
  String get sessionRestoreDuplicateMessage => '该账号已在另一实例中登录此服务器，本实例未恢复已保存的会话。';

  @override
  String get errorCodeAuthTokenExpired => '登录会话已过期';

  @override
  String get errorCodeAuthFailed => '身份验证失败';

  @override
  String get errorCodeAuthTokenLimitReached => '已达到活跃会话数量上限';

  @override
  String get errorCodeAuthNotAuthenticated => '需要身份验证';

  @override
  String get errorCodePermissionDenied => '你没有执行此操作的权限';

  @override
  String get errorCodeValidationInvalidRequest => '请求参数无效';

  @override
  String get errorCodeResourceNotFound => '请求的资源不存在';

  @override
  String get errorCodeResourceUserNotFound => '用户不存在';

  @override
  String get errorCodeResourceUnavailable => '资源暂时不可用';

  @override
  String get errorCodeAuthCannotRevokeCurrent => '不能注销当前会话令牌';

  @override
  String get errorCodePermissionNotFriends => '双方不是好友';

  @override
  String get errorCodePermissionNotGroupMember => '用户不是该群组成员';

  @override
  String get errorCodeResourceGroupNotFound => '群组不存在';

  @override
  String get errorCodeResourceUserBanned => '用户账号已被封禁';

  @override
  String get errorCodeValidationInvalidUid => '用户 ID 无效';

  @override
  String get errorCodeValidationInvalidFilename => '文件名无效';

  @override
  String get errorCodeValidationExtensionNotAllowed => '不允许使用此文件扩展名';

  @override
  String get errorCodeValidationInvalidFileHash => '文件哈希无效';

  @override
  String get errorCodeValidationInvalidChunkParameters => '分块参数无效';

  @override
  String get errorCodeValidationInvalidBase64 => 'Base64 数据无效';

  @override
  String get errorCodeValidationInvalidTarget => '消息目标无效';

  @override
  String get errorCodeValidationInvalidQuote => '引用的消息无效';

  @override
  String get errorCodeValidationInvalidCallId => '通话 ID 无效';

  @override
  String get errorCodeValidationMessageTooLong => '消息过长';

  @override
  String get errorCodeValidationRequestMessageTooLong => '申请留言过长';

  @override
  String get errorCodeValidationMissingParameter => '缺少必要参数';

  @override
  String get errorCodeFileNotOwned => '你不拥有此文件';

  @override
  String get errorCodeFileUnavailable => '文件不可用';

  @override
  String get errorCodeFileTooLarge => '文件超过大小限制';

  @override
  String get errorCodeFileChunkTooLarge => '文件分块超过大小限制';

  @override
  String get errorCodeFileStorageQuotaExceeded => '存储空间已超出配额';

  @override
  String get errorCodeFileTooManyUploads => '同时进行的上传过多';

  @override
  String get errorCodeFileDecodeFailed => '文件数据解码失败';

  @override
  String get errorCodeFileMissingFileId => '缺少 file_id';

  @override
  String get errorCodeFileInvalidFileId => '文件 ID 无效';

  @override
  String get errorCodeFileChunkTotalMismatch => '分块总数与上传记录不一致';

  @override
  String get errorCodeFileMissingChunk => '缺少一个或多个文件分块';

  @override
  String get errorCodeFileWriteFailed => '文件写入失败';

  @override
  String get errorCodeFileDirectoryCreationFailed => '无法创建上传目录';

  @override
  String get errorCodeFileChunkInfoFailed => '无法记录分块信息';

  @override
  String get errorCodeFileChunkReadFailed => '无法读取分块信息';

  @override
  String get errorCodeFileHashVerificationFailed => '文件哈希校验失败';

  @override
  String get errorCodeFileFinalizationFailed => '文件上传收尾失败';

  @override
  String get errorCodeFileReferenceFailed => '无法创建文件引用';

  @override
  String get errorCodeFileUploadFailed => '文件上传失败';

  @override
  String get errorCodeStickerUnsupportedType => '不支持此表情包类型';

  @override
  String get errorCodeStickerTooLarge => '表情包超过大小限制';

  @override
  String get errorCodeStickerQuotaExceeded => '表情包存储空间已超出配额';

  @override
  String get errorCodeMessageClientMidConflict => '消息客户端 ID 冲突';

  @override
  String get errorCodeMessageAlreadyRecalled => '消息已经撤回';

  @override
  String get errorCodeRateLimited => '请求过于频繁';

  @override
  String get errorCodeConflict => '资源冲突';

  @override
  String get errorCodeServerError => '服务器内部错误';

  @override
  String get timeAgoJustNow => '刚刚';

  @override
  String timeAgoMinutes(int minutes) {
    return '$minutes分钟前';
  }

  @override
  String timeAgoHours(int hours) {
    return '$hours小时前';
  }

  @override
  String timeAgoDays(int days) {
    return '$days天前';
  }

  @override
  String timeAgoWeeks(int weeks) {
    return '$weeks周前';
  }

  @override
  String timeAgoMonths(int months) {
    return '$months个月前';
  }

  @override
  String timeAgoYears(int years) {
    return '$years年前';
  }

  @override
  String get suspiciousLoginTitle => '检测到可疑登录';

  @override
  String get suspiciousLoginMessage => '您的账号出现了异常登录活动，如果不是您本人操作，请立即检查登录设备。';

  @override
  String get suspiciousLoginDevice => '设备';

  @override
  String get suspiciousLoginLocation => '位置';

  @override
  String get suspiciousLoginTime => '时间';

  @override
  String get suspiciousLoginDismiss => '知道了';

  @override
  String get suspiciousLoginReviewSessions => '查看登录设备';

  @override
  String get searchTitle => '搜索';

  @override
  String get searchTabUsers => '用户';

  @override
  String get searchTabGroups => '群组';

  @override
  String get searchTabMessages => '消息';

  @override
  String get searchHint => '搜索用户、群组或消息（可输入 U123 / G123 精确查找）';

  @override
  String searchUsersTruncated(int count) {
    return '仅显示前 $count 条匹配，输入更精确的关键词可缩小范围';
  }

  @override
  String get searchStartHint => '输入关键词开始搜索';

  @override
  String get searchNoResults => '没有找到结果';

  @override
  String get searchInProgress => '正在搜索…';

  @override
  String searchMinLengthHint(int count) {
    return '至少输入 $count 个字符';
  }

  @override
  String get searchGroupJoinDirect => '可直接加入';

  @override
  String get searchGroupNeedReview => '需审核';

  @override
  String get searchGroupInviteOnly => '仅邀请';

  @override
  String searchGroupMemberCount(int count) {
    return '$count 位成员';
  }

  @override
  String get errorCodeValidationSearchKeywordTooShort => '搜索关键词过短';

  @override
  String get errorCodeFeatureDisabledPrivateChat => '本服务器已关闭私聊';

  @override
  String get errorCodeFeatureDisabledGroupChat => '本服务器已关闭群聊';

  @override
  String get errorCodeFeatureDisabledGroupCreate => '本服务器已关闭创建群聊';

  @override
  String get errorCodeFeatureDisabledFriendRequest => '本服务器已关闭好友申请';

  @override
  String get errorCodeFeatureDisabledForum => '本服务器已关闭论坛';

  @override
  String get errorCodeFeatureDisabledSticker => '本服务器已关闭贴图';

  @override
  String get errorCodeFeatureDisabledAnnouncement => '本服务器已关闭公告';

  @override
  String get errorCodeFeatureDisabled => '本服务器已关闭该功能';

  @override
  String get listNoMore => '没有更多了';

  @override
  String get chatListEmpty => '还没有会话';

  @override
  String get contactListEmpty => '还没有联系人';

  @override
  String get forumMembersEmpty => '还没有成员';

  @override
  String get messageRetrySend => '发送失败，点击重发';

  @override
  String get commandPaletteHint => '搜索会话、页面和操作';

  @override
  String get commandPaletteEmpty => '没有匹配结果';

  @override
  String get adminServerFieldAllowRegister => '允许自助注册';

  @override
  String get adminServerFieldExternalAuthUrl => '外部登录平台地址';

  @override
  String get adminServerFieldPlatformAuthEnabled => '启用平台专用端点';

  @override
  String get adminServerFieldPlatformAuthIssuer => '平台 issuer';

  @override
  String get adminServerFieldPlatformAuthAllowIps => '平台调用白名单';

  @override
  String get adminServerFieldPlatformAuthSharedToken => '平台共享令牌';

  @override
  String get adminServerExternalAuthUrlDescription =>
      '填写 TouchFish Auth 地址，如 https://auth.example.com；留空表示不启用外部登录';

  @override
  String get adminServerPlatformAuthDescription =>
      '开启后 /auth/platform/* 只允许白名单地址调用；经反向代理时务必同时设置共享令牌';

  @override
  String get adminServerAllowRegisterDescription =>
      '关闭后外部登录平台与客户端都无法注册新账号；已存在的账号不受影响';

  @override
  String get adminServerPlatformAuthTokenConfigured => '已配置，留空表示不修改';

  @override
  String get adminServerPlatformAuthTokenEmpty => '尚未配置';

  @override
  String get adminServerPlatformAuthTokenClear => '清除已配置的令牌';

  @override
  String get loginExternalAuth => '使用 TouchFish Auth 登录';

  @override
  String get adminServerPlatformAuthIssuerDescription =>
      '只用于校验平台令牌里的 iss，须与认证平台的 AUTH_ISSUER 完全一致；客户端登录入口请填上面的「外部登录平台地址」';

  @override
  String get loginErrorExternalNotLinked =>
      '该平台账号尚未绑定到 TouchFish 账号，且服务器未开启自动创建';

  @override
  String get loginErrorExternalTokenInvalid =>
      '平台签发的登录凭证无效：请确认服务器已信任该认证平台（jwt_external_issuers）';

  @override
  String get loginErrorTicketExchange => '临时票据换取登录凭证失败，请重试';

  @override
  String get loginOr => '或';

  @override
  String get permissionBatteryTitle => '需要关闭电池优化';

  @override
  String get permissionBatteryMessage =>
      '为保证可持续接收消息，TouchFish Client 需要关闭电池优化。';

  @override
  String get permissionBatteryDontAskAgain => '不再提示';

  @override
  String get permissionBatteryGranted => '电池优化已关闭，后台消息可正常接收。';

  @override
  String get permissionBatteryStillOn =>
      '仍未关闭电池优化，部分系统可能延迟或中断后台消息；可稍后在「设置 - 关于」中重试。';

  @override
  String get permissionGuideTitle => '权限申请';

  @override
  String get permissionGuideIntro =>
      'TouchFish Client 只会在你确认后申请下列权限。每项都注明了用途，你可以只开启需要的部分，之后随时能在「设置 - 关于」中调整。';

  @override
  String get permissionGuideConfirm => '确认并申请';

  @override
  String get permissionGuideSkip => '跳过';

  @override
  String get permissionStatusTitle => '权限状态';

  @override
  String get permissionStatusDesc => '查看当前设备上各项权限的授权状态，点击可前往申请或打开系统设置。';

  @override
  String get permissionStatusGranted => '已授权';

  @override
  String get permissionStatusDenied => '未授权';

  @override
  String get permissionStatusPermanentlyDenied => '已拒绝，需在系统设置中开启';

  @override
  String get permissionStatusRestricted => '受系统限制';

  @override
  String get permissionStatusNotApplicable => '当前平台不支持';

  @override
  String get permissionStatusUnknown => '未知';

  @override
  String get permissionStatusActionGrant => '申请';

  @override
  String get permissionStatusActionSettings => '系统设置';

  @override
  String get permissionNameNotification => '通知';

  @override
  String get permissionReasonNotification => '接收新消息提醒；未授权时仅显示应用内横幅。';

  @override
  String get permissionNameBattery => '电池优化';

  @override
  String get permissionReasonBattery => '保持后台连接，及时收到消息。';

  @override
  String get permissionNameCamera => '相机';

  @override
  String get permissionReasonCamera => '拍摄头像、发送照片与扫描二维码。';

  @override
  String get permissionNameMicrophone => '麦克风';

  @override
  String get permissionReasonMicrophone => '录制语音消息与语音通话。';

  @override
  String get permissionOnDemand => '使用时申请';

  @override
  String get permissionRequestFailed => '权限申请未完成';

  @override
  String get externalAuthChannelTitle => '选择登录方式';

  @override
  String get externalAuthChannelInApp => '应用内浏览器';

  @override
  String get externalAuthChannelInAppHint => '不离开本应用即可完成登录';

  @override
  String get externalAuthChannelBrowser => '系统浏览器';

  @override
  String get externalAuthChannelBrowserHint =>
      '复用浏览器里已登录的账号；Google 等平台会阻止应用内登录';

  @override
  String get externalAuthChannelBrowserUnsupported => '当前授权服务器不支持自动回传';

  @override
  String get externalAuthManualChannel => '手动输入票据';

  @override
  String get externalAuthManualChannelHint => '自动回传失败时的兜底：把授权页上的一次性票据复制回来';

  @override
  String get externalAuthManualTitle => '手动输入票据';

  @override
  String get externalAuthManualHint => '在授权页面复制一次性票据，粘贴到这里完成登录。';

  @override
  String get externalAuthManualHintWithOpen =>
      '先点下面的「打开授权页」完成登录，页面会显示一次性票据（授权 Token）；复制后粘贴到下方输入框即可完成登录。';

  @override
  String get externalAuthManualFieldLabel => '一次性票据（授权 Token）';

  @override
  String get externalAuthManualPaste => '从剪贴板粘贴';

  @override
  String get externalAuthManualOpenPage => '打开授权页';

  @override
  String get externalAuthManualOpenFailed => '没能打开授权页，请允许本站显示弹窗后重试';

  @override
  String get externalAuthManualClipboardEmpty => '剪贴板里没有可用的票据';

  @override
  String get externalAuthManualConfirm => '继续登录';

  @override
  String get externalAuthAutoReturnFailed => '没有收到自动回传，可改用「手动输入票据」继续登录';

  @override
  String get externalAuthWaitingBrowser => '正在等待浏览器把票据送回…';

  @override
  String get externalAuthCancelWait => '取消等待';

  @override
  String get externalAuthWaitingInBrowser => '请在新标签页完成授权，然后在客户端继续';

  @override
  String get externalAuthOpenFailed => '无法打开授权页面';

  @override
  String externalAuthBlockedScheme(String target) {
    return '已拦截非 Web 协议跳转：$target';
  }

  @override
  String get labelColon => '：';

  @override
  String get groupJoinRequestApproved => '已同意该入群申请';

  @override
  String get groupJoinRequestRejected => '已拒绝该入群申请';

  @override
  String get groupJoinRequestAlreadyHandled => '该入群申请已被其他管理员处理';

  @override
  String get groupJoinRequestExpired => '该入群申请已失效';

  @override
  String get groupJoinRequestForbidden => '你没有权限处理该入群申请';

  @override
  String get groupJoinRequestFailed => '处理入群申请失败，请稍后重试';

  @override
  String get forwardMessageLabel => '转发消息';

  @override
  String forwardedFrom(String name) {
    return '转发自 $name';
  }

  @override
  String get forwardCompositeMessage => '合并转发消息';

  @override
  String get forwardUnavailable => '转发内容不可用';

  @override
  String get adminFeatureForward => '转发消息';

  @override
  String get adminFeatureForwardDescription => '允许单条转发与合并转发消息。';

  @override
  String get networkErrorUnreachable => '无法连接服务器，请检查服务器地址或网络连接';

  @override
  String get networkErrorTimeout => '连接服务器超时，请检查网络后重试';

  @override
  String get networkErrorInvalidResponse => '服务器返回了无法解析的数据';

  @override
  String get fileDownloadServerUnreachable => '无法连接文件服务器，请检查服务器地址或网络连接';

  @override
  String get fileDownloadTimeout => '文件下载超时，请检查网络后重试';

  @override
  String get fileDownloadNotFound => '文件不存在或已被清理';

  @override
  String get fileDownloadForbidden => '没有权限下载该文件';

  @override
  String fileDownloadHttpError(int status) {
    return '文件下载失败（HTTP $status）';
  }

  @override
  String get fileDownloadWriteFailed => '文件保存失败，请检查磁盘空间或写入权限';

  @override
  String get fileDownloadInvalidUrl => '下载地址无效';

  @override
  String get messageUnsupported => '当前版本不支持该类型消息，请尝试升级版本';

  @override
  String get messageUnsupportedViewRaw => '查看原始消息体';

  @override
  String get messageUnsupportedHideRaw => '收起原始消息体';
}
