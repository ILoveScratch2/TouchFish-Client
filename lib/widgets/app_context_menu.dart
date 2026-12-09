import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// 统一的应用上下文菜单项（右键 / 长按共用）
class AppContextMenuItem {
  final String label;
  final IconData? icon;

  /// 危险操作（删除等），以 error 色示人（bushi）
  final bool destructive;
  final VoidCallback? onSelected;

  const AppContextMenuItem({
    required this.label,
    this.icon,
    this.destructive = false,
    this.onSelected,
  });
}

/// 在 [globalPosition] 处弹出统一样式的上下文菜单
Future<void> showAppContextMenu(
  BuildContext context, {
  required Offset globalPosition,
  required List<AppContextMenuItem> items,
}) async {
  if (items.isEmpty) return;
  final overlay = Overlay.of(context).context.findRenderObject();
  if (overlay is! RenderBox) return;
  final selected = await showMenu<AppContextMenuItem>(
    context: context,
    position: RelativeRect.fromLTRB(
      globalPosition.dx,
      globalPosition.dy,
      overlay.size.width - globalPosition.dx,
      overlay.size.height - globalPosition.dy,
    ),
    items: [
      for (final item in items)
        PopupMenuItem<AppContextMenuItem>(
          value: item,
          child: _AppContextMenuRow(item: item),
        ),
    ],
  );
  selected?.onSelected?.call();
}

class _AppContextMenuRow extends StatelessWidget {
  final AppContextMenuItem item;

  const _AppContextMenuRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = item.destructive ? Theme.of(context).colorScheme.error : null;
    return Row(
      children: [
        if (item.icon != null) ...[
          Icon(item.icon, size: 20, color: color),
          const SizedBox(width: TFSpace.md),
        ],
        Flexible(
          child: Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: color == null ? null : TextStyle(color: color),
          ),
        ),
      ],
    );
  }
}
