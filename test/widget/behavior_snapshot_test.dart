// Characterization tests: they pin down what the controller emits today so
// that the state/controller refactor (sub-controllers, sliced state, shared
// view recompute) can be proven not to change behavior. If one of these fails
// after a refactor, the refactor changed behavior. Fix the refactor, don't
// re-record the expectation, unless the change is intended.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_data_grid/data_grid.dart';

class SnapRow extends DataGridRow {
  String name;
  String city;
  double price;

  SnapRow({
    required double id,
    required this.name,
    required this.city,
    required this.price,
  }) {
    this.id = id;
  }
}

List<DataGridColumn<SnapRow>> _columns({
  bool Function(dynamic, dynamic)? validator,
}) => [
  DataGridColumn<SnapRow>(
    id: 1,
    title: 'Name',
    width: 100,
    valueAccessor: (r) => r.name,
    cellValueSetter: (r, v) => r.name = v as String,
    validator: validator,
  ),
  DataGridColumn<SnapRow>(
    id: 2,
    title: 'City',
    width: 100,
    valueAccessor: (r) => r.city,
  ),
  DataGridColumn<SnapRow>(
    id: 3,
    title: 'Price',
    width: 80,
    valueAccessor: (r) => r.price,
  ),
];

List<SnapRow> _rows(int n) => [
  for (var i = 1; i <= n; i++)
    SnapRow(
      id: i.toDouble(),
      name: 'n${(n - i).toString().padLeft(6, '0')}',
      city: i.isEven ? 'NY' : 'LA',
      price: (i * 7 % 13).toDouble(),
    ),
];

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 60));

/// One line per emission: the slices that changed relative to the previous
/// emission, plus the scalar fields and the visible ids.
String _describe(DataGridState<SnapRow>? prev, DataGridState<SnapRow> s) {
  final changed = <String>[
    if (prev == null || prev.columns != s.columns) 'columns',
    if (prev == null || prev.rowsById != s.rowsById) 'rowsById',
    if (prev == null || prev.displayOrder != s.displayOrder) 'displayOrder',
    if (prev == null || prev.selection != s.selection) 'selection',
    if (prev == null || prev.sort != s.sort) 'sort',
    if (prev == null || prev.filter != s.filter) 'filter',
    if (prev == null || prev.group != s.group) 'group',
    if (prev == null || prev.edit != s.edit) 'edit',
    if (prev == null || prev.pagination != s.pagination) 'pagination',
  ];
  final ids = s.displayOrder.length > 8
      ? '${s.displayOrder.length} ids'
      : s.displayOrder.map((d) => d.toInt()).join(',');
  return '[${changed.join(' ')}] total=${s.totalItems} '
      'loading=${s.isLoading}${s.loadingMessage != null ? '(${s.loadingMessage})' : ''} '
      'page=${s.pagination.currentPage}/${s.pagination.enabled} ids=$ids';
}

class _Recorder {
  final List<String> lines = [];
  late final StreamSubscription<DataGridState<SnapRow>> _sub;
  DataGridState<SnapRow>? _prev;

  _Recorder(DataGridController<SnapRow> c) {
    _sub = c.state$.listen((s) {
      lines.add(_describe(_prev, s));
      _prev = s;
    });
  }

  Future<void> cancel() => _sub.cancel();
}

class _OrderInterceptor extends DataGridInterceptor<SnapRow> {
  final List<String> log;
  final bool Function(DataGridEvent event)? blockEvent;
  final bool Function(DataGridEvent? event)? blockUpdate;

  _OrderInterceptor(this.log, {this.blockEvent, this.blockUpdate});

  @override
  DataGridEvent? onBeforeEvent(DataGridEvent event, DataGridState<SnapRow> s) {
    log.add('beforeEvent ${event.runtimeType}');
    return blockEvent?.call(event) == true ? null : event;
  }

  @override
  DataGridState<SnapRow>? onBeforeStateUpdate(
    DataGridState<SnapRow> n,
    DataGridState<SnapRow> o,
    DataGridEvent? event,
  ) {
    log.add('beforeUpdate ${event?.runtimeType}');
    return blockUpdate?.call(event) == true ? null : n;
  }

