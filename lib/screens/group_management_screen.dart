import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';

import '../l10n/app_localizations.dart';
import '../models/group_join_policy.dart';
import '../services/api/tf_api_client.dart';
import '../services/api/api_error_localization.dart';
import '../services/auth_state.dart';
import '../services/feature_flags.dart';
import '../services/chat_data_service.dart';
import '../services/snackbar_service.dart';
import '../routes/app_routes.dart';
import '../utils/talker.dart';
import '../widgets/account/profile_picture.dart';
import '../widgets/app_alert_dialog.dart';
import '../widgets/optimized_image.dart';
import '../widgets/sheet_scaffold.dart';
import '../widgets/text_entry_dialog.dart';
import '../widgets/ui/error_state.dart';
import '../widgets/ui/loading_indicator.dart';

class GroupManagementScreen extends StatefulWidget {
  final int gid;
  final String groupName;

  const GroupManagementScreen({
    super.key,
    required this.gid,
    required this.groupName,
  });

  @override
  State<GroupManagementScreen> createState() => _GroupManagementScreenState();
}

class _GroupManagementScreenState extends State<GroupManagementScreen> {
  static const int _kMaxGroupNicknameLength = 20;

  Map<String, dynamic>? _settings;
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _joinRequests = [];
  bool _isLoading = true;
  bool _loadFailed = false;
  int? _currentUserRole;
  String? _groupAvatarUrl;
  String? _baseUrl;
  late String _groupName;
  int _avatarVersion = 0;
  final Set<String> _updatingSettings = {};

  int get _uid => AuthState.instance.uid ?? 0;
  String get _password => AuthState.instance.password ?? '';
  bool get _isOwner => _currentUserRole == 2;
  bool get _isAdmin => _currentUserRole != null && _currentUserRole! >= 1;
  Map<String, dynamic>? get _myMember =>
      _members.where((member) => member['uid'] == _uid).firstOrNull;
  String get _myNickname =>
      (_myMember?['nickname'] as String?)?.trim() ?? '';
  String get _myUsername =>
      (_myMember?['username'] as String?)?.trim().isNotEmpty == true
      ? _myMember!['username'] as String
      : 'User $_uid';

  @override
  void initState() {
    super.initState();
    _groupName = widget.groupName;
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!mounted) return;
    if (_loadFailed && !silent) setState(() => _loadFailed = false);
    if (!silent) setState(() => _isLoading = true);
    try {
      _baseUrl ??= await TfApiClient.instance.getBaseUrl();
      _groupAvatarUrl =
          '$_baseUrl/avatar/get_avatar/group/${widget.gid}?v=$_avatarVersion';
      final members = await TfApiClient.instance.getGroupMembers(
        _uid,
        _password,
        widget.gid,
      );
      if (members != null && mounted) {
        _settings = members['settings'] as Map<String, dynamic>?;
        final settingsName = (_settings?['groupname'] as String?)?.trim() ?? '';
        if (settingsName.isNotEmpty) _groupName = settingsName;
        _members =
            (members['members'] as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
            [];
        _currentUserRole = _members
            .where((m) => m['uid'] == _uid)
            .map(
              (m) => m['role'] == 'owner' ? 2 : (m['role'] == 'admin' ? 1 : 0),
            )
            .firstOrNull;
      }
      if (_isAdmin) {
        final requests = await TfApiClient.instance.getJoinRequests(
          _uid,
          _password,
          widget.gid,
        );
        if (mounted) _joinRequests = requests;
      } else {
        _joinRequests = [];
      }
    } catch (e) {
      talker.error('GroupManagement load failed', e);
      if (mounted) setState(() => _loadFailed = true);
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _toggleAdmin(int targetUid, bool currentlyAdmin) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await TfApiClient.instance.setGroupAdmin(
      _uid,
      _password,
      widget.gid,
      targetUid,
      !currentlyAdmin,
    );
    if (!mounted) return;
    if (!ok) {
      _showSnack(apiFailureMessage(context, l10n.commonFailedOperation));
      return;
    }
    // 静默刷新
    await _load(silent: true);
  }

  Future<void> _removeMember(int targetUid) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await TfApiClient.instance.removeGroupMember(
      _uid,
      _password,
      widget.gid,
      targetUid,
    );
    if (!mounted) return;
    if (!ok) {
      _showSnack(apiFailureMessage(context, l10n.commonFailedOperation));
      return;
    }
    await _load(silent: true);
  }

