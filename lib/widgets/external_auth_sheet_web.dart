import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

/// hosted 授权页的回传结果（与 native 版保持同名同结构）。
class ExternalAuthResult {
  const ExternalAuthResult({required this.ticket, this.state});

  final String ticket;
  final String? state;
}

/// Web 端的降级实现
class ExternalAuthSheet {
  static Future<ExternalAuthResult?> show(
    BuildContext context,
    Uri uri, {
    String title = 'TouchFish Auth',
    List<String> allowedHosts = const [],
    bool allowManualEntry = false,
  }) async {
    // title / allowedHosts 只对 native 的 WebView
    final launched = await launchUrl(uri, webOnlyWindowName: '_blank');
    if (!context.mounted) return null;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          launched
              ? l10n.externalAuthWaitingInBrowser
              : l10n.externalAuthOpenFailed,
        ),
      ),
    );
    return null;
  }
}
