import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, KeyDownEvent, LogicalKeyboardKey;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:dismissible_page/dismissible_page.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../../models/message_model.dart';
import '../../models/settings_service.dart';
import '../../services/api/tf_api_client.dart';
import '../../services/file_cache_service.dart';
import '../../services/file_download_service.dart';
import '../../services/save_text_file.dart';
import '../../utils/blurhash_utils.dart';
import '../../utils/talker.dart';
import 'exif_info_overlay.dart';
import 'image_error_view.dart';

/// 画廊中的一张图片：由消息气泡收集，聊天详情页按时间序传入。
class LightboxImageItem {
  final String messageId;
  final MessageMedia media;
  final Uint8List? bytes;

  const LightboxImageItem({
    required this.messageId,
    required this.media,
    this.bytes,
  });
}

/// 图片灯箱
///
class ImageLightbox extends StatefulWidget {
  final String imagePath;
  final Uint8List? imageBytes;
  final String heroTag;
  final Map<String, dynamic>? exifData;

  /// 多图模式：按时间序的图片列表；为 null 时用单图
  final List<LightboxImageItem>? items;

  /// 初始显示第几张（多图模式）
  final int initialIndex;

  /// 把文件 hash 解析为可访问 URL；默认走 [TfApiClient.getFileUrl]。
  final Future<String> Function(String hash)? resolveUrl;

  const ImageLightbox({
    super.key,
    required this.imagePath,
    this.imageBytes,
    required this.heroTag,
    this.exifData,
    this.items,
    this.initialIndex = 0,
    this.resolveUrl,
  });

  @override
  State<ImageLightbox> createState() => _ImageLightboxState();
}

class _ImageLightboxState extends State<ImageLightbox> {
  static const double _minScale = 0.1;
  static const double _maxScale = 10.0;

  late final List<LightboxImageItem> _items;
  late final List<PhotoViewController> _controllers;

  /// 当前页的缩放状态
  PhotoViewScaleState _scaleState = PhotoViewScaleState.initial;

  void _onScaleStateChanged(PhotoViewScaleState state) {
    if (!mounted || state == _scaleState) return;
    setState(() => _scaleState = state);
  }

  /// 处于放大态时禁用下拉关闭
  ///
  bool get _isZoomedIn =>
      _scaleState == PhotoViewScaleState.zoomedIn ||
      _scaleState == PhotoViewScaleState.covering ||
      _scaleState == PhotoViewScaleState.originalSize;
  late final PageController _pageController;
  late final Map<int, Future<String>> _urlFutures = {};
  final Map<String, Future<File?>> _fileCacheFutures = {};

  /// 按 hash 复用的远程地址解析结果（Web 保存/分享需要它，见 [_prewarmRemoteUrls]）。
  final Map<String, Future<String>> _remoteUrlFutures = {};
  late final FocusNode _focusNode;

  late int _currentIndex;
  late bool _showExif;
  bool _showControls = true;
  bool _controlsVisible = true;
  Timer? _hideTimer;

  /// 是否已切换到原图；默认展示缩略图
  bool _showOriginal = false;

  /// 服务端补齐的 blurhash（按 hash 索引）与已发起过的请求
  final Map<String, String> _blurhashByHash = {};
  final Set<String> _metadataRequested = {};

  @override
  void initState() {
    super.initState();
    final items = widget.items;
    _items = (items == null || items.isEmpty)
        ? [_legacyItem(widget.imagePath, widget.imageBytes)]
        : items;
    _currentIndex = widget.initialIndex.clamp(0, _items.length - 1);
    _controllers = List.generate(
      _items.length,
      (_) => PhotoViewController(),
    );
    _pageController = PageController(initialPage: _currentIndex);
    _focusNode = FocusNode();
    _showExif = widget.exifData != null && widget.exifData!.isNotEmpty;
    _restartHideTimer();
    _ensureBlurhash(_items[_currentIndex]);
    _prewarmRemoteUrls();
  }
  void _prewarmRemoteUrls() {
    if (!kIsWeb) return;
    for (final item in _items) {
      final path = item.media.path;
      if (path.startsWith('http')) continue;
      final hash = item.media.fileHash;
      if (hash == null || hash.isEmpty) continue;
      final future = _remoteUrlFutures.putIfAbsent(
        hash,
        () => _resolveUrl(hash),
      );
      unawaited(
        future.then<void>((_) {}, onError: (Object _) {
          // 失败不缓存
          _remoteUrlFutures.remove(hash);
        }),
      );
    }
  }

