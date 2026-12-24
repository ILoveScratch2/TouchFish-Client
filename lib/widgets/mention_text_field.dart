import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import 'account/profile_picture.dart';
import 'ui/page_backdrop.dart';

class MentionUser {
  final String id;
  final String username;
  final String? avatarUrl;
  final bool isEveryone;

  const MentionUser({
    required this.id,
    required this.username,
    this.avatarUrl,
    this.isEveryone = false,
  });
}

class MentionTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final InputDecoration? decoration;
  final int? maxLines;
  final int? minLines;
  final TextStyle? style;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextAlign textAlign;
  final ValueChanged<String>? onSubmitted;
  final List<MentionUser> mentionUsers;

  /// 为了贴纸补全只能委屈一下你了
  final LayerLink? layerLink;

  const MentionTextField({
    super.key,
    required this.controller,
    this.mentionUsers = const [],
    this.focusNode,
    this.decoration,
    this.maxLines = 1,
    this.minLines,
    this.style,
    this.keyboardType,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.onSubmitted,
    this.layerLink,
  });

  @override
  State<MentionTextField> createState() => _MentionTextFieldState();
}

class _MentionTextFieldState extends State<MentionTextField> {
  late FocusNode _focusNode;
  bool _ownedFocusNode = false;
  FocusOnKeyEventCallback? _hostOnKeyEvent;
  bool _hookedHostFocusNode = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  final ValueNotifier<List<MentionUser>> _suggestionsNotifier = ValueNotifier(
    const [],
  );
  final ValueNotifier<int> _activeIndexNotifier = ValueNotifier(-1);
  String? _currentQuery;
  bool _disposed = false;

  LayerLink get _activeLink => widget.layerLink ?? _layerLink;

