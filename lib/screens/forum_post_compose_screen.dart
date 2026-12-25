import 'dart:async';

import 'package:file_picker/file_picker.dart';
import '../services/clipboard_attachment_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mime/mime.dart';
import '../l10n/app_localizations.dart';
import 'draft_box_screen.dart';
import '../models/user_profile.dart';
import '../services/api/tf_api_client.dart';
import '../services/api/api_error_localization.dart';
import '../services/auth_state.dart';
import '../services/file_service.dart';
import '../services/image_compression_service.dart';
import '../services/snackbar_service.dart';
import '../widgets/account/profile_picture.dart';
import '../widgets/mention_text_field.dart';
import '../utils/talker.dart';
import '../utils/clipboard_utils.dart';
import '../utils/wide_screen_helper.dart';
import '../models/file_attachment.dart';
import '../services/draft_service.dart';
import '../services/forum_data_bus.dart';
import '../widgets/app_alert_dialog.dart';
import '../widgets/file_attachment_view.dart';
import '../widgets/stickers/sticker_picker_enhanced.dart';

class ForumPostComposeSheet extends StatefulWidget {
  final String forumId;
  final String? initialContent;
  final bool isReply;
  final String? postId;
  final ValueChanged<String>? onContentChanged;

  /// true 时以整页（自带 Scaffold），false 时按弹层
  final bool asPage;

  const ForumPostComposeSheet({
    super.key,
    required this.forumId,
    this.initialContent,
    this.isReply = false,
    this.postId,
    this.onContentChanged,
    this.asPage = false,
  });
  static Future<bool?> show(
    BuildContext context, {
    required String forumId,
    String? initialContent,
    bool isReply = false,
    String? postId,
    ValueChanged<String>? onContentChanged,
  }) {
    // 整页而不是弹层
    // 编辑长文时弹层会被键盘压缩
    return Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (context) => ForumPostComposeSheet(
          forumId: forumId,
          initialContent: initialContent,
          isReply: isReply,
          postId: postId,
          onContentChanged: onContentChanged,
          asPage: true,
        ),
      ),
    );
  }

  /// 提交成功后广播「哪些帖子变了」：
  /// 回复只影响被回复的那一篇，新帖影响整张列表（`null`）。
  @visibleForTesting
  static String? busPostIdAfterSubmit({
    required bool isReply,
    required int? postId,
  }) => isReply ? postId?.toString() : null;

  @override
  State<ForumPostComposeSheet> createState() => _ForumPostComposeSheetState();
}

