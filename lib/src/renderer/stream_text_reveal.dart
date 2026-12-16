import 'dart:math' as math;
import 'dart:ui' show ClipOp;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../config/style_sheet.dart';
import '../parser/ast/markdown_node.dart';
import 'builders/paragraph_builder.dart';
import 'widget_builder.dart';

/// Opt-in paint effect for the last prose paragraph of a `StreamMarkdown`.
///
/// New grapheme clusters fade in with overlapping starts. The optional light
/// follows the current line, without changing the paragraph's measured size.
/// The host keeps control of scrolling. Static Markdown is unaffected.
@immutable
class StreamTextReveal {
  /// Creates a reveal with a bounded catch-up time for bursty streams.
  const StreamTextReveal({
    this.fadeDuration = const Duration(milliseconds: 190),
    this.stagger = const Duration(milliseconds: 32),
    this.glowColor = const Color(0x66FFFFFF),
  });

  /// Time for an individual grapheme to become fully opaque.
  final Duration fadeDuration;

  /// Maximum interval between adjacent starts. Bursts shorten this interval.
  final Duration stagger;

  /// Tint applied only to glyphs on the active line. Set to null for fade only.
  final Color? glowColor;
}

/// Internal marker for the box, sliver and compatibility rendering paths.
class StreamRevealScope extends InheritedWidget {
  const StreamRevealScope({
    super.key,
    required this.source,
    required this.options,
    required this.published,
    required super.child,
  });

  final String source;
  final StreamTextReveal? options;
  final Duration published;

  @override
  bool updateShouldNotify(StreamRevealScope oldWidget) =>
      options != oldWidget.options || published != oldWidget.published;
}

/// Only decorate the built-in trailing paragraph, never custom blocks.
class StreamParagraphBuilder extends ParagraphBuilder {
  const StreamParagraphBuilder(this.last, this.options, this.published);

  final ParagraphNode last;
  final StreamTextReveal options;
  final Duration published;

  @override
  Widget build(
    MarkdownNode node,
    MarkdownStyleSheet styleSheet,
    MarkdownRenderContext context,
  ) {
    final child = super.build(node, styleSheet, context);
    if (!identical(node, last) ||
        child is! RichText ||
        child.text
            .toPlainText(includeSemanticsLabels: false)
            .contains('\uFFFC')) {
      return child;
    }
    return _Reveal(options: options, published: published, child: child);
  }
}

class _Reveal extends StatefulWidget {
  const _Reveal({
    required this.options,
    required this.published,
    required this.child,
  });
  final StreamTextReveal options;
  final Duration published;
  final RichText child;

  @override
  State<_Reveal> createState() => _RevealState();
}

typedef _Timing = ({int end, int start});

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this);
  final _starts = <int, _Timing>{};
  String _previous = '';
  int _lastStart = 0;
  int _interval = 72;

  @override
  void initState() {
    super.initState();
    _schedule(null);
  }

  @override
  void didUpdateWidget(_Reveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.published != widget.published) _schedule(oldWidget.published);
  }

  void _schedule(Duration? previous) {
    final text = widget.child.text.toPlainText(includeSemanticsLabels: false);
    final now = widget.published.inMilliseconds;
    // Completing an inline delimiter can change an earlier span. Preserve
    // the already visible prefix instead of fading the whole paragraph again.
    var prefix = 0;
    final limit = math.min(text.length, _previous.length);
    while (prefix < limit &&
        text.codeUnitAt(prefix) == _previous.codeUnitAt(prefix)) {
      prefix++;
    }
    _previous = text;
    _starts.removeWhere((_, timing) => timing.end > prefix);
    final options = widget.options;
    final fade = options.fadeDuration.inMilliseconds;
    _starts.removeWhere((_, timing) => now - timing.start >= fade);
    if (previous != null) {
      final gap = now - previous.inMilliseconds;
      _interval = gap > 300
          ? 72
          : math.min(150, (_interval * .65 + gap * .35).round());
    }
    // Bound work on reconnect or a very large first packet. Never split an
    // emoji, surrogate pair or base character from its combining marks.
    final tail = text.characters.takeLast(80);
    var offset = text.length - tail.string.length;
    _starts.removeWhere((i, _) => i < offset);
    final added = text.substring(prefix).characters.takeLast(80).length;
    final step = math.min(
      options.stagger.inMilliseconds.clamp(0, 1000).toDouble(),
      _interval / math.max(1, added),
    );
    final first = math.max(now, math.min(now + 32, _lastStart + step.round()));
    var index = 0;
    for (final cluster in tail) {
      final end = offset + cluster.length;
      if (end > prefix) {
        _lastStart = first + (step * index++).round();
        _starts[offset] = (end: end, start: _lastStart);
      }
      offset = end;
    }
    // Sliver children can mount much later than the publication they render.
    final remaining =
        Duration(milliseconds: _lastStart) +
        options.fadeDuration -
        SchedulerBinding.instance.currentFrameTimeStamp;
    if (remaining > Duration.zero && _starts.isNotEmpty) {
      _pulse.duration = remaining;
      _pulse.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) => _PaintReveal(
    pulse: _pulse,
    options: widget.options,
    starts: _starts,
    child: widget.child,
  );

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }
}

