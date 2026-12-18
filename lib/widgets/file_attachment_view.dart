import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../services/browser_service.dart'; // 现在我们用内置浏览器看了
import '../l10n/app_localizations.dart';
import '../models/file_attachment.dart';
import '../models/settings_service.dart';
import '../providers/task/task_manager_provider.dart';
import '../services/api/tf_api_client.dart';
import '../services/auth_state.dart';
import '../utils/format.dart';
import '../services/file_download_service.dart';
import '../services/snackbar_service.dart';
import '../services/file_cache_service.dart';
import '../utils/blurhash_utils.dart';
import '../utils/haptics.dart';
import '../utils/talker.dart';
import '../theme/tokens.dart';
import 'app_context_menu.dart';
import 'media/audio_player.dart';
import 'media/image_error_view.dart';
import 'media/image_lightbox.dart';
import 'media/video_viewer.dart';
import 'optimized_image.dart';
import 'sheet_scaffold.dart';

class FileAttachmentView extends ConsumerStatefulWidget {
  final FileAttachment attachment;
  final String? sourceUrl;
  final Uint8List? bytes;
  final bool allowAutomaticPreview;
  final bool compact;

  /// 音频时长（毫秒），仅音频附件用于展示。
  final int? durationMs;

  /// 多图灯箱画廊条目（由聊天详情页收集）；为 null 时单图模式。
  final List<LightboxImageItem>? galleryItems;
  final int galleryIndex;

  const FileAttachmentView({
    super.key,
    required this.attachment,
    this.sourceUrl,
    this.bytes,
    this.allowAutomaticPreview = true,
    this.compact = false,
    this.durationMs,
    this.galleryItems,
    this.galleryIndex = 0,
  });

  @override
  ConsumerState<FileAttachmentView> createState() => _FileAttachmentViewState();
}

const int kTextAutoPreviewMaxBytes = 256 * 1024;
const int kTextPreviewMaxBytes = 64 * 1024;
const int kTextPreviewMaxChars = 32 * 1024;

class TextPreviewContent {
  final String text;
  final bool truncated;

  const TextPreviewContent({
    required this.text,
    required this.truncated,
  });
}

int _trimIncompleteUtf8Tail(List<int> bytes, int length) {
  if (length <= 0) return 0;
  var i = length - 1;
  var contCount = 0;
  while (i >= 0 && contCount < 3 && (bytes[i] & 0xC0) == 0x80) {
    contCount++;
    i--;
  }
  if (i < 0) {
    return length - contCount;
  }
  final lead = bytes[i];
  final int expectedLen;
  if ((lead & 0x80) == 0) {
    expectedLen = 1;
  } else if ((lead & 0xE0) == 0xC0) {
    expectedLen = 2;
  } else if ((lead & 0xF0) == 0xE0) {
    expectedLen = 3;
  } else if ((lead & 0xF8) == 0xF0) {
    expectedLen = 4;
  } else {
    return length;
  }
  return (length - i < expectedLen) ? i : length;
}

TextPreviewContent decodeTextPreviewBytes(
  List<int> bytes, {
  int maxBytes = kTextPreviewMaxBytes,
  int maxChars = kTextPreviewMaxChars,
  bool sourceTruncated = false,
}) {
  var truncatedByBytes = false;
  var sliceEnd = bytes.length;
  if (sliceEnd > maxBytes) {
    sliceEnd = maxBytes;
    truncatedByBytes = true;
  }
  if (truncatedByBytes || sourceTruncated) {
    sliceEnd = _trimIncompleteUtf8Tail(bytes, sliceEnd);
  }
  final effectiveBytes = sliceEnd == bytes.length
      ? bytes
      : (bytes is Uint8List
            ? Uint8List.sublistView(bytes, 0, sliceEnd)
            : bytes.sublist(0, sliceEnd));
  var text = utf8.decode(effectiveBytes, allowMalformed: true);
  var truncated = truncatedByBytes || sourceTruncated;
  if (text.length > maxChars) {
    var cut = maxChars;
    if (cut > 0 && cut < text.length) {
      final prev = text.codeUnitAt(cut - 1);
      if (prev >= 0xD800 && prev <= 0xDBFF) {
        cut--;
      }
    }
    text = text.substring(0, cut);
    truncated = true;
  }
  return TextPreviewContent(text: text, truncated: truncated);
}

