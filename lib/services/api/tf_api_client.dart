import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pointycastle/export.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'tf_crypto.dart';
import 'tf_payload_crypto.dart' as payload_crypto;
import '../../models/message_model.dart';
import '../../constants/app_constants.dart';
import '../../models/user_profile.dart';
import '../../models/friend_request.dart';
import '../../models/group_join_policy.dart';
import '../../models/search_result.dart';
import '../../models/forum_model.dart';
import '../../models/sticker_model.dart';
import '../../models/announcement_model.dart';
import '../../models/notification_model.dart';
import '../../models/support_ticket.dart';
import '../../models/api_error.dart';
import '../../models/file_attachment.dart';
import '../server_connection_status_service.dart';
import '../feature_flags.dart';
import '../rsa_key_trust_service.dart';
import '../security_notice_service.dart';
import '../device_identity_service.dart';
import '../../widgets/server_selector.dart';
import '../../utils/talker.dart';
import 'rest_http_logger.dart';

class EssenceResult {
  final List<int> mids;
  final List<ChatMessage> messages;
  final bool essenceEnabled;
  const EssenceResult({
    required this.mids,
    required this.essenceEnabled,
    this.messages = const [],
  });
}

/// 入群申请处理结果
enum GroupJoinRequestOutcome {
  approved,
  rejected,
  alreadyHandled,
  expired,
  forbidden,
  failed,
}

/// /auth/login
class TfLoginResult {
  final String? token;
  final int? expiresAt;
  final String? refreshToken;
  final int? refreshExpiresAt;
  final String? error;

  const TfLoginResult.jwt({
    required String this.token,
    required int this.expiresAt,
    required String this.refreshToken,
    required int this.refreshExpiresAt,
  }) : error = null;

  const TfLoginResult.error(this.error)
    : token = null,
      expiresAt = null,
      refreshToken = null,
      refreshExpiresAt = null;
}

/// refresh token
enum TfRefreshStatus { success, rejected, network }

class TfRefreshResult {
  final TfRefreshStatus status;
  final TfLoginResult? result;

  final String? errorCode;

  const TfRefreshResult(this.status, [this.result, this.errorCode]);

  bool get isSuccess => status == TfRefreshStatus.success && result != null;
  bool get isRejected => status == TfRefreshStatus.rejected;
  bool get isNetworkFailure => status == TfRefreshStatus.network;

  bool get isSessionReplaced =>
      errorCode == 'AUTH_SESSION_REPLACED' || errorCode == 'session_replaced';

  bool get isSessionRevoked =>
      errorCode == 'AUTH_SESSION_REVOKED' || errorCode == 'session_revoked';

  bool get isSessionTerminated =>
      errorCode == 'AUTH_SESSION_TERMINATED' ||
      errorCode == 'session_terminated';
}

typedef MessageSyncResult = ({
  List<ChatMessage> messages,
  int currentSeq,
  bool hasMore,
});

/// 429
class TfRateLimitException implements Exception {
  final int? retryAfterSeconds;

  const TfRateLimitException({this.retryAfterSeconds});

  @override
  String toString() =>
      'TfRateLimitException(retryAfterSeconds: $retryAfterSeconds)';
}

class TfChatListItem {
  final String roomId;
  final String roomType;
  final int partnerUid;
  final String username;
  final String? avatar;
  final String? lastContent;
  final String? lastContentType;
  final double? lastTime;
  final int? lastSenderUid;
  final int? lastMid;
  final int? lastSeq;
  final bool lastDeleted;
  final bool isFriend;
  final bool? isPinned;
  final int? notifyLevel;
  final String? alias;
  final String? description;
  final int unreadCount;
  final FileAttachment? lastFile;

  const TfChatListItem({
    required this.roomId,
    required this.roomType,
    required this.partnerUid,
    required this.username,
    this.avatar,
    this.lastContent,
    this.lastContentType,
    this.lastTime,
    this.lastSenderUid,
    this.lastMid,
    this.lastSeq,
    this.lastDeleted = false,
    required this.isFriend,
    this.isPinned,
    this.notifyLevel,
    this.alias,
    this.description,
    this.unreadCount = 0,
    this.lastFile,
  });

  String? get visibleLastContent => lastDeleted ? null : lastContent;

  /// 最后一条消息的类型；普通文本返回 [MessageType.text]。
  MessageType? get lastMessageType {
    if (lastDeleted) return null;
    if (lastContentType == 'redirect') return MessageType.mergedForward;
    if (lastContentType == 'forward') return MessageType.forward;
    if (lastContentType != null &&
        lastContentType!.isNotEmpty &&
        lastContentType != 'plain' &&
        lastContentType != 'file' &&
        lastContentType != 'event') {
      return MessageType.unsupported;
    }
    if (lastContentType != 'file') return MessageType.text;
    final file = lastFile;
    if (file == null) return MessageType.file;
    if (file.isImage) return MessageType.image;
    if (file.isVideo) return MessageType.video;
    if (file.isAudio) return MessageType.audio;
    return MessageType.file;
  }

  String? get lastFileName {
    final file = lastFile;
    if (file == null) return null;
    final name = file.fileName.trim();
    if (name.isEmpty || name == file.hash || name == lastContent) return null;
    return name;
  }

  factory TfChatListItem.fromJson(Map<String, dynamic> json) {
    final rawLastContent = json['last_content'] as String?;
    final rawLastFile = json['last_file'];
    final fileMap = rawLastFile is Map
        ? Map<String, dynamic>.from(rawLastFile)
        : const <String, dynamic>{};
    final rawFileName = fileMap['file_name'] ?? json['last_file_name'];
    FileAttachment? lastFile;
    if (fileMap.isNotEmpty || rawFileName != null) {
      lastFile = FileAttachment.fromMap({
        ...fileMap,
        if (rawFileName != null) 'file_name': rawFileName,
        'file_hash': rawLastContent ?? '',
      });
    }
    return TfChatListItem(
      roomId: json['room_id'] as String? ?? '',
      roomType: json['room_type'] as String? ?? 'direct',
      partnerUid: (json['partner_uid'] as num?)?.toInt() ?? 0,
      username: json['username'] as String? ?? '',
      avatar: json['avatar'] as String?,
      lastContent: rawLastContent,
      lastContentType: json['last_content_type'] as String?,
      lastTime: (json['last_time'] as num?)?.toDouble(),
      lastSenderUid: (json['last_sender_uid'] as num?)?.toInt(),
      lastMid: (json['last_mid'] as num?)?.toInt(),
      lastSeq: (json['last_seq'] as num?)?.toInt(),
      lastDeleted: json['last_deleted'] as bool? ?? false,
      isFriend: json['is_friend'] as bool? ?? false,
      isPinned: json['is_pinned'] as bool?,
      notifyLevel: (json['notify_level'] as num?)?.toInt(),
      alias: json['alias'] as String?,
      description: json['description'] as String?,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      lastFile: lastFile,
    );
  }
}

/// 服务器功能开关
class TfFeatureFlags {
  static const String keyPrivateChat = 'chat.private_chat';
  static const String keyGroupChat = 'chat.group_chat';
  static const String keyGroupCreate = 'chat.group_create';
  static const String keyGroupJoin = 'chat.group_join';
  static const String keyGroupManage = 'chat.group_manage';
  static const String keyFriendRequest = 'chat.friend_request';
  static const String keyReadReceipt = 'chat.read_receipt';
  static const String keyEditMessage = 'chat.edit_message';
  static const String keyRecallMessage = 'chat.recall_message';
  static const String keyForward = 'chat.forward';
  static const String keyFriendBlock = 'friend.block';
  static const String keyPresence = 'presence';
  static const String keyForum = 'forum';
  static const String keyForumCreate = 'forum_ops.create';
  static const String keyForumPost = 'forum_ops.post';
  static const String keyForumComment = 'forum_ops.comment';
  static const String keyForumModerate = 'forum_ops.moderate';
  static const String keySticker = 'sticker';
  static const String keyStickerCreate = 'sticker_ops.create';
  static const String keyStickerUpload = 'sticker_ops.upload';
  static const String keyAnnouncement = 'announcement';
  static const String keyTicketReport = 'tickets.report';
  static const String keyTicketConsult = 'tickets.consult';
  static const String keyTicketAppeal = 'tickets.appeal';
  static const String keyFilesUpload = 'files.upload';
  static const String keyFilesAvatar = 'files.avatar';
  static const String keySearchMessage = 'search.message';
  static const String keySearchUser = 'search.user';
  static const String keySearchGroup = 'search.group';

  /// 点分键 开关值
  final Map<String, bool> values;

  const TfFeatureFlags([this.values = const {}]);

  /// 服务器未下发的键按开启处理
  bool isEnabled(String key) => values[key] ?? true;

  bool get privateChat => isEnabled(keyPrivateChat);
  bool get groupChat => isEnabled(keyGroupChat);
  bool get groupCreate => isEnabled(keyGroupCreate);
  bool get groupJoin => isEnabled(keyGroupJoin);
  bool get groupManage => isEnabled(keyGroupManage);
  bool get friendRequest => isEnabled(keyFriendRequest);
  bool get readReceipt => isEnabled(keyReadReceipt);
  bool get editMessage => isEnabled(keyEditMessage);
  bool get recallMessage => isEnabled(keyRecallMessage);
  bool get forward => isEnabled(keyForward);
  bool get friendBlock => isEnabled(keyFriendBlock);
  bool get presence => isEnabled(keyPresence);
  bool get forum => isEnabled(keyForum);
  bool get forumCreate => isEnabled(keyForumCreate);
  bool get forumPost => isEnabled(keyForumPost);
  bool get forumComment => isEnabled(keyForumComment);
  bool get forumModerate => isEnabled(keyForumModerate);
  bool get sticker => isEnabled(keySticker);
  bool get stickerCreate => isEnabled(keyStickerCreate);
  bool get stickerUpload => isEnabled(keyStickerUpload);
  bool get announcement => isEnabled(keyAnnouncement);
  bool get ticketReport => isEnabled(keyTicketReport);
  bool get ticketConsult => isEnabled(keyTicketConsult);
  bool get ticketAppeal => isEnabled(keyTicketAppeal);
  bool get filesUpload => isEnabled(keyFilesUpload);
  bool get filesAvatar => isEnabled(keyFilesAvatar);
  bool get searchMessage => isEnabled(keySearchMessage);
  bool get searchUser => isEnabled(keySearchUser);
  bool get searchGroup => isEnabled(keySearchGroup);

  factory TfFeatureFlags.fromJson(Map<String, dynamic>? json) =>
      TfFeatureFlags(flattenFeatureTree(json));

  Map<String, dynamic> toJson() => nestFeatureMap(values);

  /// 只改一个开关
  TfFeatureFlags withValue(String key, bool value) =>
      TfFeatureFlags({...values, key: value});

  bool sameAs(TfFeatureFlags other) => mapEquals(values, other.values);
}

/// 拍平
Map<String, bool> flattenFeatureTree(dynamic node, [String prefix = '']) {
  final out = <String, bool>{};
  if (node is! Map) return out;
  node.forEach((key, value) {
    final path = prefix.isEmpty ? '$key' : '$prefix.$key';
    if (value is bool) {
      out[path] = value;
    } else if (value is Map) {
      out.addAll(flattenFeatureTree(value, path));
    }
  });
  return out;
}

/// 还原
Map<String, dynamic> nestFeatureMap(Map<String, bool> values) {
  final keys = values.keys.toList()..sort();
  final root = <String, dynamic>{};
  for (final key in keys) {
    final parts = key.split('.');
    var cursor = root;
    for (var i = 0; i < parts.length - 1; i++) {
      final next = cursor[parts[i]];
      if (next is Map<String, dynamic>) {
        cursor = next;
      } else {
        final created = <String, dynamic>{};
        cursor[parts[i]] = created;
        cursor = created;
      }
    }
    cursor[parts.last] = values[key];
  }
  return root;
}

class TfFeatureSpec {
  final String key;
  final String section;
  final String? parent;
  final bool defaultValue;

  const TfFeatureSpec({
    required this.key,
    required this.section,
    this.parent,
    this.defaultValue = true,
  });

  factory TfFeatureSpec.fromJson(Map<String, dynamic> json) => TfFeatureSpec(
    key: json['key'] as String? ?? '',
    section: json['section'] as String? ?? 'general',
    parent: json['parent'] as String?,
    defaultValue: json['default'] as bool? ?? true,
  );

  /// v5 早期开关
  static const List<TfFeatureSpec> legacyDefaults = [
    TfFeatureSpec(key: TfFeatureFlags.keyPrivateChat, section: 'chat'),
    TfFeatureSpec(key: TfFeatureFlags.keyGroupChat, section: 'chat'),
    TfFeatureSpec(key: TfFeatureFlags.keyGroupCreate, section: 'chat'),
    TfFeatureSpec(key: TfFeatureFlags.keyFriendRequest, section: 'friend'),
    TfFeatureSpec(key: TfFeatureFlags.keyReadReceipt, section: 'chat'),
    TfFeatureSpec(key: TfFeatureFlags.keyEditMessage, section: 'chat'),
    TfFeatureSpec(key: TfFeatureFlags.keyForum, section: 'forum'),
    TfFeatureSpec(key: TfFeatureFlags.keySticker, section: 'sticker'),
    TfFeatureSpec(key: TfFeatureFlags.keyAnnouncement, section: 'announcement'),
    TfFeatureSpec(key: TfFeatureFlags.keyPresence, section: 'presence'),
  ];
}

/// 已读名单里的一位读者
class TfReadReceiptReader {
  final int uid;
  final String name;

  const TfReadReceiptReader({required this.uid, this.name = ''});
}

class TfReadReceipt {
  /// 对方（私聊）关闭了已读展示
  final bool hidden;

  /// 私聊：对方是否已读到该消息
  final bool read;

  /// 群聊：已读人数
  final int readCount;

  /// 私聊：对方当前已读
  final int readerLastSeq;

  /// 群聊：已读
  final List<TfReadReceiptReader> readers;

  const TfReadReceipt({
    this.hidden = false,
    this.read = false,
    this.readCount = 0,
    this.readerLastSeq = 0,
    this.readers = const [],
  });

  factory TfReadReceipt.fromJson(Map<String, dynamic> json) => TfReadReceipt(
    hidden: json['hidden'] == true,
    read: json['read'] == true,
    readCount: (json['read_count'] as num?)?.toInt() ?? 0,
    readerLastSeq: (json['reader_last_seq'] as num?)?.toInt() ?? 0,
    readers: switch (json['readers']) {
      final List<dynamic> list => [
        for (final item in list)
          if (item is Map)
            TfReadReceiptReader(
              uid: (item['uid'] as num?)?.toInt() ?? 0,
              name: (item['name'] as String?) ?? '',
            ),
      ],
      _ => const [],
    },
  );
}

/// 一次好友在线状态快照
class TfPresenceSnapshot {
  final Map<int, String> presence;
  final int? ts;

  const TfPresenceSnapshot(this.presence, {this.ts});
}

class TfRelationship {
  /// `none` / `pending` / `friend` / `blocked`
  final String relationship;

  final bool isFriend;
  final bool blockedByMe;

  final bool blockedByPeer;

  const TfRelationship({
    this.relationship = 'none',
    this.isFriend = false,
    this.blockedByMe = false,
    this.blockedByPeer = false,
  });

  bool get hasBlock => blockedByMe || blockedByPeer;

  factory TfRelationship.fromJson(Map<String, dynamic> json) => TfRelationship(
    relationship: json['relationship'] as String? ?? 'none',
    isFriend: json['is_friend'] == true,
    blockedByMe: json['blocked_by_me'] == true,
    blockedByPeer: json['blocked_by_peer'] == true,
  );
}

@visibleForTesting
List<int>? decodeBlockedUsersResponse(int status, String? plain) {
  if (status == 404 || status == 405) return null;
  if (plain == null) {
    throw StateError('getBlockedUsers: request failed (status=$status)');
  }
  dynamic decoded;
  try {
    decoded = jsonDecode(plain);
  } catch (_) {
    throw StateError('getBlockedUsers: undecodable response');
  }
  if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
    throw StateError('getBlockedUsers: rejected');
  }
  final raw = decoded['blocked'];
  if (raw is! List) return const [];
  return [
    for (final entry in raw)
      if (entry is num) entry.toInt(),
  ];
}


@visibleForTesting
List<ForumMember> decodeForumMembers(String? plain) {
  if (plain == null) return const [];
  final decoded = jsonDecode(plain);
  if (decoded is! List) return const [];
  return [
    for (final row in decoded)
      // row = [fid, uid, role, join_time]
      if (row is List && row.length >= 4) ForumMember.fromServerRow(row),
  ];
}

/// 服务器可配置项规格
class TfSettingSpec {
  final String key;
  final String type;
  final int? min;
  final int? max;
  final bool allowUnlimited;
  final dynamic defaultValue;
  final String category;
  final List<String> options;

  const TfSettingSpec({
    required this.key,
    required this.type,
    this.min,
    this.max,
    this.allowUnlimited = false,
    this.defaultValue,
    this.category = '',
    this.options = const [],
  });

