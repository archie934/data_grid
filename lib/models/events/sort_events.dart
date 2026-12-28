import 'package:flutter_data_grid/models/data/row.dart';
import 'package:flutter_data_grid/models/state/grid_state.dart';
import 'package:flutter_data_grid/models/events/base_event.dart';
import 'package:flutter_data_grid/models/events/event_context.dart';
import 'package:flutter_data_grid/models/enums/sort_direction.dart';
import 'package:flutter_data_grid/utils/view_pipeline.dart';

/// Applies or changes the sort on a column.
class SortEvent extends DataGridEvent {
  final int columnId;
  final SortDirection? direction;

  SortEvent({required this.columnId, this.direction});

  @override
  bool shouldShowLoading(DataGridState state) => state.rowsById.length > 1000;

  @override
  String? loadingMessage() => 'Sorting data...';

  @override
  DataGridState<T>? apply<T extends DataGridRow>(EventContext<T> context) {
    context.sortDelegate.handleSort(this, context.state, (result) {
      final view = paginateView(
        result.displayOrder,
        context.state.pagination,
        resetPage: true,
      );

      final newState = context.state.copyWith(
        sort: result.sortState,
        pagination: view.pagination,
        displayOrder: view.displayOrder,
        totalItems: view.totalItems,
      );
      context.dispatchEvent(SortCompleteEvent(newState: newState));
    });
    return null;
  }
}

/// Internal event dispatched when an async sort operation completes.
class SortCompleteEvent<T extends DataGridRow> extends DataGridEvent {
  final DataGridState<T> newState;

  SortCompleteEvent({required this.newState});

  @override
  DataGridState<R>? apply<R extends DataGridRow>(EventContext<R> context) {
    return (newState as DataGridState<R>).copyWith(isLoading: false);
  }
}
