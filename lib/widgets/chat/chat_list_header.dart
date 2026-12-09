import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../routes/app_routes.dart';
import '../../services/notification_service.dart';
import '../../theme/tokens.dart';
import '../../utils/haptics.dart';
import '../invite_sheet.dart';

class ChatListHeader extends StatelessWidget {
  final TabController controller;

  const ChatListHeader({super.key, required this.controller});

  void _selectTab(int index) {
    if (controller.index == index) return;
    Haptics.selection();
    controller.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final index = controller.index;
        return Row(
          children: [
            IconButton(
              icon: Icon(Icons.chat, fill: index == 0 ? 1 : 0),
              tooltip: l10n.chatTabMessages,
              onPressed: () => _selectTab(0),
            ),
            const SizedBox(width: TFSpace.xs),
            IconButton(
              icon: Icon(Icons.contacts, fill: index == 1 ? 1 : 0),
              tooltip: l10n.chatTabContacts,
              onPressed: () => _selectTab(1),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: l10n.searchTitle,
              onPressed: () => context.push(AppRoutes.universalSearch),
            ),
            const _InviteButton(),
          ],
        );
      },
    );
  }
}

class _InviteButton extends StatelessWidget {
  const _InviteButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: NotificationService.instance,
      builder: (context, _) {
        final unread = NotificationService.instance.inviteUnreadCount;
        return IconButton(
          icon: unread > 0
              ? Badge(
                  label: Text(unread > 99 ? '99+' : '$unread'),
                  child: const Icon(Icons.mail_outline),
                )
              : const Icon(Icons.mail_outline),
          tooltip: l10n.chatInvites,
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (context) => const InviteSheet(),
            );
          },
        );
      },
    );
  }
}
