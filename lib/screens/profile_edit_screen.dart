import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/auth_state.dart';
import '../services/api/tf_api_client.dart';
import '../services/feature_flags.dart';
import '../services/snackbar_service.dart';
import '../widgets/account/profile_picture.dart';
import '../widgets/ui/loading_indicator.dart';
import '../widgets/ui/page_backdrop.dart';
import '../utils/talker.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  UserProfile? _currentUser;
  bool _isSubmitting = false;
  bool _publicEmail = true;
  bool _showReadStatus = true;
  bool _showOnlineStatus = true;

  // File picker
  PlatformFile? _selectedAvatar;

  // Form fields
  late TextEditingController _emailController;
  late TextEditingController _bioController;
  late TextEditingController _introductionController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _bioController = TextEditingController();
    _introductionController = TextEditingController();
    // 同一账号的其它设备改了隐私开关时，服务端会推 PRIVACY.UPDATED，
    // AuthState 随之刷新资料；这里跟着更新开关，免得显示陈旧值。
    AuthState.instance.addListener(_onAuthChanged);
    _loadUser();
  }

  void _loadUser() {
    final user = AuthState.instance.currentUser;
    if (user == null) return;
    setState(() {
      _currentUser = user;
      _emailController.text = user.email;
      _bioController.text = user.personalSign ?? '';
      _introductionController.text = user.introduction ?? '';
      _publicEmail = user.publicEmail;
      _showReadStatus = user.showReadStatus;
      _showOnlineStatus = user.showOnlineStatus;
    });
  }

  /// 远端资料刷新时同步隐私开关。
  ///
  /// 只同步用户没动过的开关（仍然等于进来时的快照）
  void _onAuthChanged() {
    final latest = AuthState.instance.currentUser;
    final previous = _currentUser;
    if (!mounted || latest == null || previous == null) return;
    final readUntouched = _showReadStatus == previous.showReadStatus;
    final onlineUntouched = _showOnlineStatus == previous.showOnlineStatus;
    if (!readUntouched && !onlineUntouched) return;
    if (_showReadStatus == latest.showReadStatus &&
        _showOnlineStatus == latest.showOnlineStatus) {
      return;
    }
    setState(() {
      if (readUntouched) _showReadStatus = latest.showReadStatus;
      if (onlineUntouched) _showOnlineStatus = latest.showOnlineStatus;
    });
  }

  @override
  void dispose() {
    AuthState.instance.removeListener(_onAuthChanged);
    _emailController.dispose();
    _bioController.dispose();
    _introductionController.dispose();
    super.dispose();
  }

  Future<void> _selectAvatar() async {
    final l10n = AppLocalizations.of(context)!;

    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.profileEditAvatar),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Symbols.photo_library),
              title: Text(l10n.profileEditChangeAvatar),
              onTap: () => Navigator.of(context).pop('change'),
            ),
            if (_selectedAvatar != null || _currentUser?.avatar != null)
              ListTile(
                leading: const Icon(Symbols.delete),
                title: Text(l10n.profileEditRemoveAvatar),
                onTap: () => Navigator.of(context).pop('remove'),
              ),
          ],
        ),
      ),
    );

    if (choice == 'change') {
      FilePickerResult? result;

      if (!kIsWeb && Platform.isAndroid) {
        result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: [
            'jpg',
            'jpeg',
            'png',
            'gif',
            'bmp',
            'webp',
            'heic',
            'heif',
          ],
          allowMultiple: false,
          withData: false,
        );
      } else {
        result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
          withData: true,
        );
      }

      if (result != null) {
        final file = result.files.single;
        if (file.bytes != null || file.path != null) {
          setState(() {
            _selectedAvatar = file;
          });
        }
      }
    } else if (choice == 'remove') {
      setState(() {
        _selectedAvatar = null;
      });
    }
  }

  Future<void> _saveProfile() async {
    final l10n = AppLocalizations.of(context)!;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null || _currentUser == null) return;

    setState(() => _isSubmitting = true);
    try {
      bool allOk = true;

      // 修改个性签名
      final newSign = _bioController.text.trim();
      if (newSign != (_currentUser!.personalSign ?? '')) {
        final ok = await TfApiClient.instance.changeSign(
          uid,
          password,
          newSign,
        );
        if (!ok) allOk = false;
      }

      // 修改个人介绍
      final newIntro = _introductionController.text.trim();
      if (newIntro != (_currentUser!.introduction ?? '')) {
        final ok = await TfApiClient.instance.changeIntroduction(
          uid,
          password,
          newIntro,
        );
        if (!ok) allOk = false;
      }

      // 修改邮筱
      final newEmail = _emailController.text.trim();
      if (newEmail != _currentUser!.email && newEmail.isNotEmpty) {
        var emailPassword = password;
        if (emailPassword.isEmpty) {
          final entered = await _promptPasswordForSensitiveAction();
          if (!mounted) return;
          if (entered == null || entered.isEmpty) {
            setState(() => _isSubmitting = false);
            return;
          }
          emailPassword = entered;
        }
        final ok = await TfApiClient.instance.changeEmail(
          uid,
          emailPassword,
          newEmail,
        );
        if (!ok) allOk = false;
      }

      // 邮箱是否对外公开（默认公开）
      if (_publicEmail != _currentUser!.publicEmail) {
        final ok = await TfApiClient.instance.changePublicEmail(
          uid,
          password,
          _publicEmail,
        );
        if (!ok) allOk = false;
      }

      // 隐私开关：已读状态 / 在线状态
      final readStatusChanged = _showReadStatus != _currentUser!.showReadStatus;
      final onlineStatusChanged =
          _showOnlineStatus != _currentUser!.showOnlineStatus;
      if (readStatusChanged || onlineStatusChanged) {
        final ok = await TfApiClient.instance.changePrivacy(
          uid,
          password,
          showReadStatus: readStatusChanged ? _showReadStatus : null,
          showOnlineStatus: onlineStatusChanged ? _showOnlineStatus : null,
        );
        if (!ok) allOk = false;
      }

      // 上传头像
      if (_selectedAvatar != null) {
        final bytes =
            _selectedAvatar!.bytes ??
            ((_selectedAvatar!.path != null)
                ? await File(_selectedAvatar!.path!).readAsBytes()
                : null);
        if (bytes != null) {
          final b64 = base64.encode(bytes);
          final ok = await TfApiClient.instance.uploadUserAvatar(
            uid,
            password,
            b64,
          );
          if (ok) {
            AuthState.instance.bumpAvatarVersion();
            imageCache.clear();
          } else {
            allOk = false;
          }
        }
      }

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      await AuthState.instance.refreshProfile();

      if (!mounted) return;
      TouchFishSnackbarService.instance.show(
        allOk ? l10n.profileEditUpdated : l10n.profileEditSaveFailed,
      );
      if (allOk && mounted) context.pop();
    } catch (e) {
      talker.error('_saveProfile failed', e);
      if (mounted) {
        setState(() => _isSubmitting = false);
        TouchFishSnackbarService.instance.show(l10n.profileEditSaveFailed);
      }
    }
  }

  /// 改邮箱等敏感操作需要当前密码
  Future<String?> _promptPasswordForSensitiveAction() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.loginPassword),
          content: TextField(
            controller: controller,
            autofocus: true,
            obscureText: true,
            decoration: InputDecoration(labelText: l10n.loginPassword),
            onSubmitted: (value) => Navigator.pop(dialogContext, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: Text(l10n.confirm),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    if (_currentUser == null) {
      return const Scaffold(body: LoadingIndicator());
    }

    return TFPageBackdrop(
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.profileEditTitle),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => context.pop(),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar Section
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: GestureDetector(
                    // 服务器关闭头像上传时
                    onTap: FeatureFlags.instance.filesAvatar
                        ? _selectAvatar
                        : null,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.outline.withValues(alpha: 0.2),
                              width: 3,
                            ),
                          ),
                          child: _selectedAvatar != null
                              ? CircleAvatar(
                                  radius: 60,
                                  backgroundImage:
                                      kIsWeb && _selectedAvatar!.bytes != null
                                      ? MemoryImage(_selectedAvatar!.bytes!)
                                      : (_selectedAvatar!.path != null
                                            ? FileImage(
                                                    File(
                                                      _selectedAvatar!.path!,
                                                    ),
                                                  )
                                                  as ImageProvider
                                            : null),
                                )
                              : ProfilePictureWidget(
                                  avatarUrl: _currentUser!.avatar,
                                  radius: 60,
                                ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colorScheme.surface,
                                width: 3,
                              ),
                            ),
                            padding: const EdgeInsets.all(10),
                            child: Icon(
                              Symbols.edit,
                              size: 20,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Basic Info Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profileEditBasicInfo,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Username (readonly)
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: l10n.profileEditUsername,
                        helperText: l10n.profileEditUsernameCannotChange,
                        prefixIcon: const Icon(Symbols.person),
                        prefixText: '@',
                      ),
                      initialValue: _currentUser!.username,
                      readOnly: true,
                    ),

                    const SizedBox(height: 16),

                    // Email
                    TextField(
                      decoration: InputDecoration(
                        labelText: l10n.profileEditEmail,
                        prefixIcon: const Icon(Symbols.email),
                      ),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 8),

                    // 邮箱是否公开
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.accountPublicEmailTitle),
                      subtitle: Text(l10n.accountPublicEmailDesc),
                      value: _publicEmail,
                      onChanged: (value) =>
                          setState(() => _publicEmail = value),
                    ),

                    // 是否展示已读状态
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.accountReadStatusTitle),
                      subtitle: Text(l10n.accountReadStatusDesc),
                      value: _showReadStatus,
                      onChanged: (value) =>
                          setState(() => _showReadStatus = value),
                    ),

                    // 是否展示在线状态
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.accountOnlineStatusTitle),
                      subtitle: Text(l10n.accountOnlineStatusDesc),
                      value: _showOnlineStatus,
                      onChanged: (value) =>
                          setState(() => _showOnlineStatus = value),
                    ),

                    const SizedBox(height: 8),

                    // Bio / Personal Sign
                    TextField(
                      decoration: InputDecoration(
                        labelText: l10n.profileEditBio,
                        hintText: l10n.profileEditBioPlaceholder,
                        prefixIcon: const Icon(Symbols.chat_bubble),
                      ),
                      controller: _bioController,
                    ),

                    const SizedBox(height: 16),

                    // Introduction
                    TextField(
                      decoration: InputDecoration(
                        labelText: l10n.profileEditIntroduction,
                        hintText: l10n.profileEditIntroductionPlaceholder,
                        prefixIcon: const Icon(Symbols.article),
                        alignLabelWithHint: true,
                      ),
                      controller: _introductionController,
                      maxLines: 6,
                    ),

                    const SizedBox(height: 16),

                    // Change password
                    OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.changePassword),
                      icon: const Icon(Symbols.password),
                      label: Text(l10n.changePasswordTitle),
                    ),

                    const SizedBox(height: 24),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isSubmitting ? null : _saveProfile,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Symbols.save),
                        label: Text(l10n.profileEditSaveChanges),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