class _ForumPostComposeSheetState extends State<ForumPostComposeSheet> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final List<MentionUser> _mentionUsers = [];

  final _currentUser =
      AuthState.instance.currentUser ?? UserProfileDemoData.getDemoProfile('1');
  bool _isSubmitting = false;
  bool _isUploadingAttachment = false;
  final List<FileAttachment> _attachments = [];
  late final FocusNode _clipboardFocusNode;
  Timer? _draftTimer;
  bool _didSubmit = false;

  String get _draftType => widget.isReply ? 'forum_comment' : 'forum_post';
  String get _draftId =>
      widget.isReply ? '${widget.forumId}/${widget.postId}' : widget.forumId;

  @override
  void initState() {
    super.initState();
    if (widget.initialContent != null) {
      _contentController.text = widget.initialContent!;
    }
    _clipboardFocusNode = FocusNode(onKeyEvent: _handleForumKeyEvent);
    _titleController.addListener(_scheduleDraftSave);
    _contentController.addListener(_scheduleDraftSave);
    if (widget.onContentChanged != null) {
      _contentController.addListener(_reportContentChange);
    }
    unawaited(_restoreDraft());
    _loadMentionUsers();
  }

  Future<void> _restoreDraft() async {
    final draft = await DraftService.instance.loadDraft(_draftType, _draftId);
    if (!mounted || draft == null) return;

    final draftTitle = draft['title'] as String? ?? '';
    final draftContent = draft['content'] as String? ?? '';
    final draftAttachmentCount = (draft['attachments'] is List)
        ? (draft['attachments'] as List).length
        : 0;
    final hasSomething =
        draftTitle.trim().isNotEmpty ||
        draftContent.trim().isNotEmpty ||
        draftAttachmentCount > 0;
    if (!hasSomething) return;

    final l10n = AppLocalizations.of(context)!;
    final previewSource = draftTitle.trim().isNotEmpty
        ? draftTitle.trim()
        : draftContent.trim();
    final preview = previewSource.length > 80
        ? '${previewSource.substring(0, 80)}…'
        : previewSource;
    final restore = await showTouchFishInfoDialog<bool>(
      context,
      title: l10n.forumDraftRestoreTitle,
      message: l10n.forumDraftRestoreBody(
        draftAttachmentCount > 0
            ? '$preview${l10n.forumDraftAttachmentSuffix(draftAttachmentCount)}'
            : preview,
      ),
      icon: Icons.restore_page_outlined,
      actions: [
        TouchFishDialogAction<bool>(
          label: l10n.forumDraftDiscardAction,
          result: false,
          isDestructive: true,
        ),
        TouchFishDialogAction<bool>(
          label: l10n.forumDraftRestoreAction,
          result: true,
          isPrimary: true,
        ),
      ],
    );
    if (!mounted) return;
    if (restore == false) {
      await DraftService.instance.clearDraft(_draftType, _draftId);
      return;
    }
    if (restore != true) return;

    if (_titleController.text.isEmpty) {
      _titleController.text = draftTitle;
    }
    if (_contentController.text.isEmpty) {
      _contentController.text = draftContent;
    }
    final attachments = draft['attachments'];
    if (!widget.isReply && attachments is List) {
      setState(() {
        _attachments
          ..clear()
          ..addAll(
            attachments.whereType<Map>().map(
              (item) => FileAttachment.fromMap(Map<String, dynamic>.from(item)),
            ),
          );
      });
    }
  }

  void _scheduleDraftSave() {
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 400), _saveDraft);
  }

  void _reportContentChange() {
    widget.onContentChanged?.call(_contentController.text);
  }

  Future<void> _saveDraft() =>
      DraftService.instance.saveDraft(_draftType, _draftId, {
        'title': _titleController.text,
        'content': _contentController.text,
        'attachments': _attachments
            .map(
              (file) => {
                'hash': file.hash,
                'file_name': file.fileName,
                if (file.fileSize != null) 'size': file.fileSize,
                if (file.mimeType != null) 'mime_type': file.mimeType,
              },
            )
            .toList(),
      });

  Future<void> _loadMentionUsers() async {
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;
    final rows = await TfApiClient.instance.getMentionCandidates(uid, password);
    final baseUrl = await TfApiClient.instance.getBaseUrl();
    if (!mounted) return;
    setState(() {
      _mentionUsers
        ..clear()
        ..addAll(
          rows.map((row) {
            final candidateUid = (row['uid'] as num).toInt();
            return MentionUser(
              id: candidateUid.toString(),
              username: row['username'] as String? ?? 'User $candidateUid',
              avatarUrl: '$baseUrl/avatar/get_avatar/user/$candidateUid',
            );
          }),
        );
    });
  }

  @override
  void dispose() {
    if (!_didSubmit && _draftTimer?.isActive == true) unawaited(_saveDraft());
    _draftTimer?.cancel();
    if (widget.onContentChanged != null) {
      _contentController.removeListener(_reportContentChange);
    }
    _clipboardFocusNode.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }
  Future<bool> _confirmDiscard() async {
    final hasContent =
        _titleController.text.trim().isNotEmpty ||
        _contentController.text.trim().isNotEmpty ||
        _attachments.isNotEmpty;
    if (!hasContent) return true;
    final l10n = AppLocalizations.of(context)!;
    final leave = await showTouchFishInfoDialog<bool>(
      context,
      title: l10n.forumComposeDiscardTitle,
      message: l10n.forumComposeDiscardBody,
      icon: Icons.edit_note_outlined,
      actions: [
        TouchFishDialogAction<bool>(
          label: l10n.forumComposeKeepEditing,
          result: false,
          isPrimary: true,
        ),
        TouchFishDialogAction<bool>(
          label: l10n.forumComposeDiscard,
          result: true,
          isDestructive: true,
        ),
      ],
    );
    return leave == true;
  }

  Future<void> _handleClose() async {
    if (!await _confirmDiscard()) return;
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final screenSize = MediaQuery.of(context).size;
    // 页模式下不再做"宽屏居中卡片"：整页布局自己撑满
    final isWide = !widget.asPage && WideScreenHelper.isWide(context);
    final viewInsets = MediaQuery.of(context).viewInsets;

    Widget content = PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!await _confirmDiscard()) return;
        if (!context.mounted) return;
        Navigator.pop(context);
      },
      child: Material(
        color: colorScheme.surface,
        borderRadius: isWide ? BorderRadius.circular(16) : null,
        clipBehavior: Clip.antiAlias,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isWide ? 600 : double.infinity,
            maxHeight: isWide ? screenSize.height * 0.8 : double.infinity,
          ),
          padding: EdgeInsets.only(bottom: viewInsets.bottom),
          child: Column(
            mainAxisSize: isWide ? MainAxisSize.min : MainAxisSize.max,
            children: [
              // Header bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _handleClose,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      icon: const Icon(Icons.close),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.isReply
                            ? l10n.forumComposeReply
                            : l10n.forumComposePost,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: (_isSubmitting || _isUploadingAttachment)
                          ? null
                          : _submit,
                      icon: _isSubmitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send, size: 18),
                      label: Text(l10n.forumPublish),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Body
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(0, 8, 16, 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
                          child: ProfilePictureWidget(
                            avatarUrl: _currentUser.avatar,
                            radius: 20,
                            fallbackText: _currentUser.username,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title field (hidden for reply mode)
                              if (!widget.isReply)
                                TextFormField(
                                  controller: _titleController,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                  decoration: InputDecoration(
                                    hintText: l10n.forumPostTitle,
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 0,
                                      vertical: 8,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (_contentController.text
                                            .trim()
                                            .isEmpty &&
                                        (value == null ||
                                            value.trim().isEmpty)) {
                                      return l10n.forumPostTitleRequired;
                                    }
                                    return null;
                                  },
                                ),
                              if (!widget.isReply) const Divider(height: 1),
                              if (!widget.isReply) const SizedBox(height: 4),
                              // Content field
                              MentionTextField(
                                focusNode: _clipboardFocusNode,
                                controller: _contentController,
                                mentionUsers: _mentionUsers,
                                style: Theme.of(context).textTheme.bodyLarge,
                                maxLines: null,
                                minLines: 6,
                                decoration: InputDecoration(
                                  hintText: l10n.forumPostContent,
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 0,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                              if (!widget.isReply &&
                                  _attachments.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                ..._attachments.map(
                                  (attachment) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: FileAttachmentView(
                                            attachment: attachment,
                                            allowAutomaticPreview: false,
                                            compact: true,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: _isSubmitting
                                              ? null
                                              : () {
                                                  setState(
                                                    () => _attachments.remove(
                                                      attachment,
                                                    ),
                                                  );
                                                  _scheduleDraftSave();
                                                },
                                          icon: const Icon(Icons.close),
                                          tooltip: l10n.forumAttachmentRemove,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _buildMarkdownToolbar(context, l10n),
            ],
          ),
        ),
      ),
    );

    if (widget.asPage) {
      return Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(child: content),
      );
    }
    if (isWide) {
      return Center(child: content);
    }
    return content;
  }

  Widget _buildMarkdownToolbar(BuildContext context, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 8,
      color: colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => _insertMarkdown('**', '**'),
                        icon: const Icon(Icons.format_bold, size: 20),
                        tooltip: l10n.forumMdBold,
                      ),
                      if (!widget.isReply)
                        IconButton(
                          onPressed: _isUploadingAttachment
                              ? null
                              : _pickAttachments,
                          icon: _isUploadingAttachment
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.attach_file, size: 20),
                          tooltip: l10n.forumComposeAttachFile,
                        ),
                      IconButton(
                        onPressed: () => _insertMarkdown('*', '*'),
                        icon: const Icon(Icons.format_italic, size: 20),
                        tooltip: l10n.forumMdItalic,
                      ),
                      IconButton(
                        onPressed: () => _insertMarkdown('~~', '~~'),
                        icon: const Icon(Icons.format_strikethrough, size: 20),
                        tooltip: l10n.forumMdStrikethrough,
                      ),
                      IconButton(
                        onPressed: () => _insertMarkdownPrefix('## '),
                        icon: const Icon(Icons.title, size: 20),
                        tooltip: l10n.forumMdHeading,
                      ),
                      IconButton(
                        onPressed: () => _insertMarkdownPrefix('- '),
                        icon: const Icon(Icons.format_list_bulleted, size: 20),
                        tooltip: l10n.forumMdList,
                      ),
                      IconButton(
                        onPressed: () => _insertMarkdownPrefix('> '),
                        icon: const Icon(Icons.format_quote, size: 20),
                        tooltip: l10n.forumMdQuote,
                      ),
                      IconButton(
                        onPressed: () => _insertMarkdown('`', '`'),
                        icon: const Icon(Icons.code, size: 20),
                        tooltip: l10n.forumMdCode,
                      ),
                      IconButton(
                        onPressed: () => _insertMarkdown('[', '](url)'),
                        icon: const Icon(Icons.link, size: 20),
                        tooltip: l10n.forumMdLink,
                      ),
                      IconButton(
                        onPressed: _openStickerPanel,
                        icon: const Icon(
                          Icons.sticky_note_2_outlined,
                          size: 20,
                        ),
                        tooltip: l10n.stickerMarketTitle,
                      ),
                      IconButton(
                        onPressed: _openDraftBox,
                        icon: const Icon(Icons.drafts_outlined, size: 20),
                        tooltip: l10n.draftsTitle,
                      ),
                    ],
                  ),
                ),
              ),
              // Markdown hint label
              Text(
                l10n.forumPostContentMarkdown,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openDraftBox() {
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute<void>(builder: (_) => const DraftBoxScreen()));
  }

  void _openStickerPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.5,
          child: StickerPickerEnhanced(
            onPick: (pack, sticker) {
              _insertText(':${pack.prefix}+${sticker.slug}:');
              Navigator.pop(sheetContext);
            },
          ),
        ),
      ),
    );
  }

  void _insertText(String value) {
    final sel = _contentController.selection;
    final start = sel.start < 0 ? _contentController.text.length : sel.start;
    final end = sel.end < 0 ? _contentController.text.length : sel.end;
    _contentController.value = _contentController.value.copyWith(
      text: _contentController.text.replaceRange(start, end, value),
      selection: TextSelection.collapsed(offset: start + value.length),
    );
  }

  void _insertMarkdown(String prefix, String suffix) {
    final text = _contentController.text;
    final sel = _contentController.selection;
    if (!sel.isValid) return;

    final selected = sel.isCollapsed ? '' : text.substring(sel.start, sel.end);
    final newText = '$prefix$selected$suffix';
    _contentController.value = TextEditingValue(
      text: text.replaceRange(sel.start, sel.end, newText),
      selection: TextSelection.collapsed(
        offset: sel.start + prefix.length + selected.length,
      ),
    );
  }

  void _insertMarkdownPrefix(String prefix) {
    final text = _contentController.text;
    final sel = _contentController.selection;
    if (!sel.isValid) return;

    int lineStart = sel.start;
    while (lineStart > 0 && text[lineStart - 1] != '\n') {
      lineStart--;
    }
    _contentController.value = TextEditingValue(
      text: text.replaceRange(lineStart, lineStart, prefix),
      selection: TextSelection.collapsed(offset: sel.start + prefix.length),
    );
  }

  KeyEventResult _handleForumKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.keyV) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    final controlOrMeta = keyboard.isControlPressed || keyboard.isMetaPressed;
    if (!controlOrMeta || keyboard.isShiftPressed || keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    // Ctrl+V detected with no modifiers besides Ctrl/Meta.
    _handleClipboardPasteForForum();
    return KeyEventResult.handled;
  }

  Future<void> _handleClipboardPasteForForum() async {
    final service = ClipboardAttachmentService.instance;
    final files = widget.isReply
        ? const <ClipboardFileData>[]
        : await service.checkAndReadFiles();
    if (!mounted) return;
    if (files.isEmpty) {
      // Clipboard only has text – insert it manually.
      final text = await readTextFromClipboard();
      if (text != null && text.isNotEmpty && mounted) {
        final value = _contentController.value;
        final selection = value.selection;
        final start = selection.isValid ? selection.start : value.text.length;
        final end = selection.isValid ? selection.end : value.text.length;
        _contentController.value = value.copyWith(
          text: value.text.replaceRange(start, end, text),
          selection: TextSelection.collapsed(offset: start + text.length),
          composing: TextRange.empty,
        );
      }
      return;
    }
    await _uploadClipboardFiles(files);
  }

  Future<void> _uploadClipboardFiles(List<ClipboardFileData> files) async {
    if (!mounted || _isUploadingAttachment) return;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;
    setState(() => _isUploadingAttachment = true);
    try {
      for (final file in files) {
        if (!mounted) return;
        final maxSize = await TfApiClient.instance.getMaxFileSize();
        if (maxSize != null && file.bytes.length > maxSize) {
          if (mounted) {
            TouchFishSnackbarService.instance.show(
              AppLocalizations.of(
                context,
              )!.storageFileTooLarge((maxSize / (1024 * 1024)).round()),
            );
          }
          continue;
        }
        // 图片先本地压缩再上传（省流量与存储，原图不出本机）。
        final prepared = await ImageCompressionService.instance
            .prepareForUpload(bytes: file.bytes, fileName: file.fileName);
        final uploadBytes = prepared?.bytes ?? file.bytes;
        final uploadName = prepared?.fileName ?? file.fileName;
        // 超过阈值的文件内部会走分块上传，避免把整个文件塞进一个加密请求。
        final hash = await FileService.instance.uploadBytes(
          uid: uid,
          password: password,
          fileName: uploadName,
          bytes: uploadBytes,
        );
        if (hash == null || hash.isEmpty || !mounted ||
            _attachments.any((file) => file.hash == hash)) {
          continue;
        }
        setState(() {
          _attachments.add(
            FileAttachment(
              hash: hash,
              fileName: uploadName,
              fileSize: uploadBytes.length,
              mimeType: lookupMimeType(uploadName),
            ),
          );
        });
        _scheduleDraftSave();
      }
    } catch (error, stackTrace) {
      talker.error('Forum clipboard upload failed', error, stackTrace);
      if (mounted) {
        TouchFishSnackbarService.instance.show(
          AppLocalizations.of(context)!.forumAttachmentFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingAttachment = false);
    }
  }

  Future<void> _pickAttachments() async {
    if (_isUploadingAttachment) return;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;
    setState(() => _isUploadingAttachment = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        withData: true,
        type: FileType.any,
      );
      if (!mounted || result == null || result.files.isEmpty) return;
      for (final file in result.files) {
        if (!mounted) return;
        final bytes = file.bytes;
        if (bytes == null) continue;
        final maxSize = await TfApiClient.instance.getMaxFileSize();
        if (maxSize != null && bytes.length > maxSize) {
          if (mounted) {
            TouchFishSnackbarService.instance.show(
              AppLocalizations.of(
                context,
              )!.storageFileTooLarge((maxSize / (1024 * 1024)).round()),
            );
          }
          continue;
        }
        // 图片先本地压缩再上传（省流量与存储，原图不出本机）。
        final prepared = await ImageCompressionService.instance
            .prepareForUpload(bytes: bytes, fileName: file.name);
        final uploadBytes = prepared?.bytes ?? bytes;
        final uploadName = prepared?.fileName ?? file.name;
        // 超过阈值的文件内部会走分块上传，避免把整个文件塞进一个加密请求。
        final hash = await FileService.instance.uploadBytes(
          uid: uid,
          password: password,
          fileName: uploadName,
          bytes: uploadBytes,
        );
        if (hash == null || hash.isEmpty || !mounted ||
            _attachments.any((file) => file.hash == hash)) {
          continue;
        }
        setState(() {
          _attachments.add(
            FileAttachment(
              hash: hash,
              fileName: uploadName,
              fileSize: uploadBytes.length,
              mimeType: lookupMimeType(uploadName),
            ),
          );
        });
        _scheduleDraftSave();
      }
    } catch (error, stackTrace) {
      talker.error('Forum attachment upload failed', error, stackTrace);
      if (mounted) {
        TouchFishSnackbarService.instance.show(
          AppLocalizations.of(context)!.forumAttachmentFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingAttachment = false);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || _isUploadingAttachment) return;
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    final hasContent = _contentController.text.trim().isNotEmpty;
    final hasTitle = widget.isReply || _titleController.text.trim().isNotEmpty;
    if (!hasContent && !hasTitle) {
      TouchFishSnackbarService.instance.show(l10n.forumPostContentRequired);
      return;
    }

    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    final fid = int.tryParse(widget.forumId);
    if (uid == null || password == null || fid == null) {
      Navigator.pop(context, false);
      return;
    }

    final pid = int.tryParse(widget.postId ?? '');
    if (widget.isReply && pid == null) {
      Navigator.pop(context, false);
      return;
    }

    // 提交即离
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final attachments = _attachments
        .map(
          (file) => {
            'hash': file.hash,
            'file_name': file.fileName,
            if (file.fileSize != null) 'size': file.fileSize,
            if (file.mimeType != null) 'mime_type': file.mimeType,
          },
        )
        .toList();
    final isReply = widget.isReply;
    final draftType = _draftType;
    final draftId = _draftId;
    final changedPostId = ForumPostComposeSheet.busPostIdAfterSubmit(
      isReply: isReply,
      postId: pid,
    );

    setState(() {
      _isSubmitting = true;
      _didSubmit = true;
    });
    _draftTimer?.cancel();
    Navigator.pop(context, true);
    unawaited(
      _submitInBackground(
        l10n: l10n,
        draftType: draftType,
        draftId: draftId,
        changedPostId: changedPostId,
        uid: uid,
        password: password,
        fid: fid,
        pid: pid,
        title: title,
        content: content,
        attachmentHashes: attachments.map((e) => e['hash'] as String).toList(),
        isReply: isReply,
        draftPayload: {
          'title': title,
          'content': content,
          'attachments': attachments,
        },
      ),
    );
  }

  Future<void> _submitInBackground({
    required AppLocalizations l10n,
    required String draftType,
    required String draftId,
    required String? changedPostId,
    required int uid,
    required String password,
    required int fid,
    required int? pid,
    required String title,
    required String content,
    required List<String> attachmentHashes,
    required bool isReply,
    required Map<String, dynamic> draftPayload,
  }) async {
    // 注意：不能用 context
    try {
      final success = isReply
          ? await TfApiClient.instance.addComment(
              uid,
              password,
              fid,
              pid!,
              content,
            )
          : await TfApiClient.instance.sendPost(
              uid,
              password,
              fid,
              title,
              content,
              attachmentHashes: attachmentHashes,
            );

      if (success) {
        await DraftService.instance.clearDraft(draftType, draftId);
        ForumDataBus.instance.notifyPostsChanged(
          postId: changedPostId,
          listChanged: changedPostId == null,
        );
        TouchFishSnackbarService.instance.show(
          isReply ? l10n.forumCommentSuccess : l10n.forumPostSuccess,
        );
      } else {
        await DraftService.instance.saveDraft(draftType, draftId, draftPayload);
        TouchFishSnackbarService.instance.show(
          apiFailureMessageWithL10n(l10n, l10n.forumPostFailed),
        );
      }
    } catch (e) {
      talker.error('_submit post failed', e);
      await DraftService.instance.saveDraft(draftType, draftId, draftPayload);
      TouchFishSnackbarService.instance.show(
        apiFailureMessageWithL10n(l10n, l10n.forumPostFailed),
      );
    }
  }
}