  /// 老消息本地可能没 blurhash
  void _ensureBlurhash(LightboxImageItem item) {
    final media = item.media;
    if (isValidBlurHash(media.blurhash)) return;
    final hash = media.fileHash ?? media.path;
    // 本地路径/URL not HASH 服务端查不到
    if (hash.isEmpty || hash.contains('/') || hash.contains('\\')) return;
    if (!_metadataRequested.add(hash)) return;
    TfApiClient.instance.getFileMetadata(hash).then((metadata) {
      final blurhash = metadata?.blurhash;
      if (blurhash == null || !isValidBlurHash(blurhash)) return;
      if (!mounted) return;
      setState(() => _blurhashByHash[hash] = blurhash);
    });
  }

  /// 该条目可用的 blurhash
  String? _blurhashFor(LightboxImageItem item) {
    if (isValidBlurHash(item.media.blurhash)) return item.media.blurhash;
    final hash = item.media.fileHash ?? item.media.path;
    return _blurhashByHash[hash];
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _focusNode.dispose();
    _pageController.dispose();
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  LightboxImageItem _legacyItem(String imagePath, Uint8List? imageBytes) {
    return LightboxImageItem(
      messageId: 'legacy',
      media: MessageMedia(
        path: imagePath,
        fileName: imagePath.split('/').last,
      ),
      bytes: imageBytes,
    );
  }

  Future<String> _resolveUrl(String hash) {
    final resolver = widget.resolveUrl ?? TfApiClient.instance.getFileUrl;
    return resolver(hash);
  }

  /// 按 URL 取磁盘缓存文件（未命中自动下载）；同一 URL 的 Future 复用，
  /// 避免画廊重建时反复触发下载/等待。
  Future<File?> _cachedFileFor(String url) =>
      _fileCacheFutures.putIfAbsent(
        url,
        () => FileCacheService.instance.getFile(url),
      );

  bool get _thumbnailModeEnabled =>
      SettingsService.instance.getValue<bool>('thumbnailPreview', true);

  /// 该条目最终展示是否来自网络原图
  bool _isRemoteOriginal(LightboxImageItem item) {
    if (item.bytes?.isNotEmpty == true) return false;
    if (item.media.bytes?.isNotEmpty == true) return false;
    final path = item.media.path;
    if (path.startsWith('http://') || path.startsWith('https://')) return true;
    if (kIsWeb) return true;
    return !File(path).existsSync();
  }

  /// 是否应展示缩略图而非原图
  bool _preferThumbnail(LightboxImageItem item) {
    if (_showOriginal || !_thumbnailModeEnabled) return false;
    if (!item.media.hasThumb) return false;
    if (!_isRemoteOriginal(item)) return false;
    final path = item.media.path;
    if (path.startsWith('http')) {
      return TfApiClient.thumbnailUrlFromFileUrl(path) != null;
    }
    // 裸 hash
    return true;
  }

  ImageProvider _thumbnailProvider(String thumbUrl) =>
      CachedNetworkImageProvider(
        thumbUrl,
        cacheManager: FileCacheService.instance.cacheManager,
      );

  /// 按当前 vp 物理像素
  ImageProvider _boundPhotoProvider(
    BuildContext context,
    ImageProvider provider,
  ) {
    if (kIsWeb) return provider;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final size = MediaQuery.sizeOf(context);
    final maxWidth = (size.width * dpr * 2).round().clamp(1, 4096);
    final maxHeight = (size.height * dpr * 2).round().clamp(1, 4096);
    return ResizeImage(
      provider,
      width: maxWidth,
      height: maxHeight,
      policy: ResizeImagePolicy.fit,
    );
  }

  /// 失败
  ImageErrorWidgetBuilder _photoErrorBuilder(LightboxImageItem item) =>
      (context, error, stackTrace) =>
          ImageErrorView(blurhash: _blurhashFor(item), error: error);

  /// 同步可得的 ImageProvider；拿不到（纯 hash）返回 null，由 FutureBuilder 异步解析。
  ImageProvider? _resolveProviderSync(LightboxImageItem item) {
    // 直接共享字节（只有非 Uint8List 时才复制）：PhotoView 每次构建都会调用这里
    final raw = item.bytes ?? item.media.bytes;
    final bytes = raw is Uint8List
        ? raw
        : (raw != null ? Uint8List.fromList(raw) : null);
    if (bytes != null && bytes.isNotEmpty) {
      return MemoryImage(bytes);
    }
    final path = item.media.path;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return NetworkImage(path);
    }
    final fileHash = item.media.fileHash;
    if (fileHash == null || fileHash.isEmpty) {
      if (kIsWeb) return null;
      final file = File(path);
      if (file.existsSync()) return FileImage(file);
    }
    return null;
  }

