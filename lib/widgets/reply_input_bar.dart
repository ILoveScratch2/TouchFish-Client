import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'mention_text_field.dart';
import 'ui/glass_surface.dart';

/// 通用底部回复栏
/// 
class ReplyInputBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final VoidCallback onSend;
  final List<MentionUser> mentionUsers;

  /// 左动作按钮
  final List<Widget> leadingActions;

  /// 右动作按钮
  final List<Widget> trailingActions;

  /// 发送中
  final bool sending;

  /// 允许发送
  final bool Function()? canSend;

  final int minLines;
  final int maxLines;
  final String? sendTooltip;

  const ReplyInputBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onSend,
    this.mentionUsers = const [],
    this.leadingActions = const [],
    this.trailingActions = const [],
    this.sending = false,
    this.canSend,
    this.minLines = 1,
    this.maxLines = 5,
    this.sendTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.all(TFSpace.lg),
      decoration: BoxDecoration(
        borderRadius: TFRadius.capsuleRadius,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TFGlassSurface(
        borderRadius: TFRadius.capsuleRadius,
        blurSigma: 20,
        tintAlpha: 0.78,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ...leadingActions,
              Expanded(
                child: MentionTextField(
                  controller: controller,
                  mentionUsers: mentionUsers,
                  maxLines: maxLines,
                  minLines: minLines,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: hintText,
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              ...trailingActions,
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final hasText = value.text.trim().isNotEmpty;
                  final active = hasText || (canSend?.call() ?? false);
                  if (sending) {
                    return IconButton(
                      icon: const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      onPressed: null,
                    );
                  }
                  return IconButton(
                    icon: const Icon(Icons.send),
                    color: active
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.38),
                    tooltip: active ? (sendTooltip ?? l10n.ticketSend) : null,
                    onPressed: active ? onSend : null,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
