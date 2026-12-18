import 'dart:convert' show utf8;
import 'dart:io' show File, Platform;
import 'dart:async';
import 'package:flutter/material.dart';

import '../utils/haptics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:file_picker/file_picker.dart';
import '../models/file_task.dart';
import '../providers/task/task_manager_provider.dart';
import '../services/api/tf_api_client.dart';
import '../services/clipboard_attachment_service.dart';
import '../services/auth_state.dart';
import '../services/chat_ws_service.dart';
import '../services/feature_flags.dart';
import 'app_alert_dialog.dart';
import 'server_file_picker_sheet.dart';
import 'stickers/sticker_autocomplete.dart';
import 'stickers/sticker_picker_enhanced.dart';
import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import '../models/message_model.dart';
import '../models/settings_service.dart';
import '../utils/file_type_detector.dart';
import '../utils/message_text.dart';
import '../utils/clipboard_utils.dart';
import 'mention_text_field.dart';
import 'voice_record_bar.dart';
import 'ui/glass_surface.dart';

class ChatInputBar extends StatefulWidget {
  final String roomId;
  final TextEditingController controller;
  final VoidCallback onSend;
  final Function(PlatformFile file, MessageType type)? onFilePicked;

  /// 选择服务端已上传的文件直接发送
  final Future<void> Function(
    Map<String, dynamic> serverFile,
    MessageType type,
  )?
  onServerFilePicked;

  /// 录音完成后回调（临时文件路径 + 时长毫秒）
  final Future<void> Function(String path, int durationMs)? onVoiceRecorded;

  final List<MentionUser> mentionUsers;
  final ChatMessage? actionMessage;
  final bool actionIsForward;
  final VoidCallback? onClearAction;

  /// When true (default), Ctrl+V / Cmd+V will automatically detect and upload
  /// files from the clipboard instead of pasting text.
  final bool enableClipboardUpload;

  /// Optional override for server max plain-text message length.
  final int? maxMessageLength;

  /// 打开聊天时自动聚焦输入框（进入会话即可直接打字）
  ///
  /// 只有桌面端生效（汪昱帆你就没有想过移动端会被软键盘盖住吗？）
  final bool autofocus;

  /// 测试注入
  @visibleForTesting
  static bool? debugForceAutofocusSupported;

  const ChatInputBar({
    super.key,
    this.roomId = '',
    required this.controller,
    required this.onSend,
    this.onFilePicked,
    this.onServerFilePicked,
    this.onVoiceRecorded,
    this.mentionUsers = const [],
    this.actionMessage,
    this.actionIsForward = false,
    this.onClearAction,
    this.enableClipboardUpload = true,
    this.maxMessageLength,
    this.autofocus = false,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  bool _isExpanded = false;
  bool _isVoiceMode = false;
  late final FocusNode _inputFocusNode;

  /// @ 提及与贴纸自动补全
  final LayerLink _inputLayerLink = LayerLink();
  Timer? _typingTimer;
  bool _typingActive = false;

  @override
  void initState() {
    super.initState();
    _inputFocusNode = FocusNode(onKeyEvent: _handleInputKeyEvent);
    if (_shouldAutofocus) _focusInputSoon(force: true);
    widget.controller.addListener(_handleTypingChanged);
    // 表情面板
    SettingsService.instance.addListener(_onSettingsChanged);
    // 贴纸功能
    FeatureFlags.instance.addListener(_onFlagsChanged);
  }

  /// 桌面端自动聚焦
  bool get _shouldAutofocus =>
      widget.autofocus &&
      (ChatInputBar.debugForceAutofocusSupported ?? _platformSupportsAutofocus);

  static bool get _platformSupportsAutofocus {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  /// 等首帧布局完成再请求焦点
  ///
  /// [force] 为 false 时不会从别的输入框抢焦点
  void _focusInputSoon({bool force = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!force && _anotherTextInputHasFocus) return;
      _inputFocusNode.requestFocus();
    });
  }

  bool get _anotherTextInputHasFocus {
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null || identical(primary, _inputFocusNode)) return false;
    final context = primary.context;
    if (context == null) return false;
    return context.widget is EditableText ||
        context.findAncestorStateOfType<EditableTextState>() != null;
  }