bool shouldAutomaticallyPreviewFile({
  required FileAttachment attachment,
  required int limitMiB,
}) {
  final size = attachment.fileSize;
  if (!attachment.isPreviewable ||
      attachment.isPdf ||
      limitMiB <= 0 ||
      size == null) {
    return false;
  }
  final limitBytes = limitMiB * 1024 * 1024;
  final effectiveMaxBytes = attachment.isText
      ? min(limitBytes, kTextAutoPreviewMaxBytes)
      : limitBytes;
  return size <= effectiveMaxBytes;
}

class _FileAttachmentViewState extends ConsumerState<FileAttachmentView> {
  bool _previewRequested = false;
  bool _downloading = false;

  /// 磁盘缓存里已有该文件：省流量模式下也直接展示（零流量）
  bool _cachedLocally = false;

  /// 当前正在进行的下载任务 ID（用于行内显示真实进度）
  String? _activeTaskId;

  /// 接手（保存到我的文件）请求进行中
  bool _adopting = false;

  /// 右键位置，用于在指针处弹出桌面菜单
  Offset? _menuPosition;
  late FileAttachment _attachment;
  late Future<String> _urlFuture;

  @override
  void initState() {
    super.initState();
    _attachment = widget.attachment;
    _urlFuture = _previewUrl();
    if (_attachment.hash.isNotEmpty && _needsMetadata) {
      _resolveMetadata();
    }
    _checkLocalCache();
  }

  bool get _needsMetadata {
    if (_attachment.fileSize == null ||
        _attachment.mimeType == null ||
        _attachment.fileName == _attachment.hash) {
      return true;
    }
    return _attachment.isImage &&
        (_attachment.blurhash == null ||
            !_attachment.hasThumb ||
            _attachment.aspectRatio == null);
  }

  @override
  void didUpdateWidget(covariant FileAttachmentView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.attachment;
    final hasNewMetadata =
        (incoming.blurhash != null &&
            incoming.blurhash != _attachment.blurhash) ||
        (incoming.hasThumb && !_attachment.hasThumb) ||
        (incoming.width != null && incoming.width != _attachment.width) ||
        (incoming.height != null && incoming.height != _attachment.height);
    if (!hasNewMetadata) return;
    setState(() {
      _attachment = _attachment.copyWith(
        blurhash: incoming.blurhash,
        hasThumb: incoming.hasThumb ? true : null,
        width: incoming.width,
        height: incoming.height,
      );
    });
  }

  Future<void> _resolveMetadata() async {
    final resolved = await TfApiClient.instance.getFileMetadata(
      _attachment.hash,
    );
    if (resolved == null || !mounted) return;
    setState(() {
      // 只补空缺
      _attachment = _attachment.copyWith(
        fileName:
            _attachment.fileName == _attachment.hash &&
                resolved.fileName != _attachment.hash
            ? resolved.fileName
            : null,
        fileSize: _attachment.fileSize ?? resolved.fileSize,
        mimeType: _attachment.mimeType ?? resolved.mimeType,
        blurhash: _attachment.blurhash ?? resolved.blurhash,
        width: _attachment.width ?? resolved.width,
        height: _attachment.height ?? resolved.height,
        hasThumb: _attachment.hasThumb || resolved.hasThumb,
      );
    });
  }

  /// 本地已有内容
  bool get _hasLocalContent =>
      (widget.bytes?.isNotEmpty ?? false) || _cachedLocally;

  Future<void> _checkLocalCache() async {
    try {
      final url = await _urlFuture;
      if (url.isEmpty) return;
      final cached = await FileCacheService.instance.getFileFromCache(url);
      if (mounted && cached != null) {
        setState(() => _cachedLocally = true);
      }
    } catch (e) {
      talker.warning('check local cache failed', e);
    }
  }