  @override
  void initState() {
    super.initState();
    _bindFocusNode();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(MentionTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      _detachFocusNode();
      _bindFocusNode();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    widget.controller.removeListener(_onTextChanged);
    _detachFocusNode();
    _hideSuggestions();
    _suggestionsNotifier.dispose();
    _activeIndexNotifier.dispose();
    super.dispose();
  }

  void _bindFocusNode() {
    final provided = widget.focusNode;
    if (provided != null) {
      _focusNode = provided;
      _ownedFocusNode = false;
      // 借用宿主 FocusNode 按键回调
      _hostOnKeyEvent = provided.onKeyEvent;
      provided.onKeyEvent = _handleKeyEvent;
      _hookedHostFocusNode = true;
    } else {
      _focusNode = FocusNode(onKeyEvent: _handleKeyEvent);
      _ownedFocusNode = true;
      _hookedHostFocusNode = false;
    }
    _focusNode.addListener(_onFocusChanged);
  }

  void _detachFocusNode() {
    _focusNode.removeListener(_onFocusChanged);
    if (_hookedHostFocusNode) {
      if (identical(_focusNode.onKeyEvent, _handleKeyEvent)) {
        _focusNode.onKeyEvent = _hostOnKeyEvent;
      }
      _hookedHostFocusNode = false;
      _hostOnKeyEvent = null;
    }
    if (_ownedFocusNode) _focusNode.dispose();
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (!_disposed) _hideSuggestions();
      });
    }
  }

  void _onTextChanged() {
    if (_disposed) return;
    final text = widget.controller.text;
    final selection = widget.controller.selection;

    if (!selection.isValid || !_focusNode.hasFocus) {
      _hideSuggestions();
      return;
    }

    final cursorPos = selection.baseOffset;
    if (cursorPos < 0 || cursorPos > text.length) {
      _hideSuggestions();
      return;
    }

    final textBeforeCursor = text.substring(0, cursorPos);
    final atIndex = _findMentionTrigger(textBeforeCursor);
    if (atIndex == -1) {
      _hideSuggestions();
      return;
    }

    final query = textBeforeCursor.substring(atIndex + 1);
    final filtered = _filterUsers(query);
    if (filtered.isEmpty) {
      _hideSuggestions();
      return;
    }

    final queryChanged = query != _currentQuery;
    _currentQuery = query;
    _suggestionsNotifier.value = filtered;
    if (queryChanged) {
      _setActiveIndex(_activeIndexNotifier.value >= 0 ? 0 : -1);
    } else if (_activeIndexNotifier.value >= filtered.length) {
      _setActiveIndex(filtered.length - 1);
    }
    _showSuggestions();
  }

  int _findMentionTrigger(String text) {
    for (int i = text.length - 1; i >= 0; i--) {
      final ch = text[i];
      if (ch == ' ' || ch == '\n') return -1;
      if (ch == '@') {
        if (i == 0 || text[i - 1] == ' ' || text[i - 1] == '\n') return i;
        return -1;
      }
    }
    return -1;
  }

  List<MentionUser> _filterUsers(String query) {
    final lower = query.toLowerCase();
    final everyoneLabel =
        (AppLocalizations.of(context)?.mentionEveryoneLabel ?? 'everyone')
            .toLowerCase();
    final src = query.isEmpty
        ? widget.mentionUsers
        : widget.mentionUsers.where(
            (u) =>
                u.username.toLowerCase().contains(lower) ||
                (u.isEveryone && everyoneLabel.contains(lower)),
          );
    return src.take(8).toList();
  }

  void _showSuggestions() {
    if (_disposed || _overlayEntry != null) return;
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideSuggestions() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _currentQuery = null;
    if (!_disposed) {
      _activeIndexNotifier.value = -1;
      _suggestionsNotifier.value = const [];
    }
  }

  void _setActiveIndex(int index) {
    final users = _suggestionsNotifier.value;
    final normalized = index < 0 || users.isEmpty
        ? -1
        : index.clamp(0, users.length - 1);
    if (_activeIndexNotifier.value == normalized) return;
    _activeIndexNotifier.value = normalized;
  }

  /// 提及候选栏
  KeyEventResult _handleMentionKeyEvent(KeyEvent event) {
    if (_disposed || !_focusNode.hasFocus) return KeyEventResult.ignored;
    final users = _suggestionsNotifier.value;
    if (users.isEmpty || _overlayEntry == null) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    // 输入法组字期间
    final value = widget.controller.value;
    if (value.composing.isValid && !value.composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed ||
        keyboard.isShiftPressed) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp) {
      final active = _activeIndexNotifier.value;
      if (active < 0) {
        _setActiveIndex(users.length - 1);
      } else if (active > 0) {
        _setActiveIndex(active - 1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      final active = _activeIndexNotifier.value;
      if (active < 0) {
        _setActiveIndex(0);
      } else if (active < users.length - 1) {
        _setActiveIndex(active + 1);
      }
      return KeyEventResult.handled;
    }

    // 以下动作键不响应长按重复触发
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (key == LogicalKeyboardKey.escape) {
      if (_activeIndexNotifier.value >= 0) {
        _setActiveIndex(-1);
      } else {
        _hideSuggestions();
      }
      return KeyEventResult.handled;
    }

    final isConfirmKey =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.tab;
    if (isConfirmKey) {
      final active = _activeIndexNotifier.value;
      if (active >= 0 && active < users.length) {
        _selectUser(users[active]);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final handled = _handleMentionKeyEvent(event);
    if (handled != KeyEventResult.ignored) return handled;
    return _hostOnKeyEvent?.call(node, event) ?? KeyEventResult.ignored;
  }

  void _selectUser(MentionUser user) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    if (!selection.isValid) return;

    final cursorPos = selection.baseOffset;
    if (cursorPos < 0 || cursorPos > text.length) return;

    final textBeforeCursor = text.substring(0, cursorPos);
    final atIndex = _findMentionTrigger(textBeforeCursor);
    if (atIndex == -1) return;
    final mention = '@${user.username} ';
    final newText = text.replaceRange(atIndex, cursorPos, mention);
    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: atIndex + mention.length),
    );
    _hideSuggestions();
  }

  OverlayEntry _createOverlayEntry() {
    return OverlayEntry(
      builder: (context) => Positioned(
        left: 0,
        top: 0,
        child: CompositedTransformFollower(
          link: _activeLink,
          showWhenUnlinked: false,
          targetAnchor: Alignment.topLeft,
          followerAnchor: Alignment.bottomLeft,
          offset: const Offset(0, -4),
          child: _MentionSuggestionList(
            usersListenable: _suggestionsNotifier,
            activeIndexListenable: _activeIndexNotifier,
            onSelect: _selectUser,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _activeLink,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        style: widget.style,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textAlign: widget.textAlign,
        decoration: widget.decoration,
        onSubmitted: widget.onSubmitted,
      ),
    );
  }
}

class _MentionSuggestionList extends StatefulWidget {
  final ValueListenable<List<MentionUser>> usersListenable;
  final ValueListenable<int> activeIndexListenable;
  final ValueChanged<MentionUser> onSelect;

  const _MentionSuggestionList({
    required this.usersListenable,
    required this.activeIndexListenable,
    required this.onSelect,
  });

  @override
  State<_MentionSuggestionList> createState() => _MentionSuggestionListState();
}

class _MentionSuggestionListState extends State<_MentionSuggestionList> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _itemKeys = {};

  @override
  void initState() {
    super.initState();
    widget.activeIndexListenable.addListener(_onActiveIndexChanged);
  }

  @override
  void didUpdateWidget(_MentionSuggestionList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeIndexListenable != widget.activeIndexListenable) {
      oldWidget.activeIndexListenable.removeListener(_onActiveIndexChanged);
      widget.activeIndexListenable.addListener(_onActiveIndexChanged);
    }
  }

  @override
  void dispose() {
    widget.activeIndexListenable.removeListener(_onActiveIndexChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onActiveIndexChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final index = widget.activeIndexListenable.value;
      final ctx = _itemKeys[index]?.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<int>(
      valueListenable: widget.activeIndexListenable,
      builder: (context, activeIndex, _) {
        return ValueListenableBuilder<List<MentionUser>>(
          valueListenable: widget.usersListenable,
          builder: (context, users, _) {
            if (users.isEmpty) return const SizedBox.shrink();
            return Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              color: tfGlassFill(colorScheme.surfaceContainerHigh, alpha: 0.85),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 240,
                    maxWidth: 300,
                  ),
                  child: ListView.builder(
                    controller: _scrollController,
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      final key = _itemKeys.putIfAbsent(index, GlobalKey.new);
                      return KeyedSubtree(
                        key: key,
                        child: _MentionUserTile(
                          user: user,
                          active: index == activeIndex,
                          onTap: () => widget.onSelect(user),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MentionUserTile extends StatelessWidget {
  final MentionUser user;
  final bool active;
  final VoidCallback onTap;

  const _MentionUserTile({
    required this.user,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final label = user.isEveryone
        ? (l10n?.mentionEveryoneLabel ?? 'everyone')
        : user.username;
    return Ink(
      color: active
          ? colorScheme.primary.withValues(alpha: 0.14)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAvatar(colorScheme),
              const SizedBox(width: 10),
              Text('@$label', style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(ColorScheme colorScheme) {
    if (user.isEveryone) {
      return CircleAvatar(
        radius: 14,
        backgroundColor: colorScheme.primaryContainer,
        child: Icon(
          Icons.groups,
          size: 16,
          color: colorScheme.onPrimaryContainer,
        ),
      );
    }
    return ProfilePictureWidget(avatarUrl: user.avatarUrl, radius: 14);
  }
}
