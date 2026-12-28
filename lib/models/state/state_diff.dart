import 'package:flutter_data_grid/models/state/grid_state.dart';

/// Aspects of grid state that widgets can selectively depend on.
///
/// To add one: add the value here and its predicate to [aspectChanged].
/// That's the only place change detection is defined; both
/// `DataGridStateScope` and the grid's emission filter read it.
enum DataGridAspect {
  columns,
  data,
  selection,
  edit,
  sort,
  filter,
  group,
  pagination,
  loading,
}

/// Whether two states differ in a way a dependent on an aspect cares about.
typedef AspectChanged = bool Function(DataGridState a, DataGridState b);

/// The single source of truth for "did this aspect change".
///
/// Collection fields (`columns`, `rowsById`, `displayOrder`) are compared
/// with `==`, which on Freezed's `EqualUnmodifiable*View`s is an O(1)
/// source-identity check. Never compare them with `identical`: Freezed
/// re-wraps them on every access.
const Map<DataGridAspect, AspectChanged> aspectChanged = {
  DataGridAspect.columns: _columnsChanged,
  DataGridAspect.data: _dataChanged,
  DataGridAspect.selection: _selectionChanged,
  DataGridAspect.edit: _editChanged,
  DataGridAspect.sort: _sortChanged,
  DataGridAspect.filter: _filterChanged,
  DataGridAspect.group: _groupChanged,
  DataGridAspect.pagination: _paginationChanged,
  DataGridAspect.loading: _loadingChanged,
};

// `columns` also covers the selection mode, because multi-select adds the
// checkbox column to the effective columns.
bool _columnsChanged(DataGridState a, DataGridState b) =>
    a.columns != b.columns || a.selection.mode != b.selection.mode;

bool _dataChanged(DataGridState a, DataGridState b) =>
    a.displayOrder != b.displayOrder || a.rowsById != b.rowsById;

bool _selectionChanged(DataGridState a, DataGridState b) =>
    a.selection != b.selection;

bool _editChanged(DataGridState a, DataGridState b) => a.edit != b.edit;

bool _sortChanged(DataGridState a, DataGridState b) => a.sort != b.sort;

bool _filterChanged(DataGridState a, DataGridState b) => a.filter != b.filter;

bool _groupChanged(DataGridState a, DataGridState b) => a.group != b.group;

bool _paginationChanged(DataGridState a, DataGridState b) =>
    a.pagination != b.pagination;

bool _loadingChanged(DataGridState a, DataGridState b) =>
    a.isLoading != b.isLoading || a.loadingMessage != b.loadingMessage;

/// Whether [a] and [b] differ in anything a widget can observe: any aspect,
/// `totalItems`, or any extension.
bool stateObservablyChanged(DataGridState a, DataGridState b) {
  if (identical(a, b)) return false;
  for (final changed in aspectChanged.values) {
    if (changed(a, b)) return true;
  }
  return a.totalItems != b.totalItems || a.extensions != b.extensions;
}
