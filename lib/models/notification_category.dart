/// 通知中心一级分类
enum NotificationCategory {
  system,
  forum,
  friend,
  group,
  ticket,
  announcement,
}

/// event 是服务端事件名（如 `ticket.replied`）
NotificationCategory notificationCategoryForEvent(String event) {
  if (event.startsWith('friend.')) return NotificationCategory.friend;
  if (event.startsWith('group.')) return NotificationCategory.group;
  if (event.startsWith('forum.')) return NotificationCategory.forum;
  if (event.startsWith('ticket.')) return NotificationCategory.ticket;
  if (event.startsWith('announcement.')) {
    return NotificationCategory.announcement;
  }
  // auth.* / punishment.* / session_replaced（历史遗留）
  return NotificationCategory.system;
}

/// 重点
const Set<String> _priorityEvents = {
  'friend.request',
  'friend.accepted',
  'friend.block',
  'group.invited',
  'group.invited.pending',
  'group.join.request',
  'group.join.approved',
  'group.admin.added',
  'group.admin.removed',
  'group.member.removed',
  'group.owner.transferred',
  'group.deleted',
  'auth.stat.changed',
  'session_replaced',
  'punishment.created',
  'punishment.expired',
  'punishment.revoked',
  'forum.approved',
  'forum.rejected',
  'forum.post.deleted',
  'forum.comment.deleted',
  'forum.post.mentioned',
  'forum.comment.mentioned',
  'forum.review.pending',
  'forum.post.pinned',
  'ticket.replied',
  'ticket.mentioned',
  'ticket.assigned',
  'ticket.handled',
};

/// 是否重点
bool isPriorityNotificationEvent(String event) {
  if (_priorityEvents.contains(event)) return true;
  if (event.startsWith('auth.') || event.startsWith('punishment.')) {
    return true;
  }
  if (event.startsWith('group.') &&
      event != 'group.left' &&
      event != 'group.essence.add' &&
      event != 'group.essence.remove') {
    return true;
  }
  return false;
}
