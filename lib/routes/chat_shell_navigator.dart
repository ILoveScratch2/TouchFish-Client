import 'package:flutter/widgets.dart';

/// 聊天分支外层 Navigator
/// StatefulShellBranch
final GlobalKey<NavigatorState> chatBranchNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'chatBranchNavigator');

/// 聊天分栏右侧内层导航
/// ShellRoute
final GlobalKey<NavigatorState> chatShellNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'chatShellNavigator',
);

/// 论坛分支外层 Navigator
/// StatefulShellBranch。
final GlobalKey<NavigatorState> forumBranchNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'forumBranchNavigator');

/// 论坛分栏右侧内层导航器
/// ShellRoute
final GlobalKey<NavigatorState> forumShellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'forumShellNavigator');

/// 收起
void dismissOverlayRoutesOn(GlobalKey<NavigatorState> key) {
  final navigator = key.currentState;
  if (navigator == null) return;
  navigator.popUntil((route) => route.settings is Page);
}

/// 收起聊天双栏二级页面
void dismissChatShellOverlays() {
  dismissOverlayRoutesOn(chatShellNavigatorKey);
}

/// 切换底部/侧边导航分支
void dismissSectionOverlays() {
  dismissOverlayRoutesOn(chatBranchNavigatorKey);
  dismissChatShellOverlays();
  dismissOverlayRoutesOn(forumBranchNavigatorKey);
  dismissOverlayRoutesOn(forumShellNavigatorKey);
}
