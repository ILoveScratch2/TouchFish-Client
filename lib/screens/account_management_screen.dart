import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/api/tf_api_client.dart';
import '../services/auth_state.dart';
import '../services/snackbar_service.dart';
import '../utils/talker.dart';
import '../utils/wide_screen_helper.dart';
import '../widgets/admin_ui.dart';
import '../widgets/app_alert_dialog.dart';
import '../widgets/support/punishment_sheet.dart';
import '../widgets/optimized_image.dart';
import '../widgets/ui/loading_indicator.dart';
import '../theme/tokens.dart';

class AccountManagementScreen extends StatefulWidget {
  const AccountManagementScreen({super.key});

  @override
  State<AccountManagementScreen> createState() =>
      _AccountManagementScreenState();
}

class _AccountManagementScreenState extends State<AccountManagementScreen> {
  List<UserProfile> _users = const [];
  bool _isLoading = true;
  bool _isCreating = false;
  String? _error;
  String _query = '';
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  int _requestSeq = 0;
  int _offset = 0;
  int _total = 0;
  bool _hasMore = false;
  static const _pageSize = 50;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers({int offset = 0}) async {
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;

    if (uid == null || password == null) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'unauthorized';
      });
      return;
    }

    final requestSeq = ++_requestSeq;
    final query = _query;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await TfApiClient.instance.manageListUsers(
        uid,
        password,
        offset: offset,
        limit: _pageSize,
        query: query,
      );
      if (!mounted || requestSeq != _requestSeq) return;
      if (result == null) {
        setState(() {
          _isLoading = false;
          _error = 'loadFailed';
        });
        return;
      }
      final users = result.users;
      if (users.isEmpty && offset > 0) {
        // 当前偏移已超出结果范围（例如删除了最后一页的最后一位用户），回退到末页
        final fallbackOffset = result.total > 0
            ? ((result.total - 1) ~/ _pageSize) * _pageSize
            : 0;
        setState(() => _isLoading = false);
        if (fallbackOffset != offset) {
          await _loadUsers(offset: fallbackOffset);
          return;
        }
      }
      setState(() {
        _users = users;
        _offset = result.offset;
        _total = result.total;
        _hasMore = result.hasMore;
        _isLoading = false;
      });
    } catch (e) {
      talker.error('AccountManagementScreen: manageListUsers failed', e);
      if (!mounted || requestSeq != _requestSeq) return;
      setState(() {
        _isLoading = false;
        _error = 'loadFailed';
      });
    }
  }

  void _onSearchChanged(String value) {
    final trimmed = value.trim();
    if (trimmed == _query) return;
    setState(() => _query = trimmed);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _loadUsers(offset: 0);
    });
  }

  void _onSearchSubmitted(String value) {
    _searchDebounce?.cancel();
    final trimmed = value.trim();
    if (trimmed != _query) {
      setState(() => _query = trimmed);
    }
    _loadUsers(offset: 0);
  }

  Future<void> _changeUserStat(UserProfile user, String newStat) async {
    final l10n = AppLocalizations.of(context)!;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;

    final targetUid = int.tryParse(user.uid);
    if (targetUid == null) return;

    try {
      final success = await TfApiClient.instance.manageChangeAuth(
        uid,
        password,
        targetUid,
        newStat,
      );
      if (!mounted) return;

      if (success) {
        TouchFishSnackbarService.instance.show(
          l10n.adminAccountRoleChangeSuccess(
            user.username,
            _statDisplayName(l10n, newStat),
          ),
        );
        await _loadUsers(offset: _offset);
      } else {
        TouchFishSnackbarService.instance.show(
          _roleChangeFailedMessage(l10n),
        );
      }
    } catch (e) {
      talker.error('AccountManagementScreen: changeUserStat failed', e);
      if (!mounted) return;
      TouchFishSnackbarService.instance.show(
        _roleChangeFailedMessage(l10n),
      );
    }
  }

  Future<void> _banUser(UserProfile user) async {
    final l10n = AppLocalizations.of(context)!;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;

    final targetUid = int.tryParse(user.uid);
    if (targetUid == null) return;

    final isBanned = user.normalizedStat == 'banned';

    final confirmed = await showAdminConfirmDialog(
      context,
      title: isBanned ? l10n.adminAccountUnbanTitle : l10n.adminAccountBanTitle,
      message: isBanned
          ? l10n.adminAccountUnbanConfirm(user.username)
          : l10n.adminAccountBanConfirm(user.username),
      confirmLabel: isBanned
          ? l10n.adminAccountUnbanAction
          : l10n.adminAccountBanAction,
      icon: isBanned ? Icons.lock_open_outlined : Icons.block_outlined,
      destructive: !isBanned,
    );

    if (!confirmed || !mounted) return;

    try {
      // 解封必须撤销处罚
      final success = isBanned
          ? await TfApiClient.instance.manageUnbanUser(
              uid,
              password,
              targetUid,
            )
          : await TfApiClient.instance.manageBanUser(uid, password, targetUid);
      if (!mounted) return;

      if (success) {
        TouchFishSnackbarService.instance.show(
          isBanned
              ? l10n.adminAccountUnbanSuccess(user.username)
              : l10n.adminAccountBanSuccess(user.username),
        );
        await _loadUsers(offset: _offset);
      } else {
        TouchFishSnackbarService.instance.show(
          isBanned
              ? l10n.adminAccountUnbanFailed
              : l10n.adminAccountBanFailed,
        );
      }
    } catch (e) {
      talker.error('AccountManagementScreen: banUser failed', e);
      if (!mounted) return;
      TouchFishSnackbarService.instance.show(
        isBanned
            ? l10n.adminAccountUnbanFailed
            : l10n.adminAccountBanFailed,
      );
    }
  }

  Future<void> _deleteUser(UserProfile user) async {
    final l10n = AppLocalizations.of(context)!;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;

    final targetUid = int.tryParse(user.uid);
    if (targetUid == null) return;

    final confirmed = await showAdminConfirmDialog(
      context,
      title: l10n.adminAccountDeleteTitle,
      message: l10n.adminAccountDeleteConfirm(user.username),
      confirmLabel: l10n.adminAccountDeleteAction,
      icon: Icons.delete_forever_outlined,
      destructive: true,
    );

    if (!confirmed || !mounted) return;

    try {
      final success = await TfApiClient.instance.manageDeleteUser(
        uid,
        password,
        targetUid,
      );
      if (!mounted) return;

      if (success) {
        TouchFishSnackbarService.instance.show(
          l10n.adminAccountDeleteSuccess(user.username),
        );
        await _loadUsers(offset: _offset);
      } else {
        TouchFishSnackbarService.instance.show(
          l10n.adminAccountDeleteFailed,
        );
      }
    } catch (e) {
      talker.error('AccountManagementScreen: deleteUser failed', e);
      if (!mounted) return;
      TouchFishSnackbarService.instance.show(
        l10n.adminAccountDeleteFailed,
      );
    }
  }

  void _showRoleChangeDialog(UserProfile user) {
    final l10n = AppLocalizations.of(context)!;
    final currentStat = user.normalizedStat;
    // 封禁是处罚
    if (currentStat == 'banned') {
      TouchFishSnackbarService.instance.show(l10n.adminAccountUnbanFirst);
      return;
    }
    final availableRoles = AuthState.instance.currentUser?.isRoot == true
        ? const ['user', 'admin', 'root']
        : const ['user'];

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.adminAccountChangeRoleTitle(user.username),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ...availableRoles.map(
              (role) => ListTile(
                leading: Icon(
                  role == currentStat
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: role == currentStat
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                title: Text(_statDisplayName(l10n, role)),
                subtitle: role == currentStat
                    ? Text(l10n.adminAccountCurrentRole)
                    : null,
                onTap: role == currentStat
                    ? null
                    : () {
                        Navigator.pop(context);
                        _changeUserStat(user, role);
                      },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _statDisplayName(AppLocalizations l10n, String stat) {
    switch (stat) {
      case 'root':
        return l10n.adminAccountRoleRoot;
      case 'admin':
        return l10n.adminAccountRoleAdmin;
      case 'banned':
        return l10n.adminAccountRoleBanned;
      default:
        return l10n.adminAccountRoleUser;
    }
  }

  String _roleChangeFailedMessage(AppLocalizations l10n) {
    return l10n.adminAccountRoleChangeFailed;
  }

  Color _statColor(String stat, ColorScheme cs) {
    switch (stat) {
      case 'root':
        return cs.error;
      case 'admin':
        return cs.primary;
      case 'banned':
        return cs.outline;
      default:
        return cs.secondary;
    }
  }

  String _formatCreateTime(String timestamp) {
    final ms = int.tryParse(timestamp);
    if (ms == null) return timestamp;
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  Future<void> _showCreateAccountDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final formKey = GlobalKey<FormState>();
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final emailController = TextEditingController();
    final signController = TextEditingController();
    final introductionController = TextEditingController();
    var role = 'user';
    var obscurePassword = true;
    // 新建账号只设角色
    final roles = AuthState.instance.currentUser?.isRoot == true
        ? const ['user', 'admin', 'root']
        : const ['user'];

    final data = await showAppDialog<_CreateAccountData>(
      context,
      builder: (dialogContext, pop) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          icon: const Icon(Icons.person_add_alt_1_outlined),
          title: Text(l10n.adminAccountCreate),
          content: SizedBox(
            width: 520,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.adminAccountCreateDescription,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: usernameController,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountUsername,
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.adminAccountRequired;
                        }
                        if (value.trim().toLowerCase() == 'everyone') {
                          return l10n.registerErrorUsernameReserved;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountPassword,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: l10n.adminAccountPassword,
                          onPressed: () => setDialogState(
                            () => obscurePassword = !obscurePassword,
                          ),
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? l10n.adminAccountRequired
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: confirmPasswordController,
                      obscureText: obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountConfirmPassword,
                        prefixIcon: const Icon(Icons.lock_reset_outlined),
                      ),
                      validator: (value) => value != passwordController.text
                          ? l10n.adminAccountPasswordMismatch
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountRole,
                        prefixIcon: const Icon(
                          Icons.admin_panel_settings_outlined,
                        ),
                      ),
                      items: roles
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(_statDisplayName(l10n, value)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) role = value;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountEmail,
                        prefixIcon: const Icon(Icons.mail_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: signController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountSign,
                        prefixIcon: const Icon(Icons.short_text),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: introductionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountIntroduction,
                        prefixIcon: const Icon(Icons.notes_outlined),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton.icon(
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                pop(
                  _CreateAccountData(
                    username: usernameController.text.trim(),
                    password: passwordController.text,
                    role: role,
                    email: emailController.text.trim(),
                    sign: signController.text.trim(),
                    introduction: introductionController.text.trim(),
                  ),
                );
              },
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(l10n.adminAccountCreate),
            ),
          ],
        ),
      ),
    );

    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    emailController.dispose();
    signController.dispose();
    introductionController.dispose();
    if (data == null || !mounted) return;

    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;
    setState(() => _isCreating = true);
    try {
      final success = await TfApiClient.instance.manageCreateUser(
        uid,
        password,
        username: data.username,
        targetPassword: data.password,
        role: data.role,
        email: data.email,
        sign: data.sign,
        introduction: data.introduction,
      );
      if (!mounted) return;
      TouchFishSnackbarService.instance.show(
        success
            ? l10n.adminAccountCreateSuccess
            : l10n.adminAccountCreateFailed,
      );
      if (success) await _loadUsers(offset: 0);
    } catch (e) {
      talker.error('AccountManagementScreen: create user failed', e);
      if (mounted) {
        TouchFishSnackbarService.instance.show(
          l10n.adminAccountCreateFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  Future<void> _showEditAccountDialog(UserProfile user) async {
    final l10n = AppLocalizations.of(context)!;
    final formKey = GlobalKey<FormState>();
    final usernameController = TextEditingController(text: user.username);
    final passwordController = TextEditingController();
    final emailController = TextEditingController(text: user.email);
    final signController = TextEditingController(text: user.personalSign ?? '');
    final introductionController = TextEditingController(
      text: user.introduction ?? '',
    );
    var obscurePassword = true;

    final data = await showAppDialog<_EditAccountData>(
      context,
      builder: (dialogContext, pop) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          icon: const Icon(Icons.edit_outlined),
          title: Text(l10n.adminAccountEdit),
          content: SizedBox(
            width: 520,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.adminAccountEditDescription,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: usernameController,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountUsername,
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.adminAccountRequired;
                        }
                        if (value.trim().toLowerCase() == 'everyone') {
                          return l10n.registerErrorUsernameReserved;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountNewPassword,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: l10n.adminAccountNewPassword,
                          onPressed: () => setDialogState(
                            () => obscurePassword = !obscurePassword,
                          ),
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountEmail,
                        prefixIcon: const Icon(Icons.mail_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: signController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountSign,
                        prefixIcon: const Icon(Icons.short_text),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: introductionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: l10n.adminAccountIntroduction,
                        prefixIcon: const Icon(Icons.notes_outlined),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton.icon(
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                pop(
                  _EditAccountData(
                    username: usernameController.text.trim(),
                    password: passwordController.text,
                    email: emailController.text.trim(),
                    sign: signController.text.trim(),
                    introduction: introductionController.text.trim(),
                  ),
                );
              },
              icon: const Icon(Icons.save_outlined),
              label: Text(l10n.save),
            ),
          ],
        ),
      ),
    );

    usernameController.dispose();
    passwordController.dispose();
    emailController.dispose();
    signController.dispose();
    introductionController.dispose();
    if (data == null || !mounted) return;

    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    final targetUid = int.tryParse(user.uid);
    if (uid == null || password == null || targetUid == null) return;

    try {
      final success = await TfApiClient.instance.manageUpdateUser(
        uid,
        password,
        targetUid,
        username: data.username,
        targetPassword: data.password.isEmpty ? null : data.password,
        email: data.email,
        sign: data.sign,
        introduction: data.introduction,
      );
      if (!mounted) return;
      TouchFishSnackbarService.instance.show(
        success ? l10n.adminAccountEditSuccess : l10n.adminAccountEditFailed,
      );
      if (success) await _loadUsers(offset: _offset);
    } catch (e) {
      talker.error('AccountManagementScreen: edit user failed', e);
      if (mounted) {
        TouchFishSnackbarService.instance.show(l10n.adminAccountEditFailed);
      }
    }
  }

  Widget _buildToolbar(AppLocalizations l10n) {
    final total = _total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: AdminSearchField(
              controller: _searchController,
              hintText: l10n.adminAccountSearch,
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchSubmitted,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$total ${l10n.adminAccountTotalUsers}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: _isCreating ? null : _showCreateAccountDialog,
            icon: _isCreating
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.person_add_alt_1, size: 18),
            label: Text(l10n.adminAccountCreate),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(UserProfile user, AppLocalizations l10n) {
    final stat = user.normalizedStat;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundImage: user.avatar == null
                  ? null
                  : resizedImageProvider(
                      NetworkImage(user.avatar!),
                      MediaQuery.of(context).devicePixelRatio,
                      width: 44,
                      height: 44,
                    ),
              child: user.avatar == null
                  ? Text(user.username.characters.first.toUpperCase())
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'UID ${user.uid}  ${user.email.isEmpty ? '' : '· ${user.email}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (WideScreenHelper.isWideWithWidth(
              MediaQuery.sizeOf(context).width,
            )) ...[
              Expanded(
                child: Text(
                  l10n.adminAccountCreated(_formatCreateTime(user.createTime)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: _statColor(stat, scheme).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _statDisplayName(l10n, stat),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: _statColor(stat, scheme),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    _showEditAccountDialog(user);
                  case 'role':
                    _showRoleChangeDialog(user);
                  case 'ban':
                    _banUser(user);
                  case 'punish':
                    final targetUid = int.tryParse(user.uid);
                    if (targetUid != null) {
                      showPunishmentSheet(
                        context,
                        targetUid: targetUid,
                        targetName: user.username,
                      );
                    }
                  case 'delete':
                    _deleteUser(user);
                  case 'devices':
                    context.push(
                      AppRoutes.sessionDevices,
                      extra: {
                        'uid': int.tryParse(user.uid),
                        'username': user.username,
                      },
                    );
                }
              },
              itemBuilder: (context) => [
                _menuItem('edit', Icons.edit_outlined, l10n.adminAccountEdit),
                _menuItem(
                  'role',
                  Icons.manage_accounts_outlined,
                  l10n.adminAccountChangeRole,
                ),
                _menuItem(
                  'ban',
                  stat == 'banned'
                      ? Icons.lock_open_outlined
                      : Icons.block_outlined,
                  stat == 'banned'
                      ? l10n.adminAccountUnbanAction
                      : l10n.adminAccountBanAction,
                ),
                _menuItem(
                  'punish',
                  Icons.gavel_outlined,
                  l10n.punishmentTitle,
                ),
                _menuItem(
                  'devices',
                  Icons.devices_outlined,
                  l10n.adminAccountViewDevices,
                ),
                _menuItem(
                  'delete',
                  Icons.delete_outline,
                  l10n.adminAccountDeleteAction,
                  color: scheme.error,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label, {
    Color? color,
  }) {
    // 不用 ListTile
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: TFSpace.md),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: color == null ? null : TextStyle(color: color),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasAdminAccess =
        AuthState.instance.currentUser?.hasAdminAccess == true;

    return AdminPageScaffold(
      title: l10n.adminAccountManagement,
      maxWidth: 960,
      body: !hasAdminAccess
          ? AdminEmptyState(
              message: l10n.adminAccessDenied,
              icon: Icons.lock_outline_rounded,
            )
          : Column(
              children: [
                _buildToolbar(l10n),
                Expanded(child: _buildBody(l10n)),
              ],
            ),
      bottomNavigationBar:
          hasAdminAccess && (_total > _pageSize || _offset > 0 || _hasMore)
          ? _buildOffsetBar(l10n)
          : null,
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading && _users.isEmpty) return const LoadingIndicator();
    if (_error != null) {
      return AdminErrorState(
        message: l10n.adminAccountLoadFailed,
        onRetry: () => _loadUsers(offset: _offset),
      );
    }
    return Stack(
      children: [
        _buildUserList(l10n),
        if (_isLoading) const LinearProgressIndicator(minHeight: 2),
      ],
    );
  }

  Widget _buildUserList(AppLocalizations l10n) {
    return RefreshIndicator(
      onRefresh: () => _loadUsers(offset: _offset),
      child: _users.isEmpty
          ? AdminEmptyState(
              message: _query.isEmpty
                  ? l10n.adminAccountEmpty
                  : l10n.adminAccountNoSearchResults,
              icon: Icons.people_outline,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: _users.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _buildUserCard(_users[index], l10n),
            ),
    );
  }

  Widget _buildOffsetBar(AppLocalizations l10n) {
    final start = _users.isEmpty ? 0 : _offset + 1;
    final end = _offset + _users.length;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _isLoading || _offset <= 0
                  ? null
                  : () => _loadUsers(
                      offset: _offset > _pageSize ? _offset - _pageSize : 0,
                    ),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              l10n.adminAccountOffsetIndicator(start, end, _total),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            IconButton(
              onPressed: _isLoading || !_hasMore
                  ? null
                  : () => _loadUsers(offset: _offset + _pageSize),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateAccountData {
  final String username;
  final String password;
  final String role;
  final String email;
  final String sign;
  final String introduction;

  const _CreateAccountData({
    required this.username,
    required this.password,
    required this.role,
    required this.email,
    required this.sign,
    required this.introduction,
  });
}

class _EditAccountData {
  final String username;
  final String password;
  final String email;
  final String sign;
  final String introduction;

  const _EditAccountData({
    required this.username,
    required this.password,
    required this.email,
    required this.sign,
    required this.introduction,
  });
}
