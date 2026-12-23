import 'package:flutter/material.dart';
import 'data_saving_image.dart';
import 'media/image_lightbox.dart';
import 'optimized_image.dart';
import 'package:flutter_highlight/themes/a11y-dark.dart';
import 'package:flutter_highlight/themes/a11y-light.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:go_router/go_router.dart';
import 'package:markdown/markdown.dart' as markdown;
import 'package:markdown_widget/markdown_widget.dart';

import '../l10n/app_localizations.dart';
import '../services/api/tf_api_client.dart';
import '../services/auth_state.dart';
import '../services/browser_service.dart';
import '../services/chat_data_service.dart';
import '../services/domain_trust_service.dart';
import '../utils/clipboard_utils.dart';
import 'app_context_menu.dart';
import 'untrusted_image_placeholder.dart';

/// 等宽字体族：优先 Fira Code，依次回退至各平台常见等宽字体。
const String _codeFontFamily = 'Fira Code';
const List<String> _codeFontFamilyFallback = [
  'Menlo',
  'Monaco',
  'Courier New',
  'Courier',
  'Ubuntu Mono',
  'DejaVu Sans Mono',
  'Liberation Mono',
  'Noto Sans Mono',
  'Droid Sans Mono',
  'Source Code Pro',
  'Consolas',
  'JetBrains Mono',
  'monospace',
];

TextStyle _codeTextStyle({double fontSize = 14, Color? color}) => TextStyle(
  fontFamily: _codeFontFamily,
  fontFamilyFallback: _codeFontFamilyFallback,
  fontSize: fontSize,
  color: color,
);

class MarkdownRenderer extends StatefulWidget {
  final String data;
  final bool selectable;
  final bool fitContent;

  /// 正文字号倍率
  final double contentScale;

  final SelectableRegionContextMenuBuilder? selectionContextMenuBuilder;

  const MarkdownRenderer({
    super.key,
    required this.data,
    this.selectable = false,
    this.fitContent = true,
    this.contentScale = 1.0,
    this.selectionContextMenuBuilder,
  });

  @override
  State<MarkdownRenderer> createState() => _MarkdownRendererState();
}

/// 生成 Markdown 摘要
String previewMarkdown(String content, {int limit = 200}) {
  if (content.length <= limit) return content;
  final newlineCut = content.lastIndexOf('\n', limit);
  final end = newlineCut > limit ~/ 2 ? newlineCut : limit;
  return '${content.substring(0, end).trimRight()}…';
}

/// 解析产物的缓存键。
class _RenderCacheKey {
  final String data;
  final bool selectable;
  final bool spoilerRevealed;
  final double contentScale;
  final ThemeData theme;

  const _RenderCacheKey({
    required this.data,
    required this.selectable,
    required this.spoilerRevealed,
    required this.contentScale,
    required this.theme,
  });

  @override
  bool operator ==(Object other) =>
      other is _RenderCacheKey &&
      other.data == data &&
      other.selectable == selectable &&
      other.spoilerRevealed == spoilerRevealed &&
      other.contentScale == contentScale &&
      // identical 走快速路径
      // 退到值比较是为了祖先每帧 new 一个等价 ThemeData的情形
      (identical(other.theme, theme) || other.theme == theme);

  @override
  int get hashCode => Object.hash(
    data,
    selectable,
    spoilerRevealed,
    contentScale,
    theme.hashCode,
  );
}

class _MarkdownRendererState extends State<MarkdownRenderer> {
  bool _spoilerRevealed = false;
  _RenderCacheKey? _cacheKey;
  List<Widget>? _cachedWidgets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final contentScale = widget.contentScale > 0 ? widget.contentScale : 1.0;
    TextStyle scaleStyle(TextStyle? base, double fallbackSize) {
      final resolved = base ?? TextStyle(fontSize: fallbackSize);
      return resolved.copyWith(
        fontSize: (resolved.fontSize ?? fallbackSize) * contentScale,
      );
    }
    final config = isDark
        ? MarkdownConfig.darkConfig
        : MarkdownConfig.defaultConfig;
    final codeBlockDecoration = BoxDecoration(
      color: isDark
          ? theme.colorScheme.surfaceBright
          : theme.colorScheme.surfaceDim,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      border: Border.all(color: theme.colorScheme.outlineVariant),
    );

