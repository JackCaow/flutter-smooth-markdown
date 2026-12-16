# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.12.6] - 2026-12-16

### Added

- Optional `StreamTextReveal` fades in new graphemes and highlights the active line in `StreamMarkdown` and `StreamMarkdown.sliver`.
- Optional `MarkdownChatScrollController.followDuration` smooths incremental growth while following the latest content. Both effects default to off and respect reduced motion.

## [0.12.5] - 2026-12-10

### Fixed

- Enhanced code blocks keep their copy control available in Cupertino apps and other hosts without Material localizations.

## [0.12.4] - 2026-12-10

### Fixed

- Display equations that exceed the available width scroll horizontally. Short equations remain centered.
- Enhanced code blocks reserve a separate toolbar for the language and copy button so that controls do not obscure the source.

## [0.12.3] - 2026-12-10

### Fixed

- Allow `code_assets` and `hooks` 2.x so the native build hook can coexist with packages that require the newer asset protocol.

## [0.12.2] - 2026-12-10

### Fixed

- Rendered Markdown tables scroll horizontally when their columns exceed the available width.

## [0.12.1] - 2026-11-23

### Fixed

- Sliver readers keep their navigation controller when text selection changes. Search reveals matches inside collapsed details and horizontally scrolling code.
- Numbered citations preserve reference links. A live stream uses the current citation registry after the host replaces it.
- Formatted code and Mermaid editors paste literal text from rich clipboards. Unicode search highlights use the same matching rules as find and replace.
- Side-by-side diffs align replacements even when Git inserts a missing-newline note between the removed and added lines.
- Unified diffs preserve word-level changes and multiline syntax highlighting when Git inserts a missing-newline annotation between removed and added lines.

## [0.12.0] - 2026-11-20

### Added

- `MarkdownReaderController`, `MarkdownOutlineView` and `MarkdownReaderSearchBar` for static box and sliver readers. The outline tracks the active heading. Anchors and search results can reveal blocks outside the viewport.
- `MarkdownChatScrollController` follows streamed content, pauses when the reader scrolls into history and can jump back to the latest answer. `MarkdownCitationPlugin` and `MarkdownCitationScope` connect numbered inline references to app-provided sources, including sources received after the text.
- Side-by-side patch review and `MarkdownDiffView.sliver` for viewport-based row layout. Unified diffs and whole-patch selection remain available.
- Editor find-and-replace for individual matches or all occurrences in a single undo step. HTML clipboard content converts to editable Markdown. Bitmap paste supports embedded data URIs and a host-provided `onPasteImage` callback.

The new clipboard dependency requires Android API 23 or later. Flutter and Dart SDK constraints remain at 3.38 and 3.10 respectively.

## [0.11.0] - 2026-11-20

The main upgrades from 0.10.0 are viewport-based rendering for long documents, incremental parsing for streamed replies, and an embeddable viewer for unified diffs.

### Upgrade requirements

- The minimum Flutter SDK rises from 3.0 to 3.38 and the minimum Dart SDK from 3.0 to 3.10. Projects using earlier SDKs can stay on 0.10.0.
- Native source builds require Cargo, Rust and the target for each platform. The build hook compiles the vendored core offline. Web builds continue to use Dart.

### Added

- `SmoothMarkdown.sliver` for static documents and `StreamMarkdown.sliver` for live responses in a parent-owned `CustomScrollView`. Eligible views build the visible blocks and nearby scroll cache. Whole-document selection keeps the existing complete tree.
- Shared Rust core 0.2.0 for native batch and incremental parsing, host plugins, reference links, syntax highlighting, unified diffs and HTML export. Select `MarkdownParserBackend.legacyDart` to use the Dart parser.
- `MarkdownCodeView`, `MarkdownDiffView` and `MarkdownSyntaxTheme` extend the existing fenced-code highlighter with standalone source and patch views. Patches show old and new line numbers, syntax highlighting and word changes within paired lines. `diff dart` fences use the patch viewer, and custom code builders retain precedence.
- An example gallery with a long-document reader, offline field guide, streamable AI answers and a two-file code review. The long-document reader accepts pasted Markdown and includes the 435,200-unit benchmark sample.

### Changed

