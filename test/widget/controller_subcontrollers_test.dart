import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_data_grid/data_grid.dart';

class _Row extends DataGridRow {
  String name;
  _Row(double id, this.name) {
    this.id = id;
  }
}

/// Records every dispatched event and blocks it, so the tests see exactly
/// what a sub-controller dispatches without any side effect.
class _Capture extends DataGridInterceptor<_Row> {
  final List<DataGridEvent> events = [];
  final List<DataGridEvent?> updates = [];
  bool block = true;

  @override
  DataGridEvent? onBeforeEvent(DataGridEvent event, DataGridState<_Row> state) {
    events.add(event);
    return block ? null : event;
  }

  @override
  DataGridState<_Row>? onBeforeStateUpdate(
    DataGridState<_Row> newState,
    DataGridState<_Row> oldState,
    DataGridEvent? event,
  ) {
    updates.add(event);
    return newState;
  }
}

/// A one-line description of an event: its type and its payload.
String _describe(DataGridEvent e) => switch (e) {
  LoadDataEvent e => 'LoadDataEvent(${e.rows.length}, append: ${e.append})',
  SetTotalItemsEvent e => 'SetTotalItemsEvent(${e.totalItems})',
  InsertRowEvent e => 'InsertRowEvent(${e.row.id}, ${e.position})',
  InsertRowsEvent e => 'InsertRowsEvent(${e.rows.map((r) => r.id)})',
  DeleteRowEvent e => 'DeleteRowEvent(${e.rowId})',
  DeleteRowsEvent e => 'DeleteRowsEvent(${e.rowIds})',
  UpdateRowEvent e => 'UpdateRowEvent(${e.rowId}, ${e.newRow.id})',
  UpdateCellEvent e => 'UpdateCellEvent(${e.rowId}, ${e.columnId}, ${e.value})',
  RefreshCellsEvent e => 'RefreshCellsEvent(${e.rowIds}, ${e.columnIds})',
  SetColumnVisibilityEvent e =>
    'SetColumnVisibilityEvent(${e.columnId}, ${e.visible})',
  SetColumnPinnedEvent e => 'SetColumnPinnedEvent(${e.columnId}, ${e.pinned})',
  ColumnResizeEvent e => 'ColumnResizeEvent(${e.columnId}, ${e.newWidth})',
  ColumnReorderEvent e => 'ColumnReorderEvent(${e.oldIndex}, ${e.newIndex})',
  SetSelectionModeEvent e => 'SetSelectionModeEvent(${e.mode.name})',
  SelectRowEvent e => 'SelectRowEvent(${e.rowId}, ${e.multiSelect})',
  SelectRowsRangeEvent e =>
    'SelectRowsRangeEvent(${e.startRowId}, ${e.endRowId})',
  SelectAllRowsEvent e => 'SelectAllRowsEvent(${e.rowIds})',
  ClearSelectionEvent _ => 'ClearSelectionEvent',
  FocusCellEvent e => 'FocusCellEvent(${e.rowId}, ${e.columnId})',
  ShiftSelectCellEvent e => 'ShiftSelectCellEvent(${e.rowId}, ${e.columnId})',
  ToggleCellInSelectionEvent e =>
    'ToggleCellInSelectionEvent(${e.rowId}, ${e.columnId})',
  ClearCellSelectionEvent _ => 'ClearCellSelectionEvent',
  NavigateCellEvent e =>
    'NavigateCellEvent(${e.direction.name}, extend: ${e.extend})',
  CopyCellsEvent _ => 'CopyCellsEvent',
  StartCellEditEvent e => 'StartCellEditEvent(${e.rowId}, ${e.columnId})',
  UpdateCellEditValueEvent e => 'UpdateCellEditValueEvent(${e.value})',
  CommitCellEditEvent _ => 'CommitCellEditEvent',
  CancelCellEditEvent _ => 'CancelCellEditEvent',
  SortEvent e => 'SortEvent(${e.columnId}, ${e.direction?.name})',
  FilterEvent e => 'FilterEvent(${e.columnId}, ${e.operator.name}, ${e.value})',
  ClearFilterEvent e => 'ClearFilterEvent(${e.columnId})',
  SetPageEvent e => 'SetPageEvent(${e.page})',
  SetPageSizeEvent e => 'SetPageSizeEvent(${e.pageSize})',
  NextPageEvent _ => 'NextPageEvent',
  PreviousPageEvent _ => 'PreviousPageEvent',
  FirstPageEvent _ => 'FirstPageEvent',
  LastPageEvent _ => 'LastPageEvent',
  EnablePaginationEvent e => 'EnablePaginationEvent(${e.enabled})',
  SetServerSidePaginationEvent e =>
    'SetServerSidePaginationEvent(${e.serverSide})',
  GroupByColumnEvent e =>
    'GroupByColumnEvent(${e.columnId}, replace: ${e.replace})',
  UngroupColumnEvent e => 'UngroupColumnEvent(${e.columnId})',
  SetGroupedColumnsEvent e => 'SetGroupedColumnsEvent(${e.columnIds})',
  ExpandAllGroupsEvent _ => 'ExpandAllGroupsEvent',
  CollapseAllGroupsEvent _ => 'CollapseAllGroupsEvent',
  ToggleGroupExpansionEvent e => 'ToggleGroupExpansionEvent(${e.groupKey})',
  _ => 'unexpected ${e.runtimeType}',
};

