/// A high-performance Flutter package for smooth markdown rendering with streaming support
library;

// Shared-core highlighting and diff API.
export 'src/rust/markdown_core.dart';

// Export configuration
export 'src/config/markdown_config.dart';
export 'src/config/style_sheet.dart';
export 'src/config/syntax_theme.dart' show MarkdownSyntaxTheme;

// Export editor
export 'src/editor/document/markdown_document.dart';
export 'src/editor/document/markdown_document_editor.dart';
export 'src/editor/markdown_editor_clipboard.dart'
    show
        MarkdownClipboardImage,
        MarkdownClipboardContent,
        MarkdownPasteImageCallback;
export 'src/editor/markdown_editor_command.dart';
export 'src/editor/markdown_editor_controller.dart';
export 'src/editor/markdown_editor_export.dart';
export 'src/editor/wikilink.dart';

// Export Mermaid renderer
export 'src/mermaid/mermaid.dart';

// Export AST nodes
export 'src/parser/ast/html_nodes.dart';
export 'src/parser/ast/markdown_node.dart';

// Export parser
export 'src/parser/markdown_parser.dart'
    show MarkdownParser, MarkdownParserBackend;
export 'src/parser/parse_cache.dart';

// Export plugin system
export 'src/parser/parser_plugin.dart';

// Export built-in plugins
export 'src/parser/plugins/admonition_plugin.dart';
export 'src/parser/plugins/artifact_plugin.dart';
export 'src/parser/plugins/citation_plugin.dart'
    show MarkdownCitationNode, MarkdownCitationPlugin;
export 'src/parser/plugins/emoji_plugin.dart';
export 'src/parser/plugins/hashtag_plugin.dart';
export 'src/parser/plugins/mention_plugin.dart';
export 'src/parser/plugins/mermaid_plugin.dart';
export 'src/parser/plugins/thinking_plugin.dart';
export 'src/parser/plugins/tool_call_plugin.dart';

// Export renderer
export 'src/renderer/builders/artifact_builder.dart';
export 'src/renderer/builders/block_math_builder.dart';
export 'src/renderer/builders/details_builder.dart';
export 'src/renderer/builders/enhanced_blockquote_builder.dart';
export 'src/renderer/builders/enhanced_code_block_builder.dart';
export 'src/renderer/builders/enhanced_header_builder.dart';
export 'src/renderer/builders/enhanced_link_builder.dart';
export 'src/renderer/builders/html_block_builder.dart';
export 'src/renderer/builders/html_inline_builder.dart';
export 'src/renderer/builders/inline_math_builder.dart';
export 'src/renderer/builders/mermaid_builder.dart';
export 'src/renderer/builders/thinking_builder.dart';
export 'src/renderer/builders/tool_call_builder.dart';
export 'src/renderer/markdown_renderer.dart';
export 'src/renderer/stream_text_reveal.dart' show StreamTextReveal;
export 'src/renderer/widget_builder.dart';

// Export widgets
export 'widgets/markdown_citations.dart';
export 'widgets/markdown_chat_scroll.dart';
export 'widgets/markdown_code_view.dart' show MarkdownCodeView;
export 'widgets/markdown_diff_view.dart';
export 'widgets/smooth_markdown.dart';
export 'widgets/smooth_markdown_editor.dart';
export 'widgets/smooth_selection_region.dart';
export 'widgets/stream_markdown.dart';
