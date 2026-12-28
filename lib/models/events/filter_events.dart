import 'package:flutter_data_grid/models/data/row.dart';
import 'package:flutter_data_grid/models/state/grid_state.dart';
import 'package:flutter_data_grid/models/events/base_event.dart';
import 'package:flutter_data_grid/models/events/event_context.dart';
import 'package:flutter_data_grid/models/enums/filter_operator.dart';
import 'package:flutter_data_grid/utils/view_pipeline.dart';

/// Applies a filter on a column with the given operator and value.
class FilterEvent extends DataGridEvent {
  final int columnId;
  final FilterOperator operator;
  final dynamic value;

  FilterEvent({
    required this.columnId,
    required this.operator,
    required this.value,
  });

  @override
  bool shouldShowLoading(DataGridState state) => state.rowsById.length > 10000;

  @override
  String? loadingMessage() => 'Filtering data...';

  @override
  Future<DataGridState<T>?> apply<T extends DataGridRow>(
    EventContext<T> context,
  ) async {
    // Check if column is filterable
    final column = context.state.columns.firstWhere(
      (c) => c.id == columnId,
      orElse: () => throw StateError('Column $columnId not found'),
    );
    if (!column.filterable) return null;

    final updatedFilters = Map<int, ColumnFilter>.from(
      context.state.filter.columnFilters,
    );
    updatedFilters[columnId] = ColumnFilter(
      columnId: columnId,
      operator: operator,
      value: value,
    );

    final updatedFilter = context.state.filter.copyWith(
      columnFilters: updatedFilters,
    );

    final pending = recomputeView(
      context,
      filters: updatedFilters.values.toList(),
      unfilteredIds: () => context.state.rowsById.keys.toList(),
      resetPage: true,
    );
    final view = pending is ViewResult ? pending : await pending;

    return context.state.copyWith(
      filter: updatedFilter,
      pagination: view.pagination,
      displayOrder: view.displayOrder,
      totalItems: view.totalItems,
    );
  }
}

/// Clears the filter on a specific column, or all filters if [columnId] is null.
class ClearFilterEvent extends DataGridEvent {
  final int? columnId;

  ClearFilterEvent({this.columnId});

  @override
  bool shouldShowLoading(DataGridState state) => state.rowsById.length > 10000;

  @override
  String? loadingMessage() => 'Clearing filters...';

  @override
  Future<DataGridState<T>?> apply<T extends DataGridRow>(
    EventContext<T> context,
  ) async {
    final updatedFilters = Map<int, ColumnFilter>.from(
      context.state.filter.columnFilters,
    );

    if (columnId != null) {
      updatedFilters.remove(columnId);
    } else {
      updatedFilters.clear();
    }

    final updatedFilter = context.state.filter.copyWith(
      columnFilters: updatedFilters,
    );

    final pending = recomputeView(
      context,
      filters: updatedFilters.values.toList(),
      unfilteredIds: () => context.state.rowsById.keys.toList(),
      resetPage: true,
    );
    final view = pending is ViewResult ? pending : await pending;

    return context.state.copyWith(
      filter: updatedFilter,
      pagination: view.pagination,
      displayOrder: view.displayOrder,
      totalItems: view.totalItems,
    );
  }
}
