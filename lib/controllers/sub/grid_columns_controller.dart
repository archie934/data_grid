part of '../data_grid_controller.dart';

/// Column configuration of a [DataGridController], reached through
/// [DataGridController.columns].
class GridColumnsController<T extends DataGridRow> {
  /// Creates the columns controller for [_controller]. Use
  /// [DataGridController.columns] rather than constructing one.
  GridColumnsController(this._controller);

  final DataGridController<T> _controller;

  /// Replaces the column definitions.
  ///
  /// Unlike the other operations this is a direct, synchronous state update,
  /// not an event: interceptors' `onBeforeStateUpdate`/`onAfterStateUpdate`
  /// run with a `null` event, and `onBeforeEvent` is not called.
  void setColumns(List<DataGridColumn<T>> columns) => _controller._pipeline
      .updateState(_controller.state.copyWith(columns: columns), null);

  /// Shows or hides the column identified by [columnId]. Dispatches
  /// [SetColumnVisibilityEvent].
  void setColumnVisibility(int columnId, bool visible) => _controller.addEvent(
    SetColumnVisibilityEvent(columnId: columnId, visible: visible),
  );

  /// Pins or unpins the column identified by [columnId]. Dispatches
  /// [SetColumnPinnedEvent].
  void setColumnPinned(int columnId, bool pinned) => _controller.addEvent(
    SetColumnPinnedEvent(columnId: columnId, pinned: pinned),
  );

  /// Resizes the column identified by [columnId] to [newWidth]. Dispatches
  /// [ColumnResizeEvent].
  void resizeColumn(int columnId, double newWidth) => _controller.addEvent(
    ColumnResizeEvent(columnId: columnId, newWidth: newWidth),
  );

  /// Moves the column at [oldIndex] to [newIndex]. Dispatches
  /// [ColumnReorderEvent].
  void reorderColumn(int oldIndex, int newIndex) => _controller.addEvent(
    ColumnReorderEvent(oldIndex: oldIndex, newIndex: newIndex),
  );
}