  Future<void> _transferOwner(AppLocalizations l10n, int newOwner) async {
    final confirm = await showTouchFishInfoDialog<bool>(
      context,
      title: l10n.groupTransferOwner,
      message: l10n.groupTransferOwnerConfirm,
      icon: Icons.swap_horiz_rounded,
      actions: [
        TouchFishDialogAction<bool>(label: l10n.commonCancel, result: false),
        TouchFishDialogAction<bool>(
          label: l10n.groupTransferOwnerConfirmAction,
          result: true,
          isPrimary: true,
        ),
      ],
    );
    if (confirm == true) {
      final ok = await TfApiClient.instance.transferGroupOwner(
        _uid,
        _password,
        widget.gid,
        newOwner,
      );
      if (!mounted) return;
      if (!ok) {
        _showSnack(apiFailureMessage(context, l10n.commonFailedOperation));
        return;
      }
      await _load(silent: true);
    }
  }

  Future<void> _chooseNewOwner(AppLocalizations l10n) async {
    final candidates = _members
        .where((member) => member['uid'] != _uid)
        .toList();
    if (candidates.isEmpty) return;
    final newOwner = await showAppSheet<int>(
      context: context,
      builder: (context) => SheetScaffold(
        titleText: l10n.groupSelectNewOwner,
        child: ListView.builder(
          itemCount: candidates.length,
          itemBuilder: (context, index) {
            final member = candidates[index];
            final uid = (member['uid'] as num).toInt();
            final username = member['username'] as String? ?? 'User $uid';
            return ListTile(
              leading: ProfilePictureWidget(
                avatarUrl: _baseUrl == null
                    ? null
                    : '$_baseUrl/avatar/get_avatar/user/$uid?v=$_avatarVersion',
                radius: 18,
                fallbackText: username,
              ),
              title: Text(username),
              subtitle: Text('UID $uid'),
              onTap: () => Navigator.pop(context, uid),
            );
          },
        ),
      ),
    );
    if (newOwner != null && mounted) await _transferOwner(l10n, newOwner);
  }

  Future<void> _handleRequest(int rid, bool approved) async {
    final outcome = await TfApiClient.instance.handleJoinRequest(
      _uid,
      _password,
      rid,
      approved,
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final resolved =
        outcome == GroupJoinRequestOutcome.approved ||
        outcome == GroupJoinRequestOutcome.rejected ||
        outcome == GroupJoinRequestOutcome.alreadyHandled ||
        outcome == GroupJoinRequestOutcome.expired;
    if (resolved) {
      final message = switch (outcome) {
        GroupJoinRequestOutcome.approved => l10n.groupJoinRequestApproved,
        GroupJoinRequestOutcome.rejected => l10n.groupJoinRequestRejected,
        GroupJoinRequestOutcome.alreadyHandled =>
          l10n.groupJoinRequestAlreadyHandled,
        GroupJoinRequestOutcome.expired => l10n.groupJoinRequestExpired,
        _ => l10n.commonFailedOperation,
      };
      _showSnack(message);
      await _load(silent: true);
      return;
    }
    _showSnack(
      outcome == GroupJoinRequestOutcome.forbidden
          ? l10n.groupJoinRequestForbidden
          : l10n.groupJoinRequestFailed,
    );
  }

  Future<void> _toggleSetting(String key, bool value) async {
    if (_updatingSettings.contains(key)) return;
    final previousValue = _settings?[key];
    setState(() {
      _updatingSettings.add(key);
      _settings?[key] = value;
    });

    var ok = false;
    try {
      ok = await TfApiClient.instance.updateGroupSettings(
        _uid,
        _password,
        widget.gid,
        {key: value},
      );
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _updatingSettings.remove(key);
      if (!ok) _settings?[key] = previousValue;
    });
    if (!ok) {
      _showSnack(apiFailureMessage(context, AppLocalizations.of(context)!.commonFailedOperation));
    }
  }