  /// 复制当前图片的链接
  Future<void> _copyCurrentLink(BuildContext context) async {
    if (_items.isEmpty) return;
    final path = _items[_currentIndex].media.path;
    final isRemote = path.startsWith('http://') || path.startsWith('https://');
    if (!isRemote) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    await Clipboard.setData(ClipboardData(text: path));
    if (!mounted || l10n == null) return;
    messenger?.showSnackBar(
      SnackBar(
        content: Text(l10n.imageLinkCopied),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 当前图片的远程地址
  Future<String?> _currentRemoteUrl() async {
    final item = _items[_currentIndex];
    final path = item.media.path;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final hash = item.media.fileHash;
    if (hash == null || hash.isEmpty) return null;
    try {
      return await _remoteUrlFutures.putIfAbsent(
        hash,
        () => _resolveUrl(hash),
      );
    } catch (e) {
      _remoteUrlFutures.remove(hash);
      talker.warning('resolve lightbox url failed', e);
      return null;
    }
  }

  String _fileNameFor(LightboxImageItem item) {
    final name = item.media.fileName;
    if (name != null && name.isNotEmpty && name != item.media.path) return name;
    final url = item.media.path;
    final segment = url.split('/').last;
    return segment.isEmpty ? 'image.jpg' : segment;
  }

  /// 保存当前图片
  Future<void> _saveCurrent(BuildContext context) async {
    final item = _items[_currentIndex];
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final bytes = item.bytes ?? item.media.bytes;
    final fileName = _fileNameFor(item);
    File? saved;
    String? webMessage;
    var webFailed = false;
    try {
      if (kIsWeb) {
        // 已是 http 地址时
        final path = item.media.path;
        final direct =
            (path.startsWith('http://') || path.startsWith('https://'))
            ? path
            : null;
        final url = direct ?? await _currentRemoteUrl();
        if (url != null) {
          final result = await downloadFile(url, fileName);
          webFailed = !result.succeeded;
          if (!webFailed) {
            webMessage = l10n?.imageOpenedInNewTab;
          } else {
            webMessage = l10n == null
                ? null
                : fileDownloadErrorMessageWithL10n(
                    l10n,
                    result,
                    fallback: l10n.imageSaveFailed,
                  );
          }
        } else if (bytes != null && bytes.isNotEmpty) {
          final name = await saveTextFile(
            fileName,
            bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
          );
          webFailed = name == null;
          if (!webFailed) webMessage = l10n?.fileDownloadStarted;
        } else {
          webFailed = true;
        }
      } else if (bytes != null && bytes.isNotEmpty) {
        saved = await FileCacheService.instance.saveBytesPermanently(
          bytes,
          fileName,
        );
      } else {
        final url = await _currentRemoteUrl();
        if (url == null) {
          if (messenger != null && l10n != null) {
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.imageSaveFailed)),
            );
          }
          return;
        }
        saved = await FileCacheService.instance.saveFilePermanently(
          url,
          fileName,
        );
      }
    } catch (e) {
      talker.warning('save lightbox image failed', e);
      if (kIsWeb) webFailed = true;
    }
    if (!mounted || messenger == null || l10n == null) return;
    final String message;
    if (kIsWeb) {
      message = webFailed
          ? (webMessage ?? l10n.imageSaveFailed)
          : (webMessage ?? l10n.imageOpenedInNewTab);
    } else {
      message = saved == null ? l10n.imageSaveFailed : l10n.imageSaved(saved.path);
    }
    messenger.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  /// 分享当前图片
  Future<void> _shareCurrent(BuildContext context) async {
    final item = _items[_currentIndex];
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final url = await _currentRemoteUrl();
      final fileName = _fileNameFor(item);
      if (kIsWeb) {
        if (url == null) {
          if (messenger != null && l10n != null) {
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.imageShareFailed)),
            );
          }
          return;
        }
        final result = await SharePlus.instance.share(
          ShareParams(uri: Uri.parse(url), text: fileName),
        );
        if (result.status == ShareResultStatus.unavailable) {
          if (!context.mounted) return;
          await _copyCurrentLink(context);
        }
        return;
      }
      File? file;
      final bytes = item.bytes ?? item.media.bytes;
      if (bytes != null && bytes.isNotEmpty) {
        file = await FileCacheService.instance.saveBytesPermanently(
          bytes,
          fileName,
        );
      } else if (url != null) {
        file = await FileCacheService.instance.getFile(url);
      }
      if (file == null) {
        if (messenger != null && l10n != null) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.imageShareFailed)),
          );
        }
        return;
      }
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: fileName),
      );
    } catch (e) {
      talker.warning('share lightbox image failed', e);
      if (messenger != null && l10n != null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.imageShareFailed)));
      }
    }
  }

  PhotoViewGalleryPageOptions _pageOptions(BuildContext context, int index) {
    final item = _items[index];
    final isHero = index == widget.initialIndex && widget.heroTag.isNotEmpty;
    final syncProvider = _resolveProviderSync(item);
    final controller = _controllers[index];

    if (syncProvider != null) {
      final heroAttributes = isHero
          ? PhotoViewHeroAttributes(tag: widget.heroTag)
          : null;
      // 缩略图模式：主图直接放缩略图
      // 向微信学习
      final thumbUrl = _preferThumbnail(item)
          ? TfApiClient.thumbnailUrlFromFileUrl(item.media.path)
          : null;
      final provider = thumbUrl != null
          ? _thumbnailProvider(thumbUrl)
          : syncProvider;
      // 有 blurhash/缩略图垫 PhotoView
      final background = _progressiveBackground(
        item,
        includeThumb: thumbUrl == null,
      );
      if (background != null) {
        return PhotoViewGalleryPageOptions.customChild(
          child: Stack(
            fit: StackFit.expand,
            children: [
              background,
              PhotoView(
                imageProvider: _boundPhotoProvider(context, provider),
                controller: controller,
                basePosition: Alignment.center,
                minScale: PhotoViewComputedScale.contained * 0.9,
                maxScale: PhotoViewComputedScale.covered * 3,
                initialScale: PhotoViewComputedScale.contained,
                scaleStateChangedCallback: _onScaleStateChanged,
                onTapUp: (context, details, value) => _toggleControls(),
                enableRotation: true,
                errorBuilder: _photoErrorBuilder(item),
              ),
            ],
          ),
          controller: controller,
          heroAttributes: heroAttributes,
          disableGestures: true,
        );
      }
      return PhotoViewGalleryPageOptions.customChild(
        child: PhotoView(
          imageProvider: _boundPhotoProvider(context, provider),
          controller: controller,
          basePosition: Alignment.center,
          minScale: PhotoViewComputedScale.contained * 0.9,
          maxScale: PhotoViewComputedScale.covered * 3,
          initialScale: PhotoViewComputedScale.contained,
          scaleStateChangedCallback: _onScaleStateChanged,
          onTapUp: (context, details, value) => _toggleControls(),
          enableRotation: true,
          errorBuilder: _photoErrorBuilder(item),
        ),
        controller: controller,
        heroAttributes: heroAttributes,
        disableGestures: true,
      );
    }

    // 纯 hash 的远程图片：先解析 URL 再渲染（收到消息的 media.path 是裸 hash）。
    return PhotoViewGalleryPageOptions.customChild(
      child: FutureBuilder<String>(
        future: _urlFutures.putIfAbsent(
          index,
          () => _resolveUrl(item.media.fileHash ?? item.media.path),
        ),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return _loadingPlaceholder(item);
          }
          final url = snapshot.data!;
          // 缩略图模式：不拉原图，直接展示缩略图
          final thumbUrl = _preferThumbnail(item)
              ? TfApiClient.thumbnailUrlFromFileUrl(url)
              : null;
          if (thumbUrl != null) {
            final background = _progressiveBackground(
              item,
              includeThumb: false,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                ?background,
                PhotoView(
                  imageProvider: _boundPhotoProvider(
                    context,
                    _thumbnailProvider(thumbUrl),
                  ),
                  controller: controller,
                  basePosition: Alignment.center,
                  minScale: PhotoViewComputedScale.contained * 0.9,
                  maxScale: PhotoViewComputedScale.covered * 3,
                  initialScale: PhotoViewComputedScale.contained,
                  scaleStateChangedCallback: _onScaleStateChanged,
                  onTapUp: (context, details, value) => _toggleControls(),
                  enableRotation: true,
                  errorBuilder: _photoErrorBuilder(item),
                ),
              ],
            );
          }
          // 磁盘缓存命中用本地文件
          return FutureBuilder<File?>(
            future: _cachedFileFor(url),
            builder: (context, fileSnapshot) {
              if (fileSnapshot.connectionState != ConnectionState.done) {
                return _loadingPlaceholder(
                  item,
                  thumbUrl: TfApiClient.thumbnailUrlFromFileUrl(url),
                );
              }
              final file = fileSnapshot.data;
              return PhotoView(
                imageProvider: _boundPhotoProvider(
                  context,
                  file != null ? FileImage(file) : NetworkImage(url),
                ),
                controller: controller,
                basePosition: Alignment.center,
                minScale: PhotoViewComputedScale.contained * 0.9,
                maxScale: PhotoViewComputedScale.covered * 3,
                initialScale: PhotoViewComputedScale.contained,
                scaleStateChangedCallback: _onScaleStateChanged,
                onTapUp: (context, details, value) => _toggleControls(),
                enableRotation: true,
                errorBuilder: _photoErrorBuilder(item),
              );
            },
          );
        },
      ),
      disableGestures: true,
    );
  }

  /// 同步渲染分支的渐进
  Widget? _progressiveBackground(
    LightboxImageItem item, {
    bool includeThumb = true,
  }) {
    final media = item.media;
    final blurhash = _blurhashFor(item);
    String? thumbUrl;
    if (includeThumb && media.hasThumb && media.path.startsWith('http')) {
      thumbUrl = TfApiClient.thumbnailUrlFromFileUrl(media.path);
    }
    final hasBlur = isValidBlurHash(blurhash);
    final showThumb = thumbUrl != null && thumbUrl.isNotEmpty;
    if (!hasBlur && !showThumb) return null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (hasBlur)
          BlurHash(
            hash: blurhash!,
            imageFit: BoxFit.cover,
            duration: Duration.zero,
          ),
        if (showThumb)
          CachedNetworkImage(
            imageUrl: thumbUrl,
            cacheManager: FileCacheService.instance.cacheManager,
            fit: BoxFit.contain,
            fadeInDuration: const Duration(milliseconds: 150),
            placeholder: (context, url) => const SizedBox.shrink(),
            errorWidget: (context, url, error) => const SizedBox.shrink(),
          ),
      ],
    );
  }

  /// 加载占位：blurhash 底图 + 服务端缩略图 + 进度圈
  Widget _loadingPlaceholder(LightboxImageItem item, {String? thumbUrl}) {
    final blurhash = _blurhashFor(item);
    Widget base;
    if (isValidBlurHash(blurhash)) {
      base = BlurHash(
        hash: blurhash!,
        imageFit: BoxFit.cover,
        duration: Duration.zero,
      );
    } else {
      base = const SizedBox.shrink();
    }
    final showThumb =
        thumbUrl != null && thumbUrl.isNotEmpty && item.media.hasThumb;
    return Stack(
      fit: StackFit.expand,
      children: [
        base,
        if (showThumb)
          CachedNetworkImage(
            imageUrl: thumbUrl,
            cacheManager: FileCacheService.instance.cacheManager,
            fit: BoxFit.contain,
            fadeInDuration: const Duration(milliseconds: 150),
            placeholder: (context, url) => const SizedBox.shrink(),
            errorWidget: (context, url, error) => const SizedBox.shrink(),
          ),
        const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white54,
            ),
          ),
        ),
      ],
    );
  }

  void _revealControls() {
    if (_showControls && _controlsVisible) return;
    setState(() {
      _showControls = true;
      _controlsVisible = true;
    });
    _restartHideTimer();
  }

  void _toggleControls() {
    if (_showControls && _controlsVisible) {
      _hideTimer?.cancel();
      setState(() {
        _controlsVisible = false;
        _showControls = false;
      });
    } else {
      _revealControls();
    }
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    if (!_showControls || !_controlsVisible) return;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _controlsVisible = false);
    });
  }

  bool get _controlsShown => _showControls && _controlsVisible;

  PhotoViewController get _currentController => _controllers[_currentIndex];

  void _goToPage(int index) {
    if (index < 0 || index >= _items.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _zoomBy(double factor) {
    final controller = _currentController;
    final current = controller.scale;
    // 改为相对倍数
    if (current == null || current <= 0) return;
    controller.scale = (current * factor).clamp(_minScale, _maxScale);
    _revealControls();
  }

  void _rotateBy(double radians) {
    final controller = _currentController;
    controller.rotation = controller.rotation + radians;
    _revealControls();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _goToPage(_currentIndex - 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _goToPage(_currentIndex + 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isGallery = _items.length > 1;

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Material(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Listener(
              onPointerSignal: (pointerSignal) {
                try {
                  final delta = (pointerSignal as dynamic).scrollDelta.dy
                      as double?;
                  if (delta != null && delta != 0) {
                    final currentScale = _currentController.scale ?? 1.0;
                    final newScale = delta > 0
                        ? currentScale * 0.9
                        : currentScale * 1.1;
                    _currentController.scale = newScale.clamp(
                      _minScale,
                      _maxScale,
                    );
                  }
                } catch (e) {
                  talker.error(
                    'Failed to handle scroll event in image lightbox',
                    e,
                  );
                }
              },
              child: DismissiblePage(
                onDismissed: () => Navigator.of(context).pop(),
                // 放大态交给 PhotoView
                disabled: _isZoomedIn,
                direction: DismissiblePageDismissDirection.down,
                backgroundColor: Colors.black,
                dragSensitivity: 0.7,
                dismissThresholds: const {
                  DismissiblePageDismissDirection.down: 0.15,
                },
                child: PhotoViewGallery.builder(
                key: ValueKey(_items.length),
                pageController: _pageController,
                itemCount: _items.length,
                scrollPhysics: isGallery
                    ? const BouncingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                  _revealControls();
                  _ensureBlurhash(_items[index]);
                },
                builder: (context, index) => _pageOptions(context, index),
                loadingBuilder: (context, event) {
                  if (event == null || event.expectedTotalBytes == null) {
                    return const Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white54,
                        ),
                      ),
                    );
                  }
                  final progress =
                      event.cumulativeBytesLoaded / event.expectedTotalBytes!;
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                backgroundDecoration: const BoxDecoration(
                  color: Colors.black,
                ),
                gaplessPlayback: true,
              ),
              ),
            ),

            // EXIF 信息（仅初始图：点击时已由气泡读出）。
            if (_showExif && widget.exifData != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 0,
                child: IgnorePointer(
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.only(
                      bottom: mediaQuery.padding.bottom +
                          (_controlsShown ? 88 : 24),
                    ),
                    child: ExifInfoOverlay(exifData: widget.exifData!),
                  ),
                ),
              ),

            // 控制栏 chrome：上下渐变 + 顶栏 + 底栏 + 左右箭头。
            AnimatedOpacity(
              opacity: _controlsShown ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: IgnorePointer(
                ignoring: !_controlsShown,
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: mediaQuery.padding.top + 72,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.65),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: mediaQuery.padding.bottom + 96,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.65),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: mediaQuery.padding.top + 4,
                      left: 4,
                      right: 4,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white,
                            ),
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).closeButtonTooltip,
                          ),
                          Expanded(
                            child: Text(
                              _items[_currentIndex].media.fileName ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (isGallery)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                '${_currentIndex + 1} / ${_items.length}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          PopupMenuButton<String>(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).moreButtonTooltip,
                            icon: const Icon(Icons.more_horiz, color: Colors.white),
                            onSelected: (value) {
                              switch (value) {
                                case 'save':
                                  _saveCurrent(context);
                                case 'share':
                                  _shareCurrent(context);
                                case 'copy':
                                  _copyCurrentLink(context);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'save',
                                child: Row(
                                  children: [
                                    Icon(
                                      kIsWeb
                                          ? Icons.open_in_new
                                          : Icons.download,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      kIsWeb
                                          ? AppLocalizations.of(
                                              context,
                                            )!.imageOpenInNewTab
                                          : AppLocalizations.of(
                                              context,
                                            )!.imageSave,
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'share',
                                child: Row(
                                  children: [
                                    const Icon(Icons.ios_share, size: 18),
                                    const SizedBox(width: 8),
                                    Text(AppLocalizations.of(context)!.imageShare),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'copy',
                                child: Row(
                                  children: [
                                    const Icon(Icons.link, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.imageCopyLink,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: mediaQuery.padding.bottom + 12,
                      left: 16,
                      right: 16,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _iconButton(
                            icon: Icons.remove,
                            tooltip: AppLocalizations.of(
                              context,
                            )!.imageZoomOut,
                            onPressed: () => _zoomBy(1 / 1.25),
                          ),
                          _iconButton(
                            icon: Icons.add,
                            tooltip: AppLocalizations.of(context)!.imageZoomIn,
                            onPressed: () => _zoomBy(1.25),
                          ),
                          const SizedBox(width: 8),
                          _iconButton(
                            icon: Icons.rotate_left,
                            tooltip: AppLocalizations.of(
                              context,
                            )!.imageRotateLeft,
                            onPressed: () => _rotateBy(-math.pi / 2),
                          ),
                          _iconButton(
                            icon: Icons.rotate_right,
                            tooltip: AppLocalizations.of(
                              context,
                            )!.imageRotateRight,
                            onPressed: () => _rotateBy(math.pi / 2),
                          ),
                          if (widget.exifData != null &&
                              widget.exifData!.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            _iconButton(
                              icon: _showExif
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              tooltip: AppLocalizations.of(context)!.imageExif,
                              onPressed: () {
                                setState(() => _showExif = !_showExif);
                                _revealControls();
                              },
                            ),
                          ],
                          // 质量切换：默认缩略图，点按后拉原图（省流量模式友好）
                          if (_thumbnailModeEnabled &&
                              _items[_currentIndex].media.hasThumb &&
                              _isRemoteOriginal(_items[_currentIndex])) ...[
                            const SizedBox(width: 8),
                            _iconButton(
                              icon: _showOriginal
                                  ? Icons.hd
                                  : Icons.hd_outlined,
                              tooltip: _showOriginal
                                  ? AppLocalizations.of(
                                      context,
                                    )!.imageViewThumbnail
                                  : AppLocalizations.of(
                                      context,
                                    )!.imageViewOriginal,
                              onPressed: () {
                                setState(() => _showOriginal = !_showOriginal);
                                _revealControls();
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (isGallery) ...[
                      Positioned(
                        left: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _iconButton(
                            icon: Icons.chevron_left,
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).previousPageTooltip,
                            onPressed: _currentIndex > 0
                                ? () => _goToPage(_currentIndex - 1)
                                : null,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _iconButton(
                            icon: Icons.chevron_right,
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).nextPageTooltip,
                            onPressed: _currentIndex < _items.length - 1
                                ? () => _goToPage(_currentIndex + 1)
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
      tooltip: tooltip,
    );
  }
}
