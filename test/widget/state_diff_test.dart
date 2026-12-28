import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_data_grid/data_grid.dart';
import 'package:flutter_data_grid/models/state/state_diff.dart';

class _Row extends DataGridRow {
  _Row(double id) {
    this.id = id;
  }
}

class _Ext extends GridStateExtension<_Ext> {
  final int v;
  const _Ext(this.v);
}

void main() {
  final base = DataGridState<_Row>.initial().copyWith(
    columns: [DataGridColumn<_Row>(id: 1, title: 'A', width: 10)],
    rowsById: {1: _Row(1)},
    displayOrder: [1],
    totalItems: 1,
  );

  Set<DataGridAspect> changedAspects(DataGridState<_Row> next) => {
    for (final e in aspectChanged.entries)
      if (e.value(base, next)) e.key,
  };

  // Each mutation and the aspects the old hand-written switch in
  // DataGridStateScope.updateShouldNotifyDependent reported for it.
  final cases = <String, (DataGridState<_Row>, Set<DataGridAspect>)>{
    'columns': (
      base.copyWith(columns: [...base.columns]),
      {DataGridAspect.columns},
    ),
    'selection mode': (
      base.copyWith(
        selection: base.selection.copyWith(mode: SelectionMode.multiple),
      ),
      {DataGridAspect.columns, DataGridAspect.selection},
    ),
    'selected rows': (
      base.copyWith(selection: base.selection.copyWith(selectedRowIds: {1})),
      {DataGridAspect.selection},
    ),
    'rowsById': (
      base.copyWith(rowsById: {...base.rowsById}),
      {DataGridAspect.data},
    ),
    'displayOrder': (
      base.copyWith(displayOrder: [...base.displayOrder]),
      {DataGridAspect.data},
    ),
    'edit': (
      base.copyWith(edit: const EditState(editingCellId: '1.0_1')),
      {DataGridAspect.edit},
    ),
    'sort': (
      base.copyWith(
        sort: const SortState(
          sortColumn: SortColumn(
            columnId: 1,
            direction: SortDirection.ascending,
          ),
        ),
      ),
      {DataGridAspect.sort},
    ),
    'filter': (
      base.copyWith(
        filter: const FilterState(
          columnFilters: {
            1: ColumnFilter(
              columnId: 1,
              operator: FilterOperator.equals,
              value: 'x',
            ),
          },
        ),
      ),
      {DataGridAspect.filter},
    ),
    'group': (
      base.copyWith(
        group: const GroupState(groupedColumnIds: [1], expandedGroups: {}),
      ),
      {DataGridAspect.group},
    ),
    'pagination': (
      base.copyWith(pagination: const PaginationState(enabled: true)),
      {DataGridAspect.pagination},
    ),
    'isLoading': (base.copyWith(isLoading: true), {DataGridAspect.loading}),
    'loadingMessage': (
      base.copyWith(loadingMessage: 'x'),
      {DataGridAspect.loading},
    ),
    'totalItems': (base.copyWith(totalItems: 9), <DataGridAspect>{}),
    'extension': (base.withExtension(const _Ext(1)), <DataGridAspect>{}),
  };

  for (final MapEntry(key: name, value: (next, expected)) in cases.entries) {
    test('$name changes exactly $expected', () {
      expect(changedAspects(next), expected);
    });
  }

  test('every aspect has a predicate', () {
    expect(aspectChanged.keys.toSet(), DataGridAspect.values.toSet());
  });

  test('stateObservablyChanged covers aspects, totalItems and extensions', () {
    expect(stateObservablyChanged(base, base), isFalse);
    expect(stateObservablyChanged(base, base.copyWith()), isFalse);
    for (final MapEntry(key: name, value: (next, _)) in cases.entries) {
      expect(stateObservablyChanged(base, next), isTrue, reason: name);
    }
  });
}
