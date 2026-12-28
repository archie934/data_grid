part of '../data_grid_controller.dart';

/// Row data operations of a [DataGridController], reached through
/// [DataGridController.data].
///
/// Every method dispatches one [DataGridEvent] through
/// [DataGridController.addEvent], so interceptors see it like any other event.
class GridDataController<T extends DataGridRow> {
  /// Creates the data controller for [_controller]. Use [DataGridController.data]
  /// rather than constructing one.
  GridDataController(this._controller);

  final DataGridController<T> _controller;

  /// Loads [rows] into the grid, replacing existing data. The current filter,
  /// sort and page are re-applied. Dispatches [LoadDataEvent].
  void setRows(List<T> rows) => _controller.addEvent(LoadDataEvent(rows: rows));

  /// Sets the total item count, for server-side pagination. Dispatches
  /// [SetTotalItemsEvent].
  void setTotalItems(int totalItems) =>
      _controller.addEvent(SetTotalItemsEvent(totalItems: totalItems));

  /// Inserts a single [row], at [position] in the display order if given,
  /// otherwise at the end. Dispatches [InsertRowEvent].
  void insertRow(T row, {int? position}) =>
      _controller.addEvent(InsertRowEvent(row: row, position: position));

  /// Inserts [rows] at the end of the grid. Dispatches [InsertRowsEvent].
  void insertRows(List<T> rows) =>
      _controller.addEvent(InsertRowsEvent(rows: rows));

  /// Deletes the row identified by [rowId]. Dispatches [DeleteRowEvent].
  void deleteRow(double rowId) =>
      _controller.addEvent(DeleteRowEvent(rowId: rowId));

  /// Deletes every row whose ID is in [rowIds]. Dispatches [DeleteRowsEvent].
  void deleteRows(Set<double> rowIds) =>
      _controller.addEvent(DeleteRowsEvent(rowIds: rowIds));

  /// Replaces the row at [rowId] with [newRow]. Dispatches [UpdateRowEvent].
  void updateRow(double rowId, T newRow) =>
      _controller.addEvent(UpdateRowEvent(rowId: rowId, newRow: newRow));

  /// Writes [value] into the cell at [rowId] / [columnId] through the column's
  /// `cellValueSetter`, mutating the row in place. Only the affected cells
  /// rebuild. Dispatches [UpdateCellEvent].
  void updateCell(double rowId, int columnId, dynamic value) =>
      _controller.addEvent(
        UpdateCellEvent(rowId: rowId, columnId: columnId, value: value),
      );

  /// Asks cells to re-read their value without changing any state.
  ///
  /// Cells normally detect changes on their own: an edit notifies the row and
  /// each cell diffs its own [DataGridColumn.valueAccessor]. Call this for what
  /// that can't see — a row mutated by application code rather than through
  /// [updateCell] or an inline edit, or a `cellWidget` that reads fields
  /// straight off `CellScope.row` instead of going through an accessor.
  ///
  /// [rowIds] empty refreshes every row; [columnIds] null refreshes every
  /// column of the named rows. Only the matching cells rebuild — no state is
  /// emitted and the virtualization window is untouched. Dispatches
  /// [RefreshCellsEvent].
  void refreshCells({List<double> rowIds = const [], List<int>? columnIds}) =>
      _controller.addEvent(
        RefreshCellsEvent(rowIds: rowIds, columnIds: columnIds),
      );
}
