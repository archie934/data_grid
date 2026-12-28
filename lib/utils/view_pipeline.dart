import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_data_grid/models/data/row.dart';
import 'package:flutter_data_grid/models/events/event_context.dart';
import 'package:flutter_data_grid/models/state/grid_state.dart';

/// The visible view produced by [recomputeView] / [paginateView].
class ViewResult {
  /// Creates a view result.
  const ViewResult({
    required this.displayOrder,
    required this.totalItems,
    required this.pagination,
  });

  /// The row IDs to display: filtered, sorted and, with client-side
  /// pagination enabled, cut to the current page.
  final List<double> displayOrder;

  /// The number of rows across all pages, i.e. before page slicing.
  final int totalItems;

  /// The pagination to store, reset to page 1 if requested and enabled.
  final PaginationState pagination;
}

/// Cuts [ids] to the page described by [pagination].
///
/// The page bounds are computed from [totalItems] (defaults to
/// `ids.length`) and clamped to `ids.length`, so a page past the end yields an
/// empty list rather than throwing.
List<double> slicePage(
  List<double> ids,
  PaginationState pagination, {
  int? totalItems,
}) {
  final total = totalItems ?? ids.length;
  final startIndex = pagination.startIndex(total);
  final endIndex = pagination.endIndex(total);
  return ids.sublist(
    math.min(startIndex, ids.length),
    math.min(endIndex, ids.length),
  );
}

/// Applies [pagination] to the already filtered and sorted [ids].
///
/// With [resetPage] and pagination enabled, the page goes back to 1. The list
/// is sliced only for client-side pagination; server-side pagination and
/// disabled pagination keep [ids] as-is.
ViewResult paginateView(
  List<double> ids,
  PaginationState pagination, {
  bool resetPage = false,
}) {
  final totalItems = ids.length;
  final newPagination = resetPage && pagination.enabled
      ? pagination.copyWith(currentPage: 1)
      : pagination;
  final displayOrder = pagination.enabled && !pagination.serverSide
      ? slicePage(ids, newPagination)
      : ids;
  return ViewResult(
    displayOrder: displayOrder,
    totalItems: totalItems,
    pagination: newPagination,
  );
}

/// Recomputes the visible view: filter → sort → paginate.
///
/// - [rowsById] defaults to the context's rows; pass the new map when the
///   event changes the data.
/// - [unfilteredIds] is called, only when there are no filters, for the IDs
///   to sort as-is.
/// - [filters] defaults to the context's active filters; an empty list skips
///   the filter delegate.
/// - The sort is the context's current sort.
/// - With [paginate] false the result isn't page-sliced (its
///   [ViewResult.pagination] is the context's, unchanged).
///
/// Returns synchronously when there is nothing to filter, so an event that
/// awaits only when the result is a [Future] keeps its original timing.
FutureOr<ViewResult> recomputeView<T extends DataGridRow>(
  EventContext<T> context, {
  required List<double> Function() unfilteredIds,
  Map<double, T>? rowsById,
  List<ColumnFilter>? filters,
  bool paginate = true,
  bool resetPage = false,
}) {
  final state = context.state;
  final rows = rowsById ?? state.rowsById;
  final activeFilters =
      filters ??
      (state.filter.hasFilters
          ? state.filter.columnFilters.values.toList()
          : const <ColumnFilter>[]);

  ViewResult finish(List<double> filteredIds) {
    final sortedIds = state.sort.hasSort
        ? context.dataIndexer.sortIds(
            rows,
            filteredIds,
            state.sort.sortColumn!,
            state.columns,
          )
        : filteredIds;
    if (!paginate) {
      return ViewResult(
        displayOrder: sortedIds,
        totalItems: sortedIds.length,
        pagination: state.pagination,
      );
    }
    return paginateView(sortedIds, state.pagination, resetPage: resetPage);
  }

  if (activeFilters.isEmpty) return finish(unfilteredIds());
  return context.filterDelegate
      .applyFilters(
        rowsById: rows,
        filters: activeFilters,
        columns: state.columns,
      )
      .then(finish);
}