  bool get _shouldPreview {
    if (!_attachment.isPreviewable || _attachment.isPdf) {
      return false;
    }
    if (_previewRequested) return true;
    if (widget.compact) return false;
    if (!widget.allowAutomaticPreview) return false;
    if (SettingsService.instance.getValue<bool>('dataSavingMode', false)) {
      if (!_hasLocalContent) return false;
      if (_attachment.isText) {
        final localSize = _attachment.fileSize ?? widget.bytes?.length;
        if (localSize != null && localSize > kTextAutoPreviewMaxBytes) {
          return false;
        }
      }
      return true;
    }
    final limitMiB = SettingsService.instance.getValue<int>(
      'automaticPreviewMaxMiB',
      10,
    );
    return shouldAutomaticallyPreviewFile(
      attachment: _attachment,
      limitMiB: limitMiB,
    );
  }

  Future<String> _url() async {
    if (widget.sourceUrl != null && widget.sourceUrl!.isNotEmpty) {
      return widget.sourceUrl!;
    }
    return TfApiClient.instance.getFileUrl(widget.attachment.hash);
  }

  Future<String> _previewUrl() {
    if (_attachment.isText && widget.bytes != null) {
      return Future.value(widget.sourceUrl ?? '');
    }
    return _url();
  }

  Future<void> _download() async {
    if (_downloading) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _downloading = true);
    try {
      final result = await downloadFile(
        await _url(),
        _attachment.fileName,
        taskManager: ref.read(taskManagerProvider.notifier),
      );
      if (!mounted) return;
      _activeTaskId = result.taskId;
      if (result.cancelled) return;
      TouchFishSnackbarService.instance.show(
        result.succeeded
            ? result.savedPath == null
                  ? l10n.fileDownloadStarted
                  : l10n.fileDownloadSaved(result.savedPath!)
            : l10n.fileDownloadFailed,
      );
    } catch (_) {
      if (mounted) {
        TouchFishSnackbarService.instance.show(l10n.fileDownloadFailed);
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _saveToLocal() async {
    if (_downloading) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _downloading = true);
    try {
      final url = await _url();
      // 浏览器没有可写目录
      if (kIsWeb) {
        final result = await downloadFile(url, _attachment.fileName);
        if (!mounted) return;
        TouchFishSnackbarService.instance.show(
          result.succeeded ? l10n.fileDownloadStarted : l10n.fileDownloadFailed,
        );
        return;
      }
      final file = await FileCacheService.instance.saveFilePermanently(
        url,
        _attachment.fileName,
      );
      if (!mounted) return;
      if (file != null) {
        TouchFishSnackbarService.instance.show(
          l10n.fileDownloadSaved(file.path),
        );
      } else {
        TouchFishSnackbarService.instance.show(l10n.fileDownloadFailed);
      }
    } catch (e) {
      if (mounted) {
        TouchFishSnackbarService.instance.show(l10n.fileDownloadFailed);
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  /// 附件操作菜单项
  List<Widget> _menuTiles(BuildContext sheetContext) {
    final l10n = AppLocalizations.of(context)!;
    return [
      ListTile(
        leading: const Icon(Symbols.download),
        title: Text(l10n.fileDownload),
        onTap: () {
          Navigator.pop(sheetContext);
          _download();
        },
      ),
      if (!kIsWeb)
        ListTile(
          leading: const Icon(Symbols.save),
          title: Text(l10n.fileSaveToLocal),
          subtitle: Text(l10n.fileSaveToLocalDescription),
          onTap: () {
            Navigator.pop(sheetContext);
            _saveToLocal();
          },
        ),
      if (_attachment.canAdopt)
        ListTile(
          leading: const Icon(Symbols.folder_copy),
          title: Text(l10n.fileAdoptToMyFiles),
          onTap: () {
            Navigator.pop(sheetContext);
            _adoptFile(context, l10n);
          },
        ),
    ];
  }

  void _showAttachmentMenu() {
    Haptics.medium();
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _menuTiles(sheetContext),
        ),
      ),
    );
  }

  /// 桌面右键
  Future<void> _showDesktopMenu() async {
    final position = _menuPosition;
    if (position == null) return;
    final l10n = AppLocalizations.of(context)!;
    await showAppContextMenu(
      context,
      globalPosition: position,
      items: [
        AppContextMenuItem(
          label: l10n.fileDownload,
          icon: Symbols.download,
          onSelected: _download,
        ),
        if (!kIsWeb)
          AppContextMenuItem(
            label: l10n.fileSaveToLocal,
            icon: Symbols.save,
            onSelected: _saveToLocal,
          ),
        if (_attachment.canAdopt)
          AppContextMenuItem(
            label: l10n.fileAdoptToMyFiles,
            icon: Symbols.folder_copy,
            onSelected: () => _adoptFile(context, l10n),
          ),
      ],
    );
  }

  Future<void> _preview() async {
    if (!_attachment.isPreviewable) return;
    if (_attachment.isPdf) {
      final url = Uri.tryParse(await _url());
      if (url == null || !mounted) return;
      await BrowserService.instance.openUri(context, url);
      return;
    }
    if (widget.allowAutomaticPreview && !widget.compact) {
      setState(() => _previewRequested = true);
      return;
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SheetScaffold(
        titleText: _attachment.fileName,
        heightFactor: 0.9,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _AttachmentPreview(
            attachment: _attachment,
            urlFuture: _urlFuture,
            bytes: widget.bytes,
            durationMs: widget.durationMs,
            galleryItems: widget.galleryItems,
            galleryIndex: widget.galleryIndex,
          ),
        ),
      ),
    );
  }

