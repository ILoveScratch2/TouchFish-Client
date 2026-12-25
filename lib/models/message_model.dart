import 'dart:convert';
import 'notification_model.dart';
import 'file_attachment.dart';

enum MessageType {
  text,
  image,
  video,
  audio,
  file,
  mergedForward,
  forward,
  unsupported,
}

enum MessageStatus { pending, sent, delivered, failed }

Map<String, dynamic> _mergeFilePayload(
  Map<String, dynamic>? nested,
  Map<String, dynamic> row,
  String fileHash,
) {
  final merged = <String, dynamic>{};
  if (nested != null) merged.addAll(nested);
  row.forEach((key, value) {
    if (key == 'content_type') return;
    if (value == null) return;
    if (value is String && value.trim().isEmpty) return;
    merged[key] = value;
  });
  merged['file_hash'] = fileHash;
  return merged;
}

class MessageMedia {
  final String path; // file path | URL | file hash
  final String? fileName;
  final int? fileSize;
  final String? mimeType;
  final double? aspectRatio;
  final List<int>? bytes;
  final String? fileHash; // FILE HASH

  final int? width;
  final int? height;

  final String? blurhash;

  final bool hasThumb;

  /// 语音/音频时长
  final int? durationMs;

  const MessageMedia({
    required this.path,
    this.fileName,
    this.fileSize,
    this.mimeType,
    this.aspectRatio,
    this.bytes,
    this.fileHash,
    this.width,
    this.height,
    this.blurhash,
    this.hasThumb = false,
    this.durationMs,
  });

  MessageMedia copyWith({
    String? path,
    String? fileName,
    int? fileSize,
    String? mimeType,
    double? aspectRatio,
    List<int>? bytes,
    String? fileHash,
    int? width,
    int? height,
    String? blurhash,
    bool? hasThumb,
    int? durationMs,
  }) {
    return MessageMedia(
      path: path ?? this.path,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      mimeType: mimeType ?? this.mimeType,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      bytes: bytes ?? this.bytes,
      fileHash: fileHash ?? this.fileHash,
      width: width ?? this.width,
      height: height ?? this.height,
      blurhash: blurhash ?? this.blurhash,
      hasThumb: hasThumb ?? this.hasThumb,
      durationMs: durationMs ?? this.durationMs,
    );
  }

  MessageMedia withMediaMetadata({
    int? width,
    int? height,
    String? blurhash,
    bool? hasThumb,
  }) {
    final resolvedWidth = width ?? this.width;
    final resolvedHeight = height ?? this.height;
    double? resolvedRatio = aspectRatio;
    if (resolvedRatio == null &&
        resolvedWidth != null &&
        resolvedHeight != null &&
        resolvedHeight > 0) {
      resolvedRatio = resolvedWidth / resolvedHeight;
    }
    return copyWith(
      width: width,
      height: height,
      blurhash: blurhash,
      hasThumb: hasThumb,
      aspectRatio: resolvedRatio,
    );
  }
}

class QuotedMessagePreview {
  final int? mid;
  final int? senderUid;
  final String? senderName;
  final String content;
  final String contentType;
  final String? fileHash;
  final String? fileName;
  final bool isDeleted;
  final bool isMissing;

  const QuotedMessagePreview({
    this.mid,
    this.senderUid,
    this.senderName,
    this.content = '',
    this.contentType = 'plain',
    this.fileHash,
    this.fileName,
    this.isDeleted = false,
    this.isMissing = false,
  });

