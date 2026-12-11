import 'dart:convert';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/services.dart';

/// 通话窗口通道名。
///
/// 主引擎与通话窗口引擎用 `bidirectional` 模式配对：两边各注册一次，
/// 只能互相对调（第三方引擎进不来）。
const String callWindowChannelName = 'touchfish/call_window';

/// 通话窗口的业务标识，写在 `WindowConfiguration.arguments` 里。
const String callWindowBusinessId = 'call';

/// 独立通话窗口的启动参数。
class CallWindowArguments {
  const CallWindowArguments({
    required this.locale,
    required this.seedColor,
    required this.darkMode,
    this.fontFamily,
  });

  /// 语言代码（`en` / `zh`）；文言用中文兜底。
  final String locale;

  /// 主题种子色（ARGB）
  final int seedColor;

  final bool darkMode;

  final String? fontFamily;

  String encode() => jsonEncode({
    'businessId': callWindowBusinessId,
    'locale': locale,
    'seedColor': seedColor,
    'darkMode': darkMode,
    if (fontFamily != null) 'fontFamily': fontFamily,
  });

  /// 解析窗口参数；不是通话窗口（或参数是垃圾）时返回 null。
  ///
  /// 复用一个已经存在的窗口、以及子引擎判断"我是谁"都靠它。
  static CallWindowArguments? tryParse(String arguments) {
    if (arguments.isEmpty) return null;
    try {
      final json = jsonDecode(arguments);
      if (json is! Map || json['businessId'] != callWindowBusinessId) {
        return null;
      }
      return CallWindowArguments.fromJson(json.cast<String, dynamic>());
    } catch (_) {
      return null;
    }
  }

  /// 是否是通话窗口的参数（复用一个已经存在的窗口时用）。
  static bool matches(String arguments) => tryParse(arguments) != null;

  static CallWindowArguments fromJson(Map<String, dynamic> json) {
    return CallWindowArguments(
      locale: json['locale'] as String? ?? 'zh',
      seedColor: (json['seedColor'] as num?)?.toInt() ?? 0xFF4A7BF7,
      darkMode: json['darkMode'] as bool? ?? true,
      fontFamily: json['fontFamily'] as String?,
    );
  }
}

/// 主引擎 ↔ 通话窗口的消息通道。
///
/// 抽成接口是为了让单元测试能在没有第二个 Flutter 引擎的情况下验证整套协议。
abstract interface class CallWindowChannel {
  Future<T?> invoke<T>(String method, [Object? arguments]);

  Future<void> setMethodCallHandler(
    Future<Object?> Function(MethodCall call)? handler,
  );
}

/// 基于 `desktop_multi_window` 的真实实现。
class DesktopCallWindowChannel implements CallWindowChannel {
  const DesktopCallWindowChannel();

  static const WindowMethodChannel _channel = WindowMethodChannel(
    callWindowChannelName,
    mode: ChannelMode.bidirectional,
  );

  @override
  Future<T?> invoke<T>(String method, [Object? arguments]) =>
      _channel.invokeMethod<T>(method, arguments);

  @override
  Future<void> setMethodCallHandler(
    Future<Object?> Function(MethodCall call)? handler,
  ) => _channel.setMethodCallHandler(handler);
}