  factory TfSettingSpec.fromJson(Map<String, dynamic> json) {
    return TfSettingSpec(
      key: json['key'] as String? ?? '',
      type: json['type'] as String? ?? 'str',
      min: (json['min'] as num?)?.toInt(),
      max: (json['max'] as num?)?.toInt(),
      allowUnlimited: json['allow_unlimited'] == true,
      defaultValue: json['default'],
      category: json['category'] as String? ?? '',
      options: (json['options'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(),
    );
  }
}

/// 群组预览成员
class TfGroupPreviewMember {
  final int uid;
  final String username;
  final String nickname;
  final String role;

  const TfGroupPreviewMember({
    required this.uid,
    required this.username,
    required this.role,
    this.nickname = '',
  });

  static TfGroupPreviewMember? fromJson(dynamic json) {
    if (json is! Map) return null;
    final uid = (json['uid'] as num?)?.toInt();
    if (uid == null) return null;
    return TfGroupPreviewMember(
      uid: uid,
      username: (json['username'] as String?) ?? 'User $uid',
      nickname: (json['nickname'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'member',
    );
  }
}

/// 群组预览
/// 群加入策略见 [TfJoinPolicy]
class TfGroupPreview {
  final int gid;
  final String groupname;
  final String introduction;
  final String enterHint;
  final int memberCount;
  final bool isMember;
  final bool allowDirectJoin;
  final bool requireReview;
  final bool publicMessages;
  final bool essenceEnabled;

  /// 加入策略：open / approval / invite / admin_invite
  final String joinPolicy;

  /// 是否出现在搜索结果里（与"能否加入"无关）
  final bool searchable;
  final List<TfGroupPreviewMember> members;

  const TfGroupPreview({
    required this.gid,
    required this.groupname,
    required this.introduction,
    required this.enterHint,
    required this.memberCount,
    required this.isMember,
    required this.allowDirectJoin,
    required this.requireReview,
    required this.publicMessages,
    required this.essenceEnabled,
    this.joinPolicy = 'approval',
    this.searchable = true,
    required this.members,
  });

  factory TfGroupPreview.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'];
    final members = rawMembers is List
        ? rawMembers
              .map(TfGroupPreviewMember.fromJson)
              .whereType<TfGroupPreviewMember>()
              .toList()
        : const <TfGroupPreviewMember>[];
    return TfGroupPreview(
      gid: (json['gid'] as num?)?.toInt() ?? 0,
      groupname: (json['groupname'] as String?) ?? '',
      introduction: (json['introduction'] as String?) ?? '',
      enterHint: (json['enter_hint'] as String?) ?? '',
      memberCount: (json['member_count'] as num?)?.toInt() ?? 0,
      isMember: json['is_member'] == true,
      allowDirectJoin: json['allow_direct_join'] == true,
      requireReview: json['require_review'] == true,
      publicMessages: json['public_messages'] == true,
      essenceEnabled: json['essence_enabled'] != false,
      joinPolicy: TfJoinPolicy.resolve(
        json['join_policy'] as String?,
        allowDirectJoin: json['allow_direct_join'] == true,
        requireReview: json['require_review'] == true,
      ),
      searchable: json['searchable'] != false,
      members: members,
    );
  }
}

/// 服务器转发的第三方登录方式
class TfExternalAuthProvider {
  const TfExternalAuthProvider({required this.id, required this.name});

  final String id;
  final String name;

  static List<TfExternalAuthProvider> parseList(dynamic raw) {
    if (raw is! List) return const [];
    final result = <TfExternalAuthProvider>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final id = item['id'];
      if (id is! String || id.isEmpty) continue;
      final name = item['name'];
      result.add(
        TfExternalAuthProvider(
          id: id,
          name: name is String && name.trim().isNotEmpty ? name.trim() : id,
        ),
      );
    }
    return result;
  }
}

class TfServerConfig {
  final bool captcha;
  final String captchaProvider;
  final String captchaSiteKey;
  final bool emailActivate;
  final int portApi;
  final int portTcp;
  final String serverName;
  final int? fileLastTime;
  final int? groupsLimit;
  final int? singleGroupMaxPeople;
  final int? maxFileSize;
  final int? maxMessageLength;
  final int maxRequestMessageLength;
  final int minSearchLength;
  final int minGroupNameLength;
  final int maxGroupNameLength;
  final String? verifyEmail;
  final Map<String, dynamic>? rateLimits;
  final Map<String, String> defaultAssetUrls;
  final int minUsernameLength;
  final int minPasswordLength;
  final int maxStickerPacksPerUser;
  final int maxStickersPerPack;
  final int dailyStickerPackCreationLimit;
  final int maxStickerSize;
  final String? smtpHost;
  final int? smtpPort;
  final bool? smtpUseSsl;
  final bool? reverseProxyEnabled;
  final int? proxyCount;
  final List<String> defaultJoinTargets;
  final int? jwtExpiresSeconds;
  final int? jwtRefreshExpiresSeconds;
  final int? jwtMaxPerUser;

  /// 外部登录平台地址（TouchFish Auth）
  final String? externalAuthUrl;

  /// 服务器是否允许自助注册
  final bool allowRegister;

  /// 服务器是否已启用外部认证平台
  final bool platformAuthEnabled;

  /// 认证平台支持的第三方登录方式
  final List<TfExternalAuthProvider> externalAuthProviders;

  /// 平台专用端点
  final String platformAuthIssuer;
  final String platformAuthAllowIps;

  final bool platformAuthSharedTokenSet;
  final int? maxAvatarSize;
  final int? userStorageQuota;
  final int? maxUserStorageQuota;
  final int? maxStickerStorageQuota;
  final int? maxSignLength;
  final int? maxIntroductionLength;
  final int? maxPostContentLength;
  final String? fileDownloadMode;
  final bool mediaFeatures;
  final List<Map<String, dynamic>> iceServers;
  final TfFeatureFlags features;
  /// 开关元数据；旧服务器不下发时为空，管理端回落到 [TfFeatureSpec.legacyDefaults]。
  final List<TfFeatureSpec> featureSpec;
  final List<TfSettingSpec> settingsSpec;

  const TfServerConfig({
    required this.captcha,
    required this.captchaProvider,
    required this.captchaSiteKey,
    required this.emailActivate,
    required this.portApi,
    required this.portTcp,
    required this.serverName,
    this.fileLastTime,
    this.groupsLimit,
    this.singleGroupMaxPeople,
    this.maxFileSize,
    this.maxMessageLength,
    this.maxRequestMessageLength = 200,
    this.minSearchLength = 2,
    this.minGroupNameLength = 1,
    this.maxGroupNameLength = 50,
    this.verifyEmail,
    this.rateLimits,
    this.defaultAssetUrls = const {},
    this.minUsernameLength = 4,
    this.minPasswordLength = 1,
    this.maxStickerPacksPerUser = 24,
    this.maxStickersPerPack = 24,
    this.dailyStickerPackCreationLimit = -1,
    this.maxStickerSize = -1,
    this.smtpHost,
    this.smtpPort,
    this.smtpUseSsl,
    this.reverseProxyEnabled,
    this.proxyCount,
    this.defaultJoinTargets = const [],
    this.jwtExpiresSeconds,
    this.jwtRefreshExpiresSeconds,
    this.jwtMaxPerUser,
    this.externalAuthUrl,
    this.allowRegister = true,
    this.platformAuthEnabled = false,
    this.externalAuthProviders = const [],
    this.platformAuthIssuer = '',
    this.platformAuthAllowIps = '',
    this.platformAuthSharedTokenSet = false,
    this.maxAvatarSize,
    this.userStorageQuota,
    this.maxUserStorageQuota,
    this.maxStickerStorageQuota,
    this.maxSignLength,
    this.maxIntroductionLength,
    this.maxPostContentLength,
    this.fileDownloadMode,
    this.mediaFeatures = true,
    this.iceServers = const [],
    this.features = const TfFeatureFlags(),
    this.featureSpec = const [],
    this.settingsSpec = const [],
  });

  static int _parseIntValue(dynamic value, int fallback) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value.toString()) ?? fallback;
  }

  static int? _parseOptionalIntValue(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    return int.tryParse(value.toString());
  }

  static String? _parseNonEmptyString(dynamic value) {
    if (value is! String) {
      return null;
    }
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  /// 宽松布尔解析
  static bool? _parseBoolish(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final text = value.trim().toLowerCase();
      if (text == 'true' || text == '1' || text == 'yes') return true;
      if (text == 'false' || text == '0' || text == 'no') return false;
    }
    return null;
  }

  factory TfServerConfig.fromJson(Map<String, dynamic> json) {
    final defaultAssetUrlsRaw = json['default_asset_urls'];
    final defaultAssetUrls = defaultAssetUrlsRaw is Map
        ? defaultAssetUrlsRaw.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          )
        : const <String, String>{};
    final iceServers = <Map<String, dynamic>>[];
    final iceServersRaw = json['ice_servers'];
    if (iceServersRaw is List) {
      for (final rawServer in iceServersRaw.whereType<Map>()) {
        final rawUrls = rawServer['urls'];
        final urls = rawUrls is String
            ? [rawUrls]
            : rawUrls is List
            ? rawUrls
                  .whereType<String>()
                  .where((url) => url.isNotEmpty)
                  .toList()
            : const <String>[];
        if (urls.isEmpty) continue;
        final server = <String, dynamic>{'urls': urls};
        for (final key in const ['username', 'credential']) {
          if (rawServer[key] is String) server[key] = rawServer[key];
        }
        iceServers.add(server);
      }
    }