List<DataGridColumn<_Row>> _columns() => [
  DataGridColumn<_Row>(
    id: 1,
    title: 'Name',
    width: 100,
    valueAccessor: (r) => r.name,
    cellValueSetter: (r, v) => r.name = v as String,
  ),
  DataGridColumn<_Row>(
    id: 2,
    title: 'Other',
    width: 100,
    valueAccessor: (r) => r.name,
  ),
];

DataGridController<_Row> _controller({List<DataGridInterceptor<_Row>>? i}) {
  final c = DataGridController<_Row>(
    sortDebounce: Duration.zero,
    initialColumns: _columns(),
    initialRows: [_Row(1, 'a'), _Row(2, 'b'), _Row(3, 'c')],
    interceptors: i,
  );
  addTearDown(c.dispose);
  return c;
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  late _Capture capture;
  late DataGridController<_Row> c;

  setUp(() {
    capture = _Capture();
  });

  Future<List<String>> dispatched(void Function() action) async {
    capture.events.clear();
    action();
    await _settle();
    return capture.events.map(_describe).toList();
  }

  group('each method dispatches its event with the given payload', () {
    test('data', () async {
      c = _controller(i: [capture]);
      final row = _Row(9, 'z');
      expect(
        await dispatched(() {
          c.data.setRows([row]);
          c.data.setTotalItems(42);
          c.data.insertRow(row, position: 1);
          c.data.insertRow(row);
          c.data.insertRows([row]);
          c.data.deleteRow(1);
          c.data.deleteRows({1, 2});
          c.data.updateRow(1, row);
          c.data.updateCell(1, 1, 'v');
          c.data.refreshCells();
          c.data.refreshCells(rowIds: [1], columnIds: [2]);
        }),
        [
          'LoadDataEvent(1, append: false)',
          'SetTotalItemsEvent(42)',
          'InsertRowEvent(9.0, 1)',
          'InsertRowEvent(9.0, null)',
          'InsertRowsEvent((9.0))',
          'DeleteRowEvent(1.0)',
          'DeleteRowsEvent({1.0, 2.0})',
          'UpdateRowEvent(1.0, 9.0)',
          'UpdateCellEvent(1.0, 1, v)',
          'RefreshCellsEvent([], null)',
          'RefreshCellsEvent([1.0], [2])',
        ],
      );
    });

    test('columns', () async {
      c = _controller(i: [capture]);
      expect(
        await dispatched(() {
          c.columns.setColumnVisibility(1, false);
          c.columns.setColumnPinned(2, true);
          c.columns.resizeColumn(1, 150);
          c.columns.reorderColumn(0, 1);
        }),
        [
          'SetColumnVisibilityEvent(1, false)',
          'SetColumnPinnedEvent(2, true)',
          'ColumnResizeEvent(1, 150.0)',
          'ColumnReorderEvent(0, 1)',
        ],
      );
    });

    test('columns.setColumns is a direct update with a null event', () {
      c = _controller(i: [capture]);
      final next = [_columns().first];
      c.columns.setColumns(next);
      // Synchronous, no onBeforeEvent, onBeforeStateUpdate with null event.
      expect(capture.events, isEmpty);
      expect(capture.updates, [null]);
      expect(c.state.columns.map((col) => col.id), [1]);
    });

    test('selection', () async {
      c = _controller(i: [capture]);
      expect(
        await dispatched(() {
          c.selection.setSelectionMode(SelectionMode.multiple);
          c.selection.enableMultiSelect(true);
          c.selection.enableMultiSelect(false);
          c.selection.disableSelection();
          c.selection.selectRow(1);
          c.selection.selectRow(2, multiSelect: true);
          c.selection.selectRowsRange(1, 3);
          c.selection.selectAllRows();
          c.selection.selectAllRows(rowIds: {1});
          c.selection.clearSelection();
          c.selection.focusCell(1, 2);
          c.selection.shiftSelectCell(2, 2);
          c.selection.toggleCellInSelection(3, 1);
          c.selection.clearCellSelection();
          c.selection.navigateCell(CellNavDirection.down);
          c.selection.navigateCell(CellNavDirection.left, extend: true);
          c.selection.copyCells();
        }),
        [
          'SetSelectionModeEvent(multiple)',
          'SetSelectionModeEvent(multiple)',
          'SetSelectionModeEvent(none)',
          'SetSelectionModeEvent(none)',
          'SelectRowEvent(1.0, false)',
          'SelectRowEvent(2.0, true)',
          'SelectRowsRangeEvent(1.0, 3.0)',
          'SelectAllRowsEvent(null)',
          'SelectAllRowsEvent({1.0})',
          'ClearSelectionEvent',
          'FocusCellEvent(1.0, 2)',
          'ShiftSelectCellEvent(2.0, 2)',
          'ToggleCellInSelectionEvent(3.0, 1)',
          'ClearCellSelectionEvent',
          'NavigateCellEvent(down, extend: false)',
          'NavigateCellEvent(left, extend: true)',
          'CopyCellsEvent',
        ],
      );
    });

    test('editing', () async {
      c = _controller(i: [capture]);
      expect(
        await dispatched(() {
          c.editing.startEditCell(1, 1);
          c.editing.updateCellEditValue('x');
          c.editing.commitCellEdit();
          c.editing.cancelCellEdit();
        }),
        [
          'StartCellEditEvent(1.0, 1)',
          'UpdateCellEditValueEvent(x)',
          'CommitCellEditEvent',
          'CancelCellEditEvent',
        ],
      );
    });

    test('sorting and filtering', () async {
      c = _controller(i: [capture]);
      expect(
        await dispatched(() {
          c.sorting.sort(1, SortDirection.ascending);
          c.sorting.sort(1, null);
          c.filtering.filter(2, FilterOperator.contains, 'b');
          c.filtering.clear(columnId: 2);
          c.filtering.clear();
        }),
        [
          'SortEvent(1, ascending)',
          'SortEvent(1, null)',
          'FilterEvent(2, contains, b)',
          'ClearFilterEvent(2)',
          'ClearFilterEvent(null)',
        ],
      );
    });

    test('paging', () async {
      c = _controller(i: [capture]);
      expect(
        await dispatched(() {
          c.paging.setPage(3);
          c.paging.setPageSize(25);
          c.paging.nextPage();
          c.paging.previousPage();
          c.paging.firstPage();
          c.paging.lastPage();
          c.paging.enable(true);
          c.paging.setServerSide(true);
        }),
        [
          'SetPageEvent(3)',
          'SetPageSizeEvent(25)',
          'NextPageEvent',
          'PreviousPageEvent',
          'FirstPageEvent',
          'LastPageEvent',
          'EnablePaginationEvent(true)',
          'SetServerSidePaginationEvent(true)',
        ],
      );
    });

    test('grouping', () async {
      c = _controller(i: [capture]);
      expect(
        await dispatched(() {
          c.grouping.groupByColumn(1);
          c.grouping.groupByColumn(2, replace: true);
          c.grouping.ungroupColumn(1);
          c.grouping.setGroupedColumns([2, 1]);
          c.grouping.expandAll();
          c.grouping.collapseAll();
          c.grouping.toggleExpansion('k');
        }),
        [
          'GroupByColumnEvent(1, replace: false)',
          'GroupByColumnEvent(2, replace: true)',
          'UngroupColumnEvent(1)',
          'SetGroupedColumnsEvent([2, 1])',
          'ExpandAllGroupsEvent',
          'CollapseAllGroupsEvent',
          'ToggleGroupExpansionEvent(k)',
        ],
      );
    });
  });

  test('accessors are identical across reads', () {
    c = _controller();
    expect(identical(c.data, c.data), isTrue);
    expect(identical(c.columns, c.columns), isTrue);
    expect(identical(c.selection, c.selection), isTrue);
    expect(identical(c.editing, c.editing), isTrue);
    expect(identical(c.sorting, c.sorting), isTrue);
    expect(identical(c.filtering, c.filtering), isTrue);
    expect(identical(c.paging, c.paging), isTrue);
    expect(identical(c.grouping, c.grouping), isTrue);
  });

  test('sync state getters read the current slice', () {
    c = _controller();
    expect(c.selection.state, c.state.selection);
    expect(c.editing.state, c.state.edit);
    expect(c.sorting.state, c.state.sort);
    expect(c.filtering.state, c.state.filter);
    expect(c.paging.state, c.state.pagination);
    expect(c.grouping.state, c.state.group);
  });

  group('state\$ emits its slice, distinctly', () {
    Future<List<T>> collect<T>(
      Stream<T> stream,
      FutureOr<void> Function() actions,
    ) async {
      final out = <T>[];
      final sub = stream.listen(out.add);
      await _settle();
      await actions();
      await _settle();
      await sub.cancel();
      return out;
    }

    test('selection', () async {
      c = _controller();
      final out = await collect(c.selection.state$, () async {
        c.selection.setSelectionMode(SelectionMode.multiple);
        await _settle();
        c.sorting.sort(1, SortDirection.descending); // other slice
        await _settle();
        c.selection.selectRow(2);
        await _settle();
      });
      expect(out.map((s) => '${s.mode.name} ${s.selectedRowIds.toList()}'), [
        'none []',
        'multiple []',
        'multiple [2.0]',
      ]);
    });

    test('sorting', () async {
      c = _controller();
      final out = await collect(c.sorting.state$, () async {
        c.selection.setSelectionMode(SelectionMode.multiple); // other slice
        await _settle();
        c.sorting.sort(1, SortDirection.descending);
        await _settle();
      });
      expect(out.map((s) => s.sortColumn?.direction), [
        null,
        SortDirection.descending,
      ]);
    });

    test('filtering', () async {
      c = _controller();
      final out = await collect(c.filtering.state$, () async {
        c.sorting.sort(1, SortDirection.ascending); // other slice
        await _settle();
        c.filtering.filter(1, FilterOperator.equals, 'a');
        await _settle();
        c.filtering.clear();
        await _settle();
      });
      expect(out.map((s) => s.columnFilters.keys.toList()), [
        <int>[],
        [1],
        <int>[],
      ]);
    });

    test('grouping', () async {
      c = _controller();
      final out = await collect(c.grouping.state$, () async {
        c.sorting.sort(1, SortDirection.ascending); // other slice
        await _settle();
        c.grouping.groupByColumn(2);
        await _settle();
      });
      expect(out.map((s) => s.groupedColumnIds), [
        <int>[],
        [2],
      ]);
    });
  });

  test('unblocked dispatch changes state like before', () async {
    capture.block = false;
    c = _controller(i: [capture]);
    c.sorting.sort(1, SortDirection.descending);
    await _settle();
    expect(c.state.displayOrder, [3.0, 2.0, 1.0]);
  });
}