  /// 上传者已删除该附件
  Widget _buildDeletedTombstone(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.all(widget.compact ? 8 : 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Symbols.link_off,
              size: 22,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _attachment.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.fileExpiredOrDeleted,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 保存到我的文件
  Future<void> _adoptFile(BuildContext context, AppLocalizations l10n) async {
    if (_adopting) return;
    final uid = AuthState.instance.uid;
    final password = AuthState.instance.password;
    if (uid == null || password == null) return;

    setState(() => _adopting = true);
    final result = await TfApiClient.instance.adoptFile(
      uid,
      password,
      _attachment.hash,
      fileName: _attachment.fileName,
    );
    if (!mounted) return;

    if (result != null && result['success'] == true) {
      // 转存成功
      setState(() {
        _adopting = false;
        _attachment = _attachment.copyWith(canAdopt: false);
      });
      TouchFishSnackbarService.instance.showSuccess(l10n.fileAdoptSuccess);
      return;
    }

    setState(() => _adopting = false);
    final error = result?['error']?.toString();
    if (error == 'quota_exceeded') {
      TouchFishSnackbarService.instance.showError(l10n.fileAdoptQuotaExceeded);
    } else {
      TouchFishSnackbarService.instance.showError(l10n.fileAdoptFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_attachment.deleted) {
      // 内容已销毁
      return _buildDeletedTombstone(context);
    }
    final content = _buildBody(context);
    if (widget.compact) return content;
    return GestureDetector(
      onLongPress: _downloading ? null : _showAttachmentMenu,
      onSecondaryTapDown: (details) => _menuPosition = details.globalPosition,
      onSecondaryTap: _showDesktopMenu,
      child: content,
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_shouldPreview) {
      return _AttachmentPreview(
        attachment: _attachment,
        urlFuture: _urlFuture,
        bytes: widget.bytes,
        onDownload: _download,
        durationMs: widget.durationMs,
        galleryItems: widget.galleryItems,
        galleryIndex: widget.galleryIndex,
      );
    }

    final l10n = AppLocalizations.of(context)!;

    // 行内下载真实进度
    double? downloadProgress;
    if (_downloading && _activeTaskId != null) {
      final tasks = ref.watch(taskManagerProvider);
      for (final t in tasks) {
        if (t.id == _activeTaskId) {
          final p = t.progress;
          downloadProgress = p?.clamp(0.0, 1.0);
          break;
        }
      }
    }

    // 省流量/超限等场景不自动加载图片
    if (!widget.compact &&
        widget.allowAutomaticPreview &&
        _attachment.isImage) {
      return _buildDataSavingPreview(context, l10n, downloadProgress);
    }

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.all(widget.compact ? 8 : 12),
        child: Row(
          children: [
            const Icon(Symbols.draft, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _attachment.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_attachment.fileSize != null)
                    Text(
                      formatFileSize(_attachment.fileSize!),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            if (_attachment.isPreviewable)
              IconButton(
                onPressed: _preview,
                icon: const Icon(Symbols.visibility),
                tooltip: l10n.filePreview,
              ),
            IconButton(
              onPressed: _downloading ? null : _download,
              onLongPress: _downloading ? null : _showAttachmentMenu,
              icon: _downloading
                  ? _DownloadingIndicator(progress: downloadProgress)
                  : const Icon(Symbols.download),
              tooltip: _downloading ? l10n.fileDownloading : l10n.fileDownload,
            ),
          ],
        ),
      ),
    );
  }

  /// 数据节省预览 er
  Widget _buildDataSavingPreview(
    BuildContext context,
    AppLocalizations l10n,
    double? downloadProgress,
  ) {
    final attachment = _attachment;
    final colorScheme = Theme.of(context).colorScheme;
    final blurhash = attachment.blurhash;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
        child: AspectRatio(
          aspectRatio: attachment.aspectRatio ?? 4 / 3,
          child: GestureDetector(
            onTap: _preview,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isValidBlurHash(blurhash))
                    BlurHash(
                      hash: blurhash!,
                      imageFit: BoxFit.cover,
                      duration: Duration.zero,
                    )
                  else
                    ColoredBox(
                      color: colorScheme.surfaceContainerHighest,
                      child: Center(
                        child: Icon(
                          Symbols.image,
                          size: 40,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Symbols.visibility,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.mediaTapToLoad,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton.filledTonal(
                      onPressed: _downloading ? null : _download,
                      onLongPress: _downloading ? null : _showAttachmentMenu,
                      icon: _downloading
                          ? _DownloadingIndicator(progress: downloadProgress)
                          : const Icon(Symbols.download),
                      tooltip: _downloading
                          ? l10n.fileDownloading
                          : l10n.fileDownload,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 下载行尾图标
class _DownloadingIndicator extends StatelessWidget {
  final double? progress;

  const _DownloadingIndicator({this.progress});

  @override
  Widget build(BuildContext context) {
    if (progress == null) {
      return const SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 26,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress!.clamp(0.0, 1.0),
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
            backgroundColor: scheme.surfaceContainerHighest,
          ),
          Text(
            '${(progress! * 100).round()}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentPreview extends StatefulWidget {
  final FileAttachment attachment;
  final Future<String> urlFuture;
  final Uint8List? bytes;
  final VoidCallback? onDownload;
  final int? durationMs;
  final List<LightboxImageItem>? galleryItems;
  final int galleryIndex;

  const _AttachmentPreview({
    required this.attachment,
    required this.urlFuture,
    this.bytes,
    this.onDownload,
    this.durationMs,
    this.galleryItems,
    this.galleryIndex = 0,
  });

  @override
  State<_AttachmentPreview> createState() => _AttachmentPreviewState();
}

class _AttachmentPreviewState extends State<_AttachmentPreview> {
  /// 缩略图与查看器共用的 Hero tag
  ///
  /// 不能只用文件 hash
  late final String _heroTag =
      'attachment_${widget.attachment.hash}_${identityHashCode(this)}';

  /// 已解析的 URL
  String? _fileUrl;

  /// 磁盘缓存命中的文件
  /// 只读缓存
  ///
  File? _cachedFile;

  /// 视频已开始播放
  bool _playbackStarted = false;

  /// 缩略图预览加载失败
  bool _thumbUnavailable = false;

  /// 本实例已按原图渲染过
  bool _renderedOriginal = false;

  @override
  void didUpdateWidget(covariant _AttachmentPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.urlFuture != widget.urlFuture ||
        oldWidget.bytes != widget.bytes) {
      _fileUrl = null;
      _cachedFile = null;
      _playbackStarted = false;
      _thumbUnavailable = false;
      _renderedOriginal = false;
    } else if (oldWidget.attachment.hasThumb != widget.attachment.hasThumb) {
      _thumbUnavailable = false;
    }
  }

  /// 缩略图加载失败后回退原图；不能在 build 期间 setState，延后一帧
  void _scheduleThumbFallback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_thumbUnavailable) {
        setState(() => _thumbUnavailable = true);
      }
    });
  }

  double _autoOriginalImageLimitMb() {
    final raw = SettingsService.instance.getValue<String>(
      'autoOriginalImageMaxMb',
      '1',
    );
    return double.tryParse(raw) ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: widget.urlFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(AppLocalizations.of(context)!.filePreviewFailed),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final url = snapshot.data!;
        // 已有字节内容时直接展示
        if (widget.bytes != null) {
          return _buildPreview(context, url, file: null);
        }
        unawaited(_resolveCachedFile(url));
        return _buildPreview(context, url, file: _cachedFile);
      },
    );
  }

  /// 探测磁盘缓存
  /// 只读
  Future<void> _resolveCachedFile(String url) async {
    if (url.isEmpty || url == _fileUrl) return;
    _fileUrl = url;
    try {
      final file = await FileCacheService.instance.getFileFromCache(url);
      if (!mounted || file == null) return;
      // 视频已开始播放：换源会重建播放器
      if (_playbackStarted && widget.attachment.isVideo) return;
      setState(() => _cachedFile = file);
    } catch (e) {
      talker.warning('resolve cached file failed', e);
    }
  }

  Widget _buildPreview(BuildContext context, String url, {File? file}) {
    final attachment = widget.attachment;
    final bytes = widget.bytes;
    Widget preview;
    if (attachment.isImage) {
      final isNetworkDisplay = file == null && bytes == null;
      final thumbUrl = isNetworkDisplay && attachment.hasThumb
          ? TfApiClient.thumbnailUrlFromFileUrl(url)
          : null;
      // 缩略图预览
      final autoOriginalLimitMb = _autoOriginalImageLimitMb();
      final fileSize = attachment.fileSize ?? 0;
      final smallEnoughForOriginal =
          autoOriginalLimitMb > 0 &&
          fileSize > 0 &&
          fileSize <= autoOriginalLimitMb * 1024 * 1024;
      final preferThumb =
          isNetworkDisplay &&
          thumbUrl != null &&
          !_thumbUnavailable &&
          !_renderedOriginal &&
          !smallEnoughForOriginal &&
          SettingsService.instance.getValue<bool>('thumbnailPreview', true);
      if (isNetworkDisplay && !preferThumb) _renderedOriginal = true;
      // 磁盘缓存命中时直接使用本地文件（离线可看）
      final ImageProvider provider;
      if (file != null) {
        provider = FileImage(file);
      } else if (bytes != null) {
        provider = MemoryImage(bytes);
      } else if (preferThumb) {
        provider = NetworkImage(thumbUrl);
      } else {
        provider = NetworkImage(url);
      }
      Widget image = GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ImageLightbox(
              imagePath: file?.path ?? url,
              imageBytes: file != null ? null : bytes,
              heroTag: _heroTag,
              items: widget.galleryItems,
              initialIndex: widget.galleryIndex,
            ),
          ),
        ),
        child: Hero(
          tag: _heroTag,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: OptimizedImage(
              provider: provider,
              fit: BoxFit.contain,
              // 网络加载
              blurhash: isNetworkDisplay ? attachment.blurhash : null,
              // 主图已是缩略图
              thumbnailUrl: isNetworkDisplay && !preferThumb ? thumbUrl : null,
              errorBuilder: isNetworkDisplay
                  ? (context, error, stack) {
                      if (preferThumb) _scheduleThumbFallback();
                      return ImageErrorView(
                        blurhash: attachment.blurhash,
                        error: error,
                      );
                    }
                  : null,
            ),
          ),
        ),
      );
      final ratio = attachment.aspectRatio;
      // 元数据宽高占位
      if (ratio != null) {
        image = AspectRatio(aspectRatio: ratio, child: image);
      }
      preview = image;
    } else if (attachment.isVideo) {
      final isNetworkDisplay = file == null && bytes == null;
      // 服务端缩略图
      final posterUrl = isNetworkDisplay && attachment.hasThumb
          ? TfApiClient.thumbnailUrlFromFileUrl(url)
          : null;
      preview = AspectRatio(
        aspectRatio: attachment.aspectRatio ?? 16 / 9,
        child: VideoViewer(
          videoPath: file?.path ?? url,
          videoBytes: file != null ? null : bytes,
          aspectRatio: attachment.aspectRatio ?? 16 / 9,
          posterUrl: posterUrl,
          // 一旦开始播放就锁定当前源
          onPlaybackStarted: () => _playbackStarted = true,
        ),
      );
    } else if (attachment.isAudio) {
      preview = AudioPlayer(
        audioPath: file?.path ?? url,
        audioBytes: file != null ? null : bytes,
        filename: attachment.fileName,
        durationMs: widget.durationMs,
      );
    } else if (attachment.isText) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _TextAttachmentPreview(
            attachment: attachment,
            url: url,
            bytes: bytes,
            file: file,
            onDownload: widget.onDownload,
          ),
        ),
      );
    } else {
      preview = _error(context);
    }
    return Stack(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
            child: preview,
          ),
        ),
        if (widget.onDownload != null)
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filledTonal(
              onPressed: widget.onDownload,
              icon: const Icon(Symbols.download),
              tooltip: AppLocalizations.of(context)!.fileDownload,
            ),
          ),
      ],
    );
  }

  Widget _error(BuildContext context) =>
      Center(child: Text(AppLocalizations.of(context)!.filePreviewFailed));
}

