import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/services/playback_coordinator.dart';

void main() {
  tearDown(() {
    PlaybackCoordinator.instance.release(PlaybackCoordinator.instance);
  });

  test('claiming playback pauses the previous owner', () async {
    final first = Object();
    final second = Object();
    var firstPaused = 0;

    PlaybackCoordinator.instance.claim(first, () async => firstPaused++);
    await PlaybackCoordinator.instance.pauseCurrent();
    expect(firstPaused, 1);

    PlaybackCoordinator.instance.claim(second, () async {});
    // 第二次 claim 会 pause 前一个
    await Future<void>.delayed(Duration.zero);
    expect(firstPaused, 2);
  });

  test('pauseCurrent does not steal ownership', () async {
    final owner = Object();
    var paused = 0;
    PlaybackCoordinator.instance.claim(owner, () async => paused++);

    await PlaybackCoordinator.instance.pauseCurrent();
    await PlaybackCoordinator.instance.pauseCurrent();
    expect(paused, 2);

    // 所有权仍在 owner
    PlaybackCoordinator.instance.release(Object());
    await PlaybackCoordinator.instance.pauseCurrent();
    expect(paused, 3);
  });

  test('released owner is no longer paused', () async {
    final owner = Object();
    var paused = 0;
    PlaybackCoordinator.instance.claim(owner, () async => paused++);
    PlaybackCoordinator.instance.release(owner);

    await PlaybackCoordinator.instance.pauseCurrent();
    expect(paused, 0);
  });
}
