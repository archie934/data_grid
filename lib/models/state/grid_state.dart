import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_data_grid/models/data/column.dart';
import 'package:flutter_data_grid/models/data/row.dart';
import 'package:flutter_data_grid/models/enums/selection_mode.dart';
import 'package:flutter_data_grid/models/state/grid_state_extension.dart';
import 'package:flutter_data_grid/models/state/selection_state.dart';
import 'package:flutter_data_grid/models/state/sort_state.dart';
import 'package:flutter_data_grid/models/state/filter_state.dart';
import 'package:flutter_data_grid/models/state/group_state.dart';
import 'package:flutter_data_grid/models/state/edit_state.dart';
import 'package:flutter_data_grid/models/state/pagination_state.dart';

export 'package:flutter_data_grid/models/state/grid_state_extension.dart';
export 'package:flutter_data_grid/models/state/selection_state.dart';
export 'package:flutter_data_grid/models/state/sort_state.dart';
export 'package:flutter_data_grid/models/state/filter_state.dart';
export 'package:flutter_data_grid/models/state/group_state.dart';
export 'package:flutter_data_grid/models/state/edit_state.dart';
export 'package:flutter_data_grid/models/state/pagination_state.dart';

part 'grid_state.freezed.dart';

/// Immutable snapshot of the entire data grid state.
///
/// Includes row data, column definitions, selection, sort, filter, group,
/// edit, and pagination sub-states.
@freezed
abstract class DataGridState<T extends DataGridRow> with _$DataGridState<T> {
  const factory DataGridState({
    required List<DataGridColumn<T>> columns,
    required Map<double, T> rowsById,
    required List<double> displayOrder,
    required SelectionState selection,
    required SortState sort,
    required FilterState filter,
    required GroupState group,
    required EditState edit,
    required PaginationState pagination,
    @Default(0) int totalItems,
    @Default(false) bool isLoading,
    String? loadingMessage,

    /// Custom state registered by the application. See [GridStateExtension].
    @Default(GridStateExtensions.empty) GridStateExtensions extensions,
  }) = _DataGridState;

  const DataGridState._();

  /// Creates an empty initial state with default sub-states.
  factory DataGridState.initial() => DataGridState<T>(
    columns: [],
    rowsById: {},
    displayOrder: [],
    selection: SelectionState.initial(),
    sort: SortState.initial(),
    filter: FilterState.initial(),
    group: GroupState.initial(),
    edit: EditState.initial(),
    pagination: PaginationState.initial(),
    totalItems: 0,
  );

  /// The custom state stored for [E], or null if none was registered.
  E? ext<E extends GridStateExtension<E>>() => extensions.get<E>();

  /// A copy of this state with [value] stored as the [E] extension.
  ///
  /// Return this from a custom [DataGridEvent] to update your own state.
  DataGridState<T> withExtension<E extends GridStateExtension<E>>(E value) {
    final next = extensions.put(value);
    return identical(next, extensions) ? this : copyWith(extensions: next);
  }

  /// Number of rows currently visible (after filtering/pagination).
  int get visibleRowCount => displayOrder.length;

  /// Materialised list of visible rows in display order.
  List<T> get visibleRows => displayOrder.map((id) => rowsById[id]!).toList();

  /// Columns including the auto-generated selection checkbox column
  /// when multi-select mode is active.
  List<DataGridColumn<T>> get effectiveColumns {
    if (selection.mode == SelectionMode.multiple) {
      final selectionColumn = DataGridColumn<T>.selection(pinned: true);
      return [selectionColumn, ...columns];
    }
    return columns;
  }

  /// Whether any form of row selection is enabled.
  bool get isSelectionEnabled => selection.mode != SelectionMode.none;

  /// 1-based index of the first item on the current page.
  int get currentPageStart {
    if (!pagination.enabled) return 0;
    return (pagination.currentPage - 1) * pagination.pageSize + 1;
  }

  /// 1-based index of the last item on the current page.
  int get currentPageEnd {
    if (!pagination.enabled) return totalItems;
    return math.min(pagination.currentPage * pagination.pageSize, totalItems);
  }

  /// Whether a next page is available.
  bool get hasNextPage {
    if (!pagination.enabled) return false;
    return pagination.currentPage < pagination.totalPages(totalItems);
  }

  /// Whether a previous page is available.
  bool get hasPreviousPage {
    if (!pagination.enabled) return false;
    return pagination.currentPage > 1;
  }
}
