part of '../data_grid_controller.dart';

/// Row and cell selection of a [DataGridController], reached through
/// [DataGridController.selection].
class GridSelectionController<T extends DataGridRow> {
  /// Creates the selection controller for [_controller]. Use
  /// [DataGridController.selection] rather than constructing one.
  GridSelectionController(this._controller);

  final DataGridController<T> _controller;

  /// The current [SelectionState].
  SelectionState get state => _controller.state.selection;

  /// Stream of [SelectionState] changes. Emits the current value first, then
  /// only when the selection changes.
  Stream<SelectionState> get state$ =>
      _controller.state$.map((s) => s.selection).distinct();

  /// Changes the row selection mode. Dispatches [SetSelectionModeEvent].
  void setSelectionMode(SelectionMode mode) =>
      _controller.addEvent(SetSelectionModeEvent(mode: mode));

  /// Switches between [SelectionMode.multiple] (true) and
  /// [SelectionMode.none] (false).
  void enableMultiSelect(bool enable) =>
      setSelectionMode(enable ? SelectionMode.multiple : SelectionMode.none);

  /// Disables row selection entirely ([SelectionMode.none]).
  void disableSelection() => setSelectionMode(SelectionMode.none);

  /// Selects the row identified by [rowId]; with [multiSelect] it toggles the
  /// row in the existing selection. Dispatches [SelectRowEvent].
  void selectRow(double rowId, {bool multiSelect = false}) => _controller
      .addEvent(SelectRowEvent(rowId: rowId, multiSelect: multiSelect));

  /// Selects every row between [startRowId] and [endRowId] inclusive, in
  /// display order. Dispatches [SelectRowsRangeEvent].
  void selectRowsRange(double startRowId, double endRowId) =>
      _controller.addEvent(
        SelectRowsRangeEvent(startRowId: startRowId, endRowId: endRowId),
      );

  /// Selects all rows, or only [rowIds] if given. Dispatches
  /// [SelectAllRowsEvent].
  void selectAllRows({Set<double>? rowIds}) =>
      _controller.addEvent(SelectAllRowsEvent(rowIds: rowIds));

  /// Clears all row and cell selections. Dispatches [ClearSelectionEvent].
  void clearSelection() => _controller.addEvent(ClearSelectionEvent());

  /// Focuses the cell at [rowId] / [columnId], replacing the focused-cells
  /// path. Dispatches [FocusCellEvent].
  void focusCell(double rowId, int columnId) =>
      _controller.addEvent(FocusCellEvent(rowId: rowId, columnId: columnId));

  /// Appends the cell at [rowId] / [columnId] to the focused-cells path.
  /// Dispatches [ShiftSelectCellEvent].
  void shiftSelectCell(double rowId, int columnId) => _controller.addEvent(
    ShiftSelectCellEvent(rowId: rowId, columnId: columnId),
  );

  /// Toggles the cell at [rowId] / [columnId] in or out of the focused-cells
  /// path. Dispatches [ToggleCellInSelectionEvent].
  void toggleCellInSelection(double rowId, int columnId) => _controller
      .addEvent(ToggleCellInSelectionEvent(rowId: rowId, columnId: columnId));

  /// Clears the focused-cells path. Dispatches [ClearCellSelectionEvent].
  void clearCellSelection() => _controller.addEvent(ClearCellSelectionEvent());

  /// Moves cell focus one step in [direction]; [extend] grows or shrinks the
  /// focused-cells path instead. Dispatches [NavigateCellEvent].
  void navigateCell(CellNavDirection direction, {bool extend = false}) =>
      _controller.addEvent(NavigateCellEvent(direction, extend: extend));

  /// Copies the focused cells to the system clipboard. Dispatches
  /// [CopyCellsEvent].
  void copyCells() => _controller.addEvent(CopyCellsEvent());
}