class _TextAttachmentPreview extends StatefulWidget {
  final FileAttachment attachment;
  final String url;
  final Uint8List? bytes;

  /// 磁盘缓存文件（命中缓存时优先本地读取，支持离线预览）
  final File? file;
  final VoidCallback? onDownload;

  const _TextAttachmentPreview({
    required this.attachment,
    required this.url,
    this.bytes,
    this.file,
    this.onDownload,
  });

  @override
  State<_TextAttachmentPreview> createState() => _TextAttachmentPreviewState();
}

class _TextAttachmentPreviewState extends State<_TextAttachmentPreview> {
  late Future<TextPreviewContent> _contentFuture;

  @override
  void initState() {
    super.initState();
    _contentFuture = _loadContent();
  }

  @override
  void didUpdateWidget(covariant _TextAttachmentPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url ||
        oldWidget.bytes != widget.bytes ||
        oldWidget.file != widget.file) {
      _contentFuture = _loadContent();
    }
  }

  Future<TextPreviewContent> _loadContent() async {
    final bytes = widget.bytes;
    if (bytes != null) return decodeTextPreviewBytes(bytes);
    final file = widget.file;
    if (file != null) {
      try {
        final builder = BytesBuilder(copy: false);
        await for (final chunk in file.openRead(0, kTextPreviewMaxBytes + 1)) {
          builder.add(chunk);
          if (builder.length > kTextPreviewMaxBytes) break;
        }
        final data = builder.takeBytes();
        return decodeTextPreviewBytes(
          data,
          sourceTruncated: data.length > kTextPreviewMaxBytes,
        );
      } catch (e) {
        talker.error('Failed to read cached text file', e);
      }
    }
    final fetched = await TfApiClient.instance.getTextFilePreview(
      widget.url,
      maxBytes: kTextPreviewMaxBytes,
    );
    return decodeTextPreviewBytes(
      fetched.bytes,
      sourceTruncated: fetched.truncated,
    );
  }

  void _retry() {
    setState(() => _contentFuture = _loadContent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 400,
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Positioned.fill(
              child: FutureBuilder<TextPreviewContent>(
                future: _contentFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: FilledButton.tonal(
                        onPressed: _retry,
                        child: Text(l10n.retry),
                      ),
                    );
                  }
                  final preview = snapshot.data;
                  final contentWidget = SelectableText(
                    preview?.text ?? '',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                    ),
                  );
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 68, 20, 20),
                    child: preview?.truncated == true
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              contentWidget,
                              const SizedBox(height: TFSpace.md),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: TFSpace.md,
                                  vertical: TFSpace.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerHighest,
                                  borderRadius: TFRadius.xsRadius,
                                ),
                                child: Text(
                                  l10n.fileTextPreviewTruncated,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ),
                            ],
                          )
                        : contentWidget,
                  );
                },
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              right: widget.onDownload == null ? 8 : 64,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 240),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Symbols.file_present,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.attachment.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            if (widget.attachment.fileSize != null)
                              Text(
                                formatFileSize(widget.attachment.fileSize!),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.onDownload != null)
              Positioned(
                top: 8,
                right: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    onPressed: widget.onDownload,
                    icon: const Icon(
                      Symbols.download,
                      color: Colors.white,
                      size: 18,
                    ),
                    tooltip: l10n.fileDownload,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String formatFileSize(int bytes) => formatBytes(bytes);
