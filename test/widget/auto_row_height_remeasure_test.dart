import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_data_grid/data_grid.dart';

class _Row extends DataGridRow {
  double contentHeight;

  _Row({required double id, required this.contentHeight}) {
    this.id = id;
  }
}

/// Renders exactly [_Row.contentHeight] tall, so a row's measured height is
/// that value (it's the tallest cell in the row).
class _HeightCell extends StatelessWidget {
  const _HeightCell();

  @override
  Widget build(BuildContext context) {
    final scope = CellScope.of<_Row>(context);
    return SizedBox(width: double.infinity, height: scope.row.contentHeight);
  }
}

/// A 10px-tall cell, so it never decides the row height. Under a loose
/// measuring layout it's 10px; under the row's tight layout it fills the row.
class _TinyCell extends StatelessWidget {
  const _TinyCell();

  @override
  Widget build(BuildContext context) =>
      const SizedBox(width: double.infinity, height: 10);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
  // Measurement batches apply in a post-frame callback.
  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  late DataGridController<_Row> controller;

  setUp(() {
    controller = DataGridController<_Row>(
      initialColumns: [
        DataGridColumn<_Row>(
          id: 1,
          title: 'Content',
          width: 120,
          valueAccessor: (r) => r.contentHeight,
          cellValueSetter: (r, v) => r.contentHeight = double.parse('$v'),
          cellWidget: const _HeightCell(),
        ),
        DataGridColumn<_Row>(
          id: 2,
          title: 'Tiny',
          width: 80,
          editable: false,
          cellWidget: const _TinyCell(),
        ),
      ],
      initialRows: [
        _Row(id: 1, contentHeight: 60),
        _Row(id: 2, contentHeight: 60),
      ],
      sortDebounce: Duration.zero,
    );
  });

  tearDown(() => controller.dispose());