  @override
  void dispose() {
    SettingsService.instance.removeListener(_onSettingsChanged);
    FeatureFlags.instance.removeListener(_onFlagsChanged);
    widget.controller.removeListener(_handleTypingChanged);
    _typingTimer?.cancel();
    if (_typingActive) ChatWsService.instance.sendTyping(widget.roomId, false);
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  void _onFlagsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant ChatInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roomId != widget.roomId) {
      // 宽屏/桌面端切换会话不会重建
      if (_shouldAutofocus) _focusInputSoon();
      _typingTimer?.cancel();
      if (_typingActive) {
        ChatWsService.instance.sendTyping(oldWidget.roomId, false);
        _typingActive = false;
      }
      if (widget.controller.text.trim().isNotEmpty) {
        _handleTypingChanged();
      }
    }
  }

  void _handleTypingChanged() {
    if (!AuthState.instance.isLoggedIn) return;
    final hasText = widget.controller.text.trim().isNotEmpty;
    _typingTimer?.cancel();
    _typingTimer = null;
    if (!hasText) {
      _stopTyping();
      return;
    }
    if (!_typingActive) {
      ChatWsService.instance.sendTyping(widget.roomId, true);
      _typingActive = true;
    }
    // 输入停顿 3 秒后自动停止
    // 不不不3秒太短了还是6秒吧
    _typingTimer = Timer(const Duration(seconds: 6), _stopTyping);
  }

  void _stopTyping() {
    _typingTimer?.cancel();
    if (!_typingActive) return;
    ChatWsService.instance.sendTyping(widget.roomId, false);
    _typingActive = false;
  }

  KeyEventResult _handleInputKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final keyboard = HardwareKeyboard.instance;
    final controlOrMeta = keyboard.isControlPressed || keyboard.isMetaPressed;
    if (event.logicalKey == LogicalKeyboardKey.keyV &&
        controlOrMeta &&
        !keyboard.isShiftPressed &&
        !keyboard.isAltPressed) {
      if (FeatureFlags.instance.filesUpload &&
          widget.enableClipboardUpload &&
          widget.onFilePicked != null) {
        _handleClipboardPaste();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (event.logicalKey != LogicalKeyboardKey.enter &&
        event.logicalKey != LogicalKeyboardKey.numpadEnter) {
      return KeyEventResult.ignored;
    }

    final value = widget.controller.value;
    if (value.composing.isValid && !value.composing.isCollapsed) {
      return KeyEventResult.ignored;
    }

    final sendMode = SettingsService.instance.getValue<String>(
      'sendMode',
      'enter',
    );
    final shouldSend = sendMode == 'ctrlEnter'
        ? controlOrMeta && !keyboard.isShiftPressed && !keyboard.isAltPressed
        : !controlOrMeta && !keyboard.isShiftPressed && !keyboard.isAltPressed;

    if (shouldSend) {
      if (value.text.trim().isNotEmpty || widget.actionIsForward) {
        Haptics.light();
        widget.onSend();
      }
      return KeyEventResult.handled;
    }

    if (sendMode == 'enter' && controlOrMeta) {
      _insertNewline();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _handleClipboardPaste() async {
    final service = ClipboardAttachmentService.instance;
    final files = await service.checkAndReadFiles();

    if (files.isNotEmpty) {
      for (final file in files) {
        final header = file.bytes;
        final detected = detectFileType(header, fallbackName: file.fileName);
        final messageType = switch (detected) {
          DetectedFileType.png ||
          DetectedFileType.jpg ||
          DetectedFileType.gif ||
          DetectedFileType.bmp ||
          DetectedFileType.svg ||
          DetectedFileType.tgs ||
          DetectedFileType.webp => MessageType.image,
          DetectedFileType.unknown => _messageTypeFromExtension(file.fileName),
        };

        final platformFile = PlatformFile(
          name: file.fileName,
          size: file.fileSize,
          bytes: file.bytes,
        );
        widget.onFilePicked?.call(platformFile, messageType);
      }
    } else {
      final text = await readTextFromClipboard();
      if (text == null || text.isEmpty || !mounted) return;
      final limit =
          widget.maxMessageLength ?? TfApiClient.instance.cachedMaxMessageLength;
      final canUploadAsFile =
          FeatureFlags.instance.filesUpload &&
          widget.enableClipboardUpload &&
          widget.onFilePicked != null;
      if (canUploadAsFile && limit != null && limit > 0 && text.length > limit) {
        final l10n = AppLocalizations.of(context)!;
        final choice = await showTouchFishInfoDialog<String>(
          context,
          title: l10n.chatPasteLongTextTitle,
          message: l10n.chatPasteLongTextBody(text.length, limit),
          actions: [
            TouchFishDialogAction<String>(
              label: l10n.chatPasteAsPlainText,
              result: 'text',
            ),
            TouchFishDialogAction<String>(
              label: l10n.chatPasteAsFile,
              result: 'file',
              isPrimary: true,
            ),
          ],
        );
        if (!mounted || choice == null) return;
        if (choice == 'file') {
          final bytes = Uint8List.fromList(utf8.encode(text));
          final platformFile = PlatformFile(
            name: 'pasted_text_${DateTime.now().millisecondsSinceEpoch}.txt',
            size: bytes.length,
            bytes: bytes,
          );
          widget.onFilePicked!(platformFile, MessageType.file);
          return;
        }
      }
      final value = widget.controller.value;
      final selection = value.selection;
      final start = selection.isValid ? selection.start : value.text.length;
      final end = selection.isValid ? selection.end : value.text.length;
      widget.controller.value = value.copyWith(
        text: value.text.replaceRange(start, end, text),
        selection: TextSelection.collapsed(offset: start + text.length),
        composing: TextRange.empty,
      );
    }
  }

  void _insertNewline() {
    final value = widget.controller.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    widget.controller.value = value.copyWith(
      text: value.text.replaceRange(start, end, '\n'),
      selection: TextSelection.collapsed(offset: start + 1),
      composing: TextRange.empty,
    );
  }

  /// 输入框行数上限
  int _maxInputLines(BuildContext context) {
    final lineHeight = MediaQuery.textScalerOf(context).scale(16) * 1.4;
    final budget = MediaQuery.sizeOf(context).height * 0.30;
    return (budget / lineHeight).floor().clamp(2, 5);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final showSticker = FeatureFlags.instance.sticker;
    final showFiles = FeatureFlags.instance.filesUpload;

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMessageActionPreview(context),
              _UploadProgressStrip(roomId: widget.roomId),
              // Main input row
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Expand/Collapse / leave voice mode button
                  IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _isVoiceMode
                          ? const Icon(
                              Symbols.keyboard_return,
                              key: ValueKey('voice-leave'),
                            )
                          : Icon(
                              _isExpanded ? Symbols.close : Symbols.add,
                              key: ValueKey(_isExpanded),
                            ),
                    ),
                    tooltip: _isVoiceMode
                        ? l10n.voiceLeaveVoiceMode
                        : _isExpanded
                        ? l10n.chatInputCollapse
                        : l10n.chatInputExpand,
                    onPressed: () {
                      if (_isVoiceMode) {
                        setState(() => _isVoiceMode = false);
                        return;
                      }
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                  ),
                  if (!_isVoiceMode && FeatureFlags.instance.filesUpload)
                    IconButton(
                      icon: const Icon(Symbols.attach_file),
                      tooltip: l10n.chatInputAttachment,
                      onPressed: _showAttachmentSheet,
                    ),
                  Expanded(
                    child: _isVoiceMode
                        ? VoiceRecordBar(
                            onRecorded: widget.onVoiceRecorded!,
                            enabled: !widget.actionIsForward,
                          )
                        : Stack(
                            children: [
                              MentionTextField(
                                controller: widget.controller,
                                focusNode: _inputFocusNode,
                                mentionUsers: widget.mentionUsers,
                                layerLink: _inputLayerLink,
                                maxLines: _maxInputLines(context),
                                minLines: 1,
                                keyboardType: TextInputType.multiline,
                                textInputAction: TextInputAction.newline,
                                textAlign: TextAlign.left,
                                decoration: InputDecoration(
                                  hintText: l10n.chatInputPlaceholder,
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                              // 贴纸自动补全 稳定锚（）（）（）（:prefix+ ）
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: StickerInputHelper(
                                    controller: widget.controller,
                                    focusNode: _inputFocusNode,
                                    layerLink: _inputLayerLink,
                                    onStickerSelected: (_) {},
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (!_isVoiceMode &&
                      FeatureFlags.instance.filesUpload &&
                      widget.onVoiceRecorded != null &&
                      SettingsService.instance.getValue<bool>(
                        'chatVoiceButtonInInputBar',
                        true,
                      ))
                    IconButton(
                      icon: const Icon(Symbols.mic),
                      tooltip: l10n.voiceHoldToRecord,
                      onPressed: _enterVoiceMode,
                    ),
                  if (!_isVoiceMode)
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: widget.controller,
                      builder: (context, value, _) {
                        final canSend =
                            value.text.trim().isNotEmpty ||
                            widget.actionIsForward;
                        return IconButton(
                          icon: const Icon(Icons.send),
                          color: canSend
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.38,
                                ),
                          tooltip: canSend ? l10n.chatSendAction : null,
                          onPressed: canSend
                              ? () {
                                  Haptics.light();
                                  widget.onSend();
                                }
                              : null,
                        );
                      },
                    ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _isExpanded
                    ? DefaultTabController(
                        length: (showFiles ? 1 : 0) + (showSticker ? 1 : 0) + 1,
                        child: Container(
                          height: 300,
                          margin: const EdgeInsets.only(top: 8, bottom: 3),
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 1,
                              color: colorScheme.outline.withValues(alpha: 0.3),
                            ),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(24),
                            ),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: TabBar(
                                  tabs: [
                                    // 服务器关闭文件上传
                                    if (showFiles)
                                      Tab(text: l10n.chatFunctionTabFiles),
                                    if (showSticker)
                                      Tab(text: l10n.chatFunctionTabEmoji),
                                    Tab(text: l10n.chatFunctionTabSpecial),
                                  ],
                                  labelStyle: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  unselectedLabelStyle: const TextStyle(
                                    fontSize: 13,
                                  ),
                                  indicatorSize: TabBarIndicatorSize.label,
                                  labelColor: colorScheme.primary,
                                  unselectedLabelColor:
                                      colorScheme.onSurfaceVariant,
                                  indicatorPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  dividerColor: Colors.transparent,
                                  tabAlignment: TabAlignment.center,
                                  splashFactory: NoSplash.splashFactory,
                                ),
                              ),
                              const Divider(height: 1),
                              Expanded(
                                child: TabBarView(
                                  children: [
                                    if (showFiles)
                                      _buildFilesTab(colorScheme, l10n),
                                    if (showSticker) _buildEmojiTab(),
                                    _buildSpecialMessagesTab(colorScheme, l10n),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageActionPreview(BuildContext context) {
    final message = widget.actionMessage;
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final accent = widget.actionIsForward
        ? colorScheme.tertiary
        : colorScheme.primary;
    return AnimatedSwitcher(
      duration: TFMotion.respecting(context, TFMotion.base),
      switchInCurve: TFMotion.standard,
      switchOutCurve: TFMotion.exit,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.2),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            axisAlignment: -1,
            child: child,
          ),
        ),
      ),
      child: message == null
          ? const SizedBox.shrink(key: ValueKey('no-message-action'))
          : Container(
              key: ValueKey(
                '${widget.actionIsForward ? 'forward' : 'reply'}-${message.id}',
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: TFSpace.lg,
                vertical: TFSpace.sm,
              ),
              margin: const EdgeInsets.all(TFSpace.sm),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(TFRadius.xl),
                border: Border.all(color: accent.withValues(alpha: 0.28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        widget.actionIsForward
                            ? Symbols.forward
                            : Symbols.reply,
                        size: 18,
                        color: accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.actionIsForward
                              ? l10n.messageActionForward
                              : l10n.messageReplyingTo(
                                  message.isMe
                                      ? l10n.chatMeLabel
                                      : message.senderName ??
                                            l10n.commonUnknown,
                                ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: accent,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox.square(
                        dimension: 24,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: widget.onClearAction,
                          tooltip: l10n.messageReplyDismiss,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 26),
                    child: Text(
                      messagePlainText(message, l10n),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildFilesTab(ColorScheme colorScheme, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.folder_open,
            size: 40,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.chatFunctionTabFilesHint,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _showAttachmentSheet,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.chatFunctionPickFile),
          ),
          if (widget.onServerFilePicked != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _handleServerFilePick,
              icon: const Icon(Symbols.cloud_done, size: 18),
              label: Text(l10n.chatInputPickServerFile),
            ),
          ],
        ],
      ),
    );
  }

  MessageType _messageTypeFromServerFile(Map<String, dynamic> file) {
    final mime = (file['mime_type'] as String? ?? '').toLowerCase();
    if (mime.startsWith('image/')) return MessageType.image;
    if (mime.startsWith('video/')) return MessageType.video;
    if (mime.startsWith('audio/')) return MessageType.audio;
    return _messageTypeFromExtension(file['file_name'] as String? ?? '');
  }

  Future<void> _handleServerFilePick() async {
    final file = await showServerFilePicker(context);
    if (file == null || !mounted || widget.onServerFilePicked == null) return;
    await widget.onServerFilePicked!(file, _messageTypeFromServerFile(file));
  }

  Widget _buildEmojiTab() {
    final showRecent = SettingsService.instance.getValue<bool>(
      'chatStickerRecentTab',
      true,
    );
    return StickerPickerEnhanced(
      showRecentTab: showRecent,
      compact: true,
      onPick: (pack, sticker) {
        _insertText(':${pack.prefix}+${sticker.slug}:');
      },
    );
  }

  void _insertText(String value) {
    final selection = widget.controller.selection;
    final start = selection.start < 0
        ? widget.controller.text.length
        : selection.start;
    final end = selection.end < 0
        ? widget.controller.text.length
        : selection.end;
    widget.controller.value = widget.controller.value.copyWith(
      text: widget.controller.text.replaceRange(start, end, value),
      selection: TextSelection.collapsed(offset: start + value.length),
    );
  }

  MessageType _messageTypeFromExtension(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
      case 'jpg':
      case 'jpeg':
      case 'gif':
      case 'bmp':
      case 'svg':
      case 'tgs':
      case 'webp':
        return MessageType.image;
      case 'mp4':
      case 'webm':
      case 'mkv':
      case 'avi':
      case 'mov':
      case 'flv':
      case 'wmv':
        return MessageType.video;
      case 'mp3':
      case 'wav':
      case 'flac':
      case 'ogg':
      case 'aac':
      case 'm4a':
      case 'wma':
        return MessageType.audio;
      default:
        return MessageType.file;
    }
  }

  void _enterVoiceMode() {
    setState(() {
      _isVoiceMode = true;
      _isExpanded = false;
    });
  }

  Widget _buildSpecialMessagesTab(
    ColorScheme colorScheme,
    AppLocalizations l10n,
  ) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.smart_toy_outlined,
            size: 40,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.chatFunctionTabSpecialHint,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
          ),
          if (widget.onVoiceRecorded != null &&
              FeatureFlags.instance.filesUpload) ...[
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: _enterVoiceMode,
              icon: const Icon(Symbols.mic, size: 18),
              label: Text(l10n.voiceRecordVoice),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showAttachmentSheet() async {
    if (!FeatureFlags.instance.filesUpload) return;
    final l10n = AppLocalizations.of(context)!;
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Symbols.image),
              title: Text(l10n.mediaPickImage),
              onTap: () => Navigator.pop(sheetContext, 'image'),
            ),
            ListTile(
              leading: const Icon(Symbols.videocam),
              title: Text(l10n.mediaPickVideo),
              onTap: () => Navigator.pop(sheetContext, 'video'),
            ),
            ListTile(
              leading: const Icon(Symbols.audiotrack),
              title: Text(l10n.mediaPickAudio),
              onTap: () => Navigator.pop(sheetContext, 'audio'),
            ),
            ListTile(
              leading: const Icon(Symbols.file_upload),
              title: Text(l10n.chatInputUploadFile),
              onTap: () => Navigator.pop(sheetContext, 'file'),
            ),
          ],
        ),
      ),
    );
    if (selected != null) await _handleAttachment(selected);
  }

  Future<void> _handleAttachment(String type) async {
    FilePickerResult? result;

    switch (type) {
      case 'image':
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
        if (result != null && widget.onFilePicked != null) {
          final file = result.files.single;
          if (file.bytes != null || file.path != null) {
            widget.onFilePicked!(file, MessageType.image);
          }
        }
        break;

      case 'video':
        result = await FilePicker.platform.pickFiles(
          type: FileType.video,
          allowMultiple: false,
          withData: kIsWeb,
        );
        if (result != null && widget.onFilePicked != null) {
          if (kIsWeb && result.files.single.bytes != null) {
            widget.onFilePicked!(result.files.single, MessageType.video);
          } else if (!kIsWeb && result.files.single.path != null) {
            widget.onFilePicked!(result.files.single, MessageType.video);
          }
        }
        break;

      case 'audio':
        result = await FilePicker.platform.pickFiles(
          type: FileType.audio,
          allowMultiple: false,
          withData: kIsWeb,
        );
        if (result != null && widget.onFilePicked != null) {
          if (kIsWeb && result.files.single.bytes != null) {
            widget.onFilePicked!(result.files.single, MessageType.audio);
          } else if (!kIsWeb && result.files.single.path != null) {
            widget.onFilePicked!(result.files.single, MessageType.audio);
          }
        }
        break;

      case 'file':
        result = await FilePicker.platform.pickFiles(
          type: FileType.any,
          allowMultiple: false,
          withData: kIsWeb,
        );
        if (result != null && widget.onFilePicked != null) {
          final file = result.files.single;
          if ((kIsWeb && file.bytes != null) ||
              (!kIsWeb && file.path != null)) {
            final Uint8List header = kIsWeb
                ? file.bytes!
                : Uint8List.fromList(
                    await File(file.path!).openRead(0, 4096).first,
                  );
            final detected = detectFileType(header, fallbackName: file.name);
            final messageType = switch (detected) {
              DetectedFileType.png ||
              DetectedFileType.jpg ||
              DetectedFileType.gif ||
              DetectedFileType.bmp ||
              DetectedFileType.svg ||
              DetectedFileType.tgs ||
              DetectedFileType.webp => MessageType.image,
              DetectedFileType.unknown => _messageTypeFromExtension(file.name),
            };

            widget.onFilePicked!(file, messageType);
          }
        }
        break;
    }
  }
}

/// 输入框上方的附件上传进度条
class _UploadProgressStrip extends ConsumerWidget {
  final String roomId;

  const _UploadProgressStrip({required this.roomId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(taskManagerProvider).where((task) {
      return task.roomId == roomId &&
          task.type == FileTaskType.upload &&
          (task.status == FileTaskStatus.preparing ||
              task.status == FileTaskStatus.transferring);
    }).toList();
    if (active.isEmpty) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final task in active)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Icon(
                    Symbols.file_upload,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          task.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: task.progress,
                            minHeight: 3,
                            backgroundColor:
                                colorScheme.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    task.progressLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
