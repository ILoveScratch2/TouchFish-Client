import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/app_localizations.dart';
import '../models/message_model.dart';
import '../services/api/tf_api_client.dart';
import '../services/auth_state.dart';
import '../services/chat_data_service.dart';
import '../services/snackbar_service.dart';
import '../theme/tokens.dart';
import '../utils/message_text.dart';
import '../utils/talker.dart';
import '../widgets/optimized_image.dart';
import '../widgets/ui/empty_state.dart';
import '../widgets/ui/error_state.dart';
import '../widgets/ui/loading_indicator.dart';
import '../widgets/ui/refreshable.dart';

/// 群精华消息列表页
class GroupEssenceScreen extends StatefulWidget {
  final int gid;
  final String groupName;

  const GroupEssenceScreen({
    super.key,
    required this.gid,
    required this.groupName,
  });

  @override
  State<GroupEssenceScreen> createState() => _GroupEssenceScreenState();
}

class _GroupEssenceScreenState extends State<GroupEssenceScreen> {
  /// 已按 mid 降序排好
  List<int> _sortedMids = const [];
  final Map<int, ChatMessage?> _messages = {};
  bool _isLoading = true;
  bool _isAdmin = false;
  bool _loadFailed = false;

  int get _uid => AuthState.instance.uid ?? 0;
  String get _password => AuthState.instance.password ?? '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() => _isLoading = true);
    }
    final uid = _uid;
    final password = _password;
    try {
      final result = await TfApiClient.instance.queryEssence(
        uid,
        password,
        widget.gid,
      );
      if (result == null) throw StateError('Failed to load essence messages');
      final mids = result.mids;
      final byMid = <int, ChatMessage>{};
      for (final message in result.messages) {
        final mid = message.mid;
        if (mid != null) byMid[mid] = message;
      }
      final wanted = mids.toSet();
      if (wanted.difference(byMid.keys.toSet()).isNotEmpty) {
        final roomId = 'G${widget.gid}';
        final chatData = ChatDataService.instance;
        var page = await chatData.refreshMessagesForContact(roomId);
        var cached = chatData.getMessages(roomId);
        Set<int> resolved() => {
          ...byMid.keys,
          ...cached.map((m) => m.mid).whereType<int>(),
        };
        var attempts = 0;
        while (wanted.difference(resolved()).isNotEmpty &&
            page.hasMore &&
            attempts < 10) {
          final before = cached.length;
          page = await chatData.loadOlderMessages(roomId);
          cached = chatData.getMessages(roomId);
          attempts++;
          if (cached.length == before) break;
        }
        for (final message in cached) {
          final mid = message.mid;
          if (mid != null && !byMid.containsKey(mid)) byMid[mid] = message;
        }
      }
      final sortedMids = [...mids]..sort((a, b) => b.compareTo(a));
      final isAdmin = await _checkAdmin(uid, password);
      if (!mounted) return;
      setState(() {
        _sortedMids = sortedMids;
        _messages
          ..clear()
          ..addEntries(sortedMids.map((mid) => MapEntry(mid, byMid[mid])));
        _isAdmin = isAdmin;
        _isLoading = false;
        _loadFailed = false;
      });
    } catch (e) {
      talker.error('GroupEssence load failed', e);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadFailed = true;
        });
      }
    }
  }

  Future<bool> _checkAdmin(int uid, String password) async {
    if (AuthState.instance.currentUser?.hasAdminAccess == true) return true;
    try {
      final members = await TfApiClient.instance.getGroupMembers(
        uid,
        password,
        widget.gid,
      );
      final memberList = members?['members'] as List<dynamic>? ?? const [];
      for (final raw in memberList) {
        if (raw is Map && (raw['uid'] as num?)?.toInt() == uid) {
          final role = raw['role']?.toString().toLowerCase();
          return role == 'owner' || role == 'admin';
        }
      }
    } catch (_) {
    }
    return false;
  }

  Future<void> _removeEssence(int mid) async {
    final uid = _uid;
    final password = _password;
    final ok = await TfApiClient.instance.removeEssence(
      uid,
      password,
      widget.gid,
      mid,
    );
    if (!mounted) return;
    if (ok) {
      await _load(showLoading: false);
    } else {
      TouchFishSnackbarService.instance
          .show(AppLocalizations.of(context)!.commonFailedOperation);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(widget.groupName)),
      body: _isLoading
          ? const LoadingIndicator()
          : _loadFailed
          ? ErrorState(
              title: l10n.commonLoadFailed,
              onRetry: _load,
              retryLabel: l10n.retry,
            )
          : _sortedMids.isEmpty
          ? _buildEmpty(context)
          : _buildList(context),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return PullToRefresh.content(
      onRefresh: () => _load(showLoading: false),
      child: EmptyState(
        icon: Symbols.auto_awesome,
        title: AppLocalizations.of(context)!.essenceLabel(0),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return PullToRefresh.list(
      onRefresh: () => _load(showLoading: false),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _sortedMids.length,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          indent: 60,
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
        itemBuilder: (context, index) {
          final mid = _sortedMids[index];
          // 点条目回到群里并跳到这条消息
          return Semantics(
            button: true,
            label: l10n.essenceJumpToMessage,
            child: InkWell(
              borderRadius: BorderRadius.circular(TFRadius.md),
              onTap: () => Navigator.pop(context, mid),
              child: _EssenceMessageTile(
                mid: mid,
                message: _messages[mid],
                canRemove: _isAdmin,
                onRemove: _isAdmin ? () => _removeEssence(mid) : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EssenceMessageTile extends StatelessWidget {
  final int mid;
  final ChatMessage? message;
  final bool canRemove;
  final VoidCallback? onRemove;

  const _EssenceMessageTile({
    required this.mid,
    this.message,
    this.canRemove = false,
    this.onRemove,
  });

  static final DateFormat _fullTimeFormat = DateFormat('yyyy/MM/dd HH:mm');
  static final DateFormat _shortTimeFormat = DateFormat('MM/dd HH:mm');
  static final DateFormat _clockFormat = DateFormat('HH:mm');

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (now.difference(dt).inDays > 365) {
      return _fullTimeFormat.format(dt);
    } else if (now.difference(dt).inDays > 0) {
      return _shortTimeFormat.format(dt);
    }
    return _clockFormat.format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final msg = message;

    String? senderName;
    String? senderAvatar;
    if (msg != null) {
      if (msg.senderName?.trim().isNotEmpty == true) {
        senderName = msg.senderName;
      } else if (msg.isMe) {
        senderName = AuthState.instance.currentUser?.username ?? 'You';
      } else if (msg.senderUid != null) {
        senderName =
            ChatDataService.instance.getUser('U${msg.senderUid}')?.username;
      }
      if (msg.isMe) {
        senderAvatar = AuthState.instance.currentUser?.avatar;
      } else if (msg.senderUid != null) {
        senderAvatar =
            ChatDataService.instance.getUser('U${msg.senderUid}')?.avatar;
      }
      senderAvatar ??= msg.senderAvatar;
    }

    final timestamp = msg != null ? _formatTime(msg.timestamp) : '';
    final content = msg == null ? '' : messagePlainText(msg, l10n);
    final hasAttachment = msg?.media != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: colorScheme.primaryContainer,
            backgroundImage: senderAvatar != null
                ? resizedImageProvider(
                    NetworkImage(senderAvatar),
                    MediaQuery.of(context).devicePixelRatio,
                    width: 36,
                    height: 36,
                  )
                : null,
            child: senderAvatar == null
                ? Icon(
                    Symbols.person,
                    size: 18,
                    color: colorScheme.onPrimaryContainer,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (senderName != null)
                      Flexible(
                        child: Text(
                          senderName,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (timestamp.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        timestamp,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                if (content.isNotEmpty)
                  Text(
                    content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  )
                else if (hasAttachment)
                  Text(
                    msg!.media!.fileName ?? l10n.essenceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  )
                else if (msg?.isDeleted == true)
                  Text(
                    l10n.messageRecalled,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  )
                else
                  Text(
                    '$mid',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          // 行可以点
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          if (canRemove)
            IconButton(
              icon: Icon(Symbols.auto_awesome, color: colorScheme.error),
              onPressed: onRemove,
              tooltip: l10n.essenceRemove,
            ),
        ],
      ),
    );
  }
}