- In 0.10.0, `StreamMarkdown` reparsed the accumulated source on each update. Eligible Dart and Rust streams now retain completed blocks and reparse the changing tail. Compatibility checks handle table separators and plugin markers split across chunks. Native snapshots share unchanged node pages.
- Compatible large static documents can show initial blocks while parsing the full input on a worker isolate on native targets. Automatic parsing falls back to Dart above the native input limit, including streams that cross it during an append.
- Code and diff viewers preserve partial diff snippets and oversized source text.
- Improved Dart parsing of long aligned text and paragraphs containing CJK characters. Native parsing reduces UTF-16 transfers, intermediate allocations and repeated AST decoding.
- The parser and editor preserve compatibility paths for HTML, disclosures, ragged tables and in-progress whitespace edits. The existing box constructors and editor HTML-copy behavior remain available.

### Measured performance

On iPhone 17, switching from `SmoothMarkdown` to `SmoothMarkdown.sliver` on a 435,200-unit, 8,000-block document reduced time to the first visible heading from 749 to 52 ms with Dart and from 731 to 64 ms with Rust. Both slivers initially mounted 15 blocks. The comparison used one fresh process per configuration in the same profile build of the release candidate. [Measurements and methodology](https://github.com/JackCaow/flutter-smooth-markdown/blob/5ef6d34c91f06c2674802926101dc46f4f277551/benchmarks/static-document-results.md)

## [0.10.0] - 2026-09-18

### Added
- Basic native Mermaid state, class and ER diagram rendering, including state
  terminals, class member compartments, UML relationships and ER cardinalities.
  See [syntax coverage](https://github.com/JackCaow/flutter-smooth-markdown/blob/v0.10.0/docs/mermaid-structured-diagrams.md) for limitations.

### Fixed
- Self-loop arrowheads follow the curve tangent, with label space reserved
  between sibling nodes in all four layout directions.
- Mermaid routed-edge labels now follow their curves; self-loop and ER labels
  reserve space instead of overlapping nodes, cardinality markers or the canvas
  boundary. Dark-theme edge labels and subgraph titles remain readable.
- Mermaid subgraphs no longer leave external nodes at the origin; clusters and
  standalone nodes are ranked together in all four directions.
- Graph joins follow their longest incoming branch, and self transitions are
  rendered as loops instead of zero-length edges.

## [0.9.0] - 2026-07-17

### Added
- ✨ **HTML tag rendering** - Opt-in whitelist HTML support behind `MarkdownConfig(enableHtml: true)`: inline formatting tags (`b/strong`, `i/em`, `u/ins`, `s/del/strike`, `mark`, `sub`, `sup`, `kbd`, `code`, `br`), links and sized images (`a`, `img` with `width`/`height`), colored text (`font color/size`, `span style` safe subset), and block elements (`div`, `p`, `center`, `blockquote`, `hr`) with `align` attribute support. Unknown tags are stripped keeping their content; unclosed tags auto-close for streaming stability.
- ✨ **HTML AST nodes** - New `UnderlineNode`, `HighlightNode`, `SubscriptNode`, `SuperscriptNode`, `KbdNode`, `StyledSpanNode`, and `HtmlBlockNode` node types, plus optional `width`/`height` on `ImageNode`.
- ✨ **HTML theming** - New `underlineStyle`, `highlightStyle`, `kbdStyle`, `subscriptStyle`, and `superscriptStyle` fields on `MarkdownStyleSheet`, populated in the light and dark themes.
- 🔒 **HTML safety** - Tag whitelist, URL scheme validation for `href`/`src` (rejects `javascript:`, `data:`, etc.), safe style subset (color, background color, font size), bounded tag lexing, and nesting depth limits. HTML stays fully disabled by default.
- 🧪 **Tests** - Parser, renderer, integration, and streaming coverage for HTML rendering, including parse-cache isolation across configs and dual builder-registry registration.
- 📝 **HTML demo page** - New example page with an enable/disable toggle covering all supported tags.

### Fixed
- 🐛 **Details inline formatting** - Inline markdown (bold, italic, links) inside `<details>` bodies now renders instead of showing literal `**` markers.
- 🐛 **Parse cache config isolation** - The shared parse cache now keys on the HTML config so widgets with different `enableHtml` settings never reuse each other's ASTs.

### Improved
- ⚡ **Plain-text fast path** - Rewrote the inline parser's plain-text scanner (code-unit scan + single substring instead of per-character buffering), cutting typical-document parse time by ~20% for all content, HTML or not.
- ⚡ **HTML tag pre-filter** - `<` only breaks the text run when followed by a letter or `/`, so prose like `a < b` or `2<3` stays on the fast path; angle-bracket-heavy overhead drops from ~1.4x to ~1.15x.
- ⚡ **Zero-copy cache keys** - Separate parse caches per HTML config replace the prefixed-key string, removing an O(n) document copy per build for HTML-enabled widgets.

### Changed
- ⚠️ **Escape set** - `\<` is now a recognized CommonMark backslash escape (renders a literal `<`).

## [0.8.1] - 2026-07-07

### Added
- ✨ **Editor performance telemetry** - Added `onPerformanceSnapshot` for host apps to observe source size, block/segment counts, segment cache hits, retained segment keys, editor mode, IME composing state, search matches, and suggestion visibility.

### Fixed
- 🐛 **Editor composing stability** - Deferred semantic document reparsing while an IME composing range is active so formatted editing does not disrupt in-progress input.
- ⚡ **Formatted editor rebuilds** - Cached formatted block segmentation, pruned stale formatted segment keys, and avoided redundant search state rebuilds.

## [0.8.0] - 2026-07-06

### Added
- ✨ **Markdown editor** - Added `SmoothMarkdownEditor` with formatted/source/preview/split modes, formatting commands, slash commands, wikilinks, search, Markdown import/export callbacks, and Scratch-style example entry points.
- ✨ **Formatted range selection** - Added Shift-click and pointer-drag selection, copy, delete, and inline formatting support for top-level text blocks, blockquote children, nested list items, and table cell ranges.
- ✨ **Editor integration APIs** - Added stable controller APIs for save state, source selections, insertion/replacement, undo/redo, table helpers, mode control, toolbar customization, shortcuts, command interception, import/export, PDF export, and image picking callbacks.
- ✨ **Editor theming API** - Added `MarkdownEditorThemeData` so host apps can customize editor toolbar, suggestions, search panel, block chrome, table editing, source/preview panes, highlights, radii, and content padding.
- ✨ **Custom block editing** - Added custom block render/edit builders and image pick state hooks so apps can integrate app-specific blocks and upload flows without forking the editor.
- ✨ **Example editor preview** - Exposed the editor demo in the example app and added a direct Chrome preview entry point.
- 🎨 **Dark mode polish** - Adapted markdown rendering and editor preview chrome for dark themes.
- ⚡ **Formatted editor rendering** - Reduced unnecessary formatted editor rebuild work while keeping source, preview, search, and selection state synchronized.
- 🛡️ **Editor HTML export hardening** - Avoided protected-token collisions in copy/export HTML and tightened fenced code closing detection for longer fences.
- 🧪 **Experimental editor model entry point** - Added `flutter_smooth_markdown_editor_experimental.dart` for low-level Markdown codec and editor model helpers while the main package root exports the supported editor widgets, controller, semantic document, selection, and transaction APIs.
- 🧪 **Editor coverage** - Added document, controller, and widget tests for Markdown editing workflows.

### Fixed
- 🐛 **Formatted table editing** - Fixed table toolbar/body horizontal scrolling on narrow viewports and preserved table editability for wide tables.
- 🐛 **Code block editing** - Fixed formatted code blocks so code content edits update the underlying Markdown source.
- 🐛 **Block math editing** - Fixed formatted block math rendering and edit flows for supported math blocks.

## [0.7.4] - 2026-06-17

### Added
- ✨ **Selection controller** - Added `SmoothSelectionController` plus `SmoothMarkdown.selectionController` / `StreamMarkdown.selectionController` as the recommended programmatic selection API. Existing `selectableRegionKey` access remains supported for advanced integrations.
- 🧪 **Tests** - Added coverage for controller attach/detach lifecycle, controller-driven `selectAll`, `StreamMarkdown.selectionController` passthrough, and `selectParagraphAt` clearing an active select-all from padding-adjacent press points.

## [0.7.3] - 2026-06-16

### Changed
- ⚠️ **Selection API (minor breaking)** - `selectable: true` now wraps content in a new `SmoothSelectionRegion` (wraps `SelectableRegion` via composition). `selectableRegionKey` is now typed `GlobalKey<SmoothSelectionRegionState>` (was `GlobalKey<SelectableRegionState>`); `contextMenuBuilder`'s state parameter is now `SmoothSelectionRegionState`. Existing calls (`selectAll`, `contextMenuButtonItems`, `contextMenuAnchors`) work unchanged.
- ⚠️ **Selection controls** - Switched the internal selection controls to the platform-specific handle controls used by `SelectionArea`, so that the user-provided `contextMenuBuilder` is actually consulted by the framework (previously it was never invoked).

### Added
- ✨ **Programmatic selection** - `SmoothSelectionRegionState` exposes `dispatchEvent(SelectionEvent)` (forward any `SelectionEvent`, e.g. `SelectAllSelectionEvent`, to the inner `SelectionContainer`) and `registrar` / `innerRegionState` for advanced control. See README → Programmatic Selection.
- ✨ **Press-positioned selection** - `SmoothSelectionRegionState.selectWordAt(Offset)` / `selectParagraphAt(Offset)` select the word/paragraph under a press point (e.g. a long-press menu's "select text" action) with handles + toolbar, instead of selecting the whole document.
- 🧪 **Tests** - New `test/widgets/smooth_selection_region_test.dart` covering programmatic select-all, `dispatchEvent(SelectAllSelectionEvent)`, registrar exposure, custom `contextMenuBuilder`, and press-positioned word/paragraph selection.

### Fixed
- 🐛 **Custom context menu never shown** - `contextMenuBuilder` was ignored because the legacy `materialTextSelectionControls` path bypasses it; now routed correctly via `materialTextSelectionHandleControls`.
- 🐛 **Example "选择文字" no-op** - `conversation_list_demo` `_triggerSelectAll` relied on a select-all context-menu button that does not exist before any selection exists; replaced with a direct `selectAll(SelectionChangedCause.toolbar)` call (which also reliably summons handles + toolbar).

## [0.7.2] - 2026-04-01

### Fixed
- 🐛 **StreamMarkdown memory leak** - Store and cancel `StreamSubscription` in `dispose()` and on stream change; replace `Future.delayed` throttle with cancellable `Timer`
- 🐛 **StreamMarkdown error handling** - Implement `errorBuilder` support with proper error state management
- 🐛 **Future.delayed leak** in `EnhancedCodeBlockBuilder` and `ArtifactBuilder` - Replace with `Timer` and cancel in `dispose()`
- 🐛 **Selectable text inconsistency** - Fix inverted selectable/non-selectable logic in code block builder when syntax highlighting is off
- 🐛 **Footnote newline loss** - Fix `contentLines.join(' ')` → `join('\n')` to preserve line breaks in multi-line footnotes
- 🐛 **Link/image URL parentheses** - Support nested parentheses in URLs (e.g. `[wiki](https://en.wikipedia.org/wiki/Dart_(language))`)

### Added
- ✨ **Backslash escape support** - CommonMark-compliant `\*`, `\[`, `\]`, `` \` ``, `\~`, `\$`, `\\` etc.
- ♿ **Accessibility semantics** - Add `Semantics` wrappers to links (`link: true`) and images (`image: true`) for screen reader support
- 🧪 **New tests** - 43 new tests covering Math formulas, footnotes, StreamMarkdown widget, backslash escapes, URL parentheses nesting, and recursion depth limits

### Improved
- ⚡ **RegExp performance** - Extract 11 regex patterns to `static final` constants in `BlockParser`, avoiding recompilation on every call
- ⚡ **Recursion depth limit** - Add `_maxDepth = 16` to `InlineParser` to prevent stack overflow on deeply nested input
- 🎨 **Theme consistency** - Replace 6 hard-coded hex colors in `ArtifactBuilder` with `Theme.of(context).colorScheme` tokens
- 🧹 **Magic number cleanup** - Replace `substring(9)` with `substring('<summary>'.length)` in details block parser
- 🏷️ **README badges** - Add GitHub stars, forks, issues, license, Flutter, and Dart shields.io badges

## [0.7.1] - 2026-02-12

### Added
- 📊 **Mermaid XY Chart Support** - Bar and line chart rendering
  - `XYChartData` model with series, axes, categories, and orientation
  - `XYChartParser` for parsing `xychart-beta` / `xychart` syntax
  - `XYChartPainter` for native Flutter rendering with bar and line series
  - Support for categorical x-axis (`[Q1, Q2, Q3, Q4]`) and numeric range (`0 --> 100`)
  - Support for mixed bar + line series in a single chart
  - Grouped bar layout for multiple bar series
  - Chart title, axis titles, and axis labels
  - Horizontal orientation support (`xychart-beta horizontal`)
  - Quoted category labels (`["Q1 2024", "Q2 2024"]`)
  - Negative and decimal values
  - Horizontal grid lines for readability
  - Responsive layout with mobile/tablet/desktop support
  - 3 XY chart examples in demo app
  - 15 unit tests covering parsing and data model

### Fixed
- 🐛 **XY Chart Y-axis scaling** - Fixed `_roundUpToNice` using proper `log10` math instead of string length heuristic

## [0.7.0] - 2026-02-12

### Added
- **Selectable Text Enhancement** - Selection handles now work across non-text blocks
  - Transparent selectable overlay on image-only paragraphs for handle anchoring
  - `DefaultSelectionStyle` with transparent selection color to hide overlay artifacts
  - Automatic clipboard filtering to remove overlay placeholder content on copy
  - Supports both context menu copy and keyboard shortcut (Cmd/Ctrl+C)
- **Image Tap Callback** - New `onTapImage` API for handling image taps
  - `SmoothMarkdown.onTapImage` and `StreamMarkdown.onTapImage` parameters
  - Callback receives `url`, `alt`, and `title` for full image context
  - Works with all image types: network, asset, SVG
  - Compatible with selectable mode (`IgnorePointer` on overlay preserves tap events)

## [0.6.1] - 2026-01-07

### Added
- 📊 **Mermaid Radar Chart Support** - Full radar chart diagram rendering
  - `RadarChartData` model with axes, curves, and configuration options
  - `RadarParser` for parsing Mermaid radar-beta syntax
  - `RadarPainter` for native Flutter rendering with polygon/circle graticules
  - Support for multiple data curves with customizable colors
  - Support for labeled axes (e.g., `axis A["Label A"]`)
  - Support for labeled curves (e.g., `curve c1["Dataset 1"]`)
  - Configuration options: title, showLegend, max, min, graticule (circle/polygon), ticks
  - Full Unicode support including Chinese characters (编程, 设计, etc.)
  - 3 comprehensive radar chart examples in demo app
  - Responsive layout with mobile/tablet/desktop support
  - 14 unit tests covering parsing and data model functionality

### Fixed
- 🐛 **Radar Chart Parsing** - Fixed Unicode character support
  - Changed regex from `\w+` to `.+?` to support non-ASCII characters
  - Now correctly parses Chinese labels (张三, 李四, etc.)
  - Fixed demo app code examples with proper string formatting

### Improved
- Enhanced demo app sidebar with dedicated "Radar Chart" section
- Updated README with radar chart examples and features
- Comprehensive test coverage for Chinese/Unicode label parsing

## [0.6.0] - 2026-01-06

### Added
- ✨ **Header Inline Formatting** - Headers now support all inline formats
  - Headers (H1-H6) can now contain **bold**, *italic*, `code`, [links](url), and ~~strikethrough~~
  - Works with both standard and enhanced header builders
  - Example: `## 📝 **My Suggestion**` renders with proper bold formatting
  - Added comprehensive test coverage for header inline formatting
  - Updated demo examples to showcase the feature

- 📊 **Mermaid Kanban Support** - Full Kanban board diagram rendering
  - `KanbanChartData` model with columns, tasks, and WIP limits
  - `KanbanParser` for parsing Kanban syntax with YAML frontmatter support
  - `KanbanPainter` for native Flutter rendering with card-style design
  - Support for task priorities, assignments, and ticket IDs
  - Visual WIP limit indicators with color-coded warnings
  - 6 comprehensive Kanban examples in demo app
  - Responsive layout for mobile, tablet, and desktop

### Fixed
- 🐛 **Mermaid YAML Frontmatter** - Fixed diagram type detection with YAML config
  - Kanban diagrams with YAML frontmatter now parse correctly
  - Type detection now skips YAML blocks to find actual diagram type
  - Added integration tests for YAML frontmatter support

### Improved
- Enhanced demo app with new header formatting examples
- Better documentation for inline formatting features
- Improved test coverage for parser and renderer components

## [0.5.2] - 2025-12-04

### Added
- 📅 **Mermaid Timeline Support** - Timeline diagram rendering
  - `TimelineChartData` model with sections, periods, and events
  - `TimelineParser` for parsing timeline syntax
  - `TimelinePainter` for native Flutter rendering
  - Support for timeline titles and period labels
  - Multiple events per period
  - 5 new timeline examples in demo app

### Fixed
- 🎯 **Mermaid Diagram Centering** - Fixed initial position not centered
  - Auto-scale diagram to fit viewport while maintaining aspect ratio
  - Proper centering calculation for InteractiveMermaidDiagram
  - Diagram now displays centered on initial load

### Improved
- Better UX for interactive diagrams with smart initial zoom level

## [0.5.1] - 2025-11-26

### Added
- 🎯 **Mermaid Diagram Interactive Mode** - Pan/zoom support for embedded Mermaid diagrams
  - Adaptive height based on diagram content (no fixed 400px)
  - Two-phase rendering: measure first, then apply InteractiveViewer
  - Zoom range: 0.5x to 3.0x scale
  - Infinite boundary margin for free pan/drag movement

### Improved
- 📊 **MermaidBuilder** - Enhanced diagram rendering in markdown
  - `_ScrollableMermaidDiagram` now auto-measures diagram height
  - `_EnhancedMermaidContainer._buildDiagramView()` with same adaptive behavior
  - Better UX for Complex Example demo with all 4 Mermaid types

### Fixed
- Fixed lint warning for unnecessary double literal (5.0 → 5)

## [0.5.0] - 2025-11-26

### Added
- 📊 **Mermaid Gantt Chart Support** - Complete Gantt chart diagram rendering
  - `GanttTask` model with id, name, start/end dates, status, and dependencies
  - `GanttSection` for organizing tasks into groups
  - `GanttChartData` for complete chart configuration
  - Task status support: `done`, `active`, `critical`, `milestone`, `normal`
  - Task dependencies with `after` keyword
  - Multiple date formats and duration formats (30d, 2w, 1M)
  - Timeline header with automatic day/week/month view switching
  - Today marker line
  - Responsive layout support for mobile/tablet/desktop

- 🎨 **Gantt Chart Painter** - Native Flutter rendering
  - Color-coded task bars by status
  - Diamond markers for milestones
  - Section-based alternating row backgrounds
  - Grid lines and timeline headers

- 📱 **Mermaid Demo Updates** - 4 new Gantt chart examples
  - Basic Gantt chart
  - Gantt chart with sections
  - Task status demonstration
  - Product release timeline

### Changed
- Updated topics in pubspec.yaml to include `mermaid` and `charts`
- Added `DiagramType.ganttChart` to diagram type enum
- Integrated Gantt parser and painter into MermaidDiagram widget

### Tests
- 13 comprehensive Gantt chart tests covering parser, data model, and integration

## [0.4.1] - 2025-11-26

### Fixed
- 📝 Fixed package description length to meet pub.dev requirements (60-180 characters)

## [0.4.0] - 2025-11-25

### Added
- 🔌 **Plugin System** - Extensible parser plugins for custom markdown syntax
  - `ParserPluginRegistry` for managing and registering plugins
  - `BlockParserPlugin` and `InlineParserPlugin` base classes
  - Built-in plugins: `MentionPlugin`, `HashtagPlugin`, `EmojiPlugin`, `AdmonitionPlugin`
  - Full documentation in `doc/插件系统.md`

- 🤖 **AI Chat Plugins** - Specialized plugins for AI response parsing
  - `ThinkingPlugin` - Parse `<thinking>` blocks for AI reasoning process
  - `ArtifactPlugin` - Parse `<artifact>` blocks for code/document artifacts
  - `ToolCallPlugin` - Parse `<tool_use>` blocks for AI tool invocations
  - Custom widget builders: `ThinkingBuilder`, `ArtifactBuilder`, `ToolCallBuilder`

- 🎯 **AI Chat Demo** - Production-ready AI chat interface
  - Qwen3 Max model integration with thinking mode (`enable_thinking`)
  - Real-time streaming response with SSE support
  - Model selection dropdown (Qwen3 Max, Qwen Max, Qwen Plus, Qwen Turbo)
  - Thinking mode toggle for Qwen3 models
  - Quick prompt buttons for testing AI plugins
  - Dark/light theme support

- 🔐 **Environment Variables** - Secure API key management
  - `.env` file support via `flutter_dotenv`
  - API keys excluded from version control

### Changed
- Enhanced `SmoothMarkdown` and `StreamMarkdown` widgets to accept `plugins` parameter
- Updated example app with AI Chat Demo entry

### Documentation
- Added plugin system documentation (`doc/插件系统.md`)
- Updated README with plugin system and AI chat features
- Added code examples for custom plugin creation

## [0.3.2] - 2025-11-20

### Added
- ✅ **Details & Summary Support** - Collapsible content sections with interactive expand/collapse
  - Support for HTML `<details>` and `<summary>` tags
  - Automatic parsing of nested markdown content
  - Click-to-expand/collapse functionality with animated arrow icons
  - Default open state via `open` attribute
  - Seamless integration with both standard and enhanced component modes

### Implementation
- Added `DetailsNode` to AST for representing collapsible sections
- Implemented `DetailsBuilder` widget with stateful expand/collapse behavior
- Parser logic for `<details>` and `<summary>` HTML tags
- Registered builder in both default and enhanced component registries
- Comprehensive test coverage (11 parser tests + 7 renderer tests)

### Examples
```markdown
<details>
<summary>Click to expand</summary>
Hidden content that shows on click
</details>

<details open>
<summary>Expanded by default</summary>
This section starts expanded
</details>
```

## [0.3.1] - 2025-11-18

### Fixed
- 🐛 **Table rendering crash** - Fixed "irregular row lengths" error
  - Tables with inconsistent column counts now render correctly
  - Automatically fills missing cells with empty content
  - Calculates correct column count from headers, alignments, and data rows
  - Handles edge cases (empty tables, varying row lengths)

### Technical Details
- Improved table column count calculation logic in `TableBuilder`
- Replaced problematic `double.infinity.toInt()` with safe max calculation
- Added defensive checks to ensure at least 1 column in all tables

## [0.3.0] - 2025-11-18

### 🚀 Major Performance Improvements
- **32x Faster Rendering** - LRU parse cache dramatically improves performance
- **Smooth Scrolling** - 60 FPS in chat/list scenarios with 50+ messages
- **Memory Efficient** - Smart caching with automatic eviction

### Added
- ✅ **MarkdownParseCache** - LRU cache for parsed AST nodes
  - Cache hit: ~0.1ms vs ~3.6ms parsing (32x faster)
  - Configurable size (default: 100 entries)
  - Automatic LRU eviction
  - Cache statistics API
- ✅ **SmoothMarkdown enhancements**:
  - `enableCache` parameter (default: true) - Enable/disable parse caching
  - `useRepaintBoundary` parameter (default: true) - Isolate widget repaints
  - `SmoothMarkdown.clearCache()` - Clear global cache
  - `SmoothMarkdown.cacheStatistics` - Get cache usage stats
- ✅ **StreamMarkdown optimizations**:
  - Throttling mechanism (50ms) - Batch rapid stream updates
  - Automatic RepaintBoundary - Reduce overdraw
  - Smart cache management - Disable cache for streaming content
- ✅ **Performance Testing**:
  - Comprehensive cache performance tests (8 test cases)
  - Benchmark results included in documentation
  - Chat scenario simulation tests
- ✅ **Chat List Demo** - Production-ready chat interface example
  - ChatGPT-like UI with message bubbles
  - Real-time AI streaming responses
  - Dark/light theme support
  - Performance optimizations showcase
  - Cache statistics viewer

### Documentation
- 📚 Complete performance optimization guide (`doc/AI聊天列表性能优化.md`)
- 📊 Performance benchmarks and comparisons
- 💡 Best practices for list/chat scenarios
- 🎯 Optimization implementation summary (`doc/性能优化总结.md`)

### Performance Impact
- **List Scrolling**: 45 FPS → 60 FPS (+33%)
- **Repeated Rendering**: 3.6ms → 0.11ms (32x faster)
- **Chat Scenario**: 99.5% cache hit rate
- **Memory Overhead**: ~50KB per cached entry

### Breaking Changes
None - All optimizations are opt-in or enabled by default without breaking existing code.

## [0.2.0] - 2025-11-18

### Major Improvements
- 📚 **Complete API Documentation** - Comprehensive dartdoc for all public APIs
- 🎯 **Developer Experience** - Significantly improved IDE code completion
- 📖 **Production Ready** - Professional-grade documentation quality

### Added
- Extensive documentation for SmoothMarkdown and StreamMarkdown widgets
- Complete MarkdownStyleSheet documentation with all factory methods
- Detailed MarkdownConfig documentation with security and performance notes
- Full MarkdownRenderer documentation including custom builder examples
- Multiple code examples and usage scenarios throughout the codebase
- Performance considerations and best practices in documentation
- Cross-references between related classes for better navigation

### Improved
- API documentation quality elevated to production standards
- Better IDE experience with detailed parameter descriptions
- Structured documentation with clear sections and examples
- Enhanced developer onboarding experience

## [0.1.9] - 2025-11-18

### Added
- Comprehensive dartdoc documentation for all public APIs
- Detailed documentation for core widgets (SmoothMarkdown, StreamMarkdown)
- Complete documentation for MarkdownStyleSheet with all factory methods
- Extensive documentation for MarkdownConfig with security and performance notes
- Full documentation for MarkdownRenderer including custom builder examples
- Multiple code examples and usage scenarios for each API
- Performance considerations and best practices throughout

### Improved
- API documentation quality significantly enhanced
- Better IDE code completion experience with detailed parameter descriptions
- Added "See also" cross-references between related classes
- Structured documentation with sections for features, usage, and examples

## [0.1.8] - 2025-11-18

### Removed
- Removed unused `markdown: ^7.0.0` dependency (package uses custom parser implementation)

### Changed
- Reduced package size by removing unnecessary dependencies

## [0.1.7] - 2025-11-18

### Changed
- Package maintenance release
- Ensure all documentation is synchronized

## [0.1.6] - 2024-11-18

### Changed
- Enhanced package description with more keywords for better discoverability
- Added topics/tags to pubspec.yaml (markdown, renderer, syntax-highlighting, latex, streaming, widget, ui)
- Added pub.dev badges to README
- Added use cases section to README
- Added keywords section for SEO optimization

## [0.1.5] - 2024-11-18

### Documentation
- Updated installation instructions to reference version 0.1.4
- Ensured README shows latest version for new users

## [0.1.4] - 2024-11-18

### Changed
- Adjusted README screenshot display size to 600px width for better readability

## [0.1.3] - 2024-11-18

### Added
- Demo screenshots showcasing package features:
  - Main interface (main.jpg)
  - Code blocks with syntax highlighting (code.jpg)
  - LaTeX math formula rendering (latx.jpg)
  - Streaming markdown rendering (streaming.gif)

### Documentation
- Updated README with actual demo screenshots
- Improved visual presentation of package capabilities

## [0.1.2] - 2024-11-18

### Documentation
- Replaced example.com placeholder image links with real, working URLs
- Added Demo section showcasing package features
- Created screenshots directory structure for future demo images
- Updated image examples with Flutter logo and SVG icon
- Added streaming support to features list in README

## [0.1.1] - 2024-11-18

### Documentation
- Updated README to reflect Phase 4 (Stream support) completion status
- Clarified that streaming functionality is fully implemented with StreamMarkdown widget
- Added streaming demo reference in roadmap

## [0.1.0] - 2024-11-18

### Added
- Initial release of Flutter Smooth Markdown
- AST-based markdown parser with full CommonMark support
- Widget builder system for extensible rendering
- Built-in themes: Default (Light/Dark), GitHub (Light/Dark), VS Code (Light/Dark)
- Enhanced UI components:
  - Code blocks with syntax highlighting and copy functionality
  - Blockquotes with gradient backgrounds and quote icons
  - Links with hover animations and external indicators
  - Headers with decorative accents
- Basic markdown syntax support:
  - Headers (H1-H6)
  - Text formatting (bold, italic, strikethrough, inline code)
  - Lists (ordered, unordered, task lists)
  - Code blocks with syntax highlighting
  - Links and images
  - Blockquotes
  - Horizontal rules
- Customizable style sheets with theme inheritance
- Example application demonstrating all features
- Comprehensive documentation in Chinese

### Technical
- Minimum SDK version: Dart >=3.0.0, Flutter >=3.0.0
- Dependencies:
  - markdown: ^7.0.0
  - flutter_highlight: ^0.7.0
  - cached_network_image: ^3.3.0
  - url_launcher: ^6.2.0
  - flutter_math_fork: ^0.7.2
  - flutter_svg: ^2.0.10+1
- 87+ unit tests with comprehensive coverage
- Flutter lints enabled for code quality

[Unreleased]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.12.6...HEAD
[0.12.6]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.12.5...v0.12.6
[0.12.5]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.12.4...v0.12.5
[0.12.4]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.12.3...v0.12.4
[0.12.3]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.12.2...v0.12.3
[0.12.2]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.12.1...v0.12.2
[0.12.1]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.12.0...v0.12.1
[0.12.0]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.11.0...v0.12.0
[0.11.0]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.10.0...v0.11.0
[0.10.0]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.9.0...v0.10.0
[0.8.0]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.7.4...v0.8.0
[0.7.4]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.7.3...v0.7.4
[0.7.3]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.7.2...v0.7.3
[0.1.8]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.1.7...v0.1.8
[0.1.7]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.1.6...v0.1.7
[0.1.6]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.1.5...v0.1.6
[0.1.5]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.1.4...v0.1.5
[0.1.4]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.1.3...v0.1.4
[0.1.3]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.1.2...v0.1.3
[0.1.2]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/JackCaow/flutter-smooth-markdown/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/JackCaow/flutter-smooth-markdown/releases/tag/v0.1.0