  Future<void> pumpGrid(WidgetTester tester, {bool auto = true}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataGrid<_Row>(
            controller: controller,
            showPagination: false,
            cacheExtent: 1000,
            rowHeight: 40,
            autoRowHeight: auto
                ? const AutoRowHeight(
                    estimatedHeight: 40,
                    minHeight: 10,
                    maxHeight: 400,
                  )
                : null,
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  double rowHeight(WidgetTester tester, double rowId) =>
      tester.getSize(find.byKey(ValueKey('cell_${rowId}_1'))).height;

  double rowTop(WidgetTester tester, double rowId) =>
      tester.getTopLeft(find.byKey(ValueKey('cell_${rowId}_1'))).dy;

  Future<void> commitEdit(
    WidgetTester tester,
    double rowId,
    String value,
  ) async {
    controller.editing.startEditCell(rowId, 1);
    await _settle(tester);
    controller.editing.updateCellEditValue(value);
    controller.editing.commitCellEdit();
    await _settle(tester);
  }

  testWidgets('committing an edit re-measures the row when it grows', (
    tester,
  ) async {
    await pumpGrid(tester);
    expect(rowHeight(tester, 1), closeTo(60, 0.5));
    final row2TopBefore = rowTop(tester, 2);

    await commitEdit(tester, 1, '150');

    expect(controller.state.edit.isEditing, isFalse);
    expect(rowHeight(tester, 1), closeTo(150, 0.5));
    // The row below moves down by the growth.
    expect(rowTop(tester, 2), closeTo(row2TopBefore + 90, 0.5));
  });

  testWidgets('committing an edit re-measures the row when it shrinks', (
    tester,
  ) async {
    await pumpGrid(tester);

    await commitEdit(tester, 1, '20');

    expect(rowHeight(tester, 1), closeTo(20, 0.5));
    expect(rowHeight(tester, 2), closeTo(60, 0.5));
  });

  testWidgets('a programmatic cell update re-measures the row', (tester) async {
    await pumpGrid(tester);

    controller.data.updateCell(2, 1, '120');
    await _settle(tester);

    expect(rowHeight(tester, 2), closeTo(120, 0.5));
    expect(rowHeight(tester, 1), closeTo(60, 0.5));
  });

  testWidgets('refreshCells re-measures a row mutated outside the grid', (
    tester,
  ) async {
    await pumpGrid(tester);

    controller.state.rowsById[1]!.contentHeight = 90;
    controller.data.refreshCells(rowIds: [1]);
    await _settle(tester);

    expect(rowHeight(tester, 1), closeTo(90, 0.5));
  });

  testWidgets('cells fill the row again when re-measuring changes nothing', (
    tester,
  ) async {
    await pumpGrid(tester);

    // Same content, so the measured height equals the current one. The row's
    // cells were still laid out loose to measure it and must go back to
    // filling the row (regression: the tiny cell stayed 10px tall).
    await commitEdit(tester, 1, '60');

    expect(rowHeight(tester, 1), closeTo(60, 0.5));
    final tiny = tester.getSize(find.byKey(const ValueKey('cell_1.0_2')));
    expect(tiny.height, closeTo(60, 0.5));
  });

  testWidgets('cancelling an edit keeps the measured height', (tester) async {
    await pumpGrid(tester);

    controller.editing.startEditCell(1, 1);
    await _settle(tester);
    // The editor doesn't resize the row while it's open.
    expect(rowHeight(tester, 1), closeTo(60, 0.5));

    controller.editing.cancelCellEdit();
    await _settle(tester);
    expect(rowHeight(tester, 1), closeTo(60, 0.5));
  });

  testWidgets('fixed row height is unaffected by a commit', (tester) async {
    await pumpGrid(tester, auto: false);

    await commitEdit(tester, 1, '150');

    expect(rowHeight(tester, 1), closeTo(40, 0.5));
  });

  group('default text cell', () {
    late DataGridController<_TextRow> textController;

    setUp(() {
      textController = DataGridController<_TextRow>(
        initialColumns: [
          DataGridColumn<_TextRow>(
            id: 1,
            title: 'Text',
            width: 120,
            valueAccessor: (r) => r.text,
            cellValueSetter: (r, v) => r.text = '$v',
          ),
        ],
        initialRows: [
          _TextRow(id: 1, text: 'one'),
          _TextRow(id: 2, text: 'two'),
        ],
        sortDebounce: Duration.zero,
      );
    });

    tearDown(() => textController.dispose());

    Future<void> pumpTextGrid(WidgetTester tester, {bool auto = true}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataGrid<_TextRow>(
              controller: textController,
              showPagination: false,
              cacheExtent: 1000,
              rowHeight: 40,
              autoRowHeight: auto
                  ? const AutoRowHeight(
                      estimatedHeight: 40,
                      minHeight: 10,
                      maxHeight: 400,
                    )
                  : null,
            ),
          ),
        ),
      );
      await _settle(tester);
    }

    /// Delivers the change, then waits past the re-measure debounce.
    Future<void> settleResize(WidgetTester tester) async {
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
    }

    /// Delivers a state change (real async) without advancing the fake clock
    /// past the re-measure debounce.
    Future<void> deliver(WidgetTester tester) async {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
    }

    double textRowHeight(WidgetTester tester, double rowId) =>
        tester.getSize(find.byKey(ValueKey('cell_${rowId}_1'))).height;

    Future<void> commitText(WidgetTester tester, String value) async {
      textController.editing.startEditCell(1, 1);
      await _settle(tester);
      textController.editing.updateCellEditValue(value);
      textController.editing.commitCellEdit();
      await _settle(tester);
    }

    const longText = 'a long value that needs several lines in a narrow column';

    testWidgets('wraps, so a longer commit grows the row and a shorter one '
        'shrinks it back', (tester) async {
      await pumpTextGrid(tester);
      final singleLine = textRowHeight(tester, 1);

      await commitText(tester, longText);
      final wrapped = textRowHeight(tester, 1);
      expect(wrapped, greaterThan(singleLine * 2));
      expect(textRowHeight(tester, 2), closeTo(singleLine, 0.5));

      await commitText(tester, 'one');
      expect(textRowHeight(tester, 1), closeTo(singleLine, 0.5));
    });

    testWidgets('stays one line under a fixed row height', (tester) async {
      await pumpTextGrid(tester, auto: false);

      await commitText(tester, longText);

      expect(textRowHeight(tester, 1), closeTo(40, 0.5));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byKey(const ValueKey('cell_1.0_1')),
          matching: find.byType(RichText),
        ),
      );
      expect(paragraph.maxLines, isNull);
      expect(paragraph.overflow, TextOverflow.ellipsis);
    });

    testWidgets('widening the column re-measures wrapped rows', (tester) async {
      await pumpTextGrid(tester);
      final singleLine = textRowHeight(tester, 2);
      await commitText(tester, longText);
      final wrapped = textRowHeight(tester, 1);
      expect(wrapped, greaterThan(singleLine * 2));

      textController.columns.resizeColumn(1, 2000);
      await settleResize(tester);

      expect(textRowHeight(tester, 1), closeTo(singleLine, 0.5));

      textController.columns.resizeColumn(1, 120);
      await settleResize(tester);

      expect(textRowHeight(tester, 1), closeTo(wrapped, 0.5));
    });

    testWidgets('a resize drag re-measures once, after it ends', (
      tester,
    ) async {
      await pumpTextGrid(tester);
      final singleLine = textRowHeight(tester, 2);
      await commitText(tester, longText);
      final wrapped = textRowHeight(tester, 1);

      // A drag changes the width every frame. Rows must stay laid out tight
      // at their current height the whole time: no per-frame re-measure,
      // which is what flickered.
      for (var width = 140.0; width <= 2000; width += 140) {
        textController.columns.resizeColumn(1, width);
        await deliver(tester);
        expect(textRowHeight(tester, 1), closeTo(wrapped, 0.5));
      }

      await settleResize(tester);

      expect(textRowHeight(tester, 1), closeTo(singleLine, 0.5));
    });
  });
}

class _TextRow extends DataGridRow {
  String text;

  _TextRow({required double id, required this.text}) {
    this.id = id;
  }
}
