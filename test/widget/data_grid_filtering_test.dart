import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_data_grid/data_grid.dart';
import 'package:flutter_data_grid/delegates/default_filter_delegate.dart';
import 'package:flutter_data_grid/utils/data_indexer.dart';

Future<void> waitForAsync(WidgetTester tester) async {
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
}

class TestRow extends DataGridRow {
  final String name;
  final int age;
  final String city;
  final double salary;

  TestRow({
    required double id,
    required this.name,
    required this.age,
    required this.city,
    required this.salary,
  }) {
    this.id = id;
  }
}

void main() {
  group('DataGrid Filtering State Tests', () {
    late DataGridController<TestRow> controller;
    late List<DataGridColumn<TestRow>> columns;
    late List<TestRow> rows;

    setUp(() {
      columns = [
        DataGridColumn<TestRow>(
          id: 1,
          title: 'Name',
          width: 150,
          valueAccessor: (row) => row.name,
        ),
        DataGridColumn<TestRow>(
          id: 2,
          title: 'Age',
          width: 100,
          valueAccessor: (row) => row.age,
        ),
        DataGridColumn<TestRow>(
          id: 3,
          title: 'City',
          width: 150,
          valueAccessor: (row) => row.city,
        ),
        DataGridColumn<TestRow>(
          id: 4,
          title: 'Salary',
          width: 120,
          valueAccessor: (row) => row.salary,
        ),
      ];

      rows = [
        TestRow(id: 1, name: 'Alice', age: 25, city: 'New York', salary: 50000),
        TestRow(
          id: 2,
          name: 'Bob',
          age: 30,
          city: 'Los Angeles',
          salary: 60000,
        ),
        TestRow(
          id: 3,
          name: 'Charlie',
          age: 35,
          city: 'New York',
          salary: 75000,
        ),
        TestRow(id: 4, name: 'David', age: 28, city: 'Chicago', salary: 55000),
        TestRow(
          id: 5,
          name: 'Eve',
          age: 32,
          city: 'Los Angeles',
          salary: 65000,
        ),
      ];

      controller = DataGridController<TestRow>(
        initialColumns: columns,
        initialRows: rows,
        sortDebounce: Duration.zero,
      );
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('filter state updates when adding filter', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.state.filter.hasFilters, false);

      controller.addEvent(
        FilterEvent(
          columnId: 3,
          operator: FilterOperator.equals,
          value: 'New York',
        ),
      );
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters.containsKey(3), true);
      expect(
        controller.state.filter.columnFilters[3]?.operator,
        FilterOperator.equals,
      );
      expect(controller.state.filter.columnFilters[3]?.value, 'New York');
    });

    testWidgets('clear single column filter removes from state', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      controller.addEvent(
        FilterEvent(
          columnId: 3,
          operator: FilterOperator.equals,
          value: 'New York',
        ),
      );
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters.containsKey(3), true);

      controller.addEvent(ClearFilterEvent(columnId: 3));
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters.containsKey(3), false);
      expect(controller.state.filter.hasFilters, false);
    });

    testWidgets('clear all filters removes all from state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      controller.addEvent(
        FilterEvent(
          columnId: 3,
          operator: FilterOperator.equals,
          value: 'New York',
        ),
      );
      await waitForAsync(tester);
      controller.addEvent(
        FilterEvent(
          columnId: 2,
          operator: FilterOperator.greaterThan,
          value: 30,
        ),
      );
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters.length, greaterThan(0));

      controller.addEvent(ClearFilterEvent());
      await waitForAsync(tester);

      expect(controller.state.filter.hasFilters, false);
      expect(controller.state.filter.columnFilters.length, 0);
    });

    testWidgets('multiple filters can be added', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      controller.addEvent(
        FilterEvent(
          columnId: 3,
          operator: FilterOperator.equals,
          value: 'Los Angeles',
        ),
      );
      await waitForAsync(tester);
      controller.addEvent(
        FilterEvent(
          columnId: 2,
          operator: FilterOperator.greaterThan,
          value: 30,
        ),
      );
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters.containsKey(3), true);
      expect(controller.state.filter.columnFilters.containsKey(2), true);
    });

    testWidgets('filter operator types are stored correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      controller.addEvent(
        FilterEvent(columnId: 1, operator: FilterOperator.contains, value: 'a'),
      );
      await waitForAsync(tester);

      final filter = controller.state.filter.columnFilters[1];
      expect(filter, isNotNull);
      expect(filter!.operator, FilterOperator.contains);
      expect(filter.value, 'a');
    });

    testWidgets('unfilterable columns do not accept filters', (tester) async {
      final unfilterableColumns = [
        DataGridColumn<TestRow>(
          id: 1,
          title: 'Name',
          width: 150,
          valueAccessor: (row) => row.name,
          filterable: false,
        ),
      ];

      final unfilterableController = DataGridController<TestRow>(
        initialColumns: unfilterableColumns,
        initialRows: rows,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DataGrid<TestRow>(controller: unfilterableController),
          ),
        ),
      );
      await tester.pumpAndSettle();

      unfilterableController.addEvent(
        FilterEvent(
          columnId: 1,
          operator: FilterOperator.contains,
          value: 'Alice',
        ),
      );
      await waitForAsync(tester);

      expect(unfilterableController.state.displayOrder.length, rows.length);

      unfilterableController.dispose();
    });

    testWidgets('filter can be updated', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      controller.addEvent(
        FilterEvent(columnId: 1, operator: FilterOperator.contains, value: 'a'),
      );
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters[1]?.value, 'a');

      controller.addEvent(
        FilterEvent(columnId: 1, operator: FilterOperator.contains, value: 'b'),
      );
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters[1]?.value, 'b');
    });
  });

  group('Default filter field submit behavior', () {
    late DataGridController<TestRow> controller;

    final nameField = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == 'Filter Name...',
    );
    Finder inNameField(Finder f) => find.descendant(of: nameField, matching: f);

    setUp(() {
      controller = DataGridController<TestRow>(
        initialColumns: [
          DataGridColumn<TestRow>(
            id: 1,
            title: 'Name',
            width: 150,
            valueAccessor: (row) => row.name,
          ),
          DataGridColumn<TestRow>(
            id: 2,
            title: 'City',
            width: 150,
            valueAccessor: (row) => row.city,
          ),
        ],
        initialRows: [
          TestRow(id: 1, name: 'Alice', age: 25, city: 'NY', salary: 1),
          TestRow(id: 2, name: 'Bob', age: 30, city: 'LA', salary: 1),
          TestRow(id: 3, name: 'Charlie', age: 35, city: 'NY', salary: 1),
        ],
        sortDebounce: Duration.zero,
      );
    });

    tearDown(() => controller.dispose());

    Future<void> pumpGrid(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('typing does not filter until submitted', (tester) async {
      await pumpGrid(tester);

      await tester.enterText(nameField, 'ali');
      await tester.pump(const Duration(seconds: 1));
      await waitForAsync(tester);

      expect(controller.state.filter.hasFilters, false);
      expect(controller.state.displayOrder.length, 3);
      expect(inNameField(find.byIcon(Icons.search)), findsOneWidget);
    });

    testWidgets('submit button applies a contains filter', (tester) async {
      await pumpGrid(tester);

      await tester.enterText(nameField, 'ali');
      await tester.pump();
      await tester.tap(inNameField(find.byIcon(Icons.search)));
      await waitForAsync(tester);

      final filter = controller.state.filter.columnFilters[1];
      expect(filter?.operator, FilterOperator.contains);
      expect(filter?.value, 'ali');
      expect(controller.state.displayOrder, [1.0]);
      expect(inNameField(find.byIcon(Icons.search)), findsNothing);
      expect(inNameField(find.byIcon(Icons.clear)), findsOneWidget);
    });

    testWidgets('Enter applies the filter', (tester) async {
      await pumpGrid(tester);

      await tester.enterText(nameField, 'bob');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters[1]?.value, 'bob');
      expect(controller.state.displayOrder, [2.0]);
    });

    testWidgets('editing an applied filter keeps it until resubmitted', (
      tester,
    ) async {
      await pumpGrid(tester);

      await tester.enterText(nameField, 'ali');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await waitForAsync(tester);

      await tester.enterText(nameField, 'char');
      await tester.pump();
      await waitForAsync(tester);

      expect(controller.state.filter.columnFilters[1]?.value, 'ali');
      expect(inNameField(find.byIcon(Icons.search)), findsOneWidget);
      // The unsubmitted text survives rebuilds.
      expect(find.text('char'), findsOneWidget);
    });

    testWidgets('emptying the field clears the filter immediately', (
      tester,
    ) async {
      await pumpGrid(tester);

      await tester.enterText(nameField, 'ali');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await waitForAsync(tester);
      expect(controller.state.filter.hasFilters, true);

      await tester.enterText(nameField, '');
      await waitForAsync(tester);

      expect(controller.state.filter.hasFilters, false);
      expect(controller.state.displayOrder.length, 3);
    });

    testWidgets('clear button removes the filter', (tester) async {
      await pumpGrid(tester);

      await tester.enterText(nameField, 'ali');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await waitForAsync(tester);

      await tester.tap(inNameField(find.byIcon(Icons.clear)));
      await waitForAsync(tester);

      expect(controller.state.filter.hasFilters, false);
      expect(controller.state.displayOrder.length, 3);
    });
  });

  group('Keyboard events in filter field', () {
    late DataGridController<TestRow> controller;

    final nameField = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == 'Filter Name...',
    );

    setUp(() {
      controller = DataGridController<TestRow>(
        initialColumns: [
          DataGridColumn<TestRow>(
            id: 1,
            title: 'Name',
            width: 150,
            valueAccessor: (row) => row.name,
            cellValueSetter: (row, value) {},
          ),
        ],
        initialRows: [
          TestRow(id: 1, name: 'Alice', age: 25, city: 'NY', salary: 1),
          TestRow(id: 2, name: 'Bob', age: 30, city: 'LA', salary: 1),
        ],
        sortDebounce: Duration.zero,
      );
    });

    tearDown(() => controller.dispose());

    // An editable cell is active, so grid-level Enter would start editing it.
    Future<void> pumpWithActiveCell(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();
      controller.addEvent(FocusCellEvent(rowId: 1, columnId: 1));
      await waitForAsync(tester);
      expect(controller.state.selection.activeCellId, isNotNull);
    }

    testWidgets('Enter in the filter field does not start a cell edit', (
      tester,
    ) async {
      await pumpWithActiveCell(tester);

      await tester.tap(nameField);
      await tester.enterText(nameField, 'bob');
      final handled = await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await waitForAsync(tester);

      expect(handled, isFalse, reason: 'Enter must reach the text field');
      expect(controller.state.edit.isEditing, isFalse);

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await waitForAsync(tester);
      expect(controller.state.filter.columnFilters[1]?.value, 'bob');
    });

    testWidgets('arrow keys in the filter field do not move the active cell', (
      tester,
    ) async {
      await pumpWithActiveCell(tester);
      final before = controller.state.selection.activeCellId;

      await tester.tap(nameField);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await waitForAsync(tester);

      expect(controller.state.selection.activeCellId, before);
    });

    testWidgets('Enter on the focused grid still starts editing', (
      tester,
    ) async {
      await pumpWithActiveCell(tester);

      await tester.tap(find.text('Alice'));
      await waitForAsync(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await waitForAsync(tester);

      expect(controller.state.edit.isEditing, isTrue);
    });
  });

  group('Header cell geometry', () {
    testWidgets('localToGlobal matches where filter cells are drawn', (
      tester,
    ) async {
      final controller = DataGridController<TestRow>(
        initialColumns: [
          for (final (id, title) in [(1, 'Name'), (2, 'City')])
            DataGridColumn<TestRow>(
              id: id,
              title: title,
              width: 200,
              valueAccessor: (row) => id == 1 ? row.name : row.city,
            ),
        ],
        initialRows: [
          TestRow(id: 1, name: 'Alice', age: 25, city: 'NY', salary: 1),
        ],
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DataGrid<TestRow>(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      final cityField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'Filter City...',
      );
      final nameField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'Filter Name...',
      );

      // Without a paint transform every header cell reports x = 0, which
      // misplaces tooltips and the text selection toolbar.
      expect(
        tester.getTopLeft(cityField).dx,
        greaterThan(tester.getTopLeft(nameField).dx + 150),
      );

      await tester.tap(cityField);
      await tester.pump();
      final editable = tester.widget<EditableText>(
        find.descendant(of: cityField, matching: find.byType(EditableText)),
      );
      expect(editable.focusNode.hasFocus, true);
    });
  });

  group('DefaultFilterDelegate', () {
    test('overlapping calls all complete', () async {
      final delegate = DefaultFilterDelegate<TestRow>(
        dataIndexer: DataIndexer<TestRow>(),
      );
      final columns = [
        DataGridColumn<TestRow>(
          id: 1,
          title: 'Name',
          width: 100,
          valueAccessor: (row) => row.name,
        ),
      ];
      final rowsById = {
        1.0: TestRow(id: 1, name: 'Alice', age: 1, city: '', salary: 0),
        2.0: TestRow(id: 2, name: 'Bob', age: 1, city: '', salary: 0),
      };
      ColumnFilter contains(String v) => ColumnFilter(
        columnId: 1,
        operator: FilterOperator.contains,
        value: v,
      );

      // Previously the second call cancelled the first's debounce timer and
      // the first future never completed.
      final first = delegate.applyFilters(
        rowsById: rowsById,
        filters: [contains('ali')],
        columns: columns,
      );
      final second = delegate.applyFilters(
        rowsById: rowsById,
        filters: [contains('bob')],
        columns: columns,
      );

      final results = await Future.wait([first, second])
          .timeout(const Duration(seconds: 1));
      expect(results, [
        [1.0],
        [2.0],
      ]);
    });
  });
}
