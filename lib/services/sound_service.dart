import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:media_kit/media_kit.dart';

import '../models/settings_service.dart';
import '../utils/talker.dart';
import 'playback_coordinator.dart';

/// 应用音效种类
enum AppSound {
  /// 新消息。
  message('assets/audio/messages.wav'),

  /// 一般通知
  notification('assets/audio/notification.wav'),

  /// 强提醒
  alert('assets/audio/alert.wav'),

  /// 来电铃声
  callInvite('assets/audio/call_invited.wav');

  const AppSound(this.asset);

  final String asset;

  String get uri => 'asset:///$asset';
}

/// 应用音效统一入口
class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  Player? _sfx;
  Player? _ring;
  String? _sfxUri;
  bool _ringing = false;

  /// media_kit 初始化
  bool _unavailable = false;

  /// 当前向系统声明过的音频会话用途
  _AudioSessionMode _sessionMode = _AudioSessionMode.none;

  /// 平台是否提供音频会话
  bool _sessionSupported = true;

  /// 是否正在通话中
  bool _callActive = false;

  /// 铃声在 [PlaybackCoordinator] 身份
  final Object _ringOwner = Object();

  /// 设置项：消息/通知/提示音总开关
  static const String notificationSoundKey = 'notificationSound';

  /// 设置项：来电铃声开关
  static const String callRingtoneKey = 'callRingtone';

  bool isEnabled(AppSound sound) {
    final settings = SettingsService.instance;
    return switch (sound) {
      AppSound.callInvite => settings.getValue<bool>(callRingtoneKey, true),
      _ => settings.getValue<bool>(notificationSoundKey, true),
    };
  }

  /// 通话开始/结束：通话期间不放提示音，并音频焦点 WebRTC
  void setCallActive(bool active) {
    if (_callActive == active) return;
    _callActive = active;
    if (active) {
      unawaited(stopCallRingtone());
      unawaited(PlaybackCoordinator.instance.pauseCurrent());
    }
  }

  /// 向系统声明本次播放的用途
  Future<void> _enterSession(_AudioSessionMode mode) async {
    if (kIsWeb || _unavailable || !_sessionSupported) return;
    if (_sessionMode == mode) return;
    try {
      final session = await AudioSession.instance;
      await session.configure(_configFor(mode));
      await session.setActive(true);
      _sessionMode = mode;
    } catch (error, stackTrace) {
      if (error is MissingPluginException || error is UnimplementedError) {
        // 桌面端没有音频焦点 API
        _sessionSupported = false;
      }
      talker.debug('Failed to configure the audio session: $error');
      talker.debug('$stackTrace');
    }
  }

  /// 让出音频焦点
  Future<void> _leaveSession() async {
    if (kIsWeb || _sessionMode == _AudioSessionMode.none) return;
    _sessionMode = _AudioSessionMode.none;
    try {
      final session = await AudioSession.instance;
      // 复位成本应用的默认用途再失活
      await session.configure(_configFor(_AudioSessionMode.sfx));
      await session.setActive(false);
    } catch (error) {
      talker.debug('Failed to release the audio session: $error');
    }
  }

  AudioSessionConfiguration _configFor(_AudioSessionMode mode) {
    if (mode == _AudioSessionMode.ringtone) {
      return const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.duckOthers,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.sonification,
          usage: AndroidAudioUsage.notificationRingtone,
        ),
        androidAudioFocusGainType:
            AndroidAudioFocusGainType.gainTransientExclusive,
      );
    }
    return const AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.ambient,
      avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
      androidAudioAttributes: AndroidAudioAttributes(
        contentType: AndroidAudioContentType.sonification,
        usage: AndroidAudioUsage.notification,
      ),
      androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
      androidWillPauseWhenDucked: false,
    );
  }

  /// 播放一次提示音（不阻塞调用方）
  void play(AppSound sound) {
    if (!isEnabled(sound)) return;
    unawaited(_playOnce(sound));
  }

  Future<void> _playOnce(AppSound sound) async {
    // 通话中不播提示音
    if (_unavailable || _callActive) return;
    unawaited(_enterSession(_AudioSessionMode.sfx));
    try {
      final player = _sfx ??= Player();
      await player.setVolume(0.8);
      if (_sfxUri != sound.uri) {
        await player.open(Media(sound.uri));
        _sfxUri = sound.uri;
      }
      // 同一个音效连续触发时重新起播
      await player.seek(Duration.zero);
      await player.play();
    } catch (error, stackTrace) {
      // 没有多媒体后端
      _noteFailure(error);
      talker.debug('Failed to play $sound: $error');
      talker.debug('$stackTrace');
    }
  }

  /// 开始循环播来电铃声
  Future<void> startCallRingtone() async {
    if (_ringing || _unavailable || !isEnabled(AppSound.callInvite)) return;
    _ringing = true;
    // 先抢到焦点
    await _enterSession(_AudioSessionMode.ringtone);
    // 应用内
    PlaybackCoordinator.instance.claim(_ringOwner, _pauseRingtone);
    try {
      final player = _ring ??= Player();
      await player.setVolume(0.75);
      await player.setPlaylistMode(PlaylistMode.single);
      await player.open(Media(AppSound.callInvite.uri), play: true);
    } catch (error, stackTrace) {
      _ringing = false;
      PlaybackCoordinator.instance.release(_ringOwner);
      _noteFailure(error);
      talker.debug('Failed to start the call ringtone: $error');
      talker.debug('$stackTrace');
    }
  }

  Future<void> _pauseRingtone() async {
    try {
      await _ring?.pause();
    } catch (error) {
      talker.debug('Failed to pause the call ringtone: $error');
    }
  }

  /// 停止来电铃声
  Future<void> stopCallRingtone() async {
    if (!_ringing) {
      // 确认焦点已经归还
      await _leaveSession();
      return;
    }
    _ringing = false;
    // 先交还播放所有权
    PlaybackCoordinator.instance.release(_ringOwner);
    try {
      final player = _ring;
      if (player != null) {
        await player.stop();
        await player.setPlaylistMode(PlaylistMode.none);
      }
    } catch (error) {
      talker.debug('Failed to stop the call ringtone: $error');
    }
    await _leaveSession();
  }

  /// 预热提示音
  void warmUp() {
    if (_unavailable) return;
    try {
      _sfx ??= Player();
    } catch (error) {
      _noteFailure(error);
      talker.debug('Failed to warm up the sound player: $error');
    }
  }

  void _noteFailure(Object error) {
    if (error.toString().contains('MediaKit.ensureInitialized')) {
      _unavailable = true;
    }
  }

  @visibleForTesting
  void resetAvailabilityForTesting() {
    _unavailable = false;
  }
}

/// 向系统声明的音频用途。
enum _AudioSessionMode { none, sfx, ringtone }
