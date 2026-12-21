import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/tf_api_client.dart';
import '../utils/talker.dart';

/// 服务器功能开关的全局只读
class FeatureFlags extends ChangeNotifier {
  static FeatureFlags? _instance;

  static FeatureFlags get instance {
    _instance ??= FeatureFlags._();
    return _instance!;
  }

  FeatureFlags._();

  static const String _prefsKey = 'cached_feature_flags';

  TfFeatureFlags _flags = const TfFeatureFlags();
  bool _initialized = false;

  TfFeatureFlags get flags => _flags;

  /// 任意开关
  bool isEnabled(String key) => _flags.isEnabled(key);

  bool get privateChat => _flags.privateChat;
  bool get groupChat => _flags.groupChat;
  bool get groupCreate => _flags.groupCreate;
  bool get groupJoin => _flags.groupJoin;
  bool get groupManage => _flags.groupManage;
  bool get friendRequest => _flags.friendRequest;
  bool get friendBlock => _flags.friendBlock;
  bool get readReceipt => _flags.readReceipt;
  bool get editMessage => _flags.editMessage;
  bool get recallMessage => _flags.recallMessage;
  bool get forward => _flags.forward;
  bool get forum => _flags.forum;
  bool get forumCreate => _flags.forumCreate;
  bool get forumPost => _flags.forumPost;
  bool get forumComment => _flags.forumComment;
  bool get forumModerate => _flags.forumModerate;
  bool get sticker => _flags.sticker;
  bool get stickerCreate => _flags.stickerCreate;
  bool get stickerUpload => _flags.stickerUpload;
  bool get announcement => _flags.announcement;
  bool get ticketReport => _flags.ticketReport;
  bool get ticketConsult => _flags.ticketConsult;
  bool get ticketAppeal => _flags.ticketAppeal;
  bool get filesUpload => _flags.filesUpload;
  bool get filesAvatar => _flags.filesAvatar;
  bool get searchMessage => _flags.searchMessage;
  bool get searchUser => _flags.searchUser;
  bool get searchGroup => _flags.searchGroup;
  bool get presence => _flags.presence;

  /// 从 SharedPreferences 读取上次缓存（首次进入 app 时调用一次）。
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          _flags = TfFeatureFlags.fromJson(
            Map<String, dynamic>.from(decoded),
          );
          notifyListeners();
        }
      }
    } catch (e) {
      talker.error('FeatureFlags: load cache failed', e);
    }
  }

  /// 用服务端下发的最新开关覆盖本地并持久化。值未变化时不通知。
  Future<void> apply(TfFeatureFlags next) async {
    if (_flags.sameAs(next)) return;
    _flags = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(next.toJson()));
    } catch (e) {
      talker.error('FeatureFlags: persist failed', e);
    }
  }

  /// 仅供测试：重置为默认并清除缓存状态。
  @visibleForTesting
  void resetForTest() {
    _flags = const TfFeatureFlags();
    _initialized = false;
  }
}