  @override
  void onAfterStateUpdate(
    DataGridState<SnapRow> n,
    DataGridState<SnapRow> o,
    DataGridEvent? event,
  ) {
    log.add('afterUpdate ${event?.runtimeType}');
  }

  @override
  void onError(Object error, StackTrace st, DataGridEvent? event) {
    log.add('error ${event?.runtimeType}: $error');
  }
}

class _ThrowingEvent extends DataGridEvent {
  @override
  DataGridState<T>? apply<T extends DataGridRow>(context) =>
      throw StateError('boom');
}

void main() {
  test('scripted session emits the recorded sequence', () async {
    final c = DataGridController<SnapRow>(
      sortDebounce: Duration.zero,
      initialColumns: _columns(),
      initialRows: _rows(6),
    );
    addTearDown(c.dispose);
    final rec = _Recorder(c);

    c.sorting.sort(3, SortDirection.ascending);
    await _settle();
    c.filtering.filter(2, FilterOperator.equals, 'NY');
    await _settle();
    c.paging.enable(true);
    await _settle();
    c.paging.setPageSize(2);
    await _settle();
    c.paging.nextPage();
    await _settle();
    c.paging.enable(false);
    await _settle();
    c.grouping.groupByColumn(2);
    await _settle();
    c.grouping.expandAll();
    await _settle();
    c.selection.setSelectionMode(SelectionMode.multiple);
    await _settle();
    c.selection.selectRow(2, multiSelect: true);
    await _settle();
    c.editing.startEditCell(2, 1);
    await _settle();
    c.editing.updateCellEditValue('edited');
    await _settle();
    c.editing.commitCellEdit();
    await _settle();
    c.grouping.ungroupColumn(2);
    await _settle();
    c.filtering.clear();
    await _settle();
    await rec.cancel();

    expect(rec.lines, _expectedSession);
    expect(c.state.rowsById[2]!.name, 'edited');
  });

  test('large filter and sort toggle loading around the result', () async {
    final c = DataGridController<SnapRow>(
      sortDebounce: Duration.zero,
      initialColumns: _columns(),
      initialRows: _rows(10001),
    );
    addTearDown(c.dispose);
    final rec = _Recorder(c);

    c.filtering.filter(2, FilterOperator.equals, 'NY');
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    c.sorting.sort(3, SortDirection.descending);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    await rec.cancel();

    expect(rec.lines, _expectedLoading);
  });

  test('interceptor hook order, blocking and errors', () async {
    final log = <String>[];
    final c = DataGridController<SnapRow>(
      sortDebounce: Duration.zero,
      initialColumns: _columns(),
      initialRows: _rows(3),
      interceptors: [
        _OrderInterceptor(
          log,
          blockEvent: (e) => e is SetPageSizeEvent,
          blockUpdate: (e) => e is EnablePaginationEvent,
        ),
      ],
    );
    addTearDown(c.dispose);

    c.selection.selectRow(1);
    await _settle();
    c.filtering.filter(2, FilterOperator.equals, 'NY');
    await _settle();
    c.paging.setPageSize(10); // blocked before apply
    await _settle();
    c.paging.enable(true); // applied, but the update is blocked
    await _settle();
    c.addEvent(_ThrowingEvent());
    await _settle();

    expect(c.state.pagination.enabled, isFalse);
    expect(c.state.pagination.pageSize, 50);
    expect(log, _expectedInterceptorLog);
  });

  group('edit commit path', () {
    test('validator rejection cancels the edit', () async {
      final events = <String>[];
      final c = DataGridController<SnapRow>(
        initialColumns: _columns(validator: (o, n) => n != 'bad'),
        initialRows: _rows(3),
        interceptors: [_OrderInterceptor(events)],
      );
      addTearDown(c.dispose);

      c.editing.startEditCell(1, 1);
      c.editing.updateCellEditValue('bad');
      await _settle();
      c.editing.commitCellEdit();
      await _settle();

      expect(c.state.edit.isEditing, isFalse);
      expect(c.state.rowsById[1]!.name, isNot('bad'));
      expect(
        events.where((e) => e.startsWith('beforeEvent')),
        contains('beforeEvent CancelCellEditEvent'),
      );
    });

    test('onCellCommit returning false rejects', () async {
      final c = DataGridController<SnapRow>(
        initialColumns: _columns(),
        initialRows: _rows(3),
        onCellCommit: (rowId, columnId, oldValue, newValue) async => false,
      );
      addTearDown(c.dispose);
      final original = c.state.rowsById[1]!.name;

      c.editing.startEditCell(1, 1);
      c.editing.updateCellEditValue('nope');
      await _settle();
      c.editing.commitCellEdit();
      await _settle();

      expect(c.state.edit.isEditing, isFalse);
      expect(c.state.rowsById[1]!.name, original);
    });

    test('success mutates in place and notifies cellValueChanges', () async {
      final c = DataGridController<SnapRow>(
        initialColumns: _columns(),
        initialRows: _rows(3),
      );
      addTearDown(c.dispose);
      final changes = <CellValueChange>[];
      final sub = c.cellValueChanges.listen(changes.add);
      addTearDown(sub.cancel);
      final rowsBefore = c.state.rowsById;

      c.editing.startEditCell(1, 1);
      c.editing.updateCellEditValue('ok');
      await _settle();
      c.editing.commitCellEdit();
      await _settle();

      expect(c.state.rowsById[1]!.name, 'ok');
      expect(c.state.rowsById == rowsBefore, isTrue);
      expect(changes, hasLength(1));
      expect(changes.single.affectsRow(1), isTrue);
    });
  });

  test('selection made during a running large filter survives', () async {
    final c = DataGridController<SnapRow>(
      initialColumns: _columns(),
      initialRows: _rows(10001),
    );
    addTearDown(c.dispose);
    c.selection.setSelectionMode(SelectionMode.multiple);
    await _settle();

    c.filtering.filter(2, FilterOperator.equals, 'NY');
    c.selection.selectRow(
      2,
      multiSelect: true,
    ); // lands while the isolate filter runs
    await Future<void>.delayed(const Duration(milliseconds: 1500));

    expect(c.state.filter.hasFilters, isTrue);
    expect(c.state.selection.selectedRowIds, contains(2.0));
  });
}