  factory QuotedMessagePreview.fromMap(
    Map<String, dynamic> json, {
    int? fallbackMid,
  }) {
    return QuotedMessagePreview(
      mid: _asInt(json['mid'] ?? json['message_id']) ?? fallbackMid,
      senderUid: _asInt(json['sender_uid'] ?? json['uid']),
      senderName: (json['sender_name'] ?? json['username'])?.toString(),
      content: (json['content'] ?? json['text'] ?? '').toString(),
      contentType: (json['content_type'] ?? json['type'] ?? 'plain').toString(),
      fileHash: json['file_hash']?.toString(),
      fileName: json['file_name']?.toString(),
      isDeleted: json['deleted'] == true || json['deleted_at'] != null,
      isMissing: json['missing'] == true || json['not_found'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'mid': mid,
    'senderUid': senderUid,
    'senderName': senderName,
    'content': content,
    'contentType': contentType,
    'fileHash': fileHash,
    'fileName': fileName,
    'isDeleted': isDeleted,
    'isMissing': isMissing,
  };

  factory QuotedMessagePreview.fromJson(Map<String, dynamic> json) {
    return QuotedMessagePreview(
      mid: _asInt(json['mid']),
      senderUid: _asInt(json['senderUid']),
      senderName: json['senderName'] as String?,
      content: json['content'] as String? ?? '',
      contentType: json['contentType'] as String? ?? 'plain',
      fileHash: json['fileHash'] as String?,
      fileName: json['fileName'] as String?,
      isDeleted: json['isDeleted'] as bool? ?? false,
      isMissing: json['isMissing'] as bool? ?? false,
    );
  }

  QuotedMessagePreview asRecalled() => QuotedMessagePreview(
    mid: mid,
    senderUid: senderUid,
    senderName: senderName,
    contentType: 'plain',
    isDeleted: true,
  );

  QuotedMessagePreview copyWith({String? senderName}) => QuotedMessagePreview(
    mid: mid,
    senderUid: senderUid,
    senderName: senderName ?? this.senderName,
    content: content,
    contentType: contentType,
    fileHash: fileHash,
    fileName: fileName,
    isDeleted: isDeleted,
    isMissing: isMissing,
  );
}

/// 合并转发快照中的单条消息条目（冻结于转发时刻）。
class MergedForwardEntry {
  final int? mid;
  final int? senderUid;
  final String? senderName;
  final String content;
  final String contentType;
  final String? fileHash;
  final String? fileName;
  final int? durationMs;
  final double sendTime;

  const MergedForwardEntry({
    this.mid,
    this.senderUid,
    this.senderName,
    this.content = '',
    this.contentType = 'plain',
    this.fileHash,
    this.fileName,
    this.durationMs,
    this.sendTime = 0,
  });

  factory MergedForwardEntry.fromMap(Map<String, dynamic> json) {
    final rawName = json['sender_name'] ?? json['senderName'];
    return MergedForwardEntry(
      mid: _asInt(json['mid']),
      senderUid: _asInt(json['sender_uid'] ?? json['senderUid']),
      senderName: rawName?.toString(),
      content: (json['content'] ?? '').toString(),
      contentType: (json['content_type'] ?? json['contentType'] ?? 'plain')
          .toString(),
      fileHash: (json['file_hash'] ?? json['fileHash'])?.toString(),
      fileName: (json['file_name'] ?? json['fileName'])?.toString(),
      durationMs: _asInt(json['duration'] ?? json['durationMs']),
      sendTime:
          ((json['send_time'] ?? json['sendTime']) as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'mid': mid,
    'sender_uid': senderUid,
    if (senderName != null) 'sender_name': senderName,
    'content': content,
    'content_type': contentType,
    'file_hash': fileHash,
    'file_name': fileName,
    'duration': durationMs,
    'send_time': sendTime,
  };
}

/// 合并转发消息
class MergedForwardPreview {
  final int version;
  final String kind;
  final String? sourceRoomId;
  final String? sourceRoomName;
  final bool sourceIsGroup;
  final int messageCount;
  final int? redirectedBy;
  final List<MergedForwardEntry> messages;

  const MergedForwardPreview({
    this.version = 2,
    this.kind = 'history_segment',
    this.sourceRoomId,
    this.sourceRoomName,
    this.sourceIsGroup = false,
    this.messageCount = 0,
    this.redirectedBy,
    this.messages = const [],
  });

  factory MergedForwardPreview.fromMap(Map<String, dynamic> json) {
    final sourceRoom = json['source_room'] is Map
        ? Map<String, dynamic>.from(json['source_room'] as Map)
        : const <String, dynamic>{};
    final rawMessages = json['messages'] is List ? json['messages'] as List : const [];
    // 同时兼容服务端下划线键与本地缓存驼峰键（toJson 产物）。
    final sourceIsGroup = sourceRoom['type'] == 'group' ||
        json['sourceIsGroup'] == true;
    return MergedForwardPreview(
      version: _asInt(json['version']) ?? 2,
      kind: (json['kind'] ?? 'history_segment').toString(),
      sourceRoomId:
          (json['source_room_id'] ?? json['sourceRoomId'] ?? sourceRoom['id'])
              ?.toString(),
      sourceRoomName:
          (sourceRoom['name'] ?? json['sourceRoomName'])?.toString(),
      sourceIsGroup: sourceIsGroup,
      messageCount: _asInt(json['message_count'] ?? json['messageCount']) ??
          rawMessages.length,
      redirectedBy: _asInt(json['redirected_by'] ?? json['redirectedBy']),
      messages: rawMessages
          .whereType<Map>()
          .map((m) => MergedForwardEntry.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'version': version,
    'kind': kind,
    'sourceRoomId': sourceRoomId,
    'sourceRoomName': sourceRoomName,
    'sourceIsGroup': sourceIsGroup,
    'messageCount': messageCount,
    'redirectedBy': redirectedBy,
    'messages': messages.map((m) => m.toJson()).toList(),
  };

  static MergedForwardPreview? parse(String? content) {
    if (content == null || content.isEmpty) return null;
    try {
      final decoded = jsonDecode(content);
      if (decoded is Map<String, dynamic>) {
        final mf = MergedForwardPreview.fromMap(decoded);
        return mf.messages.isEmpty ? null : mf;
      }
    } catch (_) {}
    return null;
  }
}

/// 单条转发快照
class ForwardedMessagePreview {
  final int? sourceMid;
  final int? senderUid;
  final String? senderName;
  final String sourceRoomId;
  final String sourceRoomName;
  final bool sourceIsGroup;
  final String contentType;
  final String content;
  final String? fileHash;
  final String? fileName;
  final int? durationMs;
  final double sendTime;

  const ForwardedMessagePreview({
    this.sourceMid,
    this.senderUid,
    this.senderName,
    this.sourceRoomId = '',
    this.sourceRoomName = '',
    this.sourceIsGroup = false,
    this.contentType = 'plain',
    this.content = '',
    this.fileHash,
    this.fileName,
    this.durationMs,
    this.sendTime = 0,
  });

  factory ForwardedMessagePreview.fromMap(Map<String, dynamic> json) {
    final sourceRoom = json['source_room'] is Map
        ? Map<String, dynamic>.from(json['source_room'] as Map)
        : const <String, dynamic>{};
    final sourceIsGroup = sourceRoom['type'] == 'group' ||
        json['sourceIsGroup'] == true;
    return ForwardedMessagePreview(
      sourceMid: _asInt(json['source_mid'] ?? json['sourceMid'] ?? json['mid']),
      senderUid: _asInt(json['sender_uid'] ?? json['senderUid']),
      senderName: (json['sender_name'] ?? json['senderName'])?.toString(),
      sourceRoomId: (json['source_room_id'] ??
              json['sourceRoomId'] ??
              sourceRoom['id'])
          ?.toString() ??
          '',
      sourceRoomName:
          (sourceRoom['name'] ?? json['sourceRoomName'])?.toString() ?? '',
      sourceIsGroup: sourceIsGroup,
      contentType:
          (json['content_type'] ?? json['contentType'] ?? 'plain').toString(),
      content: (json['content'] ?? '').toString(),
      fileHash: (json['file_hash'] ?? json['fileHash'])?.toString(),
      fileName: (json['file_name'] ?? json['fileName'])?.toString(),
      durationMs: _asInt(json['duration'] ?? json['durationMs']),
      sendTime:
          ((json['send_time'] ?? json['sendTime']) as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'sourceMid': sourceMid,
    'senderUid': senderUid,
    'senderName': senderName,
    'sourceRoomId': sourceRoomId,
    'sourceRoomName': sourceRoomName,
    'sourceIsGroup': sourceIsGroup,
    'contentType': contentType,
    'content': content,
    'fileHash': fileHash,
    'fileName': fileName,
    'durationMs': durationMs,
    'sendTime': sendTime,
  };

  static ForwardedMessagePreview? parse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return ForwardedMessagePreview.fromMap(
          Map<String, dynamic>.from(decoded),
        );
      }
    } catch (_) {}
    return null;
  }
}

class ChatMessage {
  final String id;
  final int? mid;
  final String? clientMid;
  final int? senderUid;
  final MessageStatus status;
  final String text;
  final DateTime timestamp;
  final bool isMe;
  final String? senderName;
  final String? senderAvatar;
  final MessageType type;
  final MessageMedia? media;
  final String contentType;
  final MergedForwardPreview? mergedForward;
  final ForwardedMessagePreview? forwardedMessage;
  final String? ackError;
  final List<int> mentionedUids;
  final bool mentionsMe;
  final bool? shouldAlert;
  final int? quoteMid;
  final QuotedMessagePreview? quotePreview;
  final int? forwardedMid;
  final QuotedMessagePreview? forwardPreview;
  final bool isDeleted;
  final DateTime? deletedAt;
  final int? deletedBy;

  /// 服务端下发的原始消息体
  final Map<String, dynamic>? rawPayload;

  /// 当前客户端无法解析/渲染的消息类型
  bool get isUnsupported => type == MessageType.unsupported;

  /// 最后一次编辑时间
  final DateTime? editedAt;
  final int? roomSeq;

  /// 事件
  final String? eventKind;
  final int? eventTargetMid;

  /// 本地上传中占位消息
  final bool isPlaceholder;
  final double? uploadProgress;

  ChatMessage({
    required this.id,
    this.mid,
    this.clientMid,
    this.senderUid,
    this.status = MessageStatus.sent,
    required this.text,
    required this.timestamp,
    required this.isMe,
    this.senderName,
    this.senderAvatar,
    this.type = MessageType.text,
    this.media,
    this.contentType = 'plain',
    this.mergedForward,
    this.forwardedMessage,
    this.ackError,
    this.mentionedUids = const [],
    this.mentionsMe = false,
    this.shouldAlert,
    this.quoteMid,
    this.quotePreview,
    this.forwardedMid,
    this.forwardPreview,
    this.isDeleted = false,
    this.deletedAt,
    this.deletedBy,
    this.rawPayload,
    this.editedAt,
    this.roomSeq,
    this.eventKind,
    this.eventTargetMid,
    this.isPlaceholder = false,
    this.uploadProgress,
  });

  /// 消息列表排序比较器
  static int compareByOrder(
    ChatMessage a,
    ChatMessage b,
    String Function(ChatMessage) dedupKey,
  ) {
    final aSeq = a.roomSeq;
    final bSeq = b.roomSeq;
    if (aSeq != null && bSeq != null && aSeq != bSeq) {
      return aSeq.compareTo(bSeq);
    }
    final byTime = a.timestamp.compareTo(b.timestamp);
    if (byTime != 0) return byTime;
    if (aSeq != null && bSeq == null) return -1;
    if (aSeq == null && bSeq != null) return 1;
    return dedupKey(a).compareTo(dedupKey(b));
  }

  String get localIdentityKey {
    final client = clientMid;
    if (client == null || client.isEmpty) return 'id:$id';
    if (isMe) return 'sender:self:$client';
    if (senderUid != null) return 'sender:$senderUid:$client';
    if (mid != null) return 'mid:$mid';
    return 'unknown:${id.length}:$id:$client';
  }

  ChatMessage withLocalSender(int activeUid) =>
      isMe && senderUid != activeUid && (senderUid == null || senderUid == 0)
          ? copyWith(senderUid: activeUid)
          : this;

  bool matchesMessage(ChatMessage other) =>
      (mid != null && mid == other.mid) ||
      localIdentityKey == other.localIdentityKey;

  /// 按服务端 mid 去重，同 mid 只保留第一条
  static List<ChatMessage> dedupeByMid(List<ChatMessage> messages) {
    final seen = <int>{};
    List<ChatMessage>? unique;
    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      final mid = message.mid;
      if (mid != null && !seen.add(mid)) {
        unique ??= messages.sublist(0, i);
      } else {
        unique?.add(message);
      }
    }
    return unique ?? messages;
  }

  /// 渲染相关内容是否一致（实例不同但 UI 无需重绘时 1
  static bool sameRenderedContent(ChatMessage a, ChatMessage b) {
    if (identical(a, b)) return true;
    return a.id == b.id &&
        a.mid == b.mid &&
        a.clientMid == b.clientMid &&
        a.status == b.status &&
        a.isMe == b.isMe &&
        a.roomSeq == b.roomSeq &&
        a.ackError == b.ackError &&
        a.text == b.text &&
        a.isDeleted == b.isDeleted &&
        a.editedAt == b.editedAt &&
        a.type == b.type &&
        a.contentType == b.contentType &&
        _sameRawPayload(a.rawPayload, b.rawPayload) &&
        _sameMergedForward(a.mergedForward, b.mergedForward) &&
        _sameForwardedMessage(a.forwardedMessage, b.forwardedMessage) &&
        a.senderUid == b.senderUid &&
        a.senderName == b.senderName &&
        a.senderAvatar == b.senderAvatar &&
        a.timestamp == b.timestamp &&
        a.quoteMid == b.quoteMid &&
        a.forwardedMid == b.forwardedMid &&
        a.mentionsMe == b.mentionsMe &&
        a.isPlaceholder == b.isPlaceholder &&
        a.uploadProgress == b.uploadProgress &&
        _sameIntList(a.mentionedUids, b.mentionedUids) &&
        _samePreview(a.quotePreview, b.quotePreview) &&
        _samePreview(a.forwardPreview, b.forwardPreview) &&
        _sameMedia(a.media, b.media);
  }

  static bool _sameIntList(List<int> a, List<int> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _sameRawPayload(
    Map<String, dynamic>? a,
    Map<String, dynamic>? b,
  ) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    try {
      return jsonEncode(a) == jsonEncode(b);
    } catch (_) {
      return false;
    }
  }

  static bool _samePreview(QuotedMessagePreview? a, QuotedMessagePreview? b) {
    if (a == null || b == null) return a == b;
    return a.mid == b.mid &&
        a.senderUid == b.senderUid &&
        a.senderName == b.senderName &&
        a.content == b.content &&
        a.contentType == b.contentType &&
        a.fileHash == b.fileHash &&
        a.fileName == b.fileName &&
        a.isDeleted == b.isDeleted &&
        a.isMissing == b.isMissing;
  }

  static bool _sameMergedForward(
    MergedForwardPreview? a,
    MergedForwardPreview? b,
  ) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    if (a.version != b.version ||
        a.kind != b.kind ||
        a.sourceIsGroup != b.sourceIsGroup ||
        a.redirectedBy != b.redirectedBy ||
        a.sourceRoomId != b.sourceRoomId ||
        a.sourceRoomName != b.sourceRoomName ||
        a.messageCount != b.messageCount ||
        a.messages.length != b.messages.length) {
      return false;
    }
    for (var i = 0; i < a.messages.length; i++) {
      final x = a.messages[i];
      final y = b.messages[i];
      if (x.mid != y.mid ||
          x.senderUid != y.senderUid ||
          x.senderName != y.senderName ||
          x.sendTime != y.sendTime ||
          x.content != y.content ||
          x.contentType != y.contentType ||
          x.fileHash != y.fileHash ||
          x.fileName != y.fileName ||
          x.durationMs != y.durationMs) {
        return false;
      }
    }
    return true;
  }

  static bool _sameForwardedMessage(
    ForwardedMessagePreview? a,
    ForwardedMessagePreview? b,
  ) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    return a.sourceMid == b.sourceMid &&
        a.senderUid == b.senderUid &&
        a.senderName == b.senderName &&
        a.sourceRoomId == b.sourceRoomId &&
        a.sourceRoomName == b.sourceRoomName &&
        a.sourceIsGroup == b.sourceIsGroup &&
        a.contentType == b.contentType &&
        a.content == b.content &&
        a.fileHash == b.fileHash &&
        a.fileName == b.fileName &&
        a.durationMs == b.durationMs &&
        a.sendTime == b.sendTime;
  }

  static bool _sameMedia(MessageMedia? a, MessageMedia? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;

    // 如果 bytes 都存在且相同，那么 fileHash 和 path 的变化不影响渲染
    final aBytes = a.bytes;
    final bBytes = b.bytes;
    if (aBytes != null && bBytes != null) {
      if (!identical(aBytes, bBytes) && !_sameIntList(aBytes, bBytes)) return false;
      // 媒体元数据（宽高/blurhash/缩略图）变化仍需 rewrite all!
      return a.fileName == b.fileName &&
             a.fileSize == b.fileSize &&
             a.mimeType == b.mimeType &&
             a.aspectRatio == b.aspectRatio &&
             a.width == b.width &&
             a.height == b.height &&
             a.blurhash == b.blurhash &&
             a.durationMs == b.durationMs &&
             a.hasThumb == b.hasThumb;
    }

    // bytes 不同或不存在时
    if (a.path != b.path ||
        a.fileName != b.fileName ||
        a.fileSize != b.fileSize ||
        a.mimeType != b.mimeType ||
        a.aspectRatio != b.aspectRatio ||
        a.fileHash != b.fileHash ||
        a.width != b.width ||
        a.height != b.height ||
        a.blurhash != b.blurhash ||
        a.durationMs != b.durationMs ||
        a.hasThumb != b.hasThumb) {
      return false;
    }
    return identical(aBytes, bBytes);
  }

  ChatMessage copyWith({
    String? id,
    int? mid,
    String? clientMid,
    int? senderUid,
    MessageStatus? status,
    String? text,
    DateTime? timestamp,
    bool? isMe,
    String? senderName,
    String? senderAvatar,
    MessageType? type,
    MessageMedia? media,
    String? contentType,
    MergedForwardPreview? mergedForward,
    ForwardedMessagePreview? forwardedMessage,
    String? ackError,
    bool clearAckError = false,
    List<int>? mentionedUids,
    bool? mentionsMe,
    bool? shouldAlert,
    int? quoteMid,
    QuotedMessagePreview? quotePreview,
    int? forwardedMid,
    QuotedMessagePreview? forwardPreview,
    bool? isDeleted,
    DateTime? deletedAt,
    int? deletedBy,
    Map<String, dynamic>? rawPayload,
    DateTime? editedAt,
    int? roomSeq,
    String? eventKind,
    int? eventTargetMid,
    bool clearMedia = false,
    bool? isPlaceholder,
    double? uploadProgress,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      mid: mid ?? this.mid,
      clientMid: clientMid ?? this.clientMid,
      senderUid: senderUid ?? this.senderUid,
      status: status ?? this.status,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isMe: isMe ?? this.isMe,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      type: type ?? this.type,
      media: clearMedia ? null : media ?? this.media,
      contentType: contentType ?? this.contentType,
      mergedForward: mergedForward ?? this.mergedForward,
      forwardedMessage: forwardedMessage ?? this.forwardedMessage,
      ackError: clearAckError ? null : ackError ?? this.ackError,
      mentionedUids: mentionedUids ?? this.mentionedUids,
      mentionsMe: mentionsMe ?? this.mentionsMe,
      shouldAlert: shouldAlert ?? this.shouldAlert,
      quoteMid: quoteMid ?? this.quoteMid,
      quotePreview: quotePreview ?? this.quotePreview,
      forwardedMid: forwardedMid ?? this.forwardedMid,
      forwardPreview: forwardPreview ?? this.forwardPreview,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      deletedBy: deletedBy ?? this.deletedBy,
      rawPayload: rawPayload ?? this.rawPayload,
      editedAt: editedAt ?? this.editedAt,
      roomSeq: roomSeq ?? this.roomSeq,
      eventKind: eventKind ?? this.eventKind,
      eventTargetMid: eventTargetMid ?? this.eventTargetMid,
      isPlaceholder: isPlaceholder ?? this.isPlaceholder,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }

  /// 根据单条转发快照解析
  static ({MessageType type, String text, MessageMedia? media})
  forwardedDisplayOf(ForwardedMessagePreview? forward) {
    if (forward == null) {
      return (type: MessageType.text, text: '', media: null);
    }
    if (forward.contentType == 'file' && forward.fileHash != null) {
      final hash = forward.fileHash!;
      final attachment = FileAttachment(
        hash: hash,
        fileName: forward.fileName ?? hash,
      );
      final type = attachment.isImage
          ? MessageType.image
          : attachment.isVideo
          ? MessageType.video
          : attachment.isAudio
          ? MessageType.audio
          : MessageType.file;
      return (
        type: type,
        text: '[FILE]',
        media: MessageMedia(
          path: hash,
          fileName: forward.fileName,
          fileHash: hash,
          mimeType: attachment.resolvedMimeType,
          durationMs: forward.durationMs,
        ),
      );
    }
    if (forward.contentType == 'redirect') {
      // 复合消息只展示转发标记与占位，不携带内部具体内容
      return (type: MessageType.text, text: '', media: null);
    }
    return (type: MessageType.text, text: forward.content, media: null);
  }

  /// 解析服务端 MESSAGE.NEW 推送 / /message/sync 返回的单条消息
  ///
  /// 载荷 == 旧的 notification.info
  /// event/title/content/sender/mid/
  /// client_mid/room_id/group_id/room_seq/quote_preview/forwarded/
  /// forward_preview/file/mentioned_uids/mentions_me/should_alert。
  factory ChatMessage.fromServerMessage(
    Map<String, dynamic> json, {
    required int myUid,
    String? senderName,
    String? senderAvatar,
  }) {
    final event = (json['event'] as String?) ?? 'message.plain';
    final content = (json['content'] as String?) ?? '';
    final clientMid = json['client_mid'] as String?;
    final mid = _asInt(json['mid']);
    final roomSeq = _asInt(json['room_seq']);
    final rawSender = json['sender']?.toString();
    final senderUid = _parseSenderUid(rawSender);
    final isMe = senderUid == myUid;
    final dt = _serverDateTime(
      json['title']?.toString() ??
          json['send_time']?.toString() ??
          json['time_stamp']?.toString(),
    );
    final id =
        mid?.toString() ??
        '${dt.millisecondsSinceEpoch}-${senderUid ?? 0}-${clientMid ?? roomSeq?.toString() ?? ''}';
    final suid = senderUid;
    final serverSenderName = (json['sender_name'] as String?)?.trim();
    final resolvedName = isMe
        ? null
        : (serverSenderName != null && serverSenderName.isNotEmpty
              ? serverSenderName
              : (senderName ?? (suid == null ? 'User' : 'User $suid')));
    final quoteMid = _asInt(json['quote']);
    final quoteRaw =
        json['quote_preview'] ??
        json['reply_preview'] ??
        json['quoted_message'] ??
        (json['quote'] is Map ? json['quote'] : null);
    final quotePreview = _quotePreview(quoteRaw, quoteMid);
    final forwardedMid = _asInt(json['forwarded']);
    final forwardPreview = _quotePreview(
      json['forward_preview'] ?? json['forwarded_message'],
      forwardedMid,
    );
    final mentionedUids = (json['mentioned_uids'] as List<dynamic>? ?? const [])
        .whereType<num>()
        .map((uid) => uid.toInt())
        .toList();

    final rawContentType = (json['content_type'] as String?) ?? '';
    final knownEvent =
        event == 'message.plain' ||
        event == 'message.file' ||
        event == 'message.forward' ||
        event == 'message.redirect';
    final knownContentType =
        rawContentType.isEmpty ||
        rawContentType == 'plain' ||
        rawContentType == 'file' ||
        rawContentType == 'forward' ||
        rawContentType == 'redirect';
    if (!knownEvent || !knownContentType) {
      return ChatMessage(
        id: id,
        mid: mid,
        clientMid: clientMid,
        senderUid: suid,
        text: '',
        timestamp: dt,
        isMe: isMe,
        senderName: resolvedName,
        senderAvatar: senderAvatar,
        type: MessageType.unsupported,
        contentType: rawContentType.isEmpty ? 'unsupported' : rawContentType,
        rawPayload: Map<String, dynamic>.from(json),
        mentionedUids: mentionedUids,
        mentionsMe: json['mentions_me'] as bool? ?? false,
        shouldAlert: json['should_alert'] as bool?,
        quoteMid: quotePreview?.mid,
        quotePreview: quotePreview,
        forwardedMid: forwardedMid,
        forwardPreview: forwardPreview,
        editedAt: _dateTimeFromServer(json['edited_at']),
        roomSeq: roomSeq,
      );
    }
    if (event == 'message.redirect' || rawContentType == 'redirect') {
      final mergedForward = MergedForwardPreview.parse(content);
      return ChatMessage(
        id: id,
        mid: mid,
        clientMid: clientMid,
        senderUid: suid,
        text: '',
        timestamp: dt,
        isMe: isMe,
        senderName: resolvedName,
        senderAvatar: senderAvatar,
        type: MessageType.mergedForward,
        contentType: 'redirect',
        mergedForward: mergedForward,
        mentionedUids: mentionedUids,
        mentionsMe: json['mentions_me'] as bool? ?? false,
        shouldAlert: json['should_alert'] as bool?,
        forwardedMid: forwardedMid,
        roomSeq: roomSeq,
      );
    }

    if (event == 'message.forward' || rawContentType == 'forward') {
      final forwardSnapshot = ForwardedMessagePreview.parse(content);
      final display = ChatMessage.forwardedDisplayOf(forwardSnapshot);
      return ChatMessage(
        id: id,
        mid: mid,
        clientMid: clientMid,
        senderUid: suid,
        text: display.text,
        timestamp: dt,
        isMe: isMe,
        senderName: resolvedName,
        senderAvatar: senderAvatar,
        type: display.type,
        media: display.media,
        contentType: 'forward',
        forwardedMessage: forwardSnapshot,
        mentionedUids: mentionedUids,
        mentionsMe: json['mentions_me'] as bool? ?? false,
        shouldAlert: json['should_alert'] as bool?,
        quoteMid: quotePreview?.mid,
        quotePreview: quotePreview,
        forwardedMid: forwardedMid,
        editedAt: _dateTimeFromServer(json['edited_at']),
        roomSeq: roomSeq,
      );
    }

    final rawFileHash = json['file_hash']?.toString();
    if (event == 'message.file' || rawFileHash != null) {
      final fileHash = rawFileHash ?? content;
      final attachment = FileAttachment.fromMap(
        _mergeFilePayload(
          json['file'] is Map
              ? Map<String, dynamic>.from(json['file'] as Map)
              : null,
          json,
          fileHash,
        ),
      );
      MessageType msgType;
      final mime = attachment.mimeType ?? '';
      if (mime.startsWith('image/')) {
        msgType = MessageType.image;
      } else if (mime.startsWith('video/')) {
        msgType = MessageType.video;
      } else if (mime.startsWith('audio/')) {
        msgType = MessageType.audio;
      } else {
        msgType = MessageType.file;
      }
      return ChatMessage(
        id: id,
        mid: mid,
        clientMid: clientMid,
        senderUid: suid,
        text: '[FILE]',
        timestamp: dt,
        isMe: isMe,
        senderName: resolvedName,
        senderAvatar: senderAvatar,
        type: msgType,
        media: MessageMedia(
          path: fileHash,
          fileName: attachment.fileName,
          fileSize: attachment.fileSize,
          mimeType: attachment.mimeType,
          fileHash: fileHash,
          width: attachment.width,
          height: attachment.height,
          blurhash: attachment.blurhash,
          hasThumb: attachment.hasThumb,
          aspectRatio: attachment.aspectRatio,
          durationMs: _asInt(json['duration']),
        ),
        mentionedUids: mentionedUids,
        mentionsMe: json['mentions_me'] as bool? ?? false,
        shouldAlert: json['should_alert'] as bool?,
        quoteMid: quotePreview?.mid,
        quotePreview: quotePreview,
        forwardedMid: forwardedMid,
        forwardPreview: forwardPreview,
        editedAt: _dateTimeFromServer(json['edited_at']),
        roomSeq: roomSeq,
      );
    }

    final deleted = json['deleted'] == true || json['deleted_at'] != null;
    return ChatMessage(
      id: id,
      mid: mid,
      clientMid: clientMid,
      senderUid: suid,
      text: content,
      timestamp: dt,
      isMe: isMe,
      senderName: resolvedName,
      senderAvatar: senderAvatar,
      type: MessageType.text,
      mentionedUids: mentionedUids,
      mentionsMe: json['mentions_me'] as bool? ?? false,
      shouldAlert: json['should_alert'] as bool?,
      quoteMid: quotePreview?.mid,
      quotePreview: quotePreview,
      forwardedMid: forwardedMid,
      forwardPreview: forwardPreview,
      isDeleted: deleted,
      deletedAt: _dateTimeFromServer(json['deleted_at']),
      deletedBy: _asInt(json['deleted_by']),
      editedAt: _dateTimeFromServer(json['edited_at']),
      roomSeq: roomSeq,
    );
  }

  factory ChatMessage.fromNotification({
    required NotificationInfo notification,
    required int myUid,
    String? senderName,
    String? senderAvatar,
  }) {
    final event = notification.event;
    final content = notification.content;
    final clientMid = notification.clientMid;
    final rawSenderUid = notification.senderUid;
    final senderUid = rawSenderUid;
    final serverMid = notification.mid;

    final isMe = senderUid != null && senderUid == myUid;
    final dt = notification.dateTime;
    final id = serverMid?.toString() ?? notification.timeStamp.toString();
    final suid = rawSenderUid;
    final resolvedName = isMe
        ? null
        : (senderName ?? (senderUid == null ? 'User' : 'User $senderUid'));

    if (event == 'message.redirect') {
      final mergedForward = MergedForwardPreview.parse(content);
      return ChatMessage(
        id: id,
        mid: serverMid,
        clientMid: clientMid,
        senderUid: suid,
        text: '',
        timestamp: dt,
        isMe: isMe,
        senderName: resolvedName,
        senderAvatar: senderAvatar,
        type: MessageType.mergedForward,
        contentType: 'redirect',
        mergedForward: mergedForward,
        mentionedUids: notification.mentionedUids,
        mentionsMe: notification.mentionsMe,
        shouldAlert: notification.shouldAlert,
        forwardedMid: notification.forwardedMid,
      );
    }

    if (event == 'message.forward') {
      final forwardSnapshot = ForwardedMessagePreview.parse(content);
      final display = ChatMessage.forwardedDisplayOf(forwardSnapshot);
      return ChatMessage(
        id: id,
        mid: serverMid,
        clientMid: clientMid,
        senderUid: suid,
        text: display.text,
        timestamp: dt,
        isMe: isMe,
        senderName: resolvedName,
        senderAvatar: senderAvatar,
        type: display.type,
        media: display.media,
        contentType: 'forward',
        forwardedMessage: forwardSnapshot,
        mentionedUids: notification.mentionedUids,
        mentionsMe: notification.mentionsMe,
        shouldAlert: notification.shouldAlert,
        quoteMid: notification.quoteMid,
        quotePreview: _quotePreview(
          notification.quotePreview,
          notification.quoteMid,
        ),
        forwardedMid: notification.forwardedMid,
      );
    }

    if (event == 'message.file' || notification.fileHash != null) {
      final fileHash = notification.fileHash ?? content;
      final attachment = FileAttachment.fromMap(
        _mergeFilePayload(
          notification.fileMetadata,
          const <String, dynamic>{},
          fileHash,
        ),
      );
      MessageType msgType;
      final mime = attachment.mimeType ?? '';
      if (mime.startsWith('image/')) {
        msgType = MessageType.image;
      } else if (mime.startsWith('video/')) {
        msgType = MessageType.video;
      } else if (mime.startsWith('audio/')) {
        msgType = MessageType.audio;
      } else {
        msgType = MessageType.file;
      }
      return ChatMessage(
        id: id,
        mid: serverMid,
        clientMid: clientMid,
        senderUid: suid,
        text: '[FILE]',
        timestamp: dt,
        isMe: isMe,
        senderName: resolvedName,
        senderAvatar: senderAvatar,
        type: msgType,
        media: MessageMedia(
          path: fileHash,
          fileName: attachment.fileName,
          fileSize: attachment.fileSize,
          mimeType: attachment.mimeType,
          fileHash: fileHash,
          width: attachment.width,
          height: attachment.height,
          blurhash: attachment.blurhash,
          hasThumb: attachment.hasThumb,
          aspectRatio: attachment.aspectRatio,
          durationMs: notification.durationMs,
        ),
        mentionedUids: notification.mentionedUids,
        mentionsMe: notification.mentionsMe,
        shouldAlert: notification.shouldAlert,
        quoteMid:
            notification.quoteMid ??
            _quotePreview(notification.quotePreview, null)?.mid,
        quotePreview: _quotePreview(
          notification.quotePreview,
          notification.quoteMid,
        ),
        forwardedMid: notification.forwardedMid,
        forwardPreview: _quotePreview(
          notification.forwardPreview,
          notification.forwardedMid,
        ),
      );
    }

    return ChatMessage(
      id: id,
      mid: serverMid,
      clientMid: clientMid,
      senderUid: suid,
      text: content,
      timestamp: dt,
      isMe: isMe,
      senderName: resolvedName,
      senderAvatar: senderAvatar,
      type: MessageType.text,
      mentionedUids: notification.mentionedUids,
      mentionsMe: notification.mentionsMe,
      shouldAlert: notification.shouldAlert,
      quoteMid:
          notification.quoteMid ??
          _quotePreview(notification.quotePreview, null)?.mid,
      quotePreview: _quotePreview(
        notification.quotePreview,
        notification.quoteMid,
      ),
      forwardedMid: notification.forwardedMid,
      forwardPreview: _quotePreview(
        notification.forwardPreview,
        notification.forwardedMid,
      ),
    );
  }

  /// 解析事件
  static ({String kind, int? targetMid})? parseEventEnvelope(String content) {
    try {
      final decoded = jsonDecode(content);
      if (decoded is! Map) return null;
      final kind = decoded['kind'];
      if (kind is! String || kind.isEmpty) return null;
      return (
        kind: kind,
        targetMid: (decoded['target_mid'] as num?)?.toInt(),
      );
    } catch (_) {
      return null;
    }
  }

  factory ChatMessage.fromMessageRecord(Map<String, dynamic> json, int myUid) {
    final mid = (json['mid'] as num?)?.toInt();
    final clientMid = json['client_mid'] as String?;
    // User 0 是 汪昱帆 啊
    // 这个 神秘 DPSK 写代码不测试的吗
    // 亏 你 给 我 写 六百多个 测试
    // 还 专门 检测 必须 排除 细数繁星
    // 真是 让 区（我是区） 无语
    // 果然是 吃 白饭 的 fat fish
    final senderUid = (json['sender_uid'] as num?)?.toInt();
    final rawSenderName = (json['sender_name'] as String?)?.trim();
    final senderName = rawSenderName == null || rawSenderName.isEmpty
        ? null
        : rawSenderName;
    final content = json['content'] as String? ?? '';
    final contentType = json['content_type'] as String? ?? 'plain';
    final sendTime = (json['send_time'] as num?)?.toDouble() ?? 0.0;
    final deleted = json['deleted'] == true || json['deleted_at'] != null;
    final quoteMid = _asInt(json['quote']);
    final quoteRaw =
        json['quote_preview'] ??
        json['reply_preview'] ??
        json['quoted_message'] ??
        (json['quote'] is Map ? json['quote'] : null);
    final quotePreview = _quotePreview(quoteRaw, quoteMid);
    final forwardedMid = _asInt(json['forwarded']);
    final forwardPreview = _quotePreview(
      json['forward_preview'] ?? json['forwarded_message'],
      forwardedMid,
    );
    final mentionedUids = (json['mentioned_uids'] as List<dynamic>? ?? const [])
        .map((uid) => (uid as num).toInt())
        .toList();
    final roomSeq = _asInt(json['room_seq']);

    final isMe = senderUid != null && senderUid == myUid;
    final dt = DateTime.fromMillisecondsSinceEpoch((sendTime * 1000).toInt());
    final deletedAt = _dateTimeFromServer(json['deleted_at']);

    if (deleted) {
      return ChatMessage(
        id:
            mid?.toString() ??
            '${dt.millisecondsSinceEpoch}-${senderUid ?? 0}-${clientMid ?? roomSeq?.toString() ?? ''}',
        mid: mid,
        clientMid: clientMid,
        senderUid: senderUid,
        text: '',
        timestamp: dt,
        isMe: isMe,
        isDeleted: true,
        deletedAt: deletedAt,
        deletedBy: _asInt(json['deleted_by']),
        quoteMid: quoteMid,
        quotePreview: quotePreview,
        forwardedMid: forwardedMid,
        forwardPreview: forwardPreview,
        roomSeq: roomSeq,
      );
    }

    if (contentType == 'redirect') {
      final mergedForward = MergedForwardPreview.parse(content);
      return ChatMessage(
        id:
            mid?.toString() ??
            '${dt.millisecondsSinceEpoch}-${senderUid ?? 0}-${clientMid ?? roomSeq?.toString() ?? ''}',
        mid: mid,
        clientMid: clientMid,
        senderUid: senderUid,
        text: '',
        timestamp: dt,
        isMe: isMe,
        senderName: senderName,
        type: MessageType.mergedForward,
        contentType: 'redirect',
        mergedForward: mergedForward,
        mentionedUids: mentionedUids,
        mentionsMe: mentionedUids.contains(myUid),
        quoteMid: quoteMid,
        quotePreview: quotePreview,
        forwardedMid: forwardedMid,
        forwardPreview: forwardPreview,
        roomSeq: roomSeq,
      );
    }

    if (contentType == 'forward') {
      final forwardSnapshot = ForwardedMessagePreview.parse(content);
      final display = ChatMessage.forwardedDisplayOf(forwardSnapshot);
      return ChatMessage(
        id:
            mid?.toString() ??
            '${dt.millisecondsSinceEpoch}-${senderUid ?? 0}-${clientMid ?? roomSeq?.toString() ?? ''}',
        mid: mid,
        clientMid: clientMid,
        senderUid: senderUid,
        text: display.text,
        timestamp: dt,
        isMe: isMe,
        senderName: senderName,
        type: display.type,
        media: display.media,
        contentType: 'forward',
        forwardedMessage: forwardSnapshot,
        mentionedUids: mentionedUids,
        mentionsMe: mentionedUids.contains(myUid),
        quoteMid: quoteMid,
        quotePreview: quotePreview,
        forwardedMid: forwardedMid,
        roomSeq: roomSeq,
      );
    }

    final recordFileHash = json['file_hash'] as String?;
    if (contentType == 'file' || recordFileHash != null) {
      final fileHash = recordFileHash ?? content;
      final nestedMetadata = json['file_metadata'] is Map
          ? Map<String, dynamic>.from(json['file_metadata'] as Map)
          : json['file'] is Map
          ? Map<String, dynamic>.from(json['file'] as Map)
          : null;
      final attachment = FileAttachment.fromMap(
        _mergeFilePayload(nestedMetadata, json, fileHash),
      );
      MessageType msgType;
      final mime = attachment.mimeType ?? '';
      if (mime.startsWith('image/')) {
        msgType = MessageType.image;
      } else if (mime.startsWith('video/')) {
        msgType = MessageType.video;
      } else if (mime.startsWith('audio/')) {
        msgType = MessageType.audio;
      } else {
        msgType = MessageType.file;
      }
      return ChatMessage(
        id:
            mid?.toString() ??
            '${dt.millisecondsSinceEpoch}-${senderUid ?? 0}-${clientMid ?? roomSeq?.toString() ?? ''}',
        mid: mid,
        clientMid: clientMid,
        senderUid: senderUid,
        text: '[FILE]',
        timestamp: dt,
        isMe: isMe,
        senderName: senderName,
        type: msgType,
        media: MessageMedia(
          path: fileHash,
          fileName: attachment.fileName,
          fileSize: attachment.fileSize,
          mimeType: attachment.mimeType,
          fileHash: fileHash,
          width: attachment.width,
          height: attachment.height,
          blurhash: attachment.blurhash,
          hasThumb: attachment.hasThumb,
          aspectRatio: attachment.aspectRatio,
          durationMs: _asInt(json['duration']),
        ),
        mentionedUids: mentionedUids,
        mentionsMe: mentionedUids.contains(myUid),
        quoteMid: quoteMid,
        quotePreview: quotePreview,
        forwardedMid: forwardedMid,
        forwardPreview: forwardPreview,
        roomSeq: roomSeq,
      );
    }

    if (contentType == 'event') {
      final envelope = parseEventEnvelope(content);
      return ChatMessage(
        id:
            mid?.toString() ??
            '${dt.millisecondsSinceEpoch}-${senderUid ?? 0}-${clientMid ?? roomSeq?.toString() ?? ''}',
        mid: mid,
        clientMid: clientMid,
        senderUid: senderUid,
        text: '',
        timestamp: dt,
        isMe: isMe,
        contentType: 'event',
        eventKind: envelope?.kind,
        eventTargetMid: envelope?.targetMid,
        roomSeq: roomSeq,
      );
    }

    if (contentType != 'plain') {
      return ChatMessage(
        id:
            mid?.toString() ??
            '${dt.millisecondsSinceEpoch}-${senderUid ?? 0}-${clientMid ?? roomSeq?.toString() ?? ''}',
        mid: mid,
        clientMid: clientMid,
        senderUid: senderUid,
        text: '',
        timestamp: dt,
        isMe: isMe,
        senderName: senderName,
        type: MessageType.unsupported,
        contentType: contentType.isEmpty ? 'unsupported' : contentType,
        rawPayload: Map<String, dynamic>.from(json),
        mentionedUids: mentionedUids,
        mentionsMe: mentionedUids.contains(myUid),
        quoteMid: quoteMid,
        quotePreview: quotePreview,
        forwardedMid: forwardedMid,
        forwardPreview: forwardPreview,
        editedAt: _dateTimeFromServer(json['edited_at']),
        roomSeq: roomSeq,
      );
    }

    return ChatMessage(
      id:
          mid?.toString() ??
          '${dt.millisecondsSinceEpoch}-${senderUid ?? 0}-${clientMid ?? roomSeq?.toString() ?? ''}',
      mid: mid,
      clientMid: clientMid,
      senderUid: senderUid,
      text: content,
      timestamp: dt,
      isMe: isMe,
      senderName: senderName,
      type: MessageType.text,
      mentionedUids: mentionedUids,
      mentionsMe: mentionedUids.contains(myUid),
      quoteMid: quoteMid,
      quotePreview: quotePreview,
      forwardedMid: forwardedMid,
      forwardPreview: forwardPreview,
      roomSeq: roomSeq,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mid': mid,
      'clientMid': clientMid,
      'senderUid': senderUid,
      'status': status.index,
      'text': text,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isMe': isMe,
      'senderName': senderName,
      'senderAvatar': senderAvatar,
      'type': type.index,
      'contentType': contentType,
      if (mergedForward != null) 'mergedForward': mergedForward!.toJson(),
      if (forwardedMessage != null)
        'forwardedMessage': forwardedMessage!.toJson(),
      'ackError': ackError,
      'mentionedUids': mentionedUids,
      'mentionsMe': mentionsMe,
      'shouldAlert': shouldAlert,
      'quoteMid': quoteMid,
      if (quotePreview != null) 'quotePreview': quotePreview!.toJson(),
      'forwardedMid': forwardedMid,
      if (forwardPreview != null) 'forwardPreview': forwardPreview!.toJson(),
      'isDeleted': isDeleted,
      if (deletedAt != null) 'deletedAt': deletedAt!.millisecondsSinceEpoch,
      if (editedAt != null) 'editedAt': editedAt!.millisecondsSinceEpoch,
      if (rawPayload != null) 'rawPayload': rawPayload,
      'deletedBy': deletedBy,
      'roomSeq': roomSeq,
      if (media != null)
        'media': {
          'path': media!.path,
          'fileName': media!.fileName,
          'fileSize': media!.fileSize,
          'mimeType': media!.mimeType,
          'fileHash': media!.fileHash,
          // 媒体元数据持久化：重启/离线时仍能显示 blurhash 占位、缩略图与防跳动布局
          if (media!.width != null) 'width': media!.width,
          if (media!.height != null) 'height': media!.height,
          if (media!.aspectRatio != null) 'aspectRatio': media!.aspectRatio,
          if (media!.blurhash != null) 'blurhash': media!.blurhash,
          if (media!.durationMs != null) 'durationMs': media!.durationMs,
          if (media!.hasThumb) 'hasThumb': true,
        },
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json, {int? activeUid}) {
    MessageMedia? media;
    if (json['media'] is Map) {
      final m = json['media'] as Map<String, dynamic>;
      media = MessageMedia(
        path: m['path'] as String? ?? '',
        fileName: m['fileName'] as String?,
        fileSize: _asInt(m['fileSize']),
        mimeType: m['mimeType'] as String?,
        fileHash: m['fileHash'] as String?,
        width: _asInt(m['width']),
        height: _asInt(m['height']),
        aspectRatio: (m['aspectRatio'] as num?)?.toDouble(),
        blurhash: m['blurhash'] as String?,
        durationMs: _asInt(m['durationMs']),
        hasThumb: m['hasThumb'] == true,
      );
    }
    final rawStatus =
        (json['status'] as num?)?.toInt() ?? MessageStatus.sent.index;
    final rawType = (json['type'] as num?)?.toInt() ?? MessageType.text.index;
    final status = rawStatus >= 0 && rawStatus < MessageStatus.values.length
        ? MessageStatus.values[rawStatus]
        : MessageStatus.sent;
    var type = rawType >= 0 && rawType < MessageType.values.length
        ? MessageType.values[rawType]
        : MessageType.unsupported;
    var contentType = json['contentType'] as String? ?? 'plain';
    if (const {
      'plain',
      'file',
      'forward',
      'redirect',
      'event',
    }.contains(contentType) == false) {
      type = MessageType.unsupported;
    }
    final rawPayload = json['rawPayload'] is Map
        ? Map<String, dynamic>.from(json['rawPayload'] as Map)
        : (type == MessageType.unsupported
              ? Map<String, dynamic>.from(json)
              : null);
    if (type == MessageType.file && media != null) {
      final name = media.fileName;
      if (name != null && name.isNotEmpty) {
        final probe = FileAttachment(
          hash: media.fileHash ?? media.path,
          fileName: name,
        );
        final derived = probe.isImage
            ? MessageType.image
            : probe.isVideo
            ? MessageType.video
            : probe.isAudio
            ? MessageType.audio
            : null;
        if (derived != null) {
          type = derived;
          media = media.copyWith(mimeType: probe.resolvedMimeType);
        }
      }
    }
    var senderUid = _asInt(json['senderUid']);
    final legacyIsMe = json['isMe'] as bool? ?? false;
    final legacyPendingSelf = senderUid == 0 && json['mid'] == null &&
        (status == MessageStatus.pending || status == MessageStatus.failed);
    if ((senderUid == null || legacyPendingSelf) && activeUid != null && legacyIsMe) {
      senderUid = activeUid;
    }
    return ChatMessage(
      id: json['id'] as String? ?? '',
      mid: _asInt(json['mid']),
      clientMid: json['clientMid'] as String?,
      senderUid: senderUid,
      status: status,
      text: json['text'] as String? ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (json['timestamp'] as num?)?.toInt() ?? 0,
      ),
      isMe: activeUid != null && senderUid != null
          ? senderUid == activeUid
          : legacyIsMe,
      senderName: json['senderName'] as String?,
      senderAvatar: json['senderAvatar'] as String?,
      type: type,
      media: media,
      contentType: contentType,
      rawPayload: rawPayload,
      mergedForward: json['mergedForward'] is Map
          ? MergedForwardPreview.fromMap(
              Map<String, dynamic>.from(json['mergedForward'] as Map),
            )
          : null,
      forwardedMessage: json['forwardedMessage'] is Map
          ? ForwardedMessagePreview.fromMap(
              Map<String, dynamic>.from(json['forwardedMessage'] as Map),
            )
          : null,
      ackError: json['ackError'] as String?,
      mentionedUids: (json['mentionedUids'] as List<dynamic>? ?? const [])
          .whereType<num>()
          .map((uid) => uid.toInt())
          .toList(),
      mentionsMe: json['mentionsMe'] as bool? ?? false,
      shouldAlert: json['shouldAlert'] as bool?,
      quoteMid: _asInt(json['quoteMid']),
      quotePreview: json['quotePreview'] is Map
          ? QuotedMessagePreview.fromJson(
              Map<String, dynamic>.from(json['quotePreview'] as Map),
            )
          : null,
      forwardedMid: _asInt(json['forwardedMid']),
      forwardPreview: json['forwardPreview'] is Map
          ? QuotedMessagePreview.fromJson(
              Map<String, dynamic>.from(json['forwardPreview'] as Map),
            )
          : null,
      isDeleted: json['isDeleted'] as bool? ?? false,
      deletedAt: _asInt(json['deletedAt']) == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(_asInt(json['deletedAt'])!),
      deletedBy: _asInt(json['deletedBy']),
      editedAt: _asInt(json['editedAt']) == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(_asInt(json['editedAt'])!),
      roomSeq: _asInt(json['roomSeq']),
    );
  }

  /// 收起为撤回占位时一并清掉转发快照，避免气泡顶部残留转发标记
  ChatMessage asTombstone({DateTime? at, int? by}) => ChatMessage(
    id: id,
    mid: mid,
    clientMid: clientMid,
    senderUid: senderUid,
    status: status,
    text: '',
    timestamp: timestamp,
    isMe: isMe,
    senderName: senderName,
    senderAvatar: senderAvatar,
    type: MessageType.text,
    contentType: 'plain',
    ackError: ackError,
    mentionedUids: mentionedUids,
    mentionsMe: mentionsMe,
    shouldAlert: shouldAlert,
    quoteMid: quoteMid,
    quotePreview: quotePreview,
    forwardedMid: forwardedMid,
    forwardPreview: forwardPreview,
    isDeleted: true,
    deletedAt: at ?? DateTime.now(),
    deletedBy: by,
    editedAt: editedAt,
    roomSeq: roomSeq,
    eventKind: eventKind,
    eventTargetMid: eventTargetMid,
    isPlaceholder: isPlaceholder,
    uploadProgress: uploadProgress,
  );
}

int? _asInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

/// 解析 sender 4example:"U123" -> 123，"G456U123" -> 123。
int? _parseSenderUid(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  if (raw.startsWith('U')) return _asInt(raw.substring(1));
  final idx = raw.lastIndexOf('U');
  if (idx >= 0) return _asInt(raw.substring(idx + 1));
  return _asInt(raw);
}

DateTime _serverDateTime(String? raw) {
  if (raw == null) return DateTime.fromMillisecondsSinceEpoch(0);
  final value = double.tryParse(raw);
  if (value != null) {
    final ms = value > 100000000000 ? value : value * 1000;
    return DateTime.fromMillisecondsSinceEpoch(ms.toInt());
  }
  return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
}

DateTime? _dateTimeFromServer(dynamic value) {
  if (value == null) return null;
  if (value is num) {
    final raw = value.toDouble();
    return DateTime.fromMillisecondsSinceEpoch(
      (raw > 100000000000 ? raw : raw * 1000).toInt(),
    );
  }
  return DateTime.tryParse(value.toString());
}

QuotedMessagePreview? _quotePreview(dynamic raw, int? fallbackMid) {
  if (raw is Map) {
    return QuotedMessagePreview.fromMap(
      Map<String, dynamic>.from(raw),
      fallbackMid: fallbackMid,
    );
  }
  if (fallbackMid != null && fallbackMid >= 0) {
    return QuotedMessagePreview(mid: fallbackMid, isMissing: true);
  }
  return null;
}

class PinnedMessage {
  final int pinId;
  final int messageId;
  final int groupId;
  final int pinnedByUid;
  final double createdAt;

  const PinnedMessage({
    required this.pinId,
    required this.messageId,
    required this.groupId,
    required this.pinnedByUid,
    required this.createdAt,
  });

  factory PinnedMessage.fromJson(Map<String, dynamic> json) {
    return PinnedMessage(
      pinId: (json['pin_id'] as num).toInt(),
      messageId: (json['message_id'] as num).toInt(),
      groupId: (json['group_id'] as num).toInt(),
      pinnedByUid: (json['pinned_by_uid'] as num).toInt(),
      createdAt: (json['created_at'] as num).toDouble(),
    );
  }
}
