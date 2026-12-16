import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_smooth_markdown/flutter_smooth_markdown.dart';
import 'package:flutter_test/flutter_test.dart';

const _region = Key('region');

Widget _app(
  Stream<String> stream, {
  bool sliver = false,
  bool reduced = false,
  bool selectable = false,
  BuilderRegistry? registry,
  StreamTextReveal? reveal = const StreamTextReveal(),
}) => MaterialApp(
  color: const Color(0xff000000),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: _region,
        child: SizedBox(
          width: 220,
          height: 180,
          child: sliver
              ? CustomScrollView(
                  slivers: [
                    StreamMarkdown.sliver(stream: stream, textReveal: reveal),
                  ],
                )
              : StreamMarkdown(
                  stream: stream,
                  textReveal: reveal,
                  selectable: selectable,
                  builderRegistry: registry,
                ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester t) async {
  final box = t.renderObject<RenderRepaintBoundary>(find.byKey(_region));
  final bytes = await t.runAsync(() async {
    final image = await box.toImage();
    try {
      return (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  });
  return bytes!;
}

Future<void> _publish(
  WidgetTester t,
  StreamController<String> source,
  String text,
) async {
  source.add(text);
  await t.pump();
  await t.pump(const Duration(milliseconds: 60));
}

class _CustomParagraph extends MarkdownWidgetBuilder {
  const _CustomParagraph();

  @override
  bool canBuild(MarkdownNode node) => node is ParagraphNode;

  @override
  Widget build(
    MarkdownNode node,
    MarkdownStyleSheet styleSheet,
    MarkdownRenderContext context,
  ) => const Text('Custom');
}

void main() {
  for (final sliver in [false, true]) {
    testWidgets(
      'burst reveals without relayout, then settles (sliver=$sliver)',
      (t) async {
        final source = StreamController<String>();
        addTearDown(source.close);
        await t.pumpWidget(_app(source.stream, sliver: sliver));
        await _publish(t, source, 'Hello');
        await t.pumpAndSettle();
        await _publish(t, source, ' world! 中文 e\u0301👩‍💻');
        final text = find.text(
          'Hello world! 中文 e\u0301👩‍💻',
          findRichText: true,
        );
        final rect = t.getRect(text);
        final a = await _pixels(t);
        await t.pump(const Duration(milliseconds: 75));
        final b = await _pixels(t);
        await t.pumpAndSettle();
        final c = await _pixels(t);
        expect(a, isNot(equals(b)));
        expect(b, isNot(equals(c)));
        expect(t.getRect(text), rect);
        await t.pump(const Duration(milliseconds: 500));
        expect(await _pixels(t), equals(c));
      },
    );
  }

  testWidgets('a single packet reveals its leading glyphs first', (t) async {
    final source = StreamController<String>();
    addTearDown(source.close);
    await t.pumpWidget(_app(source.stream));
    await _publish(t, source, 'MMMM');
    await t.pump(const Duration(milliseconds: 32));
    final frame = await _pixels(t);
    await t.pumpAndSettle();
    final full = await _pixels(t);
    final finder = find.text('MMMM', findRichText: true);
    final paragraph = t.renderObject<RenderParagraph>(finder);
    final offset = t.getTopLeft(finder) - t.getTopLeft(find.byKey(_region));
    int alpha(Uint8List pixels, int index) {
      final rect = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: index, extentOffset: index + 1),
          )
          .single
          .toRect();
      final point = rect.center + offset;
      return pixels[(point.dy.floor() * 220 + point.dx.floor()) * 4 + 3];
    }

    expect(alpha(frame, 0), greaterThan(alpha(frame, 3)));
    expect(alpha(full, 3), greaterThan(alpha(frame, 0)));
  });

  testWidgets('default and reduced motion paint the final frame immediately', (
    t,
  ) async {
    final source = StreamController<String>.broadcast();
    addTearDown(source.close);
    await t.pumpWidget(_app(source.stream, reveal: null));
    await _publish(t, source, 'Static');
    final plain = await _pixels(t);
    await t.pumpWidget(_app(source.stream, reduced: true));
    expect(await _pixels(t), equals(plain));
    await _publish(t, source, ' text');
    final reduced = await _pixels(t);
    await t.pumpAndSettle();
    expect(await _pixels(t), equals(reduced));
  });

  testWidgets('custom paragraph builders keep precedence', (t) async {
    final source = StreamController<String>();
    addTearDown(source.close);
    final registry = BuilderRegistry()
      ..register('paragraph', const _CustomParagraph());
    await t.pumpWidget(_app(source.stream, registry: registry));
    await _publish(t, source, 'Hello');
    expect(find.text('Custom'), findsOneWidget);
    expect(t.binding.transientCallbackCount, 0);
  });

  testWidgets('table cells and selectable paragraphs stay static', (t) async {
    final source = StreamController<String>();
    addTearDown(source.close);
    await t.pumpWidget(_app(source.stream));
    await _publish(t, source, '| A | B |\n| --- | --- |\n| one | two |');
    expect(find.text('one', findRichText: true), findsOneWidget);
    final table = await _pixels(t);
    await t.pump(const Duration(milliseconds: 90));
    expect(await _pixels(t), equals(table));
    await t.pumpWidget(_app(source.stream, selectable: true));
    await _publish(t, source, '\n\nSelect me');
    expect(find.text('Select me', findRichText: true), findsOneWidget);
    final selectable = await _pixels(t);
    await t.pump(const Duration(milliseconds: 90));
    expect(await _pixels(t), equals(selectable));
  });

  testWidgets(
    'close flushes the tail, switching streams drops previous glyphs',
    (t) async {
      final first = StreamController<String>();
      final second = StreamController<String>();
      await t.pumpWidget(_app(first.stream));
      await _publish(t, first, 'Previous');
      await t.pumpWidget(_app(second.stream));
      await _publish(t, second, 'Current');
      expect(find.text('Previous', findRichText: true), findsNothing);
      second.add(' message');
      unawaited(second.close());
      await t.pump();
      expect(find.text('Current message', findRichText: true), findsOneWidget);
      final complete = await _pixels(t);
      await t.pumpAndSettle();
      expect(await _pixels(t), equals(complete));
      unawaited(first.close());
    },
  );
}
