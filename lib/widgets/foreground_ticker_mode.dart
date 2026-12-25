import 'package:flutter/widgets.dart';

import '../services/app_foreground_service.dart';

/// 应用不在前台
class ForegroundTickerMode extends StatelessWidget {
  final Widget child;

  const ForegroundTickerMode({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final service = AppForegroundService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) =>
          TickerMode(enabled: service.isForeground, child: child),
    );
  }
}
