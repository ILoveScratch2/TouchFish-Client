import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/message_model.dart';
import '../services/api/tf_api_client.dart';
import '../services/auth_state.dart';
import '../services/chat_data_service.dart';
import '../services/snackbar_service.dart';
import '../widgets/forward_target_list.dart';
import '../widgets/ui/loading_indicator.dart';

/// 转发选择屏幕。
///
/// 默认展示所有好友和群聊；输入关键字后回车过滤（子串匹配，不调用 API）。
/// 点击某个目标后依次弹出"是否确认转发"、"转发后到达哪里"两个对话框，
/// 确认后通过 REST API 以 `forwarded` 参数发送原消息。
class ForwardScreen extends StatefulWidget {
  final ChatMessage message;

  const ForwardScreen({super.key, required this.message});

  @override
  State<ForwardScreen> createState() => _ForwardScreenState();
}

class _ForwardScreenState extends State<ForwardScreen> {
  final TextEditingController _controller = TextEditingController();
  String _keyword = '';
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<ForwardTarget> get _allTargets => buildForwardTargets();

  List<ForwardTarget> get _filteredTargets {
    final keyword = _keyword.trim().toLowerCase();
    if (keyword.isEmpty) return _allTargets;
    return _allTargets
        .where(
          (target) =>
              target.name.toLowerCase().contains(keyword) ||
              target.roomId.toLowerCase().contains(keyword),
        )
        .toList();
  }

  void _onSubmitted(String _) {
    setState(() => _keyword = _controller.text);
  }

  Future<void> _onTargetTap(ForwardTarget target) async {
    final l10n = AppLocalizations.of(context)!;
    if (_sending) return;

    // 第一个确认框：是否确认转发
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.forwardConfirmTitle),
        content: Text(l10n.forwardConfirmContent(target.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // 执行转发
    final success = await _performForward(target);
    if (!success || !mounted) return;

    // 若转发成功，再询问"转发后到达哪里"
    final goToTarget = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.forwardWhereTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.forwardStay),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.forwardGoToTarget),
          ),
        ],
      ),
    );
    if (goToTarget == null || !mounted) return;

    // 关闭本屏幕
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    if (goToTarget) {
      // 到达转发位置的聊天框
      context.push('/chat/${target.roomId}');
    }
    // 否则停留原位（不做任何跳转）
  }

  Future<bool> _performForward(ForwardTarget target) async {
    final l10n = AppLocalizations.of(context)!;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    final mid = widget.message.mid;
    if (uid == null || password == null || mid == null) return false;

    setState(() => _sending = true);
    try {
      final clientMid = 'c${DateTime.now().microsecondsSinceEpoch}';
      final result = await TfApiClient.instance.forwardMessage(
        uid,
        password,
        recipient: target.roomId,
        mid: mid,
        clientMid: clientMid,
      );
      if (!mounted) return false;
      if (result != null && result['mid'] != null) {
        final rawMessage = result['message'];
        if (rawMessage is Map) {
          var sent = ChatMessage.fromMessageRecord(
            Map<String, dynamic>.from(rawMessage),
            uid,
          );
          sent = sent.copyWith(
            clientMid: clientMid,
            isMe: true,
            status: MessageStatus.sent,
          );
          ChatDataService.instance.addSentMessage(target.roomId, sent);
        }
        TouchFishSnackbarService.instance.show(l10n.forwardSuccess);
        return true;
      }
      if (mounted) {
        TouchFishSnackbarService.instance.show(l10n.forwardFailed);
      }
      return false;
    } catch (_) {
      if (mounted) {
        TouchFishSnackbarService.instance.show(l10n.forwardFailed);
      }
      return false;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final targets = _filteredTargets;
    final hasSearched = _keyword.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: l10n.cancel,
        ),
        title: Text(l10n.forwardSearchTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: _onSubmitted,
              onChanged: (_) {
                // 输入过程中立即实时过滤
                setState(() => _keyword = _controller.text);
              },
              decoration: InputDecoration(
                hintText: l10n.forwardSearchHint,
                hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: _sending
                ? const LoadingIndicator()
                : targets.isEmpty
                ? _buildEmptyState(context, l10n, colorScheme, hasSearched)
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: targets.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 76),
                    itemBuilder: (context, index) {
                      final target = targets[index];
                      return _buildTargetTile(context, target);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme colorScheme,
    bool hasSearched,
  ) {
    if (!hasSearched) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_alt, size: 96, color: colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              l10n.forwardSearchHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }
    // 搜索无结果：大的放大镜
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search, size: 128, color: colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text(
            l10n.forwardSearchNotFound,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetTile(BuildContext context, ForwardTarget target) {
    return ForwardTargetTile(
      target: target,
      onTap: () => unawaited(_onTargetTap(target)),
    );
  }
}