// Recorded from the pre-refactor controller (0.3.1).

// Quirk kept on purpose: disabling pagination leaves currentPage at 2.
const _expectedSession = <String>[
  '[columns rowsById displayOrder selection sort filter group edit pagination] total=6 loading=false page=1/false ids=1,2,3,4,5,6',
  '[displayOrder sort] total=6 loading=false page=1/false ids=2,4,6,1,3,5',
  '[displayOrder filter] total=3 loading=false page=1/false ids=2,4,6',
  '[displayOrder pagination] total=3 loading=false page=1/true ids=2,4,6',
  '[displayOrder pagination] total=3 loading=false page=1/true ids=1,2',
  '[displayOrder pagination] total=3 loading=false page=2/true ids=3',
  '[displayOrder pagination] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[group] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[group] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[selection] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[selection] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[selection edit] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[edit] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[edit] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[group] total=6 loading=false page=2/false ids=1,2,3,4,5,6',
  '[displayOrder filter] total=6 loading=false page=2/false ids=2,4,6,1,3,5',
];

// Quirk kept on purpose: loadingMessage isn't cleared when loading ends.
const _expectedLoading = <String>[
  '[columns rowsById displayOrder selection sort filter group edit pagination] total=10001 loading=false page=1/false ids=10001 ids',
  '[] total=10001 loading=true(Filtering data...) page=1/false ids=10001 ids',
  '[displayOrder filter] total=5000 loading=true(Filtering data...) page=1/false ids=5000 ids',
  '[] total=5000 loading=false(Filtering data...) page=1/false ids=5000 ids',
  '[] total=5000 loading=true(Sorting data...) page=1/false ids=5000 ids',
  '[displayOrder sort] total=5000 loading=false(Sorting data...) page=1/false ids=5000 ids',
];

// selectRow in SelectionMode.none produces no state, so no update hooks run.
const _expectedInterceptorLog = <String>[
  'beforeEvent SelectRowEvent',
  'beforeEvent FilterEvent',
  'beforeUpdate FilterEvent',
  'afterUpdate FilterEvent',
  'beforeEvent SetPageSizeEvent',
  'beforeEvent EnablePaginationEvent',
  'beforeUpdate EnablePaginationEvent',
  'beforeEvent _ThrowingEvent',
  'error _ThrowingEvent: Bad state: boom',
];
