import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:touchfish_client/models/chat_model.dart';
import 'package:touchfish_client/models/settings_service.dart';
import 'package:touchfish_client/services/chat_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SettingsService.instance.init();
  });

  setUp(() async {
    await ChatDataService.instance.reset();
  });

  ChatRoom room(String id, {int? serverLastSeq}) => ChatRoom(
    id: id,
    name: id,
    type: id.startsWith('G') ? ChatType.group : ChatType.direct,
    serverLastSeq: serverLastSeq,
  );

  List<String> lagging({
    required List<ChatRoom> rooms,
    Map<String, int> cursors = const {},
    Set<String> rejected = const {},
  }) => ChatDataService.collectLaggingRooms(
    rooms: rooms,
    isFullSync: (roomId) => !rejected.contains(roomId),
    cursorOf: (roomId) => cursors[roomId],
  );

  test('only lagging rooms are detected', () {
    final rooms = [
      room('U1', serverLastSeq: 10), // 落后
      room('U2', serverLastSeq: 10), // 相等
      room('U3', serverLastSeq: 10), // 超前
      room('U4', serverLastSeq: 10), // 游标未知
      room('U5'), // 服务端序号未知
      room('U6', serverLastSeq: 0), // 服务端序号为 0
      room('G7', serverLastSeq: 4), // 群聊同样规则
    ];
    final result = lagging(
      rooms: rooms,
      cursors: {'U1': 7, 'U2': 10, 'U3': 12, 'U5': 3, 'G7': 1},
    );

    expect(result, ['U1', 'G7']);
  });

  test('rooms not fully synced are skipped during patrol', () {
    final rooms = [room('U1', serverLastSeq: 10)];
    final result = lagging(
      rooms: rooms,
      cursors: {'U1': 2},
      rejected: {'U1'},
    );

    expect(result, isEmpty);
  });

  test('patrol returns immediately when not logged in, without sending requests or throwing exceptions', () async {
    await ChatDataService.instance.patrolSync();
  });
}
