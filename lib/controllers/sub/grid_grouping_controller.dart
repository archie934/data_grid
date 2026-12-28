part of '../data_grid_controller.dart';

/// Row grouping of a [DataGridController], reached through
/// [DataGridController.grouping].
class GridGroupingController<T extends DataGridRow> {
  /// Creates the grouping controller for [_controller]. Use
  /// [DataGridController.grouping] rather than constructing one.
  GridGroupingController(this._controller);

  final DataGridController<T> _controller;

  /// The current [GroupState].
  GroupState get state => _controller.state.group;

  /// Stream of [GroupState] changes. Emits the current value first, then only
  /// when the grouping changes.
  Stream<GroupState> get state$ =>
      _controller.state$.map((s) => s.group).distinct();

  /// Groups rows by [columnId], appending it as the innermost grouping level.
  /// With [replace], [columnId] becomes the only grouped column. Dispatches
  /// [GroupByColumnEvent].
  void groupByColumn(int columnId, {bool replace = false}) => _controller
      .addEvent(GroupByColumnEvent(columnId: columnId, replace: replace));

  /// Removes the grouping level for [columnId]; deeper levels move up.
  /// Dispatches [UngroupColumnEvent].
  void ungroupColumn(int columnId) =>
      _controller.addEvent(UngroupColumnEvent(columnId: columnId));

  /// Sets the grouped columns, outermost level first. An empty list clears
  /// grouping. Dispatches [SetGroupedColumnsEvent].
  void setGroupedColumns(List<int> columnIds) =>
      _controller.addEvent(SetGroupedColumnsEvent(columnIds: columnIds));

  /// Expands every group at every level. Dispatches [ExpandAllGroupsEvent].
  void expandAll() => _controller.addEvent(ExpandAllGroupsEvent());

  /// Collapses every group at every level. Dispatches
  /// [CollapseAllGroupsEvent].
  void collapseAll() => _controller.addEvent(CollapseAllGroupsEvent());

  /// Toggles the expanded/collapsed state of the group identified by
  /// [groupKey]. Dispatches [ToggleGroupExpansionEvent].
  void toggleExpansion(String groupKey) =>
      _controller.addEvent(ToggleGroupExpansionEvent(groupKey: groupKey));
}
