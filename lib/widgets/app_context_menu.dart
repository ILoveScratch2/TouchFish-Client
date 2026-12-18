import 'dart:async';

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

/// 桌面端统一右键菜单
bool isAppDesktopMenuPlatform(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.windows ||
      platform == TargetPlatform.macOS ||
      platform == TargetPlatform.linux;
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

String? _contextMenuItemLabel(
  MaterialLocalizations localizations,
  ContextMenuButtonItem item,
) {
  final explicit = item.label;
  if (explicit != null && explicit.isNotEmpty) return explicit;
  return switch (item.type) {
    ContextMenuButtonType.cut => localizations.cutButtonLabel,
    ContextMenuButtonType.copy => localizations.copyButtonLabel,
    ContextMenuButtonType.paste => localizations.pasteButtonLabel,
    ContextMenuButtonType.selectAll => localizations.selectAllButtonLabel,
    ContextMenuButtonType.lookUp => localizations.lookUpButtonLabel,
    ContextMenuButtonType.searchWeb => localizations.searchWebButtonLabel,
    ContextMenuButtonType.share => localizations.shareButtonLabel,
    _ => null,
  };
}

IconData? _contextMenuItemIcon(ContextMenuButtonType type) {
  return switch (type) {
    ContextMenuButtonType.cut => Icons.content_cut,
    ContextMenuButtonType.copy => Icons.content_copy,
    ContextMenuButtonType.paste => Icons.content_paste,
    ContextMenuButtonType.selectAll => Icons.select_all,
    ContextMenuButtonType.share => Icons.share,
    ContextMenuButtonType.searchWeb => Icons.search,
    ContextMenuButtonType.lookUp => Icons.manage_search,
    _ => null,
  };
}

/// 桌面端文本统一弹出应用菜单
void _scheduleDesktopTextContextMenu(
  BuildContext context, {
  required Offset anchor,
  required List<ContextMenuButtonItem> rawItems,
}) {
  final localizations = MaterialLocalizations.of(context);
  final items = <AppContextMenuItem>[];
  for (final raw in rawItems) {
    final label = _contextMenuItemLabel(localizations, raw);
    if (label == null || label.isEmpty) continue;
    items.add(
      AppContextMenuItem(
        label: label,
        icon: _contextMenuItemIcon(raw.type),
        onSelected: raw.onPressed,
      ),
    );
  }
  if (items.isEmpty) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) {
      ContextMenuController.removeAny();
      return;
    }
    final opened = showAppContextMenu(
      context,
      globalPosition: anchor,
      items: items,
    );
    ContextMenuController.removeAny();
    unawaited(opened);
  });
}

/// [SelectionArea] / [SelectableRegion]
Widget buildAppSelectableRegionContextMenu(
  BuildContext context,
  SelectableRegionState state,
) {
  if (!isAppDesktopMenuPlatform(context)) {
    return AdaptiveTextSelectionToolbar.selectableRegion(
      selectableRegionState: state,
    );
  }
  final anchor = state.contextMenuAnchors.primaryAnchor;
  final items = state.contextMenuButtonItems;
  _scheduleDesktopTextContextMenu(context, anchor: anchor, rawItems: items);
  return const SizedBox.shrink();
}

/// [SelectableText]
Widget buildAppSelectableTextContextMenu(
  BuildContext context,
  EditableTextState state,
) {
  if (!isAppDesktopMenuPlatform(context)) {
    return AdaptiveTextSelectionToolbar.editableText(
      editableTextState: state,
    );
  }
  final anchor = state.contextMenuAnchors.primaryAnchor;
  final items = state.contextMenuButtonItems;
  _scheduleDesktopTextContextMenu(context, anchor: anchor, rawItems: items);
  return const SizedBox.shrink();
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
