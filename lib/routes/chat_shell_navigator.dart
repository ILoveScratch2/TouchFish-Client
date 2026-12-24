import 'package:flutter/widgets.dart';

/// 聊天分栏右侧内层导航器
final GlobalKey<NavigatorState> chatShellNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'chatShellNavigator',
);

/// 收起聊天双栏右侧
void dismissChatShellOverlays() {
  final navigator = chatShellNavigatorKey.currentState;
  if (navigator == null) return;
  navigator.popUntil((route) => route.settings is Page);
}