  Future<void> _editIntroduction(AppLocalizations l10n) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => TextEntryDialog(
        title: l10n.groupIntroductionLabel,
        hintText: l10n.groupIntroductionHelp,
        cancelLabel: l10n.commonCancel,
        confirmLabel: l10n.save,
        icon: Icons.article_outlined,
        initialValue: _settings?['introduction'] as String? ?? '',
        maxLines: 6,
        allowEmpty: true,
      ),
    );
    if (value == null) return;
    final ok = await TfApiClient.instance.updateGroupSettings(
      _uid,
      _password,
      widget.gid,
      {'introduction': value},
    );
    if (!mounted) return;
    _showSnack(
      ok
          ? l10n.groupIntroductionUpdated
          : apiFailureMessage(context, l10n.commonFailedOperation),
    );
    if (ok) _load();
  }

  Future<void> _editEnterHint(AppLocalizations l10n) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => TextEntryDialog(
        title: l10n.groupEnterHintLabel,
        hintText: l10n.groupEnterHintHelp,
        cancelLabel: l10n.commonCancel,
        confirmLabel: l10n.save,
        icon: Icons.info_outline,
        initialValue: _settings?['enter_hint'] as String? ?? '',
        maxLines: 3,
        allowEmpty: true,
      ),
    );
    if (value == null) return;
    final ok = await TfApiClient.instance.updateGroupSettings(
      _uid,
      _password,
      widget.gid,
      {'enter_hint': value},
    );
    if (!mounted) return;
    _showSnack(
      ok
          ? l10n.groupEnterHintUpdated
          : apiFailureMessage(context, l10n.commonFailedOperation),
    );
    if (ok) _load();
  }

  Future<void> _editGroupName(AppLocalizations l10n) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => TextEntryDialog(
        title: l10n.groupRename,
        hintText: l10n.groupRenameHint,
        cancelLabel: l10n.commonCancel,
        confirmLabel: l10n.save,
        icon: Icons.edit_outlined,
        initialValue: _groupName,
      ),
    );
    final nextName = value?.trim() ?? '';
    if (nextName.isEmpty || nextName == _groupName) return;
    final ok = await TfApiClient.instance.updateGroupSettings(
      _uid,
      _password,
      widget.gid,
      {'groupname': nextName},
    );
    if (!mounted) return;
    if (!ok) {
      _showSnack(apiFailureMessage(context, l10n.commonFailedOperation));
      return;
    }
    setState(() {
      _groupName = nextName;
      _settings?['groupname'] = nextName;
    });
    await ChatDataService.instance.updateGroupName(widget.gid, nextName);
    _showSnack(l10n.groupRenameUpdated);
  }

  bool _canEditMemberNickname(int uid, String role) {
    if (uid == _uid) return true;
    if (_isOwner) return true;
    if (_currentUserRole == 1) return role == 'member';
    return false;
  }

  Future<void> _editNickname(
    AppLocalizations l10n,
    int targetUid,
    String targetUsername, {
    String currentNickname = '',
  }) async {
    final isSelf = targetUid == _uid;
    final value = await showDialog<String>(
      context: context,
      builder: (_) => TextEntryDialog(
        title: isSelf
            ? l10n.groupNicknameEditTitle
            : l10n.groupNicknameEditOtherTitle(targetUsername),
        hintText: l10n.groupNicknameHint,
        cancelLabel: l10n.commonCancel,
        confirmLabel: l10n.save,
        icon: Icons.badge_outlined,
        initialValue: currentNickname,
        maxLength: _kMaxGroupNicknameLength,
        allowEmpty: true,
      ),
    );
    if (value == null) return;
    final ok = await TfApiClient.instance.setGroupNickname(
      _uid,
      _password,
      widget.gid,
      value,
      targetUid: isSelf ? null : targetUid,
    );
    if (!mounted) return;
    if (!ok) {
      _showSnack(apiFailureMessage(context, l10n.commonFailedOperation));
      return;
    }
    ChatDataService.instance.applyGroupMemberDisplayNames(widget.gid, {
      targetUid: value.trim().isNotEmpty ? value.trim() : targetUsername,
    });
    _showSnack(l10n.groupNicknameUpdated);
    await _load(silent: true);
  }

  Future<void> _leaveGroup(AppLocalizations l10n) async {
    if (_isOwner) {
      _showSnack(l10n.groupLeaveOwnerHint);
      return;
    }
    final confirmed = await showTouchFishInfoDialog<bool>(
      context,
      title: l10n.groupLeave,
      message: l10n.groupLeaveConfirm,
      icon: Icons.logout_rounded,
      actions: [
        TouchFishDialogAction<bool>(label: l10n.commonCancel, result: false),
        TouchFishDialogAction<bool>(
          label: l10n.groupLeave,
          result: true,
          isPrimary: true,
        ),
      ],
    );
    if (confirmed != true) return;
    final ok = await TfApiClient.instance.leaveGroup(
      _uid,
      _password,
      widget.gid,
    );
    if (!mounted) return;
    if (!ok) {
      _showSnack(apiFailureMessage(context, l10n.commonFailedOperation));
      return;
    }
    await ChatDataService.instance.removeRoom('G${widget.gid}');
    if (mounted) context.go(AppRoutes.chat);
  }

  Future<void> _dissolveGroup(AppLocalizations l10n) async {
    if (!_isOwner) return;
    final confirmed = await showTouchFishErrorDialog<bool>(
      context,
      title: l10n.groupDissolve,
      message: l10n.groupDissolveConfirm,
      icon: Icons.delete_forever_outlined,
      actions: [
        TouchFishDialogAction<bool>(label: l10n.commonCancel, result: false),
        TouchFishDialogAction<bool>(
          label: l10n.groupDissolveAction,
          result: true,
          isPrimary: true,
          isDestructive: true,
        ),
      ],
    );
    if (confirmed != true) return;
    final ok = await TfApiClient.instance.deleteGroup(
      _uid,
      _password,
      widget.gid,
    );
    if (!mounted) return;
    if (!ok) {
      _showSnack(apiFailureMessage(context, l10n.groupDissolveFailed));
      return;
    }
    await ChatDataService.instance.removeRoom('G${widget.gid}');
    _showSnack(l10n.groupDissolveSuccess);
    if (mounted) context.go(AppRoutes.chat);
  }

  Future<void> _inviteMember(AppLocalizations l10n) async {
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => TextEntryDialog(
        title: l10n.groupInviteMember,
        hintText: l10n.groupInviteMemberHint,
        cancelLabel: l10n.commonCancel,
        confirmLabel: l10n.groupInviteMember,
        icon: Icons.person_add,
      ),
    );
    if (result == null || result.isEmpty) return;
    int? invitedUid = int.tryParse(result);
    if (invitedUid == null) {
      // Try username lookup
      final profile = await TfApiClient.instance.getUserByUsername(result);
      if (profile != null) {
        invitedUid = int.tryParse(profile.uid);
      }
    }
    if (!mounted) return;
    if (invitedUid != null) {
      // 走审核流程的邀请：可选填写留言给审核人（管理员免审直入则跳过）
      String? inviteMessage;
      final policy = _currentJoinPolicy;
      final needsReview = TfJoinPolicy.needsApproval(policy) && !_isAdmin;
      if (needsReview) {
        final input = await showDialog<String>(
          context: context,
          builder: (ctx) => TextEntryDialog(
            title: l10n.groupInviteMessageTitle,
            hintText: l10n.groupInviteMessageHint,
            cancelLabel: l10n.commonCancel,
            confirmLabel: l10n.confirm,
            icon: Icons.message_outlined,
            maxLines: 3,
            allowEmpty: true,
          ),
        );
        if (input == null) return; // 用户取消
        inviteMessage = input.isEmpty ? null : input;
      }
      final ok = await TfApiClient.instance.inviteToGroup(
        _uid,
        _password,
        widget.gid,
        invitedUid,
        message: inviteMessage,
      );
      if (ok != null) {
        _showSnack(
          ok['pending'] == true
              ? l10n.groupInvitePendingReview
              : l10n.groupInviteJoined,
        );
        _load();
      } else {
        _showSnack(l10n.groupInviteFailed);
      }
    } else {
      _showSnack(l10n.commonUserNotFound);
    }
  }

  Future<void> _uploadAvatar(AppLocalizations l10n) async {
    if (!_isOwner && !_isAdmin) {
      _showSnack(l10n.groupAvatarPermissionDenied);
      return;
    }
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null) {
        _showSnack(l10n.commonFileReadError);
        return;
      }
      final base64Str = base64.encode(bytes);
      final ok = await TfApiClient.instance.uploadGroupAvatar(
        _uid,
        _password,
        widget.gid,
        base64Str,
      );
      if (ok) {
        _showSnack(l10n.groupAvatarUpdateSuccess);
        _avatarVersion++;
        PaintingBinding.instance.imageCache
          ..clear()
          ..clearLiveImages();
        await ChatDataService.instance.loadContactsAndRooms();
        await ChatDataService.instance.invalidateAvatarCache(
          groupId: widget.gid,
          memberUids: _members.map((member) => (member['uid'] as num).toInt()),
          version: DateTime.now().millisecondsSinceEpoch,
        );
        await _load();
      } else {
        _showSnack(l10n.groupAvatarUploadFailedSize);
      }
    } catch (e) {
      talker.error('GroupManagement uploadAvatar failed', e);
      _showSnack(
        apiFailureMessageWithL10n(l10n, l10n.commonFailedOperation),
      );
    }
  }

  void _showSnack(String msg) {
    if (mounted) {
      TouchFishSnackbarService.instance.show(msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_groupName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : _loadFailed
          ? ErrorState(
              title: l10n.commonLoadFailed,
              onRetry: _load,
              retryLabel: l10n.retry,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Group avatar
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: cs.primaryContainer,
                        backgroundImage: _groupAvatarUrl != null
                            ? resizedImageProvider(
                                NetworkImage(_groupAvatarUrl!),
                                MediaQuery.of(context).devicePixelRatio,
                                width: 96,
                                height: 96,
                              )
                            : null,
                        onBackgroundImageError: (_, _) {},
                        child: const Icon(
                          Icons.group,
                          size: 48,
                          color: Colors.white54,
                        ),
                      ),
                      if (FeatureFlags.instance.filesAvatar)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () => _uploadAvatar(l10n),
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: cs.primary,
                              child: const Icon(
                                Icons.camera_alt,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_isAdmin) ...[
                  _buildSection(l10n.groupSettingsSection),
                  ..._buildSettingsTiles(l10n),
                  if (_isOwner) ...[
                    const Divider(),
                    _buildSection(l10n.groupFeaturesSection),
                    ..._buildFeatureTiles(l10n),
                  ],
                  const Divider(),
                ],
                Row(
                  children: [
                    Expanded(
                      child: _buildSection(
                        '${l10n.groupMembersSection} (${_members.length})',
                      ),
                    ),
                    FilledButton.tonalIcon(
                      // 仅管理员邀请
                      onPressed:
                          !FeatureFlags.instance.groupJoin ||
                              (!_isAdmin &&
                                  !TfJoinPolicy.allowsMemberInvite(
                                    _currentJoinPolicy,
                                  ))
                          ? null
                          : () => _inviteMember(l10n),
                      icon: const Icon(Icons.person_add, size: 18),
                      label: Text(l10n.groupInviteMember),
                    ),
                  ],
                ),
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(l10n.groupNicknameLabel),
                  subtitle: Text(
                    _myNickname.isNotEmpty
                        ? _myNickname
                        : l10n.groupNicknameHint,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editNickname(
                    l10n,
                    _uid,
                    _myUsername,
                    currentNickname: _myNickname,
                  ),
                ),
                ..._members.map((m) => _buildMemberTile(l10n, cs, m)),
                if (_isAdmin && _joinRequests.isNotEmpty) ...[
                  const Divider(),
                  _buildSection(
                    '${l10n.groupJoinRequestsSection} (${_joinRequests.length})',
                  ),
                  ..._joinRequests.map((r) => _buildRequestTile(cs, r)),
                ],
                const Divider(),
                if (_isOwner)
                  ListTile(
                    leading: const Icon(Icons.swap_horiz),
                    title: Text(l10n.groupTransferOwner),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _chooseNewOwner(l10n),
                  ),
                if (_isOwner)
                  ListTile(
                    leading: Icon(
                      Icons.delete_forever_outlined,
                      color: cs.error,
                    ),
                    title: Text(
                      l10n.groupDissolve,
                      style: TextStyle(color: cs.error),
                    ),
                    subtitle: Text(l10n.groupDissolveConfirm),
                    onTap: () => _dissolveGroup(l10n),
                  ),
                ListTile(
                  leading: Icon(Icons.logout, color: cs.error),
                  title: Text(
                    l10n.groupLeave,
                    style: TextStyle(color: cs.error),
                  ),
                  subtitle: _isOwner ? Text(l10n.groupLeaveOwnerHint) : null,
                  onTap: () => _leaveGroup(l10n),
                ),
              ],
            ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  List<Widget> _buildSettingsTiles(AppLocalizations l10n) {
    final settings = _settings ?? {};
    return [
      if (_isAdmin)
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(l10n.groupRename),
          subtitle: Text(_groupName),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _editGroupName(l10n),
        ),
      if (_isOwner) ...[
        ListTile(
          leading: const Icon(Icons.article_outlined),
          title: Text(l10n.groupIntroductionLabel),
          subtitle: Text(
            (_settings?['introduction'] as String?)?.trim().isNotEmpty == true
                ? _settings!['introduction'] as String
                : l10n.groupIntroductionHelp,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _editIntroduction(l10n),
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(l10n.groupEnterHintLabel),
          subtitle: Text(
            (_settings?['enter_hint'] as String?)?.trim().isNotEmpty == true
                ? _settings!['enter_hint'] as String
                : l10n.groupEnterHintHelp,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _editEnterHint(l10n),
        ),
        ListTile(
          leading: const Icon(Icons.group_add_outlined),
          title: Text(l10n.groupJoinPolicy),
          subtitle: Text(_joinPolicyLabel(l10n, _currentJoinPolicy)),
          trailing: _updatingSettings.contains('join_policy')
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.chevron_right),
          onTap: _updatingSettings.contains('join_policy')
              ? null
              : () => _showJoinPolicyPicker(l10n),
        ),
        SwitchListTile.adaptive(
          value: settings['searchable'] != false,
          title: Text(l10n.groupSearchable),
          subtitle: Text(l10n.groupSearchableDesc),
          onChanged: _updatingSettings.contains('searchable')
              ? null
              : (v) => _updateSetting('searchable', v),
        ),
      ],
    ];
  }

  /// 当前加入策略
  String get _currentJoinPolicy => TfJoinPolicy.resolve(
    _settings?['join_policy'] as String?,
    allowDirectJoin: _settings?['allow_direct_join'] == true,
    requireReview: _settings?['require_review'] != false,
  );

  String _joinPolicyLabel(AppLocalizations l10n, String policy) {
    switch (policy) {
      case TfJoinPolicy.open:
        return l10n.groupJoinPolicyOpen;
      case TfJoinPolicy.invite:
        return l10n.groupJoinPolicyInvite;
      case TfJoinPolicy.adminInvite:
        return l10n.groupJoinPolicyAdminInvite;
      case TfJoinPolicy.approval:
      default:
        return l10n.groupJoinPolicyApproval;
    }
  }

  String _joinPolicyDescription(AppLocalizations l10n, String policy) {
    switch (policy) {
      case TfJoinPolicy.open:
        return l10n.groupJoinPolicyOpenDesc;
      case TfJoinPolicy.invite:
        return l10n.groupJoinPolicyInviteDesc;
      case TfJoinPolicy.adminInvite:
        return l10n.groupJoinPolicyAdminInviteDesc;
      case TfJoinPolicy.approval:
      default:
        return l10n.groupJoinPolicyApprovalDesc;
    }
  }

  Future<void> _showJoinPolicyPicker(AppLocalizations l10n) async {
    final current = _currentJoinPolicy;
    final selected = await showAppSheet<String>(
      context: context,
      builder: (sheetContext) => SheetScaffold(
        titleText: l10n.groupJoinPolicy,
        child: RadioGroup<String>(
          groupValue: current,
          onChanged: (value) => Navigator.pop(sheetContext, value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final policy in TfJoinPolicy.values)
                RadioListTile<String>(
                  value: policy,
                  title: Text(_joinPolicyLabel(l10n, policy)),
                  subtitle: Text(_joinPolicyDescription(l10n, policy)),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || selected == current) return;
    await _updateSetting('join_policy', selected);
  }

  /// 更新单个设置项
  Future<void> _updateSetting(String key, Object value) async {
    if (_updatingSettings.contains(key)) return;
    final previousValue = _settings?[key];
    setState(() {
      _updatingSettings.add(key);
      _settings?[key] = value;
    });

    var ok = false;
    try {
      ok = await TfApiClient.instance.updateGroupSettings(
        _uid,
        _password,
        widget.gid,
        {key: value},
      );
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _updatingSettings.remove(key);
      if (!ok) {
        _settings?[key] = previousValue;
      } else if (key == 'join_policy') {
        // 服务端同步兼容
        final allow = value == TfJoinPolicy.open || value == TfJoinPolicy.approval;
        _settings?['allow_direct_join'] = allow;
        _settings?['require_review'] =
            value == TfJoinPolicy.approval ||
            value == TfJoinPolicy.adminInvite;
      }
    });
    if (!ok) {
      _showSnack(apiFailureMessage(context, AppLocalizations.of(context)!.commonFailedOperation));
    }
  }

  List<Widget> _buildFeatureTiles(AppLocalizations l10n) {
    final settings = _settings ?? {};
    return [
      SwitchListTile.adaptive(
        value: settings['essence_enabled'] != false,
        title: Text(l10n.groupEssenceFeature),
        subtitle: Text(l10n.groupEssenceFeatureDesc),
        onChanged: _updatingSettings.contains('essence_enabled')
            ? null
            : (v) => _toggleSetting('essence_enabled', v),
      ),
      SwitchListTile.adaptive(
        value: settings['public_messages'] == true,
        title: Text(l10n.groupPublicMessagesFeature),
        subtitle: Text(l10n.groupPublicMessagesFeatureDesc),
        onChanged: _updatingSettings.contains('public_messages')
            ? null
            : (v) => _toggleSetting('public_messages', v),
      ),
    ];
  }

  Widget _buildMemberTile(
    AppLocalizations l10n,
    ColorScheme cs,
    Map<String, dynamic> member,
  ) {
    final uid = (member['uid'] as num).toInt();
    final role = member['role'] as String? ?? 'member';
    final username = member['username'] as String? ?? 'User $uid';
    final nickname = (member['nickname'] as String?)?.trim() ?? '';
    final displayName = nickname.isNotEmpty ? nickname : username;
    final isMe = uid == _uid;
    final roleLabel = role == 'owner'
        ? l10n.roleOwner
        : (role == 'admin' ? l10n.roleAdmin : '');
    final avatarUrl = _baseUrl == null
        ? null
        : '$_baseUrl/avatar/get_avatar/user/$uid?v=$_avatarVersion';
    final canEditNickname = _canEditMemberNickname(uid, role);
    final showMenu = !isMe && (_isOwner || canEditNickname);
    final subtitleParts = <String>[
      if (nickname.isNotEmpty) '@$username',
      if (roleLabel.isNotEmpty) roleLabel,
    ];

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: ProfilePictureWidget(
        avatarUrl: avatarUrl,
        radius: 20,
        fallbackText: displayName,
      ),
      title: Text('$displayName${isMe ? ' ${l10n.commonMe}' : ''}'),
      subtitle: subtitleParts.isEmpty
          ? null
          : Text(
              subtitleParts.join(' · '),
              style: roleLabel.isNotEmpty
                  ? TextStyle(color: cs.primary, fontSize: 12)
                  : null,
            ),
      trailing: showMenu
          ? PopupMenuButton<String>(
              onSelected: (action) {
                if (action == 'nickname') {
                  _editNickname(
                    l10n,
                    uid,
                    username,
                    currentNickname: nickname,
                  );
                  return;
                }
                if (action == 'admin') _toggleAdmin(uid, role == 'admin');
                if (action == 'owner') _transferOwner(l10n, uid);
                if (action == 'remove') _removeMember(uid);
              },
              itemBuilder: (_) => [
                if (canEditNickname)
                  PopupMenuItem(
                    value: 'nickname',
                    child: Text(l10n.groupNicknameEditAction),
                  ),
                if (_isOwner) ...[
                  if (role == 'admin')
                    PopupMenuItem(
                      value: 'admin',
                      child: Text(l10n.groupRemoveAdmin),
                    )
                  else
                    PopupMenuItem(
                      value: 'admin',
                      child: Text(l10n.groupSetAdmin),
                    ),
                  PopupMenuItem(
                    value: 'owner',
                    child: Text(l10n.groupTransferOwner),
                  ),
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(l10n.groupRemoveMemberAction),
                  ),
                ],
              ],
            )
          : role == 'owner'
          ? Icon(Icons.star, color: cs.primary, size: 20)
          : role == 'admin'
          ? Icon(Icons.shield_outlined, color: cs.primary, size: 20)
          : null,
      onTap: () => context.push('/user/$uid'),
    );
  }

  Widget _buildRequestTile(ColorScheme cs, Map<String, dynamic> req) {
    final l10n = AppLocalizations.of(context)!;
    final username = req['username'] as String? ?? '';
    final inviter = req['inviter_name'] as String?;
    final desc = inviter != null && inviter.isNotEmpty
        ? l10n.groupJoinInvitedBy(inviter)
        : l10n.groupJoinDirectRequest;
    final message = (req['message'] as String? ?? '').trim();

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: cs.secondaryContainer,
        child: Icon(Icons.person_add, color: cs.onSecondaryContainer),
      ),
      title: Text(username),
      subtitle: Text(message.isEmpty ? desc : '$desc\n$message'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.check, color: cs.primary),
            onPressed: () => _handleRequest(req['rid'] as int, true),
          ),
          IconButton(
            icon: Icon(Icons.close, color: cs.error),
            onPressed: () => _handleRequest(req['rid'] as int, false),
          ),
        ],
      ),
    );
  }
}
