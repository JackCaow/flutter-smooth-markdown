import 'package:flutter/material.dart';
import 'package:flutter_smooth_markdown/flutter_smooth_markdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Markdown table scrolling', () {
    const wideTable = '''
| Phase | Test environment | Test procedure | Expected result | Final notes |
| --- | --- | --- | --- | --- |
| Review | Physical handset | Open the chat and then the profile | The active request is visible | Confirmed |
''';
    final horizontal = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable &&
          axisDirectionToAxis(widget.axisDirection) == Axis.horizontal,
    );

    for (final useSliver in [false, true]) {
      testWidgets(
        'wide tables scroll inside the ${useSliver ? 'sliver' : 'box'} reader',
        (tester) async {
          final chat = ScrollController();
          addTearDown(chat.dispose);
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: 320,
                  height: 300,
                  child: CustomScrollView(
                    controller: chat,
                    slivers: [
                      if (useSliver)
                        const SmoothMarkdown.sliver(data: wideTable)
                      else
                        const SliverToBoxAdapter(
                          child: SmoothMarkdown(data: wideTable),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 350)),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final position = tester.state<ScrollableState>(horizontal).position;
          final lastHeader = find.text('Final notes', findRichText: true);
          final viewport = tester.getRect(horizontal);
          expect(position.maxScrollExtent, greaterThan(0));
          expect(tester.getCenter(lastHeader).dx, greaterThan(viewport.right));

          await tester.drag(
            horizontal,
            Offset(-position.maxScrollExtent - 25, 0),
          );
          await tester.pumpAndSettle();
          expect(viewport.contains(tester.getCenter(lastHeader)), isTrue);
          expect(chat.offset, 0);

          final horizontalOffset = position.pixels;
          await tester.drag(horizontal, const Offset(0, -70));
          await tester.pumpAndSettle();
          expect(chat.offset, greaterThan(0));
          expect(position.pixels, horizontalOffset);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('compact tables fit in an intrinsically sized reader', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: IntrinsicWidth(
              child: SmoothMarkdown(
                data: '| A | B |\n| --- | --- |\n| 1 | 2 |',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final position = tester.state<ScrollableState>(horizontal).position;
      expect(position.maxScrollExtent, 0);
      expect(find.text('2', findRichText: true).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
