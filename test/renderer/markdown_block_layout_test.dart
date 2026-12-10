import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smooth_markdown/flutter_smooth_markdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final horizontal = find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable &&
        axisDirectionToAxis(widget.axisDirection) == Axis.horizontal,
  );

  testWidgets('long display math scrolls without overflowing a narrow reader', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 240,
            child: ListView(
              children: const [
                SmoothMarkdown(
                  config: MarkdownConfig(enableLatex: true),
                  data: r'''
$$
x_1 + x_2 + x_3 + x_4 + x_5 + x_6 + x_7 + x_8 + x_9 + x_{10} + x_{11}
$$
''',
                ),
                SizedBox(height: 800),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    final formula = tester.state<ScrollableState>(horizontal).position;
    expect(formula.maxScrollExtent, greaterThan(0));
    await tester.drag(horizontal, const Offset(-140, 0));
    await tester.pumpAndSettle();

    expect(formula.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('code toolbar stays above the horizontally scrolling source', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 240,
            child: SmoothMarkdown(
              useEnhancedComponents: true,
              data:
                  '~~~text\n'
                  'one two three four five six seven eight nine ten eleven\n'
                  '~~~',
            ),
          ),
        ),
      ),
    );
    final copy = find.byTooltip('Copy');
    expect(copy.hitTestable(), findsOneWidget);
    expect(
      tester.getRect(copy).bottom,
      lessThanOrEqualTo(tester.getRect(horizontal).top),
    );
    expect(
      tester.state<ScrollableState>(horizontal).position.maxScrollExtent,
      greaterThan(0),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('code copy controls work in a Cupertino host', (tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: SmoothMarkdown(
            useEnhancedComponents: true,
            data: '~~~text\nrelease note\n~~~',
          ),
        ),
      ),
    );
    expect(find.byTooltip('Copy').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
