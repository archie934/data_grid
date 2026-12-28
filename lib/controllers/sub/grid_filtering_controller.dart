part of '../data_grid_controller.dart';

/// Filtering of a [DataGridController], reached through
/// [DataGridController.filtering].
class GridFilteringController<T extends DataGridRow> {
  /// Creates the filtering controller for [_controller]. Use
  /// [DataGridController.filtering] rather than constructing one.
  GridFilteringController(this._controller);

  final DataGridController<T> _controller;

  /// The current [FilterState].
  FilterState get state => _controller.state.filter;

  /// Stream of [FilterState] changes. Emits the current value first, then
  /// only when the filters change.
  Stream<FilterState> get state$ =>
      _controller.state$.map((s) => s.filter).distinct();

  /// Filters [columnId] with [operator] against [value], replacing any filter
  /// already on that column. Resets to page 1. Dispatches [FilterEvent].
  void filter(int columnId, FilterOperator operator, dynamic value) =>
      _controller.addEvent(
        FilterEvent(columnId: columnId, operator: operator, value: value),
      );

  /// Clears the filter on [columnId], or every filter if [columnId] is null.
  /// Resets to page 1. Dispatches [ClearFilterEvent].
  void clear({int? columnId}) =>
      _controller.addEvent(ClearFilterEvent(columnId: columnId));
}