class _PaintReveal extends SingleChildRenderObjectWidget {
  const _PaintReveal({
    required this.pulse,
    required this.starts,
    required this.options,
    required super.child,
  });
  final AnimationController pulse;
  final Map<int, _Timing> starts;
  final StreamTextReveal options;

  @override
  _RevealBox createRenderObject(BuildContext context) =>
      _RevealBox(pulse, starts, options);

  @override
  void updateRenderObject(BuildContext context, _RevealBox renderObject) {
    renderObject
      ..options = options
      .._boxes = null
      ..markNeedsPaint();
  }
}

class _RevealBox extends RenderProxyBox {
  _RevealBox(this.pulse, this.starts, this.options);
  final AnimationController pulse;
  final Map<int, _Timing> starts;
  StreamTextReveal options;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    pulse.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    pulse.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get isRepaintBoundary => true;

  List<({Rect rect, int start})>? _boxes;

  @override
  void performLayout() {
    super.performLayout();
    _boxes = null;
  }

  // Only query the bounded tail, once per publication or layout, never
  // re-shape the text or rebuild the Markdown tree on animation ticks.
  List<({Rect rect, int start})> _measure(RenderParagraph paragraph) => [
    for (final entry in starts.entries)
      for (final box in paragraph.getBoxesForSelection(
        TextSelection(baseOffset: entry.key, extentOffset: entry.value.end),
      ))
        if (box.right > box.left && box.bottom > box.top)
          (rect: box.toRect(), start: entry.value.start),
  ];

  @override
  void paint(PaintingContext context, Offset offset) {
    final paragraph = child;
    if (!pulse.isAnimating ||
        paragraph is! RenderParagraph ||
        paragraph.needsCompositing ||
        starts.isEmpty) {
      super.paint(context, offset);
      return;
    }
    final now = SchedulerBinding.instance.currentFrameTimeStamp.inMilliseconds;
    final boxes = _boxes ??= _measure(paragraph);
    Rect? bounds;
    Rect? head;
    for (final glyph in boxes) {
      if (now - glyph.start >= options.fadeDuration.inMilliseconds) continue;
      final rect = glyph.rect.shift(offset);
      bounds = bounds?.expandToInclude(rect) ?? rect;
      if (glyph.start <= now) head = rect;
    }
    if (bounds == null) {
      super.paint(context, offset);
      return;
    }
    // Isolate only the changing lines. dstOut fades the ink itself, so no
    // background color assumption is needed for gradients or transparency.
    final canvas = context.canvas
      ..save()
      ..clipRect(bounds, clipOp: ClipOp.difference, doAntiAlias: false);
    super.paint(context, offset);
    canvas
      ..restore()
      ..save()
      ..clipRect(bounds, doAntiAlias: false)
      ..saveLayer(bounds, Paint());
    super.paint(context, offset);
    final paint = Paint();
    for (final glyph in boxes) {
      final rect = glyph.rect.shift(offset);
      final age = ((now - glyph.start) / options.fadeDuration.inMilliseconds)
          .clamp(0.0, 1.0);
      final glow = options.glowColor;
      if (head != null &&
          glow != null &&
          (head.center.dy - rect.center.dy).abs() < head.height / 2) {
        final distance = (head.center.dx - rect.center.dx).abs();
        final weight = (1 - distance / (head.height * 4)).clamp(0.0, 1.0);
        paint
          ..blendMode = BlendMode.srcATop
          ..color = glow.withValues(alpha: glow.a * weight * (1 - age));
        canvas.drawRect(rect, paint);
      }
      paint
        ..blendMode = BlendMode.dstOut
        ..color = const Color(
          0xFF000000,
        ).withValues(alpha: 1 - Curves.easeOutQuad.transform(age));
      canvas.drawRect(rect, paint);
    }
    canvas
      ..restore()
      ..restore();
  }
}
