import 'package:flutter/material.dart';

import '../models/chat_model.dart';
import '../services/chat_data_service.dart';
import 'optimized_image.dart';

/// 可转发目标
class ForwardTarget {
  final String roomId;
  final String name;
  final String? avatar;
  final bool isGroup;

  const ForwardTarget({
    required this.roomId,
    required this.name,
    this.avatar,
    required this.isGroup,
  });
}

String? _normalizeAvatar(String? avatar) {
  final value = avatar?.trim();
  return value == null || value.isEmpty ? null : value;
}


List<ForwardTarget> buildForwardTargets() {
  final data = ChatDataService.instance;
  final contactsById = {for (final contact in data.contacts) contact.id: contact};
  final rooms = List<ChatRoom>.from(data.rooms)
    ..sort(ChatDataService.compareRoomOrder);

  final targets = <ForwardTarget>[];
  final seen = <String>{};
  for (final room in rooms) {
    if (room.id.startsWith('G')) {
      if (seen.add(room.id)) {
        targets.add(
          ForwardTarget(
            roomId: room.id,
            name: room.name,
            avatar: _normalizeAvatar(room.avatar),
            isGroup: true,
          ),
        );
      }
      continue;
    }
    final contact = contactsById[room.id];
    // 非好友私聊
    if (contact == null) continue;
    if (seen.add(room.id)) {
      final name = room.name.trim().isNotEmpty ? room.name : contact.name;
      targets.add(
        ForwardTarget(
          roomId: room.id,
          name: name,
          avatar:
              _normalizeAvatar(room.avatar) ?? _normalizeAvatar(contact.avatar),
          isGroup: false,
        ),
      );
    }
  }

  // 未进入会话列表的好友
  for (final contact in data.contacts) {
    if (seen.add(contact.id)) {
      targets.add(
        ForwardTarget(
          roomId: contact.id,
          name: contact.name,
          avatar: _normalizeAvatar(contact.avatar),
          isGroup: false,
        ),
      );
    }
  }
  return targets;
}

/// 转发目标头像
class ForwardTargetAvatar extends StatelessWidget {
  final ForwardTarget target;
  final double radius;

  const ForwardTargetAvatar({
    super.key,
    required this.target,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final avatar = _normalizeAvatar(target.avatar);
    final hasAvatar = avatar != null;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.primaryContainer,
      backgroundImage: hasAvatar
          ? resizedImageProvider(
              NetworkImage(avatar),
              MediaQuery.of(context).devicePixelRatio,
              width: radius * 2,
              height: radius * 2,
            )
          : null,
      onBackgroundImageError: hasAvatar ? (_, _) {} : null,
      child: hasAvatar
          ? null
          : Icon(
              target.isGroup ? Icons.group : Icons.person,
              size: radius * 1.15,
              color: colorScheme.onPrimaryContainer,
            ),
    );
  }
}

/// 转发目标列表项
class ForwardTargetTile extends StatelessWidget {
  final ForwardTarget target;
  final VoidCallback? onTap;

  const ForwardTargetTile({super.key, required this.target, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: ForwardTargetAvatar(target: target, radius: 22),
      title: Text(
        target.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      trailing: Icon(
        target.isGroup ? Icons.group : Icons.person,
        size: 18,
        color: colorScheme.outlineVariant,
      ),
      onTap: onTap,
    );
  }
}
