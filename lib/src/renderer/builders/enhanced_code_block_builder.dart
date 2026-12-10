import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/style_sheet.dart';
import '../../config/syntax_theme.dart';
import '../../rust/markdown_core.dart';
import '../../../widgets/markdown_diff_view.dart';
import '../../parser/ast/markdown_node.dart';
import '../widget_builder.dart';

/// Enhanced builder for code block nodes with copy button and language tag
class EnhancedCodeBlockBuilder extends MarkdownWidgetBuilder {
  /// Creates a new enhanced code block builder
  const EnhancedCodeBlockBuilder({
    this.showCopyButton = true,
    this.showLanguageTag = true,
    this.enableSyntaxHighlighting = true,
  });

  final bool showCopyButton;
  final bool showLanguageTag;
  final bool enableSyntaxHighlighting;

  @override
  bool canBuild(MarkdownNode node) => node is CodeBlockNode;

  @override
  Widget build(
    MarkdownNode node,
    MarkdownStyleSheet styleSheet,
    MarkdownRenderContext context,
  ) {
    final codeBlockNode = node as CodeBlockNode;

    // Use custom builder if provided
    if (context.codeBuilder != null) {
      return context.codeBuilder!(codeBlockNode.code, codeBlockNode.language);
    }

    return _EnhancedCodeBlockWidget(
      code: codeBlockNode.code,
      language: codeBlockNode.language,
      styleSheet: styleSheet,
      showCopyButton: showCopyButton,
      showLanguageTag: showLanguageTag,
      enableSyntaxHighlighting:
          enableSyntaxHighlighting && context.enableCodeHighlight,
      syntaxTheme: context.syntaxTheme,
      info: codeBlockNode.info,
      selectable: context.selectable,
    );
  }
}

class _EnhancedCodeBlockWidget extends StatefulWidget {
  const _EnhancedCodeBlockWidget({
    required this.code,
    required this.language,
    required this.styleSheet,
    required this.showCopyButton,
    required this.showLanguageTag,
    required this.enableSyntaxHighlighting,
    this.selectable = false,
    this.syntaxTheme,
    this.info,
  });

  final String code;
  final String? language;
  final MarkdownStyleSheet styleSheet;
  final bool showCopyButton;
  final bool showLanguageTag;
  final bool enableSyntaxHighlighting;
  final bool selectable;
  final MarkdownSyntaxTheme? syntaxTheme;
  final String? info;

  @override
  State<_EnhancedCodeBlockWidget> createState() =>
      _EnhancedCodeBlockWidgetState();
}

class _EnhancedCodeBlockWidgetState extends State<_EnhancedCodeBlockWidget> {
  bool _copied = false;
  Timer? _copyResetTimer;

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() {
      _copied = true;
    });

    // Reset copied state after 2 seconds
    _copyResetTimer?.cancel();
    _copyResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _copyResetTimer?.cancel();
    super.dispose();
  }

  Widget _buildCodeContent(BuildContext context) {
    if (widget.enableSyntaxHighlighting && widget.language == 'diff') {
      final parts = widget.info?.split(RegExp(r'\s+')) ?? [];
      return MarkdownDiffView(
        patch: widget.code,
        language: parts.length > 1 ? parts[1] : 'plaintext',
        selectable: false,
        syntaxTheme: widget.syntaxTheme,
        textStyle: widget.styleSheet.codeBlockStyle,
        padding: EdgeInsets.zero,
      );
    }
    final hasHighlighting =
        widget.enableSyntaxHighlighting && widget.language != null;

    if (hasHighlighting) {
      final tokens = MarkdownCore.highlightedCode(
        widget.code,
        language: widget.language!,
      );
      final spans =
          highlightedCodeSpan(
            widget.code,
            tokens,
            widget.syntaxTheme ??
                MarkdownSyntaxTheme.fromBrightness(
                  Theme.of(context).brightness,
                ),
          ).children ??
          [];
      final textSpan = TextSpan(
        style: widget.styleSheet.codeBlockStyle,
        children: spans,
      );

      if (widget.selectable) {
        return Text.rich(textSpan);
      }
      return RichText(text: textSpan);
    }

    if (widget.selectable) {
      return Text.rich(
        TextSpan(text: widget.code, style: widget.styleSheet.codeBlockStyle),
      );
    }
    return Text(widget.code, style: widget.styleSheet.codeBlockStyle);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = widget.showLanguageTag ? widget.language : null;
    final copyLabel = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    )?.copyButtonLabel;
    return DecoratedBox(
      decoration:
          widget.styleSheet.codeBlockDecoration ?? const BoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (language != null || widget.showCopyButton)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      language?.toUpperCase() ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (widget.showCopyButton)
                    Material(
                      type: MaterialType.transparency,
                      child: IconButton(
                        tooltip: copyLabel ?? 'Copy',
                        onPressed: _copyToClipboard,
                        constraints: const BoxConstraints.tightFor(
                          width: 48,
                          height: 48,
                        ),
                        icon: Icon(
                          _copied ? Icons.check : Icons.content_copy,
                          size: 16,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: widget.styleSheet.codeBlockPadding ?? EdgeInsets.zero,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _buildCodeContent(context),
            ),
          ),
        ],
      ),
    );
  }
}
