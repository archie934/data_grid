part of '../data_grid_controller.dart';

/// Inline cell editing of a [DataGridController], reached through
/// [DataGridController.editing].
class GridEditingController<T extends DataGridRow> {
  /// Creates the editing controller for [_controller]. Use
  /// [DataGridController.editing] rather than constructing one.
  GridEditingController(this._controller);

  final DataGridController<T> _controller;

  /// The current [EditState].
  EditState get state => _controller.state.edit;

  /// Begins inline editing of the cell at [rowId] / [columnId], if the column
  /// is editable and [DataGridController.canEditCell] allows it. Dispatches
  /// [StartCellEditEvent].
  void startEditCell(double rowId, int columnId) => _controller.addEvent(
    StartCellEditEvent(rowId: rowId, columnId: columnId),
  );

  /// Updates the in-progress editing value without committing. Dispatches
  /// [UpdateCellEditValueEvent].
  void updateCellEditValue(dynamic value) =>
      _controller.addEvent(UpdateCellEditValueEvent(value: value));

  /// Commits the current edit. The column's `validator` and
  /// [DataGridController.onCellCommit] run first; a rejection cancels the
  /// edit instead. Dispatches [CommitCellEditEvent].
  void commitCellEdit() => _controller.addEvent(CommitCellEditEvent());

  /// Cancels the current edit, discarding the in-progress value. Dispatches
  /// [CancelCellEditEvent].
  void cancelCellEdit() => _controller.addEvent(CancelCellEditEvent());
}