    final mentionGenerator = MentionChipGenerator(
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
      onTap: (username) async {
        if (username.toLowerCase() == 'everyone') return;
        final profile = await TfApiClient.instance.getUserByUsername(username);
        if (profile != null && context.mounted) {
          context.push('/user/${profile.uid}');
        }
      },
    );

    final highlightGenerator = HighlightGenerator(
      highlightColor: theme.colorScheme.primaryContainer,
    );

    final spoilerGenerator = SpoilerGenerator(
      backgroundColor: theme.colorScheme.tertiary,
      foregroundColor: theme.colorScheme.onTertiary,
      outlineColor: theme.colorScheme.outline,
      revealed: _spoilerRevealed,
      hiddenLabel: l10n.markdownSpoilerHidden,
      onToggle: () => setState(() => _spoilerRevealed = !_spoilerRevealed),
    );

    // 只有影响解析产物的输入变化时才重新解析
    final cacheKey = _RenderCacheKey(
      data: widget.data,
      selectable: widget.selectable,
      spoilerRevealed: _spoilerRevealed,
      contentScale: contentScale,
      theme: theme,
    );
    if (_cachedWidgets == null || _cacheKey != cacheKey) {
      _cacheKey = cacheKey;
      _cachedWidgets =
          buildGenerator(
            isDark: isDark,
            generators: [
              mentionGenerator,
              highlightGenerator,
              spoilerGenerator,
            ],
          ).buildWidgets(
            widget.data,
            config: config.copy(
              configs: [
                CodeConfig(
                  style:
                      _codeTextStyle(
                        fontSize: 13 * contentScale,
                        color: isDark
                            ? const Color(0xffe0e0e0)
                            : const Color(0xff283237),
                      ).copyWith(
                        backgroundColor: isDark
                            ? const Color(0x33ffffff)
                            : const Color(0x33eff1f3),
                      ),
                ),
                isDark
                    ? PreConfig.darkConfig.copy(
                        textStyle: _codeTextStyle(
                          fontSize: 14 * contentScale,
                        ),
                        styleNotMatched: _codeTextStyle(
                          fontSize: 14 * contentScale,
                        ),
                        decoration: codeBlockDecoration,
                      )
                    : PreConfig(
                        theme: a11yLightTheme,
                        textStyle: _codeTextStyle(fontSize: 14 * contentScale),
                        styleNotMatched: _codeTextStyle(
                          fontSize: 14 * contentScale,
                        ),
                        decoration: codeBlockDecoration,
                      ),
                PConfig(textStyle: scaleStyle(theme.textTheme.bodyMedium, 14)),
                CheckBoxConfig(
                  builder: (checked) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(
                      checked ? Icons.check_box : Icons.check_box_outline_blank,
                      size: 20,
                    ),
                  ),
                ),
                Heading1Config(
                  style: scaleStyle(
                    theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ) ??
                        const TextStyle(
                          fontSize: 32,
                          height: 40 / 32,
                          fontWeight: FontWeight.bold,
                        ),
                    32,
                  ),
                ),
                Heading2Config(
                  style: scaleStyle(
                    theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ) ??
                        const TextStyle(
                          fontSize: 24,
                          height: 30 / 24,
                          fontWeight: FontWeight.bold,
                        ),
                    24,
                  ),
                ),
                Heading3Config(
                  style: scaleStyle(
                    theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ) ??
                        const TextStyle(
                          fontSize: 20,
                          height: 25 / 20,
                          fontWeight: FontWeight.bold,
                        ),
                    20,
                  ),
                ),
                PreConfig(
                  theme: isDark ? a11yDarkTheme : a11yLightTheme,
                  textStyle: _codeTextStyle(fontSize: 14 * contentScale),
                  styleNotMatched: _codeTextStyle(
                    fontSize: 14 * contentScale,
                  ),
                  decoration: codeBlockDecoration,
                  builder: (code, language) => Stack(
                    children: [
                      Container(
                        decoration: codeBlockDecoration,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.all(16),
                        width: double.infinity,
                        child: SelectionArea(
                          // 支持可以选中的 markdown 代码渲染
                          contextMenuBuilder:
                              buildAppSelectableRegionContextMenu,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Text.rich(
                              TextSpan(
                                style: _codeTextStyle(
                                  fontSize: 14 * contentScale,
                                  color: isDark
                                      ? const Color(0xffd6d6d6)
                                      : const Color(0xff24292f),
                                ),
                                children: highLightSpans(
                                  code,
                                  // wyf 你为什么这么喜欢dart
                                  //
                                  //
                                  //
                                  // 与 markdown_widget 原行为一致
                                  //未指定语言时默认按 dart 高亮，
                                  // 传 null 会导致 highlight 完全不做语法着色。
                                  language: language.isEmpty
                                      ? 'dart'
                                      : language,
                                  theme: isDark
                                      ? a11yDarkTheme
                                      : a11yLightTheme,
                                  // 注意：textStyle / styleNotMatched 不能带 color。
                                  // highLightSpans 内部做 nodeStyle.merge(textStyle)，
                                  // textStyle 里的 color 会覆盖每个语法 token 的高亮颜色，
                                  // 导致所有代码变成单色、看起来没有语法高亮。
                                  textStyle: _codeTextStyle(
                                    fontSize: 14 * contentScale,
                                  ),
                                  styleNotMatched: _codeTextStyle(
                                    fontSize: 14 * contentScale,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 8,
                        child: SizedBox(
                          width: 28,
                          height: 28,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.copy, size: 14),
                            tooltip: AppLocalizations.of(
                              context,
                            )!.markdownCopyCode,
                            onPressed: () async {
                              final l10n = AppLocalizations.of(context)!;
                              final copied = await copyTextToClipboard(code);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      copied
                                          ? l10n.markdownCodeCopied
                                          : l10n.copyFailedText,
                                    ),
                                    duration: const Duration(milliseconds: 800),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TableConfig(
                  wrapper: (child) => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: child,
                  ),
                ),
                LinkConfig(
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                  onTap: (href) => _openLink(context, href),
                ),
                ImgConfig(
                  builder: (url, attributes) {
                    final uri = Uri.tryParse(url);
                    if (uri == null) {
                      return const SizedBox.shrink();
                    }
                    return _MarkdownRemoteImage(uri: uri);
                  },
                ),
              ],
            ),
          );
    }

    final markdownColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _cachedWidgets!,
    );
    final Widget rendered = widget.selectable
        ? SelectionArea(
            contextMenuBuilder:
                widget.selectionContextMenuBuilder ??
                buildAppSelectableRegionContextMenu,
            child: markdownColumn,
          )
        : markdownColumn;

    if (widget.fitContent) {
      return rendered;
    }

    return SizedBox(width: double.infinity, child: rendered);
  }

  static MarkdownGenerator buildGenerator({
    required bool isDark,
    List<dynamic> generators = const [],
  }) {
    return MarkdownGenerator(
      generators: [
        latexGenerator,
        ...generators,
        SpanNodeGeneratorWithTag(
          tag: MarkdownTag.hr.name,
          generator: (element, config, visitor) => DividerNode(),
        ),
      ],
      inlineSyntaxList: [
        _MentionInlineSyntax(),
        _HighlightInlineSyntax(),
        _SpoilerInlineSyntax(),
        LatexSyntax(isDark),
      ],
      linesMargin: const EdgeInsets.symmetric(vertical: 4),
    );
  }

  static Future<void> _openLink(BuildContext context, String href) async {
    final uri = Uri.tryParse(href);
    if (uri == null) {
      return;
    }
    await BrowserService.instance.openUri(context, uri);
  }
}

class _MentionInlineSyntax extends markdown.InlineSyntax {
  _MentionInlineSyntax()
    : super(r'(^|\s)(@[^\s@,.!?;:，。！？；：]+)(?=\s|$|[,.!?;:，。！？；：])');

  @override
  bool onMatch(markdown.InlineParser parser, Match match) {
    final prefix = match[1] ?? '';
    final alias = match[2]!;
    final username = alias.substring(1);
    if (prefix.isNotEmpty) {
      parser.addNode(markdown.Text(prefix));
    }

    final element = markdown.Element('mention-chip', [markdown.Text(alias)])
      ..attributes['alias'] = alias
      ..attributes['username'] = username;
    parser.addNode(element);

    return true;
  }
}

class _HighlightInlineSyntax extends markdown.InlineSyntax {
  _HighlightInlineSyntax() : super(r'==([^=]+)==');

  @override
  bool onMatch(markdown.InlineParser parser, Match match) {
    final text = match[1]!;
    final element = markdown.Element('highlight', [markdown.Text(text)]);
    parser.addNode(element);
    return true;
  }
}

class _SpoilerInlineSyntax extends markdown.InlineSyntax {
  _SpoilerInlineSyntax() : super(r'=!([^!]+)!=');

  @override
  bool onMatch(markdown.InlineParser parser, Match match) {
    final text = match[1]!;
    final element = markdown.Element('spoiler', [markdown.Text(text)]);
    parser.addNode(element);
    return true;
  }
}

class MentionChipGenerator extends SpanNodeGeneratorWithTag {
  MentionChipGenerator({
    required Color backgroundColor,
    required Color foregroundColor,
    required void Function(String username) onTap,
  }) : super(
         tag: 'mention-chip',
         generator: (element, config, visitor) {
           return MentionChipSpanNode(
             attributes: element.attributes,
             backgroundColor: backgroundColor,
             foregroundColor: foregroundColor,
             onTap: onTap,
           );
         },
       );
}

class MentionChipSpanNode extends SpanNode {
  final Map<String, String> attributes;
  final Color backgroundColor;
  final Color foregroundColor;
  final void Function(String username) onTap;

  MentionChipSpanNode({
    required this.attributes,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  @override
  InlineSpan build() {
    final username = attributes['username'] ?? '';
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: _MentionChipContent(
        username: username,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        onTap: () => onTap(username),
      ),
    );
  }
}

class _MentionChipContent extends StatelessWidget {
  final String username;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  const _MentionChipContent({
    required this.username,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEveryone = username.toLowerCase() == 'everyone';
    final isCurrentUser =
        !isEveryone &&
        AuthState.instance.currentUser?.username.toLowerCase() ==
            username.toLowerCase();
    final highlighted = isCurrentUser || isEveryone;
    final chipColor = highlighted
        ? Theme.of(context).colorScheme.tertiary
        : backgroundColor;
    final l10n = AppLocalizations.of(context);
    final displayName = isEveryone
        ? (l10n?.mentionEveryoneLabel ?? username)
        : username;

    final profile = isEveryone
        ? null
        : ChatDataService.instance.getUserByUsername(username);
    final avatarUrl = profile?.avatar;

    return InkWell(
      onTap: isEveryone ? null : onTap,
      borderRadius: BorderRadius.circular(32),
      child: Container(
        padding: const EdgeInsets.only(
          left: 5,
          right: 7,
          top: 2.5,
          bottom: 2.5,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: chipColor.withValues(alpha: highlighted ? 0.25 : 0.1),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 9,
              backgroundColor: chipColor.withValues(alpha: 0.35),
              backgroundImage: avatarUrl != null
                  ? resizedImageProvider(
                      NetworkImage(avatarUrl),
                      MediaQuery.of(context).devicePixelRatio,
                      width: 18,
                      height: 18,
                    )
                  : null,
              // Fallback: show '@' (or group icon for @everyone) when no avatar is available.
              child: avatarUrl == null
                  ? (isEveryone
                        ? Icon(Icons.groups, size: 11, color: chipColor)
                        : Text(
                            '@',
                            style: TextStyle(color: chipColor, fontSize: 11),
                          ))
                  : null,
            ),
            const SizedBox(width: 6),
            Text(
              '@$displayName',
              style: TextStyle(
                color: chipColor,
                fontSize: 14,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HighlightGenerator extends SpanNodeGeneratorWithTag {
  HighlightGenerator({required Color highlightColor})
    : super(
        tag: 'highlight',
        generator: (element, config, visitor) {
          return HighlightSpanNode(
            text: element.textContent,
            highlightColor: highlightColor,
          );
        },
      );
}

class HighlightSpanNode extends SpanNode {
  final String text;
  final Color highlightColor;

  HighlightSpanNode({required this.text, required this.highlightColor});

  @override
  InlineSpan build() {
    return TextSpan(
      text: text,
      style: TextStyle(backgroundColor: highlightColor),
    );
  }
}

class SpoilerGenerator extends SpanNodeGeneratorWithTag {
  SpoilerGenerator({
    required Color backgroundColor,
    required Color foregroundColor,
    required Color outlineColor,
    required bool revealed,
    required String hiddenLabel,
    required VoidCallback onToggle,
  }) : super(
         tag: 'spoiler',
         generator: (element, config, visitor) {
           return SpoilerSpanNode(
             text: element.textContent,
             backgroundColor: backgroundColor,
             foregroundColor: foregroundColor,
             outlineColor: outlineColor,
             revealed: revealed,
             hiddenLabel: hiddenLabel,
             onToggle: onToggle,
           );
         },
       );
}

class SpoilerSpanNode extends SpanNode {
  final String text;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color outlineColor;
  final bool revealed;
  final String hiddenLabel;
  final VoidCallback onToggle;

  SpoilerSpanNode({
    required this.text,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.outlineColor,
    required this.revealed,
    required this.hiddenLabel,
    required this.onToggle,
  });

  @override
  InlineSpan build() {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: InkWell(
        onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: revealed ? Colors.transparent : backgroundColor,
            border: revealed ? Border.all(color: outlineColor, width: 1) : null,
            borderRadius: BorderRadius.circular(4),
          ),
          child: revealed
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.visibility, size: 18),
                    const SizedBox(width: 6),
                    Flexible(child: Text(text)),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.visibility_off,
                      color: foregroundColor,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(hiddenLabel, style: TextStyle(color: foregroundColor)),
                  ],
                ),
        ),
      ),
    );
  }
}

final SpanNodeGeneratorWithTag latexGenerator = SpanNodeGeneratorWithTag(
  tag: _latexTag,
  generator: (element, config, visitor) {
    return LatexNode(element.attributes, element.textContent, config);
  },
);

const String _latexTag = 'latex';

class LatexSyntax extends markdown.InlineSyntax {
  final bool isDark;

  // 块公式允许空内容（*?），行内公式内容至少 1 个非 $ 非换行字符。
  // 避免 "$$$$"（空块公式）被行内分支误匹配成 "$$$" 导致
  // substring(2, 1) 抛 RangeError。
  LatexSyntax(this.isDark) : super(r'(\$\$[\s\S]*?\$\$)|(\$[^$\n]+\$)');

  @override
  bool onMatch(markdown.InlineParser parser, Match match) {
    final matchValue = match.input.substring(match.start, match.end);
    String content = '';
    var isInline = true;
    const blockSyntax = r'$$';
    const inlineSyntax = r'$';

    // 防御：确保 substring 范围合法，空公式（$$$$）得到 content=''。
    if (matchValue.startsWith(blockSyntax) &&
        matchValue.endsWith(blockSyntax) &&
        matchValue.length >= 4) {
      content = matchValue.substring(2, matchValue.length - 2);
      isInline = false;
    } else if (matchValue.startsWith(inlineSyntax) &&
        matchValue.endsWith(inlineSyntax) &&
        matchValue.length > 2) {
      content = matchValue.substring(1, matchValue.length - 1);
    }

    final element = markdown.Element.text(_latexTag, matchValue)
      ..attributes['content'] = content
      ..attributes['isInline'] = '$isInline'
      ..attributes['isDark'] = isDark.toString();
    parser.addNode(element);
    return true;
  }
}

class LatexNode extends SpanNode {
  final Map<String, String> attributes;
  final String textContent;
  final MarkdownConfig config;

  LatexNode(this.attributes, this.textContent, this.config);

  @override
  InlineSpan build() {
    final content = attributes['content'] ?? '';
    final isInline = attributes['isInline'] == 'true';
    final isDark = attributes['isDark'] == 'true';
    final style = parentStyle ?? config.p.textStyle;

    // 空内容或纯空白（如 "$$$$"、"$$ $$"）直接显示原文，避免
    // flutter_math 对空字符串渲染出巨大空白/崩溃。
    if (content.trim().isEmpty) {
      return TextSpan(style: style, text: textContent);
    }

    // 行内公式（$...$）用 MathStyle.text —— 小符号、行内嵌。
    // 块公式（$$...$$）用 MathStyle.display —— 积分/求和/极限等大符号正常放大，
    // 上下标（\int^{\infty}_{-\infty}）置于符号正上方/正下方。
    final latex = Math.tex(
      content,
      mathStyle: isInline ? MathStyle.text : MathStyle.display,
      textStyle: style.copyWith(color: isDark ? Colors.white : Colors.black),
      textScaleFactor: 1,
      onErrorFallback: (error) {
        return Text(textContent, style: style.copyWith(color: Colors.red));
      },
    );

    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: isInline
          ? latex
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Center(child: latex),
            ),
    );
  }
}

class DividerNode extends SpanNode {
  @override
  InlineSpan build() {
    return const WidgetSpan(child: Divider());
  }
}

class Heading1Config extends HeadingConfig {
  @override
  final TextStyle style;

  const Heading1Config({
    this.style = const TextStyle(
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.bold,
    ),
  });

  @override
  String get tag => MarkdownTag.h1.name;
}

class Heading2Config extends HeadingConfig {
  @override
  final TextStyle style;

  const Heading2Config({
    this.style = const TextStyle(
      fontSize: 24,
      height: 30 / 24,
      fontWeight: FontWeight.bold,
    ),
  });

  @override
  String get tag => MarkdownTag.h2.name;
}

class Heading3Config extends HeadingConfig {
  @override
  final TextStyle style;

  const Heading3Config({
    this.style = const TextStyle(
      fontSize: 20,
      height: 25 / 20,
      fontWeight: FontWeight.bold,
    ),
  });

  @override
  String get tag => MarkdownTag.h3.name;
}

class _MarkdownRemoteImage extends StatefulWidget {
  final Uri uri;

  const _MarkdownRemoteImage({required this.uri});

  @override
  State<_MarkdownRemoteImage> createState() => _MarkdownRemoteImageState();
}

class _MarkdownRemoteImageState extends State<_MarkdownRemoteImage> {
  /// 缩略图与查看器共用的 Hero tag
  /// 同一篇文章里同一个 URL 可能重复出现
  /// 只用 URI 会撞
  late final String _heroTag =
      'markdown-image-${widget.uri}_${identityHashCode(this)}';

  bool _confirmed = false;
  late Future<bool> _blockedFuture;

  @override
  void initState() {
    super.initState();
    _blockedFuture = DomainTrustService.instance.requiresImageBlock(widget.uri);
  }

  @override
  void didUpdateWidget(covariant _MarkdownRemoteImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uri != widget.uri) {
      // 缓存 future：放在 build 里会在每次重建时重新发起信任查询，
      // 并把已经加载好的图片打回 loading 占位。
      _blockedFuture = DomainTrustService.instance.requiresImageBlock(
        widget.uri,
      );
      _confirmed = false;
    }
  }

  Future<void> _openPreview() async {
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageLightbox(
          imagePath: widget.uri.toString(),
          heroTag: _heroTag,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _blockedFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            snapshot.data == null) {
          return Container(
            constraints: const BoxConstraints(minHeight: 120, maxWidth: 320),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        }
        final blocked = snapshot.data!;
        if (blocked && !_confirmed) {
          return UntrustedImagePlaceholder(
            uri: widget.uri,
            onProceed: () => setState(() => _confirmed = true),
          );
        }
        return GestureDetector(
          onTap: _openPreview,
          child: Hero(
            tag: _heroTag,
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: DataSavingImage(
                  url: widget.uri.toString(),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