    return TfServerConfig(
      captcha: json['captcha'] as bool? ?? false,
      captchaProvider: json['captcha_provider'] as String? ?? 'image',
      captchaSiteKey: json['captcha_site_key'] as String? ?? '',
      emailActivate: json['email_activate'] as bool? ?? false,
      portApi: _parseIntValue(json['port_api'], 7001),
      portTcp: _parseIntValue(json['port_tcp'], AppConstants.defaultTcpPort),
      serverName: json['server_name'] as String? ?? 'TouchFish',
      fileLastTime: _parseOptionalIntValue(json['file_last_time']),
      groupsLimit: _parseOptionalIntValue(json['groups_limit']),
      singleGroupMaxPeople: _parseOptionalIntValue(
        json['single_group_max_people'],
      ),
      maxFileSize: _parseOptionalIntValue(json['max_file_size']),
      maxMessageLength: _parseOptionalIntValue(json['max_message_length']),
      maxRequestMessageLength: _parseIntValue(
        json['max_request_message_length'],
        200,
      ),
      minSearchLength: _parseIntValue(json['min_search_length'], 2),
      minGroupNameLength: _parseIntValue(json['min_group_name_length'], 1),
      maxGroupNameLength: _parseIntValue(json['max_group_name_length'], 50),
      verifyEmail: json['verify_email'] as String?,
      rateLimits: json['rate_limits'] is Map
          ? Map<String, dynamic>.from(json['rate_limits'] as Map)
          : null,
      defaultAssetUrls: defaultAssetUrls,
      minUsernameLength: _parseIntValue(json['min_username_length'], 4),
      minPasswordLength: _parseIntValue(json['min_password_length'], 1),
      maxStickerPacksPerUser: _parseIntValue(
        json['max_sticker_packs_per_user'],
        24,
      ),
      maxStickersPerPack: _parseIntValue(json['max_stickers_per_pack'], 24),
      dailyStickerPackCreationLimit: _parseIntValue(
        json['daily_sticker_pack_creation_limit'],
        -1,
      ),
      maxStickerSize: _parseIntValue(json['max_sticker_size'], -1),
      smtpHost: json['smtp_host'] as String?,
      smtpPort: _parseOptionalIntValue(json['smtp_port']),
      smtpUseSsl: json['smtp_use_ssl'] as bool?,
      reverseProxyEnabled: json['reverse_proxy_enabled'] as bool?,
      proxyCount: _parseOptionalIntValue(json['proxy_count']),
      defaultJoinTargets:
          (json['default_join_targets'] as List<dynamic>? ?? const [])
              .map((value) => value.toString())
              .toList(),
      jwtExpiresSeconds: _parseOptionalIntValue(json['jwt_expires_seconds']),
      jwtRefreshExpiresSeconds: _parseOptionalIntValue(
        json['jwt_refresh_expires_seconds'],
      ),
      jwtMaxPerUser: _parseOptionalIntValue(json['jwt_max_per_user']),
      externalAuthUrl: _parseNonEmptyString(json['external_auth_url']),
      allowRegister: _parseBoolish(json['allow_register']) ?? true,
      platformAuthEnabled: _parseBoolish(json['platform_auth_enabled']) ?? false,
      externalAuthProviders:
          TfExternalAuthProvider.parseList(json['external_auth_providers']),
      platformAuthIssuer: _parseNonEmptyString(json['platform_auth_issuer']) ?? '',
      platformAuthAllowIps: _parseNonEmptyString(json['platform_auth_allow_ips']) ?? '',
      platformAuthSharedTokenSet:
          _parseBoolish(json['platform_auth_shared_token_set']) ?? false,
      maxAvatarSize: _parseOptionalIntValue(json['max_avatar_size']),
      userStorageQuota: _parseOptionalIntValue(json['user_storage_quota']),
      maxUserStorageQuota: _parseOptionalIntValue(json['max_user_storage_quota']),
      maxStickerStorageQuota: _parseOptionalIntValue(
        json['max_sticker_storage_quota'],
      ),
      maxSignLength: _parseOptionalIntValue(json['max_sign_length']),
      maxIntroductionLength: _parseOptionalIntValue(
        json['max_introduction_length'],
      ),
      maxPostContentLength: _parseOptionalIntValue(
        json['max_post_content_length'],
      ),
      fileDownloadMode: json['file_download_mode'] as String?,
      mediaFeatures: json['media_features'] as bool? ?? true,
      iceServers: iceServers,
      features: TfFeatureFlags.fromJson(
        json['features'] is Map
            ? Map<String, dynamic>.from(json['features'] as Map)
            : null,
      ),
      featureSpec: (json['feature_spec'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((raw) => TfFeatureSpec.fromJson(Map<String, dynamic>.from(raw)))
          .where((spec) => spec.key.isNotEmpty)
          .toList(),
      settingsSpec: (json['settings_spec'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((raw) => TfSettingSpec.fromJson(Map<String, dynamic>.from(raw)))
          .toList(),
    );
  }

  bool get isThirdPartyCaptcha =>
      captchaProvider != 'image' && captchaProvider.isNotEmpty;
}

class TfAuthTokenInfo {
  final String jti;
  final String sessionId;
  final int issuedAt;
  final int expiresAt;
  final int lastSeen;
  final String ip;
  final String ua;
  final bool isCurrent;
  final String deviceId;
  final String deviceName;
  final String label;
  final int platform;

  const TfAuthTokenInfo({
    required this.jti,
    required this.sessionId,
    required this.issuedAt,
    required this.expiresAt,
    this.lastSeen = 0,
    this.ip = '',
    this.ua = '',
    this.isCurrent = false,
    this.deviceId = '',
    this.deviceName = '',
    this.label = '',
    this.platform = 0,
  });

  factory TfAuthTokenInfo.fromJson(Map<String, dynamic> json) {
    final sessionId = json['session_id'] as String? ?? '';
    return TfAuthTokenInfo(
      jti: json['jti'] as String? ?? sessionId,
      sessionId: sessionId.isNotEmpty ? sessionId : (json['jti'] as String? ?? ''),
      issuedAt: (json['issued_at'] as num?)?.toInt() ??
          (json['created_at'] as num?)?.toInt() ??
          0,
      expiresAt: (json['expires_at'] as num?)?.toInt() ?? 0,
      lastSeen: (json['last_seen_at'] as num?)?.toInt() ??
          (json['last_seen'] as num?)?.toInt() ??
          0,
      ip: json['ip'] as String? ?? '',
      ua: json['ua'] as String? ?? '',
      isCurrent: json['is_current'] == true,
      deviceId: json['device_id'] as String? ?? '',
      deviceName: json['device_name'] as String? ?? '',
      label: json['label'] as String? ?? '',
      platform: (json['platform'] as num?)?.toInt() ?? 0,
    );
  }
}

class TfTokenListResult {
  final List<TfAuthTokenInfo> tokens;
  final int maxPerUser;

  const TfTokenListResult({required this.tokens, required this.maxPerUser});

  factory TfTokenListResult.fromJson(Map<String, dynamic> json) {
    final raw = json['sessions'] ?? json['tokens'];
    final tokens = raw is List
        ? raw
              .whereType<Map>()
              .map(
                (item) =>
                    TfAuthTokenInfo.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : const <TfAuthTokenInfo>[];
    return TfTokenListResult(
      tokens: tokens,
      maxPerUser: (json['max_per_user'] as num?)?.toInt() ?? 0,
    );
  }
}

class TfDeviceInfo {
  final String deviceId;
  final String deviceName;
  final String label;
  final int platform;
  final int lastSeen;

  const TfDeviceInfo({
    required this.deviceId,
    required this.deviceName,
    this.label = '',
    this.platform = 0,
    this.lastSeen = 0,
  });

  String get displayName => label.isNotEmpty
      ? label
      : (deviceName.isNotEmpty ? deviceName : deviceId);

  factory TfDeviceInfo.fromJson(Map<String, dynamic> json) {
    return TfDeviceInfo(
      deviceId: json['device_id'] as String? ?? '',
      deviceName: json['device_name'] as String? ?? '',
      label: json['label'] as String? ?? '',
      platform: (json['platform'] as num?)?.toInt() ?? 0,
      lastSeen: (json['last_seen'] as num?)?.toInt() ??
          (json['last_seen_at'] as num?)?.toInt() ??
          0,
    );
  }
}

class TfDeviceListResult {
  final List<TfDeviceInfo> devices;

  const TfDeviceListResult({required this.devices});

  factory TfDeviceListResult.fromJson(Map<String, dynamic> json) {
    final raw = json['devices'];
    final devices = raw is List
        ? raw
              .whereType<Map>()
              .map(
                (item) => TfDeviceInfo.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : const <TfDeviceInfo>[];
    return TfDeviceListResult(devices: devices);
  }
}

class TfCaptchaInfo {
  final String pic; // base64 png
  final String stamp; // captcha token

  const TfCaptchaInfo({required this.pic, required this.stamp});
}

enum RegisterResult { success, captchaInvalid, failed }

enum TfDebugRequestMethod { get, post }

class TfDebugRequestResult {
  final TfDebugRequestMethod method;
  final bool requestEncrypted;
  final String requestUrl;
  final String requestPayload;
  final int? statusCode;
  final String? rawResponseBody;
  final String? decodedResponseBody;
  final String? errorMessage;

  const TfDebugRequestResult({
    required this.method,
    required this.requestEncrypted,
    required this.requestUrl,
    required this.requestPayload,
    this.statusCode,
    this.rawResponseBody,
    this.decodedResponseBody,
    this.errorMessage,
  });
}

class UserManageResult {
  final List<UserProfile> users;
  final int offset;
  final int limit;
  final int total;
  final bool hasMore;

  const UserManageResult({
    required this.users,
    required this.offset,
    required this.limit,
    required this.total,
    required this.hasMore,
  });
}

class _PreparedSecretPostRequest {
  final String requestUrl;
  final String requestBody;
  final Uint8List aesKey;

  const _PreparedSecretPostRequest({
    required this.requestUrl,
    required this.requestBody,
    required this.aesKey,
  });
}

@visibleForTesting
Map<String, dynamic>? decodeGroupSummary(Object? raw) {
  if (raw is! List || raw.length < 8) return null;
  Object? members = raw[3];
  if (members is String) {
    try {
      members = jsonDecode(members);
    } on FormatException {
      members = null;
    }
  }
  return {
    'gid': raw[0],
    'creater': raw[1],
    'groupname': raw[2],
    'members': members is List
        ? members.map((member) => member is num ? member.toInt() : member).toList()
        : <dynamic>[],
    'require_review': raw.length > 8 ? raw[8] : null,
    'enter_hint': raw[5],
    'introduction': raw[6],
    'allow_direct_join': raw[7],
  };
}

/// TFV5 API CLIENT
class TfApiClient {
  static const _defaultTimeout = Duration(seconds: 10);
  static const _secretPostTimeout = Duration(seconds: 15);
  static const _probeTimeout = Duration(seconds: 5);

  static TfApiClient? _instance;
  static TfApiClient get instance => _instance ??= TfApiClient._();
  TfApiClient._();

  http.Client _http = http.Client();

  /// 用于大文件上传/下载
  Dio? _dio;

  Dio _dioClient() {
    return _dio ??= Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(minutes: 30),
        sendTimeout: const Duration(minutes: 30),
      ),
    )..interceptors.add(const RestLoggingInterceptor());
  }

  ApiError? _lastError;

  /// 最近一次 REST 请求失败原因
  ApiError? get lastError => _lastError;

  void clearLastError() => _lastError = null;

  void _rememberError(ApiError error) {
    _lastError = error;
  }

  ApiError _errorFromTransport(Object error) {
    if (error is TimeoutException) {
      return const ApiError(code: 'NETWORK_TIMEOUT', message: 'Request timed out');
    }
    if (error is SocketException || error is http.ClientException) {
      return ApiError(code: 'NETWORK_ERROR', message: error.toString());
    }
    return ApiError(code: 'NETWORK_ERROR', message: error.toString());
  }

  ApiError _errorFromHttpStatus(int statusCode, {String? body}) {
    final trimmed = body?.trim() ?? '';
    final message = trimmed.isEmpty
        ? 'HTTP $statusCode'
        : 'HTTP $statusCode: $trimmed';
    return ApiError(code: 'HTTP_$statusCode', message: message);
  }

  void rebuildHttpClient() {
    _http.close();
    _http = http.Client();
    _dio?.close();
    _dio = null;
    invalidateCache();
  }

  RSAPublicKey? _cachedPubKey;
  String? _cachedBaseUrl;
  String? _cachedPem;
  TfServerConfig? _cachedServerConfig;
  String? _cachedAppVersion;

  String? _authToken;
  Future<bool> Function(String? errorCode)? _tokenExpiredHandler;

  /// 认证上下文仅接受 access token；旧的 uid+password 模式已移除。
  void setAuthContext({String? token}) {
    _authToken = token;
  }

  bool get hasAuthToken => _authToken != null;

  void setTokenExpiredHandler(Future<bool> Function(String? errorCode)? handler) {
    _tokenExpiredHandler = handler;
  }

  Future<String> _appVersion() async {
    if (_cachedAppVersion != null) return _cachedAppVersion!;
    try {
      final info = await PackageInfo.fromPlatform();
      _cachedAppVersion = info.version;
    } catch (e) {
      talker.warning('Failed to load package info', e);
      _cachedAppVersion = AppConstants.defaultVersion;
    }
    return _cachedAppVersion!;
  }

  Future<String> _officialUserAgent() async =>
      'TouchFish-Client/${await _appVersion()} (official, dart:io, ${_platformLabel()})';

  String _platformLabel() {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      _ => 'unknown',
    };
  }

  Future<String> _debugUserAgent() async =>
      'TouchFish-Client-API-Debug/${await _appVersion()}';

  void _handleConnectivityFailure() {
    final statusService = ServerConnectionStatusService.instance;
    if (statusService.isProbing) {
      return;
    }

    statusService.reportConnectionLost(retryHandler: _probeServerConnection);
  }

  Future<http.Response> _getRequest(
    String url, {
    Duration timeout = _defaultTimeout,
    Map<String, String>? headers,
    String? userAgent,
  }) async {
    final uri = Uri.parse(url);
    final started = DateTime.now();
    logRestRequestDebug(method: 'GET', uri: uri, body: headers);
    try {
      final response = await _http
          .get(
            uri,
            headers: {
              ...?headers,
              'User-Agent': userAgent ?? await _officialUserAgent(),
            },
          )
          .timeout(timeout);
      ServerConnectionStatusService.instance.reportReachable();
      logRestResponseDebug(
        method: 'GET',
        uri: uri,
        statusCode: response.statusCode,
        elapsed: DateTime.now().difference(started),
        responseBody: response.body,
      );
      return response;
    } on TimeoutException catch (e, stackTrace) {
      _handleConnectivityFailure();
      logRestRequestError(
        method: 'GET',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    } on SocketException catch (e, stackTrace) {
      _handleConnectivityFailure();
      logRestRequestError(
        method: 'GET',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    } on http.ClientException catch (e, stackTrace) {
      _handleConnectivityFailure();
      logRestRequestError(
        method: 'GET',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    } catch (e, stackTrace) {
      logRestRequestError(
        method: 'GET',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    }
  }

  Future<http.Response> _postRequest(
    String url, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = _defaultTimeout,
    String? userAgent,
  }) async {
    final uri = Uri.parse(url);
    final started = DateTime.now();
    logRestRequestDebug(method: 'POST', uri: uri, body: body);
    try {
      final response = await _http
          .post(
            uri,
            headers: {
              ...?headers,
              'User-Agent': userAgent ?? await _officialUserAgent(),
            },
            body: body,
          )
          .timeout(timeout);
      ServerConnectionStatusService.instance.reportReachable();
      logRestResponseDebug(
        method: 'POST',
        uri: uri,
        statusCode: response.statusCode,
        elapsed: DateTime.now().difference(started),
        responseBody: response.body,
      );
      return response;
    } on TimeoutException catch (e, stackTrace) {
      _handleConnectivityFailure();
      logRestRequestError(
        method: 'POST',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    } on SocketException catch (e, stackTrace) {
      _handleConnectivityFailure();
      logRestRequestError(
        method: 'POST',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    } on http.ClientException catch (e, stackTrace) {
      _handleConnectivityFailure();
      logRestRequestError(
        method: 'POST',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    } catch (e, stackTrace) {
      logRestRequestError(
        method: 'POST',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    }
  }

  Future<http.Response> _headRequest(
    String url, {
    Map<String, String>? headers,
    Duration timeout = _defaultTimeout,
    String? userAgent,
  }) async {
    final uri = Uri.parse(url);
    final started = DateTime.now();
    logRestRequestDebug(method: 'HEAD', uri: uri, body: headers);
    try {
      final response = await _http
          .head(
            uri,
            headers: {
              ...?headers,
              'User-Agent': userAgent ?? await _officialUserAgent(),
            },
          )
          .timeout(timeout);
      ServerConnectionStatusService.instance.reportReachable();
      logRestResponseDebug(
        method: 'HEAD',
        uri: uri,
        statusCode: response.statusCode,
        elapsed: DateTime.now().difference(started),
        responseBody: response.headers,
      );
      return response;
    } catch (e, stackTrace) {
      logRestRequestError(
        method: 'HEAD',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      rethrow;
    }
  }

  Future<bool> _probeServerConnection() async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest(
        '$baseUrl/info',
        timeout: _probeTimeout,
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _canReachUrl(
    String url, {
    Duration timeout = _probeTimeout,
  }) async {
    final uri = Uri.parse(url);
    final started = DateTime.now();
    logRestRequestDebug(method: 'GET', uri: uri);
    try {
      final response = await _http
          .get(
            uri,
            headers: {'User-Agent': await _officialUserAgent()},
          )
          .timeout(timeout);
      logRestResponseDebug(
        method: 'GET',
        uri: uri,
        statusCode: response.statusCode,
        elapsed: DateTime.now().difference(started),
        responseBody: response.body,
      );
      return response.statusCode == 200;
    } catch (e, stackTrace) {
      logRestRequestError(
        method: 'GET',
        uri: uri,
        error: e,
        stackTrace: stackTrace,
        elapsed: DateTime.now().difference(started),
      );
      return false;
    }
  }

  /// probe！
  Future<bool> probeServer(ServerInfo? server) async {
    try {
      final baseUrl = await _resolveBaseUrlFor(server);
      return await _canReachUrl('$baseUrl/info');
    } catch (_) {
      return false;
    }
  }

  Future<bool> probeConnection() async {
    try {
      final baseUrl = await getBaseUrl();
      return await _canReachUrl('$baseUrl/info');
    } catch (_) {
      return false;
    }
  }

  Future<ServerInfo?> _loadSelectedServer() async {
    final prefs = await SharedPreferences.getInstance();
    final serversJson = prefs.getStringList('serversV2');
    final selectedIndex = prefs.getInt('selectedServerIndex') ?? 0;
    if (serversJson != null && serversJson.isNotEmpty) {
      final idx = selectedIndex.clamp(0, serversJson.length - 1);
      return ServerInfo.fromJson(jsonDecode(serversJson[idx]));
    }
    return null;
  }

  Future<String> _resolveBaseUrlFor(ServerInfo? server) async {
    final address = (server != null && server.address.isNotEmpty)
        ? server.address
        : AppConstants.defaultServerAddress;
    final port = (server != null && server.apiPort.isNotEmpty)
        ? server.apiPort
        : AppConstants.defaultApiPort.toString();
    final useHttps = server?.useHttps ?? AppConstants.defaultUseHttps;

    if (useHttps) {
      final httpsUrl = 'https://$address:$port';
      if (await _canReachUrl('$httpsUrl/info')) {
        return httpsUrl;
      }
      return 'http://$address:$port';
    }

    return 'http://$address:$port';
  }

  Future<String> getBaseUrl() async {
    if (_cachedBaseUrl != null) return _cachedBaseUrl!;
    final serverInfo = await _loadSelectedServer();
    final baseUrl = await _resolveBaseUrlFor(serverInfo);
    _cachedBaseUrl = baseUrl;
    _reportTransportSecurity(serverInfo, baseUrl);
    return baseUrl;
  }

  void _reportTransportSecurity(ServerInfo? server, String baseUrl) {
    final useHttps = server?.useHttps ?? AppConstants.defaultUseHttps;
    if (!useHttps || baseUrl.startsWith('https://')) {
      SecurityNoticeService.instance.clearHttpsFallback();
      return;
    }
    SecurityNoticeService.instance.reportHttpsFallback();
  }

  Future<int> resolveTcpPort() async {
    final serverInfo = await _loadSelectedServer();
    final autoDetect =
        serverInfo?.autoDetectTcpPort ?? AppConstants.defaultAutoDetectTcpPort;
    if (autoDetect) {
      final config = await fetchServerInfo();
      if (config != null) return config.portTcp;
    }
    final raw = serverInfo?.tcpPort ?? '';
    return int.tryParse(raw) ?? AppConstants.defaultTcpPort;
  }

  Future<String> resolveServerHost() async {
    final serverInfo = await _loadSelectedServer();
    if (serverInfo != null && serverInfo.address.isNotEmpty) {
      return serverInfo.address;
    }
    return AppConstants.defaultServerAddress;
  }

  Future<bool> shouldTryWss() async {
    final serverInfo = await _loadSelectedServer();
    return serverInfo?.tryWss ?? AppConstants.defaultTryWss;
  }

  void invalidateCache() {
    _cachedPubKey = null;
    _cachedBaseUrl = null;
    _cachedPem = null;
    _cachedServerConfig = null;
    // 服务器配置可能已变（换服务器 / 改 HTTPS 开关），
    // 降级状态待下一次 getBaseUrl 重新判定；先撤销避免展示过期提示。
    SecurityNoticeService.instance.clearHttpsFallback();
  }

  Future<int?> getMaxFileSize() async {
    _cachedServerConfig ??= await fetchServerInfo();
    final limit = _cachedServerConfig?.maxFileSize;
    if (limit == null || limit == -1) return null;
    return limit;
  }

  Future<RSAPublicKey> getRsaPublicKey() async {
    final baseUrl = await getBaseUrl();
    return _getRsaPublicKey(baseUrl);
  }

  Future<RSAPublicKey> _getRsaPublicKey(String baseUrl) async {
    // 已保存/手动绑定的密钥优先
    final savedPem = await RsaKeyTrustService.instance.savedKeyFor(
      RsaKeyTrustService.authorityOfBaseUrl(baseUrl),
    );
    if (savedPem != null && savedPem.trim().isNotEmpty) {
      if (_cachedPubKey != null && _cachedPem == savedPem) {
        return _cachedPubKey!;
      }
      try {
        final parsed = TfCrypto.parseRsaPublicKey(savedPem);
        _cachedPubKey = parsed;
        _cachedBaseUrl = baseUrl;
        _cachedPem = savedPem;
        return parsed;
      } catch (e) {
        talker.warning('Failed to parse saved RSA public key', e);
      }
    }
    if (_cachedPubKey != null && _cachedBaseUrl == baseUrl) {
      return _cachedPubKey!;
    }
    final response = await _getRequest('$baseUrl/get_rsa_pub');
    final pem = response.body;
    final pubKey = TfCrypto.parseRsaPublicKey(pem);
    _cachedPubKey = pubKey;
    _cachedBaseUrl = baseUrl;
    _cachedPem = pem;
    return pubKey;
  }

  Future<String?> fetchRsaPublicKeyPem() async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest('$baseUrl/get_rsa_pub');
      if (response.statusCode != 200) return null;
      return response.body;
    } catch (e) {
      talker.warning('fetchRsaPublicKeyPem failed', e);
      return null;
    }
  }

  String _normalizeApiPath(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) {
      return '/';
    }
    return trimmed.startsWith('/') ? trimmed : '/$trimmed';
  }

  Map<String, dynamic> _buildRequestBody(
    Map<String, dynamic> body, {
    int? uid,
    String? password,
    bool skipToken = false,
    String? tokenOverride,
  }) {
    final fullBody = Map<String, dynamic>.from(body);
    final token = tokenOverride ?? _authToken;
    if (token != null && !skipToken) {
      fullBody['token'] = token;
      if (uid != null) fullBody['uid'] = uid;
      return fullBody;
    }
    if (skipToken) {
      if (uid != null) fullBody['uid'] = uid;
      if (password != null) fullBody['password'] = password;
    }
    return fullBody;
  }

  String _stringifyQueryValue(dynamic value) {
    if (value == null) {
      return '';
    }
    if (value is String || value is num || value is bool) {
      return value.toString();
    }
    return jsonEncode(value);
  }

  Uri _buildRequestUri(
    String baseUrl,
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    final normalizedPath = _normalizeApiPath(path);
    final uri = Uri.parse('$baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    final mergedQueryParameters = Map<String, String>.from(uri.queryParameters);
    for (final entry in queryParameters.entries) {
      mergedQueryParameters[entry.key] = _stringifyQueryValue(entry.value);
    }

    return uri.replace(queryParameters: mergedQueryParameters);
  }

  Future<_PreparedSecretPostRequest> _prepareSecretPostRequest(
    String path,
    Map<String, dynamic> body, {
    int? uid,
    String? password,
    bool skipToken = false,
    String? tokenOverride,
  }) async {
    final baseUrl = await getBaseUrl();
    final requestUrl = _buildRequestUri(baseUrl, path).toString();
    final pubKey = await _getRsaPublicKey(baseUrl);

    final fullBody = _buildRequestBody(
      body,
      uid: uid,
      password: password,
      skipToken: skipToken,
      tokenOverride: tokenOverride,
    );
    fullBody['detail_error'] = true;

    final aesKey = TfCrypto.generateAesKey();
    final iv = TfCrypto.generateIv();
    final encryptedContent = await payload_crypto.encrypt(
      jsonEncode(fullBody),
      aesKey,
      iv,
    );
    final encryptedAesKey = TfCrypto.rsaEncrypt(aesKey, pubKey);

    final requestBody = jsonEncode({
      'iv': base64.encode(iv),
      'key': base64.encode(encryptedAesKey),
      'content': base64.encode(encryptedContent),
    });

    return _PreparedSecretPostRequest(
      requestUrl: requestUrl,
      requestBody: requestBody,
      aesKey: aesKey,
    );
  }

  Future<String> _decryptSecretResponse(String responseBody, Uint8List aesKey) async {
    final responseData = jsonDecode(responseBody) as Map<String, dynamic>;
    final responseIv = base64.decode(responseData['iv'] as String);
    final responseContent = base64.decode(responseData['content'] as String);
    return payload_crypto.decrypt(responseContent, aesKey, responseIv);
  }

  Future<String?> secretPost(
    String path,
    Map<String, dynamic> body, {
    int? uid,
    String? password,
    void Function(int statusCode)? onStatus,
    void Function(TfRateLimitException error)? onRateLimited,
  }) async {
    _lastError = null;
    try {
      // 记录本次请求使用的 token
      final tokenAtRequest = _authToken;
      var expired = false;
      String? endedCode;
      var result = await _secretPostInternal(
        path,
        body,
        uid: uid,
        password: password,
        onStatus: onStatus,
        onDecoded: (data) {
          if (data == null) return;
          final error = ApiError.fromResponse(data);
          if (!error.isSessionEnded) return;
          expired = true;
          endedCode = error.code;
        },
      );
      if (expired) {
        if (await _retryExpiredToken(tokenAtRequest, endedCode)) {
          _lastError = null;
          result = await _secretPostInternal(
            path,
            body,
            uid: uid,
            password: password,
            onStatus: onStatus,
          );
        }
      }
      return result;
    } on TfRateLimitException catch (e) {
      _rememberError(const ApiError(
        code: 'RATE_LIMITED',
        message: 'Too many requests',
      ));
      talker.warning(
        'secretPost $path rate limited'
        '${e.retryAfterSeconds != null ? ' (retry after ${e.retryAfterSeconds}s)' : ''}',
      );
      onRateLimited?.call(e);
      return null;
    } catch (e, stackTrace) {
      _rememberError(_errorFromTransport(e));
      talker.error('secretPost $path failed', e, stackTrace);
      return null;
    }
  }

  Future<bool> _retryExpiredToken(
    String? tokenAtRequest,
    String? errorCode,
  ) async {
    if (tokenAtRequest != null && _authToken != tokenAtRequest) {
      return _authToken != null;
    }
    return await _tokenExpiredHandler?.call(errorCode) ?? false;
  }

  /// 发送加密请求但不捕获异常
  Future<String?> _secretPostInternal(
    String path,
    Map<String, dynamic> body, {
    int? uid,
    String? password,
    bool skipToken = false,
    String? tokenOverride,
    void Function(int statusCode)? onStatus,
    void Function(Map<String, dynamic>?)? onDecoded,
  }) async {
    final preparedRequest = await _prepareSecretPostRequest(
      path,
      body,
      uid: uid,
      password: password,
      skipToken: skipToken,
      tokenOverride: tokenOverride,
    );

    final response = await _postRequest(
      preparedRequest.requestUrl,
      headers: {'Content-Type': 'application/json'},
      body: preparedRequest.requestBody,
      timeout: _secretPostTimeout,
    );

    final status = response.statusCode;
    onStatus?.call(status);
    final retryAfterRaw = response.headers['retry-after'];
    final retryAfter = int.tryParse(retryAfterRaw?.trim() ?? '');
    String plain;
    try {
      plain = await _decryptSecretResponse(
        response.body,
        preparedRequest.aesKey,
      );
    } catch (e, stackTrace) {
      if (status == 429) {
        throw TfRateLimitException(retryAfterSeconds: retryAfter);
      }
      if (status >= 400) {
        _rememberError(_errorFromHttpStatus(status, body: response.body));
      } else {
        _rememberError(ApiError(
          code: 'INVALID_RESPONSE',
          message: 'Failed to decrypt server response: $e',
        ));
      }
      talker.error(
        'REST decryption failed: POST $path HTTP $status',
        e,
        stackTrace,
      );
      rethrow;
    }
    final responseData = _parseJsonMap(plain);
    if (status == 429) {
      final code = responseData?['error']?.toString();
      if (code == null || code == 'rate_limited' || code == 'RATE_LIMITED') {
        throw TfRateLimitException(retryAfterSeconds: retryAfter);
      }
    }
    if (responseData != null) {
      final rawError = responseData['error'];
      final failed = responseData['success'] == false;
      if (rawError != null || failed) {
        final apiError = ApiError.fromResponse(responseData);
        _rememberError(apiError);
        talker.error(
          'REST API error: POST $path HTTP $status -> ${apiError.code}: '
          '${apiError.message}'
          '${apiError.detail == null ? '' : ' (${apiError.detail})'}',
        );
      } else if (status < 400) {
        _lastError = null;
      }
    } else if (status >= 400) {
      _rememberError(_errorFromHttpStatus(status));
    }
    onDecoded?.call(responseData);
    return plain;
  }

  Future<TfDebugRequestResult> debugRequest(
    TfDebugRequestMethod method,
    String path,
    Map<String, dynamic> body, {
    bool encryptRequest = true,
    int? uid,
    String? password,
    bool useAuthToken = true,
  }) async {
    try {
      final baseUrl = await getBaseUrl();
      final skipToken = !useAuthToken;
      final fullBody = _buildRequestBody(
        body,
        uid: uid,
        password: password,
        skipToken: skipToken,
      );

      switch (method) {
        case TfDebugRequestMethod.get:
          final requestUrl = _buildRequestUri(
            baseUrl,
            path,
            queryParameters: fullBody,
          ).toString();
          final response = await _getRequest(
            requestUrl,
            timeout: _secretPostTimeout,
            userAgent: await _debugUserAgent(),
          );
          return TfDebugRequestResult(
            method: method,
            requestEncrypted: false,
            requestUrl: requestUrl,
            requestPayload: fullBody.isEmpty ? '' : jsonEncode(fullBody),
            statusCode: response.statusCode,
            rawResponseBody: response.body,
          );
        case TfDebugRequestMethod.post:
          if (!encryptRequest) {
            final requestUrl = _buildRequestUri(baseUrl, path).toString();
            final requestPayload = jsonEncode(fullBody);
            final response = await _postRequest(
              requestUrl,
              headers: {'Content-Type': 'application/json'},
              body: requestPayload,
              timeout: _secretPostTimeout,
              userAgent: await _debugUserAgent(),
            );

            return TfDebugRequestResult(
              method: method,
              requestEncrypted: false,
              requestUrl: requestUrl,
              requestPayload: requestPayload,
              statusCode: response.statusCode,
              rawResponseBody: response.body,
            );
          }

          final preparedRequest = await _prepareSecretPostRequest(
            path,
            body,
            uid: uid,
            password: password,
            skipToken: skipToken,
          );
          final response = await _postRequest(
            preparedRequest.requestUrl,
            headers: {'Content-Type': 'application/json'},
            body: preparedRequest.requestBody,
            timeout: _secretPostTimeout,
            userAgent: await _debugUserAgent(),
          );

          String? decodedResponseBody;
          String? errorMessage;
          if (response.statusCode == 200) {
            try {
              decodedResponseBody = await _decryptSecretResponse(
                response.body,
                preparedRequest.aesKey,
              );
            } catch (e) {
              errorMessage = 'Failed to decrypt response: $e';
            }
          }

          return TfDebugRequestResult(
            method: method,
            requestEncrypted: true,
            requestUrl: preparedRequest.requestUrl,
            requestPayload: preparedRequest.requestBody,
            statusCode: response.statusCode,
            rawResponseBody: response.body,
            decodedResponseBody: decodedResponseBody,
            errorMessage: errorMessage,
          );
      }
    } catch (e, stackTrace) {
      talker.error('debugRequest $path failed', e, stackTrace);
      return TfDebugRequestResult(
        method: method,
        requestEncrypted: method == TfDebugRequestMethod.post && encryptRequest,
        requestUrl: '',
        requestPayload: '',
        errorMessage: e.toString(),
      );
    }
  }

  bool _parseBool(String? result) => result?.endsWith('True') ?? false;

  Map<String, dynamic>? _parseJsonMap(String? result) {
    if (result == null) {
      return null;
    }

    final trimmed = result.trim();
    if (!trimmed.startsWith('{')) {
      return null;
    }

    final decoded = jsonDecode(trimmed);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    return decoded;
  }

  // server info

  Future<TfServerConfig?> fetchServerInfo() async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest('$baseUrl/info');
      if (response.statusCode != 200) return null;
      final config = TfServerConfig.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      _cachedServerConfig = config;
      unawaited(FeatureFlags.instance.apply(config.features));
      return config;
    } catch (e) {
      talker.error('fetchServerInfo failed', e);
      return null;
    }
  }

  Future<TfServerConfig?> queryServerSettings(int uid, String? password) async {
    final result = await secretPost(
      '/auth/server_settings/query',
      const {},
      uid: uid,
      password: password,
    );

    final data = _parseJsonMap(result);
    if (data == null) {
      return null;
    }

    return TfServerConfig.fromJson(data);
  }

  Future<TfServerConfig?> updateServerSettings(
    int uid,
    String? password, {
    required String serverName,
    required bool captcha,
    required int fileLastTime,
    required int groupsLimit,
    required int singleGroupMaxPeople,
    required int maxFileSize,
    required int maxMessageLength,
    int? maxStickerPacksPerUser,
    int? maxStickersPerPack,
    int? dailyStickerPackCreationLimit,
    int? maxStickerSize,
    String? smtpHost,
    int? smtpPort,
    bool? smtpUseSsl,
    bool? reverseProxyEnabled,
    int? proxyCount,
    List<String>? defaultJoinTargets,
    int? jwtExpiresSeconds,
    int? jwtRefreshExpiresSeconds,
    int? jwtMaxPerUser,
    int? minGroupNameLength,
    int? maxGroupNameLength,
    int? minUsernameLength,
    int? minPasswordLength,
    int? maxSignLength,
    int? maxIntroductionLength,
    int? maxPostContentLength,
    int? maxAvatarSize,
    int? userStorageQuota,
    int? maxUserStorageQuota,
    int? maxStickerStorageQuota,
    String? fileDownloadMode,
    bool? mediaFeatures,
    TfFeatureFlags? features,
    // ---- 外部认证平台 ----
    bool? allowRegister,
    String? externalAuthUrl,
    bool? platformAuthEnabled,
    String? platformAuthIssuer,
    String? platformAuthAllowIps,
    String? platformAuthSharedToken,
  }) async {
    final result = await secretPost(
      '/auth/server_settings/update',
      {
        'server_name': serverName,
        'captcha': captcha,
        'file_last_time': fileLastTime,
        'groups_limit': groupsLimit,
        'single_group_max_people': singleGroupMaxPeople,
        'max_file_size': maxFileSize,
        'max_message_length': maxMessageLength,
        'max_sticker_packs_per_user': ?maxStickerPacksPerUser,
        'max_stickers_per_pack': ?maxStickersPerPack,
        'daily_sticker_pack_creation_limit': ?dailyStickerPackCreationLimit,
        'max_sticker_size': ?maxStickerSize,
        'smtp_host': ?smtpHost,
        'smtp_port': ?smtpPort,
        'smtp_use_ssl': ?smtpUseSsl,
        'reverse_proxy_enabled': ?reverseProxyEnabled,
        'proxy_count': ?proxyCount,
        'default_join_targets': ?defaultJoinTargets,
        'jwt_expires_seconds': ?jwtExpiresSeconds,
        'jwt_refresh_expires_seconds': ?jwtRefreshExpiresSeconds,
        'jwt_max_per_user': ?jwtMaxPerUser,
        'min_group_name_length': ?minGroupNameLength,
        'max_group_name_length': ?maxGroupNameLength,
        'min_username_length': ?minUsernameLength,
        'min_password_length': ?minPasswordLength,
        'max_sign_length': ?maxSignLength,
        'max_introduction_length': ?maxIntroductionLength,
        'max_post_content_length': ?maxPostContentLength,
        'max_avatar_size': ?maxAvatarSize,
        'user_storage_quota': ?userStorageQuota,
        'max_user_storage_quota': ?maxUserStorageQuota,
        'max_sticker_storage_quota': ?maxStickerStorageQuota,
        'file_download_mode': ?fileDownloadMode,
        'media_features': ?mediaFeatures,
        'features': ?features?.toJson(),
        'allow_register': ?allowRegister,
        'external_auth_url': ?externalAuthUrl,
        'platform_auth_enabled': ?platformAuthEnabled,
        'platform_auth_issuer': ?platformAuthIssuer,
        'platform_auth_allow_ips': ?platformAuthAllowIps,
        'platform_auth_shared_token': ?platformAuthSharedToken,
      },
      uid: uid,
      password: password,
    );

    final data = _parseJsonMap(result);
    if (data == null) {
      return null;
    }

    return TfServerConfig.fromJson(data);
  }

  /// 配置注册验证码供应商与密钥
  Future<bool> changeCaptcha(
    int uid,
    String? password, {
    required bool changeTo,
    String? provider,
    String? siteKey,
    String? secret,
  }) async {
    final result = await secretPost(
      '/auth/change_captcha',
      {
        'change_to': changeTo,
        'captcha_provider': ?provider,
        'captcha_site_key': ?siteKey,
        'captcha_secret': ?secret,
      },
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> changeRateLimits(
    int uid,
    String? password,
    Map<String, dynamic>? rateLimits,
  ) async {
    final result = await secretPost(
      '/auth/change_rate_limits',
      {'rate_limits': rateLimits},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> changeEmailVerify(
    int uid,
    String? password, {
    required bool changeTo,
    String? verifyEmail,
    String? emailPassword,
  }) async {
    final result = await secretPost(
      '/auth/change_email_verify',
      {
        'change_to': changeTo,
        'verify_email': ?verifyEmail,
        'email_password': ?emailPassword,
      },
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  // captcha

  Future<TfCaptchaInfo?> getCaptcha() async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest('$baseUrl/auth/captcha');
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data.isEmpty) return null;
      return TfCaptchaInfo(
        pic: data['pic'] as String,
        stamp: data['stamp'].toString(),
      );
    } catch (e) {
      talker.error('getCaptcha failed', e);
      return null;
    }
  }

  // user

  Future<UserProfile?> getUserByUid(int uid, {int avatarVersion = 0}) async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest('$baseUrl/auth/uid/$uid');
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data.isEmpty) return null;
      return UserProfile.fromServerJson(
        data,
        '$baseUrl/avatar/get_avatar/user/$uid',
        avatarVersion: avatarVersion,
      );
    } catch (e) {
      talker.error('getUserByUid $uid failed', e);
      return null;
    }
  }

  @visibleForTesting
  static List<int> normalizeUidsForLookup(Iterable<int> uids) =>
      uids.where((uid) => uid >= 0).toSet().toList();

  /// 批量取用户公开信息
  Future<Map<int, UserProfile?>> getUsersByUids(
    Iterable<int> uids, {
    int avatarVersion = 0,
  }) async {
    final wanted = normalizeUidsForLookup(uids);
    if (wanted.isEmpty) return const {};
    final baseUrl = await getBaseUrl();
    final result = <int, UserProfile?>{};

    try {
      final query = Uri(
        queryParameters: {'uids': wanted.take(100).join(',')},
      ).query;
      final response = await _getRequest('$baseUrl/auth/uids?$query');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map) {
          for (final entry in data.entries) {
            final uid = int.tryParse(entry.key.toString());
            final row = entry.value;
            if (uid == null || row is! Map) continue;
            result[uid] = UserProfile.fromServerJson(
              Map<String, dynamic>.from(row),
              '$baseUrl/avatar/get_avatar/user/$uid',
              avatarVersion: avatarVersion,
            );
          }
        }
      }
    } catch (e) {
      talker.warning('getUsersByUids failed, falling back to per-uid: $e');
    }

    final missing = wanted.where((uid) => !result.containsKey(uid)).toList();
    if (missing.isEmpty) return result;
    var cursor = 0;
    Future<void> worker() async {
      while (cursor < missing.length) {
        final uid = missing[cursor++];
        result[uid] = await getUserByUid(uid, avatarVersion: avatarVersion);
      }
    }

    final workers = missing.length < 6 ? missing.length : 6;
    await Future.wait(List.generate(workers, (_) => worker()));
    return result;
  }

  Future<UserProfile?> getUserByUsername(
    String username, {
    int avatarVersion = 0,
  }) async {
    try {
      final baseUrl = await getBaseUrl();
      final encodedUsername = Uri.encodeComponent(username);
      final response = await _getRequest(
        '$baseUrl/auth/username/$encodedUsername',
      );
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data.isEmpty) return null;
      final uid = data['uid'].toString();
      return UserProfile.fromServerJson(
        data,
        '$baseUrl/avatar/get_avatar/user/$uid',
        avatarVersion: avatarVersion,
      );
    } catch (e) {
      talker.error('getUserByUsername $username failed', e);
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getMentionCandidates(
    int uid,
    String password,
  ) async {
    final result = await secretPost(
      '/auth/mention_candidates',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return [];
    try {
      return (jsonDecode(result) as List<dynamic>)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (e) {
      talker.error('getMentionCandidates parse failed', e);
      return [];
    }
  }

  /// 登录
  Future<TfLoginResult> login(int uid, String password) async {
    try {
      final device = await DeviceIdentityService.instance.get();
      final result = await _secretPostInternal(
        '/auth/login',
        {
          // 服务器 v0.5.4 前仍需要该标记
          'jwt': true,
          'device_id': device.deviceId,
          'device_name': device.deviceName,
          'platform': device.platform,
        },
        uid: uid,
        password: password,
        skipToken: true,
      );
      final data = _parseJsonMap(result);
      if (data == null) {
        return const TfLoginResult.error('serverError');
      }
      final error = data['error'];
      if (error != null) {
        final code = switch (error) {
          'auth_failed' => 'authFailed',
          'token_limit_reached' => 'tokenLimitReached',
          'AUTH_FAILED' => 'authFailed',
          'AUTH_TOKEN_LIMIT_REACHED' => 'tokenLimitReached',
          'AUTH_INVALID_PASSWORD' => 'authFailed',
          'pending_activation' => 'pendingActivation',
          'PENDING_ACTIVATION' => 'pendingActivation',
          'account_banned' => 'accountBanned',
          'ACCOUNT_BANNED' => 'accountBanned',
          _ => 'serverError',
        };
        return TfLoginResult.error(code);
      }
      final token = data['token'];
      final refreshToken = data['refresh_token'];
      final refreshExpiresIn = (data['refresh_expires_in'] as num?)?.toInt();
      final expiresAt = (data['expires_at'] as num?)?.toInt();
      if (token is! String ||
          token.isEmpty ||
          refreshToken is! String ||
          refreshToken.isEmpty ||
          expiresAt == null ||
          refreshExpiresIn == null) {
        return const TfLoginResult.error('serverError');
      }
      return TfLoginResult.jwt(
        token: token,
        expiresAt: expiresAt,
        refreshToken: refreshToken,
        refreshExpiresAt: expiresAt + refreshExpiresIn,
      );
    } catch (e) {
      talker.error('TfApiClient.login failed', e);
      return const TfLoginResult.error('networkError');
    }
  }

  Future<TfLoginResult> loginWithExternalToken(String externalToken) async {
    try {
      final device = await DeviceIdentityService.instance.get();
      final result = await _secretPostInternal(
        '/auth/external/login',
        {
          'external_token': externalToken,
          'device_id': device.deviceId,
          'device_name': device.deviceName,
          'platform': device.platform,
        },
        skipToken: true,
      );
      final data = _parseJsonMap(result);
      if (data == null) {
        return TfLoginResult.error('serverError');
      }
      final error = data['error'];
      if (error != null) {
        talker.error('external login rejected: $error');
        final code = switch (error) {
          'external_not_linked' => 'externalNotLinked',
          'external_token_invalid' => 'externalTokenInvalid',
          'EXTERNAL_NOT_LINKED' => 'externalNotLinked',
          'EXTERNAL_TOKEN_INVALID' => 'externalTokenInvalid',
          'user_banned' => 'userBanned',
          'RESOURCE_USER_BANNED' => 'userBanned',
          _ => 'serverError',
        };
        return TfLoginResult.error(code);
      }
      final token = data['token'];
      final refreshToken = data['refresh_token'];
      final refreshExpiresIn = (data['refresh_expires_in'] as num?)?.toInt();
      final expiresAt = (data['expires_at'] as num?)?.toInt();
      if (token is! String ||
          token.isEmpty ||
          refreshToken is! String ||
          refreshToken.isEmpty ||
          expiresAt == null ||
          refreshExpiresIn == null) {
        return const TfLoginResult.error('serverError');
      }
      return TfLoginResult.jwt(
        token: token,
        expiresAt: expiresAt,
        refreshToken: refreshToken,
        refreshExpiresAt: expiresAt + refreshExpiresIn,
      );
    } catch (e) {
      talker.error('TfApiClient.loginWithExternalToken failed', e);
      return TfLoginResult.error('networkError');
    }
  }

  /// 用 refresh token 轮换会话
  Future<TfLoginResult?> refreshToken(String refreshToken) async {
    final outcome = await refreshSession(refreshToken);
    return outcome.result;
  }

  Future<TfRefreshResult> refreshSession(String refreshToken) async {
    try {
      final raw = await _secretPostInternal(
        '/auth/refresh',
        {'refresh_token': refreshToken},
        skipToken: true,
      );
      final data = _parseJsonMap(raw);
      if (data == null) {
        return const TfRefreshResult(TfRefreshStatus.network);
      }
      final token = data['token'];
      if (token is String && token.isNotEmpty) {
        final newRefreshToken = data['refresh_token'];
        final refreshExpiresIn = (data['refresh_expires_in'] as num?)?.toInt();
        final expiresAt = (data['expires_at'] as num?)?.toInt();
        if (newRefreshToken is! String ||
            newRefreshToken.isEmpty ||
            expiresAt == null ||
            refreshExpiresIn == null) {
          return const TfRefreshResult(TfRefreshStatus.rejected, null);
        }
        return TfRefreshResult(
          TfRefreshStatus.success,
          TfLoginResult.jwt(
            token: token,
            expiresAt: expiresAt,
            refreshToken: newRefreshToken,
            refreshExpiresAt: expiresAt + refreshExpiresIn,
          ),
        );
      }
      // 服务端给出了明确响应但没有 token：refresh token 被拒绝
      return TfRefreshResult(
        TfRefreshStatus.rejected,
        null,
        data['error']?.toString(),
      );
    } catch (e) {
      talker.error('refreshSession failed', e);
      return const TfRefreshResult(TfRefreshStatus.network);
    }
  }

  Future<bool?> validateToken() async {
    try {
      final result = await _secretPostInternal('/auth/validate', const {});
      final data = _parseJsonMap(result);
      if (data == null) return null;
      if (data['valid'] == true) return true;
      return false;
    } catch (e) {
      talker.error('validateToken failed', e);
      return null;
    }
  }

  Future<TfTokenListResult?> listAuthTokens({int? targetUid}) async {
    try {
      final result = await secretPost('/auth/tokens/list', {
        'target_uid': ?targetUid,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      return TfTokenListResult.fromJson(data);
    } catch (e) {
      talker.error('listAuthTokens failed', e);
      return null;
    }
  }

  /// 移除指定 jti 的 token（踢出
  Future<bool?> revokeAuthToken(String jti, {int? targetUid}) async {
    try {
      final result = await secretPost('/auth/tokens/revoke', {
        'jti': jti,
        'target_uid': ?targetUid,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      if (data['success'] == true) return true;
      return false;
    } catch (e) {
      talker.error('revokeAuthToken failed', e);
      return null;
    }
  }

  Future<TfTokenListResult?> listSessions({int? targetUid}) async {
    try {
      final result = await secretPost('/auth/sessions/list', {
        'target_uid': ?targetUid,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      return TfTokenListResult.fromJson(data);
    } catch (e) {
      talker.error('listSessions failed', e);
      return null;
    }
  }

  Future<bool?> revokeSession(String sessionId, {int? targetUid}) async {
    try {
      final result = await secretPost('/auth/sessions/revoke', {
        'session_id': sessionId,
        'target_uid': ?targetUid,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      if (data['success'] == true) return true;
      return false;
    } catch (e) {
      talker.error('revokeSession failed', e);
      return null;
    }
  }

  Future<bool?> revokeAllOtherSessions({int? targetUid}) async {
    try {
      final result = await secretPost('/auth/sessions/revoke_all', {
        'target_uid': ?targetUid,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      if (data['success'] == true) return true;
      return false;
    } catch (e) {
      talker.error('revokeAllOtherSessions failed', e);
      return null;
    }
  }

  /// 为指定会话的设备设置自定义标签
  Future<bool?> renameSession(String sessionId, String label) async {
    try {
      final result = await secretPost('/auth/sessions/rename', {
        'session_id': sessionId,
        'label': label,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      if (data['success'] == true) return true;
      return false;
    } catch (e) {
      talker.error('renameSession failed', e);
      return null;
    }
  }

  /// 列出用户的设备记录
  Future<TfDeviceListResult?> listDevices({int? targetUid}) async {
    try {
      final result = await secretPost('/auth/devices/list', {
        'target_uid': ?targetUid,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      return TfDeviceListResult.fromJson(data);
    } catch (e) {
      talker.error('listDevices failed', e);
      return null;
    }
  }

  /// 更新设备的自定义标签（设备粒度，/auth/devices/update_label）。
  Future<bool?> updateDeviceLabel(String deviceId, String label) async {
    try {
      final result = await secretPost('/auth/devices/update_label', {
        'device_id': deviceId,
        'label': label,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      if (data['success'] == true) return true;
      return false;
    } catch (e) {
      talker.error('updateDeviceLabel failed', e);
      return null;
    }
  }

  /// 吊销指定设备的所有会话（设备粒度，/auth/devices/revoke）。
  Future<bool?> revokeDevice(String deviceId, {int? targetUid}) async {
    try {
      final result = await secretPost('/auth/devices/revoke', {
        'device_id': deviceId,
        'target_uid': ?targetUid,
      });
      final data = _parseJsonMap(result);
      if (data == null) return null;
      if (data['success'] == true) return true;
      return false;
    } catch (e) {
      talker.error('revokeDevice failed', e);
      return null;
    }
  }

  /// 登出时吊销指定 token
  Future<void> logoutCurrentToken(String token) async {
    try {
      await _secretPostInternal('/auth/logout', const {}, tokenOverride: token);
    } catch (e) {
      talker.error('logoutCurrentToken failed', e);
    }
  }

  Future<RegisterResult> register(
    String username,
    String password, {
    String? email,
    String? captchaStamp,
    String? captchaCode,
    String? captchaToken,
  }) async {
    final body = <String, dynamic>{'username': username, 'password': password};
    if (email != null && email.isNotEmpty) body['email'] = email;
    if (captchaStamp != null) body['captcha_stamp'] = captchaStamp;
    if (captchaCode != null) body['captcha_code'] = captchaCode;
    if (captchaToken != null) body['captcha_token'] = captchaToken;
    // 注册为免认证端点，不携带当前 token
    try {
      final result = await _secretPostInternal(
        '/auth/register',
        body,
        skipToken: true,
      );
      // 直接解析本次响应：不能读共享的 lastApiError（并发请求会覆盖它）
      final data = _parseJsonMap(result);
      if (data != null && data['error'] != null) {
        if (ApiError.fromResponse(data).code == 'CAPTCHA_INVALID') {
          return RegisterResult.captchaInvalid;
        }
        return RegisterResult.failed;
      }
      if (_parseBool(result)) return RegisterResult.success;
      return RegisterResult.failed;
    } catch (e) {
      talker.error('register failed', e);
      return RegisterResult.failed;
    }
  }

  Future<bool> activateAccount(int uid, int activateCode) async {
    try {
      final result = await _secretPostInternal('/auth/activate', {
        'uid': uid,
        'activate_code': activateCode,
      }, skipToken: true);
      return _parseBool(result);
    } catch (e) {
      talker.error('activateAccount failed', e);
      return false;
    }
  }

  Future<bool> resendActivation(int uid, String password) async {
    try {
      final result = await _secretPostInternal('/auth/resend_activation', {
        'uid': uid,
        'password': password,
      }, skipToken: true);
      return _parseBool(result);
    } catch (e) {
      talker.error('resendActivation failed', e);
      return false;
    }
  }

  /// 忘记密码：向注册邮箱发送验证码。
  Future<bool> forgotPassword(String email) async {
    try {
      final result = await _secretPostInternal('/auth/forgot_password', {
        'email': email,
      }, skipToken: true);
      return _parseBool(result);
    } catch (e) {
      talker.error('forgotPassword failed', e);
      return false;
    }
  }

  /// 忘记密码：验证邮箱验证码后重置密码。
  Future<bool> resetPassword(
    String email,
    int activateCode,
    String newPassword,
  ) async {
    try {
      final result = await _secretPostInternal('/auth/reset_password', {
        'email': email,
        'activate_code': activateCode,
        'new_pwd': newPassword,
      }, skipToken: true);
      return _parseBool(result);
    } catch (e) {
      talker.error('resetPassword failed', e);
      return false;
    }
  }

  Future<bool> changeSign(int uid, String password, String newSign) async {
    final result = await secretPost(
      '/auth/change_sign',
      {'new_sign': newSign},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> changeIntroduction(
    int uid,
    String password,
    String newIntro,
  ) async {
    final result = await secretPost(
      '/auth/change_introduction',
      {'new_introduction': newIntro},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 设置邮箱是否对外公开（默认公开）
  Future<bool> changePublicEmail(
    int uid,
    String password,
    bool publicEmail,
  ) async {
    final result = await secretPost(
      '/auth/change_public_email',
      {'public_email': publicEmail},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 修改隐私开关（已读状态、在线状态等）
  Future<bool> changePrivacy(
    int uid,
    String password, {
    bool? showReadStatus,
    bool? showOnlineStatus,
  }) async {
    final body = <String, dynamic>{};
    if (showReadStatus != null) body['show_read_status'] = showReadStatus;
    if (showOnlineStatus != null) body['show_online_status'] = showOnlineStatus;
    if (body.isEmpty) return false;
    final result = await secretPost(
      '/auth/change_privacy',
      body,
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 按需查询某条消息的已读情况
  Future<TfReadReceipt?> queryReadReceipt(
    int uid,
    String password,
    String roomId,
    int mid,
  ) async {
    final result = await secretPost(
      '/message/read_receipt',
      {'room_id': roomId, 'mid': mid},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final data = jsonDecode(result) as Map<String, dynamic>;
      if (data['success'] != true) return null;
      return TfReadReceipt.fromJson(data);
    } catch (e) {
      talker.error('queryReadReceipt parse failed', e);
      return null;
    }
  }

  /// 批量查询好友在线状态
  /// 返回 [TfPresenceSnapshot]（presence: {uid: "online"|"offline"} + 服务端毫秒时间戳）
  Future<TfPresenceSnapshot?> queryFriendPresence(
    int uid,
    String? password, {
    List<int>? uids,
  }) async {
    final body = <String, dynamic>{};
    if (uids != null) body['uids'] = uids;
    final result = await secretPost(
      '/friend/presence',
      body,
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final data = jsonDecode(result) as Map<String, dynamic>;
      if (data['success'] != true) return null;
      final raw = data['presence'];
      if (raw is! Map) {
        return TfPresenceSnapshot(
          const {},
          ts: (data['ts'] as num?)?.toInt(),
        );
      }
      final out = <int, String>{};
      raw.forEach((key, value) {
        final id = int.tryParse(key.toString());
        if (id != null && value is String) out[id] = value;
      });
      return TfPresenceSnapshot(out, ts: (data['ts'] as num?)?.toInt());
    } catch (e) {
      talker.error('queryFriendPresence parse failed', e);
      return null;
    }
  }

  /// 查询自己的完整资料
  Future<UserProfile?> getSelfProfile({
    int avatarVersion = 0,
    int? uid,
    String? password,
  }) async {
    final result = await secretPost(
      '/auth/query_self',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final data = jsonDecode(result) as Map<String, dynamic>;
      if (data.isEmpty || data['uid'] == null) return null;
      final baseUrl = await getBaseUrl();
      final selfUid = (data['uid'] as num).toInt();
      return UserProfile.fromServerJson(
        data,
        '$baseUrl/avatar/get_avatar/user/$selfUid',
        avatarVersion: avatarVersion,
      );
    } catch (e) {
      talker.error('getSelfProfile parse failed', e);
      return null;
    }
  }

  Future<bool> changePassword(
    int uid,
    String password,
    String newPassword,
  ) async {
    final result = await secretPost(
      '/auth/change_pwd',
      {'password': password, 'new_pwd': newPassword},
      uid: uid,
    );
    return _parseBool(result);
  }

  Future<bool> changeEmail(int uid, String password, String newEmail) async {
    final result = await secretPost(
      '/auth/change_email',
      {'password': password, 'new_email': newEmail},
      uid: uid,
    );
    return _parseBool(result);
  }

  Future<bool> uploadUserAvatar(
    int uid,
    String password,
    String picBase64,
  ) async {
    final result = await secretPost(
      '/avatar/upload_user_avatar',
      {'pic': picBase64},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> uploadForumAvatar(
    int uid,
    String password,
    int fid,
    String picBase64,
  ) async {
    final result = await secretPost(
      '/avatar/upload_forum_avatar',
      {'fid': fid, 'pic': picBase64},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> uploadGroupAvatar(
    int uid,
    String password,
    int gid,
    String picBase64,
  ) async {
    final result = await secretPost(
      '/avatar/upload_group_avatar',
      {'gid': gid, 'pic': picBase64},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> uploadDefaultAvatar(
    int uid,
    String password,
    String assetType,
    String picBase64,
  ) async {
    final result = await secretPost(
      '/avatar/upload_default_avatar',
      {'type': assetType, 'pic': picBase64},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  // forum

  Future<List<Forum>> getForumList({bool throwOnError = false}) async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest('$baseUrl/forum/get_forum_list');
      if (response.statusCode != 200) {
        if (throwOnError) {
          throw Exception('get_forum_list HTTP ${response.statusCode}');
        }
        return [];
      }
      final data = jsonDecode(response.body);
      if (data is! List) {
        if (throwOnError) {
          throw Exception('get_forum_list unexpected payload');
        }
        return [];
      }
      return data
          .map(
            (row) =>
                Forum.fromServerRow(row as List<dynamic>, baseUrl: baseUrl),
          )
          .toList();
    } catch (e) {
      talker.error('getForumList failed', e);
      if (throwOnError) rethrow;
      return [];
    }
  }

  Future<List<PendingForumApproval>> getApprovingForumList(
    int uid,
    String password,
  ) async {
    final result = await secretPost(
      '/forum/get_approving_forum_list',
      const {},
      uid: uid,
      password: password,
    );

    if (result == null) {
      throw Exception('Failed to fetch pending forums.');
    }
    if (_parseBool(result)) {
      throw Exception('Pending forums request was rejected.');
    }

    try {
      final data = jsonDecode(result);
      if (data is! Map) return const [];

      final approvals = <PendingForumApproval>[];
      for (final entry in data.entries) {
        if (entry.key == 'queue_num') continue;
        final rawValue = entry.value;
        if (rawValue is Map<String, dynamic>) {
          approvals.add(
            PendingForumApproval.fromQueueEntry(entry.key, rawValue),
          );
          continue;
        }
        if (rawValue is Map) {
          approvals.add(
            PendingForumApproval.fromQueueEntry(
              entry.key,
              Map<String, dynamic>.from(rawValue),
            ),
          );
        }
      }

      approvals.sort((left, right) => left.queueId.compareTo(right.queueId));
      return approvals;
    } catch (e) {
      talker.error('getApprovingForumList failed', e);
      throw Exception('Failed to parse pending forums.');
    }
  }

  /// 拉取版块帖子。传 limit 时按 pid 游标分页（beforePid 为上一页最早一条）。
  Future<({List<ForumPost> posts, bool hasMore, int? nextBeforePid, int? pinnedPid})>
  getPostList(int fid, {int? beforePid, int? limit}) async {
    try {
      final baseUrl = await getBaseUrl();
      final uri = Uri.parse('$baseUrl/forum/get_post_list/$fid').replace(
        queryParameters: {
          if (beforePid != null) 'before_pid': '$beforePid',
          if (limit != null) 'limit': '$limit',
        },
      );
      final response = await _getRequest(uri.toString());
      if (response.statusCode != 200) {
        throw StateError(
          'getPostList $fid: HTTP ${response.statusCode}',
        );
      }
      final data = jsonDecode(response.body);
      if (data is List) {
        final posts = data
            .map(
              (row) => row is Map
                  ? ForumPost.fromJson({
                      ...Map<String, dynamic>.from(row),
                      'forum_id': row['forum_id']?.toString() ?? fid.toString(),
                    })
                  : ForumPost.fromServerRow(
                      fid.toString(),
                      row as List<dynamic>,
                    ),
            )
            .toList();
        return (
          posts: posts,
          hasMore: false,
          nextBeforePid: null,
          pinnedPid: null,
        );
      }
      if (data is Map) {
        final rows =
            data['post_rows'] as List? ?? data['posts'] as List? ?? const [];
        final pinnedPid = (data['pinned_pid'] as num?)?.toInt();
        final posts = rows.map((row) {
          final post = row is Map
              ? ForumPost.fromJson({
                  ...Map<String, dynamic>.from(row),
                  'forum_id': row['forum_id']?.toString() ?? fid.toString(),
                })
              : ForumPost.fromServerRow(fid.toString(), row as List<dynamic>);
          if (pinnedPid != null && post.id == pinnedPid.toString()) {
            return post.copyWith(isPinned: true);
          }
          return post;
        }).toList();
        return (
          posts: posts,
          hasMore: data['has_more'] == true,
          nextBeforePid: (data['next_before_pid'] as num?)?.toInt(),
          pinnedPid: pinnedPid,
        );
      }
      throw StateError('getPostList $fid: unexpected response body');
    } catch (e) {
      talker.error('getPostList $fid failed', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> searchForum(
    String query, {
    int? forumId,
    int offset = 0,
    int limit = 30,
  }) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/forum/search').replace(
      queryParameters: {
        'query': query,
        'offset': '$offset',
        'limit': '$limit',
        if (forumId != null) 'fid': '$forumId',
      },
    );
    final response = await _getRequest(uri.toString());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Forum search failed');
    }
    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<ForumPost?> getPost(int fid, int pid) async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest('$baseUrl/forum/get_post/$fid/$pid');
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body);
      if (data is! Map || data.isEmpty) return null;
      return ForumPost.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      talker.error('getPost $fid/$pid failed', e);
      return null;
    }
  }

  Future<bool> sendPost(
    int uid,
    String password,
    int fid,
    String title,
    String content, {
    List<String> attachmentHashes = const [],
  }) async {
    final result = await secretPost(
      '/forum/send_post',
      {
        'fid': fid,
        'title': title,
        'content': content,
        'attachments': attachmentHashes,
      },
      uid: uid,
      password: password,
    );
    _lastContentError = _readRestrictionError(result);
    return _parseBool(result);
  }

  Future<bool> removePost(int uid, String password, int fid, int pid) async {
    final result = await secretPost(
      '/forum/remove_post',
      {'fid': fid, 'pid': pid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> removeForum(int uid, String password, int fid) async {
    final result = await secretPost(
      '/forum/remove_forum',
      {'fid': fid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<List<ForumComment>> getAllComments(int fid, int pid) async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest(
        '$baseUrl/forum/get_all_comments/$fid/$pid',
      );
      if (response.statusCode != 200) return [];
      final data = jsonDecode(response.body);
      if (data is! Map) return [];
      final comments = <ForumComment>[];
      (data as Map<String, dynamic>).forEach((timestamp, value) {
        final items = value as List<dynamic>;
        final ms = (double.tryParse(timestamp) ?? 0) * 1000;
        comments.add(
          ForumComment(
            id: timestamp,
            postId: pid.toString(),
            authorUid: items[0].toString(),
            content: items[1] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(ms.toInt()),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(ms.toInt()),
          ),
        );
      });
      comments.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return comments;
    } catch (e) {
      talker.error('getAllComments $fid/$pid failed', e);
      return [];
    }
  }

  /// 最近一次内容写入错误码
  String? _lastContentError;
  String? get lastContentError => _lastContentError;

  /// 只识别账号限制相关的错误
  String? _readRestrictionError(String? result) {
    if (result == null) return null;
    final trimmed = result.trim();
    if (!trimmed.startsWith('{')) return null;
    try {
      final data = jsonDecode(trimmed);
      if (data is! Map) return null;
      final error = data['error'] as String?;
      if (error == null) return null;
      const restricted = {
        'account_muted',
        // 只读封禁
        'account_readonly',
        'account_banned',
        'pending_activation',
      };
      return restricted.contains(error) ? error : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> addComment(
    int uid,
    String password,
    int fid,
    int pid,
    String comment,
  ) async {
    final result = await secretPost(
      '/forum/comment',
      {'fid': fid, 'pid': pid, 'comment': comment},
      uid: uid,
      password: password,
    );
    _lastContentError = _readRestrictionError(result);
    return _parseBool(result);
  }

  Future<bool> removeComment(
    int uid,
    String password,
    int fid,
    int pid,
    String sendTime,
  ) async {
    final result = await secretPost(
      '/forum/remove_comment',
      {'fid': fid, 'pid': pid, 'send_time': sendTime},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> pinPost(int uid, String password, int fid, int pid) async {
    final result = await secretPost(
      '/forum/pin_post',
      {'fid': fid, 'pid': pid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> unpinPost(int uid, String password, int fid) async {
    final result = await secretPost(
      '/forum/unpin_post',
      {'fid': fid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  // --- forum members ---

  bool _isBoolResponse(String? result) {
    if (result == null) return false;
    return result.endsWith('True') || result.endsWith('False');
  }

  Future<List<ForumMember>> getMembers(
    int uid,
    String password,
    int fid,
  ) async {
    final result = await secretPost(
      '/forum/members',
      {'fid': fid},
      uid: uid,
      password: password,
    );
    if (result == null) return [];
    if (_isBoolResponse(result)) return [];
    try {
      return decodeForumMembers(result);
    } catch (e) {
      talker.error('getMembers parse failed', e);
      return [];
    }
  }

  Future<bool> addMember(
    int uid,
    String password,
    int fid,
    int targetUid,
    int role,
  ) async {
    final result = await secretPost(
      '/forum/add_member',
      {'fid': fid, 'target_uid': targetUid, 'role': role},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> removeMember(
    int uid,
    String password,
    int fid,
    int targetUid,
  ) async {
    final result = await secretPost(
      '/forum/remove_member',
      {'fid': fid, 'target_uid': targetUid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> changeMemberRole(
    int uid,
    String password,
    int fid,
    int targetUid,
    int newRole,
  ) async {
    final result = await secretPost(
      '/forum/change_member_role',
      {'fid': fid, 'target_uid': targetUid, 'new_role': newRole},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> editForum(
    int uid,
    String password,
    int fid, {
    String? forumName,
    String? introduction,
  }) async {
    final body = <String, dynamic>{'fid': fid};
    if (forumName != null) body['forum_name'] = forumName;
    if (introduction != null) body['introduction'] = introduction;
    final result = await secretPost(
      '/forum/edit_forum',
      body,
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  // --- self join / leave ---

  Future<bool> joinForum(int uid, String password, int fid) async {
    final result = await secretPost(
      '/forum/join',
      {'fid': fid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> leaveForumApi(int uid, String password, int fid) async {
    final result = await secretPost(
      '/forum/leave',
      {'fid': fid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<List<Map<String, int>>> getMyMemberships(
    int uid,
    String password,
  ) async {
    final result = await secretPost(
      '/forum/my_memberships',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return [];
    if (_isBoolResponse(result)) return [];
    try {
      final decoded = jsonDecode(result);
      if (decoded is! List) return [];
      return [
        for (final row in decoded)
          if (row is List && row.length >= 2)
            {
              'fid': (row[0] as num).toInt(),
              'role': (row[1] as num).toInt(),
            },
      ];
    } catch (e) {
      talker.error('getMyMemberships parse failed', e);
      return [];
    }
  }

  Future<bool> createForum(
    int uid,
    String password,
    String forumName,
    String introduction, {
    String? requestId,
  }) async {
    final result = await secretPost(
      '/forum/create_forum',
      {
        'forum_name': forumName,
        'introduction': introduction,
        'request_id': ?requestId,
      },
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<int?> createTicket(
    int uid,
    String password, {
    required TicketType type,
    required String title,
    required String content,
    String? targetType,
    String? targetId,
    TicketPriority priority = TicketPriority.normal,
    List<String> attachments = const [],
  }) async {
    final result = await secretPost(
      '/ticket/create',
      {
        'type': type.wire,
        'title': title,
        'content': content,
        'priority': priority.wire,
        if (targetType != null) 'target_type': targetType,
        if (targetId != null) 'target_id': targetId,
        if (attachments.isNotEmpty) 'attachments': attachments,
      },
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final data = jsonDecode(result);
      if (data is! Map) return null;
      if (data['success'] != true) {
        // 服务端用 error 区分类型被关闭和参数不对
        _lastTicketError = data['error'] as String?;
        return null;
      }
      _lastTicketError = null;
      return (data['ticket_id'] as num?)?.toInt();
    } catch (e) {
      talker.error('createTicket parse failed', e);
      return null;
    }
  }

  /// 最近一次工单接口返回的错误
  String? _lastTicketError;
  String? get lastTicketError => _lastTicketError;

  Future<List<SupportTicket>> listMyTickets(
    int uid,
    String password, {
    int offset = 0,
    int take = 30,
  }) async {
    final result = await secretPost(
      '/ticket/list',
      {'offset': offset, 'take': take},
      uid: uid,
      password: password,
    );
    return _parseTicketList(result, 'listMyTickets');
  }

  Future<List<SupportTicket>> listTicketQueue(
    int uid,
    String password, {
    String? status,
    bool includeClosed = false,
    String sort = 'priority',
    String? type,
    String? priority,
    int? creatorUid,
    int offset = 0,
    int take = 30,
  }) async {
    final result = await secretPost(
      '/ticket/queue',
      {
        if (status != null) 'status': status,
        if (includeClosed) 'scope': 'all',
        'sort': sort,
        if (type != null) 'type': type,
        if (priority != null) 'priority': priority,
        if (creatorUid != null) 'creator_uid': creatorUid,
        'offset': offset,
        'take': take,
      },
      uid: uid,
      password: password,
    );
    return _parseTicketList(result, 'listTicketQueue');
  }

  List<SupportTicket> _parseTicketList(String? result, String caller) {
    if (result == null) return const [];
    try {
      final data = jsonDecode(result);
      if (data is! Map) return const [];
      final raw = data['tickets'];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((item) => SupportTicket.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      talker.error('$caller parse failed', e);
      return const [];
    }
  }

  Future<SupportTicket?> getTicketDetail(
    int uid,
    String password,
    int ticketId,
  ) async {
    final result = await secretPost(
      '/ticket/detail',
      {'ticket_id': ticketId},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final data = jsonDecode(result);
      if (data is! Map) return null;
      return SupportTicket.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      talker.error('getTicketDetail parse failed', e);
      return null;
    }
  }

  Future<int> getTicketPendingCount(int uid, String password) async {
    final result = await secretPost(
      '/ticket/pending_count',
      const {},
      uid: uid,
      password: password,
    );
    if (result == null) return 0;
    try {
      final data = jsonDecode(result);
      if (data is Map) return (data['count'] as num?)?.toInt() ?? 0;
    } catch (e) {
      talker.error('getTicketPendingCount parse failed', e);
    }
    return 0;
  }

  /// 可被指派为工单负责人的管理员列表
  Future<List<({int uid, String username})>> listTicketStaff(
    int uid,
    String password,
  ) async {
    final result = await secretPost(
      '/ticket/staff',
      const {},
      uid: uid,
      password: password,
    );
    if (result == null) return const [];
    try {
      final data = jsonDecode(result);
      if (data is! Map) return const [];
      final raw = data['staff'];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((item) {
            final map = Map<String, dynamic>.from(item);
            return (
              uid: (map['uid'] as num?)?.toInt() ?? 0,
              username: map['username'] as String? ?? '',
            );
          })
          .where((item) => item.uid > 0)
          .toList(growable: false);
    } catch (e) {
      talker.error('listTicketStaff parse failed', e);
      return const [];
    }
  }

  Future<int> getTicketUnreadCount(int uid, String password) async {
    final result = await secretPost(
      '/ticket/my_count',
      const {},
      uid: uid,
      password: password,
    );
    if (result == null) return 0;
    try {
      final data = jsonDecode(result);
      if (data is Map) return (data['unread'] as num?)?.toInt() ?? 0;
    } catch (e) {
      talker.error('getTicketUnreadCount parse failed', e);
    }
    return 0;
  }

  /// 在工单里发一条消息
  Future<String?> sendTicketMessage(
    int uid,
    String password,
    int ticketId,
    String content, {
    List<String> attachments = const [],
  }) async {
    final result = await secretPost(
      '/ticket/message/send',
      {
        'ticket_id': ticketId,
        'content': content,
        if (attachments.isNotEmpty) 'attachments': attachments,
      },
      uid: uid,
      password: password,
    );
    if (result == null) return 'network';
    try {
      final data = jsonDecode(result);
      if (data is! Map) return 'invalid_response';
      if (data['success'] == true) return null;
      return data['error'] as String? ?? 'unknown';
    } catch (e) {
      talker.error('sendTicketMessage parse failed', e);
      return 'invalid_response';
    }
  }

  /// 改优先级或指派
  Future<String?> updateTicketMeta(
    int uid,
    String password,
    int ticketId, {
    TicketPriority? priority,
    int? assigneeUid,
    bool clearAssignee = false,
  }) async {
    final result = await secretPost(
      '/ticket/handle',
      {
        'ticket_id': ticketId,
        if (priority != null) 'priority': priority.wire,
        if (assigneeUid != null) 'assignee_uid': assigneeUid,
        if (clearAssignee) 'clear_assignee': true,
      },
      uid: uid,
      password: password,
    );
    if (result == null) return 'network';
    try {
      final data = jsonDecode(result);
      if (data is! Map) return 'invalid_response';
      if (data['success'] == true) return null;
      return data['error'] as String? ?? 'unknown';
    } catch (e) {
      talker.error('updateTicketMeta parse failed', e);
      return 'invalid_response';
    }
  }

  /// 推进工单状态。返回服务端的错误码，`null` 表示成功。
  Future<String?> handleTicket(
    int uid,
    String password,
    int ticketId, {
    required String status,
    String? reply,
  }) async {
    final result = await secretPost(
      '/ticket/handle',
      {
        'ticket_id': ticketId,
        'status': status,
        if (reply != null && reply.isNotEmpty) 'reply': reply,
      },
      uid: uid,
      password: password,
    );
    if (result == null) return 'network';
    try {
      final data = jsonDecode(result);
      if (data is! Map) return 'invalid_response';
      if (data['success'] == true) return null;
      return data['error'] as String? ?? 'unknown';
    } catch (e) {
      talker.error('handleTicket parse failed', e);
      return 'invalid_response';
    }
  }


  Future<String?> createPunishment(
    int uid,
    String password, {
    required int targetUid,
    required PunishmentKind kind,
    required String reason,
    int? durationSeconds,
  }) async {
    final result = await secretPost(
      '/punishment/create',
      {
        'target_uid': targetUid,
        'kind': kind.wire,
        'reason': reason,
        if (durationSeconds != null) 'duration_seconds': durationSeconds,
      },
      uid: uid,
      password: password,
    );
    if (result == null) return 'network';
    try {
      final data = jsonDecode(result);
      if (data is! Map) return 'invalid_response';
      if (data['success'] == true) return null;
      return data['error'] as String? ?? 'unknown';
    } catch (e) {
      talker.error('createPunishment parse failed', e);
      return 'invalid_response';
    }
  }

  Future<List<Punishment>> listPunishments(
    int uid,
    String password, {
    int? targetUid,
  }) async {
    final result = await secretPost(
      '/punishment/list',
      {if (targetUid != null) 'target_uid': targetUid},
      uid: uid,
      password: password,
    );
    if (result == null) return const [];
    try {
      final data = jsonDecode(result);
      if (data is! Map) return const [];
      final raw = data['punishments'];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((item) => Punishment.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      talker.error('listPunishments parse failed', e);
      return const [];
    }
  }

  Future<bool> revokePunishment(
    int uid,
    String password,
    int punishmentId,
  ) async {
    final result = await secretPost(
      '/punishment/revoke',
      {'punishment_id': punishmentId},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> approveForum(int uid, String password, int queueId) async {
    final result = await secretPost(
      '/forum/approve_forum',
      {'qid': queueId},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> rejectForum(
    int uid,
    String password,
    int queueId, {
    String? reason,
  }) async {
    final normalizedReason = reason?.trim();
    final result = await secretPost(
      '/forum/reject_forum',
      {
        'qid': queueId,
        if (normalizedReason != null && normalizedReason.isNotEmpty)
          'reason': normalizedReason,
      },
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  // announcement

  Future<List<Announcement>> getAnnouncements() async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest('$baseUrl/announcement/query_all');
      if (response.statusCode != 200) return [];
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final list = data.entries
          .map(
            (e) =>
                Announcement.fromJson(e.key, e.value as Map<String, dynamic>),
          )
          .toList();
      list.sort((a, b) => b.timeStamp.compareTo(a.timeStamp));
      return list;
    } catch (e) {
      talker.error('getAnnouncements failed', e);
      return [];
    }
  }

  Future<bool> createAnnouncement(
    int uid,
    String password,
    String content,
  ) async {
    final result = await secretPost(
      '/announcement/upload_announcement',
      {'content': content},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> editAnnouncement(
    int uid,
    String password,
    String timeStamp,
    String content,
  ) async {
    final result = await secretPost(
      '/announcement/edit_announcement',
      {'time_stamp': timeStamp, 'content': content},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> deleteAnnouncement(
    int uid,
    String password,
    String timeStamp,
  ) async {
    final result = await secretPost(
      '/announcement/delete_announcement',
      {'time_stamp': timeStamp},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  // notification

  /// 返回 null 表示请求或解析失败
  Future<List<NotificationInfo>?> queryAllNotifications(
    int uid,
    String password,
  ) async {
    final result = await secretPost(
      '/notification/query_all',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final list = jsonDecode(result) as List<dynamic>;
      return list
          .map(
            (e) => NotificationInfo.fromServerJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      talker.error('queryAllNotifications parse failed', e);
      return null;
    }
  }

  Future<List<NotificationInfo>?> queryNotificationsAfter(
    int uid,
    String password,
    double timeStamp,
  ) async {
    final result = await secretPost(
      '/notification/query_after',
      {'time_stamp': timeStamp},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final list = jsonDecode(result) as List<dynamic>;
      return list
          .map(
            (e) => NotificationInfo.fromServerJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      talker.error('queryNotificationsAfter parse failed', e);
      return null;
    }
  }

  /// 取比 [timeStamp] 更早的
  Future<List<NotificationInfo>?> queryNotificationsBefore(
    int uid,
    String password,
    double timeStamp, {
    int limit = 50,
  }) async {
    final result = await secretPost(
      '/notification/query_before',
      {'time_stamp': timeStamp, 'limit': limit},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final list = jsonDecode(result) as List<dynamic>;
      return list
          .map(
            (e) => NotificationInfo.fromServerJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      talker.error('queryNotificationsBefore parse failed', e);
      return null;
    }
  }

  Future<bool> deleteNotificationsBefore(
    int uid,
    String password,
    double timeStamp,
  ) async {
    final result = await secretPost(
      '/notification/delete_before',
      {'time_stamp': timeStamp},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }


  Future<bool> deleteNotificationsByIds(
    int uid,
    String password,
    List<int> ids,
  ) async {
    if (ids.isEmpty) return true;
    final result = await secretPost(
      '/notification/delete_ids',
      {'ids': ids},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> deleteAllNotifications(int uid, String password) async {
    final result = await secretPost(
      '/notification/delete_all',
      {},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 分页查询系统通知（kind=0），返回 {items, total, has_more}。
  Future<({List<NotificationInfo> items, int total, bool hasMore})>
  queryNotificationPage(
    int uid,
    String password, {
    int offset = 0,
    int take = 50,
  }) async {
    final result = await secretPost(
      '/notification/list',
      {'offset': offset, 'take': take},
      uid: uid,
      password: password,
    );
    if (result == null) {
      return (items: const <NotificationInfo>[], total: 0, hasMore: false);
    }
    try {
      final data = jsonDecode(result) as Map<String, dynamic>;
      final list = (data['items'] as List<dynamic>? ?? const [])
          .map(
            (e) => NotificationInfo.fromServerJson(e as Map<String, dynamic>),
          )
          .toList();
      return (
        items: list,
        total: (data['total'] as num?)?.toInt() ?? 0,
        hasMore: data['has_more'] as bool? ?? false,
      );
    } catch (e) {
      talker.error('queryNotificationPage parse failed', e);
      return (items: const <NotificationInfo>[], total: 0, hasMore: false);
    }
  }

  /// 服务端未读通知数（不含消息事件）。
  Future<int> unreadNotificationCount(int uid, String password) async {
    final result = await secretPost(
      '/notification/unread_count',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return 0;
    try {
      return (jsonDecode(result) as Map<String, dynamic>)['count'] as int? ?? 0;
    } catch (e) {
      talker.error('unreadNotificationCount parse failed', e);
      return 0;
    }
  }

  /// 将指定时间戳及之前的通知标为已读；传 [ids] 时按 id 单条标记。
  Future<bool> markNotificationsRead(
    int uid,
    String password, {
    double? timeStamp,
    List<int>? ids,
  }) async {
    final result = await secretPost(
      '/notification/mark_read',
      {'time_stamp': ?timeStamp, 'ids': ?ids},
      uid: uid,
      password: password,
    );
    if (result == null) return false;
    try {
      final data = jsonDecode(result) as Map<String, dynamic>;
      return data['success'] as bool? ?? false;
    } catch (e) {
      talker.error('markNotificationsRead parse failed', e);
      return false;
    }
  }

  Future<bool> markAllNotificationsRead(int uid, String password) async {
    final result = await secretPost(
      '/notification/mark_all_read',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return false;
    try {
      final data = jsonDecode(result) as Map<String, dynamic>;
      return data['success'] as bool? ?? false;
    } catch (e) {
      talker.error('markAllNotificationsRead parse failed', e);
      return false;
    }
  }

  /// 增量同步某房间消息（含缺口补拉）。
  Future<MessageSyncResult> syncMessages(
    int uid,
    String password,
    String roomId, {
    int lastSeq = 0,
    int? lastMid,
    List<int> missingSequences = const [],
    List<Map<String, int>> missingSequenceRanges = const [],
    int limit = 100,
    bool throwOnFailure = false,
  }) async {
    TfRateLimitException? rateLimited;
    final result = await secretPost(
      '/message/sync',
      {
        'room_id': roomId,
        'last_seq': lastSeq,
        'last_mid': ?lastMid,
        // 声明事件轨道能力：sync 会返回事件行（撤回/置顶等变更）
        'capabilities': const ['event_stream_v1'],
        if (missingSequences.isNotEmpty) 'missing_sequences': missingSequences,
        if (missingSequenceRanges.isNotEmpty)
          'missing_sequence_ranges': missingSequenceRanges,
        'limit': limit,
      },
      uid: uid,
      password: password,
      onRateLimited: (e) => rateLimited = e,
    );
    if (result == null) {
      if (rateLimited != null) {
        if (throwOnFailure) throw rateLimited!;
        return (
          messages: const <ChatMessage>[],
          currentSeq: lastSeq,
          hasMore: false,
        );
      }
      if (throwOnFailure) {
        throw StateError('Message sync request failed for $roomId');
      }
      return (
        messages: const <ChatMessage>[],
        currentSeq: lastSeq,
        hasMore: false,
      );
    }
    Map<String, dynamic>? data;
    try {
      data = jsonDecode(result) as Map<String, dynamic>;
    } catch (_) {
      data = null;
    }
    if (data == null || data['success'] == false) {
      talker.info('syncMessages: 未返回消息数据 ($roomId)');
      if (throwOnFailure) {
        throw StateError('Message sync rejected for $roomId');
      }
      return (
        messages: const <ChatMessage>[],
        currentSeq: lastSeq,
        hasMore: false,
      );
    }
    try {
      final list = (data['messages'] as List<dynamic>? ?? const [])
          .map(
            (e) => ChatMessage.fromMessageRecord(
              Map<String, dynamic>.from(e as Map),
              uid,
            ),
          )
          .toList();
      return (
        messages: list,
        currentSeq: (data['current_seq'] as num?)?.toInt() ?? lastSeq,
        hasMore: data['has_more'] as bool? ?? false,
      );
    } catch (e) {
      talker.error('syncMessages parse failed', e);
      if (throwOnFailure) rethrow;
      return (
        messages: const <ChatMessage>[],
        currentSeq: lastSeq,
        hasMore: false,
      );
    }
  }

  // friend

  Future<({bool ok, String? errorCode})> addFriend(
    int uid,
    String password,
    int targetUid,
    String reqWord,
  ) async {
    final result = await secretPost(
      '/friend/add_friend',
      {'added': targetUid, 'req_word': reqWord},
      uid: uid,
      password: password,
    );
    final data = _parseJsonMap(result);
    final errorCode = data != null && data['error'] != null
        ? ApiError.fromResponse(data).code
        : null;
    return (ok: _parseBool(result), errorCode: errorCode);
  }

  Future<bool> dealFriendShip(
    int uid,
    String password,
    int dealtUid,
    String stat,
  ) async {
    final result = await secretPost(
      '/friend/deal_ship',
      {'dealt': dealtUid, 'stat': stat},
      uid: uid,
      password: password,
    );
    talker.info(
      'dealFriendShip: uid=$uid dealt=$dealtUid stat=$stat rawResult=$result parsed=${_parseBool(result)}',
    );
    return _parseBool(result);
  }

  /// 待处理的好友申请列表（含申请留言）
  Future<List<FriendRequestEntry>?> queryFriendRequests(
    int uid,
    String password,
  ) async {
    final result = await secretPost(
      '/friend/requests',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      return (jsonDecode(result) as List<dynamic>)
          .map(
            (e) => FriendRequestEntry.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } catch (e) {
      talker.error('queryFriendRequests parse failed', e);
      return null;
    }
  }

  /// 拉黑用户（会覆盖现有好友关系，破坏性）。
  Future<bool> blockUser(int uid, String password, int target) async {
    final result = await secretPost(
      '/friend/block',
      {'target': target},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 解除拉黑（幂等）。
  Future<bool> unblockUser(int uid, String password, int target) async {
    final result = await secretPost(
      '/friend/unblock',
      {'target': target},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 查询自己与目标的关系（含拉黑方向）
  Future<TfRelationship?> queryRelationship(
    int uid,
    String? password,
    int target,
  ) async {
    final result = await secretPost(
      '/friend/relationship',
      {'target': target},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final data = jsonDecode(result) as Map<String, dynamic>;
      if (data['success'] != true) return null;
      return TfRelationship.fromJson(data);
    } catch (e) {
      talker.error('queryRelationship parse failed', e);
      return null;
    }
  }

  /// 列出自己拉黑的用户
  Future<List<int>?> getBlockedUsers(int uid, String? password) async {
    var status = 0;
    final result = await secretPost(
      '/friend/blocked',
      {},
      uid: uid,
      password: password,
      // 传输层就失败时不会回调，status 保持 0。
      onStatus: (code) => status = code,
    );
    return decodeBlockedUsersResponse(status, result);
  }

  Future<List<int>?> getFriendList(int uid, String password) async {
    final result = await secretPost(
      '/friend/list',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final list = jsonDecode(result) as List<dynamic>;
      return list.map((e) => (e as num).toInt()).toList();
    } catch (e) {
      talker.error('getFriendList parse failed', e);
      return null;
    }
  }

  Future<Map<String, dynamic>?> sendMessage(
    int uid,
    String password, {
    required String recipient, // "U123" or "G456"
    required String content,
    String contentType = 'plain',
    String? clientMid,
    String? fileHash,
    int quote = -1,
    int forwarded = -1,
    int? durationMs,
  }) async {
    final result = await secretPost(
      '/message/send',
      {
        'recipient': recipient,
        'content': content,
        'content_type': contentType,
        'client_mid': clientMid,
        'file_hash': fileHash,
        'quote': quote,
        'forwarded': forwarded,
        'duration_ms': ?durationMs,
      },
      uid: uid,
      password: password,
    );
    _lastContentError = _readRestrictionError(result);
    try {
      final data = jsonDecode(result ?? '');
      if (data is Map<String, dynamic>) return data;
    } catch (_) {}
    return null;
  }

  /// 单条转发：把已发送的 `mid` 转发到 `recipient`。
  Future<Map<String, dynamic>?> forwardMessage(
    int uid,
    String password, {
    required String recipient,
    required int mid,
    String? clientMid,
  }) async {
    final result = await secretPost(
      '/message/forward',
      {
        'recipient': recipient,
        'mid': mid,
        'client_mid': clientMid,
      },
      uid: uid,
      password: password,
    );
    _lastContentError = _readRestrictionError(result);
    try {
      final data = jsonDecode(result ?? '');
      if (data is Map<String, dynamic>) return data;
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> redirectMessages(
    int uid,
    String password, {
    required String recipient,
    required List<int> mids,
    String? clientMid,
  }) async {
    final result = await secretPost(
      '/message/redirect',
      {
        'recipient': recipient,
        'mids': mids,
        'client_mid': clientMid,
      },
      uid: uid,
      password: password,
    );
    try {
      final data = jsonDecode(result ?? '');
      if (data is Map<String, dynamic>) return data;
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> recallMessage(
    int uid,
    String password,
    int mid,
  ) async {
    final result = await secretPost(
      '/message/recall',
      {'mid': mid},
      uid: uid,
      password: password,
    );
    final data = _parseJsonMap(result);
    if (data?['success'] != true || data?['message'] is! Map) return null;
    return Map<String, dynamic>.from(data!['message'] as Map);
  }

  /// 查看已撤回消息的原始记录（仅 root）。
  Future<Map<String, dynamic>?> getRecalledOriginal(
    int uid,
    String? password,
    int mid,
  ) async {
    final result = await secretPost(
      '/message/recalled_original',
      {'mid': mid},
      uid: uid,
      password: password,
    );
    final data = _parseJsonMap(result);
    if (data?['success'] != true || data?['message'] is! Map) return null;
    return Map<String, dynamic>.from(data!['message'] as Map);
  }

  Future<String> getFileUrl(String hash) async {
    final baseUrl = await getBaseUrl();
    return '$baseUrl/file/get_file/${Uri.encodeComponent(hash)}';
  }

  Future<String> getThumbnailUrl(String hash) async {
    final baseUrl = await getBaseUrl();
    return '$baseUrl/file/get_thumbnail/${Uri.encodeComponent(hash)}';
  }

  /// 从原图 URL 推导缩略图 URL（同一服务器的 /file/get_file/ 换成 /file/get_thumbnail/）
  static String? thumbnailUrlFromFileUrl(String fileUrl) {
    if (fileUrl.contains('/file/get_file/')) {
      return fileUrl.replaceFirst('/file/get_file/', '/file/get_thumbnail/');
    }
    return null;
  }

  Future<String> getStickerUrl(String hash) async {
    final baseUrl = await getBaseUrl();
    return '$baseUrl/sticker/get/${Uri.encodeComponent(hash)}';
  }

  Future<String> getTextFile(String url) async {
    final response = await _getRequest(url);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'Unable to load text file (${response.statusCode})',
        Uri.parse(url),
      );
    }
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  Future<Map<String, dynamic>> getStickerMarket({
    int offset = 0,
    int limit = 20,
    String query = '',
    String order = 'usage',
  }) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/sticker/market').replace(
      queryParameters: {
        'offset': '$offset',
        'limit': '$limit',
        'order': order,
        if (query.isNotEmpty) 'query': query,
      },
    );
    final response = await _getRequest(uri.toString());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to load sticker market');
    }
    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<StickerPack?> getStickerPack(String id) async {
    final baseUrl = await getBaseUrl();
    final response = await _getRequest(
      '$baseUrl/sticker/pack/${Uri.encodeComponent(id)}',
    );
    if (response.statusCode < 200 || response.statusCode >= 300) return null;
    return StickerPack.fromMap(
      Map<String, dynamic>.from(jsonDecode(response.body) as Map),
    );
  }

  Future<StickerItem?> lookupSticker(String identifier) async {
    final baseUrl = await getBaseUrl();
    final response = await _getRequest(
      '$baseUrl/sticker/lookup/${Uri.encodeComponent(identifier)}',
    );
    if (response.statusCode < 200 || response.statusCode >= 300) return null;
    return StickerItem.fromMap(
      Map<String, dynamic>.from(jsonDecode(response.body) as Map),
    );
  }

  Future<List<OwnedStickerPack>> getMyStickerPacks(
    int uid,
    String password,
  ) async {
    final raw = await secretPost(
      '/sticker/mine',
      {},
      uid: uid,
      password: password,
    );
    final decoded = jsonDecode(raw ?? '[]');
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map(
          (item) => OwnedStickerPack.fromMap(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<List<StickerPack>> getCreatedStickerPacks(
    int uid,
    String password,
  ) async {
    final raw = await secretPost(
      '/sticker/created',
      {},
      uid: uid,
      password: password,
    );
    final decoded = jsonDecode(raw ?? '{}');
    final list = decoded is Map ? decoded['items'] : null;
    return (list as List? ?? const [])
        .whereType<Map>()
        .map((item) => StickerPack.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Map<String, dynamic>?> createStickerPack(
    int uid,
    String password, {
    required String name,
    required String prefix,
    String description = '',
  }) async {
    return _parseJsonMap(
      await secretPost(
        '/sticker/pack/create',
        {'name': name, 'prefix': prefix, 'description': description},
        uid: uid,
        password: password,
      ),
    );
  }

  Future<Map<String, dynamic>?> createStickerItem(
    int uid,
    String password, {
    required String packId,
    required String slug,
    String? name,
    required String fileHash,
    int size = 0,
    int mode = 0,
  }) async {
    return _parseJsonMap(
      await secretPost(
        '/sticker/item/create',
        {
          'pack_id': packId,
          'slug': slug,
          'name': name,
          'file_hash': fileHash,
          'size': size,
          'mode': mode,
        },
        uid: uid,
        password: password,
      ),
    );
  }

  Future<bool> setStickerOwnership(
    int uid,
    String password,
    String packId,
    bool owned,
  ) async {
    final value = _parseJsonMap(
      await secretPost(
        '/sticker/ownership',
        {'pack_id': packId, 'owned': owned},
        uid: uid,
        password: password,
      ),
    );
    return value?['success'] == true;
  }

  Future<bool> reorderStickerOwnership(
    int uid,
    String password,
    List<String> packIds,
  ) async {
    final value = _parseJsonMap(
      await secretPost(
        '/sticker/ownership/reorder',
        {'pack_ids': packIds},
        uid: uid,
        password: password,
      ),
    );
    return value?['success'] == true;
  }

  Future<bool> updateStickerPack(
    int uid,
    String password,
    String packId, {
    String? name,
    String? prefix,
    String? description,
  }) async {
    final result = _parseJsonMap(
      await secretPost(
        '/sticker/pack/update',
        {
          'pack_id': packId,
          'name': ?name,
          'prefix': ?prefix,
          'description': ?description,
        },
        uid: uid,
        password: password,
      ),
    );
    return result?['success'] == true;
  }

  Future<bool> deleteStickerPack(
    int uid,
    String password,
    String packId,
  ) async {
    final result = _parseJsonMap(
      await secretPost(
        '/sticker/pack/delete',
        {'pack_id': packId},
        uid: uid,
        password: password,
      ),
    );
    return result?['success'] == true;
  }

  Future<bool> deleteStickerItem(
    int uid,
    String password,
    String packId,
    String stickerId,
  ) async {
    final result = _parseJsonMap(
      await secretPost(
        '/sticker/item/delete',
        {'pack_id': packId, 'sticker_id': stickerId},
        uid: uid,
        password: password,
      ),
    );
    return result?['success'] == true;
  }

  Future<bool> reorderStickerItems(
    int uid,
    String password,
    String packId,
    List<String> stickerIds,
  ) async {
    final result = _parseJsonMap(
      await secretPost(
        '/sticker/item/reorder',
        {'pack_id': packId, 'sticker_ids': stickerIds},
        uid: uid,
        password: password,
      ),
    );
    return result?['success'] == true;
  }

  /// 已拉取的文件元数据缓存
  final Map<String, FileAttachment> _fileMetadataCache = {};

  /// 无 blurhash 结果的拉取时间
  static const _fileMetadataMissTtl = Duration(minutes: 5);
  final Map<String, DateTime> _fileMetadataMissedAt = {};

  /// 拉取服务端文件数据
  Future<FileAttachment?> getFileMetadata(String hash) async {
    if (hash.isEmpty) return null;
    final cached = _fileMetadataCache[hash];
    if (cached != null) return cached;
    final missedAt = _fileMetadataMissedAt[hash];
    if (missedAt != null &&
        DateTime.now().difference(missedAt) < _fileMetadataMissTtl) {
      return null;
    }
    final metadata = await _fetchFileInfo(hash) ?? await _headFileMetadata(hash);
    if (metadata == null) return null;
    if (metadata.blurhash != null) {
      if (_fileMetadataCache.length >= 512) _fileMetadataCache.clear();
      _fileMetadataCache[hash] = metadata;
      _fileMetadataMissedAt.remove(hash);
    } else {
      if (_fileMetadataMissedAt.length >= 512) _fileMetadataMissedAt.clear();
      _fileMetadataMissedAt[hash] = DateTime.now();
    }
    return metadata;
  }

  Future<FileAttachment?> _fetchFileInfo(String hash) async {
    try {
      final baseUrl = await getBaseUrl();
      final response = await _getRequest(
        '$baseUrl/file/get_file_info/${Uri.encodeComponent(hash)}',
      );
      if (response.statusCode < 200 || response.statusCode >= 400) return null;
      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
      if (decoded is! Map || decoded.isEmpty) return null;
      return FileAttachment.fromMap({
        ...Map<String, dynamic>.from(decoded),
        'hash': hash,
      });
    } catch (e) {
      talker.warning('getFileInfo $hash failed', e);
      return null;
    }
  }

  Future<FileAttachment?> _headFileMetadata(String hash) async {
    try {
      final url = await getFileUrl(hash);
      final response = await _headRequest(url);
      if (response.statusCode < 200 || response.statusCode >= 400) return null;
      final disposition = response.headers['content-disposition'] ?? '';
      final encodedName = RegExp(
        r"filename\*=UTF-8''([^;]+)",
        caseSensitive: false,
      ).firstMatch(disposition)?.group(1);
      final plainName = RegExp(
        r'filename="?([^";]+)',
        caseSensitive: false,
      ).firstMatch(disposition)?.group(1);
      final fileName = encodedName == null
          ? plainName ?? hash
          : Uri.decodeComponent(encodedName);
      return FileAttachment(
        hash: hash,
        fileName: fileName,
        fileSize: int.tryParse(response.headers['content-length'] ?? ''),
        mimeType: response.headers['content-type']?.split(';').first.trim(),
      );
    } catch (e) {
      talker.warning('getFileMetadata $hash failed', e);
      return null;
    }
  }

  /// 拉取会话列表。失败（网络 / 解密 / 服务端错误）返回 null
  Future<List<TfChatListItem>?> queryChatList(int uid, String password) async {
    final result = await secretPost(
      '/chat/list',
      {},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final decoded = jsonDecode(result);
      if (decoded is Map<String, dynamic> && decoded.containsKey('error')) {
        talker.warning('queryChatList server error: ${decoded['error']}');
        return null;
      }
      final list = decoded as List<dynamic>;
      return list
          .map((e) => TfChatListItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      talker.error('queryChatList parse failed', e);
      return null;
    }
  }

  Future<bool> updateChatPreference(
    int uid,
    String password,
    String roomId, {
    bool? isPinned,
    int? notifyLevel,
    String? alias,
    String? description,
  }) async {
    final body = <String, dynamic>{'room_id': roomId};
    if (isPinned != null) body['is_pinned'] = isPinned;
    if (notifyLevel != null) body['notify_level'] = notifyLevel;
    if (alias != null) body['alias'] = alias;
    if (description != null) body['description'] = description;
    final result = await secretPost(
      '/chat/preferences/update',
      body,
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<List<ChatMessage>> queryMessageHistory(
    int uid,
    String password,
    int targetUid, {
    int? groupId,
    int beforeMid = 0,
    int afterMid = 0,
    int aroundMid = 0,
    int limit = 50,
  }) async {
    // 游标互斥（around > after > before）
    // - before：向旧翻
    // - after：向新翻
    // - around：以某条为中心
    final body = <String, dynamic>{
      'target_uid': targetUid,
      'before_mid': aroundMid > 0 || afterMid > 0 ? 0 : beforeMid,
      'after_mid': aroundMid > 0 ? 0 : afterMid,
      'around_mid': aroundMid,
      'limit': limit,
      // 声明事件轨道
      'capabilities': const ['event_stream_v1'],
    };
    if (groupId != null) body['group_id'] = groupId;

    final result = await secretPost(
      '/message/history',
      body,
      uid: uid,
      password: password,
    );
    if (result == null) return [];
    try {
      final decoded = jsonDecode(result);
      if (decoded is Map<String, dynamic> && decoded.containsKey('error')) {
        talker.warning(
          'queryMessageHistory server error: ${decoded['error']}',
        );
        return [];
      }
      final list = decoded as List<dynamic>;
      return list
          .map(
            (e) =>
                ChatMessage.fromMessageRecord(e as Map<String, dynamic>, uid),
          )
          .toList();
    } catch (e) {
      talker.error('queryMessageHistory parse failed', e);
      return [];
    }
  }

  /// 编辑自己发出的文本消息
  Future<ChatMessage?> editMessage(
    int uid,
    String password,
    int mid,
    String content,
  ) async {
    final result = await secretPost(
      '/message/edit',
      {'mid': mid, 'content': content},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final data = jsonDecode(result);
      if (data is! Map<String, dynamic>) return null;
      if (data['success'] != true || data['message'] == null) {
        talker.warning('editMessage server error: ${data['error']}');
        return null;
      }
      return ChatMessage.fromMessageRecord(
        Map<String, dynamic>.from(data['message'] as Map),
        uid,
      );
    } catch (error) {
      talker.error('editMessage parse failed', error);
      return null;
    }
  }

  /// 在单个会话内搜索历史消息
  Future<MessageSearchPage> searchMessages(
    int uid,
    String password,
    String keyword, {
    int targetUid = 0,
    int? groupId,
    int beforeMid = 0,
    int limit = 20,
  }) async {
    final body = <String, dynamic>{
      'keyword': keyword,
      'before_mid': beforeMid,
      'limit': limit,
    };
    if (groupId != null) {
      body['group_id'] = groupId;
    } else {
      body['target_uid'] = targetUid;
    }
    final result = await secretPost(
      '/message/search',
      body,
      uid: uid,
      password: password,
    );
    if (result == null) {
      throw StateError('searchMessages request failed');
    }
    final decoded = jsonDecode(result);
    if (decoded is! Map) return MessageSearchPage.empty;
    final map = Map<String, dynamic>.from(decoded);
    if (map['success'] == false || map['error'] != null) {
      throw ApiErrorException(ApiError.fromResponse(map));
    }
    final rawMessages = map['messages'];
    final messages = <ChatMessage>[];
    if (rawMessages is List) {
      for (final raw in rawMessages.whereType<Map>()) {
        final record = Map<String, dynamic>.from(raw);
        try {
          var message = ChatMessage.fromMessageRecord(record, uid);
          final senderName = record['sender_name'] as String?;
          if (senderName != null &&
              senderName.isNotEmpty &&
              message.senderName == null) {
            message = message.copyWith(senderName: senderName);
          }
          messages.add(message);
        } catch (e) {
          talker.warning('searchMessages: skip malformed record', e);
        }
      }
    }
    return MessageSearchPage(
      messages: messages,
      hasMore: map['has_more'] == true,
    );
  }

  // --- group management ---
  Future<List<Map<String, dynamic>>> infoGroup(int groupid) async {
    final baseUrl = await getBaseUrl();
    final encoded = Uri.encodeComponent(groupid.toString());
    final uri = Uri.parse('$baseUrl/group/group_info/$encoded');
    final response = await _getRequest(uri.toString());

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Group search failed');
    }

    final group = decodeGroupSummary(jsonDecode(response.body));
    return group == null ? [] : [group];
  }

  Future<List<Map<String, dynamic>>> searchGroup(String groupname) async {
    final baseUrl = await getBaseUrl();
    final encoded = Uri.encodeComponent(groupname);
    final uri = Uri.parse('$baseUrl/group/groupname_search/$encoded');
    final response = await _getRequest(uri.toString());

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Group search failed');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) return [];
    return [
      for (final item in decoded)
        if (decodeGroupSummary(item) case final group?) group,
    ];
  }

  /// 群组预览（secret）
  Future<TfGroupPreview?> previewGroup(
    int uid,
    String password,
    int gid,
  ) async {
    final result = await secretPost(
      '/group/preview',
      {'gid': gid},
      uid: uid,
      password: password,
    );
    final data = _parseJsonMap(result);
    if (data == null) return null;
    return TfGroupPreview.fromJson(data);
  }

  /// 按用户名搜索用户
  Future<List<UserSearchEntry>> searchUsers(
    int uid,
    String password,
    String keyword, {
    int limit = 20,
  }) async {
    final result = await secretPost(
      '/user/search',
      {'keyword': keyword, 'limit': limit},
      uid: uid,
      password: password,
    );
    if (result == null) {
      throw StateError('searchUsers request failed');
    }
    final decoded = jsonDecode(result);
    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((e) => UserSearchEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    if (decoded is Map) {
      throw ApiErrorException(
        ApiError.fromResponse(Map<String, dynamic>.from(decoded)),
      );
    }
    return [];
  }

  /// 按群名搜索群组（secret，分页）。仅返回公开字段。
  Future<GroupSearchPage> searchGroups(
    int uid,
    String password,
    String keyword, {
    int limit = 20,
    int offset = 0,
  }) async {
    final result = await secretPost(
      '/group/search',
      {'keyword': keyword, 'limit': limit, 'offset': offset},
      uid: uid,
      password: password,
    );
    if (result == null) {
      throw StateError('searchGroups request failed');
    }
    final decoded = jsonDecode(result);
    if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);
      if (map['success'] == false || map['error'] != null) {
        throw ApiErrorException(ApiError.fromResponse(map));
      }
      return GroupSearchPage.fromJson(map);
    }
    return const GroupSearchPage(groups: [], hasMore: false);
  }

  Future<int?> createGroup(
    int uid,
    String password, {
    required String groupname,
    String introduction = '',
    String enterHint = '',
    String joinPolicy = TfJoinPolicy.approval,
    bool searchable = true,
  }) async {
    final result = await secretPost(
      '/group/create_group',
      {
        'groupname': groupname,
        'introduction': introduction,
        'enter_hint': enterHint,
        'join_policy': joinPolicy,
        'searchable': searchable,
      },
      uid: uid,
      password: password,
    );
    final data = _parseJsonMap(result);
    return (data?['gid'] as num?)?.toInt();
  }

  Future<Map<String, dynamic>?> getGroupSettings(
    int uid,
    String password,
    int gid,
  ) async {
    final result = await secretPost(
      '/group/settings',
      {'gid': gid},
      uid: uid,
      password: password,
    );
    return _parseJsonMap(result);
  }

  Future<bool> updateGroupSettings(
    int uid,
    String password,
    int gid,
    Map<String, dynamic> updates,
  ) async {
    final body = <String, dynamic>{'gid': gid};
    body.addAll(updates);
    final result = await secretPost(
      '/group/update_settings',
      body,
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<Map<String, dynamic>?> getGroupMembers(
    int uid,
    String password,
    int gid,
  ) async {
    final result = await secretPost(
      '/group/members',
      {'gid': gid},
      uid: uid,
      password: password,
    );
    return _parseJsonMap(result);
  }

  Future<bool> setGroupNickname(
    int uid,
    String password,
    int gid,
    String nickname, {
    int? targetUid,
  }) async {
    final body = <String, dynamic>{'gid': gid, 'nickname': nickname};
    if (targetUid != null) body['target_uid'] = targetUid;
    final result = await secretPost(
      '/group/set_nickname',
      body,
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> transferGroupOwner(
    int uid,
    String password,
    int gid,
    int newOwner,
  ) async {
    final result = await secretPost(
      '/group/transfer_owner',
      {'gid': gid, 'new_owner': newOwner},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> setGroupAdmin(
    int uid,
    String password,
    int gid,
    int targetUid,
    bool isAdmin,
  ) async {
    final endpoint = isAdmin ? '/group/add_admin' : '/group/remove_admin';
    final key = isAdmin ? 'added' : 'removed';
    final result = await secretPost(
      endpoint,
      {'gid': gid, key: targetUid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> removeGroupMember(
    int uid,
    String password,
    int gid,
    int targetUid,
  ) async {
    final result = await secretPost(
      '/group/remove_member',
      {'gid': gid, 'removed': targetUid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> leaveGroup(int uid, String password, int gid) async {
    final result = await secretPost(
      '/group/leave',
      {'gid': gid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 解散群聊（仅群主）。服务端会清理群头像并通知全体成员。
  Future<bool> deleteGroup(int uid, String password, int gid) async {
    final result = await secretPost(
      '/group/delete_group',
      {'gid': gid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> pinMessage(int uid, String password, int gid, int mid) async {
    final result = await secretPost(
      '/group/pin_message',
      {'gid': gid, 'mid': mid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> unpinMessage(
    int uid,
    String password,
    int gid,
    int pinId,
  ) async {
    final result = await secretPost(
      '/group/unpin_message',
      {'gid': gid, 'pin_id': pinId},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<List<PinnedMessage>> getPinnedMessages(
    int uid,
    String password,
    int gid,
  ) async {
    final result = await secretPost(
      '/group/pinned_messages',
      {'gid': gid},
      uid: uid,
      password: password,
    );
    if (result == null) return <PinnedMessage>[];
    try {
      final list = jsonDecode(result) as List<dynamic>;
      return list
          .map((e) => PinnedMessage.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      talker.error('getPinnedMessages parse failed', e);
      return <PinnedMessage>[];
    }
  }

  Future<bool> addEssence(int uid, String password, int gid, int mid) async {
    final result = await secretPost(
      "/group/add_essence",
      {"gid": gid, "mid": mid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> removeEssence(int uid, String password, int gid, int mid) async {
    final result = await secretPost(
      "/group/remove_essence",
      {"gid": gid, "mid": mid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<EssenceResult?> queryEssence(int uid, String password, int gid) async {
    final result = await secretPost(
      "group/query_essence",
      {"gid": gid},
      uid: uid,
      password: password,
    );
    if (result == null) return null;
    try {
      final map = jsonDecode(result) as Map<String, dynamic>;
      final list = map["essence"] as List<dynamic>;
      final mids = list.map((e) => (e as num).toInt()).toList();
      final essenceEnabled = map["essence_enabled"] as bool? ?? true;
      final messages = <ChatMessage>[];
      final rawMessages = map["messages"];
      if (rawMessages is List) {
        for (final raw in rawMessages) {
          if (raw is! Map) continue;
          final record = Map<String, dynamic>.from(raw);
          var message = ChatMessage.fromMessageRecord(record, uid);
          final senderName = record["sender_name"] as String?;
          if (senderName != null && senderName.trim().isNotEmpty) {
            message = message.copyWith(senderName: senderName);
          }
          messages.add(message);
        }
      }
      return EssenceResult(
        mids: mids,
        essenceEnabled: essenceEnabled,
        messages: messages,
      );
    } catch (e) {
      talker.error("queryEssence failed", e);
      return null;
    }
  }

  Future<Map<String, dynamic>?> joinGroup(
    int uid,
    String password,
    int gid, {
    String? message,
  }) async {
    final result = await secretPost(
      '/group/join',
      {
        'gid': gid,
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
      uid: uid,
      password: password,
    );
    return _parseJsonMap(result);
  }

  Future<Map<String, dynamic>?> inviteToGroup(
    int uid,
    String password,
    int gid,
    int invitedUid, {
    String? message,
  }) async {
    final result = await secretPost(
      '/group/invite',
      {
        'gid': gid,
        'invited_uid': invitedUid,
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
      uid: uid,
      password: password,
    );
    return _parseJsonMap(result);
  }

  Future<List<Map<String, dynamic>>> getJoinRequests(
    int uid,
    String password,
    int gid,
  ) async {
    final result = await secretPost(
      '/group/join_requests',
      {'gid': gid},
      uid: uid,
      password: password,
    );
    if (result == null) return [];
    try {
      return (jsonDecode(result) as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<GroupJoinRequestOutcome> handleJoinRequest(
    int uid,
    String password,
    int rid,
    bool approved,
  ) async {
    final result = await secretPost(
      '/group/handle_join_request',
      {'rid': rid, 'approved': approved},
      uid: uid,
      password: password,
    );
    if (result == null) return GroupJoinRequestOutcome.failed;
    final settled = approved
        ? GroupJoinRequestOutcome.approved
        : GroupJoinRequestOutcome.rejected;
    try {
      final decoded = jsonDecode(result);
      if (decoded is Map<String, dynamic>) {
        if (decoded['success'] == true) {
          final status = decoded['status']?.toString();
          if (status == 'approved') return GroupJoinRequestOutcome.approved;
          if (status == 'rejected') return GroupJoinRequestOutcome.rejected;
          return settled;
        }
        final error = decoded['error']?.toString();
        if (error == 'GROUP_JOIN_REQUEST_ALREADY_HANDLED' ||
            error == 'already_handled') {
          return GroupJoinRequestOutcome.alreadyHandled;
        }
        if (error == 'RESOURCE_NOT_FOUND' || error == 'not_found') {
          return GroupJoinRequestOutcome.expired;
        }
        if (error == 'PERMISSION_DENIED' || error == 'forbidden') {
          return GroupJoinRequestOutcome.forbidden;
        }
        return GroupJoinRequestOutcome.failed;
      }
    } catch (_) {
      // 旧服务端
    }
    if (_parseBool(result)) return settled;
    return GroupJoinRequestOutcome.failed;
  }

  // --- account management (admin) ---

  Future<bool> manageCreateUser(
    int uid,
    String password, {
    required String username,
    required String targetPassword,
    String role = 'user',
    String? email,
    String? sign,
    String? introduction,
  }) async {
    final result = await secretPost(
      '/auth/manage/create',
      {
        'username': username,
        'target_password': targetPassword,
        'new_auth': role,
        if (email != null && email.isNotEmpty) 'email': email,
        if (sign != null && sign.isNotEmpty) 'sign': sign,
        if (introduction != null && introduction.isNotEmpty)
          'introduction': introduction,
      },
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<UserManageResult?> manageListUsers(
    int uid,
    String password, {
    int offset = 0,
    int limit = 50,
    String? query,
  }) async {
    final baseUrl = await getBaseUrl();
    final keyword = (query ?? '').trim();
    final result = await secretPost(
      '/auth/manage/list',
      {
        'offset': offset,
        'limit': limit,
        if (keyword.isNotEmpty) 'query': keyword,
      },
      uid: uid,
      password: password,
    );

    if (result == null) return null;

    try {
      final data = _parseJsonMap(result);
      if (data == null) return null;

      final usersRaw = data['users'] as List<dynamic>?;
      if (usersRaw == null) return null;

      final users = usersRaw.map((u) {
        final userJson = Map<String, dynamic>.from(u as Map);
        final userUid = userJson['uid'].toString();
        return UserProfile.fromServerJson(
          userJson,
          '$baseUrl/avatar/get_avatar/user/$userUid',
        );
      }).toList();

      return UserManageResult(
        users: users,
        offset: (data['offset'] as num?)?.toInt() ?? offset,
        limit: (data['limit'] as num?)?.toInt() ?? limit,
        total: (data['total'] as num?)?.toInt() ?? users.length,
        hasMore: data['has_more'] == true,
      );
    } catch (e) {
      talker.error('manageListUsers parse failed', e);
      return null;
    }
  }

  Future<bool> manageChangeAuth(
    int uid,
    String password,
    int targetUid,
    String newAuth,
  ) async {
    final result = await secretPost(
      '/auth/change_auth',
      {'change_uid': targetUid, 'new_auth': newAuth},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> manageBanUser(int uid, String password, int targetUid) async {
    final result = await secretPost(
      '/auth/manage/ban',
      {'change_uid': targetUid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 解封：撤销目标账号的完全封禁处罚（与 [manageBanUser] 对称）。
  ///
  /// 不能用 `manageChangeAuth(..., 'user')` 代替：那只改 users.stat 镜像，
  /// 处罚记录仍在，用户表现为"解封了但登不上"。
  Future<bool> manageUnbanUser(int uid, String password, int targetUid) async {
    final result = await secretPost(
      '/auth/manage/unban',
      {'change_uid': targetUid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  Future<bool> manageDeleteUser(int uid, String password, int targetUid) async {
    final result = await secretPost(
      '/auth/manage/delete',
      {'change_uid': targetUid},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 修改目标用户资料（仅管理员）。
  ///
  /// 只提交非 null 的字段；`newAuth` 为 null 时不改变权限状态。
  Future<bool> manageUpdateUser(
    int uid,
    String password,
    int targetUid, {
    String? newAuth,
    String? username,
    String? targetPassword,
    String? email,
    String? sign,
    String? introduction,
  }) async {
    final result = await secretPost(
      '/auth/manage/update',
      {
        'change_uid': targetUid,
        'new_auth': ?newAuth,
        'username': ?username,
        'target_password': ?targetPassword,
        'email': ?email,
        'sign': ?sign,
        'introduction': ?introduction,
      },
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  // --- file management ---

  Future<Map<String, dynamic>?> uploadFile(
    int uid,
    String password,
    String fileName,
    String fileBase64,
  ) async {
    final result = await secretPost(
      '/file/upload_file',
      {'filename': fileName, 'file_b64': fileBase64},
      uid: uid,
      password: password,
    );

    final data = _parseJsonMap(result);
    if (data == null) return null;

    final success = data['success'];
    if (success is bool && !success) return null;

    return data;
  }

  /// 秒传预检：查询服务端是否已存在内容相同（SHA256）且仍可用的文件。
  ///
  /// 命中时服务端直接登记当前用户的所有权并返回 `file_hash`，`instant` 为 true；
  /// 未命中时 `instant` 为 false，调用方照常走真实上传。鉴权/配额失败或网络异常
  /// 返回 null，同样表示“跳过预检、走真实上传”。
  Future<Map<String, dynamic>?> instantUpload(
    int uid,
    String password,
    String fileName,
    String fileHash,
  ) async {
    final result = await secretPost(
      '/file/instant_upload',
      {'filename': fileName, 'file_hash': fileHash},
      uid: uid,
      password: password,
    );
    final data = _parseJsonMap(result);
    if (data == null) return null;
    final success = data['success'];
    if (success is bool && !success) return null;
    return data;
  }

  /// 上传单个分块到服务端分块上传 API。
  ///
  /// 首次调用（`fileId == null`）时服务端会返回 `file_id` 作为会话 ID，
  /// 后续分块必须携带该 ID。最后一个分块会返回 `file_hash` 及文件元数据。
  ///
  /// [onProgress] 为当前分块加密后字节的发送进度（0 ~ total）。
  Future<Map<String, dynamic>?> uploadChunk({
    required int uid,
    required String password,
    required String fileName,
    required int chunkIndex,
    required int chunkTotal,
    required String chunkData,
    String? fileId,
    String? expectedHash,
    void Function(int sent, int total)? onProgress,
  }) async {
    final body = <String, dynamic>{
      'filename': fileName,
      'chunk_index': chunkIndex,
      'chunk_total': chunkTotal,
      'chunk_data': chunkData,
      if (fileId != null) 'file_id': fileId,
      if (expectedHash != null) 'expected_hash': expectedHash,
    };

    Future<Map<String, dynamic>?> sendChunk() async {
      final preparedRequest = await _prepareSecretPostRequest(
        '/file/chunked_upload',
        body,
        uid: uid,
        password: password,
      );
      final response = await _dioClient().post<String>(
        preparedRequest.requestUrl,
        data: preparedRequest.requestBody,
        options: Options(
          headers: {'Content-Type': 'application/json'},
          responseType: ResponseType.plain,
          validateStatus: (status) => status != null && status < 600,
        ),
        onSendProgress: onProgress,
      );
      ServerConnectionStatusService.instance.reportReachable();
      if (response.data == null) return null;
      final plain = await _decryptSecretResponse(response.data!, preparedRequest.aesKey);
      return _parseJsonMap(plain);
    }

    try {
      final tokenAtRequest = _authToken;
      final data = await sendChunk();
      if (data != null) {
        final error = ApiError.fromResponse(data);
        if (error.isSessionEnded &&
            await _retryExpiredToken(tokenAtRequest, error.code)) {
          return await sendChunk();
        }
      }
      return data;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        _handleConnectivityFailure();
      }
      talker.error('uploadChunk failed', e);
      return null;
    } on FormatException catch (e) {
      talker.warning('Invalid response to uploadChunk', e);
      return null;
    }
  }

  Future<Map<String, dynamic>?> uploadSticker(
    int uid,
    String password,
    String fileName,
    String fileBase64,
  ) async {
    final result = await secretPost(
      '/sticker/upload',
      {'filename': fileName, 'file_b64': fileBase64},
      uid: uid,
      password: password,
    );

    final data = _parseJsonMap(result);
    if (data == null) return null;

    final success = data['success'];
    if (success is bool && !success) return null;

    return data;
  }

  Future<List<Map<String, dynamic>>> getUserFiles(
    int uid,
    String password,
  ) async {
    final result = await secretPost(
      '/file/get_user_files',
      {},
      uid: uid,
      password: password,
    );

    if (result == null) return [];

    try {
      final data = jsonDecode(result);
      if (data is List) {
        return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } catch (e) {
      talker.error('getUserFiles parse failed', e);
      return [];
    }
  }

  Future<Map<String, dynamic>?> getStorageInfo(int uid, String password) async {
    final result = await secretPost(
      '/file/get_storage_info',
      {},
      uid: uid,
      password: password,
    );

    final data = _parseJsonMap(result);
    return data;
  }

  Future<bool> deleteFile(int uid, String password, String hash) async {
    final result = await secretPost(
      '/file/delete_file',
      {'hash': hash},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 释放当前用户对文件的引用（不会立即删除 blob，仅递减引用计数）。
  Future<bool> dereferenceFile(int uid, String password, String hash) async {
    final result = await secretPost(
      '/file/dereference_file',
      {'hash': hash},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }

  /// 接手被上传者删除、但仍被消息引用的文件
  Future<Map<String, dynamic>?> adoptFile(
    int uid,
    String password,
    String hash, {
    String? fileName,
  }) async {
    final body = <String, dynamic>{'hash': hash};
    if (fileName != null && fileName.isNotEmpty) body['file_name'] = fileName;

    final result = await secretPost(
      '/file/adopt_file',
      body,
      uid: uid,
      password: password,
    );
    return _parseJsonMap(result);
  }

  Future<List<Map<String, dynamic>>> adminGetAllFiles(
    int uid,
    String password, {
    int? targetUid,
  }) async {
    final body = <String, dynamic>{};
    if (targetUid != null) body['target_uid'] = targetUid;

    final result = await secretPost(
      '/file/admin_get_all_files',
      body,
      uid: uid,
      password: password,
    );

    if (result == null) return [];

    try {
      final data = jsonDecode(result);
      if (data is List) {
        return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } catch (e) {
      talker.error('adminGetAllFiles parse failed', e);
      return [];
    }
  }

  /// 管理员查看单个文件的上传者与引用明细
  Future<Map<String, dynamic>?> adminGetFileDetails(
    int uid,
    String password,
    String hash,
  ) async {
    final result = await secretPost(
      '/file/admin_get_file_details',
      {'hash': hash},
      uid: uid,
      password: password,
    );
    return _parseJsonMap(result);
  }

  Future<bool> adminForceDeleteFile(
    int uid,
    String password,
    String hash,
  ) async {
    final result = await secretPost(
      '/file/admin_force_delete_file',
      {'hash': hash},
      uid: uid,
      password: password,
    );
    return _parseBool(result);
  }
}
