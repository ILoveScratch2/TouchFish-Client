import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/models/chat_model.dart';
import 'package:touchfish_client/services/chat_data_service.dart';
import 'package:touchfish_client/widgets/forward_target_list.dart';

void main() {
  final data = ChatDataService.instance;

  setUp(() {
    data.rooms.clear();
    data.contacts.clear();
  });

  tearDown(() {
    data.rooms.clear();
    data.contacts.clear();
  });

  test('forward targets follow current chat order (pinned then recent)', () {
    data.contacts.addAll([
      Contact(id: 'U1', name: 'Alice', avatar: 'https://x/a.png'),
      Contact(id: 'U2', name: 'Bob'),
      Contact(id: 'U3', name: 'Carol', avatar: 'https://x/c.png'),
    ]);
    data.rooms.addAll([
      ChatRoom(
        id: 'U2',
        name: 'Bob',
        type: ChatType.direct,
        lastMessageTime: DateTime(2026, 12, 20, 10),
        lastMessageMid: 30,
      ),
      ChatRoom(
        id: 'U1',
        name: 'Alice',
        type: ChatType.direct,
        avatar: 'https://x/a.png',
        lastMessageTime: DateTime(2026, 12, 20, 9),
        lastMessageMid: 20,
      ),
      ChatRoom(
        id: 'G10',
        name: 'Dev Group',
        type: ChatType.group,
        avatar: 'https://x/g.png',
        lastMessageTime: DateTime(2026, 12, 19),
        lastMessageMid: 10,
        isPinned: true,
      ),
      // 非好友私聊不能作为转发目标
      ChatRoom(
        id: 'U9',
        name: 'Stranger',
        type: ChatType.direct,
        lastMessageTime: DateTime(2026, 12, 20, 11),
      ),
    ]);

    final targets = buildForwardTargets();
    expect(targets.map((t) => t.roomId).toList(), [
      'G10',
      'U2',
      'U1',
      'U3',
    ]);
    expect(targets[0].isGroup, isTrue);
    expect(targets[0].avatar, 'https://x/g.png');
    expect(targets[1].avatar, isNull);
    expect(targets[2].avatar, 'https://x/a.png');
    expect(targets[3].avatar, 'https://x/c.png');
  });

  test('forward targets tie-break by last mid and room id', () {
    data.contacts.addAll([
      Contact(id: 'U1', name: 'Alice'),
      Contact(id: 'U2', name: 'Bob'),
    ]);
    final time = DateTime(2026, 12, 20, 10);
    data.rooms.addAll([
      ChatRoom(
        id: 'U1',
        name: 'Alice',
        type: ChatType.direct,
        lastMessageTime: time,
        lastMessageMid: 9,
      ),
      ChatRoom(
        id: 'U2',
        name: 'Bob',
        type: ChatType.direct,
        lastMessageTime: time,
        lastMessageMid: 10,
      ),
    ]);
    expect(buildForwardTargets().map((t) => t.roomId).toList(), [
      'U2',
      'U1',
    ]);
  });

  testWidgets('forward target avatar uses real image when available', (
    tester,
  ) async {
    const withAvatar = ForwardTarget(
      roomId: 'G1',
      name: 'Group',
      avatar: 'https://x/g.png',
      isGroup: true,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ForwardTargetAvatar(target: withAvatar)),
      ),
    );
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.backgroundImage, isNotNull);
    expect(find.byIcon(Icons.group), findsNothing);
  });

  testWidgets('forward target avatar falls back to icon without avatar', (
    tester,
  ) async {
    const target = ForwardTarget(
      roomId: 'U1',
      name: 'Alice',
      isGroup: false,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ForwardTargetAvatar(target: target)),
      ),
    );
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.backgroundImage, isNull);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });
}
