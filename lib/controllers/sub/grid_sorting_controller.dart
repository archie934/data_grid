part of '../data_grid_controller.dart';

/// Sorting of a [DataGridController], reached through
/// [DataGridController.sorting].
class GridSortingController<T extends DataGridRow> {
  /// Creates the sorting controller for [_controller]. Use
  /// [DataGridController.sorting] rather than constructing one.
  GridSortingController(this._controller);

  final DataGridController<T> _controller;

  /// The current [SortState].
  SortState get state => _controller.state.sort;

  /// Stream of [SortState] changes. Emits the current value first, then only
  /// when the sort changes.
  Stream<SortState> get state$ =>
      _controller.state$.map((s) => s.sort).distinct();

  /// Sorts by [columnId] in [direction]; `null` clears the sort on that
  /// column. Goes through the [SortDelegate], which debounces and may run in
  /// an isolate for large data sets. Dispatches [SortEvent].
  void sort(int columnId, SortDirection? direction) =>
      _controller.addEvent(SortEvent(columnId: columnId, direction: direction));
}
